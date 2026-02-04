// query.v - 查询构建器
module database

import strings

// Query 查询构建器
pub struct Query {
mut:
	conn       Connection
	table      string
	selects    []string
	wheres     []Where
	orders     []Order
	group_by   []string
	limit_num  int
	offset_num int
	joins      []Join
}

// Where 条件
pub struct Where {
pub:
	column   string
	operator string
	value    string
	logic    string // AND / OR
}

// Order 排序
pub struct Order {
pub:
	column string
	dir    string // ASC / DESC
}

// Join 连接
pub struct Join {
pub:
	typ    string // INNER / LEFT / RIGHT
	table  string
	on     string
}

// new_query 创建查询构建器
pub fn new_query(conn Connection, table string) Query {
	return Query{
		conn: conn
		table: table
		selects: []string{}
		wheres: []Where{}
		orders: []Order{}
		group_by: []string{}
		joins: []Join{}
		limit_num: 0
		offset_num: 0
	}
}

// select 选择字段
pub fn (mut q Query) select(columns ...string) Query {
	q.selects = columns
	return q
}

// where 添加条件
pub fn (mut q Query) where(column string, operator string, value string) Query {
	q.wheres << Where{
		column: column
		operator: operator
		value: value
		logic: 'AND'
}
	return q
}

// or_where 添加 OR 条件
pub fn (mut q Query) or_where(column string, operator string, value string) Query {
	q.wheres << Where{
		column: column
		operator: operator
		value: value
		logic: 'OR'
}
	return q
}

// where_in 添加 IN 条件
pub fn (mut q Query) where_in(column string, values []string) Query {
	value_str := '(' + values.join(',') + ')'
	q.wheres << Where{
		column: column
		operator: 'IN'
		value: value_str
		logic: 'AND'
	}
	return q
}

// order_by 排序
pub fn (mut q Query) order_by(column string, direction string) Query {
	q.orders << Order{
		column: column
		dir: direction.to_upper()
	}
	return q
}

// group_by 分组
pub fn (mut q Query) group_by(columns ...string) Query {
	q.group_by = columns
	return q
}

// limit 限制条数
pub fn (mut q Query) limit(n int) Query {
	q.limit_num = n
	return q
}

// offset 偏移量
pub fn (mut q Query) offset(n int) Query {
	q.offset_num = n
	return q
}

// join 连接表
pub fn (mut q Query) join(table string, on string) Query {
	q.joins << Join{
		typ: 'INNER'
		table: table
		on: on
	}
	return q
}

// left_join 左连接
pub fn (mut q Query) left_join(table string, on string) Query {
	q.joins << Join{
		typ: 'LEFT'
		table: table
		on: on
	}
	return q
}

// build_select 构建查询 SQL
pub fn (q Query) build_select() string {
	mut sb := strings.new_builder(256)
	
	// SELECT
	if q.selects.len > 0 {
		sb.write_string('SELECT ')
		sb.write_string(q.selects.join(', '))
	} else {
		sb.write_string('SELECT *')
	}
	
	// FROM
	sb.write_string(' FROM ')
	sb.write_string(q.table)
	
	// JOIN
	for join in q.joins {
		sb.write_string(' ${join.typ} JOIN ${join.table} ON ${join.on}')
	}
	
	// WHERE
	if q.wheres.len > 0 {
		sb.write_string(' WHERE ')
		for i, where in q.wheres {
			if i > 0 {
				sb.write_string(' ${where.logic} ')
			}
			sb.write_string('${where.column} ${where.operator} ${where.value}')
		}
	}
	
	// GROUP BY
	if q.group_by.len > 0 {
		sb.write_string(' GROUP BY ')
		sb.write_string(q.group_by.join(', '))
	}
	
	// ORDER BY
	if q.orders.len > 0 {
		sb.write_string(' ORDER BY ')
		mut order_parts := []string{}
		for order in q.orders {
			order_parts << '${order.column} ${order.dir}'
		}
		sb.write_string(order_parts.join(', '))
	}
	
	// LIMIT
	if q.limit_num > 0 {
		sb.write_string(' LIMIT ${q.limit_num}')
	}
	
	// OFFSET
	if q.offset_num > 0 {
		sb.write_string(' OFFSET ${q.offset_num}')
	}
	
	return sb.str()
}

// get 获取所有数据
pub fn (q Query) get() ![]map[string]string {
	query_str := q.build_select()
	return q.conn.query(query_str)!
}

// first 获取第一条数据
pub fn (mut q Query) first() !map[string]string {
	q.limit(1)
	query_str := q.build_select()
	return q.conn.query_one(query_str)!
}

// count 统计数据
pub fn (mut q Query) count() !int {
	q.selects = ['COUNT(*) as count']
	result := q.first()!
	return result['count'].int()
}

// exists 检查是否存在
pub fn (mut q Query) exists() !bool {
	count := q.count()!
	return count > 0
}

// insert 插入数据
pub fn (mut q Query) insert(data map[string]string) ! {
	mut sb := strings.new_builder(256)
	sb.write_string('INSERT INTO ${q.table} ')
	
	columns := data.keys()
	values := data.values()
	
	sb.write_string('(${columns.join(', ')}) VALUES (')
	
	mut escaped_values := []string{}
	for v in values {
		escaped_values << "'${v}'"
	}
	sb.write_string(escaped_values.join(', '))
	sb.write_string(')')
	
	q.conn.execute(sb.str())!
}

// update 更新数据
pub fn (mut q Query) update(data map[string]string) ! {
	mut sb := strings.new_builder(256)
	sb.write_string('UPDATE ${q.table} SET ')
	
	mut sets := []string{}
	for key, val in data {
		sets << '${key} = \'${val}\''
	}
	sb.write_string(sets.join(', '))
	
	// WHERE
	if q.wheres.len > 0 {
		sb.write_string(' WHERE ')
		for i, where in q.wheres {
			if i > 0 {
				sb.write_string(' ${where.logic} ')
			}
			sb.write_string('${where.column} ${where.operator} ${where.value}')
		}
	}
	
	q.conn.execute(sb.str())!
}

// delete 删除数据
pub fn (mut q Query) delete() ! {
	mut sb := strings.new_builder(256)
	sb.write_string('DELETE FROM ${q.table}')
	
	// WHERE
	if q.wheres.len > 0 {
		sb.write_string(' WHERE ')
		for i, where in q.wheres {
			if i > 0 {
				sb.write_string(' ${where.logic} ')
			}
			sb.write_string('${where.column} ${where.operator} ${where.value}')
		}
	}
	
	q.conn.execute(sb.str())!
}
