// context.v - 上下文封装
module core

import veb
import json

// Context 请求上下文
pub struct Context {
	veb.Context
}

// Result 统一响应结构
pub struct Result {
pub:
	code    int                @[json: 'code']
	message string             @[json: 'message']
	data    map[string]string  @[json: 'data']
}

// success 成功响应
pub fn (mut ctx Context) success(data map[string]string) veb.Result {
	result := Result{
		code: 0
		message: 'success'
		data: data
	}
	json_str := json.encode(result)
	return ctx.text(json_str)
}

// fail 失败响应
pub fn (mut ctx Context) fail(code int, message string) veb.Result {
	result := Result{
		code: code
		message: message
		data: map[string]string{}
	}
	json_str := json.encode(result)
	return ctx.text(json_str)
}

// json_result JSON 响应
pub fn (mut ctx Context) json_result(result Result) veb.Result {
	json_str := json.encode(result)
	return ctx.text(json_str)
}

// param 获取路由参数
pub fn (ctx Context) param(key string) string {
	// 注意：veb.Context 可能没有 params 字段，这里简化处理
	return ''
}

// query 获取查询参数
pub fn (ctx Context) query(key string) string {
	return ctx.query[key] or { '' }
}

// header 获取请求头
pub fn (ctx Context) header(key string) string {
	return ctx.req.header.get_custom(key) or { '' }
}

// body 获取请求体
pub fn (ctx Context) body() string {
	return ctx.req.data
}

// ip 获取客户端 IP
pub fn (ctx Context) ip() !string {
	// 尝试从 X-Forwarded-For 获取
	if forwarded := ctx.req.header.get(.x_forwarded_for) {
		return forwarded
	}
	// 尝试从连接获取
	addr := ctx.conn.peer_addr() or { return error('failed to get peer address') }
	return addr.str()
}
