@tool
class_name ObjectIcon
extends Control




@export var object_data: HiddenObjectData:
	set(value):
		object_data = value
		queue_redraw()

@export var is_collected: bool = false:
	set(value):
		is_collected = value
		queue_redraw()


@export var hide_picture: bool = false:
	set(value):
		hide_picture = value
		queue_redraw()


## Shows only the object's black shape on paper until it is collected.
@export var silhouette: bool = false:
	set(value):
		silhouette = value
		queue_redraw()

const SILHOUETTE_SHADER := "shader_type canvas_item;\nvoid fragment() {\n\tCOLOR = vec4(0.07, 0.05, 0.06, step(0.5, COLOR.a));\n}\n"

static var _silhouette_material: ShaderMaterial
var _shape: Control


func _draw() -> void :
	if silhouette and not is_collected:
		_draw_silhouette()
		return
	if _shape != null:
		_shape.hide()
	var box: = Rect2(Vector2.ZERO, size)
	draw_rect(box, Color(0.85, 0.79, 0.65, 0.12))
	draw_rect(box, Color(0.45, 0.36, 0.26), false, 1.0)
	if object_data == null:
		return

	var image: Texture2D = object_data.icon_texture
	if image == null:
		image = object_data.texture

	if hide_picture and not is_collected:
		var mark_scale: = minf(size.x, size.y) / 44.0
		draw_set_transform(size / 2.0, 0.0, Vector2(mark_scale, mark_scale))
		PlaceholderArt.draw_generic(self)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif image != null:
		draw_texture_rect(image, _fit_rect(image.get_size()), false)
	else:

		var art_size: = PlaceholderArt.get_style_size(object_data.placeholder_style)
		var fit_scale: = minf(size.x / art_size.x, size.y / art_size.y) * 0.85
		draw_set_transform(size / 2.0, 0.0, Vector2(fit_scale, fit_scale))
		PlaceholderArt.draw_object(self, object_data.placeholder_style)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if is_collected:

		draw_rect(box, Color(0, 0, 0, 0.45))
		var check: = PackedVector2Array([
			Vector2(size.x * 0.2, size.y * 0.55), 
			Vector2(size.x * 0.42, size.y * 0.78), 
			Vector2(size.x * 0.82, size.y * 0.25), 
		])
		draw_polyline(check, Color(0, 0, 0, 0.8), 7.0, true)
		draw_polyline(check, Color(0.55, 0.85, 0.5), 4.0, true)



func _fit_rect(texture_size: Vector2) -> Rect2:
	var fit_scale: = minf(size.x / texture_size.x, size.y / texture_size.y) * 0.9
	var fitted_size: = texture_size * fit_scale
	return Rect2((size - fitted_size) / 2.0, fitted_size)


func _draw_silhouette() -> void :
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.82, 0.75, 0.6))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.45, 0.36, 0.26), false, 2.0)
	if _shape == null:
		if _silhouette_material == null:
			_silhouette_material = ShaderMaterial.new()
			_silhouette_material.shader = Shader.new()
			_silhouette_material.shader.code = SILHOUETTE_SHADER
		_shape = Control.new()
		_shape.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shape.set_anchors_preset(Control.PRESET_FULL_RECT)
		_shape.material = _silhouette_material
		_shape.draw.connect(_draw_shape)
		add_child.call_deferred(_shape)
	_shape.show()
	_shape.queue_redraw()


func _draw_shape() -> void :
	if object_data == null:
		return
	var image: Texture2D = object_data.icon_texture if object_data.icon_texture != null else object_data.texture
	if image != null:
		_shape.draw_texture_rect(image, _fit_rect(image.get_size()), false)
		return
	var art_size: = PlaceholderArt.get_style_size(object_data.placeholder_style)
	var fit_scale: = minf(size.x / art_size.x, size.y / art_size.y) * 0.85
	_shape.draw_set_transform(size / 2.0, 0.0, Vector2(fit_scale, fit_scale))
	PlaceholderArt.draw_object(_shape, object_data.placeholder_style)
