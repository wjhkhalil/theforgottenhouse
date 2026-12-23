extends CanvasLayer
## Small "preparing this room" overlay shown while a level pack downloads.
## Covers the whole screen so the menu cannot be clicked mid-download.

var _started: float = 0.0

@onready var _root: Control = %Root
@onready var _title: Label = %Title
@onready var _bar: ProgressBar = %Bar
@onready var _detail: Label = %Detail
@onready var _cancel: Button = %Cancel

signal cancelled


func _ready() -> void :
	_root.hide()
	_cancel.pressed.connect(func() -> void: cancelled.emit())


## Elapsed time, so a slow connection shows movement even between chunks.
func _process(_delta: float) -> void :
	if _root.visible and _started > 0 and _bar.value < _bar.max_value:
		_detail.text = "%s / %s  (%.0fs)" % [
			_mb(int(_bar.value)), _mb(int(_bar.max_value)), Time.get_ticks_msec() / 1000.0 - _started]


func open(title: String, detail: String = "") -> void :
	_root.show()
	_title.text = title
	_detail.text = detail
	_bar.value = 0
	_started = Time.get_ticks_msec() / 1000.0


func set_progress(received: int, total: int) -> void :
	if total > 0:
		_bar.max_value = total
		_bar.value = received
		_detail.text = "%s / %s" % [_mb(received), _mb(total)]
	else:
		_bar.value = 0
		_detail.text = _mb(received)


func show_message(text: String) -> void :
	_started = 0.0  # stop the timer, or it writes over this message
	_detail.text = text
	_bar.value = 0


func close() -> void :
	_root.hide()


static func _mb(bytes: int) -> String:
	if bytes < 1048576:
		return "%d KB" % int(bytes / 1024.0)
	return "%.1f MB" % (bytes / 1048576.0)
