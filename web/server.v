// server.v - HTTP 服务器封装
module web

import veb
import core

// Server Web 服务器
pub struct Server {
	veb.Controller
	veb.StaticHandler
mut:
	port    int
	host    string
	routes  map[string]Route
	middlewares []Middleware
}

// Route 路由
pub struct Route {
pub:
	method      string
	path        string
	handler     ?fn (core.Context) veb.Result
}

// Middleware 中间件函数类型
type Middleware = fn (mut core.Context) bool

// new_server 创建服务器
pub fn new_server(host string, port int) Server {
	return Server{
		host: host
		port: port
		routes: map[string]Route{}
		middlewares: []Middleware{}
	}
}

// use 添加中间件
pub fn (mut s Server) use(mw Middleware) {
	s.middlewares << mw
}

// get 注册 GET 路由
pub fn (mut s Server) get(path string, handler fn (core.Context) veb.Result) {
	s.routes['GET:${path}'] = Route{
		method:  'GET'
		path:    path
		handler: handler
	}
}

// post 注册 POST 路由
pub fn (mut s Server) post(path string, handler fn (core.Context) veb.Result) {
	s.routes['POST:${path}'] = Route{
		method:  'POST'
		path:    path
		handler: handler
	}
}

// put 注册 PUT 路由
pub fn (mut s Server) put(path string, handler fn (core.Context) veb.Result) {
	s.routes['PUT:${path}'] = Route{
		method:  'PUT'
		path:    path
		handler: handler
	}
}

// delete 注册 DELETE 路由
pub fn (mut s Server) delete(path string, handler fn (core.Context) veb.Result) {
	s.routes['DELETE:${path}'] = Route{
		method:  'DELETE'
		path:    path
		handler: handler
	}
}

// patch 注册 PATCH 路由
pub fn (mut s Server) patch(path string, handler fn (core.Context) veb.Result) {
	s.routes['PATCH:${path}'] = Route{
		method:  'PATCH'
		path:    path
		handler: handler
	}
}

// head 注册 HEAD 路由
pub fn (mut s Server) head(path string, handler fn (core.Context) veb.Result) {
	s.routes['HEAD:${path}'] = Route{
		method:  'HEAD'
		path:    path
		handler: handler
	}
}

// options 注册 OPTIONS 路由
pub fn (mut s Server) options(path string, handler fn (core.Context) veb.Result) {
	s.routes['OPTIONS:${path}'] = Route{
		method:  'OPTIONS'
		path:    path
		handler: handler
	}
}

// all 注册所有方法路由
pub fn (mut s Server) all(path string, handler fn (core.Context) veb.Result) {
	methods := ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'HEAD', 'OPTIONS']
	for method in methods {
		s.routes['${method}:${path}'] = Route{
			method:  method
			path:    path
			handler: handler
		}
	}
}

// serve_static 静态文件服务
pub fn (mut s Server) serve_static(prefix string, root string) {
	// 注意：veb.StaticHandler 的 handle_static 方法可能需要不同的参数
	// 这里简化处理
}

// start 启动服务器
pub fn (mut s Server) start() {
	veb.run_at[Server, core.Context](mut s, port: s.port, host: s.host) or {
		eprintln('Failed to start server: ${err}')
		return
	}
}

// before_request 请求前处理
@[veb]
pub fn (mut s Server) before_request(mut ctx core.Context) bool {
	// 执行中间件
	for mw in s.middlewares {
		if !mw(mut ctx) {
			return false
		}
	}
	return true
}

// on_error 错误处理
@[veb]
pub fn (mut s Server) on_error(mut ctx core.Context, err string, code int) veb.Result {
	return ctx.fail(code, err)
}
