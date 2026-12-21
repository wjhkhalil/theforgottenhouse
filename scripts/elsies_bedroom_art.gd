@tool
class_name ElsiesBedroomArt
extends RoomArt
## Placeholder drawing of the Holiday Special, Part Four: Elsie's bedroom.
## See room_art.gd for how to replace it with a real image.
##
## Layout: left, a child's bed under a moonlit window. Middle, a wall shelf and
## empty floor for the doll's house (a container). Right, a school desk, and a
## packed trunk on the floor in front of it.

const FLOOR_Y := 530.0
const WALL := Color(0.24, 0.28, 0.4)
const WALL_DARK := Color(0.12, 0.14, 0.24)
const WOOD := Color(0.38, 0.27, 0.2)
const WOOD_DARK := Color(0.21, 0.15, 0.13)
const QUILT := Color(0.44, 0.2, 0.24)
const LINEN := Color(0.7, 0.72, 0.78)
const PAPER_STAR := Color(0.5, 0.52, 0.62)


func _draw_background() -> void:
	_vertical_gradient(Rect2(0, 0, 1280, FLOOR_Y), WALL_DARK, WALL)
	for x in range(30, 1280, 64):
		for y in range(90, 520, 64):
			draw_circle(Vector2(x + (y / 64 % 2) * 32, y), 3.0, Color(0.6, 0.65, 0.8, 0.2))
	_vertical_gradient(Rect2(0, FLOOR_Y, 1280, 190), Color(0.25, 0.19, 0.18), Color(0.11, 0.09, 0.11))
	draw_rect(Rect2(0, FLOOR_Y - 14, 1280, 14), WOOD_DARK)
	# Window
	draw_rect(Rect2(118, 108, 184, 224), WOOD_DARK)
	_vertical_gradient(Rect2(130, 120, 160, 200), Color(0.07, 0.1, 0.24), Color(0.3, 0.4, 0.6))
	_glow(Vector2(246, 168), 22.0, 4, 7.0, Color(0.8, 0.86, 1.0, 0.16))
	draw_circle(Vector2(246, 168), 22.0, Color(0.9, 0.93, 1.0))
	draw_rect(Rect2(206, 120, 8, 200), WOOD_DARK)
	draw_rect(Rect2(130, 216, 160, 8), WOOD_DARK)
	# Bed
	draw_rect(Rect2(40, 350, 18, 250), WOOD)
	draw_rect(Rect2(440, 430, 18, 170), WOOD)
	draw_rect(Rect2(50, 366, 14, 190), WOOD_DARK)
	_rounded_rect(Rect2(66, 426, 130, 48), LINEN, 16)
	_rounded_rect(Rect2(58, 458, 386, 104), QUILT, 12)
	for x in range(90, 440, 56):
		draw_line(Vector2(x, 462), Vector2(x, 558), QUILT.lightened(0.18), 3.0)
	draw_line(Vector2(60, 510), Vector2(442, 510), QUILT.lightened(0.18), 3.0)
	# Shelf
	draw_rect(Rect2(540, 256, 270, 12), WOOD)
	draw_rect(Rect2(560, 268, 8, 22), WOOD_DARK)
	draw_rect(Rect2(782, 268, 8, 22), WOOD_DARK)
	for book: Array in [[660, 46, 0.0], [674, 52, 0.3], [690, 42, 0.6]]:
		draw_rect(Rect2(book[0], 256 - book[1], 13, book[1]), Color.from_hsv(book[2], 0.4, 0.4))
	# Strings the paper stars hang from
	for star: Vector2 in [Vector2(340, 118), Vector2(430, 168), Vector2(500, 122), Vector2(860, 140)]:
		draw_line(Vector2(star.x, 56), star, Color(0.8, 0.8, 0.85, 0.5), 1.0)
	# Desk and chair
	draw_rect(Rect2(850, 440, 260, 16), WOOD)
	draw_rect(Rect2(862, 456, 16, 110), WOOD_DARK)
	draw_rect(Rect2(1082, 456, 16, 110), WOOD_DARK)
	draw_rect(Rect2(990, 456, 92, 44), WOOD_DARK.lightened(0.08))
	draw_circle(Vector2(1036, 478), 4.0, Color(0.7, 0.56, 0.3))
	# Packed trunk
	_rounded_rect(Rect2(920, 590, 230, 92), Color(0.27, 0.2, 0.2), 6)
	draw_rect(Rect2(920, 616, 230, 5), WOOD_DARK)
	for x in [960, 1100]:
		draw_rect(Rect2(x, 590, 14, 92), Color(0.36, 0.26, 0.18))
	# Rag rug
	_ellipse(Vector2(640, 634), Vector2(210, 44), Color(0.34, 0.25, 0.32))
	_ellipse(Vector2(640, 634), Vector2(150, 29), Color(0.42, 0.33, 0.36))


func _draw_foreground() -> void:
	_draw_vignette()
