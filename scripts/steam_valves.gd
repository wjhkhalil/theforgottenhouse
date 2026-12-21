class_name SteamValves
extends Node2D

















signal notice(title: String, message: String, wrong_sound: bool)


@export var jet_zones: Array[Rect2] = [Rect2(60, 100, 240, 460), Rect2(370, 100, 240, 460), Rect2(680, 100, 240, 460)]

@export var valve_positions: PackedVector2Array = PackedVector2Array([Vector2(335, 300), Vector2(645, 300), Vector2(955, 300)])


@export var steam_top: float = 62.0

@export var max_shut: int = 2

@export var valve_radius: float = 24.0

@export var notice_cooldown: float = 2.5

const VALVE_RED: = Color(0.72, 0.12, 0.1)
const STEAM_SHADER: = preload("res://scripts/steam_jet.gdshader")

var _shut: Array[bool] = []

var _shut_order: Array[int] = []

var _strength: Array[float] = []

var _wheel_turn: Array[float] = []

var _all_shut: bool = false

var _faded: bool = false
var _time: float = 0.0
var _last_notice_time: float = -100.0
var _blockers: Array[Area2D] = []

var _clouds: Array[Sprite2D] = []


func _ready() -> void :
	add_to_group("room_effects")
	for i in range(jet_zones.size()):
		_shut.append(false)
		_strength.append(1.0)
		_wheel_turn.append(0.0)
		var blocker: = Area2D.new()
		blocker.name = "Jet%d" % i
		var shape: = RectangleShape2D.new()
		shape.size = jet_zones[i].size
		var collision: = CollisionShape2D.new()
		collision.shape = shape
		blocker.add_child(collision)
		add_child(blocker)
		blocker.position = jet_zones[i].get_center()
		blocker.input_event.connect(_on_steam_clicked)
		_blockers.append(blocker)
	_build_clouds()

	for i in range(mini(valve_positions.size(), jet_zones.size())):
		var valve: = Area2D.new()
		valve.name = "Valve%d" % i
		var circle: = CircleShape2D.new()
		circle.radius = valve_radius
		var collision: = CollisionShape2D.new()
		collision.shape = circle
		valve.add_child(collision)
		add_child(valve)
		valve.position = valve_positions[i]
		valve.input_event.connect(_on_valve_clicked.bind(i))
	_update_jets()




func _build_clouds() -> void :
	var noise: = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.012
	noise.fractal_octaves = 5
	var texture: = NoiseTexture2D.new()
	texture.width = 256
	texture.height = 256
	texture.seamless = true
	texture.noise = noise
	for i in range(jet_zones.size()):
		var cloud: = Sprite2D.new()
		cloud.name = "Steam%d" % i
		cloud.texture = texture
		cloud.centered = false
		var area: = jet_zones[i]
		if steam_top < area.position.y:
			area = Rect2(area.position.x, steam_top, area.size.x, area.end.y - steam_top)
		cloud.position = area.position
		cloud.scale = area.size / Vector2(texture.width, texture.height)
		cloud.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		cloud.show_behind_parent = true
		var steam: = ShaderMaterial.new()
		steam.shader = STEAM_SHADER
		steam.set_shader_parameter("zone_size", area.size)
		steam.set_shader_parameter("seed", i * 0.37)
		cloud.material = steam
		add_child(cloud)
		_clouds.append(cloud)



func fade_out() -> void :
	_faded = true
	_update_jets()






func jet_count() -> int:
	return jet_zones.size()



func is_shut(index: int) -> bool:
	return _all_shut or _faded or (index >= 0 and index < _shut.size() and _shut[index])



func get_valve_position(index: int) -> Vector2:
	return to_global(valve_positions[index])



func is_in_steam(world_position: Vector2) -> bool:
	var local: = to_local(world_position)
	for i in range(jet_zones.size()):
		if not is_shut(i) and jet_zones[i].has_point(local):
			return true
	return false



func turn_valve(index: int) -> void :
	if index < 0 or index >= _shut.size() or _faded:
		return
	AudioManager.play_sfx("click")
	if _shut[index]:
		_shut[index] = false
		_shut_order.erase(index)
	else:
		if _shut_order.size() >= max_shut:

			var blown: int = _shut_order.pop_front()
			_shut[blown] = false
			notice.emit("The boiler groans!", "It will only stand %d jets shut at once. The first one you shut has blown open again." % max_shut, true)
		_shut[index] = true
		_shut_order.append(index)
	_update_jets()



func shut_everything(enabled: bool) -> void :
	_all_shut = enabled
	_update_jets()


func _process(delta: float) -> void :
	_time += delta
	for i in range(_strength.size()):
		_strength[i] = move_toward(_strength[i], 0.0 if is_shut(i) else 1.0, delta * 2.5)
		_wheel_turn[i] = move_toward(_wheel_turn[i], 1.0 if (_shut[i] or _all_shut) else 0.0, delta * 3.0)
		if i < _clouds.size():
			_clouds[i].visible = _strength[i] > 0.01
			(_clouds[i].material as ShaderMaterial).set_shader_parameter("strength", _strength[i])
	queue_redraw()


func _update_jets() -> void :
	for i in range(_blockers.size()):
		_blockers[i].input_pickable = not is_shut(i)


func _on_valve_clicked(_viewport: Node, event: InputEvent, _shape_index: int, index: int) -> void :
	var click: = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return
	turn_valve(index)


func _on_steam_clicked(_viewport: Node, event: InputEvent, _shape_index: int) -> void :
	var click: = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return

	if _time - _last_notice_time < notice_cooldown:
		return
	_last_notice_time = _time
	notice.emit("Scalding steam!", "You can't reach through the jet. Shut it with the red valve wheel beside it.", true)


func _draw() -> void :

	for i in range(mini(valve_positions.size(), jet_zones.size())):
		_draw_valve(valve_positions[i], _wheel_turn[i], is_shut(i))



func _draw_valve(at: Vector2, turn: float, shut: bool) -> void :
	draw_circle(at, valve_radius + 3.0, Color(0, 0, 0, 0.35))
	draw_arc(at, valve_radius - 3.0, 0.0, TAU, 32, VALVE_RED, 6.0, true)
	for spoke in range(4):
		var direction: = Vector2.from_angle(turn * PI * 0.75 + spoke * PI / 2.0)
		draw_line(at - direction * 3.0, at + direction * (valve_radius - 4.0), VALVE_RED.darkened(0.15), 4.0)
	draw_circle(at, 5.0, Color(0.75, 0.6, 0.3))
	draw_arc(at, valve_radius - 3.0, -2.5, -1.4, 8, Color(1, 1, 1, 0.45), 2.0, true)

	var tag: = Rect2(at.x - 19, at.y + valve_radius + 5, 38, 13)
	draw_rect(tag, Color(0.2, 0.5, 0.25) if shut else Color(0.15, 0.13, 0.12))
	var text: = "SHUT" if shut else "OPEN"
	var font: = ThemeDB.fallback_font
	var width: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	draw_string(font, Vector2(at.x - width / 2.0, tag.position.y + 10), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.95, 0.92, 0.8))
