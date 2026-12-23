extends Node
## Plays House Four, Chapter One: Crane Halt with simulated mouse clicks.
## Needs a window (no --headless):
##   godot --path . res://tests/crane_halt_test.tscn
## Add "-- --screenshots=<folder>" to save pictures.
## Uses its own save file, so your real save is never touched.

const SAVE := "user://crane_halt_test.cfg"

var _scene := "res://scenes/crane_halt.tscn"
var _failed := 0
var _passed := 0
var _folder := ""


func _ready() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--screenshots="):
			_folder = argument.trim_prefix("--screenshots=")
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.save_path = SAVE
	SaveManager.reset_progress()
	get_tree().current_scene = null
	_check_difficulty("ward_seven", "crane_halt")

	var room := await _open()
	var root := room.get_node("%HiddenObjects")
	var manager: GameManager = room.get_node("%GameManager")
	var train: ShuntingTrain = room.get_node("ShuntingTrain")
	_check(manager.get_total_count() == 24, "24 objects")
	_check(SaveManager.get_house("crane_halt")["title"] == "House Four: Crane House", "The halt belongs to House Four")

	# The train runs by itself.
	Engine.time_scale = 8.0
	var seen := {}
	for i in range(1200):
		seen[train.state] = true
		if seen.size() == 4:
			break
		await get_tree().process_frame
	Engine.time_scale = 1.0
	_check(seen.size() == 4, "The train arrives, stops, leaves and stays away by itself")

	# A moving wagon: no pick-up, no wrong tap, and a message.
	train.hold(true)
	train.set_state(ShuntingTrain.State.LEAVING)
	train._state_time = train.leave_seconds * 0.75
	await _frames(3)
	var badge: HiddenObject = root.get_node("MillBadge")
	var misses := manager.wrong_taps
	await _click(room, badge.global_position)
	_check(not badge.is_collected, "Nothing can be taken from a moving wagon")
	_check(manager.wrong_taps == misses, "A click on a moving wagon is not a wrong tap")
	_check((room.get_node("%Notification") as NotificationPopup).get_title() == "Too fast", "The player is told to wait")
	await _click(room, Vector2(700, 640))
	_check(manager.wrong_taps == misses + 1, "A click on nothing still is a wrong tap")
	await _shot(room, "2_moving", 1000)

	train.set_state(ShuntingTrain.State.AWAY)
	await _frames(3)
	_check(badge.global_position.x > 2560.0, "The wagons leave the room")
	_check(badge.get_hint_position().distance_to(Vector2(1002, 557)) < 1.0, "A hint still points at where the wagon stops")
	await _shot(room, "1_away_left", 0)

	train.set_state(ShuntingTrain.State.STOPPED)
	await _frames(3)
	await _shot(room, "3_stopped", 900)
	await _shot(room, "4_right", 1280)

	# Every key lock refuses until its key is found; codes refuse a wrong number.
	for child in root.get_children():
		var box := child as OpenableContainer
		if box == null or box.required_object == null:
			continue
		await _click(room, box.global_position)
		_check(not box.is_open and box.is_locked(), "%s stays locked without its key" % box.name)
	var keypad: KeypadLock = room.get_node("KeypadLock")
	for lock: Array in [["OfficeDoor", "0125", "0250"], ["ParcelsSafe", "1985", "1908"]]:
		var box: OpenableContainer = root.get_node(lock[0])
		await _click(room, box.global_position)
		_check(keypad.is_open(), "%s asks for a code" % box.name)
		await _type(lock[1])
		_check(keypad.is_open() and not box.is_open, "%s refuses %s" % [box.name, lock[1]])
		await _wait(1.2)
		await _type(lock[2])
		await _wait(1.2)
		if not box.is_open:
			await _click(room, box.global_position)
		_check(box.is_open and not keypad.is_open(), "%s opens with %s" % [box.name, lock[2]])

	# Leave half way and come back: progress and the train both survive.
	await _click(room, badge.global_position)
	_check(badge.is_collected, "The mill badge can be taken once the wagon stops")
	room = await _open()
	root = room.get_node("%HiddenObjects")
	manager = room.get_node("%GameManager")
	train = room.get_node("ShuntingTrain")
	_check(root.get_node("MillBadge").is_collected and manager.get_found_count() == 1, "Progress is restored")
	_check(root.get_node("OfficeDoor").is_open, "Opened doors stay open")
	train.hold(true)
	train.set_state(ShuntingTrain.State.STOPPED)
	await _frames(3)

	var completed := [0]
	manager.room_completed.connect(func() -> void: completed[0] += 1)
	for attempt in range(6):
		for child in root.get_children():
			var box := child as OpenableContainer
			if box != null and not box.is_open and not box.is_locked() and not box.needs_code():
				await _click(room, box.global_position)
				await _wait(0.6)
				_check(box.is_open and box.contents.visible, "%s opens" % box.name)
		if attempt == 0:
			await _shot(room, "5_open_left", 0)
			await _shot(room, "6_open_middle", 900)
			await _shot(room, "7_open_right", 1280)
		elif attempt == 1:
			await _shot(room, "7_later_left", 0)
			await _shot(room, "7_later_right", 1280)
		for child in root.get_children():
			var item := child as HiddenObject
			if item != null and item.visible and not item.is_collected:
				await _click(room, item.global_position)
				_check(item.is_collected, "%s collected" % item.name)
		if manager.is_room_complete:
			break
	_check(manager.get_found_count() == 24 and completed[0] == 1, "Completes exactly once at 24 / 24")
	await _wait(2.8)
	_check((room.get_node("%VictoryScreen") as VictoryScreen).is_open(), "Victory screen opens")
	await _shot(room, "8_victory", 0)
	await _wait(2.2)
	var letter: LetterPopup = room.get_node("%LetterPopup")
	_check(letter.is_open() and letter.get_letter_text().contains("None of them will require a return"), "The letter opens")
	await _shot(room, "9_letter", 0)
	_check(SaveManager.is_chapter_completed("crane_halt"), "Completion is saved")
	var clues: Array = SaveManager.get_clues("crane_halt")
	_check(clues.size() == 25 and clues.any(func(clue: Array) -> bool: return clue[0] == "Toby remembers"), "The journal has 24 clues and Toby's memory")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


## Same rules as gameplay_test.gd, but Ward Seven is read as text: its art is
## downloaded separately, so its scene can't always be loaded.
func _check_difficulty(earlier: String, later: String) -> void:
	var before := _stats(earlier)
	var now := _stats(later)
	print("  %s: %s\n  %s: %s" % [earlier, before, later, now])
	_check(now.objects >= before.objects and now.layers >= before.layers and now.objects + now.layers > before.objects + before.layers, "Harder than %s" % earlier)
	_check(now.cooldown > before.cooldown and now.radius > before.radius and now.offset > before.offset, "Hints are slower and vaguer")
	_check(now.code_hint >= before.code_hint, "Code hints come no earlier")


func _stats(id: String) -> Dictionary:
	var stats := {"objects": 0, "layers": 0, "code_hint": 0}
	for block in FileAccess.get_file_as_string("res://scenes/%s.tscn" % id).split("\n[node "):
		if not block.contains('parent="HiddenObjects"'):
			continue
		if not block.contains("\ncontainer_id"):
			stats.objects += 1
			continue
		stats.layers += 2 if block.contains("\nrequired_") else 1
		if block.contains("\nrequired_code"):
			stats.code_hint = maxi(stats.code_hint, int(block.get_slice("code_hint_first_after = ", 1).get_slice("\n", 0)))
	var level: LevelData = load("res://resources/levels/%s_level.tres" % id)
	stats.merge({"cooldown": level.hint_cooldown_seconds, "radius": level.hint_area_radius, "offset": level.hint_area_offset})
	return stats


func _open() -> Node:
	if get_tree().current_scene != null:
		get_tree().current_scene.queue_free()
		await _frames(2)
	var room: Node = load(_scene).instantiate()
	get_tree().root.add_child(room)
	get_tree().current_scene = room
	await _frames(15)
	room.room_camera.edge_size = 0.0
	return room


func _click(room: Node, world: Vector2) -> void:
	room.room_camera.focus_on(world, true)
	await _frames(3)
	# Input arrives in window pixels, so include the scaling of the window (the phone layout has some).
	var at: Vector2 = get_tree().root.get_final_transform() * (room.get_viewport().get_canvas_transform() * world)
	get_tree().root.notification(Window.NOTIFICATION_WM_MOUSE_ENTER)
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	Input.parse_input_event(motion)
	await _frames(2)
	for pressed: bool in [true, false]:
		var button := InputEventMouseButton.new()
		button.button_index = MOUSE_BUTTON_LEFT
		button.pressed = pressed
		button.position = at
		button.global_position = at
		Input.parse_input_event(button)
		await _frames(2)


func _type(code: String) -> void:
	var keys: Array = Array(code.split("")).map(func(digit: String) -> int: return KEY_0 + int(digit))
	for keycode: int in keys + [KEY_ENTER]:
		for pressed: bool in [true, false]:
			var event := InputEventKey.new()
			event.keycode = keycode as Key
			event.physical_keycode = keycode as Key
			event.unicode = keycode if keycode < 128 else 0
			event.pressed = pressed
			Input.parse_input_event(event)
			await _frames(2)


func _shot(room: Node, file: String, left: float) -> void:
	if _folder == "" or DisplayServer.get_name() == "headless":
		return
	room.room_camera.focus_on(Vector2(left + 640, 360), true)
	await _frames(4)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_folder.path_join(file + ".png"))


func _frames(count: int) -> void:
	for i in range(count):
		await get_tree().process_frame
		await get_tree().physics_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check(ok: bool, text: String) -> void:
	print("  PASS  " if ok else "  FAIL  ", text)
	if ok:
		_passed += 1
	else:
		_failed += 1
