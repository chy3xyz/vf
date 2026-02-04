// basic_api.v - 基础 API 示例
module main

import vf
import veb

// User 用户模型
struct User {
	id    int    @[json: 'id']
	name  string @[json: 'name']
	email string @[json: 'email']
}

// mock_users 模拟用户数据
const mock_users = [
	User{id: 1, name: '张三', email: 'zhangsan@example.com'},
	User{id: 2, name: '李四', email: 'lisi@example.com'},
	User{id: 3, name: '王五', email: 'wangwu@example.com'},
]

fn main() {
	// 创建应用
	mut app := vf.new()
	
	// 注册路由
	app.get('/api/health', health_handler)
	app.get('/api/users', get_users)
	app.get('/api/users/:id', get_user)
	app.post('/api/users', create_user)
	app.put('/api/users/:id', update_user)
	app.delete('/api/users/:id', delete_user)
	
	// 启动服务
	println('Server starting on :8080')
	app.run(':8080')
}

// health_handler 健康检查
fn health_handler(ctx vf.Context) veb.Result {
	return ctx.success({
		'status': veb.RawJson('"ok"')
	})
}

// get_users 获取用户列表
fn get_users(ctx vf.Context) veb.Result {
	// 这里简化处理，实际应该序列化 users
	return ctx.success({
		'count': veb.RawJson('${mock_users.len}')
	})
}

// get_user 获取单个用户
fn get_user(ctx vf.Context) veb.Result {
	id := ctx.param('id').int()
	
	for user in mock_users {
		if user.id == id {
			return ctx.success({
				'id': veb.RawJson('${user.id}')
			})
		}
	}
	
	return ctx.fail(404, 'user not found')
}

// create_user 创建用户
fn create_user(ctx vf.Context) veb.Result {
	body := ctx.body()
	println('Create user: ${body}')
	
	return ctx.success({
		'id': veb.RawJson('4')
		'message': veb.RawJson('"user created"')
	})
}

// update_user 更新用户
fn update_user(ctx vf.Context) veb.Result {
	id := ctx.param('id').int()
	body := ctx.body()
	println('Update user ${id}: ${body}')
	
	return ctx.success({
		'message': veb.RawJson('"user updated"')
		'id': veb.RawJson('${id}')
	})
}

// delete_user 删除用户
fn delete_user(ctx vf.Context) veb.Result {
	id := ctx.param('id').int()
	println('Delete user ${id}')
	
	return ctx.success({
		'message': veb.RawJson('"user deleted"')
		'id': veb.RawJson('${id}')
	})
}
