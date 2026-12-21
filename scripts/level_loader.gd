extends Node
## Downloads level asset packs on demand and mounts them into res://.
##
## Each level ships as <level>.pck on the CDN. A pack is fetched the first time
## the level is opened, cached in user://level_packs, and mounted with
## ProjectSettings.load_resource_pack(). Once mounted, `res://scenes/<level>.tscn`
## resolves exactly as it would in a full build, so no gameplay code changes.
##
## manifest.json (also on the CDN) lists "levels": { name: {file, bytes, sha256} }.
## Set `base_url` below or via the LEVELS_BASE_URL environment variable/export.

signal progress(chapter_id: String, received: int, total: int)
signal ready_to_open(chapter_id: String)
signal failed(chapter_id: String, reason: String)
signal offline_cache_progress(completed: int, total: int, chapter_id: String)
signal offline_cache_finished
signal offline_cache_failed(reason: String)
signal offline_cache_cancelled
signal online_check_completed(chapter_id: String, success: bool, reason: String)

const CACHE_DIR := "user://level_packs"

## JavaScript that streams a URL into memory and calls back into this script.
## %s = url. The callbacks arrive as the JavaScriptObject properties
## __fhl_chunk / __fhl_done / __fhl_fail set up in _start_web_download().
const _WEB_FETCH_SCRIPT := """
(function(url){
  if (window.__fhl_running) { return false; }
  window.__fhl_running = true;
  window.__fhl_abort = false;
  function push(bytes){
    if (window.__fhl_abort) { return; }
    // Strings cross the Godot boundary intact; typed arrays do not.
    var chunk = 0x8000;
    for (var i = 0; i < bytes.length; i += chunk) {
      var part = bytes.subarray(i, i + chunk);
      var s = '';
      for (var j = 0; j < part.length; j++) { s += String.fromCharCode(part[j]); }
      window.__fhl_chunk(window.btoa(s));
    }
  }
  function finish(){
    window.__fhl_running = false;
    if (!window.__fhl_abort) { window.__fhl_done(); }
  }
  function fail(msg){
    window.__fhl_running = false;
    if (!window.__fhl_abort) { window.__fhl_fail(String(msg)); }
  }
  fetch(url, {cache: 'no-store'}).then(function(resp){
    if (!resp.ok) { throw new Error('HTTP ' + resp.status); }
    if (!resp.body) {
      return resp.arrayBuffer().then(function(b){ push(new Uint8Array(b)); });
    }
    var reader = resp.body.getReader();
    function pump(){
      if (window.__fhl_abort) { reader.cancel(); return; }
      return reader.read().then(function(r){
        if (r.done) { finish(); return; }
        push(r.value);
        return pump();
      });
    }
    return pump();
  }).catch(function(e){
    fail(String((e && e.message) || e));
  });
  return true;
})(%s)
"""

## CDN folder that holds manifest.json and the .pck files.
@export var base_url: String = ""

var _packs: Dictionary = {}          # chapter_id -> true once mounted
var _manifest: Dictionary = {}       # parsed manifest
var _manifest_loaded: bool = false
var _manifest_request: HTTPRequest = null
var _online_request: HTTPRequest = null
var _active_request: HTTPRequest = null
var _active_chapter: String = ""
var _active_file: FileAccess = null
## Web builds queue user:// writes to IndexedDB asynchronously, so the pack is
## collected in memory and written once.
var _active_buffer: PackedByteArray = PackedByteArray()
var _web_active: bool = false
# Untyped on purpose: JavaScriptObject only exists in web builds, and this
# script is shared with native builds.
var _js_chunk: Variant = null
var _js_done: Variant = null
var _js_fail: Variant = null
var _active_bytes: int = 0
var _active_total: int = 0
var _offline_cache_active: bool = false
var _offline_queue: Array[String] = []
var _offline_total: int = 0
var _offline_completed: int = 0
var _offline_current: String = ""


func _ready() -> void :
	DirAccess.make_dir_recursive_absolute(CACHE_DIR)
	if base_url.is_empty():
		base_url = OS.get_environment("LEVELS_BASE_URL")
	if base_url.is_empty():
		base_url = _load_configured_base_url()
	if not base_url.ends_with("/"):
		base_url += "/"


func _load_configured_base_url() -> String:
	# Written by the build/deploy step so the app knows where its packs live.
	var path: = "res://level_packs.json"
	if not FileAccess.file_exists(path):
		return ""
	var text: = FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text)
	if data is Dictionary and data.has("base_url"):
		return String(data["base_url"])
	return ""


func has_asset_server() -> bool:
	return not base_url.is_empty()


func uses_remote_packs() -> bool:
	return not ResourceLoader.exists("res://scenes/bedroom.tscn")


func is_preparing_offline() -> bool:
	return _offline_cache_active


func offline_cached_count(chapter_ids: Array[String]) -> int:
	var count: = 0
	for chapter_id in chapter_ids:
		if ResourceLoader.exists("res://scenes/%s.tscn" % chapter_id) \
		or FileAccess.file_exists(_cached_pack_path(chapter_id)):
			count += 1
	return count


## Download every missing chapter pack so the web build can be played offline.
## Existing packs stay cached, and only one pack downloads at a time.
func prepare_all_for_offline(chapter_ids: Array[String]) -> bool:
	if _offline_cache_active or _active_request != null or _web_active:
		return false
	if base_url.is_empty():
		offline_cache_failed.emit("No asset server configured.")
		return false
	_offline_queue.clear()
	for chapter_id in chapter_ids:
		if ResourceLoader.exists("res://scenes/%s.tscn" % chapter_id):
			continue
		if FileAccess.file_exists(_cached_pack_path(chapter_id)):
			if mount_cached(chapter_id):
				continue
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_cached_pack_path(chapter_id)))
		_offline_queue.append(chapter_id)
	_offline_total = _offline_queue.size()
	_offline_completed = 0
	_offline_current = ""
	_offline_cache_active = true
	if _offline_total == 0:
		_offline_cache_active = false
		offline_cache_finished.emit()
		return true
	_ensure_manifest(_start_next_offline_pack)
	return true


func _start_next_offline_pack() -> void:
	if not _offline_cache_active:
		return
	if _offline_queue.is_empty():
		_offline_cache_active = false
		_offline_current = ""
		offline_cache_finished.emit()
		return
	_offline_current = _offline_queue.pop_front()
	offline_cache_progress.emit(_offline_completed, _offline_total, _offline_current)
	if not ready_to_open.is_connected(_on_offline_pack_ready):
		ready_to_open.connect(_on_offline_pack_ready)
	if not failed.is_connected(_on_offline_pack_failed):
		failed.connect(_on_offline_pack_failed)
	fetch_and_mount(_offline_current)


func _on_offline_pack_ready(chapter_id: String) -> void:
	if not _offline_cache_active or chapter_id != _offline_current:
		return
	_offline_completed += 1
	_offline_current = ""
	offline_cache_progress.emit(_offline_completed, _offline_total, chapter_id)
	call_deferred("_start_next_offline_pack")


func _on_offline_pack_failed(chapter_id: String, reason: String) -> void:
	if not _offline_cache_active or chapter_id != _offline_current:
		return
	_stop_offline_cache()
	offline_cache_failed.emit("Could not cache %s: %s" % [chapter_id, reason])


func cancel_offline_cache() -> void:
	if not _offline_cache_active:
		return
	_stop_offline_cache()
	if _active_request != null or _web_active:
		cancel_download()
	offline_cache_cancelled.emit()


func _stop_offline_cache() -> void:
	_offline_cache_active = false
	_offline_queue.clear()
	_offline_current = ""
	if ready_to_open.is_connected(_on_offline_pack_ready):
		ready_to_open.disconnect(_on_offline_pack_ready)
	if failed.is_connected(_on_offline_pack_failed):
		failed.disconnect(_on_offline_pack_failed)


func is_mounted(chapter_id: String) -> bool:
	return _packs.has(chapter_id)


## True when the scene can be opened right now without waiting on the network.
func is_ready(chapter_id: String) -> bool:
	if _packs.has(chapter_id):
		return true
	return _cached_pack_exists(chapter_id)


## Verify the asset server is reachable before opening a remote chapter.
## Called on every chapter entry, even when its pack is already cached.
func check_online(chapter_id: String) -> void:
	if base_url.is_empty():
		online_check_completed.emit(chapter_id, false, "No asset server configured.")
		return
	if _online_request != null:
		_online_request.queue_free()
	_online_request = HTTPRequest.new()
	add_child(_online_request)
	_online_request.request_completed.connect(_on_online_check_completed.bind(chapter_id), CONNECT_ONE_SHOT)
	var err: Error = _online_request.request(base_url + "manifest.json")
	if err != OK:
		_online_request.queue_free()
		_online_request = null
		online_check_completed.emit(chapter_id, false, "Could not reach the asset server.")


func _on_online_check_completed(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray, chapter_id: String) -> void:
	if _online_request != null:
		_online_request.queue_free()
		_online_request = null
	var online: bool = result == HTTPRequest.RESULT_SUCCESS and code == 200
	online_check_completed.emit(chapter_id, online, "" if online else "No internet connection. Connect to the internet and try again.")


func _cached_pack_path(chapter_id: String) -> String:
	return "%s/%s.pck" % [CACHE_DIR, chapter_id]


func _cached_pack_exists(chapter_id: String) -> bool:
	var path: = _cached_pack_path(chapter_id)
	if not FileAccess.file_exists(path):
		return false
	return _mount(path)


## Mount a pack already on disk. Returns true when the scene is loadable.
func _mount(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var ok: = ProjectSettings.load_resource_pack(path, false)
	return ok


func mount_cached(chapter_id: String) -> bool:
	if _packs.has(chapter_id):
		return true
	var ok: = _mount(_cached_pack_path(chapter_id))
	if ok:
		_packs[chapter_id] = true
	return ok


## Download (or reuse the cached copy) and mount a level pack.
## Emits progress() while downloading, then ready_to_open() or failed().
func fetch_and_mount(chapter_id: String) -> void :
	if _packs.has(chapter_id):
		ready_to_open.emit(chapter_id)
		return
	if mount_cached(chapter_id):
		ready_to_open.emit(chapter_id)
		return
	if base_url.is_empty():
		failed.emit(chapter_id, "No asset server configured.")
		return
	_ensure_manifest(_start_download.bind(chapter_id))


func _ensure_manifest(then: Callable) -> void :
	if _manifest_loaded:
		then.call()
		return
	if _manifest_request != null:
		# One manifest fetch at a time; wait for the running one.
		_manifest_request.request_completed.connect(_on_manifest_ready.bind(then), CONNECT_ONE_SHOT)
		return
	_manifest_request = HTTPRequest.new()
	add_child(_manifest_request)
	_manifest_request.request_completed.connect(_on_manifest_ready.bind(then), CONNECT_ONE_SHOT)
	var err: = _manifest_request.request(base_url + "manifest.json")
	if err != OK:
		_manifest_request.queue_free()
		_manifest_request = null
		then.call()


func _on_manifest_ready(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, then: Callable) -> void :
	if _manifest_request != null:
		_manifest_request.queue_free()
		_manifest_request = null
	if code == 200:
		var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
		if parsed is Dictionary:
			_manifest = parsed
			_manifest_loaded = true
	then.call()


func _start_download(chapter_id: String) -> void :
	var entry: Dictionary = {}
	var levels: Variant = _manifest.get("levels", {})
	if levels is Dictionary and levels.has(chapter_id):
		entry = levels[chapter_id]
	var file: String = String(entry.get("file", "%s.pck" % chapter_id))
	var total: int = int(entry.get("bytes", 0))

	if _active_request != null:
		# Only one download at a time; the caller re-asks when it is free.
		failed.emit(chapter_id, "busy")
		return

	_active_chapter = chapter_id
	_active_bytes = 0
	_active_total = total
	_active_buffer = PackedByteArray()

	var url: String = base_url + file
	if OS.has_feature("web"):
		_start_web_download(url)
	else:
		_start_native_download(url)


## The Godot web build's HTTPRequest (a JS fetch wrapper) stops after the first
## chunk on large files. Fetch in JavaScript and hand the bytes back instead.
func _start_web_download(url: String) -> void :
	_js_chunk = JavaScriptBridge.create_callback(_web_chunk_js)
	_js_done = JavaScriptBridge.create_callback(_web_done_js)
	_js_fail = JavaScriptBridge.create_callback(_web_fail_js)
	var window: Variant = JavaScriptBridge.get_interface("window")
	window.__fhl_chunk = _js_chunk
	window.__fhl_done = _js_done
	window.__fhl_fail = _js_fail
	_web_active = true
	# json_escape() returns the string without quotes; the script needs a JS literal.
	var js: String = _WEB_FETCH_SCRIPT % ('"%s"' % url.json_escape())
	if not JavaScriptBridge.eval(js, true):
		_web_active = false
		_finish_active()
		failed.emit(_active_chapter, "Could not start the download.")
		return


func _web_chunk_js(args: Array) -> void :
	if args.is_empty():
		return
	var b64: String = String(args[0])
	var bytes: PackedByteArray = Marshalls.base64_to_raw(b64)
	_web_chunk(bytes)


func _web_done_js(_args: Array) -> void :
	_web_done()


func _web_fail_js(args: Array) -> void :
	_web_failed(String(args[0]) if not args.is_empty() else "unknown error")


func _web_chunk(chunk: PackedByteArray) -> void :
	if not _web_active:
		return
	_active_buffer.append_array(chunk)
	_active_bytes = _active_buffer.size()
	progress.emit(_active_chapter, _active_bytes, _active_total)


func _web_failed(message: String) -> void :
	if not _web_active:
		return
	_web_active = false
	var chapter_id: = _active_chapter
	_abort_download()
	failed.emit(chapter_id, "Download failed: %s" % message)


func _web_done() -> void :
	if not _web_active:
		return
	_web_active = false
	_on_bytes_ready(_active_chapter)


func _start_native_download(url: String) -> void :
	_active_request = HTTPRequest.new()
	_active_request.use_threads = false
	add_child(_active_request)
	_active_request.request_completed.connect(_on_download_done)
	var err: = _active_request.request(url)
	if err != OK:
		_finish_active()
		failed.emit(_active_chapter, "Could not start the download (%s)." % error_string(err))


func _process(_delta: float) -> void :
	# HTTPRequest has no chunk-reading API in Godot 4; it buffers the body and
	# hands it over in request_completed. Poll the counters for progress only.
	if _active_request == null:
		return
	var received: int = _active_request.get_downloaded_bytes()
	if received != _active_bytes:
		_active_bytes = received
		progress.emit(_active_chapter, _active_bytes, _active_total)


func _on_download_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void :
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		var chapter_id: = _active_chapter
		_abort_download()
		failed.emit(chapter_id, "Download failed (HTTP %d)." % code)
		return
	_active_buffer = body
	_on_bytes_ready(_active_chapter)


## The whole pack is in memory (web) or on disk (native): save and mount it.
func _on_bytes_ready(chapter_id: String) -> void :
	var part: = _cached_pack_path(chapter_id) + ".part"
	var final_path: = _cached_pack_path(chapter_id)
	if _active_file == null and not _active_buffer.is_empty():
		var out: = FileAccess.open(part, FileAccess.WRITE)
		if out == null:
			_abort_download()
			failed.emit(chapter_id, "Cannot write to local storage.")
			return
		out.store_buffer(_active_buffer)
		out.close()
		_active_buffer = PackedByteArray()
	if not FileAccess.file_exists(part):
		_abort_download()
		failed.emit(chapter_id, "The level file did not arrive.")
		return
	if FileAccess.file_exists(final_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(final_path))
	var err: = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(part), ProjectSettings.globalize_path(final_path))
	if err != OK:
		_abort_download()
		failed.emit(chapter_id, "Could not save the level (%s)." % error_string(err))
		return
	_finish_active()
	if mount_cached(chapter_id):
		progress.emit(chapter_id, _active_bytes, _active_bytes)
		ready_to_open.emit(chapter_id)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(final_path))
		failed.emit(chapter_id, "The level file is damaged.")


func _abort_download() -> void :
	var chapter_id: = _active_chapter
	_finish_active()
	if chapter_id.is_empty():
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_cached_pack_path(chapter_id) + ".part"))


func _finish_active() -> void :
	if _active_file != null:
		_active_file.close()
		_active_file = null
	_active_buffer = PackedByteArray()
	if _active_request != null:
		_active_request.queue_free()
		_active_request = null
	_active_chapter = ""


## Stop an in-flight download and throw away its partial file.
func cancel_download() -> void :
	if _active_request != null:
		_active_request.cancel_request()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__fhl_abort = true;", true)
	_web_active = false
	_abort_download()


func downloaded_bytes(chapter_id: String) -> int:
	return int(_manifest.get("levels", {}).get(chapter_id, {}).get("bytes", 0))


## Remove every cached pack (used by Settings > clear cache and by tests).
func clear_cache() -> void :
	for file in DirAccess.get_files_at(CACHE_DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("%s/%s" % [CACHE_DIR, file]))
	_packs.clear()
