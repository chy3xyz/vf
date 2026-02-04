# vfast 需求说明

基于 vf，通过 SQL 文件所定义的数据库所有表，按照 vf 项目模版生成基础代码。  
因 SQL 中每个表的对象是真实的，需保证生成后模块能直接调用，故重新编写了生成模版。

TODO：
该功能在vf已经实现，未来将升级为类似 pocketbase 功能的项目生成，并且通过 配置文件或提示词，混合 AI快速生成。

## 实现说明

- **SQL 解析**：解析 `CREATE TABLE`，得到表名与列定义（列名、SQL 类型、NULL/主键/默认值等）。
- **类型映射**：SQL 类型映射为 V 类型（SERIAL→int, VARCHAR→string, TIMESTAMP→time.Time 等），主键强制非可选。
- **生成模板**（与 vf 原 gen 独立）：
  - **model**：按真实列生成 struct 字段与 `table_name()`、`before_create`/`before_update`。
  - **dao**：按表名生成 CRUD，返回类型为 `model.XXX`，便于直接调用。
  - **service**：持有 dao，方法返回 `model.XXX`，供 controller 使用。
  - **controller**：持有 service，注册路由后即可使用。
- **输出目录**：与 vf 一致（`internal/model`、`internal/dao`、`internal/service`、`api/controller`）。

## 使用方法

```bash
# 编译
cd cmd/vfast && v .

# 从 SQL 生成全部表对应代码（覆盖到当前目录）
./vfast gen -s schema.sql -o . -f

# 指定输出目录，不覆盖已存在文件
./vfast gen -s schema.sql -o /path/to/vf-project
```

## 示例 SQL

见 `schema_sample.sql`。支持多表、常见类型（SERIAL, VARCHAR, INT, TIMESTAMP, DECIMAL 等）及 NOT NULL、DEFAULT、PRIMARY KEY、UNIQUE。
