extends Node










const PHONE_UI_SCALE: = 1.35


func _ready() -> void :
	if is_phone():
		var window: = get_window()
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		window.content_scale_factor = PHONE_UI_SCALE



func is_phone() -> bool:
	return OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()\
	or OS.get_cmdline_user_args().has("--phone")
