extends Node








const FOUND_MS: = 35
const OPEN_MS: = 25
const WRONG_MS: = 60
const TAP_MS: = 12
const COMPLETE_MS: = 120



func is_available() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web")



func found() -> void :
	_pulse(FOUND_MS)



func open() -> void :
	_pulse(OPEN_MS)



func wrong() -> void :
	_pulse(WRONG_MS)



func tap() -> void :
	_pulse(TAP_MS)



func complete() -> void :
	_pulse(COMPLETE_MS)


func _pulse(milliseconds: int) -> void :
	if not SaveManager.vibration_enabled:
		return
	Input.vibrate_handheld(milliseconds)
