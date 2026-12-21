@tool
class_name ClockRoomArt
extends RoomArt
## Placeholder drawing of the Holiday Special, Part Five: the New Year clock room.
## See room_art.gd for how to replace it with a real image.
##
## Layout: left, an abandoned party table. Middle, a huge clock with no hands
## (MidnightClock draws them). Right, a piano under a snowy window.

const FLOOR_Y := 552.0
const FACE := Vector2(600, 284)
const PANEL := Color(0.2, 0.15, 0.17)
const PANEL_DARK := Color(0.11, 0.08, 0.11)
const WOOD := Color(0.36, 0.23, 0.16)
const WOOD_DARK := Color(0.2, 0.13, 0.1)
const BRASS := Color(0.74, 0.57, 0.29)
const BRASS_DARK := Color(0.42, 0.31, 0.16)
const CLOTH := Color(0.74, 0.72, 0.7)
const SILVER := Color(0.66, 0.7, 0.78)
const MOON := Color(0.7, 0.8, 1.0)


func _draw_background() -> void:
	_draw_walls()
	_draw_window()
	_draw_floor()
	_draw_streamers()
	_draw_clock()
	_draw_table()
	_draw_piano()


func _draw_foreground() -> void:
	_draw_vignette()


func _draw_walls() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, FLOOR_Y), PANEL_DARK, PANEL)
	for column in range(13):
		for row in range(3):
			var rect := Rect2(8 + column * 100, 70 + row * 160, 86, 146)
			draw_rect(rect, Color(0.07, 0.05, 0.07, 0.8), false, 3.0)
			draw_rect(rect.grow(-5), Color(0.38, 0.29, 0.28, 0.25), false, 1.5)
	draw_rect(Rect2(0, FLOOR_Y - 12, room_size.x, 12), WOOD_DARK)


func _draw_window() -> void:
	var rect := Rect2(812, 100, 140, 210)
	draw_rect(rect.grow(10), WOOD_DARK.lightened(0.08))
	_vertical_gradient(rect, Color(0.06, 0.09, 0.22), Color(0.2, 0.28, 0.46))
	var rng := RandomNumberGenerator.new()
	rng.seed = 59
	for i in range(50):
		draw_circle(Vector2(rng.randf_range(816, 948), rng.randf_range(104, 306)), rng.randf_range(0.8, 2.2), Color(1, 1, 1, 0.7))
	draw_line(Vector2(882, 100), Vector2(882, 310), WOOD_DARK, 5.0)
	draw_line(Vector2(812, 200), Vector2(952, 200), WOOD_DARK, 5.0)
	_rounded_rect(Rect2(808, 303, 148, 8), Color(0.85, 0.9, 0.97), 4)


func _draw_floor() -> void:
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.15, 0.11, 0.12), Color(0.26, 0.19, 0.18))
	for i in range(18):
		var x := i * 76.0
		draw_line(Vector2(640 + (x - 640) * 0.8, FLOOR_Y), Vector2(x, room_size.y), Color(0.07, 0.05, 0.06), 1.5)
	# Moonlight from the window
	draw_colored_polygon(PackedVector2Array([Vector2(790, FLOOR_Y), Vector2(920, FLOOR_Y), Vector2(800, 715), Vector2(600, 715)]), Color(MOON, 0.08))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1959
	var colours: Array[Color] = [Color(0.6, 0.25, 0.28), BRASS, SILVER, Color(0.3, 0.42, 0.58)]
	for i in range(130):
		var at := Vector2(rng.randf_range(10, 1270), rng.randf_range(FLOOR_Y + 8, 715))
		draw_rect(Rect2(at, Vector2(rng.randf_range(2, 5), rng.randf_range(1.5, 3))), colours[i % 4].darkened(0.25))


func _draw_streamers() -> void:
	for span: Array in [[0.0, 250.0, 60.0], [250.0, 500.0, 46.0], [700.0, 980.0, 40.0], [980.0, 1280.0, 64.0]]:
		var line := PackedVector2Array()
		for i in range(25):
			var t := i / 24.0
			line.append(Vector2(lerpf(span[0], span[1], t), 62 + sin(t * PI) * float(span[2]) + sin(t * 40.0) * 3.0))
		draw_polyline(line, SILVER.darkened(0.25), 5.0)
	for balloon: Array in [[Vector2(250, 112), 1.0], [Vector2(282, 130), 0.8], [Vector2(742, 120), 0.9]]:
		var at: Vector2 = balloon[0]
		var k: float = balloon[1]
		draw_line(Vector2(at.x, 60), at, Color(SILVER, 0.5), 1.0)
		_ellipse(at, Vector2(19, 25) * k, Color(0.4, 0.41, 0.47))
		_ellipse(at + Vector2(-5, -8) * k, Vector2(5, 8) * k, Color(0.58, 0.6, 0.66))


func _draw_gear(centre: Vector2, size: float, teeth: int) -> void:
	for i in range(teeth):
		var direction := Vector2.from_angle(i * TAU / teeth)
		draw_line(centre, centre + direction * size * 1.16, BRASS_DARK, size * 0.2)
	draw_circle(centre, size, BRASS_DARK)
	draw_arc(centre, size * 0.84, 0, TAU, 30, BRASS, size * 0.14)
	draw_circle(centre, size * 0.2, BRASS)


func _draw_clock() -> void:
	_ellipse(Vector2(600, FLOOR_Y + 8), Vector2(160, 16), Color(0, 0, 0, 0.45))
	_polygon([Vector2(478, 162), Vector2(600, 84), Vector2(722, 162)], WOOD_DARK)
	draw_rect(Rect2(472, 158, 256, 14), WOOD)
	draw_rect(Rect2(482, 172, 236, 222), WOOD_DARK)
	draw_rect(Rect2(490, 178, 220, 212), WOOD)
	draw_rect(Rect2(502, 394, 196, 150), WOOD_DARK)
	draw_rect(Rect2(510, 398, 180, 146), WOOD.darkened(0.15))
	draw_rect(Rect2(470, 538, 260, 20), WOOD_DARK)
	_draw_gear(Vector2(508, 374), 24, 12)
	_draw_gear(Vector2(692, 375), 22, 11)
	_draw_gear(Vector2(700, 196), 18, 10)
	_draw_gear(Vector2(502, 194), 16, 10)
	draw_circle(FACE, 98, BRASS_DARK)
	draw_circle(FACE, 93, BRASS)
	draw_circle(FACE, 86, Color(0.84, 0.8, 0.69))
	_ellipse(FACE + Vector2(-20, -28), Vector2(48, 36), Color(1, 0.97, 0.86, 0.25))
	for i in range(60):
		var direction := Vector2.from_angle(i * TAU / 60.0 - PI / 2.0)
		draw_line(FACE + direction * (66.0 if i % 5 == 0 else 76.0), FACE + direction * 81.0, Color(0.2, 0.16, 0.16), 4.0 if i % 5 == 0 else 1.2)
	# The empty case at the bottom
	draw_rect(Rect2(544, 408, 112, 130), Color(0.05, 0.04, 0.05))


func _draw_table() -> void:
	_ellipse(Vector2(226, 600), Vector2(200, 16), Color(0, 0, 0, 0.4))
	for x: float in [66.0, 378.0]:
		draw_rect(Rect2(x, 500, 13, 96), WOOD_DARK)
	_polygon([Vector2(36, 438), Vector2(416, 438), Vector2(426, 462), Vector2(26, 462)], CLOTH)
	_polygon([Vector2(26, 462), Vector2(426, 462), Vector2(420, 540), Vector2(370, 552), Vector2(310, 538), Vector2(240, 554),
		Vector2(170, 538), Vector2(100, 552), Vector2(34, 538)], CLOTH.darkened(0.22))
	for x: float in [80.0, 150.0, 228.0, 300.0, 374.0]:
		draw_line(Vector2(x, 464), Vector2(x - 4, 538), CLOTH.darkened(0.36), 2.0)
	_ellipse(Vector2(330, 500), Vector2(22, 12), Color(0.5, 0.3, 0.3, 0.35))
	for x: float in [92.0, 380.0]:
		_ellipse(Vector2(x, 450), Vector2(24, 6), SILVER.darkened(0.25))
		_ellipse(Vector2(x, 449), Vector2(15, 3.5), SILVER.darkened(0.4))
	# Candles burnt down to stubs, and an empty cake stand
	for x: float in [186.0, 270.0]:
		draw_rect(Rect2(x - 5, 426, 10, 22), Color(0.82, 0.78, 0.68))
		draw_line(Vector2(x, 426), Vector2(x + 1, 420), Color.BLACK, 1.5)
		_ellipse(Vector2(x, 450), Vector2(13, 3.5), BRASS_DARK)
	draw_rect(Rect2(225, 412, 7, 36), SILVER.darkened(0.3))
	_ellipse(Vector2(228, 410), Vector2(36, 7), SILVER.darkened(0.1))
	for i in range(6):
		draw_circle(Vector2(208 + i * 8, 407 + (i % 2) * 2), 1.8, Color(0.4, 0.27, 0.2))


func _draw_piano() -> void:
	_ellipse(Vector2(876, 572), Vector2(136, 14), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(756, 372, 240, 190), Color(0.1, 0.07, 0.08))
	draw_rect(Rect2(748, 364, 256, 12), Color(0.19, 0.13, 0.13))
	draw_rect(Rect2(772, 386, 208, 56), Color(0.15, 0.1, 0.11))
	draw_rect(Rect2(838, 392, 76, 44), Color(0.8, 0.76, 0.64))
	for i in range(5):
		draw_line(Vector2(844, 400 + i * 7), Vector2(908, 400 + i * 7), Color(0.3, 0.26, 0.26), 1.0)
	draw_rect(Rect2(748, 452, 256, 22), Color(0.19, 0.13, 0.13))
	draw_rect(Rect2(764, 450, 224, 14), Color(0.86, 0.83, 0.74))
	for i in range(28):
		draw_line(Vector2(764 + i * 8, 450), Vector2(764 + i * 8, 464), Color(0.25, 0.22, 0.22), 1.0)
		if i % 7 not in [2, 6]:
			draw_rect(Rect2(769 + i * 8, 450, 5, 8), Color(0.06, 0.05, 0.06))
	for x: float in [752.0, 986.0]:
		draw_rect(Rect2(x, 474, 14, 88), Color(0.16, 0.11, 0.11))
	for x: float in [862.0, 884.0]:
		_ellipse(Vector2(x, 556), Vector2(7, 3.5), BRASS)
