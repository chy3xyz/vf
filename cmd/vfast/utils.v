// utils.v - 命名与校验
module utils

import strings

pub fn is_valid_name(name string) bool {
	if name.len == 0 {
		return false
	}
	first := name[0]
	if !first.is_letter() && first != `_` {
		return false
	}
	for c in name {
		if !c.is_alnum() && c != `_` && c != `-` {
			return false
		}
	}
	return true
}

pub fn snake_case(s string) string {
	mut result := strings.new_builder(s.len * 2)
	for i, c in s {
		if c.is_letter() {
			c_upper := c.ascii_str().to_upper()
			c_lower := c.ascii_str().to_lower()
			if c_upper != c_lower && c.ascii_str() == c_upper {
				if i > 0 {
					result.write_string('_')
				}
				result.write_string(c_lower)
			} else {
				result.write_string(c.ascii_str())
			}
		} else {
			result.write_string(c.ascii_str())
		}
	}
	return result.str()
}

pub fn pascal_case(s string) string {
	camel := camel_case(s)
	if camel.len > 0 {
		return camel[0].ascii_str().to_upper() + camel[1..]
	}
	return ''
}

fn camel_case(s string) string {
	parts := s.to_lower().split('_')
	if parts.len == 0 {
		return ''
	}
	mut result := parts[0]
	for i := 1; i < parts.len; i++ {
		if parts[i].len > 0 {
			result += parts[i][0].ascii_str().to_upper() + parts[i][1..]
		}
	}
	return result
}

// table_to_entity 表名转实体名单词：users -> user, order_items -> order_item
pub fn table_to_entity(table_name string) string {
	snake := snake_case(table_name)
	// 简单复数还原：去掉末尾 s / es / ies
	if snake.len > 1 && snake.ends_with('s') && !snake.ends_with('ss') {
		if snake.ends_with('ies') {
			return snake[..snake.len - 3] + 'y'
		}
		if snake.ends_with('es') {
			return snake[..snake.len - 2]
		}
		return snake[..snake.len - 1]
	}
	return snake
}
