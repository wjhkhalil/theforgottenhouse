class_name MidnightBall
extends Node2D
## The ending of the Summer event. The last object waits under a white sheet until
## everything else is found. Then the bell rings midnight and the sheet falls. When
## the player takes the last object, the room is complete and the fireworks go up.
##
## This node draws the sheet, so put it after the hidden objects. The fireworks are
## drawn by a child, on top of the night.

signal notice(title: String, message: String, wrong_sound: bool)

@export var last_object: HiddenObject
@export var sheet_texture: Texture2D
@export var sheet_scale: float = 0.4
@export var wait_title: String = "Not yet"
@export_multiline var wait_message: String = ""
@export var midnight_title: String = "Midnight!"
@export_multiline var midnight_message: String = ""

@export_group("Midnight")
@export var strikes: int = 12
@export var strike_seconds: float = 0.42
## The sheet starts to fall at this strike.
@export var fall_at_strike: int = 7
@export var fall_seconds: float = 1.3

@export_group("Fireworks")
## The part of the sky where they burst.
@export var sky: Rect2 = Rect2(430, 100, 520, 150)
@export var sea_y: float = 350.0
@export var burst_every: float = 0.6
@export var loud_seconds: float = 9.0
@export var colors: PackedColorArray = PackedColorArray([
	Color(1.0, 0.78, 0.35), Color(1.0, 0.45, 0.42), Color(0.5, 0.78, 1.0), Color(1.0, 0.95, 0.85), Color(0.6, 1.0, 0.7), Color(1.0, 0.6, 0.85),
])

const RISE := 0.55
const LIFE := 2.0
const SPARKS := 44

## Exposed for the automated test.
var strike_count: int = 0
var fallen: float = 0.0
var burst_count: int = 0
var _ringing: bool = false
var _show_time: float = -1.0
var _stays: float = 0.0
var _top: Node2D


func _ready() -> void:
	add_to_group("room_effects")
	last_object.held_back = true
	last_object.held_back_clicked.connect(func() -> void:
		if not _ringing:
			notice.emit(wait_title, wait_message, false))
	_top = Node2D.new()
	_top.name = "Fireworks"
	_top.z_index = 2
	var light := CanvasItemMaterial.new()
	light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_top.material = light
	_top.draw.connect(_draw_fireworks)
	add_child(_top)


func start_effect() -> void:
	pass


## Called by the room when every object has been found.
func fade_out() -> void:
	fallen = 1.0
	_show_time = 0.0
	# He is found, but he does not go away: he stays on the terrace for the ending.
	create_tween().tween_property(self, "_stays", 1.0, 0.8).set_delay(0.5)


func _process(delta: float) -> void:
	if not _ringing and not last_object.is_collected and _others_are_found():
		_ring_midnight()
	if _show_time >= 0.0:
		_show_time += delta
		var bursts := int(maxf(_show_time - RISE, 0.0) / burst_every)
		if bursts > burst_count:
			burst_count = bursts
			if _show_time < loud_seconds:
				AudioManager.play_sfx("firework")
		_top.queue_redraw()
	queue_redraw()


func _others_are_found() -> bool:
	for node in get_tree().get_nodes_in_group("hidden_objects"):
		var item := node as HiddenObject
		if item != null and item != last_object and not item.is_collected:
			return false
	return true


func _ring_midnight() -> void:
	_ringing = true
	var bell := create_tween()
	bell.tween_interval(1.2)
	bell.tween_callback(func() -> void: notice.emit(midnight_title, midnight_message, false))
	for i in range(strikes):
		bell.tween_callback(_strike)
		bell.tween_interval(strike_seconds)


func _strike() -> void:
	strike_count += 1
	AudioManager.play_sfx("noon_bell")
	if strike_count == fall_at_strike:
		var fall := create_tween()
		fall.tween_property(self, "fallen", 1.0, fall_seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall.tween_callback(func() -> void: last_object.held_back = false)


func _draw() -> void:
	var middle := to_local(last_object.global_position)
	if _stays > 0.0:
		var horse := last_object.data.texture
		var horse_size := horse.get_size() * last_object.texture_scale
		draw_texture_rect(horse, Rect2(middle - horse_size / 2.0, horse_size), false, Color(1, 1, 1, _stays))
	if sheet_texture == null or fallen >= 1.0:
		return
	# The sheet sinks to the ground, spreads a little, and is gone.
	var size := sheet_texture.get_size() * sheet_scale
	var tall := size.y * lerpf(1.0, 0.1, fallen)
	var wide := size.x * (1.0 + 0.16 * fallen)
	var foot := middle.y + size.y / 2.0
	draw_texture_rect(sheet_texture, Rect2(middle.x - wide / 2.0, foot - tall, wide, tall), false, Color(1, 1, 1, 1.0 - smoothstep(0.75, 1.0, fallen)))


func _draw_fireworks() -> void:
	if _show_time < 0.0:
		return
	var newest := int(_show_time / burst_every)
	for i in range(maxi(0, newest - int((RISE + LIFE) / burst_every) - 1), newest + 1):
		var age := _show_time - i * burst_every
		if age < 0.0 or age > RISE + LIFE:
			continue
		var at := sky.position + Vector2(fmod(i * 0.618 + 0.3, 1.0), fmod(i * 0.382 + 0.15, 1.0)) * sky.size
		var color := colors[i % colors.size()]
		if age < RISE:
			var up := 1.0 - pow(1.0 - age / RISE, 2.0)
			var rocket := Vector2(at.x + (1.0 - up) * 14.0, lerpf(sea_y, at.y, up))
			_top.draw_line(rocket, rocket + Vector2(2, 20), Color(1, 0.85, 0.6, 0.5), 2.0, true)
			_top.draw_circle(rocket, 2.2, Color(1, 0.95, 0.8))
			continue
		var t := (age - RISE) / LIFE
		var fade := 1.0 - smoothstep(0.45, 1.0, t)
		var reach := 128.0 * (0.8 + 0.4 * fmod(i * 0.71, 1.0))
		for ring in range(8):
			_top.draw_circle(at, 110.0 - ring * 13.0, Color(color, 0.022 * (1.0 - t) * (1.0 - t)))
		for k in range(SPARKS):
			var way := Vector2.from_angle(TAU * k / SPARKS + i) * reach * (0.55 + 0.45 * fmod(k * 0.618, 1.0))
			var head := at + way * _spread(t) + Vector2(0, 46.0 * t * t)
			var tail := at + way * _spread(maxf(t - 0.07, 0.0)) + Vector2(0, 46.0 * maxf(t - 0.07, 0.0) * maxf(t - 0.07, 0.0))
			_top.draw_line(tail, head, Color(color, 0.7 * fade), 2.0, true)
			_top.draw_circle(head, 2.3, Color(color.lightened(0.4), fade * (0.7 + 0.3 * sin(age * 30.0 + k))))
		# Its light on the sea.
		for row in range(5):
			var half := 26.0 - row * 3.0
			var y := sea_y - 34.0 + row * 7.0
			_top.draw_line(Vector2(at.x - half, y), Vector2(at.x + half, y), Color(color, 0.22 * fade * (1.0 - t)), 2.0, true)


func _spread(t: float) -> float:
	return 1.0 - pow(1.0 - t, 3.0)
