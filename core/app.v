// app.v - 应用管理
module core

import veb
import log

// App 应用结构
pub struct App {
	veb.Controller
	veb.StaticHandler
mut:
	config Config
	logger log.Logger
	routes map[string]Route
}

// Route 路由定义
pub struct Route {
pub:
	method      string
	path        string
	handler     ?fn (Context) veb.Result
	middlewares []fn (mut Context) bool
}

// new 创建应用实例
pub fn new() App {
	return App{
		config: new_config()
		logger: log.new_logger(log.LogLevel.debug, log.LogTarget.console, '')
		routes: map[string]Route{}
	}
}

// use_config 使用配置
pub fn (mut app App) use_config(config Config) {
	app.config = config
}

// use_logger 使用日志
pub fn (mut app App) use_logger(logger log.Logger) {
	app.logger = logger
}

// get 注册 GET 路由
pub fn (mut app App) get(path string, handler fn (Context) veb.Result) {
	app.routes['GET:${path}'] = Route{
		method:  'GET'
		path:    path
		handler: handler
	}
}

// post 注册 POST 路由
pub fn (mut app App) post(path string, handler fn (Context) veb.Result) {
	app.routes['POST:${path}'] = Route{
		method:  'POST'
		path:    path
		handler: handler
	}
}

// put 注册 PUT 路由
pub fn (mut app App) put(path string, handler fn (Context) veb.Result) {
	app.routes['PUT:${path}'] = Route{
		method:  'PUT'
		path:    path
		handler: handler
	}
}

// delete 注册 DELETE 路由
pub fn (mut app App) delete(path string, handler fn (Context) veb.Result) {
	app.routes['DELETE:${path}'] = Route{
		method:  'DELETE'
		path:    path
		handler: handler
	}
}

// run 启动应用
pub fn (mut app App) run(addr string) {
	// 解析端口
	port := addr.int()
	if port == 0 {
		// 如果 addr 包含冒号（如 :8080），提取端口号
		parts := addr.split(':')
		if parts.len == 2 {
			app.run(parts[1])
			return
		}
	}
	// 使用 veb 运行
	veb.run_at[App, Context](mut app, port: port, host: '0.0.0.0') or {
		app.logger.error('Failed to start server: ${err}')
		return
	}
}

// before_request 请求前处理
@[veb]
pub fn (mut app App) before_request(mut ctx Context) bool {
	app.logger.info('${ctx.req.method} ${ctx.req.url}')
	return true
}

// after_request 请求后处理
@[veb]
pub fn (mut app App) after_request(mut ctx Context) {
	// 请求后处理
}

// on_error 错误处理
@[veb]
pub fn (mut app App) on_error(mut ctx Context, err string, code int) veb.Result {
	app.logger.error('Error ${code}: ${err}')
	return ctx.fail(code, err)
}
