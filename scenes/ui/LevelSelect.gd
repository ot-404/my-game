extends Control

@onready var world_tabs: TabContainer = $VBox/WorldTabs
@onready var back_btn: Button = $VBox/BackBtn

const GAME_SCENE := "res://scenes/game/GameScene.tscn"

func _ready() -> void:
	back_btn.pressed.connect(_on_back)
	_build_worlds()

func _build_worlds() -> void:
	for child in world_tabs.get_children():
		child.queue_free()

	for world in GameData.worlds():
		var scroll := ScrollContainer.new()
		scroll.name = "World %d" % world
		var grid := GridContainer.new()
		grid.columns = 4
		scroll.add_child(grid)
		world_tabs.add_child(scroll)

		var levels := GameData.levels_in_world(world)
		var unlock_id := SaveManager.highest_unlocked_id()
		for lvl in levels:
			var btn := Button.new()
			var solved := SaveManager.is_solved(lvl.id)
			var locked := lvl.id > unlock_id
			btn.text = "%d\n%s" % [lvl.id, "★" if solved else ("🔒" if locked else "")]
			btn.custom_minimum_size = Vector2(90, 70)
			btn.disabled = locked
			btn.pressed.connect(_on_level_selected.bind(lvl.id))
			grid.add_child(btn)

func _on_level_selected(id: int) -> void:
	AudioManager.play_ui_click()
	GameData.pending_level_id = id
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
