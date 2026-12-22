class_name DialFace
extends Control
## The round face of the dial lock. The number under the red mark at the top is the one it points at.

signal turned(steps: int)

const RADIUS := 104.0
const NUMBERS := 40

var number: int = 0:
	set(value):
		number = value
		queue_redraw()

var _drag: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(RADIUS * 2.0, RADIUS * 2.0 + 14.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_drag = 0.0
		accept_event()
	var motion := event as InputEventMouseMotion
	if motion == null or not (motion.button_mask & MOUSE_BUTTON_MASK_LEFT):
		return
	var middle := _middle()
	# Numbers run clockwise, so turning the face to the left brings up higher ones.
	_drag -= angle_difference((motion.position - motion.relative - middle).angle(), (motion.position - middle).angle())
	var steps := int(_drag / (TAU / NUMBERS))
	if steps != 0:
		_drag -= steps * TAU / NUMBERS
		turned.emit(steps)
	accept_event()


func _middle() -> Vector2:
	return Vector2(size.x / 2.0, size.y - RADIUS)


func _draw() -> void:
	var middle := _middle()
	var steel := Color(0.5, 0.52, 0.56)
	draw_circle(middle, RADIUS, steel.darkened(0.55))
	draw_circle(middle, RADIUS - 4, Color(0.08, 0.08, 0.1))
	var font := ThemeDB.fallback_font
	for i in range(NUMBERS):
		var angle := TAU * (i - number) / NUMBERS
		var way := Vector2.from_angle(angle - PI / 2.0)
		var major := i % 5 == 0
		draw_line(middle + way * (RADIUS - 8), middle + way * (RADIUS - (22 if major else 15)), Color(0.9, 0.87, 0.78), 2.5 if major else 1.2, true)
		if major:
			var text := str(i)
			var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			draw_set_transform(middle + way * (RADIUS - 35), angle)
			draw_string(font, Vector2(-width / 2.0, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.9, 0.87, 0.78))
			draw_set_transform(Vector2.ZERO)
	draw_circle(middle, 45, steel.darkened(0.3))
	for grip in range(18):
		draw_line(middle + Vector2.from_angle(TAU * (grip - number * 0.45) / 18.0) * 38, middle + Vector2.from_angle(TAU * (grip - number * 0.45) / 18.0) * 45, steel.darkened(0.6), 3.0)
	draw_circle(middle, 36, steel)
	var big := str(number)
	var big_width := font.get_string_size(big, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	draw_string(font, middle + Vector2(-big_width / 2.0, 11), big, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.1, 0.1, 0.12))
	draw_colored_polygon(PackedVector2Array([middle + Vector2(-9, -RADIUS - 13), middle + Vector2(9, -RADIUS - 13), middle + Vector2(0, -RADIUS + 5)]), Color(0.8, 0.18, 0.14))
