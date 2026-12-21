@tool
class_name ChristmasParlourArt
extends RoomArt
## Placeholder drawing of the Holiday Special, Part Two: the Christmas parlour.
## See room_art.gd for how to replace it with a real image.
##
## Layout: left, a dying Christmas tree. Middle, a fireplace with four stockings.
## Right, a side table and an armchair turned to face the wall.

const FLOOR_Y := 540.0
const WALL := Color(0.2, 0.29, 0.25)
const WALL_DARK := Color(0.12, 0.18, 0.17)
const WOOD := Color(0.33, 0.21, 0.15)
const WOOD_DARK := Color(0.19, 0.12, 0.1)
const STONE := Color(0.45, 0.43, 0.43)
const STONE_DARK := Color(0.29, 0.28, 0.3)
const PINE := Color(0.13, 0.27, 0.2)
const RED := Color(0.6, 0.14, 0.16)
const RED_DARK := Color(0.36, 0.08, 0.1)
const GOLD := Color(0.82, 0.65, 0.32)
const GLOW := Color(1.0, 0.66, 0.3)
const DUST := Color(0.8, 0.78, 0.72)
const MANTEL := Rect2(440, 278, 320, 20)
const HEARTH := Rect2(520, 400, 160, 140)
const LIGHTS: Array[Color] = [Color(1, 0.4, 0.3), Color(1, 0.8, 0.35), Color(0.45, 0.8, 0.5), Color(0.45, 0.65, 1)]


func _draw_background() -> void:
	_draw_walls()
	_draw_floor()
	_draw_paper_chains()
	_draw_doorway()
	_draw_fireplace()
	_draw_tree()
	_draw_table()
	_draw_armchair()


func _draw_foreground() -> void:
	# Cobwebs in the top corners, then the dark edges.
	for corner: Array in [[Vector2(0, 58), 1.0], [Vector2(1280, 58), -1.0]]:
		var at: Vector2 = corner[0]
		for i in range(5):
			var direction := Vector2.from_angle(i * PI / 8.0)
			draw_line(at, at + Vector2(direction.x * corner[1], direction.y) * 95, Color(DUST, 0.3), 1.0)
		for ring in range(1, 5):
			var web := PackedVector2Array()
			for i in range(5):
				var direction := Vector2.from_angle(i * PI / 8.0)
				web.append(at + Vector2(direction.x * corner[1], direction.y) * ring * 21.0)
			draw_polyline(web, Color(DUST, 0.25), 1.0)
	_draw_vignette()


func _draw_walls() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, FLOOR_Y), WALL_DARK, WALL)
	var x := 20.0
	while x < room_size.x:
		draw_line(Vector2(x, 60), Vector2(x, 420), Color(0.34, 0.42, 0.34, 0.35), 7.0)
		x += 44.0
	# Peeling paper
	for tear: Array in [[Vector2(392, 60), 40.0], [Vector2(1010, 60), 55.0], [Vector2(806, 60), 26.0]]:
		var top: Vector2 = tear[0]
		var long: float = tear[1]
		_polygon([top, top + Vector2(34, 0), top + Vector2(22, long), top + Vector2(6, long * 1.5)], Color(0.43, 0.4, 0.34))
		_polygon([top + Vector2(6, long * 1.5), top + Vector2(22, long), top + Vector2(28, long * 1.4)], Color(0.5, 0.53, 0.42))
	draw_rect(Rect2(0, 420, room_size.x, FLOOR_Y - 420), WOOD_DARK)
	draw_rect(Rect2(0, 416, room_size.x, 8), WOOD)
	for i in range(14):
		draw_rect(Rect2(10 + i * 94, 436, 76, 86), WOOD, false, 2.0)


func _draw_floor() -> void:
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.2, 0.13, 0.11), Color(0.3, 0.2, 0.15))
	for i in range(1, 6):
		var y := FLOOR_Y + i * i * 7.0
		draw_line(Vector2(0, y), Vector2(room_size.x, y), Color(0.1, 0.06, 0.06), 1.5)
	draw_rect(Rect2(0, FLOOR_Y - 8, room_size.x, 8), WOOD)
	_ellipse(Vector2(610, 644), Vector2(250, 56), RED_DARK)
	_ellipse(Vector2(610, 644), Vector2(232, 49), RED)
	_ellipse(Vector2(610, 644), Vector2(200, 41), GOLD.darkened(0.35))
	_ellipse(Vector2(610, 644), Vector2(194, 38), RED_DARK)
	_ellipse(Vector2(610, 600), Vector2(170, 36), Color(GLOW, 0.1))


func _draw_paper_chains() -> void:
	for span: Array in [[0.0, 420.0], [420.0, 840.0], [840.0, 1280.0]]:
		for i in range(22):
			var t := i / 21.0
			var at := Vector2(lerpf(span[0], span[1], t), 72 + sin(t * PI) * 58)
			draw_arc(at, 9, 0, TAU, 14, [RED, GOLD, PINE.lightened(0.2)][i % 3], 3.5)


func _draw_doorway() -> void:
	draw_rect(Rect2(1090, 190, 160, FLOOR_Y - 190), WOOD)
	draw_rect(Rect2(1104, 204, 132, FLOOR_Y - 204), Color(0.03, 0.03, 0.05))


func _draw_fireplace() -> void:
	draw_rect(Rect2(460, 298, 280, FLOOR_Y - 298), STONE_DARK)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1958
	for row in range(10):
		var x := 462.0 - (row % 2) * 18.0
		while x < 738.0:
			var left := maxf(x, 462.0)
			var right := minf(x + 42.0, 738.0)
			if right > left:
				draw_rect(Rect2(left, 300 + row * 24, right - left - 3, 21), STONE.darkened(rng.randf_range(0.0, 0.2)))
			x += 45.0
	draw_rect(HEARTH.grow(8), STONE_DARK)
	draw_rect(HEARTH, Color(0.05, 0.03, 0.04))
	_glow(Vector2(600, 520), 16, 6, 11, Color(GLOW, 0.08))
	for log: Array in [[Vector2(556, 526), Vector2(640, 514)], [Vector2(562, 512), Vector2(646, 528)]]:
		draw_line(log[0], log[1], Color(0.12, 0.07, 0.06), 13.0)
	for i in range(16):
		draw_circle(Vector2(rng.randf_range(556, 644), rng.randf_range(522, 534)), rng.randf_range(2, 5), Color(1, rng.randf_range(0.25, 0.6), 0.1))
	draw_rect(Rect2(490, FLOOR_Y - 4, 220, 14), STONE)
	draw_rect(MANTEL, WOOD)
	draw_rect(Rect2(MANTEL.position, Vector2(MANTEL.size.x, 5)), WOOD.lightened(0.2))
	for x: float in [458.0, 742.0]:
		draw_rect(Rect2(x - 5, 246, 10, 32), Color(0.86, 0.82, 0.7))
		_ellipse(Vector2(x, 238), Vector2(3.5, 7), Color(1, 0.8, 0.4))
		_glow(Vector2(x, 238), 10, 4, 8, Color(GLOW, 0.06))
	# Four stockings. The last one is much smaller than the others.
	for stocking: Array in [[490.0, 1.0], [546.0, 1.0], [602.0, 1.0], [662.0, 0.6]]:
		var x: float = stocking[0]
		var k: float = stocking[1]
		_polygon([Vector2(x, 300), Vector2(x + 26 * k, 300), Vector2(x + 26 * k, 300 + 48 * k), Vector2(x + 42 * k, 300 + 62 * k),
			Vector2(x + 36 * k, 300 + 76 * k), Vector2(x + 6 * k, 300 + 72 * k), Vector2(x, 300 + 56 * k)], RED)
		draw_rect(Rect2(x - 2, 298, 30 * k, 13 * k), DUST)


func _draw_tree() -> void:
	_ellipse(Vector2(205, 604), Vector2(150, 18), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(192, 540, 26, 46), WOOD_DARK)
	draw_rect(Rect2(168, 570, 74, 36), RED_DARK)
	for i in range(5):
		var y := 556.0 - i * 78.0
		var half := 152.0 - i * 26.0
		# The lowest branches have gone brown.
		var colour := Color(0.28, 0.23, 0.14) if i == 0 else PINE.lightened(i * 0.03)
		var points := PackedVector2Array([Vector2(205, y - 126)])
		for j in range(9):
			points.append(Vector2(205 + half - j * half / 4.0, y + (10 if j % 2 == 0 else -8)))
		draw_colored_polygon(points, colour)
		var lights := PackedVector2Array()
		for j in range(7):
			var t := j / 6.0
			lights.append(Vector2(205 + lerpf(-half, half, t) * 0.72, y - 34 + sin(t * PI) * 20))
		draw_polyline(lights, Color(GOLD, 0.5), 1.5)
		for j in range(7):
			if (i + j) % 4 == 0:
				draw_circle(lights[j], 3.5, Color(0.2, 0.2, 0.22))
			else:
				_glow(lights[j], 4, 3, 4, Color(LIGHTS[(i + j) % 4], 0.22))
				draw_circle(lights[j], 3.5, LIGHTS[(i + j) % 4])
	for i in range(5):
		var angle := -PI / 2.0 + i * TAU / 5.0
		draw_primitive(PackedVector2Array([Vector2(205, 112) + Vector2.from_angle(angle) * 19, Vector2(205, 112) + Vector2.from_angle(angle + 2.5) * 9,
			Vector2(205, 112) + Vector2.from_angle(angle - 2.5) * 9]), PackedColorArray([GOLD, GOLD, GOLD]), PackedVector2Array())
	draw_circle(Vector2(205, 112), 8, GOLD)


func _draw_table() -> void:
	_ellipse(Vector2(806, 586), Vector2(48, 9), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(801, 476, 11, 104), WOOD_DARK.lightened(0.06))
	_polygon([Vector2(776, 586), Vector2(836, 586), Vector2(812, 560), Vector2(800, 560)], WOOD_DARK.lightened(0.06))
	_ellipse(Vector2(806, 474), Vector2(54, 11), WOOD_DARK.lightened(0.1))
	_ellipse(Vector2(806, 471), Vector2(54, 10), WOOD.lightened(0.1))
	_glow(Vector2(830, 406), 22, 5, 14, Color(GLOW, 0.05))
	draw_rect(Rect2(827, 424, 6, 42), GOLD.darkened(0.3))
	_ellipse(Vector2(830, 468), Vector2(14, 4), GOLD.darkened(0.3))
	_polygon([Vector2(814, 386), Vector2(846, 386), Vector2(860, 428), Vector2(800, 428)], Color(0.86, 0.66, 0.4))


## The armchair has its back to us: whoever sits there is facing the wall.
func _draw_armchair() -> void:
	_ellipse(Vector2(934, 590), Vector2(88, 13), Color(0, 0, 0, 0.4))
	for x: float in [880.0, 980.0]:
		draw_rect(Rect2(x, 566, 11, 24), WOOD_DARK)
	_rounded_rect(Rect2(858, 466, 32, 106), RED_DARK, 13)
	_rounded_rect(Rect2(980, 466, 32, 106), RED_DARK, 13)
	_rounded_rect(Rect2(874, 350, 122, 222), RED_DARK.lightened(0.04), 26)
	_rounded_rect(Rect2(882, 358, 106, 206), RED.darkened(0.18), 22)
	for row in range(4):
		for column in range(3):
			draw_circle(Vector2(905 + column * 30, 392 + row * 42), 3, GOLD.darkened(0.35))
