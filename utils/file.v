// file.v - 文件工具
module utils

import os
import json

// exists 判断文件是否存在
pub fn file_exists(path string) bool {
	return os.exists(path)
}

// is_file 判断是否为文件
pub fn is_file(path string) bool {
	return os.is_file(path)
}

// is_dir 判断是否为目录
pub fn is_dir(path string) bool {
	return os.is_dir(path)
}

// read_file 读取文件
pub fn read_file(path string) !string {
	return os.read_file(path)
}

// read_bytes 读取文件为字节
pub fn read_bytes(path string) ![]u8 {
	return os.read_bytes(path)
}

// write_file 写入文件
pub fn write_file(path string, content string) ! {
	os.write_file(path, content)!
}

// write_bytes 写入字节
pub fn write_bytes(path string, data []u8) ! {
	os.write_file_array(path, data)!
}

// append_file 追加内容
pub fn append_file(path string, content string) ! {
	mut f := os.open_append(path)!
	f.writeln(content)!
	f.close()
}

// delete_file 删除文件
pub fn delete_file(path string) ! {
	os.rm(path)!
}

// copy_file 复制文件
pub fn copy_file(src string, dst string) ! {
	os.cp(src, dst)!
}

// move_file 移动文件
pub fn move_file(src string, dst string) ! {
	os.mv(src, dst)!
}

// rename 重命名文件
pub fn rename(old_path string, new_path string) ! {
	os.mv(old_path, new_path)!
}

// mkdir 创建目录
pub fn mkdir(path string) ! {
	os.mkdir_all(path)!
}

// mkdir_parent 创建父目录
pub fn mkdir_parent(file_path string) ! {
	parent := os.dir(file_path)
	if parent != '' {
		os.mkdir_all(parent)!
	}
}

// rmdir 删除目录
pub fn rmdir(path string) ! {
	os.rmdir_all(path)!
}

// list_dir 列出目录内容
pub fn list_dir(path string) ![]string {
	return os.ls(path)!
}

// get_size 获取文件大小
pub fn file_size(path string) !i64 {
	return os.file_size(path)
}

// get_ext 获取文件扩展名
pub fn get_ext(file_path string) string {
	return os.file_ext(file_path)
}

// get_name 获取文件名
pub fn get_name(file_path string) string {
	return os.file_name(file_path)
}

// get_dir 获取目录名
pub fn get_dir(file_path string) string {
	return os.dir(file_path)
}

// join_path 拼接路径
pub fn join_path(parts ...string) string {
	return os.join_path(...parts)
}

// abs_path 获取绝对路径
pub fn abs_path(relative string) !string {
	return os.real_path(relative)
}

// get_temp_dir 获取临时目录
pub fn get_temp_dir() string {
	return os.temp_dir()
}

// get_home_dir 获取用户目录
pub fn get_home_dir() string {
	return os.home_dir()
}

// get_cwd 获取当前目录
pub fn get_cwd() string {
	return os.getwd()
}

// change_dir 切换目录
pub fn change_dir(path string) ! {
	os.chdir(path)!
}

// is_absolute 判断是否为绝对路径
pub fn is_absolute(path string) bool {
	return os.is_abs_path(path)
}

// read_json 读取 JSON 文件
pub fn read_json[T](path string) !T {
	content := os.read_file(path)!
	return json.decode(T, content)!
}

// write_json 写入 JSON 文件
pub fn write_json(path string, data any, pretty bool) ! {
	mut content := ''
	if pretty {
		content = json.encode_pretty(data)
	} else {
		content = json.encode(data)
	}
	os.write_file(path, content)!
}

// FileInfo 文件信息
pub struct FileInfo {
pub:
	name    string
	path    string
	size    i64
	is_dir  bool
	mod_time i64
}

// get_file_info 获取文件信息
pub fn get_file_info(file_path string) !FileInfo {
	if !os.exists(file_path) {
		return error('file not found')
	}
	
	return FileInfo{
		name: os.file_name(file_path)
		path: file_path
		size: os.file_size(file_path)
		is_dir: os.is_dir(file_path)
		mod_time: 0 // V 的 os 模块暂不支持获取修改时间
	}
}

// find_files 查找文件
pub fn find_files(dir string, pattern string) ![]string {
	mut results := []string{}
	files := os.ls(dir)!
	
	for file in files {
		full_path := os.join_path(dir, file)
		if os.is_dir(full_path) {
			// 递归查找
			sub_results := find_files(full_path, pattern)!
			results << sub_results
		} else if file.contains(pattern) {
			results << full_path
		}
	}
	
	return results
}

// ensure_dir 确保目录存在
pub fn ensure_dir(dir string) ! {
	if !os.exists(dir) {
		os.mkdir_all(dir)!
	}
}

// clean_dir 清空目录
pub fn clean_dir(dir string) ! {
	if !os.exists(dir) {
		return
	}
	
	files := os.ls(dir)!
	for file in files {
		full_path := os.join_path(dir, file)
		if os.is_dir(full_path) {
			os.rmdir_all(full_path)!
		} else {
			os.rm(full_path)!
		}
	}
}

// copy_dir 复制目录
pub fn copy_dir(src string, dst string) ! {
	if !os.exists(src) {
		return error('source directory does not exist')
	}
	
	os.mkdir_all(dst)!
	
	files := os.ls(src)!
	for file in files {
		src_path := os.join_path(src, file)
		dst_path := os.join_path(dst, file)
		
		if os.is_dir(src_path) {
			copy_dir(src_path, dst_path)!
		} else {
			os.cp(src_path, dst_path)!
		}
	}
}
