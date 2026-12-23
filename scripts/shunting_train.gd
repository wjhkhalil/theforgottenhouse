class_name ShuntingTrain
extends Node2D
## A goods engine that shunts three open wagons in and out of the room, over and over.
## The objects in the wagons can only be picked up while the wagons stand still.
## Put this node BEFORE HiddenObjects in the scene: the objects then sit inside the wagons.

signal notice(title: String, message: String, wrong_sound: bool)

enum State { AWAY, ARRIVING, STOPPED, LEAVING }

const FRONT_Z := 1

@export_group("Cargo")
## Objects that ride in the wagons. Place them in the scene where they are when the train is STOPPED.
@export var cargo: Array[NodePath] = []

@export_group("Train")
## Middle of each wagon when the train is stopped.
@export var wagon_stops: PackedFloat32Array = PackedFloat32Array([1060, 1330, 1600])
@export var wagon_size: Vector2 = Vector2(244, 66)
## Middle of the engine when the train is stopped.
@export var engine_stop: float = 1890.0
@export var rail_y: float = 686.0
## How far to the right the train goes to be completely out of the room.
@export var away_distance: float = 1720.0

@export_group("Timing")
@export var arrive_seconds: float = 6.0
@export var stop_seconds: float = 8.0
@export var leave_seconds: float = 6.0
@export var min_away_seconds: float = 6.0
@export var max_away_seconds: float = 10.0
@export var notice_cooldown: float = 2.5

@export_group("Artwork")
## Final art. Leave empty to use the drawing. The front picture covers the bottom of the cargo.
@export var wagon_back_texture: Texture2D
@export var wagon_front_texture: Texture2D
@export var engine_texture: Texture2D

var state: State = State.AWAY
var offset: float = 0.0

var _state_time: float = 1.5
var _active: bool = false
var _holding: bool = false
var _time: float = 0.0
var _last_notice_time: float = -100.0
var _objects: Array[HiddenObject] = []
var _homes: PackedVector2Array = PackedVector2Array()
var _blockers: Array[Area2D] = []
var _front: Node2D


func _ready() -> void:
	add_to_group("room_effects")
	offset = away_distance
	_front = Node2D.new()
	_front.name = "WagonFronts"
	_front.z_index = FRONT_Z
	_front.draw.connect(_draw_fronts)
	add_child(_front)
	_setup_cargo.call_deferred()


func start_effect() -> void:
	_active = true


func fade_out() -> void:
	_active = false


func is_stopped() -> bool:
	return state == State.STOPPED


## For the tests: jump straight to a state and stay there until hold(false).
func hold(enabled: bool) -> void:
	_holding = enabled


func set_state(new_state: State) -> void:
	state = new_state
	match state:
		State.AWAY:
			_state_time = randf_range(min_away_seconds, max_away_seconds)
		State.ARRIVING:
			_state_time = arrive_seconds
			AudioManager.play_sfx("train_arrive")
		State.STOPPED:
			_state_time = stop_seconds
		State.LEAVING:
			_state_time = leave_seconds
			AudioManager.play_sfx("train_leave")
	_apply()


func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	if not _holding:
		_state_time -= delta
		if _state_time <= 0.0:
			set_state((state + 1) % State.size() as State)
			return
	_apply()


func _apply() -> void:
	match state:
		State.AWAY:
			offset = away_distance
		State.ARRIVING:
			# Fast at first, then the brakes.
			offset = away_distance * pow(clampf(_state_time / arrive_seconds, 0.0, 1.0), 2.0)
		State.STOPPED:
			offset = 0.0
		State.LEAVING:
			offset = away_distance * pow(1.0 - clampf(_state_time / leave_seconds, 0.0, 1.0), 2.0)
	for i in range(_objects.size()):
		var item := _objects[i]
		var blocker := _blockers[i]
		if item.is_collected:
			blocker.input_pickable = false
			continue
		item.position = _homes[i] + Vector2(offset, 0)
		item.set_reachable(is_stopped())
		blocker.global_position = item.global_position
		blocker.input_pickable = not is_stopped()
	queue_redraw()
	_front.queue_redraw()


func _setup_cargo() -> void:
	for path in cargo:
		var item := get_node_or_null(path) as HiddenObject
		if item == null:
			push_warning("ShuntingTrain: no object at '%s'." % path)
			continue
		# Hints point at the place where the wagon stops, even while the train is away.
		var anchor := Node2D.new()
		add_child(anchor)
		anchor.global_position = item.global_position
		item.hint_anchor = anchor
		item.hint_at_anchor = true
		_objects.append(item)
		_homes.append(item.position)
		_blockers.append(_make_blocker(item))
	_apply()


## Catches clicks on a moving object, so the player gets a reason instead of a "miss".
func _make_blocker(item: HiddenObject) -> Area2D:
	var blocker := Area2D.new()
	blocker.z_index = FRONT_Z + 1
	var collision := CollisionShape2D.new()
	var source := item.get_node("CollisionShape2D") as CollisionShape2D
	collision.shape = source.shape.duplicate()
	collision.position = source.position
	blocker.add_child(collision)
	add_child(blocker)
	blocker.input_event.connect(_on_moving_object_clicked)
	return blocker


func _on_moving_object_clicked(_viewport: Node, event: InputEvent, _shape_index: int) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return
	if not _active or is_stopped() or _time - _last_notice_time < notice_cooldown:
		return
	_last_notice_time = _time
	notice.emit("Too fast", "Wait for the wagons to stop, then reach in.", false)


func _draw() -> void:
	if offset >= away_distance:
		return
	for stop in wagon_stops:
		_draw_wagon_back(stop + offset)
	_draw_engine(engine_stop + offset)


func _draw_wagon_back(x: float) -> void:
	var box := _wagon_box(x)
	if wagon_back_texture != null:
		draw_texture_rect(wagon_back_texture, Rect2(box.position - Vector2(0, 26), box.size + Vector2(0, 26)), false)
		return
	# The far side and the dark inside, seen over the near boards.
	draw_rect(Rect2(box.position + Vector2(6, -22), Vector2(box.size.x - 12, 30)), Color(0.13, 0.09, 0.07))
	draw_rect(Rect2(box.position + Vector2(6, -24), Vector2(box.size.x - 12, 5)), Color(0.27, 0.2, 0.15))
	# Rubble from the mill.
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in range(16):
		var at := box.position + Vector2(rng.randf_range(16, box.size.x - 16), rng.randf_range(-7, 5))
		var shade := rng.randf_range(0.1, 0.2)
		draw_circle(at, rng.randf_range(7, 13), Color(shade * 1.15, shade, shade * 0.95))


func _draw_fronts() -> void:
	if offset >= away_distance:
		return
	for stop in wagon_stops:
		_draw_wagon_front(stop + offset)


func _draw_wagon_front(x: float) -> void:
	var box := _wagon_box(x)
	if wagon_front_texture != null:
		_front.draw_texture_rect(wagon_front_texture, Rect2(box.position, Vector2(box.size.x, rail_y - box.position.y)), false)
		return
	var iron := Color(0.12, 0.12, 0.14)
	_front.draw_rect(Rect2(box.end.x - 2, box.end.y - 14, 32, 6), iron)
	_front.draw_rect(box, Color(0.3, 0.19, 0.14))
	for plank in range(1, 4):
		var y := box.position.y + plank * box.size.y / 4.0
		_front.draw_line(Vector2(box.position.x, y), Vector2(box.end.x, y), Color(0.16, 0.1, 0.08), 2.0)
	_front.draw_rect(Rect2(box.position, Vector2(box.size.x, 4)), Color(0.45, 0.32, 0.24))
	for strap: float in [0.0, 0.32, 0.64, 0.97]:
		_front.draw_rect(Rect2(box.position.x + strap * box.size.x, box.position.y, 7, box.size.y), iron)
	# The family's crane bird, painted on the boards.
	var badge := box.get_center()
	_front.draw_arc(badge, 16, 0, TAU, 24, Color(0.75, 0.68, 0.52, 0.6), 2.0, true)
	_front.draw_polyline(PackedVector2Array([badge + Vector2(-9, -6), badge + Vector2(-2, -9), badge + Vector2(-1, 0),
			badge + Vector2(8, 3), badge + Vector2(1, 5), badge + Vector2(1, 12)]), Color(0.75, 0.68, 0.52, 0.7), 2.0, true)
	for wheel: float in [-0.32, 0.32]:
		_draw_wheel(_front, Vector2(x + wheel * box.size.x, rail_y - 16), 16)


func _draw_engine(x: float) -> void:
	var foot := rail_y
	if engine_texture != null:
		draw_texture_rect(engine_texture, Rect2(x - 150, foot - 170, 300, 170), false)
		_draw_smoke(Vector2(x + 99, foot - 162))
		return
	var body := Color(0.09, 0.13, 0.12)
	var trim := Color(0.55, 0.42, 0.2)
	draw_rect(Rect2(x - 140, foot - 42, 280, 14), Color(0.07, 0.07, 0.08))
	draw_rect(Rect2(x - 130, foot - 100, 170, 60), body)
	draw_rect(Rect2(x - 130, foot - 100, 170, 5), body.lightened(0.18))
	draw_rect(Rect2(x - 90, foot - 100, 4, 60), trim)
	draw_rect(Rect2(x - 20, foot - 100, 4, 60), trim)
	draw_rect(Rect2(x - 116, foot - 140, 22, 42), body)
	draw_rect(Rect2(x - 121, foot - 146, 32, 8), body.lightened(0.15))
	draw_circle(Vector2(x - 45, foot - 102), 14, trim)
	draw_rect(Rect2(x + 40, foot - 142, 92, 102), body)
	draw_rect(Rect2(x + 32, foot - 150, 108, 9), body.lightened(0.12))
	draw_rect(Rect2(x + 58, foot - 128, 52, 34), Color(0.95, 0.58, 0.24))
	draw_circle(Vector2(x - 134, foot - 88), 7, Color(1.0, 0.9, 0.65))
	draw_circle(Vector2(x - 134, foot - 88), 24, Color(1.0, 0.85, 0.5, 0.15))
	for wheel: float in [-95, -38, 20, 92]:
		_draw_wheel(self, Vector2(x + wheel, foot - 21), 21)
	_draw_smoke(Vector2(x - 105, foot - 150))


func _draw_smoke(from: Vector2) -> void:
	for puff in range(6):
		var age := fmod(_time * 0.45 + puff / 6.0, 1.0)
		draw_circle(from + Vector2(age * 60 + sin(puff * 2.1) * 8, -age * 130), 9 + age * 30,
				Color(0.72, 0.74, 0.78, 0.2 * (1.0 - age)))


func _draw_wheel(canvas: Node2D, at: Vector2, radius: float) -> void:
	canvas.draw_circle(at, radius, Color(0.08, 0.08, 0.09))
	canvas.draw_arc(at, radius - 2, 0, TAU, 28, Color(0.36, 0.36, 0.38), 2.5, true)
	for spoke in range(4):
		var direction := Vector2.from_angle(offset / radius + PI * spoke / 4.0) * (radius - 3)
		canvas.draw_line(at - direction, at + direction, Color(0.27, 0.27, 0.29), 2.0)


func _wagon_box(x: float) -> Rect2:
	return Rect2(x - wagon_size.x / 2.0, rail_y - 28 - wagon_size.y, wagon_size.x, wagon_size.y)
