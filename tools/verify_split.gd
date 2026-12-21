extends SceneTree
## Headless check of the split build: mount a level pack over the base app,
## open the level, and report what it actually loaded.
##
## Run from any folder:
##   godot --headless --main-pack build/forgotten-house-base/index.pck \
##         --script tools/verify_split.gd
##
## Optional: pass the level via the LEVEL env var (default: bedroom).

func _initialize() -> void:
	var level: String = OS.get_environment("LEVEL")
	if level.is_empty():
		level = "bedroom"
	var pack_dir: String = OS.get_environment("PACK_DIR")
	if pack_dir.is_empty():
		pack_dir = "build/remote-assets"
	var pck: String = "%s/%s.pck" % [pack_dir, level]

	print("=== split build check: ", level, " ===")
	var scene_path: = "res://scenes/%s.tscn" % level
	var level_data: = "res://resources/levels/%s_level.tres" % level
	print("app alone:  level scene=%s  level data=%s" % [
		ResourceLoader.exists(scene_path), ResourceLoader.exists(level_data)])

	var mounted: = ProjectSettings.load_resource_pack(pck, false)
	print("mount %s -> %s" % [pck, mounted])
	if not mounted:
		print("RESULT: FAIL (pack did not mount)")
		quit(1)
		return

	print("after mount: level scene=%s  level data=%s" % [
		ResourceLoader.exists(scene_path), ResourceLoader.exists(level_data)])

	var packed: PackedScene = load(scene_path)
	if packed == null:
		print("RESULT: FAIL (scene not loadable)")
		quit(1)
		return

	var room: Node = packed.instantiate()
	root.add_child(room)

	# The room builds its HUD and objects in _ready, which needs one frame.
	await process_frame
	await process_frame

	var objects: Array = []
	for n in room.get_node("%HiddenObjects").get_children():
		if n is Area2D and n.get("data") != null:
			var data = n.data
			var tex = data.texture
			objects.append({
				"id": String(data.object_id),
				"texture": tex != null,
				"size": tex.get_size() if tex != null else Vector2.ZERO,
			})
	print("hidden objects: %d" % objects.size())
	var missing := 0
	for o in objects:
		if not o["texture"]:
			missing += 1
			print("  MISSING TEXTURE: ", o["id"])
	print("objects with art: %d/%d" % [objects.size() - missing, objects.size()])

	# The level's own data (title, intro, final letter) must have arrived too.
	var ld = room.level_data
	print("level data: room='%s' chapter=%s intro=%s letter=%s" % [
		ld.room_name if ld else "-", ld.chapter_id if ld else "-",
		(not ld.intro_message.is_empty()) if ld else false,
		(not ld.final_letter_text.is_empty()) if ld else false])

	# Background art actually drawn from the pack.
	var bg = room.get_node_or_null("RoomBackground")
	print("background node=%s texture=%s" % [
		bg != null, (bg.replacement_texture != null) if bg != null else false])

	var ok: bool = objects.size() > 0 and missing == 0 and ld != null
	print("RESULT: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
