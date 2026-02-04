// sql_parse.v - 解析 SQL 文件中的 CREATE TABLE
module sql_parse

import schema
import strings

// parse_sql_file 从文件内容解析所有 CREATE TABLE，返回表定义
pub fn parse_sql_file(content string) ![]schema.TableDef {
	mut tables := []schema.TableDef{}
	normalized := content.replace('\r\n', '\n').replace('\r', '\n')
	lower := normalized.to_lower()
	mut start := 0
	for {
		idx := index_after(lower, 'create table', start)
		if idx < 0 {
			break
		}
		begin := idx
		// 本块结束：下一个 create table 或文件末尾
		next_idx := index_after(lower, 'create table', begin + 1)
		end := if next_idx < 0 { normalized.len } else { next_idx }
		block := normalized[begin..end]
		table := parse_create_table_block(block)!
		if table.columns.len > 0 {
			tables << table
		}
		start = begin + 1
	}
	return tables
}

// index_after 从 start 起查找子串，返回起始位置（haystack 已为小写）
fn index_after(haystack string, needle string, start int) int {
	n := needle
	for i := start; i + n.len <= haystack.len; i++ {
		if haystack[i..i + n.len] == n {
			return i
		}
	}
	return -1
}

// parse_create_table_block 解析单个 CREATE TABLE ... ( ... ); 块
fn parse_create_table_block(block string) !schema.TableDef {
	// 第一行: CREATE TABLE table_name (
	lines := block.split_any('\n')
	mut table_name := ''
	mut columns := []schema.ColumnDef{}
	for i, line in lines {
		trimmed := line.trim_space()
		if trimmed == '' || trimmed.starts_with('--') {
			continue
		}
		if i == 0 {
			// CREATE TABLE name ( 或 CREATE TABLE "name" (
			table_name = extract_table_name(trimmed)!
			continue
		}
		// 括号结束
		if trimmed == ');' || trimmed == ')' {
			break
		}
		// 约束行 PRIMARY KEY (id) 等可跳过或合并到列；这里简单处理：只解析列定义
		if trimmed.to_upper().starts_with('PRIMARY KEY') ||
			trimmed.to_upper().starts_with('UNIQUE') ||
			trimmed.to_upper().starts_with('FOREIGN KEY') ||
			trimmed.to_upper().starts_with('CONSTRAINT') ||
			trimmed.to_upper().starts_with('CHECK') {
			continue
		}
		col := parse_column_line(trimmed)!
		columns << col
	}
	return schema.TableDef{
		table_name: table_name
		columns: columns
	}
}

fn extract_table_name(first_line string) !string {
	upper := first_line.to_upper()
	idx := upper.index('TABLE') or { return error('no TABLE') }
	mut rest := first_line[idx + 5..].trim_space()
	if rest.to_upper().starts_with('IF NOT EXISTS') {
		rest = rest[13..].trim_space()
	}
	mut name := rest
	if name.contains('(') {
		name = name.split('(')[0].trim_space()
	}
	name = name.trim_space()
	// 去掉引号
	if name.starts_with('"') && name.ends_with('"') {
		name = name[1..name.len - 1]
	}
	if name.starts_with('`') && name.ends_with('`') {
		name = name[1..name.len - 1]
	}
	if name == '' {
		return error('empty table name')
	}
	return name
}

fn parse_column_line(line string) !schema.ColumnDef {
	// col_name TYPE [NOT NULL] [DEFAULT expr] [PRIMARY KEY] [,]
	trimmed := line.trim_string_right(',').trim_space()
	if trimmed == '' {
		return error('empty column')
	}
	parts := split_sql_tokens(trimmed)
	if parts.len < 2 {
		return error('column needs name and type: ${trimmed}')
	}
	name := parts[0].trim_string_right('"').trim_string_left('"').trim_string_right('`').trim_string_left('`')
	sql_type := parts[1]
	mut nullable := true
	mut default_val := ''
	mut is_primary := false
	mut is_unique := false
	mut i := 2
	for i < parts.len {
		p := parts[i].to_upper()
		if p == 'NOT' && i + 1 < parts.len && parts[i + 1].to_upper() == 'NULL' {
			nullable = false
			i += 2
			continue
		}
		if p == 'NULL' && i > 0 && parts[i - 1].to_upper() != 'NOT' {
			nullable = true
			i++
			continue
		}
		if p == 'PRIMARY' && i + 1 < parts.len && parts[i + 1].to_upper() == 'KEY' {
			is_primary = true
			i += 2
			continue
		}
		if p == 'UNIQUE' {
			is_unique = true
			i++
			continue
		}
		if p == 'DEFAULT' && i + 1 < parts.len {
			default_val = parts[i + 1].trim_space()
			i += 2
			continue
		}
		i++
	}
	return schema.ColumnDef{
		name: name
		sql_type: sql_type
		nullable: nullable
		default_val: default_val
		is_primary: is_primary
		is_unique: is_unique
	}
}

// split_sql_tokens 简单按空白切分，保留引号内整体
fn split_sql_tokens(s string) []string {
	mut out := []string{}
	mut cur := strings.new_builder(64)
	mut in_quote := false
	mut q := ` `
	for c in s {
		if in_quote {
			if c == q {
				in_quote = false
				out << cur.str()
				cur = strings.new_builder(64)
			} else {
				cur.write_u8(c)
			}
			continue
		}
		if c == `"` || c == `'` || c == `\`` {
			if cur.len > 0 {
				out << cur.str()
				cur = strings.new_builder(64)
			}
			in_quote = true
			q = c
			continue
		}
		if c == ` ` || c == `\t` || c == `\n` {
			if cur.len > 0 {
				out << cur.str()
				cur = strings.new_builder(64)
			}
			continue
		}
		cur.write_u8(c)
	}
	if cur.len > 0 {
		out << cur.str()
	}
	return out
}
