// complete_app.v - 完整应用示例
module main

import vf
import veb
import time

const (
	jwt_secret = 'your-secret-key'
	app_name   = 'VF Demo App'
)

// App 自定义应用结构
struct App {
	vf.App
mut:
	cache vf.cache.MemoryCache
}

// 用户数据
struct User {
	id        int       @[json: 'id']
	username  string    @[json: 'username']
	email     string    @[json: 'email']
	created_at i64      @[json: 'created_at']
}

fn main() {
	// 初始化日志
	vf.log.init_logger(vf.log.LogLevel.debug, vf.log.LogTarget.console, '')
	vf.log.info('Starting ${app_name}...')
	
	// 创建应用
	mut app := App{
		cache: vf.cache.new_memory()
	}
	
	// 初始化数据
	init_data(mut app)
	
	// 注册路由
	register_routes(mut app)
	
	// 启动服务
	vf.log.info('Server starting on :8080')
	app.run(':8080')
}

// init_data 初始化数据
fn init_data(mut app App) {
	app.cache.set('app_name', app_name, 0) or {}
	app.cache.set('version', vf.version, 0) or {}
	vf.log.info('Data initialized')
}

// register_routes 注册路由
fn register_routes(mut app App) {
	// 健康检查
	app.get('/api/health', health_handler)
	
	// 认证相关
	app.post('/api/auth/login', login_handler)
	app.post('/api/auth/register', register_handler)
	
	// 用户相关（需要认证）
	authenticator := vf.auth.new_authenticator(jwt_secret)
	app.get('/api/users', authenticator.require_auth(list_users_handler))
	app.get('/api/users/:id', authenticator.require_auth(get_user_handler))
	app.put('/api/users/:id', authenticator.require_auth(update_user_handler))
	
	// 系统相关
	app.get('/api/system/info', system_info_handler)
	
	vf.log.info('Routes registered')
}

// health_handler 健康检查
fn health_handler(ctx vf.Context) veb.Result {
	return ctx.success({
		'status': veb.RawJson('"ok"')
		'time': veb.RawJson('"${vf.utils.now_string()}"')
		'uptime': veb.RawJson('${time.now().unix}')
	})
}

// login_handler 登录
fn login_handler(ctx vf.Context) veb.Result {
	email := ctx.query('email')
	password := ctx.query('password')
	
	// 验证参数
	mut validator := vf.validate.new({
		'email': email
		'password': password
	})
	validator.validate('email', vf.validate.required, vf.validate.email)
	validator.validate('password', vf.validate.required, vf.validate.min_length(6))
	
	if validator.has_errors() {
		return ctx.fail(400, 'validation failed: ${validator.get_error_string()}')
	}
	
	// 生成 token
	authenticator := vf.auth.new_authenticator(jwt_secret)
	token := authenticator.generate_token('1', 86400) or {
		return ctx.fail(500, 'failed to generate token')
	}
	
	vf.log.info('User logged in: ${email}')
	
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

// list_users_handler 用户列表
fn list_users_handler(ctx vf.Context) veb.Result {
	return ctx.success({
		'count': veb.RawJson('3')
		'users': veb.RawJson('[{"id":1,"username":"user1"},{"id":2,"username":"user2"}]')
	})
}

// get_user_handler 获取用户
fn get_user_handler(ctx vf.Context) veb.Result {
	id := ctx.param('id')
	return ctx.success({
		'id': veb.RawJson(id)
		'username': veb.RawJson('"user${id}"')
		'email': veb.RawJson('"user${id}@example.com"')
	})
}

// update_user_handler 更新用户
fn update_user_handler(ctx vf.Context) veb.Result {
	id := ctx.param('id')
	vf.log.info('Updating user ${id}')
	return ctx.success({
		'message': veb.RawJson('"user updated"')
		'id': veb.RawJson(id)
	})
}

// system_info_handler 系统信息
fn system_info_handler(ctx vf.Context) veb.Result {
	return ctx.success({
		'name': veb.RawJson('"${app_name}"')
		'version': veb.RawJson('"${vf.version}"')
		'v_version': veb.RawJson('"0.5.0+"')
		'time': veb.RawJson('"${vf.utils.now_string()}"')
	})
}
