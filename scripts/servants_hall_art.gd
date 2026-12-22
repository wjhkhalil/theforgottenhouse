@tool
class_name ServantsHallArt
extends RoomArt
## Code-drawn stand-in for the Servants' Hall. Everything in CLUTTER is only scenery:
## it matches none of the shapes in the list, so taking it is a wrong tap.

const FLOOR_Y := 440.0
const TABLE := Rect2(560, 540, 680, 52)
const PLASTER := Color(0.36, 0.33, 0.26)
const TILE := Color(0.2, 0.28, 0.26)
const WOOD := Color(0.34, 0.22, 0.14)
const IRON := Color(0.1, 0.1, 0.12)
const FIRE := Color(1.0, 0.5, 0.18)

const CLUTTER: Array[Array] = [
	[HiddenObjectData.PlaceholderStyle.ENAMEL_MUG, 280, 306],
	[HiddenObjectData.PlaceholderStyle.SOUP_TIN, 372, 300],
	[HiddenObjectData.PlaceholderStyle.BLUE_BOTTLE, 445, 298],
	[HiddenObjectData.PlaceholderStyle.BILLY_CAN, 262, 222],
	[HiddenObjectData.PlaceholderStyle.FLAT_IRON, 850, 214],
	[HiddenObjectData.PlaceholderStyle.PEWTER_CUP, 798, 214],
	[HiddenObjectData.PlaceholderStyle.HURRICANE_LAMP, 1345, 328],
	[HiddenObjectData.PlaceholderStyle.TEACUP, 640, 528],
	[HiddenObjectData.PlaceholderStyle.WASHBOARD, 485, 412],
	[HiddenObjectData.PlaceholderStyle.MEASURING_GLASS, 1010, 518],
	[HiddenObjectData.PlaceholderStyle.PESTLE, 1170, 522],
	[HiddenObjectData.PlaceholderStyle.SPANNER, 370, 520],
	[HiddenObjectData.PlaceholderStyle.CARBOLIC_SOAP, 1400, 520],
]


func _draw_background() -> void:
	_draw_shell()
	_draw_back_door()
	_draw_shelves()
	_draw_range()
	_draw_dresser()
	_draw_desk()
	_draw_bells()
	_draw_stairs()
	_draw_table()
	for thing in CLUTTER:
		draw_set_transform(Vector2(thing[1], thing[2]))
		PlaceholderArt.draw_object(self, thing[0])
	draw_set_transform(Vector2.ZERO)


func _draw_foreground() -> void:
	# The range is the only light, so the ends of the room fall into the dark.
	_horizontal_gradient(Rect2(0, 0, 560, room_size.y), Color(0.01, 0.02, 0.05, 0.42), Color(0.01, 0.02, 0.05, 0.0))
	_horizontal_gradient(Rect2(1140, 0, room_size.x - 1140, room_size.y), Color(0.01, 0.02, 0.05, 0.0), Color(0.01, 0.02, 0.05, 0.45))
	_draw_vignette()


func _draw_shell() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, 300), PLASTER.darkened(0.45), PLASTER)
	draw_rect(Rect2(0, 300, room_size.x, FLOOR_Y - 300), TILE)
	for x in range(0, int(room_size.x), 28):
		draw_line(Vector2(x, 300), Vector2(x, FLOOR_Y), Color(0, 0, 0, 0.2), 1.0)
	for y in range(300, int(FLOOR_Y), 28):
		draw_line(Vector2(0, y), Vector2(room_size.x, y), Color(0, 0, 0, 0.2), 1.0)
	draw_rect(Rect2(0, 294, room_size.x, 7), Color(0.12, 0.17, 0.16))
	for beam: float in [150, 620, 1090, 1570]:
		draw_rect(Rect2(beam, 56, 34, 44), WOOD.darkened(0.45))
	draw_rect(Rect2(0, 56, room_size.x, 16), WOOD.darkened(0.5))
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.21, 0.18, 0.16), Color(0.31, 0.27, 0.23))
	var y := FLOOR_Y
	var row := 0
	while y < room_size.y:
		draw_line(Vector2(0, y), Vector2(room_size.x, y), Color(0, 0, 0, 0.25), 2.0)
		var step := 90.0 + row * 14.0
		var x := (row % 2) * step * 0.5
		while x < room_size.x:
			draw_line(Vector2(x, y), Vector2(x, y + 34 + row * 8), Color(0, 0, 0, 0.2), 1.5)
			x += step
		y += 34.0 + row * 8.0
		row += 1


func _draw_back_door() -> void:
	draw_rect(Rect2(52, 172, 126, 268), WOOD.darkened(0.45))
	draw_rect(Rect2(62, 182, 106, 258), Color(0.18, 0.25, 0.26))
	for plank in range(4):
		draw_line(Vector2(62 + plank * 27, 182), Vector2(62 + plank * 27, FLOOR_Y), Color(0, 0, 0, 0.3), 2.0)
	draw_rect(Rect2(86, 206, 58, 52), Color(0.1, 0.14, 0.22))
	draw_line(Vector2(115, 206), Vector2(115, 258), WOOD.darkened(0.3), 4.0)
	draw_circle(Vector2(156, 326), 5, Color(0.6, 0.47, 0.24))
	_ellipse(Vector2(120, 462), Vector2(90, 13), Color(0.2, 0.13, 0.1))


func _draw_shelves() -> void:
	for shelf: float in [250, 324]:
		draw_rect(Rect2(212, shelf, 272, 8), WOOD)
		for bracket: float in [230, 460]:
			_polygon([Vector2(bracket, shelf + 8), Vector2(bracket + 9, shelf + 8), Vector2(bracket, shelf + 26)], WOOD.darkened(0.3))
	draw_line(Vector2(212, 160), Vector2(484, 160), WOOD, 8.0)
	for hook in range(6):
		draw_arc(Vector2(230 + hook * 46, 168), 6, 0, PI, 10, IRON, 3.0)
	for pan: float in [368, 414, 460]:
		draw_line(Vector2(pan, 172), Vector2(pan, 188), IRON, 4.0)
		draw_circle(Vector2(pan, 202), 16, Color(0.5, 0.29, 0.18))
		draw_circle(Vector2(pan, 202), 11, Color(0.33, 0.19, 0.13))


func _draw_range() -> void:
	draw_rect(Rect2(676, 56, 348, 384), Color(0.27, 0.19, 0.16))
	for row in range(27):
		draw_line(Vector2(676, 60 + row * 14), Vector2(1024, 60 + row * 14), Color(0, 0, 0, 0.2), 1.0)
	draw_rect(Rect2(660, 232, 380, 12), WOOD.lightened(0.08))
	draw_rect(Rect2(710, 268, 280, 172), Color(0.05, 0.045, 0.05))
	draw_rect(Rect2(722, 326, 256, 114), IRON)
	draw_rect(Rect2(716, 318, 268, 10), Color(0.24, 0.24, 0.27))
	draw_rect(Rect2(862, 350, 88, 58), FIRE.darkened(0.35))
	for flame in range(6):
		var x := 872.0 + flame * 13.0
		_polygon([Vector2(x - 8, 406), Vector2(x, 362 + (flame % 3) * 9), Vector2(x + 8, 406)], FIRE.lightened(0.12 * (flame % 2)))
	for bar in range(7):
		draw_line(Vector2(866 + bar * 14, 350), Vector2(866 + bar * 14, 410), IRON, 3.0)
	_ellipse(Vector2(768, 310), Vector2(28, 14), Color(0.16, 0.16, 0.18))
	draw_rect(Rect2(740, 296, 56, 14), Color(0.16, 0.16, 0.18))
	draw_line(Vector2(796, 304), Vector2(816, 292), Color(0.16, 0.16, 0.18), 6.0)
	_glow(Vector2(906, 384), 46, 10, 34, Color(FIRE, 0.022))
	_ellipse(Vector2(900, 500), Vector2(300, 48), Color(FIRE, 0.09))


func _draw_dresser() -> void:
	draw_rect(Rect2(1090, 158, 180, 282), WOOD)
	draw_rect(Rect2(1100, 168, 160, 170), WOOD.darkened(0.45))
	draw_rect(Rect2(1080, 338, 200, 10), WOOD.lightened(0.12))
	for shelf in range(3):
		var y := 218.0 + shelf * 54.0
		draw_rect(Rect2(1100, y, 160, 5), WOOD.lightened(0.05))
		for plate in range(4):
			var at := Vector2(1120 + plate * 40, y - 19)
			draw_circle(at, 17, Color(0.66, 0.66, 0.6))
			draw_arc(at, 13, 0, TAU, 22, Color(0.25, 0.34, 0.5), 2.0, true)


func _draw_desk() -> void:
	draw_rect(Rect2(1290, 352, 166, 9), WOOD.lightened(0.15))
	draw_rect(Rect2(1298, 361, 150, 38), WOOD)
	for leg: float in [1300, 1438]:
		draw_rect(Rect2(leg, 399, 9, 41), WOOD.darkened(0.2))


func _draw_bells() -> void:
	draw_rect(Rect2(1090, 104, 500, 9), WOOD)
	for bell in range(9):
		var x := 1116.0 + bell * 56.0
		if bell == 6:
			# The nursery's bell has been taken down.
			draw_rect(Rect2(x - 14, 118, 28, 3), Color(0.5, 0.46, 0.36))
			continue
		draw_arc(Vector2(x, 120), 7, PI, TAU, 12, IRON, 2.5)
		_polygon([Vector2(x - 5, 121), Vector2(x + 5, 121), Vector2(x + 10, 138), Vector2(x - 10, 138)], Color(0.42, 0.33, 0.18))


func _draw_stairs() -> void:
	draw_rect(Rect2(1620, 72, room_size.x - 1620, FLOOR_Y - 72), Color(0.09, 0.08, 0.09))
	for step in range(9):
		draw_rect(Rect2(1630 + step * 31, FLOOR_Y - 26 - step * 34, room_size.x, 26 + step * 34), WOOD.darkened(0.5 - step * 0.02))
		draw_rect(Rect2(1626 + step * 31, FLOOR_Y - 30 - step * 34, 36, 6), WOOD.darkened(0.12))
	draw_line(Vector2(1626, 372), Vector2(1900, 70), WOOD.lightened(0.1), 9.0)
	draw_rect(Rect2(1612, 72, 14, FLOOR_Y - 72), WOOD)


func _draw_table() -> void:
	_ellipse(Vector2(900, 690), Vector2(390, 22), Color(0, 0, 0, 0.35))
	for leg: float in [582, 1194]:
		draw_rect(Rect2(leg, 590, 24, 100), WOOD.darkened(0.25))
	draw_rect(Rect2(576, 552, 648, 44), WOOD.darkened(0.1))
	draw_rect(Rect2(TABLE.position, Vector2(TABLE.size.x, 14)), Color(0.53, 0.39, 0.26))
	# The bench where seven people were given hot milk in 1985.
	draw_rect(Rect2(630, 640, 540, 14), WOOD.lightened(0.05))
	for leg: float in [650, 1130]:
		draw_rect(Rect2(leg, 654, 16, 40), WOOD.darkened(0.2))
