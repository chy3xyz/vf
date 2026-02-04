// auth.v - 认证工具
module auth

import crypto.bcrypt
import core
import veb

// Authenticator 认证器
pub struct Authenticator {
pub:
	jwt JWT
}

// new_authenticator 创建认证器
pub fn new_authenticator(secret string) Authenticator {
	return Authenticator{
		jwt: new_jwt(secret)
	}
}

// hash_password 密码哈希
pub fn hash_password(password string) !string {
	return bcrypt.generate_from_password(password.bytes(), bcrypt.default_cost) or {
		return error('failed to hash password')
	}
}

// verify_password 验证密码
pub fn verify_password(password string, hash string) bool {
	bcrypt.compare_hash_and_password(password.bytes(), hash.bytes()) or { return false }
	return true
}

// generate_token 生成令牌
pub fn (a Authenticator) generate_token(user_id string, expire_seconds int) !string {
	mut payload := JWTPayload{
		sub: user_id
		exp: 0 // 会在 generate 中设置
		data: {
			'user_id': user_id
		}
	}
	return a.jwt.generate(mut payload)
}

// parse_token 解析令牌
pub fn (a Authenticator) parse_token(token string) !JWTPayload {
	return a.jwt.parse(token)
}

// verify_token 验证令牌
pub fn (a Authenticator) verify_token(token string) bool {
	return a.jwt.verify(token)
}

// AuthMiddleware 认证中间件
pub fn (a Authenticator) middleware() fn (mut core.Context) veb.Result {
	return fn [a] (mut ctx core.Context) veb.Result {
		// 从请求头获取 token
		auth_header := ctx.header('Authorization')
		if auth_header == '' {
			return ctx.fail(401, 'missing authorization header')
		}
		
		// 解析 Bearer token
		token := extract_bearer_token(auth_header)
		if token == '' {
			return ctx.fail(401, 'invalid authorization format')
		}
		
		// 验证 token
		if !a.verify_token(token) {
			return ctx.fail(401, 'invalid or expired token')
		}
		
		// 解析并存储用户信息（验证 token 已通过，这里不需要再次解析）
		// 将用户信息存入上下文
		// ctx.set('user_id', payload.sub)
		
		// 返回空结果（实际应该返回成功响应）
		return ctx.success({})
	}
}

// extract_bearer_token 提取 Bearer token
fn extract_bearer_token(header string) string {
	parts := header.split(' ')
	if parts.len != 2 {
		return ''
	}
	if parts[0].to_upper() != 'BEARER' {
		return ''
	}
	return parts[1]
}

// AuthContext 带认证信息的上下文
pub struct AuthContext {
	core.Context
mut:
	user_id string
	payload JWTPayload
}

// get_user_id 获取用户 ID
pub fn (ctx AuthContext) get_user_id() string {
	return ctx.user_id
}

// get_payload 获取 JWT Payload
pub fn (ctx AuthContext) get_payload() JWTPayload {
	return ctx.payload
}

// require_auth 需要认证的处理器包装器
pub fn (a Authenticator) require_auth(handler fn (AuthContext) veb.Result) fn (mut core.Context) veb.Result {
	return fn [a, handler] (mut ctx core.Context) veb.Result {
		auth_header := ctx.header('Authorization')
		if auth_header == '' {
			return ctx.fail(401, 'missing authorization header')
		}
		
		token := extract_bearer_token(auth_header)
		if token == '' {
			return ctx.fail(401, 'invalid authorization format')
		}
		
		payload := a.parse_token(token) or {
			return ctx.fail(401, 'invalid or expired token')
		}
		
		auth_ctx := AuthContext{
			Context: ctx
			user_id: payload.sub
			payload: payload
		}
		
		return handler(auth_ctx)
	}
}

// Permission 权限检查中间件
pub fn permission(required_permission string) fn (mut core.Context) bool {
	return fn [required_permission] (mut ctx core.Context) bool {
		// 从上下文中获取用户权限
		// 这里简化处理，实际应该从数据库或缓存获取
		return true
	}
}

// Role 角色检查中间件
pub fn role(required_role string) fn (mut core.Context) bool {
	return fn [required_role] (mut ctx core.Context) bool {
		// 从上下文中获取用户角色
		// 这里简化处理，实际应该从数据库或缓存获取
		return true
	}
}
