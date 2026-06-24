extends Node

const SAVE_PATH := "user://save.cfg"

# { level_id: { "solved": bool, "best_moves": int } }
var _data: Dictionary = {}

func _ready() -> void:
	_load()

func mark_solved(level_id: int, moves: int) -> void:
	if not _data.has(level_id):
		_data[level_id] = {}
	_data[level_id]["solved"] = true
	var prev: int = _data[level_id].get("best_moves", 1 << 30)
	if moves < prev:
		_data[level_id]["best_moves"] = moves
	_save()

func is_solved(level_id: int) -> bool:
	return _data.get(level_id, {}).get("solved", false)

func best_moves(level_id: int) -> int:
	return _data.get(level_id, {}).get("best_moves", 0)

func highest_unlocked_id() -> int:
	var max_id := 1
	for id in _data:
		if _data[id].get("solved", false):
			max_id = max(max_id, int(id) + 1)
	return max_id

func _save() -> void:
	var cfg := ConfigFile.new()
	for id in _data:
		cfg.set_value("levels", str(id), _data[id])
	cfg.save(SAVE_PATH)

func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	if not cfg.has_section("levels"):
		return
	for key in cfg.get_section_keys("levels"):
		_data[int(key)] = cfg.get_value("levels", key)
