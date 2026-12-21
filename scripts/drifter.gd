class_name Drifter
extends Node








@export var drift_distance: float = 120.0

@export var drift_period: float = 14.0

@export var bob_height: float = 3.0

@export var bob_period: float = 2.2

@export_range(0.0, 1.0) var start_phase: float = 0.0

var _target: Node2D
var _home: Vector2
var _time: float = 0.0


func _ready() -> void :
	_target = get_parent() as Node2D
	if _target == null:
		push_warning("Drifter '%s' needs a Node2D parent." % name)
		set_process(false)
		return
	_home = _target.position
	_time = start_phase * drift_period
	_apply()


func _process(delta: float) -> void :
	if not _target.visible:
		return
	_time += delta
	_apply()


func _apply() -> void :
	var drift: = sin(_time / drift_period * TAU) * drift_distance
	var bob: = sin(_time / bob_period * TAU) * bob_height
	_target.position = _home + Vector2(drift, bob)

	_target.rotation = sin(_time / bob_period * TAU + 1.0) * 0.06
