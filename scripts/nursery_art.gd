@tool
class_name NurseryArt
extends RoomArt
## Code-drawn stand-in for the Nursery: moonlight, faded wallpaper, and bars on the window.

const FLOOR_Y := 440.0
const PAPER := Color(0.33, 0.38, 0.47)
const PAINT := Color(0.62, 0.63, 0.64)
const WOOD := Color(0.36, 0.25, 0.18)
const MOON := Color(0.7, 0.82, 1.0)


func _draw_background() -> void:
	_draw_shell()
	_draw_window()
	_draw_bed()
	_draw_shelves()
	_draw_furniture()
	_draw_horse()
	_draw_door()


func _draw_foreground() -> void:
	# A slanting patch of moonlight, crossed by the shadows of the bars.
	for pane in range(4):
		var x := 150.0 + pane * 46.0
		_polygon([Vector2(x, 340), Vector2(x + 34, 340), Vector2(x + 330, 700), Vector2(x + 262, 700)], Color(MOON, 0.05))
	_horizontal_gradient(Rect2(1100, 0, room_size.x - 1100, room_size.y), Color(0.01, 0.01, 0.05, 0.0), Color(0.01, 0.01, 0.05, 0.4))
	_draw_vignette()


func _draw_shell() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, FLOOR_Y), PAPER.darkened(0.45), PAPER)
	for x in range(20, int(room_size.x), 62):
		draw_line(Vector2(x, 56), Vector2(x, 372), Color(1, 1, 1, 0.035), 12.0)
		for y in range(96, 370, 66):
			# Little cranes, all the way round the room.
			var at := Vector2(x + 31, y + (x / 62 % 2) * 33)
			draw_polyline(PackedVector2Array([at + Vector2(-7, -7), at + Vector2(-1, -9), at, at + Vector2(9, 2), at + Vector2(1, 4), at + Vector2(1, 12)]), Color(0.8, 0.85, 0.95, 0.13), 1.6)
	draw_rect(Rect2(0, 374, room_size.x, FLOOR_Y - 374), PAINT.darkened(0.42))
	draw_rect(Rect2(0, 368, room_size.x, 7), PAINT.darkened(0.2))
	draw_rect(Rect2(0, FLOOR_Y - 12, room_size.x, 12), PAINT.darkened(0.3))
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.24, 0.18, 0.15), Color(0.34, 0.26, 0.21))
	for row in range(8):
		var y := FLOOR_Y + row * row * 4.6 + row * 6.0
		draw_line(Vector2(0, y), Vector2(room_size.x, y), Color(0, 0, 0, 0.25), 1.6)
	# The rug.
	_ellipse(Vector2(870, 612), Vector2(640, 86), Color(0.36, 0.2, 0.22))
	_ellipse(Vector2(870, 612), Vector2(610, 78), Color(0.5, 0.42, 0.34))
	_ellipse(Vector2(870, 612), Vector2(590, 72), Color(0.27, 0.3, 0.38))


func _draw_window() -> void:
	draw_rect(Rect2(124, 128, 212, 216), PAINT)
	_vertical_gradient(Rect2(136, 140, 188, 192), Color(0.13, 0.2, 0.36), Color(0.3, 0.4, 0.56))
	draw_circle(Vector2(276, 186), 20, Color(0.93, 0.95, 0.9))
	_glow(Vector2(276, 186), 26, 6, 9, Color(MOON, 0.06))
	draw_rect(Rect2(226, 140, 8, 192), PAINT)
	draw_rect(Rect2(136, 232, 188, 8), PAINT)
	for bar in range(7):
		draw_line(Vector2(150 + bar * 27, 140), Vector2(150 + bar * 27, 332), Color(0.8, 0.82, 0.84), 4.0)
	draw_rect(Rect2(112, 342, 236, 10), PAINT.lightened(0.15))
	for side: Array in [[92.0, 134.0], [368.0, 326.0]]:
		_polygon([Vector2(side[0], 112), Vector2(side[1], 112), Vector2(side[0] + (side[1] - side[0]) * 0.4, 368), Vector2(side[0], 368)], Color(0.36, 0.2, 0.24))
	draw_line(Vector2(80, 110), Vector2(380, 110), WOOD.lightened(0.1), 7.0)


func _draw_bed() -> void:
	# A child's bed. A grown man has slept in it for six years.
	for post: float in [430, 670]:
		draw_rect(Rect2(post, 312 if post < 500 else 350, 12, 132), PAINT)
		draw_circle(Vector2(post + 6, 310 if post < 500 else 348), 8, Color(0.75, 0.6, 0.32))
	for rail in range(5):
		draw_line(Vector2(438 + rail * 0.1, 330 + rail * 12), Vector2(470, 330 + rail * 12), PAINT.darkened(0.1), 4.0)
	draw_rect(Rect2(440, 384, 234, 22), Color(0.75, 0.76, 0.78))
	_polygon([Vector2(536, 378), Vector2(672, 382), Vector2(676, 428), Vector2(530, 428)], Color(0.35, 0.43, 0.56))
	for patch in range(5):
		draw_line(Vector2(556 + patch * 24, 379), Vector2(554 + patch * 25, 428), Color(0.75, 0.7, 0.62, 0.5), 2.0)
	draw_line(Vector2(533, 402), Vector2(675, 404), Color(0.75, 0.7, 0.62, 0.5), 2.0)


func _draw_shelves() -> void:
	draw_rect(Rect2(698, 368, 80, 10), WOOD.lightened(0.15))
	draw_rect(Rect2(700, 378, 76, 62), WOOD)
	for shelf: float in [240, 330]:
		draw_rect(Rect2(936, shelf, 262, 9), PAINT)
		for bracket: float in [952, 1172]:
			_polygon([Vector2(bracket, shelf + 9), Vector2(bracket + 9, shelf + 9), Vector2(bracket, shelf + 26)], PAINT.darkened(0.25))
	draw_rect(Rect2(1540, 328, 100, 9), PAINT)


func _draw_furniture() -> void:
	# The doll's house roof.
	_polygon([Vector2(1093, 368), Vector2(1155, 334), Vector2(1217, 368)], Color(0.38, 0.18, 0.17))
	# The school desk.
	draw_rect(Rect2(1240, 386, 124, 8), WOOD.lightened(0.18))
	for leg: float in [1250, 1346]:
		draw_rect(Rect2(leg, 430, 8, 34), WOOD.darkened(0.2))
	draw_rect(Rect2(1262, 456, 84, 8), WOOD)
	# The toy theatre's gilt front.
	_polygon([Vector2(1224, 208), Vector2(1302, 176), Vector2(1380, 208)], Color(0.68, 0.52, 0.26))
	draw_rect(Rect2(1226, 206, 152, 122), Color(0.55, 0.42, 0.22))
	# The doll's pram.
	draw_arc(Vector2(1626, 398), 26, PI, PI * 1.6, 16, Color(0.2, 0.24, 0.34), 14.0)
	draw_line(Vector2(1546, 408), Vector2(1522, 374), Color(0.7, 0.7, 0.72), 4.0)
	for wheel: float in [1564, 1616]:
		draw_arc(Vector2(wheel, 456), 11, 0, TAU, 22, Color(0.7, 0.7, 0.72), 3.0, true)


func _draw_horse() -> void:
	var grey := Color(0.63, 0.63, 0.66)
	draw_arc(Vector2(1458, 262), 210, PI * 0.33, PI * 0.67, 34, Color(0.6, 0.22, 0.2), 9.0, true)
	for leg: Array in [[1424, 1396], [1434, 1420], [1482, 1498], [1492, 1524]]:
		draw_line(Vector2(leg[0], 400), Vector2(leg[1], 462), grey.darkened(0.12), 11.0)
	_ellipse(Vector2(1458, 390), Vector2(62, 28), grey)
	draw_line(Vector2(1504, 382), Vector2(1528, 328), grey, 27.0)
	_ellipse(Vector2(1541, 322), Vector2(25, 13), grey)
	_polygon([Vector2(1522, 314), Vector2(1526, 294), Vector2(1534, 312)], grey)
	draw_circle(Vector2(1541, 318), 2.6, Color(0.05, 0.05, 0.06))
	draw_line(Vector2(1512, 318), Vector2(1492, 366), Color(0.2, 0.17, 0.2), 9.0)
	draw_polyline(PackedVector2Array([Vector2(1398, 384), Vector2(1382, 398), Vector2(1378, 428)]), Color(0.2, 0.17, 0.2), 9.0)
	draw_polyline(PackedVector2Array([Vector2(1560, 326), Vector2(1532, 352), Vector2(1498, 364)]), Color(0.5, 0.2, 0.18), 3.0)


func _draw_door() -> void:
	draw_rect(Rect2(1698, 170, 128, 270), PAINT.darkened(0.15))
	draw_rect(Rect2(1708, 180, 108, 260), PAINT.darkened(0.35))
	for panel: float in [196, 316]:
		draw_rect(Rect2(1724, panel, 76, 104), PAINT.darkened(0.45))
	draw_circle(Vector2(1722, 316), 5, Color(0.75, 0.6, 0.32))
