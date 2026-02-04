# vf - V Language Fast Development Framework

## 项目概述

vf 是一个受 GoFrame 启发的 V 语言快速开发框架，提供模块化、高性能的企业级应用开发能力。

## 参考资源

- GoFrame: https://github.com/gogf/gf
- V Web 开发: https://zread.ai/vlang/v/30-building-rest-apis
- V 语言版本: 0.5.0+

## 核心设计原则

1. **模块化设计** - 各组件独立，按需引入
2. **高性能** - 充分利用 V 的编译时优化
3. **类型安全** - 编译时检查，减少运行时错误
4. **简洁 API** - 易于学习和使用
5. **企业级** - 生产环境可用

## 框架架构

```
vf/
├── core/           # 核心功能
│   ├── app.v       # 应用管理
│   ├── config.v    # 配置管理
│   └── context.v   # 上下文封装
├── web/            # Web 框架 (基于 veb 封装)
│   ├── server.v    # HTTP 服务器
│   ├── router.v    # 路由管理
│   ├── middleware.v # 中间件
│   └── result.v    # 统一响应
├── database/       # 数据库 ORM
│   ├── db.v        # 数据库连接
│   ├── model.v     # 模型基类
│   └── query.v     # 查询构建器
├── cache/          # 缓存
│   ├── cache.v     # 缓存接口
│   ├── memory.v    # 内存缓存
│   └── redis.v     # Redis 缓存
├── auth/           # 认证授权
│   ├── jwt.v       # JWT 实现
│   └── auth.v      # 认证中间件
├── validate/       # 数据验证
│   └── validator.v # 验证器
├── log/            # 日志
│   └── logger.v    # 日志管理
├── utils/          # 工具函数
│   ├── crypto.v    # 加密工具
│   ├── time.v      # 时间工具
│   ├── string.v    # 字符串工具
│   ├── file.v      # 文件工具
│   ├── conv.v      # 类型转换
│   └── slice.v     # 数组工具
└── cmd/vf/         # CLI 工具（参考 gf CLI）
    ├── main.v
    ├── internal/
    │   ├── cmd/    # 命令实现
    │   │   ├── cmd_init.v
    │   │   ├── cmd_gen.v
    │   │   ├── cmd_run.v
    │   │   ├── cmd_build.v
    │   │   └── cmd_version.v
    │   ├── gen/    # 代码生成模板
    │   │   ├── templates.v
    │   │   ├── templates_controller.v
    │   │   ├── templates_service.v
    │   │   ├── templates_model.v
    │   │   ├── templates_dao.v
    │   │   └── templates_middleware.v
    │   └── utility/# 工具函数
    │       └── utils.v
    └── v.mod
```

## 开发阶段

### Phase 1: 核心基础
- [x] 项目结构搭建
- [x] v.mod 模块定义
- [x] 配置管理模块
- [x] 日志模块

### Phase 2: Web 框架
- [x] 基于 veb 的服务器封装
- [x] 路由管理
- [x] 中间件支持
- [x] 统一响应格式

### Phase 3: 数据库与缓存
- [x] ORM 基础
- [x] 查询构建器
- [x] 内存缓存

### Phase 4: 认证与验证
- [x] JWT 实现
- [x] 数据验证器
- [x] 认证中间件

### Phase 5: 工具函数
- [x] 常用工具函数

### Phase 6: CLI 工具（参考 GoFrame gf CLI）
- [x] `vf init` - 初始化项目（支持 api/web/cli 模板）
- [x] `vf gen` - 代码生成
  - [x] `vf gen ctrl` - 生成控制器
  - [x] `vf gen svc` - 生成服务
  - [x] `vf gen model` - 生成模型
  - [x] `vf gen dao` - 生成 DAO
  - [x] `vf gen mw` - 生成中间件
  - [x] `vf gen module` - 生成完整模块
- [x] `vf run` - 运行项目（支持热重载）
- [x] `vf build` - 构建项目（支持交叉编译）
- [x] `vf version` - 版本信息
- [x] 项目模板（api/web/cli）
- [x] 代码生成模板（controller/service/model/dao/middleware）
- [x] `vf gen dao-from-db` - 从 SQL  schema 自动生成 DAO（-s schema.sql）
- [x] `vf gen api-from-db` - 从 SQL schema 自动生成 API（controller + 路由片段）
- [x] `vf pack` - 资源打包（config/、resource/ 等）
- [x] `vf docker` - 生成 Dockerfile 并支持 docker build

## 使用示例

```v
import vf

fn main() {
    // 创建应用
    mut app := vf.new()
    
    // 注册路由
    app.get('/user/:id', get_user)
    
    // 启动服务
    app.run(':8080')
}

fn get_user(ctx vf.Context) vf.Result {
    id := ctx.param('id')
    return ctx.json({
        'code': 0
        'data': {'id': id, 'name': 'test'}
    })
}
```

## V 0.5.0 最佳实践

1. 使用 `v.mod` 管理模块依赖
2. 使用 `@[table: 'xxx']` 属性标记表名
3. 使用 `?Type` 进行错误处理
4. 使用 `interface` 定义抽象
5. 使用 `pub` 控制可见性
6. 使用 `const` 定义常量
7. 使用 `type` 定义别名
8. 使用 `struct` 嵌入实现组合
