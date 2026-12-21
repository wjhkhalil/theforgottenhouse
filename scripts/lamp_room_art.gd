@tool
class_name LampRoomArt
extends RoomArt























@export var window_mask: Texture2D

const SILL_Y: = 352.0
const FLOOR_Y: = 505.0
const TRANSOM_Y: = 200.0
const HORIZON_Y: = 250.0
const MULLION_SPACING: = 180.0

const BROKEN_PANE: = Rect2(14, 62, 150, 134)
const LENS_CENTER: = Vector2(600, 246)
const LENS_HALF_WIDTH: = 122.0
const LENS_TOP: = 112.0
const LENS_BOTTOM: = 380.0
const DESK_TOP: = Rect2(96, 455, 320, 16)
const BELL_POS: = Vector2(912, 262)
const BOARD_RECT: = Rect2(752, 368, 116, 62)
const IRON_GREEN: = Color(0.16, 0.24, 0.22)
const IRON_GREEN_LIGHT: = Color(0.27, 0.38, 0.35)
const BRASS: = Color(0.8, 0.62, 0.3)
const BRASS_DARK: = Color(0.5, 0.37, 0.17)
const AMBER: = Color(1.0, 0.78, 0.4)
const WALL: = Color(0.78, 0.74, 0.64)
const WALL_DARK: = Color(0.58, 0.54, 0.46)
const WOOD: = Color(0.42, 0.28, 0.17)
const WOOD_DARK: = Color(0.24, 0.16, 0.1)


const PAINTED_LENS_X: = 645.0
const PAINTED_LENS_TOP: = 34.0
const PAINTED_LENS_SHOULDER: = 160.0
const PAINTED_LENS_BOTTOM: = 342.0
const PAINTED_LENS_TOP_HALF: = 56.0
const PAINTED_LENS_HALF: = 110.0

const PAINTED_LAMP: = Vector2(645, 232)

const TURN_SPEED: = 0.35
const STORM_SHADER: = "shader_type canvas_item;\nrender_mode blend_add;\nuniform sampler2D mask;\nuniform vec2 room_size = vec2(1280.0, 720.0);\nvarying vec2 room;\nvoid vertex() {\n\troom = VERTEX;\n}\nvoid fragment() {\n\tCOLOR.a *= texture(mask, room / room_size).a;\n}"










const SKY_TOP: = Color(0.1, 0.12, 0.18)
const SKY_LOW: = Color(0.24, 0.28, 0.34)


var _time: float = 0.0

var _light_layer: Node2D
var _storm_layer: Node2D


func _ready() -> void :
	if Engine.is_editor_hint() or layer != Layer.BACKGROUND or replacement_texture == null:
		return

	_light_layer = Node2D.new()
	_light_layer.name = "LensLight"
	var add: = CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light_layer.material = add
	add_child(_light_layer)
	_light_layer.draw.connect(_draw_painted_lens_light)
	if window_mask != null:
		_storm_layer = Node2D.new()
		_storm_layer.name = "Storm"
		var shader: = Shader.new()
		shader.code = STORM_SHADER
		var storm: = ShaderMaterial.new()
		storm.shader = shader
		storm.set_shader_parameter("mask", window_mask)
		storm.set_shader_parameter("room_size", room_size)
		_storm_layer.material = storm
		add_child(_storm_layer)
		_storm_layer.draw.connect(_draw_painted_storm)


func _process(delta: float) -> void :
	if layer != Layer.BACKGROUND:
		return
	_time += delta
	if _light_layer != null:

		_light_layer.queue_redraw()
		if _storm_layer != null:
			_storm_layer.queue_redraw()
		return
	queue_redraw()


func _draw_background() -> void :
	_draw_storm_outside()
	_draw_gallery_rail()
	_draw_windows()
	_draw_ceiling()
	_draw_parapet()
	_draw_floor()
	_draw_lens_light_on_floor()
	_draw_pedestal()
	_draw_lens()
	_draw_ferry_board()
	_draw_desk()
	_draw_fog_bell()
	_draw_right_side()


func _draw_foreground() -> void :

	_ellipse(Vector2(150, 540), Vector2(70, 9), Color(0.55, 0.65, 0.75, 0.22))
	_ellipse(Vector2(130, 538), Vector2(26, 3), Color(0.85, 0.9, 1.0, 0.25))

	for x: float in [492.0, 548.0, 652.0, 708.0]:
		draw_rect(Rect2(x - 2.5, 548, 5, 52), BRASS_DARK)
		draw_circle(Vector2(x, 548), 4.5, BRASS)
	draw_line(Vector2(488, 556), Vector2(712, 556), BRASS, 4.0)
	draw_line(Vector2(488, 554), Vector2(712, 554), Color(1, 0.9, 0.65, 0.7), 1.0)
	draw_line(Vector2(488, 582), Vector2(712, 582), BRASS_DARK, 3.0)

	draw_polyline(PackedVector2Array([BELL_POS + Vector2(0, 60), BELL_POS + Vector2(-8, 120), BELL_POS + Vector2(-18, 180), 
		BELL_POS + Vector2(-16, 222)]), Color(0.66, 0.56, 0.38), 3.0, true)
	_draw_vignette()





func _lightning_flash() -> float:
	var t: = fmod(_time + 3.0, 8.5)
	if t < 0.08:
		return 1.0
	if t > 0.18 and t < 0.3:
		return 0.6
	return 0.0







func _painted_half_width(y: float) -> float:
	if y >= PAINTED_LENS_SHOULDER:
		return PAINTED_LENS_HALF
	var t: = clampf((y - PAINTED_LENS_TOP) / (PAINTED_LENS_SHOULDER - PAINTED_LENS_TOP), 0.0, 1.0)
	return lerpf(PAINTED_LENS_TOP_HALF, PAINTED_LENS_HALF, sin(t * PI * 0.5))



func _draw_painted_lens_light() -> void :
	var c: = _light_layer
	var turn: = _time * TURN_SPEED

	for beam in range(2):
		var angle: = turn * 0.5 + beam * PI
		var side: = sin(angle)
		var facing: = cos(angle)
		if facing < 0.0:
			var x: = PAINTED_LENS_X + side * 620.0
			var glow: = Color(AMBER, 0.2 * - facing)
			var clear: = Color(AMBER, 0.0)
			c.draw_polygon(PackedVector2Array([Vector2(x - 110, 20), Vector2(x, 20), Vector2(x, 400), Vector2(x - 110, 400)]), 
				PackedColorArray([clear, glow, glow, clear]))
			c.draw_polygon(PackedVector2Array([Vector2(x, 20), Vector2(x + 110, 20), Vector2(x + 110, 400), Vector2(x, 400)]), 
				PackedColorArray([glow, clear, clear, glow]))
		else:
			PlaceholderArt.draw_ellipse(c, Vector2(PAINTED_LENS_X + side * 430.0, 640), 190, 40, Color(AMBER, 0.14 * facing))
			PlaceholderArt.draw_ellipse(c, Vector2(PAINTED_LENS_X + side * 430.0, 640), 100, 22, Color(AMBER, 0.14 * facing))

	for i in range(8):
		var angle: = turn + i * TAU / 8.0
		var facing: = cos(angle)
		if facing <= 0.05:
			continue
		var glint: = PackedVector2Array()
		var y: = PAINTED_LENS_TOP + 6.0
		while y <= PAINTED_LENS_BOTTOM - 4.0:
			glint.append(Vector2(PAINTED_LENS_X + sin(angle) * _painted_half_width(y) * 0.95, y))
			y += 10.0
		c.draw_polyline(glint, Color(1.0, 0.84, 0.5, 0.2 * facing), 4.0 + 16.0 * facing, true)
		c.draw_polyline(glint, Color(1.0, 0.95, 0.8, 0.6 * facing * facing), 3.0, true)

		var shine: = pow(maxf(cos(angle + TAU / 16.0), 0.0), 14.0)
		if shine > 0.01:
			for ring in range(6):
				c.draw_circle(PAINTED_LAMP, 18.0 + ring * 24.0, Color(1.0, 0.84, 0.5, 0.06 * shine))

			var bright: = Color(1.0, 0.95, 0.82, 0.6 * shine)
			var tip: = Color(1.0, 0.95, 0.82, 0.0)
			for arm: Vector2 in [Vector2(170.0 * shine, 0), Vector2(0, 80.0 * shine)]:
				var across: = arm.orthogonal().normalized() * 2.5
				c.draw_polygon(PackedVector2Array([PAINTED_LAMP - arm, PAINTED_LAMP - across, PAINTED_LAMP + arm, PAINTED_LAMP + across]), 
					PackedColorArray([tip, bright, tip, bright]))

	for i in range(7):
		var angle: = turn + i * 1.3
		var sparkle_y: = PAINTED_LENS_TOP + 22.0 + i * 44.0
		if cos(angle) > 0.4:
			var at: = Vector2(PAINTED_LENS_X + sin(angle) * _painted_half_width(sparkle_y) * 0.95, sparkle_y)
			var twinkle: = 0.5 + 0.5 * sin(_time * 5.0 + i * 2.1)
			c.draw_circle(at, 5.0, Color(1.0, 0.9, 0.7, 0.2 * twinkle))
			c.draw_line(at - Vector2(5, 0), at + Vector2(5, 0), Color(1, 1, 1, 0.75 * twinkle), 1.0, true)
			c.draw_line(at - Vector2(0, 5), at + Vector2(0, 5), Color(1, 1, 1, 0.75 * twinkle), 1.0, true)

	var flash: = _lightning_flash()
	if flash > 0.0:
		c.draw_rect(Rect2(Vector2.ZERO, room_size), Color(0.5, 0.56, 0.78, 0.1 * flash))




func _draw_painted_storm() -> void :
	var flash: = _lightning_flash()
	if flash <= 0.0:
		return
	var c: = _storm_layer
	c.draw_rect(Rect2(Vector2.ZERO, room_size), Color(0.62, 0.68, 0.92, 0.8 * flash))

	var rng: = RandomNumberGenerator.new()
	rng.seed = int((_time + 3.0) / 8.5) * 7919 + 13
	var x: = rng.randf_range(70.0, 470.0) if rng.randf() < 0.5 else rng.randf_range(820.0, 1230.0)
	var bolt: = PackedVector2Array([Vector2(x, -10)])
	var y: = -10.0
	while y < 330.0:
		y += rng.randf_range(20.0, 38.0)
		x += rng.randf_range(-24.0, 24.0)
		bolt.append(Vector2(x, y))
	c.draw_polyline(bolt, Color(0.8, 0.86, 1.0, 0.5 * flash), 7.0, true)
	c.draw_polyline(bolt, Color(1, 1, 1, flash), 2.5, true)
	var fork: = bolt[bolt.size() / 3]
	var lean: = -1.0 if rng.randf() < 0.5 else 1.0
	c.draw_polyline(PackedVector2Array([fork, fork + Vector2(lean * 22, 30), fork + Vector2(lean * 30, 66), fork + Vector2(lean * 52, 96)]), 
		Color(1, 1, 1, 0.8 * flash), 1.5, true)







func _draw_storm_outside() -> void :
	var flash: = _lightning_flash()
	var top: = SKY_TOP.lerp(Color(0.62, 0.66, 0.8), flash * 0.6)
	var low: = SKY_LOW.lerp(Color(0.8, 0.82, 0.92), flash * 0.6)
	_vertical_gradient(Rect2(0, 40, room_size.x, HORIZON_Y - 40), top, low)

	for cloud: Vector3 in [Vector3(120, 96, 90), Vector3(400, 80, 120), Vector3(760, 104, 110), Vector3(1100, 86, 130)]:
		_ellipse(Vector2(cloud.x + sin(_time * 0.05 + cloud.x) * 20.0, cloud.y), Vector2(cloud.z, 26), 
			Color(0.06, 0.07, 0.1, 0.55))

	_vertical_gradient(Rect2(0, HORIZON_Y, room_size.x, SILL_Y - HORIZON_Y), Color(0.12, 0.17, 0.2), Color(0.05, 0.08, 0.1))
	for i in range(18):
		var crest_x: = fmod(i * 131.0 + _time * 14.0, room_size.x + 60.0) - 30.0
		var crest_y: = HORIZON_Y + 8.0 + (i % 5) * 16.0
		draw_line(Vector2(crest_x, crest_y), Vector2(crest_x + 24.0 + (i % 3) * 8.0, crest_y - 2.0), Color(0.8, 0.85, 0.9, 0.35), 1.5)

	_polygon([Vector2(660, HORIZON_Y), Vector2(700, HORIZON_Y - 10), Vector2(740, HORIZON_Y - 14), Vector2(790, HORIZON_Y)], 
		Color(0.06, 0.08, 0.1))
	draw_rect(Rect2(731, HORIZON_Y - 22, 6, 9), Color(0.07, 0.09, 0.11))
	draw_circle(Vector2(734, HORIZON_Y - 10), 1.5, Color(1, 0.85, 0.5, 0.8))

	if flash > 0.0:
		var strike: = int((_time + 3.0) / 8.5)
		var rng: = RandomNumberGenerator.new()
		rng.seed = strike * 7 + 3
		var x: float = [330.0, 860.0, 1140.0, 470.0][strike % 4]
		var point: = Vector2(x, 40)
		var bolt: = PackedVector2Array([point])
		while point.y < HORIZON_Y:
			point += Vector2(rng.randf_range(-22, 22), rng.randf_range(18, 30))
			bolt.append(point)
		draw_polyline(bolt, Color(0.85, 0.9, 1.0, flash * 0.5), 6.0)
		draw_polyline(bolt, Color(1, 1, 1, flash), 2.0)
		var fork: Vector2 = bolt[3] if bolt.size() > 3 else bolt[0]
		draw_polyline(PackedVector2Array([fork, fork + Vector2(26, 22), fork + Vector2(34, 50)]), Color(1, 1, 1, flash * 0.8), 1.5)

	for i in range(90):
		var rain_x: = fmod(i * 47.0 + _time * 160.0, room_size.x + 80.0) - 40.0
		var rain_y: = 40.0 + fmod(i * 73.0 + _time * 520.0, SILL_Y - 40.0)
		draw_line(Vector2(rain_x, rain_y), Vector2(rain_x - 7, rain_y + 18), Color(0.75, 0.8, 0.9, 0.3), 1.0)



func _draw_gallery_rail() -> void :
	var rail: = Color(0.05, 0.07, 0.07)
	for y: float in [282.0, 306.0, 330.0]:
		draw_rect(Rect2(0, y, room_size.x, 4 if y > 282.0 else 6), rail)
	for i in range(23):
		var x: = 20.0 + i * 58.0
		draw_rect(Rect2(x, 282, 5, SILL_Y - 282), rail)

	draw_rect(Rect2(0, 340, room_size.x, 12), Color(0.08, 0.09, 0.1))



func _draw_windows() -> void :

	draw_rect(Rect2(0, 40, room_size.x, SILL_Y - 40), Color(0.6, 0.7, 0.75, 0.06))
	var rng: = RandomNumberGenerator.new()
	rng.seed = 808
	for i in range(40):
		var x: = rng.randf_range(0, room_size.x)
		var length: = rng.randf_range(10, 40)
		var y: = 60.0 + fmod(rng.randf_range(0, 280) + _time * rng.randf_range(10, 30), 280.0)
		if BROKEN_PANE.has_point(Vector2(x, y)):
			continue
		draw_line(Vector2(x, y), Vector2(x + 1, y + length), Color(0.85, 0.9, 1.0, 0.18), 1.5)
		draw_circle(Vector2(x + 1, y + length), 1.6, Color(0.9, 0.95, 1.0, 0.3))
	_draw_broken_pane()

	var x: = -10.0
	while x < room_size.x + 10.0:
		draw_rect(Rect2(x - 8, 40, 16, SILL_Y - 40), IRON_GREEN)
		draw_line(Vector2(x - 6, 40), Vector2(x - 6, SILL_Y), IRON_GREEN_LIGHT, 2.0)
		x += MULLION_SPACING
	draw_rect(Rect2(0, TRANSOM_Y - 6, room_size.x, 12), IRON_GREEN)
	draw_line(Vector2(0, TRANSOM_Y - 5), Vector2(room_size.x, TRANSOM_Y - 5), IRON_GREEN_LIGHT, 1.5)

	x = -10.0
	while x < room_size.x + 10.0:
		for y: float in [TRANSOM_Y, 70.0, 330.0]:
			draw_circle(Vector2(x, y), 2.5, Color(0.1, 0.15, 0.14))
		x += MULLION_SPACING



func _draw_broken_pane() -> void :
	var p: = BROKEN_PANE

	var shard_color: = Color(0.75, 0.85, 0.9, 0.35)
	_polygon([p.position, Vector2(p.end.x, p.position.y), Vector2(p.end.x - 30, p.position.y + 20), 
		Vector2(p.position.x + 70, p.position.y + 34), Vector2(p.position.x + 26, p.position.y + 22)], shard_color)
	_polygon([Vector2(p.end.x, p.position.y + 40), p.end, Vector2(p.end.x - 50, p.end.y), Vector2(p.end.x - 24, p.end.y - 30), 
		Vector2(p.end.x - 12, p.position.y + 70)], shard_color)
	_polygon([Vector2(p.position.x, p.end.y - 40), Vector2(p.position.x + 40, p.end.y), Vector2(p.position.x, p.end.y)], shard_color)

	for edge in [[Vector2(p.position.x + 26, p.position.y + 22), Vector2(p.position.x + 70, p.position.y + 34), 
			Vector2(p.end.x - 30, p.position.y + 20)], 
			[Vector2(p.end.x - 12, p.position.y + 70), Vector2(p.end.x - 24, p.end.y - 30), Vector2(p.end.x - 50, p.end.y)], 
			[Vector2(p.position.x, p.end.y - 40), Vector2(p.position.x + 40, p.end.y)]]:
		draw_polyline(PackedVector2Array(edge), Color(0.95, 0.98, 1.0, 0.85), 1.5)

	draw_line(Vector2(p.end.x - 30, p.position.y + 20), Vector2(p.end.x - 6, p.position.y + 6), Color(1, 1, 1, 0.5), 1.0)
	draw_line(Vector2(p.end.x - 24, p.end.y - 30), Vector2(p.end.x - 4, p.end.y - 12), Color(1, 1, 1, 0.5), 1.0)



func _draw_ceiling() -> void :
	_vertical_gradient(Rect2(0, 0, room_size.x, 44), Color(0.16, 0.11, 0.08), Color(0.3, 0.2, 0.13))
	draw_rect(Rect2(0, 40, room_size.x, 8), IRON_GREEN)

	_polygon([LENS_CENTER + Vector2(-46, - LENS_CENTER.y + 48), LENS_CENTER + Vector2(46, - LENS_CENTER.y + 48), 
		LENS_CENTER + Vector2(26, - LENS_CENTER.y + 80), LENS_CENTER + Vector2(-26, - LENS_CENTER.y + 80)], BRASS_DARK)
	draw_rect(Rect2(LENS_CENTER.x - 14, 78, 28, LENS_TOP - 78), BRASS_DARK)



func _draw_parapet() -> void :
	_vertical_gradient(Rect2(0, SILL_Y, room_size.x, FLOOR_Y - SILL_Y), WALL, WALL_DARK)

	var x: = 80.0
	while x < room_size.x:
		draw_line(Vector2(x, SILL_Y + 8), Vector2(x, FLOOR_Y), Color(0.5, 0.46, 0.38), 2.0)
		for y in range(int(SILL_Y) + 20, int(FLOOR_Y), 26):
			draw_circle(Vector2(x - 6, y), 1.8, Color(0.46, 0.42, 0.35))
			draw_circle(Vector2(x + 6, y), 1.8, Color(0.46, 0.42, 0.35))
		x += 180.0

	draw_rect(Rect2(0, SILL_Y - 4, room_size.x, 12), WOOD)
	draw_line(Vector2(0, SILL_Y - 4), Vector2(room_size.x, SILL_Y - 4), Color(0.6, 0.44, 0.28), 2.0)
	draw_rect(Rect2(0, SILL_Y + 8, room_size.x, 3), Color(0, 0, 0, 0.2))

	draw_line(Vector2(116, 376), Vector2(120, 388), Color(0.4, 0.36, 0.3), 1.0)
	draw_line(Vector2(124, 376), Vector2(120, 388), Color(0.4, 0.36, 0.3), 1.0)
	draw_circle(Vector2(120, 375), 2.0, Color(0.3, 0.28, 0.26))

	for i in range(5):
		var stain_x: = 30.0 + i * 26.0
		_polygon([Vector2(stain_x, SILL_Y + 8), Vector2(stain_x + 10, SILL_Y + 8), Vector2(stain_x + 6, SILL_Y + 70 + i * 12), 
			Vector2(stain_x + 3, SILL_Y + 70 + i * 12)], Color(0.35, 0.36, 0.34, 0.3))



func _draw_floor() -> void :
	_vertical_gradient(Rect2(0, FLOOR_Y, room_size.x, room_size.y - FLOOR_Y), Color(0.34, 0.16, 0.12), Color(0.46, 0.22, 0.16))
	var vanish: = Vector2(600, 300)
	for i in range(-10, 11):
		var bottom: = Vector2(600 + i * 120.0, room_size.y)
		var top: = vanish.lerp(bottom, (FLOOR_Y - vanish.y) / (room_size.y - vanish.y))
		draw_line(top, bottom, Color(0.22, 0.1, 0.08), 2.0)
	for y: float in [560.0, 628.0]:
		draw_line(Vector2(0, y), Vector2(room_size.x, y), Color(0.22, 0.1, 0.08), 2.0)

	var rng: = RandomNumberGenerator.new()
	rng.seed = 45
	for i in range(160):
		var at: = Vector2(rng.randf_range(0, room_size.x), rng.randf_range(FLOOR_Y + 8, room_size.y))
		draw_line(at, at + Vector2(4, -2), Color(0.55, 0.3, 0.22, 0.5), 1.5)
	draw_rect(Rect2(0, FLOOR_Y - 3, room_size.x, 6), Color(0.2, 0.1, 0.07))



func _draw_lens_light_on_floor() -> void :
	_ellipse(Vector2(600, 600), Vector2(330, 70), Color(AMBER, 0.08))
	_ellipse(Vector2(600, 600), Vector2(200, 40), Color(AMBER, 0.08))
	var sweep: = sin(_time * 0.6)
	_ellipse(Vector2(600 + sweep * 380.0, 650), Vector2(90, 26), Color(AMBER, 0.1 * (1.0 - absf(sweep) * 0.5)))



func _draw_pedestal() -> void :
	_ellipse(Vector2(600, 598), Vector2(118, 14), Color(0, 0, 0, 0.35))

	draw_rect(Rect2(500, 560, 200, 34), IRON_GREEN)
	draw_rect(Rect2(500, 560, 200, 5), IRON_GREEN_LIGHT)
	draw_rect(Rect2(520, 530, 160, 32), IRON_GREEN.darkened(0.15))
	draw_rect(Rect2(520, 530, 160, 4), IRON_GREEN_LIGHT)

	draw_rect(Rect2(570, LENS_BOTTOM, 60, 152), IRON_GREEN)
	draw_rect(Rect2(574, LENS_BOTTOM, 10, 152), IRON_GREEN_LIGHT)

	draw_rect(Rect2(542, 430, 116, 70), Color(0.12, 0.18, 0.17))
	draw_rect(Rect2(546, 434, 108, 62), IRON_GREEN)
	var gear_angle: = _time * 0.8
	for gear: Vector3 in [Vector3(574, 464, 16), Vector3(612, 458, 11)]:
		draw_circle(Vector2(gear.x, gear.y), gear.z, BRASS_DARK)
		for tooth in range(8):
			var direction: = Vector2.from_angle(gear_angle * (1.0 if gear.z > 12.0 else -1.5) + tooth * TAU / 8.0)
			draw_line(Vector2(gear.x, gear.y) + direction * (gear.z - 4.0), Vector2(gear.x, gear.y) + direction * (gear.z + 2.0), BRASS, 3.0)
		draw_circle(Vector2(gear.x, gear.y), 3.0, BRASS)
	draw_line(Vector2(650, 470), Vector2(672, 470), BRASS, 4.0)
	draw_circle(Vector2(674, 470), 4.0, BRASS)
	draw_rect(Rect2(636, 482, 14, 8), Color(0.88, 0.85, 0.75))



func _lens_half_width(y: float) -> float:
	var t: = (y - LENS_CENTER.y) / ((LENS_BOTTOM - LENS_TOP) * 0.5)
	return LENS_HALF_WIDTH * sqrt(clampf(1.0 - t * t * 0.72, 0.05, 1.0))



func _draw_lens() -> void :
	var flash: = _lightning_flash()

	_glow(LENS_CENTER, 120, 7, 22, Color(1, 0.78, 0.42, 0.035))

	draw_rect(Rect2(LENS_CENTER.x - 70, LENS_TOP - 8, 140, 10), BRASS_DARK)
	draw_rect(Rect2(LENS_CENTER.x - 100, LENS_BOTTOM - 4, 200, 12), BRASS_DARK)

	var band_height: = 14.0
	var y: = LENS_TOP
	while y < LENS_BOTTOM - 1.0:
		var top_width: = _lens_half_width(y)
		var bottom_width: = _lens_half_width(y + band_height)
		var in_belt: = absf(y + band_height * 0.5 - LENS_CENTER.y) < 52.0
		var glow: = 1.0 - absf(y + band_height * 0.5 - LENS_CENTER.y) / 160.0
		var edge: = Color(0.55, 0.4, 0.22, 0.85)
		var middle: = Color(1.0, 0.86, 0.55).lerp(Color(1, 0.97, 0.88), glow * 0.6)
		if in_belt:
			middle = Color(1.0, 0.9, 0.62)
		var points: = PackedVector2Array([Vector2(LENS_CENTER.x - top_width, y), Vector2(LENS_CENTER.x, y), 
			Vector2(LENS_CENTER.x + top_width, y), Vector2(LENS_CENTER.x + bottom_width, y + band_height), 
			Vector2(LENS_CENTER.x, y + band_height), Vector2(LENS_CENTER.x - bottom_width, y + band_height)])
		draw_polygon(points, PackedColorArray([edge, middle, edge, edge, middle, edge]))

		draw_line(Vector2(LENS_CENTER.x - top_width * 0.92, y + 3), Vector2(LENS_CENTER.x + top_width * 0.92, y + 3), 
			Color(1, 1, 0.95, 0.35 + flash * 0.4), 1.0)
		draw_line(Vector2(LENS_CENTER.x - bottom_width, y + band_height), Vector2(LENS_CENTER.x + bottom_width, y + band_height), 
			Color(0.45, 0.32, 0.16, 0.8), 1.0)
		y += band_height

	_ellipse(LENS_CENTER, Vector2(40, 48), Color(1, 0.95, 0.75, 0.35))
	_ellipse(LENS_CENTER, Vector2(22, 30), Color(1, 0.98, 0.85, 0.55))

	var turn: = _time * 0.35
	for i in range(8):
		var angle: = turn + i * TAU / 8.0
		var facing: = cos(angle)
		if facing <= 0.0:
			continue
		var points: = PackedVector2Array()
		var bar_y: = LENS_TOP
		while bar_y <= LENS_BOTTOM:
			points.append(Vector2(LENS_CENTER.x + sin(angle) * _lens_half_width(bar_y), bar_y))
			bar_y += 12.0
		draw_polyline(points, Color(0.42, 0.3, 0.14, 0.4 + facing * 0.5), 2.0 + facing * 2.0, true)

		var panel_angle: = angle + TAU / 16.0
		var panel_facing: = cos(panel_angle)
		if panel_facing > 0.15:
			var eye: = Vector2(LENS_CENTER.x + sin(panel_angle) * LENS_HALF_WIDTH * 0.95, LENS_CENTER.y)
			for ring in range(4):
				var radius: = 30.0 - ring * 7.0
				_ellipse(eye, Vector2(radius * panel_facing, radius), Color(1, 0.95, 0.75, 0.1 + ring * 0.06))
				draw_arc(eye, radius, 0, TAU, 24, Color(0.6, 0.45, 0.22, 0.4), 1.0)

			var shine: = pow(panel_facing, 8.0)
			_glow(eye, 6, 5, 7, Color(1, 1, 0.9, 0.12 * shine))
			draw_circle(eye, 4.0 + shine * 5.0, Color(1, 1, 1, 0.4 + shine * 0.6))

	for i in range(6):
		var angle: = _time * 0.35 + i * 1.3
		var sparkle_y: = LENS_TOP + 20.0 + i * 44.0
		if cos(angle) > 0.4:
			var at: = Vector2(LENS_CENTER.x + sin(angle) * _lens_half_width(sparkle_y), sparkle_y)
			draw_line(at - Vector2(6, 0), at + Vector2(6, 0), Color(1, 1, 1, 0.8), 1.5)
			draw_line(at - Vector2(0, 6), at + Vector2(0, 6), Color(1, 1, 1, 0.8), 1.5)



func _draw_ferry_board() -> void :
	draw_rect(BOARD_RECT.grow(3), WOOD_DARK)
	draw_rect(BOARD_RECT, Color(0.18, 0.28, 0.4))
	draw_rect(BOARD_RECT.grow(-3), Color(0.9, 0.86, 0.72), false, 1.0)
	var font: = ThemeDB.fallback_font
	var cream: = Color(0.95, 0.92, 0.8)
	draw_string(font, BOARD_RECT.position + Vector2(8, 16), "ISLAND FERRY", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, cream)
	draw_string(font, BOARD_RECT.position + Vector2(8, 32), "One sailing daily", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
	draw_string(font, BOARD_RECT.position + Vector2(24, 54), "06:40", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.85, 0.45))

	for x: float in [BOARD_RECT.position.x + 4, BOARD_RECT.end.x - 4]:
		draw_circle(Vector2(x, BOARD_RECT.position.y + 4), 1.5, Color(0.6, 0.58, 0.5))



func _draw_desk() -> void :
	_ellipse(Vector2(256, 640), Vector2(170, 12), Color(0, 0, 0, 0.3))

	for x: float in [104.0, 396.0]:
		draw_rect(Rect2(x, DESK_TOP.end.y, 14, 168), WOOD_DARK)
		draw_rect(Rect2(x + 2, DESK_TOP.end.y, 4, 168), WOOD)
	draw_rect(Rect2(DESK_TOP.position.x + 6, DESK_TOP.end.y, DESK_TOP.size.x - 12, 36), WOOD)
	draw_rect(Rect2(DESK_TOP.position.x + 6, DESK_TOP.end.y + 34, DESK_TOP.size.x - 12, 3), WOOD_DARK)

	draw_rect(DESK_TOP, Color(0.5, 0.34, 0.2))
	draw_line(DESK_TOP.position, Vector2(DESK_TOP.end.x, DESK_TOP.position.y), Color(0.66, 0.48, 0.3), 2.0)

	draw_rect(Rect2(214, 443, 34, 12), Color(0.3, 0.2, 0.32))
	draw_rect(Rect2(216, 435, 30, 8), Color(0.22, 0.3, 0.24))
	draw_rect(Rect2(218, 431, 26, 4), Color(0.88, 0.84, 0.72))

	draw_rect(Rect2(300, 443, 12, 12), Color(0.12, 0.12, 0.16))
	draw_rect(Rect2(302, 439, 8, 4), Color(0.25, 0.25, 0.3))
	draw_line(Vector2(306, 440), Vector2(318, 422), Color(0.15, 0.12, 0.1), 1.5)

	var radio: = Rect2(322, 362, 76, 52)
	draw_rect(radio.grow(2), Color(0.15, 0.1, 0.06))
	draw_rect(radio, Color(0.36, 0.22, 0.12))
	draw_circle(Vector2(343, 386), 15, Color(0.22, 0.14, 0.08))
	for i in range(5):
		draw_line(Vector2(331, 378 + i * 4), Vector2(355, 378 + i * 4), Color(0.48, 0.36, 0.22), 1.0)
	draw_rect(Rect2(364, 372, 28, 16), Color(0.95, 0.85, 0.55))
	draw_line(Vector2(377, 374), Vector2(380, 386), Color(0.7, 0.1, 0.1), 1.0)
	for knob: float in [368.0, 386.0]:
		draw_circle(Vector2(knob, 402), 4, Color(0.12, 0.1, 0.08))
	draw_line(Vector2(390, 362), Vector2(408, 300), Color(0.5, 0.5, 0.52), 1.5)
	draw_string(ThemeDB.fallback_font, Vector2(326, 412), "MARINE", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.85, 0.7, 0.4))



func _draw_fog_bell() -> void :

	draw_rect(Rect2(BELL_POS.x - 4, 40, 8, BELL_POS.y - 70), IRON_GREEN)
	draw_rect(Rect2(BELL_POS.x - 26, BELL_POS.y - 34, 52, 8), IRON_GREEN)
	draw_rect(Rect2(BELL_POS.x - 6, BELL_POS.y - 28, 12, 8), IRON_GREEN.darkened(0.3))

	_polygon([BELL_POS + Vector2(-20, -20), BELL_POS + Vector2(20, -20), BELL_POS + Vector2(28, 28), 
		BELL_POS + Vector2(40, 52), BELL_POS + Vector2(-40, 52), BELL_POS + Vector2(-28, 28)], BRASS)
	_polygon([BELL_POS + Vector2(-20, -20), BELL_POS + Vector2(-8, -20), BELL_POS + Vector2(-14, 28), 
		BELL_POS + Vector2(-26, 52), BELL_POS + Vector2(-40, 52), BELL_POS + Vector2(-28, 28)], Color(0.98, 0.84, 0.5))
	_ellipse(BELL_POS + Vector2(0, -20), Vector2(20, 6), BRASS_DARK)
	_ellipse(BELL_POS + Vector2(0, 52), Vector2(40, 8), BRASS_DARK)
	_ellipse(BELL_POS + Vector2(0, 52), Vector2(32, 5), Color(0.15, 0.1, 0.05))
	draw_line(BELL_POS + Vector2(-34, 44), BELL_POS + Vector2(34, 44), BRASS_DARK, 2.0)

	draw_line(BELL_POS + Vector2(-16, -12), BELL_POS + Vector2(-30, 44), Color(1, 0.95, 0.8, 0.6), 2.0)



func _draw_right_side() -> void :

	draw_rect(Rect2(1046, 140, 120, FLOOR_Y - 136), IRON_GREEN)
	draw_rect(Rect2(1056, 150, 100, 150), Color(0.12, 0.16, 0.2))
	draw_rect(Rect2(1056, 310, 100, FLOOR_Y - 316), IRON_GREEN.darkened(0.15))
	draw_circle(Vector2(1146, 330), 5, BRASS)

	draw_rect(Rect2(1180, 360, 70, 200), Color(0.5, 0.18, 0.14))
	draw_rect(Rect2(1180, 360, 12, 200), Color(0.62, 0.26, 0.2))
	_ellipse(Vector2(1215, 360), Vector2(35, 8), Color(0.42, 0.14, 0.1))
	draw_rect(Rect2(1170, 520, 14, 6), BRASS)
	draw_string(ThemeDB.fallback_font, Vector2(1190, 450), "PARAFFIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.92, 0.86, 0.7))

	for ring in range(4):
		draw_arc(Vector2(1100, 640), 40 - ring * 8, 0, TAU, 24, Color(0.62, 0.52, 0.34), 4.0)
