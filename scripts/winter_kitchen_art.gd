@tool
class_name WinterKitchenArt
extends RoomArt
## Placeholder drawing of the Holiday Special, Part Three: the Christmas kitchen.
## See room_art.gd for how to replace it with a real image.
##
## Layout: left, a snowy window over a counter. Middle, a black iron range with
## copper pans above it. Right, a tall pantry (a container) and a dresser.
## Front, a long table laid for a dinner nobody ate.

const FLOOR_Y := 540.0
const WALL := Color(0.36, 0.33, 0.27)
const WALL_DARK := Color(0.2, 0.18, 0.17)
const WOOD := Color(0.36, 0.23, 0.15)
const WOOD_DARK := Color(0.2, 0.13, 0.1)
const IRON := Color(0.14, 0.14, 0.17)
const COPPER := Color(0.66, 0.36, 0.2)
const EMBER := Color(1.0, 0.5, 0.2)
const SNOW := Color(0.78, 0.85, 0.95)


func _draw_background() -> void:
	_vertical_gradient(Rect2(0, 0, 1280, FLOOR_Y), WALL_DARK, WALL)
	_vertical_gradient(Rect2(0, FLOOR_Y, 1280, 180), Color(0.25, 0.2, 0.18), Color(0.12, 0.1, 0.1))
	for x in range(0, 1281, 80):
		draw_line(Vector2(640 + (x - 640) * 0.75, FLOOR_Y), Vector2(640 + (x - 640) * 1.5, 720), Color(0, 0, 0, 0.3), 2.0)
	# Window and counter
	draw_rect(Rect2(88, 118, 184, 204), WOOD_DARK)
	_vertical_gradient(Rect2(100, 130, 160, 180), Color(0.08, 0.12, 0.26), Color(0.25, 0.34, 0.52))
	draw_rect(Rect2(176, 130, 8, 180), WOOD_DARK)
	draw_rect(Rect2(100, 214, 160, 8), WOOD_DARK)
	draw_rect(Rect2(100, 298, 160, 12), SNOW)
	draw_rect(Rect2(0, 400, 350, 18), WOOD)
	draw_rect(Rect2(0, 418, 342, 130), WOOD_DARK)
	for x in [20, 128, 236]:
		draw_rect(Rect2(x, 434, 92, 100), Color(0.27, 0.18, 0.13))
		draw_circle(Vector2(x + 78, 484), 4.0, COPPER)
	# Chimney breast, pan rail and range
	draw_rect(Rect2(380, 58, 330, 482), Color(0.3, 0.25, 0.23))
	draw_rect(Rect2(396, 146, 298, 7), IRON)
	for pan: Array in [[428, 20.0], [548, 28.0], [612, 22.0], [668, 17.0]]:
		draw_line(Vector2(pan[0], 152), Vector2(pan[0], 188), IRON, 4.0)
		draw_circle(Vector2(pan[0], 188 + pan[1]), pan[1], COPPER)
		draw_circle(Vector2(pan[0], 188 + pan[1]), pan[1] * 0.75, COPPER.darkened(0.3))
	draw_rect(Rect2(400, 330, 290, 14), IRON.lightened(0.15))
	draw_rect(Rect2(408, 344, 274, 196), IRON)
	draw_rect(Rect2(424, 372, 110, 130), IRON.lightened(0.08))
	draw_rect(Rect2(556, 372, 110, 60), Color(0.05, 0.03, 0.03))
	_glow(Vector2(611, 415), 8.0, 5, 8.0, Color(EMBER, 0.2))
	draw_line(Vector2(412, 360), Vector2(678, 360), Color(0.6, 0.5, 0.3), 4.0)
	# Dresser
	draw_rect(Rect2(930, 120, 310, 420), WOOD_DARK)
	for y in [210, 300, 390]:
		draw_rect(Rect2(942, y, 286, 8), WOOD)
		for x in range(970, 1220, 52):
			draw_circle(Vector2(x, y - 22), 20.0, Color(0.62, 0.64, 0.66))
			draw_arc(Vector2(x, y - 22), 15.0, 0, TAU, 20, Color(0.3, 0.4, 0.6), 2.0)
	draw_rect(Rect2(920, 430, 330, 16), WOOD)
	# Table
	draw_rect(Rect2(270, 596, 22, 124), WOOD_DARK)
	draw_rect(Rect2(838, 596, 22, 124), WOOD_DARK)
	_polygon([Vector2(290, 570), Vector2(840, 570), Vector2(890, 612), Vector2(240, 612)], WOOD.lightened(0.08))
	draw_rect(Rect2(240, 612, 650, 18), WOOD)
	for x in [330, 520, 700, 810]:
		_ellipse(Vector2(x, 590), Vector2(34, 10), Color(0.72, 0.72, 0.7))
		_ellipse(Vector2(x, 589), Vector2(22, 6), Color(0.55, 0.54, 0.52))


func _draw_foreground() -> void:
	_draw_vignette()
