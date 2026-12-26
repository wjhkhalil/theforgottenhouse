class_name NoonLight
extends Node2D
## The ending of the Easter event. While the player searches, the last object
## waits until everything else is found. When the room is complete the bell
## strikes twelve, and coloured light from the window fills the chapel.

signal notice(title: String, message: String, wrong_sound: bool)

@export var last_object: HiddenObject
@export var wait_title: String = "Not yet"
@export_multiline var wait_message: String = ""

@export_group("Ending")
@export var strikes: int = 12
@export var strike_seconds: float = 0.55
## The left and right end of the window's glass, halfway up.
@export var window_left: Vector2 = Vector2(406, 290)
@export var window_right: Vector2 = Vector2(528, 290)
## Where the light ends. Keep this below the picture, so that the end is not seen.
@export var floor_left: float = 300.0
@export var floor_right: float = 1300.0
@export var floor_y: float = 800.0
@export var light_colors: PackedColorArray = PackedColorArray([
	Color(1.0, 0.85, 0.35), Color(0.45, 0.7, 1.0), Color(1.0, 0.5, 0.6),
	Color(1.0, 0.85, 0.35), Color(0.5, 0.9, 0.75), Color(1.0, 0.5, 0.6), Color(0.45, 0.7, 1.0),
])
@export_range(0.0, 1.0) var light_strength: float = 0.4

## How often the bell has struck, and how bright the light is (exposed for the automated test).
var strike_count: int = 0
var glow: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	add_to_group("room_effects")
	var light := CanvasItemMaterial.new()
	light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = light
	if last_object != null:
		last_object.held_back = true
		last_object.held_back_clicked.connect(func() -> void: notice.emit(wait_title, wait_message, false))


func start_effect() -> void:
	pass


## Called by the room when every object has been found.
func fade_out() -> void:
	var bell := create_tween()
	for i in range(strikes):
		bell.tween_callback(_strike)
		bell.tween_interval(strike_seconds)
	create_tween().tween_property(self, "glow", 1.0, strikes * strike_seconds * 0.7).set_delay(1.2)


func _strike() -> void:
	strike_count += 1
	AudioManager.play_sfx("noon_bell")


func _process(delta: float) -> void:
	_time += delta
	if last_object != null and last_object.held_back:
		last_object.held_back = not _others_are_found()
	if glow > 0.0:
		queue_redraw()


func _others_are_found() -> bool:
	for node in get_tree().get_nodes_in_group("hidden_objects"):
		var item := node as HiddenObject
		if item != null and item != last_object and not item.is_collected:
			return false
	return true


## One soft beam for each colour, from the window to the floor. Each is brightest along
## its middle and overlaps its neighbours, so that no beam has a hard edge.
func _draw() -> void:
	if glow <= 0.0:
		return
	var count := light_colors.size()
	for i in range(count):
		var from := float(i) / count
		var to := float(i + 1) / count
		var shimmer := 0.85 + 0.15 * sin(_time * 0.9 + i * 1.9)
		var top := Color(light_colors[i], light_strength * 0.55 * glow * shimmer)
		var bottom := Color(light_colors[i], light_strength * glow * shimmer)
		var clear := Color(light_colors[i], 0.0)
		var half := 1.0 / count
		var middle := (from + to) / 2.0
		var top_middle := window_left.lerp(window_right, middle)
		var low_middle := Vector2(lerpf(floor_left, floor_right, middle), floor_y)
		for side: float in [-1.0, 1.0]:
			var top_side := window_left.lerp(window_right, middle + side * half)
			var low_side := Vector2(lerpf(floor_left, floor_right, middle + side * half), floor_y)
			draw_polygon(PackedVector2Array([top_middle, top_side, low_side, low_middle]), PackedColorArray([top, clear, clear, bottom]))
