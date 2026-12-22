@tool
class_name ServantsHallObjects
extends RefCounted
## Code-drawn stand-ins for House Four, Chapter Two: The Servants' Hall.
## The player sees these first as black shapes, so every OUTLINE must be easy to tell apart.

const Style := HiddenObjectData.PlaceholderStyle
const Kit := preload("res://scripts/object_art/crane_halt_objects.gd")

const COPPER := Color(0.74, 0.42, 0.25)
const LINEN := Color(0.86, 0.84, 0.78)

const SIZES := {
	Style.JELLY_MOULD: Vector2(44, 38),
	Style.MAIDS_CAP: Vector2(44, 34),
	Style.SERVANTS_BELL: Vector2(36, 46),
	Style.BOOT_BRUSH: Vector2(52, 24),
	Style.ROLLING_PIN: Vector2(68, 16),
	Style.CHAMBER_CANDLESTICK: Vector2(44, 44),
	Style.FEEDING_CUP: Vector2(50, 30),
	Style.KITCHEN_POKER: Vector2(16, 84),
	Style.STAFF_PHOTOGRAPH: Vector2(54, 40),
	Style.WALKING_STICK: Vector2(24, 104),
	Style.JAM_JAR: Vector2(28, 38),
	Style.LINEN_PRESS_KEY: Vector2(44, 26),
	Style.BUTLERS_KEY: Vector2(40, 40),
	Style.TIN_TRUNK_KEY: Vector2(30, 40),
	Style.HUSH_MONEY: Vector2(42, 26),
	Style.SUPPER_CARD: Vector2(34, 46),
	Style.EMBROIDERY_SCISSORS: Vector2(34, 46),
	Style.NAPKIN_RING: Vector2(32, 30),
	Style.BRIDE_PHOTOGRAPH: Vector2(34, 46),
	Style.DUMBWAITER_CRANK: Vector2(48, 38),
	Style.NURSING_CERTIFICATE: Vector2(56, 36),
	Style.COOKS_NOTEBOOK: Vector2(38, 44),
	Style.WOODEN_CRANE: Vector2(48, 50),
	Style.WAGES_BOOK: Vector2(58, 34),
	Style.NURSERY_KEY: Vector2(54, 26),
}


static func get_size(style: int) -> Vector2:
	return SIZES.get(style, Vector2.ZERO)


static func draw(c: CanvasItem, style: int) -> bool:
	match style:
		Style.JELLY_MOULD:
			for i in range(5):
				Kit._blob(c, Vector2(-16 + i * 8, 6), Vector2(5, 12), COPPER.lightened(0.1 * (i % 2)))
			c.draw_rect(Rect2(-22, 13, 44, 5), COPPER.darkened(0.3))
			Kit._blob(c, Vector2(0, -6), Vector2(12, 8), COPPER)
			c.draw_circle(Vector2(0, -15), 5, COPPER.lightened(0.25))
		Style.MAIDS_CAP:
			Kit._blob(c, Vector2(0, -4), Vector2(16, 13), LINEN)
			for i in range(7):
				c.draw_circle(Vector2(-18 + i * 6, 8 - absf(i - 3) * 0.8), 5, LINEN.darkened(0.08 * (i % 2)))
			c.draw_line(Vector2(-15, 3), Vector2(15, 3), Color(0.1, 0.1, 0.13), 3.0)
			c.draw_line(Vector2(17, 8), Vector2(20, 17), LINEN, 3.0)
		Style.SERVANTS_BELL:
			c.draw_arc(Vector2(5, -13), 9, PI * 0.8, TAU * 0.98, 18, Kit.STEEL_DARK, 3.5, true)
			Kit._poly(c, [-6, -8, 6, -8, 11, 10, 16, 15, -16, 15, -11, 10], Kit.BRASS)
			c.draw_circle(Vector2(0, 18), 4.5, Kit.BRASS_DARK)
			c.draw_line(Vector2(-4, -5), Vector2(-8, 11), Color(1, 0.92, 0.65), 2.0)
		Style.BOOT_BRUSH:
			Kit._poly(c, [-26, -3, -20, -11, 20, -11, 26, -3, 26, 1, -26, 1], Kit.WOOD)
			for i in range(13):
				c.draw_line(Vector2(-24 + i * 4, 1), Vector2(-24 + i * 4, 11), Color(0.5, 0.24, 0.15) if i % 3 == 0 else Color(0.18, 0.13, 0.1), 3.0)
		Style.ROLLING_PIN:
			c.draw_rect(Rect2(-34, -3, 68, 6), Color(0.8, 0.45, 0.3))
			c.draw_rect(Rect2(-22, -8, 44, 16), Color(0.72, 0.54, 0.34))
			c.draw_line(Vector2(-22, -4), Vector2(22, -4), Color(0.86, 0.7, 0.48), 2.0)
		Style.CHAMBER_CANDLESTICK:
			Kit._blob(c, Vector2(-3, 16), Vector2(18, 5), Kit.BRASS)
			c.draw_arc(Vector2(17, 11), 5, 0, TAU, 18, Kit.BRASS_DARK, 3.0, true)
			c.draw_rect(Rect2(-8, 4, 10, 11), Kit.BRASS_DARK)
			c.draw_rect(Rect2(-6, -14, 6, 19), Kit.PAPER)
			Kit._poly(c, [-3, -22, 0, -16, -3, -13, -6, -16], Color(1.0, 0.75, 0.35))
		Style.FEEDING_CUP:
			Kit._poly(c, [-14, -8, 12, -8, 9, 13, -11, 13], LINEN)
			Kit._poly(c, [9, 3, 24, -13, 25, -7, 9, 11], LINEN.darkened(0.1))
			c.draw_rect(Rect2(-14, -12, 15, 5), LINEN.darkened(0.15))
			c.draw_arc(Vector2(-14, 1), 7, PI * 0.5, PI * 1.5, 16, LINEN.darkened(0.12), 3.5, true)
			c.draw_line(Vector2(-12, -1), Vector2(10, -1), Color(0.25, 0.35, 0.55), 1.5)
		Style.KITCHEN_POKER:
			c.draw_line(Vector2(0, -36), Vector2(0, 40), Kit.STEEL_DARK, 4.0)
			c.draw_circle(Vector2(0, -36), 6, Kit.BRASS)
			c.draw_line(Vector2(0, 30), Vector2(8, 24), Kit.STEEL_DARK, 4.0)
			c.draw_line(Vector2(-1, -28), Vector2(-1, 26), Kit.STEEL, 1.2)
		Style.STAFF_PHOTOGRAPH:
			Kit._card(c, Vector2(54, 40), Color(0.2, 0.14, 0.1))
			c.draw_rect(Rect2(-22, -15, 44, 30), Color(0.6, 0.53, 0.42))
			for i in range(7):
				var at := Vector2(-18 + i * 6, -2 + (i % 2) * 5)
				c.draw_rect(Rect2(at.x - 2.5, at.y, 5, 13 - (i % 2) * 5), Color(0.17, 0.15, 0.14))
				c.draw_circle(at - Vector2(0, 3), 2.4, Color(0.85, 0.78, 0.66))
			c.draw_colored_polygon(PackedVector2Array([Vector2(-9, -20), Vector2(0, -25), Vector2(9, -20)]), Color(0.2, 0.14, 0.1))
		Style.WALKING_STICK:
			c.draw_line(Vector2(3, -42), Vector2(0, 52), Color(0.12, 0.09, 0.09), 4.5)
			c.draw_circle(Vector2(1, -44), 6, Kit.STEEL)
			Kit._poly(c, [-2, -48, -12, -42, -1, -41], Kit.STEEL)
			c.draw_rect(Rect2(-1, -37, 7, 4), Kit.STEEL)
		Style.JAM_JAR:
			c.draw_rect(Rect2(-12, -9, 24, 28), Color(0.32, 0.08, 0.17))
			c.draw_rect(Rect2(-9, -2, 18, 13), Kit.PAPER)
			Kit._lines(c, Vector2(-7, 2), 14, 2, 4)
			Kit._poly(c, [-14, -8, -9, -18, 9, -18, 14, -8], Color(0.72, 0.3, 0.3))
			c.draw_line(Vector2(-10, -11), Vector2(10, -11), Kit.PAPER, 1.5)
		Style.LINEN_PRESS_KEY:
			Kit._key(c, 21, Kit.BRASS, Kit.BRASS_DARK)
			Kit._poly(c, [-16, 3, -9, 10, -18, 13, -22, 7], Color(0.35, 0.45, 0.68))
			c.draw_line(Vector2(-15, -4), Vector2(-6, -12), Color(0.35, 0.45, 0.68), 4.0)
		Style.BUTLERS_KEY:
			c.draw_arc(Vector2(0, -9), 10, 0, TAU, 24, Kit.STEEL_DARK, 3.0, true)
			for i in range(3):
				var direction := Vector2.from_angle(PI * (0.25 + i * 0.25))
				c.draw_line(Vector2(0, -2), Vector2(0, -2) + direction * 21, Kit.STEEL, 4.0)
				c.draw_circle(Vector2(0, -2) + direction * 18, 3.5, Kit.STEEL)
		Style.TIN_TRUNK_KEY:
			for i in range(3):
				c.draw_circle(Vector2(-6 + i * 6, -14 + absf(i - 1) * 5), 5.5, Kit.STEEL)
			c.draw_line(Vector2(0, -8), Vector2(0, 19), Kit.STEEL, 4.0)
			c.draw_rect(Rect2(0, 10, 9, 8), Kit.STEEL_DARK)
		Style.HUSH_MONEY:
			c.draw_rect(Rect2(-14, -11, 32, 22), Color(0.4, 0.5, 0.4))
			Kit._blob(c, Vector2(-14, 0), Vector2(7, 11), Color(0.62, 0.7, 0.56))
			c.draw_arc(Vector2(-14, 0), 4, 0, TAU, 14, Color(0.25, 0.35, 0.27), 1.5, true)
			Kit._blob(c, Vector2(18, 0), Vector2(4, 11), Color(0.34, 0.43, 0.34))
			c.draw_rect(Rect2(0, -12, 5, 24), Kit.RED)
		Style.SUPPER_CARD:
			Kit._poly(c, [-17, -23, 17, -23, 17, 8, 10, 14, 5, 11, 0, 20, -8, 15, -17, 23], Kit.PAPER)
			c.draw_polyline(PackedVector2Array([Vector2(17, 8), Vector2(10, 14), Vector2(5, 11), Vector2(0, 20), Vector2(-8, 15), Vector2(-17, 23)]), Color(0.16, 0.09, 0.05), 3.0)
			Kit._lines(c, Vector2(-12, -15), 24, 4, 6)
		Style.EMBROIDERY_SCISSORS:
			for side: float in [-1.0, 1.0]:
				c.draw_line(Vector2(0, 3), Vector2(side * 7, -22), Kit.STEEL, 4.0)
				c.draw_line(Vector2(0, 3), Vector2(-side * 5, 10), Kit.BRASS, 3.5)
				c.draw_arc(Vector2(-side * 9, 15), 6, 0, TAU, 20, Kit.BRASS, 3.0, true)
		Style.NAPKIN_RING:
			c.draw_arc(Vector2.ZERO, 11, 0, TAU, 30, Kit.STEEL_DARK, 8.0, true)
			c.draw_arc(Vector2(-1, -1), 11, 0, TAU, 30, Kit.STEEL, 4.5, true)
			c.draw_rect(Rect2(-9, -15, 18, 6), Color(0.88, 0.9, 0.92))
		Style.BRIDE_PHOTOGRAPH:
			Kit._poly(c, [-17, -23, 17, -23, 17, 23, -12, 23, -16, 12, -11, 3, -17, -8], Color(0.86, 0.82, 0.74))
			Kit._poly(c, [-3, -12, 4, -17, 11, -12, 14, 18, -8, 18], Color(0.96, 0.95, 0.92))
			c.draw_circle(Vector2(4, -9), 4.5, Color(0.8, 0.68, 0.56))
			c.draw_circle(Vector2(1, 5), 4, Color(0.75, 0.38, 0.4))
		Style.DUMBWAITER_CRANK:
			c.draw_line(Vector2(-20, 12), Vector2(8, 12), Kit.STEEL_DARK, 6.0)
			c.draw_line(Vector2(7, 14), Vector2(7, -13), Kit.STEEL, 6.0)
			c.draw_rect(Rect2(5, -19, 19, 9), Kit.WOOD)
			c.draw_rect(Rect2(-24, 7, 8, 10), Kit.STEEL)
		Style.NURSING_CERTIFICATE:
			c.draw_rect(Rect2(-24, -13, 48, 26), Kit.PAPER)
			for x: float in [-25, 25]:
				Kit._blob(c, Vector2(x, 0), Vector2(4, 17), Kit.PAPER_DARK)
			Kit._lines(c, Vector2(-16, -7), 30, 3, 5)
			c.draw_circle(Vector2(13, 10), 6, Kit.RED)
			Kit._poly(c, [10, 13, 9, 20, 13, 17, 17, 20, 16, 13], Kit.RED)
		Style.COOKS_NOTEBOOK:
			c.draw_rect(Rect2(-17, -20, 32, 40), Color(0.25, 0.32, 0.42))
			c.draw_rect(Rect2(-17, -20, 5, 40), Color(0.15, 0.2, 0.28))
			c.draw_rect(Rect2(-7, -12, 17, 10), Kit.PAPER)
			c.draw_line(Vector2(17, -19), Vector2(17, 13), Color(0.8, 0.6, 0.2), 4.0)
			c.draw_rect(Rect2(-2, 18, 4, 5), Kit.RED)
		Style.WOODEN_CRANE:
			var paint := Color(0.8, 0.78, 0.7)
			Kit._blob(c, Vector2(4, 1), Vector2(15, 8), paint)
			c.draw_polyline(PackedVector2Array([Vector2(-8, -1), Vector2(-13, -12), Vector2(-9, -20)]), paint, 4.0, true)
			Kit._poly(c, [-12, -24, -4, -21, -10, -17, -24, -17], Color(0.74, 0.3, 0.2))
			c.draw_line(Vector2(3, 8), Vector2(3, 17), Kit.WOOD, 3.0)
			c.draw_rect(Rect2(-13, 15, 32, 4), Kit.WOOD)
			for x: float in [-9, 14]:
				c.draw_circle(Vector2(x, 20), 5, Color(0.7, 0.28, 0.2))
			Kit._poly(c, [0, -3, 20, -5, 11, 5], Color(0.55, 0.55, 0.52))
		Style.WAGES_BOOK:
			Kit._poly(c, [-29, -11, -2, -15, -2, 13, -29, 17], Kit.PAPER)
			Kit._poly(c, [2, -15, 29, -11, 29, 17, 2, 13], Kit.PAPER.darkened(0.07))
			c.draw_line(Vector2(0, -14), Vector2(0, 14), Color(0.35, 0.12, 0.1), 5.0)
			Kit._lines(c, Vector2(-24, -5), 18, 4, 5)
			Kit._lines(c, Vector2(6, -6), 18, 3, 5)
			c.draw_line(Vector2(6, 9), Vector2(24, 11), Kit.RED, 2.0)
		Style.NURSERY_KEY:
			c.draw_line(Vector2(-10, 0), Vector2(26, 0), Kit.BRASS_DARK, 5.0)
			Kit._poly(c, [-27, -4, -21, -11, -15, -6, -9, -11, -6, -4, -16, 9], Kit.BRASS)
			c.draw_rect(Rect2(14, 0, 4, 11), Kit.BRASS_DARK)
			c.draw_rect(Rect2(21, 0, 5, 11), Kit.BRASS_DARK)
		_:
			return false
	return true
