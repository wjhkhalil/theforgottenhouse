extends Control



@onready var _continue_button: Button = %ContinueButton
@onready var _holiday_button: Button = %HolidayButton
@onready var _play_button: Button = %PlayButton
@onready var _chapters_button: Button = %ChaptersButton
@onready var _about_button: Button = %AboutButton
@onready var _journal_button: Button = %JournalButton
@onready var _settings_button: Button = %SettingsButton
@onready var _journal: Journal = %Journal
@onready var _settings: SettingsPanel = %SettingsPanel
@onready var _stars_label: Label = %StarsLabel
@onready var _quit_button: Button = %QuitButton
@onready var _center: Control = %Center
@onready var _menu_row: Control = %MenuRow
@onready var _about_layer: Control = %AboutLayer
@onready var _about_back_button: Button = %AboutBackButton
@onready var _chapters_layer: Control = %ChaptersLayer
@onready var _chapter_list: GridContainer = %ChapterList
@onready var _chapter_scroll: ScrollContainer = %ChapterScroll
@onready var _reset_button: Button = %ResetButton
@onready var _chapters_back_button: Button = %ChaptersBackButton


var _reset_armed: bool = false


func _ready() -> void :

	get_tree().paused = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	_about_layer.hide()
	_chapters_layer.hide()

	_quit_button.visible = not OS.has_feature("web")

	# The Holiday Special is only there on the dates in holiday_event.gd.
	_holiday_button.visible = HolidayEvent.is_active()
	if HolidayEvent.is_active():
		_show_holiday_look()
	_holiday_button.pressed.connect(_on_holiday_pressed)
	_continue_button.pressed.connect(_on_continue_pressed)
	_play_button.pressed.connect(_on_new_game_pressed)
	_chapters_button.pressed.connect(_on_chapters_pressed)
	_about_button.pressed.connect(_on_about_pressed)
	_journal_button.pressed.connect(_on_journal_pressed)
	_settings_button.pressed.connect(_on_settings_pressed)
	_journal.closed.connect(_journal_button.grab_focus)
	_settings.closed.connect(_settings_button.grab_focus)
	_quit_button.pressed.connect(_on_quit_pressed)
	_about_back_button.pressed.connect(_on_about_back_pressed)
	_reset_button.pressed.connect(_on_reset_pressed)
	_chapters_back_button.pressed.connect(_on_chapters_back_pressed)

	_refresh_continue_button()
	resized.connect(_fit_menu)
	_fit_menu.call_deferred()
	AudioManager.play_music()


func _unhandled_input(event: InputEvent) -> void :
	if not event.is_action_pressed("ui_cancel"):
		return
	if _journal.is_open() or _settings.is_open():
		return
	if _about_layer.visible:
		get_viewport().set_input_as_handled()
		_on_about_back_pressed()
	elif _chapters_layer.visible:
		get_viewport().set_input_as_handled()
		_on_chapters_back_pressed()



## While an event is on: its picture and title (see holiday_event.gd), the big
## red button, and the normal buttons in one row along the bottom.
func _show_holiday_look() -> void :
	$Background.hide()
	$Overlay.hide()
	var event: = HolidayEvent.get_current()
	%HolidayBackdrop.look = event["look"]
	$Center/HolidayLayout/TopRow/TextBox/Title.text = event["menu_title"]
	$Center/HolidayLayout/TopRow/TextBox/Description.text = event["menu_text"]
	var waiting: = SaveManager.get_holiday_waiting_text()
	if waiting != "":
		$Center/HolidayLayout/TopRow/TextBox/Description.text = waiting
	_holiday_button.text = event["enter_text"]
	%HolidayBackdrop.show()
	_menu_row.hide()
	%HolidayLayout.show()
	for button: Button in [_continue_button, _play_button, _chapters_button, _journal_button, _settings_button, _about_button, _quit_button]:
		button.reparent(%HolidayButtons, false)
		button.custom_minimum_size = Vector2(0, 48)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 18)
		_colour_button(button, Color(0.07, 0.11, 0.19, 0.92), Color(0.42, 0.53, 0.68))
	_colour_button(_holiday_button, Color(0.55, 0.08, 0.09), Color(0.95, 0.76, 0.48))

	var room: = SaveManager.get_holiday_chapter()
	var number: = HolidayEvent.get_index(room["id"]) + 1
	if number > 1 or not SaveManager.get_room_progress(room["id"])["collected"].is_empty():
		_holiday_button.text = "%s\nRoom %d of %d" % [event["return_text"], number, HolidayEvent.get_chapters().size()]
		_holiday_button.add_theme_font_size_override("font_size", 19)
	%HolidayDates.text = "%s, until %s" % [event["label"], HolidayEvent.get_end_text()]

	# The button row takes the bottom corner, so the version goes to the top one.
	var version: Label = %VersionLabel
	version.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)


func _colour_button(button: Button, fill: Color, border: Color) -> void :
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var style: = button.get_theme_stylebox("hover" if state == "hover_pressed" else state).duplicate() as StyleBoxFlat
		if style == null:
			continue
		style.bg_color = fill if state == "normal" else (fill.darkened(0.25) if state == "pressed" else fill.lightened(0.12))
		style.border_color = border if state == "normal" else border.lightened(0.3)
		style.content_margin_left = 10.0
		style.content_margin_right = 10.0
		button.add_theme_stylebox_override(state, style)


func _fit_menu() -> void :
	var needed: = _center.get_combined_minimum_size()
	var fit: = minf(1.0, minf(size.x / needed.x, size.y / needed.y))
	_center.pivot_offset = size / 2.0
	_center.scale = Vector2(fit, fit)


func _refresh_continue_button() -> void :
	_continue_button.visible = SaveManager.has_progress()
	if _holiday_button.visible:
		_continue_button.tooltip_text = SaveManager.get_continue_chapter()["title"]
		_holiday_button.grab_focus()
	elif _continue_button.visible:
		_continue_button.tooltip_text = SaveManager.get_continue_chapter()["title"]
		_continue_button.grab_focus()
	else:
		_play_button.grab_focus()


func _start_chapter(chapter: Dictionary) -> void :
	AudioManager.play_sfx("click")
	LevelFlow.open_chapter(chapter)


func _on_continue_pressed() -> void :
	_start_chapter(SaveManager.get_continue_chapter())



func _on_holiday_pressed() -> void :
	_start_chapter(SaveManager.get_holiday_chapter())


func _on_new_game_pressed() -> void :
	var first_chapter: Dictionary = SaveManager.CHAPTERS[0]
	SaveManager.clear_room_progress(first_chapter["id"])
	_start_chapter(first_chapter)


func _on_chapters_pressed() -> void :
	AudioManager.play_sfx("click")
	_build_chapter_list()
	_reset_armed = false
	_reset_button.text = "Reset All Progress"
	_stars_label.text = "Stars collected: %d / %d" % [SaveManager.get_total_stars(), SaveManager.get_max_stars()]
	_chapters_layer.show()
	_chapters_back_button.grab_focus()



func _build_chapter_list() -> void :

	_chapter_list.columns = 2 if ScreenSettings.is_phone() else 1
	for child in _chapter_list.get_children():
		child.queue_free()
	var current_house: = ""
	for chapter in SaveManager.CHAPTERS:

		if chapter["house"] != current_house:
			current_house = chapter["house"]
			_add_house_heading(SaveManager.get_house(chapter["id"]).get("title", ""))
		var button: = Button.new()
		button.custom_minimum_size = Vector2(0, 40)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		button.mouse_filter = Control.MOUSE_FILTER_PASS
		var chapter_id: String = chapter["id"]
		if SaveManager.is_chapter_completed(chapter_id):
			button.text = "%s   (Completed)" % chapter["title"]
			_add_stars(button, SaveManager.get_result(chapter_id))
		elif SaveManager.is_chapter_unlocked(chapter_id):
			button.text = "%s   (Unlocked)" % chapter["title"]
		else:
			button.text = "%s   (Locked)" % chapter["title"]
			button.disabled = true
			button.tooltip_text = "Finish the previous chapter to unlock this one."
		button.pressed.connect(_start_chapter.bind(chapter))
		_chapter_list.add_child(button)
	_fit_chapter_scroll.call_deferred()



func _add_stars(button: Button, result: Dictionary) -> void :
	if result.is_empty():
		return
	var stars: = StarRating.new()
	stars.star_size = 16.0
	stars.spacing = 3.0
	stars.stars = int(result.get("stars", 0))
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stars.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	var width: = stars.get_minimum_size().x
	stars.offset_left = - width - 12.0
	stars.offset_right = -12.0
	stars.offset_top = -8.0
	stars.offset_bottom = 8.0
	button.add_child(stars)

	var style: = button.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
	if style != null:
		style.content_margin_right = width + 24.0
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			button.add_theme_stylebox_override(state, style)
	button.tooltip_text = "Best: %d of %d stars, best time %s" % [
		stars.stars, RoomResult.MAX_STARS, RoomResult.format_time(result.get("best_time", 0.0))]



func _fit_chapter_scroll() -> void :
	var room_left: = get_viewport_rect().size.y - 230.0
	_chapter_scroll.custom_minimum_size.y = minf(_chapter_list.get_combined_minimum_size().y, room_left)


func _add_house_heading(title: String) -> void :

	while _visible_child_count() % _chapter_list.columns != 0:
		_add_gap()
	var heading: = Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 20)
	heading.add_theme_color_override("font_color", Color(0.95, 0.76, 0.48))
	_chapter_list.add_child(heading)

	for i in range(_chapter_list.columns - 1):
		_add_gap()


func _add_gap() -> void :
	var gap: = Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_list.add_child(gap)



func _visible_child_count() -> int:
	var count: = 0
	for child in _chapter_list.get_children():
		if not child.is_queued_for_deletion():
			count += 1
	return count


func _on_reset_pressed() -> void :
	AudioManager.play_sfx("click")
	if not _reset_armed:
		_reset_armed = true
		_reset_button.text = "Click again to erase ALL progress"
		return
	SaveManager.reset_progress()
	_reset_armed = false
	_reset_button.text = "Progress erased"
	_build_chapter_list()
	_refresh_continue_button()


func _on_chapters_back_pressed() -> void :
	AudioManager.play_sfx("click")
	_chapters_layer.hide()
	_chapters_button.grab_focus()


func _on_journal_pressed() -> void :
	AudioManager.play_sfx("click")
	_journal.open()


func _on_settings_pressed() -> void :
	AudioManager.play_sfx("click")
	_settings.open()


func _on_about_pressed() -> void :
	AudioManager.play_sfx("click")
	_about_layer.show()
	_about_back_button.grab_focus()


func _on_about_back_pressed() -> void :
	AudioManager.play_sfx("click")
	_about_layer.hide()
	_about_button.grab_focus()


func _on_quit_pressed() -> void :
	get_tree().quit()
