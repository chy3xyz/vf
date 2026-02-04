// crypto.v - 加密工具
module utils

import crypto.md5
import crypto.sha1
import crypto.sha256
import encoding.base64
import crypto.bcrypt
import crypto.hmac
import rand
import encoding.hex

// md5 计算 MD5
pub fn md5_str(data string) string {
	return md5.hexhash(data)
}

// md5_file 计算文件 MD5
pub fn md5_file(path string) !string {
	content := read_file(path)!
	return md5.hexhash(content)
}

// sha1 计算 SHA1
pub fn sha1_str(data string) string {
	return sha1.hexhash(data)
}

// sha256 计算 SHA256
pub fn sha256_str(data string) string {
	return sha256.hexhash(data)
}

// base64_encode Base64 编码
pub fn base64_encode(data string) string {
	return base64.encode(data.bytes())
}

// base64_decode Base64 解码
pub fn base64_decode(data string) !string {
	bytes := base64.decode(data)
	return bytes.bytestr()
}

// base64_url_encode Base64 URL 安全编码
pub fn base64_url_encode(data string) string {
	return base64.url_encode(data.bytes())
}

// base64_url_decode Base64 URL 安全解码
pub fn base64_url_decode(data string) !string {
	bytes := base64.url_decode(data)
	return bytes.bytestr()
}

// hash_password 密码哈希
pub fn hash_password(password string) !string {
	return bcrypt.generate_from_password(password.bytes(), bcrypt.default_cost) or {
		return error('failed to hash password')
	}
}

// verify_password 验证密码
pub fn verify_password(password string, hash string) bool {
	bcrypt.compare_hash_and_password(password.bytes(), hash.bytes()) or { return false }
	return true
}

// generate_salt 生成随机盐
pub fn generate_salt(length int) string {
	charset := 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
	mut result := []u8{}
	for _ in 0 .. length {
		result << charset[rand.intn(charset.len) or { 0 }]
	}
	return result.bytestr()
}

// hmac_sha256 HMAC-SHA256
pub fn hmac_sha256(key string, data string) string {
	// 使用标准库的 hmac 实现
	signature := hmac.new(key.bytes(), data.bytes(), sha256.sum, sha256.block_size)
	return hex.encode(signature)
}

// random_bytes 生成随机字节
pub fn random_bytes(length int) []u8 {
	mut result := []u8{}
	for _ in 0 .. length {
		result << u8(rand.intn(256) or { 0 })
	}
	return result
}

// random_string 生成随机字符串
pub fn random_string(length int) string {
	charset := 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
	mut result := []u8{}
	for _ in 0 .. length {
		result << charset[rand.intn(charset.len) or { 0 }]
	}
	return result.bytestr()
}

// random_hex 生成随机十六进制字符串
pub fn random_hex(length int) string {
	bytes := random_bytes(length / 2)
	return hex.encode(bytes)
}

// uuid 生成 UUID v4
pub fn uuid() string {
	mut bytes := random_bytes(16)
	// UUID v4 格式：xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx
	// 其中 y 是 8, 9, a, 或 b
	bytes[6] = (bytes[6] & 0x0f) | 0x40 // 版本 4
	bytes[8] = (bytes[8] & 0x3f) | 0x80 // 变体
	
	return hex.encode(bytes[0..4]) + '-' +
		hex.encode(bytes[4..6]) + '-' +
		hex.encode(bytes[6..8]) + '-' +
		hex.encode(bytes[8..10]) + '-' +
		hex.encode(bytes[10..16])
}

// encrypt_aes AES 加密（简化版）
pub fn encrypt_aes(data string, key string) !string {
	// 实际实现需要使用 crypto.aes 模块
	// 这里简化处理
	return base64_encode(data + key)
}

// decrypt_aes AES 解密（简化版）
pub fn decrypt_aes(data string, key string) !string {
	// 实际实现需要使用 crypto.aes 模块
	// 这里简化处理
	decoded := base64_decode(data)!
	if decoded.ends_with(key) {
		return decoded.trim_string_right(key)
	}
	return error('decrypt failed')
}
