extends "res://tests/crane_halt_test.gd"
## Plays House Four, Chapter Five: The Library. Needs a window (no --headless):
##   godot --path . --disable-vsync --max-fps 120 res://tests/library_test.tscn
## Add "-- --screenshots=<folder>" to save pictures.


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	_scene = "res://scenes/library.tscn"
	SaveManager.save_path = "user://library_test.cfg"
	SaveManager.reset_progress()
	get_tree().current_scene = null
	_check_difficulty("long_gallery", "library")
	_check(SaveManager.get_next_chapter("long_gallery").get("id", "") == "library", "It follows the Long Gallery")
	_check(CipherList.encipher("Crane Az!", 2) == "Etcpg Cb!" and CipherList.encipher("Etcpg Cb!", -2) == "Crane Az!", "The cipher works both ways")

	var room := await _open()
	var root := room.get_node("%HiddenObjects")
	var manager: GameManager = room.get_node("%GameManager")
	var hud: Hud = room.get_node("%HUD")
	var cipher: CipherList = room.get_node("CipherList")
	_check(manager.get_total_count() == 28, "28 objects")
	_check(hud.get_entry_text(&"cipher_wheel") == "Cipher Wheel", "The wheel's own name is plain")
	_check(hud.get_entry_text(&"ink_blotter") == "Kpm Dnqvvgt", "The rest of the list is in cipher")
	_check(not cipher.is_wheel_open(), "No wheel before it is found")
	await _shot(room, "1_left", 0)
	await _shot(room, "2_right", 1280)

	await _click(room, root.get_node("ChessKing").global_position)
	_check(hud.get_entry_text(&"chess_king") == "White King", "Finding an object shows its real name")
	await _click(room, root.get_node("CipherWheel").global_position)
	_check(cipher.is_wheel_open(), "Finding the wheel opens it")
	await _shot(room, "3_wheel", 400)

	# A tap on the wheel must not reach the room behind it.
	var misses := manager.wrong_taps
	await _tap(cipher._dial.get_global_rect().get_center())
	_check(manager.wrong_taps == misses, "Taps on the wheel are not wrong taps")
	var forward: Button = cipher._panel.find_child("Forward", true, false)
	await _tap(forward.get_global_rect().get_center())
	_check(cipher.setting == 1, "The arrow turns the wheel")
	await _wait(cipher.settle_seconds + 0.3)
	_check(not cipher.is_page_read(0), "A wrong letter reads nothing")
	await _drag_dial(cipher)
	_check(cipher.setting != 1, "The wheel can be turned by dragging")
	cipher.turn(2 - cipher.setting)
	_check(hud.get_entry_text(&"ink_blotter") == "Ink Blotter" and not cipher.is_page_read(0), "The right letter shows the names at once")
	cipher.turn(1)
	await _wait(0.2)
	_check(hud.get_entry_text(&"ink_blotter") != "Ink Blotter", "Spinning past it is not enough")
	cipher.turn(-1)
	await _wait(cipher.settle_seconds + 0.3)
	_check(cipher.is_page_read(0) and not cipher.is_page_read(1), "Resting on C reads page 1 only")
	cipher.turn(5)
	_check(hud.get_entry_text(&"ink_blotter") == "Ink Blotter", "Page 1 stays plain")
	await _shot(room, "4_page_one", 400)
	cipher._set_open(false)
	await _frames(2)
	_check(cipher._open_button.visible and not cipher.is_wheel_open(), "The wheel can be put away")
	await _tap(cipher._open_button.get_global_rect().get_center())
	_check(cipher.is_wheel_open(), "And taken out again")
	cipher._set_open(false)

	for child in root.get_children():
		var box := child as OpenableContainer
		if box != null and box.required_object != null:
			await _click(room, box.global_position)
			_check(not box.is_open and box.is_locked(), "%s stays locked without its key" % box.name)
	var keypad: KeypadLock = room.get_node("KeypadLock")
	for lock: Array in [["WallSafe", "0150", "3600"], ["SteelCupboard", "1972", "2719"]]:
		var box: OpenableContainer = root.get_node(lock[0])
		await _click(room, box.global_position)
		_check(keypad.is_open(), "%s asks for a code" % box.name)
		await _type(lock[1])
		_check(keypad.is_open() and not box.is_open, "%s refuses %s" % [box.name, lock[1]])
		await _wait(1.2)
		await _type(lock[2])
		await _wait(1.2)
		_check(box.is_open and not keypad.is_open(), "%s opens with %s" % [box.name, lock[2]])

	room = await _open()
	root = room.get_node("%HiddenObjects")
	manager = room.get_node("%GameManager")
	hud = room.get_node("%HUD")
	cipher = room.get_node("CipherList")
	_check(manager.get_found_count() == 2 and cipher.is_wheel_open(), "Progress and the wheel are restored")
	_check(cipher.is_page_read(0) and hud.get_entry_text(&"ink_blotter") == "Ink Blotter" and hud.get_entry_text(&"bell_pull") != "Torn Bell Pull", "Page 1 is still plain, page 2 is not")
	for letter: String in ["W", "L"]:
		cipher.turn(CipherList.get_shift(letter) - cipher.setting)
		await _wait(cipher.settle_seconds + 0.3)
	_check(cipher.is_all_read() and not cipher.is_wheel_open(), "W and L read the last two pages, and the wheel goes away")
	_check(hud.get_entry_text(&"train_order") == "Train Order", "The whole list is plain")

	var completed := [0]
	manager.room_completed.connect(func() -> void: completed[0] += 1)
	for attempt in range(6):
		for child in root.get_children():
			var box := child as OpenableContainer
			if box != null and not box.is_open and not box.is_locked() and not box.needs_code():
				await _click(room, box.global_position)
				await _wait(0.6)
				_check(box.is_open and box.contents.visible, "%s opens" % box.name)
		if attempt < 2:
			await _shot(room, "5_open_left_%d" % attempt, 0)
			await _shot(room, "5_open_middle_%d" % attempt, 640)
			await _shot(room, "5_open_right_%d" % attempt, 1280)
		for child in root.get_children():
			var item := child as HiddenObject
			if item != null and item.visible and not item.is_collected:
				await _click(room, item.global_position)
				_check(item.is_collected, "%s collected" % item.name)
		if manager.is_room_complete:
			break
	_check(manager.get_found_count() == 28 and completed[0] == 1, "Completes exactly once at 28 / 28")
	await _wait(5.0)
	var letter_popup: LetterPopup = room.get_node("%LetterPopup")
	_check(letter_popup.is_open() and letter_popup.get_letter_text().contains("Twenty-four quarters"), "The letter opens")
	await _shot(room, "6_letter", 0)
	await _wait(letter_popup.decipher_seconds + 2.0)
	_check(letter_popup._body_label.text == letter_popup.get_letter_text(), "It turns from cipher into plain words")
	await _shot(room, "7_letter_plain", 0)
	_check(SaveManager.is_chapter_completed("library"), "Completion is saved")
	_check(SaveManager.get_clues("library").size() == 29, "The journal has 28 clues and Toby's memory")

	room = await _open()
	cipher = room.get_node("CipherList")
	_check(not cipher.has_wheel and not cipher.is_page_read(0), "A replay starts in cipher again")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


## Taps a place on the screen, in the same coordinates as the interface.
func _tap(at: Vector2) -> void:
	get_tree().root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
	for pressed: bool in [true, false]:
		var button := InputEventMouseButton.new()
		button.button_index = MOUSE_BUTTON_LEFT
		button.pressed = pressed
		button.position = get_tree().root.get_final_transform() * at
		button.global_position = button.position
		Input.parse_input_event(button)
		await _frames(2)


func _drag_dial(cipher: CipherList) -> void:
	var middle := cipher._dial.size / 2.0
	for i in range(8):
		var motion := InputEventMouseMotion.new()
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		motion.position = middle + Vector2.from_angle(0.1 * (i + 1)) * 80
		motion.relative = motion.position - (middle + Vector2.from_angle(0.1 * i) * 80)
		cipher._dial._gui_input(motion)
	await _frames(1)
