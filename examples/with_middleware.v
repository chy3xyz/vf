// with_middleware.v - 带中间件的示例
module main

import vf
import veb

fn main() {
	// 创建服务器
	mut server := vf.web.new_server('0.0.0.0', 8080)
	
	// 添加中间件
	server.use(vf.web.logger())
	server.use(vf.web.cors('*', 'GET,POST,PUT,DELETE,OPTIONS', 'Content-Type,Authorization,X-Request-ID'))
	server.use(vf.web.request_id())
	server.use(vf.web.recovery())
	
	// 注册路由
	server.get('/api/public', public_handler)
	server.get('/api/protected', protected_handler)
	
	// 启动服务
	println('Server starting on :8080')
	server.start()
}

// public_handler 公开接口
fn public_handler(ctx vf.Context) veb.Result {
	return ctx.success({
		'message': veb.RawJson('"This is a public endpoint"')
		'time': veb.RawJson('"${vf.utils.now_string()}"')
	})
}

// protected_handler 受保护接口
fn protected_handler(ctx vf.Context) veb.Result {
	// 实际应用中应该检查认证
	auth_header := ctx.header('Authorization')
	
	if auth_header == '' {
		return ctx.fail(401, 'unauthorized')
	}
	
	return ctx.success({
		'message': veb.RawJson('"This is a protected endpoint"')
		'auth': veb.RawJson('"${auth_header}"')
	})
}
