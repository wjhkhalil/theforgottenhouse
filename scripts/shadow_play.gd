class_name ShadowPlay
extends Node2D
## One low lamp on a rail, in front of a wall of glass. Some objects stand in the dark, and the list
## does not name them: only their big black shadows can be seen on the glass. Tap the rail and the
## lamp rolls there. A shadow always falls away from the lamp, so moving the lamp shows what casts it.
## An object can only be taken while the lamp is close to it.
## Put this node BEFORE HiddenObjects in the scene, so the shadows fall behind everything.

signal notice(title: String, message: String, wrong_sound: bool)

@export var objects: Array[NodePath] = []
@export var list_title: String = "Known by their shadows"
@export var list_text: String = "A shadow on the glass"
@export var rail_y: float = 684.0
@export var rail_start: float = 130.0
@export var rail_end: float = 2230.0
@export var lamp_start: float = 700.0
@export var lamp_speed: float = 560.0
## How close the lamp must be to light an object up.
@export var light_reach: float = 135.0
## How far away the lamp still throws a shadow.
@export var shadow_reach: float = 620.0
## The middle of the shadows on the glass.
@export var glass_y: float = 236.0
@export var shadow_size: float = 2.7
@export var notice_cooldown: float = 2.0
## Final art for the lamp, standing on the rail. Leave empty to use the drawing.
@export var lamp_texture: Texture2D
@export var lamp_texture_scale: float = 1.0

const SHADER := "shader_type canvas_item;\nuniform float strength = 0.8;\nvoid fragment() {\n\tCOLOR = vec4(0.01, 0.03, 0.03, step(0.5, COLOR.a) * strength);\n}\n"
const DARK := Color(0.2, 0.24, 0.27)

var lamp_x: float = 0.0
var target_x: float = 0.0

var _active: bool = false
var _time: float = 0.0
var _last_notice: float = -100.0
var _items: Array[HiddenObject] = []
var _shadows: Array[Node2D] = []
var _dark_areas: Array[Area2D] = []
## The man whose shadow comes in at the end: 0 = not there, 1 = arrived.
var _visitor: float = 0.0
var _visitor_x: float = 0.0


func _ready() -> void:
	add_to_group("room_effects")
	lamp_x = lamp_start
	target_x = lamp_start
	var shader := Shader.new()
	shader.code = SHADER
	for path in objects:
		var item := get_node(path) as HiddenObject
		_items.append(item)
		var shadow := Node2D.new()
		shadow.material = ShaderMaterial.new()
		(shadow.material as ShaderMaterial).shader = shader
		shadow.draw.connect(_draw_shadow.bind(shadow, item))
		add_child(shadow)
		_shadows.append(shadow)
		_dark_areas.append(_make_area(item.position, PlaceholderArt.get_style_size(item.data.placeholder_style) + Vector2(16, 16), _on_dark_clicked))
	_make_area(Vector2((rail_start + rail_end) / 2.0, rail_y), Vector2(rail_end - rail_start + 120, 60), _on_rail_clicked)
	_update_light.call_deferred()


func start_effect() -> void:
	if _active:
		return
	_active = true
	# On a phone the rail starts below the edge of the screen, so slide the view down to the lamp.
	var camera := get_node_or_null("../RoomCamera") as RoomCamera
	if camera != null and camera.get_max_scroll() > 0.0:
		camera.focus_on(Vector2(lamp_start, rail_y))
	var hud := get_node_or_null("%HUD") as Hud
	if hud == null:
		return
	var ids := PackedStringArray()
	for item in _items:
		ids.append(String(item.data.object_id))
	hud.add_entry_group(list_title, ids)
	for id in ids:
		hud.set_entry_text(StringName(id), list_text, false)


func fade_out() -> void:
	_active = false
	var camera := get_viewport().get_camera_2d()
	_visitor_x = camera.get_screen_center_position().x - 120.0 if camera != null else lamp_x
	AudioManager.play_sfx("walter_comes")
	create_tween().tween_property(self, "_visitor", 1.0, 4.5)


func is_lit(index: int) -> bool:
	return absf(_items[index].position.x - lamp_x) <= light_reach


func send_lamp(x: float) -> void:
	target_x = clampf(x, rail_start, rail_end)


func get_shadow_position(index: int) -> Vector2:
	var away := _items[index].position.x - lamp_x
	return Vector2(_items[index].position.x + away * 0.55, glass_y + sin(index * 2.1) * 22.0)


func _process(delta: float) -> void:
	_time += delta
	if _active and lamp_x != target_x:
		lamp_x = move_toward(lamp_x, target_x, lamp_speed * delta)
	_update_light()
	queue_redraw()


func _update_light() -> void:
	for i in range(_items.size()):
		var item := _items[i]
		var lit := is_lit(i)
		if not item.is_collected:
			item.modulate = item.modulate.lerp(Color.WHITE if lit else DARK, 0.2)
			item.set_reachable(lit)
		_dark_areas[i].input_pickable = not lit and not item.is_collected
		var away := absf(item.position.x - lamp_x)
		var shadow := _shadows[i]
		shadow.visible = not item.is_collected and away < shadow_reach
		shadow.position = get_shadow_position(i) + Vector2(sin(_time * 1.3 + i) * 3.0, 0)
		shadow.rotation = item.rotation
		shadow.scale = Vector2(1.0 + away / 900.0, 1.0) * shadow_size
		(shadow.material as ShaderMaterial).set_shader_parameter("strength", 0.82 * (1.0 - smoothstep(shadow_reach * 0.55, shadow_reach, away)))


func _draw_shadow(shadow: Node2D, item: HiddenObject) -> void:
	var texture := item.data.texture
	if texture != null:
		var size := texture.get_size() * item.texture_scale
		shadow.draw_texture_rect(texture, Rect2(-size / 2.0, size), false)
	else:
		PlaceholderArt.draw_object(shadow, item.data.placeholder_style)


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


func _on_rail_clicked(_viewport: Node, event: InputEvent, _shape: int) -> void:
	if _is_click(event):
		send_lamp((get_canvas_transform().affine_inverse() * (event as InputEventMouse).position).x)
		AudioManager.play_sfx("lamp_roll", "click")


func _on_dark_clicked(_viewport: Node, event: InputEvent, _shape: int) -> void:
	if not _is_click(event) or _time - _last_notice < notice_cooldown:
		return
	_last_notice = _time
	notice.emit("It is too dark here", "There is something, but you can't see what. Tap the rail to bring the lamp closer.", false)


func _draw() -> void:
	draw_line(Vector2(rail_start - 30, rail_y + 12), Vector2(rail_end + 30, rail_y + 12), Color(0.42, 0.45, 0.42), 5.0)
	for x in range(int(rail_start), int(rail_end), 60):
		draw_line(Vector2(x, rail_y + 12), Vector2(x, rail_y + 22), Color(0.26, 0.29, 0.28), 5.0)
	var lamp := Vector2(lamp_x, rail_y)
	var flicker := 1.0 + sin(_time * 7.0) * 0.04
	for ring in range(9):
		draw_circle(lamp + Vector2(0, -26), (30.0 + ring * 22.0) * flicker, Color(1.0, 0.76, 0.36, 0.045))
	if lamp_texture != null:
		var size := lamp_texture.get_size() * lamp_texture_scale
		draw_texture_rect(lamp_texture, Rect2(lamp - Vector2(size.x / 2.0, size.y - 12.0), size), false)
	else:
		draw_rect(Rect2(lamp.x - 20, lamp.y + 2, 40, 8), Color(0.2, 0.2, 0.22))
		draw_rect(Rect2(lamp.x - 13, lamp.y - 36, 26, 38), Color(1.0, 0.82, 0.42))
		draw_rect(Rect2(lamp.x - 15, lamp.y - 38, 30, 42), Color(0.2, 0.2, 0.22), false, 4.0)
		draw_colored_polygon(PackedVector2Array([lamp + Vector2(-18, -38), lamp + Vector2(0, -54), lamp + Vector2(18, -38)]), Color(0.2, 0.2, 0.22))
		draw_arc(lamp + Vector2(0, -56), 9, PI, TAU, 14, Color(0.2, 0.2, 0.22), 3.0)
	if _visitor > 0.0:
		_draw_visitor()


## Walter: a tall man's shadow that walks in, stops, and lifts one hand.
func _draw_visitor() -> void:
	var walk := minf(_visitor / 0.65, 1.0)
	var lift := smoothstep(0.7, 1.0, _visitor)
	var foot := Vector2(_visitor_x + (1.0 - walk) * 330.0, 420.0)
	var black := Color(0.01, 0.03, 0.03, 0.85 * minf(_visitor * 4.0, 1.0))
	var stride := sin(_visitor * 40.0) * 16.0 * (1.0 - floorf(walk))
	draw_line(foot + Vector2(-12, -120), foot + Vector2(-16 - stride, 0), black, 26.0)
	draw_line(foot + Vector2(12, -120), foot + Vector2(16 + stride, 0), black, 26.0)
	draw_colored_polygon(PackedVector2Array([foot + Vector2(-40, -240), foot + Vector2(40, -240), foot + Vector2(30, -110), foot + Vector2(-30, -110)]), black)
	PlaceholderArt.draw_ellipse(self, foot + Vector2(0, -272), 23, 30, black)
	draw_line(foot + Vector2(36, -232), foot + Vector2(48, -130), black, 18.0)
	var hand := foot + Vector2(-48, -130).lerp(Vector2(-92, -292), lift)
	draw_line(foot + Vector2(-36, -232), foot + Vector2(-66, -200 + 10 * lift), black, 18.0)
	draw_line(foot + Vector2(-66, -200 + 10 * lift), hand, black, 16.0)
	for finger in range(4):
		draw_line(hand, hand + Vector2(-12 + finger * 8, lerpf(18, -22, lift)), black, 5.0)
