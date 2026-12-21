class_name DryingRail
extends Node2D

















signal notice(title: String, message: String, wrong_sound: bool)


@export var rail_y: float = 120.0
@export var sheet_bottom: float = 400.0

@export var sheet_width: float = 130.0

@export var sheet_count: int = 4


@export var sheet_spacing: float = 330.0

@export var speed: float = 40.0

@export var room_width: float = 1280.0

@export var notice_cooldown: float = 2.5

@export_group("Painted art")



@export var sheet_texture: Texture2D

@export var peg_texture: Texture2D
@export var peg_size: Vector2 = Vector2(6, 17)

@export var rail_texture: Texture2D
@export var rail_thickness: float = 6.0

@export var hanger_texture: Texture2D

const LINEN: = Color(0.86, 0.87, 0.84, 0.97)
const LINEN_SHADE: = Color(0.66, 0.69, 0.7, 0.97)
const IRON: = Color(0.2, 0.2, 0.22)


var travel: float = 0.0

var _active: bool = false
var _holding: bool = false

var _cleared: bool = false

var _faded: bool = false

var _shade: float = 1.0
var _time: float = 0.0
var _last_notice_time: float = -100.0
var _blockers: Array[Area2D] = []


func _ready() -> void :
	add_to_group("room_effects")

	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for i in range(sheet_count):
		var blocker: = Area2D.new()
		blocker.name = "Sheet%d" % i
		var shape: = RectangleShape2D.new()
		shape.size = Vector2(sheet_width, sheet_bottom - rail_y)
		var collision: = CollisionShape2D.new()
		collision.shape = shape
		blocker.add_child(collision)
		add_child(blocker)
		blocker.input_event.connect(_on_sheet_clicked)
		_blockers.append(blocker)
	_update_sheets()



func start_effect() -> void :
	_active = true



func fade_out() -> void :
	_active = false
	_faded = true
	create_tween().tween_property(self, "_shade", 0.0, 1.5)
	_update_sheets()







func get_sheet_rect(index: int) -> Rect2:
	var loop: = sheet_count * sheet_spacing
	var left: = fposmod(travel + index * sheet_spacing, loop) - sheet_width
	return Rect2(left, rail_y, sheet_width, sheet_bottom - rail_y)



func is_covered(world_position: Vector2) -> bool:
	if _cleared or _faded:
		return false
	for i in range(sheet_count):
		if get_sheet_rect(i).has_point(to_local(world_position)):
			return true
	return false



func hold(enabled: bool) -> void :
	_holding = enabled



func set_first_sheet_left(left_x: float) -> void :
	travel = left_x + sheet_width
	_update_sheets()




func clear_line(enabled: bool) -> void :
	_cleared = enabled
	if enabled:
		_holding = true
	_update_sheets()


func _process(delta: float) -> void :
	_time += delta
	if _active and not _holding:
		travel = fposmod(travel + speed * delta, sheet_count * sheet_spacing)
		_update_sheets()
	queue_redraw()



func _update_sheets() -> void :
	for i in range(_blockers.size()):
		_blockers[i].position = get_sheet_rect(i).get_center()
		_blockers[i].input_pickable = not _cleared and not _faded


func _on_sheet_clicked(_viewport: Node, event: InputEvent, _shape_index: int) -> void :
	var click: = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or get_tree().paused:
		return

	if _time - _last_notice_time < notice_cooldown:
		return
	_last_notice_time = _time
	notice.emit("A sheet is in the way", "You can't reach through the wet sheet. Wait for it to slide past.", true)


func _draw() -> void :

	if rail_texture != null:
		_draw_painted_rail()
	else:
		_draw_rail()
	if _cleared or _shade <= 0.001:
		return
	for i in range(sheet_count):
		if sheet_texture != null:
			_draw_painted_sheet(get_sheet_rect(i), i)
		else:
			_draw_sheet(get_sheet_rect(i), i)


func _draw_rail() -> void :
	draw_line(Vector2(-20, rail_y), Vector2(room_width + 20, rail_y), IRON, 5.0)
	draw_line(Vector2(-20, rail_y - 2), Vector2(room_width + 20, rail_y - 2), Color(0.45, 0.45, 0.48), 1.0)
	var hanger_x: = 90.0
	while hanger_x < room_width:
		draw_line(Vector2(hanger_x, rail_y), Vector2(hanger_x, rail_y - 70), IRON, 3.0)
		hanger_x += 220.0
	for wheel_x: float in [24.0, room_width - 24.0]:
		draw_circle(Vector2(wheel_x, rail_y), 13.0, IRON)
		for spoke in range(4):
			var direction: = Vector2.from_angle(_time * 0.6 * (0.0 if _holding else 1.0) + spoke * PI / 2.0)
			draw_line(Vector2(wheel_x, rail_y), Vector2(wheel_x, rail_y) + direction * 11.0, Color(0.5, 0.5, 0.52), 1.5)




func _draw_painted_rail() -> void :
	if hanger_texture != null:
		var rod_scale: = rail_thickness * 0.7 / hanger_texture.get_width()
		var hanger_x: = 90.0
		while hanger_x < room_width:
			draw_set_transform(Vector2(hanger_x - rail_thickness * 0.35, rail_y - 70), 0.0, Vector2.ONE * rod_scale)
			draw_texture_rect(hanger_texture, Rect2(0, 0, hanger_texture.get_width(), 70 / rod_scale), true)
			hanger_x += 220.0
	var rail_scale: = rail_thickness / rail_texture.get_height()
	draw_set_transform(Vector2(-20, rail_y - rail_thickness / 2.0), 0.0, Vector2.ONE * rail_scale)
	draw_texture_rect(rail_texture, Rect2(0, 0, (room_width + 40) / rail_scale, rail_texture.get_height()), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)



func _draw_painted_sheet(rect: Rect2, index: int) -> void :
	var sway: = sin(_time * 1.3 + index * 1.7) * 4.0
	var top_left: = rect.position
	var top_right: = Vector2(rect.end.x, rect.position.y)
	var bottom_right: = rect.end + Vector2(sway, 0)
	var bottom_left: = Vector2(rect.position.x + sway, rect.end.y)
	var left_u: = 1.0 if index % 2 == 1 else 0.0
	var tint: = Color(1, 1, 1, _shade)
	draw_polygon(PackedVector2Array([top_left, top_right, bottom_right, bottom_left]), 
		PackedColorArray([tint, tint, tint, tint]), 
		PackedVector2Array([Vector2(left_u, 0), Vector2(1.0 - left_u, 0), Vector2(1.0 - left_u, 1), Vector2(left_u, 1)]), 
		sheet_texture)
	for peg in range(4):
		var peg_x: = rect.position.x + 12.0 + peg * (rect.size.x - 24.0) / 3.0
		if peg_texture != null:
			draw_texture_rect(peg_texture, Rect2(Vector2(peg_x - peg_size.x / 2.0, rail_y - peg_size.y * 0.4), peg_size), false, tint)
		else:
			draw_rect(Rect2(peg_x - 2.5, rail_y - 7, 5, 16), Color(0.72, 0.56, 0.36, _shade))



func _draw_sheet(rect: Rect2, index: int) -> void :
	var sway: = sin(_time * 1.3 + index * 1.7) * 4.0
	var linen: = Color(LINEN, LINEN.a * _shade)
	var shade: = Color(LINEN_SHADE, LINEN_SHADE.a * _shade)
	var top_left: = rect.position
	var top_right: = Vector2(rect.end.x, rect.position.y)
	var bottom_right: = rect.end + Vector2(sway, 0)
	var bottom_left: = Vector2(rect.position.x + sway, rect.end.y)
	draw_colored_polygon(PackedVector2Array([top_left, top_right, bottom_right, bottom_left]), linen)

	var folds: = 5
	for fold in range(folds):
		var t: = (fold + 0.5) / folds
		var top: = top_left.lerp(top_right, t)
		var bottom: = bottom_left.lerp(bottom_right, t)
		draw_colored_polygon(PackedVector2Array([top + Vector2(-5, 0), top + Vector2(5, 0), bottom + Vector2(7, 0), 
			bottom + Vector2(-3, 0)]), Color(shade, shade.a * 0.5))

	draw_colored_polygon(PackedVector2Array([bottom_left + Vector2(0, -14), bottom_right + Vector2(0, -14), bottom_right, 
		bottom_left]), shade)

	for peg in range(4):
		var peg_x: = rect.position.x + 12.0 + peg * (rect.size.x - 24.0) / 3.0
		draw_rect(Rect2(peg_x - 2.5, rail_y - 7, 5, 16), Color(0.72, 0.56, 0.36, _shade))
