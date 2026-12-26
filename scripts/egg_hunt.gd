class_name EggHunt
extends Node2D
## Painted eggs lying loose in the room. Together they count as one object in the
## list (the "basket"): when the last egg is found, the basket is collected.
##
## Put this node BEHIND the pieces of background that hide the eggs, which means
## above them in the scene tree. A few patterns become many different eggs,
## because each egg can have its own colour (egg_hues).

signal notice(title: String, message: String, wrong_sound: bool)

## The object in the list. It stays hidden until every egg has been found.
@export var basket: HiddenObject
@export var egg_positions: PackedVector2Array = PackedVector2Array()
@export var egg_rotations: PackedFloat32Array = PackedFloat32Array()
## Which picture of egg_textures each egg uses (0 = the first).
@export var egg_patterns: PackedInt32Array = PackedInt32Array()
## How far each egg's colour is turned: 0 = as painted, 0.5 = the opposite colour.
@export var egg_hues: PackedFloat32Array = PackedFloat32Array()
@export var egg_textures: Array[Texture2D] = []
## How tall an egg is in the room, in pixels.
@export var egg_height: float = 30.0
## Darkens the eggs to fit the light of the room.
@export var egg_tint: Color = Color.WHITE

@export_group("Messages")
@export var egg_title: String = "A painted egg!"
## The two %d are the number of eggs found and the total.
@export var egg_message: String = "Egg %d of %d in this room."
@export var done_title: String = "That is every egg in here!"
@export_multiline var done_message: String = "The painted eggs are in the basket."

const CLICK_PADDING := 6.0
const POP_SECONDS := 0.6

var _eggs: Array[Area2D] = []
var _found: Array[bool] = []
var _active: bool = false


func _ready() -> void:
	add_to_group("room_effects")
	if basket != null:
		basket.hide()
		basket.input_pickable = false
	for i in range(egg_positions.size()):
		_eggs.append(_make_egg(i))
		_found.append(false)
	_update_hint_anchor()


func start_effect() -> void:
	_active = true
	# A saved game where the eggs were already found.
	if basket != null and basket.is_collected:
		for i in range(_eggs.size()):
			_found[i] = true
			_eggs[i].input_pickable = false
			_eggs[i].hide()
		_update_hint_anchor()


func fade_out() -> void:
	_active = false
	for egg in _eggs:
		egg.input_pickable = false


func get_eggs() -> Array[Area2D]:
	return _eggs


func found_count() -> int:
	return _found.count(true)


func get_next_egg() -> Area2D:
	var index := _found.find(false)
	return _eggs[index] if index >= 0 else null


func collect_egg(index: int) -> bool:
	if index < 0 or index >= _eggs.size() or _found[index] or not _active or get_tree().paused:
		return false
	for effect in get_tree().get_nodes_in_group("room_effects"):
		if effect is BatColony and (effect as BatColony).is_swarming():
			(effect as BatColony).click_blocked.emit()
			return false
	_found[index] = true
	_eggs[index].input_pickable = false
	_set_cursor(false)
	_pop(_eggs[index])
	_update_hint_anchor()
	if found_count() < _eggs.size():
		AudioManager.play_sfx("collect")
		notice.emit(egg_title, egg_message % [found_count(), _eggs.size()], false)
	else:
		notice.emit(done_title, done_message, false)
		_collect_basket(_eggs[index].global_position)
	return true


func _collect_basket(at: Vector2) -> void:
	if basket == null or basket.is_collected:
		return
	# The basket shows for a moment where the last egg was.
	basket.global_position = at
	basket.reveal()
	basket.collect()


func _make_egg(index: int) -> Area2D:
	var texture: Texture2D = null
	if not egg_textures.is_empty():
		var pattern := egg_patterns[index] if index < egg_patterns.size() else index
		texture = egg_textures[pattern % egg_textures.size()]
	var hue := egg_hues[index] if index < egg_hues.size() else 0.0

	var egg := Area2D.new()
	egg.name = "Egg%d" % (index + 1)
	egg.position = egg_positions[index]
	egg.rotation = egg_rotations[index] if index < egg_rotations.size() else 0.0
	egg.modulate = egg_tint

	var egg_size := Vector2(egg_height * 0.76, egg_height)
	if texture != null:
		egg_size.x = egg_height * texture.get_width() / texture.get_height()
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.scale = Vector2.ONE * egg_height / texture.get_height()
		if not is_zero_approx(hue):
			var shader := Shader.new()
			shader.code = LookAlikes.RECOLOUR_SHADER
			sprite.material = ShaderMaterial.new()
			sprite.material.shader = shader
			sprite.material.set_shader_parameter("hue_shift", hue)
		egg.add_child(sprite)
	else:
		# Until the pictures exist: a plain coloured egg.
		var plain := Polygon2D.new()
		var outline := PackedVector2Array()
		for step in range(24):
			var direction := Vector2.from_angle(TAU * step / 24.0)
			var narrow := 0.86 if direction.y < 0.0 else 1.0
			outline.append(direction * egg_size / 2.0 * Vector2(narrow, 1.0))
		plain.polygon = outline
		plain.color = Color.from_hsv(fposmod(hue, 1.0), 0.65, 0.85)
		egg.add_child(plain)

	var shape := RectangleShape2D.new()
	shape.size = egg_size + Vector2.ONE * CLICK_PADDING * 2.0
	var collision := CollisionShape2D.new()
	collision.shape = shape
	egg.add_child(collision)
	add_child(egg)
	egg.input_event.connect(_on_egg_input.bind(index))
	egg.mouse_entered.connect(_on_egg_hovered.bind(true))
	egg.mouse_exited.connect(_on_egg_hovered.bind(false))
	return egg


func _pop(egg: Area2D) -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(egg, "scale", Vector2.ONE * 1.5, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(egg, "position:y", egg.position.y - 30.0, POP_SECONDS)
	tween.tween_property(egg, "modulate:a", 0.0, POP_SECONDS * 0.7).set_delay(POP_SECONDS * 0.3)
	tween.chain().tween_callback(egg.hide)


## The Hint button points at an egg that has not been found yet.
func _update_hint_anchor() -> void:
	if basket != null:
		basket.hint_anchor = get_next_egg()


func _on_egg_input(_viewport: Node, event: InputEvent, _shape_index: int, index: int) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		collect_egg(index)


func _on_egg_hovered(hovered: bool) -> void:
	_set_cursor(hovered and _active and not get_tree().paused)


func _set_cursor(pointing: bool) -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if pointing else Input.CURSOR_ARROW)


func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
