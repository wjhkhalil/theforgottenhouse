extends Node
## Plays the Valentine's event, The Lovers' Letters, with real mouse clicks.
## Needs a window (no --headless). Everything, one part after the other:
##   godot --path . --disable-vsync res://tests/valentines_test.tscn
## Only one part (they don't depend on each other, so they can run side by side):
##   ... res://tests/valentines_test.tscn -- --part=menu
## The parts are: menu, rose_garden, gardeners_cottage, conservatory, henrys_room, writing_room.
## Each run uses its own save file, so your real save is never touched.

const MENU := "res://scenes/main_menu.tscn"
const PARTS := ["menu", "rose_garden", "gardeners_cottage", "conservatory", "henrys_room", "writing_room"]
const COUNTS := {"rose_garden": 8, "gardeners_cottage": 9, "conservatory": 9, "henrys_room": 9, "writing_room": 8}

var _failed := 0
var _passed := 0
var room: Node
var root: Node


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	var file := "user://valentines_test_%d.cfg" % OS.get_process_id()
	SaveManager.save_path = file
	get_tree().current_scene = null
	var parts: Array = PARTS
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--part="):
			parts = [argument.trim_prefix("--part=")]
	for part: String in parts:
		SaveManager.reset_progress()
		HolidayEvent.date_override = "2027-02-05"
		if part != "menu":
			await _enter(part)
		await call("_test_" + part)
		if part != "menu":
			await _finish(part)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _test_menu() -> void:
	for day: Array in [["2027-01-31", ""], ["2027-02-01", "petals"], ["2027-02-14", "petals"], ["2027-02-16", "petals"],
			["2027-02-17", "lanterns"], ["2026-12-25", "snow"], ["2027-01-11", ""]]:
		HolidayEvent.date_override = day[0]
		var menu := await _open(MENU)
		_check(menu.get_node("%HolidayButton").visible == (day[1] != ""), "%s: event button" % day[0])
		_check(day[1] == "" or menu.get_node("%HolidayBackdrop").look == day[1], "%s: right picture" % day[0])
	HolidayEvent.date_override = "2027-02-05"

	# A player who stopped halfway through the Winter House.
	SaveManager.record_clue("snowy_porch", "Cracked Bauble", "A clue.")
	SaveManager.remember_chapter_letter("snowy_porch", SaveManager.load_level_data("snowy_porch"))
	SaveManager.complete_chapter("snowy_porch")
	SaveManager.record_result("snowy_porch", 3, 60.0, 0, 0)
	SaveManager.load_game()
	_check(SaveManager.get_holiday_chapter()["id"] == "rose_garden", "An old Winter House save starts Valentine's at the first room")
	var entries := SaveManager.get_journal_entries()
	_check(entries.size() == 1 and entries[0]["chapter_id"] == "snowy_porch" and entries[0]["letter_text"] != "", "The Winter House stays in the journal")
	_check(SaveManager.get_total_stars() == 0, "Its stars stay out of the main total")
	_check(not SaveManager.has_progress() and SaveManager.get_continue_chapter()["id"] == "bedroom", "Normal progress is untouched")
	HolidayEvent.date_override = "2026-12-25"
	_check(SaveManager.get_holiday_chapter()["id"] == "christmas_parlour", "The Winter House goes on where the player stopped")
	HolidayEvent.date_override = "2027-02-05"

	var menu := await _open(MENU)
	_check("LOVERS" in menu.get_node("Center/HolidayLayout/TopRow/TextBox/Title").text, "Title of the event")
	_check(menu.get_node("%HolidayDates").text == "Valentine's Special, until 16 February", "Last day is shown")
	menu.get_node("%HolidayButton").pressed.emit()
	await _frames(15)
	_check(get_tree().current_scene.scene_file_path == "res://scenes/rose_garden.tscn", "The button opens the rose garden")
	menu = await _open(MENU)
	SaveManager.complete_chapter("rose_garden")
	menu = await _open(MENU)
	_check("Room 2 of 5" in menu.get_node("%HolidayButton").text, "The button shows the next room")

	# The rooms lead into each other and stop after the last one.
	var chapters := HolidayEvent.get_chapters()
	for i in range(chapters.size()):
		var next: String = chapters[i + 1]["id"] if i + 1 < chapters.size() else ""
		_check(SaveManager.get_next_chapter(chapters[i]["id"]).get("id", "") == next, "%s leads to '%s'" % [chapters[i]["id"], next])
		SaveManager.complete_chapter(chapters[i]["id"])
	_check(SaveManager.get_holiday_chapter()["id"] == "rose_garden", "After the end the button starts again")


func _test_rose_garden() -> void:
	var letter: HiddenObject = root.get_node("GardenLetter")
	var torn: TornPieces = room.get_node("TornPieces")
	_check(not letter.visible and torn.get_pieces().size() == 4, "The letter is in four pieces")
	for i in range(4):
		_check(not letter.is_collected, "Not whole before piece %d" % (i + 1))
		await _click(torn.get_pieces()[i].global_position)
		_check(torn.collected_count() == i + 1, "Piece %d can be picked up" % (i + 1))
	await _wait(2.0)
	_check(letter.is_collected, "The letter puts itself back together")
	await _open_box("SundialHatch")


func _test_gardeners_cottage() -> void:
	var wind: WindGusts = room.get_node("WindGusts")
	_check(wind.get_papers().size() == 3, "Three loose papers")
	var before: Vector2 = root.get_node("PageOfDays").global_position
	wind.gust_now()
	await _wait(1.6)
	_check(root.get_node("PageOfDays").global_position.distance_to(before) > 20.0, "The wind moves a paper")
	# Every landing spot must be free of the panels and reachable.
	for spot in wind.landing_spots:
		_check(_is_free(spot), "Landing spot %s is not under a panel" % spot)
	wind.calm(true)
	await _click_locked("Suitcase")
	await _open_box("BreadCrock")
	await _collect("SuitcaseKey")
	await _open_box("Suitcase")


func _test_conservatory() -> void:
	_check(room.level_data.objective_riddles, "The list shows rhymes")
	for child in root.get_children():
		if child is HiddenObject:
			_check(child.data.riddle_text != "", "%s has a rhyme" % child.name)
	await _click_locked("PlantCabinet")
	await _open_box("Flowerpot")
	await _collect("PlantCabinetKey")
	await _open_box("PlantCabinet")


func _test_henrys_room() -> void:
	var patrol: PatrolLantern = room.get_node("PatrolLantern")
	var boots: HiddenObject = root.get_node("FrostyBoots")
	patrol.start_look()
	await _click(boots.global_position)
	_check(patrol.is_hiding() and not boots.is_collected, "Moving in the lamplight: the player has to hide")
	patrol.stop_hiding()
	patrol.calm(true)
	await _click_locked("HenrysDrawer")
	await _open_box("HenrysCoat")
	await _collect("HenrysDrawerKey")
	await _open_box("HenrysDrawer")


func _test_writing_room() -> void:
	var candles: CandleLights = room.get_node("CandleLights")
	var torn: TornPieces = room.get_node("TornPieces")
	candles.light_all(true)
	for i in range(4):
		_check(candles.is_in_light(torn.get_pieces()[i].global_position), "Piece %d can be lit" % (i + 1))
	for i in range(candles.candle_count()):
		candles.blow_out(i)
	await _click(torn.get_pieces()[0].global_position)
	_check(torn.collected_count() == 0, "A piece can't be picked up in the dark")
	for i in range(candles.candle_count()):
		await _click(candles.get_candle_position(i))
		_check(candles.is_lit(i), "Candle %d can be lit again" % (i + 1))

	var keypad: KeypadLock = room.get_node("KeypadLock")
	var desk: OpenableContainer = root.get_node("WritingDesk")
	await _click(desk.global_position)
	_check(keypad.is_open() and not desk.is_open, "The desk asks for a code")
	for code: String in ["1961", "1402"]:
		for digit in code:
			keypad.press_digit(digit)
		keypad.submit()
		await _wait(0.6)
		_check(desk.is_open == (code == "1402"), "%s %s the desk" % [code, "opens" if code == "1402" else "does not open"])
	await _open_box("SewingBox")
	for piece in torn.get_pieces():
		await _click(piece.global_position)
	await _wait(2.0)
	_check(root.get_node("LastLetter").is_collected, "The last letter is mended")


## Opens the room from the menu's own data and does the checks every room needs.
func _enter(id: String) -> void:
	room = await _open("res://scenes/%s.tscn" % id)
	root = room.get_node("%HiddenObjects")
	_check(room.get_node("%GameManager").get_total_count() == COUNTS[id], "%s has %d objects" % [id, COUNTS[id]])
	_check(room.level_data.intro_message.containsn("find the %d hidden objects" % COUNTS[id]), "The intro gives the right number")
	for child in root.get_children():
		_check(_is_free(child.global_position), "%s is not under a panel" % child.name)
		if child is HiddenObject:
			_check(child.data.clue_text != "" and child.data.hint_text != "" and child.data.texture != null, "%s has its texts and picture" % child.name)
	room.get_node("%Notification").hide_now()


## Collects the rest, then waits for the ending.
func _finish(id: String) -> void:
	for child in root.get_children():
		if child is HiddenObject and not child.is_collected:
			await _collect(child.name)
	_check(room.get_node("%GameManager").is_room_complete, "%s is complete" % id)
	await _wait(room.level_data.victory_delay_seconds + 1.8)
	_check(room.get_node("%VictoryScreen").is_open() and room.get_node("%LetterPopup").is_open(), "Ending and letter open")
	_check(SaveManager.is_chapter_completed(id), "%s is saved as completed" % id)
	_check(room.get_node("%VictoryScreen").get_node("%ContinueButton").visible == (id != "writing_room"), "Continue only when there is another room")


func _collect(node_name: String) -> void:
	var item: HiddenObject = root.get_node(node_name)
	await _click(item.global_position)
	_check(item.is_collected, "%s can be collected" % node_name)


func _click_locked(node_name: String) -> void:
	await _click(root.get_node(node_name).global_position)
	_check(not root.get_node(node_name).is_open, "%s is locked without its key" % node_name)


func _open_box(node_name: String) -> void:
	var box: OpenableContainer = root.get_node(node_name)
	if not box.is_open:
		for item in box.get_all_contents():
			_check(not item.visible, "%s is hidden inside %s" % [item.name, node_name])
		await _click(box.global_position)
		await _wait(0.6)
	_check(box.is_open, "%s opens" % node_name)
	for item in box.get_all_contents():
		_check(item.visible, "%s is in %s" % [item.name, node_name])


## The top bar, the list and the zoom buttons cover these parts of the screen.
func _is_free(at: Vector2) -> bool:
	return at.y > 70.0 and not (at.x > 990.0 and at.y < 475.0) and not (at.x < 92.0 and at.y > 560.0)


func _open(path: String) -> Node:
	get_tree().change_scene_to_file(path)
	await _frames(8)
	return get_tree().current_scene


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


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
