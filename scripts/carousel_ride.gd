class_name CarouselRide
extends Node2D
## A turning carousel, seen from the front. The horses at the front ride to the
## right, and come back along the far side, smaller and in the shade. Some hidden
## objects ride behind a horse, and can be taken only while that horse is at the front.
##
## This node draws the far side. Put it before the hidden objects, and give it a
## "front_layer" after them: the near horses are drawn there, over the objects.

@export var horse_texture: Texture2D
@export var front_layer: Node2D
@export var horse_count: int = 15
## The middle of the ride, and how far the horses go to each side.
@export var center_x: float = 534.0
@export var radius: float = 222.0
## The height of the middle of a horse at the front and at the far side.
@export var front_y: float = 362.0
@export var back_y: float = 338.0
@export var horse_width: float = 158.0
@export_range(0.1, 1.0) var back_size: float = 0.62
@export var back_shade: Color = Color(0.5, 0.47, 0.5)
@export var turn_seconds: float = 46.0
@export var bob: float = 7.0

@export_group("Pole")
## The part of the picture with only the pole in it, above the horse (in picture pixels).
@export var pole_part: Rect2 = Rect2()
@export var pole_top: Vector2 = Vector2(206, 240)
@export var pole_bottom: Vector2 = Vector2(429, 406)

@export_group("Riders")
@export var riders: Array[NodePath] = []
## The number of the horse that each object rides behind.
@export var rider_horses: PackedInt32Array = PackedInt32Array()
## Where it is, measured from the middle of its horse.
@export var rider_offsets: PackedVector2Array = PackedVector2Array()

## How far the carousel has turned, in whole turns (exposed for the automated test).
var turn: float = 0.0
var _time: float = 0.0
var _holding: bool = false
var _items: Array[HiddenObject] = []


func _ready() -> void:
	add_to_group("room_effects")
	for path in riders:
		_items.append(get_node(path) as HiddenObject)
	if front_layer != null:
		front_layer.draw.connect(_draw_side.bind(front_layer, true))


func start_effect() -> void:
	pass


## The room is finished: the carousel goes on turning.
func fade_out() -> void:
	pass


func get_riders() -> Array[HiddenObject]:
	return _items.duplicate()


## For the automated test: brings the horse of a rider to the middle of the front, and stops.
func bring_to_front(item: HiddenObject) -> void:
	_holding = true
	turn = -float(rider_horses[_items.find(item)]) / horse_count
	_place_riders()


func bring_to_back(item: HiddenObject) -> void:
	bring_to_front(item)
	turn += 0.5
	_place_riders()


func let_go() -> void:
	_holding = false


func _process(delta: float) -> void:
	if not _holding:
		_time += delta
		turn = fposmod(turn + delta / turn_seconds, 1.0)
	_place_riders()
	queue_redraw()
	if front_layer != null:
		front_layer.queue_redraw()


## 1 = the middle of the front, 0 = at the side, -1 = the middle of the far side.
func depth_of(horse: int) -> float:
	return cos(_angle(horse))


func _angle(horse: int) -> float:
	return TAU * (float(horse) / horse_count + turn)


func _size_of(horse: int) -> float:
	return lerpf(back_size, 1.0, (depth_of(horse) + 1.0) / 2.0)


func horse_position(horse: int) -> Vector2:
	var middle := lerpf(back_y, front_y, (depth_of(horse) + 1.0) / 2.0)
	var up_and_down := sin(_time * 1.7 + horse * 2.4) * bob * _size_of(horse)
	return Vector2(center_x + sin(_angle(horse)) * radius, middle + up_and_down)


func _place_riders() -> void:
	for i in range(_items.size()):
		var item := _items[i]
		var horse := rider_horses[i]
		var depth := depth_of(horse)
		item.position = horse_position(horse) + rider_offsets[i] * _size_of(horse)
		if item.is_collected:
			continue
		item.modulate.a = smoothstep(0.2, 0.42, depth)
		item.set_reachable(depth > 0.36)


func _draw() -> void:
	_draw_side(self, false)


func _draw_side(canvas: Node2D, front: bool) -> void:
	if horse_texture == null:
		return
	var order: Array[int] = []
	for horse in range(horse_count):
		if (depth_of(horse) >= 0.0) == front:
			order.append(horse)
	order.sort_custom(func(a: int, b: int) -> bool: return depth_of(a) < depth_of(b))
	for horse in order:
		_draw_horse(canvas, horse)


func _draw_horse(canvas: Node2D, horse: int) -> void:
	var depth := depth_of(horse)
	var near := (depth + 1.0) / 2.0
	var size := _size_of(horse)
	var at := horse_position(horse)
	var shade := back_shade.lerp(Color.WHITE, smoothstep(0.35, 0.8, near))
	# Fifteen horses are easier to count when no two of them are quite the same.
	shade *= Color.WHITE.lerp([Color.WHITE, Color(0.86, 0.72, 0.58), Color(0.74, 0.72, 0.74)][horse % 3], 0.75)
	shade.a = 1.0
	# A horse that is turning the corner is seen nearly from its end, so it looks short.
	var wide := maxf(absf(depth), 0.3) * (1.0 if depth >= 0.0 else -1.0)
	var picture := horse_texture.get_size()
	var fit := horse_width * size / picture.x
	if pole_part.size.x > 0.0:
		var pole_x := (pole_part.get_center().x - picture.x / 2.0) * fit * wide
		var pole_width := pole_part.size.x * fit
		var top := lerpf(pole_top.y, pole_top.x, near)
		var bottom := lerpf(pole_bottom.y, pole_bottom.x, near)
		var step := pole_part.size.y * fit
		var y := top
		while y < bottom:
			var part := minf(step, bottom - y)
			canvas.draw_texture_rect_region(horse_texture, Rect2(at.x + pole_x - pole_width / 2.0, y, pole_width, part),
				Rect2(pole_part.position, Vector2(pole_part.size.x, part / fit)), shade)
			y += step
	canvas.draw_set_transform(at, 0.0, Vector2(fit * wide, fit))
	canvas.draw_texture_rect(horse_texture, Rect2(-picture / 2.0, picture), false, shade)
	canvas.draw_set_transform(Vector2.ZERO)
