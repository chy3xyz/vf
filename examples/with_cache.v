// with_cache.v - 带缓存的示例
module main

import vf
import veb
import time

fn main() {
	// 创建内存缓存
	mut cache := vf.cache.new_memory()
	
	// 创建应用
	mut app := vf.new()
	
	// 带缓存的路由
	app.get('/api/data', fn [mut cache] (ctx vf.Context) veb.Result {
		// 尝试从缓存获取
		if cached_data := cache.get('api_data') {
			return ctx.success({
				'source': veb.RawJson('"cache"')
				'data': veb.RawJson(cached_data)
			})
		}
		
		// 从数据库获取（简化处理）
		data := '{"items": [1, 2, 3, 4, 5]}'
		
		// 写入缓存（60秒过期）
		cache.set('api_data', data, 60) or {}
		
		return ctx.success({
			'source': veb.RawJson('"database"')
			'data': veb.RawJson(data)
		})
	})
	
	// 清空缓存
	app.post('/api/cache/clear', fn [mut cache] (ctx vf.Context) veb.Result {
		cache.clear() or {
			return ctx.fail(500, 'failed to clear cache')
		}
		return ctx.success({
			'message': veb.RawJson('"cache cleared"')
		})
	})
	
	// 启动服务
	println('Server starting on :8080')
	app.run(':8080')
}
