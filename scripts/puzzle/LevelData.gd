class_name LevelData
extends Resource

# Tile types stored in the grid
enum Tile {
	EMPTY    = 0,
	WALL     = 1,
	PLAYER   = 2,
	BOX      = 3,  # neutral pushable block
	GOAL     = 4,  # neutral goal tile
	BOX_ON_GOAL = 5,
	# Colored variants (pairs must match)
	BOX_RED  = 10,  GOAL_RED  = 11,  BOX_RED_ON_GOAL  = 12,
	BOX_BLUE = 20,  GOAL_BLUE = 21,  BOX_BLUE_ON_GOAL = 22,
	BOX_GOLD = 30,  GOAL_GOLD = 31,  BOX_GOLD_ON_GOAL = 32,
	# Special
	ICE      = 40,  # player/box slides until stopped
	SWITCH   = 50,  # toggles doors when stepped on
	DOOR     = 51,  # blocks movement until switch activated
}

@export var id: int = 0
@export var title: String = ""
@export var world: int = 1       # groups levels into worlds (1–N)
@export var cols: int = 6
@export var rows: int = 8
@export var tiles: Array[int] = []   # flat row-major grid, length = cols*rows
@export var par_moves: int = 0       # target move count shown to player

func get_tile(col: int, row: int) -> Tile:
	return tiles[row * cols + col] as Tile

func set_tile(col: int, row: int, value: Tile) -> void:
	tiles[row * cols + col] = value

func find_player_start() -> Vector2i:
	for r in range(rows):
		for c in range(cols):
			if get_tile(c, r) == Tile.PLAYER:
				return Vector2i(c, r)
	return Vector2i.ZERO

static func is_box(tile: Tile) -> bool:
	return tile in [
		Tile.BOX, Tile.BOX_ON_GOAL,
		Tile.BOX_RED, Tile.BOX_RED_ON_GOAL,
		Tile.BOX_BLUE, Tile.BOX_BLUE_ON_GOAL,
		Tile.BOX_GOLD, Tile.BOX_GOLD_ON_GOAL,
	]

static func is_goal(tile: Tile) -> bool:
	return tile in [
		Tile.GOAL, Tile.BOX_ON_GOAL,
		Tile.GOAL_RED, Tile.BOX_RED_ON_GOAL,
		Tile.GOAL_BLUE, Tile.BOX_BLUE_ON_GOAL,
		Tile.GOAL_GOLD, Tile.BOX_GOLD_ON_GOAL,
	]

static func box_color(tile: Tile) -> int:
	# 0=neutral 1=red 2=blue 3=gold
	if tile in [Tile.BOX, Tile.BOX_ON_GOAL]: return 0
	if tile in [Tile.BOX_RED, Tile.BOX_RED_ON_GOAL]: return 1
	if tile in [Tile.BOX_BLUE, Tile.BOX_BLUE_ON_GOAL]: return 2
	if tile in [Tile.BOX_GOLD, Tile.BOX_GOLD_ON_GOAL]: return 3
	return -1

static func goal_color(tile: Tile) -> int:
	if tile in [Tile.GOAL, Tile.BOX_ON_GOAL]: return 0
	if tile in [Tile.GOAL_RED, Tile.BOX_RED_ON_GOAL]: return 1
	if tile in [Tile.GOAL_BLUE, Tile.BOX_BLUE_ON_GOAL]: return 2
	if tile in [Tile.GOAL_GOLD, Tile.BOX_GOLD_ON_GOAL]: return 3
	return -1
