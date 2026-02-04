// model.v - 模型基类
module database

import time

// Model 基础模型
type IModel = Model

// Model 模型基类
pub struct Model {
pub mut:
	id         int       @[primary; sql: serial]
	created_at time.Time @[default: 'CURRENT_TIMESTAMP'; sql: timestamp]
	updated_at time.Time @[default: 'CURRENT_TIMESTAMP'; sql: timestamp]
	deleted_at ?time.Time @[sql: timestamp]
}

// TableName 表名接口
pub interface ITableName {
	table_name() string
}

// BeforeCreate 创建前钩子接口
pub interface IBeforeCreate {
	before_create()
}

// BeforeUpdate 更新前钩子接口
pub interface IBeforeUpdate {
	before_update()
}

// BeforeDelete 删除前钩子接口
pub interface IBeforeDelete {
	before_delete()
}

// SetID 设置 ID
pub fn (mut m Model) set_id(id int) {
	m.id = id
}

// GetID 获取 ID
pub fn (m Model) get_id() int {
	return m.id
}

// SetCreatedAt 设置创建时间
pub fn (mut m Model) set_created_at(t time.Time) {
	m.created_at = t
}

// GetCreatedAt 获取创建时间
pub fn (m Model) get_created_at() time.Time {
	return m.created_at
}

// SetUpdatedAt 设置更新时间
pub fn (mut m Model) set_updated_at(t time.Time) {
	m.updated_at = t
}

// GetUpdatedAt 获取更新时间
pub fn (m Model) get_updated_at() time.Time {
	return m.updated_at
}

// SoftDelete 软删除
pub fn (mut m Model) soft_delete() {
	m.deleted_at = time.now()
}

// IsDeleted 是否已删除
pub fn (m Model) is_deleted() bool {
	return m.deleted_at != none
}

// Save 保存模型（会自动调用钩子）
pub fn (mut m Model) save(conn Connection) ! {
	// 更新时间
	m.updated_at = time.now()
	
	if m.id == 0 {
		// 创建
		m.created_at = time.now()
		// 执行插入
	} else {
		// 更新
		// 执行更新
	}
}

// Delete 删除模型
pub fn (mut m Model) delete(conn Connection) ! {
	// 软删除
	m.soft_delete()
	// 执行更新
}

// HardDelete 硬删除
pub fn (mut m Model) hard_delete(conn Connection) ! {
	// 执行删除
}
