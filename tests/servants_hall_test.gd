extends "res://tests/crane_halt_test.gd"
## Plays House Four, Chapter Two: The Servants' Hall. Needs a window (no --headless):
##   godot --path . res://tests/servants_hall_test.tscn
## Add "-- --screenshots=<folder>" to save pictures.


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	_scene = "res://scenes/servants_hall.tscn"
	SaveManager.save_path = "user://servants_hall_test.cfg"
	SaveManager.reset_progress()
	get_tree().current_scene = null
	_check_difficulty("crane_halt", "servants_hall")
	_check(SaveManager.get_next_chapter("crane_halt").get("id", "") == "servants_hall", "It follows Crane Halt")

	var room := await _open()
	var root := room.get_node("%HiddenObjects")
	var manager: GameManager = room.get_node("%GameManager")
	var hud: Hud = room.get_node("%HUD")
	_check(manager.get_total_count() == 25, "25 objects")
	_check(hud._entries.size() == 25 and hud._entries.values().all(func(entry: Dictionary) -> bool:
			return entry.icon.silhouette and entry.icon.tooltip_text == "" and entry.name_label.text == "???"), "The list shows 25 shapes and no names")
	await _shot(room, "1_left", 0)
	await _shot(room, "2_right", 620)

	# Ordinary kitchen things are not on the list.
	for thing: Array in ServantsHallArt.CLUTTER:
		var misses := manager.wrong_taps
		await _click(room, Vector2(thing[1], thing[2]))
		_check(manager.wrong_taps == misses + 1, "Clutter at %d, %d is a wrong tap" % [thing[1], thing[2]])

	for child in root.get_children():
		var box := child as OpenableContainer
		if box != null and box.required_object != null:
			await _click(room, box.global_position)
			_check(not box.is_open and box.is_locked(), "%s stays locked without its key" % box.name)
	var keypad: KeypadLock = room.get_node("KeypadLock")
	for lock: Array in [["HousekeepersDesk", "1961", "1955"], ["KeyCupboard", "0945", "2145"]]:
		var box: OpenableContainer = root.get_node(lock[0])
		await _click(room, box.global_position)
		_check(keypad.is_open(), "%s asks for a code" % box.name)
		await _type(lock[1])
		_check(keypad.is_open() and not box.is_open, "%s refuses %s" % [box.name, lock[1]])
		await _wait(1.2)
		await _type(lock[2])
		await _wait(1.2)
		_check(box.is_open and not keypad.is_open(), "%s opens with %s" % [box.name, lock[2]])

	await _click(room, root.get_node("JamJar").global_position)
	_check(hud.get_entry_text(&"jam_jar") == "Jam Jar", "Finding something reveals its name")
	room = await _open()
	root = room.get_node("%HiddenObjects")
	manager = room.get_node("%GameManager")
	hud = room.get_node("%HUD")
	_check(manager.get_found_count() == 1 and hud.get_entry_text(&"jam_jar") == "Jam Jar" and hud.get_entry_text(&"maids_cap") == "???", "Progress is restored, other names stay hidden")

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
			await _shot(room, "3_open_left_%d" % attempt, 0)
			await _shot(room, "4_open_right_%d" % attempt, 620)
		for child in root.get_children():
			var item := child as HiddenObject
			if item != null and item.visible and not item.is_collected:
				await _click(room, item.global_position)
				_check(item.is_collected, "%s collected" % item.name)
		if manager.is_room_complete:
			break
	_check(manager.get_found_count() == 25 and completed[0] == 1, "Completes exactly once at 25 / 25")
	await _wait(5.0)
	var letter: LetterPopup = room.get_node("%LetterPopup")
	_check(letter.is_open() and letter.get_letter_text().contains("He said thank you"), "The letter opens")
	_check(SaveManager.is_chapter_completed("servants_hall"), "Completion is saved")
	_check(SaveManager.get_clues("servants_hall").size() == 26, "The journal has 25 clues and Toby's memory")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)
