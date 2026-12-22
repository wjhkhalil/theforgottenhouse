class_name LetterPopup
extends CanvasLayer



signal closed

## How long a letter in cipher takes to turn into plain words.
@export var decipher_seconds: float = 4.0

@onready var _root: Control = %Root
@onready var _paper: Control = %Paper
@onready var _scroll: ScrollContainer = %LetterScroll
@onready var _page: Control = %LetterPage
@onready var _title_label: Label = %LetterTitle
@onready var _body_label: Label = %LetterBody
@onready var _signature_label: Label = %Signature
@onready var _close_button: Button = %CloseButton


func _ready() -> void :
	_root.hide()

	if ScreenSettings.is_phone():
		_body_label.custom_minimum_size.x = 860.0
	_close_button.pressed.connect(close)


var _plain_text: String = ""
var _cipher_text: String = ""
var _decipher: Tween


func is_open() -> bool:
	return _root.visible


func get_letter_text() -> String:
	return _plain_text


func open(title: String, body: String, signature: String, cipher_letter: String = "") -> void :
	_plain_text = body
	_title_label.text = title
	_body_label.text = body
	_signature_label.text = signature
	_signature_label.visible = signature != ""
	_root.show()
	_fit_scroll()
	_start_decipher(cipher_letter)
	_root.modulate.a = 0.0
	create_tween().tween_property(_root, "modulate:a", 1.0, 0.6)
	_close_button.grab_focus()
	AudioManager.play_sfx("paper")



func _fit_scroll() -> void :
	_scroll.scroll_vertical = 0
	_scroll.custom_minimum_size.y = 0.0

	await get_tree().process_frame
	await get_tree().process_frame
	var around_text: = _paper.get_combined_minimum_size().y
	var room_left: = _root.size.y - around_text - 24.0
	_scroll.custom_minimum_size.y = minf(_page.get_combined_minimum_size().y, room_left)


## Shows the letter in cipher, then lets the plain words run down the page.
func _start_decipher(letter: String) -> void :
	if _decipher != null:
		_decipher.kill()
	if letter == "":
		return
	_cipher_text = CipherList.encipher(_plain_text, CipherList.get_shift(letter))
	_show_deciphered(0)
	_decipher = create_tween()
	_decipher.tween_method(_show_deciphered, 0, _plain_text.length(), decipher_seconds).set_delay(1.5)


func _show_deciphered(count: int) -> void :
	_body_label.text = _plain_text.left(count) + _cipher_text.substr(count)


func close() -> void :
	if not is_open():
		return
	AudioManager.play_sfx("click")
	_root.hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void :
	if is_open() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
