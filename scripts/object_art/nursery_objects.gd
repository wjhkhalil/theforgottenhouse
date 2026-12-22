@tool
class_name NurseryObjects
extends RefCounted
## Code-drawn stand-ins for House Four, Chapter Three: The Nursery.

const Style := HiddenObjectData.PlaceholderStyle
const Kit := preload("res://scripts/object_art/crane_halt_objects.gd")

const SIZES := {
	Style.ALPHABET_BLOCKS: Vector2(76, 20), Style.HEIGHT_CHART: Vector2(24, 150), Style.DEAD_FERN: Vector2(46, 52),
	Style.KITE_STRING: Vector2(34, 32), Style.BUTTON_HOOK: Vector2(50, 16), Style.WARDROBE_KEY: Vector2(46, 20),
	Style.TOYBOX_KEY: Vector2(44, 20), Style.MANAGERS_BADGE: Vector2(36, 28), Style.CLOCKWORK_KEY: Vector2(38, 32),
	Style.WINDOW_CATCH: Vector2(42, 24), Style.FOLDED_MESSAGE: Vector2(40, 30), Style.SCHOOL_TIES: Vector2(60, 34),
	Style.STUFFED_NIGHTCAP: Vector2(50, 34), Style.ANNIVERSARY_CARD: Vector2(34, 42), Style.BURNT_COAT: Vector2(64, 96),
	Style.ARK_ANIMALS: Vector2(62, 26), Style.TINY_LATCHKEY: Vector2(26, 12), Style.TIME_CARD: Vector2(28, 44),
	Style.COTTON_GLOVES: Vector2(40, 38), Style.TOY_MILL: Vector2(58, 50), Style.FLOOR_PLAN: Vector2(46, 38),
	Style.COPYBOOK: Vector2(36, 44), Style.PAPER_QUEEN: Vector2(34, 58), Style.MANAGERS_KEYS: Vector2(42, 44),
	Style.CHECK_CARD: Vector2(34, 42), Style.CUT_CHAIN: Vector2(48, 38),
}


static func get_size(style: int) -> Vector2:
	return SIZES.get(style, Vector2.ZERO)


static func draw(c: CanvasItem, style: int) -> bool:
	var ink := Kit.INK
	match style:
		Style.ALPHABET_BLOCKS:
			for i in range(4):
				var left := -38.0 + i * 19.5
				c.draw_rect(Rect2(left, -9, 18, 18), Color(0.76, 0.6, 0.4))
				c.draw_rect(Rect2(left + 1, -8, 16, 16), [Kit.RED, Color(0.2, 0.4, 0.55), Color(0.25, 0.45, 0.3), Color(0.7, 0.5, 0.15)][i], false, 1.6)
				Kit._centered(c, "HELP"[i], 5, 13, ink, left + 9)
		Style.HEIGHT_CHART:
			c.draw_rect(Rect2(-12, -75, 24, 150), Kit.PAPER)
			for i in range(24):
				c.draw_line(Vector2(-12, 70 - i * 6), Vector2(-3 if i % 4 else 4, 70 - i * 6), ink, 1.0)
			for y: float in [30, 12, -6, -28, -52, -66]:
				c.draw_line(Vector2(-10, y), Vector2(11, y), Kit.RED, 1.6)
		Style.DEAD_FERN:
			for i in range(7):
				var side := (i - 3) * 7.0
				c.draw_polyline(PackedVector2Array([Vector2(0, 8), Vector2(side * 0.6, -18 + absf(side) * 0.3), Vector2(side * 1.1, -8 + absf(side) * 0.5)]), Color(0.5, 0.36, 0.2), 2.5, true)
			Kit._poly(c, [-14, 6, 14, 6, 10, 26, -10, 26], Color(0.78, 0.8, 0.84))
			c.draw_line(Vector2(-12, 14), Vector2(12, 14), Color(0.3, 0.4, 0.6), 2.0)
		Style.KITE_STRING:
			c.draw_circle(Vector2(-2, 1), 14, Color(0.8, 0.72, 0.55))
			for i in range(4):
				c.draw_arc(Vector2(-2, 1), 12 - i * 3, i, i + 3.4, 14, Color(0.52, 0.44, 0.31), 1.4)
			c.draw_polyline(PackedVector2Array([Vector2(9, 9), Vector2(14, 14), Vector2(17, 8)]), Color(0.8, 0.72, 0.55), 2.0)
		Style.BUTTON_HOOK:
			c.draw_line(Vector2(-25, 0), Vector2(-4, 0), Color(0.9, 0.86, 0.75), 7.0)
			c.draw_line(Vector2(-4, 0), Vector2(20, 0), Kit.STEEL, 3.0)
			c.draw_arc(Vector2(20, -4), 4, -PI / 2, PI / 2, 10, Kit.STEEL, 3.0)
		Style.WARDROBE_KEY:
			Kit._key(c, 21, Color(0.3, 0.3, 0.34), Color(0.1, 0.1, 0.12))
		Style.TOYBOX_KEY:
			Kit._key(c, 20, Color(0.82, 0.2, 0.17), Color(0.45, 0.1, 0.09))
		Style.MANAGERS_BADGE:
			Kit._blob(c, Vector2.ZERO, Vector2(18, 13), Kit.BRASS)
			Kit._blob(c, Vector2.ZERO, Vector2(15, 10), Color(0.12, 0.3, 0.3))
			c.draw_line(Vector2(-10, -2), Vector2(10, -2), Kit.PAPER, 2.5)
			c.draw_line(Vector2(-7, 4), Vector2(7, 4), Kit.PAPER, 1.5)
		Style.CLOCKWORK_KEY:
			for side: float in [-1, 1]:
				c.draw_arc(Vector2(side * 9, -7), 7, 0, TAU, 20, Kit.BRASS, 5.0, true)
			c.draw_line(Vector2(0, -7), Vector2(0, 15), Kit.BRASS_DARK, 6.0)
		Style.WINDOW_CATCH:
			c.draw_rect(Rect2(-20, 1, 26, 10), Kit.BRASS_DARK)
			c.draw_line(Vector2(-8, 3), Vector2(16, -9), Kit.BRASS, 6.0)
			c.draw_circle(Vector2(17, -9), 4.5, Kit.BRASS)
			c.draw_line(Vector2(1, -8), Vector2(4, 0), ink, 1.8)
		Style.FOLDED_MESSAGE:
			Kit._poly(c, [-20, -11, 4, -15, 20, -9, 18, 13, 2, 9, -18, 14], Kit.PAPER)
			c.draw_line(Vector2(4, -15), Vector2(2, 9), Kit.PAPER_DARK, 1.5)
			c.draw_circle(Vector2(11, 1), 5, Color(0.7, 0.35, 0.3))
			Kit._lines(c, Vector2(-15, -5), 15, 3, 5)
		Style.SCHOOL_TIES:
			for i in range(3):
				var y := -10.0 + i * 10.0
				var tie := Color(0.45, 0.12, 0.15) if i % 2 == 0 else Color(0.15, 0.2, 0.38)
				c.draw_line(Vector2(-26, y), Vector2(26, y + 3), tie, 8.0)
				for stripe in range(6):
					c.draw_line(Vector2(-22 + stripe * 9, y - 4), Vector2(-19 + stripe * 9, y + 5), Kit.BRASS, 2.0)
			for knot: Vector2 in [Vector2(27, -3), Vector2(-27, 5)]:
				c.draw_circle(knot, 6, Color(0.45, 0.12, 0.15))
		Style.STUFFED_NIGHTCAP:
			Kit._blob(c, Vector2(-6, 4), Vector2(17, 13), Color(0.86, 0.84, 0.8))
			Kit._poly(c, [-22, 0, 9, -3, 23, 9, 8, -15, -12, -13], Color(0.4, 0.5, 0.68))
			c.draw_circle(Vector2(22, 10), 4, Kit.PAPER)
			c.draw_line(Vector2(-22, 1), Vector2(10, -2), Kit.PAPER, 4.0)
		Style.ANNIVERSARY_CARD:
			Kit._card(c, Vector2(34, 42), Color(0.92, 0.86, 0.84))
			c.draw_line(Vector2(0, 11), Vector2(0, -4), Color(0.35, 0.45, 0.28), 1.8)
			for i in range(5):
				c.draw_circle(Vector2(0, -7) + Vector2.from_angle(TAU * i / 5) * 4.5, 3.4, Color(0.55, 0.4, 0.66))
			c.draw_line(Vector2(-9, 15), Vector2(9, 15), ink, 1.2)
		Style.BURNT_COAT:
			var cloth := Color(0.34, 0.31, 0.3)
			Kit._poly(c, [-15, -40, 15, -40, 21, 46, -21, 46], cloth)
			for side: float in [-1, 1]:
				c.draw_line(Vector2(side * 15, -35), Vector2(side * 25, 2), cloth, 13.0)
				c.draw_line(Vector2(side * 25, 0), Vector2(side * 27, 17), Color(0.05, 0.04, 0.04), 12.0)
			Kit._poly(c, [-9, -40, 9, -40, 0, -14], Color(0.62, 0.6, 0.56))
			c.draw_line(Vector2(0, -14), Vector2(0, 44), Color(0.12, 0.1, 0.1), 1.6)
			c.draw_arc(Vector2(0, -44), 4, PI, TAU * 0.95, 10, Kit.STEEL, 2.0)
		Style.ARK_ANIMALS:
			for i in range(7):
				var x := -27.0 + i * 9.0
				var fur := Color(0.76 - i % 3 * 0.14, 0.58 - i % 2 * 0.12, 0.38)
				Kit._blob(c, Vector2(x, 1), Vector2(4.5, 4), fur)
				c.draw_circle(Vector2(x + 3, -5 - i % 2 * 3), 3, fur)
				c.draw_line(Vector2(x - 2, 4), Vector2(x - 2, 11), fur, 2.0)
				c.draw_line(Vector2(x + 2, 4), Vector2(x + 2, 11), fur, 2.0)
			c.draw_line(Vector2(-31, 2), Vector2(31, 2), Kit.RED, 1.5)
		Style.TINY_LATCHKEY:
			c.draw_arc(Vector2(-8, 0), 4, 0, TAU, 14, Kit.BRASS, 2.5, true)
			c.draw_line(Vector2(-4, 0), Vector2(12, 0), Kit.BRASS, 2.5)
			c.draw_rect(Rect2(8, 0, 3, 5), Kit.BRASS)
		Style.TIME_CARD:
			Kit._card(c, Vector2(28, 44), Color(0.7, 0.58, 0.4))
			c.draw_rect(Rect2(-11, -18, 22, 6), Kit.RED)
			for row in range(4):
				c.draw_rect(Rect2(-11, -8 + row * 7, 10, 5), Kit.PAPER)
				c.draw_rect(Rect2(1, -8 + row * 7, 10, 5), Kit.PAPER if row < 3 else Color(0.85, 0.45, 0.35))
			Kit._poly(c, [14, 22, 2, 22, 14, 11], Color(0.1, 0.07, 0.05))
		Style.COTTON_GLOVES:
			for side: float in [-1, 1]:
				var white := Color(0.9, 0.89, 0.85) if side < 0 else Color(0.8, 0.79, 0.75)
				c.draw_rect(Rect2(side * 9 - 7, -2, 14, 19), white)
				for finger in range(4):
					var x := side * 9 - 5.5 + finger * 3.7
					c.draw_line(Vector2(x, 0), Vector2(x, -15 + absf(finger - 1.5) * 2), white, 3.4)
					c.draw_circle(Vector2(x, -14 + absf(finger - 1.5) * 2), 1.5, Color(0.4, 0.28, 0.24))
				c.draw_line(Vector2(side * 9 - 7, 12), Vector2(side * 9 + 7, 12), Kit.PAPER_DARK, 1.5)
		Style.TOY_MILL:
			c.draw_rect(Rect2(-28, -10, 46, 34), Color(0.58, 0.32, 0.25))
			for i in range(3):
				Kit._poly(c, [-28 + i * 15.3, -10, -28 + i * 15.3, -19, -12.7 + i * 15.3, -10], Color(0.3, 0.3, 0.34))
			c.draw_rect(Rect2(19, -25, 8, 49), Color(0.48, 0.26, 0.21))
			for i in range(3):
				c.draw_rect(Rect2(-24 + i * 14, -5, 8, 8), Color(0.88, 0.75, 0.45))
			c.draw_rect(Rect2(-7, 8, 14, 16), Kit.WOOD)
			c.draw_line(Vector2(-9, 11), Vector2(9, 21), Color.BLACK, 2.0)
			c.draw_line(Vector2(9, 11), Vector2(-9, 21), Color.BLACK, 2.0)
		Style.FLOOR_PLAN:
			Kit._card(c, Vector2(46, 38), Color(0.24, 0.36, 0.52))
			c.draw_rect(Rect2(-18, -14, 36, 28), Color(0.85, 0.9, 0.95), false, 1.6)
			c.draw_line(Vector2(-4, -14), Vector2(-4, 14), Color(0.85, 0.9, 0.95), 1.4)
			c.draw_line(Vector2(-4, 1), Vector2(18, 1), Color(0.85, 0.9, 0.95), 1.4)
			c.draw_circle(Vector2(-4, -6), 3.5, Color(0.9, 0.35, 0.3))
		Style.COPYBOOK:
			Kit._card(c, Vector2(36, 44), Kit.PAPER)
			for i in range(8):
				c.draw_line(Vector2(-12, -17 + i * 5), Vector2(13, -17 + i * 5), ink, 1.6)
			c.draw_line(Vector2(-14, -22), Vector2(-14, 22), Kit.RED, 1.2)
		Style.PAPER_QUEEN:
			c.draw_line(Vector2(0, -29), Vector2(0, -20), Kit.PAPER, 1.2)
			Kit._poly(c, [-4, -8, 4, -8, 16, 27, -16, 27], Color(0.42, 0.16, 0.36))
			c.draw_line(Vector2(-4, -4), Vector2(-13, 6), Color(0.42, 0.16, 0.36), 5.0)
			c.draw_line(Vector2(4, -4), Vector2(13, 6), Color(0.42, 0.16, 0.36), 5.0)
			c.draw_circle(Vector2(0, -13), 6, Color(0.82, 0.8, 0.76))
			Kit._poly(c, [-7, -17, -8, -26, -3, -21, 0, -27, 3, -21, 8, -26, 7, -17], Kit.BRASS)
			for side: float in [-1, 1]:
				c.draw_line(Vector2(side * 13, 6), Vector2(side * 6, 28), Kit.PAPER, 1.0)
		Style.MANAGERS_KEYS:
			c.draw_arc(Vector2(0, -8), 13, 0, TAU, 26, Kit.STEEL_DARK, 3.0, true)
			for i in range(5):
				var direction := Vector2.from_angle(PI * (0.18 + i * 0.16))
				var from := Vector2(0, -8) + direction * 12
				c.draw_line(from, from + direction * 17, [Kit.STEEL, Kit.BRASS][i % 2], 3.5)
				c.draw_circle(from + direction * 3, 4, [Kit.STEEL, Kit.BRASS][i % 2])
		Style.CHECK_CARD:
			Kit._card(c, Vector2(34, 42), Kit.PAPER)
			for row in range(4):
				c.draw_line(Vector2(-13, -10 + row * 8), Vector2(13, -10 + row * 8), Kit.PAPER_DARK, 1.0)
				if row < 3:
					c.draw_polyline(PackedVector2Array([Vector2(5, -15 + row * 8), Vector2(7, -12 + row * 8), Vector2(12, -17 + row * 8)]), ink, 1.6)
			c.draw_line(Vector2(-4, -18), Vector2(-4, 16), Kit.PAPER_DARK, 1.0)
		Style.CUT_CHAIN:
			for i in range(8):
				var angle := PI * (0.95 + i * 0.165)
				c.draw_arc(Vector2(0, 4) + Vector2.from_angle(angle) * Vector2(18, 16), 5, 0, TAU if i != 3 else TAU * 0.72, 14, Kit.STEEL, 3.2, true)
			c.draw_rect(Rect2(-9, 3, 18, 15), Kit.BRASS)
			c.draw_arc(Vector2(0, 4), 7, PI, TAU, 14, Kit.STEEL_DARK, 3.0, true)
			c.draw_circle(Vector2(0, 10), 2.4, ink)
		_:
			return false
	return true
