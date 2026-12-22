@tool
class_name LaviniasRoomsArt
extends RoomArt
## Code-drawn stand-in for Lavinia's Rooms: firelight, grey silk and a closed bedroom door.

const FLOOR_Y := 484.0
const WALL := Color(0.3, 0.27, 0.33)
const WOOD := Color(0.33, 0.21, 0.16)
const GILT := Color(0.66, 0.53, 0.32)
const FIRE := Color(1.0, 0.56, 0.25)


func _draw_background() -> void:
	_draw_shell()
	_draw_left_side()
	_draw_window()
	_draw_telephone()
	_draw_fireplace()
	_draw_right_side()


func _draw_foreground() -> void:
	_glow(Vector2(1750, 440), 50, 10, 34, Color(FIRE, 0.022))
	_glow(Vector2(190, 372), 24, 6, 22, Color(1.0, 0.8, 0.5, 0.025))
	_draw_vignette()


func _draw_shell() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, FLOOR_Y), WALL.darkened(0.55), WALL.darkened(0.08))
	for x in range(24, int(room_size.x), 48):
		draw_line(Vector2(x, 80), Vector2(x, 420), Color(0.8, 0.78, 0.9, 0.035), 20.0)
		if x / 48 % 2 == 0:
			for y in range(120, 420, 84):
				_ellipse(Vector2(x, y), Vector2(5, 9), Color(0.85, 0.8, 0.95, 0.06))
	draw_rect(Rect2(0, 58, room_size.x, 18), WALL.lightened(0.12))
	draw_rect(Rect2(0, 420, room_size.x, 64), WOOD.darkened(0.25))
	draw_rect(Rect2(0, 416, room_size.x, 6), WOOD.lightened(0.15))
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.17, 0.11, 0.1), Color(0.26, 0.17, 0.14))
	_polygon([Vector2(260, 524), Vector2(1420, 524), Vector2(1500, 690), Vector2(180, 690)], Color(0.29, 0.27, 0.36))
	_polygon([Vector2(286, 534), Vector2(1396, 534), Vector2(1462, 678), Vector2(222, 678)], Color(0.35, 0.33, 0.43))
	for x in range(330, 1380, 130):
		_ellipse(Vector2(x, 604), Vector2(24, 11), Color(0.29, 0.27, 0.36))
	_polygon([Vector2(1620, 536), Vector2(1900, 536), Vector2(1936, 660), Vector2(1584, 660)], Color(0.4, 0.23, 0.22))


func _draw_left_side() -> void:
	# The lamp table by the wall, and the dressing table.
	draw_rect(Rect2(126, 446, 130, 8), WOOD.lightened(0.2))
	draw_rect(Rect2(132, 454, 118, 44), WOOD)
	for leg: float in [134, 240]:
		draw_rect(Rect2(leg, 498, 8, 26), WOOD.darkened(0.2))
	draw_line(Vector2(214, 446), Vector2(214, 398), GILT, 5.0)
	_polygon([Vector2(184, 400), Vector2(196, 362), Vector2(232, 362), Vector2(244, 400)], Color(0.95, 0.83, 0.6))
	draw_rect(Rect2(248, 418, 236, 9), WOOD.lightened(0.28))
	draw_rect(Rect2(256, 427, 220, 50), WOOD.lightened(0.06))
	for leg: float in [260, 464]:
		draw_rect(Rect2(leg, 477, 9, 40), WOOD.darkened(0.1))
	draw_rect(Rect2(638, 470, 116, 9), WOOD.lightened(0.2))
	draw_rect(Rect2(646, 479, 10, 38), WOOD)
	draw_rect(Rect2(736, 479, 10, 38), WOOD)
	# The writing desk.
	draw_rect(Rect2(792, 415, 188, 9), WOOD.lightened(0.24))
	draw_rect(Rect2(800, 424, 172, 42), WOOD.lightened(0.02))
	for leg: float in [804, 958]:
		draw_rect(Rect2(leg, 466, 9, 52), WOOD.darkened(0.1))


func _draw_window() -> void:
	draw_rect(Rect2(1166, 112, 150, 304), WOOD.lightened(0.18))
	_vertical_gradient(Rect2(1176, 122, 130, 280), Color(0.08, 0.11, 0.2), Color(0.3, 0.33, 0.42))
	# The ruins of the mill, against the sky.
	_polygon([Vector2(1180, 402), Vector2(1180, 340), Vector2(1200, 352), Vector2(1200, 316), Vector2(1222, 336), Vector2(1222, 372),
			Vector2(1250, 366), Vector2(1250, 270), Vector2(1262, 270), Vector2(1262, 350), Vector2(1290, 378), Vector2(1302, 402)], Color(0.04, 0.04, 0.07))
	draw_line(Vector2(1241, 122), Vector2(1241, 402), WOOD.lightened(0.18), 4.0)
	for y: float in [214, 308]:
		draw_line(Vector2(1176, y), Vector2(1306, y), WOOD.lightened(0.18), 4.0)
	draw_rect(Rect2(1156, 408, 176, 9), WOOD.lightened(0.3))
	for side: float in [-1.0, 1.0]:
		_polygon([Vector2(1241 + side * 112, 100), Vector2(1241 + side * 58, 100), Vector2(1241 + side * 80, 416), Vector2(1241 + side * 114, 416)], Color(0.38, 0.36, 0.47))
	draw_line(Vector2(1118, 100), Vector2(1364, 100), GILT, 6.0)


func _draw_telephone() -> void:
	draw_rect(Rect2(1366, 398, 128, 10), WOOD.lightened(0.24))
	var black := Color(0.07, 0.06, 0.08)
	_polygon([Vector2(1402, 398), Vector2(1412, 368), Vector2(1450, 368), Vector2(1460, 398)], black)
	draw_circle(Vector2(1431, 382), 10, Color(0.5, 0.47, 0.42))
	draw_circle(Vector2(1431, 382), 4, black)
	draw_line(Vector2(1398, 360), Vector2(1464, 360), black, 9.0)
	for end: float in [1399, 1463]:
		draw_circle(Vector2(end, 364), 9, black)


func _draw_fireplace() -> void:
	var marble := Color(0.52, 0.5, 0.52)
	draw_rect(Rect2(1636, 304, 226, 180), marble.darkened(0.2))
	draw_rect(Rect2(1616, 292, 266, 14), marble)
	draw_rect(Rect2(1682, 346, 134, 138), Color(0.05, 0.03, 0.04))
	for flame in range(5):
		var x := 1710.0 + flame * 20
		_polygon([Vector2(x - 11, 470), Vector2(x - 5, 446 - flame % 2 * 14), Vector2(x + 1, 454), Vector2(x + 7, 434 + flame % 3 * 8), Vector2(x + 12, 470)], Color(FIRE, 0.8))
	draw_rect(Rect2(1692, 468, 114, 8), Color(0.12, 0.1, 0.11))
	# The clock that strikes.
	_polygon([Vector2(1750, 292), Vector2(1754, 250), Vector2(1778, 232), Vector2(1802, 250), Vector2(1806, 292)], GILT.darkened(0.25))
	draw_circle(Vector2(1778, 262), 17, Color(0.9, 0.87, 0.78))
	draw_line(Vector2(1778, 262), Vector2(1778, 249), Color(0.1, 0.08, 0.08), 2.0)
	draw_line(Vector2(1778, 262), Vector2(1786, 257), Color(0.1, 0.08, 0.08), 2.5)
	# Augustus, over the mantelpiece.
	draw_rect(Rect2(1700, 106, 104, 108), GILT)
	draw_rect(Rect2(1710, 116, 84, 88), Color(0.13, 0.11, 0.12))
	_polygon([Vector2(1722, 204), Vector2(1732, 172), Vector2(1772, 172), Vector2(1782, 204)], Color(0.2, 0.2, 0.24))
	_ellipse(Vector2(1752, 154), Vector2(13, 17), Color(0.62, 0.5, 0.42))


func _draw_right_side() -> void:
	draw_rect(Rect2(1896, 434, 150, 9), WOOD.lightened(0.26))
	draw_line(Vector2(1970, 443), Vector2(1970, 512), WOOD.lightened(0.05), 10.0)
	_ellipse(Vector2(1970, 514), Vector2(34, 6), WOOD.lightened(0.05))
	# Her bedroom door.
	draw_rect(Rect2(2166, 182, 128, 302), WOOD.lightened(0.16))
	draw_rect(Rect2(2180, 196, 100, 288), WOOD.darkened(0.05))
	for panel: float in [212, 346]:
		draw_rect(Rect2(2194, panel, 72, 112), WOOD.lightened(0.1), false, 3.0)
	draw_circle(Vector2(2192, 342), 5, GILT)
	draw_rect(Rect2(2180, 480, 100, 4), Color(0.02, 0.02, 0.03))
	# The edge of a curtain beyond it.
	draw_line(Vector2(2350, 100), Vector2(2350, 416), Color(0.38, 0.36, 0.47), 34.0)
