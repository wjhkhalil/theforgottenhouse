@tool
class_name LibraryArt
extends RoomArt
## Code-drawn stand-in for the Library: green reading lamps, a low fire and walls of books.

const FLOOR_Y := 484.0
const WALL := Color(0.13, 0.19, 0.17)
const WOOD := Color(0.29, 0.17, 0.11)
const BRASS := Color(0.66, 0.5, 0.26)
const LAMP := Color(0.45, 0.85, 0.5)
const FIRE := Color(1.0, 0.55, 0.22)
## Left, top, right and bottom of the two bookcases.
const CASES: Array[Rect2] = [Rect2(240, 146, 290, 338), Rect2(1500, 126, 350, 358)]


func _draw_background() -> void:
	_draw_shell()
	_draw_gallery_door()
	for i in range(CASES.size()):
		_draw_bookcase(CASES[i], 11 + i)
	_draw_ladder()
	_draw_window()
	_draw_fireplace()
	_draw_desk()
	_draw_map()
	_draw_chess_table()
	_draw_map_table()
	_draw_glass_door()


func _draw_foreground() -> void:
	for lamp: Vector2 in [Vector2(760, 330), Vector2(1700, 520)]:
		_glow(lamp, 30, 8, 24, Color(LAMP, 0.018))
	_glow(Vector2(1180, 440), 40, 8, 26, Color(FIRE, 0.02))
	_draw_vignette()


func _draw_shell() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, FLOOR_Y), WALL.darkened(0.55), WALL)
	for x in range(30, int(room_size.x), 76):
		for y in range(100, 400, 76):
			_ellipse(Vector2(x + (y / 76 % 2) * 38, y), Vector2(9, 15), Color(0.5, 0.75, 0.6, 0.05))
	draw_rect(Rect2(0, 56, room_size.x, 22), WOOD.darkened(0.2))
	draw_rect(Rect2(0, 400, room_size.x, 84), WOOD.darkened(0.3))
	draw_rect(Rect2(0, 396, room_size.x, 6), WOOD.lightened(0.12))
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.16, 0.1, 0.07), Color(0.27, 0.17, 0.11))
	for row in range(7):
		draw_line(Vector2(0, FLOOR_Y + row * row * 6.0), Vector2(room_size.x, FLOOR_Y + row * row * 6.0), Color(0, 0, 0, 0.3), 1.6)
	_polygon([Vector2(760, 540), Vector2(1380, 540), Vector2(1470, 690), Vector2(670, 690)], Color(0.15, 0.27, 0.22))
	_polygon([Vector2(778, 550), Vector2(1362, 550), Vector2(1440, 680), Vector2(700, 680)], Color(0.2, 0.34, 0.27))
	draw_polyline(PackedVector2Array([Vector2(794, 560), Vector2(1346, 560), Vector2(1412, 668), Vector2(728, 668), Vector2(794, 560)]), BRASS.darkened(0.2), 2.0)


func _draw_gallery_door() -> void:
	draw_rect(Rect2(46, 206, 120, 278), WOOD.lightened(0.12))
	draw_rect(Rect2(56, 216, 100, 268), WOOD)
	for panel: float in [230, 356]:
		draw_rect(Rect2(68, panel, 76, 110), WOOD.lightened(0.09), false, 3.0)
	draw_circle(Vector2(146, 356), 5, BRASS)


func _draw_bookcase(rect: Rect2, seed_value: int) -> void:
	draw_rect(rect.grow(12), WOOD.lightened(0.05))
	draw_rect(rect, Color(0.05, 0.04, 0.035))
	draw_rect(Rect2(rect.position - Vector2(20, 18), Vector2(rect.size.x + 40, 12)), WOOD.lightened(0.16))
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var shelf := 4
	var height := rect.size.y / shelf
	for row in range(shelf):
		var bottom := rect.position.y + height * (row + 1)
		var x := rect.position.x + 3
		while x < rect.end.x - 12:
			var width := random.randf_range(8, 17)
			var tall := random.randf_range(0.6, 0.86) * height
			var color := Color.from_hsv(random.randf_range(0.0, 0.42), random.randf_range(0.3, 0.55), random.randf_range(0.17, 0.33))
			if random.randf() > 0.06:
				draw_rect(Rect2(x, bottom - 8 - tall, width - 1.2, tall), color)
				draw_line(Vector2(x + 1, bottom - 8 - tall * 0.8), Vector2(x + width - 2.5, bottom - 8 - tall * 0.8), Color(BRASS, 0.6), 1.5)
			x += width
		draw_rect(Rect2(rect.position.x, bottom - 8, rect.size.x, 8), WOOD.lightened(0.08))


func _draw_ladder() -> void:
	draw_line(Vector2(1506, 140), Vector2(1846, 140), BRASS, 4.0)
	for side: float in [0.0, 34.0]:
		draw_line(Vector2(1658 + side, 140), Vector2(1636 + side, 482), WOOD.lightened(0.3), 6.0)
	for rung in range(9):
		var t := (rung + 0.6) / 9.0
		var x := lerpf(1658, 1636, t)
		draw_line(Vector2(x, lerpf(140, 482, t)), Vector2(x + 34, lerpf(140, 482, t)), WOOD.lightened(0.22), 4.0)
	draw_circle(Vector2(1670, 480), 6, BRASS)


func _draw_window() -> void:
	draw_rect(Rect2(570, 118, 140, 286), WOOD.lightened(0.14))
	_vertical_gradient(Rect2(580, 128, 120, 266), Color(0.07, 0.11, 0.2), Color(0.17, 0.24, 0.35))
	draw_circle(Vector2(664, 176), 13, Color(0.8, 0.86, 0.94))
	draw_line(Vector2(640, 128), Vector2(640, 394), WOOD.lightened(0.14), 4.0)
	for bar in range(3):
		draw_line(Vector2(580, 194 + bar * 66), Vector2(700, 194 + bar * 66), WOOD.lightened(0.14), 4.0)
	for side: float in [-1.0, 1.0]:
		_polygon([Vector2(640 + side * 92, 104), Vector2(640 + side * 40, 104), Vector2(640 + side * 66, 400), Vector2(640 + side * 96, 400)], Color(0.14, 0.31, 0.22))
	draw_line(Vector2(540, 104), Vector2(740, 104), BRASS, 6.0)


func _draw_fireplace() -> void:
	draw_rect(Rect2(1086, 300, 196, 184), Color(0.36, 0.35, 0.33))
	draw_rect(Rect2(1070, 290, 228, 14), Color(0.46, 0.45, 0.42))
	draw_rect(Rect2(1122, 344, 124, 140), Color(0.05, 0.03, 0.03))
	for flame in range(5):
		var x := 1146.0 + flame * 19
		_polygon([Vector2(x - 11, 470), Vector2(x - 4, 440 - flame % 3 * 9), Vector2(x + 2, 452), Vector2(x + 8, 430 + flame % 2 * 12), Vector2(x + 12, 470)], Color(FIRE, 0.85))
	draw_rect(Rect2(1132, 468, 104, 8), Color(0.12, 0.1, 0.1))
	# The torn end of the bell pull.
	draw_line(Vector2(1354, 100), Vector2(1354, 176), Color(0.45, 0.14, 0.15), 7.0)
	draw_line(Vector2(1354, 176), Vector2(1349, 186), Color(0.45, 0.14, 0.15), 3.0)


func _draw_desk() -> void:
	draw_rect(Rect2(746, 398, 292, 14), WOOD.lightened(0.2))
	draw_rect(Rect2(756, 412, 280, 44), WOOD.lightened(0.04))
	for side: float in [756, 972]:
		draw_rect(Rect2(side, 412, 64, 76), WOOD.lightened(0.08))
		for drawer in range(2):
			draw_rect(Rect2(side + 6, 420 + drawer * 32, 52, 26), WOOD.lightened(0.18), false, 2.0)
			draw_circle(Vector2(side + 32, 433 + drawer * 32), 2.6, BRASS)
	_draw_lamp(Vector2(774, 398))


func _draw_lamp(foot: Vector2) -> void:
	draw_rect(Rect2(foot.x - 14, foot.y - 5, 28, 5), BRASS)
	draw_line(foot, foot + Vector2(0, -52), BRASS, 4.0)
	_polygon([foot + Vector2(-30, -48), foot + Vector2(-20, -70), foot + Vector2(20, -70), foot + Vector2(30, -48)], LAMP.darkened(0.25))
	draw_rect(Rect2(foot.x - 28, foot.y - 49, 56, 4), LAMP.lightened(0.5))


func _draw_map() -> void:
	draw_rect(Rect2(1886, 112, 150, 176), WOOD.lightened(0.15))
	draw_rect(Rect2(1894, 120, 134, 160), Color(0.66, 0.6, 0.45))
	_polygon([Vector2(1904, 270), Vector2(1912, 200), Vector2(1940, 160), Vector2(1970, 134), Vector2(2010, 150), Vector2(2018, 220), Vector2(1994, 268)], Color(0.5, 0.52, 0.36))
	draw_polyline(PackedVector2Array([Vector2(1930, 272), Vector2(1946, 236), Vector2(1938, 200), Vector2(1962, 160)]), Color(0.3, 0.42, 0.48), 3.0)
	_ellipse(Vector2(1988, 226), Vector2(15, 9), Color(0.3, 0.42, 0.48))


func _draw_chess_table() -> void:
	draw_rect(Rect2(500, 560, 124, 9), WOOD.lightened(0.25))
	draw_rect(Rect2(556, 569, 12, 66), WOOD.lightened(0.08))
	draw_rect(Rect2(528, 632, 68, 8), WOOD.lightened(0.08))
	for square in range(8):
		draw_rect(Rect2(514 + square * 12, 554, 12, 6), Color(0.8, 0.74, 0.6) if square % 2 else Color(0.15, 0.1, 0.08))
	for piece: float in [588, 600]:
		_polygon([Vector2(piece - 5, 554), Vector2(piece - 2, 536), Vector2(piece + 2, 536), Vector2(piece + 5, 554)], Color(0.12, 0.09, 0.09))
		draw_circle(Vector2(piece, 533), 4, Color(0.12, 0.09, 0.09))


func _draw_map_table() -> void:
	draw_rect(Rect2(1586, 538, 228, 11), WOOD.lightened(0.24))
	for leg: float in [1594, 1796]:
		draw_rect(Rect2(leg, 549, 10, 104), WOOD.lightened(0.05))
	_draw_lamp(Vector2(1790, 538))


func _draw_glass_door() -> void:
	draw_set_transform(Vector2(110, 0))
	draw_rect(Rect2(2184, 150, 176, 334), WOOD.lightened(0.14))
	_vertical_gradient(Rect2(2192, 160, 160, 324), Color(0.05, 0.11, 0.1), Color(0.24, 0.27, 0.14))
	for leaf in range(14):
		_ellipse(Vector2(2204 + leaf * 23 % 140, 390 - leaf * 17 % 110), Vector2(13, 6), Color(0.08, 0.17, 0.11))
	for bar in range(4):
		draw_line(Vector2(2192, 226 + bar * 66), Vector2(2352, 226 + bar * 66), WOOD.lightened(0.14), 3.0)
	draw_rect(Rect2(2266, 160, 12, 324), WOOD.lightened(0.14))
	_polygon([Vector2(2160, 134), Vector2(2226, 134), Vector2(2200, 300), Vector2(2212, 486), Vector2(2156, 486)], Color(0.14, 0.31, 0.22))
	_polygon([Vector2(2320, 134), Vector2(2386, 134), Vector2(2390, 486), Vector2(2338, 486), Vector2(2350, 300)], Color(0.14, 0.31, 0.22))
	draw_line(Vector2(2146, 134), Vector2(2400, 134), BRASS, 6.0)
	draw_set_transform(Vector2.ZERO)
