// vf.v - V Language Fast Development Framework
// 参考 GoFrame 设计的 V 语言快速开发框架
module vf

// 导入所有子模块
import core
import web
import database
import cache
import auth
import validate
import log

// 版本
pub const version = '0.1.0'

// 核心类型重新导出
pub type App = core.App
pub type Config = core.Config
pub type Context = core.Context
pub type ServiceContext = core.ServiceContext

// Web 类型重新导出
pub type Server = web.Server
pub type Router = web.Router
pub type Response = web.Response
// 注意：V 0.5.0 不支持泛型类型别名，请直接使用 web.PageResult[T]

// 数据库类型重新导出
pub type Connection = database.Connection
pub type Model = database.Model
pub type Query = database.Query

// 缓存类型重新导出
pub type Cache = cache.Cache
pub type CacheItem = cache.CacheItem
pub type MemoryCache = cache.MemoryCache
pub type RedisCache = cache.RedisCache

// 认证类型重新导出
pub type JWT = auth.JWT
pub type JWTPayload = auth.JWTPayload
pub type Authenticator = auth.Authenticator

// 验证器类型重新导出
pub type Validator = validate.Validator
pub type ValidationError = validate.ValidationError
// 注意：validate.Schema 是私有类型，不能重新导出

// 日志类型重新导出
pub type Logger = log.Logger
pub type LogLevel = log.LogLevel
pub type LogTarget = log.LogTarget
pub type LoggerConfig = log.LoggerConfig

// VersionInfo 版本信息
pub struct VersionInfo {
pub:
	version   string
	v_version string
}

// new 创建应用实例
pub fn new() core.App {
	return core.new()
}

// new_config 创建配置
pub fn new_config() core.Config {
	return core.new_config()
}

// new_service_context 创建服务上下文
pub fn new_service_context() core.ServiceContext {
	return core.new_service_context()
}

// new_server 创建服务器
pub fn new_server(host string, port int) web.Server {
	return web.new_server(host, port)
}

// new_router 创建路由器
pub fn new_router(prefix string) web.Router {
	return web.new_router(prefix)
}

// new_sqlite 创建 SQLite 连接
pub fn new_sqlite(path string) !database.Connection {
	return database.new_sqlite(path)
}

// new_mysql 创建 MySQL 连接
pub fn new_mysql(host string, port int, user string, password string, dbname string) !database.Connection {
	return database.new_mysql(host, port, user, password, dbname)
}

// new_postgres 创建 PostgreSQL 连接
pub fn new_postgres(host string, port int, user string, password string, dbname string) !database.Connection {
	return database.new_postgres(host, port, user, password, dbname)
}

// new_query 创建查询构建器
pub fn new_query(conn database.Connection, table string) database.Query {
	return database.new_query(conn, table)
}

// new_memory 创建内存缓存
pub fn new_memory() cache.MemoryCache {
	return cache.new_memory()
}

// new_redis 创建 Redis 缓存
pub fn new_redis(config cache.RedisConfig) !cache.RedisCache {
	return cache.new_redis(config)
}

// new_jwt 创建 JWT
pub fn new_jwt(secret string) auth.JWT {
	return auth.new_jwt(secret)
}

// new_authenticator 创建认证器
pub fn new_authenticator(secret string) auth.Authenticator {
	return auth.new_authenticator(secret)
}

// hash_password 密码哈希
pub fn hash_password(password string) !string {
	return auth.hash_password(password)
}

// verify_password 验证密码
pub fn verify_password(password string, hash string) bool {
	return auth.verify_password(password, hash)
}

// new_validator 创建验证器
pub fn new_validator(data map[string]string) validate.Validator {
	return validate.new(data)
}

// new_logger 创建日志
pub fn new_logger(level log.LogLevel, target log.LogTarget, file_path string) log.Logger {
	return log.new_logger(level, target, file_path)
}

// init_logger 初始化全局日志
pub fn init_logger(level log.LogLevel, target log.LogTarget, file_path string) {
	log.init_logger(level, target, file_path)
}

// get_logger 获取全局日志
pub fn get_logger() log.Logger {
	return log.get_logger()
}

// debug 调试日志
pub fn debug(message string) {
	log.debug(message)
}

// info 信息日志
pub fn info(message string) {
	log.info(message)
}

// warn 警告日志
pub fn warn(message string) {
	log.warn(message)
}

// error 错误日志
pub fn error(message string) {
	log.error(message)
}

// fatal 致命日志
pub fn fatal(message string) {
	log.fatal(message)
}

// get_version 获取版本信息
pub fn get_version() VersionInfo {
	return VersionInfo{
		version: version
		v_version: '0.5.0+'
	}
}
