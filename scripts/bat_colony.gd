class_name BatColony
extends Node2D













signal stirred

signal swarm_started

signal click_blocked


@export var roosts: PackedVector2Array = PackedVector2Array([
	Vector2(206, 118), Vector2(240, 118), Vector2(470, 118), Vector2(504, 118), Vector2(538, 118), 
	Vector2(742, 118), Vector2(776, 118), Vector2(900, 118), Vector2(934, 118), Vector2(968, 118), 
])

@export var misses_to_wake: int = 2

@export var forget_seconds: float = 6.0

@export var swarm_seconds: float = 4.0

@export var settle_seconds: float = 1.5

@export var flight_rect: Rect2 = Rect2(80, 60, 1120, 520)

@export var tap_tolerance: float = 14.0

@export_group("Painted art")
## With both pictures here, birds sit on the roosts in place of hanging bats.
## The birds in both pictures must face right.
@export var resting_texture: Texture2D
@export var flying_texture: Texture2D
@export var resting_height: float = 34.0
@export var flying_height: float = 52.0
## How dark the room gets while they fly.
@export_range(0.0, 1.0) var swarm_shade: float = 0.3
## Where they leave the room when it is complete.
@export var exit_point: Vector2 = Vector2(640, 250)

@export_group("Messages")
@export var stir_title: String = "The bats stir..."
@export_multiline var stir_message: String = "Careful! Clicking on empty spots disturbs them. Once more and they'll wake."
@export var wake_title: String = "The bats wake up!"
@export_multiline var wake_message: String = "They swoop all around the loft. Wait for them to settle before you pick anything up."
@export var blocked_title: String = "The bats are in the way!"
@export_multiline var blocked_message: String = "Wait a moment for them to settle back under the beam."

enum State{ROOSTING, SWARMING, SETTLING, GONE}

var state: State = State.ROOSTING

var _misses: Array[float] = []
var _active: bool = false
var _time: float = 0.0
var _state_time: float = 0.0
var _stir_time: float = -10.0
var _press_position: Vector2 = Vector2.INF
var _bat_positions: PackedVector2Array = PackedVector2Array()
var _last_positions: PackedVector2Array = PackedVector2Array()
var _miss_catcher: Area2D
var _blocker: Area2D


func _ready() -> void :
	add_to_group("room_effects")
	_bat_positions = roosts.duplicate()
	_blocker = _make_area(false)
	add_child(_blocker)
	_blocker.input_event.connect(_on_blocker_clicked)
	_miss_catcher = _make_area(true)
	_miss_catcher.input_event.connect(_on_empty_spot_input)


	_add_miss_catcher.call_deferred()


func _make_area(pickable: bool) -> Area2D:
	var area: = Area2D.new()
	area.input_pickable = pickable
	var shape: = RectangleShape2D.new()
	shape.size = Vector2(4000, 4000)
	var collision: = CollisionShape2D.new()
	collision.shape = shape
	area.add_child(collision)
	return area


func _add_miss_catcher() -> void :
	var room: = get_parent()
	_miss_catcher.name = "BatMissCatcher"
	room.add_child(_miss_catcher)
	var hidden_objects: = room.get_node_or_null("HiddenObjects")
	if hidden_objects != null:
		room.move_child(_miss_catcher, hidden_objects.get_index())



func start_effect() -> void :
	_active = true



func fade_out() -> void :
	_active = false
	_set_state(State.GONE)
	_blocker.input_pickable = false


func is_swarming() -> bool:
	return state == State.SWARMING or state == State.SETTLING



func wake() -> void :
	if state == State.GONE:
		return
	_misses.clear()
	_set_state(State.SWARMING)
	swarm_started.emit()



func settle_now() -> void :
	if state == State.GONE:
		return
	_misses.clear()
	_set_state(State.ROOSTING)



func register_miss() -> bool:
	if not _active or state != State.ROOSTING:
		return false
	_forget_old_misses()
	_misses.append(_time)
	if _misses.size() >= misses_to_wake:
		wake()
		return true
	_stir_time = _time
	stirred.emit()
	return false


func _set_state(new_state: State) -> void :
	state = new_state
	_state_time = 0.0
	_blocker.input_pickable = new_state == State.SWARMING or new_state == State.SETTLING


func _forget_old_misses() -> void :
	while not _misses.is_empty() and _time - _misses[0] > forget_seconds:
		_misses.remove_at(0)


func _process(delta: float) -> void :
	_time += delta
	_state_time += delta
	if state == State.SWARMING and _state_time >= swarm_seconds:
		_set_state(State.SETTLING)
	elif state == State.SETTLING and _state_time >= settle_seconds:
		_set_state(State.ROOSTING)
	_last_positions = _bat_positions.duplicate()
	_update_bat_positions()
	queue_redraw()


func _update_bat_positions() -> void :
	for i in range(roosts.size()):
		var flying: = _flight_position(i)
		match state:
			State.ROOSTING:
				_bat_positions[i] = roosts[i]
			State.SWARMING:

				_bat_positions[i] = roosts[i].lerp(flying, clampf(_state_time / 0.5, 0.0, 1.0))
			State.SETTLING:
				_bat_positions[i] = flying.lerp(roosts[i], clampf(_state_time / settle_seconds, 0.0, 1.0))
			State.GONE:

				var t: = clampf(_state_time / 1.5, 0.0, 1.0)
				_bat_positions[i] = roosts[i].lerp(exit_point, t)



func _flight_position(i: int) -> Vector2:
	var speed: = 0.9 + (i % 4) * 0.17
	var t: = _time * speed + i * 1.7
	var centre: = flight_rect.get_center()
	var reach: = flight_rect.size * 0.45
	return centre + Vector2(sin(t) * reach.x, sin(t * 2.0 + i) * reach.y * 0.8)


func _input(event: InputEvent) -> void :




	var click: = event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		_press_position = Vector2.INF



func _on_empty_spot_input(_viewport: Node, event: InputEvent, _shape_index: int) -> void :
	var click: = event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return
	if click.pressed:
		_press_position = click.position
	elif _press_position != Vector2.INF:
		if click.position.distance_to(_press_position) <= tap_tolerance:
			register_miss()
		_press_position = Vector2.INF


func _on_blocker_clicked(_viewport: Node, event: InputEvent, _shape_index: int) -> void :
	var click: = event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT and is_swarming():
		click_blocked.emit()


func _draw() -> void :
	if state == State.GONE and _state_time > 1.5:
		return

	if is_swarming():
		var shade: = swarm_shade if state == State.SWARMING else swarm_shade * (1.0 - _state_time / settle_seconds)
		draw_rect(Rect2(-200, -200, 1680, 1120), Color(0, 0, 0, shade))
	if resting_texture != null and flying_texture != null:
		_draw_birds()
		return
	for i in range(roosts.size()):
		if state == State.ROOSTING:

			var shiver: = sin(_time * 40.0 + i) * 2.0 if _time - _stir_time < 1.2 else 0.0
			draw_set_transform(_bat_positions[i] + Vector2(shiver, 0), 0.0, Vector2(1.3, 1.3))
			_draw_hanging_bat(Vector2.ZERO)
		else:
			draw_set_transform(_bat_positions[i], sin(_time * 3.0 + i) * 0.25, Vector2(1.8, 1.8))
			_draw_flying_bat(Vector2.ZERO, _time * 14.0 + i)
	draw_set_transform(Vector2.ZERO)



## Birds sit with their feet on the roost, and face the way they fly.
func _draw_birds() -> void :
	for i in range(roosts.size()):
		var resting: = state == State.ROOSTING
		var texture: = resting_texture if resting else flying_texture
		var fit: = (resting_height if resting else flying_height) / texture.get_height()
		var facing: = 1.0 if i % 2 == 0 else -1.0
		var turn: = 0.0
		var flap: = 1.0
		if resting:
			if _time - _stir_time < 1.2:
				turn = sin(_time * 30.0 + i) * 0.08
		else:
			var velocity: = _bat_positions[i] - _last_positions[i] if i < _last_positions.size() else Vector2.ZERO
			if absf(velocity.x) > 0.01:
				facing = signf(velocity.x)
			turn = sin(_time * 3.0 + i) * 0.12
			flap = 0.78 + 0.22 * sin(_time * 16.0 + i * 1.3)
		draw_set_transform(_bat_positions[i], turn, Vector2(fit * facing, fit * flap))
		var size: = texture.get_size()
		draw_texture(texture, Vector2( - size.x / 2.0, - size.y if resting else - size.y / 2.0))
	draw_set_transform(Vector2.ZERO)


func _draw_hanging_bat(at: Vector2) -> void :
	var body: = Color(0.1, 0.08, 0.09)
	draw_line(at + Vector2(-2, -10), at + Vector2(-2, -14), body, 1.5)
	draw_line(at + Vector2(2, -10), at + Vector2(2, -14), body, 1.5)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-6, -10), at + Vector2(6, -10), at + Vector2(5, 4), 
		at + Vector2(0, 9), at + Vector2(-5, 4)]), body)

	draw_colored_polygon(PackedVector2Array([at + Vector2(-4, 6), at + Vector2(-5, 12), at + Vector2(-1, 8)]), body)
	draw_colored_polygon(PackedVector2Array([at + Vector2(4, 6), at + Vector2(5, 12), at + Vector2(1, 8)]), body)

	draw_line(at + Vector2(-5, -8), at + Vector2(-4, 4), Color(0.45, 0.48, 0.58, 0.8), 1.0)



func _draw_flying_bat(at: Vector2, flap_phase: float) -> void :
	var body: = Color(0.06, 0.05, 0.06)
	var flap: = sin(flap_phase) * 9.0
	var colors: = PackedColorArray([body, body, body])
	for side in [-1.0, 1.0]:

		var root: = at + Vector2(side * 3, -2)
		var elbow: = at + Vector2(side * 12, -6 - flap)
		var tip: = at + Vector2(side * 22, -2 - flap * 0.6)
		draw_primitive(PackedVector2Array([root, elbow, tip]), colors, PackedVector2Array())
		draw_primitive(PackedVector2Array([root, tip, at + Vector2(side * 10, 3)]), colors, PackedVector2Array())
	PlaceholderArt.draw_ellipse(self, at, 4, 6, body)
	draw_circle(at + Vector2(-1.5, -3), 0.8, Color(0.8, 0.3, 0.2))
	draw_circle(at + Vector2(1.5, -3), 0.8, Color(0.8, 0.3, 0.2))
