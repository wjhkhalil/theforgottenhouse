class_name Snowfall
extends Node2D
## Gently falling snow, for decoration only (it never blocks a click).

@export var flake_count: int = 90
@export var area: Vector2 = Vector2(1280, 720)

var _time: float = 0.0
var _flakes: Array[Dictionary] = []


func _ready() -> void:
	for i in range(flake_count):
		_flakes.append({"x": randf() * area.x, "y": randf() * area.y, "speed": randf_range(22, 60),
			"size": randf_range(0.8, 2.4), "phase": randf() * TAU})


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for flake in _flakes:
		var y := fmod(flake["y"] + _time * flake["speed"], area.y)
		var x := fposmod(flake["x"] + sin(_time * 0.7 + flake["phase"]) * 18.0 - _time * 6.0, area.x)
		draw_circle(Vector2(x, y), flake["size"], Color(1, 1, 1, 0.65))
