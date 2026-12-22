class_name CipherDial
extends Control
## The two rings of the cipher wheel. The outer ring stands still. Drag the inner ring round to turn it.

signal turned(steps: int)

const RADIUS := 98.0
const BRASS := Color(0.72, 0.56, 0.3)
const INK := Color(0.12, 0.08, 0.06)

var setting: int = 0:
	set(value):
		setting = value
		queue_redraw()

var _drag: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2.ONE * RADIUS * 2.0


func _gui_input(event: InputEvent) -> void:
	var press := event as InputEventMouseButton
	if press != null:
		_drag = 0.0
		accept_event()
	var motion := event as InputEventMouseMotion
	if motion == null or not (motion.button_mask & MOUSE_BUTTON_MASK_LEFT):
		return
	var middle := size / 2.0
	# The inner ring goes backwards as the letter goes forwards.
	_drag -= angle_difference((motion.position - motion.relative - middle).angle(), (motion.position - middle).angle())
	var steps := int(_drag / (TAU / 26.0))
	if steps != 0:
		_drag -= steps * TAU / 26.0
		turned.emit(steps)
	accept_event()


func _draw() -> void:
	var middle := size / 2.0
	draw_circle(middle, RADIUS, BRASS.darkened(0.35))
	draw_circle(middle, RADIUS - 3, BRASS)
	draw_circle(middle, RADIUS - 27, BRASS.darkened(0.45))
	draw_circle(middle, RADIUS - 29, Color(0.86, 0.79, 0.64))
	draw_circle(middle, 34, BRASS.darkened(0.2))
	draw_circle(middle, 30, BRASS)
	var font := ThemeDB.fallback_font
	# The window at the top: the outer A over the letter it was written as.
	draw_rect(Rect2(middle.x - 11, middle.y - RADIUS + 2, 22, 50), Color(1, 0.95, 0.75, 0.75))
	for i in range(26):
		var letter := String.chr(65 + i)
		_draw_letter(font, letter, middle, TAU * i / 26.0, RADIUS - 15, 15)
		_draw_letter(font, String.chr(65 + (i + setting) % 26), middle, TAU * i / 26.0, RADIUS - 41, 14)
	draw_rect(Rect2(middle.x - 11, middle.y - RADIUS + 2, 22, 50), Color(0.55, 0.12, 0.1), false, 2.0)


func _draw_letter(font: Font, letter: String, middle: Vector2, angle: float, radius: float, font_size: int) -> void:
	draw_set_transform(middle + Vector2.from_angle(angle - PI / 2.0) * radius, angle)
	var width := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2(-width / 2.0, font_size * 0.36), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, INK)
	draw_set_transform(Vector2.ZERO)
