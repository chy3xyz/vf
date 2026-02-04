// middleware.v - 中间件
module web

import core
import time

// cors CORS 中间件
pub fn cors(allow_origin string, allow_methods string, allow_headers string) Middleware {
	return fn [allow_origin, allow_methods, allow_headers] (mut ctx core.Context) bool {
		ctx.res.header.add(.access_control_allow_origin, allow_origin)
		ctx.res.header.add(.access_control_allow_methods, allow_methods)
		ctx.res.header.add(.access_control_allow_headers, allow_headers)
		
		// 处理预检请求
		if ctx.req.method == .options {
			ctx.res.set_status(.no_content)
			return false
		}
		return true
	}
}

// logger 日志中间件
pub fn logger() Middleware {
	return fn (mut ctx core.Context) bool {
		start := time.now()
		result := true
		duration := time.since(start)
		println('[${time.now().format()}] ${ctx.req.method} ${ctx.req.url} - ${duration.milliseconds()}ms')
		return result
	}
}

// recovery 恢复中间件
pub fn recovery() Middleware {
	return fn (mut ctx core.Context) bool {
		// 在 V 中，错误处理使用 ! 和 ?，没有 panic/recover
		// 这里只是示例
		return true
	}
}

// auth 认证中间件
pub fn auth(verify_fn fn (string) bool) Middleware {
	return fn [verify_fn] (mut ctx core.Context) bool {
		token := ctx.header('Authorization')
		if token == '' {
			ctx.res.set_status(.unauthorized)
			ctx.json({
				'code': '401'
				'message': 'unauthorized'
			})
			return false
		}
		if !verify_fn(token) {
			ctx.res.set_status(.forbidden)
			ctx.json({
				'code': '403'
				'message': 'forbidden'
			})
			return false
		}
		return true
	}
}

// rate_limit 限流中间件
pub fn rate_limit(max_requests int, window_seconds int) Middleware {
	mut requests := map[string][]time.Time{}
	
	return fn [max_requests, window_seconds, mut requests] (mut ctx core.Context) bool {
		client_ip := ctx.ip() or { 'unknown' }
		now := time.now()
		
		// 清理过期请求记录
		if client_ip !in requests {
			requests[client_ip] = []time.Time{}
		}
		
		mut valid_requests := []time.Time{}
		for req_time in requests[client_ip] {
			if now.unix() - req_time.unix() < window_seconds {
				valid_requests << req_time
			}
		}
		requests[client_ip] = valid_requests
		
		// 检查是否超过限制
		if requests[client_ip].len >= max_requests {
			ctx.res.set_status(.too_many_requests)
			ctx.json({
				'code': '429'
				'message': 'too many requests'
			})
			return false
		}
		
		requests[client_ip] << now
		return true
	}
}

// request_id 请求 ID 中间件
pub fn request_id() Middleware {
	return fn (mut ctx core.Context) bool {
		req_id := ctx.header('X-Request-ID')
		if req_id == '' {
			// 生成简单 ID
			ip_addr := ctx.ip() or { 'unknown' }
			new_id := time.now().unix().str() + '_' + ip_addr
			ctx.res.header.add_custom('X-Request-ID', new_id) or {}
		}
		return true
	}
}
