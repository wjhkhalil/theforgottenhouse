@tool
class_name OrangeryArt
extends RoomArt
## Code-drawn stand-in for the Orangery: a long wall of glass, black leaves and one low lamp.

const SILL_Y := 398.0
const FLOOR_Y := 484.0
const IRON := Color(0.16, 0.22, 0.2)
const STONE := Color(0.34, 0.35, 0.32)
const LEAF := Color(0.07, 0.15, 0.11)


func _draw_background() -> void:
	_draw_glass()
	_draw_wall_and_floor()
	_draw_library_door()
	_draw_bench()
	_draw_furniture()
	_draw_clutter()


func _draw_foreground() -> void:
	# Leaves hang down in front, black against the glass.
	for x in range(60, int(room_size.x), 290):
		for i in range(6):
			var from := Vector2(x + i * 26, 56)
			var to := from + Vector2(sin(x + i * 1.7) * 34, 46 + (x / 10 + i * 23) % 52)
			draw_line(from, to, LEAF, 3.0)
			_ellipse(to, Vector2(8, 17), LEAF)
	_draw_vignette()


func _draw_glass() -> void:
	_vertical_gradient(Rect2(0, 56, room_size.x, SILL_Y - 56), Color(0.24, 0.33, 0.34), Color(0.5, 0.55, 0.44))
	draw_circle(Vector2(1690, 120), 22, Color(0.75, 0.82, 0.8, 0.6))
	for x in range(0, int(room_size.x) + 1, 160):
		draw_rect(Rect2(x - 5, 56, 10, SILL_Y - 56), IRON)
		for bar: float in [53, 106]:
			draw_line(Vector2(x + bar, 56), Vector2(x + bar, SILL_Y), IRON.lightened(0.08), 2.0)
	for y: float in [128, 262]:
		draw_line(Vector2(0, y), Vector2(room_size.x, y), IRON.lightened(0.05), 5.0)
	for drop in range(140):
		var at := Vector2(fposmod(drop * 173.3, room_size.x), 70 + fposmod(drop * 61.7, 310))
		draw_line(at, at + Vector2(0, 7), Color(0.75, 0.85, 0.85, 0.17), 1.4)


func _draw_wall_and_floor() -> void:
	draw_rect(Rect2(0, SILL_Y, room_size.x, FLOOR_Y - SILL_Y), STONE.darkened(0.35))
	draw_rect(Rect2(0, SILL_Y - 6, room_size.x, 11), STONE)
	for row in range(3):
		for x in range(-40 + row % 2 * 40, int(room_size.x), 80):
			draw_rect(Rect2(x, SILL_Y + 8 + row * 26, 78, 24), STONE.darkened(0.28), false, 1.5)
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.13, 0.15, 0.14), Color(0.24, 0.24, 0.2))
	for row in range(6):
		var y := FLOOR_Y + row * row * 9.0
		draw_line(Vector2(0, y), Vector2(room_size.x, y), Color(0, 0, 0, 0.35), 2.0)
	for x in range(-600, int(room_size.x) + 600, 120):
		draw_line(Vector2(lerpf(x, 1280, 0.12), FLOOR_Y), Vector2(x, room_size.y), Color(0, 0, 0, 0.25), 2.0)


func _draw_library_door() -> void:
	draw_rect(Rect2(20, 170, 104, 314), IRON.lightened(0.12))
	_vertical_gradient(Rect2(30, 182, 84, 302), Color(0.2, 0.36, 0.24), Color(0.12, 0.2, 0.14))
	draw_line(Vector2(72, 182), Vector2(72, 484), IRON.lightened(0.12), 5.0)


func _draw_bench() -> void:
	var wood := Color(0.32, 0.25, 0.17)
	draw_rect(Rect2(140, 461, 356, 10), wood.lightened(0.16))
	draw_rect(Rect2(150, 471, 336, 42), wood)
	for leg: float in [154, 470]:
		draw_rect(Rect2(leg, 513, 12, 48), wood.darkened(0.2))
	for pot: float in [232, 254]:
		_polygon([Vector2(pot - 9, 442), Vector2(pot + 9, 442), Vector2(pot + 7, 461), Vector2(pot - 7, 461)], Color(0.5, 0.28, 0.18))


func _draw_furniture() -> void:
	# The iron pillar with the thermometer, and the iron table with Edith's box.
	draw_rect(Rect2(976, 56, 18, 428), IRON.lightened(0.05))
	draw_rect(Rect2(966, 470, 38, 14), IRON.lightened(0.1))
	draw_rect(Rect2(1420, 447, 124, 8), IRON.lightened(0.2))
	draw_line(Vector2(1482, 455), Vector2(1482, 520), IRON.lightened(0.16), 7.0)
	for foot: float in [-34, 34]:
		draw_line(Vector2(1482, 512), Vector2(1482 + foot, 532), IRON.lightened(0.16), 6.0)
	draw_rect(Rect2(2074, 266, 12, 230), Color(0.33, 0.26, 0.17))
	for leg: float in [2156, 2236]:
		draw_rect(Rect2(leg, 466, 8, 60), Color(0.3, 0.28, 0.21))
	_fern(Vector2(2200, 424), 46)


## Pots and tools that are not on the list, to hide the ones that are.
func _draw_clutter() -> void:
	var clay := Color(0.27, 0.19, 0.15)
	for pot: Vector2 in [Vector2(180, 560), Vector2(340, 566), Vector2(405, 548), Vector2(570, 560), Vector2(735, 580), Vector2(905, 562), Vector2(1240, 566), Vector2(1430, 574), Vector2(1620, 556), Vector2(1800, 566), Vector2(1985, 570), Vector2(2130, 560)]:
		_ellipse(pot + Vector2(0, 21), Vector2(26, 5), Color(0, 0, 0, 0.35))
		_polygon([pot + Vector2(-22, -14), pot + Vector2(22, -14), pot + Vector2(16, 21), pot + Vector2(-16, 21)], clay)
		draw_rect(Rect2(pot.x - 24, pot.y - 19, 48, 7), clay.lightened(0.08))
		_fern(pot + Vector2(0, -18), 27 + int(pot.x) % 14)


func _fern(at: Vector2, length: float) -> void:
	for i in range(7):
		var way := Vector2.from_angle(-PI * (0.12 + 0.76 * i / 6.0))
		var tip := at + way * length
		draw_line(at, tip, LEAF.lightened(0.07), 3.0)
		for leaf in range(1, 4):
			_ellipse(at.lerp(tip, leaf / 3.2), Vector2(8, 3.5), LEAF.lightened(0.04 + 0.03 * (i % 3)))
