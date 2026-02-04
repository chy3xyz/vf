// with_auth.v - 带认证的示例
module main

import vf
import veb

const jwt_secret = 'your-secret-key-here-1234567890'

fn main() {
	// 创建应用
	mut app := vf.new()
	
	// 创建认证器
	authenticator := vf.auth.new_authenticator(jwt_secret)
	
	// 公开路由
	app.post('/api/auth/login', login_handler)
	app.post('/api/auth/register', register_handler)
	
	// 受保护路由（需要认证）
	app.get('/api/profile', authenticator.require_auth(get_profile_handler))
	app.put('/api/profile', authenticator.require_auth(update_profile_handler))
	
	// 启动服务
	println('Server starting on :8080')
	println('JWT Secret: ${jwt_secret}')
	app.run(':8080')
}

// login_handler 登录
fn login_handler(ctx vf.Context) veb.Result {
	email := ctx.query('email')
	password := ctx.query('password')
	
	// 验证用户（简化处理）
	if email != 'test@example.com' || password != 'password' {
		return ctx.fail(401, 'invalid credentials')
	}
	
	// 生成 JWT token
	authenticator := vf.auth.new_authenticator(jwt_secret)
	token := authenticator.generate_token('1', 86400) or {
		return ctx.fail(500, 'failed to generate token')
	}
	
	return ctx.success({
		'token': veb.RawJson('"${token}"')
		'type': veb.RawJson('"Bearer"')
		'expires_in': veb.RawJson('86400')
	})
}

// register_handler 注册
fn register_handler(ctx vf.Context) veb.Result {
	return ctx.success({
		'message': veb.RawJson('"registration successful"')
	})
}

// get_profile_handler 获取用户信息
fn get_profile_handler(ctx vf.Context) veb.Result {
	return ctx.success({
		'id': veb.RawJson('1')
		'name': veb.RawJson('"Test User"')
		'email': veb.RawJson('"test@example.com"')
	})
}

// update_profile_handler 更新用户信息
fn update_profile_handler(ctx vf.Context) veb.Result {
	return ctx.success({
		'message': veb.RawJson('"profile updated"')
	})
}
