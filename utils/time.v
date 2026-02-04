// time.v - 时间工具
module utils

import time

// TimeFormat 时间格式
pub const date_format = 'YYYY-MM-DD'
pub const datetime_format = 'YYYY-MM-DD HH:mm:ss'
pub const time_format = 'HH:mm:ss'

// now 获取当前时间
pub fn now() time.Time {
	return time.now()
}

// today 获取今天日期
pub fn today() string {
	return time.now().format_ss()
}

// now_string 获取当前时间字符串
pub fn now_string() string {
	return time.now().format_ss()
}

// format_time 格式化时间
pub fn format_time(t time.Time, format string) string {
	return t.format_ss()
}

// parse_time 解析时间
pub fn parse_time(s string, format string) !time.Time {
	return time.parse_iso8601(s)
}

// timestamp 获取当前时间戳（秒）
pub fn timestamp() i64 {
	now := time.now()
	return now.unix()
}

// timestamp_ms 获取当前时间戳（毫秒）
pub fn timestamp_ms() i64 {
	now := time.now()
	return now.unix_milli()
}

// timestamp_micro 获取当前时间戳（微秒）
pub fn timestamp_micro() i64 {
	now := time.now()
	return i64(now.unix_micro)
}

// add_days 添加天数
pub fn add_days(t time.Time, days int) time.Time {
	return t.add_days(days)
}

// add_hours 添加小时
pub fn add_hours(t time.Time, hours int) time.Time {
	return t.add(hours * time.hour)
}

// add_minutes 添加分钟
pub fn add_minutes(t time.Time, minutes int) time.Time {
	return t.add(minutes * time.minute)
}

// add_seconds 添加秒
pub fn add_seconds(t time.Time, seconds int) time.Time {
	return t.add(seconds * time.second)
}

// start_of_day 获取一天开始
pub fn start_of_day(t time.Time) time.Time {
	return time.Time{
		year: t.year
		month: t.month
		day: t.day
		hour: 0
		minute: 0
		second: 0
	}
}

// end_of_day 获取一天结束
pub fn end_of_day(t time.Time) time.Time {
	return time.Time{
		year: t.year
		month: t.month
		day: t.day
		hour: 23
		minute: 59
		second: 59
	}
}

// start_of_month 获取月初
pub fn start_of_month(t time.Time) time.Time {
	return time.Time{
		year: t.year
		month: t.month
		day: 1
		hour: 0
		minute: 0
		second: 0
	}
}

// end_of_month 获取月末
pub fn end_of_month(t time.Time) time.Time {
	// 下个月第一天减一天
	next_month := if t.month == 12 {
		time.Time{year: t.year + 1, month: 1, day: 1}
	} else {
		time.Time{year: t.year, month: t.month + 1, day: 1}
	}
	return next_month.add_days(-1)
}

// diff_seconds 计算时间差（秒）
pub fn diff_seconds(t1 time.Time, t2 time.Time) i64 {
	return t2.unix() - t1.unix()
}

// diff_days 计算时间差（天）
pub fn diff_days(t1 time.Time, t2 time.Time) int {
	return int(diff_seconds(t1, t2) / 86400)
}

// is_same_day 判断是否同一天
pub fn is_same_day(t1 time.Time, t2 time.Time) bool {
	return t1.year == t2.year && t1.month == t2.month && t1.day == t2.day
}

// is_today 判断是否是今天
pub fn is_today(t time.Time) bool {
	return is_same_day(t, time.now())
}

// is_weekend 判断是否是周末
pub fn is_weekend(t time.Time) bool {
	// V 的 time 模块返回 day_of_week: 1=Monday, 7=Sunday
	return t.day_of_week() == 6 || t.day_of_week() == 7
}

// sleep 睡眠
pub fn sleep(seconds f64) {
	time.sleep(seconds * time.second)
}

// sleep_ms 睡眠（毫秒）
pub fn sleep_ms(milliseconds i64) {
	time.sleep(milliseconds * time.millisecond)
}

// Timer 计时器
pub struct Timer {
mut:
	start_time time.Time
	is_running bool
}

// new_timer 创建计时器
pub fn new_timer() Timer {
	return Timer{
		start_time: time.now()
		is_running: true
	}
}

// start 开始计时
pub fn (mut t Timer) start() {
	t.start_time = time.now()
	t.is_running = true
}

// stop 停止计时
pub fn (mut t Timer) stop() time.Duration {
	t.is_running = false
	return time.since(t.start_time)
}

// elapsed 获取已过去的时间
pub fn (t Timer) elapsed() time.Duration {
	return time.since(t.start_time)
}

// elapsed_ms 获取已过去的毫秒数
pub fn (t Timer) elapsed_ms() i64 {
	return t.elapsed().milliseconds()
}

// Ticker 定时器
pub struct Ticker {
mut:
	interval time.Duration
	running  bool
}

// new_ticker 创建定时器
pub fn new_ticker(interval time.Duration) Ticker {
	return Ticker{
		interval: interval
		running: false
	}
}

// start 启动定时器
pub fn (mut t Ticker) start(callback fn ()) {
	t.running = true
	for t.running {
		callback()
		time.sleep(t.interval)
	}
}

// stop 停止定时器
pub fn (mut t Ticker) stop() {
	t.running = false
}

// format_duration 格式化持续时间
pub fn format_duration(d time.Duration) string {
	seconds := int(d.seconds())
	hours := seconds / 3600
	minutes := (seconds % 3600) / 60
	secs := seconds % 60
	
	if hours > 0 {
		return '${hours}h ${minutes}m ${secs}s'
	} else if minutes > 0 {
		return '${minutes}m ${secs}s'
	} else {
		return '${secs}s'
	}
}
