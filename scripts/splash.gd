extends Control











const MAIN_MENU_SCENE: = "res://scenes/main_menu.tscn"


const TITLE_IN: = 1.2
const TITLE_START_SCALE: = 1.12

const HOLD: = 1.8
const FADE_OUT: = 0.8
const SKIP_FADE_OUT: = 0.25

## During an event the usual house turns into the event's picture this slowly.
const HOLIDAY_FADE: = 1.6

const GLOW: = Color(1.18, 1.14, 1.06)
const GLOW_PERIOD: = 1.4

@onready var _title: TextureRect = %Title

var _tween: Tween
var _glow: Tween
var _leaving: bool = false
var _leave_requested: bool = false
var _online_ready: bool = false
var _connection_dialog: AcceptDialog
var _previous_aspect: Window.ContentScaleAspect


func _ready() -> void :
	_previous_aspect = get_window().content_scale_aspect
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	_connection_dialog = AcceptDialog.new()
	_connection_dialog.title = "Internet connection required"
	_connection_dialog.ok_button_text = "Retry"
	_connection_dialog.confirmed.connect(_on_connection_retry)
	add_child(_connection_dialog)
	_title.modulate.a = 0.0
	_title.scale = Vector2.ONE * TITLE_START_SCALE
	_title.resized.connect(_center_title_pivot)
	_center_title_pivot()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_title, "modulate:a", 1.0, TITLE_IN)
	_tween.tween_property(_title, "scale", Vector2.ONE, TITLE_IN)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.chain().tween_callback(_start_glow)
	_tween.chain().tween_interval(HOLD)
	_tween.chain().tween_callback(_leave.bind(FADE_OUT))
	if HolidayEvent.is_active():
		_show_holiday_look()
	_start_connection_check()


## The boot picture can't follow the calendar, so start from the usual house
## and let it turn into the event's picture.
func _show_holiday_look() -> void :
	var backdrop: Control = %HolidayBackdrop
	var subtitle: Label = %HolidayTitle
	backdrop.look = HolidayEvent.get_current()["look"]
	subtitle.text = HolidayEvent.get_current()["house"]["title"]
	_title.anchor_top = 0.62
	_title.anchor_bottom = 0.84
	for item: Control in [backdrop, subtitle]:
		item.modulate.a = 0.0
		item.show()
	var fade: = create_tween()
	fade.tween_property(backdrop, "modulate:a", 1.0, HOLIDAY_FADE)
	fade.parallel().tween_property(subtitle, "modulate:a", 1.0, 0.9).set_delay(0.9)


func _center_title_pivot() -> void :
	_title.pivot_offset = _title.size / 2.0


func _start_glow() -> void :
	_glow = create_tween().set_loops()
	_glow.tween_property(_title, "modulate", GLOW, GLOW_PERIOD / 2.0)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_glow.tween_property(_title, "modulate", Color.WHITE, GLOW_PERIOD / 2.0)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _input(event: InputEvent) -> void :
	if not _online_ready:
		return
	var pressed: = (event is InputEventMouseButton or event is InputEventScreenTouch\
	or event is InputEventKey) and event.is_pressed()
	if pressed:
		get_viewport().set_input_as_handled()
		_leave(SKIP_FADE_OUT)



func _leave(duration: float) -> void :
	if _leaving:
		return
	if not _online_ready:
		_leave_requested = true
		return
	_leaving = true
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, duration)
	_tween.tween_callback(_open_menu)


func _open_menu() -> void :
	if not _online_ready:
		_leave_requested = true
		return
	if _glow and _glow.is_valid():
		_glow.kill()
	get_window().content_scale_aspect = _previous_aspect
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _start_connection_check() -> void:
	if LevelLoader.online_check_completed.is_connected(_on_startup_connection_checked):
		LevelLoader.online_check_completed.disconnect(_on_startup_connection_checked)
	LevelLoader.online_check_completed.connect(_on_startup_connection_checked, CONNECT_ONE_SHOT)
	LevelLoader.check_online(String(SaveManager.CHAPTERS[0]["id"]))


func _on_startup_connection_checked(_chapter_id: String, success: bool, reason: String) -> void:
	if success:
		_online_ready = true
		if _connection_dialog.visible:
			_connection_dialog.hide()
		if _leave_requested:
			_leave(FADE_OUT)
		return
	_connection_dialog.dialog_text = "An internet connection is required to play.\n%s\nConnect and tap Retry." % reason
	_connection_dialog.get_ok_button().disabled = false
	_connection_dialog.popup_centered()


func _on_connection_retry() -> void:
	_online_ready = false
	_connection_dialog.dialog_text = "Checking your internet connection…"
	_connection_dialog.get_ok_button().disabled = true
	_connection_dialog.popup_centered()
	_start_connection_check()
