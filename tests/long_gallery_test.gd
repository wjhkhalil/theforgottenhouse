extends "res://tests/crane_halt_test.gd"
## Plays House Four, Chapter Four: The Long Gallery. Needs a window (no --headless):
##   godot --path . --disable-vsync --max-fps 120 res://tests/long_gallery_test.tscn
## Add "-- --screenshots=<folder>" to save pictures.


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	_scene = "res://scenes/long_gallery.tscn"
	SaveManager.save_path = "user://long_gallery_test.cfg"
	SaveManager.reset_progress()
	get_tree().current_scene = null
	_check_difficulty("nursery", "long_gallery")
	_check(SaveManager.get_next_chapter("nursery").get("id", "") == "long_gallery", "It follows the Nursery")

	var room := await _open()
	var root := room.get_node("%HiddenObjects")
	var manager: GameManager = room.get_node("%GameManager")
	var dust: DustSheets = room.get_node("DustSheets")
	_check(manager.get_total_count() == 27, "27 objects")
	await _shot(room, "1_left", 0)
	await _shot(room, "2_middle", 720)
	await _shot(room, "3_right", 1280)

	# A sheet protects what is under it, then the dust does, then it is free.
	var misses := manager.wrong_taps
	var glasses: HiddenObject = root.get_node("OperaGlasses")
	var sheet := _sheet_over(dust, glasses.position)
	await _click(room, glasses.global_position)
	_check(dust.is_off(sheet) and not glasses.is_collected, "The first click only pulls the sheet off")
	await _shot(room, "4_dust", 0)
	await _click(room, glasses.global_position)
	_check(not glasses.is_collected, "Nothing can be taken through the dust")
	await _wait(dust.dust_seconds + 0.2)
	await _click(room, glasses.global_position)
	_check(glasses.is_collected, "It can be taken when the dust has settled")
	_check(manager.wrong_taps == misses, "Sheets and dust are never a wrong tap")

	# Two sheets in a row are fine, a third fills the room.
	await _wait(dust.choke_window)
	var table: OpenableContainer = root.get_node("CardTable")
	await _click(room, table.global_position)
	await _click(room, root.get_node("WreathRibbon").global_position)
	_check(dust.choke_left <= 0.0, "Two sheets do not fill the room")
	await _click(room, root.get_node("MarbleHand").global_position)
	_check(dust.choke_left > 0.0, "Three sheets at once fill the room with dust")
	await _shot(room, "5_choke", 400)
	var footprint: HiddenObject = root.get_node("BareFootprint")
	await _click(room, footprint.global_position)
	_check(not footprint.is_collected and manager.wrong_taps == misses, "Nothing can be found in the thick dust")
	await _wait(dust.choke_seconds + 0.2)
	await _click(room, footprint.global_position)
	_check(footprint.is_collected, "The dust clears")
	await _click(room, table.global_position)
	_check(table.is_open, "The card table opens once its sheet is off")

	for i in range(dust.sheets.size()):
		if not dust.is_off(i):
			dust.pull_sheet(i)
			await _wait(dust.choke_window / 2.0 + 0.1)
	await _wait(dust.dust_seconds)
	_check(dust.choke_left <= 0.0, "Pulling them off slowly never fills the room")
	await _shot(room, "6_bare_left", 0)
	await _shot(room, "7_bare_middle", 720)
	await _shot(room, "8_bare_right", 1280)
	for child in root.get_children():
		var box := child as OpenableContainer
		if box != null and box.required_object != null:
			await _click(room, box.global_position)
			_check(not box.is_open and box.is_locked(), "%s stays locked without its key" % box.name)
	var keypad: KeypadLock = room.get_node("KeypadLock")
	for lock: Array in [["IronChest", "1908", "1874"], ["BlackBox", "0503", "0305"]]:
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
	dust = room.get_node("DustSheets")
	_check(manager.get_found_count() == 2 and root.get_node("CardTable").is_open, "Progress is restored")
	_check(dust.is_off(_sheet_over(dust, root.get_node("CardTable").position)) and not dust.is_off(_sheet_over(dust, root.get_node("MarbleHand").position)),
			"Searched sheets stay off, the others are back")
	for i in range(dust.sheets.size()):
		if not dust.is_off(i):
			dust.pull_sheet(i)
			await _wait(dust.choke_window / 2.0 + 0.1)
	await _wait(dust.dust_seconds)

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
			await _shot(room, "9_open_left_%d" % attempt, 0)
			await _shot(room, "9_open_middle_%d" % attempt, 720)
			await _shot(room, "9_open_right_%d" % attempt, 1280)
		for child in root.get_children():
			var item := child as HiddenObject
			if item != null and item.visible and not item.is_collected:
				await _click(room, item.global_position)
				_check(item.is_collected, "%s collected" % item.name)
		if manager.is_room_complete:
			break
	_check(manager.get_found_count() == 27 and completed[0] == 1, "Completes exactly once at 27 / 27")
	await _wait(5.0)
	var letter: LetterPopup = room.get_node("%LetterPopup")
	_check(letter.is_open() and letter.get_letter_text().contains("nine minutes"), "The letter opens")
	_check(SaveManager.is_chapter_completed("long_gallery"), "Completion is saved")
	_check(SaveManager.get_clues("long_gallery").size() == 28, "The journal has 27 clues and Toby's memory")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _sheet_over(dust: DustSheets, at: Vector2) -> int:
	for i in range(dust.sheets.size()):
		if dust.sheets[i].has_point(at):
			return i
	return -1
