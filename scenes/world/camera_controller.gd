
extends Camera2D

@export var move_speed: float = 500.0
@export var zoom_step: float = 0.1
@export var max_zoom: float = 2.0

var min_zoom: float
var is_dragging := false

func _ready() -> void:
	limit_enabled = true

	var map_width := limit_right - limit_left
	var map_height := limit_bottom - limit_top
	var viewport_size := get_viewport_rect().size

	min_zoom = maxf(
		viewport_size.x / map_width,
		viewport_size.y / map_height
	)

	zoom = Vector2.ONE * min_zoom
	global_position = clamp_camera_position(global_position)

func _process(delta: float) -> void:
	var direction := Input.get_vector(
		"camera_left",
		"camera_right",
		"camera_up",
		"camera_down"
	)

	global_position += direction * move_speed * delta / zoom.x
	global_position = clamp_camera_position(global_position)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			is_dragging = event.pressed

		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom_level(zoom.x + zoom_step)

		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom_level(zoom.x - zoom_step)

	elif event is InputEventMouseMotion and is_dragging:
		global_position -= event.relative / zoom
		global_position = clamp_camera_position(global_position)

func set_zoom_level(value: float) -> void:
	var new_zoom := clampf(value, min_zoom, max_zoom)
	zoom = Vector2.ONE * new_zoom
	global_position = clamp_camera_position(global_position)

func clamp_camera_position(pos: Vector2) -> Vector2:
	var half_viewport := get_viewport_rect().size / (2.0 * zoom)

	pos.x = clampf(
		pos.x,
		limit_left + half_viewport.x,
		limit_right - half_viewport.x
	)
	pos.y = clampf(
		pos.y,
		limit_top + half_viewport.y,
		limit_bottom - half_viewport.y
	)

	return pos
