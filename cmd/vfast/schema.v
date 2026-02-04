// schema.v - SQL 表/列定义与类型映射
module schema

// ColumnDef 列定义（来自 SQL）
pub struct ColumnDef {
pub:
	name       string // 列名 snake_case
	sql_type   string // 原始 SQL 类型，如 VARCHAR(50), SERIAL
	nullable   bool   // 是否允许 NULL
	default_val string // 默认值表达式，空表示无
	is_primary bool   // 是否主键
	is_unique  bool
}

// TableDef 表定义（来自 SQL）
pub struct TableDef {
pub:
	table_name string       // 表名，如 users
	columns    []ColumnDef
}

// v_type 返回 V 类型名（主键强制非可选）
pub fn (c ColumnDef) v_type() string {
	nullable := c.nullable && !c.is_primary
	return sql_type_to_v_type(c.sql_type, nullable)
}

// v_field 返回 struct 字段行（含 @[sql: ...] 等）
pub fn (c ColumnDef) v_field() string {
	mut attrs := []string{}
	attrs << 'sql: \'${c.sql_type}\''
	if c.is_primary {
		attrs << 'primary'
	}
	if c.is_unique {
		attrs << 'unique'
	}
	if c.default_val != '' {
		attrs << 'default: \'${c.default_val}\''
	}
	return '@[' + attrs.join('; ') + ']'
}

// sql_type_to_v_type 将 SQL 类型映射为 V 类型
pub fn sql_type_to_v_type(sql_type string, nullable bool) string {
	t := sql_type.to_upper().trim_space()
	// 去掉括号及其中内容，便于匹配
	base := t.split('(')[0].trim_space()
	optional := if nullable { '?' } else { '' }
	// 整数
	if base == 'SERIAL' || base == 'SERIAL4' || base == 'INT' || base == 'INTEGER' ||
		base == 'INT4' || base == 'SMALLINT' || base == 'INT2' {
		return '${optional}int'
	}
	if base == 'BIGSERIAL' || base == 'SERIAL8' || base == 'BIGINT' || base == 'INT8' {
		return '${optional}i64'
	}
	// 浮点
	if base == 'REAL' || base == 'FLOAT4' {
		return '${optional}f32'
	}
	if base == 'DOUBLE' || base == 'FLOAT8' || base == 'NUMERIC' || base == 'DECIMAL' {
		return '${optional}f64'
	}
	// 字符串
	if base == 'VARCHAR' || base == 'CHAR' || base == 'CHARACTER' || base == 'TEXT' ||
		base == 'STRING' {
		return '${optional}string'
	}
	// 布尔
	if base == 'BOOLEAN' || base == 'BOOL' {
		return '${optional}bool'
	}
	// 时间
	if base == 'TIMESTAMP' || base == 'TIMESTAMPTZ' || base == 'DATE' || base == 'TIME' ||
		base == 'DATETIME' {
		return '${optional}time.Time'
	}
	// 二进制
	if base == 'BYTEA' || base == 'BLOB' || base == 'BINARY' {
		return '${optional}[]u8'
	}
	// JSON
	if base == 'JSON' || base == 'JSONB' {
		return '${optional}string' // 或 map[string]json2.Any，简单起见用 string
	}
	// 默认
	return '${optional}string'
}
