class_name HolidayBackdrop
extends Control
## The picture behind the splash screen and main menu while an event is on, with
## glowing lights, falling snow or rose petals, and a dark fade at the bottom for
## the text. Decoration only, it never blocks a click.

## "snow" = the Winter House, "petals" = the Valentine's rose garden,
## "lanterns" = the night bazaar, "blossom" = the Easter garden, "seaside" = the summer fair.
@export_enum("snow", "petals", "lanterns", "blossom", "seaside") var look: String = "snow":
	set(value):
		look = value
		queue_redraw()
@export var picture: Texture2D
@export var petals_picture: Texture2D
@export var lanterns_picture: Texture2D
@export var blossom_picture: Texture2D
@export var seaside_picture: Texture2D
@export var petal_count: int = 34
@export var flake_count: int = 130
## How dark the bottom of the picture gets (0 = not at all).
@export_range(0.0, 1.0) var shade: float = 0.9

const RED := Color(1.0, 0.2, 0.15)
const AMBER := Color(1.0, 0.65, 0.2)
const GREEN := Color(0.25, 1.0, 0.35)

## The lit bulbs painted in the picture: x, y (in picture pixels) and colour.
const BULBS: Array = [
	[340, 152, RED], [404, 148, AMBER], [471, 145, GREEN], [808, 143, RED], [865, 138, GREEN],
	[1042, 142, RED], [1272, 135, RED], [1377, 146, AMBER], [1430, 152, GREEN], [1483, 155, RED],
	[1663, 144, AMBER],
]
const LAMP := Vector2(107, 245)
## The lights painted in the rose garden: x, y, radius (in picture pixels).
const GARDEN_LIGHTS: Array = [[704, 585, 230], [543, 167, 70], [1205, 300, 130]]
## The tin lanterns and lamps painted in the night bazaar.
const LANE_LIGHTS: Array = [[488, 148, 80], [587, 165, 70], [688, 190, 80], [797, 192, 75], [913, 193, 75],
	[1027, 187, 80], [1150, 180, 80], [1262, 150, 80], [775, 335, 170], [989, 415, 80]]
const PETAL := Color(0.62, 0.1, 0.16)
const BLOSSOM: Array[Color] = [Color(0.98, 0.93, 0.92), Color(0.96, 0.74, 0.79)]

var _time: float = 0.0
var _flakes: Array[Dictionary] = []
var _glow: GradientTexture2D
var _fade: GradientTexture2D
var _lights: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow = _make_texture(Color.WHITE, Color(1, 1, 1, 0))
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	_fade = _make_texture(Color(0.015, 0.03, 0.075, 0), Color(0.015, 0.03, 0.075, 1))
	_fade.fill_from = Vector2(0, 0)
	_fade.fill_to = Vector2(0, 1)
	for i in range(flake_count):
		var near := randf()
		_flakes.append({"x": randf(), "y": randf(), "speed": lerpf(22, 75, near),
			"size": lerpf(0.8, 2.8, near), "phase": randf() * TAU})

	# The glows add light to the picture, so they need their own layer.
	_lights = Control.new()
	_lights.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lights.show_behind_parent = false
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lights.material = additive
	_lights.draw.connect(_draw_lights)
	add_child(_lights)
	var front := Control.new()
	front.name = "Snow"
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.draw.connect(_draw_snow.bind(front))
	add_child(front)
	resized.connect(queue_redraw)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	_lights.queue_redraw()
	get_node("Snow").queue_redraw()


func _make_texture(from: Color, to: Color) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.gradient = Gradient.new()
	texture.gradient.set_color(0, from)
	texture.gradient.set_color(1, to)
	return texture


func _get_picture() -> Texture2D:
	match look:
		"petals":
			return petals_picture
		"lanterns":
			return lanterns_picture
		"blossom":
			return blossom_picture
		"seaside":
			return seaside_picture
	return picture


## Where the picture goes: it fills the screen, cropped evenly like the normal menu.
func _picture_rect() -> Rect2:
	var picture_size := _get_picture().get_size()
	var fit := maxf(size.x / picture_size.x, size.y / picture_size.y)
	return Rect2((size - picture_size * fit) / 2.0, picture_size * fit)


func _draw() -> void:
	if _get_picture() != null:
		draw_texture_rect(_get_picture(), _picture_rect(), false)


func _draw_lights() -> void:
	if _get_picture() == null:
		return
	var rect := _picture_rect()
	var fit := rect.size.x / _get_picture().get_width()
	if look == "petals":
		for i in range(GARDEN_LIGHTS.size()):
			var glow := 0.24 + 0.05 * sin(_time * (3.1 + i) + i) + 0.03 * sin(_time * 9.7 + i * 2.0)
			_draw_glow(rect.position + Vector2(GARDEN_LIGHTS[i][0], GARDEN_LIGHTS[i][1]) * fit, GARDEN_LIGHTS[i][2] * fit, AMBER, glow)
		return
	if look == "blossom":
		# Morning sun from the upper left.
		_draw_glow(rect.position, 760.0 * fit, AMBER, 0.2 + 0.03 * sin(_time * 0.6))
		return
	if look == "seaside":
		# Summer sun from the upper left, and sunlight twinkling on the sea.
		_draw_glow(rect.position, 820.0 * fit, AMBER, 0.2 + 0.03 * sin(_time * 0.6))
		for i in range(26):
			var twinkle := maxf(sin(_time * (0.9 + 0.13 * (i % 5)) + i * 2.3), 0.0)
			var sea := Vector2(1388 + fmod(i * 97.0, 270.0), 470 + fmod(i * 41.0, 34.0))
			_draw_glow(rect.position + sea * fit, (5.0 + i % 3 * 2.0) * fit, Color.WHITE, twinkle * twinkle * 0.8)
		return
	if look == "lanterns":
		for i in range(LANE_LIGHTS.size()):
			var shine := 0.34 + 0.07 * sin(_time * (1.3 + 0.21 * (i % 4)) + i * 1.7) + 0.02 * sin(_time * 8.3 + i)
			_draw_glow(rect.position + Vector2(LANE_LIGHTS[i][0], LANE_LIGHTS[i][1]) * fit, LANE_LIGHTS[i][2] * fit, AMBER, shine)
		return
	for i in range(BULBS.size()):
		var pulse := 0.5 + 0.5 * sin(_time * (1.1 + 0.17 * (i % 4)) + i * 2.1)
		_draw_glow(rect.position + Vector2(BULBS[i][0], BULBS[i][1]) * fit, 46.0 * fit, BULBS[i][2], 0.1 + 0.5 * pulse)
	var flicker := 0.3 + 0.05 * sin(_time * 5.3) + 0.04 * sin(_time * 11.7)
	_draw_glow(rect.position + LAMP * fit, 190.0 * fit, AMBER, flicker)


func _draw_glow(at: Vector2, radius: float, color: Color, strength: float) -> void:
	_lights.draw_texture_rect(_glow, Rect2(at - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), false,
		Color(color, strength))


func _draw_snow(canvas: Control) -> void:
	var top := size.y * 0.5
	canvas.draw_texture_rect(_fade, Rect2(0, top, size.x, size.y - top), false, Color(1, 1, 1, shade))
	if look == "petals" or look == "blossom":
		_draw_petals(canvas)
		return
	if look == "lanterns" or look == "seaside":
		return
	for flake in _flakes:
		var y := fmod(flake["y"] * size.y + _time * flake["speed"], size.y)
		var x := fposmod(flake["x"] * size.x + sin(_time * 0.7 + flake["phase"]) * 18.0 - _time * 8.0, size.x)
		canvas.draw_circle(Vector2(x, y), flake["size"], Color(1, 1, 1, 0.7))


func _draw_petals(canvas: Control) -> void:
	for i in range(mini(petal_count, _flakes.size())):
		var petal := _flakes[i]
		var color := BLOSSOM[i % 2] if look == "blossom" else PETAL
		var speed: float = petal["speed"] * 0.7
		var y := fmod(petal["y"] * size.y + _time * speed, size.y)
		var x := fposmod(petal["x"] * size.x + sin(_time * 0.6 + petal["phase"]) * 46.0 - _time * 12.0, size.x)
		var turn: float = _time * 0.9 + petal["phase"]
		# Seen from the side a petal looks thin, so it seems to tumble.
		var thin := 0.35 + 0.65 * absf(sin(turn * 1.3))
		var length: float = petal["size"] * 2.6
		canvas.draw_set_transform(Vector2(x, y), turn, Vector2(length, length * 0.62 * thin))
		canvas.draw_circle(Vector2.ZERO, 1.0, Color(color.lightened(0.18 * thin), 0.85))
		canvas.draw_circle(Vector2(-0.3, -0.2), 0.5, Color(color.lightened(0.35), 0.5))
	canvas.draw_set_transform(Vector2.ZERO)
