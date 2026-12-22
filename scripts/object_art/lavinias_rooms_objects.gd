@tool
class_name LaviniasRoomsObjects
extends RefCounted
## Code-drawn stand-ins for House Four, Chapter Seven: Lavinia's Rooms.

const Style := HiddenObjectData.PlaceholderStyle
const Kit := preload("res://scripts/object_art/crane_halt_objects.gd")

const SIZES := {
	Style.SILVER_HANDBELL: Vector2(28, 38), Style.MOURNING_BROOCH: Vector2(30, 26), Style.CUSTODY_TELEGRAM: Vector2(40, 32),
	Style.FAMILY_BIBLE: Vector2(56, 36), Style.FIELD_GLASSES: Vector2(42, 32), Style.TELEPHONE_CARD: Vector2(42, 30),
	Style.PLACE_CARD: Vector2(42, 26), Style.WHITE_LILY: Vector2(30, 54), Style.SILK_SLIPPERS: Vector2(56, 28),
	Style.MILK_GLASS: Vector2(24, 34), Style.TRAVELLING_CASE: Vector2(72, 50), Style.WALTERS_DRAWING: Vector2(44, 34),
	Style.JEWEL_CASE_KEY: Vector2(28, 14), Style.FUNERAL_VEIL: Vector2(50, 58), Style.MIRROR_CATCH: Vector2(38, 20),
	Style.CHAUFFEURS_NOTE: Vector2(38, 32), Style.ENGRAVERS_REPLY: Vector2(50, 32), Style.IVORY_KNIFE: Vector2(56, 14),
	Style.DRESSING_TABLE_KEY: Vector2(44, 20), Style.INSURANCE_CLAIM: Vector2(42, 52), Style.PARLOUR_BUREAU_KEY: Vector2(40, 22),
	Style.IRONMONGERS_BILL: Vector2(34, 44), Style.DISMISSAL_LIST: Vector2(36, 50), Style.CHAIN_KEY: Vector2(48, 34),
	Style.VAULT_KEY: Vector2(72, 28), Style.FALSE_PASSPORT: Vector2(34, 44), Style.MRS_HALES_LETTERS: Vector2(52, 38),
	Style.COMMITTAL_PAPER: Vector2(44, 56), Style.CALL_SLIPS: Vector2(40, 40), Style.SAFETY_REPORT: Vector2(42, 52),
}


static func get_size(style: int) -> Vector2:
	return SIZES.get(style, Vector2.ZERO)


static func draw(c: CanvasItem, style: int) -> bool:
	var ink := Kit.INK
	match style:
		Style.SILVER_HANDBELL:
			Kit._poly(c, [-6, -2, 6, -2, 9, 10, 14, 17, -14, 17, -9, 10], Kit.STEEL)
			c.draw_line(Vector2(0, -2), Vector2(0, -10), Kit.STEEL_DARK, 4.0)
			Kit._bird(c, Vector2(0, -14), Kit.STEEL)
			Kit._poly(c, [-6, 14, 7, 14, 9, 19, -8, 19], Color(0.6, 0.3, 0.3))
		Style.MOURNING_BROOCH:
			Kit._blob(c, Vector2.ZERO, Vector2(15, 13), Color(0.08, 0.07, 0.1))
			Kit._blob(c, Vector2.ZERO, Vector2(10.5, 9), Color(0.85, 0.82, 0.74))
			for lock in range(3):
				c.draw_arc(Vector2(-3 + lock * 3, 2), 5, PI * 1.1, PI * 1.9, 10, Color(0.42, 0.3, 0.2), 1.8, true)
		Style.CUSTODY_TELEGRAM:
			Kit._poly(c, [-18, -6, -9, -15, 3, -11, 13, -15, 19, -3, 14, 8, 17, 14, 2, 12, -8, 16, -19, 7], Color(0.86, 0.79, 0.55))
			for crease: Array in [[-14, -4, 2, 3], [2, 3, 14, -9], [2, 3, -5, 12], [2, 3, 12, 9]]:
				c.draw_line(Vector2(crease[0], crease[1]), Vector2(crease[2], crease[3]), Kit.PAPER_DARK, 1.6)
			c.draw_line(Vector2(-8, -8), Vector2(5, -6), ink, 2.0)
		Style.FAMILY_BIBLE:
			c.draw_rect(Rect2(-28, -18, 56, 36), Color(0.14, 0.1, 0.12))
			c.draw_rect(Rect2(-25, 10, 53, 6), Kit.PAPER)
			c.draw_line(Vector2(0, -13), Vector2(0, 6), Kit.BRASS, 3.0)
			c.draw_line(Vector2(-6, -7), Vector2(6, -7), Kit.BRASS, 3.0)
			c.draw_rect(Rect2(20, -5, 8, 9), Kit.BRASS)
		Style.FIELD_GLASSES:
			for side: float in [-1, 1]:
				Kit._poly(c, [side * 4, -13, side * 14, -13, side * 20, 13, side * 3, 13], Color(0.11, 0.11, 0.13))
				Kit._blob(c, Vector2(side * 11.5, 13), Vector2(8, 3), Color(0.35, 0.45, 0.55))
				c.draw_rect(Rect2(side * 9 - 6, -16, 12, 5), Color(0.24, 0.24, 0.27))
			c.draw_rect(Rect2(-5, -5, 10, 7), Kit.STEEL_DARK)
		Style.TELEPHONE_CARD:
			c.draw_rect(Rect2(-21, -15, 42, 30), Kit.BRASS)
			c.draw_rect(Rect2(-18, -12, 36, 24), Kit.PAPER)
			c.draw_line(Vector2(-13, -6), Vector2(13, -6), ink, 2.0)
			for dot in range(4):
				c.draw_rect(Rect2(-13 + dot * 7, 0, 5, 7), Kit.RED)
		Style.PLACE_CARD:
			Kit._poly(c, [-21, 13, -17, -13, 17, -13, 21, 13], Color(0.95, 0.94, 0.9))
			c.draw_line(Vector2(-13, -1), Vector2(13, -1), Kit.STEEL, 2.4)
			c.draw_line(Vector2(-9, 6), Vector2(9, 6), Kit.STEEL, 1.6)
		Style.WHITE_LILY:
			c.draw_line(Vector2(3, 27), Vector2(-1, -6), Color(0.3, 0.45, 0.28), 3.0)
			Kit._poly(c, [1, 14, 13, 4, 5, 18], Color(0.3, 0.45, 0.28))
			var white := Color(0.95, 0.93, 0.86)
			Kit._poly(c, [-1, -4, -14, -20, -6, -18, -2, -27, 4, -18, 13, -21, 3, -5], white)
			c.draw_line(Vector2(0, -8), Vector2(1, -18), Kit.BRASS, 2.0)
			c.draw_line(Vector2(-13, -20), Vector2(-9, -15), Color(0.6, 0.45, 0.25), 2.4)
		Style.SILK_SLIPPERS:
			for shoe in range(2):
				var at := Vector2(-13 + shoe * 25, -4 + shoe * 8)
				Kit._blob(c, at, Vector2(15, 7.5), Color(0.62, 0.61, 0.7))
				Kit._blob(c, at + Vector2(-5, -1), Vector2(8, 4), Color(0.28, 0.25, 0.32))
				c.draw_circle(at + Vector2(11, 1), 2.6, Color(0.2, 0.16, 0.18))
		Style.MILK_GLASS:
			Kit._poly(c, [-11, -17, 11, -17, 8, 17, -8, 17], Color(0.7, 0.8, 0.85, 0.65))
			Kit._poly(c, [-9.5, -1, 9.5, -1, 7.5, 15, -7.5, 15], Color(0.96, 0.95, 0.9))
			c.draw_line(Vector2(-7, -13), Vector2(-5.5, -3), Color.WHITE, 1.6)
		Style.TRAVELLING_CASE:
			c.draw_arc(Vector2(0, -17), 9, PI, TAU, 14, Color(0.2, 0.13, 0.1), 4.0, true)
			c.draw_rect(Rect2(-36, -17, 72, 42), Color(0.45, 0.29, 0.18))
			for strap: float in [-21, 21]:
				c.draw_rect(Rect2(strap - 4, -17, 8, 42), Color(0.26, 0.16, 0.11))
				c.draw_rect(Rect2(strap - 4, 0, 8, 6), Kit.BRASS)
			Kit._poly(c, [-9, 2, 6, 2, 10, 7, 6, 12, -9, 12], Kit.PAPER)
		Style.WALTERS_DRAWING:
			Kit._card(c, Vector2(44, 34), Color(0.93, 0.9, 0.8))
			c.draw_circle(Vector2(-7, -7), 4.2, Color(0.4, 0.4, 0.65), false, 1.8)
			Kit._poly(c, [-7, -2, -14, 11, 0, 11], Color(0.5, 0.5, 0.72))
			c.draw_circle(Vector2(9, 0), 3.2, Color(0.75, 0.3, 0.25), false, 1.8)
			c.draw_line(Vector2(9, 3), Vector2(9, 10), Color(0.75, 0.3, 0.25), 2.0)
			c.draw_line(Vector2(-4, 3), Vector2(9, 5), ink, 1.6)
			c.draw_circle(Vector2(16, -11), 3.6, Color(0.95, 0.75, 0.2))
		Style.JEWEL_CASE_KEY:
			Kit._key(c, 12, Kit.BRASS, Kit.BRASS_DARK)
		Style.FUNERAL_VEIL:
			Kit._poly(c, [-12, -28, 12, -28, 25, 24, 14, 20, 6, 28, -4, 21, -14, 28, -25, 22], Color(0.12, 0.1, 0.14))
			for thread in range(5):
				c.draw_line(Vector2(-9 + thread * 4.5, -26), Vector2(-20 + thread * 10, 20), Color(0.34, 0.31, 0.38), 1.0)
			Kit._poly(c, [8, -20, 20, -24, 24, -15, 12, -11], Kit.PAPER)
		Style.MIRROR_CATCH:
			c.draw_rect(Rect2(-18, -9, 14, 18), Kit.BRASS_DARK)
			c.draw_circle(Vector2(-11, 0), 4, Kit.BRASS)
			Kit._poly(c, [-10, -4, 13, -8, 19, -3, 14, 2, -10, 4], Kit.BRASS)
		Style.CHAUFFEURS_NOTE:
			Kit._card(c, Vector2(38, 32), Color(0.78, 0.82, 0.8))
			Kit._lines(c, Vector2(-14, -9), 28, 4, 5.5)
			c.draw_arc(Vector2(10, 7), 6, 0, TAU, 16, Color(0.2, 0.16, 0.14, 0.45), 2.4, true)
		Style.ENGRAVERS_REPLY:
			Kit._card(c, Vector2(50, 32), Kit.PAPER)
			c.draw_polyline(PackedVector2Array([Vector2(-25, -16), Vector2(0, 2), Vector2(25, -16)]), Kit.PAPER_DARK, 1.8)
			c.draw_circle(Vector2(0, 3), 6, Color(0.5, 0.52, 0.56))
			c.draw_rect(Rect2(14, -12, 8, 10), Kit.RED)
		Style.IVORY_KNIFE:
			Kit._poly(c, [-28, -4, -4, -5, 20, -4, 28, 1, 18, 4, -4, 4, -28, 4], Color(0.94, 0.9, 0.78))
			c.draw_rect(Rect2(-14, -5, 5, 10), Kit.BRASS)
		Style.DRESSING_TABLE_KEY:
			Kit._poly(c, [-22, 0, -14, -9, -6, 0, -14, 9], Color(0.6, 0.8, 0.85))
			c.draw_line(Vector2(-18, -2), Vector2(-13, -6), Color.WHITE, 1.6)
			c.draw_line(Vector2(-6, 0), Vector2(21, 0), Kit.STEEL, 4.0)
			c.draw_rect(Rect2(13, 0, 4, 8), Kit.STEEL)
			c.draw_rect(Rect2(18, 0, 3, 6), Kit.STEEL)
		Style.INSURANCE_CLAIM:
			Kit._card(c, Vector2(42, 52), Color(0.84, 0.86, 0.78))
			c.draw_rect(Rect2(-16, -21, 32, 6), Color(0.25, 0.4, 0.3))
			Kit._lines(c, Vector2(-15, -10), 30, 5, 5)
			for ray in range(10):
				c.draw_line(Vector2(9, 17), Vector2(9, 17) + Vector2.from_angle(TAU * ray / 10) * 8, Kit.BRASS, 3.0)
			c.draw_circle(Vector2(9, 17), 5, Kit.BRASS)
		Style.PARLOUR_BUREAU_KEY:
			Kit._key(c, 18, Kit.STEEL, Kit.STEEL_DARK)
			Kit._poly(c, [-16, 3, -2, 5, -4, 11, -18, 9], Kit.PAPER)
		Style.IRONMONGERS_BILL:
			Kit._card(c, Vector2(34, 44), Color(0.86, 0.78, 0.66))
			for link in range(5):
				c.draw_arc(Vector2(-11 + link * 5.4, -14), 3.2, 0, TAU, 10, Kit.STEEL_DARK, 1.7)
			Kit._lines(c, Vector2(-12, -5), 24, 4, 6)
		Style.DISMISSAL_LIST:
			Kit._card(c, Vector2(36, 50), Kit.PAPER)
			for row in range(6):
				var y := -18.0 + row * 7
				c.draw_line(Vector2(-12, y), Vector2(6 + row * 5 % 7, y), ink, 2.0)
				c.draw_line(Vector2(-15, y + 1), Vector2(14, y - 1), Kit.RED, 1.3)
		Style.CHAIN_KEY:
			for link in range(13):
				var way := Vector2.from_angle(PI + PI * link / 12)
				c.draw_circle(Vector2(way.x * 22, way.y * 15 + 1), 2.2, Color(0.95, 0.77, 0.38))
			c.draw_circle(Vector2(0, 0), 5.5, Kit.STEEL)
			c.draw_circle(Vector2(0, 0), 2.4, Kit.STEEL_DARK)
			c.draw_line(Vector2(0, 5), Vector2(0, 17), Kit.STEEL, 3.6)
			c.draw_rect(Rect2(0, 11, 6, 2.6), Kit.STEEL)
			c.draw_rect(Rect2(0, 14.5, 5, 2.6), Kit.STEEL)
		Style.VAULT_KEY:
			var iron := Color(0.3, 0.3, 0.35)
			c.draw_arc(Vector2(-25, 0), 9, 0, TAU, 22, iron, 5.5, true)
			c.draw_line(Vector2(-16, 0), Vector2(35, 0), iron, 6.5)
			c.draw_rect(Rect2(19, 0, 6, 13), iron)
			c.draw_rect(Rect2(28, 0, 6, 13), iron)
			c.draw_line(Vector2(-14, -2), Vector2(32, -2), Color(0.5, 0.5, 0.56), 1.6)
		Style.FALSE_PASSPORT:
			c.draw_rect(Rect2(-17, -22, 34, 44), Color(0.12, 0.17, 0.32))
			Kit._bird(c, Vector2(0, -8), Kit.BRASS)
			Kit._lines(c, Vector2(-10, 7), 20, 2, 6, Kit.BRASS)
		Style.MRS_HALES_LETTERS:
			for sheet in range(6):
				c.draw_rect(Rect2(-24 + sheet % 3 * 2, 13 - sheet * 6, 44, 7), Color(0.76, 0.82, 0.88).darkened(0.06 * (sheet % 3)))
			c.draw_line(Vector2(-8, -17), Vector2(-8, 20), Color(0.65, 0.2, 0.2), 2.4)
			c.draw_polyline(PackedVector2Array([Vector2(6, -13), Vector2(9, -10), Vector2(15, -17)]), ink, 2.0)
		Style.COMMITTAL_PAPER:
			Kit._card(c, Vector2(44, 56), Color(0.92, 0.92, 0.88))
			c.draw_rect(Rect2(-17, -23, 34, 7), ink)
			Kit._lines(c, Vector2(-16, -10), 32, 4, 5.5)
			for row in range(3):
				c.draw_line(Vector2(-16, 14 + row * 5.5), Vector2(16, 14 + row * 5.5), Kit.PAPER_DARK, 1.0)
				if row < 2:
					c.draw_polyline(PackedVector2Array([Vector2(-10, 13 + row * 5.5), Vector2(-4, 9 + row * 5.5), Vector2(1, 13 + row * 5.5), Vector2(9, 10 + row * 5.5)]), Color(0.2, 0.25, 0.6), 1.6)
		Style.CALL_SLIPS:
			for sheet in range(3):
				c.draw_rect(Rect2(-20 + sheet * 2, -20 + sheet * 2, 36, 36), Color(0.9, 0.7, 0.72).darkened(0.16 - sheet * 0.08))
			c.draw_rect(Rect2(-16, -16, 36, 6), Color(0.6, 0.35, 0.4))
			Kit._lines(c, Vector2(-11, -4), 26, 4, 5)
		Style.SAFETY_REPORT:
			Kit._card(c, Vector2(42, 52), Color(0.94, 0.92, 0.85))
			Kit._lines(c, Vector2(-15, -20), 30, 7, 5)
			c.draw_line(Vector2(-17, 17), Vector2(17, 4), Color(0.15, 0.2, 0.55), 3.0)
			c.draw_line(Vector2(-14, 22), Vector2(9, 13), Color(0.15, 0.2, 0.55), 2.4)
			c.draw_rect(Rect2(-19, -25, 7, 4), Kit.STEEL)
		_:
			return false
	return true
