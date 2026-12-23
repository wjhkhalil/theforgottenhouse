class_name DustSheets
extends Node2D
## Dust sheets over parts of the room. Click one to pull it off: whatever is under it can then be
## reached, but only when the dust it throws up has settled. Pull off too many in a short time and
## the dust fills the whole room for a while.
## Put this node AFTER HiddenObjects in the scene, so the sheets lie on top.
## Coming back to a saved room, a sheet stays off once anything under it was found or opened.

signal notice(title: String, message: String, wrong_sound: bool)

@export var sheets: Array[Rect2] = []
## Final art, one per sheet, stretched over the sheet's rectangle. Leave empty to use the drawing.
@export var textures: Array[Texture2D] = []
@export var room_size: Vector2 = Vector2(2560, 720)
@export var dust_seconds: float = 4.0
@export_group("Choking Dust")
## This many sheets pulled within `choke_window` seconds fill the whole room with dust.
@export var choke_count: int = 3
@export var choke_window: float = 9.0
@export var choke_seconds: float = 7.0
@export var notice_cooldown: float = 2.5

const PULL_SECONDS := 0.55

var choke_left: float = 0.0

var _active: bool = false
var _time: float = 0.0
var _last_notice_time: float = -100.0
var _pulled_at: Array[float] = []
var _off: Array[bool] = []
var _areas: Array[Area2D] = []
var _choke_area: Area2D


func _ready() -> void:
	add_to_group("room_effects")
	for i in range(sheets.size()):
		_off.append(false)
		_pulled_at.append(-100.0)
		_areas.append(_make_area(sheets[i].get_center(), sheets[i].size, _on_sheet_clicked.bind(i)))
	_choke_area = _make_area(room_size / 2.0, room_size, _on_choke_clicked)
	_choke_area.input_pickable = false
	_skip_searched_sheets.call_deferred()


func start_effect() -> void:
	_active = true


func fade_out() -> void:
	_active = false
	choke_left = 0.0
	_choke_area.input_pickable = false


func is_off(index: int) -> bool:
	return _off[index]


## True while the dust of this sheet still hangs in the air.
func is_dusty(index: int) -> bool:
	return _off[index] and _time - _pulled_at[index] < dust_seconds


func pull_sheet(index: int) -> void:
	if _off[index]:
		return
	_off[index] = true
	_pulled_at[index] = _time
	AudioManager.play_sfx("sheet", "paper")
	var recent := 0
	for pulled in _pulled_at:
		if _time - pulled < choke_window:
			recent += 1
	if recent >= choke_count:
		choke_left = choke_seconds
		_choke_area.input_pickable = true
		for i in range(_pulled_at.size()):
			_pulled_at[i] = minf(_pulled_at[i], _time - choke_window + dust_seconds * 0.5) if i != index else _time - choke_window
		notice.emit("You can't see a thing!", "Too many sheets at once. The whole gallery is full of dust. Cover your mouth and wait.", true)


func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	if choke_left > 0.0:
		choke_left -= delta
		if choke_left <= 0.0:
			_choke_area.input_pickable = false
	for i in range(_areas.size()):
		_areas[i].input_pickable = not _off[i] or is_dusty(i)
	queue_redraw()


func _skip_searched_sheets() -> void:
	var root := get_node_or_null("%HiddenObjects")
	if root == null:
		return
	for child in root.get_children():
		var searched: bool = (child is HiddenObject and child.is_collected) or (child is OpenableContainer and child.is_open)
		if not searched:
			continue
		for i in range(sheets.size()):
			if sheets[i].has_point(child.position):
				_off[i] = true
				_areas[i].input_pickable = false
	queue_redraw()


func _make_area(center: Vector2, size: Vector2, callback: Callable) -> Area2D:
	var area := Area2D.new()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	area.add_child(collision)
	area.position = center
	add_child(area)
	area.input_event.connect(callback)
	return area


func _is_click(event: InputEvent) -> bool:
	var click := event as InputEventMouseButton
	return click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT and _active and not get_tree().paused


func _on_sheet_clicked(_viewport: Node, event: InputEvent, _shape_index: int, index: int) -> void:
	if not _is_click(event):
		return
	if _off[index]:
		_say_wait("Wait for the dust to settle, then look again.")
	else:
		pull_sheet(index)


func _on_choke_clicked(_viewport: Node, event: InputEvent, _shape_index: int) -> void:
	if _is_click(event):
		_say_wait("The gallery is full of dust. Give it a moment to clear.")


func _say_wait(message: String) -> void:
	if _time - _last_notice_time < notice_cooldown:
		return
	_last_notice_time = _time
	notice.emit("Too much dust", message, false)


func _draw() -> void:
	for i in range(sheets.size()):
		var age := _time - _pulled_at[i]
		if not _off[i]:
			_draw_sheet(i, 0.0)
		elif age < PULL_SECONDS:
			_draw_sheet(i, age / PULL_SECONDS)
		if is_dusty(i):
			_draw_dust(sheets[i], age / dust_seconds, i)
	if choke_left > 0.0:
		var strength := clampf(choke_left / 2.0, 0.0, 1.0)
		draw_rect(Rect2(-60, -60, room_size.x + 120, room_size.y + 120), Color(0.5, 0.47, 0.42, 0.9 * strength))
		for i in range(46):
			var at := Vector2(fposmod(i * 197.0 + _time * (14 + i % 5 * 6), room_size.x), fposmod(i * 83.0 + sin(_time * 0.4 + i) * 30, room_size.y))
			draw_circle(at, 70 + i % 6 * 22, Color(0.6, 0.57, 0.5, 0.11 * strength))


func _draw_sheet(index: int, pulled: float) -> void:
	var rect := sheets[index]
	var fade := 1.0 - pulled
	rect.position += Vector2(rect.size.x * 0.5 * pulled, -50.0 * sin(pulled * PI) + 30.0 * pulled)
	rect.size.y *= 1.0 - pulled * 0.6
	if index < textures.size() and textures[index] != null:
		draw_texture_rect(textures[index], rect, false, Color(1, 1, 1, fade))
		return
	var cloth := Color(0.6, 0.61, 0.62, fade)
	var folds := maxi(int(rect.size.x / 26.0), 4)
	var points := PackedVector2Array([rect.position + Vector2(rect.size.x * 0.06, 12), rect.position + Vector2(rect.size.x * 0.2, 1),
			rect.position + Vector2(rect.size.x * 0.52, 5), rect.position + Vector2(rect.size.x * 0.82, 0), rect.position + Vector2(rect.size.x * 0.95, 13)])
	for fold in range(folds + 1):
		points.append(Vector2(rect.end.x - fold * rect.size.x / folds, rect.end.y - (fold % 2) * 9.0))
	draw_colored_polygon(points, cloth)
	for fold in range(1, folds):
		var x := rect.position.x + fold * rect.size.x / folds
		var lean := (x - rect.get_center().x) * 0.13
		draw_line(Vector2(x - lean, rect.position.y + 16 + (fold % 3) * 15), Vector2(x, rect.end.y - 7),
				Color(0.34, 0.36, 0.41, 0.75 * fade) if fold % 2 else Color(0.76, 0.77, 0.77, 0.6 * fade), 3.0, true)


func _draw_dust(rect: Rect2, progress: float, index: int) -> void:
	var strength := 1.0 - smoothstep(0.55, 1.0, progress)
	for i in range(22):
		var start := rect.position + Vector2(fposmod(i * 0.618 + index * 0.21, 1.0), fposmod(i * 0.377, 1.0)) * rect.size
		var drift := (start - rect.get_center()) * 0.35 * progress + Vector2(sin(_time * 0.8 + i) * 8, -22.0 * progress)
		draw_circle(start + drift, minf(rect.size.x, 170) * (0.2 + 0.03 * (i % 4)) * (0.7 + progress * 0.5), Color(0.64, 0.61, 0.55, 0.3 * strength))
