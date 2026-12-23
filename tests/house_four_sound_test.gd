extends Node
## Checks the sounds of House Four: every room has its own background, every effect is there, the special
## moments play the right one, and nothing is left behind when the room is left.
##   godot --headless --path . res://tests/house_four_sound_test.tscn

const ROOMS := ["crane_halt", "servants_hall", "nursery", "long_gallery", "library", "orangery", "lavinias_rooms", "crane_vault"]

var _passed := 0
var _failed := 0


func _ready() -> void:
	_run.call_deferred()


func _check(good: bool, what: String) -> void:
	if good:
		_passed += 1
	else:
		_failed += 1
		print("FAILED: ", what)


func _run() -> void:
	SaveManager.save_path = "user://house_four_sound_test.cfg"
	SaveManager.reset_progress()
	for id: String in ROOMS:
		await _check_room(id)
	var other: Node = load("res://scenes/bedroom.tscn").instantiate()
	add_child(other)
	await get_tree().process_frame
	_check(AudioManager._room_sounds.is_empty() and not AudioManager._music_player.playing, "Other houses keep their own sounds")
	AudioManager.play_sfx("open")
	_check(_last() == AudioManager._stream_cache["open"], "Other houses still use the general effects")
	other.queue_free()
	await get_tree().process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.save_path))
	print("RESULT: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _last() -> AudioStream:
	return AudioManager._sfx_players[posmod(AudioManager._next_player_index - 1, AudioManager._sfx_players.size())].stream


func _heard(level: LevelData, sound_name: String, moment: String) -> void:
	_check(level.sounds.get(sound_name) != null and _last() == level.sounds[sound_name], "%s: %s plays '%s'" % [level.chapter_id, moment, sound_name])


func _check_room(id: String) -> void:
	SaveManager.set_flag("door_unlocked_" + id)
	var room: Node = load("res://scenes/%s.tscn" % id).instantiate()
	add_child(room)
	await get_tree().process_frame
	var level: LevelData = room.level_data
	var background := level.room_sound as AudioStreamWAV
	_check(background != null and background.loop_mode == AudioStreamWAV.LOOP_FORWARD, id + " has a background that repeats")
	_check(background != null and absf(background.loop_end - 24 * 22050) < 2, id + " repeats from its very end")
	_check(AudioManager._music_player.playing and AudioManager._music_player.stream == background, id + " plays its background")
	for sound_name: String in AudioManager.FALLBACK_SOUNDS:
		if sound_name not in ["power_down", "power_up", "star"]:
			_check(level.sounds.get(sound_name) is AudioStream, "%s has '%s'" % [id, sound_name])
	for effect in get_tree().get_nodes_in_group("room_effects"):
		if effect is ShuntingTrain:
			effect.set_state(ShuntingTrain.State.ARRIVING)
			_heard(level, "train_arrive", "the train comes")
			effect.set_state(ShuntingTrain.State.LEAVING)
			_heard(level, "train_leave", "the train goes")
		elif effect is ClockworkToys:
			effect.catch_toy(0)
			_heard(level, "toy_catch", "catching a toy")
		elif effect is DustSheets:
			effect.pull_sheet(0)
			_heard(level, "sheet", "pulling a sheet")
		elif effect is CipherList:
			effect.turn(1)
			_heard(level, "dial_tick", "turning the wheel")
		elif effect is ShadowPlay:
			_check(level.sounds.has("lamp_roll"), "The lamp has a sound")
			effect.fade_out()
			_heard(level, "walter_comes", "the ending")
		elif effect is NoiseMeter:
			effect._strike_time = effect.strike_every - 0.001
			effect._process(0.01)
			_heard(level, "clock_strike", "the clock")
			effect._wake()
			_heard(level, "bed_creak", "waking her")
		elif effect is VaultFinale:
			effect.fade_out()
			_heard(level, "vault_ending", "the ending")
	if id == "crane_vault":
		var dial: DialLock = room.get_node("KeypadLock")
		dial.turn(1)
		_heard(level, "dial_tick", "turning the dial")
		room._on_container_opened(room.get_node("%HiddenObjects/CoffinRuth"))
		_heard(level, "coffin_open", "opening a coffin")
		room._on_container_opened(room.get_node("%HiddenObjects/ToolBag"))
		_heard(level, "open", "opening the tool bag")
	room.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(not AudioManager._music_player.playing, id + " is silent after leaving")
	for player in AudioManager._sfx_players:
		_check(not player.playing or player.stream.get_length() <= 1.5, id + " leaves no long effect behind")
