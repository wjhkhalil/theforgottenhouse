extends Node
## The single place that opens a level: makes sure the level's asset pack is
## downloaded and mounted, then changes scene. Everything else just calls
## `LevelFlow.open_chapter(chapter)`.
##
## In the editor and in a full (unsplit) build there is nothing to download and
## this changes scene straight away.

const OVERLAY_SCENE: = preload("res://scenes/ui/download_overlay.tscn")

var _busy: bool = false
var _pending: Dictionary = {}
var _overlay: Node = null


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS


## True when this level's scene is not present locally and must be fetched.
## A scene that already exists means a full build (or the editor): load it.
func needs_download(chapter: Dictionary) -> bool:
	if Engine.is_editor_hint():
		return false
	var scene: String = String(chapter.get("scene", ""))
	if ResourceLoader.exists(scene):
		return false
	if LevelLoader.is_mounted(String(chapter.get("id", ""))):
		return false
	return LevelLoader.has_asset_server()


func open_chapter(chapter: Dictionary) -> void :
	var chapter_id: String = String(chapter.get("id", ""))
	var scene: String = String(chapter.get("scene", ""))
	if scene.is_empty():
		return
	if LevelLoader.uses_remote_packs() and LevelLoader.has_asset_server():
		if _busy:
			_pending = chapter
			return
		_busy = true
		_pending = chapter
		get_tree().paused = false
		_show_overlay(chapter, chapter_id)
		LevelLoader.online_check_completed.connect(_on_online_check_completed)
		LevelLoader.check_online(chapter_id)
		return
	if not needs_download(chapter):
		# Already mounted, or running from a full build.
		if ResourceLoader.exists(scene):
			get_tree().change_scene_to_file(scene)
			return
		if LevelLoader.mount_cached(chapter_id):
			get_tree().change_scene_to_file(scene)
			return
		if not LevelLoader.has_asset_server():
			push_error("Level asset for '%s' is missing and no asset server is set." % chapter_id)
			return
	if _busy:
		# Another download is in flight; remember the newest request instead
		# of stacking overlays.
		_pending = chapter
		return
	_busy = true
	_pending = chapter
	get_tree().paused = false
	_show_overlay(chapter, chapter_id)
	LevelLoader.progress.connect(_on_progress)
	LevelLoader.ready_to_open.connect(_on_ready)
	LevelLoader.failed.connect(_on_failed)
	if LevelLoader.is_ready(chapter_id) and LevelLoader.mount_cached(chapter_id):
		_on_ready(chapter_id)
		return
	LevelLoader.fetch_and_mount(chapter_id)


func _on_online_check_completed(chapter_id: String, success: bool, reason: String) -> void:
	if not _busy or String(_pending.get("id", "")) != chapter_id:
		return
	if LevelLoader.online_check_completed.is_connected(_on_online_check_completed):
		LevelLoader.online_check_completed.disconnect(_on_online_check_completed)
	if not success:
		_on_failed(chapter_id, reason)
		return
	LevelLoader.progress.connect(_on_progress)
	LevelLoader.ready_to_open.connect(_on_ready)
	LevelLoader.failed.connect(_on_failed)
	LevelLoader.fetch_and_mount(chapter_id)


func _show_overlay(chapter: Dictionary, chapter_id: String) -> void :
	if _overlay != null and is_instance_valid(_overlay):
		return
	_overlay = OVERLAY_SCENE.instantiate()
	get_tree().root.add_child(_overlay)
	_overlay.cancelled.connect(_on_cancel)
	_overlay.open(String(chapter.get("title", "Preparing the room")),
		"Checking the internet connection and preparing this room.")
	var expected: int = LevelLoader.downloaded_bytes(chapter_id)
	if expected > 0:
		_overlay.set_progress(0, expected)


func _on_progress(chapter_id: String, received: int, total: int) -> void :
	if _busy and String(_pending.get("id", "")) == chapter_id and _overlay != null:
		_overlay.set_progress(received, total)


func _on_ready(chapter_id: String) -> void :
	if not _busy or String(_pending.get("id", "")) != chapter_id:
		return
	var scene: String = String(_pending.get("scene", ""))
	_disconnect()
	_hide_overlay()
	_busy = false
	if not ResourceLoader.exists(scene):
		push_error("Level '%s' mounted but its scene is missing." % chapter_id)
		return
	get_tree().change_scene_to_file.call_deferred(scene)


func _on_failed(chapter_id: String, reason: String) -> void :
	if not _busy or String(_pending.get("id", "")) != chapter_id:
		return
	if reason == "busy":
		return
	_disconnect()
	_busy = false
	if _overlay != null:
		_overlay.show_message(
			"Could not load this room: %s\nCheck your connection and try again." % reason)


func _on_cancel() -> void :
	LevelLoader.cancel_download()
	_disconnect()
	_hide_overlay()
	_busy = false
	_pending = {}


func _disconnect() -> void :
	if LevelLoader.online_check_completed.is_connected(_on_online_check_completed):
		LevelLoader.online_check_completed.disconnect(_on_online_check_completed)
	if LevelLoader.progress.is_connected(_on_progress):
		LevelLoader.progress.disconnect(_on_progress)
	if LevelLoader.ready_to_open.is_connected(_on_ready):
		LevelLoader.ready_to_open.disconnect(_on_ready)
	if LevelLoader.failed.is_connected(_on_failed):
		LevelLoader.failed.disconnect(_on_failed)


func _hide_overlay() -> void :
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.close()
		_overlay.queue_free()
	_overlay = null
