class_name MidnightClock
extends Node2D
## The hands of the great clock in the Holiday Special's last room. Place this
## node in the middle of the clock face. While the player searches there is only
## an hour hand, trembling. When the room is complete the minute hand returns
## and moves from 11:59 to midnight.

@export var radius: float = 78.0

## 0 = one minute to midnight, 1 = midnight (exposed for the automated test).
var progress: float = 0.0
var _has_minute_hand: bool = false
var _glow: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	add_to_group("room_effects")


func start_effect() -> void:
	pass


## Called by the room when every object has been found.
func fade_out() -> void:
	_has_minute_hand = true
	var tween := create_tween()
	# Let the player read the last clue, then clear it away from the clock face.
	tween.tween_interval(3.2)
	tween.tween_callback(_hide_message)
	tween.tween_interval(0.5)
	tween.tween_property(self, "progress", 1.0, 0.5).set_trans(Tween.TRANS_BACK)
	tween.tween_callback(AudioManager.play_sfx.bind("unlock"))
	tween.tween_property(self, "_glow", 1.0, 0.9)


func _hide_message() -> void:
	var popup := owner.get_node_or_null("%Notification") if owner != null else null
	if popup != null:
		popup.hide_now()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if _glow > 0.0:
		for i in range(6):
			draw_circle(Vector2.ZERO, radius * (1.0 + i * 0.35), Color(1, 0.85, 0.5, 0.07 * _glow))
	var ink := Color(0.08, 0.07, 0.1)
	var tremble := 0.0 if _has_minute_hand else sin(_time * 9.0) * 0.012
	var hour := Vector2.UP.rotated(-0.05 * (1.0 - progress) + tremble)
	draw_line(-hour * 10, hour * radius * 0.55, ink, 7.0, true)
	if _has_minute_hand:
		var minute := Vector2.UP.rotated(-TAU / 60.0 * (1.0 - progress))
		draw_line(-minute * 14, minute * radius * 0.86, ink, 4.0, true)
	draw_circle(Vector2.ZERO, 7, Color(0.72, 0.56, 0.28))
