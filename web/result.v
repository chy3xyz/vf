// result.v - 统一响应结果
module web

import x.json2

// ResponseCode 响应码
pub enum ResponseCode {
	success = 0
	fail = 1
	unauthorized = 401
	forbidden = 403
	not_found = 404
	internal_error = 500
}

// Response 统一响应结构
pub struct Response {
pub:
	code    int    @[json: 'code']
	message string @[json: 'message']
	data    string @[json: 'data'; raw]
}

// new_response 创建响应
pub fn new_response(code int, message string, data string) Response {
	return Response{
		code: code
		message: message
		data: data
	}
}

// success 成功响应
pub fn success(data string) Response {
	return Response{
		code: int(ResponseCode.success)
		message: 'success'
		data: data
	}
}

// fail 失败响应
pub fn fail(message string) Response {
	return Response{
		code: int(ResponseCode.fail)
		message: message
		data: '{}'
	}
}

// fail_with_code 带错误码的响应
pub fn fail_with_code(code int, message string) Response {
	return Response{
		code: code
		message: message
		data: '{}'
	}
}

// to_json 转换为 JSON 字符串
pub fn (r Response) to_json() string {
	return json2.encode(r)
}

// PageResult 分页结果
pub struct PageResult[T] {
pub:
	list       []T
	total      int
	page       int
	page_size  int
	total_page int
}

// new_page_result 创建分页结果
pub fn new_page_result[T](list []T, total int, page int, page_size int) PageResult[T] {
	total_page := (total + page_size - 1) / page_size
	return PageResult[T]{
		list: list
		total: total
		page: page
		page_size: page_size
		total_page: total_page
	}
}

// to_json 转换为 JSON
pub fn (p PageResult[T]) to_json() string {
	return json2.encode(p)
}
