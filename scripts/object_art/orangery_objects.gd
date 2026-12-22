@tool
class_name OrangeryObjects
extends RefCounted
## Code-drawn stand-ins for House Four, Chapter Six: The Orangery.
## The first eight also throw shadows, so each needs an outline of its own.

const Style := HiddenObjectData.PlaceholderStyle
const Kit := preload("res://scripts/object_art/crane_halt_objects.gd")

const SIZES := {
	Style.WATERING_CAN: Vector2(66, 46), Style.GARDEN_SHEARS: Vector2(66, 34), Style.BIRD_CAGE: Vector2(40, 54),
	Style.HAND_FORK: Vector2(56, 26), Style.WIRE_CRANE: Vector2(44, 62), Style.WEDDING_GLASS: Vector2(24, 48),
	Style.CUPIDS_ARROW: Vector2(66, 22), Style.STRAW_HAT: Vector2(66, 28),
	Style.TUB_LABEL: Vector2(38, 42), Style.ORANGERY_THERMOMETER: Vector2(18, 72), Style.FALLEN_ORANGE: Vector2(26, 28),
	Style.PLANTING_LIST: Vector2(34, 44), Style.STOVE_KEY: Vector2(44, 20), Style.POTTING_TROWEL: Vector2(54, 18),
	Style.SEED_CABINET_KEY: Vector2(44, 24), Style.FLORISTS_CARD: Vector2(46, 30), Style.MEDICINE_BOTTLE: Vector2(24, 48),
	Style.PICNIC_PHOTOGRAPH: Vector2(50, 38), Style.FOUNTAIN_KEY: Vector2(32, 42), Style.GRATE_HOOK: Vector2(24, 50),
	Style.HOUSE_RULES: Vector2(36, 48), Style.BLUE_CUP: Vector2(38, 34), Style.UNOPENED_LETTERS: Vector2(52, 40),
	Style.WALTERS_RING: Vector2(28, 28), Style.BOAT_TICKETS: Vector2(52, 34), Style.POPPY_SEEDS: Vector2(34, 44),
	Style.BURNT_DRAFT: Vector2(44, 42), Style.PROMISE_CARD: Vector2(48, 32), Style.GARDENERS_NOTE: Vector2(36, 48),
}


static func get_size(style: int) -> Vector2:
	return SIZES.get(style, Vector2.ZERO)


static func draw(c: CanvasItem, style: int) -> bool:
	var ink := Kit.INK
	match style:
		Style.WATERING_CAN:
			var tin := Color(0.5, 0.58, 0.55)
			c.draw_line(Vector2(6, 14), Vector2(28, -12), tin.darkened(0.12), 6.0)
			Kit._poly(c, [22, -18, 33, -9, 29, -4, 20, -13], tin.darkened(0.2))
			c.draw_arc(Vector2(-14, -8), 15, PI * 0.75, PI * 1.95, 18, tin.lightened(0.1), 4.0, true)
			Kit._poly(c, [-24, -8, 6, -8, 10, 22, -26, 22], tin)
			c.draw_line(Vector2(-24, 4), Vector2(8, 4), tin.lightened(0.25), 2.0)
		Style.GARDEN_SHEARS:
			for side: float in [-1, 1]:
				Kit._poly(c, [-2, side * 2, 33, side * 12, 30, side * 5, 4, side * -4], Kit.STEEL)
				c.draw_line(Vector2(0, side * -1), Vector2(-20, side * 9), Kit.WOOD.lightened(0.1), 5.0)
				c.draw_arc(Vector2(-24, side * 11), 6, 0, TAU, 14, Kit.WOOD.lightened(0.1), 4.0, true)
			c.draw_circle(Vector2(1, 0), 4, Kit.BRASS)
		Style.BIRD_CAGE:
			c.draw_arc(Vector2(0, -8), 17, PI, TAU, 20, Kit.BRASS, 3.0, true)
			c.draw_arc(Vector2(0, -25), 4, 0, TAU, 12, Kit.BRASS, 2.5, true)
			for bar in range(5):
				var x := -17.0 + bar * 8.5
				c.draw_line(Vector2(x, -8 - sqrt(maxf(289 - x * x, 0))), Vector2(x, 22), Kit.BRASS, 2.2)
			c.draw_line(Vector2(-17, 6), Vector2(17, 6), Kit.BRASS, 2.2)
			c.draw_rect(Rect2(-20, 21, 40, 6), Kit.BRASS_DARK)
		Style.HAND_FORK:
			c.draw_line(Vector2(-28, 6), Vector2(-9, 1), Kit.WOOD.lightened(0.15), 7.0)
			c.draw_line(Vector2(-9, 1), Vector2(5, 0), Kit.STEEL, 4.0)
			c.draw_line(Vector2(5, -10), Vector2(5, 10), Kit.STEEL, 4.0)
			for prong: float in [-10, 0, 10]:
				c.draw_polyline(PackedVector2Array([Vector2(5, prong), Vector2(17, prong), Vector2(27, prong - 4)]), Kit.STEEL, 3.6)
		Style.WIRE_CRANE:
			var wire := Color(0.42, 0.55, 0.42)
			Kit._blob(c, Vector2(-5, 0), Vector2(15, 9), wire)
			c.draw_polyline(PackedVector2Array([Vector2(7, -4), Vector2(14, -14), Vector2(8, -24)]), wire, 4.5, true)
			c.draw_circle(Vector2(8, -25), 4.5, wire)
			Kit._poly(c, [10, -28, 22, -23, 10, -22], wire.lightened(0.2))
			c.draw_line(Vector2(-3, 7), Vector2(-3, 29), wire, 3.0)
			c.draw_polyline(PackedVector2Array([Vector2(1, 7), Vector2(10, 14), Vector2(1, 18)]), wire, 3.0)
			c.draw_line(Vector2(-13, 30), Vector2(8, 30), wire, 4.0)
		Style.WEDDING_GLASS:
			var glass := Color(0.75, 0.86, 0.88)
			Kit._poly(c, [-10, -23, 10, -23, 6, -4, 2, 1, -2, 1, -6, -4], glass)
			c.draw_line(Vector2(0, 0), Vector2(0, 21), glass, 3.2)
			Kit._blob(c, Vector2(0, 22), Vector2(10, 2.6), glass)
			c.draw_line(Vector2(-10, -23), Vector2(10, -23), Kit.BRASS, 2.6)
		Style.CUPIDS_ARROW:
			var stone := Color(0.68, 0.7, 0.66)
			c.draw_line(Vector2(-22, 0), Vector2(24, 0), stone, 4.0)
			Kit._poly(c, [20, -8, 33, 0, 20, 8], stone)
			for feather in range(3):
				for side: float in [-1, 1]:
					c.draw_line(Vector2(-16 - feather * 6, 0), Vector2(-22 - feather * 5, side * 10), stone, 3.4)
		Style.STRAW_HAT:
			var straw := Color(0.8, 0.68, 0.4)
			Kit._blob(c, Vector2(0, 7), Vector2(33, 6.5), straw.darkened(0.1))
			Kit._poly(c, [-16, 6, -14, -11, -7, -14, 7, -14, 14, -11, 16, 6], straw)
			c.draw_rect(Rect2(-16, -1, 32, 6), Color(0.2, 0.32, 0.24))
		Style.TUB_LABEL:
			Kit._poly(c, [-3, 2, 3, 2, 0, 21], Kit.WOOD)
			c.draw_rect(Rect2(-19, -20, 38, 24), Color(0.72, 0.58, 0.38))
			Kit._lines(c, Vector2(-14, -14), 28, 3, 6)
		Style.ORANGERY_THERMOMETER:
			c.draw_rect(Rect2(-9, -36, 18, 72), Kit.BRASS)
			c.draw_rect(Rect2(-5, -31, 10, 58), Kit.PAPER)
			c.draw_line(Vector2(0, 2), Vector2(0, 24), Kit.RED, 2.6)
			c.draw_circle(Vector2(0, 25), 4, Kit.RED)
			for mark in range(8):
				c.draw_line(Vector2(2, -27 + mark * 6), Vector2(5, -27 + mark * 6), ink, 1.0)
		Style.FALLEN_ORANGE:
			c.draw_circle(Vector2(0, 2), 12, Color(0.92, 0.53, 0.15))
			c.draw_circle(Vector2(-4, -2), 4, Color(1.0, 0.7, 0.35))
			Kit._poly(c, [0, -10, 9, -14, 12, -8, 4, -7], Color(0.25, 0.45, 0.25))
		Style.PLANTING_LIST:
			Kit._card(c, Vector2(34, 44), Kit.PAPER)
			Kit._lines(c, Vector2(-8, -14), 18, 5, 7, Color(0.2, 0.42, 0.24))
			for row in range(4):
				c.draw_circle(Vector2(-12, -14 + row * 7), 2, [Color(0.4, 0.2, 0.4), Color(0.3, 0.6, 0.3), Color(0.9, 0.5, 0.2), Color(0.9, 0.8, 0.3)][row])
		Style.STOVE_KEY:
			var iron := Color(0.3, 0.3, 0.34)
			c.draw_rect(Rect2(-21, -8, 14, 16), iron, false, 4.5)
			c.draw_line(Vector2(-7, 0), Vector2(16, 0), iron, 5.0)
			c.draw_rect(Rect2(13, -5, 9, 10), iron.lightened(0.15))
		Style.POTTING_TROWEL:
			c.draw_line(Vector2(-26, 0), Vector2(-8, 0), Kit.WOOD.lightened(0.2), 7.0)
			c.draw_line(Vector2(-8, 0), Vector2(3, 0), Kit.STEEL_DARK, 3.6)
			Kit._poly(c, [2, -7, 17, -8, 27, 0, 17, 8, 2, 7], Kit.STEEL)
			c.draw_line(Vector2(5, 0), Vector2(22, 0), Color.WHITE, 1.4)
		Style.SEED_CABINET_KEY:
			Kit._key(c, 17, Kit.BRASS, Kit.BRASS_DARK)
			c.draw_polyline(PackedVector2Array([Vector2(-15, 0), Vector2(-20, 8), Vector2(-9, 11), Vector2(2, 8)]), Color(0.25, 0.55, 0.3), 2.4)
		Style.FLORISTS_CARD:
			Kit._card(c, Vector2(46, 30), Color(0.93, 0.93, 0.9))
			c.draw_rect(Rect2(-21, -13, 42, 26), Kit.STEEL, false, 1.6)
			Kit._lines(c, Vector2(-8, -6), 24, 3, 6)
			c.draw_line(Vector2(-15, 9), Vector2(-15, -3), Color(0.3, 0.5, 0.3), 1.8)
			Kit._poly(c, [-20, -9, -17, -6, -15, -11, -13, -6, -10, -9, -13, -2, -17, -2], Color(0.8, 0.78, 0.7))
		Style.MEDICINE_BOTTLE:
			c.draw_rect(Rect2(-4, -24, 8, 9), Kit.PAPER_DARK)
			Kit._poly(c, [-5, -16, 5, -16, 11, -8, 11, 24, -11, 24, -11, -8], Color(0.42, 0.24, 0.1))
			c.draw_rect(Rect2(-9, -2, 18, 17), Kit.PAPER)
			Kit._lines(c, Vector2(-6, 3), 12, 3, 4)
		Style.PICNIC_PHOTOGRAPH:
			Kit._card(c, Vector2(50, 38), Color(0.92, 0.89, 0.8))
			c.draw_rect(Rect2(-21, -15, 42, 28), Color(0.6, 0.72, 0.55))
			for i in range(6):
				c.draw_circle(Vector2(-16 + i * 6, -5 + i % 2 * 3), 2.6, Color(0.85, 0.68, 0.54))
				c.draw_rect(Rect2(-18.5 + i * 6, -2 + i % 2 * 3, 5, 9), Color.from_hsv(i * 0.17, 0.35, 0.5))
			c.draw_circle(Vector2(14, 0), 3, Color(0.85, 0.68, 0.54))
			c.draw_rect(Rect2(10, 3, 9, 9), Color(0.25, 0.28, 0.4))
			c.draw_circle(Vector2(10, 4), 2, Color(0.85, 0.68, 0.54))
		Style.FOUNTAIN_KEY:
			c.draw_line(Vector2(-14, -16), Vector2(14, -16), Kit.BRASS, 6.0)
			c.draw_line(Vector2(0, -16), Vector2(0, 14), Kit.BRASS, 5.0)
			c.draw_rect(Rect2(-6, 11, 12, 9), Kit.BRASS_DARK)
		Style.GRATE_HOOK:
			c.draw_arc(Vector2(0, -17), 7, 0, TAU, 18, Kit.STEEL_DARK, 3.6, true)
			c.draw_line(Vector2(0, -10), Vector2(0, 14), Kit.STEEL_DARK, 4.4)
			c.draw_arc(Vector2(5, 15), 6, 0, PI, 14, Kit.STEEL_DARK, 4.4, true)
		Style.HOUSE_RULES:
			Kit._card(c, Vector2(36, 48), Kit.PAPER)
			Kit._bird(c, Vector2(0, -15), ink)
			Kit._lines(c, Vector2(-12, -4), 24, 4, 5)
			c.draw_line(Vector2(-12, 17), Vector2(11, 16), Color(0.2, 0.25, 0.6), 2.2)
		Style.BLUE_CUP:
			var blue := Color(0.3, 0.48, 0.72)
			Kit._poly(c, [-15, -6, 9, -6, 6, 16, -12, 16], blue)
			Kit._blob(c, Vector2(-3, -6), Vector2(12, 3.4), Color(0.93, 0.9, 0.84))
			c.draw_arc(Vector2(10, 4), 6.5, -PI / 2, PI / 2, 12, blue, 3.0, true)
			for steam: float in [-8, 0]:
				c.draw_polyline(PackedVector2Array([Vector2(steam, -9), Vector2(steam + 3, -12), Vector2(steam, -15)]), Color(1, 1, 1, 0.6), 1.6)
		Style.UNOPENED_LETTERS:
			for sheet in range(5):
				c.draw_rect(Rect2(-24 + sheet % 2 * 2, 12 - sheet * 7, 46, 8), Kit.PAPER.darkened(0.05 * (sheet % 3)))
				c.draw_line(Vector2(-22, 19 - sheet * 7), Vector2(20, 19 - sheet * 7), Kit.PAPER_DARK, 1.0)
			c.draw_line(Vector2(0, -17), Vector2(0, 20), Color(0.5, 0.35, 0.2), 2.6)
			c.draw_circle(Vector2(0, -17), 3.6, Color(0.5, 0.35, 0.2))
		Style.WALTERS_RING:
			c.draw_arc(Vector2.ZERO, 10.5, 0, TAU, 28, Kit.BRASS, 5.0, true)
			c.draw_arc(Vector2.ZERO, 12, PI * 1.1, PI * 1.6, 12, Color(1, 0.93, 0.7), 1.8, true)
			c.draw_arc(Vector2.ZERO, 10.5, 0.4, 1.2, 8, Color(0.4, 0.6, 0.45), 4.0, true)
		Style.BOAT_TICKETS:
			for ticket in range(2):
				c.draw_rect(Rect2(-26 + ticket * 6, -16 + ticket * 9, 44, 22), Color(0.72, 0.8, 0.84).darkened(0.12 - ticket * 0.12))
			Kit._poly(c, [-10, 6, 12, 6, 8, 12, -6, 12], ink)
			c.draw_rect(Rect2(-3, 0, 5, 6), Kit.RED)
		Style.POPPY_SEEDS:
			c.draw_rect(Rect2(-17, -22, 34, 44), Color(0.83, 0.78, 0.64))
			c.draw_line(Vector2(-17, -14), Vector2(17, -14), Kit.PAPER_DARK, 1.6)
			c.draw_line(Vector2(0, 16), Vector2(0, 2), Color(0.3, 0.45, 0.3), 2.4)
			for petal in range(5):
				c.draw_circle(Vector2(0, -2) + Vector2.from_angle(TAU * petal / 5) * 6, 5, Color(0.96, 0.95, 0.93))
			c.draw_circle(Vector2(0, -2), 3.4, Color(0.25, 0.2, 0.28))
		Style.BURNT_DRAFT:
			Kit._poly(c, [-22, -21, 16, -21, 12, -10, 20, -2, 11, 6, 15, 15, -4, 20, -12, 14, -22, 19], Color(0.16, 0.1, 0.07))
			Kit._poly(c, [-20, -19, 12, -19, 8, -9, 14, -2, 6, 5, 9, 11, -5, 15, -12, 10, -20, 14], Kit.PAPER_DARK)
			Kit._lines(c, Vector2(-15, -13), 22, 4, 6)
		Style.PROMISE_CARD:
			Kit._card(c, Vector2(48, 32), Color(0.96, 0.95, 0.92))
			Kit._bird(c, Vector2(0, -7), Kit.BRASS_DARK)
			Kit._lines(c, Vector2(-17, 3), 34, 2, 6)
		Style.GARDENERS_NOTE:
			Kit._poly(c, [-18, -20, -14, -24, -9, -20, -4, -24, 1, -20, 6, -24, 11, -20, 18, -24, 18, 24, -18, 24], Color(0.82, 0.8, 0.64))
			Kit._lines(c, Vector2(-13, -12), 26, 6, 6, Color(0.2, 0.42, 0.24))
		_:
			return false
	return true
