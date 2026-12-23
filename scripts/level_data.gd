class_name LevelData
extends Resource




@export var chapter_id: StringName = &""
@export var room_name: String = "The Old Bedroom"
@export_multiline var intro_message: String = ""

@export_group("Difficulty")


@export var free_hints: int = 1

@export var hint_cooldown_seconds: float = 3.0

@export var hint_area_radius: float = 85.0

@export var hint_area_offset: float = 25.0


@export var objective_riddles: bool = false
## The object list shows only black shapes, no names, until an object is found.
@export var objective_silhouettes: bool = false

@export_group("Tutorial")


@export var show_tutorial: bool = false

@export_group("Entry Lock")

@export var entry_code: String = ""
@export var entry_title: String = "A Locked Door"
@export_multiline var entry_prompt: String = ""

@export_multiline var entry_hint_first: String = ""

@export_multiline var entry_hint_second: String = ""

@export var entry_hint_first_after: int = 2
@export var entry_hint_second_after: int = 4

@export_group("Completion")

## Seconds between the last object and the victory screen (longer if the room has an ending to watch).
@export var victory_delay_seconds: float = 2.5
@export var chapter_title: String = "Chapter One Complete"
@export_multiline var chapter_hook: String = ""

@export_group("Final Letter")
@export var final_letter_title: String = "A Letter Left Behind"
@export_multiline var final_letter_text: String = ""
@export var final_letter_signature: String = ""
## The letter appears in cipher first, set to this letter, then turns into plain words ("" = never).
@export var final_letter_cipher: String = ""

@export_group("Sound")
## The background of the room, playing round and round. Empty = the general music, if there is any.
@export var room_sound: AudioStream
## Sound effects of this room by name ("open", "collect"...). Names that are missing use the general ones.
## Every sound must be named here, not only loaded by a script, or it is left out of the level's download.
@export var sounds: Dictionary = {}

@export_group("Journal Memory")
## A short memory added to the journal's clues when the chapter is finished ("" = none).
@export var journal_memory_title: String = ""
@export_multiline var journal_memory_text: String = ""
