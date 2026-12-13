class_name SaveManager
extends RefCounted

const SAVE_PATH := "user://packet_quest_save.json"

var total_xp: int = 0
var cleared_stages: Dictionary = {}   # stage_id -> best rank ("S", "A", "B", "C")
var mistake_ids: Array = []           # Array of unique question IDs answered wrong
var seen_prologue: bool = false
var marathon_mode: bool = false       # false = 12 soal acak, true = semua 30+ soal


func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	total_xp = int(parsed.get("total_xp", 0))
	var cs = parsed.get("cleared_stages", {})
	if typeof(cs) == TYPE_DICTIONARY:
		cleared_stages = cs
	var ms = parsed.get("mistake_ids", [])
	if typeof(ms) == TYPE_ARRAY:
		mistake_ids = ms
	marathon_mode = bool(parsed.get("marathon_mode", false))
	seen_prologue = bool(parsed.get("seen_prologue", false))


func save_data() -> void:
	var payload := {
		"total_xp": total_xp,
		"cleared_stages": cleared_stages,
		"mistake_ids": mistake_ids,
		"marathon_mode": marathon_mode,
		"seen_prologue": seen_prologue,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()


func record_mistake(q_id: String) -> void:
	if not mistake_ids.has(q_id):
		mistake_ids.append(q_id)
		save_data()


func clear_mistake(q_id: String) -> void:
	if mistake_ids.has(q_id):
		mistake_ids.erase(q_id)
		save_data()


func record_stage_clear(stage_id: String, rank: String) -> void:
	var order := {"S": 4, "A": 3, "B": 2, "C": 1}
	var prev: String = str(cleared_stages.get(stage_id, ""))
	if prev == "" or int(order.get(rank, 0)) > int(order.get(prev, 0)):
		cleared_stages[stage_id] = rank
	save_data()


func reset_all() -> void:
	total_xp = 0
	cleared_stages = {}
	mistake_ids = []
	save_data()
