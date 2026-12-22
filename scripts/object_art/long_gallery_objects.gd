@tool
class_name LongGalleryObjects
extends RefCounted
## Code-drawn stand-ins for House Four, Chapter Four: The Long Gallery.

const Style := HiddenObjectData.PlaceholderStyle
const Kit := preload("res://scripts/object_art/crane_halt_objects.gd")

const SIZES := {
	Style.BARE_FOOTPRINT: Vector2(48, 22), Style.SPENT_MATCH: Vector2(34, 12), Style.PRISED_NAMEPLATE: Vector2(50, 18),
	Style.GUIDEBOOK: Vector2(40, 30), Style.CRANE_FEATHER: Vector2(54, 16), Style.OPERA_GLASSES: Vector2(42, 30),
	Style.WREATH_RIBBON: Vector2(56, 36), Style.MARBLE_HAND: Vector2(48, 28), Style.BLACK_ARMBAND: Vector2(44, 26),
	Style.PIANO_KEY: Vector2(48, 14), Style.LOT_LABEL: Vector2(46, 28), Style.PICTURE_POLE: Vector2(18, 124),
	Style.MILL_CUTTING: Vector2(42, 48), Style.DISPLAY_KEY: Vector2(40, 22), Style.GLAZIERS_KNIFE: Vector2(44, 18),
	Style.EASTER_POSTCARD: Vector2(46, 30), Style.CURIO_KEY: Vector2(44, 20), Style.SHEET_MUSIC: Vector2(44, 40),
	Style.THANKS_LETTER: Vector2(40, 34), Style.RELIEF_SLIP: Vector2(44, 26), Style.DOOR_PHOTOGRAPH: Vector2(44, 52),
	Style.JURY_LIST: Vector2(36, 50), Style.SILVER_AXE: Vector2(44, 44), Style.TAPE_REEL: Vector2(42, 42),
	Style.DARK_LANTERN: Vector2(34, 54), Style.BUILDERS_DRAWING: Vector2(60, 38), Style.INQUEST_REPORT: Vector2(38, 46),
}


static func get_size(style: int) -> Vector2:
	return SIZES.get(style, Vector2.ZERO)


static func draw(c: CanvasItem, style: int) -> bool:
	var ink := Kit.INK
	match style:
		Style.BARE_FOOTPRINT:
			var dusty := Color(0.72, 0.66, 0.56)
			Kit._blob(c, Vector2(-14, 1), Vector2(9, 7), dusty)
			Kit._poly(c, [-14, -4, 4, -8, 14, -6, 14, 8, 2, 7, -14, 6], dusty)
			for toe in range(5):
				c.draw_circle(Vector2(20 - absf(toe - 1) * 1.2, -8 + toe * 4), 3.2 - toe * 0.3, dusty)
		Style.SPENT_MATCH:
			c.draw_line(Vector2(-16, 3), Vector2(6, -1), Color(0.85, 0.72, 0.5), 3.5)
			c.draw_polyline(PackedVector2Array([Vector2(6, -1), Vector2(12, -3), Vector2(15, 1)]), Color(0.05, 0.04, 0.04), 3.5)
			c.draw_circle(Vector2(15, 1), 3, Color(0.95, 0.4, 0.15))
		Style.PRISED_NAMEPLATE:
			Kit._poly(c, [-25, -7, -20, -9, 21, -7, 25, -10, 25, 8, 20, 7, -21, 9, -25, 6], Kit.BRASS)
			Kit._centered(c, "EDITH", 5, 11, ink)
		Style.GUIDEBOOK:
			Kit._card(c, Vector2(40, 30), Color(0.3, 0.42, 0.4))
			c.draw_rect(Rect2(-14, -10, 28, 12), Kit.PAPER)
			Kit._bird(c, Vector2(0, -4), ink)
			Kit._lines(c, Vector2(-12, 7), 24, 2, 4, Kit.PAPER)
		Style.CRANE_FEATHER:
			Kit._poly(c, [-20, 0, -8, -7, 16, -6, 27, 0, 14, 6, -8, 6], Color(0.66, 0.69, 0.73))
			c.draw_line(Vector2(-27, 1), Vector2(24, 0), Color(0.9, 0.9, 0.88), 1.8)
			for i in range(5):
				c.draw_line(Vector2(-12 + i * 7, 0), Vector2(-8 + i * 7, 5), Color(0.38, 0.4, 0.45), 1.2)
		Style.OPERA_GLASSES:
			for side: float in [-1, 1]:
				Kit._poly(c, [side * 5, -12, side * 15, -12, side * 19, 11, side * 3, 11], Color(0.9, 0.88, 0.86))
				c.draw_rect(Rect2(side * 10 - 6, -15, 12, 5), Kit.BRASS)
				Kit._blob(c, Vector2(side * 11, 11), Vector2(8, 3), Kit.BRASS_DARK)
			c.draw_rect(Rect2(-5, -4, 10, 5), Kit.BRASS)
		Style.WREATH_RIBBON:
			var band := Color(0.14, 0.12, 0.16)
			for side: float in [-1, 1]:
				Kit._poly(c, [0, -6, side * 22, -17, side * 24, 1], band.lightened(0.12))
				Kit._poly(c, [side * 2, -4, side * 10, -2, side * 24, 16, side * 13, 15], band)
				c.draw_line(Vector2(side * 7, 1), Vector2(side * 16, 13), Kit.STEEL, 1.8)
			c.draw_circle(Vector2(0, -6), 5.5, band.lightened(0.25))
		Style.MARBLE_HAND:
			var stone := Color(0.84, 0.84, 0.83)
			c.draw_rect(Rect2(-24, -7, 14, 14), stone.darkened(0.15))
			c.draw_rect(Rect2(-12, -9, 20, 18), stone)
			c.draw_line(Vector2(6, -6), Vector2(23, -6), stone, 5.5)
			for finger in range(3):
				c.draw_circle(Vector2(8, 0 + finger * 4), 3.6, stone.darkened(0.08 * finger))
			c.draw_line(Vector2(-6, -8), Vector2(4, -13), stone.darkened(0.1), 5.0)
		Style.BLACK_ARMBAND:
			c.draw_rect(Rect2(-20, -11, 40, 22), Color(0.1, 0.09, 0.12))
			Kit._blob(c, Vector2(0, -11), Vector2(20, 4), Color(0.25, 0.23, 0.28))
			for stitch in range(7):
				c.draw_line(Vector2(-14 + stitch * 4.6, 1), Vector2(-12 + stitch * 4.6, 6), Kit.PAPER, 1.6)
		Style.PIANO_KEY:
			c.draw_rect(Rect2(-24, -6, 44, 12), Color(0.93, 0.91, 0.84))
			c.draw_line(Vector2(-24, 5), Vector2(20, 5), Kit.PAPER_DARK, 2.0)
			Kit._poly(c, [20, -6, 24, -2, 20, 1, 23, 6, 14, 6, 14, -6], Kit.WOOD)
		Style.LOT_LABEL:
			Kit._poly(c, [-23, 0, -14, -13, 22, -13, 22, 13, -14, 13], Color(0.86, 0.79, 0.62))
			c.draw_circle(Vector2(-14, 0), 2.8, ink)
			Kit._centered(c, "14", 6, 16, Kit.RED, 5)
		Style.PICTURE_POLE:
			c.draw_line(Vector2(0, -46), Vector2(0, 62), Color(0.78, 0.6, 0.38), 7.0)
			c.draw_line(Vector2(0, -60), Vector2(0, -44), Kit.BRASS, 8.0)
			c.draw_arc(Vector2(4, -56), 5, PI, TAU + 0.8, 14, Kit.BRASS, 4.0)
		Style.MILL_CUTTING:
			Kit._poly(c, [-21, -23, 19, -24, 21, 4, 17, 23, -19, 22, -20, 2], Color(0.8, 0.75, 0.62))
			c.draw_rect(Rect2(-17, -19, 33, 6), ink)
			c.draw_rect(Rect2(-17, -10, 18, 14), Color(0.42, 0.38, 0.33))
			Kit._poly(c, [-13, 2, -9, -8, -6, -1, -3, -6, 0, 2], Color(0.75, 0.7, 0.58))
			Kit._lines(c, Vector2(4, -8), 12, 3, 5)
			Kit._lines(c, Vector2(-16, 9), 30, 3, 4)
		Style.DISPLAY_KEY:
			Kit._key(c, 19, Kit.BRASS, Kit.BRASS_DARK)
			Kit._poly(c, [-15, 3, -5, 7, -9, 12, -20, 9], Color(0.4, 0.12, 0.35))
		Style.GLAZIERS_KNIFE:
			c.draw_rect(Rect2(-22, -4, 24, 9), Kit.WOOD.lightened(0.15))
			Kit._poly(c, [2, -4, 17, -6, 22, 5, 15, 2, 2, 4], Kit.STEEL)
		Style.EASTER_POSTCARD:
			Kit._card(c, Vector2(46, 30), Color(0.72, 0.85, 0.75))
			c.draw_circle(Vector2(-3, 3), 9, Color(0.96, 0.82, 0.3))
			c.draw_circle(Vector2(4, -5), 6, Color(0.96, 0.82, 0.3))
			Kit._poly(c, [9, -6, 15, -4, 9, -2], Color(0.9, 0.5, 0.2))
			c.draw_circle(Vector2(5, -6), 1.2, ink)
			c.draw_line(Vector2(-17, 12), Vector2(17, 12), Color(0.35, 0.55, 0.35), 2.0)
		Style.CURIO_KEY:
			var black := Color(0.2, 0.19, 0.22)
			c.draw_rect(Rect2(-21, -8, 16, 16), black, false, 4.0)
			c.draw_line(Vector2(-5, 0), Vector2(21, 0), black, 4.5)
			c.draw_rect(Rect2(14, 0, 6, 9), black)
			c.draw_line(Vector2(-4, -2), Vector2(18, -2), Kit.STEEL, 1.0)
		Style.SHEET_MUSIC:
			Kit._card(c, Vector2(44, 40), Kit.PAPER)
			for stave in range(3):
				for line in range(4):
					c.draw_line(Vector2(-18, -15 + stave * 12 + line * 2.2), Vector2(18, -15 + stave * 12 + line * 2.2), Kit.PAPER_DARK, 0.8)
				for note in range(4):
					var at := Vector2(-13 + note * 9, -9 + stave * 12 - (note * 2 + stave) % 5)
					c.draw_circle(at, 2.2, ink)
					c.draw_line(at + Vector2(2, 0), at + Vector2(2, -7), ink, 1.1)
		Style.THANKS_LETTER:
			Kit._card(c, Vector2(40, 34), Color(0.82, 0.86, 0.9))
			Kit._lines(c, Vector2(-15, -11), 30, 5, 5, Color(0.2, 0.28, 0.5))
			c.draw_line(Vector2(0, -17), Vector2(0, 17), Color(0.6, 0.65, 0.7), 1.0)
		Style.RELIEF_SLIP:
			Kit._card(c, Vector2(44, 26), Color(0.8, 0.86, 0.76))
			Kit._lines(c, Vector2(-18, -7), 22, 3, 5)
			c.draw_arc(Vector2(12, 3), 7, 0, TAU, 20, Kit.RED, 2.0, true)
			c.draw_line(Vector2(7, 6), Vector2(17, 0), Kit.RED, 2.0)
		Style.DOOR_PHOTOGRAPH:
			Kit._card(c, Vector2(44, 52), Color(0.86, 0.84, 0.78))
			c.draw_rect(Rect2(-18, -22, 36, 38), Color(0.36, 0.34, 0.33))
			c.draw_rect(Rect2(-10, -19, 20, 35), Color(0.1, 0.09, 0.09))
			for link in range(6):
				c.draw_arc(Vector2(-11 + link * 4.4, -2 + link % 2 * 2), 2.8, 0, TAU, 10, Color(0.78, 0.78, 0.76), 1.4)
			c.draw_rect(Rect2(-14, 18, 28, 5), Kit.RED)
		Style.JURY_LIST:
			Kit._card(c, Vector2(36, 50), Kit.PAPER)
			for row in range(12):
				c.draw_line(Vector2(-11, -20 + row * 3.6), Vector2(4 + row * 5 % 9, -20 + row * 3.6), ink, 1.2)
				if row not in [2, 6, 9]:
					c.draw_circle(Vector2(-14.5, -20 + row * 3.6), 1.1, Kit.RED)
		Style.SILVER_AXE:
			c.draw_line(Vector2(-14, 14), Vector2(10, -16), Color(0.45, 0.3, 0.2), 4.5)
			Kit._poly(c, [2, -14, 10, -21, 21, -8, 18, 1, 9, -4], Color(0.84, 0.87, 0.9))
			c.draw_line(Vector2(20, -8), Vector2(18, 0), Color.WHITE, 1.6)
			c.draw_rect(Rect2(-20, 15, 40, 6), Color(0.12, 0.1, 0.1))
			c.draw_rect(Rect2(-9, 16.5, 18, 3), Kit.BRASS)
		Style.TAPE_REEL:
			c.draw_circle(Vector2.ZERO, 20, Kit.STEEL)
			c.draw_circle(Vector2.ZERO, 17, Color(0.32, 0.18, 0.12))
			for spoke in range(3):
				c.draw_circle(Vector2.from_angle(TAU * spoke / 3) * 10, 5, Kit.STEEL_DARK)
			c.draw_circle(Vector2.ZERO, 4, Kit.PAPER)
			c.draw_polyline(PackedVector2Array([Vector2(15, 11), Vector2(20, 18), Vector2(13, 21)]), Color(0.32, 0.18, 0.12), 2.5)
		Style.DARK_LANTERN:
			c.draw_arc(Vector2(0, -19), 7, PI, TAU, 14, Kit.STEEL_DARK, 3.0)
			Kit._poly(c, [-9, -13, 0, -21, 9, -13], Color(0.2, 0.2, 0.23))
			c.draw_rect(Rect2(-13, -13, 26, 36), Color(0.16, 0.16, 0.19))
			c.draw_circle(Vector2(0, 3), 8.5, Kit.BRASS_DARK)
			c.draw_circle(Vector2(0, 3), 6, Color(0.55, 0.62, 0.6))
			c.draw_rect(Rect2(-16, 22, 32, 4), Kit.STEEL_DARK)
		Style.BUILDERS_DRAWING:
			c.draw_rect(Rect2(-26, -16, 52, 32), Color(0.2, 0.34, 0.52))
			for x: float in [-28, 28]:
				Kit._blob(c, Vector2(x, 0), Vector2(3, 18), Color(0.3, 0.46, 0.64))
			var white := Color(0.85, 0.91, 0.96)
			c.draw_rect(Rect2(-19, -10, 38, 20), white, false, 1.4)
			c.draw_arc(Vector2(-3, 10), 9, PI, PI * 1.5, 10, white, 1.4)
			c.draw_line(Vector2(-3, 10), Vector2(-3, 1), white, 1.4)
			c.draw_arc(Vector2(3, 10), 9, -PI / 2, 0, 10, white, 1.4)
		Style.INQUEST_REPORT:
			for page in range(3):
				c.draw_rect(Rect2(-19 + page * 2, -23 + page * 2, 34, 42), Kit.PAPER.darkened(0.16 - page * 0.08))
			c.draw_line(Vector2(-10, -13), Vector2(14, -13), ink, 2.6)
			Kit._lines(c, Vector2(-10, -6), 23, 4, 5)
			c.draw_circle(Vector2(10, 16), 6, Kit.RED)
			c.draw_circle(Vector2(10, 16), 3, Kit.RED.lightened(0.25))
		_:
			return false
	return true
