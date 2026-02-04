// with_validation.v - 带验证的示例
module main

import vf
import veb

fn main() {
	// 创建应用
	mut app := vf.new()
	
	// 注册路由
	app.post('/api/register', register_handler)
	app.post('/api/login', login_handler)
	
	// 启动服务
	println('Server starting on :8080')
	app.run(':8080')
}

// RegisterRequest 注册请求
struct RegisterRequest {
	username string @[json: 'username']
	email    string @[json: 'email']
	password string @[json: 'password']
	phone    string @[json: 'phone']
}

// register_handler 注册处理
fn register_handler(ctx vf.Context) veb.Result {
	// 获取表单数据
	data := {
		'username': ctx.query('username')
		'email': ctx.query('email')
		'password': ctx.query('password')
		'phone': ctx.query('phone')
	}
	
	// 创建验证器
	mut validator := vf.validate.new(data)
	
	// 执行验证
	validator.validate('username', vf.validate.required, vf.validate.min_length(3), vf.validate.max_length(20))
	validator.validate('email', vf.validate.required, vf.validate.email)
	validator.validate('password', vf.validate.required, vf.validate.min_length(6))
	validator.validate('phone', vf.validate.phone)
	
	// 检查验证结果
	if validator.has_errors() {
		errors := validator.get_errors()
		return ctx.fail(400, 'validation failed: ${errors.str()}')
	}
	
	return ctx.success({
		'message': veb.RawJson('"registration successful"')
		'username': veb.RawJson('"${data['username']}"')
	})
}

// LoginRequest 登录请求
struct LoginRequest {
	email    string @[json: 'email']
	password string @[json: 'password']
}

// login_handler 登录处理
fn login_handler(ctx vf.Context) veb.Result {
	data := {
		'email': ctx.query('email')
		'password': ctx.query('password')
	}
	
	mut validator := vf.validate.new(data)
	validator.validate('email', vf.validate.required, vf.validate.email)
	validator.validate('password', vf.validate.required)
	
	if validator.has_errors() {
		return ctx.fail(400, 'validation failed')
	}
	
	return ctx.success({
		'message': veb.RawJson('"login successful"')
		'token': veb.RawJson('"demo_token_12345"')
	})
}
