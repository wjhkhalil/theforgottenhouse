class_name ClockworkToys
extends Node2D
## Wind-up toys that wander up and down the floor, each with a hidden object on its back.
## Click a toy to catch it: while it is held, its object can be taken. After a few seconds
## it wriggles free. Only one toy can be held at a time. A toy with nothing left to carry runs down.
## Put this node BEFORE HiddenObjects in the scene, so the objects sit on top of the toys.

signal notice(title: String, message: String, wrong_sound: bool)

## One entry per toy in every list. Kinds: mouse, duck, elephant, drummer, clown, engine.
@export var kinds: PackedStringArray = PackedStringArray()
@export var path_starts: PackedVector2Array = PackedVector2Array()
@export var path_ends: PackedVector2Array = PackedVector2Array()
@export var speeds: PackedFloat32Array = PackedFloat32Array()
@export var cargo: Array[NodePath] = []
## Final art, facing right, one per toy. Leave empty to use the drawings.
@export var textures: Array[Texture2D] = []
@export var texture_scale: float = 1.0

@export var hold_seconds: float = 4.0
## How high above the floor each toy carries its object.
@export var cargo_heights: PackedFloat32Array = PackedFloat32Array()
## How far in front of its middle each toy carries its object (less than 0: behind). Leave empty for the middle.
@export var cargo_shifts: PackedFloat32Array = PackedFloat32Array()
@export var click_size: Vector2 = Vector2(92, 88)

var held: int = -1

var _hold_left: float = 0.0
var _active: bool = false
var _frozen: bool = false
var _time: float = 0.0
var _positions: PackedVector2Array = PackedVector2Array()
var _directions: PackedFloat32Array = PackedFloat32Array()
var _objects: Array[HiddenObject] = []
var _areas: Array[Area2D] = []


func _ready() -> void:
	add_to_group("room_effects")
	for i in range(kinds.size()):
		var item := get_node(cargo[i]) as HiddenObject
		_objects.append(item)
		_positions.append(path_starts[i].lerp(path_ends[i], fposmod(0.35 + i * 0.27, 1.0)))
		_directions.append(1.0 if i % 2 == 0 else -1.0)
		# Hints point at the middle of the toy's path.
		var anchor := Node2D.new()
		anchor.position = (path_starts[i] + path_ends[i]) / 2.0 - Vector2(0, cargo_heights[i])
		add_child(anchor)
		item.hint_anchor = anchor
		item.hint_at_anchor = true
		_areas.append(_make_area(i))
	_place.call_deferred()


func start_effect() -> void:
	_active = true


func fade_out() -> void:
	_active = false


func get_toy_count() -> int:
	return kinds.size()


func get_toy_position(index: int) -> Vector2:
	return to_global(_positions[index] + Vector2(0, -24))


func has_run_down(index: int) -> bool:
	return _objects[index].is_collected


## For the tests: stop all the walking (a held toy still wriggles free).
func freeze(enabled: bool) -> void:
	_frozen = enabled


func catch_toy(index: int) -> void:
	held = index
	_hold_left = hold_seconds
	AudioManager.play_sfx("toy_catch")
	notice.emit("Got it!", "Quick, take what the %s is carrying. It is wriggling." % kinds[index], false)
	_place()


func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	if held >= 0:
		_hold_left -= delta
		if _hold_left <= 0.0 or has_run_down(held):
			held = -1
	for i in range(kinds.size()):
		if i == held or has_run_down(i) or _frozen:
			continue
		_positions[i].x += _directions[i] * speeds[i] * delta
		if _positions[i].x >= path_ends[i].x:
			_directions[i] = -1.0
		elif _positions[i].x <= path_starts[i].x:
			_directions[i] = 1.0
	_place()


func _place() -> void:
	for i in range(kinds.size()):
		_areas[i].position = _positions[i] + Vector2(0, 8 - _click_height(i) / 2.0)
		var item := _objects[i]
		if item.is_collected:
			continue
		var shake := Vector2(sin(_time * 38.0) * 1.5, 0) if i == held else Vector2(0, -absf(sin(_time * 7.0 + i)) * 2.0)
		item.global_position = to_global(_positions[i] + Vector2(_cargo_shift(i), -cargo_heights[i]) + shake)
		item.set_reachable(i == held)
	queue_redraw()


func _cargo_shift(index: int) -> float:
	return cargo_shifts[index] * _directions[index] if index < cargo_shifts.size() else 0.0


## Tall enough to catch a toy by the object it carries.
func _click_height(index: int) -> float:
	return maxf(click_size.y, cargo_heights[index] + 28.0)


func _make_area(index: int) -> Area2D:
	var area := Area2D.new()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(click_size.x, _click_height(index))
	collision.shape = shape
	area.add_child(collision)
	add_child(area)
	area.input_event.connect(_on_toy_clicked.bind(index))
	return area


func _on_toy_clicked(_viewport: Node, event: InputEvent, _shape_index: int, index: int) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused or not _active:
		return
	if has_run_down(index):
		notice.emit("Run down", "The %s has nothing left to carry." % kinds[index], false)
	elif index != held:
		catch_toy(index)


func _draw() -> void:
	for i in range(kinds.size()):
		var down := has_run_down(i)
		var step := 0.0 if down or i == held else sin(_time * 7.0 + i)
		var at := _positions[i] - Vector2(0, absf(step) * 2.0)
		draw_set_transform(_positions[i], 0.0, Vector2(1.0, 0.16))
		draw_circle(Vector2.ZERO, 38, Color(0, 0, 0, 0.35))
		var tilt := 0.12 * _directions[i] if down else step * 0.04
		draw_set_transform(at, tilt, Vector2(_directions[i], 1.0))
		if i < textures.size() and textures[i] != null:
			var size := textures[i].get_size() * texture_scale
			draw_texture_rect(textures[i], Rect2(-Vector2(size.x / 2.0, size.y), size), false)
		else:
			_draw_toy(kinds[i], step)
			_draw_winder(0.0 if down else _time * (9.0 if i == held else 3.0))
		if i == held:
			draw_arc(Vector2(0, -36), 52, -PI / 2.0, -PI / 2.0 + TAU * _hold_left / hold_seconds, 40, Color(1.0, 0.85, 0.5, 0.8), 3.0, true)
	draw_set_transform(Vector2.ZERO)


## The key in the toy's side goes round as it walks.
func _draw_winder(angle: float) -> void:
	var width := cos(angle) * 9.0
	draw_line(Vector2(-28, -18), Vector2(-40, -18), Color(0.55, 0.42, 0.2), 3.0)
	draw_line(Vector2(-41, -18 - width), Vector2(-41, -18 + width), Color(0.82, 0.64, 0.32), 6.0)


func _draw_toy(kind: String, step: float) -> void:
	var dark := Color(0.12, 0.1, 0.12)
	match kind:
		"mouse":
			var grey := Color(0.56, 0.55, 0.6)
			draw_polyline(PackedVector2Array([Vector2(-28, -8), Vector2(-44, -4), Vector2(-54, -12)]), Color(0.75, 0.5, 0.5), 2.5, true)
			_oval(Vector2(-2, -15), Vector2(30, 15), grey)
			_shape([18, -26, 44, -9, 20, -2], grey)
			draw_circle(Vector2(16, -28), 8, grey.lightened(0.15))
			draw_circle(Vector2(16, -28), 4.5, Color(0.8, 0.55, 0.55))
			draw_circle(Vector2(30, -14), 2.2, dark)
			draw_circle(Vector2(44, -9), 2.8, Color(0.75, 0.35, 0.38))
			_wheels([-14, 14], 5)
		"duck":
			var yellow := Color(0.88, 0.7, 0.26)
			_oval(Vector2(-3, -20), Vector2(29, 16), yellow)
			_shape([-28, -24, -44, -36, -24, -12], yellow.darkened(0.12))
			draw_line(Vector2(18, -26), Vector2(24, -42), yellow, 12.0)
			draw_circle(Vector2(26, -44), 10, yellow)
			_shape([34, -48, 48, -42, 34, -39], Color(0.85, 0.42, 0.16))
			draw_circle(Vector2(29, -46), 2.0, dark)
			_oval(Vector2(-6, -19), Vector2(15, 8), yellow.darkened(0.2))
			for foot: float in [-8, 10]:
				draw_line(Vector2(foot, -6), Vector2(foot + step * 5 * signf(foot), 0), Color(0.85, 0.42, 0.16), 5.0)
		"elephant":
			var hide := Color(0.42, 0.5, 0.6)
			for leg: float in [-22, -8, 8, 20]:
				draw_line(Vector2(leg, -20), Vector2(leg + step * 3 * signf(leg), -1), hide.darkened(0.18), 11.0)
			_oval(Vector2(-2, -29), Vector2(31, 18), hide)
			draw_rect(Rect2(-18, -47, 30, 18), Color(0.68, 0.2, 0.2))
			draw_rect(Rect2(-18, -31, 30, 3), Color(0.85, 0.68, 0.35))
			draw_circle(Vector2(30, -36), 14, hide)
			draw_polyline(PackedVector2Array([Vector2(40, -32), Vector2(47, -20), Vector2(45, -8), Vector2(51, -5)]), hide, 7.0, true)
			_oval(Vector2(22, -35), Vector2(8, 12), hide.darkened(0.15))
			draw_circle(Vector2(36, -39), 2.0, dark)
		"drummer":
			var red := Color(0.68, 0.17, 0.16)
			for leg: float in [-7, 7]:
				draw_line(Vector2(leg, -22), Vector2(leg + step * 5 * signf(leg), -1), Color(0.16, 0.2, 0.36), 9.0)
			draw_rect(Rect2(-14, -44, 28, 24), red)
			draw_line(Vector2(-13, -43), Vector2(13, -22), Color(0.88, 0.86, 0.8), 3.0)
			draw_rect(Rect2(10, -36, 24, 18), Color(0.85, 0.66, 0.3))
			draw_rect(Rect2(10, -38, 24, 4), Color(0.9, 0.88, 0.8))
			draw_line(Vector2(8, -40), Vector2(24, -42 - step * 6), Color(0.6, 0.42, 0.26), 3.0)
			draw_circle(Vector2(0, -50), 8, Color(0.88, 0.7, 0.56))
			draw_rect(Rect2(-9, -58, 18, 6), dark)
		"clown":
			draw_line(Vector2(-22, -10), Vector2(6, -22), Color(0.3, 0.45, 0.65), 4.0)
			draw_line(Vector2(6, -22), Vector2(20, -12), Color(0.3, 0.45, 0.65), 4.0)
			_shape([-12, -20, 8, -20, 6, -44, -10, -44], Color(0.82, 0.8, 0.72))
			for spot: Vector2 in [Vector2(-5, -38), Vector2(2, -30), Vector2(-6, -25)]:
				draw_circle(spot, 2.8, Color(0.7, 0.24, 0.35))
			draw_line(Vector2(2, -38), Vector2(20, -30), Color(0.82, 0.8, 0.72), 5.0)
			draw_circle(Vector2(-1, -50), 8, Color(0.93, 0.86, 0.8))
			for hair: float in [-9, 7]:
				draw_circle(Vector2(hair, -52), 4.5, Color(0.82, 0.4, 0.16))
			draw_circle(Vector2(5, -49), 2.5, Color(0.8, 0.15, 0.15))
			_wheels([-24], 8)
			_wheels([20], 13)
		_:
			var green := Color(0.2, 0.42, 0.34)
			draw_rect(Rect2(-34, -16, 70, 8), dark)
			draw_rect(Rect2(-6, -36, 40, 21), green)
			draw_rect(Rect2(-32, -48, 26, 33), green.lightened(0.1))
			draw_rect(Rect2(-27, -43, 15, 12), Color(0.9, 0.75, 0.45))
			draw_rect(Rect2(20, -50, 9, 15), dark)
			draw_circle(Vector2(8, -36), 6, Color(0.82, 0.64, 0.32))
			_shape([36, -16, 46, -6, 34, -6], Color(0.7, 0.2, 0.18))
			_wheels([-20, 4, 24], 8)


func _wheels(xs: Array, radius: float) -> void:
	for x: float in xs:
		draw_circle(Vector2(x, -radius), radius, Color(0.55, 0.16, 0.14))
		draw_circle(Vector2(x, -radius), radius * 0.4, Color(0.85, 0.68, 0.35))


func _oval(center: Vector2, radius: Vector2, color: Color) -> void:
	PlaceholderArt.draw_ellipse(self, center, radius.x, radius.y, color)


func _shape(numbers: Array, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(0, numbers.size(), 2):
		points.append(Vector2(numbers[i], numbers[i + 1]))
	draw_colored_polygon(points, color)
