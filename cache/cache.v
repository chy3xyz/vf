// cache.v - 缓存接口
module cache

// Cache 缓存接口
pub interface Cache {
	get(key string) !string
	set(key string, value string, expire int) !
	delete(key string) !
	exists(key string) bool
	clear() !
	ttl(key string) !int
}

// CacheItem 缓存项
pub struct CacheItem {
pub:
	key       string
	value     string
	expire_at i64  // 过期时间戳，0 表示永不过期
}

// is_expired 检查是否过期
pub fn (item CacheItem) is_expired() bool {
	if item.expire_at == 0 {
		return false
	}
	// 在实际实现中使用 time.now().unix
	return false
}

// new_item 创建缓存项
pub fn new_item(key string, value string, expire_seconds int) CacheItem {
	expire_at := if expire_seconds > 0 {
		0 // time.now().unix + expire_seconds
	} else {
		0
	}
	return CacheItem{
		key: key
		value: value
		expire_at: expire_at
	}
}
