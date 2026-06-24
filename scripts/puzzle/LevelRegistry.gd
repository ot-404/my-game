class_name LevelRegistry
extends RefCounted

# Legend for the level strings below:
#   W wall   _ empty   P player   B box   G goal   X box-on-goal
#   R/r red box / red goal     U/u blue box / blue goal     D/d gold box / gold goal
#   I ice    S switch   T door
# Every row string must be exactly `cols` characters and every level must have
# one box per goal, with at least one solution. Solvability + the `par` (optimal
# move count) are verified by the BFS solver in the validation pass.

static func register_all(game_data) -> void:
	game_data.all_levels.clear()
	for lvl in _build_levels():
		game_data.all_levels.append(lvl)

static func _build_levels() -> Array[LevelData]:
	var levels: Array[LevelData] = []

	# ── WORLD 1 · Basics ────────────────────────────────────────────────────
	levels.append(_make(1, 1, "One Push", 6, 5, [
		"WWWWWW",
		"W____W",
		"WPBG_W",
		"W____W",
		"WWWWWW",
	], 1))
	levels.append(_make(2, 1, "Downward", 6, 6, [
		"WWWWWW",
		"W_P__W",
		"W_B__W",
		"W____W",
		"W_G__W",
		"WWWWWW",
	], 2))
	levels.append(_make(3, 1, "Go Around", 7, 6, [
		"WWWWWWW",
		"W_____W",
		"W_G_B_W",
		"W_____W",
		"W__P__W",
		"WWWWWWW",
	], 6))
	levels.append(_make(4, 1, "Pair", 7, 7, [
		"WWWWWWW",
		"W_____W",
		"W_B_B_W",
		"W_____W",
		"W_G_G_W",
		"W__P__W",
		"WWWWWWW",
	], 13))
	levels.append(_make(5, 1, "Three", 7, 7, [
		"WWWWWWW",
		"W_____W",
		"W_BBB_W",
		"W_____W",
		"W_GGG_W",
		"W__P__W",
		"WWWWWWW",
	], 19))

	# ── WORLD 2 · Colours ───────────────────────────────────────────────────
	levels.append(_make(6, 2, "Red", 6, 5, [
		"WWWWWW",
		"W____W",
		"WPRr_W",
		"W____W",
		"WWWWWW",
	], 1))
	levels.append(_make(7, 2, "Two Hues", 7, 6, [
		"WWWWWWW",
		"W_r_u_W",
		"W_R_U_W",
		"W_____W",
		"W__P__W",
		"WWWWWWW",
	], 7))
	levels.append(_make(8, 2, "No Mixing", 7, 6, [
		"WWWWWWW",
		"Wr___uW",
		"W_____W",
		"W_R_U_W",
		"W__P__W",
		"WWWWWWW",
	], 14))
	levels.append(_make(9, 2, "Three Colours", 8, 7, [
		"WWWWWWWW",
		"W_r_u_dW",
		"W______W",
		"W_R_U_DW",
		"W______W",
		"W___P__W",
		"WWWWWWWW",
	], 17))

	# ── WORLD 3 · Switches & Doors ──────────────────────────────────────────
	levels.append(_make(10, 3, "Open Up", 7, 7, [
		"WWWWWWW",
		"W__G__W",
		"W__T__W",
		"W__B__W",
		"W__P__W",
		"WS____W",
		"WWWWWWW",
	], 8))
	levels.append(_make(11, 3, "Locked Away", 7, 7, [
		"WWWWWWW",
		"W___G_W",
		"W___T_W",
		"W_B___W",
		"W_P___W",
		"W___S_W",
		"WWWWWWW",
	], 6))
	levels.append(_make(12, 3, "Gatekeeper", 7, 8, [
		"WWWWWWW",
		"W___G_W",
		"W___T_W",
		"W_B___W",
		"W_____W",
		"W_B_G_W",
		"W_P_S_W",
		"WWWWWWW",
	], 12))
	levels.append(_make(13, 3, "Detour", 8, 7, [
		"WWWWWWWW",
		"W______W",
		"W_BTG__W",
		"W______W",
		"W_P__S_W",
		"W______W",
		"WWWWWWWW",
	], 11))

	# ── WORLD 4 · Ice ───────────────────────────────────────────────────────
	levels.append(_make(14, 4, "First Slide", 7, 6, [
		"WWWWWWW",
		"W_____W",
		"W_BIIGW",
		"W_P___W",
		"W_____W",
		"WWWWWWW",
	], 3))
	levels.append(_make(15, 4, "Double Slide", 8, 6, [
		"WWWWWWWW",
		"WP_BIIGW",
		"W______W",
		"W__BIIGW",
		"W______W",
		"WWWWWWWW",
	], 6))
	levels.append(_make(16, 4, "Carom", 8, 6, [
		"WWWWWWWW",
		"W______W",
		"W_BIIIIW",
		"W_____GW",
		"W___P__W",
		"WWWWWWWW",
	], 10))

	# ── WORLD 5 · Master ────────────────────────────────────────────────────
	levels.append(_make(17, 5, "Locked Pair", 7, 7, [
		"WWWWWWW",
		"W_G_G_W",
		"W_T_T_W",
		"W_B_B_W",
		"W_____W",
		"W_P_S_W",
		"WWWWWWW",
	], 11))
	levels.append(_make(18, 5, "Frozen Pair", 8, 7, [
		"WWWWWWWW",
		"W_____GW",
		"W_BIIIIW",
		"W_____GW",
		"W_BIIIIW",
		"W___P__W",
		"WWWWWWWW",
	], 17))

	return levels

# ── Builder helpers ─────────────────────────────────────────────────────────

static func _make(id: int, world: int, title: String, cols: int, rows: int,
		rows_str: Array, par: int) -> LevelData:
	var lvl := LevelData.new()
	lvl.id = id
	lvl.world = world
	lvl.title = title
	lvl.cols = cols
	lvl.rows = rows
	lvl.par_moves = par
	lvl.tiles.resize(cols * rows)
	for r in range(rows):
		var row_str: String = rows_str[r]
		for c in range(cols):
			var ch := row_str[c] if c < row_str.length() else "_"
			lvl.tiles[r * cols + c] = _char_to_tile(ch)
	return lvl

static func _char_to_tile(ch: String) -> LevelData.Tile:
	match ch:
		"W": return LevelData.Tile.WALL
		"_": return LevelData.Tile.EMPTY
		"P": return LevelData.Tile.PLAYER
		"B": return LevelData.Tile.BOX
		"G": return LevelData.Tile.GOAL
		"X": return LevelData.Tile.BOX_ON_GOAL
		"R": return LevelData.Tile.BOX_RED
		"r": return LevelData.Tile.GOAL_RED
		"U": return LevelData.Tile.BOX_BLUE
		"u": return LevelData.Tile.GOAL_BLUE
		"D": return LevelData.Tile.BOX_GOLD
		"d": return LevelData.Tile.GOAL_GOLD
		"I": return LevelData.Tile.ICE
		"S": return LevelData.Tile.SWITCH
		"T": return LevelData.Tile.DOOR
	return LevelData.Tile.EMPTY
