@tool
class_name LongGalleryArt
extends RoomArt
## Code-drawn stand-in for the Long Gallery: moonlight, dark portraits and a very long carpet.

const FLOOR_Y := 484.0
const WALL := Color(0.25, 0.15, 0.17)
const PANEL := Color(0.2, 0.14, 0.11)
const GILT := Color(0.62, 0.48, 0.25)
const WOOD := Color(0.33, 0.2, 0.14)
const MARBLE := Color(0.7, 0.7, 0.7)
const MOON := Color(0.68, 0.8, 1.0)
const WINDOWS: Array[float] = [270.0, 760.0, 1262.0, 1570.0, 2230.0]


func _draw_background() -> void:
	_draw_shell()
	for x in WINDOWS:
		_draw_window(x)
	_draw_portraits()
	_draw_small_door()
	_draw_armour(Vector2(832, 484))
	_draw_statue()
	_draw_bust()
	_draw_piano()
	_draw_tables()
	_draw_library_door()


func _draw_foreground() -> void:
	for x in WINDOWS:
		_polygon([Vector2(x - 44, 352), Vector2(x + 44, 352), Vector2(x + 210, 716), Vector2(x + 40, 716)], Color(MOON, 0.055))
	_draw_vignette()


func _draw_shell() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, 384), WALL.darkened(0.5), WALL)
	for x in range(0, int(room_size.x), 40):
		draw_line(Vector2(x, 84), Vector2(x, 380), Color(1, 0.8, 0.7, 0.03), 16.0)
	draw_rect(Rect2(0, 56, room_size.x, 20), PANEL.lightened(0.08))
	draw_rect(Rect2(0, 76, room_size.x, 4), GILT.darkened(0.35))
	draw_rect(Rect2(0, 380, room_size.x, FLOOR_Y - 380), PANEL)
	draw_rect(Rect2(0, 376, room_size.x, 7), PANEL.lightened(0.18))
	for x in range(10, int(room_size.x), 96):
		draw_rect(Rect2(x, 396, 78, 70), PANEL.lightened(0.07), false, 2.0)
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.17, 0.11, 0.08), Color(0.28, 0.19, 0.13))
	for row in range(7):
		draw_line(Vector2(0, FLOOR_Y + row * row * 6.0), Vector2(room_size.x, FLOOR_Y + row * row * 6.0), Color(0, 0, 0, 0.3), 1.6)
	draw_rect(Rect2(0, 534, room_size.x, 150), Color(0.33, 0.12, 0.13))
	for edge: float in [542, 670]:
		draw_rect(Rect2(0, edge, room_size.x, 5), GILT.darkened(0.25))
	for x in range(40, int(room_size.x), 128):
		_polygon([Vector2(x, 610), Vector2(x + 26, 580), Vector2(x + 52, 610), Vector2(x + 26, 640)], Color(0.24, 0.1, 0.13))
	# Walter's bare footprints, close to the wall, all the way to the Library.
	for step in range(29):
		var at := Vector2(150 + step * 82, 506 + (step % 2) * 11)
		_ellipse(at, Vector2(10, 3.6), Color(0.5, 0.45, 0.38, 0.3))
		draw_circle(at + Vector2(12, 0), 2.6, Color(0.5, 0.45, 0.38, 0.3))


func _draw_window(x: float) -> void:
	draw_rect(Rect2(x - 56, 108, 112, 244), PANEL.lightened(0.14))
	_vertical_gradient(Rect2(x - 47, 118, 94, 226), Color(0.12, 0.19, 0.34), Color(0.33, 0.44, 0.6))
	for bar: float in [-16, 16]:
		draw_line(Vector2(x + bar, 118), Vector2(x + bar, 344), PANEL.lightened(0.14), 3.0)
	for bar in range(5):
		draw_line(Vector2(x - 47, 158 + bar * 40), Vector2(x + 47, 158 + bar * 40), PANEL.lightened(0.14), 3.0)
	draw_rect(Rect2(x - 66, 350, 132, 10), PANEL.lightened(0.22))
	for side: float in [-1.0, 1.0]:
		_polygon([Vector2(x + side * 78, 98), Vector2(x + side * 34, 98), Vector2(x + side * 58, 368), Vector2(x + side * 80, 368)], Color(0.29, 0.1, 0.13))
	draw_line(Vector2(x - 88, 98), Vector2(x + 88, 98), GILT, 6.0)


func _draw_portraits() -> void:
	_draw_portrait(Rect2(376, 122, 92, 120), Color(0.2, 0.23, 0.22), false)
	_draw_portrait(Rect2(640, 136, 34, 44), Color(0.25, 0.18, 0.2), false)
	_draw_portrait(Rect2(886, 116, 84, 108), Color(0.16, 0.19, 0.26), false)
	# Lavinia: the biggest picture in the room, with the steel key on her chain.
	_draw_portrait(Rect2(1050, 96, 142, 204), Color(0.1, 0.09, 0.12), true)
	_draw_portrait(Rect2(1662, 126, 92, 120), Color(0.19, 0.22, 0.27), false)
	draw_rect(Rect2(1786, 124, 92, 122), WALL.lightened(0.16))
	draw_circle(Vector2(1832, 116), 2.5, GILT)
	_draw_portrait(Rect2(1936, 118, 104, 136), Color(0.2, 0.15, 0.13), false)
	_draw_portrait(Rect2(2084, 142, 66, 84), Color(0.16, 0.2, 0.19), false)


func _draw_portrait(rect: Rect2, dress: Color, is_lavinia: bool) -> void:
	draw_rect(Rect2(rect.position + Vector2(4, 6), rect.size), Color(0, 0, 0, 0.4))
	draw_rect(rect, GILT)
	draw_rect(rect, GILT.lightened(0.3), false, 2.0)
	var canvas := rect.grow(-rect.size.x * 0.1)
	draw_rect(canvas, Color(0.13, 0.11, 0.1))
	var mid := canvas.get_center()
	var w := canvas.size.x
	_polygon([Vector2(mid.x - w * 0.4, canvas.end.y), Vector2(mid.x - w * 0.26, mid.y + w * 0.12), Vector2(mid.x + w * 0.26, mid.y + w * 0.12), Vector2(mid.x + w * 0.4, canvas.end.y)], dress)
	draw_rect(Rect2(mid.x - w * 0.06, mid.y - w * 0.05, w * 0.12, w * 0.2), Color(0.6, 0.48, 0.39))
	_ellipse(Vector2(mid.x, mid.y - w * 0.2), Vector2(w * 0.14, w * 0.19), Color(0.68, 0.56, 0.46))
	if is_lavinia:
		_ellipse(Vector2(mid.x, mid.y - w * 0.36), Vector2(w * 0.18, w * 0.12), Color(0.74, 0.74, 0.76))
		draw_arc(Vector2(mid.x, mid.y + w * 0.08), w * 0.15, 0.2, PI - 0.2, 18, Color(0.9, 0.72, 0.35), 2.0, true)
		draw_line(Vector2(mid.x, mid.y + w * 0.23), Vector2(mid.x, mid.y + w * 0.37), Color(0.8, 0.86, 0.92), 3.0)
		draw_circle(Vector2(mid.x, mid.y + w * 0.23), 3.6, Color(0.8, 0.86, 0.92))
		for eye: float in [-0.055, 0.055]:
			draw_circle(Vector2(mid.x + w * eye, mid.y - w * 0.22), 1.8, Color(0.04, 0.04, 0.06))


func _draw_small_door() -> void:
	draw_rect(Rect2(56, 300, 84, 184), Color(0.03, 0.03, 0.04))
	_polygon([Vector2(56, 300), Vector2(34, 290), Vector2(34, 498), Vector2(56, 484)], PANEL.lightened(0.16))
	draw_rect(Rect2(56, 300, 84, 184), PANEL.lightened(0.18), false, 4.0)


func _draw_armour(foot: Vector2) -> void:
	var steel := Color(0.44, 0.47, 0.53)
	draw_rect(Rect2(foot.x - 38, foot.y - 12, 76, 12), WOOD)
	for side: float in [-1.0, 1.0]:
		draw_line(foot + Vector2(side * 12, -86), foot + Vector2(side * 14, -14), steel.darkened(0.12), 15.0)
		draw_line(foot + Vector2(side * 27, -164), foot + Vector2(side * 34, -88), steel.darkened(0.1), 12.0)
		draw_circle(foot + Vector2(side * 26, -166), 13, steel.lightened(0.1))
	_polygon([foot + Vector2(-25, -176), foot + Vector2(25, -176), foot + Vector2(20, -110), foot + Vector2(26, -82), foot + Vector2(-26, -82), foot + Vector2(-20, -110)], steel)
	draw_line(foot + Vector2(0, -174), foot + Vector2(0, -112), steel.lightened(0.3), 2.0)
	draw_line(foot + Vector2(40, -210), foot + Vector2(40, -10), WOOD.lightened(0.1), 5.0)


func _draw_statue() -> void:
	# Old Josiah. His right hand is missing.
	draw_rect(Rect2(947, 380, 116, 12), MARBLE.darkened(0.1))
	_polygon([Vector2(976, 380), Vector2(984, 266), Vector2(1026, 266), Vector2(1034, 380)], MARBLE.darkened(0.12))
	draw_line(Vector2(984, 276), Vector2(970, 330), MARBLE.darkened(0.2), 13.0)
	draw_line(Vector2(1026, 276), Vector2(1052, 300), MARBLE, 13.0)
	draw_circle(Vector2(1055, 303), 4.5, Color(0.65, 0.5, 0.24))
	draw_rect(Rect2(998, 250, 14, 18), MARBLE.darkened(0.15))
	_ellipse(Vector2(1005, 238), Vector2(14, 18), MARBLE)
	_polygon([Vector2(993, 244), Vector2(1017, 244), Vector2(1005, 266)], MARBLE.darkened(0.08))


func _draw_bust() -> void:
	draw_rect(Rect2(1290, 386, 80, 8), MARBLE.darkened(0.2))
	_polygon([Vector2(1304, 386), Vector2(1314, 360), Vector2(1346, 360), Vector2(1356, 386)], MARBLE.darkened(0.12))
	_ellipse(Vector2(1330, 342), Vector2(14, 19), MARBLE)
	for curl in range(5):
		for side: float in [-1.0, 1.0]:
			draw_circle(Vector2(1330 + side * 15, 330 + curl * 8), 5.5, MARBLE.darkened(0.06))


func _draw_piano() -> void:
	draw_rect(Rect2(1562, 336, 176, 148), Color(0.12, 0.08, 0.08))
	draw_rect(Rect2(1554, 330, 192, 9), Color(0.22, 0.15, 0.14))
	draw_rect(Rect2(1574, 366, 152, 34), Color(0.18, 0.12, 0.11))
	draw_rect(Rect2(1556, 406, 188, 18), Color(0.82, 0.8, 0.74))
	for ivory in range(23):
		draw_line(Vector2(1556 + ivory * 8.2, 406), Vector2(1556 + ivory * 8.2, 424), Color(0.3, 0.28, 0.26), 1.0)
		if ivory % 7 not in [2, 6]:
			draw_rect(Rect2(1561.5 + ivory * 8.2, 406, 5, 10), Color(0.06, 0.05, 0.06))
	for string in range(6):
		draw_polyline(PackedVector2Array([Vector2(1586 + string * 23, 330), Vector2(1592 + string * 23, 314 - string % 3 * 6), Vector2(1604 + string * 23, 320)]), Color(0.75, 0.7, 0.55), 1.2)


func _draw_tables() -> void:
	draw_rect(Rect2(362, 430, 136, 9), WOOD.lightened(0.18))
	for leg: float in [374, 478]:
		draw_rect(Rect2(leg, 439, 8, 78), WOOD)
	draw_rect(Rect2(1904, 406, 222, 11), WOOD.lightened(0.18))
	draw_rect(Rect2(1912, 417, 206, 12), WOOD)
	for leg: float in [1916, 2104]:
		draw_rect(Rect2(leg, 429, 10, 62), WOOD)
	draw_rect(Rect2(2178, 434, 24, 50), WOOD)
	# Odds and ends in the middle of the carpet, one under each of the small sheets.
	for table: Vector2 in [Vector2(330, 604), Vector2(720, 620), Vector2(1890, 622)]:
		draw_rect(Rect2(table.x - 42, table.y, 84, 8), WOOD.lightened(0.2))
		draw_rect(Rect2(table.x - 6, table.y + 8, 12, 32), WOOD)
		draw_rect(Rect2(table.x - 26, table.y + 38, 52, 7), WOOD)
	draw_rect(Rect2(1062, 630, 96, 40), Color(0.42, 0.33, 0.22))
	for slat in range(4):
		draw_line(Vector2(1062, 640 + slat * 9), Vector2(1158, 640 + slat * 9), Color(0.27, 0.2, 0.13), 2.0)
	draw_rect(Rect2(1384, 560, 9, 108), WOOD)
	draw_rect(Rect2(1384, 616, 74, 10), Color(0.4, 0.15, 0.17))
	draw_rect(Rect2(1449, 624, 9, 46), WOOD)


func _draw_library_door() -> void:
	draw_rect(Rect2(2360, 210, 130, 274), PANEL.lightened(0.2))
	draw_rect(Rect2(2370, 220, 110, 264), PANEL.lightened(0.06))
	draw_rect(Rect2(2370, 220, 16, 264), Color(0.42, 0.72, 0.45))
	_glow(Vector2(2376, 350), 40, 7, 26, Color(0.4, 0.8, 0.5, 0.025))
	_polygon([Vector2(2370, 484), Vector2(2388, 484), Vector2(2300, 640), Vector2(2220, 640)], Color(0.4, 0.8, 0.5, 0.12))
