extends Camera3D
class_name StrategyCamera

@export var target_height: float = 30.0
@export var min_height: float = 13.0
@export var max_height: float = 48.0
@export var move_speed: float = 0.035
@export var world_limit: float = 42.0
@export var smoothing: float = 9.0

var _target := Vector3.ZERO
var _yaw := 0.0
var _last_two_finger_midpoint := Vector2.ZERO
var _last_two_finger_angle := 0.0
var _desired_height := 30.0
var _touches: Dictionary = {}
var _last_pinch_distance := 0.0
var _drag_origin := Vector2.ZERO
var _dragging := false
var _press_position := Vector2.ZERO
var _press_time := 0.0
var _last_tap := Vector2(-1000, -1000)
var _rotation_drag := false

signal ground_tapped(screen_position: Vector2)

func _ready() -> void:
	_desired_height = target_height
	_target = Vector3.ZERO
	_apply_camera_pose()

func _process(delta: float) -> void:
	var desired_position := _camera_position()
	global_position = global_position.lerp(desired_position, 1.0 - exp(-smoothing * delta))
	look_at(Vector3(_target.x, 0.0, _target.z), Vector3.UP)

func _camera_position() -> Vector3:
	var distance := _desired_height * 1.12
	return _target + Vector3(sin(_yaw) * distance, _desired_height, cos(_yaw) * distance)

func _apply_camera_pose() -> void:
	global_position = _camera_position()
	look_at(Vector3(_target.x, 0.0, _target.z), Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touches[event.index] = event.position
			if _touches.size() == 1:
				_press_position = event.position
				_drag_origin = event.position
				_press_time = Time.get_ticks_msec() / 1000.0
				_dragging = false
			elif _touches.size() == 2:
				_last_pinch_distance = _touch_distance()
				_last_two_finger_midpoint = _touch_midpoint()
				_last_two_finger_angle = _touch_angle()
				_dragging = true
		else:
			if _touches.has(event.index):
				_touches.erase(event.index)
			if _touches.is_empty():
				var duration := Time.get_ticks_msec() / 1000.0 - _press_time
				if not _dragging and duration < 0.35 and _press_position.distance_to(event.position) < 18.0:
					ground_tapped.emit(event.position)
				_dragging = false
				_last_pinch_distance = 0.0
	elif event is InputEventScreenDrag:
		if _touches.has(event.index):
			_touches[event.index] = event.position
		if _touches.size() == 1:
			var drag_delta: Vector2 = event.relative
			if drag_delta.length() > 1.0:
				_dragging = true
				_pan(drag_delta)
		elif _touches.size() >= 2:
			var distance := _touch_distance()
			var midpoint := _touch_midpoint()
			var angle := _touch_angle()
			if _last_pinch_distance > 0.0:
				_desired_height = clampf(_desired_height * (_last_pinch_distance / maxf(distance, 1.0)), min_height, max_height)
			_pan(midpoint - _last_two_finger_midpoint)
			_yaw += wrapf(angle - _last_two_finger_angle, -PI, PI)
			_last_pinch_distance = distance
			_last_two_finger_midpoint = midpoint
			_last_two_finger_angle = angle
			_dragging = true
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press_position = event.position
				_drag_origin = event.position
				_press_time = Time.get_ticks_msec() / 1000.0
				_dragging = false
			else:
				if not _dragging and _press_position.distance_to(event.position) < 8.0:
					ground_tapped.emit(event.position)
				_dragging = false
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_desired_height = clampf(_desired_height * 0.9, min_height, max_height)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_desired_height = clampf(_desired_height * 1.1, min_height, max_height)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if event.relative.length() > 1.0:
			_dragging = true
			_pan(event.relative)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Q:
			_yaw += 0.12
		elif event.keycode == KEY_E:
			_yaw -= 0.12

func _pan(screen_delta: Vector2) -> void:
	var scale := _desired_height * move_speed
	var right := global_transform.basis.x
	var forward := global_transform.basis.z
	_target -= right * screen_delta.x * scale
	_target -= forward * screen_delta.y * scale
	_target.y = 0.0
	_target.x = clampf(_target.x, -world_limit, world_limit)
	_target.z = clampf(_target.z, -world_limit, world_limit)

func _touch_distance() -> float:
	var keys := _touches.keys()
	if keys.size() < 2:
		return 0.0
	return Vector2(_touches[keys[0]]).distance_to(Vector2(_touches[keys[1]]))

func _touch_midpoint() -> Vector2:
	var keys := _touches.keys()
	if keys.size() < 2:
		return Vector2.ZERO
	return (Vector2(_touches[keys[0]]) + Vector2(_touches[keys[1]])) * 0.5

func _touch_angle() -> float:
	var keys := _touches.keys()
	if keys.size() < 2:
		return 0.0
	return (Vector2(_touches[keys[1]]) - Vector2(_touches[keys[0]])).angle()

func select_zoom(value: float) -> void:
	_desired_height = clampf(value, min_height, max_height)
