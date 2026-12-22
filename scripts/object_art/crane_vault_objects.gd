@tool
class_name CraneVaultObjects
extends RefCounted
## Code-drawn stand-ins for House Four, Chapter Eight: The Crane Vault.

const Style := HiddenObjectData.PlaceholderStyle
const Kit := preload("res://scripts/object_art/crane_halt_objects.gd")

const SIZES := {
	Style.GUARDS_LAMP: Vector2(32, 48), Style.BLACK_UMBRELLA: Vector2(22, 84), Style.LONG_CUTTERS: Vector2(82, 30),
	Style.ROLL_OF_NAMES: Vector2(40, 52), Style.WILTED_WREATH: Vector2(54, 54), Style.MASONS_TALLY: Vector2(58, 34),
	Style.SAND_BAG: Vector2(50, 44), Style.VAULT_CANDLE: Vector2(56, 30), Style.STONE_CRANE: Vector2(46, 60),
	Style.WALTERS_SHOES: Vector2(58, 30), Style.MILL_INSPECTION: Vector2(46, 34), Style.ORDER_OF_SERVICE: Vector2(34, 46),
	Style.RUTHS_APRON: Vector2(48, 44), Style.ALBERTS_WATCH: Vector2(30, 40), Style.IVYS_TICKET: Vector2(40, 26),
	Style.SAMS_TICKETS: Vector2(46, 34), Style.DORAS_CARD: Vector2(42, 30), Style.WINNIES_WAGES: Vector2(42, 28),
	Style.SUPPER_TIN: Vector2(50, 32), Style.TABLE_NAPKIN: Vector2(46, 32), Style.AUGUSTUS_LETTER: Vector2(44, 34),
	Style.BURIAL_REGISTER: Vector2(56, 42), Style.FIRE_DOOR_ORDER: Vector2(38, 48), Style.MEMORIAL_PLATE: Vector2(64, 44),
	Style.PENNYS_STATEMENT: Vector2(40, 50), Style.WITNESS_FORM: Vector2(40, 52), Style.COFFIN_SCREWDRIVER: Vector2(54, 16),
	Style.EIGHTH_KEY: Vector2(48, 28), Style.CRANE_SEAL: Vector2(28, 40), Style.POOR_BOX_KEY: Vector2(40, 16),
	Style.LAMP_CUPBOARD_KEY: Vector2(44, 20),
}


static func get_size(style: int) -> Vector2:
	return SIZES.get(style, Vector2.ZERO)


static func draw(c: CanvasItem, style: int) -> bool:
	var ink := Kit.INK
	match style:
		Style.GUARDS_LAMP:
			var black := Color(0.13, 0.13, 0.16)
			c.draw_arc(Vector2(0, -15), 8, PI, TAU, 14, Kit.STEEL_DARK, 3.0, true)
			c.draw_rect(Rect2(-14, -14, 28, 36), black)
			Kit._poly(c, [-10, -14, -6, -20, 6, -20, 10, -14], black.lightened(0.1))
			c.draw_circle(Vector2(0, 3), 9.5, Kit.BRASS_DARK)
			c.draw_circle(Vector2(0, 3), 7.5, Color(0.3, 0.95, 0.5))
			c.draw_circle(Vector2(-2, 1), 2.6, Color(0.85, 1.0, 0.88))
		Style.BLACK_UMBRELLA:
			var cloth := Color(0.1, 0.1, 0.13)
			Kit._poly(c, [-7, -22, 7, -22, 4, 30, 0, 41, -4, 30], cloth)
			c.draw_line(Vector2(0, -22), Vector2(0, -34), Kit.WOOD, 4.0)
			c.draw_arc(Vector2(5, -34), 5, PI, TAU, 12, Kit.WOOD, 4.0, true)
			for fold: float in [-3, 2]:
				c.draw_line(Vector2(fold, -20), Vector2(fold * 0.4, 32), Color(0.27, 0.27, 0.32), 1.4)
			for drop: Vector2 in [Vector2(9, 24), Vector2(-9, 34)]:
				c.draw_circle(drop, 2, Color(0.6, 0.75, 0.88))
		Style.LONG_CUTTERS:
			for side: float in [-1, 1]:
				c.draw_line(Vector2(-40, side * 11), Vector2(8, side * 2), Color(0.68, 0.16, 0.13), 5.0)
				Kit._poly(c, [8, side * -1, 18, side * 11, 36, side * 8, 40, 0, 22, side * 3], Kit.STEEL)
			c.draw_circle(Vector2(12, 0), 4.5, Kit.STEEL_DARK)
		Style.ROLL_OF_NAMES:
			Kit._card(c, Vector2(40, 52), Kit.PAPER)
			for row in range(7):
				c.draw_line(Vector2(-14, -2 + row * 4), Vector2(6 + row * 3 % 8, -2 + row * 4), Color(0.2, 0.25, 0.5), 1.8)
			for row in range(4):
				c.draw_line(Vector2(-14, -20 + row * 4), Vector2(14, -20 + row * 4), Kit.PAPER_DARK, 0.8)
		Style.WILTED_WREATH:
			for leaf in range(20):
				var way := Vector2.from_angle(TAU * leaf / 20)
				c.draw_line(way * 15, way.rotated(0.35) * 26, Color(0.36, 0.33, 0.2).lightened(0.05 * (leaf % 4)), 5.0)
			c.draw_arc(Vector2.ZERO, 17, 0, TAU, 28, Color(0.27, 0.23, 0.14), 5.0, true)
			Kit._poly(c, [-3, 14, 3, 14, 12, 27, 5, 25, 0, 20, -5, 25, -12, 27], Color(0.2, 0.17, 0.24))
		Style.MASONS_TALLY:
			var chalk := Color(0.82, 0.82, 0.78)
			for group in range(3):
				var at := Vector2(-27 + group * 20, -12)
				for mark in range(4):
					c.draw_line(at + Vector2(mark * 4, 0), at + Vector2(mark * 4 - 1, 15), chalk, 2.0)
				c.draw_line(at + Vector2(-2, 13), at + Vector2(14, 2), chalk, 2.0)
			c.draw_line(Vector2(-27, 12), Vector2(26, 11), chalk, 2.0)
		Style.SAND_BAG:
			var sack := Color(0.6, 0.52, 0.36)
			Kit._poly(c, [-9, -13, 9, -13, 20, 2, 25, 17, 17, 22, -18, 22, -25, 16, -19, 0], sack)
			Kit._poly(c, [-8, -13, -12, -21, -2, -18, 5, -22, 11, -19, 8, -13], sack.lightened(0.1))
			c.draw_line(Vector2(-10, -12), Vector2(10, -12), Color(0.32, 0.24, 0.15), 3.6)
			for grain in range(5):
				c.draw_circle(Vector2(10 + grain * 3, 21 + grain % 2), 1.6, Color(0.85, 0.75, 0.5))
		Style.VAULT_CANDLE:
			Kit._blob(c, Vector2(0, 11), Vector2(28, 4.5), Kit.STEEL)
			for stub in range(7):
				var tall := 7.0 + stub * 5 % 9
				c.draw_rect(Rect2(-23 + stub * 6.8, 9 - tall, 5, tall), Color(0.93, 0.9, 0.8))
				c.draw_line(Vector2(-20.5 + stub * 6.8, 9 - tall), Vector2(-20.5 + stub * 6.8, 6 - tall), ink, 1.3)
		Style.STONE_CRANE:
			var stone := Color(0.62, 0.63, 0.66)
			Kit._blob(c, Vector2(-4, -2), Vector2(17, 11), stone)
			c.draw_polyline(PackedVector2Array([Vector2(9, -6), Vector2(16, -15), Vector2(10, -24)]), stone, 7.0, true)
			c.draw_circle(Vector2(10, -24), 5.5, stone)
			Kit._poly(c, [13, -27, 23, -22, 13, -20], stone.darkened(0.15))
			c.draw_line(Vector2(-5, 7), Vector2(-5, 25), stone.darkened(0.1), 4.5)
			c.draw_polyline(PackedVector2Array([Vector2(1, 7), Vector2(9, 13), Vector2(3, 17)]), stone.darkened(0.1), 4.0)
			c.draw_rect(Rect2(-19, 24, 32, 6), stone.darkened(0.2))
		Style.WALTERS_SHOES:
			for shoe in range(2):
				var at := Vector2(-14 + shoe * 27, -3 + shoe * 6)
				Kit._poly(c, [at.x - 13, at.y - 9, at.x - 2, at.y - 9, at.x + 3, at.y - 1, at.x + 14, at.y + 2, at.x + 15, at.y + 8, at.x - 13, at.y + 8], Color(0.12, 0.1, 0.11))
				c.draw_line(at + Vector2(-13, 8), at + Vector2(15, 8), Color(0.35, 0.25, 0.2), 2.6)
				c.draw_line(at + Vector2(6, 1), at + Vector2(12, 3), Color(0.7, 0.7, 0.75), 1.6)
				for lace in range(3):
					c.draw_line(at + Vector2(-3 + lace * 2.4, -7 + lace * 3), at + Vector2(1 + lace * 2.4, -9 + lace * 3), Kit.PAPER, 1.2)
		Style.MILL_INSPECTION:
			Kit._card(c, Vector2(46, 34), Color(0.8, 0.84, 0.88))
			c.draw_circle(Vector2(0, -14), 2.6, Kit.RED)
			Kit._lines(c, Vector2(-17, -6), 22, 4, 5)
			c.draw_arc(Vector2(14, 5), 6.5, 0, TAU, 18, Color(0.25, 0.3, 0.65), 1.8, true)
		Style.ORDER_OF_SERVICE:
			Kit._card(c, Vector2(34, 46), Color(0.93, 0.92, 0.88))
			c.draw_rect(Rect2(-15, -21, 30, 42), ink, false, 3.0)
			c.draw_line(Vector2(0, -14), Vector2(0, 2), ink, 2.6)
			c.draw_line(Vector2(-5, -9), Vector2(5, -9), ink, 2.6)
			Kit._lines(c, Vector2(-8, 9), 16, 2, 5)
		Style.RUTHS_APRON:
			var linen := Color(0.56, 0.58, 0.6)
			Kit._poly(c, [-9, -21, 9, -21, 11, -7, 22, 0, 20, 21, -20, 21, -22, 0, -11, -7], linen)
			c.draw_arc(Vector2(0, -20), 8, PI, TAU, 12, linen.darkened(0.2), 2.4, true)
			c.draw_rect(Rect2(-12, 2, 24, 13), linen.darkened(0.16))
			for button in range(4):
				c.draw_circle(Vector2(-7 + button * 4.8, 3 + button % 2 * 2), 2, [Kit.RED, Kit.BRASS, Kit.PAPER, Color(0.3, 0.45, 0.7)][button])
		Style.ALBERTS_WATCH:
			c.draw_arc(Vector2(0, -15), 4, 0, TAU, 12, Kit.STEEL, 2.4, true)
			c.draw_circle(Vector2(0, 4), 15, Kit.STEEL)
			c.draw_circle(Vector2(0, 4), 12, Color(0.95, 0.93, 0.86))
			c.draw_line(Vector2(0, 4), Vector2(-6, 0), ink, 2.4)
			c.draw_line(Vector2(0, 4), Vector2(0, -6), ink, 1.8)
		Style.IVYS_TICKET:
			Kit._poly(c, [-20, -13, 14, -13, 17, -7, 13, -2, 18, 4, 14, 13, -20, 13], Color(0.72, 0.8, 0.6))
			Kit._lines(c, Vector2(-15, -6), 24, 3, 6)
		Style.SAMS_TICKETS:
			for ticket in range(2):
				c.draw_rect(Rect2(-23 + ticket * 8, -16 + ticket * 12, 38, 20), Color(0.92, 0.6, 0.66).darkened(0.12 - ticket * 0.12))
			c.draw_circle(Vector2(-3, 8), 3, ink)
			c.draw_line(Vector2(-0.6, 8), Vector2(-0.6, -1), ink, 1.8)
			c.draw_line(Vector2(5, 6), Vector2(17, 6), ink, 1.6)
			c.draw_circle(Vector2(-14, -12), 2.4, Kit.STEEL)
		Style.DORAS_CARD:
			c.draw_rect(Rect2(-21, -15, 42, 30), Color(0.68, 0.15, 0.14))
			c.draw_rect(Rect2(-17, 1, 34, 10), Kit.PAPER)
			c.draw_line(Vector2(-13, 6), Vector2(9, 6), ink, 1.8)
			for side: float in [-1, 1]:
				c.draw_line(Vector2(side * 11, -9), Vector2(side * 2, -5), Kit.BRASS, 4.5)
			c.draw_line(Vector2(12, -15), Vector2(7, -3), Color(0.3, 0.06, 0.06), 1.6)
		Style.WINNIES_WAGES:
			c.draw_rect(Rect2(-21, -14, 42, 28), Color(0.62, 0.46, 0.28))
			Kit._poly(c, [-21, -14, 21, -14, 0, -2], Color(0.7, 0.54, 0.34))
			c.draw_rect(Rect2(-14, 1, 28, 9), Kit.PAPER)
			c.draw_line(Vector2(-10, 5), Vector2(8, 5), ink, 1.8)
		Style.SUPPER_TIN:
			Kit._poly(c, [-24, -4, 24, -4, 22, 15, -22, 15], Kit.STEEL)
			c.draw_rect(Rect2(-25, -13, 50, 10), Color(0.25, 0.42, 0.7))
			c.draw_arc(Vector2(0, -13), 5, PI, TAU, 12, Kit.STEEL_DARK, 2.4, true)
			c.draw_line(Vector2(-15, 2), Vector2(-9, 9), Kit.STEEL_DARK, 2.4)
			c.draw_line(Vector2(-21, -10), Vector2(17, -10), Color(0.5, 0.65, 0.88), 1.8)
		Style.TABLE_NAPKIN:
			Kit._poly(c, [-23, 12, -13, -14, 23, -12, 17, 15], Color(0.97, 0.96, 0.93))
			c.draw_line(Vector2(-18, 0), Vector2(20, 2), Color(0.78, 0.77, 0.74), 1.6)
			Kit._centered(c, "E", 12, 13, Color(0.35, 0.35, 0.55), 8)
		Style.AUGUSTUS_LETTER:
			Kit._card(c, Vector2(44, 34), Color(0.8, 0.72, 0.54))
			Kit._lines(c, Vector2(-17, -11), 34, 4, 5.5, Color(0.35, 0.25, 0.18))
			c.draw_line(Vector2(0, -17), Vector2(0, 17), Color(0.62, 0.54, 0.38), 1.4)
			c.draw_circle(Vector2(14, 11), 4.5, Kit.RED)
		Style.BURIAL_REGISTER:
			c.draw_rect(Rect2(-28, -21, 56, 42), Color(0.2, 0.17, 0.16))
			c.draw_rect(Rect2(-25, -18, 24, 36), Kit.PAPER)
			c.draw_rect(Rect2(1, -18, 24, 36), Kit.PAPER.darkened(0.06))
			Kit._lines(c, Vector2(-21, -12), 16, 7, 4)
			c.draw_line(Vector2(5, -10), Vector2(21, -10), ink, 1.8)
			c.draw_polyline(PackedVector2Array([Vector2(6, 10), Vector2(11, 5), Vector2(15, 11), Vector2(21, 7)]), Color(0.2, 0.25, 0.55), 1.8)
		Style.FIRE_DOOR_ORDER:
			Kit._card(c, Vector2(38, 48), Color(0.94, 0.93, 0.9))
			Kit._bird(c, Vector2(0, -15), Kit.STEEL_DARK)
			Kit._lines(c, Vector2(-13, -4), 26, 4, 5.5, Color(0.16, 0.16, 0.34))
			c.draw_polyline(PackedVector2Array([Vector2(-1, 19), Vector2(4, 14), Vector2(8, 20), Vector2(14, 15)]), Color(0.16, 0.16, 0.34), 2.0)
		Style.MEMORIAL_PLATE:
			c.draw_rect(Rect2(-32, -22, 64, 44), Color(0.36, 0.26, 0.16))
			c.draw_rect(Rect2(-29, -19, 58, 38), Color(0.56, 0.42, 0.26))
			Kit._bird(c, Vector2(0, -9), Color(0.3, 0.21, 0.13))
			c.draw_line(Vector2(-20, 7), Vector2(20, 7), Color(0.3, 0.21, 0.13), 2.6)
			for x: float in [-26, 26]:
				for y: float in [-16, 16]:
					c.draw_circle(Vector2(x, y), 2, Color(0.3, 0.21, 0.13))
		Style.PENNYS_STATEMENT:
			for sheet in range(3):
				c.draw_rect(Rect2(-20 + sheet * 2, -25 + sheet * 2, 35, 45), Color(0.9, 0.87, 0.76).darkened(0.16 - sheet * 0.08))
			Kit._lines(c, Vector2(-11, -14), 26, 6, 5.5, Color(0.25, 0.22, 0.4))
			c.draw_arc(Vector2(10, 18), 5, 0, TAU, 14, Color(0.55, 0.4, 0.25, 0.6), 2.2, true)
		Style.WITNESS_FORM:
			Kit._card(c, Vector2(40, 52), Color(0.85, 0.88, 0.94))
			c.draw_circle(Vector2(0, -18), 4.6, Color(0.2, 0.26, 0.5))
			for row in range(3):
				c.draw_line(Vector2(-15, -8 + row * 6), Vector2(15, -8 + row * 6), Kit.STEEL, 1.0)
			c.draw_line(Vector2(-14, -9), Vector2(13, -9), ink, 3.0)
			c.draw_polyline(PackedVector2Array([Vector2(-12, 17), Vector2(-6, 10), Vector2(0, 18), Vector2(5, 11), Vector2(13, 16)]), ink, 2.6)
		Style.COFFIN_SCREWDRIVER:
			c.draw_rect(Rect2(-27, -7, 22, 14), Kit.WOOD.lightened(0.12))
			c.draw_rect(Rect2(-6, -5, 7, 10), Kit.BRASS)
			c.draw_line(Vector2(1, 0), Vector2(22, 0), Kit.STEEL, 5.0)
			Kit._poly(c, [21, -5, 27, -4, 27, 4, 21, 5], Kit.STEEL)
		Style.EIGHTH_KEY:
			Kit._key(c, 21, Kit.BRASS, Kit.BRASS_DARK)
			for side: float in [-1, 1]:
				Kit._poly(c, [-4, -2, -4 + side * 13, -13, -4 + side * 14, -3], Color(0.96, 0.95, 0.95))
				c.draw_line(Vector2(-4, 0), Vector2(-4 + side * 7, 13), Color(0.96, 0.95, 0.95), 3.0)
		Style.CRANE_SEAL:
			c.draw_circle(Vector2(0, -13), 7, Kit.WOOD.lightened(0.1))
			c.draw_rect(Rect2(-4, -8, 8, 14), Kit.WOOD.lightened(0.1))
			c.draw_rect(Rect2(-12, 5, 24, 14), Kit.BRASS)
			Kit._bird(c, Vector2(0, 12), Kit.BRASS_DARK)
		Style.POOR_BOX_KEY:
			Kit._key(c, 18, Kit.BRASS.lightened(0.1), Kit.BRASS_DARK)
		Style.LAMP_CUPBOARD_KEY:
			Kit._key(c, 20, Kit.STEEL, Kit.STEEL_DARK)
			c.draw_circle(Vector2(-14, 0), 4, Color(0.25, 0.65, 0.35))
		_:
			return false
	return true
