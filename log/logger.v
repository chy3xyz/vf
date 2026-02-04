// logger.v - 日志管理
module log

import os
import time
import sync
import term



// LogLevel 日志级别
pub enum LogLevel {
	debug
	info
	warn
	error
	fatal
}

// LogTarget 日志输出目标
pub enum LogTarget {
	console
	file
	both
}

// Logger 日志记录器
pub struct Logger {
mut:
	level       LogLevel
	target      LogTarget
	file_path   string
	file        os.File
	mutex       sync.Mutex
	colorful    bool
}

// new_logger 创建日志记录器
pub fn new_logger(level LogLevel, target LogTarget, file_path string) Logger {
	mut logger := Logger{
		level: level
		target: target
		file_path: file_path
		colorful: true
	}
	
	// 如果需要写入文件，打开文件
	if target == .file || target == .both {
		if file_path != '' {
			logger.file = os.open_append(file_path) or {
				println('Failed to open log file: ${err}')
				os.File{}
			}
		}
	}
	
	return logger
}

// set_level 设置日志级别
pub fn (mut l Logger) set_level(level LogLevel) {
	l.level = level
}

// set_colorful 设置是否彩色输出
pub fn (mut l Logger) set_colorful(colorful bool) {
	l.colorful = colorful
}

// close 关闭日志
pub fn (mut l Logger) close() {
	l.file.close()
}

// log 记录日志
fn (mut l Logger) log(level LogLevel, message string) {
	// 检查日志级别
	if int(level) < int(l.level) {
		return
	}
	
	l.mutex.@lock()
	defer { l.mutex.unlock() }
	
	// 格式化日志
	log_line := format_log(level, message)
	
	// 输出到控制台
	if l.target == .console || l.target == .both {
		if l.colorful {
			println(colorize(level, log_line))
		} else {
			println(log_line)
		}
	}
	
	// 写入文件
	if (l.target == .file || l.target == .both) && l.file.is_opened {
		l.file.writeln(log_line) or {}
	}
}

// format_log 格式化日志
fn format_log(level LogLevel, message string) string {
	t := time.now()
	timestamp := '${t.year:04d}-${t.month:02d}-${t.day:02d} ${t.hour:02d}:${t.minute:02d}:${t.second:02d}'
	level_str := level.str().to_upper()
	return '[${timestamp}] [${level_str}] ${message}'
}

// colorize 添加颜色
fn colorize(level LogLevel, message string) string {
	match level {
		.debug { return term.gray(message) }
		.info { return term.cyan(message) }
		.warn { return term.yellow(message) }
		.error { return term.red(message) }
		.fatal { return term.magenta(message) }
	}
}

// debug 调试日志
pub fn (mut l Logger) debug(message string) {
	l.log(.debug, message)
}

// info 信息日志
pub fn (mut l Logger) info(message string) {
	l.log(.info, message)
}

// warn 警告日志
pub fn (mut l Logger) warn(message string) {
	l.log(.warn, message)
}

// error 错误日志
pub fn (mut l Logger) error(message string) {
	l.log(.error, message)
}

// fatal 致命日志
pub fn (mut l Logger) fatal(message string) {
	l.log(.fatal, message)
	// 致命错误退出程序
	exit(1)
}

// LoggerConfig 日志配置
pub struct LoggerConfig {
pub:
	level     LogLevel = .info
	target    LogTarget = .console
	file_path string
	max_size  int = 100 * 1024 * 1024 // 100MB
	max_files int = 10
}

// new_logger_with_config 使用配置创建日志
pub fn new_logger_with_config(config LoggerConfig) Logger {
	return new_logger(config.level, config.target, config.file_path)
}

// RotateWriter 滚动日志写入器
pub struct RotateWriter {
mut:
	file_path string
	max_size  int
	max_files int
	current_file os.File
	current_size int
}

// new_rotate_writer 创建滚动日志写入器
pub fn new_rotate_writer(file_path string, max_size int, max_files int) RotateWriter {
	return RotateWriter{
		file_path: file_path
		max_size: max_size
		max_files: max_files
	}
}

// write 写入数据
pub fn (mut rw RotateWriter) write(data []u8) !int {
	// 检查是否需要滚动
	if rw.current_size + data.len > rw.max_size {
		rw.rotate()!
	}
	
	n := rw.current_file.write(data)!
	rw.current_size += n
	return n
}

// rotate 滚动日志
fn (mut rw RotateWriter) rotate() ! {
	// 关闭当前文件
	rw.current_file.close()
	
	// 删除最旧的文件
	oldest_file := '${rw.file_path}.${rw.max_files}'
	if os.exists(oldest_file) {
		os.rm(oldest_file)!
	}
	
	// 重命名现有文件
	for i := rw.max_files - 1; i >= 1; i-- {
		old_file := '${rw.file_path}.${i}'
		new_file := '${rw.file_path}.${i + 1}'
		if os.exists(old_file) {
			os.mv(old_file, new_file)!
		}
	}
	
	// 重命名当前文件
	os.mv(rw.file_path, '${rw.file_path}.1')!
	
	// 创建新文件
	rw.current_file = os.create(rw.file_path)!
	rw.current_size = 0
}

// init_logger 初始化全局日志（简化实现）
pub fn init_logger(level LogLevel, target LogTarget, file_path string) {
	// 注意：V 0.5.0 中全局变量不可变，这里简化实现
	// 实际项目中应该使用更好的全局状态管理
}

// get_logger 获取全局日志（每次都创建新实例）
pub fn get_logger() Logger {
	return new_logger(.info, .console, '')
}

// debug 全局调试日志
pub fn debug(message string) {
	logger := get_logger()
	mut l := logger
	l.debug(message)
}

// info 全局信息日志
pub fn info(message string) {
	logger := get_logger()
	mut l := logger
	l.info(message)
}

// warn 全局警告日志
pub fn warn(message string) {
	logger := get_logger()
	mut l := logger
	l.warn(message)
}

// error 全局错误日志
pub fn error(message string) {
	logger := get_logger()
	mut l := logger
	l.error(message)
}

// fatal 全局致命日志
pub fn fatal(message string) {
	logger := get_logger()
	mut l := logger
	l.fatal(message)
}
