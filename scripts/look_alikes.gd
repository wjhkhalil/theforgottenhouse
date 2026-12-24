class_name LookAlikes
extends Node2D


















signal notice(title: String, message: String, wrong_sound: bool)


@export var decoy_of: Array[NodePath] = []

@export var decoy_positions: PackedVector2Array = PackedVector2Array()

@export var decoy_hues: PackedFloat32Array = PackedFloat32Array()

@export var decoy_saturations: PackedFloat32Array = PackedFloat32Array()

@export var decoy_tints: PackedColorArray = PackedColorArray()

## A look-alike can have a picture of its own, instead of a recoloured copy.
@export var decoy_textures: Array[Texture2D] = []
## What the message tells the player to compare.
@export var advice: String = "Compare the colour with the picture in your list."

@export var freeze_seconds: float = 4.0

@export var notice_cooldown: float = 2.0

const RECOLOUR_SHADER: = "shader_type canvas_item;\nuniform float hue_shift = 0.0;\nuniform float saturation = 1.0;\nuniform vec4 tint : source_color = vec4(1.0);\nvoid fragment() {\n\tconst mat3 to_yiq = mat3(vec3(0.299, 0.596, 0.211), vec3(0.587, -0.274, -0.523), vec3(0.114, -0.322, 0.312));\n\tconst mat3 to_rgb = mat3(vec3(1.0, 1.0, 1.0), vec3(0.956, -0.272, -1.106), vec3(0.621, -0.647, 1.703));\n\tvec3 yiq = to_yiq * COLOR.rgb;\n\tfloat angle = hue_shift * 6.2831853;\n\tfloat i = (yiq.y * cos(angle) - yiq.z * sin(angle)) * saturation;\n\tfloat q = (yiq.y * sin(angle) + yiq.z * cos(angle)) * saturation;\n\tCOLOR = vec4(clamp(to_rgb * vec3(yiq.x, i, q), 0.0, 1.0) * tint.rgb, COLOR.a);\n}\n"














var _active: bool = false

var _steady: bool = false

var _faded: bool = false

var _freeze_left: float = 0.0
var _time: float = 0.0
var _last_notice_time: float = -100.0
var _decoys: Array[Area2D] = []

var _targets: Array[HiddenObject] = []
var _blocker: Area2D
var _shader: Shader


func _ready() -> void :
	add_to_group("room_effects")
	_shader = Shader.new()
	_shader.code = RECOLOUR_SHADER


	_build.call_deferred()



func start_effect() -> void :
	_active = true
	_update_decoys()



func fade_out() -> void :
	_faded = true
	end_freeze()
	_update_decoys()






func decoy_count() -> int:
	return _decoys.size()



func get_decoy_position(index: int) -> Vector2:
	return _decoys[index].global_position



func get_decoy_target(index: int) -> HiddenObject:
	return _targets[index]



func is_frozen() -> bool:
	return _freeze_left > 0.0



func end_freeze() -> void :
	_freeze_left = 0.0
	if _blocker != null:
		_blocker.input_pickable = false



func steady(enabled: bool) -> void :
	_steady = enabled
	if enabled:
		end_freeze()
	_update_decoys()


func _process(delta: float) -> void :
	_time += delta
	if _freeze_left > 0.0:
		_freeze_left = maxf(_freeze_left - delta, 0.0)
		if _freeze_left == 0.0:
			end_freeze()
		queue_redraw()


func _build() -> void :
	for i in range(mini(decoy_of.size(), decoy_positions.size())):
		var target: = get_node_or_null(decoy_of[i]) as HiddenObject
		if target == null or target.data == null:
			continue
		var decoy: = Area2D.new()
		decoy.name = "LookAlike%d" % i
		decoy.input_pickable = false
		var picture: = _make_picture(target, i)
		decoy.add_child(picture)
		var collision: = CollisionShape2D.new()
		var source: = target.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if source != null and source.shape != null:
			collision.shape = source.shape.duplicate()
			collision.position = source.position
		else:
			var shape: = RectangleShape2D.new()
			shape.size = Vector2(40, 40)
			collision.shape = shape
		var own: = _own_texture(i)
		if own != null:
			var own_shape: = RectangleShape2D.new()
			own_shape.size = own.get_size() * target.texture_scale.abs() + Vector2.ONE * target.click_padding * 2.0
			collision.shape = own_shape
			decoy.modulate = target.modulate
		decoy.add_child(collision)
		add_child(decoy)
		decoy.position = decoy_positions[i]
		decoy.scale = target.scale
		decoy.rotation = target.rotation
		decoy.input_event.connect(_on_decoy_clicked.bind(i))
		target.collected.connect( func(_object: HiddenObject) -> void : _update_decoys())
		_decoys.append(decoy)
		_targets.append(target)

	_blocker = Area2D.new()
	_blocker.name = "ShakingHand"
	_blocker.input_pickable = false
	var room_shape: = RectangleShape2D.new()
	room_shape.size = Vector2(6000, 6000)
	var room_collision: = CollisionShape2D.new()
	room_collision.shape = room_shape
	_blocker.add_child(room_collision)
	add_child(_blocker)
	_blocker.input_event.connect(_on_frozen_click)
	_update_decoys()



func _own_texture(index: int) -> Texture2D:
	return decoy_textures[index] if index < decoy_textures.size() else null


func _make_picture(target: HiddenObject, index: int) -> Node2D:
	if _own_texture(index) != null:
		var own: = Sprite2D.new()
		own.texture = _own_texture(index)
		own.scale = target.texture_scale
		return own
	var picture: Node2D
	if target.data.texture != null:
		var sprite: = Sprite2D.new()
		sprite.texture = target.data.texture
		sprite.scale = target.texture_scale
		sprite.position = target.texture_offset
		picture = sprite
	else:
		var placeholder: = PlaceholderVisual.new()
		placeholder.style = target.data.placeholder_style
		picture = placeholder
	var recolour: = ShaderMaterial.new()
	recolour.shader = _shader
	recolour.set_shader_parameter("hue_shift", decoy_hues[index] if index < decoy_hues.size() else 0.33)
	recolour.set_shader_parameter("saturation", decoy_saturations[index] if index < decoy_saturations.size() else 1.0)
	recolour.set_shader_parameter("tint", decoy_tints[index] if index < decoy_tints.size() else Color.WHITE)
	picture.material = recolour
	return picture



func _update_decoys() -> void :
	for i in range(_decoys.size()):
		_decoys[i].input_pickable = _active and not _steady and not _faded and not _targets[i].is_collected


func _on_decoy_clicked(_viewport: Node, event: InputEvent, _shape_index: int, index: int) -> void :
	var click: = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return
	if is_frozen():
		return
	_freeze_left = freeze_seconds
	_blocker.input_pickable = true
	_last_notice_time = _time
	notice.emit("Not that one!", "It only looks like the %s. %s Your hand is shaking: wait a moment." % [_targets[index].data.display_name, advice], true)


func _on_frozen_click(_viewport: Node, event: InputEvent, _shape_index: int) -> void :
	var click: = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return
	if _time - _last_notice_time < notice_cooldown:
		return
	_last_notice_time = _time
	notice.emit("Steady...", "Your hand is still shaking. Wait a moment before you pick anything up.", false)


func _draw() -> void :
	if _freeze_left <= 0.0:
		return

	var pulse: = 0.16 + 0.06 * sin(_time * 9.0)
	var amount: = clampf(_freeze_left / 0.6, 0.0, 1.0) * pulse
	draw_rect(Rect2(-2000, -2000, 6000, 6000), Color(0.3, 0.05, 0.05, amount))
