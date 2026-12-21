@tool
class_name PlaceholderVisual
extends Node2D



@export var style: HiddenObjectData.PlaceholderStyle = HiddenObjectData.PlaceholderStyle.GENERIC:
	set(value):
		style = value
		queue_redraw()


func _draw() -> void :
	PlaceholderArt.draw_object(self, style)
