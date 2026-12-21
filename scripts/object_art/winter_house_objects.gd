@tool
class_name WinterHouseObjects
extends RefCounted
## Placeholder drawings for the hidden objects of the Holiday Special (The Winter House).
## Same rules as placeholder_art.gd: every drawing is centred on (0, 0) and
## fits inside get_size(). PlaceholderArt calls these functions.

const RED := Color(0.76, 0.14, 0.16)
const RED_DARK := Color(0.48, 0.07, 0.1)
const GOLD := Color(0.9, 0.72, 0.34)
const GOLD_DARK := Color(0.58, 0.42, 0.16)
const PAPER := Color(0.95, 0.92, 0.84)
const INK := Color(0.2, 0.17, 0.24)
const IRON := Color(0.42, 0.44, 0.5)
const IRON_DARK := Color(0.2, 0.21, 0.26)
const LEATHER := Color(0.4, 0.22, 0.13)


## Size of the drawing, or Vector2.ZERO if `style` is not one of these objects.
static func get_size(style: int) -> Vector2:
	match style:
		HiddenObjectData.PlaceholderStyle.CRACKED_BAUBLE:
			return Vector2(34, 46)
		HiddenObjectData.PlaceholderStyle.SLEIGH_BELLS:
			return Vector2(66, 34)
		HiddenObjectData.PlaceholderStyle.UNSIGNED_CARD:
			return Vector2(40, 52)
		HiddenObjectData.PlaceholderStyle.CANDY_CANE:
			return Vector2(32, 58)
		HiddenObjectData.PlaceholderStyle.ICE_SKATE:
			return Vector2(54, 56)
		HiddenObjectData.PlaceholderStyle.TIN_SOLDIER:
			return Vector2(26, 62)
		HiddenObjectData.PlaceholderStyle.PARTY_INVITATION:
			return Vector2(58, 40)
		HiddenObjectData.PlaceholderStyle.FRONT_DOOR_KEY:
			return Vector2(62, 34)
		HiddenObjectData.PlaceholderStyle.PAPER_CROWN:
			return Vector2(50, 32)
		HiddenObjectData.PlaceholderStyle.NUTCRACKER:
			return Vector2(30, 66)
		HiddenObjectData.PlaceholderStyle.WISH_LIST:
			return Vector2(42, 52)
		HiddenObjectData.PlaceholderStyle.HOLLIS_PHOTOGRAPH:
			return Vector2(52, 44)
		HiddenObjectData.PlaceholderStyle.GINGERBREAD_MAN:
			return Vector2(40, 52)
		HiddenObjectData.PlaceholderStyle.GLASS_ANGEL:
			return Vector2(44, 50)
		HiddenObjectData.PlaceholderStyle.TOY_CHEST_KEY:
			return Vector2(54, 24)
		HiddenObjectData.PlaceholderStyle.CLOCK_ROOM_KEY:
			return Vector2(64, 30)
		HiddenObjectData.PlaceholderStyle.PARTY_HORN:
			return Vector2(58, 28)
		HiddenObjectData.PlaceholderStyle.CHAMPAGNE_GLASS:
			return Vector2(36, 50)
		HiddenObjectData.PlaceholderStyle.CALENDAR_LEAF:
			return Vector2(44, 50)
		HiddenObjectData.PlaceholderStyle.GUEST_BOOK:
			return Vector2(58, 36)
		HiddenObjectData.PlaceholderStyle.PARTY_MASK:
			return Vector2(56, 30)
		HiddenObjectData.PlaceholderStyle.MINUTE_HAND:
			return Vector2(88, 22)
		HiddenObjectData.PlaceholderStyle.WINDING_KEY:
			return Vector2(50, 40)
		HiddenObjectData.PlaceholderStyle.SECOND_SKATE:
			return Vector2(54, 56)
		HiddenObjectData.PlaceholderStyle.STAR_CUTTER:
			return Vector2(40, 40)
		HiddenObjectData.PlaceholderStyle.CHRISTMAS_PUDDING:
			return Vector2(46, 44)
		HiddenObjectData.PlaceholderStyle.DINNER_MENU:
			return Vector2(36, 48)
		HiddenObjectData.PlaceholderStyle.BROKEN_PLATE:
			return Vector2(52, 32)
		HiddenObjectData.PlaceholderStyle.OVEN_GLOVE:
			return Vector2(36, 48)
		HiddenObjectData.PlaceholderStyle.WISHBONE:
			return Vector2(34, 34)
		HiddenObjectData.PlaceholderStyle.PANTRY_KEY:
			return Vector2(54, 24)
		HiddenObjectData.PlaceholderStyle.BACK_STAIRS_KEY:
			return Vector2(62, 28)
		HiddenObjectData.PlaceholderStyle.PAPER_STAR:
			return Vector2(42, 42)
		HiddenObjectData.PlaceholderStyle.SNOW_GLOBE:
			return Vector2(40, 48)
		HiddenObjectData.PlaceholderStyle.RED_MITTEN:
			return Vector2(36, 44)
		HiddenObjectData.PlaceholderStyle.SCHOOL_LETTER:
			return Vector2(46, 36)
		HiddenObjectData.PlaceholderStyle.ELSIES_DIARY:
			return Vector2(40, 48)
		HiddenObjectData.PlaceholderStyle.SCHOOL_CAP:
			return Vector2(54, 32)
		HiddenObjectData.PlaceholderStyle.DOLLS_HOUSE_KEY:
			return Vector2(44, 22)
		HiddenObjectData.PlaceholderStyle.SECOND_CLOCK_KEY:
			return Vector2(62, 30)
	return Vector2.ZERO


## Draws `style` and returns true, or returns false if it is not one of these objects.
static func draw(c: CanvasItem, style: int) -> bool:
	match style:
		HiddenObjectData.PlaceholderStyle.CRACKED_BAUBLE:
			_draw_bauble(c)
		HiddenObjectData.PlaceholderStyle.SLEIGH_BELLS:
			_draw_bells(c)
		HiddenObjectData.PlaceholderStyle.UNSIGNED_CARD:
			_draw_card(c)
		HiddenObjectData.PlaceholderStyle.CANDY_CANE:
			_draw_candy_cane(c)
		HiddenObjectData.PlaceholderStyle.ICE_SKATE:
			_draw_skate(c)
		HiddenObjectData.PlaceholderStyle.TIN_SOLDIER:
			_draw_soldier(c)
		HiddenObjectData.PlaceholderStyle.PARTY_INVITATION:
			_draw_invitation(c)
		HiddenObjectData.PlaceholderStyle.FRONT_DOOR_KEY:
			_draw_key(c)
		HiddenObjectData.PlaceholderStyle.PAPER_CROWN:
			_draw_paper_crown(c)
		HiddenObjectData.PlaceholderStyle.NUTCRACKER:
			_draw_nutcracker(c)
		HiddenObjectData.PlaceholderStyle.WISH_LIST:
			_draw_wish_list(c)
		HiddenObjectData.PlaceholderStyle.HOLLIS_PHOTOGRAPH:
			_draw_hollis_photograph(c)
		HiddenObjectData.PlaceholderStyle.GINGERBREAD_MAN:
			_draw_gingerbread_man(c)
		HiddenObjectData.PlaceholderStyle.GLASS_ANGEL:
			_draw_glass_angel(c)
		HiddenObjectData.PlaceholderStyle.TOY_CHEST_KEY:
			_draw_toy_chest_key(c)
		HiddenObjectData.PlaceholderStyle.CLOCK_ROOM_KEY:
			_draw_clock_room_key(c)
		HiddenObjectData.PlaceholderStyle.PARTY_HORN:
			_draw_party_horn(c)
		HiddenObjectData.PlaceholderStyle.CHAMPAGNE_GLASS:
			_draw_champagne_glass(c)
		HiddenObjectData.PlaceholderStyle.CALENDAR_LEAF:
			_draw_calendar_leaf(c)
		HiddenObjectData.PlaceholderStyle.GUEST_BOOK:
			_draw_guest_book(c)
		HiddenObjectData.PlaceholderStyle.PARTY_MASK:
			_draw_party_mask(c)
		HiddenObjectData.PlaceholderStyle.MINUTE_HAND:
			_draw_minute_hand(c)
		HiddenObjectData.PlaceholderStyle.WINDING_KEY:
			_draw_winding_key(c)
		HiddenObjectData.PlaceholderStyle.SECOND_SKATE:
			_draw_second_skate(c)
		HiddenObjectData.PlaceholderStyle.STAR_CUTTER:
			_draw_star_cutter(c)
		HiddenObjectData.PlaceholderStyle.CHRISTMAS_PUDDING:
			_draw_christmas_pudding(c)
		HiddenObjectData.PlaceholderStyle.DINNER_MENU:
			_draw_dinner_menu(c)
		HiddenObjectData.PlaceholderStyle.BROKEN_PLATE:
			_draw_broken_plate(c)
		HiddenObjectData.PlaceholderStyle.OVEN_GLOVE:
			_draw_oven_glove(c)
		HiddenObjectData.PlaceholderStyle.WISHBONE:
			_draw_wishbone(c)
		HiddenObjectData.PlaceholderStyle.PANTRY_KEY:
			_draw_pantry_key(c)
		HiddenObjectData.PlaceholderStyle.BACK_STAIRS_KEY:
			_draw_back_stairs_key(c)
		HiddenObjectData.PlaceholderStyle.PAPER_STAR:
			_draw_paper_star(c)
		HiddenObjectData.PlaceholderStyle.SNOW_GLOBE:
			_draw_snow_globe(c)
		HiddenObjectData.PlaceholderStyle.RED_MITTEN:
			_draw_red_mitten(c)
		HiddenObjectData.PlaceholderStyle.SCHOOL_LETTER:
			_draw_school_letter(c)
		HiddenObjectData.PlaceholderStyle.ELSIES_DIARY:
			_draw_elsies_diary(c)
		HiddenObjectData.PlaceholderStyle.SCHOOL_CAP:
			_draw_school_cap(c)
		HiddenObjectData.PlaceholderStyle.DOLLS_HOUSE_KEY:
			_draw_dolls_house_key(c)
		HiddenObjectData.PlaceholderStyle.SECOND_CLOCK_KEY:
			_draw_second_clock_key(c)
		_:
			return false
	return true


static func _draw_bauble(c: CanvasItem) -> void:
	c.draw_arc(Vector2(0, -19), 3.0, 0, TAU, 12, GOLD, 1.5)
	c.draw_rect(Rect2(-5, -16, 10, 6), GOLD)
	c.draw_circle(Vector2(0, 5), 16.0, RED_DARK)
	c.draw_circle(Vector2(-1, 4), 14.0, RED)
	c.draw_line(Vector2(-14, 8), Vector2(14, 8), GOLD, 2.0)
	c.draw_circle(Vector2(-6, -2), 3.5, Color(1, 0.8, 0.78, 0.8))
	c.draw_polyline(PackedVector2Array([Vector2(6, -9), Vector2(2, -2), Vector2(7, 3), Vector2(3, 10), Vector2(6, 17)]),
		Color(0.12, 0.02, 0.04), 1.6)


static func _draw_bells(c: CanvasItem) -> void:
	c.draw_polyline(PackedVector2Array([Vector2(-31, -12), Vector2(-16, -8), Vector2(0, -7), Vector2(16, -8), Vector2(31, -12)]), LEATHER, 6.0)
	for x: float in [-20.0, 0.0, 20.0]:
		var at := Vector2(x, 5)
		c.draw_circle(at, 10.0, GOLD_DARK)
		c.draw_circle(at + Vector2(-1, -1), 8.5, GOLD)
		c.draw_line(at + Vector2(-6, 3), at + Vector2(6, 3), INK, 1.6)
		c.draw_circle(at + Vector2(0, 3), 2.0, INK)
		c.draw_circle(at + Vector2(-3, -4), 2.0, Color(1, 0.95, 0.75))


static func _draw_card(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-18, -24, 38, 50), Color(0, 0, 0, 0.35))
	c.draw_rect(Rect2(-20, -26, 38, 50), PAPER)
	c.draw_rect(Rect2(-17, -23, 32, 44), Color(0.66, 0.16, 0.18), false, 1.5)
	for i in range(3):
		var y := -16.0 + i * 8.0
		var half := 6.0 + i * 3.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(-1, y - 5), Vector2(-1 + half, y + 7), Vector2(-1 - half, y + 7)]), Color(0.16, 0.4, 0.25))
	c.draw_rect(Rect2(-3, 7, 4, 5), LEATHER)
	c.draw_line(Vector2(-12, 17), Vector2(10, 17), INK, 1.0)


static func _draw_candy_cane(c: CanvasItem) -> void:
	var points := PackedVector2Array([Vector2(8, 27)])
	for i in range(13):
		var angle := -i * PI / 12.0
		points.append(Vector2(-1, -15) + Vector2(cos(angle), sin(angle)) * 9.0)
	points.append(Vector2(-10, -8))
	c.draw_polyline(points, Color(0.35, 0.12, 0.14), 9.0)
	c.draw_polyline(points, PAPER, 7.0)
	for i in range(6):
		var y := -11.0 + i * 7.0
		c.draw_line(Vector2(4.5, y + 3), Vector2(11.5, y - 1), RED, 3.0)
	c.draw_line(Vector2(3, -25), Vector2(0, -18), RED, 3.0)
	c.draw_line(Vector2(-12, -18), Vector2(-5, -16), RED, 3.0)


static func _draw_skate(c: CanvasItem) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(-18, -27), Vector2(0, -27), Vector2(3, -5), Vector2(20, 3), Vector2(23, 13), Vector2(-18, 13)]), IRON_DARK)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-16, -25), Vector2(-2, -25), Vector2(1, -3), Vector2(18, 5), Vector2(21, 11), Vector2(-16, 11)]), Color(0.93, 0.93, 0.96))
	for i in range(4):
		c.draw_line(Vector2(-7, -20 + i * 6), Vector2(1 + i * 0.6, -18 + i * 6), RED, 1.6)
	c.draw_line(Vector2(-12, 13), Vector2(-12, 22), IRON, 3.0)
	c.draw_line(Vector2(12, 13), Vector2(12, 22), IRON, 3.0)
	c.draw_polyline(PackedVector2Array([Vector2(-22, 23), Vector2(20, 23), Vector2(25, 18)]), Color(0.78, 0.83, 0.9), 3.5)


static func _draw_soldier(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-11, 27, 22, 4), Color(0.2, 0.36, 0.24))
	c.draw_rect(Rect2(-6, 8, 5, 19), Color(0.16, 0.2, 0.4))
	c.draw_rect(Rect2(1, 8, 5, 19), Color(0.16, 0.2, 0.4))
	c.draw_rect(Rect2(-8, -10, 16, 19), RED)
	c.draw_line(Vector2(-7, -9), Vector2(7, 7), PAPER, 2.0)
	c.draw_line(Vector2(7, -9), Vector2(-7, 7), PAPER, 2.0)
	c.draw_rect(Rect2(-11, -9, 3, 15), RED_DARK)
	c.draw_rect(Rect2(8, -9, 3, 15), RED_DARK)
	c.draw_circle(Vector2(0, -14), 5.0, Color(0.9, 0.7, 0.56))
	c.draw_rect(Rect2(-6, -31, 12, 15), Color(0.1, 0.1, 0.14))
	c.draw_rect(Rect2(-6, -19, 12, 2), GOLD)
	c.draw_line(Vector2(11, 8), Vector2(11, -26), IRON, 2.0)


static func _draw_invitation(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-27, -18, 56, 38), Color(0, 0, 0, 0.3))
	c.draw_rect(Rect2(-29, -20, 56, 38), GOLD)
	c.draw_rect(Rect2(-26, -17, 50, 32), PAPER)
	c.draw_line(Vector2(-14, -9), Vector2(12, -9), RED_DARK, 2.5)
	for i in range(3):
		c.draw_line(Vector2(-19 + i * 3, -2 + i * 5), Vector2(17 - i * 3, -2 + i * 5), INK, 1.0)


static func _draw_key(c: CanvasItem) -> void:
	for layer: Array in [[IRON_DARK, 7.0], [IRON, 4.0]]:
		c.draw_arc(Vector2(-19, 0), 9.0, 0, TAU, 20, layer[0], layer[1])
		c.draw_line(Vector2(-9, 0), Vector2(29, 0), layer[0], layer[1])
		c.draw_line(Vector2(19, 0), Vector2(19, 10), layer[0], layer[1])
		c.draw_line(Vector2(27, 0), Vector2(27, 12), layer[0], layer[1])
	c.draw_colored_polygon(PackedVector2Array([Vector2(-7, 0), Vector2(-15, -14), Vector2(-2, -12)]), RED)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-7, 0), Vector2(6, -13), Vector2(8, -4)]), RED)
	c.draw_line(Vector2(-7, 0), Vector2(-3, 15), RED_DARK, 3.0)
	c.draw_circle(Vector2(-7, 0), 3.0, RED_DARK)


# --- Part Two: The Christmas Parlour ---

static func _draw_paper_crown(c: CanvasItem) -> void:
	var points := PackedVector2Array([Vector2(-23, 14), Vector2(-25, -8), Vector2(-14, 0), Vector2(-10, -15), Vector2(0, -2),
		Vector2(9, -16), Vector2(14, 0), Vector2(24, -9), Vector2(22, 14)])
	c.draw_colored_polygon(points, GOLD)
	points.append(points[0])
	c.draw_polyline(points, GOLD_DARK, 1.5)
	c.draw_line(Vector2(-21, 9), Vector2(21, 9), GOLD_DARK, 2.0)
	c.draw_line(Vector2(12, 1), Vector2(8, 13), INK, 1.5)


static func _draw_nutcracker(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-12, 28, 24, 4), LEATHER)
	c.draw_rect(Rect2(-9, 8, 7, 20), Color(0.12, 0.12, 0.18))
	c.draw_rect(Rect2(2, 8, 7, 20), Color(0.12, 0.12, 0.18))
	c.draw_rect(Rect2(-10, -8, 20, 18), RED)
	c.draw_rect(Rect2(-14, -7, 4, 17), RED_DARK)
	c.draw_line(Vector2(0, -7), Vector2(0, 8), GOLD, 2.0)
	c.draw_rect(Rect2(-8, -21, 16, 14), Color(0.88, 0.69, 0.54))
	c.draw_rect(Rect2(-5, -14, 10, 6), PAPER)
	c.draw_line(Vector2(-5, -11), Vector2(5, -11), INK, 1.2)
	c.draw_rect(Rect2(-5, -8, 10, 6), Color(0.95, 0.95, 0.95))
	c.draw_circle(Vector2(-3, -17), 1.4, INK)
	c.draw_circle(Vector2(3, -17), 1.4, INK)
	c.draw_rect(Rect2(-9, -32, 18, 12), Color(0.1, 0.1, 0.14))
	c.draw_rect(Rect2(-9, -23, 18, 3), GOLD)


static func _draw_wish_list(c: CanvasItem) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(-20, -25), Vector2(20, -25), Vector2(20, 15), Vector2(12, 24), Vector2(5, 16),
		Vector2(-4, 25), Vector2(-12, 17), Vector2(-20, 22)]), Color(0.16, 0.1, 0.08))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-20, -25), Vector2(20, -25), Vector2(20, 9), Vector2(12, 18), Vector2(5, 10),
		Vector2(-4, 19), Vector2(-12, 11), Vector2(-20, 16)]), PAPER)
	for i in range(5):
		c.draw_line(Vector2(-14, -17 + i * 6), Vector2(12 - (i % 3) * 5, -17 + i * 6), INK, 1.2)


static func _draw_hollis_photograph(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-25, -21, 50, 42), IRON)
	c.draw_rect(Rect2(-25, -21, 50, 42), Color(0.8, 0.83, 0.88), false, 2.0)
	c.draw_rect(Rect2(-20, -16, 40, 32), Color(0.55, 0.53, 0.5))
	for person: Array in [[-11.0, -5.0, 0.2], [11.0, -6.0, 0.26]]:
		var at := Vector2(person[0], person[1])
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-4, 4), at + Vector2(4, 4), at + Vector2(8, 20), at + Vector2(-8, 20)]), Color(person[2], person[2], person[2]))
		c.draw_circle(at, 4.5, Color(0.82, 0.8, 0.76))
	c.draw_rect(Rect2(-5, 5, 10, 10), Color(0.85, 0.84, 0.8))
	for i in range(4):
		c.draw_circle(Vector2(-4.5 + i * 3, 2), 4.0, Color(0.82, 0.8, 0.76, 0.35))


static func _draw_gingerbread_man(c: CanvasItem) -> void:
	var dough := Color(0.62, 0.38, 0.2)
	c.draw_line(Vector2(0, 4), Vector2(-9, 20), dough, 10.0)
	c.draw_line(Vector2(0, 4), Vector2(9, 20), dough, 10.0)
	c.draw_line(Vector2(-15, -2), Vector2(15, -2), dough, 9.0)
	c.draw_rect(Rect2(-8, -8, 16, 18), dough)
	c.draw_circle(Vector2(0, -15), 10.0, dough)
	c.draw_circle(Vector2(-4, -17), 1.5, PAPER)
	c.draw_circle(Vector2(4, -17), 1.5, PAPER)
	c.draw_arc(Vector2(0, -14), 5.0, 0.4, PI - 0.4, 8, PAPER, 1.5)
	c.draw_circle(Vector2(0, -4), 1.8, RED)
	c.draw_polyline(PackedVector2Array([Vector2(-9, 5), Vector2(-3, 2), Vector2(2, 6), Vector2(9, 3)]), INK, 1.5)


static func _draw_glass_angel(c: CanvasItem) -> void:
	var glass := Color(0.8, 0.92, 1.0, 0.8)
	var edge := Color(0.95, 0.99, 1.0)
	c.draw_line(Vector2(0, -24), Vector2(0, -16), GOLD, 1.5)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-3, -5), Vector2(-21, -13), Vector2(-17, 4), Vector2(-4, 5)]), glass)
	c.draw_colored_polygon(PackedVector2Array([Vector2(3, -5), Vector2(17, -11), Vector2(13, -5), Vector2(17, 3), Vector2(4, 5)]), glass)
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, -8), Vector2(13, 23), Vector2(-13, 23)]), glass)
	c.draw_polyline(PackedVector2Array([Vector2(0, -8), Vector2(13, 23), Vector2(-13, 23), Vector2(0, -8)]), edge, 1.5)
	c.draw_circle(Vector2(0, -11), 5.0, edge)
	c.draw_arc(Vector2(0, -17), 5.0, 0, TAU, 14, GOLD, 1.4)


static func _draw_toy_chest_key(c: CanvasItem) -> void:
	c.draw_arc(Vector2(-21, 0), 4.5, 0, TAU, 14, Color(0.3, 0.48, 0.34), 2.5)
	c.draw_arc(Vector2(-10, 0), 6.0, 0, TAU, 16, GOLD, 3.0)
	c.draw_line(Vector2(-4, 0), Vector2(24, 0), GOLD, 3.5)
	c.draw_line(Vector2(17, 0), Vector2(17, 8), GOLD, 3.0)
	c.draw_line(Vector2(23, 0), Vector2(23, 9), GOLD, 3.0)


static func _draw_clock_room_key(c: CanvasItem) -> void:
	c.draw_line(Vector2(-6, 0), Vector2(30, 0), GOLD_DARK, 6.0)
	c.draw_line(Vector2(-6, -1), Vector2(30, -1), GOLD, 3.0)
	c.draw_line(Vector2(20, 0), Vector2(20, 11), GOLD, 4.0)
	c.draw_line(Vector2(28, 0), Vector2(28, 13), GOLD, 4.0)
	c.draw_circle(Vector2(-18, 0), 13.5, GOLD_DARK)
	c.draw_circle(Vector2(-18, 0), 11.0, PAPER)
	# One minute to midnight
	c.draw_line(Vector2(-18, 0), Vector2(-18.6, -6), INK, 2.0)
	c.draw_line(Vector2(-18, 0), Vector2(-19.2, -9), INK, 1.4)


# --- Part Five: The New Year Clock Room ---

static func _draw_party_horn(c: CanvasItem) -> void:
	var blue := Color(0.3, 0.42, 0.66)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-28, -3), Vector2(6, -8), Vector2(6, 8), Vector2(-28, 3)]), blue)
	for i in range(4):
		c.draw_line(Vector2(-20 + i * 8, -4 - i), Vector2(-17 + i * 8, 4 + i), PAPER, 3.0)
	c.draw_arc(Vector2(15, -2), 9.0, 0.4, TAU + 0.2, 22, PAPER, 5.0)
	c.draw_arc(Vector2(15, -2), 9.0, 0.4, TAU + 0.2, 22, blue, 2.0)
	c.draw_arc(Vector2(15, -2), 4.0, 0, TAU, 14, blue, 2.0)


static func _draw_champagne_glass(c: CanvasItem) -> void:
	var glass := Color(0.86, 0.93, 1.0, 0.75)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-16, -16), Vector2(16, -16), Vector2(9, -5), Vector2(0, -2), Vector2(-9, -5)]), Color(0.9, 0.74, 0.36, 0.9))
	c.draw_polyline(PackedVector2Array([Vector2(-17, -23), Vector2(-15, -13), Vector2(-8, -4), Vector2(0, -1), Vector2(8, -4), Vector2(15, -13), Vector2(17, -23)]), glass, 2.0)
	c.draw_line(Vector2(-17, -23), Vector2(17, -23), glass, 1.5)
	c.draw_line(Vector2(0, -1), Vector2(0, 21), glass, 3.0)
	c.draw_line(Vector2(-11, 23), Vector2(11, 23), glass, 3.0)
	c.draw_line(Vector2(6, -23), Vector2(13, -22), RED, 2.5)
	for bubble: Vector2 in [Vector2(-6, -12), Vector2(2, -9), Vector2(7, -13), Vector2(-1, -14)]:
		c.draw_circle(bubble, 1.4, PAPER)


static func _draw_calendar_leaf(c: CanvasItem) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(-21, -20), Vector2(-13, -24), Vector2(-6, -19), Vector2(3, -24), Vector2(11, -20),
		Vector2(20, -24), Vector2(21, 24), Vector2(-21, 24)]), PAPER)
	c.draw_rect(Rect2(-21, -17, 42, 8), RED)
	var font := ThemeDB.fallback_font
	c.draw_string(font, Vector2(-20, 11), "31", HORIZONTAL_ALIGNMENT_CENTER, 40, 20, INK)
	c.draw_string(font, Vector2(-20, 22), "1958", HORIZONTAL_ALIGNMENT_CENTER, 40, 9, INK)


static func _draw_guest_book(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-28, -10, 56, 27), RED_DARK)
	c.draw_rect(Rect2(-26, 4, 53, 10), PAPER)
	for i in range(3):
		c.draw_line(Vector2(-26, 6 + i * 3), Vector2(27, 6 + i * 3), Color(0.6, 0.56, 0.48), 0.8)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-22, -17), Vector2(26, -17), Vector2(28, 4), Vector2(-28, 4)]), RED)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-22, -17), Vector2(-14, -17), Vector2(-24, -8)]), GOLD)
	c.draw_colored_polygon(PackedVector2Array([Vector2(26, -17), Vector2(18, -17), Vector2(27, -8)]), GOLD)
	c.draw_line(Vector2(6, 4), Vector2(8, 17), INK, 3.0)


static func _draw_party_mask(c: CanvasItem) -> void:
	var dark := Color(0.1, 0.09, 0.13)
	var points := PackedVector2Array([Vector2(-26, -12), Vector2(-10, -11), Vector2(0, -6), Vector2(10, -11), Vector2(26, -12),
		Vector2(22, 6), Vector2(11, 12), Vector2(0, 4), Vector2(-11, 12), Vector2(-22, 6)])
	c.draw_colored_polygon(points, dark)
	points.append(points[0])
	c.draw_polyline(points, GOLD, 2.0)
	for x: float in [-12.0, 12.0]:
		PlaceholderArt.draw_ellipse(c, Vector2(x, 0), 7.0, 4.0, PAPER)
	c.draw_circle(Vector2(0, -6), 2.5, RED)


static func _draw_minute_hand(c: CanvasItem) -> void:
	c.draw_line(Vector2(-28, 0), Vector2(28, 0), IRON_DARK, 8.0)
	c.draw_line(Vector2(-28, -1), Vector2(28, -1), IRON, 4.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(24, -9), Vector2(43, 0), Vector2(24, 9)]), IRON)
	c.draw_arc(Vector2(-34, 0), 7.0, 0, TAU, 18, IRON_DARK, 6.0)
	c.draw_arc(Vector2(-34, 0), 7.0, 0, TAU, 18, IRON, 3.0)
	c.draw_arc(Vector2(2, 0), 7.0, 0, TAU, 18, IRON, 3.0)


static func _draw_winding_key(c: CanvasItem) -> void:
	for x: float in [-12.0, 12.0]:
		PlaceholderArt.draw_ellipse(c, Vector2(x, -8), 12.0, 10.0, GOLD_DARK)
		PlaceholderArt.draw_ellipse(c, Vector2(x, -9), 10.0, 8.0, GOLD)
		c.draw_circle(Vector2(x, -9), 3.5, INK)
	c.draw_rect(Rect2(-4, -6, 8, 25), GOLD_DARK)
	c.draw_rect(Rect2(-3, -6, 4, 25), GOLD)


static func _draw_second_skate(c: CanvasItem) -> void:
	_draw_skate(c)
	for drop: Vector2 in [Vector2(-18, 21), Vector2(-4, 22), Vector2(10, 21)]:
		c.draw_circle(drop, 3.0, Color(0.92, 0.96, 1.0))


## A closed five-pointed star.
static func _star(outer: float, inner: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(11):
		points.append(Vector2.from_angle(-PI / 2 + i * PI / 5) * (outer if i % 2 == 0 else inner))
	return points


## The same star without the repeated last point, for filling.
static func _star_fill(outer: float, inner: float) -> PackedVector2Array:
	return _star(outer, inner).slice(0, 10)


# --- Part Three: The Christmas Kitchen ---


static func _draw_star_cutter(c: CanvasItem) -> void:
	c.draw_polyline(_star(17.0, 8.0), IRON.lightened(0.35), 3.5)


static func _draw_christmas_pudding(c: CanvasItem) -> void:
	c.draw_circle(Vector2(0, 5), 16.0, Color(0.23, 0.13, 0.1))
	PlaceholderArt.draw_ellipse(c, Vector2(0, -6), 12.0, 6.0, PAPER)
	c.draw_circle(Vector2(0, -15), 3.5, RED)
	PlaceholderArt.draw_ellipse(c, Vector2(-8, -15), 6.0, 3.0, Color(0.2, 0.42, 0.25))
	PlaceholderArt.draw_ellipse(c, Vector2(8, -15), 6.0, 3.0, Color(0.2, 0.42, 0.25))


static func _draw_dinner_menu(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-16, -22, 32, 44), PAPER)
	c.draw_rect(Rect2(-13, -19, 26, 38), GOLD_DARK, false, 1.2)
	for y in range(-12, 17, 5):
		c.draw_line(Vector2(-9, y), Vector2(9, y), INK, 1.2)


static func _draw_broken_plate(c: CanvasItem) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(-24, -4), Vector2(-12, -12), Vector2(-4, -5), Vector2(4, -13), Vector2(14, -7), Vector2(24, -8), Vector2(17, 8), Vector2(0, 14), Vector2(-17, 9)]), Color(0.86, 0.88, 0.92))
	c.draw_polyline(PackedVector2Array([Vector2(-20, 3), Vector2(-12, 8), Vector2(0, 10), Vector2(13, 6), Vector2(19, -2)]), Color(0.2, 0.34, 0.62), 2.5)


static func _draw_oven_glove(c: CanvasItem) -> void:
	c.draw_circle(Vector2(-2, -8), 13.0, RED_DARK)
	c.draw_rect(Rect2(-15, -8, 26, 22), RED_DARK)
	PlaceholderArt.draw_ellipse(c, Vector2(12, 0), 5.0, 9.0, RED_DARK)
	c.draw_rect(Rect2(-16, 12, 28, 9), PAPER)
	c.draw_circle(Vector2(13, -5), 3.0, INK)


static func _draw_wishbone(c: CanvasItem) -> void:
	var bone := Color(0.88, 0.82, 0.68)
	c.draw_polyline(PackedVector2Array([Vector2(-13, 14), Vector2(-9, 0), Vector2(0, -10), Vector2(9, 0), Vector2(13, 14)]), bone, 4.0)
	c.draw_circle(Vector2(0, -12), 4.0, bone)


static func _draw_pantry_key(c: CanvasItem) -> void:
	c.draw_arc(Vector2(-16, 0), 7.0, 0, TAU, 18, IRON, 3.5)
	c.draw_line(Vector2(-9, 0), Vector2(24, 0), IRON, 4.0)
	c.draw_line(Vector2(16, 0), Vector2(16, 9), IRON, 3.5)
	c.draw_line(Vector2(23, 0), Vector2(23, 10), IRON, 3.5)


static func _draw_back_stairs_key(c: CanvasItem) -> void:
	c.draw_arc(Vector2(-20, 0), 8.0, 0, TAU, 18, GOLD_DARK, 4.0)
	c.draw_line(Vector2(-12, 0), Vector2(28, 0), GOLD_DARK, 4.5)
	c.draw_line(Vector2(26, 0), Vector2(26, 11), GOLD_DARK, 4.0)
	c.draw_line(Vector2(18, 0), Vector2(18, 8), GOLD_DARK, 4.0)
	c.draw_rect(Rect2(-12, 4, 16, 9), PAPER)


# --- Part Four: Elsie's Bedroom ---


static func _draw_paper_star(c: CanvasItem) -> void:
	c.draw_colored_polygon(_star_fill(19.0, 8.5), GOLD)
	for i in range(5):
		c.draw_line(Vector2.ZERO, Vector2.from_angle(-PI / 2 + i * TAU / 5) * 19.0, GOLD_DARK, 1.2)


static func _draw_snow_globe(c: CanvasItem) -> void:
	c.draw_circle(Vector2(0, -5), 17.0, Color(0.6, 0.74, 0.9, 0.75))
	c.draw_rect(Rect2(-7, -4, 14, 10), RED_DARK)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-9, -4), Vector2(0, -12), Vector2(9, -4)]), PAPER)
	c.draw_rect(Rect2(-14, 11, 28, 10), LEATHER)


static func _draw_red_mitten(c: CanvasItem) -> void:
	c.draw_circle(Vector2(-2, -7), 11.0, RED)
	c.draw_rect(Rect2(-13, -7, 22, 17), RED)
	PlaceholderArt.draw_ellipse(c, Vector2(11, 1), 4.5, 8.0, RED)
	c.draw_rect(Rect2(-14, 10, 24, 9), PAPER)


static func _draw_school_letter(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-21, -16, 42, 32), PAPER)
	c.draw_circle(Vector2(0, -9), 4.0, INK)
	for y in [0, 5, 10]:
		c.draw_line(Vector2(-15, y), Vector2(15, y), Color(INK, 0.7), 1.2)


static func _draw_elsies_diary(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-17, -21, 34, 42), Color(0.13, 0.2, 0.4))
	c.draw_rect(Rect2(13, -19, 4, 38), PAPER)
	c.draw_colored_polygon(_star_fill(9.0, 4.0), GOLD)


static func _draw_school_cap(c: CanvasItem) -> void:
	PlaceholderArt.draw_ellipse(c, Vector2(0, 8), 25.0, 7.0, IRON)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-15, 7), Vector2(-12, -10), Vector2(0, -14), Vector2(12, -10), Vector2(15, 7)]), IRON.lightened(0.12))
	c.draw_line(Vector2(-14, 3), Vector2(14, 3), RED_DARK, 4.0)


static func _draw_dolls_house_key(c: CanvasItem) -> void:
	c.draw_arc(Vector2(-13, 0), 5.5, 0, TAU, 16, Color(0.8, 0.83, 0.9), 2.5)
	c.draw_line(Vector2(-7, 0), Vector2(19, 0), Color(0.8, 0.83, 0.9), 3.0)
	c.draw_line(Vector2(18, 0), Vector2(18, 7), Color(0.8, 0.83, 0.9), 2.5)


static func _draw_second_clock_key(c: CanvasItem) -> void:
	c.draw_arc(Vector2(-18, 0), 10.0, 0.7, TAU - 0.7, 22, GOLD, 5.0)
	c.draw_line(Vector2(-28, 0), Vector2(28, 0), GOLD_DARK, 4.5)
	c.draw_line(Vector2(20, 0), Vector2(20, 10), GOLD, 4.0)
	c.draw_line(Vector2(27, 0), Vector2(27, 12), GOLD, 4.0)
