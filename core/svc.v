// svc.v - 服务上下文，用于非 Web 场景
module core

// ServiceContext 服务上下文
pub struct ServiceContext {
pub mut:
	config Config
}

// new_service_context 创建服务上下文
pub fn new_service_context() ServiceContext {
	return ServiceContext{
		config: new_config()
	}
}

// init 初始化服务上下文
pub fn (mut s ServiceContext) init() ! {
	// 加载默认配置
}

// get_config 获取配置
pub fn (s ServiceContext) get_config() Config {
	return s.config
}

// set_config 设置配置
pub fn (mut s ServiceContext) set_config(config Config) {
	s.config = config
}
