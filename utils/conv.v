// conv.v - 类型转换工具
module utils

import strconv
import json
import encoding.hex as hex_encoding
import strings

// to_int 转换为整数
pub fn to_int(s string) !int {
	return strconv.atoi(s)
}

// to_i64 转换为 i64
pub fn to_i64(s string) !i64 {
	return strconv.parse_int(s, 10, 64)
}

// to_u64 转换为 u64
pub fn to_u64(s string) !u64 {
	return strconv.parse_uint(s, 10, 64)
}

// to_f32 转换为 f32
pub fn to_f32(s string) !f32 {
	return f32(strconv.atof64(s)!)
}

// to_f64 转换为 f64
pub fn to_f64(s string) !f64 {
	return strconv.atof64(s)
}

// to_bool 转换为布尔值
pub fn to_bool(s string) bool {
	lower := s.to_lower().trim_space()
	return lower == 'true' || lower == '1' || lower == 'yes' || lower == 'on'
}

// int_to_string int 转字符串
pub fn int_to_string(n int) string {
	return n.str()
}

// i64_to_string i64 转字符串
pub fn i64_to_string(n i64) string {
	return n.str()
}

// f64_to_string f64 转字符串
pub fn f64_to_string(n f64) string {
	return n.str()
}

// f64_to_string_prec f64 转字符串（指定精度）
pub fn f64_to_string_prec(n f64, prec int) string {
	return strconv.f64_to_str(n, prec)
}

// bool_to_string bool 转字符串
pub fn bool_to_string(b bool) string {
	return b.str()
}


// hex_to_bytes 十六进制字符串转字节数组
pub fn hex_to_bytes(hex_str string) ![]u8 {
	if hex_str.len % 2 != 0 {
		return error('invalid hex string length')
	}
	
	mut bytes := []u8{}
	for i := 0; i < hex_str.len; i += 2 {
		byte_val := strconv.parse_uint(hex_str[i..i+2], 16, 8)!
		bytes << u8(byte_val)
	}
	return bytes
}

// bytes_to_hex 字节数组转十六进制字符串
pub fn bytes_to_hex(bytes []u8) string {
	return hex_encoding.encode(bytes)
}

// bin_to_int 二进制字符串转整数
pub fn bin_to_int(s string) !int {
	return int(strconv.parse_int(s, 2, 64)!)
}

// oct_to_int 八进制字符串转整数
pub fn oct_to_int(s string) !int {
	return int(strconv.parse_int(s, 8, 64)!)
}

// hex_to_int 十六进制字符串转整数
pub fn hex_to_int(s string) !int {
	return int(strconv.parse_int(s, 16, 64)!)
}

// int_to_bin 整数转二进制字符串
pub fn int_to_bin(n int) string {
	return strconv.format_int(n, 2)
}

// int_to_oct 整数转八进制字符串
pub fn int_to_oct(n int) string {
	return strconv.format_int(n, 8)
}

// int_to_hex 整数转十六进制字符串
pub fn int_to_hex(n int) string {
	return strconv.format_int(n, 16)
}

// int_to_hex_pad 整数转十六进制字符串（填充）
pub fn int_to_hex_pad(n int, pad_len int) string {
	hex_str := int_to_hex(n)
	if hex_str.len >= pad_len {
		return hex_str
	}
	padding := strings.repeat(`0`, pad_len - hex_str.len)
	return padding + hex_str
}

// parse_json 解析 JSON
pub fn parse_json[T](json_str string) !T {
	return json.decode(T, json_str)
}

// to_json 转换为 JSON
pub fn to_json(data any, pretty bool) string {
	if pretty {
		return json.encode_pretty(data)
	}
	return json.encode(data)
}

// MapConverter map 转换器
pub struct MapConverter {
	data map[string]string
}

// new_map_converter 创建 map 转换器
pub fn new_map_converter(data map[string]string) MapConverter {
	return MapConverter{data: data}
}

// get_string 获取字符串
pub fn (mc MapConverter) get_string(key string, default string) string {
	return mc.data[key] or { default }
}

// get_int 获取整数
pub fn (mc MapConverter) get_int(key string, default int) int {
	val := mc.data[key] or { return default }
	return strconv.atoi(val) or { default }
}

// get_bool 获取布尔值
pub fn (mc MapConverter) get_bool(key string, default bool) bool {
	val := mc.data[key] or { return default }
	return to_bool(val)
}

// get_f64 获取浮点数
pub fn (mc MapConverter) get_f64(key string, default f64) f64 {
	val := mc.data[key] or { return default }
	return strconv.atof64(val) or { default }
}

// must_get_string 必须获取字符串
pub fn (mc MapConverter) must_get_string(key string) !string {
	return mc.data[key] or { return error('key ${key} not found') }
}

// must_get_int 必须获取整数
pub fn (mc MapConverter) must_get_int(key string) !int {
	val := mc.data[key] or { return error('key ${key} not found') }
	return strconv.atoi(val)
}

// ArrayConverter 数组转换器
pub struct ArrayConverter {
	data []string
}

// new_array_converter 创建数组转换器
pub fn new_array_converter(data []string) ArrayConverter {
	return ArrayConverter{data: data}
}

// to_ints 转换为整数数组
pub fn (ac ArrayConverter) to_ints() ![]int {
	mut result := []int{}
	for s in ac.data {
		result << strconv.atoi(s)!
	}
	return result
}

// to_i64s 转换为 i64 数组
pub fn (ac ArrayConverter) to_i64s() ![]i64 {
	mut result := []i64{}
	for s in ac.data {
		result << strconv.parse_int(s, 10, 64)!
	}
	return result
}

// to_f64s 转换为 f64 数组
pub fn (ac ArrayConverter) to_f64s() ![]f64 {
	mut result := []f64{}
	for s in ac.data {
		result << strconv.atof64(s)!
	}
	return result
}
