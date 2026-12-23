class_name CipherList
extends Node
## The object list is written in cipher, on several pages. Each page was written with the wheel set
## to a different letter: with the wheel on "C", every A became a C, every B a D, and so on.
## Once the wheel has been found it opens at the bottom of the screen. Turning it rewrites the whole
## list at once. Leave it on the right letter for a moment, and that page stays in plain words.
## Any object can be found without reading its name, and finding it also shows its name.

signal notice(title: String, message: String, wrong_sound: bool)
signal page_read(index: int)

## The object that switches the wheel on. Its own name is never in cipher.
@export var wheel_id: StringName = &""
## The right letter for each page.
@export var page_letters: PackedStringArray = PackedStringArray()
## The object ids on each page.
@export var pages: Array[PackedStringArray] = []
## The wheel must rest on the right letter for this long, so spinning past it is not enough.
@export var settle_seconds: float = 1.0

## 0 means A stands for A, 1 means A was written as B, up to 25.
var setting: int = 0
var has_wheel: bool = false

var _read: Array[bool] = []
var _headings: Array[Label] = []
var _names: Dictionary = {}
var _rest: float = 0.0
var _started: bool = false
var _layer: CanvasLayer
var _panel: PanelContainer
var _open_button: Button
var _dial: CipherDial
var _letter_label: Label

@onready var _hud: Hud = %HUD
@onready var _manager: GameManager = %GameManager


static func get_shift(letter: String) -> int:
	return letter.to_upper().unicode_at(0) - 65


static func encipher(text: String, shift: int) -> String:
	var result := ""
	for i in range(text.length()):
		var code := text.unicode_at(i)
		if code >= 65 and code <= 90:
			code = 65 + posmod(code - 65 + shift, 26)
		elif code >= 97 and code <= 122:
			code = 97 + posmod(code - 97 + shift, 26)
		result += String.chr(code)
	return result


func _ready() -> void:
	add_to_group("room_effects")
	_build_wheel()
	_layer.hide()


func start_effect() -> void:
	if _started:
		return
	_started = true
	for item in _manager.hidden_objects:
		_names[item.data.object_id] = item.data.display_name
	has_wheel = _manager.collected_ids.has(wheel_id)
	for i in range(pages.size()):
		# A new game has no wheel yet, so anything read last time is forgotten.
		if not has_wheel:
			SaveManager.set_flag(_flag(i), false)
		_read.append(has_wheel and SaveManager.get_flag(_flag(i)))
		_headings.append(_hud.add_entry_group("", pages[i]))
	_manager.object_collected.connect(_on_object_collected)
	_layer.visible = has_wheel
	_set_open(has_wheel and not is_all_read())
	_refresh()


func fade_out() -> void:
	_layer.hide()


func is_page_read(index: int) -> bool:
	return _read[index]


func is_all_read() -> bool:
	return not _read.has(false)


func is_wheel_open() -> bool:
	return _layer.visible and _panel.visible


func turn(steps: int) -> void:
	setting = posmod(setting + steps, 26)
	_rest = 0.0
	AudioManager.play_sfx("dial_tick", "keypress")
	_refresh()


func _process(delta: float) -> void:
	if not _started or not is_wheel_open():
		return
	_rest += delta
	if _rest < settle_seconds:
		return
	for i in range(pages.size()):
		if not _read[i] and setting == get_shift(page_letters[i]):
			_read_page(i)
			return


func _read_page(index: int) -> void:
	_read[index] = true
	SaveManager.set_flag(_flag(index))
	AudioManager.play_sfx("unlock")
	Haptics.open()
	_refresh()
	if is_all_read():
		_layer.hide()
		notice.emit("The whole list is plain", "Every page can be read now. You put the wheel away.", false)
	else:
		notice.emit("Page %d makes sense!" % (index + 1), "The letters fall into place. That page will stay readable. On to the next one.", false)
	page_read.emit(index)


func _on_object_collected(data: HiddenObjectData) -> void:
	if data.object_id != wheel_id:
		return
	has_wheel = true
	_layer.show()
	_set_open(true)


## Rewrites the list the way it looks through the wheel right now.
func _refresh() -> void:
	for i in range(pages.size()):
		_headings[i].text = "Page %d" % (i + 1) + ("" if _read[i] else "  (in cipher)")
		var shift := get_shift(page_letters[i]) - setting
		for id in pages[i]:
			var plain: String = _names.get(StringName(id), "")
			_hud.set_entry_text(StringName(id), plain if _read[i] else encipher(plain, shift), _read[i])
	_dial.setting = setting
	_letter_label.text = "A = " + String.chr(65 + setting)


func _flag(index: int) -> String:
	return "cipher_%s_%d" % [wheel_id, index]


func _set_open(open: bool) -> void:
	_panel.visible = open
	_open_button.visible = not open
	_rest = 0.0


func _build_wheel() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 2
	add_child(_layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = load("res://resources/ui/game_theme.tres")
	_layer.add_child(root)

	_open_button = Button.new()
	_open_button.text = "Wheel"
	_open_button.name = "OpenWheel"
	_open_button.focus_mode = Control.FOCUS_NONE
	_open_button.custom_minimum_size = Vector2(92, 56)
	_open_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE)
	_open_button.position += Vector2(96, -14)
	_open_button.pressed.connect(_set_open.bind(true))
	root.add_child(_open_button)

	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color(0.07, 0.08, 0.13, 0.95)
	paper.border_color = Color(0.6, 0.48, 0.32)
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(10)
	paper.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", paper)
	root.add_child(_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_panel.add_child(row)
	_dial = CipherDial.new()
	_dial.turned.connect(turn)
	row.add_child(_dial)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 8)
	row.add_child(column)
	_letter_label = Label.new()
	_letter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_letter_label.add_theme_font_size_override("font_size", 26)
	column.add_child(_letter_label)
	var arrows := HBoxContainer.new()
	arrows.add_theme_constant_override("separation", 8)
	column.add_child(arrows)
	for step: int in [-1, 1]:
		var button := _make_button("<" if step < 0 else ">", turn.bind(step))
		button.name = "Back" if step < 0 else "Forward"
		arrows.add_child(button)
	column.add_child(_make_button("Put Away", _set_open.bind(false)))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.position += Vector2(96, -14)


func _make_button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(60, 52)
	button.pressed.connect(action)
	return button
