// string.v - 字符串工具
module utils

import strings

// is_empty 判断是否为空
pub fn is_empty(s string) bool {
	return s.len == 0
}

// is_blank 判断是否为空白
pub fn is_blank(s string) bool {
	return s.trim_space().len == 0
}

// is_not_empty 判断是否非空
pub fn is_not_empty(s string) bool {
	return !is_empty(s)
}

// is_not_blank 判断是否非空白
pub fn is_not_blank(s string) bool {
	return !is_blank(s)
}

// default_if_empty 如果为空返回默认值
pub fn default_if_empty(s string, default string) string {
	if is_empty(s) {
		return default
	}
	return s
}

// default_if_blank 如果为空白返回默认值
pub fn default_if_blank(s string, default string) string {
	if is_blank(s) {
		return default
	}
	return s
}

// truncate 截断字符串
pub fn truncate(s string, max_len int, suffix string) string {
	if s.len <= max_len {
		return s
	}
	return s[..max_len] + suffix
}

// reverse 反转字符串
pub fn reverse(s string) string {
	mut result := []u8{}
	for i := s.len - 1; i >= 0; i-- {
		result << s[i]
	}
	return result.bytestr()
}

// contains_any 判断是否包含任意子串
pub fn contains_any(s string, substrs []string) bool {
	for substr in substrs {
		if s.contains(substr) {
			return true
		}
	}
	return false
}

// left_pad 左侧填充
pub fn left_pad(s string, length int, pad_char string) string {
	if s.len >= length {
		return s
	}
	if pad_char.len == 0 {
		return s
	}
	pad_byte := pad_char[0]
	padding := strings.repeat(pad_byte, length - s.len)
	return padding + s
}

// right_pad 右侧填充
pub fn right_pad(s string, length int, pad_char string) string {
	if s.len >= length {
		return s
	}
	if pad_char.len == 0 {
		return s
	}
	pad_byte := pad_char[0]
	padding := strings.repeat(pad_byte, length - s.len)
	return s + padding
}

// center_pad 居中填充
pub fn center_pad(s string, length int, pad_char string) string {
	if s.len >= length {
		return s
	}
	if pad_char.len == 0 {
		return s
	}
	pad_byte := pad_char[0]
	total_padding := length - s.len
	left_padding := total_padding / 2
	right_padding := total_padding - left_padding
	return strings.repeat(pad_byte, left_padding) + s + strings.repeat(pad_byte, right_padding)
}

// remove_prefix 移除前缀
pub fn remove_prefix(s string, prefix string) string {
	if s.starts_with(prefix) {
		return s[prefix.len..]
	}
	return s
}

// remove_suffix 移除后缀
pub fn remove_suffix(s string, suffix string) string {
	if s.ends_with(suffix) {
		return s[..s.len - suffix.len]
	}
	return s
}

// remove_whitespace 移除所有空白
pub fn remove_whitespace(s string) string {
	return s.replace(' ', '').replace('\t', '').replace('\n', '').replace('\r', '')
}

// camel_case 转换为驼峰命名
pub fn camel_case(s string) string {
	parts := s.to_lower().split('_')
	if parts.len == 0 {
		return ''
	}
	mut result := parts[0]
	for i := 1; i < parts.len; i++ {
		if parts[i].len > 0 {
			result += parts[i][0].str().to_upper() + parts[i][1..]
		}
	}
	return result
}

// snake_case 转换为蛇形命名
pub fn snake_case(s string) string {
	mut result := strings.new_builder(s.len * 2)
	for i, c in s {
		if c.is_letter() {
			c_upper := c.ascii_str().to_upper()
			c_lower := c.ascii_str().to_lower()
			if c_upper != c_lower && c.ascii_str() == c_upper {
				// 是大写字母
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

// kebab_case 转换为短横线命名
pub fn kebab_case(s string) string {
	return snake_case(s).replace('_', '-')
}

// pascal_case 转换为帕斯卡命名
pub fn pascal_case(s string) string {
	camel := camel_case(s)
	if camel.len > 0 {
		return camel[0].str().to_upper() + camel[1..]
	}
	return ''
}

// escape_html 转义 HTML
pub fn escape_html(s string) string {
	return s.replace_each([
		'&', '&amp;',
		'<', '&lt;',
		'>', '&gt;',
		'"', '&quot;',
		"'", '&#x27;'
	])
}

// unescape_html 反转义 HTML
pub fn unescape_html(s string) string {
	return s.replace_each([
		'&lt;', '<',
		'&gt;', '>',
		'&quot;', '"',
		'&#x27;', "'",
		'&amp;', '&'
	])
}


// capitalize 首字母大写
pub fn capitalize(s string) string {
	if s.len == 0 {
		return ''
	}
	return s[0].str().to_upper() + s[1..].to_lower()
}

// uncapitalize 首字母小写
pub fn uncapitalize(s string) string {
	if s.len == 0 {
		return ''
	}
	return s[0].str().to_lower() + s[1..]
}


// contains_chinese 判断是否包含中文
pub fn contains_chinese(s string) bool {
	for r in s.runes() {
		if r >= 0x4e00 && r <= 0x9fff {
			return true
		}
	}
	return false
}

// byte_len 获取字节长度
pub fn byte_len(s string) int {
	return s.len
}

// rune_len 获取字符长度
pub fn rune_len(s string) int {
	return s.runes().len
}

// is_alphanumeric 判断是否只包含字母和数字
pub fn is_alphanumeric(s string) bool {
	for c in s {
		if !c.is_alnum() {
			return false
		}
	}
	return true
}

// is_numeric 判断是否只包含数字
pub fn is_numeric(s string) bool {
	for c in s {
		if !c.is_digit() {
			return false
		}
	}
	return true
}

// is_alpha 判断是否只包含字母
pub fn is_alpha(s string) bool {
	for c in s {
		if !c.is_letter() {
			return false
		}
	}
	return true
}
