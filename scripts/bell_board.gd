class_name BellBoard
extends Node2D




















signal notice(title: String, message: String, wrong_sound: bool)


@export var bell_objects: Array[NodePath] = []

@export var labels: PackedStringArray = PackedStringArray(["2", "4", "7", "9", "11"])

@export var shutter_size: Vector2 = Vector2(60, 56)

@export var bell_height: float = 84.0

@export var min_wait: float = 4.0
@export var max_wait: float = 7.0

@export var open_seconds: float = 4.0

@export var notice_cooldown: float = 2.5

@export_group("Painted art")


@export var bell_texture: Texture2D

@export var bell_width: float = 20.0

@export var shutter_texture: Texture2D

@export var plate_textures: Array[Texture2D] = []
@export var plate_size: Vector2 = Vector2(24, 12)

@export var plate_offset: float = 34.0


@export var wire_x: PackedFloat32Array = PackedFloat32Array()

@export_group("Hens")
## With both pictures here, a hen sits on each object in place of a shutter and a bell.
@export var hen_sitting: Texture2D
@export var hen_standing: Texture2D
@export var hen_width: float = 80.0
## Moves the hens, and the part of them that can be clicked, away from the middle of their objects.
@export var hen_offset: Vector2 = Vector2.ZERO
## One colour for each hen, so that they do not all look the same. Empty = as painted.
@export var hen_tints: PackedColorArray = PackedColorArray()

@export_group("Messages")
## %s is the label of the bell (or the name of the hen).
@export var open_title: String = "Bell %s is ringing!"
@export_multiline var open_message: String = "Its shutter is up. Take what is inside before it drops again."
@export var shut_title: String = "The shutter is down"
@export_multiline var shut_message: String = "Wait for bell %s to ring. Its shutter springs up for a few seconds."
@export var open_sound: String = "unlock"

const BRASS: = Color(0.82, 0.64, 0.3)
const BRASS_DARK: = Color(0.5, 0.36, 0.15)
const SHUTTER: = Color(0.33, 0.24, 0.16)
const SHUTTER_DARK: = Color(0.2, 0.14, 0.09)

var _active: bool = false

var _calm: bool = false
var _all_open: bool = false

var _faded: bool = false
var _wait_left: float = 3.0
var _time: float = 0.0
var _last_notice_time: float = -100.0
var _told_first_ring: bool = false
var _objects: Array[Node] = []

var _open_left: Array[float] = []

var _slide: Array[float] = []
var _blockers: Array[Area2D] = []
var _rng: = RandomNumberGenerator.new()


func _ready() -> void :
	add_to_group("room_effects")
	_rng.randomize()
	for path in bell_objects:
		var node: = get_node_or_null(path)
		if node != null:
			_objects.append(node)
			_open_left.append(0.0)
			_slide.append(0.0)
	_build_blockers()
	_update_objects()



func start_effect() -> void :
	_active = true
	_wait_left = 3.0



func fade_out() -> void :
	_active = false
	_faded = true
	_update_objects()






func shutter_count() -> int:
	return _objects.size()



func get_bell_objects() -> Array[Node]:
	return _objects.duplicate()



func is_open(index: int) -> bool:
	if index < 0 or index >= _objects.size():
		return false
	return _all_open or _faded or _open_left[index] > 0.0 or _is_collected(_objects[index])



func ring(index: int) -> void :
	if index < 0 or index >= _objects.size() or _faded:
		return
	_open_left[index] = open_seconds
	_update_objects()
	AudioManager.play_sfx(open_sound)
	if not _told_first_ring:
		_told_first_ring = true
		notice.emit(_with_label(open_title, index), _with_label(open_message, index), false)



func shut_all() -> void :
	for i in range(_open_left.size()):
		_open_left[i] = 0.0
	_update_objects()



func calm(enabled: bool) -> void :
	_calm = enabled




func open_all(enabled: bool) -> void :
	_all_open = enabled
	if enabled:
		_calm = true
	_update_objects()


func _process(delta: float) -> void :
	_time += delta
	for i in range(_objects.size()):
		if _open_left[i] > 0.0 and not get_tree().paused:
			_open_left[i] = maxf(_open_left[i] - delta, 0.0)
			if _open_left[i] == 0.0:
				_update_objects()
		# A hen sits down again on an empty nest, but a shutter stays up.
		var up: = is_open(i) if not _has_hens() else _all_open or _faded or _open_left[i] > 0.0
		_slide[i] = move_toward(_slide[i], 1.0 if up else 0.0, delta * 7.0)
	if _active and not _calm:
		_wait_left -= delta
		if _wait_left <= 0.0:
			_wait_left = _rng.randf_range(min_wait, max_wait)
			_ring_a_waiting_bell()
	queue_redraw()



func _ring_a_waiting_bell() -> void :
	var waiting: Array[int] = []
	for i in range(_objects.size()):
		if not is_open(i):
			waiting.append(i)
	if not waiting.is_empty():
		ring(waiting[_rng.randi_range(0, waiting.size() - 1)])


func _label(index: int) -> String:
	return labels[index] if index < labels.size() else str(index + 1)


func _with_label(text: String, index: int) -> String:
	return text.replace("%s", _label(index))


func _is_collected(node: Node) -> bool:
	var hidden_object: = node as HiddenObject
	return hidden_object != null and hidden_object.is_collected



func _update_objects() -> void :
	for i in range(_objects.size()):
		var area: = _objects[i] as Area2D
		if area == null:
			continue
		var open: = is_open(i)
		if area.has_method("set_reachable"):
			area.call("set_reachable", open)
		if i < _blockers.size():
			_blockers[i].input_pickable = not open



func _build_blockers() -> void :
	for i in range(_objects.size()):
		var blocker: = Area2D.new()
		blocker.name = "Shutter%d" % i
		blocker.input_pickable = false
		var shape: = RectangleShape2D.new()
		shape.size = shutter_size
		var collision: = CollisionShape2D.new()
		collision.shape = shape
		blocker.add_child(collision)
		add_child(blocker)
		blocker.global_position = (_objects[i] as Node2D).global_position + (hen_offset if _has_hens() else Vector2.ZERO)
		blocker.input_event.connect(_on_shutter_clicked.bind(i))
		_blockers.append(blocker)


func _on_shutter_clicked(_viewport: Node, event: InputEvent, _shape_index: int, index: int) -> void :
	var click: = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return
	if is_open(index):
		return

	if _time - _last_notice_time < notice_cooldown:
		return
	_last_notice_time = _time
	notice.emit(_with_label(shut_title, index), _with_label(shut_message, index), true)


func _draw() -> void :
	for i in range(_objects.size()):
		var center: = to_local((_objects[i] as Node2D).global_position)
		if _has_hens():
			_draw_hen(center + hen_offset, _slide[i], hen_tints[i] if i < hen_tints.size() else Color.WHITE)
			continue
		_draw_shutter(center, _slide[i])
		var bell_at: = center + Vector2(0, - bell_height)
		if i < wire_x.size():
			bell_at.x = to_local(Vector2(wire_x[i], 0)).x
		if bell_texture != null:
			_draw_painted_bell(bell_at, i)
		else:
			_draw_bell(bell_at, i)
		if i < plate_textures.size() and plate_textures[i] != null:
			draw_texture_rect(plate_textures[i], Rect2(center + Vector2(0, plate_offset) - plate_size / 2.0, plate_size), false)


func _has_hens() -> bool:
	return hen_sitting != null and hen_standing != null


## Both pictures stand on the bottom edge of the place that the hen covers.
func _draw_hen(center: Vector2, slide: float, tint: Color) -> void :
	var texture: = hen_standing if slide > 0.5 else hen_sitting
	var size: = Vector2(hen_width, hen_width * texture.get_height() / texture.get_width())
	var hop: = sin(slide * PI) * 7.0
	draw_texture_rect(texture, Rect2(center + Vector2( - size.x / 2.0, shutter_size.y / 2.0 - size.y - hop), size), false, tint)


func _is_ringing(index: int) -> bool:
	return _open_left[index] > 0.0 and not _faded



func _draw_painted_bell(at: Vector2, index: int) -> void :
	var size: = Vector2(bell_width, bell_width * bell_texture.get_height() / bell_texture.get_width())
	var swing: = sin(_time * 34.0) * 0.35 if _is_ringing(index) else 0.0
	draw_set_transform(at, swing, Vector2.ONE)
	draw_texture_rect(bell_texture, Rect2(Vector2( - size.x / 2.0, 0), size), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _is_ringing(index):
		_draw_sound_marks(at + Vector2(0, size.y * 0.6))



func _draw_shutter(center: Vector2, slide: float) -> void :
	var top_left: = center - shutter_size / 2.0
	var height: = shutter_size.y * (1.0 - slide * 0.88)
	if shutter_texture != null:

		var texture_size: = shutter_texture.get_size()
		var shown: = texture_size.y * height / shutter_size.y
		draw_texture_rect_region(shutter_texture, Rect2(top_left, Vector2(shutter_size.x, height)), 
			Rect2(0, texture_size.y - shown, texture_size.x, shown))
		return
	draw_rect(Rect2(top_left, Vector2(shutter_size.x, height)), SHUTTER)
	var y: = top_left.y + height - 5.0
	while y > top_left.y:
		draw_line(Vector2(top_left.x + 2, y), Vector2(top_left.x + shutter_size.x - 2, y), SHUTTER_DARK, 1.0)
		y -= 7.0

	draw_rect(Rect2(center.x - 6, top_left.y + height - 5.0, 12, 3), BRASS)
	draw_rect(Rect2(top_left, shutter_size), SHUTTER_DARK, false, 2.0)



func _draw_bell(at: Vector2, index: int) -> void :
	var ringing: = _is_ringing(index)
	var swing: = sin(_time * 34.0) * 0.4 if ringing else 0.0

	draw_arc(at + Vector2(0, -16), 7.0, PI * 0.5, PI * 2.3, 14, BRASS_DARK, 2.0, true)
	draw_set_transform(at + Vector2(0, -9), swing, Vector2.ONE)
	draw_line(Vector2.ZERO, Vector2(0, 6), BRASS_DARK, 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, 6), Vector2(4, 6), Vector2(9, 20), Vector2(-9, 20)]), BRASS)
	draw_rect(Rect2(-10, 19, 20, 3), BRASS_DARK)
	draw_circle(Vector2(0, 24), 2.2, BRASS_DARK)
	draw_line(Vector2(-3, 8), Vector2(-6, 18), Color(1, 1, 1, 0.5), 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if ringing:
		_draw_sound_marks(at + Vector2(0, 6))

	var plate: = Rect2(at.x - 13, at.y + 22, 26, 13)
	draw_rect(plate, Color(0.9, 0.86, 0.74))
	draw_rect(plate, BRASS_DARK, false, 1.0)
	var font: = ThemeDB.fallback_font
	var text: = _label(index)
	var width: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	draw_string(font, Vector2(at.x - width / 2.0, at.y + 32.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.15, 0.13, 0.18))



func _draw_sound_marks(at: Vector2) -> void :
	for side: float in [-1.0, 1.0]:
		draw_arc(at + Vector2(side * 4.0, 0), 15.0, -0.5 if side > 0 else PI - 0.5, 0.5 if side > 0 else PI + 0.5, 6, 
			Color(1.0, 0.9, 0.6, 0.6 + 0.4 * sin(_time * 20.0)), 1.5, true)
