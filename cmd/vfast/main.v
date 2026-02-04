// vfast - 基于 SQL 文件为 vf 项目生成全部基础代码
module main

import cli
import os
import cmd_gen

const version = '0.1.0'
const description = 'vfast - Generate vf base code from SQL schema (all tables -> model/dao/service/controller)'

fn main() {
	mut app := cli.Command{
		name:        'vfast'
		description: description
		version:     version
		execute: fn (cmd cli.Command) ! {
			cmd.execute_help()
		}
	}
	app.add_command(cmd_gen.get_command())
	app.setup()
	app.parse(os.args)
}
