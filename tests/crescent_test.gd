extends Node
## Plays the Ramadan event, Nights of the Crescent, with real mouse clicks.
## Needs a window (no --headless):
##   godot --path . --disable-vsync res://tests/crescent_test.tscn
## Only one part: ... -- --part=menu (the parts are: menu, night_bazaar).
## Each run uses its own save file, so your real save is never touched.

const MENU := "res://scenes/main_menu.tscn"
const PARTS := ["menu", "night_bazaar"]
const COUNTS := {"night_bazaar": 8}

var _failed := 0
var _passed := 0
var room: Node
var root: Node


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	var file := "user://crescent_test_%d.cfg" % OS.get_process_id()
	SaveManager.save_path = file
	get_tree().current_scene = null
	var parts: Array = PARTS
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--part="):
			parts = [argument.trim_prefix("--part=")]
	for part: String in parts:
		SaveManager.reset_progress()
		HolidayEvent.date_override = "2027-02-20"
		if part != "menu":
			await _enter(part)
		await call("_test_" + part)
		if part != "menu":
			await _finish(part)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _test_menu() -> void:
	# Two events must never be on at the same time.
	for i in range(1, HolidayEvent.EVENTS.size()):
		_check(HolidayEvent.EVENTS[i]["start"] > HolidayEvent.EVENTS[i - 1]["end"], "Event %d starts after the one before it" % (i + 1))
	for day: Array in [["2027-02-16", "petals"], ["2027-02-17", "lanterns"], ["2027-03-14", "lanterns"], ["2027-03-15", ""]]:
		HolidayEvent.date_override = day[0]
		var menu := await _open(MENU)
		_check(menu.get_node("%HolidayButton").visible == (day[1] != ""), "%s: event button" % day[0])
		_check(day[1] == "" or menu.get_node("%HolidayBackdrop").look == day[1], "%s: right picture" % day[0])
	HolidayEvent.date_override = "2027-02-20"
	_check(SaveManager.get_holiday_chapter()["id"] == "night_bazaar", "The event starts in the Night Bazaar")


func _test_night_bazaar() -> void:
	_check(room.get_node("LanternDarkness").visible, "The room is dark")
	# Hidden, not lying about: something from the room is in front of every loose object.
	var covers: Array[Polygon2D] = []
	for child in room.get_children():
		if child is Polygon2D:
			covers.append(child)
			_check(child.get_index() > root.get_index() and child.uv.size() == child.polygon.size(), "%s is in front" % child.name)
	for item in root.get_children():
		if item is HiddenObject and item.visible:
			var share := _covered_share(item, covers)
			_check(share >= 0.2 and share <= 0.7, "%s is partly hidden (%d%%)" % [item.name, roundi(share * 100)])
	await _open_box("SpiceChest")


## How much of the painted part of an object is behind the covers (0 to 1).
func _covered_share(item: HiddenObject, covers: Array[Polygon2D]) -> float:
	var picture := item.data.texture.get_image()
	if picture.is_compressed():
		picture.decompress()
	var total := 0
	var hidden := 0
	for y in range(0, picture.get_height(), 3):
		for x in range(0, picture.get_width(), 3):
			if picture.get_pixel(x, y).a < 0.5:
				continue
			total += 1
			var at := item.to_global((Vector2(x, y) - picture.get_size() / 2.0) * item.texture_scale)
			for cover in covers:
				if Geometry2D.is_point_in_polygon(cover.to_local(at), cover.polygon):
					hidden += 1
					break
	return float(hidden) / maxf(total, 1.0)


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
	_check(room.get_node("%VictoryScreen").get_node("%ContinueButton").visible == (not SaveManager.get_next_chapter(id).is_empty()), "Continue only when there is another room")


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
