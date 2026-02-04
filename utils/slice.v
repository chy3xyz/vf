// slice.v - 切片/数组工具
module utils

import rand

// contains 判断是否包含元素
pub fn contains[T](arr []T, val T) bool {
	for item in arr {
		if item == val {
			return true
		}
	}
	return false
}

// index_of 查找元素索引
pub fn index_of[T](arr []T, val T) int {
	for i, item in arr {
		if item == val {
			return i
		}
	}
	return -1
}

// last_index_of 从后查找元素索引
pub fn last_index_of[T](arr []T, val T) int {
	for i := arr.len - 1; i >= 0; i-- {
		if arr[i] == val {
			return i
		}
	}
	return -1
}

// remove 移除元素
pub fn remove[T](mut arr []T, val T) bool {
	idx := index_of(arr, val)
	if idx >= 0 {
		arr.delete(idx)
		return true
	}
	return false
}

// remove_at 移除指定索引元素
pub fn remove_at[T](mut arr []T, idx int) bool {
	if idx >= 0 && idx < arr.len {
		arr.delete(idx)
		return true
	}
	return false
}

// filter 过滤数组
pub fn filter[T](arr []T, predicate fn (T) bool) []T {
	mut result := []T{}
	for item in arr {
		if predicate(item) {
			result << item
		}
	}
	return result
}

// map_array 映射数组
pub fn map_array[T, U](arr []T, mapper fn (T) U) []U {
	mut result := []U{}
	for item in arr {
		result << mapper(item)
	}
	return result
}

// reduce 归约数组
pub fn reduce[T, U](arr []T, initial U, reducer fn (U, T) U) U {
	mut result := initial
	for item in arr {
		result = reducer(result, item)
	}
	return result
}

// find 查找元素
pub fn find[T](arr []T, predicate fn (T) bool) ?T {
	for item in arr {
		if predicate(item) {
			return item
		}
	}
	return none
}

// find_index 查找索引
pub fn find_index[T](arr []T, predicate fn (T) bool) int {
	for i, item in arr {
		if predicate(item) {
			return i
		}
	}
	return -1
}

// any 是否有任意元素满足条件
pub fn any[T](arr []T, predicate fn (T) bool) bool {
	for item in arr {
		if predicate(item) {
			return true
		}
	}
	return false
}

// all 是否所有元素满足条件
pub fn all[T](arr []T, predicate fn (T) bool) bool {
	for item in arr {
		if !predicate(item) {
			return false
		}
	}
	return true
}

// distinct 去重
pub fn distinct[T](arr []T) []T {
	mut seen := map[string]bool{}
	mut result := []T{}
	
	for item in arr {
		key := item.str()
		if !seen[key] {
			seen[key] = true
			result << item
		}
	}
	return result
}

// reverse_array 反转数组
pub fn reverse_array[T](arr []T) []T {
	mut result := []T{}
	for i := arr.len - 1; i >= 0; i-- {
		result << arr[i]
	}
	return result
}

// reverse_in_place 原地反转
pub fn reverse_in_place[T](mut arr []T) {
	for i := 0; i < arr.len / 2; i++ {
		j := arr.len - 1 - i
		arr[i], arr[j] = arr[j], arr[i]
	}
}

// slice 切片
pub fn slice[T](arr []T, start int, end int) []T {
	mut s := start
	mut e := end
	
	if s < 0 {
		s = 0
	}
	if e > arr.len {
		e = arr.len
	}
	if s >= e {
		return []T{}
	}
	
	return arr[s..e]
}

// chunk 分块
pub fn chunk[T](arr []T, size int) [][]T {
	if size <= 0 {
		return [][]T{}
	}
	
	mut result := [][]T{}
	mut i := 0
	for i < arr.len {
		end := i + size
		if end > arr.len {
			end = arr.len
		}
		result << arr[i..end]
		i += size
	}
	return result
}

// flatten 扁平化二维数组
pub fn flatten[T](arr [][]T) []T {
	mut result := []T{}
	for sub_arr in arr {
		result << sub_arr
	}
	return result
}

// sort_by 排序
pub fn sort_by[T](mut arr []T, compare fn (T, T) int) {
	arr.sort_with_compare(compare)
}

// min 最小值
pub fn min[T](arr []T) ?T {
	if arr.len == 0 {
		return none
	}
	mut m := arr[0]
	for item in arr {
		if item < m {
			m = item
		}
	}
	return m
}

// max 最大值
pub fn max[T](arr []T) ?T {
	if arr.len == 0 {
		return none
	}
	mut m := arr[0]
	for item in arr {
		if item > m {
			m = item
		}
	}
	return m
}

// sum 求和
pub fn sum[T](arr []T) T {
	mut total := T(0)
	for item in arr {
		total += item
	}
	return total
}

// average 平均值
pub fn average[T](arr []T) f64 {
	if arr.len == 0 {
		return 0.0
	}
	return f64(sum(arr)) / f64(arr.len)
}

// shuffle 随机打乱
pub fn shuffle[T](mut arr []T) {
	for i := arr.len - 1; i > 0; i-- {
		j := rand.intn(i + 1) or { 0 }
		arr[i], arr[j] = arr[j], arr[i]
	}
}

// take 取前 n 个元素
pub fn take[T](arr []T, n int) []T {
	if n >= arr.len {
		return arr.clone()
	}
	if n <= 0 {
		return []T{}
	}
	return arr[..n]
}

// skip 跳过前 n 个元素
pub fn skip[T](arr []T, n int) []T {
	if n >= arr.len {
		return []T{}
	}
	if n <= 0 {
		return arr.clone()
	}
	return arr[n..]
}

// slice_is_empty 判断切片是否为空
pub fn slice_is_empty[T](arr []T) bool {
	return arr.len == 0
}

// slice_is_not_empty 判断切片是否非空
pub fn slice_is_not_empty[T](arr []T) bool {
	return arr.len > 0
}

