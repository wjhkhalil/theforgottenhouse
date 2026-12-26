extends Node
## Plays the Easter event, The Egg Hunt, with real mouse clicks. It also tests the
## effects of the event on plain shapes.
## Needs a window (no --headless):
##   godot --path . --disable-vsync res://tests/easter_test.tscn
## Only one part: ... -- --part=hens (the parts are in EFFECTS and ROOMS below).
## Add --shots=<folder> to save a picture of each part.

const MENU := "res://scenes/main_menu.tscn"
const EFFECTS := ["eggs", "sun", "doves", "hens", "blossom"]
const ROOMS := ["menu", "walled_garden", "greenhouse", "hen_house", "garden_chapel"]
const COUNTS := {"walled_garden": 8, "greenhouse": 9, "hen_house": 9, "garden_chapel": 9}
const OBJECT := preload("res://scenes/objects/hidden_object.tscn")

var _failed := 0
var _passed := 0
var _shots := ""
var _notices: Array[String] = []
var room: Node
var root: Node
var objects: Node2D


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true
	var file := "user://easter_test_%d.cfg" % OS.get_process_id()
	SaveManager.save_path = file
	get_tree().current_scene = null
	var parts: Array = EFFECTS + ROOMS
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--part="):
			parts = [argument.trim_prefix("--part=")]
		elif argument.begins_with("--shots="):
			_shots = argument.trim_prefix("--shots=")
	for part: String in parts:
		if part in ROOMS:
			SaveManager.reset_progress()
			HolidayEvent.date_override = "2027-03-28"
			if part != "menu":
				await _enter(part)
			await call("_test_" + part)
			if part != "menu":
				await _finish(part)
			continue
		_notices.clear()
		room = Node2D.new()
		add_child(room)
		var wall := Polygon2D.new()
		wall.polygon = PackedVector2Array([Vector2.ZERO, Vector2(1280, 0), Vector2(1280, 720), Vector2(0, 720)])
		wall.color = Color(0.55, 0.6, 0.45)
		room.add_child(wall)
		objects = Node2D.new()
		objects.name = "HiddenObjects"
		room.add_child(objects)
		await call("_test_" + part)
		room.free()
		await _frames(2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _test_eggs() -> void:
	var basket := _add_object("Basket", Vector2(640, 600))
	var hunt := EggHunt.new()
	hunt.basket = basket
	hunt.egg_positions = PackedVector2Array([Vector2(200, 300), Vector2(400, 300), Vector2(600, 300), Vector2(800, 300), Vector2(1000, 300)])
	hunt.egg_hues = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8])
	hunt.egg_height = 60.0
	_add_effect(hunt)
	_check(not basket.visible, "The basket is hidden at first")
	await _click(Vector2(200, 300))
	_check(hunt.found_count() == 0, "Nothing can be taken before the search starts")
	hunt.start_effect()
	await _shoot("eggs")
	_check(basket.get_hint_position() == Vector2(200, 300), "The hint points at the first egg")
	await _click(Vector2(200, 300))
	_check(hunt.found_count() == 1, "An egg is taken with a click")
	_check(_notices.back() == "Egg 1 of 5 in this room.", "The message counts the eggs")
	_check(basket.get_hint_position() == Vector2(400, 300), "The hint moves on to the next egg")
	await _click(Vector2(200, 300))
	_check(hunt.found_count() == 1, "The same egg does not count twice")
	for x: int in [1000, 600, 400]:
		await _click(Vector2(x, 300))
	_check(hunt.found_count() == 4 and not basket.is_collected, "Four of five eggs are not enough")
	_check(basket.get_hint_position() == Vector2(800, 300), "The hint points at the last egg")
	await _click(Vector2(800, 300))
	_check(basket.is_collected, "The last egg ticks off the basket")

	# The same room opened again from a saved game.
	hunt.free()
	basket.free()
	basket = _add_object("Basket", Vector2(640, 600))
	var again := EggHunt.new()
	again.basket = basket
	again.egg_positions = PackedVector2Array([Vector2(200, 300), Vector2(400, 300)])
	_add_effect(again)
	basket.restore_collected()
	again.start_effect()
	_check(again.found_count() == 2 and not again.get_eggs()[0].visible, "Saved eggs stay found")

	# A painted egg is as tall as the setting says.
	var painted := EggHunt.new()
	painted.egg_textures = [_picture(200, 260, Color.RED)]
	painted.egg_positions = PackedVector2Array([Vector2(300, 500), Vector2(400, 500)])
	painted.egg_hues = PackedFloat32Array([0.0, 0.5])
	painted.egg_height = 52.0
	_add_effect(painted)
	var sprites: Array[Sprite2D] = [painted.get_eggs()[0].get_child(0), painted.get_eggs()[1].get_child(0)]
	_check(is_equal_approx(sprites[0].scale.y * 260.0, 52.0), "A painted egg has the right size")
	await _frames(3)
	var shown := get_viewport().get_texture().get_image()
	var scale := Vector2(shown.get_size()) / get_viewport().get_visible_rect().size
	var first := shown.get_pixelv(Vector2i(Vector2(300, 500) * scale))
	var second := shown.get_pixelv(Vector2i(Vector2(400, 500) * scale))
	_check(first.r > 0.8 and second.r < first.r - 0.3, "One pattern gives eggs of different colours")


func _test_sun() -> void:
	var left := _add_object("Left", Vector2(200, 400))
	var right := _add_object("Right", Vector2(1080, 400))
	var sun := SweepingBeam.new()
	sun.beam_objects = [NodePath("../HiddenObjects/Left"), NodePath("../HiddenObjects/Right")]
	sun.room_size = Vector2(1280, 720)
	sun.shade_color = Color(0.1, 0.14, 0.22)
	sun.beam_color = Color(1.0, 0.86, 0.5, 0.2)
	sun.dark_title = "The sun has gone in"
	sun.dark_message = "Wait for the sunlight to cross it."
	_add_effect(sun)
	await _frames(3)
	sun.start_effect()
	sun.hold(true)
	sun.set_beam_x(1080)
	await _shoot("sun")
	await _click(left.global_position)
	_check(not left.is_collected, "Nothing is taken in the shade")
	_check(_notices == ["Wait for the sunlight to cross it."], "The message is about the sun, not the lighthouse")
	await _click(right.global_position)
	_check(right.is_collected, "An object in the sun is taken")
	sun.set_beam_x(200)
	await _click(left.global_position)
	_check(left.is_collected, "The shaded object is taken when the sun reaches it")


func _test_doves() -> void:
	var thing := _add_object("Thing", Vector2(640, 500))
	var basket := _add_object("Basket", Vector2(100, 600))
	var hunt := EggHunt.new()
	hunt.basket = basket
	hunt.egg_positions = PackedVector2Array([Vector2(300, 500), Vector2(400, 500)])
	_add_effect(hunt)
	var doves := BatColony.new()
	doves.roosts = PackedVector2Array([Vector2(300, 120), Vector2(500, 120), Vector2(800, 120)])
	doves.resting_texture = _picture(120, 90, Color.WHITE)
	doves.flying_texture = _picture(160, 90, Color(0.9, 0.9, 1.0))
	doves.swarm_seconds = 1.0
	doves.settle_seconds = 0.4
	_add_effect(doves)
	await _frames(3)
	doves.start_effect()
	hunt.start_effect()
	await _shoot("doves_resting")
	await _click(Vector2(900, 400))
	_check(not doves.is_swarming(), "One careless click only disturbs the doves")
	await _click(Vector2(950, 450))
	_check(doves.is_swarming(), "The second careless click wakes them")
	await _click(thing.global_position)
	_check(not thing.is_collected, "Nothing can be taken while they fly")
	_check(not hunt.collect_egg(0) and hunt.found_count() == 0, "No egg either")
	await _shoot("doves_flying")
	await _wait(1.8)
	_check(not doves.is_swarming(), "They settle again")
	await _click(thing.global_position)
	await _click(Vector2(300, 500))
	_check(thing.is_collected and hunt.found_count() == 1, "Then things can be taken again")
	doves.fade_out()
	_check(doves.state == BatColony.State.GONE, "They leave at the end")


func _test_hens() -> void:
	var paths: Array[NodePath] = []
	var under: Array[HiddenObject] = []
	for i in range(4):
		under.append(_add_object("Under%d" % i, Vector2(250 + i * 250, 400)))
		paths.append(NodePath("../HiddenObjects/Under%d" % i))
	var hens := BellBoard.new()
	hens.bell_objects = paths
	hens.labels = PackedStringArray(["Mabel", "Doris", "Joan", "The Duchess"])
	hens.hen_sitting = _picture(160, 120, Color(0.75, 0.35, 0.2))
	hens.hen_standing = _picture(160, 170, Color(0.95, 0.55, 0.3))
	hens.shutter_size = Vector2(90, 70)
	hens.hen_width = 100.0
	hens.open_title = "%s stands up!"
	hens.open_message = "Quickly, take what is under her."
	hens.shut_message = "%s will not move. Wait until she stands up."
	_add_effect(hens)
	hens.start_effect()
	hens.calm(true)
	await _click(under[3].global_position)
	_check(not under[3].is_collected, "Nothing is taken from under a sitting hen")
	_check(_notices == ["The Duchess will not move. Wait until she stands up."], "The message names the hen")
	hens.ring(1)
	await _wait(0.4)
	await _shoot("hens")
	_check(_notices.back() == "Quickly, take what is under her.", "The first hen that stands up is explained")
	await _click(under[0].global_position)
	_check(not under[0].is_collected, "The other hens stay sitting")
	await _click(under[1].global_position)
	_check(under[1].is_collected, "The object is taken while she stands")
	hens.shut_all()
	await _wait(0.4)
	_check(hens._slide[1] == 0.0, "She sits down again on the empty nest")
	hens.ring(2)
	hens.shut_all()
	await _click(under[2].global_position)
	_check(not under[2].is_collected, "Too late: she has sat down again")


func _test_blossom() -> void:
	var backdrop := HolidayBackdrop.new()
	backdrop.look = "blossom"
	backdrop.size = Vector2(1280, 720)
	room.add_child(backdrop)
	await _frames(3)
	_check(backdrop._get_picture() == null, "The menu works before the picture exists")
	backdrop.blossom_picture = _picture(1672, 941, Color(0.45, 0.6, 0.4))
	backdrop.queue_redraw()
	await _wait(0.3)
	_check(backdrop._get_picture() == backdrop.blossom_picture, "The menu shows the garden picture")
	await _shoot("blossom")


func _test_menu() -> void:
	for i in range(1, HolidayEvent.EVENTS.size()):
		_check(HolidayEvent.EVENTS[i]["start"] > HolidayEvent.EVENTS[i - 1]["end"], "Event %d starts after the one before it" % (i + 1))
	for day: Array in [["2027-03-14", "lanterns"], ["2027-03-19", ""], ["2027-03-20", "blossom"], ["2027-04-11", "blossom"], ["2027-04-12", ""]]:
		HolidayEvent.date_override = day[0]
		var menu := await _open(MENU)
		_check(menu.get_node("%HolidayButton").visible == (day[1] != ""), "%s: event button" % day[0])
		_check(day[1] == "" or menu.get_node("%HolidayBackdrop").look == day[1], "%s: right picture" % day[0])
		if day[0] == "2027-03-20":
			_check(menu.get_node("%HolidayBackdrop").blossom_picture != null, "The menu has the garden picture")
			await _wait(1.0)
			await _shoot("menu")
	HolidayEvent.date_override = "2027-03-28"
	_check(SaveManager.get_holiday_chapter()["id"] == "walled_garden", "The event starts in the Walled Garden")
	_check_code()


func _test_walled_garden() -> void:
	await _shoot("walled_garden")
	_check_hidden()
	_check_eggs("GardenEggs", 5)
	await _open_box("NestingBox")
	await _shoot("walled_garden_box")
	await _collect_eggs("GardenEggs")


func _test_greenhouse() -> void:
	var sun: SweepingBeam = room.get_node("Sunlight")
	sun.hold(true)
	sun.set_beam_x(100)
	await _shoot("greenhouse_left")
	sun.set_beam_x(900)
	await _shoot("greenhouse_right")
	_check_hidden()
	_check_eggs("GreenhouseEggs", 3)

	# In the shade nothing happens, in the sun it does.
	_check(sun.get_beam_objects().size() == 4, "Four things need the sun")
	for item: HiddenObject in sun.get_beam_objects():
		sun.set_beam_x(item.global_position.x + (600.0 if item.global_position.x < 640.0 else -600.0))
		await _click(item.global_position)
		_check(not item.is_collected, "%s cannot be taken in the shade" % item.name)
		sun.set_beam_x(item.global_position.x)
		await _collect(item.name)
	for item in root.get_children():
		if item is HiddenObject and not item.is_collected:
			_check(not item in sun.get_beam_objects(), "%s does not need the sun" % item.name)

	var drawer: OpenableContainer = root.get_node("SeedDrawer")
	await _click(drawer.global_position)
	_check(not drawer.is_open, "The seed drawer is locked")
	await _open_box("Flowerpot")
	await _shoot("greenhouse_pot")
	await _collect("SeedDrawerKey")
	await _open_box("SeedDrawer")
	await _shoot("greenhouse_drawer")
	await _collect_eggs("GreenhouseEggs")


func _test_hen_house() -> void:
	var hens: BellBoard = room.get_node("Hens")
	hens.calm(true)
	hens.shut_all()
	await _wait(0.3)
	await _shoot("hen_house")
	var under := hens.get_bell_objects()
	_check(under.size() == 4 and hens.labels.size() == 4, "Four hens with names")
	_check_hidden(under)
	_check_eggs("HenHouseEggs", 2)
	for i in range(4):
		var item: HiddenObject = under[i]
		var covered := _under_hen(hens, item)
		_check(covered > 0.97, "%s hides %s (%d%%)" % [hens.labels[i], item.name, roundi(covered * 100)])
		await _click(item.global_position)
		_check(not item.is_collected, "%s cannot be taken from under %s" % [item.name, hens.labels[i]])
		var back := item.global_position + hens.hen_offset + Vector2(0, -20)
		var shape: RectangleShape2D = hens._blockers[i].get_child(0).shape
		_check(Rect2(hens._blockers[i].global_position - shape.size / 2.0, shape.size).has_point(back), "A click on the back of %s counts as a click on her" % hens.labels[i])
	var bin: OpenableContainer = root.get_node("FeedBin")
	await _click(bin.global_position)
	_check(not bin.is_open, "The feed bin is locked")
	for i in range(4):
		hens.ring(i)
	await _wait(0.4)
	await _shoot("hen_house_standing")
	for item: HiddenObject in under:
		hens.ring(under.find(item))
		await _collect(item.name)
	await _open_box("FeedBin")
	await _shoot("hen_house_bin")
	await _collect_eggs("HenHouseEggs")


func _test_garden_chapel() -> void:
	var doves: BatColony = room.get_node("Doves")
	var noon: NoonLight = room.get_node("NoonLight")
	var egg: HiddenObject = root.get_node("GoldEgg")
	await _shoot("garden_chapel")
	_check_hidden()
	_check_eggs("ChapelEggs", 2)
	for roost in doves.roosts:
		_check(_is_free(roost), "The dove at %d is not under a panel" % roundi(roost.x))

	# Two careless clicks wake the doves.
	await _click(Vector2(880, 320))
	_check(not doves.is_swarming(), "One careless click only disturbs the doves")
	await _click(Vector2(600, 320))
	_check(doves.is_swarming(), "The second one wakes them")
	await _click(root.get_node("FlatCap").global_position)
	_check(not root.get_node("FlatCap").is_collected, "Nothing can be taken while they fly")
	await _wait(1.0)
	await _shoot("garden_chapel_doves")
	doves.settle_now()

	await _open_box("FlowerBox")
	var keypad: KeypadLock = room.get_node("KeypadLock")
	var box: OpenableContainer = root.get_node("PrizeBox")
	await _click(box.global_position)
	_check(keypad.is_open() and not box.is_open, "The prize box asks for a code")
	await _shoot("garden_chapel_code")
	for code: String in ["2235", "5322"]:
		for digit in code:
			keypad.press_digit(digit)
		keypad.submit()
		await _wait(0.6)
		_check(box.is_open == (code == "5322"), "%s %s the prize box" % [code, "opens" if code == "5322" else "does not open"])
	for item in box.get_all_contents():
		_check(item.visible, "%s is in the prize box" % item.name)
	await _shoot("garden_chapel_box")
	await _click(egg.global_position)
	_check(not egg.is_collected, "The gold egg waits for the other eight")
	var manager: GameManager = room.get_node("%GameManager")
	for i in range(9):
		_check(manager.get_next_hint_object() != egg, "Hint %d does not point to it yet" % (i + 1))
	await _collect_eggs("ChapelEggs")
	for child in root.get_children():
		if child is HiddenObject and child != egg and not child.is_collected:
			await _collect(child.name)
	_check(not manager.is_room_complete and noon.strike_count == 0, "The bell waits for the gold egg")
	_check(manager.get_next_hint_object() == egg, "Now the hint points to the gold egg")
	await _collect("GoldEgg")
	_check(doves.state == BatColony.State.GONE, "The doves fly out")
	await _wait(0.8)
	await _shoot("garden_chapel_leaving")
	await _wait(room.level_data.victory_delay_seconds - 1.6)
	_check(noon.strike_count == 12 and noon.glow == 1.0, "The bell has struck twelve and the light is up before the ending")
	_check(not room.get_node("%VictoryScreen").is_open(), "The ending waits for the bell")
	await _shoot("garden_chapel_noon")


## The numbers of the prize box are the real numbers of eggs in the four rooms.
func _check_code() -> void:
	var code := ""
	for id: String in ["walled_garden", "greenhouse", "hen_house", "garden_chapel"]:
		var scene: Node = load("res://scenes/%s.tscn" % id).instantiate()
		code += str(scene.get_node("EggHunt").egg_positions.size())
		if id == "garden_chapel":
			_check(scene.get_node("HiddenObjects/PrizeBox").required_code == code, "The code %s counts the eggs of the four rooms" % code)
		scene.free()


## How much of an object is behind the painted part of the sitting hen (0 to 1).
func _under_hen(hens: BellBoard, item: HiddenObject) -> float:
	var picture := item.data.texture.get_image()
	var hen := hens.hen_sitting.get_image()
	var size := Vector2(hens.hen_width, hens.hen_width * hen.get_height() / hen.get_width())
	var corner := item.global_position + hens.hen_offset + Vector2(-size.x / 2.0, hens.shutter_size.y / 2.0 - size.y)
	var total := 0
	var hidden := 0
	for y in range(0, picture.get_height(), 3):
		for x in range(0, picture.get_width(), 3):
			if picture.get_pixel(x, y).a < 0.5:
				continue
			total += 1
			var at := item.to_global((Vector2(x, y) - picture.get_size() / 2.0) * item.texture_scale)
			var pixel := Vector2i((at - corner) / size * Vector2(hen.get_size()))
			if Rect2i(Vector2i.ZERO, hen.get_size()).has_point(pixel) and hen.get_pixelv(pixel).a > 0.5:
				hidden += 1
			else:
				for cover in _covers():
					if Geometry2D.is_point_in_polygon(cover.to_local(at), cover.polygon):
						hidden += 1
						break
	return float(hidden) / maxf(total, 1.0)


## The loose eggs of a room: how many, clear of the panels and of the other objects, and partly hidden.
func _check_eggs(basket_name: String, count: int) -> void:
	var hunt: EggHunt = room.get_node("EggHunt")
	var basket: HiddenObject = root.get_node(basket_name)
	_check(hunt.get_eggs().size() == count and not basket.visible, "%d eggs, and the basket is not shown" % count)
	for i in range(count):
		var egg := hunt.get_eggs()[i]
		_check(_is_free(egg.global_position), "Egg %d is not under a panel" % (i + 1))
		var share := _egg_share(egg)
		_check(share >= 0.2 and share <= 0.7, "Egg %d is partly hidden (%d%%)" % [i + 1, roundi(share * 100)])
		for item in root.get_children():
			if item != basket:
				_check(egg.global_position.distance_to(item.global_position) > 40.0, "Egg %d is clear of %s" % [i + 1, item.name])


func _collect_eggs(basket_name: String) -> void:
	var hunt: EggHunt = room.get_node("EggHunt")
	var basket: HiddenObject = root.get_node(basket_name)
	var count := hunt.get_eggs().size()
	for i in range(count):
		_check(not basket.is_collected, "%d eggs are not enough" % i)
		await _click(hunt.get_eggs()[i].global_position)
		_check(hunt.found_count() == i + 1, "Egg %d can be collected" % (i + 1))
	_check(basket.is_collected, "%d eggs tick off the painted eggs" % count)


func _egg_share(egg: Area2D) -> float:
	var sprite: Sprite2D = egg.get_child(0)
	return _hidden_share(sprite.texture, func(at: Vector2) -> Vector2: return sprite.to_global(at), _covers())


## "under" are the objects that something else hides, such as a hen.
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


## How much of the painted part of a picture is behind the covers (0 to 1).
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


func _add_object(node_name: String, at: Vector2) -> HiddenObject:
	var item: HiddenObject = OBJECT.instantiate()
	item.name = node_name
	item.data = load("res://resources/objects/cottage_key.tres")
	item.click_size = Vector2(50, 50)
	item.position = at
	objects.add_child(item)
	return item


func _add_effect(effect: Node2D) -> void:
	room.add_child(effect)
	if effect.has_signal("notice"):
		effect.connect("notice", func(_title: String, message: String, _wrong: bool) -> void: _notices.append(message))


## An egg-shaped picture of one colour on a transparent background.
func _picture(width: int, height: int, color: Color) -> Texture2D:
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	for y in range(height):
		for x in range(width):
			if Vector2((x + 0.5) / width - 0.5, (y + 0.5) / height - 0.5).length() < 0.5:
				image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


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
