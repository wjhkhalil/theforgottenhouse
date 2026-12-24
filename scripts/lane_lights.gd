class_name LaneLights
extends Node2D
## The ending of Nights of the Crescent. While the player searches, the last
## object waits until everything else is found. When the room is complete, the
## lanterns of the lane light up one by one, then the last one at Karim's own
## door, and the new moon appears.

signal notice(title: String, message: String, wrong_sound: bool)

@export var last_object: HiddenObject
@export var wait_title: String = "Not yet"
@export_multiline var wait_message: String = ""
@export_group("Ending")
@export var lantern_texture: Texture2D
@export var last_texture: Texture2D
## Where the lanterns of the lane hang, in the order they light up.
@export var lane_positions: PackedVector2Array
## How tall each one is drawn: the far ones are smaller.
@export var lane_heights: PackedFloat32Array
@export var last_position: Vector2
@export var last_height: float = 58.0
@export var moon_position: Vector2
@export var moon_radius: float = 26.0
## Time to read the last clue before the lights begin.
@export var read_seconds: float = 2.8

## How many lanterns are lit, with the last one (exposed for the automated test).
var lit_count: int = 0
## 0 = no moon, 1 = the moon is up (exposed for the automated test).
var moon_progress: float = 0.0
var _glows: PackedFloat32Array = PackedFloat32Array()
var _time: float = 0.0


func _ready() -> void:
	add_to_group("room_effects")
	_glows.resize(lane_positions.size() + 1)
	if last_object != null:
		last_object.held_back = true
		last_object.held_back_clicked.connect(func() -> void: notice.emit(wait_title, wait_message, false))


func start_effect() -> void:
	pass


## Called by the room when every object has been found.
func fade_out() -> void:
	var tween := create_tween()
	tween.tween_interval(read_seconds)
	tween.tween_callback(_hide_message)
	for i in range(_glows.size()):
		tween.tween_interval(0.28 if i < lane_positions.size() else 0.8)
		tween.tween_callback(_light.bind(i))
	tween.tween_interval(0.6)
	tween.tween_property(self, "moon_progress", 1.0, 1.6)


func _light(index: int) -> void:
	lit_count += 1
	AudioManager.play_sfx("click")
	create_tween().tween_method(func(value: float) -> void: _glows[index] = value, 0.0, 1.0, 0.5)


func _hide_message() -> void:
	var popup := owner.get_node_or_null("%Notification") if owner != null else null
	if popup != null:
		popup.hide_now()


func _process(delta: float) -> void:
	_time += delta
	if last_object != null and last_object.held_back:
		last_object.held_back = not _others_are_found()
	queue_redraw()


func _others_are_found() -> bool:
	for node in get_tree().get_nodes_in_group("hidden_objects"):
		var item := node as HiddenObject
		if item != null and item != last_object and not item.is_collected:
			return false
	return true


func _draw() -> void:
	for i in range(_glows.size()):
		if _glows[i] <= 0.0:
			continue
		var is_last := i == lane_positions.size()
		_draw_lantern(last_position if is_last else lane_positions[i],
			last_height if is_last else lane_heights[i], last_texture if is_last else lantern_texture, _glows[i], i)
	if moon_progress > 0.0:
		_draw_moon()


func _draw_lantern(at: Vector2, height: float, texture: Texture2D, glow: float, index: int) -> void:
	var flicker := 1.0 + sin(_time * 7.0 + index * 1.7) * 0.05
	for ring in range(9):
		draw_circle(at, height * (0.35 + ring * 0.27) * flicker, Color(1.0, 0.68, 0.3, 0.06 * glow))
	if texture != null:
		var size := texture.get_size() * (height / texture.get_height())
		draw_texture_rect(texture, Rect2(at - size / 2.0, size), false, Color(1.15, 0.95, 0.75, glow))
	for ring in range(4):
		draw_circle(at + Vector2(0, height * 0.18), height * (0.05 + ring * 0.045), Color(1.0, 0.86, 0.5, 0.3 * glow))


## A thin new moon, lit from below on the right, where the sun has gone down.
func _draw_moon() -> void:
	for ring in range(7):
		draw_circle(moon_position, moon_radius * (0.9 + ring * 0.4), Color(0.8, 0.86, 1.0, 0.022 * moon_progress))
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for step in range(33):
		var angle := -PI / 2.0 + PI * step / 32.0
		outer.append(moon_position + Vector2(cos(angle), sin(angle)).rotated(0.75) * moon_radius)
		inner.append(moon_position + Vector2(cos(angle) * 0.8, sin(angle)).rotated(0.75) * moon_radius)
	var color := Color(1.0, 0.97, 0.86, moon_progress)
	for step in range(32):
		if step == 0 or step == 31:
			var tip := outer[0] if step == 0 else outer[32]
			var next := 1 if step == 0 else 31
			draw_colored_polygon(PackedVector2Array([tip, outer[next], inner[next]]), color)
		else:
			draw_colored_polygon(PackedVector2Array([outer[step], outer[step + 1], inner[step + 1], inner[step]]), color)
	draw_polyline(outer, color, 1.0, true)
	draw_polyline(inner, color, 1.0, true)
