# VF CLI 使用指南

VF CLI 是 VF 框架的命令行工具，参考 GoFrame gf CLI 设计，提供项目初始化、代码生成、运行构建等功能。

## 安装

```bash
cd cmd/vf
v -o vf .
sudo mv vf /usr/local/bin/
```

验证安装：

```bash
vf version
```

## 命令速查

| 命令 | 别名 | 说明 |
|------|------|------|
| `vf init <name>` | `vf i` | 初始化项目 |
| `vf gen <type> <name>` | `vf g` | 生成代码 |
| `vf run` | `vf r` | 运行项目 |
| `vf build` | `vf b` | 构建项目 |
| `vf version` | `vf v` | 版本信息 |

## 详细使用说明

### vf init - 初始化项目

创建一个新的 VF 项目，支持多种模板。

```bash
# 基本用法
vf init my-project

# 指定模板类型
vf init my-api -t api      # API 项目（默认）
vf init my-web -t web      # Web 项目
vf init my-cli -t cli      # CLI 项目

# 指定模块名
vf init myapp -m github.com/user/myapp
```

**模板类型:**

- **api** - REST API 项目，包含 controller、service、model、dao 结构
- **web** - Web 项目，额外包含静态文件服务
- **cli** - 命令行工具项目

**生成的项目结构:**

```
my-project/
├── api/
│   ├── controller/     # HTTP 控制器
│   └── middleware/     # 中间件
├── internal/
│   ├── model/          # 数据模型
│   ├── service/        # 业务逻辑
│   └── dao/            # 数据访问对象
├── config/             # 配置文件
├── v.mod               # V 模块定义
├── main.v              # 入口文件
└── README.md
```

### vf gen - 生成代码

自动生成项目代码文件，支持多种类型。

#### 生成控制器

```bash
vf gen controller user
vf gen ctrl user
vf gen c user
```

生成的控制器包含 CRUD 方法：

```v
module controller

import vf
import veb

pub struct UserController {}

pub fn new_user_controller() UserController {
    return UserController{}
}

pub fn (c UserController) list(ctx vf.Context) veb.Result {
    return ctx.success({'message': veb.RawJson('"list endpoint"')})
}

pub fn (c UserController) get(ctx vf.Context) veb.Result {
    id := ctx.param('id')
    return ctx.success({'id': veb.RawJson(id)})
}

pub fn (c UserController) create(ctx vf.Context) veb.Result {
    return ctx.success({'message': veb.RawJson('"created"')})
}

pub fn (c UserController) update(ctx vf.Context) veb.Result {
    id := ctx.param('id')
    return ctx.success({'id': veb.RawJson(id), 'message': veb.RawJson('"updated"')})
}

pub fn (c UserController) delete(ctx vf.Context) veb.Result {
    id := ctx.param('id')
    return ctx.success({'id': veb.RawJson(id), 'message': veb.RawJson('"deleted"')})
}
```

#### 生成服务

```bash
vf gen service user
vf gen svc user
vf gen s user
```

#### 生成模型

```bash
vf gen model user
vf gen m user
vf gen entity user
vf gen e user
```

选项:
- `-c, --crud` - 生成 CRUD 方法

```bash
vf gen model user -c
```

#### 生成 DAO

```bash
vf gen dao user
vf gen d user
```

#### 生成中间件

```bash
vf gen middleware auth
vf gen mw auth
```

#### 生成完整模块

一键生成 model + dao + service + controller：

```bash
vf gen module user
vf gen mod user
```

**选项:**
- `-p, --path <path>` - 指定生成路径
- `-f, --force` - 强制覆盖已存在文件
- `-c, --crud` - 为模型生成 CRUD 方法

**示例:**

```bash
# 指定路径生成控制器
vf gen ctrl user -p api/v1/controller

# 强制覆盖已有文件
vf gen model user -f

# 生成带 CRUD 的模型
vf gen model user -c
```

### vf run - 运行项目

运行 VF 项目，支持热重载。

```bash
# 普通运行
vf run

# 指定端口
vf run -p 3000
vf run --port 3000

# 启用热重载（文件变更自动重启）
vf run -w
vf run --watch
```

### vf build - 构建项目

构建 VF 项目为可执行文件。

```bash
# 普通构建
vf build

# 构建生产版本（优化）
vf build -r
vf build --release

# 指定输出文件名
vf build -o myapp
vf build --output myapp

# 交叉编译
vf build -t linux      # Linux
vf build -t windows    # Windows
vf build -t macos      # macOS
```

### vf version - 版本信息

显示 VF CLI 和 V 语言版本信息。

```bash
vf version
vf v
vf --version
```

## 完整示例

### 创建用户管理系统

```bash
# 1. 创建项目
vf init user-system
cd user-system

# 2. 生成用户模块
vf gen module user

# 3. 运行项目
vf run
```

测试 API:

```bash
# 健康检查
curl http://localhost:8080/api/health

# 用户列表（需要自行实现业务逻辑）
curl http://localhost:8080/api/users

# 获取单个用户
curl http://localhost:8080/api/users/1
```

### 创建订单系统

```bash
# 1. 创建项目
vf init order-system

# 2. 生成多个模块
cd order-system
vf gen module user
vf gen module product
vf gen module order

# 3. 生成自定义中间件
vf gen mw auth

# 4. 运行
vf run -w
```

## 配置文件

生成的项目包含 `config/config.toml` 配置文件：

```toml
[server]
host = '0.0.0.0'
port = 8080
mode = 'development'

[database]
type = 'sqlite'
path = './data/app.db'
# type = 'mysql'
# host = 'localhost'
# port = 3306
# user = 'root'
# password = 'password'
# database = 'myapp'

[log]
level = 'info'
target = 'console'
# file = './logs/app.log'

[jwt]
secret = 'your-secret-key-change-in-production'
expire = 86400
```

## 最佳实践

1. **使用模块名生成完整模块**: `vf gen module <name>` 可以一次性生成所有需要的文件

2. **保持命名一致性**: 使用单数名词（如 `user` 而不是 `users`），CLI 会自动处理复数形式

3. **先设计模型**: 先生成模型，再生成 DAO、Service、Controller

4. **使用热重载开发**: `vf run -w` 可以在开发时自动重启

5. **生产构建使用 release 模式**: `vf build -r` 会启用编译器优化

## 故障排除

### vf command not found

确保 VF CLI 已安装并在 PATH 中：

```bash
which vf
# 或
vf version
```

### 生成代码时文件已存在

使用 `-f` 选项强制覆盖：

```bash
vf gen model user -f
```

### 构建失败

检查 V 语言版本：

```bash
v version
```

确保使用 V 0.5.0 或更高版本。

## 参考

- [GoFrame gf CLI](https://github.com/gogf/gf/tree/master/cmd/gf)
- [VF Framework README](./README.md)
- [V Language](https://vlang.io/)
