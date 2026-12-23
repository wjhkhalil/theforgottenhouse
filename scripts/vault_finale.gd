class_name VaultFinale
extends Node2D
## The end of House Four, played when the last object is found: Lavinia comes to the top of the
## vault steps, and behind her eight lanterns come across the lawn, one after another.
## LevelData.victory_delay_seconds must leave time for it.

## The open doorway at the top of the steps.
@export var doorway: Rect2 = Rect2(52, 112, 130, 214)
## How far below the top of the doorway the lanterns cross the lawn.
@export var lantern_drop: float = 96.0
@export var seconds: float = 6.5
@export var lanterns: int = 8

var progress: float = 0.0


func _ready() -> void:
	add_to_group("room_effects")


func fade_out() -> void:
	var camera := get_node_or_null("../RoomCamera") as RoomCamera
	if camera != null:
		camera.focus_on(doorway.get_center())
	AudioManager.play_sfx("vault_ending")
	create_tween().tween_method(_set_progress, 0.0, 1.0, seconds)


func _set_progress(value: float) -> void:
	progress = value
	queue_redraw()


func _draw() -> void:
	if progress <= 0.0:
		return
	var foot := Vector2(doorway.get_center().x + 8, doorway.end.y - 2)
	for i in range(lanterns):
		var shown := smoothstep(0.35 + i * 0.065, 0.43 + i * 0.065, progress)
		if shown <= 0.0:
			continue
		var at := doorway.position + Vector2(13 + i * 15, lantern_drop + (i * 37) % 46 + sin(progress * 24.0 + i) * 2.0)
		for ring in range(4):
			draw_circle(at, 4.0 + ring * 5.0, Color(1.0, 0.8, 0.4, 0.13 * shown))
		draw_circle(at, 3.4, Color(1.0, 0.92, 0.7, shown))
	# An old lady with a stick, black against the sky.
	var here := smoothstep(0.02, 0.22, progress)
	var black := Color(0.03, 0.03, 0.05, here)
	foot.y += (1.0 - here) * 16.0
	draw_colored_polygon(PackedVector2Array([foot + Vector2(-27, 0), foot + Vector2(-13, -78), foot + Vector2(-15, -112), foot + Vector2(15, -112),
			foot + Vector2(13, -78), foot + Vector2(27, 0)]), black)
	PlaceholderArt.draw_ellipse(self, foot + Vector2(0, -128), 11, 14, black)
	PlaceholderArt.draw_ellipse(self, foot + Vector2(3, -139), 14, 9, black)
	draw_line(foot + Vector2(12, -100), foot + Vector2(29, -66), black, 7.0)
	draw_line(foot + Vector2(30, -70), foot + Vector2(34, 0), black, 3.0)
	draw_circle(foot + Vector2(30, -67), 4.5, Color(0.6, 0.62, 0.66, here))
	# The rim of light round her once the lanterns are close.
	var rim := smoothstep(0.75, 1.0, progress)
	draw_polyline(PackedVector2Array([foot + Vector2(-27, 0), foot + Vector2(-13, -78), foot + Vector2(-15, -112)]), Color(1.0, 0.8, 0.45, 0.8 * rim), 2.0, true)
	draw_polyline(PackedVector2Array([foot + Vector2(27, 0), foot + Vector2(13, -78), foot + Vector2(15, -112)]), Color(1.0, 0.8, 0.45, 0.8 * rim), 2.0, true)
