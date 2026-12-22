extends Node





















const HOUSES: Array[Dictionary] = [
	{"id": "ashworth_manor", "title": "House One: Ashworth Manor", "finished": true}, 
	{"id": "blackwater_boathouse", "title": "House Two: The Blackwater Boathouse", "finished": true}, 
	{"id": "hollowmere_sanatorium", "title": "House Three: Hollowmere Sanatorium", "finished": true}, 
	{"id": "crane_house", "title": "House Four: Crane House", "finished": true}, 
]

const CHAPTERS: Array[Dictionary] = [
	{"id": "bedroom", "house": "ashworth_manor", "title": "Chapter One: The Old Bedroom", "scene": "res://scenes/bedroom.tscn"}, 
	{"id": "basement", "house": "ashworth_manor", "title": "Chapter Two: The Basement", "scene": "res://scenes/basement.tscn"}, 
	{"id": "attic", "house": "ashworth_manor", "title": "Chapter Three: The Attic", "scene": "res://scenes/attic.tscn"}, 
	{"id": "staircase", "house": "ashworth_manor", "title": "Chapter Four: The Grand Staircase", "scene": "res://scenes/staircase.tscn"}, 
	{"id": "washroom", "house": "ashworth_manor", "title": "Chapter Five: The Washroom", "scene": "res://scenes/washroom.tscn"}, 
	{"id": "living_room", "house": "ashworth_manor", "title": "Chapter Six: The Living Room", "scene": "res://scenes/living_room.tscn"}, 
	{"id": "kitchen", "house": "ashworth_manor", "title": "Chapter Seven: The Kitchen", "scene": "res://scenes/kitchen.tscn"}, 
	{"id": "study", "house": "ashworth_manor", "title": "Chapter Eight: The Study", "scene": "res://scenes/study.tscn"}, 
	{"id": "jetty", "house": "blackwater_boathouse", "title": "Chapter One: The Jetty", "scene": "res://scenes/jetty.tscn"}, 
	{"id": "boat_shed", "house": "blackwater_boathouse", "title": "Chapter Two: The Boat Shed", "scene": "res://scenes/boat_shed.tscn"}, 
	{"id": "loft", "house": "blackwater_boathouse", "title": "Chapter Three: The Loft", "scene": "res://scenes/loft.tscn"}, 
	{"id": "workshop", "house": "blackwater_boathouse", "title": "Chapter Four: The Workshop", "scene": "res://scenes/workshop.tscn"}, 
	{"id": "sunken_boat", "house": "blackwater_boathouse", "title": "Chapter Five: The Sunken Boat", "scene": "res://scenes/sunken_boat.tscn"}, 
	{"id": "ice_house", "house": "blackwater_boathouse", "title": "Chapter Six: The Ice House", "scene": "res://scenes/ice_house.tscn"}, 
	{"id": "lighthouse_steps", "house": "blackwater_boathouse", "title": "Chapter Seven: The Lighthouse Steps", "scene": "res://scenes/lighthouse_steps.tscn"}, 
	{"id": "lamp_room", "house": "blackwater_boathouse", "title": "Chapter Eight: The Lamp Room", "scene": "res://scenes/lamp_room.tscn"}, 
	{"id": "island_chapel", "house": "blackwater_boathouse", "title": "Chapter Nine: The Island Chapel", "scene": "res://scenes/island_chapel.tscn"}, 
	{"id": "vane_cottage", "house": "blackwater_boathouse", "title": "Chapter Ten: Dr Vane's Cottage", "scene": "res://scenes/vane_cottage.tscn"}, 
	{"id": "gate_lodge", "house": "hollowmere_sanatorium", "title": "Chapter One: The Gate Lodge", "scene": "res://scenes/gate_lodge.tscn"}, 
	{"id": "xray_room", "house": "hollowmere_sanatorium", "title": "Chapter Two: The X-Ray Room", "scene": "res://scenes/xray_room.tscn"}, 
	{"id": "laundry", "house": "hollowmere_sanatorium", "title": "Chapter Three: The Laundry", "scene": "res://scenes/laundry.tscn"}, 
	{"id": "boiler_room", "house": "hollowmere_sanatorium", "title": "Chapter Four: The Boiler Room", "scene": "res://scenes/boiler_room.tscn"}, 
	{"id": "dispensary", "house": "hollowmere_sanatorium", "title": "Chapter Five: The Dispensary", "scene": "res://scenes/dispensary.tscn"}, 
	{"id": "matrons_office", "house": "hollowmere_sanatorium", "title": "Chapter Six: The Matron's Office", "scene": "res://scenes/matrons_office.tscn"}, 
	{"id": "ward_seven", "house": "hollowmere_sanatorium", "title": "Chapter Seven: Ward Seven", "scene": "res://scenes/ward_seven.tscn"}, 
	{"id": "crane_halt", "house": "crane_house", "title": "Chapter One: Crane Halt", "scene": "res://scenes/crane_halt.tscn"}, 
	{"id": "servants_hall", "house": "crane_house", "title": "Chapter Two: The Servants' Hall", "scene": "res://scenes/servants_hall.tscn"}, 
	{"id": "nursery", "house": "crane_house", "title": "Chapter Three: The Nursery", "scene": "res://scenes/nursery.tscn"}, 
	{"id": "long_gallery", "house": "crane_house", "title": "Chapter Four: The Long Gallery", "scene": "res://scenes/long_gallery.tscn"}, 
	{"id": "library", "house": "crane_house", "title": "Chapter Five: The Library", "scene": "res://scenes/library.tscn"}, 
	{"id": "orangery", "house": "crane_house", "title": "Chapter Six: The Orangery", "scene": "res://scenes/orangery.tscn"}, 
	{"id": "lavinias_rooms", "house": "crane_house", "title": "Chapter Seven: Lavinia's Rooms", "scene": "res://scenes/lavinias_rooms.tscn"}, 
	{"id": "crane_vault", "house": "crane_house", "title": "Chapter Eight: The Crane Vault", "scene": "res://scenes/crane_vault.tscn"}, 
]


func get_house(chapter_id: String) -> Dictionary:
	if HolidayEvent.has_chapter(chapter_id):
		return HolidayEvent.HOUSE
	for chapter in CHAPTERS:
		if chapter["id"] == chapter_id:
			for house in HOUSES:
				if house["id"] == chapter["house"]:
					return house
	return {}




var save_path: String = "user://savegame.cfg"
var sound_muted: bool = false

var music_volume: float = 0.8
var sfx_volume: float = 1.0

var vibration_enabled: bool = true

var _completed_chapters: Array = []
var _room_progress: Dictionary = {}
var _flags: Dictionary = {}
var _results: Dictionary = {}
var _journal_clues: Dictionary = {}

## The Holiday Special room the player was last in ("" = none yet).
var _holiday_room: String = ""

## Final letter text per chapter, captured when the chapter is completed, so the
## journal never has to load another chapter's asset pack to show it.
var _chapter_letters: Dictionary = {}


func _ready() -> void :
	load_game()






func load_game() -> void :
	_holiday_room = ""
	_completed_chapters = []
	_room_progress = {}
	_flags = {}
	_results = {}
	_journal_clues = {}
	_chapter_letters = {}
	sound_muted = false
	music_volume = 0.8
	sfx_volume = 1.0
	vibration_enabled = true
	var config: = ConfigFile.new()
	if config.load(save_path) != OK:
		return
	_completed_chapters = config.get_value("progress", "completed_chapters", [])
	_room_progress = config.get_value("progress", "room_progress", {})
	_flags = config.get_value("progress", "flags", {})
	_results = config.get_value("progress", "results", {})
	_journal_clues = config.get_value("progress", "journal_clues", {})
	_chapter_letters = config.get_value("progress", "chapter_letters", {})
	_holiday_room = config.get_value("progress", "holiday_room", "")
	sound_muted = config.get_value("settings", "sound_muted", false)
	music_volume = clampf(config.get_value("settings", "music_volume", 0.8), 0.0, 1.0)
	sfx_volume = clampf(config.get_value("settings", "sfx_volume", 1.0), 0.0, 1.0)
	vibration_enabled = config.get_value("settings", "vibration_enabled", true)


func save_game() -> void :
	var config: = ConfigFile.new()
	config.set_value("progress", "completed_chapters", _completed_chapters)
	config.set_value("progress", "room_progress", _room_progress)
	config.set_value("progress", "flags", _flags)
	config.set_value("progress", "results", _results)
	config.set_value("progress", "journal_clues", _journal_clues)
	config.set_value("progress", "chapter_letters", _chapter_letters)
	config.set_value("progress", "holiday_room", _holiday_room)
	config.set_value("settings", "sound_muted", sound_muted)
	config.set_value("settings", "music_volume", music_volume)
	config.set_value("settings", "sfx_volume", sfx_volume)
	config.set_value("settings", "vibration_enabled", vibration_enabled)
	var error: = config.save(save_path)
	if error != OK:
		push_warning("Could not write the save file (error %d)." % error)



func reset_progress() -> void :
	_holiday_room = ""
	_completed_chapters = []
	_room_progress = {}
	_flags = {}
	_results = {}
	_journal_clues = {}
	_chapter_letters = {}
	save_game()



## The Holiday Special has its own menu button, so it doesn't count here.
func has_progress() -> bool:
	for chapter_id in _completed_chapters + _room_progress.keys():
		if not HolidayEvent.has_chapter(chapter_id):
			return true
	return false






func get_chapter_index(chapter_id: String) -> int:
	for i in range(CHAPTERS.size()):
		if CHAPTERS[i]["id"] == chapter_id:
			return i
	return -1


func is_chapter_completed(chapter_id: String) -> bool:
	return _completed_chapters.has(chapter_id)




func is_chapter_unlocked(chapter_id: String) -> bool:
	var index: = get_chapter_index(chapter_id)
	if index <= 0:
		return index == 0
	return is_chapter_completed(CHAPTERS[index - 1]["id"])


func complete_chapter(chapter_id: String) -> void :
	if not _completed_chapters.has(chapter_id):
		_completed_chapters.append(chapter_id)
	_room_progress.erase(chapter_id)
	if HolidayEvent.has_chapter(chapter_id):
		# The holiday button goes on to the next room ("" after the last one).
		_holiday_room = HolidayEvent.get_next_chapter(chapter_id).get("id", "")
	save_game()



## Called when a room opens, so the holiday button can return to it, also when
## the player is replaying rooms that are already finished.
func remember_holiday_room(chapter_id: String) -> void :
	if HolidayEvent.has_chapter(chapter_id) and _holiday_room != chapter_id:
		_holiday_room = chapter_id
		save_game()



## The Holiday Special room to open: the one the player was last in. Without
## one: a half-played room, then the first one not finished yet, then the first
## room again (to replay) when they are all finished.
func get_holiday_chapter() -> Dictionary:
	var index: = HolidayEvent.get_index(_holiday_room)
	if index >= 0:
		return HolidayEvent.CHAPTERS[index]
	for chapter in HolidayEvent.CHAPTERS:
		if _room_progress.has(chapter["id"]):
			return chapter
	for chapter in HolidayEvent.CHAPTERS:
		if not is_chapter_completed(chapter["id"]):
			return chapter
	return HolidayEvent.CHAPTERS[0]


func get_next_chapter(chapter_id: String) -> Dictionary:
	if HolidayEvent.has_chapter(chapter_id):
		return HolidayEvent.get_next_chapter(chapter_id)
	var index: = get_chapter_index(chapter_id)
	if index < 0 or index + 1 >= CHAPTERS.size():
		return {}
	return CHAPTERS[index + 1]




func get_continue_chapter() -> Dictionary:
	for chapter in CHAPTERS:
		if not is_chapter_completed(chapter["id"]):
			return chapter
	return CHAPTERS[CHAPTERS.size() - 1]








func get_room_progress(chapter_id: String) -> Dictionary:
	var saved: Dictionary = _room_progress.get(chapter_id, {})
	return {
		"collected": saved.get("collected", []), 
		"opened": saved.get("opened", []), 
		"stats": saved.get("stats", {}), 
	}


func save_room_progress(chapter_id: String, collected_ids: Array, opened_ids: Array, stats: Dictionary = {}) -> void :
	_room_progress[chapter_id] = {"collected": collected_ids, "opened": opened_ids, "stats": stats}
	save_game()


func clear_room_progress(chapter_id: String) -> void :
	_room_progress.erase(chapter_id)
	save_game()






func get_flag(flag_name: String) -> bool:
	return _flags.get(flag_name, false)


func set_flag(flag_name: String, value: bool = true) -> void :
	_flags[flag_name] = value
	save_game()


func set_sound_muted(muted: bool) -> void :
	sound_muted = muted
	save_game()


func set_music_volume(volume: float) -> void :
	music_volume = clampf(volume, 0.0, 1.0)
	save_game()


func set_sfx_volume(volume: float) -> void :
	sfx_volume = clampf(volume, 0.0, 1.0)
	save_game()


func set_vibration_enabled(enabled: bool) -> void :
	vibration_enabled = enabled
	save_game()









func record_result(chapter_id: String, stars: int, seconds: float, hints: int, wrong_taps: int) -> Dictionary:
	var previous: Dictionary = _results.get(chapter_id, {})
	var first: = previous.is_empty()
	var new_best_stars: = first or stars > int(previous.get("stars", 0))
	var new_best_time: = first or seconds < float(previous.get("best_time", INF))
	_results[chapter_id] = {
		"stars": maxi(stars, int(previous.get("stars", 0))), 
		"best_time": minf(seconds, float(previous.get("best_time", INF))), 
		"hints": hints, 
		"wrong_taps": wrong_taps, 
	}
	save_game()
	return {"first": first, "new_best_stars": new_best_stars, "new_best_time": new_best_time}



func get_result(chapter_id: String) -> Dictionary:
	return (_results.get(chapter_id, {}) as Dictionary).duplicate()



func get_total_stars() -> int:
	var total: = 0
	for chapter_id in _results:
		if HolidayEvent.has_chapter(chapter_id):
			continue  # Not part of "Stars collected: X / Y".
		total += int(_results[chapter_id].get("stars", 0))
	return total



func get_max_stars() -> int:
	return CHAPTERS.size() * 3







func record_clue(chapter_id: String, object_name: String, clue_text: String) -> void :
	if clue_text.strip_edges() == "":
		return
	var clues: Array = _journal_clues.get(chapter_id, [])
	for clue in clues:
		if clue[0] == object_name:
			return
	clues.append([object_name, clue_text])
	_journal_clues[chapter_id] = clues
	save_game()



func get_clues(chapter_id: String) -> Array:
	return (_journal_clues.get(chapter_id, []) as Array).duplicate()



## Store a chapter's letter text when it is completed, so the journal can show
## it later even if that chapter's asset pack is not downloaded.
func remember_chapter_letter(chapter_id: String, level: LevelData) -> void :
	if level == null:
		return
	_chapter_letters[chapter_id] = {
		"title": level.final_letter_title,
		"text": level.final_letter_text,
		"signature": level.final_letter_signature,
	}


func get_remembered_letter(chapter_id: String) -> Dictionary:
	return _chapter_letters.get(chapter_id, {})


func load_level_data(chapter_id: String) -> LevelData:
	var path: = "res://resources/levels/%s_level.tres" % chapter_id
	if not ResourceLoader.exists(path):
		return null
	return load(path) as LevelData






func get_journal_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for chapter in CHAPTERS + HolidayEvent.CHAPTERS:
		var chapter_id: String = chapter["id"]
		var completed: = is_chapter_completed(chapter_id)
		var clues: = get_clues(chapter_id)
		if not completed and clues.is_empty():
			continue
		# Prefer the copy saved at completion: loading another chapter's
		# resource would need that chapter's asset pack to be downloaded.
		var level: LevelData = null
		if completed:
			var remembered: = get_remembered_letter(chapter_id)
			if not remembered.is_empty():
				level = LevelData.new()
				level.final_letter_title = remembered.get("title", "")
				level.final_letter_text = remembered.get("text", "")
				level.final_letter_signature = remembered.get("signature", "")
		if level == null:
			level = load_level_data(chapter_id)
		entries.append({
			"chapter_id": chapter_id, 
			"title": chapter["title"], 
			"house_title": get_house(chapter_id).get("title", ""), 
			"completed": completed, 
			"letter_title": level.final_letter_title if level != null else "", 
			"letter_text": level.final_letter_text if level != null else "", 
			"signature": level.final_letter_signature if level != null else "", 
			"clues": clues, 
		})
	return entries
