// jwt.v - JWT 实现
module auth

import crypto.hmac
import crypto.sha256
import encoding.base64
import json
import time

// JWTHeader JWT 头部
pub struct JWTHeader {
pub:
	alg string @[json: 'alg']
	typ string @[json: 'typ']
}

// JWTPayload JWT 载荷
pub struct JWTPayload {
pub mut:
	iss string @[json: 'iss'] // 签发者
	sub string @[json: 'sub'] // 主题
	aud string @[json: 'aud'] // 受众
	exp i64    @[json: 'exp'] // 过期时间
	nbf i64    @[json: 'nbf'] // 生效时间
	iat i64    @[json: 'iat'] // 签发时间
	jti string @[json: 'jti'] // 唯一标识
	// 自定义 claims
	data map[string]string @[json: 'data']
}

// JWT JWT 结构
pub struct JWT {
pub:
	secret string
}

// new_jwt 创建 JWT 实例
pub fn new_jwt(secret string) JWT {
	return JWT{
		secret: secret
	}
}

// generate 生成 Token
pub fn (j JWT) generate(mut payload JWTPayload) !string {
	// 设置签发时间和过期时间
	now_time := time.now()
	now := now_time.unix()
	payload.iat = now
	if payload.exp == 0 {
		payload.exp = now + 86400 // 默认 24 小时
	}
	
	// 编码 Header
	header := JWTHeader{
		alg: 'HS256'
		typ: 'JWT'
	}
	header_json := json.encode(header)
	header_b64 := base64.url_encode(header_json.bytes())
	
	// 编码 Payload
	payload_json := json.encode(payload)
	payload_b64 := base64.url_encode(payload_json.bytes())
	
	// 签名
	signing_input := '${header_b64}.${payload_b64}'
	signature := j.sign(signing_input)
	signature_b64 := base64.url_encode(signature)
	
	return '${header_b64}.${payload_b64}.${signature_b64}'
}

// sign 签名
fn (j JWT) sign(data string) []u8 {
	return hmac.new(j.secret.bytes(), data.bytes(), sha256.sum, sha256.block_size)
}

// parse 解析 Token
pub fn (j JWT) parse(token string) !JWTPayload {
	parts := token.split('.')
	if parts.len != 3 {
		return error('invalid token format')
	}
	
	header_b64 := parts[0]
	payload_b64 := parts[1]
	signature_b64 := parts[2]
	
	// 验证签名
	signing_input := '${header_b64}.${payload_b64}'
	expected_signature := j.sign(signing_input)
	expected_signature_b64 := base64.url_encode(expected_signature)
	
	// 安全的字符串比较
	if !secure_compare(signature_b64, expected_signature_b64) {
		return error('invalid signature')
	}
	
	// 解码 Payload
	payload_json := base64.url_decode(payload_b64)
	
	payload := json.decode(JWTPayload, payload_json.bytestr()) or {
		return error('invalid payload json')
	}
	
	// 检查过期时间
	now_time := time.now()
	now := now_time.unix()
	if payload.exp > 0 && payload.exp < now {
		return error('token expired')
	}
	
	// 检查生效时间
	if payload.nbf > 0 && payload.nbf > now {
		return error('token not yet valid')
	}
	
	return payload
}

// verify 验证 Token 是否有效
pub fn (j JWT) verify(token string) bool {
	j.parse(token) or { return false }
	return true
}

// refresh 刷新 Token
pub fn (j JWT) refresh(token string, expire_seconds int) !string {
	mut payload := j.parse(token)!
	now_time := time.now()
	payload.exp = now_time.unix() + expire_seconds
	return j.generate(mut payload)
}

// secure_compare 安全的字符串比较（防时序攻击）
fn secure_compare(a string, b string) bool {
	if a.len != b.len {
		return false
	}
	mut result := u8(0)
	for i in 0 .. a.len {
		result |= a[i] ^ b[i]
	}
	return result == 0
}

// base64url_encode base64url 编码（无填充）
fn base64url_encode(data []u8) string {
	return base64.url_encode(data).replace('=', '')
}
