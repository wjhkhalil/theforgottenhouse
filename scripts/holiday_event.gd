class_name HolidayEvent
extends RefCounted
## The special events: small houses that are only in the main menu between two
## dates. They are NOT part of SaveManager.CHAPTERS, so they never change the
## normal houses, their unlocking or the Continue button.
##
## TO BRING ONE BACK NEXT YEAR: change its "start" and "end" below.
## TO ADD ONE: add an entry to EVENTS. The dates of two events must not overlap.
## TO TRY ONE OUTSIDE ITS DATES: write its id in PREVIEW_EVENT and run the game
## from Godot (F5). The exported app (phone, Play Store) always follows the dates.

## Only used when running from Godot, for example "lovers_letters". Empty = the
## event of today, or the next one that is coming.
const PREVIEW_EVENT := "sixteenth_horse"

## "start" and "end" are the first and last day (year-month-day, in the player's
## own time zone). "chapters" are in play order: tools/split_build.py makes one
## pack per room, which must be uploaded to the asset server like every chapter.
const EVENTS: Array[Dictionary] = [
	{
		"start": "2026-12-24",
		"end": "2027-01-10",
		## "finished": false = more rooms are still to come (see SaveManager.HOUSES).
		"house": {"id": "winter_house", "title": "Holiday Special: The Winter House", "finished": true},
		"look": "snow",
		"menu_title": "THE WINTER HOUSE",
		"menu_text": "It is always the same evening here, at one minute to midnight.",
		"enter_text": "Enter the Winter House",
		"return_text": "Return to the Winter House",
		"label": "Holiday Special",
		"chapters": [
			{"id": "snowy_porch", "house": "winter_house", "title": "Part One: The Snowy Porch", "scene": "res://scenes/snowy_porch.tscn"},
			{"id": "christmas_parlour", "house": "winter_house", "title": "Part Two: The Christmas Parlour", "scene": "res://scenes/christmas_parlour.tscn"},
			{"id": "winter_kitchen", "house": "winter_house", "title": "Part Three: The Christmas Kitchen", "scene": "res://scenes/winter_kitchen.tscn"},
			{"id": "elsies_bedroom", "house": "winter_house", "title": "Part Four: Elsie's Bedroom", "scene": "res://scenes/elsies_bedroom.tscn"},
			{"id": "clock_room", "house": "winter_house", "title": "Part Five: The New Year Clock Room", "scene": "res://scenes/clock_room.tscn"},
		],
	},
	{
		"start": "2027-02-01",
		"end": "2027-02-16",
		"house": {"id": "lovers_letters", "title": "Valentine's Special: The Lovers' Letters", "finished": true},
		"look": "petals",
		"menu_title": "THE LOVERS' LETTERS",
		"menu_text": "They wrote to each other in secret. Then, one January, the letters stopped.",
		"enter_text": "Enter the Rose Garden",
		"return_text": "Return to the Letters",
		"label": "Valentine's Special",
		"chapters": [
			{"id": "rose_garden", "house": "lovers_letters", "title": "Part One: The Rose Garden", "scene": "res://scenes/rose_garden.tscn"},
			{"id": "gardeners_cottage", "house": "lovers_letters", "title": "Part Two: The Gardener's Cottage", "scene": "res://scenes/gardeners_cottage.tscn"},
			{"id": "conservatory", "house": "lovers_letters", "title": "Part Three: The Conservatory", "scene": "res://scenes/conservatory.tscn"},
			{"id": "henrys_room", "house": "lovers_letters", "title": "Part Four: Henry's Room", "scene": "res://scenes/henrys_room.tscn"},
			{"id": "writing_room", "house": "lovers_letters", "title": "Part Five: The Writing Room", "scene": "res://scenes/writing_room.tscn"},
		],
	},
	{
		"start": "2027-02-25",
		"end": "2027-03-14",
		"house": {"id": "crescent_nights", "title": "Ramadan Special: Nights of the Crescent", "finished": true},
		"look": "lanterns",
		"menu_title": "NIGHTS OF THE CRESCENT",
		"menu_text": "Every night somebody left a lantern in the lane. Tonight nobody has.",
		"enter_text": "Enter Lantern Lane",
		"return_text": "Return to Lantern Lane",
		"label": "Ramadan Special",
		"chapters": [
			{"id": "night_bazaar", "house": "crescent_nights", "title": "Part One: The Night Bazaar", "scene": "res://scenes/night_bazaar.tscn"},
			{"id": "lantern_workshop", "house": "crescent_nights", "title": "Part Two: The Lantern Maker's Workshop", "scene": "res://scenes/lantern_workshop.tscn"},
			{"id": "courtyard_kitchen", "house": "crescent_nights", "title": "Part Three: The Courtyard Kitchen", "scene": "res://scenes/courtyard_kitchen.tscn"},
			{"id": "lantern_rooftop", "house": "crescent_nights", "title": "Part Four: The Rooftop", "scene": "res://scenes/lantern_rooftop.tscn"},
		],
	},
	{
		"start": "2027-03-20",
		"end": "2027-04-11",
		## Rooms 2 to 4 are still to be built: add them here, then set "finished" to true.
		"house": {"id": "easter_gardens", "title": "Easter Special: The Egg Hunt at Ashworth Gardens", "finished": true},
		"look": "blossom",
		"menu_title": "THE EGG HUNT",
		"menu_text": "Mr Wren hid thirteen eggs last night. This morning somebody has moved them all.",
		"enter_text": "Enter the Garden",
		"return_text": "Return to the Garden",
		"label": "Easter Special",
		"chapters": [
			{"id": "walled_garden", "house": "easter_gardens", "title": "Part One: The Walled Garden", "scene": "res://scenes/walled_garden.tscn"},
			{"id": "greenhouse", "house": "easter_gardens", "title": "Part Two: The Greenhouse", "scene": "res://scenes/greenhouse.tscn"},
			{"id": "hen_house", "house": "easter_gardens", "title": "Part Three: The Hen House", "scene": "res://scenes/hen_house.tscn"},
			{"id": "garden_chapel", "house": "easter_gardens", "title": "Part Four: The Garden Chapel", "scene": "res://scenes/garden_chapel.tscn"},
		],
	},
	{
		"start": "2027-06-15",
		"end": "2027-08-31",
		"house": {"id": "sixteenth_horse", "title": "Summer Special: The Sixteenth Horse", "finished": true},
		"look": "seaside",
		"menu_title": "THE SIXTEENTH HORSE",
		"menu_text": "There were sixteen horses on the carousel last night. This morning there are fifteen.",
		"enter_text": "Enter the Fair",
		"return_text": "Return to the Fair",
		"label": "Summer Special",
		"chapters": [
			{"id": "fairground", "house": "sixteenth_horse", "title": "Part One: The Fairground", "scene": "res://scenes/fairground.tscn"},
			{"id": "fortune_tent", "house": "sixteenth_horse", "title": "Part One: The Fortune Teller's Tent", "scene": "res://scenes/fortune_tent.tscn"},
			{"id": "hotel_lobby", "house": "sixteenth_horse", "title": "Part Two: The Hotel Lobby", "scene": "res://scenes/hotel_lobby.tscn",
				"opens": "2027-07-13", "opens_text": "The hotel opens its doors on 13 July."},
			{"id": "low_tide_pier", "house": "sixteenth_horse", "title": "Part Two: The Pier at Low Tide", "scene": "res://scenes/low_tide_pier.tscn",
				"opens": "2027-07-13", "opens_text": "The hotel opens its doors on 13 July."},
			{"id": "lighthouse_ball", "house": "sixteenth_horse", "title": "Part Three: The Lighthouse Ball", "scene": "res://scenes/lighthouse_ball.tscn",
				"opens": "2027-08-10", "opens_text": "The lighthouse ball is on 10 August."},
		],
	},
]

## The automated tests set this to pretend it is another day.
static var date_override: String = ""


## The event that is on now, or {} when there is none.
static func get_current() -> Dictionary:
	# Dates written as year-month-day sort correctly as plain text.
	var today := _get_today()
	var previewing := _is_previewing()
	if previewing and PREVIEW_EVENT != "":
		for event in EVENTS:
			if event["house"]["id"] == PREVIEW_EVENT:
				return event
	for event in EVENTS:
		if today >= event["start"] and today <= event["end"]:
			return event
	if previewing:
		for event in EVENTS:
			if today < event["start"]:
				return event
		return EVENTS[-1]
	return {}


static func _get_today() -> String:
	return date_override if date_override != "" else Time.get_date_string_from_system()


static func _is_previewing() -> bool:
	# "editor" is only true when running from Godot, never in an exported app.
	return date_override == "" and (OS.has_feature("editor") or OS.get_cmdline_user_args().has("--holiday"))


## A room can have a date of its own ("opens"). Before that day it stays shut.
static func is_open(chapter: Dictionary) -> bool:
	return _get_today() >= String(chapter.get("opens", "")) or _is_previewing()


## The rooms of the current event that can be played today.
static func get_open_chapters() -> Array:
	return get_chapters().filter(is_open)


static func is_active() -> bool:
	return not get_current().is_empty()


## The last day of the current event as text, such as "10 January".
static func get_end_text() -> String:
	const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August",
		"September", "October", "November", "December"]
	var event := get_current()
	if event.is_empty():
		return ""
	var parts := String(event["end"]).split("-")
	return "%d %s" % [int(parts[2]), MONTHS[int(parts[1]) - 1]]


## The rooms of the current event ([] when there is none).
static func get_chapters() -> Array:
	return get_current().get("chapters", [])


## The rooms of every event, also those that are over: the journal keeps them.
static func get_all_chapters() -> Array:
	var all: Array = []
	for event in EVENTS:
		all.append_array(event["chapters"])
	return all


## The event a room belongs to, or {} for a room of the normal houses.
static func get_event_of(chapter_id: String) -> Dictionary:
	for event in EVENTS:
		for chapter: Dictionary in event["chapters"]:
			if chapter["id"] == chapter_id:
				return event
	return {}


static func has_chapter(chapter_id: String) -> bool:
	return not get_event_of(chapter_id).is_empty()


static func get_house(chapter_id: String) -> Dictionary:
	return get_event_of(chapter_id).get("house", {})


## The place of a room in its own event (0 = first), or -1.
static func get_index(chapter_id: String) -> int:
	var chapters: Array = get_event_of(chapter_id).get("chapters", [])
	for i in range(chapters.size()):
		if chapters[i]["id"] == chapter_id:
			return i
	return -1


## The room after `chapter_id`, or {} if it was the last one of its event.
static func get_next_chapter(chapter_id: String) -> Dictionary:
	var chapters: Array = get_event_of(chapter_id).get("chapters", [])
	var index := get_index(chapter_id)
	if index < 0 or index + 1 >= chapters.size():
		return {}
	return chapters[index + 1]
