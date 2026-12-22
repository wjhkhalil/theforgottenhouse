@tool
class_name CraneHaltArt
extends RoomArt
## Code-drawn stand-in for the Crane Halt platform: night, rain and gas lamps.
## Final art: assign RoomBackground.replacement_texture and hide RoomForeground.

const WALL_TOP := 160.0
const PLATFORM_Y := 440.0
const EDGE_Y := 566.0
const BUILDING := Rect2(90, WALL_TOP, 1470, PLATFORM_Y - WALL_TOP)
const BRICK := Color(0.27, 0.17, 0.15)
const PAINT := Color(0.16, 0.24, 0.21)
const CREAM := Color(0.62, 0.55, 0.42)
const IRON := Color(0.1, 0.11, 0.13)
const LAMP := Color(1.0, 0.78, 0.42)
## x of each platform lamp, and whether it is lit. The far end was put out.
const LAMPS: Array[Array] = [[330.0, true], [1010.0, true], [1800.0, true], [2290.0, false]]


func _draw_background() -> void:
	_draw_sky()
	_draw_building()
	_draw_signal_box()
	_draw_gate()
	_draw_platform()
	_draw_track()
	for lamp in LAMPS:
		_draw_lamp(lamp[0], lamp[1])


func _draw_foreground() -> void:
	_draw_vignette()


func _draw_sky() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, PLATFORM_Y), Color(0.035, 0.05, 0.1), Color(0.13, 0.17, 0.25))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4101
	for i in range(18):
		_ellipse(Vector2(rng.randf_range(0, room_size.x), rng.randf_range(70, 210)),
				Vector2(rng.randf_range(120, 260), rng.randf_range(12, 30)), Color(0.2, 0.24, 0.33, 0.14))
	# The hill, with Crane House and its one lit window.
	_ellipse(Vector2(2260, 470), Vector2(620, 215), Color(0.03, 0.045, 0.06))
	var house := Vector2(2170, 262)
	var dark := Color(0.018, 0.025, 0.04)
	draw_rect(Rect2(house + Vector2(-62, -44), Vector2(124, 52)), dark)
	draw_rect(Rect2(house + Vector2(-90, -24), Vector2(180, 32)), dark)
	for peak: float in [-40.0, 0.0, 40.0]:
		_polygon([house + Vector2(peak - 22, -44), house + Vector2(peak, -66), house + Vector2(peak + 22, -44)], dark)
	for chimney: float in [-54.0, 20.0, 50.0]:
		draw_rect(Rect2(house + Vector2(chimney, -74), Vector2(8, 32)), dark)
	draw_rect(Rect2(house + Vector2(26, -30), Vector2(7, 11)), LAMP)
	_glow(house + Vector2(29, -25), 7, 4, 6, Color(LAMP, 0.09))
	for i in range(34):
		var x := 1540.0 + i * 32.0
		var height := rng.randf_range(24, 66)
		_polygon([Vector2(x - 20, PLATFORM_Y), Vector2(x, PLATFORM_Y - 40 - height), Vector2(x + 20, PLATFORM_Y)], Color(0.035, 0.055, 0.07))


func _draw_building() -> void:
	draw_rect(BUILDING, BRICK)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4102
	var row := 0
	var y := BUILDING.position.y
	while y < BUILDING.end.y:
		draw_line(Vector2(BUILDING.position.x, y), Vector2(BUILDING.end.x, y), Color(0, 0, 0, 0.22), 1.0)
		var x := BUILDING.position.x + (row % 2) * 18.0
		while x < BUILDING.end.x - 36:
			if rng.randf() < 0.35:
				draw_rect(Rect2(x, y, 34, 13), Color(1, 0.75, 0.6, rng.randf_range(0.01, 0.06)))
			x += 36.0
		y += 14.0
		row += 1
	draw_rect(Rect2(90, PLATFORM_Y - 58, 1470, 58), Color(0.1, 0.16, 0.14, 0.85))
	draw_rect(Rect2(90, PLATFORM_Y - 60, 1470, 4), CREAM.darkened(0.45))

	# Lamp room, waiting room, booking office, stationmaster's office.
	for pillar: float in [90, 312, 812, 1142, 1548]:
		draw_rect(Rect2(pillar, WALL_TOP, 14, PLATFORM_Y - WALL_TOP), BRICK.lightened(0.09))
	_draw_window(Rect2(118, 214, 40, 92), false)
	_draw_noticeboard()
	_draw_window(Rect2(560, 212, 60, 118), true)
	_draw_door(Rect2(634, 226, 74, 214))
	_draw_ticket_window()
	_draw_office_window()
	draw_rect(Rect2(1046, 214, 78, 52), Color(0.52, 0.4, 0.2))
	draw_rect(Rect2(1050, 218, 70, 44), Color(0.68, 0.53, 0.27))
	for line in range(4):
		draw_line(Vector2(1058, 227 + line * 9), Vector2(1112, 227 + line * 9), Color(0.36, 0.26, 0.12), 2.0)

	# Canopy with a wooden valance.
	draw_rect(Rect2(60, 122, 1530, 30), Color(0.12, 0.16, 0.17))
	draw_rect(Rect2(60, 118, 1530, 6), Color(0.3, 0.36, 0.38))
	for i in range(51):
		var left := 60.0 + i * 30.0
		_polygon([Vector2(left, 152), Vector2(left + 30, 152), Vector2(left + 30, 166), Vector2(left + 15, 178), Vector2(left, 166)],
				PAINT.lightened(0.12) if i % 2 == 0 else CREAM.darkened(0.35))
	_draw_name_board(Vector2(1678, 236))


func _draw_window(rect: Rect2, lit: bool) -> void:
	draw_rect(rect.grow(7), CREAM.darkened(0.3))
	draw_rect(rect, Color(0.72, 0.5, 0.24) if lit else Color(0.07, 0.1, 0.14))
	draw_line(Vector2(rect.get_center().x, rect.position.y), Vector2(rect.get_center().x, rect.end.y), CREAM.darkened(0.3), 4.0)
	draw_line(Vector2(rect.position.x, rect.position.y + 38), Vector2(rect.end.x, rect.position.y + 38), CREAM.darkened(0.3), 4.0)
	if lit:
		_glow(rect.get_center(), 50, 4, 20, Color(LAMP, 0.035))


func _draw_door(rect: Rect2) -> void:
	draw_rect(rect.grow_individual(7, 7, 7, 0), CREAM.darkened(0.3))
	draw_rect(rect, PAINT)
	draw_rect(Rect2(rect.position + Vector2(12, 14), Vector2(rect.size.x - 24, 70)), Color(0.55, 0.38, 0.19))
	draw_rect(Rect2(rect.position + Vector2(12, 104), Vector2(rect.size.x - 24, 90)), PAINT.darkened(0.25))
	draw_circle(Vector2(rect.end.x - 9, rect.position.y + 112), 4, Color(0.7, 0.55, 0.28))


func _draw_noticeboard() -> void:
	draw_rect(Rect2(388, 206, 144, 104), Color(0.2, 0.13, 0.08))
	draw_rect(Rect2(395, 213, 130, 90), Color(0.3, 0.33, 0.26))
	for paper: Rect2 in [Rect2(402, 220, 42, 54), Rect2(452, 226, 32, 30), Rect2(490, 220, 28, 44), Rect2(454, 264, 48, 30)]:
		draw_rect(paper, Color(0.66, 0.61, 0.48))
		for line in range(int(paper.size.y / 8) - 1):
			draw_line(paper.position + Vector2(4, 8 + line * 8), paper.position + Vector2(paper.size.x - 5, 8 + line * 8), Color(0.3, 0.27, 0.22, 0.7), 1.0)


func _draw_ticket_window() -> void:
	draw_rect(Rect2(904, 212, 132, 146), Color(0.26, 0.17, 0.1))
	draw_rect(Rect2(916, 224, 108, 116), Color(0.08, 0.07, 0.06))
	for bar in range(8):
		draw_line(Vector2(924 + bar * 13, 224), Vector2(924 + bar * 13, 316), Color(0.6, 0.47, 0.24), 2.5)
	draw_arc(Vector2(970, 340), 22, PI, TAU, 20, Color(0.6, 0.47, 0.24), 3.0, true)
	draw_rect(Rect2(894, 346, 152, 10), Color(0.4, 0.27, 0.16))


func _draw_office_window() -> void:
	draw_rect(Rect2(1306, 208, 226, 212), CREAM.darkened(0.3))
	draw_rect(Rect2(1314, 216, 210, 198), Color(0.2, 0.15, 0.1))
	draw_circle(Vector2(1480, 306), 60, Color(LAMP, 0.06))
	draw_circle(Vector2(1480, 306), 34, Color(LAMP, 0.1))
	_polygon([Vector2(1462, 314), Vector2(1498, 314), Vector2(1489, 292), Vector2(1471, 292)], Color(0.2, 0.42, 0.3))
	draw_rect(Rect2(1477, 314, 6, 48), Color(0.6, 0.47, 0.24))
	for shelf in range(3):
		draw_rect(Rect2(1326, 242 + shelf * 34, 100, 4), Color(0.36, 0.24, 0.14))
		for book in range(7):
			draw_rect(Rect2(1330 + book * 13, 221 + shelf * 34 + (book % 3) * 3, 10, 21 - (book % 3) * 3), Color(0.3, 0.2 + book * 0.015, 0.17))
	draw_rect(Rect2(1326, 362, 190, 14), Color(0.42, 0.28, 0.17))
	draw_rect(Rect2(1326, 376, 190, 38), Color(0.29, 0.19, 0.12))


func _draw_name_board(at: Vector2) -> void:
	for leg: float in [-84, 76]:
		draw_rect(Rect2(at.x + leg, at.y, 8, PLATFORM_Y - at.y), IRON)
	draw_rect(Rect2(at + Vector2(-104, -30), Vector2(208, 54)), Color(0.1, 0.15, 0.14))
	draw_rect(Rect2(at + Vector2(-100, -26), Vector2(200, 46)), CREAM, false, 2.0)
	draw_string(ThemeDB.fallback_font, at + Vector2(-100, 7), "CRANE HALT", HORIZONTAL_ALIGNMENT_CENTER, 200, 28, Color(0.84, 0.78, 0.62))


func _draw_signal_box() -> void:
	draw_rect(Rect2(1872, 344, 176, 96), BRICK.darkened(0.1))
	draw_rect(Rect2(1858, 212, 204, 134), Color(0.24, 0.3, 0.27))
	draw_rect(Rect2(1870, 224, 180, 112), Color(0.1, 0.12, 0.13))
	for post: float in [1912, 2006]:
		draw_rect(Rect2(post, 224, 5, 112), CREAM.darkened(0.35))
	_polygon([Vector2(1842, 214), Vector2(1960, 168), Vector2(2078, 214)], Color(0.1, 0.12, 0.15))
	for step in range(6):
		draw_rect(Rect2(2064 + step * 8, 346 + step * 16, 16, 4), Color(0.3, 0.22, 0.15))


func _draw_gate() -> void:
	for post: float in [2262, 2420]:
		draw_rect(Rect2(post, 326, 18, 114), Color(0.22, 0.23, 0.25))
		draw_circle(Vector2(post + 9, 320), 12, Color(0.25, 0.26, 0.28))
	for bar in range(10):
		draw_line(Vector2(2288 + bar * 14, 346), Vector2(2288 + bar * 14, PLATFORM_Y), IRON, 3.0)
	draw_line(Vector2(2280, 360), Vector2(2420, 360), IRON, 4.0)
	draw_line(Vector2(2280, 424), Vector2(2420, 424), IRON, 4.0)
	for i in range(8):
		draw_line(Vector2(2086 + i * 23, 390), Vector2(2086 + i * 23, PLATFORM_Y), Color(0.25, 0.25, 0.25), 5.0)
	draw_line(Vector2(2080, 404), Vector2(2262, 404), Color(0.25, 0.25, 0.25), 5.0)


func _draw_platform() -> void:
	_vertical_gradient(Rect2(0, PLATFORM_Y, room_size.x, EDGE_Y - PLATFORM_Y), Color(0.17, 0.18, 0.2), Color(0.27, 0.28, 0.3))
	for i in range(41):
		var x := i * 64.0
		draw_line(Vector2(x, PLATFORM_Y), Vector2(x + (x - 1280) * 0.03, EDGE_Y), Color(0, 0, 0, 0.18), 1.5)
	for y: float in [462, 494, 532]:
		draw_line(Vector2(0, y), Vector2(room_size.x, y), Color(0, 0, 0, 0.18), 1.5)
	for puddle: Array in [[Vector2(1290, 522), 72.0], [Vector2(770, 516), 60.0], [Vector2(1900, 500), 84.0], [Vector2(190, 500), 50.0]]:
		_ellipse(puddle[0], Vector2(puddle[1], puddle[1] * 0.17), Color(0.1, 0.14, 0.2, 0.9))
		_ellipse(puddle[0] + Vector2(-8, -2), Vector2(puddle[1] * 0.6, puddle[1] * 0.07), Color(0.5, 0.52, 0.55, 0.25))
	# Mud by the gate, where the motor car stood.
	_ellipse(Vector2(2300, 512), Vector2(170, 34), Color(0.16, 0.12, 0.09))
	for track: float in [500, 522]:
		draw_line(Vector2(2236, track), Vector2(2450, track - 14), Color(0.08, 0.06, 0.05), 6.0)
	# The porter's trolley under the trunk.
	draw_rect(Rect2(528, 526, 150, 7), Color(0.3, 0.2, 0.13))
	draw_line(Vector2(672, 528), Vector2(694, 462), Color(0.3, 0.2, 0.13), 5.0)
	for wheel: float in [552, 652]:
		draw_circle(Vector2(wheel, 538), 10, IRON)
		draw_circle(Vector2(wheel, 538), 4, Color(0.35, 0.35, 0.37))
	draw_rect(Rect2(0, EDGE_Y - 12, room_size.x, 10), Color(0.58, 0.57, 0.52))
	draw_rect(Rect2(0, EDGE_Y - 2, room_size.x, 30), Color(0.11, 0.11, 0.12))


func _draw_track() -> void:
	_vertical_gradient(Rect2(0, EDGE_Y + 28, room_size.x, room_size.y - EDGE_Y - 28), Color(0.07, 0.07, 0.08), Color(0.15, 0.14, 0.14))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4103
	for i in range(520):
		var shade := rng.randf_range(0.1, 0.24)
		draw_circle(Vector2(rng.randf_range(0, room_size.x), rng.randf_range(610, 716)), rng.randf_range(2, 5), Color(shade, shade, shade * 1.05))
	for i in range(54):
		draw_rect(Rect2(i * 48.0, 680, 26, 24), Color(0.13, 0.1, 0.08))
	draw_rect(Rect2(0, 684, room_size.x, 5), Color(0.42, 0.43, 0.46))
	draw_rect(Rect2(0, 700, room_size.x, 6), Color(0.48, 0.49, 0.52))


func _draw_lamp(x: float, lit: bool) -> void:
	draw_rect(Rect2(x - 4, 232, 8, 314), IRON)
	draw_rect(Rect2(x - 11, 534, 22, 14), IRON)
	draw_line(Vector2(x - 22, 262), Vector2(x + 22, 262), IRON, 4.0)
	_polygon([Vector2(x - 15, 190), Vector2(x + 15, 190), Vector2(x + 10, 230), Vector2(x - 10, 230)],
			Color(1.0, 0.86, 0.56) if lit else Color(0.13, 0.16, 0.2))
	_polygon([Vector2(x - 19, 191), Vector2(x, 172), Vector2(x + 19, 191)], IRON)
	if lit:
		_glow(Vector2(x, 212), 22, 8, 24, Color(LAMP, 0.028))
		_polygon([Vector2(x - 26, 234), Vector2(x + 26, 234), Vector2(x + 180, 540), Vector2(x - 180, 540)], Color(LAMP, 0.045))
		_ellipse(Vector2(x, 520), Vector2(180, 30), Color(LAMP, 0.1))
