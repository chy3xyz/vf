// memory.v - 内存缓存
module cache

import sync
import time

// MemoryCache 内存缓存实现
pub struct MemoryCache {
mut:
	data  map[string]CacheItem
	mutex sync.RwMutex
}

// new_memory 创建内存缓存
pub fn new_memory() MemoryCache {
	return MemoryCache{
		data: map[string]CacheItem{}
	}
}

// get 获取缓存
pub fn (mut c MemoryCache) get(key string) !string {
	c.mutex.@rlock()
	defer { c.mutex.runlock() }
	
	item := c.data[key] or { return error('key not found') }
	
	if item.is_expired() {
		c.delete(key)!
		return error('key expired')
	}
	
	return item.value
}

// set 设置缓存
pub fn (mut c MemoryCache) set(key string, value string, expire int) ! {
	c.mutex.@lock()
	defer { c.mutex.unlock() }
	
	expire_at := if expire > 0 {
		time.now().unix() + expire
	} else {
		i64(0)
	}
	
	c.data[key] = CacheItem{
		key: key
		value: value
		expire_at: expire_at
	}
}

// delete 删除缓存
pub fn (mut c MemoryCache) delete(key string) ! {
	c.mutex.@lock()
	defer { c.mutex.unlock() }
	
	c.data.delete(key)
}

// exists 检查缓存是否存在
pub fn (mut c MemoryCache) exists(key string) bool {
	c.mutex.@rlock()
	defer { c.mutex.runlock() }
	
	item := c.data[key] or { return false }
	
	if item.is_expired() {
		return false
	}
	
	return true
}

// clear 清空缓存
pub fn (mut c MemoryCache) clear() ! {
	c.mutex.@lock()
	defer { c.mutex.unlock() }
	
	c.data = map[string]CacheItem{}
}

// ttl 获取剩余过期时间
pub fn (mut c MemoryCache) ttl(key string) !int {
	c.mutex.@rlock()
	defer { c.mutex.runlock() }
	
	item := c.data[key] or { return error('key not found') }
	
	if item.expire_at == 0 {
		return -1  // 永不过期
	}
	
	remaining := int(item.expire_at - time.now().unix())
	if remaining <= 0 {
		return 0
	}
	
	return remaining
}

// get_or_set 获取或设置缓存
pub fn (mut c MemoryCache) get_or_set(key string, default_value string, expire int) string {
	if val := c.get(key) {
		return val
	}
	c.set(key, default_value, expire) or {}
	return default_value
}

// increment 递增
pub fn (mut c MemoryCache) increment(key string, delta int) !int {
	c.mutex.@lock()
	defer { c.mutex.unlock() }
	
	mut current := 0
	mut expire_at := i64(0)
	if item := c.data[key] {
		current = item.value.int()
		expire_at = item.expire_at
	}
	
	new_val := current + delta
	c.data[key] = CacheItem{
		key: key
		value: new_val.str()
		expire_at: expire_at
	}
	
	return new_val
}

// decrement 递减
pub fn (mut c MemoryCache) decrement(key string, delta int) !int {
	return c.increment(key, -delta)
}

// cleanup_expired 清理过期缓存
pub fn (mut c MemoryCache) cleanup_expired() {
	c.mutex.@lock()
	defer { c.mutex.unlock() }
	
	mut expired_keys := []string{}
	for key, item in c.data {
		if item.is_expired() {
			expired_keys << key
		}
	}
	
	for key in expired_keys {
		c.data.delete(key)
	}
}
