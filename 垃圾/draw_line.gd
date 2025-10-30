# InfiniteGrid.gd - 修正版
extends Node2D

@export_category("Grid")
@export_range(1, 1024, 1)
@export var cell_size: float = 64.0
@export var minor_lines: int = 4
@export var major_every: int = 4

@export var minor_line_width: float = 1.0
@export var major_line_width: float = 2.0

@export var minor_color: Color = Color(0.5, 0.5, 0.5, 0.25)
@export var major_color: Color = Color(0.7, 0.7, 0.7, 0.5)

@export var show_coordinates: bool = true
@export var coord_font: Font
@export var coord_font_size: int = 12
@export var coord_offset: Vector2 = Vector2(4, 4)

@export var hide_minor_at_zoom_above: float = 2.0
@export var hide_labels_at_zoom_above: float = 3.5

var _last_cam_pos: Vector2 = Vector2.INF
var _last_cam_zoom: Vector2 = Vector2.INF

func _ready():
	set_process(true)
	update()

func _process(_delta):
	var cam := _get_camera()
	if cam == null:
		return
	var cam_pos = cam.global_position
	var cam_zoom = cam.zoom
	if cam_pos != _last_cam_pos or cam_zoom != _last_cam_zoom:
		_last_cam_pos = cam_pos
		_last_cam_zoom = cam_zoom
		update()

func _draw():
	var cam := _get_camera()
	if cam == null:
		return

	var screen_size: Vector2 = get_viewport_rect().size
	var half_screen_world = (screen_size * 0.5) * cam.zoom
	var top_left = cam.global_position - half_screen_world
	var bottom_right = cam.global_position + half_screen_world

	var step = cell_size / max(1, minor_lines)
	if step <= 0.0:
		return

	var start_x_index = floor(top_left.x / step)
	var end_x_index = ceil(bottom_right.x / step)
	var start_y_index = floor(top_left.y / step)
	var end_y_index = ceil(bottom_right.y / step)

	var hide_minor = cam.zoom.x > hide_minor_at_zoom_above
	var hide_labels = cam.zoom.x > hide_labels_at_zoom_above

	# —— 正确的 GDScript 循环写法：使用 range(start, end)
	for xi in range(int(start_x_index), int(end_x_index) + 1):
		var x = xi * step
		var is_major = ((xi % (minor_lines * major_every)) == 0)
		if is_major:
			draw_line(to_local(Vector2(x, top_left.y)), to_local(Vector2(x, bottom_right.y)), major_color, major_line_width)
		else:
			if not hide_minor:
				draw_line(to_local(Vector2(x, top_left.y)), to_local(Vector2(x, bottom_right.y)), minor_color, minor_line_width)

	for yi in range(int(start_y_index), int(end_y_index) + 1):
		var y = yi * step
		var is_major = ((yi % (minor_lines * major_every)) == 0)
		if is_major:
			draw_line(to_local(Vector2(top_left.x, y)), to_local(Vector2(bottom_right.x, y)), major_color, major_line_width)
		else:
			if not hide_minor:
				draw_line(to_local(Vector2(top_left.x, y)), to_local(Vector2(bottom_right.x, y)), minor_color, minor_line_width)

	if show_coordinates and not hide_labels and coord_font != null:
		var font = coord_font
		# 减少绘制数量：只绘制主格交点
		var step_major_count = minor_lines * major_every
		for yi in range(int(start_y_index), int(end_y_index) + 1):
			if (yi % step_major_count) != 0:
				continue
			for xi in range(int(start_x_index), int(end_x_index) + 1):
				if (xi % step_major_count) != 0:
					continue
				var world_pos = Vector2(xi * step, yi * step)
				var label = str(int(world_pos.x)) + "," + str(int(world_pos.y))
				var local_pos = to_local(world_pos) + coord_offset
				draw_string(font, local_pos, label)

func world_to_cell(world_pos: Vector2) -> Vector2:
	var step = cell_size / max(1, minor_lines)
	var xi = round(world_pos.x / step)
	var yi = round(world_pos.y / step)
	return Vector2(xi * step, yi * step)

func world_to_cell_index(world_pos: Vector2) -> Vector2i:
	var step = cell_size / max(1, minor_lines)
	var xi = int(round(world_pos.x / step))
	var yi = int(round(world_pos.y / step))
	return Vector2i(xi, yi)

func _get_camera():
	return get_viewport().get_camera_2d()
