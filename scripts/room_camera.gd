class_name RoomCamera
extends Camera2D


















@export var room_size: Vector2 = Vector2(1280, 720)

@export var scroll_speed: float = 650.0

@export var wheel_step: float = 90.0

@export var edge_size: float = 44.0

@export var max_zoom: float = 2.5

@export var zoom_step: float = 1.25


@export var one_finger_pan: bool = true


var scroll_enabled: bool = true

const HUD_BAR_HEIGHT: = 56.0
const ZOOM_BUTTON_SIZE: = 64.0

var _focus_tween: Tween
var _zoom_buttons: Control
var _zoom_in_button: Button
var _zoom_out_button: Button

var _touches: Dictionary = {}

var _pinch_distance: float = 0.0
var _dragging_with_mouse: bool = false


func _ready() -> void :
	anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	limit_left = 0
	limit_top = 0
	limit_right = int(room_size.x)
	limit_bottom = int(room_size.y)
	make_current()
	_build_zoom_buttons()


	if ScreenSettings.is_phone():
		edge_size = 0.0
	set_zoom_level(get_min_zoom())







func get_min_zoom() -> float:
	var screen: = get_viewport_rect().size
	return maxf(1.0, maxf(screen.x / room_size.x, screen.y / room_size.y))


func get_zoom_level() -> float:
	return zoom.x




func set_zoom_level(level: float, screen_point: Vector2 = Vector2(-1, -1)) -> void :
	var screen: = get_viewport_rect().size
	if screen_point.x < 0.0:
		screen_point = screen / 2.0
	var room_point: = position + screen_point / zoom.x
	var new_level: = clampf(level, get_min_zoom(), maxf(max_zoom, get_min_zoom()))
	zoom = Vector2(new_level, new_level)
	_move_to(room_point - screen_point / new_level)
	_update_zoom_buttons()


func zoom_in(screen_point: Vector2 = Vector2(-1, -1)) -> void :
	set_zoom_level(get_zoom_level() * zoom_step, screen_point)


func zoom_out(screen_point: Vector2 = Vector2(-1, -1)) -> void :
	set_zoom_level(get_zoom_level() / zoom_step, screen_point)







func get_view_size() -> Vector2:
	return get_viewport_rect().size / zoom.x



func get_max_scroll() -> float:
	return maxf(room_size.y - get_view_size().y, 0.0)



func get_max_scroll_x() -> float:
	return maxf(room_size.x - get_view_size().x, 0.0)



func _is_wide_room() -> bool:
	return room_size.x > get_viewport_rect().size.x + 1.0


func scroll_by(amount: float) -> void :
	pan_by(Vector2(0.0, amount))



func pan_by(amount: Vector2) -> void :
	if _focus_tween != null:
		_focus_tween.kill()
	_move_to(position + amount)


func _move_to(top_left: Vector2) -> void :
	position = Vector2(clampf(top_left.x, 0.0, get_max_scroll_x()), clampf(top_left.y, 0.0, get_max_scroll()))



func focus_on(world_position: Vector2, instant: bool = false) -> void :
	var view: = get_view_size()
	var target: = Vector2(clampf(world_position.x - view.x / 2.0, 0.0, get_max_scroll_x()), 
		clampf(world_position.y - view.y / 2.0, 0.0, get_max_scroll()))
	if _focus_tween != null:
		_focus_tween.kill()
	if instant:
		position = target
		return
	_focus_tween = create_tween()
	_focus_tween.tween_property(self, "position", target, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _process(delta: float) -> void :
	_zoom_buttons.visible = scroll_enabled and not get_tree().paused
	if not scroll_enabled:
		return
	var direction: = Vector2.ZERO
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		direction.y += 1.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction.x += 1.0
	var screen: = get_viewport_rect()
	var mouse: = get_viewport().get_mouse_position()
	if edge_size > 0.0 and screen.has_point(mouse) and get_window().has_focus():
		if mouse.y > HUD_BAR_HEIGHT and mouse.y < HUD_BAR_HEIGHT + edge_size:
			direction.y -= 1.0
		elif mouse.y > screen.size.y - edge_size:
			direction.y += 1.0


		if _is_wide_room() and mouse.y > HUD_BAR_HEIGHT + edge_size and mouse.y < screen.size.y - 170.0:
			if mouse.x < edge_size:
				direction.x -= 1.0
			elif mouse.x > screen.size.x - edge_size:
				direction.x += 1.0
	if direction != Vector2.ZERO:
		pan_by(direction * scroll_speed * delta / zoom.x)


func _unhandled_input(event: InputEvent) -> void :
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_handle_touch(event)
		return
	if not scroll_enabled:
		return
	var button: = event as InputEventMouseButton
	if button != null:
		_handle_mouse_button(button)
		return
	var motion: = event as InputEventMouseMotion
	if motion != null and _dragging_with_mouse:
		pan_by( - motion.relative / zoom.x)


func _handle_mouse_button(button: InputEventMouseButton) -> void :
	if button.button_index == MOUSE_BUTTON_RIGHT or button.button_index == MOUSE_BUTTON_MIDDLE:
		_dragging_with_mouse = button.pressed
		return
	if not button.pressed:
		return
	var up: = button.button_index == MOUSE_BUTTON_WHEEL_UP
	var down: = button.button_index == MOUSE_BUTTON_WHEEL_DOWN
	if not up and not down:
		return
	var step: = ( - wheel_step if up else wheel_step) / zoom.x
	if button.ctrl_pressed:
		if up:
			zoom_in(button.position)
		else:
			zoom_out(button.position)
	elif button.shift_pressed or get_max_scroll() <= 0.0:

		pan_by(Vector2(step, 0.0))
	else:
		scroll_by(step)



func _handle_touch(event: InputEvent) -> void :
	var touch: = event as InputEventScreenTouch
	if touch != null:
		if touch.pressed:
			_touches[touch.index] = touch.position
		else:
			_touches.erase(touch.index)
		_pinch_distance = _get_pinch_distance()
		return
	var drag: = event as InputEventScreenDrag
	if not _touches.has(drag.index):
		_touches[drag.index] = drag.position
	if not scroll_enabled:
		_touches[drag.index] = drag.position
		return
	if _touches.size() >= 2:

		pan_by( - drag.relative / 2.0 / zoom.x)
		_touches[drag.index] = drag.position

		var distance: = _get_pinch_distance()
		if _pinch_distance > 0.0 and distance > 0.0:
			set_zoom_level(get_zoom_level() * distance / _pinch_distance, _get_pinch_center())
		_pinch_distance = distance
	else:
		_touches[drag.index] = drag.position
		if one_finger_pan:
			pan_by( - drag.relative / zoom.x)


func _get_pinch_distance() -> float:
	if _touches.size() < 2:
		return 0.0
	var points: Array = _touches.values()
	return (points[0] as Vector2).distance_to(points[1] as Vector2)


func _get_pinch_center() -> Vector2:
	var points: Array = _touches.values()
	return ((points[0] as Vector2) + (points[1] as Vector2)) / 2.0



func _build_zoom_buttons() -> void :
	var layer: = CanvasLayer.new()
	layer.layer = 1
	add_child(layer)
	_zoom_buttons = VBoxContainer.new()
	_zoom_buttons.name = "ZoomButtons"
	_zoom_buttons.add_theme_constant_override("separation", 8)
	layer.add_child(_zoom_buttons)
	_zoom_in_button = _make_zoom_button("+", "Zoom in (Ctrl + mouse wheel, or pinch on a phone)")
	_zoom_in_button.pressed.connect(zoom_in)
	_zoom_out_button = _make_zoom_button("–", "Zoom out")
	_zoom_out_button.pressed.connect(zoom_out)
	var screen: = get_viewport_rect().size
	_zoom_buttons.position = Vector2(14, screen.y - 14 - ZOOM_BUTTON_SIZE * 2 - 8)


func _make_zoom_button(text: String, tooltip: String) -> Button:
	var button: = Button.new()
	button.text = text
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(ZOOM_BUTTON_SIZE, ZOOM_BUTTON_SIZE)
	button.add_theme_font_size_override("font_size", 34)
	button.focus_mode = Control.FOCUS_NONE
	_zoom_buttons.add_child(button)
	return button


func _update_zoom_buttons() -> void :
	if _zoom_in_button == null:
		return
	_zoom_in_button.disabled = get_zoom_level() >= maxf(max_zoom, get_min_zoom()) - 0.001
	_zoom_out_button.disabled = get_zoom_level() <= get_min_zoom() + 0.001
