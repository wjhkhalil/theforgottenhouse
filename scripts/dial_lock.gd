class_name DialLock
extends KeypadLock
## A turning dial in place of the number keys. Turn it (drag, the arrows, or the arrow keys) to a
## number from 0 to 39 and press Set. After the last number the lock is tried at once.
## Codes are written as two digits for each number: "071112" is 7, then 11, then 12.

const NUMBERS := 40

var _dial: DialFace


func open(title: String, prompt: String, code: String, hint_first: String, hint_second: String,
		hint_first_after: int = 2, hint_second_after: int = 4, cancel_text: String = "") -> void:
	super(title, prompt, code, hint_first, hint_second, hint_first_after, hint_second_after, cancel_text)
	_message_label.text = "Set %d numbers, from 0 to %d." % [_code.length() / 2, NUMBERS - 1]
	_dial.number = 0


func get_number() -> int:
	return _dial.number


func turn(steps: int) -> void:
	_dial.number = posmod(_dial.number + steps, NUMBERS)
	AudioManager.play_sfx("dial_tick", "keypress")
	_update_display()


## Stores the number the dial points at.
func set_number() -> void:
	if _entered.length() >= _code.length():
		return
	_entered += "%02d" % _dial.number
	AudioManager.play_sfx("dial_set", "click")
	_update_display()
	if _entered.length() >= _code.length():
		submit()


func _build_buttons() -> void:
	_button_grid.columns = 1
	_dial = DialFace.new()
	_dial.turned.connect(turn)
	_dial.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button_grid.add_child(_dial)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	_button_grid.add_child(row)
	for entry: Array in [["<", turn.bind(-1)], ["Set", set_number], [">", turn.bind(1)], ["Clear", clear_entry]]:
		var button := Button.new()
		button.text = entry[0]
		button.name = "Dial" + ("Back" if entry[0] == "<" else "Forward" if entry[0] == ">" else String(entry[0]))
		button.custom_minimum_size = Vector2(74, 52)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(entry[1])
		row.add_child(button)


func _update_display() -> void:
	var shown := PackedStringArray()
	for i in range(_code.length() / 2):
		shown.append(_entered.substr(i * 2, 2) if _entered.length() > i * 2 else "__")
	_display_label.text = "  ".join(shown)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not is_open() or key == null or not key.pressed:
		return
	match key.keycode:
		KEY_LEFT:
			turn(-1)
		KEY_RIGHT:
			turn(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if not key.echo:
				set_number()
		KEY_BACKSPACE:
			clear_entry()
		_:
			return
	get_viewport().set_input_as_handled()
