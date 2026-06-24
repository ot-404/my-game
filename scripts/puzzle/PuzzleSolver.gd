class_name PuzzleSolver
extends RefCounted

# Breadth-first solver over PuzzleState. Used for hints (optimal next move from
# the current position) and offline level validation. Pure puzzle logic — no
# autoloads — so it is safe to call from anywhere.

const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const STATE_CAP := 300000

# Optimal sequence of move directions from `from_state` to a solved state.
# Returns an empty array if already solved or unsolvable within the cap.
static func solve(from_state: PuzzleState) -> Array:
	var start := _clone(from_state)
	if start.is_solved():
		return []
	var visited := {}
	var parent := {}            # key -> [prev_key, dir]
	var queue: Array = []
	var start_key := _key(start)
	visited[start_key] = true
	parent[start_key] = [null, null]
	queue.append(start)
	var head := 0
	while head < queue.size():
		var s = queue[head]
		head += 1
		for dir in DIRS:
			var ns := _clone(s)
			if not ns.try_move(dir):
				continue
			var k := _key(ns)
			if visited.has(k):
				continue
			visited[k] = true
			parent[k] = [_key(s), dir]
			if ns.is_solved():
				return _reconstruct(parent, k)
			queue.append(ns)
		if visited.size() > STATE_CAP:
			return []
	return []

# The single optimal next move, or null if there is no solution from here.
static func next_move(from_state: PuzzleState):
	var path := solve(from_state)
	if path.is_empty():
		return null
	return path[0]

static func _reconstruct(parent: Dictionary, end_key: String) -> Array:
	var dirs: Array = []
	var k = end_key
	while true:
		var entry = parent[k]
		if entry[0] == null:
			break
		dirs.push_front(entry[1])
		k = entry[0]
	return dirs

static func _clone(s: PuzzleState) -> PuzzleState:
	var n := PuzzleState.new()
	n.cols = s.cols
	n.rows = s.rows
	n.tiles = s.tiles.duplicate()
	n.player_pos = s.player_pos
	n.switches_active = s.switches_active.duplicate()
	return n

static func _key(s: PuzzleState) -> String:
	var sw: Array = []
	for v in s.switches_active:
		sw.append(str(v))
	sw.sort()
	return str(s.player_pos) + "#" + str(s.tiles) + "#" + ",".join(sw)
