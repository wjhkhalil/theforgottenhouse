@tool
class_name CraneHaltObjects
extends RefCounted
## Code-drawn stand-ins for the objects of House Four, Chapter One: Crane Halt.

const Style := HiddenObjectData.PlaceholderStyle

const BRASS := Color(0.8, 0.62, 0.3)
const BRASS_DARK := Color(0.5, 0.37, 0.16)
const STEEL := Color(0.62, 0.64, 0.68)
const STEEL_DARK := Color(0.36, 0.38, 0.42)
const PAPER := Color(0.88, 0.83, 0.7)
const PAPER_DARK := Color(0.68, 0.61, 0.47)
const INK := Color(0.16, 0.14, 0.2)
const RED := Color(0.62, 0.14, 0.12)
const WOOD := Color(0.42, 0.28, 0.17)

const SIZES := {
	Style.SPECIAL_TRAIN_PASS: Vector2(44, 26),
	Style.PLAQUE_RUBBING: Vector2(38, 32),
	Style.ARRIVALS_SLATE: Vector2(38, 46),
	Style.GAS_LAMP_KEY: Vector2(24, 48),
	Style.TYRE_CAST: Vector2(56, 22),
	Style.KID_GLOVE: Vector2(42, 24),
	Style.BOOKING_OFFICE_KEY: Vector2(44, 20),
	Style.WATCH_CHAIN: Vector2(42, 30),
	Style.MILL_BADGE: Vector2(34, 34),
	Style.BALE_HOOK: Vector2(38, 42),
	Style.COFFIN_PLATE: Vector2(44, 28),
	Style.MAIL_SACK_TAG: Vector2(44, 28),
	Style.FOLDED_BLANKETS: Vector2(62, 34),
	Style.WICK_BOX: Vector2(42, 28),
	Style.SIGNAL_CARD: Vector2(34, 44),
	Style.SIGNAL_BOX_KEY: Vector2(48, 20),
	Style.MILK_TICKET: Vector2(34, 28),
	Style.THERMOS_FLASK: Vector2(22, 52),
	Style.TICKET_STUBS: Vector2(54, 20),
	Style.STATIONMASTERS_LOG: Vector2(52, 36),
	Style.CAGE_KEY: Vector2(46, 22),
	Style.WEDDING_PHOTOGRAPH: Vector2(32, 44),
	Style.CRANE_CARD: Vector2(42, 26),
	Style.CHILDS_BOOT: Vector2(40, 34),
}


static func get_size(style: int) -> Vector2:
	return SIZES.get(style, Vector2.ZERO)


static func draw(c: CanvasItem, style: int) -> bool:
	match style:
		Style.SPECIAL_TRAIN_PASS:
			_card(c, Vector2(44, 26), Color(0.72, 0.76, 0.62))
			c.draw_rect(Rect2(-19, -10, 38, 5), RED)
			_lines(c, Vector2(-17, 0), 32, 3, 4)
		Style.PLAQUE_RUBBING:
			_card(c, Vector2(38, 32), PAPER)
			c.draw_rect(Rect2(-14, -11, 28, 22), Color(0.35, 0.34, 0.36))
			# No numbers: the picture is also the list icon, and would give the code away.
			_bird(c, Vector2(0, 2), PAPER)
		Style.ARRIVALS_SLATE:
			_card(c, Vector2(38, 46), WOOD)
			c.draw_rect(Rect2(-15, -19, 30, 38), Color(0.13, 0.15, 0.17))
			c.draw_line(Vector2(-11, 1), Vector2(5, 0), Color(0.88, 0.9, 0.86), 2.5)
			_lines(c, Vector2(-11, -12), 22, 2, 5, Color(0.75, 0.78, 0.75))
			c.draw_line(Vector2(-11, 11), Vector2(9, 11), Color(0.75, 0.78, 0.75), 1.2)
		Style.GAS_LAMP_KEY:
			c.draw_line(Vector2(-10, -21), Vector2(10, -21), STEEL_DARK, 5.0)
			c.draw_line(Vector2(0, -21), Vector2(0, 21), STEEL, 4.0)
			c.draw_rect(Rect2(-4, 15, 8, 8), STEEL_DARK)
		Style.TYRE_CAST:
			_blob(c, Vector2.ZERO, Vector2(28, 10), Color(0.4, 0.3, 0.21))
			for i in range(8):
				var x := -21.0 + i * 6.0
				c.draw_polyline(PackedVector2Array([Vector2(x - 3, -6), Vector2(x + 2, 0), Vector2(x - 3, 6)]), Color(0.17, 0.12, 0.09), 2.0)
		Style.KID_GLOVE:
			var leather := Color(0.1, 0.09, 0.12)
			var shine := Color(0.33, 0.32, 0.4)
			_poly(c, [-20, -7, -4, -9, -4, 9, -20, 8], leather)
			for i in range(4):
				c.draw_line(Vector2(-5, -6 + i * 4), Vector2(15 - absf(i - 1.4) * 3, -8 + i * 5), leather, 5.0)
			c.draw_line(Vector2(-8, 5), Vector2(1, 12), leather, 5.0)
			c.draw_line(Vector2(-19, -7), Vector2(-3, -9), shine, 1.5)
			c.draw_line(Vector2(-3, -8), Vector2(13, -9), shine, 1.0)
			c.draw_line(Vector2(-16, -6), Vector2(-16, 7), shine, 1.0)
		Style.BOOKING_OFFICE_KEY:
			_key(c, 20, BRASS, BRASS_DARK)
			c.draw_arc(Vector2(-17, 0), 9, 0.6, 5.4, 16, PAPER_DARK, 1.2, true)
		Style.SIGNAL_BOX_KEY:
			_key(c, 22, STEEL, STEEL_DARK)
			for i in range(6):
				c.draw_circle(Vector2(-14 + i * 6, 4 - (i % 3) * 3), 1.2, Color(0.76, 0.66, 0.42))
		Style.CAGE_KEY:
			_key(c, 20, STEEL, STEEL_DARK)
			c.draw_rect(Rect2(-23, -10, 16, 20), WOOD)
			c.draw_rect(Rect2(-21, -8, 12, 16), WOOD.lightened(0.2), false, 1.0)
		Style.WATCH_CHAIN:
			for i in range(13):
				var t := i / 12.0
				c.draw_arc(Vector2(-18 + t * 32, -10 + sin(t * PI) * 15), 2.6, 0, TAU, 10, BRASS, 1.5, true)
			_bird(c, Vector2(14, 4), BRASS)
		Style.MILL_BADGE:
			c.draw_circle(Vector2.ZERO, 16, STEEL_DARK)
			c.draw_circle(Vector2.ZERO, 14, Color(0.76, 0.72, 0.6))
			c.draw_arc(Vector2.ZERO, 11, 0, TAU, 28, RED, 2.0, true)
			_centered(c, "HALE", 3, 8, INK)
		Style.BALE_HOOK:
			c.draw_line(Vector2(-13, -15), Vector2(13, -15), WOOD.lightened(0.15), 8.0)
			c.draw_line(Vector2(0, -12), Vector2(0, 5), STEEL, 4.0)
			c.draw_arc(Vector2(-7, 6), 7, 0, PI * 1.05, 16, STEEL, 4.0, true)
			c.draw_line(Vector2(-14, 6), Vector2(-15, 0), STEEL, 2.5)
		Style.COFFIN_PLATE:
			_poly(c, [-22, -9, -16, -14, 16, -14, 22, -9, 22, 9, 16, 14, -16, 14, -22, 9], BRASS)
			c.draw_rect(Rect2(-17, -9, 34, 18), Color(0.93, 0.79, 0.47))
			c.draw_line(Vector2(-13, 5), Vector2(1, -6), Color(1, 1, 0.9, 0.6), 2.5)
			for x: float in [-19, 19]:
				c.draw_circle(Vector2(x, 0), 1.6, BRASS_DARK)
		Style.MAIL_SACK_TAG:
			_poly(c, [-22, 0, -13, -11, 21, -11, 21, 11, -13, 11], Color(0.72, 0.62, 0.44))
			c.draw_circle(Vector2(-13, 0), 3, INK)
			_centered(c, "HOUSE", 4, 9, INK, 4)
		Style.FOLDED_BLANKETS:
			for i in range(3):
				var y := 6.0 - i * 10.0
				c.draw_rect(Rect2(-30, y, 60, 10), Color(0.46, 0.48, 0.5).darkened(0.1 * (i % 2)))
				c.draw_line(Vector2(-30, y + 9), Vector2(30, y + 9), Color(0.24, 0.25, 0.28), 1.5)
				c.draw_line(Vector2(-30, y + 3), Vector2(30, y + 3), RED.lightened(0.1), 1.5)
			c.draw_rect(Rect2(-4, -14, 7, 30), PAPER)
		Style.WICK_BOX:
			_card(c, Vector2(42, 28), Color(0.2, 0.32, 0.38))
			c.draw_rect(Rect2(-16, -8, 32, 16), PAPER)
			_centered(c, "WICKS", 4, 9, INK)
		Style.SIGNAL_CARD:
			_card(c, Vector2(34, 44), PAPER)
			c.draw_rect(Rect2(-6, -23, 12, 6), STEEL_DARK)
			c.draw_circle(Vector2(0, -9), 5, Color(0.2, 0.5, 0.3))
			_lines(c, Vector2(-12, 2), 24, 4, 5)
		Style.MILK_TICKET:
			_card(c, Vector2(34, 28), Color(0.74, 0.83, 0.86))
			c.draw_rect(Rect2(-14, -11, 7, 12), Color(0.97, 0.97, 0.94))
			_lines(c, Vector2(-3, -7), 15, 2, 5)
			_lines(c, Vector2(-13, 6), 26, 2, 4)
		Style.THERMOS_FLASK:
			c.draw_rect(Rect2(-10, -14, 20, 39), Color(0.52, 0.13, 0.12))
			for i in range(3):
				c.draw_line(Vector2(-10, -8 + i * 13), Vector2(10, -8 + i * 13), Color(0.16, 0.26, 0.2), 3.0)
				c.draw_line(Vector2(-6 + i * 6, -14), Vector2(-6 + i * 6, 25), Color(0.88, 0.78, 0.42, 0.55), 1.2)
			c.draw_rect(Rect2(-8, -25, 16, 11), STEEL)
			c.draw_rect(Rect2(-8, -25, 4, 11), Color(0.85, 0.87, 0.9))
		Style.TICKET_STUBS:
			for i in range(7):
				c.draw_rect(Rect2(-27 + i * 7.7, -10 + (i % 2), 7, 19), Color(0.8, 0.66, 0.42))
				c.draw_line(Vector2(-25 + i * 7.7, 5), Vector2(-22 + i * 7.7, -5), RED, 1.4)
		Style.STATIONMASTERS_LOG:
			c.draw_rect(Rect2(-26, -17, 52, 34), Color(0.16, 0.22, 0.2))
			c.draw_rect(Rect2(-24, -15, 23, 30), PAPER)
			c.draw_rect(Rect2(1, -15, 23, 30), PAPER.darkened(0.06))
			_lines(c, Vector2(-21, -10), 17, 5, 5)
			_lines(c, Vector2(4, -10), 17, 5, 5)
			_poly(c, [24, -15, 14, -15, 24, -5], PAPER_DARK)
		Style.WEDDING_PHOTOGRAPH:
			_card(c, Vector2(32, 44), Color(0.86, 0.82, 0.74))
			c.draw_rect(Rect2(-13, -19, 29, 33), Color(0.5, 0.44, 0.37))
			c.draw_circle(Vector2(1, -8), 5, Color(0.84, 0.76, 0.65))
			_poly(c, [-8, 14, -6, 0, 8, 0, 10, 14], Color(0.13, 0.12, 0.13))
			c.draw_line(Vector2(1, 0), Vector2(1, 7), Color(0.9, 0.88, 0.82), 3.0)
			c.draw_line(Vector2(9, 3), Vector2(16, 1), Color(0.13, 0.12, 0.13), 4.0)
		Style.CRANE_CARD:
			_card(c, Vector2(42, 26), Color(0.95, 0.92, 0.82))
			_bird(c, Vector2(-11, 0), INK)
			_lines(c, Vector2(0, -3), 16, 2, 6)
		Style.CHILDS_BOOT:
			var brown := Color(0.44, 0.27, 0.16)
			_poly(c, [-13, -16, 2, -16, 4, -1, 16, 3, 19, 11, -13, 11], brown)
			c.draw_rect(Rect2(-14, 10, 34, 5), Color(0.15, 0.1, 0.07))
			c.draw_line(Vector2(-13, -14), Vector2(2, -14), brown.lightened(0.3), 3.0)
			for i in range(3):
				c.draw_line(Vector2(-3, -9 + i * 4), Vector2(5, -7 + i * 4), PAPER_DARK, 1.4)
			c.draw_line(Vector2(5, -7), Vector2(12, -13), PAPER_DARK, 1.2)
		_:
			return false
	return true


static func _card(c: CanvasItem, size: Vector2, color: Color) -> void:
	c.draw_rect(Rect2(-size / 2.0 + Vector2(2, 2), size), Color(0, 0, 0, 0.35))
	c.draw_rect(Rect2(-size / 2.0, size), color)
	c.draw_rect(Rect2(-size / 2.0, size), color.darkened(0.35), false, 1.0)


static func _poly(c: CanvasItem, numbers: Array, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(0, numbers.size(), 2):
		points.append(Vector2(numbers[i], numbers[i + 1]))
	c.draw_colored_polygon(points, color)


static func _blob(c: CanvasItem, at: Vector2, radius: Vector2, color: Color) -> void:
	PlaceholderArt.draw_ellipse(c, at, radius.x, radius.y, color)


static func _lines(c: CanvasItem, at: Vector2, width: float, count: int, gap: float, color: Color = INK) -> void:
	for i in range(count):
		c.draw_line(at + Vector2(0, i * gap), at + Vector2(width * (0.65 if i == count - 1 else 1.0), i * gap), color, 1.0)


static func _centered(c: CanvasItem, text: String, y: float, font_size: int, color: Color, shift: float = 0.0) -> void:
	c.draw_string(ThemeDB.fallback_font, Vector2(-30 + shift, y), text, HORIZONTAL_ALIGNMENT_CENTER, 60, font_size, color)


static func _key(c: CanvasItem, half: float, color: Color, dark: Color) -> void:
	c.draw_line(Vector2(-half + 10, 1), Vector2(half, 1), dark, 5.0)
	c.draw_line(Vector2(-half + 10, 0), Vector2(half, 0), color, 3.5)
	c.draw_arc(Vector2(-half + 6, 0), 6, 0, TAU, 20, color, 3.5, true)
	c.draw_rect(Rect2(half - 5, 0, 4, 8), color)
	c.draw_rect(Rect2(half - 12, 0, 4, 6), color)


## The Crane family's bird, one leg raised.
static func _bird(c: CanvasItem, at: Vector2, color: Color) -> void:
	c.draw_polyline(PackedVector2Array([at + Vector2(-6, -7), at + Vector2(-1, -9), at + Vector2(-1, -1)]), color, 1.8, true)
	_blob(c, at + Vector2(3, 0), Vector2(5, 3), color)
	c.draw_line(at + Vector2(2, 2), at + Vector2(2, 10), color, 1.2)
	c.draw_polyline(PackedVector2Array([at + Vector2(4, 2), at + Vector2(6, 5), at + Vector2(3, 6)]), color, 1.2)
