class_name NoiseMeter
extends Node2D
## Somebody is asleep in the next room. Everything the player does makes some noise, and the noise
## fades away again by itself. A full bar wakes her: she stands listening behind the door, and
## nothing can be touched until she has settled. On her deaf side everything is quieter, and while
## the clock is striking she hears nothing at all.
## Put this node AFTER HiddenObjects in the scene, so the dark lies over the room.

signal notice(title: String, message: String, wrong_sound: bool)
signal woke

@export var room_size: Vector2 = Vector2(2560, 720)
@export_group("Noise")
@export var take_noise: float = 16.0
@export var open_noise: float = 26.0
@export var rattle_noise: float = 20.0
@export var wrong_noise: float = 40.0
## How much noise fades away each second. 100 is a full bar.
@export var fade_per_second: float = 9.0
@export_group("Deaf Side")
@export var deaf_until_x: float = 1150.0
@export var deaf_factor: float = 0.5
@export_group("Clock")
@export var strike_every: float = 40.0
@export var strike_seconds: float = 7.0
@export_group("Awake")
@export var awake_seconds: float = 7.0
@export var noise_after_waking: float = 25.0
## The gap under her door, where the light and her feet can be seen.
@export var door_rect: Rect2 = Rect2(2180, 196, 100, 276)

var noise: float = 0.0
var awake_left: float = 0.0

var _active: bool = false
var _time: float = 0.0
var _strike_time: float = 0.0
var _last_notice: float = -100.0
var _blocker: Area2D
var _layer: CanvasLayer
var _bar: ProgressBar
var _fill: StyleBoxFlat
var _label: Label


func _ready() -> void:
	add_to_group("room_effects")
	_blocker = Area2D.new()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = room_size
	collision.shape = shape
	_blocker.add_child(collision)
	_blocker.position = room_size / 2.0
	_blocker.input_pickable = false
	_blocker.input_event.connect(_on_blocker_clicked)
	add_child(_blocker)
	_build_bar()


func start_effect() -> void:
	if _active:
		return
	_active = true
	_layer.show()
	for child in get_node("%HiddenObjects").get_children():
		if child is HiddenObject:
			(child as HiddenObject).collected.connect(func(item: HiddenObject) -> void: make_noise(take_noise, item.position.x))
		elif child is OpenableContainer:
			var box := child as OpenableContainer
			box.opened.connect(func(which: OpenableContainer) -> void: make_noise(open_noise, which.position.x))
			box.locked_clicked.connect(func(which: OpenableContainer) -> void: make_noise(rattle_noise, which.position.x))
	var catcher := get_parent().get_node_or_null("MissCatcher") as MissCatcher
	if catcher != null:
		catcher.missed.connect(func(at: Vector2) -> void: make_noise(wrong_noise, (get_canvas_transform().affine_inverse() * at).x))


func fade_out() -> void:
	_active = false
	awake_left = 0.0
	_blocker.input_pickable = false
	_layer.hide()
	queue_redraw()


func is_striking() -> bool:
	return _strike_time > strike_every


func is_awake() -> bool:
	return awake_left > 0.0


func make_noise(amount: float, x: float) -> void:
	if not _active or is_awake() or is_striking():
		return
	noise = minf(noise + amount * (deaf_factor if x < deaf_until_x else 1.0), 100.0)
	if noise >= 100.0:
		_wake()


func _wake() -> void:
	awake_left = awake_seconds
	_blocker.input_pickable = true
	Haptics.wrong()
	AudioManager.play_sfx("bed_creak")
	woke.emit()
	# After the message of whatever made the noise.
	_say_awake.call_deferred()


func _say_awake() -> void:
	notice.emit("The bed creaks", "'Walter? Is that you?' There is a light under her door. Stand still, and don't touch anything.", true)


func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	var was_striking := is_striking()
	_strike_time += delta
	if is_striking() and not was_striking:
		AudioManager.play_sfx("clock_strike", "hint")
	if _strike_time > strike_every + strike_seconds:
		_strike_time = 0.0
	if is_awake():
		awake_left -= delta
		if awake_left <= 0.0:
			noise = noise_after_waking
			_blocker.input_pickable = false
	else:
		noise = maxf(noise - fade_per_second * delta, 0.0)
	_update_bar()
	queue_redraw()


func _on_blocker_clicked(_viewport: Node, event: InputEvent, _shape: int) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused or _time - _last_notice < 2.0:
		return
	_last_notice = _time
	notice.emit("Not now", "She is listening. Wait until the light under the door goes out.", false)


func _build_bar() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 2
	add_child(_layer)
	_layer.hide()
	var panel := PanelContainer.new()
	panel.theme = load("res://resources/ui/game_theme.tres")
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color(0.07, 0.08, 0.13, 0.9)
	paper.border_color = Color(0.6, 0.48, 0.32)
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(8)
	paper.set_content_margin_all(9)
	panel.add_theme_stylebox_override("panel", paper)
	_layer.add_child(panel)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.custom_minimum_size = Vector2(250, 18)
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.02, 0.02, 0.04)
	back.set_corner_radius_all(5)
	_fill = back.duplicate()
	_bar.add_theme_stylebox_override("background", back)
	_bar.add_theme_stylebox_override("fill", _fill)
	row.add_child(_bar)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.custom_minimum_size = Vector2(212, 0)
	_label.add_theme_font_size_override("font_size", 16)
	row.add_child(_label)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.position += Vector2(96, -14)


func _update_bar() -> void:
	_bar.value = 100.0 if is_awake() else noise
	var level := noise / 100.0
	_fill.bg_color = Color(0.45, 0.72, 0.45).lerp(Color(0.95, 0.7, 0.25), minf(level * 2.0, 1.0)).lerp(Color(0.85, 0.2, 0.15), maxf(level * 2.0 - 1.0, 0.0))
	if is_awake():
		_label.text = "She is awake!"
	elif is_striking():
		_fill.bg_color = Color(0.45, 0.6, 0.85)
		_label.text = "The clock is striking"
	elif level > 0.66:
		_label.text = "She turns over..."
	elif level > 0.33:
		_label.text = "She stirs..."
	else:
		_label.text = "She is asleep"


func _draw() -> void:
	if not _active or not is_awake():
		return
	var strength := minf(minf(awake_left, awake_seconds - awake_left) * 3.0, 1.0)
	draw_rect(Rect2(Vector2(-60, -60), room_size + Vector2(120, 120)), Color(0.01, 0.01, 0.03, 0.8 * strength))
	var light := Color(1.0, 0.8, 0.45, strength)
	draw_rect(door_rect, light, false, 3.0)
	draw_rect(Rect2(door_rect.position.x, door_rect.end.y - 6, door_rect.size.x, 7), light)
	var spill := door_rect.end.y
	draw_colored_polygon(PackedVector2Array([Vector2(door_rect.position.x, spill), Vector2(door_rect.end.x, spill),
			Vector2(door_rect.end.x - 40, spill + 150), Vector2(door_rect.position.x - 260, spill + 150)]), Color(light, 0.16 * strength))
	# Two feet stop behind the door.
	var walk := door_rect.get_center().x + sin(_time * 1.4) * 20.0
	for foot: float in [-15.0, 15.0]:
		draw_rect(Rect2(walk + foot - 7, spill - 6, 14, 7), Color(0.04, 0.03, 0.04, strength))
