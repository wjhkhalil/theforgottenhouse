extends Node
## Plays the Holiday Special with real mouse clicks. Needs a window (no --headless):
##   godot --path . res://tests/holiday_test.tscn
## Uses its own save file, so your real save is never touched.

const MENU := "res://scenes/main_menu.tscn"
var _failed := 0
var _passed := 0


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.save_path = "user://holiday_test.cfg"
	SaveManager.reset_progress()
	# Stay alive while scenes change.
	get_tree().current_scene = null

	for day: Array in [["2026-12-23", false], ["2026-12-24", true], ["2026-12-31", true], ["2027-01-01", true],
			["2027-01-10", true], ["2027-01-11", false], ["2026-06-01", false]]:
		HolidayEvent.date_override = day[0]
		var shown := (await _open(MENU)).get_node("%HolidayButton") as Button
		_check(shown.visible == day[1], "%s: button %s" % [day[0], "shown" if day[1] else "hidden"])
		var current := get_tree().current_scene
		_check(current.get_node("%HolidayBackdrop").visible == day[1] and current.get_node("Background").visible != day[1]
				and current.get_node("%PlayButton").is_visible_in_tree(), "%s: %s menu look" % [day[0], "winter" if day[1] else "normal"])

	HolidayEvent.date_override = "2026-12-25"
	var menu := await _open(MENU)
	menu.get_node("%HolidayButton").pressed.emit()
	await _frames(15)
	var room := get_tree().current_scene
	_check(room.scene_file_path == "res://scenes/snowy_porch.tscn", "Button opens the porch")
	var frost: FrostCover = room.get_node("FrostCover")
	frost.hold(true)
	var root := room.get_node("%HiddenObjects")
	var manager: GameManager = room.get_node("%GameManager")
	_check(manager.get_total_count() == 8, "8 objects")

	# Frost: the first click wipes, the second collects.
	var bauble: HiddenObject = root.get_node("CrackedBauble")
	frost.hold(false)
	frost.frost_object(bauble)
	await _click(bauble.global_position)
	_check(not bauble.is_collected and not frost.is_frosted(bauble), "First click only wipes the frost")
	frost.hold(true)
	await _click(bauble.global_position)
	_check(bauble.is_collected, "Second click collects")

	# Leaving and coming back keeps progress, without a Continue button.
	menu = await _open(MENU)
	_check(not menu.get_node("%ContinueButton").visible, "Holiday progress doesn't show Continue")
	menu.get_node("%HolidayButton").pressed.emit()
	await _frames(15)
	room = get_tree().current_scene
	room.get_node("FrostCover").hold(true)
	root = room.get_node("%HiddenObjects")
	manager = room.get_node("%GameManager")
	_check(manager.get_found_count() == 1, "Progress is restored")

	for child in root.get_children():
		if child is OpenableContainer:
			for i in range(child.hits_to_open):
				_check(not child.contents.visible, "%s is still closed" % child.name)
				await _click(child.global_position)
				await get_tree().create_timer(0.3).timeout
			_check(child.is_open and child.contents.visible, "%s opens" % child.name)
	for child in root.get_children():
		if child is HiddenObject and not child.is_collected:
			await _click(child.global_position)
			_check(child.is_collected, "%s can be collected" % child.name)
	_check(manager.is_room_complete, "Room complete")
	await get_tree().create_timer(4.5).timeout
	_check(room.get_node("%VictoryScreen").is_open() and room.get_node("%LetterPopup").is_open(), "Victory screen and letter open")
	_check(SaveManager.is_chapter_completed("snowy_porch"), "Porch is saved as completed")

	# --- Part Two, opened from the porch's Continue button ---
	room.get_node("%LetterPopup").get_node("%CloseButton").pressed.emit()
	await _frames(3)
	_check(room.get_node("%VictoryScreen").get_node("%ContinueButton").visible, "The porch offers Part Two")
	room.get_node("%VictoryScreen").get_node("%ContinueButton").pressed.emit()
	await _frames(15)
	room = get_tree().current_scene
	_check(room.scene_file_path == "res://scenes/christmas_parlour.tscn", "Continue opens the parlour")
	root = room.get_node("%HiddenObjects")
	manager = room.get_node("%GameManager")
	_check(manager.get_total_count() == 8, "Parlour has 8 objects")
	var chest: OpenableContainer = root.get_node("ToyChest")
	await _click(chest.global_position)
	_check(not chest.is_open, "Toy chest is locked without its key")
	var cuts: PowerCuts = room.get_node("PowerCuts")
	cuts.cut_power()
	await _click(root.get_node("Nutcracker").global_position)
	_check(root.get_node("Nutcracker").is_collected, "Objects can be found while the lights are out")
	cuts.restore_power()
	await _click(root.get_node("GiftBox").global_position)
	await get_tree().create_timer(0.4).timeout
	await _click(root.get_node("ToyChestKey").global_position)
	_check(root.get_node("ToyChestKey").is_collected, "The present holds the chest key")
	await _click(chest.global_position)
	await get_tree().create_timer(0.4).timeout
	_check(chest.is_open, "The key opens the toy chest")
	for child in root.get_children():
		if child is HiddenObject and not child.is_collected:
			await _click(child.global_position)
			_check(child.is_collected, "%s can be collected" % child.name)
	await get_tree().create_timer(4.5).timeout
	_check(room.get_node("%LetterPopup").is_open() and SaveManager.is_chapter_completed("christmas_parlour"), "Parlour is completed and saved")

	# --- Part Three ---
	room.get_node("%LetterPopup").get_node("%CloseButton").pressed.emit()
	await _frames(3)
	room.get_node("%VictoryScreen").get_node("%ContinueButton").pressed.emit()
	await _frames(15)
	room = get_tree().current_scene
	_check(room.scene_file_path == "res://scenes/winter_kitchen.tscn", "Continue opens winter_kitchen")
	root = room.get_node("%HiddenObjects")
	_check(room.get_node("%GameManager").get_total_count() == 8, "winter_kitchen has 8 objects")
	await _click(root.get_node("Pantry").global_position)
	_check(not root.get_node("Pantry").is_open, "Pantry is locked without its key")
	await _click(root.get_node("BiscuitJar").global_position)
	await get_tree().create_timer(0.4).timeout
	await _click(root.get_node("PantryKey").global_position)
	_check(root.get_node("PantryKey").is_collected, "BiscuitJar holds the key")
	await _click(root.get_node("Pantry").global_position)
	await get_tree().create_timer(0.4).timeout
	_check(root.get_node("Pantry").is_open, "The key opens Pantry")
	for child in root.get_children():
		if child is HiddenObject and not child.is_collected:
			await _click(child.global_position)
			_check(child.is_collected, "%s can be collected" % child.name)
	await get_tree().create_timer(4.5).timeout
	_check(room.get_node("%LetterPopup").is_open() and SaveManager.is_chapter_completed("winter_kitchen"), "winter_kitchen is completed and saved")

	# --- Part Four ---
	room.get_node("%LetterPopup").get_node("%CloseButton").pressed.emit()
	await _frames(3)
	room.get_node("%VictoryScreen").get_node("%ContinueButton").pressed.emit()
	await _frames(15)
	room = get_tree().current_scene
	_check(room.scene_file_path == "res://scenes/elsies_bedroom.tscn", "Continue opens elsies_bedroom")
	root = room.get_node("%HiddenObjects")
	_check(room.get_node("%GameManager").get_total_count() == 8, "elsies_bedroom has 8 objects")
	await _click(root.get_node("DollsHouse").global_position)
	_check(not root.get_node("DollsHouse").is_open, "DollsHouse is locked without its key")
	await _click(root.get_node("MusicBox").global_position)
	await get_tree().create_timer(0.4).timeout
	await _click(root.get_node("DollsHouseKey").global_position)
	_check(root.get_node("DollsHouseKey").is_collected, "MusicBox holds the key")
	await _click(root.get_node("DollsHouse").global_position)
	await get_tree().create_timer(0.4).timeout
	_check(root.get_node("DollsHouse").is_open, "The key opens DollsHouse")
	var alikes: LookAlikes = room.get_node("LookAlikes")
	_check(alikes.decoy_count() == 3, "Three false stars")
	await _click(alikes.get_decoy_position(0))
	_check(alikes.is_frozen() and not root.get_node("PaperStar").is_collected, "A false star is refused")
	alikes.end_freeze()
	for child in root.get_children():
		if child is HiddenObject and not child.is_collected:
			await _click(child.global_position)
			_check(child.is_collected, "%s can be collected" % child.name)
	await get_tree().create_timer(4.5).timeout
	_check(room.get_node("%LetterPopup").is_open() and SaveManager.is_chapter_completed("elsies_bedroom"), "elsies_bedroom is completed and saved")

	# --- Part Five ---
	room.get_node("%LetterPopup").get_node("%CloseButton").pressed.emit()
	await _frames(3)
	room.get_node("%VictoryScreen").get_node("%ContinueButton").pressed.emit()
	await _frames(15)
	room = get_tree().current_scene
	_check(room.scene_file_path == "res://scenes/clock_room.tscn", "Continue opens the clock room")
	root = room.get_node("%HiddenObjects")
	manager = room.get_node("%GameManager")
	_check(manager.get_total_count() == 8, "Clock room has 8 objects")
	var clock: MidnightClock = room.get_node("MidnightClock")
	var case: OpenableContainer = root.get_node("ClockCase")
	var keypad: KeypadLock = room.get_node("KeypadLock")
	await _click(case.global_position)
	_check(keypad.is_open() and not case.is_open, "Clock case asks for a code")
	for digit in "1959":
		keypad.press_digit(digit)
	keypad.submit()
	_check(keypad.is_open() and not case.is_open, "A wrong code does not open it")
	for digit in "1958":
		keypad.press_digit(digit)
	keypad.submit()
	await get_tree().create_timer(0.4).timeout
	_check(case.is_open, "1958 opens the clock case")
	await _click(root.get_node("MusicStool").global_position)
	await get_tree().create_timer(0.4).timeout
	for child in root.get_children():
		if child is HiddenObject and not child.is_collected:
			_check(clock.progress == 0.0, "Clock is still stopped")
			await _click(child.global_position)
			_check(child.is_collected, "%s can be collected" % child.name)
	await get_tree().create_timer(5.2).timeout
	_check(is_equal_approx(clock.progress, 1.0), "The clock reaches midnight")
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shot="):
			get_viewport().get_texture().get_image().save_png(argument.trim_prefix("--shot="))
	await get_tree().create_timer(3.2).timeout
	_check(room.get_node("%LetterPopup").is_open() and SaveManager.is_chapter_completed("clock_room"), "Clock room is completed and saved")
	_check(not room.get_node("%VictoryScreen").get_node("%ContinueButton").visible, "The story ends here")
	_check(SaveManager.get_holiday_chapter()["id"] == "snowy_porch", "The holiday button starts again from the porch")

	# Replaying: the button returns to the room the player left, even after closing the app.
	await _open("res://scenes/winter_kitchen.tscn")
	await _open(MENU)
	SaveManager.load_game()
	menu = await _open(MENU)
	menu.get_node("%HolidayButton").pressed.emit()
	await _frames(15)
	_check(get_tree().current_scene.scene_file_path == "res://scenes/winter_kitchen.tscn", "Replay resumes in the room the player left")
	SaveManager.complete_chapter("winter_kitchen")
	SaveManager.load_game()
	_check(SaveManager.get_holiday_chapter()["id"] == "elsies_bedroom", "Replay goes on to the next room")

	# The normal houses are untouched.
	_check(not SaveManager.has_progress() and SaveManager.get_continue_chapter()["id"] == "bedroom", "Normal progress is untouched")
	_check(SaveManager.is_chapter_unlocked("bedroom") and not SaveManager.is_chapter_unlocked("basement"), "Normal unlocking is untouched")
	_check(SaveManager.get_next_chapter(SaveManager.CHAPTERS[-1]["id"]).is_empty(), "The main story doesn't lead into the holiday house")

	_check(SaveManager.get_total_stars() == 0 and not SaveManager.get_result("snowy_porch").is_empty(), "Holiday stars are kept out of the main total")
	var entries := SaveManager.get_journal_entries()
	_check(entries.size() == 5 and entries[0]["chapter_id"] == "snowy_porch" and entries[0]["letter_text"] != "" and entries[0]["clues"].size() == 8, "Journal has Elsie's letter and 8 clues")

	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://holiday_test.cfg"))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _open(path: String) -> Node:
	get_tree().change_scene_to_file(path)
	await _frames(8)
	return get_tree().current_scene


func _frames(count: int) -> void:
	for i in range(count):
		await get_tree().process_frame


func _click(at: Vector2) -> void:
	get_tree().root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	Input.parse_input_event(motion)
	await _frames(3)
	await get_tree().physics_frame
	await get_tree().physics_frame
	for pressed in [true, false]:
		var button := InputEventMouseButton.new()
		button.button_index = MOUSE_BUTTON_LEFT
		button.pressed = pressed
		button.position = at
		button.global_position = at
		Input.parse_input_event(button)
		await _frames(2)
		await get_tree().physics_frame
		await get_tree().physics_frame


func _check(ok: bool, text: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("  PASS  " if ok else "  FAIL  ", text)
