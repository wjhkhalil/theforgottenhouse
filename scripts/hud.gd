class_name Hud
extends CanvasLayer









signal hint_requested
signal pause_requested

const FOUND_COLOR: = Color(0.6, 0.88, 0.55)
const NOT_FOUND_COLOR: = Color(0.75, 0.7, 0.62)

const COMPACT_AFTER: = 7

@onready var _room_label: Label = %RoomLabel
@onready var _progress_label: Label = %ProgressLabel
@onready var _time_label: Label = %TimeLabel
@onready var _hint_button: Button = %HintButton
@onready var _sound_button: Button = %SoundButton
@onready var _pause_button: Button = %PauseButton
@onready var _objective_list: VBoxContainer = %ObjectiveList
@onready var _objective_scroll: ScrollContainer = %ObjectiveScroll
@onready var _objective_panel: Control = $Root / ObjectivePanel
@onready var _objective_title: Button = %ObjectiveTitle
@onready var _objective_separator: Control = $Root / ObjectivePanel / VBox / Separator



static var _list_closed: bool = false


var _entries: Dictionary = {}
var _compact: bool = false
var _riddles: bool = false
var _silhouette_grid: GridContainer = null

var hint_cooldown_seconds: float = 3.0

var _gameplay_enabled: bool = true
var _hint_cooling_down: bool = false


func _ready() -> void :
	_hint_button.pressed.connect(_on_hint_button_pressed)
	_pause_button.pressed.connect(_on_pause_button_pressed)
	_sound_button.pressed.connect(_on_sound_button_pressed)
	_update_sound_button()
	_objective_title.pressed.connect(_on_objective_title_pressed)
	_objective_title.draw.connect(_draw_title_arrow)
	_apply_list_closed()
	get_viewport().size_changed.connect(_fit_objective_list)




func setup(room_name: String, objects: Array[HiddenObject], use_riddles: bool = false, use_silhouettes: bool = false) -> void :
	_room_label.text = room_name
	for child in _objective_list.get_children():
		child.queue_free()
	_entries.clear()
	_riddles = use_riddles
	_silhouette_grid = null
	if use_silhouettes:
		_silhouette_grid = GridContainer.new()
		_silhouette_grid.columns = 4
		_silhouette_grid.add_theme_constant_override("h_separation", 5)
		_silhouette_grid.add_theme_constant_override("v_separation", 5)
		_objective_list.add_child(_silhouette_grid)
	var required_count: = 0
	for hidden_object in objects:
		if hidden_object.data != null and hidden_object.data.is_required:
			required_count += 1
	_compact = required_count > COMPACT_AFTER
	_objective_list.add_theme_constant_override("separation", 4 if _compact else 8)
	for hidden_object in objects:
		if hidden_object.data != null and hidden_object.data.is_required:
			_add_entry(hidden_object.data)
	_fit_objective_list.call_deferred()



func _fit_objective_list() -> void :
	if not is_inside_tree():
		return
	var title_height: = _objective_scroll.position.y + 24.0
	var available: = get_viewport().get_visible_rect().size.y - _objective_panel.position.y - title_height - 12.0
	_objective_scroll.custom_minimum_size.y = minf(_objective_list.get_combined_minimum_size().y, maxf(available, 80.0))



func update_time(seconds: float) -> void :
	var text: = RoomResult.format_time(seconds)
	if _time_label.text != text:
		_time_label.text = text



func get_hint_button_rect() -> Rect2:
	return _hint_button.get_global_rect()



func refresh_sound_button() -> void :
	_update_sound_button()



func update_progress(found_count: int, total_count: int) -> void :
	_progress_label.text = "Objects Found: %d / %d" % [found_count, total_count]
	if found_count > 0:

		var tween: = create_tween()
		_progress_label.modulate = PlaceholderArt.WARM * 1.3
		tween.tween_property(_progress_label, "modulate", Color.WHITE, 0.6)



func mark_collected(object_id: StringName) -> void :
	if not _entries.has(object_id):
		return
	var entry: Dictionary = _entries[object_id]
	var icon: ObjectIcon = entry["icon"]
	var name_label: Label = entry["name_label"]
	icon.is_collected = true
	name_label.modulate = Color(1, 1, 1, 0.6)

	name_label.text = (entry["data"] as HiddenObjectData).display_name
	if _silhouette_grid != null:
		icon.tooltip_text = name_label.text
	var status_label: Label = entry["status_label"]
	if status_label != null:
		status_label.text = "Found!"
		status_label.add_theme_color_override("font_color", FOUND_COLOR)



func get_entry_text(object_id: StringName) -> String:
	if not _entries.has(object_id):
		return ""
	return (_entries[object_id]["name_label"] as Label).text



## Puts these objects at the end of the list, under a heading of their own. Returns the heading.
func add_entry_group(title: String, object_ids: PackedStringArray) -> Label:
	var heading: = Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color(0.95, 0.76, 0.48))
	_objective_list.add_child(heading)
	for object_id in object_ids:
		if _entries.has(StringName(object_id)):
			_objective_list.move_child(_entries[StringName(object_id)]["row"], -1)
	_fit_objective_list.call_deferred()
	return heading


## Shows other words than the object's name, with or without its picture. Found objects keep their name.
func set_entry_text(object_id: StringName, text: String, show_picture: bool) -> void :
	if not _entries.has(object_id) or (_entries[object_id]["icon"] as ObjectIcon).is_collected:
		return
	(_entries[object_id]["name_label"] as Label).text = text
	(_entries[object_id]["icon"] as ObjectIcon).hide_picture = not show_picture


func set_hint_needs_ad(needs_ad: bool) -> void :
	_hint_button.text = "Hint (Ad)" if needs_ad else "Hint"
	_hint_button.tooltip_text = ("Watch a short ad for another clue (H)" if needs_ad
		else "Get a clue about where an object is hidden (H)")



func set_gameplay_enabled(enabled: bool) -> void :
	_gameplay_enabled = enabled
	_pause_button.disabled = not enabled
	_hint_button.disabled = not enabled or _hint_cooling_down


## One black shape in the grid. Its name appears as a tooltip once it is found.
func _add_silhouette(object_data: HiddenObjectData) -> void :
	var icon: = ObjectIcon.new()
	icon.custom_minimum_size = Vector2(52, 52)
	icon.object_data = object_data
	icon.silhouette = true
	icon.mouse_filter = Control.MOUSE_FILTER_PASS
	var name_label: = Label.new()
	name_label.text = "???"
	name_label.hide()
	icon.add_child(name_label)
	_silhouette_grid.add_child(icon)
	_entries[object_data.object_id] = {"icon": icon, "name_label": name_label, "status_label": null, "data": object_data}


func _add_entry(object_data: HiddenObjectData) -> void :
	if _silhouette_grid != null:
		_add_silhouette(object_data)
		return
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)

	var icon: = ObjectIcon.new()
	icon.custom_minimum_size = Vector2(30, 30) if _compact else Vector2(44, 44)
	icon.object_data = object_data
	icon.hide_picture = _riddles

	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)

	var text_column: = VBoxContainer.new()
	text_column.add_theme_constant_override("separation", 0)
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(text_column)

	var name_label: = Label.new()
	name_label.text = object_data.display_name
	if _riddles:
		name_label.text = object_data.riddle_text if object_data.riddle_text != "" else "???"
		name_label.add_theme_color_override("font_color", Color(0.93, 0.85, 0.7))
	if _riddles:

		name_label.add_theme_font_size_override("font_size", 14)
		name_label.custom_minimum_size = Vector2(186, 0)
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	elif _compact:
		name_label.add_theme_font_size_override("font_size", 15)
		name_label.custom_minimum_size = Vector2(186, 0)
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text_column.add_child(name_label)


	var status_label: Label = null
	if not _compact:
		status_label = Label.new()
		status_label.text = "Not found yet"
		status_label.add_theme_font_size_override("font_size", 14)
		status_label.add_theme_color_override("font_color", NOT_FOUND_COLOR)
		text_column.add_child(status_label)

	_objective_list.add_child(row)
	_entries[object_data.object_id] = {
		"row": row, 
		"icon": icon, 
		"name_label": name_label, 
		"status_label": status_label, 
		"data": object_data, 
	}


func _on_objective_title_pressed() -> void :
	AudioManager.play_sfx("click")
	_list_closed = not _list_closed
	_apply_list_closed()



func _apply_list_closed() -> void :
	_objective_scroll.visible = not _list_closed
	_objective_separator.visible = not _list_closed
	_objective_title.queue_redraw()

	_shrink_objective_panel.call_deferred()


func _shrink_objective_panel() -> void :
	_objective_panel.size.y = 0.0



func _draw_title_arrow() -> void :
	var center: = Vector2(_objective_title.size.x - 20.0, _objective_title.size.y / 2.0)
	var tip: = 5.0 if _list_closed else -5.0
	_objective_title.draw_colored_polygon(PackedVector2Array([
		center + Vector2(-7, - tip), center + Vector2(7, - tip), center + Vector2(0, tip), 
	]), Color(0.95, 0.76, 0.48))


func _on_hint_button_pressed() -> void :
	AudioManager.play_sfx("click")
	hint_requested.emit()
	_hint_cooling_down = true
	_hint_button.disabled = true

	get_tree().create_timer(hint_cooldown_seconds, false).timeout.connect(_on_hint_cooldown_finished)


func _on_hint_cooldown_finished() -> void :
	_hint_cooling_down = false
	_hint_button.disabled = not _gameplay_enabled


func _on_pause_button_pressed() -> void :
	AudioManager.play_sfx("click")
	pause_requested.emit()


func _on_sound_button_pressed() -> void :
	AudioManager.toggle_muted()
	AudioManager.play_sfx("click")
	_update_sound_button()


func _update_sound_button() -> void :
	_sound_button.text = "Sound: Off" if AudioManager.is_muted else "Sound: On"
