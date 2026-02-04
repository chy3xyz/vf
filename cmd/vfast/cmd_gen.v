// cmd_gen.v - vfast gen：从 SQL 生成全部 model/dao/service/controller
module cmd_gen

import cli
import os
import sql_parse
import gen_templates
import utils

const default_description = 'Generate vf base code from SQL file (all tables -> model, dao, service, controller)'

// get_command 返回 gen 子命令
pub fn get_command() cli.Command {
	return cli.Command{
		name:        'gen'
		description: default_description
		usage:       '[-s sql_file] [-o output_dir] [-f]'
		execute:     execute
		flags: [
			cli.Flag{
				name:        'sql'
				abbrev:     's'
				description: 'Path to SQL file (CREATE TABLE definitions)'
				flag:       .string
			},
			cli.Flag{
				name:        'output'
				abbrev:     'o'
				description: 'Project root directory for generated files (default: current dir)'
				flag:       .string
			},
			cli.Flag{
				name:        'force'
				abbrev:     'f'
				description: 'Overwrite existing files'
				flag:       .bool
			},
		]
	}
}

fn execute(cmd cli.Command) ! {
	sql_path := cmd.flags.get_string('sql') or { '' }
	output_dir := cmd.flags.get_string('output') or { '.' }
	force := cmd.flags.get_bool('force') or { false }

	if sql_path == '' {
		return error('请指定 SQL 文件路径，例如: vfast gen -s schema.sql')
	}
	if !os.exists(sql_path) {
		return error('文件不存在: ${sql_path}')
	}
	content := os.read_file(sql_path)!
	tables := sql_parse.parse_sql_file(content)!
	if tables.len == 0 {
		return error('未在 SQL 中找到任何 CREATE TABLE 定义')
	}

	model_dir := os.join_path(output_dir, 'internal', 'model')
	dao_dir := os.join_path(output_dir, 'internal', 'dao')
	service_dir := os.join_path(output_dir, 'internal', 'service')
	controller_dir := os.join_path(output_dir, 'api', 'controller')

	for dir in [model_dir, dao_dir, service_dir, controller_dir] {
		os.mkdir_all(dir) or {}
	}

	for t in tables {
		entity := utils.table_to_entity(t.table_name)
		snake := utils.snake_case(entity)
		// 跳过非法表名
		if !utils.is_valid_name(snake) {
			continue
		}
		// model: internal/model/{entity}.v
		model_path := os.join_path(model_dir, '${snake}.v')
		if !os.exists(model_path) || force {
			os.write_file(model_path, gen_templates.get_model_template(t))!
			println('  model: ${model_path}')
		}
		// dao: internal/dao/{entity}_dao.v
		dao_path := os.join_path(dao_dir, '${snake}_dao.v')
		if !os.exists(dao_path) || force {
			os.write_file(dao_path, gen_templates.get_dao_template(t))!
			println('  dao: ${dao_path}')
		}
		// service: internal/service/{entity}.v
		service_path := os.join_path(service_dir, '${snake}.v')
		if !os.exists(service_path) || force {
			os.write_file(service_path, gen_templates.get_service_template(t))!
			println('  service: ${service_path}')
		}
		// controller: api/controller/{entity}.v
		controller_path := os.join_path(controller_dir, '${snake}.v')
		if !os.exists(controller_path) || force {
			os.write_file(controller_path, gen_templates.get_controller_template(t))!
			println('  controller: ${controller_path}')
		}
	}

	println('')
	println('✅ 已根据 ${tables.len} 张表生成基础代码，输出目录: ${output_dir}')
	println('请在 main 中注册路由并注入 database.Connection。')
}
