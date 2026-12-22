@tool
class_name LibraryObjects
extends RefCounted
## Code-drawn stand-ins for House Four, Chapter Five: The Library.

const Style := HiddenObjectData.PlaceholderStyle
const Kit := preload("res://scripts/object_art/crane_halt_objects.gd")

const SIZES := {
	Style.CIPHER_WHEEL: Vector2(40, 40), Style.INK_BLOTTER: Vector2(46, 24), Style.FLAG_PIN: Vector2(24, 34),
	Style.WAX_STICK: Vector2(38, 14), Style.CRANE_BOOKMARK: Vector2(18, 56), Style.EAR_TRUMPET: Vector2(46, 28),
	Style.CHESS_KING: Vector2(20, 38), Style.FAMILY_HISTORY: Vector2(56, 22), Style.GLOBE_KEY: Vector2(42, 24),
	Style.CATALOGUE_KEY: Vector2(44, 22), Style.PAGE_OF_WORKINGS: Vector2(40, 48), Style.BELL_PULL: Vector2(62, 22),
	Style.LIBRARY_PLAQUE: Vector2(64, 24), Style.LADDER_WHEEL: Vector2(30, 32), Style.VOLUME_NINE: Vector2(28, 46),
	Style.LIBRARY_CLOCK_KEY: Vector2(48, 22), Style.ESTATE_MAP: Vector2(56, 38), Style.CHEMISTS_BILL: Vector2(32, 52),
	Style.RESIGNATION_LETTER: Vector2(44, 48), Style.STANDING_ORDER: Vector2(54, 30), Style.CHEQUE_STUBS: Vector2(46, 28),
	Style.POSTAL_ORDER: Vector2(50, 28), Style.RENT_BOOK: Vector2(36, 44), Style.CATALOGUE_CARD: Vector2(48, 34),
	Style.RELIEF_BOOK: Vector2(38, 50), Style.ENGRAVERS_ORDER: Vector2(40, 50), Style.PRIVATE_ACCOUNTS: Vector2(38, 48),
	Style.TRAIN_ORDER: Vector2(44, 52),
}


static func get_size(style: int) -> Vector2:
	return SIZES.get(style, Vector2.ZERO)


static func draw(c: CanvasItem, style: int) -> bool:
	var ink := Kit.INK
	match style:
		Style.CIPHER_WHEEL:
			c.draw_circle(Vector2.ZERO, 20, Kit.BRASS_DARK)
			c.draw_circle(Vector2.ZERO, 18.5, Kit.BRASS)
			c.draw_circle(Vector2.ZERO, 12, Kit.PAPER)
			c.draw_circle(Vector2.ZERO, 5, Kit.BRASS_DARK)
			for i in range(13):
				var way := Vector2.from_angle(TAU * i / 13)
				c.draw_line(way * 14, way * 17.5, ink, 1.5)
				c.draw_line(way * 7.5, way * 10.5, ink, 1.2)
		Style.INK_BLOTTER:
			var curve := PackedVector2Array([Vector2(-23, -4)])
			for i in range(11):
				curve.append(Vector2(-23 + i * 4.6, -4 + sin(PI * i / 10) * 16))
			c.draw_colored_polygon(curve, Color(0.78, 0.74, 0.66))
			for i in range(5):
				c.draw_circle(Vector2(-13 + i * 6, 3 + i % 2 * 3), 2.2, Color(0.15, 0.17, 0.3))
			c.draw_rect(Rect2(-23, -7, 46, 4), Kit.WOOD)
			c.draw_circle(Vector2(0, -9), 4, Kit.BRASS)
		Style.FLAG_PIN:
			c.draw_line(Vector2(-6, 17), Vector2(-6, -15), Kit.STEEL, 2.5)
			Kit._poly(c, [-5, -16, 11, -10, -5, -3], Color(0.1, 0.09, 0.12))
			c.draw_polyline(PackedVector2Array([Vector2(-5, -16), Vector2(11, -10), Vector2(-5, -3)]), Kit.STEEL, 1.0)
			c.draw_circle(Vector2(-6, -15), 2.6, Kit.RED)
		Style.WAX_STICK:
			c.draw_rect(Rect2(-18, -5, 30, 10), Color(0.62, 0.64, 0.68))
			c.draw_line(Vector2(-18, -3), Vector2(12, -3), Color(0.82, 0.84, 0.87), 1.6)
			Kit._poly(c, [12, -5, 18, -2, 17, 5, 12, 5], Color(0.24, 0.23, 0.25))
		Style.CRANE_BOOKMARK:
			Kit._poly(c, [-8, -28, 8, -28, 8, 26, 0, 19, -8, 26], Color(0.6, 0.63, 0.68))
			Kit._bird(c, Vector2(0, -8), ink)
			c.draw_line(Vector2(-5, 8), Vector2(5, 8), Kit.BRASS, 2.0)
		Style.EAR_TRUMPET:
			Kit._poly(c, [-22, -13, -16, -13, 8, 1, 20, 5, 20, 9, 4, 8, -17, 12, -22, 12], Kit.STEEL)
			Kit._blob(c, Vector2(-20, -1), Vector2(4, 13), Kit.STEEL_DARK)
			c.draw_line(Vector2(-12, -7), Vector2(8, 4), Color.WHITE, 1.4)
		Style.CHESS_KING:
			var ivory := Color(0.93, 0.89, 0.78)
			Kit._poly(c, [-9, 18, -7, 13, -3, 9, -4, -7, 4, -7, 3, 9, 7, 13, 9, 18], ivory)
			Kit._poly(c, [-6, -6, -7, -12, 7, -12, 6, -6], ivory.darkened(0.12))
			c.draw_line(Vector2(0, -19), Vector2(0, -12), ivory, 2.6)
			c.draw_line(Vector2(-3, -16), Vector2(3, -16), ivory, 2.6)
		Style.FAMILY_HISTORY:
			c.draw_rect(Rect2(-28, -11, 54, 22), Color(0.36, 0.4, 0.48))
			c.draw_rect(Rect2(-22, -8, 50, 16), Kit.BRASS.lightened(0.2))
			c.draw_rect(Rect2(-28, -11, 54, 4), Color(0.44, 0.48, 0.56))
			c.draw_rect(Rect2(-28, 7, 54, 4), Color(0.3, 0.34, 0.42))
		Style.GLOBE_KEY:
			c.draw_circle(Vector2(-14, 0), 7, Kit.BRASS)
			c.draw_circle(Vector2(-14, 0), 3.5, Kit.BRASS_DARK)
			c.draw_line(Vector2(-8, 0), Vector2(20, 0), Kit.BRASS, 4.0)
			c.draw_arc(Vector2(10, 0), 9, -1.1, 1.1, 12, Kit.BRASS, 3.5)
		Style.CATALOGUE_KEY:
			Kit._key(c, 20, Kit.STEEL, Kit.STEEL_DARK)
			Kit._poly(c, [-20, 3, -4, 3, -4, 11, -20, 11], Kit.PAPER)
			c.draw_line(Vector2(-17, 7), Vector2(-8, 7), ink, 1.4)
		Style.PAGE_OF_WORKINGS:
			Kit._card(c, Vector2(40, 48), Kit.PAPER)
			for row in range(4):
				Kit._centered(c, ["A B C", "D E F", "X Y Z", "???"][row], -10 + row * 10, 9, Color(0.35, 0.34, 0.36))
			c.draw_arc(Vector2(9, -13), 6, 0, TAU, 16, Kit.RED, 1.6, true)
		Style.BELL_PULL:
			var velvet := Color(0.55, 0.16, 0.18)
			c.draw_polyline(PackedVector2Array([Vector2(-30, -5), Vector2(-14, 4), Vector2(2, -3), Vector2(16, 3)]), velvet, 7.0)
			c.draw_circle(Vector2(18, 3), 5.5, Kit.BRASS)
			for thread in range(4):
				c.draw_line(Vector2(21, 1 + thread * 1.5), Vector2(31, -5 + thread * 5), Kit.BRASS, 2.0)
		Style.LIBRARY_PLAQUE:
			c.draw_rect(Rect2(-32, -12, 64, 24), Kit.BRASS_DARK)
			c.draw_rect(Rect2(-30, -10, 60, 20), Kit.BRASS)
			Kit._lines(c, Vector2(-20, -4), 40, 3, 4.5)
			for x: float in [-27, 27]:
				c.draw_circle(Vector2(x, 0), 2, ink)
		Style.LADDER_WHEEL:
			c.draw_circle(Vector2(0, 4), 12, Color(0.16, 0.15, 0.16))
			c.draw_circle(Vector2(0, 4), 8.5, Kit.BRASS)
			c.draw_circle(Vector2(0, 4), 3, Kit.BRASS_DARK)
			c.draw_line(Vector2(0, 4), Vector2(0, -15), Kit.STEEL, 5.0)
		Style.VOLUME_NINE:
			c.draw_rect(Rect2(-14, -23, 24, 46), Color(0.6, 0.16, 0.14))
			for band: float in [-16, -10, 14]:
				c.draw_line(Vector2(-14, band), Vector2(10, band), Kit.BRASS, 2.0)
			Kit._centered(c, "IX", 5, 12, Kit.BRASS, -2)
			c.draw_rect(Rect2(10, -5, 5, 10), Kit.STEEL)
		Style.LIBRARY_CLOCK_KEY:
			for side: float in [-1, 1]:
				c.draw_arc(Vector2(-16, side * 5), 5, 0, TAU, 16, Kit.BRASS, 3.0, true)
			c.draw_line(Vector2(-13, 0), Vector2(23, 0), Kit.BRASS, 4.5)
			c.draw_rect(Rect2(15, 0, 3, 8), Kit.BRASS)
			c.draw_rect(Rect2(20, 0, 3, 6), Kit.BRASS)
		Style.ESTATE_MAP:
			Kit._poly(c, [-28, -16, -10, -19, 10, -15, 28, -18, 28, 16, 10, 19, -10, 15, -28, 18], Color(0.76, 0.72, 0.55))
			for fold: float in [-10, 10]:
				c.draw_line(Vector2(fold, -17), Vector2(fold, 17), Kit.PAPER_DARK, 1.4)
			c.draw_polyline(PackedVector2Array([Vector2(-24, 10), Vector2(-12, 0), Vector2(2, 6), Vector2(24, -8)]), Color(0.35, 0.45, 0.3), 2.0)
			c.draw_rect(Rect2(14, 3, 6, 5), ink)
			c.draw_arc(Vector2(17, 5), 8, 0, TAU, 20, Kit.RED, 2.0, true)
		Style.CHEMISTS_BILL:
			Kit._card(c, Vector2(32, 52), Color(0.85, 0.87, 0.8))
			Kit._poly(c, [-7, -21, 7, -21, 4, -12, -4, -12], Color(0.3, 0.45, 0.38))
			c.draw_line(Vector2(2, -17), Vector2(9, -24), Color(0.3, 0.45, 0.38), 2.5)
			Kit._lines(c, Vector2(-11, -6), 22, 6, 5)
		Style.RESIGNATION_LETTER:
			Kit._poly(c, [-22, -24, 20, -24, 20, -3, 8, 1, -6, -3, -22, 1], Kit.PAPER)
			Kit._poly(c, [-20, 5, -6, 1, 8, 5, 22, 1, 22, 24, -20, 24], Kit.PAPER.darkened(0.06))
			Kit._lines(c, Vector2(-15, -18), 28, 3, 5)
			c.draw_line(Vector2(-13, 20), Vector2(17, 7), Kit.RED, 3.0)
		Style.STANDING_ORDER:
			Kit._card(c, Vector2(54, 30), Color(0.76, 0.83, 0.86))
			Kit._lines(c, Vector2(-22, -9), 36, 3, 6)
			c.draw_polyline(PackedVector2Array([Vector2(2, 11), Vector2(7, 5), Vector2(10, 11), Vector2(15, 6), Vector2(22, 9)]), Color(0.15, 0.2, 0.5), 1.8)
		Style.CHEQUE_STUBS:
			for page in range(4):
				c.draw_rect(Rect2(-23 + page * 1.5, -14 + page * 2, 40, 20), Color(0.74, 0.8, 0.7).darkened(0.18 - page * 0.05))
			Kit._lines(c, Vector2(-10, -1), 22, 3, 4)
			c.draw_line(Vector2(-14, -14), Vector2(-14, 13), Kit.RED, 2.2)
		Style.POSTAL_ORDER:
			Kit._card(c, Vector2(50, 28), Color(0.55, 0.72, 0.56))
			c.draw_rect(Rect2(-21, -10, 42, 20), Color(0.35, 0.52, 0.38), false, 1.5)
			Kit._lines(c, Vector2(-16, -4), 20, 3, 4.5)
			c.draw_arc(Vector2(13, 0), 6.5, 0, TAU, 18, ink, 1.6, true)
		Style.RENT_BOOK:
			c.draw_rect(Rect2(-18, -22, 36, 44), Color(0.3, 0.36, 0.3))
			c.draw_rect(Rect2(-18, -22, 6, 44), Color(0.2, 0.25, 0.2))
			c.draw_rect(Rect2(-7, -15, 20, 12), Kit.PAPER)
			Kit._centered(c, "RENT", -6, 8, ink, 3)
		Style.CATALOGUE_CARD:
			Kit._card(c, Vector2(48, 34), Kit.PAPER)
			c.draw_line(Vector2(-20, -9), Vector2(20, -9), Kit.RED, 1.6)
			Kit._lines(c, Vector2(-18, -3), 34, 3, 5)
			c.draw_circle(Vector2(0, 13), 2.6, ink)
		Style.RELIEF_BOOK:
			c.draw_rect(Rect2(-19, -25, 38, 50), Color(0.43, 0.3, 0.2))
			c.draw_rect(Rect2(-13, -17, 26, 13), Kit.PAPER)
			Kit._centered(c, "FUND", -7, 9, ink)
			c.draw_line(Vector2(8, -25), Vector2(8, 25), Color(0.08, 0.07, 0.09), 5.0)
		Style.ENGRAVERS_ORDER:
			Kit._card(c, Vector2(40, 50), Color(0.88, 0.83, 0.7))
			for plate in range(8):
				var box := Rect2(-15 + plate % 2 * 16, -19 + plate / 2 * 10, 14, 7)
				c.draw_rect(box, Kit.BRASS)
				if plate < 7:
					c.draw_line(box.position + Vector2(2, 3.5), box.position + Vector2(12, 3.5), ink, 1.2)
		Style.PRIVATE_ACCOUNTS:
			c.draw_rect(Rect2(-19, -24, 38, 48), Color(0.11, 0.1, 0.13))
			c.draw_rect(Rect2(-19, -24, 38, 48), Color(0.4, 0.38, 0.42), false, 1.5)
			Kit._centered(c, "L.C.", 2, 13, Kit.BRASS)
			c.draw_rect(Rect2(13, -5, 8, 10), Kit.BRASS)
		Style.TRAIN_ORDER:
			Kit._card(c, Vector2(44, 52), Color(0.9, 0.68, 0.68))
			c.draw_rect(Rect2(-12, -18, 20, 8), ink)
			c.draw_rect(Rect2(3, -22, 5, 5), ink)
			for wheel: float in [-8, 0, 7]:
				c.draw_circle(Vector2(wheel, -8), 2.6, ink)
			Kit._lines(c, Vector2(-16, 1), 32, 4, 5)
		_:
			return false
	return true
