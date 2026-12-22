@tool
class_name OpenableContainer
extends Area2D















signal opened(container: OpenableContainer)

signal locked_clicked(container: OpenableContainer)

signal code_requested(container: OpenableContainer)

signal chipped(container: OpenableContainer, hits_left: int)



enum ContainerStyle{TRUNK, JEWELLERY_BOX, HAT_BOX, CABINET, DRAWER, SAFE, BASKET, BOX, BOOK_SPINES, ICE_BLOCK, PICTURE, VASE, GLASS_CASE, HELMET, SOFA, GLOBE, TALL_CLOCK, BOOK_GAP, CARD_DRAWERS, STOOL, ORANGE_TUB, FOUNTAIN, GRATE, STOVE, MIRROR, COFFIN, TOMB}


@export var container_id: StringName = &"trunk"

@export var contents: HiddenObject
@export var open_title: String = "The lid creaks open..."
@export_multiline var open_message: String = ""

@export_group("Lock")

@export var required_object: HiddenObject
@export var locked_title: String = "It is locked."
@export_multiline var locked_message: String = ""

@export var required_code: String = ""
@export var code_title: String = "A Combination Lock"
@export_multiline var code_prompt: String = ""
@export_multiline var code_hint_first: String = ""
@export_multiline var code_hint_second: String = ""
@export var code_hint_first_after: int = 3
@export var code_hint_second_after: int = 6

@export_group("Hard to Open")

@export var hits_to_open: int = 1
@export var chip_title: String = "Chip, chip..."

@export_multiline var chip_message: String = ""

@export_group("Artwork")
@export var style: ContainerStyle = ContainerStyle.TRUNK:
	set(value):
		style = value
		queue_redraw()

@export var tint: Color = Color(0.42, 0.29, 0.2):
	set(value):
		tint = value
		queue_redraw()

@export var size: Vector2 = Vector2(112, 66):
	set(value):
		size = value
		_refresh()
@export var closed_texture: Texture2D:
	set(value):
		closed_texture = value
		queue_redraw()
@export var open_texture: Texture2D:
	set(value):
		open_texture = value
		queue_redraw()



@export_range(0.0, 1.0) var floor_shadow: float = 0.0:
	set(value):
		floor_shadow = value
		queue_redraw()

var is_open: bool = false

var hits_taken: int = 0
var _is_hovered: bool = false
var _code_entered: bool = false

@onready var _collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void :
	_refresh()
	if Engine.is_editor_hint():
		return
	input_event.connect(_on_input_event)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	if contents != null:
		contents.hint_anchor = self


func _exit_tree() -> void :
	if _is_hovered and not Engine.is_editor_hint():
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)



func is_locked() -> bool:
	return required_object != null and not required_object.is_collected



func needs_code() -> bool:
	return required_code != "" and not _code_entered



func unlock_with_code() -> void :
	_code_entered = true



func open() -> void :
	if is_open or get_tree().paused:
		return
	if is_locked():
		locked_clicked.emit(self)
		return
	if needs_code():
		code_requested.emit(self)
		return
	if hits_taken + 1 < hits_to_open:
		hits_taken += 1
		queue_redraw()

		var start: = position
		var tween: = create_tween()
		tween.tween_property(self, "position", start + Vector2(4, 0), 0.04)
		tween.tween_property(self, "position", start - Vector2(4, 0), 0.06)
		tween.tween_property(self, "position", start, 0.04)
		chipped.emit(self, hits_to_open - hits_taken)
		return
	is_open = true
	input_pickable = false
	_set_hovered(false)
	queue_redraw()
	if contents != null:
		contents.reveal()

		contents.scale *= 0.3
		create_tween().tween_property(contents, "scale", contents.scale / 0.3, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	opened.emit(self)



func set_reachable(reachable: bool) -> void :
	if Engine.is_editor_hint():
		return
	input_pickable = reachable and not is_open
	if not input_pickable:
		_set_hovered(false)



func restore_opened() -> void :
	_code_entered = true
	is_open = true
	input_pickable = false
	queue_redraw()
	if contents != null:
		contents.reveal()


func _on_input_event(_viewport: Node, event: InputEvent, _shape_index: int) -> void :
	var mouse_event: = event as InputEventMouseButton
	if mouse_event != null and mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
		open()


func _on_mouse_entered() -> void :
	if not is_open and not get_tree().paused:
		_set_hovered(true)


func _on_mouse_exited() -> void :
	_set_hovered(false)


func _set_hovered(hovered: bool) -> void :
	_is_hovered = hovered
	modulate = Color(1.25, 1.2, 1.1) if hovered else Color.WHITE
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hovered else Input.CURSOR_ARROW)


func _refresh() -> void :
	queue_redraw()
	if not is_node_ready():
		return
	var shape: = RectangleShape2D.new()
	shape.size = size
	_collision_shape.shape = shape


func _draw() -> void :
	var texture: = open_texture if is_open else closed_texture
	if texture != null:
		if floor_shadow > 0.0:
			_draw_floor_shadow(texture.get_size())
		draw_texture(texture, - texture.get_size() / 2.0)
		if not is_open and hits_taken > 0:
			_draw_cracks()
		return
	match style:
		ContainerStyle.JEWELLERY_BOX:
			_draw_placeholder_jewellery_box()
		ContainerStyle.HAT_BOX:
			_draw_placeholder_hat_box()
		ContainerStyle.CABINET:
			_draw_placeholder_cabinet()
		ContainerStyle.DRAWER:
			_draw_placeholder_drawer()
		ContainerStyle.SAFE:
			_draw_placeholder_safe()
		ContainerStyle.BASKET:
			_draw_placeholder_basket()
		ContainerStyle.BOX:
			_draw_placeholder_box()
		ContainerStyle.BOOK_SPINES:
			_draw_placeholder_book_spines()
		ContainerStyle.ICE_BLOCK:
			_draw_placeholder_ice_block()
		ContainerStyle.PICTURE:
			_draw_placeholder_picture()
		ContainerStyle.VASE:
			_draw_placeholder_vase()
		ContainerStyle.GLASS_CASE:
			_draw_placeholder_glass_case()
		ContainerStyle.HELMET:
			_draw_placeholder_helmet()
		ContainerStyle.SOFA:
			_draw_placeholder_sofa()
		ContainerStyle.GLOBE:
			_draw_placeholder_globe()
		ContainerStyle.TALL_CLOCK:
			_draw_placeholder_tall_clock()
		ContainerStyle.BOOK_GAP:
			_draw_placeholder_book_gap()
		ContainerStyle.CARD_DRAWERS:
			_draw_placeholder_card_drawers()
		ContainerStyle.STOOL:
			_draw_placeholder_stool()
		ContainerStyle.ORANGE_TUB:
			_draw_placeholder_orange_tub()
		ContainerStyle.FOUNTAIN:
			_draw_placeholder_fountain()
		ContainerStyle.GRATE:
			_draw_placeholder_grate()
		ContainerStyle.STOVE:
			_draw_placeholder_stove()
		ContainerStyle.MIRROR:
			_draw_placeholder_mirror()
		ContainerStyle.COFFIN:
			_draw_placeholder_coffin()
		ContainerStyle.TOMB:
			_draw_placeholder_tomb()
		_:
			_draw_placeholder_trunk()



func _draw_floor_shadow(picture: Vector2) -> void :
	var foot: = Vector2(0, picture.y / 2.0 - picture.y * 0.02)
	for ring in range(4):
		var spread: = 1.0 - ring * 0.12
		draw_set_transform(foot, 0.0, Vector2(picture.x * 0.62 * spread, picture.y * 0.07 * spread))
		draw_circle(Vector2.ZERO, 1.0, Color(0, 0, 0, floor_shadow * 0.3))
	draw_set_transform(Vector2.ZERO)



func _draw_placeholder_trunk() -> void :
	var half: = size / 2.0
	var wood: = Color(0.36, 0.25, 0.17)
	var wood_dark: = Color(0.22, 0.15, 0.1)
	var metal: = Color(0.32, 0.33, 0.35)
	var brass: = Color(0.7, 0.56, 0.3)
	var body: = Rect2( - half.x, - half.y * 0.25, size.x, half.y * 1.25)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y + 2), half.x + 6, 6, Color(0, 0, 0, 0.4))
	if is_open:

		draw_colored_polygon(PackedVector2Array([
			Vector2( - half.x, body.position.y), Vector2(half.x, body.position.y), 
			Vector2(half.x - 6, - half.y - 8), Vector2( - half.x + 6, - half.y - 8), 
		]), wood_dark)
		draw_rect(Rect2( - half.x + 6, body.position.y - 6, size.x - 12, 10), Color(0.06, 0.04, 0.03))
	else:

		draw_rect(Rect2( - half.x, - half.y, size.x, half.y * 0.75), wood_dark)
		draw_rect(Rect2( - half.x + 3, - half.y + 3, size.x - 6, half.y * 0.75 - 6), wood)
	draw_rect(body, wood)
	draw_rect(Rect2(body.position, Vector2(size.x, 4)), wood_dark)
	for band_x: float in [ - half.x + 14, half.x - 22]:
		draw_rect(Rect2(band_x, - half.y if not is_open else body.position.y, 8, half.y * 2.0 if not is_open else body.size.y), metal)
	if not is_open:
		draw_rect(Rect2(-8, body.position.y - 6, 16, 18), brass)
		draw_circle(Vector2(0, body.position.y + 4), 2.5, wood_dark)



func _draw_placeholder_jewellery_box() -> void :
	var half: = size / 2.0
	var wood: = Color(0.3, 0.16, 0.16)
	var wood_light: = Color(0.44, 0.24, 0.22)
	var gold: = Color(0.78, 0.62, 0.32)
	var body: = Rect2( - half.x, - half.y * 0.1, size.x, half.y * 1.1)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y + 1), half.x + 4, 4, Color(0, 0, 0, 0.4))
	if is_open:
		draw_rect(Rect2( - half.x + 2, - half.y - 10, size.x - 4, half.y * 0.9), wood_light)
		draw_rect(Rect2( - half.x + 5, - half.y - 7, size.x - 10, half.y * 0.9 - 6), Color(0.45, 0.1, 0.14))
		draw_rect(Rect2( - half.x + 3, body.position.y - 4, size.x - 6, 7), Color(0.35, 0.06, 0.1))
	else:
		draw_rect(Rect2( - half.x, - half.y, size.x, half.y * 0.9), wood_light)
		draw_rect(Rect2( - half.x + 4, - half.y + 3, size.x - 8, 3), Color(1, 1, 1, 0.1))
	draw_rect(body, wood)
	draw_rect(Rect2(body.position, Vector2(size.x, 2)), Color(0, 0, 0, 0.35))
	for corner_x: float in [ - half.x, half.x - 5]:
		draw_rect(Rect2(corner_x, body.position.y, 5, 5), gold)

	draw_rect(Rect2(-5, body.position.y + 3, 10, 11), gold)
	draw_circle(Vector2(0, body.position.y + 7), 1.8, Color(0.08, 0.05, 0.04))
	draw_rect(Rect2(-0.8, body.position.y + 7, 1.6, 4), Color(0.08, 0.05, 0.04))



func _draw_placeholder_hat_box() -> void :
	var half: = size / 2.0
	var card: = Color(0.52, 0.45, 0.4)
	var stripe: = Color(0.38, 0.3, 0.32)
	var lid: = Color(0.6, 0.52, 0.46)
	var top_y: = - half.y * 0.45
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x + 4, 7, Color(0, 0, 0, 0.4))
	draw_rect(Rect2( - half.x, top_y, size.x, half.y - top_y), card)
	for i in range(5):
		var stripe_x: = - half.x + 6 + i * size.x / 5.0
		draw_rect(Rect2(stripe_x, top_y, 6, half.y - top_y), stripe)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 6, card)
	if is_open:

		PlaceholderArt.draw_ellipse(self, Vector2(0, top_y), half.x, 9, Color(0.07, 0.05, 0.05))
		PlaceholderArt.draw_ellipse(self, Vector2(half.x - 4, half.y - 4), half.x * 0.5, 7, lid)
	else:
		draw_rect(Rect2( - half.x - 3, top_y - 10, size.x + 6, 12), lid)
		PlaceholderArt.draw_ellipse(self, Vector2(0, top_y - 10), half.x + 3, 9, lid.lightened(0.1))

		draw_rect(Rect2(-3, top_y - 12, 6, half.y - top_y + 12), Color(0.45, 0.12, 0.16))
		PlaceholderArt.draw_ellipse(self, Vector2(-7, top_y - 16), 7, 4, Color(0.55, 0.15, 0.2))
		PlaceholderArt.draw_ellipse(self, Vector2(7, top_y - 16), 7, 4, Color(0.55, 0.15, 0.2))



func _draw_placeholder_cabinet() -> void :
	var half: = size / 2.0
	var dark: = tint.darkened(0.45)
	draw_rect(Rect2( - half.x + 3, - half.y + 3, size.x, size.y), Color(0, 0, 0, 0.35))
	draw_rect(Rect2( - half, size), dark)
	var inner: = Rect2( - half.x + 4, - half.y + 4, size.x - 8, size.y - 8)
	if is_open:
		draw_rect(inner, Color(0.06, 0.05, 0.04))

		draw_colored_polygon(PackedVector2Array([inner.position, inner.position + Vector2( - size.x * 0.22, 6), 
			inner.position + Vector2( - size.x * 0.22, inner.size.y - 6), inner.position + Vector2(0, inner.size.y)]), tint)
		var right: = Vector2(inner.end.x, inner.position.y)
		draw_colored_polygon(PackedVector2Array([right, right + Vector2(size.x * 0.22, 6), 
			right + Vector2(size.x * 0.22, inner.size.y - 6), right + Vector2(0, inner.size.y)]), tint)
		draw_line(Vector2(inner.position.x, 0), Vector2(inner.end.x, 0), dark, 3.0)
	else:
		var door_width: = inner.size.x / 2.0 - 1.0
		for door in range(2):
			var door_rect: = Rect2(inner.position.x + door * (door_width + 2.0), inner.position.y, door_width, inner.size.y)
			draw_rect(door_rect, tint)
			draw_rect(door_rect.grow(-4), tint.lightened(0.08), false, 1.5)
		draw_circle(Vector2(-4, 0), 2.5, PlaceholderArt.BEIGE_DARK)
		draw_circle(Vector2(4, 0), 2.5, PlaceholderArt.BEIGE_DARK)



func _draw_placeholder_drawer() -> void :
	var half: = size / 2.0
	var dark: = tint.darkened(0.45)
	if is_open:

		draw_rect(Rect2( - half.x, - half.y - 8, size.x, size.y + 8), dark)
		draw_rect(Rect2( - half.x + 4, - half.y - 4, size.x - 8, size.y * 0.6), Color(0.08, 0.06, 0.05))
		draw_rect(Rect2( - half.x - 3, half.y * 0.2, size.x + 6, half.y * 0.8 + 4), tint)
		draw_rect(Rect2(-8, half.y * 0.5, 16, 4), PlaceholderArt.BEIGE_DARK)
	else:
		draw_rect(Rect2( - half, size), dark)
		draw_rect(Rect2( - half.x + 3, - half.y + 3, size.x - 6, size.y - 6), tint)
		draw_rect(Rect2(-8, -2, 16, 4), PlaceholderArt.BEIGE_DARK)
		draw_rect(Rect2(-2, 4, 4, 5), Color(0.1, 0.08, 0.06))



func _draw_placeholder_safe() -> void :
	var half: = size / 2.0
	var dark: = tint.darkened(0.5)
	draw_rect(Rect2( - half.x + 4, - half.y + 4, size.x, size.y), Color(0, 0, 0, 0.4))
	draw_rect(Rect2( - half, size), dark)
	var door: = Rect2( - half.x + 6, - half.y + 6, size.x - 12, size.y - 12)
	if is_open:
		draw_rect(door, Color(0.05, 0.05, 0.06))
		draw_colored_polygon(PackedVector2Array([Vector2(door.end.x, door.position.y), 
			Vector2(door.end.x + size.x * 0.35, door.position.y + 8), Vector2(door.end.x + size.x * 0.35, door.end.y - 8), 
			Vector2(door.end.x, door.end.y)]), tint)
	else:
		draw_rect(door, tint)
		draw_rect(door.grow(-5), tint.lightened(0.1), false, 2.0)
		draw_circle(Vector2.ZERO, minf(size.x, size.y) * 0.17, dark)
		draw_circle(Vector2.ZERO, minf(size.x, size.y) * 0.13, Color(0.75, 0.72, 0.62))
		for tick in range(10):
			var direction: = Vector2.from_angle(TAU * tick / 10.0)
			draw_line(direction * minf(size.x, size.y) * 0.09, direction * minf(size.x, size.y) * 0.13, dark, 1.0)
		draw_rect(Rect2(door.end.x - 12, -10, 5, 20), Color(0.7, 0.62, 0.4))



func _draw_placeholder_basket() -> void :
	var half: = size / 2.0
	var dark: = tint.darkened(0.35)
	var top_y: = - half.y * 0.4
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x + 4, 6, Color(0, 0, 0, 0.4))
	draw_colored_polygon(PackedVector2Array([Vector2( - half.x, top_y), Vector2(half.x, top_y), 
		Vector2(half.x * 0.85, half.y), Vector2( - half.x * 0.85, half.y)]), tint)

	for row in range(int((half.y - top_y) / 8.0)):
		var y: = top_y + 4.0 + row * 8.0
		draw_line(Vector2( - half.x * 0.9, y), Vector2(half.x * 0.9, y), dark, 1.5)
	for column in range(-3, 4):
		draw_line(Vector2(column * half.x * 0.28, top_y), Vector2(column * half.x * 0.24, half.y), dark, 1.0)
	if is_open:
		PlaceholderArt.draw_ellipse(self, Vector2(0, top_y), half.x, 7, Color(0.08, 0.06, 0.04))
		draw_line(Vector2( - half.x, top_y), Vector2( - half.x - 10, top_y - size.y * 0.45), tint.lightened(0.1), 6.0)
	else:
		PlaceholderArt.draw_ellipse(self, Vector2(0, top_y - 3), half.x + 3, 8, tint.lightened(0.12))
		draw_arc(Vector2(0, top_y - 6), 8, PI, TAU, 10, dark, 3.0, true)



func _draw_placeholder_box() -> void :
	var half: = size / 2.0
	var dark: = tint.darkened(0.4)
	var lid_height: = size.y * 0.3
	var body: = Rect2( - half.x, - half.y + lid_height, size.x, size.y - lid_height)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y + 1), half.x + 4, 4, Color(0, 0, 0, 0.4))
	if is_open:
		draw_colored_polygon(PackedVector2Array([Vector2( - half.x, body.position.y), Vector2(half.x, body.position.y), 
			Vector2(half.x - 4, body.position.y - lid_height * 1.6), Vector2( - half.x + 4, body.position.y - lid_height * 1.6)]), dark)
		draw_rect(Rect2( - half.x + 3, body.position.y - 3, size.x - 6, 7), Color(0.06, 0.05, 0.04))
	else:
		draw_rect(Rect2( - half.x, - half.y, size.x, lid_height), tint.lightened(0.12))
		draw_line(Vector2( - half.x, - half.y + lid_height), Vector2(half.x, - half.y + lid_height), dark, 2.0)
	draw_rect(body, tint)
	draw_rect(body.grow(-3), dark, false, 1.0)
	if not is_open:
		draw_rect(Rect2(-4, body.position.y - 2, 8, 7), PlaceholderArt.BEIGE_DARK)



func _draw_placeholder_book_spines() -> void :
	var half: = size / 2.0
	var rng: = RandomNumberGenerator.new()
	rng.seed = 21
	if is_open:
		draw_rect(Rect2( - half, size), Color(0.05, 0.04, 0.03))

		draw_colored_polygon(PackedVector2Array([Vector2( - half.x, - half.y), Vector2( - half.x - size.x * 0.25, - half.y + 6), 
			Vector2( - half.x - size.x * 0.25, half.y - 2), Vector2( - half.x, half.y)]), tint.darkened(0.3))
		return
	var x: = - half.x
	while x < half.x - 4.0:
		var width: = minf(rng.randf_range(7.0, 12.0), half.x - x)
		var height: = size.y - rng.randf_range(0.0, size.y * 0.18)
		var shade: = tint.lerp(Color(rng.randf(), rng.randf() * 0.6, rng.randf() * 0.5), 0.35)
		draw_rect(Rect2(x, half.y - height, width - 1.0, height), shade)
		draw_line(Vector2(x + 2, half.y - height + 6), Vector2(x + width - 3, half.y - height + 6), Color(0.85, 0.7, 0.4, 0.6), 1.0)
		x += width




func _draw_placeholder_ice_block() -> void :
	var half: = size / 2.0
	var ice: = Color(0.72, 0.86, 0.95, 0.82)
	var ice_dark: = Color(0.45, 0.62, 0.75, 0.9)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y + 2), half.x + 4, 5, Color(0, 0, 0, 0.35))
	if is_open:
		for chunk: Vector2 in [Vector2( - half.x * 0.6, half.y - 6), Vector2(half.x * 0.5, half.y - 4), Vector2(0, half.y - 2)]:
			draw_colored_polygon(PackedVector2Array([chunk + Vector2(-9, 4), chunk + Vector2(-4, -6), chunk + Vector2(8, -3), 
				chunk + Vector2(9, 5)]), ice)
		return
	draw_rect(Rect2( - half, size), ice_dark)
	draw_rect(Rect2( - half + Vector2(3, 3), size - Vector2(6, 6)), ice)

	PlaceholderArt.draw_ellipse(self, Vector2(0, 2), half.x * 0.45, half.y * 0.35, Color(0.2, 0.25, 0.3, 0.45))
	draw_line(Vector2( - half.x + 6, - half.y + 6), Vector2( - half.x + 6, half.y - 10), Color(1, 1, 1, 0.6), 2.0)
	_draw_cracks()




func _draw_cracks() -> void :
	var half: = size / 2.0
	var reach: = maxf(minf(half.x, half.y) * 0.45, 12.0)
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(container_id)
	for i in range(hits_taken * 3):
		var start: = Vector2(rng.randf_range( - half.x * 0.6, half.x * 0.6), rng.randf_range( - half.y * 0.6, half.y * 0.6))
		var middle: = start + Vector2(rng.randf_range( - reach, reach), rng.randf_range( - reach, reach))
		draw_polyline(PackedVector2Array([start, middle, middle + Vector2(rng.randf_range( - reach, reach), rng.randf_range( - reach, reach))]), 
			Color(1, 1, 1, 0.85), maxf(1.2, reach / 10.0))


func _draw_placeholder_picture() -> void :
	var half: = size / 2.0
	if is_open:
		# Swung aside on one nail, showing what was behind it.
		draw_rect(Rect2( - half * 0.8, size * 0.8), Color(0.62, 0.58, 0.48))
		draw_colored_polygon(PackedVector2Array([Vector2(half.x * 0.86, - half.y), Vector2(half.x * 1.3, - half.y * 0.9), 
			Vector2(half.x * 1.3, half.y * 0.9), Vector2(half.x * 0.86, half.y)]), tint)
		return
	draw_rect(Rect2( - half + Vector2(4, 5), size), Color(0, 0, 0, 0.4))
	draw_rect(Rect2( - half, size), tint)
	draw_rect(Rect2( - half, size), tint.lightened(0.3), false, 2.0)
	var canvas: = Rect2( - half + Vector2(12, 12), size - Vector2(24, 24))
	draw_rect(canvas, Color(0.14, 0.11, 0.1))
	draw_colored_polygon(PackedVector2Array([Vector2( - canvas.size.x * 0.36, canvas.end.y), Vector2( - canvas.size.x * 0.24, half.y * 0.12), 
		Vector2(canvas.size.x * 0.24, half.y * 0.12), Vector2(canvas.size.x * 0.36, canvas.end.y)]), Color(0.23, 0.19, 0.2))
	PlaceholderArt.draw_ellipse(self, Vector2(0, - half.y * 0.18), size.x * 0.13, size.y * 0.14, Color(0.68, 0.54, 0.43))
	draw_rect(Rect2( - size.x * 0.1, half.y * 0.02, size.x * 0.2, half.y * 0.16), Color(0.74, 0.71, 0.64))


func _draw_placeholder_vase() -> void :
	var half: = size / 2.0
	var tilt: = 0.35 if is_open else 0.0
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 5, Color(0, 0, 0, 0.4))
	draw_set_transform(Vector2.ZERO, tilt)
	PlaceholderArt.draw_ellipse(self, Vector2(0, - half.y * 0.05), half.x, half.y * 0.6, tint)
	draw_colored_polygon(PackedVector2Array([Vector2( - half.x * 0.42, - half.y), Vector2(half.x * 0.42, - half.y), 
		Vector2(half.x * 0.3, - half.y * 0.4), Vector2( - half.x * 0.3, - half.y * 0.4)]), tint)
	draw_rect(Rect2( - half.x * 0.45, half.y * 0.45, half.x * 0.9, half.y * 0.5), tint.darkened(0.2))
	PlaceholderArt.draw_ellipse(self, Vector2(0, - half.y), half.x * 0.46, 4, tint.darkened(0.6))
	draw_arc(Vector2(0, - half.y * 0.05), half.x * 0.6, 0.3, PI - 0.3, 18, tint.lightened(0.5), 2.5, true)
	draw_line(Vector2( - half.x * 0.6, - half.y * 0.3), Vector2( - half.x * 0.7, half.y * 0.1), tint.lightened(0.45), 3.0)
	draw_set_transform(Vector2.ZERO)


## A glass box with a stuffed crane in it. The front swings aside when it opens.
func _draw_placeholder_glass_case() -> void :
	var half: = size / 2.0
	var frame: = Color(0.42, 0.29, 0.18)
	var bird: = Color(0.66, 0.69, 0.73)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 5, Color(0, 0, 0, 0.4))
	draw_rect(Rect2( - half, size), Color(0.1, 0.14, 0.15))
	PlaceholderArt.draw_ellipse(self, Vector2( - half.x * 0.4, - half.y * 0.02), half.x * 0.36, half.y * 0.24, bird)
	draw_polyline(PackedVector2Array([Vector2( - half.x * 0.16, - half.y * 0.1), Vector2(half.x * 0.0, - half.y * 0.42), 
		Vector2( - half.x * 0.08, - half.y * 0.72)]), bird.lightened(0.15), 6.0, true)
	draw_circle(Vector2( - half.x * 0.08, - half.y * 0.74), 6.0, Color(0.6, 0.2, 0.18))
	draw_colored_polygon(PackedVector2Array([Vector2(0, - half.y * 0.8), Vector2(half.x * 0.34, - half.y * 0.68), Vector2(0, - half.y * 0.67)]), Color(0.72, 0.66, 0.5))
	for leg: float in [-0.5, -0.32]:
		draw_line(Vector2(half.x * leg, half.y * 0.18), Vector2(half.x * leg, half.y * 0.78), Color(0.35, 0.33, 0.32), 2.5)
	draw_rect(Rect2( - half.x, half.y * 0.78, size.x, half.y * 0.22), frame)
	if is_open:
		draw_colored_polygon(PackedVector2Array([Vector2(half.x, - half.y), Vector2(half.x * 1.25, - half.y * 0.88), 
			Vector2(half.x * 1.25, half.y * 0.92), Vector2(half.x, half.y)]), Color(0.7, 0.85, 0.9, 0.3))
	else:
		draw_rect(Rect2( - half, size), Color(0.7, 0.88, 0.95, 0.13))
		for shine: float in [-0.55, 0.25]:
			draw_line(Vector2(half.x * (shine + 0.3), - half.y * 0.9), Vector2(half.x * shine, half.y * 0.6), Color(0.9, 0.97, 1.0, 0.2), 7.0)
		draw_circle(Vector2(half.x * 0.88, half.y * 0.1), 4.0, Color(0.8, 0.62, 0.3))
	draw_rect(Rect2( - half, size), frame, false, 5.0)


func _draw_placeholder_helmet() -> void :
	var half: = size / 2.0
	draw_colored_polygon(PackedVector2Array([Vector2( - half.x * 0.7, half.y), Vector2( - half.x * 0.95, 0), Vector2( - half.x * 0.75, - half.y * 0.7), 
		Vector2(0, - half.y), Vector2(half.x * 0.75, - half.y * 0.7), Vector2(half.x * 0.95, 0), Vector2(half.x * 0.7, half.y)]), tint)
	draw_line(Vector2(0, - half.y), Vector2(0, - half.y * 0.4), tint.lightened(0.35), 3.0)
	if is_open:
		draw_rect(Rect2( - half.x * 0.68, - half.y * 0.3, half.x * 1.36, half.y * 0.95), Color(0.04, 0.04, 0.05))
		draw_arc(Vector2(0, - half.y * 0.35), half.x * 0.85, PI, TAU, 18, tint.lightened(0.2), 7.0)
		return
	draw_rect(Rect2( - half.x * 0.72, - half.y * 0.22, half.x * 1.44, 5), Color(0.04, 0.04, 0.05))
	for slit in range(4):
		draw_line(Vector2( - half.x * 0.42 + slit * half.x * 0.28, half.y * 0.2), Vector2( - half.x * 0.42 + slit * half.x * 0.28, half.y * 0.6), tint.darkened(0.6), 2.5)
	for hinge: float in [-0.88, 0.88]:
		draw_circle(Vector2(half.x * hinge, - half.y * 0.08), 3.0, Color(0.7, 0.55, 0.28))


## The back and arms rise a little above and beside the given size, which covers the seat.
func _draw_placeholder_sofa() -> void :
	var half: = size / 2.0
	var gilt: = Color(0.62, 0.48, 0.25)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y + 12), half.x, 5, Color(0, 0, 0, 0.4))
	for foot: float in [-0.9, 0.9]:
		draw_rect(Rect2(half.x * foot - 5, half.y - 2, 10, 15), gilt.darkened(0.3))
	draw_rect(Rect2( - half.x * 0.94, - half.y - 18, half.x * 1.88, half.y + 24), tint.darkened(0.22))
	draw_line(Vector2( - half.x * 0.94, - half.y - 18), Vector2(half.x * 0.94, - half.y - 18), gilt, 5.0)
	for button in range(6):
		draw_circle(Vector2( - half.x * 0.7 + button * half.x * 0.28, - half.y * 0.75), 2.5, gilt)
	draw_rect(Rect2( - half.x * 0.86, 0, half.x * 1.72, half.y), tint.darkened(0.3))
	if is_open:
		draw_rect(Rect2( - half.x * 0.84, - 6, half.x * 1.68, 14), Color(0.05, 0.03, 0.03))
		draw_set_transform(Vector2(half.x * 0.5, - half.y * 0.55), -0.45)
		draw_rect(Rect2( - half.x * 0.4, -7, half.x * 0.8, 14), tint.lightened(0.08))
		draw_set_transform(Vector2.ZERO)
	else:
		for seat in range(2):
			draw_rect(Rect2( - half.x * 0.85 + seat * half.x * 0.86, - 8, half.x * 0.84, 17), tint.lightened(0.08))
	for arm: float in [-1.0, 1.0]:
		draw_rect(Rect2(half.x * arm - (0.0 if arm < 0 else 18.0), - half.y * 0.5, 18, half.y * 1.5), tint.darkened(0.08))
		draw_circle(Vector2(half.x * arm - arm * 9.0, - half.y * 0.5), 10.0, tint.lightened(0.05))


func _draw_placeholder_globe() -> void :
	var half: = size / 2.0
	var radius: = half.x * 0.88
	var brass: = Color(0.66, 0.5, 0.26)
	var wood: = Color(0.33, 0.2, 0.13)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x * 0.8, 5, Color(0, 0, 0, 0.4))
	draw_line(Vector2(0, radius * 0.8), Vector2(0, half.y - 4), wood, 10.0)
	for foot: float in [-0.7, 0.7]:
		draw_line(Vector2(0, half.y * 0.72), Vector2(half.x * foot, half.y), wood, 7.0)
	if is_open:
		draw_circle(Vector2.ZERO, radius, Color(0.08, 0.06, 0.05))
		var lower: = PackedVector2Array()
		var upper: = PackedVector2Array()
		for step in range(17):
			lower.append(Vector2.from_angle(PI * step / 16.0) * radius + Vector2(0, radius * 0.34))
			upper.append(Vector2.from_angle(PI + PI * step / 16.0) * Vector2(radius, radius * 0.45) + Vector2(0, - radius * 0.75))
		draw_colored_polygon(lower, tint)
		draw_colored_polygon(upper, tint.darkened(0.15))
	else:
		draw_circle(Vector2.ZERO, radius, tint)
		for land: Array in [[-0.35, -0.35, 0.3, 0.26], [-0.2, 0.3, 0.18, 0.32], [0.4, -0.2, 0.3, 0.38], [0.45, 0.45, 0.2, 0.12]]:
			PlaceholderArt.draw_ellipse(self, Vector2(land[0], land[1]) * radius, radius * land[2], radius * land[3], Color(0.6, 0.55, 0.36))
		draw_line(Vector2( - radius, 0), Vector2(radius, 0), brass, 3.0)
		draw_circle(Vector2(0, 2), 5.0, brass)
		draw_circle(Vector2(0, 2), 2.0, Color(0.05, 0.04, 0.03))
	draw_arc(Vector2.ZERO, radius + 4.0, - PI * 0.6, PI * 0.6, 30, brass, 4.0, true)


func _draw_placeholder_tall_clock() -> void :
	var half: = size / 2.0
	var head: = size.x * 1.0
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 5, Color(0, 0, 0, 0.4))
	draw_colored_polygon(PackedVector2Array([Vector2( - half.x, - half.y + 10), Vector2(0, - half.y - 14), Vector2(half.x, - half.y + 10)]), tint.lightened(0.1))
	draw_rect(Rect2( - half.x, - half.y + 10, size.x, head), tint)
	draw_circle(Vector2(0, - half.y + 10 + head * 0.5), head * 0.4, Color(0.86, 0.82, 0.7))
	for hour in range(12):
		var way: = Vector2.from_angle(TAU * hour / 12.0)
		draw_line(Vector2(0, - half.y + 10 + head * 0.5) + way * head * 0.32, Vector2(0, - half.y + 10 + head * 0.5) + way * head * 0.37, Color(0.1, 0.08, 0.07), 2.0)
	for hand: float in [0.19, 0.3]:
		draw_line(Vector2(0, - half.y + 10 + head * 0.5), Vector2(0, - half.y + 10 + head * (0.5 - hand)), Color(0.1, 0.08, 0.07), 3.0)
	var body: = Rect2( - half.x * 0.78, - half.y + 10 + head, half.x * 1.56, size.y - head - 40)
	draw_rect(body, tint.darkened(0.12))
	var door: = body.grow(-7)
	draw_rect(door, Color(0.05, 0.04, 0.03))
	draw_line(Vector2(0, door.position.y), Vector2(0, door.end.y - 34), Color(0.72, 0.56, 0.3), 2.0)
	draw_circle(Vector2(0, door.end.y - 26), 12.0, Color(0.72, 0.56, 0.3))
	if is_open:
		draw_colored_polygon(PackedVector2Array([Vector2(body.end.x, body.position.y), Vector2(body.end.x + 20, body.position.y + 9), 
			Vector2(body.end.x + 20, body.end.y + 7), Vector2(body.end.x, body.end.y)]), tint.lightened(0.12))
	else:
		draw_rect(door, Color(0.6, 0.72, 0.7, 0.16))
		draw_circle(Vector2(door.end.x + 2, door.get_center().y), 3.0, Color(0.72, 0.56, 0.3))
	draw_rect(Rect2( - half.x, half.y - 30, size.x, 30), tint)


## A row of nine books with one missing. The whole row swings out when it opens.
func _draw_placeholder_book_gap() -> void :
	var half: = size / 2.0
	draw_rect(Rect2( - half, size), Color(0.05, 0.04, 0.03))
	var width: = size.x / 9.0
	if is_open:
		for book in range(4):
			var x: = - half.x - 6.0 - book * 7.0
			draw_rect(Rect2(x, - half.y + 5 + book * 2, 6, size.y - 7), tint.darkened(0.1 * book))
		return
	for book in range(9):
		if book == 6:
			continue
		var spine: = Rect2( - half.x + book * width + 0.5, - half.y + 6, width - 1.0, size.y - 6)
		draw_rect(spine, tint)
		for band: float in [0.18, 0.3, 0.8]:
			draw_line(Vector2(spine.position.x + 1, spine.position.y + spine.size.y * band), Vector2(spine.end.x - 1, spine.position.y + spine.size.y * band), Color(0.8, 0.64, 0.34), 1.5)
	draw_rect(Rect2( - half.x + 6.4 * width, -6, width * 0.3, 12), Color(0.6, 0.65, 0.7))


func _draw_placeholder_card_drawers() -> void :
	var half: = size / 2.0
	var brass: = Color(0.76, 0.6, 0.33)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 5, Color(0, 0, 0, 0.4))
	draw_rect(Rect2( - half, size), tint.darkened(0.35))
	var cell: = Vector2((size.x - 8) / 4.0, (size.y - 10) / 7.0)
	for row in range(7):
		for column in range(4):
			var drawer: = Rect2( - half + Vector2(4 + column * cell.x, 5 + row * cell.y), cell).grow(-1.5)
			draw_rect(drawer, tint)
			draw_rect(Rect2(drawer.get_center() - Vector2(6, 4), Vector2(12, 5)), Color(0.85, 0.8, 0.66))
			draw_circle(drawer.get_center() + Vector2(0, 5), 2.0, brass)
	if is_open:
		draw_rect(Rect2( - half.x * 0.62, - half.y * 0.28, half.x * 1.24, half.y * 0.62), Color(0.05, 0.04, 0.03))
		draw_rect(Rect2( - half.x * 0.68, half.y * 0.3, half.x * 1.36, 16), tint.lightened(0.15))


func _draw_placeholder_stool() -> void :
	var half: = size / 2.0
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 6, Color(0, 0, 0, 0.4))
	draw_rect(Rect2( - half.x, - half.y * 0.4, size.x, half.y * 1.2), tint)
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y * 0.8), half.x, half.y * 0.22, tint)
	for stud in range(9):
		var x: = - half.x * 0.92 + stud * half.x * 0.23
		draw_line(Vector2(x, - half.y * 0.2), Vector2(x, half.y * 0.8), tint.darkened(0.25), 1.5)
		draw_circle(Vector2(x, half.y * 0.72), 2.2, Color(0.72, 0.56, 0.3))
	PlaceholderArt.draw_ellipse(self, Vector2(0, - half.y * 0.4), half.x, half.y * 0.45, Color(0.06, 0.04, 0.03) if is_open else tint.lightened(0.12))
	if is_open:
		draw_set_transform(Vector2(half.x * 1.05, half.y * 0.3), -1.1)
		PlaceholderArt.draw_ellipse(self, Vector2.ZERO, half.x * 0.6, half.y * 0.4, tint.lightened(0.12))
		draw_set_transform(Vector2.ZERO)
	else:
		draw_circle(Vector2(0, - half.y * 0.45), 4.0, Color(0.72, 0.56, 0.3))


## A wooden tub. The tree is drawn above the given size, which covers the tub itself.
func _draw_placeholder_orange_tub() -> void :
	var half: = size / 2.0
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 7, Color(0, 0, 0, 0.4))
	draw_line(Vector2(0, - half.y), Vector2(4, - half.y - 120), Color(0.3, 0.22, 0.15), 11.0)
	for leaf: Array in [[-46, -128, 40], [0, -166, 48], [48, -132, 40], [2, -118, 44]]:
		draw_circle(Vector2(leaf[0], - half.y + leaf[1]), leaf[2], Color(0.12, 0.25, 0.16))
	for fruit: Vector2 in [Vector2(-58, -140), Vector2(-20, -112), Vector2(18, -180), Vector2(54, -118), Vector2(34, -146), Vector2(-32, -176)]:
		draw_circle(Vector2(fruit.x, - half.y + fruit.y), 7.5, Color(0.88, 0.5, 0.16))
	draw_colored_polygon(PackedVector2Array([Vector2( - half.x, - half.y), Vector2(half.x, - half.y), Vector2(half.x * 0.8, half.y), Vector2( - half.x * 0.8, half.y)]), tint)
	for stave in range(-3, 4):
		draw_line(Vector2(stave * half.x * 0.27, - half.y), Vector2(stave * half.x * 0.22, half.y), tint.darkened(0.3), 2.0)
	for hoop: float in [-0.55, 0.45]:
		draw_line(Vector2( - half.x * (0.95 - hoop * 0.1), half.y * hoop), Vector2(half.x * (0.95 - hoop * 0.1), half.y * hoop), Color(0.3, 0.32, 0.34), 6.0)
	PlaceholderArt.draw_ellipse(self, Vector2(0, - half.y), half.x, 13, Color(0.17, 0.12, 0.09))
	if is_open:
		PlaceholderArt.draw_ellipse(self, Vector2(0, - half.y + 2), half.x * 0.6, 9, Color(0.05, 0.03, 0.02))
		draw_circle(Vector2(half.x * 0.8, - half.y - 4), 13.0, Color(0.23, 0.16, 0.11))


func _draw_placeholder_fountain() -> void :
	var half: = size / 2.0
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x * 0.7, 7, Color(0, 0, 0, 0.4))
	draw_rect(Rect2( - half.x * 0.3, 0, half.x * 0.6, half.y), tint.darkened(0.2))
	draw_rect(Rect2( - half.x * 0.5, half.y - 14, half.x, 14), tint)
	draw_colored_polygon(PackedVector2Array([Vector2( - half.x, - half.y * 0.3), Vector2(half.x, - half.y * 0.3), Vector2(half.x * 0.5, half.y * 0.4), Vector2( - half.x * 0.5, half.y * 0.4)]), tint)
	PlaceholderArt.draw_ellipse(self, Vector2(0, - half.y * 0.3), half.x, 20, tint.lightened(0.15))
	PlaceholderArt.draw_ellipse(self, Vector2(0, - half.y * 0.28), half.x * 0.88, 15, Color(0.2, 0.2, 0.19) if is_open else Color(0.05, 0.1, 0.12))
	if not is_open:
		draw_circle(Vector2(half.x * 0.35, - half.y * 0.25), 2.5, Color(0.95, 0.8, 0.4))
	# A small stone Cupid, bow in hand.
	var chest: = Vector2(0, - half.y * 0.3 - 46)
	draw_line(chest, Vector2(-7, - half.y * 0.3), tint.lightened(0.1), 11.0)
	draw_line(chest, Vector2(8, - half.y * 0.3), tint.lightened(0.05), 11.0)
	draw_line(chest + Vector2(0, -22), chest, tint.lightened(0.15), 18.0)
	draw_circle(chest + Vector2(0, -38), 11.0, tint.lightened(0.18))
	draw_line(chest + Vector2(0, -18), chest + Vector2(-32, -24), tint.lightened(0.12), 7.0)
	draw_arc(chest + Vector2(-26, -24), 22.0, PI * 0.6, PI * 1.4, 16, tint.lightened(0.25), 4.0, true)


func _draw_placeholder_grate() -> void :
	var half: = size / 2.0
	draw_rect(Rect2( - half, size), Color(0.02, 0.02, 0.03))
	var bars: = int(size.x / 14.0)
	if is_open:
		for bar in range(bars + 1):
			draw_line(Vector2(half.x + 6 + bar * 2.4, - half.y - 8), Vector2(half.x + 6 + bar * 2.4, half.y - 8), tint.darkened(0.15), 1.6)
	else:
		for bar in range(1, bars):
			draw_line(Vector2( - half.x + bar * size.x / bars, - half.y), Vector2( - half.x + bar * size.x / bars, half.y), tint, 5.0)
		draw_line(Vector2( - half.x, 0), Vector2(half.x, 0), tint.lightened(0.1), 7.0)
		draw_rect(Rect2(-9, -8, 18, 16), tint.lightened(0.25))
		draw_rect(Rect2(-4, -3, 8, 6), Color(0.02, 0.02, 0.03))
	draw_rect(Rect2( - half, size), tint.darkened(0.2), false, 6.0)


func _draw_placeholder_stove() -> void :
	var half: = size / 2.0
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 6, Color(0, 0, 0, 0.4))
	draw_rect(Rect2(-10, - half.y - 210, 20, 216), tint.darkened(0.1))
	for leg: float in [-0.7, 0.7]:
		draw_line(Vector2(half.x * leg, half.y * 0.8), Vector2(half.x * leg * 1.15, half.y), tint, 8.0)
	draw_rect(Rect2( - half.x, - half.y + 8, size.x, size.y - 26), tint)
	draw_rect(Rect2( - half.x - 5, - half.y, size.x + 10, 12), tint.lightened(0.15))
	var door: = Rect2( - half.x * 0.68, - half.y * 0.42, half.x * 1.36, half.y * 0.86)
	if is_open:
		draw_rect(door, Color(0.03, 0.02, 0.02))
		PlaceholderArt.draw_ellipse(self, Vector2(0, door.end.y - 5), door.size.x * 0.4, 6, Color(0.35, 0.33, 0.32))
		draw_colored_polygon(PackedVector2Array([Vector2(door.end.x, door.position.y), Vector2(door.end.x + 24, door.position.y + 8), 
			Vector2(door.end.x + 24, door.end.y + 6), Vector2(door.end.x, door.end.y)]), tint.lightened(0.2))
	else:
		draw_rect(door, tint.lightened(0.12))
		draw_rect(door, tint.darkened(0.4), false, 3.0)
		for slot in range(4):
			draw_line(Vector2(-20 + slot * 13, door.position.y + 9), Vector2(-20 + slot * 13, door.position.y + 22), Color(0.02, 0.02, 0.02), 4.0)
		draw_rect(Rect2(door.end.x - 13, 4, 7, 7), Color(0.02, 0.02, 0.02))


func _draw_placeholder_mirror() -> void :
	var half: = size / 2.0
	if is_open:
		draw_rect(Rect2( - half * 0.86, size * 0.86), Color(0.07, 0.05, 0.05))
		draw_line(Vector2( - half.x * 0.86, half.y * 0.5), Vector2(half.x * 0.86, half.y * 0.5), Color(0.3, 0.2, 0.15), 6.0)
		draw_colored_polygon(PackedVector2Array([Vector2( - half.x * 0.86, - half.y), Vector2( - half.x * 1.25, - half.y * 0.86), 
			Vector2( - half.x * 1.25, half.y * 0.9), Vector2( - half.x * 0.86, half.y)]), tint)
		return
	PlaceholderArt.draw_ellipse(self, Vector2(3, 4), half.x, half.y, Color(0, 0, 0, 0.35))
	PlaceholderArt.draw_ellipse(self, Vector2.ZERO, half.x, half.y, tint)
	PlaceholderArt.draw_ellipse(self, Vector2.ZERO, half.x * 0.86, half.y * 0.89, Color(0.36, 0.42, 0.48))
	PlaceholderArt.draw_ellipse(self, Vector2(-6, -8), half.x * 0.62, half.y * 0.66, Color(0.44, 0.5, 0.56))
	draw_line(Vector2( - half.x * 0.4, half.y * 0.3), Vector2(half.x * 0.2, - half.y * 0.6), Color(1, 1, 1, 0.22), 9.0)
	draw_circle(Vector2(half.x * 0.95, 0), 4.0, tint.darkened(0.5))


func _draw_placeholder_coffin() -> void :
	var half: = size / 2.0
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x * 0.95, 5, Color(0, 0, 0, 0.45))
	var top: = - half.y * 0.35
	var side: = PackedVector2Array([Vector2( - half.x * 0.96, top), Vector2(half.x * 0.96, top), Vector2(half.x * 0.88, half.y), Vector2( - half.x * 0.88, half.y)])
	draw_colored_polygon(side, tint)
	for grip: float in [-0.5, 0.5]:
		draw_arc(Vector2(half.x * grip, half.y * 0.32), 9.0, 0, PI, 12, Color(0.72, 0.57, 0.3), 3.0, true)
	draw_rect(Rect2(-24, half.y * 0.16, 48, 15), Color(0.76, 0.6, 0.32))
	draw_line(Vector2(-17, half.y * 0.16 + 7), Vector2(17, half.y * 0.16 + 7), Color(0.3, 0.2, 0.1), 2.0)
	if is_open:
		draw_colored_polygon(PackedVector2Array([Vector2( - half.x * 0.93, top), Vector2(half.x * 0.93, top), Vector2(half.x * 0.86, top - 15), Vector2( - half.x * 0.86, top - 15)]), Color(0.05, 0.04, 0.03))
		PlaceholderArt.draw_ellipse(self, Vector2(0, top - 3), half.x * 0.66, 7, Color(0.62, 0.55, 0.4))
		draw_colored_polygon(PackedVector2Array([Vector2( - half.x, top - 15), Vector2(half.x * 0.7, top - 33), Vector2(half.x * 0.78, top - 25), Vector2( - half.x * 0.9, top - 7)]), tint.lightened(0.15))
	else:
		draw_colored_polygon(PackedVector2Array([Vector2( - half.x, top), Vector2( - half.x * 0.86, - half.y), Vector2(half.x * 0.86, - half.y), Vector2(half.x, top)]), tint.lightened(0.16))
		draw_line(Vector2( - half.x, top), Vector2(half.x, top), tint.lightened(0.3), 2.5)


func _draw_placeholder_tomb() -> void :
	var half: = size / 2.0
	PlaceholderArt.draw_ellipse(self, Vector2(0, half.y), half.x, 6, Color(0, 0, 0, 0.45))
	draw_rect(Rect2( - half.x * 0.93, - half.y * 0.55, half.x * 1.86, half.y * 1.55), tint)
	for panel in range(3):
		draw_rect(Rect2( - half.x * 0.84 + panel * half.x * 0.58, - half.y * 0.3, half.x * 0.5, half.y * 1.05), tint.darkened(0.18), false, 3.0)
	draw_rect(Rect2( - half.x * 0.93, half.y * 0.86, half.x * 1.86, half.y * 0.14), tint.lightened(0.1))
	var shift: = half.x * 0.42 if is_open else 0.0
	if is_open:
		draw_rect(Rect2( - half.x * 0.88, - half.y * 0.72, half.x * 1.76, half.y * 0.2), Color(0.03, 0.03, 0.04))
	draw_rect(Rect2( - half.x + shift, - half.y, size.x, half.y * 0.45), tint.lightened(0.16))
	draw_circle(Vector2(shift, - half.y * 0.78), 7.0, tint.darkened(0.35))
