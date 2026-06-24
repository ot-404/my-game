extends Control

@onready var play_btn: Button = $VBox/PlayBtn
@onready var levels_btn: Button = $VBox/LevelsBtn
@onready var quit_btn: Button = $VBox/QuitBtn

func _ready() -> void:
	play_btn.pressed.connect(_on_play)
	levels_btn.pressed.connect(_on_levels)
	quit_btn.pressed.connect(get_tree().quit)

func _on_play() -> void:
	AudioManager.play_ui_click()
	# Resume from highest unlocked level
	var next_id := SaveManager.highest_unlocked_id()
	next_id = clampi(next_id, GameData.all_levels[0].id,
					  GameData.all_levels[-1].id)
	GameData.pending_level_id = next_id
	get_tree().change_scene_to_file("res://scenes/game/GameScene.tscn")

func _on_levels() -> void:
	AudioManager.play_ui_click()
	get_tree().change_scene_to_file("res://scenes/ui/LevelSelect.tscn")
