// config.v - 配置管理模块
module core

import os
import toml

// Config 配置管理器
pub struct Config {
mut:
	doc toml.Doc
}

// new_config 创建配置管理器
pub fn new_config() Config {
	return Config{
		doc: toml.Doc{}
	}
}

// load_json 从 JSON 文件加载配置
pub fn (mut c Config) load_json(path string) ! {
	content := os.read_file(path)!
	// 使用 TOML 解析器兼容处理
	c.doc = toml.parse_text(content)!
}

// load_toml 从 TOML 文件加载配置
pub fn (mut c Config) load_toml(path string) ! {
	content := os.read_file(path)!
	c.doc = toml.parse_text(content)!
}

// get 获取配置值
pub fn (c Config) get(key string) !string {
	val := c.doc.value_opt(key) or { return error('config key ${key} not found') }
	return val.string()
}

// get_int 获取整型配置
pub fn (c Config) get_int(key string) !int {
	val := c.get(key)!
	return val.int()
}

// get_bool 获取布尔配置
pub fn (c Config) get_bool(key string) !bool {
	val := c.get(key)!
	return val.bool()
}

// set 设置配置值
pub fn (mut c Config) set(key string, val string) {
	// 注意：toml.Doc 是只读的，设置操作需要重新解析
	// 这里简化处理，实际项目中应该使用其他方式存储配置
}

// get_map 获取配置映射
pub fn (c Config) get_map(key string) !map[string]toml.Any {
	val := c.doc.value_opt(key) or { return error('config key ${key} not found') }
	m := val.as_map()
	return m
}
