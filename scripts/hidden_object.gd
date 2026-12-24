@tool
class_name HiddenObject
extends Area2D
















signal collected(hidden_object: HiddenObject)
## Clicked while it still has to wait (see held_back).
signal held_back_clicked


@export var data: HiddenObjectData:
	set(value):
		data = value
		_refresh_visuals()

@export_group("Replacement Art Placement")

@export var texture_scale: Vector2 = Vector2.ONE:
	set(value):
		texture_scale = value
		_refresh_visuals()

@export var texture_offset: Vector2 = Vector2.ZERO:
	set(value):
		texture_offset = value
		_refresh_visuals()

@export var click_size: Vector2 = Vector2.ZERO:
	set(value):
		click_size = value
		_refresh_visuals()

@export var click_padding: float = 4.0:
	set(value):
		click_padding = value
		_refresh_visuals()


var is_collected: bool = false
## True while this object can be seen but not taken yet. Hints skip it.
var held_back: bool = false


var hint_anchor: Node2D = null

var _is_hovered: bool = false

var _effect_progress: float = -1.0

@onready var _visual_root: Node2D = $VisualRoot
@onready var _placeholder_visual: PlaceholderVisual = $VisualRoot / PlaceholderVisual
@onready var _texture_sprite: Sprite2D = $VisualRoot / TextureSprite
@onready var _collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void :
	_refresh_visuals()
	if Engine.is_editor_hint():
		return

	add_to_group("hidden_objects")
	input_event.connect(_on_input_event)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

	if data == null:
		push_warning("HiddenObject '%s' has no data resource assigned." % name)
	else:
		visible = data.starts_visible
	input_pickable = visible


func _exit_tree() -> void :

	if _is_hovered and not Engine.is_editor_hint():
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)



func reveal() -> void :
	if is_collected:
		return
	show()
	input_pickable = true




func restore_collected() -> void :
	is_collected = true
	input_pickable = false
	hide()



func collect() -> void :
	if is_collected:
		return
	if not is_visible_in_tree() or get_tree().paused:
		return

	if held_back:
		held_back_clicked.emit()
		return
	is_collected = true
	input_pickable = false
	_set_hovered(false)
	collected.emit(self)
	_play_collect_effect()



func set_reachable(reachable: bool) -> void :
	if Engine.is_editor_hint():
		return
	input_pickable = reachable and visible and not is_collected
	if not input_pickable:
		_set_hovered(false)



func get_hint_position() -> Vector2:
	if not visible and hint_anchor != null:
		return hint_anchor.global_position
	return global_position


func _on_input_event(_viewport: Node, event: InputEvent, _shape_index: int) -> void :
	var mouse_event: = event as InputEventMouseButton
	if mouse_event == null:
		return
	if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
		collect()


func _on_mouse_entered() -> void :
	if not is_collected and not get_tree().paused:
		_set_hovered(true)


func _on_mouse_exited() -> void :
	_set_hovered(false)



func _set_hovered(hovered: bool) -> void :
	_is_hovered = hovered
	var alpha: = _visual_root.modulate.a
	if hovered:
		_visual_root.modulate = Color(1.3, 1.25, 1.12, alpha)
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	else:
		_visual_root.modulate = Color(1, 1, 1, alpha)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)



func _play_collect_effect() -> void :
	var tween: = create_tween()
	tween.set_parallel(true)
	tween.tween_property(_visual_root, "scale", Vector2(1.5, 1.5), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_visual_root, "position", Vector2(0, -30), 0.6)
	tween.tween_property(_visual_root, "modulate:a", 0.0, 0.45).set_delay(0.15)
	tween.tween_method(_set_effect_progress, 0.0, 1.0, 0.6)
	tween.chain().tween_callback(hide)


func _set_effect_progress(value: float) -> void :
	_effect_progress = value
	queue_redraw()


func _draw() -> void :
	if _effect_progress < 0.0:
		return
	var radius: = lerpf(8.0, 70.0, _effect_progress)
	var alpha: = 1.0 - _effect_progress
	var glow: = Color(1.0, 0.86, 0.55, alpha)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, glow, 3.0, true)
	for i in range(8):
		var direction: = Vector2.from_angle(TAU * i / 8.0)
		draw_circle(direction * radius * 0.75, 3.0 * alpha + 0.5, glow)



func _refresh_visuals() -> void :

	if not is_node_ready():
		return

	var has_texture: = data != null and data.texture != null
	_texture_sprite.visible = has_texture
	_placeholder_visual.visible = not has_texture
	if has_texture:
		_texture_sprite.texture = data.texture
		_texture_sprite.scale = texture_scale
		_texture_sprite.position = texture_offset
	else:
		_texture_sprite.texture = null
		if data != null:
			_placeholder_visual.style = data.placeholder_style


	var shape: = RectangleShape2D.new()
	shape.size = _get_artwork_size() + Vector2(click_padding, click_padding) * 2.0
	_collision_shape.shape = shape
	_collision_shape.position = texture_offset if has_texture else Vector2.ZERO


func _get_artwork_size() -> Vector2:
	if click_size != Vector2.ZERO:
		return click_size
	if data != null and data.texture != null:
		return data.texture.get_size() * texture_scale.abs()
	if data != null:
		return PlaceholderArt.get_style_size(data.placeholder_style)
	return Vector2(40, 40)
