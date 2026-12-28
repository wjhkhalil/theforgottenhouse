extends Node
## Plays the Summer event, The Sixteenth Horse, with real mouse clicks.
## Needs a window (no --headless):
##   godot --path . --disable-vsync res://tests/summer_test.tscn
## Only one part: ... -- --part=fairground (the parts are in PARTS below).
## Add --shots=<folder> to save a picture of each part.

const MENU := "res://scenes/main_menu.tscn"
const PARTS := ["dates", "menu", "opening", "fairground", "fortune_tent", "hotel_lobby", "low_tide_pier", "lighthouse_ball"]
const COUNTS := {"fairground": 8, "fortune_tent": 9, "hotel_lobby": 9, "low_tide_pier": 9, "lighthouse_ball": 10}
## The day each room is tested on: the last day before the next part, or later.
const DAYS := {"hotel_lobby": "2027-07-13", "low_tide_pier": "2027-08-09", "lighthouse_ball": "2027-08-31"}

var _failed := 0
var _passed := 0
var _shots := ""
var room: Node
var root: Node


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true
	var file := "user://summer_test_%d.cfg" % OS.get_process_id()
	SaveManager.save_path = file
	get_tree().current_scene = null
	var parts: Array = PARTS
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--part="):
			parts = [argument.trim_prefix("--part=")]
		elif argument.begins_with("--shots="):
			_shots = argument.trim_prefix("--shots=")
	for part: String in parts:
		SaveManager.reset_progress()
		HolidayEvent.date_override = DAYS.get(part, "2027-07-12")
		if part in COUNTS:
			await _enter(part)
		await call("_test_" + part)
		if part in COUNTS:
			await _finish(part)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _test_dates() -> void:
	for day: Array in [["2027-06-14", ""], ["2027-06-15", "sixteenth_horse"], ["2027-08-31", "sixteenth_horse"], ["2027-09-01", ""], ["2027-04-11", "easter_gardens"]]:
		HolidayEvent.date_override = day[0]
		var event := HolidayEvent.get_current()
		_check((event["house"]["id"] if not event.is_empty() else "") == day[1], "%s: %s" % [day[0], day[1] if day[1] != "" else "no event"])
	for i in range(1, HolidayEvent.EVENTS.size()):
		_check(HolidayEvent.EVENTS[i]["start"] > HolidayEvent.EVENTS[i - 1]["end"], "%s starts after the event before it has ended" % HolidayEvent.EVENTS[i]["house"]["id"])


func _test_menu() -> void:
	var menu := await _open(MENU)
	await _wait(0.5)
	await _shoot("menu")
	_check(menu.get_node("%HolidayBackdrop")._get_picture() == menu.get_node("%HolidayBackdrop").seaside_picture, "The menu shows the fair")
	var button: Button = menu.get_node("%HolidayButton")
	_check(button.visible and button.text == "Enter the Fair", "The button says Enter the Fair")
	_check(SaveManager.get_holiday_chapter()["id"] == "fairground", "It opens the Fairground")


func _test_opening() -> void:
	var titles := func() -> Array: return HolidayEvent.get_open_chapters().map(func(room_of: Dictionary) -> String: return room_of["id"])
	_check(titles.call() == ["fairground", "fortune_tent"], "On 12 July two rooms are open")
	_check(SaveManager.get_holiday_waiting_text() == "", "The menu does not talk about the hotel while there is a room to play")
	SaveManager.complete_chapter("fairground")
	_check(SaveManager.get_holiday_chapter()["id"] == "fortune_tent", "After the Fairground comes the tent")
	SaveManager.complete_chapter("fortune_tent")
	_check(SaveManager.get_next_chapter("fortune_tent").is_empty(), "The hotel is still shut")
	_check(SaveManager.get_holiday_chapter()["id"] == "fairground", "The button goes back to the first room")
	var menu := await _open(MENU)
	_check(menu.get_node("Center/HolidayLayout/TopRow/TextBox/Description").text == "The hotel opens its doors on 13 July.", "The menu says when the hotel opens")
	await _wait(0.4)
	await _shoot("menu_waiting")
	HolidayEvent.date_override = "2027-07-13"
	_check("hotel_lobby" in titles.call(), "On 13 July the hotel opens")
	_check(SaveManager.get_holiday_chapter()["id"] == "hotel_lobby", "The button goes to the hotel")
	_check(SaveManager.get_next_chapter("fortune_tent")["id"] == "hotel_lobby", "The tent leads to the hotel")
	menu = await _open(MENU)
	_check("Room 3" in menu.get_node("%HolidayButton").text, "The button says Room 3")
	SaveManager.complete_chapter("hotel_lobby")
	SaveManager.complete_chapter("low_tide_pier")
	HolidayEvent.date_override = "2027-08-09"
	_check(SaveManager.get_next_chapter("low_tide_pier").is_empty() and SaveManager.get_holiday_waiting_text() == "The lighthouse ball is on 10 August.", "On 9 August the menu waits for the ball")
	HolidayEvent.date_override = "2027-08-10"
	_check(SaveManager.get_holiday_chapter()["id"] == "lighthouse_ball" and SaveManager.get_holiday_waiting_text() == "", "On 10 August the ball opens")
	HolidayEvent.date_override = "2027-09-05"
	_check(SaveManager.get_next_chapter("fortune_tent")["id"] == "hotel_lobby", "It stays open after the summer")


func _test_fairground() -> void:
	var ride: CarouselRide = room.get_node("Carousel")
	var riders := ride.get_riders()
	_check(ride.horse_count == 15, "There are fifteen horses, not sixteen")
	_check(riders.size() == 1, "The plate rides on the carousel")
	await _shoot("fairground")
	var before := ride.turn
	await _wait(0.5)
	_check(ride.turn != before, "The carousel turns")
	_check_hidden(Array(riders, TYPE_OBJECT, "Node", null))
	# Every rider spends a good part of each turn at the front, where it can be taken.
	for item in riders:
		var horse := ride.rider_horses[riders.find(item)]
		var easy := 0
		for step in range(100):
			if cos(TAU * (step / 100.0)) > 0.36:
				easy += 1
		_check(easy >= 35, "%s can be reached for %d%% of the time" % [item.name, easy])
		ride.bring_to_back(item)
		await _frames(2)
		await _click(item.global_position)
		_check(not item.is_collected and item.modulate.a == 0.0, "%s cannot be taken at the far side" % item.name)
		ride.bring_to_front(item)
		await _frames(2)
		_check(ride.depth_of(horse) > 0.99 and absf(item.global_position.x - ride.center_x) < 60.0, "%s comes to the front" % item.name)
		await _shoot("fairground_" + String(item.name).to_lower())
		await _collect(item.name)
	ride.let_go()
	await _open_box("TicketDrawer")
	await _shoot("fairground_drawer")
	await _collect("TentToken")


func _test_fortune_tent() -> void:
	var ball: XRayScreen = room.get_node("CrystalBall")
	var inside := ball.get_xray_objects()
	_check(inside.size() == 4, "Four things are hidden inside other things")
	ball.move_to(ball.start_position)
	ball.hold(true)
	await _frames(2)
	await _shoot("fortune_tent")
	_check_hidden(inside)
	for item: HiddenObject in inside:
		_check(item.global_position.distance_to(ball.start_position) > ball.screen_radius, "%s is not in the ball at the start" % item.name)
	for item: HiddenObject in inside:
		ball.move_to(ball.start_position)
		await _frames(2)
		await _click(item.global_position)
		_check(not item.is_collected and item.modulate.a == 0.0, "%s cannot be taken without the ball" % item.name)
	# The ball rolls to where the player points.
	ball.hold(false)
	var cushion: Vector2 = root.get_node("PostOfficeBadge").global_position
	var point := InputEventMouseMotion.new()
	point.position = get_viewport().get_canvas_transform() * cushion
	ball._input(point)
	ball.set_process(true)
	await _wait(0.2)
	_check(ball.get_screen_position() != ball.start_position, "The ball rolls towards the pointer")
	for item: HiddenObject in inside:
		ball.move_to(item.global_position)
		ball.hold(true)
		await _frames(2)
		await _shoot("fortune_tent_" + String(item.name).to_lower())
		if item.name != "TeaChestKey":
			await _collect(item.name)
	ball.move_to(ball.start_position)
	var chest: OpenableContainer = root.get_node("TeaChest")
	await _click(chest.global_position)
	_check(not chest.is_open, "The tea chest is locked without its key")
	ball.move_to(root.get_node("TeaChestKey").global_position)
	await _frames(2)
	await _collect("TeaChestKey")
	ball.move_to(ball.start_position)
	await _open_box("TeaChest")
	await _wait(0.5)
	await _shoot("fortune_tent_chest")
	await _collect("AppointmentList")
	await _collect("HotelLabel")


func _test_hotel_lobby() -> void:
	var mirror: WallMirror = room.get_node("GreatMirror")
	var seen := mirror.get_mirror_objects()
	_check(seen.size() == 4, "Four things are only in the mirror")
	await _shoot("hotel_lobby")
	_check_hidden(seen)
	var glass := mirror.glass_rect.grow(1.0)
	for item: HiddenObject in seen:
		_check(glass.has_point(item.position), "%s is in the glass" % item.name)
	for up: bool in [true, false]:
		_check(_is_free(mirror.get_arrow_position(up)), "The %s arrow is not under a panel" % ("up" if up else "down"))
	# Things in another view cannot be taken.
	for item: HiddenObject in seen:
		if mirror.view_of(item) != 1:
			await _click(item.global_position)
			_check(not item.is_collected, "%s cannot be taken while the mirror is level" % item.name)
	var trunk: OpenableContainer = root.get_node("Trunk")
	await _click(trunk.global_position)
	_check(not trunk.is_open, "The trunk is locked without its key")
	await _collect("RoomKey")
	await _click(mirror.get_arrow_position(false))
	await _wait(0.6)
	_check(mirror.view == 2, "The lower arrow tilts the mirror down")
	await _shoot("hotel_lobby_down")
	await _collect("DustSheet")
	await _collect("Notebook")
	await _click(mirror.get_arrow_position(true))
	await _wait(0.5)
	await _click(mirror.get_arrow_position(true))
	await _wait(0.6)
	_check(mirror.view == 0, "The upper arrow tilts it up")
	await _shoot("hotel_lobby_up")
	await _collect("TrunkKey")
	await _open_box("Trunk")
	await _wait(0.4)
	await _shoot("hotel_lobby_trunk")
	await _collect("BlueBridle")
	await _collect("RegisterPage")
	var keypad: KeypadLock = room.get_node("KeypadLock")
	var safe: OpenableContainer = root.get_node("Safe")
	await _click(safe.global_position)
	_check(keypad.is_open() and not safe.is_open, "The safe asks for a code")
	await _shoot("hotel_lobby_code")
	for code: String in ["1962", "1908"]:
		for digit in code:
			keypad.press_digit(digit)
		keypad.submit()
		await _wait(0.6)
		_check(safe.is_open == (code == "1908"), "%s %s the safe" % [code, "opens" if code == "1908" else "does not open"])
	_check("1908" in load("res://resources/objects/carousel_name_plate.tres").clue_text, "The carousel plate gives the code")
	await _shoot("hotel_lobby_safe")
	await _collect("Contract")


func _test_low_tide_pier() -> void:
	var tide: TideShore = room.get_node("Tide")
	var things := tide.get_things()
	_check(things.size() == 5, "Five things are in the way of the sea")
	tide.set_tide_low(true)
	await _frames(2)
	await _shoot("low_tide_pier_low")
	_check_hidden(Array(things, TYPE_OBJECT, "Node", null))
	for item in things:
		_check(not tide.is_underwater(item), "%s is dry at low water" % item.name)
	var crate: OpenableContainer = root.get_node("Crate")
	await _click(crate.global_position)
	_check(not crate.is_open, "The crate is locked without its key")
	tide.set_tide_high(true)
	await _frames(2)
	await _shoot("low_tide_pier_high")
	for item in things:
		await _click(item.global_position)
		_check(tide.is_underwater(item) and not (item is HiddenObject and item.is_collected), "%s cannot be taken at high water" % item.name)
	# One whole tide, without help: how long can each thing be reached?
	tide.let_run()
	var whole := tide.high_seconds + tide.out_seconds + tide.low_seconds + tide.in_seconds
	for item in things:
		var dry := 0
		for step in range(100):
			tide.cycle_time = whole * step / 100.0
			tide._update()
			dry += 0 if tide.is_underwater(item) else 1
		_check(dry >= 40, "%s is dry for %d%% of the time" % [item.name, dry])
	tide.cycle_time = tide.high_seconds + tide.out_seconds * 0.5
	await _wait(0.1)
	await _shoot("low_tide_pier_half")
	tide.set_tide_low(true)
	await _collect("CrateKey")
	tide.set_tide_high(true)
	await _frames(2)
	await _click(crate.global_position)
	_check(not crate.is_open, "The crate waits for low water, also with the key")
	tide.set_tide_low(true)
	await _open_box("Crate")
	await _wait(0.4)
	await _shoot("low_tide_pier_crate")
	tide.set_tide_high(true)
	await _frames(2)
	await _shoot("low_tide_pier_crate_high")
	await _collect("HireSlip")
	await _collect("TornPhoto")
	tide.set_tide_low(true)


func _test_lighthouse_ball() -> void:
	var beam: SweepingBeam = room.get_node("SweepingBeam")
	var midnight: MidnightBall = room.get_node("Midnight")
	var admiral: HiddenObject = root.get_node("Admiral")
	var manager: GameManager = room.get_node("%GameManager")
	var in_dark := beam.get_beam_objects()
	_check(in_dark.size() == 4, "Four things are in the dark")
	await _wait(0.4)
	await _shoot("lighthouse_ball")
	var under := in_dark.duplicate()
	under.append(admiral)
	_check_hidden(under)
	beam.hold(true)
	for item: HiddenObject in in_dark:
		beam.set_beam_x(item.global_position.x + (600.0 if item.global_position.x < 640.0 else -600.0))
		await _frames(2)
		await _click(item.global_position)
		_check(not item.is_collected, "%s cannot be taken in the dark" % item.name)
	await _click(admiral.global_position)
	_check(not admiral.is_collected and midnight.fallen == 0.0, "The Admiral waits under the sheet")
	for i in range(10):
		_check(manager.get_next_hint_object() != admiral, "Hint %d does not point to him yet" % (i + 1))
	var box: OpenableContainer = root.get_node("Paintbox")
	await _click(box.global_position)
	_check(not box.is_open, "The paintbox is locked without its key")
	for item: HiddenObject in in_dark:
		beam.set_beam_x(item.global_position.x)
		await _frames(2)
		await _shoot("lighthouse_ball_" + String(item.name).to_lower())
		await _collect(item.name)
	await _open_box("Paintbox")
	await _wait(0.4)
	await _shoot("lighthouse_ball_paintbox")
	for child in root.get_children():
		if child is HiddenObject and child != admiral:
			_check(midnight.strike_count == 0, "It is not midnight yet")
			if not child.is_collected:
				await _collect(child.name)
	await _wait(2.4)
	_check(room.get_node("%Notification").visible and midnight.strike_count > 0 and midnight.strike_count < 12, "Midnight begins to strike")
	await _shoot("lighthouse_ball_midnight")
	while midnight.fallen < 0.55:
		await _frames(1)
	await _shoot("lighthouse_ball_falling")
	await _wait(3.2)
	_check(midnight.strike_count == 12 and midnight.fallen == 1.0, "The bell strikes twelve and the sheet falls")
	_check(manager.get_next_hint_object() == admiral, "Now the hint points to the Admiral")
	await _shoot("lighthouse_ball_admiral")
	_check(not manager.is_room_complete, "He still has to be found")
	await _collect("Admiral")
	await _wait(5.0)
	_check(midnight.burst_count >= 5, "The fireworks go up")
	_check(not room.get_node("%VictoryScreen").is_open(), "The ending waits for the fireworks")
	await _shoot("lighthouse_ball_fireworks")


func _check_hidden(under: Array[Node] = []) -> void:
	# Hidden, not lying about: something from the room is in front of every loose object.
	var covers: Array[Polygon2D] = []
	for child in room.get_children():
		if child is Polygon2D:
			covers.append(child)
			_check(child.get_index() > root.get_index() and child.uv.size() == child.polygon.size(), "%s is in front" % child.name)
	for item in root.get_children():
		if item is HiddenObject and item.visible and not item in under:
			var share := _hidden_share(item.data.texture, func(at: Vector2) -> Vector2: return item.to_global(at * item.texture_scale), covers)
			_check(share >= 0.2 and share <= 0.7, "%s is partly hidden (%d%%)" % [item.name, roundi(share * 100)])


func _hidden_share(texture: Texture2D, place: Callable, covers: Array[Polygon2D]) -> float:
	var picture := texture.get_image()
	if picture.is_compressed():
		picture.decompress()
	var total := 0
	var hidden := 0
	for y in range(0, picture.get_height(), 3):
		for x in range(0, picture.get_width(), 3):
			if picture.get_pixel(x, y).a < 0.5:
				continue
			total += 1
			var at: Vector2 = place.call(Vector2(x, y) - picture.get_size() / 2.0)
			for cover in covers:
				if Geometry2D.is_point_in_polygon(cover.to_local(at), cover.polygon):
					hidden += 1
					break
	return float(hidden) / maxf(total, 1.0)


func _covers() -> Array[Polygon2D]:
	var covers: Array[Polygon2D] = []
	for child in room.get_children():
		if child is Polygon2D:
			covers.append(child)
	return covers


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


func _finish(id: String) -> void:
	for child in root.get_children():
		if child is HiddenObject and not child.is_collected:
			await _collect(child.name)
	_check(room.get_node("%GameManager").is_room_complete, "%s is complete" % id)
	await _wait(room.level_data.victory_delay_seconds + 1.8)
	_check(room.get_node("%VictoryScreen").is_open() and room.get_node("%LetterPopup").is_open(), "Ending and letter open")
	_check(SaveManager.is_chapter_completed(id), "%s is saved as completed" % id)
	_check(room.get_node("%VictoryScreen").get_node("%ContinueButton").visible == (not SaveManager.get_next_chapter(id).is_empty()), "Continue only when there is another room")
	var next := SaveManager.get_next_chapter(id)
	if not next.is_empty():
		_check(room.get_node("%VictoryScreen").get_node("%ContinueButton").text == "Continue: " + String(next["title"]).get_slice(": ", 1), "The button names the next room")
	room.get_node("%LetterPopup").hide()
	await _wait(0.3)
	await _shoot(id + "_won")


func _collect(node_name: String) -> void:
	var item: HiddenObject = root.get_node(node_name)
	await _click(item.global_position)
	_check(item.is_collected, "%s can be collected" % node_name)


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


func _is_free(at: Vector2) -> bool:
	return at.y > 70.0 and not (at.x > 990.0 and at.y < 475.0) and not (at.x < 92.0 and at.y > 560.0)


func _open(path: String) -> Node:
	get_tree().change_scene_to_file(path)
	await _frames(8)
	return get_tree().current_scene


func _shoot(file_name: String) -> void:
	if _shots == "":
		return
	await _frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_shots.path_join(file_name + ".png"))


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
