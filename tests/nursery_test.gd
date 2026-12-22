extends "res://tests/crane_halt_test.gd"
## Plays House Four, Chapter Three: The Nursery. Needs a window (no --headless):
##   godot --path . --disable-vsync --max-fps 120 res://tests/nursery_test.tscn
## Add "-- --screenshots=<folder>" to save pictures.


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	_scene = "res://scenes/nursery.tscn"
	SaveManager.save_path = "user://nursery_test.cfg"
	SaveManager.reset_progress()
	get_tree().current_scene = null
	_check_difficulty("servants_hall", "nursery")
	_check(SaveManager.get_next_chapter("servants_hall").get("id", "") == "nursery", "It follows the Servants' Hall")

	var room := await _open()
	var root := room.get_node("%HiddenObjects")
	var manager: GameManager = room.get_node("%GameManager")
	var toys: ClockworkToys = room.get_node("ClockworkToys")
	_check(manager.get_total_count() == 26 and toys.get_toy_count() == 6, "26 objects, 6 toys")
	await _shot(room, "1_left", 0)
	await _shot(room, "2_right", 620)

	# Toys walk, stay on their paths, and carry their objects with them.
	var before := toys._positions.duplicate()
	Engine.time_scale = 6.0
	var inside := true
	for i in range(240):
		await get_tree().process_frame
		for toy in range(6):
			inside = inside and toys._positions[toy].x > toys.path_starts[toy].x - 20 and toys._positions[toy].x < toys.path_ends[toy].x + 20
	Engine.time_scale = 1.0
	_check(inside and before != toys._positions, "The toys wander and stay on their paths")

	# Catching, one at a time.
	var badge: HiddenObject = root.get_node("ManagersBadge")
	var catch: HiddenObject = root.get_node("WindowCatch")
	var misses := manager.wrong_taps
	await _click(room, badge.global_position)
	_check(toys.held == 2 and not badge.is_collected, "The first click catches the elephant, and takes nothing")
	await _shot(room, "3_held", 200)
	await _click(room, toys.get_toy_position(4))
	_check(toys.held == 4 and not badge.input_pickable, "Catching the clown lets the elephant go")
	await _wait(toys.hold_seconds + 0.3)
	_check(toys.held == -1 and not catch.input_pickable, "The clown wriggles free")
	_check(manager.wrong_taps == misses, "Catching toys is never a wrong tap")
	await _click(room, toys.get_toy_position(2))
	await _click(room, badge.global_position)
	_check(badge.is_collected and toys.has_run_down(2), "A second click takes the badge, and the elephant runs down")

	for child in root.get_children():
		var box := child as OpenableContainer
		if box != null and box.required_object != null:
			await _click(room, box.global_position)
			_check(not box.is_open and box.is_locked(), "%s stays locked without its key" % box.name)
	var keypad: KeypadLock = room.get_node("KeypadLock")
	for lock: Array in [["MoneyBox", "1942", "1936"], ["Strongbox", "1985", "2240"]]:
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
	toys = room.get_node("ClockworkToys")
	_check(manager.get_found_count() == 1 and toys.has_run_down(2) and not toys.has_run_down(0), "Progress is restored, and the elephant stays run down")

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
			await _shot(room, "4_open_left_%d" % attempt, 0)
			await _shot(room, "5_open_right_%d" % attempt, 620)
		for child in root.get_children():
			var item := child as HiddenObject
			if item != null and item.visible and not item.is_collected:
				var toy := toys._objects.find(item)
				if toy >= 0:
					await _click(room, toys.get_toy_position(toy))
				await _click(room, item.global_position)
				_check(item.is_collected, "%s collected" % item.name)
		if manager.is_room_complete:
			break
	_check(manager.get_found_count() == 26 and completed[0] == 1, "Completes exactly once at 26 / 26")
	await _wait(5.0)
	var letter: LetterPopup = room.get_node("%LetterPopup")
	_check(letter.is_open() and letter.get_letter_text().contains("The dead do not take trains"), "The letter opens")
	_check(SaveManager.is_chapter_completed("nursery"), "Completion is saved")
	_check(SaveManager.get_clues("nursery").size() == 27, "The journal has 26 clues and Toby's memory")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)
