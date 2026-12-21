class_name RoomResult
extends RefCounted









const MAX_STARS: = 3

const MAX_WRONG_TAPS: = 3



static func stars_for(hints_used: int, wrong_taps: int) -> int:
	var stars: = 1
	if hints_used == 0:
		stars += 1
	if wrong_taps <= MAX_WRONG_TAPS:
		stars += 1
	return stars



static func star_rules(hints_used: int, wrong_taps: int) -> Array[Dictionary]:
	return [
		{"text": "Chapter complete", "earned": true}, 
		{"text": "No hints used" if hints_used == 0 else "No hints used (%d used)" % hints_used, "earned": hints_used == 0}, 
		{"text": "At most %d wrong taps" % MAX_WRONG_TAPS if wrong_taps <= MAX_WRONG_TAPS
			else "At most %d wrong taps (%d made)" % [MAX_WRONG_TAPS, wrong_taps], "earned": wrong_taps <= MAX_WRONG_TAPS}, 
	]



static func format_time(seconds: float) -> String:
	var whole: = int(floor(maxf(seconds, 0.0)))
	return "%d:%02d" % [whole / 60, whole % 60]
