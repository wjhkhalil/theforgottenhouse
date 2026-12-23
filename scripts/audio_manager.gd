extends Node


















const SFX_FOLDER: = "res://assets/audio/sfx/"
const MUSIC_FOLDER: = "res://assets/audio/music/"
const AUDIO_EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]
const SAMPLE_RATE: = 22050



const FALLBACK_SOUNDS: = {
	"collect": [[659.3, 784.0, 1046.5], 0.09, 0.3], 
	"hint": [[523.3, 392.0], 0.14, 0.22], 
	"click": [[880.0], 0.035, 0.15], 
	"complete": [[392.0, 493.9, 587.3, 784.0], 0.2, 0.28], 
	"paper": [[0.0], 0.18, 0.12], 
	"pause": [[329.6], 0.08, 0.18], 
	"open": [[110.0, 98.0, 146.8], 0.16, 0.3], 
	"unlock": [[523.3, 659.3, 784.0], 0.08, 0.25], 
	"wrong": [[196.0, 174.6], 0.13, 0.25], 
	"keypress": [[1174.7], 0.03, 0.12], 
	"power_down": [[220.0, 146.8, 98.0], 0.12, 0.3], 
	"power_up": [[98.0, 146.8, 220.0], 0.07, 0.22], 
	"star": [[1046.5, 1318.5], 0.09, 0.26], 
	"miss": [[246.9], 0.05, 0.1], 
}

const MUSIC_BUS: = "Music"
const SFX_BUS: = "SFX"

var is_muted: bool = false

var _sfx_players: Array[AudioStreamPlayer] = []
var _next_player_index: int = 0
var _music_player: AudioStreamPlayer
var _stream_cache: Dictionary = {}
## The sounds of the room being played, by name. They are used before the general ones.
var _room_sounds: Dictionary = {}
var _fade: Tween

const MUSIC_DB: = -8.0
const ROOM_DB: = -6.0


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus(MUSIC_BUS)
	_ensure_bus(SFX_BUS)
	for i in range(8):
		var player: = AudioStreamPlayer.new()
		player.bus = SFX_BUS
		add_child(player)
		_sfx_players.append(player)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = MUSIC_BUS
	_music_player.volume_db = MUSIC_DB
	add_child(_music_player)

	set_muted(SaveManager.sound_muted)
	set_music_volume(SaveManager.music_volume)
	set_sfx_volume(SaveManager.sfx_volume)

	for sound_name: String in FALLBACK_SOUNDS:
		_get_sfx_stream(sound_name)


## `fallback` is played instead when there is no sound called `sound_name`.
func play_sfx(sound_name: String, fallback: String = "") -> void :
	var stream: AudioStream = _room_sounds.get(sound_name)
	if stream == null:
		stream = _get_sfx_stream(sound_name)
	if stream == null and fallback != "":
		play_sfx(fallback)
		return
	if stream == null:
		return
	var player: = _sfx_players[_next_player_index]
	_next_player_index = (_next_player_index + 1) % _sfx_players.size()
	player.stream = stream
	player.play()


## A room with its own background sound and effects (see LevelData). Other rooms play the general music.
func enter_room(background: AudioStream, sounds: Dictionary) -> void :
	_room_sounds = sounds
	if background == null:
		play_music()
		return
	_music_player.stream = background
	_music_player.volume_db = -40.0
	_music_player.play()
	_fade = create_tween()
	_fade.tween_property(_music_player, "volume_db", ROOM_DB, 2.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func leave_room(background: AudioStream) -> void :
	# Long effects, like the train, must not go on in the menu.
	for player in _sfx_players:
		if player.playing and player.stream in _room_sounds.values() and player.stream.get_length() > 1.5:
			player.stop()
	_room_sounds = {}
	if _fade != null:
		_fade.kill()
	if background != null and _music_player.stream == background:
		_music_player.stop()
		_music_player.stream = null
	_music_player.volume_db = MUSIC_DB


func play_music(track_name: String = "ambient") -> void :
	var path: = _find_audio_file(MUSIC_FOLDER + track_name)
	if path == "":
		return
	if _music_player.playing and _music_player.stream != null and _music_player.stream.resource_path == path:
		return
	_music_player.stream = load(path)
	_music_player.play()


func set_muted(muted: bool) -> void :
	is_muted = muted
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), muted)



func toggle_muted() -> void :
	set_muted( not is_muted)
	SaveManager.set_sound_muted(is_muted)



func set_music_volume(volume: float) -> void :
	_set_bus_volume(MUSIC_BUS, volume)



func set_sfx_volume(volume: float) -> void :
	_set_bus_volume(SFX_BUS, volume)


func _set_bus_volume(bus_name: String, volume: float) -> void :
	var index: = AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	volume = clampf(volume, 0.0, 1.0)

	AudioServer.set_bus_mute(index, volume <= 0.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.001)))



func _ensure_bus(bus_name: String) -> void :
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	var index: = AudioServer.bus_count
	AudioServer.add_bus(index)
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")


func _get_sfx_stream(sound_name: String) -> AudioStream:
	if _stream_cache.has(sound_name):
		return _stream_cache[sound_name]
	var stream: AudioStream = null
	var path: = _find_audio_file(SFX_FOLDER + sound_name)
	if path != "":
		stream = load(path)
	elif FALLBACK_SOUNDS.has(sound_name):
		stream = _generate_tone_stream(FALLBACK_SOUNDS[sound_name])
	_stream_cache[sound_name] = stream
	return stream




func _find_audio_file(path_without_extension: String) -> String:
	for extension in AUDIO_EXTENSIONS:
		var path: = path_without_extension + "." + extension
		if ResourceLoader.exists(path):
			return path
	return ""



func _generate_tone_stream(recipe: Array) -> AudioStreamWAV:
	var frequencies: Array = recipe[0]
	var note_length: float = recipe[1]
	var volume: float = recipe[2]
	var samples_per_note: = int(note_length * SAMPLE_RATE)
	var bytes: = PackedByteArray()
	bytes.resize(samples_per_note * frequencies.size() * 2)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 42

	for note_index in range(frequencies.size()):
		var frequency: float = frequencies[note_index]
		for i in range(samples_per_note):
			var time: = float(i) / SAMPLE_RATE
			var progress: = float(i) / samples_per_note

			var envelope: = minf(progress * 20.0, 1.0) * pow(1.0 - progress, 2.0)
			var wave: = 0.0
			if frequency <= 0.0:
				wave = rng.randf_range(-1.0, 1.0) * 0.6
			else:
				wave = sin(TAU * frequency * time) + 0.3 * sin(TAU * frequency * 2.0 * time)
			var sample: = clampf(wave * envelope * volume, -1.0, 1.0)
			bytes.encode_s16((note_index * samples_per_note + i) * 2, int(sample * 32767.0))

	var stream: = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream
