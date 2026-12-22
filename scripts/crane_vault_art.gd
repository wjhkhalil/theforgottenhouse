@tool
class_name CraneVaultArt
extends RoomArt
## Code-drawn stand-in for the Crane Vault: cold stone, torches and rows of shelves for the dead.

const FLOOR_Y := 490.0
const STONE := Color(0.27, 0.28, 0.32)
const TORCH := Color(1.0, 0.66, 0.3)
const TORCHES: Array[float] = [306.0, 822.0, 1330.0, 1622.0, 2090.0]


func _draw_background() -> void:
	_draw_shell()
	_draw_steps()
	_draw_shelves(430)
	_draw_shelves(690)
	_draw_niche(Rect2(1660, 170, 140, 160))
	_draw_trestles()
	for x in TORCHES:
		_draw_torch(Vector2(x, 190))


func _draw_foreground() -> void:
	for x in TORCHES:
		_glow(Vector2(x, 176), 20, 9, 30, Color(TORCH, 0.022))
	_draw_vignette()


func _draw_shell() -> void:
	_vertical_gradient(Rect2(0, 0, room_size.x, FLOOR_Y), STONE.darkened(0.62), STONE.darkened(0.12))
	for row in range(8):
		for x in range(-60 + row % 2 * 60, int(room_size.x), 120):
			var shade := STONE.lightened(0.03 * ((x / 60 + row * 3) % 4)).darkened(0.25)
			draw_rect(Rect2(x + 2, 66 + row * 53, 116, 49), Color(shade, 0.5))
	# The ribs of the roof.
	for x in range(0, int(room_size.x) + 1, 512):
		_polygon([Vector2(x - 30, FLOOR_Y), Vector2(x - 20, 180), Vector2(x - 96, 56), Vector2(x + 96, 56), Vector2(x + 20, 180), Vector2(x + 30, FLOOR_Y)], STONE.darkened(0.3))
		draw_line(Vector2(x, 60), Vector2(x, FLOOR_Y), STONE.darkened(0.05), 6.0)
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.12, 0.12, 0.15), Color(0.24, 0.24, 0.28))
	for row in range(6):
		var y := FLOOR_Y + row * row * 9.0
		draw_line(Vector2(0, y), Vector2(room_size.x, y), Color(0, 0, 0, 0.4), 2.0)
	for x in range(-400, int(room_size.x) + 400, 170):
		draw_line(Vector2(lerpf(x, 1280, 0.1), FLOOR_Y), Vector2(x, room_size.y), Color(0, 0, 0, 0.3), 2.0)


func _draw_steps() -> void:
	draw_rect(Rect2(38, 98, 158, 236), STONE.darkened(0.1))
	_vertical_gradient(Rect2(52, 112, 130, 214), Color(0.07, 0.1, 0.18), Color(0.24, 0.29, 0.38))
	# The chapel lawn, rising to a line of yews.
	_polygon([Vector2(52, 326), Vector2(52, 246), Vector2(110, 236), Vector2(182, 242), Vector2(182, 326)], Color(0.06, 0.1, 0.09))
	for yew: float in [62, 78, 166]:
		_ellipse(Vector2(yew, 236), Vector2(8, 24), Color(0.04, 0.07, 0.07))
	for star: Vector2 in [Vector2(74, 134), Vector2(118, 126), Vector2(158, 146), Vector2(96, 168)]:
		draw_circle(star, 1.4, Color(0.9, 0.93, 1.0, 0.8))
	for step in range(6):
		draw_rect(Rect2(30, 326 + step * 28, 184 + step * 14, 30), STONE.darkened(0.3 - step * 0.045))
		draw_line(Vector2(30, 326 + step * 28), Vector2(214 + step * 14, 326 + step * 28), STONE.lightened(0.18), 2.0)


func _draw_shelves(x: float) -> void:
	draw_rect(Rect2(x - 120, 140, 240, 322), Color(0.05, 0.05, 0.07))
	draw_rect(Rect2(x - 128, 132, 256, 338), STONE.lightened(0.04), false, 10.0)
	for shelf in range(3):
		draw_rect(Rect2(x - 122, 227 + shelf * 112, 244, 10), STONE.lightened(0.1))


func _draw_niche(rect: Rect2) -> void:
	draw_rect(rect, Color(0.04, 0.04, 0.06))
	draw_rect(rect.grow(6), STONE.lightened(0.06), false, 9.0)


func _draw_trestles() -> void:
	for x: float in [930, 1180]:
		var half := 62.0 if x == 930 else 86.0
		for side: float in [-1.0, 1.0]:
			draw_line(Vector2(x + side * half, 464), Vector2(x + side * (half + 12), 504), Color(0.24, 0.17, 0.12), 8.0)
			draw_line(Vector2(x + side * half, 464), Vector2(x + side * (half - 12), 504), Color(0.24, 0.17, 0.12), 8.0)
	draw_rect(Rect2(1678, 496, 104, 10), STONE.darkened(0.3))
	draw_rect(Rect2(1874, 454, 32, 42), Color(0.28, 0.19, 0.12))
	draw_rect(Rect2(1956, 424, 128, 9), Color(0.36, 0.25, 0.18))
	for leg: float in [1964, 2068]:
		draw_rect(Rect2(leg, 433, 9, 72), Color(0.27, 0.18, 0.13))


func _draw_torch(at: Vector2) -> void:
	draw_line(at + Vector2(0, 6), at + Vector2(0, 58), Color(0.2, 0.15, 0.12), 7.0)
	draw_rect(Rect2(at.x - 10, at.y, 20, 9), Color(0.16, 0.16, 0.19))
	_polygon([at + Vector2(-10, 0), at + Vector2(-7, -18), at + Vector2(-1, -10), at + Vector2(3, -34), at + Vector2(10, -12), at + Vector2(9, 0)], TORCH)
	_polygon([at + Vector2(-5, 0), at + Vector2(-2, -10), at + Vector2(3, -18), at + Vector2(5, 0)], Color(1.0, 0.9, 0.6))
