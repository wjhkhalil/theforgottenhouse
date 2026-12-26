class_name GameManager
extends Node












signal object_collected(object_data: HiddenObjectData)

signal progress_changed(found_count: int, total_count: int)

signal room_completed


var hidden_objects: Array[HiddenObject] = []

var collected_ids: Array[StringName] = []

var is_room_complete: bool = false

var final_letter_revealed: bool = false




var elapsed_seconds: float = 0.0
var hints_used: int = 0

var wrong_taps: int = 0

var clock_running: bool = false


var _next_hint_index: int = 0





func register_objects(objects: Array[HiddenObject], saved_ids: Array = []) -> void :
	hidden_objects = objects
	for hidden_object in hidden_objects:
		if hidden_object.data == null:
			continue
		hidden_object.collected.connect(_on_object_collected)
		if saved_ids.has(String(hidden_object.data.object_id)):
			hidden_object.restore_collected()
			collected_ids.append(hidden_object.data.object_id)
	progress_changed.emit(get_found_count(), get_total_count())


func _process(delta: float) -> void :
	if clock_running and not is_room_complete:
		elapsed_seconds += delta



func restore_stats(stats: Dictionary) -> void :
	elapsed_seconds = float(stats.get("elapsed", 0.0))
	hints_used = int(stats.get("hints", 0))
	wrong_taps = int(stats.get("wrong_taps", 0))



func get_stats_for_save() -> Dictionary:
	return {"elapsed": elapsed_seconds, "hints": hints_used, "wrong_taps": wrong_taps}


func register_hint() -> void :
	if not is_room_complete:
		hints_used += 1


func register_wrong_tap() -> void :
	if not is_room_complete:
		wrong_taps += 1



func get_stars() -> int:
	return RoomResult.stars_for(hints_used, wrong_taps)



func get_collected_ids_for_save() -> Array[String]:
	var ids: Array[String] = []
	for object_id in collected_ids:
		ids.append(String(object_id))
	return ids



func get_found_count() -> int:
	var count: = 0
	for hidden_object in hidden_objects:
		if _is_required(hidden_object) and collected_ids.has(hidden_object.data.object_id):
			count += 1
	return count



func get_total_count() -> int:
	var count: = 0
	for hidden_object in hidden_objects:
		if _is_required(hidden_object):
			count += 1
	return count








func get_next_hint_object() -> HiddenObject:
	var remaining: Array[HiddenObject] = []
	for hidden_object in hidden_objects:
		if _is_required(hidden_object) and not hidden_object.is_collected and not hidden_object.held_back:
			remaining.append(hidden_object)
	if remaining.is_empty():
		return null
	var chosen: = remaining[_next_hint_index % remaining.size()]
	_next_hint_index += 1
	return chosen


func _on_object_collected(hidden_object: HiddenObject) -> void :
	var object_id: = hidden_object.data.object_id
	if collected_ids.has(object_id):
		return
	collected_ids.append(object_id)

	object_collected.emit(hidden_object.data)
	progress_changed.emit(get_found_count(), get_total_count())




	if not is_room_complete and get_found_count() >= get_total_count():
		is_room_complete = true
		clock_running = false
		room_completed.emit()


func _is_required(hidden_object: HiddenObject) -> bool:
	return hidden_object.data != null and hidden_object.data.is_required
