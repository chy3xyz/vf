// validator.v - 数据验证器
module validate

import regex
import strconv

// Validator 验证器
pub struct Validator {
mut:
	errors   map[string][]string
	data     map[string]string
	stop_on_first_error bool
}

// ValidationRule 验证规则
type ValidationRule = fn (string) !string

// ValidationError 验证错误
pub struct ValidationError {
pub:
	field   string
	message string
}

// new 创建验证器
pub fn new(data map[string]string) Validator {
	return Validator{
		errors: map[string][]string{}
		data: data
		stop_on_first_error: false
	}
}

// required 必填验证
pub fn required(val string) !string {
	if val.trim_space() == '' {
		return error('field is required')
	}
	return val
}

// min_length 最小长度验证
pub fn min_length(min int) ValidationRule {
	return fn [min] (val string) !string {
		if val.len < min {
			return error('minimum length is ${min}')
		}
		return val
	}
}

// max_length 最大长度验证
pub fn max_length(max int) ValidationRule {
	return fn [max] (val string) !string {
		if val.len > max {
			return error('maximum length is ${max}')
		}
		return val
	}
}

// length 长度范围验证
pub fn length(min int, max int) ValidationRule {
	return fn [min, max] (val string) !string {
		if val.len < min || val.len > max {
			return error('length must be between ${min} and ${max}')
		}
		return val
	}
}

// min 最小值验证（数值）
pub fn min(min_val f64) ValidationRule {
	return fn [min_val] (val string) !string {
		num := strconv.atof64(val) or {
			return error('must be a number')
		}
		if num < min_val {
			return error('minimum value is ${min_val}')
		}
		return val
	}
}

// max 最大值验证（数值）
pub fn max(max_val f64) ValidationRule {
	return fn [max_val] (val string) !string {
		num := strconv.atof64(val) or {
			return error('must be a number')
		}
		if num > max_val {
			return error('maximum value is ${max_val}')
		}
		return val
	}
}

// between 范围验证（数值）
pub fn between(min_val f64, max_val f64) ValidationRule {
	return fn [min_val, max_val] (val string) !string {
		num := strconv.atof64(val) or {
			return error('must be a number')
		}
		if num < min_val || num > max_val {
			return error('value must be between ${min_val} and ${max_val}')
		}
		return val
	}
}

// email 邮箱验证
pub fn email(val string) !string {
	pattern := r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
	re := regex.regex_opt(pattern) or {
		return error('invalid email format')
	}
	if !re.matches_string(val) {
		return error('invalid email format')
	}
	return val
}

// phone 手机号验证（中国大陆）
pub fn phone(val string) !string {
	pattern := r'^1[3-9]\d{9}$'
	re := regex.regex_opt(pattern) or {
		return error('invalid phone format')
	}
	if !re.matches_string(val) {
		return error('invalid phone format')
	}
	return val
}

// url URL验证
pub fn url(val string) !string {
	pattern := r'^https?://[\w.-]+(?:/[\w./?%&=-]*)?$'
	re := regex.regex_opt(pattern) or {
		return error('invalid url format')
	}
	if !re.matches_string(val) {
		return error('invalid url format')
	}
	return val
}

// ip IP地址验证
pub fn ip(val string) !string {
	pattern := r'^\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}$'
	re := regex.regex_opt(pattern) or {
		return error('invalid ip format')
	}
	if !re.matches_string(val) {
		return error('invalid ip format')
	}
	
	// 验证每个段
	parts := val.split('.')
	for part in parts {
		num := strconv.atoi(part) or {
			return error('invalid ip format')
		}
		if num < 0 || num > 255 {
			return error('invalid ip format')
		}
	}
	return val
}

// alpha 纯字母验证
pub fn alpha(val string) !string {
	pattern := r'^[a-zA-Z]+$'
	re := regex.regex_opt(pattern) or {
		return error('must contain only letters')
	}
	if !re.matches_string(val) {
		return error('must contain only letters')
	}
	return val
}

// numeric 纯数字验证
pub fn numeric(val string) !string {
	pattern := r'^\d+$'
	re := regex.regex_opt(pattern) or {
		return error('must contain only numbers')
	}
	if !re.matches_string(val) {
		return error('must contain only numbers')
	}
	return val
}

// alphanumeric 字母数字验证
pub fn alphanumeric(val string) !string {
	pattern := r'^[a-zA-Z0-9]+$'
	re := regex.regex_opt(pattern) or {
		return error('must contain only letters and numbers')
	}
	if !re.matches_string(val) {
		return error('must contain only letters and numbers')
	}
	return val
}

// date 日期验证
pub fn date(val string) !string {
	pattern := r'^\d{4}-\d{2}-\d{2}$'
	re := regex.regex_opt(pattern) or {
		return error('invalid date format, expected YYYY-MM-DD')
	}
	if !re.matches_string(val) {
		return error('invalid date format, expected YYYY-MM-DD')
	}
	return val
}

// datetime 日期时间验证
pub fn datetime(val string) !string {
	pattern := r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$'
	re := regex.regex_opt(pattern) or {
		return error('invalid datetime format, expected YYYY-MM-DD HH:MM:SS')
	}
	if !re.matches_string(val) {
		return error('invalid datetime format, expected YYYY-MM-DD HH:MM:SS')
	}
	return val
}

// json JSON验证
pub fn is_json(val string) !string {
	// 简单检查是否以大括号或中括号开头
	trimmed := val.trim_space()
	if !trimmed.starts_with('{') && !trimmed.starts_with('[') {
		return error('invalid json format')
	}
	return val
}

// regex 正则验证
pub fn match_regex(pattern string) ValidationRule {
	return fn [pattern] (val string) !string {
		re := regex.regex_opt(pattern) or {
			return error('invalid regex pattern')
		}
		if !re.matches_string(val) {
			return error('value does not match pattern')
		}
		return val
	}
}

// in 枚举值验证
pub fn is_in(values []string) ValidationRule {
	return fn [values] (val string) !string {
		for v in values {
			if v == val {
				return val
			}
		}
		return error('value must be one of: ${values.join(", ")}')
	}
}

// not_in 排除值验证
pub fn not_in(values []string) ValidationRule {
	return fn [values] (val string) !string {
		for v in values {
			if v == val {
				return error('value must not be one of: ${values.join(", ")}')
			}
		}
		return val
	}
}

// Validate 执行验证
pub fn (mut v Validator) validate(field string, rules ...ValidationRule) bool {
	val := v.data[field] or { '' }
	mut has_error := false
	
	for rule in rules {
		rule(val) or {
			if field !in v.errors {
				v.errors[field] = []string{}
			}
			v.errors[field] << err.msg()
			has_error = true
			if v.stop_on_first_error {
				return false
			}
		}
	}
	
	return !has_error
}

// validate_required 验证必填字段
pub fn (mut v Validator) validate_required(fields ...string) {
	for field in fields {
		val := v.data[field] or { '' }
		required(val) or {
			if field !in v.errors {
				v.errors[field] = []string{}
			}
			v.errors[field] << err.msg()
		}
	}
}

// has_errors 是否有错误
pub fn (v Validator) has_errors() bool {
	return v.errors.len > 0
}

// get_errors 获取所有错误
pub fn (v Validator) get_errors() map[string][]string {
	return v.errors
}

// get_first_error 获取第一个错误
pub fn (v Validator) get_first_error() ?ValidationError {
	for field, messages in v.errors {
		if messages.len > 0 {
			return ValidationError{
				field: field
				message: messages[0]
			}
		}
	}
	return none
}

// get_error_string 获取错误字符串
pub fn (v Validator) get_error_string() string {
	mut messages := []string{}
	for field, errs in v.errors {
		for err in errs {
			messages << '${field}: ${err}'
		}
	}
	return messages.join('; ')
}

// set_stop_on_first_error 设置是否在第一个错误时停止
pub fn (mut v Validator) set_stop_on_first_error(stop bool) {
	v.stop_on_first_error = stop
}

// StructValidator 结构体验证器
pub struct StructValidator {
mut:
	errors map[string][]string
}

// new_struct_validator 创建结构体验证器
pub fn new_struct_validator() StructValidator {
	return StructValidator{
		errors: map[string][]string{}
	}
}

// validate_struct 验证结构体
pub fn (mut sv StructValidator) validate_struct[T](obj T) bool {
	// 使用 V 的反射或编译时特性来验证结构体
	// 这里简化处理
	return true
}

// Schema 验证模式
type Schema = map[string][]ValidationRule

// validate_with_schema 使用模式验证数据
pub fn validate_with_schema(data map[string]string, schema Schema) !Validator {
	mut validator := new(data)
	
	for field, rules in schema {
		validator.validate(field, ...rules)
	}
	
	if validator.has_errors() {
		return error(validator.get_error_string())
	}
	
	return validator
}
