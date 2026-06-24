extends Node

# All levels in order — populated by LevelRegistry at startup
var all_levels: Array[LevelData] = []

# Set by menus before changing into GameScene; -1 means "use first level"
var pending_level_id: int = -1

func _ready() -> void:
	LevelRegistry.register_all(self)

func get_level(id: int) -> LevelData:
	for lvl in all_levels:
		if lvl.id == id:
			return lvl
	return null

func total_levels() -> int:
	return all_levels.size()

func worlds() -> Array[int]:
	var seen: Array[int] = []
	for lvl in all_levels:
		if not seen.has(lvl.world):
			seen.append(lvl.world)
	seen.sort()
	return seen

func levels_in_world(world: int) -> Array[LevelData]:
	var result: Array[LevelData] = []
	for lvl in all_levels:
		if lvl.world == world:
			result.append(lvl)
	return result
