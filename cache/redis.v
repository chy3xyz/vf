// redis.v - Redis 缓存实现（简化版）
module cache

import net
import strconv

// RedisCache Redis 缓存实现
pub struct RedisCache {
mut:
	conn   net.TcpConn
	host   string
	port   int
	db     int
}

// RedisConfig Redis 配置
pub struct RedisConfig {
pub:
	host     string = 'localhost'
	port     int    = 6379
	password string
	db       int
}

// new_redis 创建 Redis 缓存
pub fn new_redis(config RedisConfig) !RedisCache {
	mut conn := net.dial_tcp('${config.host}:${config.port}')!
	
	mut redis_cache := RedisCache{
		conn: conn
		host: config.host
		port: config.port
		db: config.db
	}
	
	// 认证
	if config.password != '' {
		redis_cache.auth(config.password)!
	}
	
	// 选择数据库
	if config.db != 0 {
		redis_cache.select_db(config.db)!
	}
	
	return redis_cache
}

// auth 认证
fn (mut r RedisCache) auth(password string) ! {
	cmd := 'AUTH ${password}\r\n'
	r.conn.write_string(cmd)!
	response := r.read_response()!
	if !response.starts_with('+OK') {
		return error('auth failed')
	}
}

// select_db 选择数据库
fn (mut r RedisCache) select_db(db int) ! {
	cmd := 'SELECT ${db}\r\n'
	r.conn.write_string(cmd)!
	response := r.read_response()!
	if !response.starts_with('+OK') {
		return error('select db failed')
	}
}

// read_response 读取响应
fn (mut r RedisCache) read_response() !string {
	mut buf := []u8{len: 4096}
	n := r.conn.read(mut buf)!
	return buf[..n].bytestr()
}

// get 获取缓存
pub fn (mut r RedisCache) get(key string) !string {
	cmd := 'GET ${key}\r\n'
	r.conn.write_string(cmd)!
	response := r.read_response()!
	
	// 解析响应 $-1 表示 nil
	if response.starts_with('$-1') {
		return error('key not found')
	}
	
	// 解析响应 $n\r\nvalue\r\n
	lines := response.split('\r\n')
	if lines.len >= 2 {
		return lines[1]
	}
	
	return error('invalid response')
}

// set 设置缓存
pub fn (mut r RedisCache) set(key string, value string, expire int) ! {
	mut cmd := ''
	if expire > 0 {
		cmd = 'SETEX ${key} ${expire} ${value}\r\n'
	} else {
		cmd = 'SET ${key} ${value}\r\n'
	}
	r.conn.write_string(cmd)!
	response := r.read_response()!
	if !response.starts_with('+OK') {
		return error('set failed')
	}
}

// delete 删除缓存
pub fn (mut r RedisCache) delete(key string) ! {
	cmd := 'DEL ${key}\r\n'
	r.conn.write_string(cmd)!
	r.read_response()!
}

// exists 检查缓存是否存在
pub fn (mut r RedisCache) exists(key string) bool {
	cmd := 'EXISTS ${key}\r\n'
	r.conn.write_string(cmd) or { return false }
	response := r.read_response() or { return false }
	
	// :1\r\n 表示存在
	return response.starts_with(':1')
}

// clear 清空缓存（慎用）
pub fn (mut r RedisCache) clear() ! {
	cmd := 'FLUSHDB\r\n'
	r.conn.write_string(cmd)!
	response := r.read_response()!
	if !response.starts_with('+OK') {
		return error('clear failed')
	}
}

// ttl 获取剩余过期时间
pub fn (mut r RedisCache) ttl(key string) !int {
	cmd := 'TTL ${key}\r\n'
	r.conn.write_string(cmd)!
	response := r.read_response()!
	
	// :-2 表示 key 不存在，:-1 表示永不过期
	if response.starts_with(':-2') {
		return error('key not found')
	}
	if response.starts_with(':-1') {
		return -1
	}
	
	// :n\r\n 格式
	val := response.trim_string_left(':').trim_space()
	return strconv.atoi(val) or { return error('invalid ttl') }
}

// close 关闭连接
pub fn (mut r RedisCache) close() {
	r.conn.close() or {}
}
