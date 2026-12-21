class_name HolidayEvent
extends RefCounted
## The Holiday Special: "The Winter House", a separate house that is only in the
## main menu between two dates. It is NOT part of SaveManager.CHAPTERS, so it
## never changes the normal houses, their unlocking or the Continue button.
##
## TO BRING IT BACK NEXT YEAR: change START_DATE and END_DATE.
## TO TRY IT OUTSIDE THE DATES: just run the game from Godot (F5). The exported
## app (phone, Play Store) always follows the dates.

## First and last day of the event (year-month-day, in the player's own time zone).
const START_DATE := "2026-12-24"
const END_DATE := "2027-01-10"

## "finished": false = more rooms are still to come (see SaveManager.HOUSES).
const HOUSE := {"id": "winter_house", "title": "Holiday Special: The Winter House", "finished": true}

## The rooms, in play order. tools/split_build.py makes one pack per room, which
## must be uploaded to the asset server like every other chapter.
const CHAPTERS: Array[Dictionary] = [
	{"id": "snowy_porch", "house": "winter_house", "title": "Part One: The Snowy Porch", "scene": "res://scenes/snowy_porch.tscn"},
	{"id": "christmas_parlour", "house": "winter_house", "title": "Part Two: The Christmas Parlour", "scene": "res://scenes/christmas_parlour.tscn"},
	{"id": "winter_kitchen", "house": "winter_house", "title": "Part Three: The Christmas Kitchen", "scene": "res://scenes/winter_kitchen.tscn"},
	{"id": "elsies_bedroom", "house": "winter_house", "title": "Part Four: Elsie's Bedroom", "scene": "res://scenes/elsies_bedroom.tscn"},
	{"id": "clock_room", "house": "winter_house", "title": "Part Five: The New Year Clock Room", "scene": "res://scenes/clock_room.tscn"},
]

## The automated test sets this to pretend it is another day.
static var date_override: String = ""


static func is_active() -> bool:
	# "editor" is only true when running from Godot, never in an exported app.
	if date_override == "" and (OS.has_feature("editor") or OS.get_cmdline_user_args().has("--holiday")):
		return true
	var today := date_override if date_override != "" else Time.get_date_string_from_system()
	# Dates written as year-month-day sort correctly as plain text.
	return today >= START_DATE and today <= END_DATE


## The last day as text, such as "10 January".
static func get_end_text() -> String:
	const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August",
		"September", "October", "November", "December"]
	var parts := END_DATE.split("-")
	return "%d %s" % [int(parts[2]), MONTHS[int(parts[1]) - 1]]


static func has_chapter(chapter_id: String) -> bool:
	return get_index(chapter_id) >= 0


static func get_index(chapter_id: String) -> int:
	for i in range(CHAPTERS.size()):
		if CHAPTERS[i]["id"] == chapter_id:
			return i
	return -1


## The room after `chapter_id`, or {} if it was the last one.
static func get_next_chapter(chapter_id: String) -> Dictionary:
	var index := get_index(chapter_id)
	if index < 0 or index + 1 >= CHAPTERS.size():
		return {}
	return CHAPTERS[index + 1]
