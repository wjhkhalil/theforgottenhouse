class_name Rainfall
extends Node2D
## Rain in front of the whole room. It never blocks a click.

@export var room_size: Vector2 = Vector2(2560, 720)
@export var drops: int = 220
@export var speed: float = 900.0
@export var slant: float = 0.16
@export var color: Color = Color(0.7, 0.8, 0.95, 0.2)

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var points := PackedVector2Array()
	for i in range(drops):
		var depth := 0.6 + 0.4 * fposmod(i * 0.377, 1.0)
		var y := fposmod(i * 97.3 + _time * speed * depth, room_size.y + 60.0) - 30.0
		var x := fposmod(i * 211.7 - y * slant, room_size.x)
		points.append(Vector2(x, y))
		points.append(Vector2(x - 22.0 * slant * depth, y + 22.0 * depth))
	draw_multiline(points, color, 1.2)
