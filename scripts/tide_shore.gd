class_name TideShore
extends Node2D
## The sea on a flat beach, seen from the land. It comes towards the player over the
## sand, covers what lies there, and goes out again. Put it after the hidden objects.
## (TideWater is another effect: it fills a boat slip from below.)

## Emitted when the player clicks on something that is under the water.
signal notice(title: String, message: String, wrong_sound: bool)

## The room's background: the water keeps its reflections.
@export var background: Texture2D
@export var background_scale: float = 0.76555
## How far down the screen the edge of the sea is, at low and at high water.
@export var low_edge: float = 426.0
@export var high_edge: float = 738.0
@export var high_seconds: float = 4.0
@export var out_seconds: float = 5.0
@export var low_seconds: float = 9.0
@export var in_seconds: float = 6.0
## Where walls and posts meet the sand (x, y), from left to right.
@export var shore: PackedVector2Array = PackedVector2Array()
## The painted sea starts here: between the posts, the water joins it.
@export var open_sea_y: float = 438.0
## How high the water climbs up the walls and posts.
@export var climb: float = 32.0
@export var water_color: Color = Color(0.3, 0.41, 0.52)
@export var width: float = 1280.0

@export_group("Things")
## They lie on the sand, and the sea covers them.
@export var things: Array[NodePath] = []
## This one stands in the water: only its foot gets wet.
@export var standing: NodePath
@export var standing_size: Vector2 = Vector2(150, 128)
@export var blocked_title: String = "It is under the water"
@export_multiline var blocked_message: String = "The sea goes out again soon. Wait for low water."
@export_multiline var standing_message: String = "The sea is all round it. Wait for low water."

const COLUMN := 10.0
const SHALLOW := 46.0

## Seconds since high water began (exposed for the automated test).
var cycle_time: float = 6.0
var _edge: float = 0.0
var _time: float = 0.0
var _active: bool = false
var _holding: bool = false
var _last_notice: float = -100.0
var _items: Array[Area2D] = []
var _blockers: Array[Area2D] = []
var _standing: Area2D
var _front: Node2D


func _ready() -> void:
	add_to_group("room_effects")
	for path in things:
		_items.append(get_node(path) as Area2D)
	_standing = get_node_or_null(standing) as Area2D
	if _standing != null:
		_items.append(_standing)
		_standing.z_index = 1
		var box := _standing as OpenableContainer
		if box != null:
			for item in box.get_all_contents():
				item.z_index = 1
		_front = Node2D.new()
		_front.name = "WaterInFront"
		_front.z_index = 2
		_front.draw.connect(_draw_front)
		add_child(_front)
	_build_blockers.call_deferred()
	_update()


func start_effect() -> void:
	_active = true


## The room is finished: the sea goes out.
func fade_out() -> void:
	_active = false
	create_tween().tween_method(_set_edge, _edge, low_edge, 2.0)


func set_tide_low(hold: bool = false) -> void:
	cycle_time = high_seconds + out_seconds + 0.01
	_holding = hold
	_update()


func set_tide_high(hold: bool = false) -> void:
	cycle_time = 0.01
	_holding = hold
	_update()


func let_run() -> void:
	_holding = false


func get_things() -> Array[Area2D]:
	return _items.duplicate()


func is_underwater(item: Area2D) -> bool:
	var foot := item.global_position.y + (standing_size.y / 2.0 if item == _standing else 0.0)
	return _edge > foot + 4.0


func _process(delta: float) -> void:
	_time += delta
	if _active and not _holding:
		cycle_time = fmod(cycle_time + delta, high_seconds + out_seconds + low_seconds + in_seconds)
		_update()
	queue_redraw()
	if _front != null:
		_front.queue_redraw()


func _update() -> void:
	var t := cycle_time
	if t < high_seconds:
		_set_edge(high_edge)
	elif t < high_seconds + out_seconds:
		_set_edge(lerpf(high_edge, low_edge, smoothstep(0.0, 1.0, (t - high_seconds) / out_seconds)))
	elif t < high_seconds + out_seconds + low_seconds:
		_set_edge(low_edge)
	else:
		_set_edge(lerpf(low_edge, high_edge, smoothstep(0.0, 1.0, (t - high_seconds - out_seconds - low_seconds) / in_seconds)))


func _set_edge(edge: float) -> void:
	_edge = edge
	for i in range(_items.size()):
		var wet := is_underwater(_items[i])
		_items[i].call("set_reachable", not wet)
		if i < _blockers.size():
			_blockers[i].input_pickable = wet and not _is_done(_items[i])


func _is_done(item: Area2D) -> bool:
	return (item is HiddenObject and item.is_collected) or (item is OpenableContainer and item.is_open)


## A click on something under the water is not a careless click: it gets an answer.
func _build_blockers() -> void:
	for item in _items:
		var blocker := Area2D.new()
		blocker.input_pickable = false
		var collision := CollisionShape2D.new()
		var source := item.get_node("CollisionShape2D") as CollisionShape2D
		collision.shape = source.shape.duplicate()
		collision.position = source.position
		blocker.add_child(collision)
		add_child(blocker)
		blocker.global_transform = item.global_transform
		blocker.input_event.connect(_on_wet_thing_clicked.bind(item))
		_blockers.append(blocker)
	_update()


func _on_wet_thing_clicked(_viewport: Node, event: InputEvent, _shape_index: int, item: Area2D) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return
	if _time - _last_notice < 2.0:
		return
	_last_notice = _time
	notice.emit(blocked_title, standing_message if item == _standing else blocked_message, true)


func _edge_at(x: float) -> float:
	return _edge + sin(x * 0.014 + _time * 0.7) * 6.0 + sin(x * 0.034 - _time * 1.1) * 3.0


func _shore_at(x: float) -> float:
	for i in range(1, shore.size()):
		if x <= shore[i].x:
			var from := shore[i - 1]
			return lerpf(from.y, shore[i].y, (x - from.x) / maxf(shore[i].x - from.x, 0.001))
	return open_sea_y


func _top_at(x: float) -> float:
	var foot := _shore_at(x)
	if foot < open_sea_y + 8.0:
		return open_sea_y
	return foot - climb * smoothstep(0.0, 200.0, _edge_at(x) - foot) + sin(x * 0.06 + _time * 1.6) * 0.8


func _draw() -> void:
	var x := 0.0
	while x < width:
		var next := x + COLUMN
		_draw_column(self, x, next, _top_at(x + 0.01), _top_at(next - 0.01), _edge_at(x), _edge_at(next))
		x = next
	_draw_ripples()
	# A line of foam where the sea ends, and wet sand just past it.
	var foam := PackedVector2Array()
	x = 0.0
	while x <= width:
		var y := _edge_at(x)
		if y > _shore_at(x) + 2.0:
			foam.append(Vector2(x, y))
		if (y <= _shore_at(x) + 2.0 or x + COLUMN > width) and foam.size() > 0:
			if foam.size() > 1:
				var sand := PackedVector2Array()
				for point in foam:
					sand.append(point + Vector2(0, 5))
				draw_polyline(sand, Color(0.12, 0.08, 0.08, 0.2), 8.0, true)
				draw_polyline(foam, Color(1, 0.97, 0.92, 0.25), 5.0, true)
				draw_polyline(foam, Color(1, 0.98, 0.95, 0.7), 1.6, true)
			foam.clear()
		x += COLUMN


func _draw_column(canvas: Node2D, left: float, right: float, top_left: float, top_right: float, end_left: float, end_right: float) -> void:
	if end_left <= top_left or end_right <= top_right:
		return
	# The water is clear at its edge, and soon too deep to see through.
	var deep_left := maxf(end_left - SHALLOW, top_left)
	var deep_right := maxf(end_right - SHALLOW, top_right)
	_draw_quad(canvas, Vector2(left, top_left), Vector2(right, top_right), Vector2(right, deep_right), Vector2(left, deep_left), 1.0, 1.0)
	_draw_quad(canvas, Vector2(left, deep_left), Vector2(right, deep_right), Vector2(right, end_right), Vector2(left, end_left), 1.0, 0.25)


func _draw_quad(canvas: Node2D, a: Vector2, b: Vector2, c: Vector2, d: Vector2, upper: float, lower: float) -> void:
	if c.y - b.y < 0.05 and d.y - a.y < 0.05:
		return
	var points := PackedVector2Array([a, b, c, d])
	canvas.draw_primitive(points, PackedColorArray([Color(water_color, upper), Color(water_color, upper), Color(water_color, lower), Color(water_color, lower)]), PackedVector2Array())
	if background == null:
		return
	var uvs := PackedVector2Array()
	for point in points:
		var sway := Vector2(sin(point.y * 0.16 + _time * 1.5) * 2.5, 0)
		uvs.append((point + sway) / background_scale / background.get_size())
	canvas.draw_primitive(points, PackedColorArray([Color(1, 1, 1, 0.42 * upper), Color(1, 1, 1, 0.42 * upper), Color(1, 1, 1, 0.42 * lower), Color(1, 1, 1, 0.42 * lower)]), uvs, background)


func _draw_ripples() -> void:
	for i in range(70):
		var near := fmod(i * 0.618, 1.0)
		var y := lerpf(open_sea_y + 6.0, high_edge, near)
		var half := lerpf(10.0, 46.0, near) * (0.7 + 0.3 * sin(i * 1.7))
		var x := fposmod(i * 211.0 + _time * (3.0 + near * 7.0), width + 100.0) - 50.0
		var light := sin(_time * 0.9 + i * 2.1) * 0.5 + 0.5
		if y < maxf(_top_at(x - half), _top_at(x + half)) + 4.0 or y > minf(_edge_at(x - half), _edge_at(x + half)) - 8.0:
			continue
		var line := PackedVector2Array([Vector2(x - half, y), Vector2(x, y - 1.5 - near), Vector2(x + half, y)])
		draw_polyline(line, Color(1.0, 0.86, 0.72, 0.1 + 0.28 * light), 1.0 + near, true)


## The strip of water that hides the foot of the thing standing in the sea.
func _draw_front() -> void:
	var foot := _standing.global_position.y + standing_size.y / 2.0
	var depth := smoothstep(0.0, 60.0, _edge - foot) * climb * 0.8
	if depth < 0.5:
		return
	var left := _standing.global_position.x - standing_size.x / 2.0 - 16.0
	var right := left + standing_size.x + 32.0
	var line := PackedVector2Array()
	var x := left
	while x < right:
		var next := minf(x + COLUMN, right)
		var a := foot - depth + sin(x * 0.09 + _time * 1.8) * 1.5
		var b := foot - depth + sin(next * 0.09 + _time * 1.8) * 1.5
		_draw_quad(_front, Vector2(x, a), Vector2(next, b), Vector2(next, foot + 18.0), Vector2(x, foot + 18.0), 1.0, 1.0)
		line.append(Vector2(x, a))
		x = next
	_front.draw_polyline(line, Color(1, 0.95, 0.88, 0.45), 1.5, true)
