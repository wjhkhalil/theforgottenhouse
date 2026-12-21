@tool
class_name SnowyPorchArt
extends RoomArt
## Placeholder drawing of the Holiday Special, Part One: the porch of The Winter House.
## See room_art.gd for how to replace it with a real image.
##
## Layout: a snowy night outside an old wooden house. Left: the garden with
## pines, a lamp post and a snowman. Middle: the front door with a wreath.
## Right: a window full of party guests who never move, and a red sleigh.

const FLOOR_Y := 552.0
const WALL_LEFT := 236.0
const DOOR := Rect2(486, 262, 130, 290)
const LEFT_WINDOW := Rect2(300, 270, 130, 160)
const RIGHT_WINDOW := Rect2(704, 262, 170, 168)
const SNOW := Color(0.86, 0.91, 0.98)
const SNOW_SHADE := Color(0.58, 0.67, 0.82)
const WALL := Color(0.27, 0.32, 0.4)
const WALL_DARK := Color(0.17, 0.21, 0.29)
const TRIM := Color(0.63, 0.67, 0.74)
const GLOW := Color(1.0, 0.76, 0.38)
const PINE := Color(0.1, 0.22, 0.2)
const RED := Color(0.68, 0.13, 0.16)
const RED_DARK := Color(0.42, 0.07, 0.1)
const GOLD := Color(0.88, 0.7, 0.34)
const LIGHTS: Array[Color] = [Color(1, 0.35, 0.3), Color(1, 0.8, 0.35), Color(0.4, 0.85, 0.5), Color(0.45, 0.7, 1)]


func _draw_background() -> void:
	_draw_night()
	_draw_wall()
	# The nail and laces the ice skate hangs from
	draw_polyline(PackedVector2Array([Vector2(926, 358), Vector2(932, 334), Vector2(936, 358)]), Color(0.85, 0.86, 0.9), 1.5)
	draw_circle(Vector2(932, 333), 3, Color(0.08, 0.09, 0.12))
	_draw_window(LEFT_WINDOW)
	_draw_window(RIGHT_WINDOW)
	_draw_guests()
	_draw_flower_box()
	_draw_door()
	_draw_ground()
	_draw_posts_and_roof()
	_draw_lamp_post()
	_draw_snowman()
	_draw_sleigh()
	_draw_gifts()
	_draw_footprints()


func _draw_foreground() -> void:
	# Snow heaped up along the bottom of the screen.
	for heap: Array in [[Vector2(130, 735), Vector2(210, 34)], [Vector2(620, 742), Vector2(300, 30)], [Vector2(1090, 735), Vector2(280, 46)]]:
		_ellipse(heap[0], heap[1], SNOW)
	_draw_vignette()


func _draw_night() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, FLOOR_Y + 60), Color(0.04, 0.06, 0.15), Color(0.2, 0.27, 0.42))
	_glow(Vector2(120, 130), 30, 4, 12, Color(0.8, 0.88, 1.0, 0.05))
	draw_circle(Vector2(120, 130), 28, Color(0.9, 0.93, 0.98))
	draw_circle(Vector2(111, 124), 5, Color(0.78, 0.82, 0.9))
	draw_circle(Vector2(128, 138), 7, Color(0.8, 0.84, 0.91))
	for tree: Array in [[30.0, 560.0, 1.25], [210.0, 560.0, 1.1], [112.0, 566.0, 0.85]]:
		_draw_pine(Vector2(tree[0], tree[1]), tree[2])


func _draw_pine(base: Vector2, size: float) -> void:
	draw_rect(Rect2(base.x - 6 * size, base.y - 26 * size, 12 * size, 28 * size), Color(0.16, 0.11, 0.1))
	for i in range(4):
		var y := base.y - (20 + i * 46) * size
		var half := (66 - i * 13) * size
		var top := y - 76 * size
		_polygon([Vector2(base.x, top), Vector2(base.x + half, y), Vector2(base.x - half, y)], PINE)
		_polygon([Vector2(base.x, top), Vector2(base.x + half * 0.45, top + 34 * size), Vector2(base.x + 4 * size, top + 27 * size),
			Vector2(base.x - half * 0.45, top + 36 * size)], Color(SNOW, 0.75))


func _draw_wall() -> void:
	_vertical_gradient(Rect2(WALL_LEFT, 90, room_size.x - WALL_LEFT, FLOOR_Y - 90), WALL_DARK, WALL)
	var y := 108.0
	while y < FLOOR_Y:
		draw_line(Vector2(WALL_LEFT, y), Vector2(room_size.x, y), Color(0.1, 0.13, 0.2, 0.8), 2.0)
		draw_line(Vector2(WALL_LEFT, y + 2), Vector2(room_size.x, y + 2), Color(0.5, 0.57, 0.68, 0.18), 1.0)
		y += 20.0
	draw_rect(Rect2(WALL_LEFT, 90, 12, FLOOR_Y - 90), TRIM.darkened(0.35))


func _draw_window(rect: Rect2) -> void:
	for i in range(4):
		draw_rect(rect.grow(34 - i * 8), Color(GLOW, 0.035))
	draw_rect(rect.grow(10), TRIM)
	_vertical_gradient(rect, Color(0.95, 0.66, 0.3), Color(0.8, 0.43, 0.2))
	_glow(rect.get_center(), 14, 4, 13, Color(1, 0.9, 0.6, 0.1))


## Window bars, frost in the corners and snow on the sill.
func _finish_window(rect: Rect2) -> void:
	var centre := rect.get_center()
	draw_line(Vector2(centre.x, rect.position.y), Vector2(centre.x, rect.end.y), TRIM, 5.0)
	draw_line(Vector2(rect.position.x, centre.y - 12), Vector2(rect.end.x, centre.y - 12), TRIM, 5.0)
	for corner: Vector2 in [rect.position, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), rect.end]:
		var inward := (centre - corner).sign()
		for i in range(3):
			var reach := 44.0 - i * 12.0
			draw_colored_polygon(PackedVector2Array([corner, corner + Vector2(inward.x * reach, 0), corner + Vector2(0, inward.y * reach)]), Color(0.9, 0.96, 1, 0.2))
	draw_rect(Rect2(rect.position.x - 16, rect.end.y + 4, rect.size.x + 32, 12), TRIM)
	_rounded_rect(Rect2(rect.position.x - 16, rect.end.y - 1, rect.size.x + 32, 8), SNOW, 4)


## Party guests standing perfectly still, all facing the glass.
func _draw_guests() -> void:
	var shade := Color(0.2, 0.08, 0.08, 0.88)
	var floor_y := RIGHT_WINDOW.end.y
	for guest: Array in [[728.0, 62.0], [762.0, 96.0], [800.0, 78.0], [848.0, 102.0]]:
		var x: float = guest[0]
		var head := floor_y - float(guest[1])
		draw_circle(Vector2(x, head), 11, shade)
		_polygon([Vector2(x - 7, head + 10), Vector2(x + 7, head + 10), Vector2(x + 18, head + 28), Vector2(x + 18, floor_y), Vector2(x - 18, floor_y), Vector2(x - 18, head + 28)], shade)
	# One of them wears a paper party hat.
	_polygon([Vector2(752, 326), Vector2(772, 326), Vector2(762, 302)], RED_DARK)
	_finish_window(RIGHT_WINDOW)
	_finish_window(LEFT_WINDOW)


func _draw_flower_box() -> void:
	draw_rect(Rect2(298, 450, 136, 28), Color(0.33, 0.22, 0.17))
	draw_rect(Rect2(298, 450, 136, 4), Color(0.45, 0.31, 0.23))
	for i in range(9):
		var x := 306.0 + i * 15.0
		_polygon([Vector2(x - 9, 454), Vector2(x + 9, 454), Vector2(x + (i % 3 - 1) * 5.0, 434)], PINE.lightened(0.08))
	for i in range(6):
		_ellipse(Vector2(310 + i * 22, 452), Vector2(15, 5), SNOW)


func _draw_door() -> void:
	draw_rect(DOOR.grow(14), TRIM)
	# The lit fanlight above the door
	draw_rect(Rect2(DOOR.position.x, DOOR.position.y, DOOR.size.x, 36), GLOW)
	for i in range(1, 4):
		draw_line(Vector2(DOOR.position.x + i * 32.5, DOOR.position.y), Vector2(DOOR.position.x + i * 32.5, DOOR.position.y + 36), TRIM, 3.0)
	var leaf := Rect2(DOOR.position.x, DOOR.position.y + 40, DOOR.size.x, DOOR.size.y - 40)
	draw_rect(leaf, RED_DARK)
	draw_rect(leaf.grow(-4), Color(0.46, 0.11, 0.14))
	for panel: Rect2 in [Rect2(500, 434, 44, 96), Rect2(558, 434, 44, 96)]:
		draw_rect(panel, RED_DARK)
		draw_rect(panel.grow(-4), Color(0.52, 0.14, 0.16))
	draw_circle(Vector2(503, 420), 6, GOLD)
	# Light leaking out under the door
	draw_rect(Rect2(leaf.position.x, leaf.end.y - 4, leaf.size.x, 4), GLOW)
	# The wreath
	var centre := Vector2(551, 362)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1958
	draw_arc(centre, 33, 0, TAU, 40, PINE, 17)
	for i in range(90):
		var direction := Vector2.from_angle(rng.randf() * TAU)
		var at := centre + direction * rng.randf_range(27, 40)
		draw_line(at, at + direction.rotated(rng.randf_range(-1, 1)) * 8, Color(0.18, 0.4, 0.28), 1.6)
	for i in range(8):
		draw_circle(centre + Vector2.from_angle(i * TAU / 8.0 + 0.2) * 33, 3.6, Color(0.85, 0.18, 0.2))
	_polygon([centre + Vector2(0, 33), centre + Vector2(-20, 22), centre + Vector2(-18, 44)], RED)
	_polygon([centre + Vector2(0, 33), centre + Vector2(20, 22), centre + Vector2(18, 44)], RED)
	draw_circle(centre + Vector2(0, 33), 5, RED_DARK)


func _draw_ground() -> void:
	_vertical_gradient(Rect2(0, FLOOR_Y + 2, room_size.x, room_size.y - FLOOR_Y), SNOW_SHADE.darkened(0.15), SNOW)
	# Porch boards, two steps and the light falling out of the door
	draw_rect(Rect2(WALL_LEFT, FLOOR_Y, room_size.x - WALL_LEFT, 34), Color(0.36, 0.33, 0.36))
	for i in range(27):
		draw_line(Vector2(WALL_LEFT + i * 40, FLOOR_Y), Vector2(WALL_LEFT + i * 40 - 8, FLOOR_Y + 34), Color(0.18, 0.17, 0.22), 1.5)
	draw_rect(Rect2(WALL_LEFT, FLOOR_Y + 34, room_size.x - WALL_LEFT, 12), Color(0.22, 0.2, 0.25))
	draw_rect(Rect2(466, FLOOR_Y + 34, 170, 14), Color(0.42, 0.39, 0.42))
	draw_rect(Rect2(456, FLOOR_Y + 48, 190, 14), Color(0.33, 0.31, 0.35))
	_rounded_rect(Rect2(452, FLOOR_Y + 45, 60, 7), SNOW, 3)
	_rounded_rect(Rect2(590, FLOOR_Y + 45, 60, 7), SNOW, 3)
	draw_polygon(PackedVector2Array([Vector2(486, FLOOR_Y), Vector2(616, FLOOR_Y), Vector2(700, 710), Vector2(400, 710)]),
		PackedColorArray([Color(GLOW, 0.34), Color(GLOW, 0.34), Color(GLOW, 0.0), Color(GLOW, 0.0)]))
	for drift: Array in [[Vector2(330, 596), Vector2(110, 14)], [Vector2(860, 598), Vector2(210, 15)], [Vector2(1170, 596), Vector2(150, 18)]]:
		_ellipse(drift[0], drift[1], SNOW)
	for drift: Array in [[Vector2(120, 618), Vector2(170, 12)], [Vector2(800, 690), Vector2(190, 12)], [Vector2(390, 704), Vector2(140, 8)]]:
		_ellipse(drift[0], drift[1], Color(SNOW_SHADE, 0.35))


func _draw_posts_and_roof() -> void:
	for x: float in [262.0, 664.0, 1000.0]:
		draw_rect(Rect2(x - 11, 130, 22, FLOOR_Y - 122), TRIM.darkened(0.2))
		draw_rect(Rect2(x - 11, 130, 7, FLOOR_Y - 122), TRIM)
		draw_rect(Rect2(x - 16, FLOOR_Y - 4, 32, 12), TRIM.darkened(0.3))
		# Ribbon wound around the post
		var y := 180.0
		while y < FLOOR_Y - 30:
			draw_line(Vector2(x - 11, y + 14), Vector2(x + 11, y), RED, 6.0)
			y += 62.0
	draw_rect(Rect2(214, 112, room_size.x, 24), TRIM.darkened(0.15))
	_polygon([Vector2(196, 114), Vector2(250, 58), Vector2(room_size.x, 58), Vector2(room_size.x, 114)], Color(0.15, 0.17, 0.25))
	_polygon([Vector2(192, 110), Vector2(246, 50), Vector2(room_size.x, 50), Vector2(room_size.x, 98), Vector2(900, 108), Vector2(620, 98), Vector2(400, 110)], SNOW)
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	for i in range(44):
		var x := 212.0 + i * 24.0 + rng.randf_range(-6, 6)
		_polygon([Vector2(x - 4, 134), Vector2(x + 4, 134), Vector2(x, 134 + rng.randf_range(10, 34))], Color(0.82, 0.92, 1.0, 0.85))
	# A string of coloured lights sagging between the posts
	for span: Array in [[262.0, 664.0], [664.0, 1000.0], [1000.0, 1330.0]]:
		var wire := PackedVector2Array()
		for i in range(13):
			var t := i / 12.0
			wire.append(Vector2(lerpf(span[0], span[1], t), 152 + sin(t * PI) * 44))
		draw_polyline(wire, Color(0.06, 0.1, 0.1), 2.0)
		for i in range(1, 12):
			var colour := LIGHTS[i % 4]
			# One bulb in each string has gone out.
			if i == 7:
				colour = Color(0.2, 0.2, 0.24)
			else:
				_glow(wire[i] + Vector2(0, 6), 6, 3, 5, Color(colour, 0.1))
			_ellipse(wire[i] + Vector2(0, 6), Vector2(4, 6), colour)


func _draw_lamp_post() -> void:
	_glow(Vector2(188, 322), 16, 5, 14, Color(GLOW, 0.07))
	draw_rect(Rect2(184, 344, 8, 250), Color(0.08, 0.1, 0.14))
	_polygon([Vector2(172, 302), Vector2(204, 302), Vector2(198, 344), Vector2(178, 344)], Color(0.08, 0.1, 0.14))
	_polygon([Vector2(176, 306), Vector2(200, 306), Vector2(195, 340), Vector2(181, 340)], GLOW)
	_polygon([Vector2(166, 303), Vector2(210, 303), Vector2(188, 284)], SNOW)
	_ellipse(Vector2(188, 596), Vector2(26, 8), SNOW)


func _draw_snowman() -> void:
	var edge := Color(0.6, 0.68, 0.82)
	_ellipse(Vector2(142, 682), Vector2(62, 10), Color(0.3, 0.38, 0.55, 0.4))
	for ball: Array in [[Vector2(136, 640), 44.0], [Vector2(136, 576), 32.0], [Vector2(136, 530), 23.0]]:
		draw_circle(ball[0], ball[1], edge)
		draw_circle(ball[0] + Vector2(3, -2), float(ball[1]) - 3.0, Color(0.91, 0.94, 0.99))
	draw_line(Vector2(108, 572), Vector2(72, 546), Color(0.25, 0.17, 0.13), 4.0)
	# This arm points at the house.
	draw_line(Vector2(164, 570), Vector2(222, 552), Color(0.25, 0.17, 0.13), 4.0)
	draw_line(Vector2(208, 556), Vector2(216, 542), Color(0.25, 0.17, 0.13), 2.5)
	draw_rect(Rect2(114, 546, 44, 9), RED)
	draw_rect(Rect2(142, 550, 11, 30), RED_DARK)
	draw_rect(Rect2(112, 508, 48, 5), Color(0.08, 0.08, 0.12))
	draw_rect(Rect2(120, 478, 32, 32), Color(0.08, 0.08, 0.12))
	draw_rect(Rect2(120, 500, 32, 6), RED)
	draw_circle(Vector2(130, 526), 3, Color.BLACK)
	draw_circle(Vector2(146, 526), 3, Color.BLACK)
	_polygon([Vector2(138, 530), Vector2(138, 536), Vector2(160, 535)], Color(0.9, 0.48, 0.16))
	for i in range(3):
		draw_circle(Vector2(139, 568 + i * 12), 2.6, Color.BLACK)


func _draw_sleigh() -> void:
	_ellipse(Vector2(860, 680), Vector2(124, 10), Color(0.3, 0.38, 0.55, 0.45))
	draw_polyline(PackedVector2Array([Vector2(752, 648), Vector2(762, 668), Vector2(790, 676), Vector2(965, 676)]), GOLD, 5.0, true)
	for x: float in [810.0, 870.0, 930.0]:
		draw_line(Vector2(x, 640), Vector2(x - 4, 676), GOLD.darkened(0.25), 4.0)
	_polygon([Vector2(768, 592), Vector2(792, 606), Vector2(880, 608), Vector2(930, 560), Vector2(962, 548), Vector2(952, 630), Vector2(930, 648), Vector2(800, 648), Vector2(776, 630)], RED_DARK)
	_polygon([Vector2(776, 602), Vector2(794, 613), Vector2(884, 615), Vector2(934, 568), Vector2(953, 560), Vector2(945, 626), Vector2(926, 641), Vector2(803, 641), Vector2(783, 626)], RED)
	draw_arc(Vector2(850, 628), 8, 0, TAU, 16, GOLD, 2.0)
	draw_line(Vector2(800, 634), Vector2(926, 634), GOLD, 2.0)
	_ellipse(Vector2(836, 608), Vector2(44, 8), SNOW)
	_ellipse(Vector2(946, 551), Vector2(18, 5), SNOW)


func _draw_gifts() -> void:
	for gift: Array in [[Rect2(398, 504, 54, 48), Color(0.2, 0.4, 0.36), GOLD], [Rect2(410, 474, 34, 30), RED, SNOW], [Rect2(366, 522, 32, 30), Color(0.3, 0.3, 0.56), GOLD]]:
		var box: Rect2 = gift[0]
		draw_rect(box, gift[1])
		draw_rect(Rect2(box.position, Vector2(box.size.x, 5)), (gift[1] as Color).lightened(0.15))
		var x := box.get_center().x
		draw_rect(Rect2(x - 3, box.position.y, 6, box.size.y), gift[2])
		draw_arc(Vector2(x - 6, box.position.y - 4), 5, 0, TAU, 12, gift[2], 2.5)
		draw_arc(Vector2(x + 6, box.position.y - 4), 5, 0, TAU, 12, gift[2], 2.5)


## Footprints go up to the door. None come back.
func _draw_footprints() -> void:
	for i in range(5):
		var side := -1.0 if i % 2 == 0 else 1.0
		_ellipse(Vector2(584 + side * 11 - i * 3, 708 - i * 19), Vector2(6, 9) * (1.0 - i * 0.08), Color(0.36, 0.45, 0.63, 0.75))
