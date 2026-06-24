class_name PuzzleState
extends RefCounted

# Runtime mutable copy of the level. The player is tracked SEPARATELY from the
# tile grid — the grid only ever holds static tiles and boxes. This avoids the
# player overwriting tiles it stands on (switches, goals, ice).

var cols: int
var rows: int
var tiles: Array[int]
var player_pos: Vector2i
var move_count: int = 0
var switches_active: Array[Vector2i] = []

var _history: Array = []  # saved snapshots for undo

func load_level(data: LevelData) -> void:
	cols = data.cols
	rows = data.rows
	tiles = data.tiles.duplicate()
	player_pos = data.find_player_start()
	# Strip the player marker out of the static grid — it lives in player_pos.
	for i in range(tiles.size()):
		if tiles[i] == LevelData.Tile.PLAYER:
			tiles[i] = LevelData.Tile.EMPTY
	move_count = 0
	switches_active.clear()
	_history.clear()

func get_tile(pos: Vector2i) -> LevelData.Tile:
	if pos.x < 0 or pos.x >= cols or pos.y < 0 or pos.y >= rows:
		return LevelData.Tile.WALL
	return tiles[pos.y * cols + pos.x] as LevelData.Tile

func set_tile(pos: Vector2i, value: LevelData.Tile) -> void:
	tiles[pos.y * cols + pos.x] = value

func try_move(dir: Vector2i) -> bool:
	var next := player_pos + dir
	var next_tile := get_tile(next)

	if next_tile == LevelData.Tile.WALL:
		return false
	if next_tile == LevelData.Tile.DOOR and not _is_door_open(next):
		return false

	if LevelData.is_box(next_tile):
		var beyond := next + dir
		if not _can_push_box_to(next_tile, beyond):
			return false
		_save_history()
		_push_box(next, dir, next_tile)
		# A push is a braced move — the player stops in the box's old cell and
		# does not slide, even if that cell is ice.
		player_pos = next
		move_count += 1
	else:
		_save_history()
		var dest := next
		if get_tile(next) == LevelData.Tile.ICE:
			dest = _slide_player(next, dir)
		player_pos = dest
		move_count += 1

	# Stepping onto a switch toggles it (player is not written into the grid,
	# so the SWITCH tile is still here to read).
	if get_tile(player_pos) == LevelData.Tile.SWITCH:
		_toggle_switch(player_pos)

	return true

func undo() -> bool:
	if _history.is_empty():
		return false
	var saved: Dictionary = _history.pop_back()
	tiles = (saved.tiles as Array[int]).duplicate()
	player_pos = saved.player_pos
	move_count = saved.move_count
	switches_active = saved.switches_active.duplicate()
	return true

func is_solved() -> bool:
	# Solved when no uncovered goal of any colour remains.
	for i in range(tiles.size()):
		var t := tiles[i] as LevelData.Tile
		match t:
			LevelData.Tile.GOAL, LevelData.Tile.GOAL_RED, \
			LevelData.Tile.GOAL_BLUE, LevelData.Tile.GOAL_GOLD:
				return false
	return true

func _can_push_box_to(box_tile: LevelData.Tile, pos: Vector2i) -> bool:
	# Only validates the FIRST cell the box enters. Sliding past that is handled
	# in _push_box (ice levels use neutral boxes so colour can't mismatch mid-slide).
	var dest := get_tile(pos)
	if dest == LevelData.Tile.WALL:
		return false
	if dest == LevelData.Tile.DOOR and not _is_door_open(pos):
		return false
	if LevelData.is_box(dest):
		return false
	var bc := LevelData.box_color(box_tile)
	if LevelData.is_goal(dest):
		var gc := LevelData.goal_color(dest)
		if bc != 0 and gc != 0 and bc != gc:
			return false
	return true

func _push_box(from: Vector2i, dir: Vector2i, box_tile: LevelData.Tile) -> void:
	var base_box := _base_box(box_tile)
	# Restore whatever was beneath the box at its origin.
	set_tile(from, _box_removed(get_tile(from)))
	# Travel from the first cell, sliding while on ice.
	var cur := from + dir
	while true:
		if get_tile(cur) != LevelData.Tile.ICE:
			break  # resting on solid ground (incl. goals) — stop here
		var nxt := cur + dir
		var t := get_tile(nxt)
		if t == LevelData.Tile.WALL:
			break
		if t == LevelData.Tile.DOOR and not _is_door_open(nxt):
			break
		if LevelData.is_box(t):
			break
		cur = nxt
		if LevelData.is_goal(t):
			break  # a goal stops the slide (goals are never ice)
	var dest := get_tile(cur)
	if LevelData.is_goal(dest):
		set_tile(cur, _box_on_goal(base_box))
	else:
		set_tile(cur, base_box)

func _slide_player(from: Vector2i, dir: Vector2i) -> Vector2i:
	var cur := from
	while get_tile(cur) == LevelData.Tile.ICE:
		var nxt := cur + dir
		var t := get_tile(nxt)
		if t == LevelData.Tile.WALL:
			break
		if t == LevelData.Tile.DOOR and not _is_door_open(nxt):
			break
		if LevelData.is_box(t):
			break  # the player does not push a box out of a slide
		cur = nxt
	return cur

func _toggle_switch(pos: Vector2i) -> void:
	if switches_active.has(pos):
		switches_active.erase(pos)
	else:
		switches_active.append(pos)

func _is_door_open(_pos: Vector2i) -> bool:
	# Any active switch opens all doors. Per-door wiring can come later.
	return not switches_active.is_empty()

func _save_history() -> void:
	_history.append({
		"tiles": tiles.duplicate(),
		"player_pos": player_pos,
		"move_count": move_count,
		"switches_active": switches_active.duplicate(),
	})
	if _history.size() > 300:
		_history.pop_front()

func _base_box(tile: LevelData.Tile) -> LevelData.Tile:
	match tile:
		LevelData.Tile.BOX, LevelData.Tile.BOX_ON_GOAL: return LevelData.Tile.BOX
		LevelData.Tile.BOX_RED, LevelData.Tile.BOX_RED_ON_GOAL: return LevelData.Tile.BOX_RED
		LevelData.Tile.BOX_BLUE, LevelData.Tile.BOX_BLUE_ON_GOAL: return LevelData.Tile.BOX_BLUE
		LevelData.Tile.BOX_GOLD, LevelData.Tile.BOX_GOLD_ON_GOAL: return LevelData.Tile.BOX_GOLD
	return LevelData.Tile.BOX

func _box_removed(tile: LevelData.Tile) -> LevelData.Tile:
	match tile:
		LevelData.Tile.BOX_ON_GOAL: return LevelData.Tile.GOAL
		LevelData.Tile.BOX_RED_ON_GOAL: return LevelData.Tile.GOAL_RED
		LevelData.Tile.BOX_BLUE_ON_GOAL: return LevelData.Tile.GOAL_BLUE
		LevelData.Tile.BOX_GOLD_ON_GOAL: return LevelData.Tile.GOAL_GOLD
	return LevelData.Tile.EMPTY

func _box_on_goal(box: LevelData.Tile) -> LevelData.Tile:
	match box:
		LevelData.Tile.BOX: return LevelData.Tile.BOX_ON_GOAL
		LevelData.Tile.BOX_RED: return LevelData.Tile.BOX_RED_ON_GOAL
		LevelData.Tile.BOX_BLUE: return LevelData.Tile.BOX_BLUE_ON_GOAL
		LevelData.Tile.BOX_GOLD: return LevelData.Tile.BOX_GOLD_ON_GOAL
	return LevelData.Tile.BOX_ON_GOAL
