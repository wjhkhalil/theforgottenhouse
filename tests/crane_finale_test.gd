extends "res://tests/crane_halt_test.gd"
## Plays House Four, Chapters Six to Eight: The Orangery, Lavinia's Rooms and The Crane Vault.
## Needs a window (no --headless):
##   godot --path . --disable-vsync --max-fps 120 res://tests/crane_finale_test.tscn
## Add "-- --screenshots=<folder>" to save pictures, "-- --room=<chapter id>" to play only one.


func _run() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	SaveManager.save_path = "user://crane_finale_test.cfg"
	SaveManager.reset_progress()
	get_tree().current_scene = null
	var only := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--room="):
			only = argument.get_slice("=", 1)
	if only in ["", "orangery"]:
		await _play_orangery()
	if only in ["", "lavinias_rooms"]:
		await _play_lavinias_rooms()
	if only in ["", "crane_vault"]:
		await _play_crane_vault()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _start(before: String, id: String, count: int) -> Node:
	print("== ", id)
	_scene = "res://scenes/%s.tscn" % id
	_check_difficulty(before, id)
	_check(SaveManager.get_next_chapter(before).get("id", "") == id, "It follows %s" % before)
	var room := await _open()
	_check((room.get_node("%GameManager") as GameManager).get_total_count() == count, "%d objects" % count)
	return room


func _check_locked(room: Node) -> void:
	for child in room.get_node("%HiddenObjects").get_children():
		var box := child as OpenableContainer
		if box != null and box.required_object != null:
			await _click(room, box.global_position)
			_check(not box.is_open and box.is_locked(), "%s stays locked without its key" % box.name)


func _try_code(room: Node, box_name: String, wrong: String, right: String) -> void:
	var keypad: KeypadLock = room.get_node("KeypadLock")
	var box: OpenableContainer = room.get_node("%HiddenObjects").get_node(box_name)
	await _click(room, box.global_position)
	_check(keypad.is_open(), "%s asks for a code" % box_name)
	await _type(wrong)
	_check(keypad.is_open() and not box.is_open, "%s refuses %s" % [box_name, wrong])
	await _wait(1.0)
	await _type(right)
	await _wait(1.0)
	_check(box.is_open and not keypad.is_open(), "%s opens with %s" % [box_name, right])


## Opens and collects everything. `prepare` is awaited before each click with the thing to be clicked.
func _play_out(room: Node, id: String, count: int, letter: String, delay: float, prepare: Callable = Callable()) -> void:
	var root := room.get_node("%HiddenObjects")
	var manager: GameManager = room.get_node("%GameManager")
	var completed := [0]
	manager.room_completed.connect(func() -> void: completed[0] += 1)
	for attempt in range(6):
		for child in root.get_children():
			var box := child as OpenableContainer
			if box != null and not box.is_open and not box.is_locked() and not box.needs_code():
				if prepare.is_valid():
					await prepare.call(box)
				await _click(room, box.global_position)
				await _wait(0.5)
				_check(box.is_open and box.contents.visible, "%s opens" % box.name)
		if attempt < 2:
			for part in range(3):
				await _shot(room, "%s_open_%d_%d" % [id, attempt, part], part * 640)
		for child in root.get_children():
			var item := child as HiddenObject
			if item != null and item.visible and not item.is_collected:
				if prepare.is_valid():
					await prepare.call(item)
				await _click(room, item.global_position)
				_check(item.is_collected, "%s collected" % item.name)
		if manager.is_room_complete:
			break
	_check(manager.get_found_count() == count and completed[0] == 1, "Completes exactly once at %d / %d" % [count, count])
	await _wait(delay - 1.0)
	await _frame_shot("%s_ending" % id)
	await _wait(4.0)
	var popup: LetterPopup = room.get_node("%LetterPopup")
	_check(popup.is_open() and popup.get_letter_text().contains(letter), "The letter opens")
	await _frame_shot("%s_letter" % id)
	popup.close()
	await _wait(0.8)
	await _frame_shot("%s_victory" % id)
	_check(SaveManager.is_chapter_completed(id), "Completion is saved")
	_check(SaveManager.get_clues(id).size() == count + 1, "The journal has %d clues and Toby's memory" % count)


## A picture of the screen as it is, without moving the camera.
func _frame_shot(file: String) -> void:
	if _folder == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_folder.path_join(file + ".png"))


func _play_orangery() -> void:
	var room := await _start("library", "orangery", 29)
	var root := room.get_node("%HiddenObjects")
	var manager: GameManager = room.get_node("%GameManager")
	var hud: Hud = room.get_node("%HUD")
	var play: ShadowPlay = room.get_node("ShadowPlay")
	await _wait(1.0)
	var lamp_on_screen: Vector2 = room.get_viewport().get_canvas_transform() * Vector2(play.lamp_x, play.rail_y)
	_check(room.get_viewport().get_visible_rect().has_point(lamp_on_screen), "The lamp and its rail are in view when the room opens")
	await _frame_shot("orangery_opening")
	for part in range(3):
		await _shot(room, "orangery_%d" % part, part * 640)
	_check(hud.get_entry_text(&"bird_cage") == play.list_text and hud.get_entry_text(&"tub_label") == "Tub Label", "Only the shadow things have no name")
	var cage: HiddenObject = root.get_node("BirdCage")
	play.send_lamp(play.rail_start)
	await _wait(1.5)
	var misses := manager.wrong_taps
	await _click(room, cage.global_position)
	_check(not cage.is_collected and manager.wrong_taps == misses, "In the dark it can't be taken, and that is no wrong tap")
	var index := play._items.find(cage)
	_check(play.get_shadow_position(index).x > cage.position.x + 200, "The shadow falls away from the lamp")
	await _click(room, Vector2(cage.position.x, play.rail_y))
	await _wait(2.0)
	_check(absf(play.lamp_x - cage.position.x) < 4.0 and play.is_lit(index), "A tap on the rail sends the lamp there")
	_check(absf(play.get_shadow_position(index).x - cage.position.x) < 4.0, "Close to the lamp, the shadow is right behind it")
	await _shot(room, "orangery_lamp", cage.position.x - 500)
	await _click(room, cage.global_position)
	_check(cage.is_collected and hud.get_entry_text(&"bird_cage") == "Empty Bird Cage", "It can be taken, and gets its name")
	await _check_locked(room)
	await _try_code(room, "VanityBox", "1960", "1961")
	await _try_code(room, "FruitBox", "7042", "4207")
	room = await _open()
	play = room.get_node("ShadowPlay")
	manager = room.get_node("%GameManager")
	_check(manager.get_found_count() == 1 and room.get_node("%HiddenObjects/FruitBox").is_open, "Progress is restored")
	await _play_out(room, "orangery", 29, "stood up from that table", 6.0, func(target: Node2D) -> void:
		if target is HiddenObject and play._items.has(target):
			play.send_lamp(target.position.x)
			while absf(play.lamp_x - play.target_x) > 1.0:
				await _frames(2)
			await _frames(3))


func _play_lavinias_rooms() -> void:
	var room := await _start("orangery", "lavinias_rooms", 30)
	var root := room.get_node("%HiddenObjects")
	var meter: NoiseMeter = room.get_node("NoiseMeter")
	var manager: GameManager = room.get_node("%GameManager")
	for part in range(3):
		await _shot(room, "lavinia_%d" % part, part * 640)
	await _click(room, root.get_node("SilverHandbell").global_position)
	var left := meter.noise
	_check(left > 1.0 and left <= meter.take_noise * meter.deaf_factor + 0.1, "Taking something on her deaf side is quieter")
	await _wait(2.0)
	_check(meter.noise < left, "The noise fades away")
	meter.noise = 0.0
	await _click(room, Vector2(1990, 660))
	_check(manager.wrong_taps == 1 and meter.noise > 25.0, "A wrong tap is loud")
	meter.noise = 0.0
	await _click(room, root.get_node("PrayerStool").global_position)
	_check(meter.noise > 8.0 and not meter.is_awake(), "Rattling a lock makes noise")
	meter.make_noise(200.0, 2000.0)
	await _wait(1.0)
	_check(meter.is_awake(), "A full bar wakes her")
	await _shot(room, "lavinia_awake", 1280)
	var lily: HiddenObject = root.get_node("WhiteLily")
	await _click(room, lily.global_position)
	_check(not lily.is_collected and manager.wrong_taps == 1, "Nothing can be touched while she listens")
	await _wait(meter.awake_seconds)
	_check(not meter.is_awake() and meter.noise <= meter.noise_after_waking, "She settles again")
	meter._strike_time = meter.strike_every + 0.1
	meter.noise = 0.0
	await _click(room, lily.global_position)
	_check(lily.is_collected and meter.noise == 0.0, "While the clock strikes she hears nothing")
	meter._strike_time = 0.0
	var hush := func(_target: Node2D) -> void: meter.noise = 0.0
	for child in root.get_children():
		var box := child as OpenableContainer
		if box != null and box.required_object != null:
			meter.noise = 0.0
			await _click(room, box.global_position)
			_check(not box.is_open and box.is_locked(), "%s stays locked without its key" % box.name)
	meter.noise = 0.0
	await _try_code(room, "TelephoneCupboard", "0417", "4170")
	meter.noise = 0.0
	await _try_code(room, "WallSafe", "1908", "1907")
	await _play_out(room, "lavinias_rooms", 30, "is it done?", 2.5, hush)


func _play_crane_vault() -> void:
	var room := await _start("lavinias_rooms", "crane_vault", 31)
	var dial: DialLock = room.get_node("KeypadLock")
	_check(dial.is_open(), "The vault door has a dial")
	await _frame_shot("vault_dial")
	dial.turn(-1)
	_check(dial.get_number() == 39, "The dial goes round past nought")
	dial.turn(1)
	await _set_dial(dial, [11, 7, 12])
	_check(dial.is_open() and dial.wrong_attempts == 1, "The wrong order does not open it")
	await _set_dial(dial, [7, 11])
	_check(dial.is_open(), "Two numbers are not enough")
	await _set_dial(dial, [12])
	_check(not dial.is_open(), "7, 11 and 12 open the vault")
	await _wait(0.5)
	for part in range(3):
		await _shot(room, "vault_%d" % part, part * 640)
	await _check_locked(room)
	var root := room.get_node("%HiddenObjects")
	for lock: Array in [["SteelCupboard", [14, 9, 3]], ["IronBox", [2, 30, 38]]]:
		var box: OpenableContainer = root.get_node(lock[0])
		await _click(room, box.global_position)
		_check(dial.is_open(), "%s has a dial" % box.name)
		await _frame_shot("vault_dial_%s" % box.name)
		await _set_dial(dial, [1, 2, 3])
		_check(dial.is_open() and not box.is_open, "%s refuses 1, 2, 3" % box.name)
		await _set_dial(dial, lock[1])
		await _wait(0.6)
		_check(box.is_open and not dial.is_open(), "%s opens" % box.name)
	room = await _open()
	dial = room.get_node("KeypadLock")
	_check(not dial.is_open() and room.get_node("%HiddenObjects/IronBox").is_open, "The vault stays unlocked, and progress is restored")
	await _play_out(room, "crane_vault", 31, "on the inside", 8.0)
	_check(SaveManager.get_next_chapter("crane_vault").is_empty(), "It is the last chapter")
	var ending: Label = room.get_node("%VictoryScreen")._continued_label
	_check(ending.text == "THE END", "House Four ends with THE END")


func _set_dial(dial: DialLock, numbers: Array) -> void:
	for number: int in numbers:
		dial.turn(number - dial.get_number())
		dial.set_number()
		await _frames(1)
