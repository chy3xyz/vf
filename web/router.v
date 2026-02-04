// router.v - 路由管理
module web

import veb
import core

// Router 路由器
pub struct Router {
mut:
	prefix      string
	routes      map[string]core.Route
	middlewares []Middleware
}

// new_router 创建路由器
pub fn new_router(prefix string) Router {
	return Router{
		prefix: prefix
		routes: map[string]core.Route{}
		middlewares: []Middleware{}
	}
}

// group 创建路由组
pub fn (r Router) group(prefix string) Router {
	return Router{
		prefix: r.prefix + prefix
		routes: map[string]core.Route{}
		middlewares: r.middlewares
	}
}

// use 添加中间件
pub fn (mut r Router) use(mw Middleware) {
	r.middlewares << mw
}

// get 注册 GET 路由
pub fn (mut r Router) get(path string, handler fn (core.Context) veb.Result) {
	full_path := r.prefix + path
	r.routes['GET:${full_path}'] = core.Route{
		method: 'GET'
		path: full_path
		handler: handler
		middlewares: r.middlewares.map(fn (mw Middleware) fn (mut core.Context) bool {
			return mw
		})
	}
}

// post 注册 POST 路由
pub fn (mut r Router) post(path string, handler fn (core.Context) veb.Result) {
	full_path := r.prefix + path
	r.routes['POST:${full_path}'] = core.Route{
		method: 'POST'
		path: full_path
		handler: handler
		middlewares: r.middlewares.map(fn (mw Middleware) fn (mut core.Context) bool {
			return mw
		})
	}
}

// put 注册 PUT 路由
pub fn (mut r Router) put(path string, handler fn (core.Context) veb.Result) {
	full_path := r.prefix + path
	r.routes['PUT:${full_path}'] = core.Route{
		method: 'PUT'
		path: full_path
		handler: handler
		middlewares: r.middlewares.map(fn (mw Middleware) fn (mut core.Context) bool {
			return mw
		})
	}
}

// delete 注册 DELETE 路由
pub fn (mut r Router) delete(path string, handler fn (core.Context) veb.Result) {
	full_path := r.prefix + path
	r.routes['DELETE:${full_path}'] = core.Route{
		method: 'DELETE'
		path: full_path
		handler: handler
		middlewares: r.middlewares.map(fn (mw Middleware) fn (mut core.Context) bool {
			return mw
		})
	}
}

// get_routes 获取所有路由
pub fn (r Router) get_routes() map[string]core.Route {
	return r.routes
}
