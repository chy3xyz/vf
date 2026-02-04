# CLI Demo - VF CLI 使用示例

这个示例演示如何使用 VF CLI 快速创建一个完整的项目。

## 步骤

### 1. 安装 VF CLI

```bash
cd ../../cmd/vf
v -o vf .
sudo mv vf /usr/local/bin/
```

### 2. 创建项目

```bash
vf init blog-system
cd blog-system
```

### 3. 生成模块

```bash
# 用户模块
vf gen module user

# 文章模块
vf gen module post

# 评论模块
vf gen module comment

# 分类模块
vf gen module category
```

### 4. 生成认证中间件

```bash
vf gen mw auth
```

### 5. 修改 main.v

将生成的控制器注册到路由。

### 6. 运行项目

```bash
vf run
```

或启用热重载：

```bash
vf run -w
```

### 7. 测试 API

```bash
# 用户列表
curl http://localhost:8080/api/users

# 创建用户
curl -X POST http://localhost:8080/api/users \
  -d "name=John&email=john@example.com"
```

### 8. 构建生产版本

```bash
vf build -r -o blog-api
```

## 参考

- [CLI 使用指南](../../CLI_GUIDE.md)
