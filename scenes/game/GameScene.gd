extends Control

# ── Palette ────────────────────────────────────────────────────────────────
const C_BG        := Color(0.10, 0.10, 0.12)
const C_EMPTY     := Color(0.16, 0.16, 0.20)
const C_WALL      := Color(0.22, 0.22, 0.28)
const C_PLAYER    := Color(0.95, 0.95, 0.95)
const C_BOX       := Color(0.55, 0.55, 0.65)
const C_GOAL      := Color(0.30, 0.75, 0.55)
const C_BOX_DONE  := Color(0.25, 0.80, 0.50)
const C_RED       := Color(0.90, 0.30, 0.30)
const C_GOAL_RED  := Color(0.55, 0.22, 0.22)
const C_BLUE      := Color(0.30, 0.55, 0.90)
const C_GOAL_BLUE := Color(0.22, 0.32, 0.55)
const C_GOLD      := Color(0.95, 0.75, 0.20)
const C_GOAL_GOLD := Color(0.55, 0.45, 0.15)
const C_ICE       := Color(0.70, 0.85, 0.95)
const C_SWITCH    := Color(0.90, 0.70, 0.20)
const C_DOOR      := Color(0.60, 0.35, 0.15)

@onready var grid_root: Control = $GridRoot
@onready var move_label: Label = $HUD/MoveLabel
@onready var title_label: Label = $HUD/TitleLabel
@onready var hint_btn: Button = $ActionRow/HintBtn
@onready var undo_btn: Button = $ActionRow/UndoBtn
@onready var restart_btn: Button = $ActionRow/RestartBtn
@onready var back_btn: Button = $HUD/BackBtn
@onready var message_label: Label = $MessageLabel
@onready var win_panel: Panel = $WinPanel
@onready var win_moves_label: Label = $WinPanel/VBox/MovesLabel
@onready var win_next_btn: Button = $WinPanel/VBox/NextBtn
@onready var win_menu_btn: Button = $WinPanel/VBox/MenuBtn

var state: PuzzleState = null
var level_data: LevelData = null
var _cell_size: float = 60.0
var _grid_offset: Vector2 = Vector2.ZERO
var _pad: float = 4.0
var _cell_nodes: Dictionary = {}   # Vector2i → ColorRect
var _player_node: ColorRect = null
var _hint_arrow: Label = null

var _touch_start: Vector2 = Vector2.ZERO

func _ready() -> void:
	hint_btn.pressed.connect(_on_hint)
	undo_btn.pressed.connect(_on_undo)
	restart_btn.pressed.connect(_on_restart)
	back_btn.pressed.connect(_on_back)
	win_next_btn.pressed.connect(_on_next)
	win_menu_btn.pressed.connect(_on_back)
	win_panel.visible = false

	var start_id := GameData.pending_level_id
	if start_id < 0:
		start_id = GameData.all_levels[0].id
	GameData.pending_level_id = -1
	_load_level(GameData.get_level(start_id))

func load_level_id(id: int) -> void:
	_load_level(GameData.get_level(id))

func _load_level(data: LevelData) -> void:
	level_data = data
	state = PuzzleState.new()
	state.load_level(data)
	win_panel.visible = false
	title_label.text = data.title
	move_label.text = "0"
	_calculate_layout()
	_build_grid()

func _calculate_layout() -> void:
	var vp := get_viewport_rect().size
	var usable := Vector2(vp.x - 32.0, vp.y - 150.0)
	_cell_size = min(usable.x / level_data.cols, usable.y / level_data.rows)
	_cell_size = clampf(_cell_size, 32.0, 84.0)
	_pad = _cell_size * 0.06
	var grid_w := _cell_size * level_data.cols
	var grid_h := _cell_size * level_data.rows
	_grid_offset = Vector2(
		(vp.x - grid_w) * 0.5,
		56.0 + (vp.y - 56.0 - 56.0 - grid_h) * 0.5
	)
	grid_root.position = _grid_offset

func _build_grid() -> void:
	for child in grid_root.get_children():
		child.queue_free()
	_cell_nodes.clear()
	_player_node = null

	for r in range(level_data.rows):
		for c in range(level_data.cols):
			var pos := Vector2i(c, r)
			var rect := ColorRect.new()
			rect.size = Vector2(_cell_size - _pad * 2, _cell_size - _pad * 2)
			rect.position = Vector2(c * _cell_size + _pad, r * _cell_size + _pad)
			rect.color = _tile_color(state.get_tile(pos))
			grid_root.add_child(rect)
			_cell_nodes[pos] = rect

	# Player drawn on top as its own node, slightly inset.
	_player_node = ColorRect.new()
	_player_node.color = C_PLAYER
	grid_root.add_child(_player_node)
	_update_player_node()

	# Hint arrow overlay, drawn above everything, hidden until requested.
	_hint_arrow = Label.new()
	_hint_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_arrow.add_theme_font_size_override("font_size", int(_cell_size * 0.6))
	_hint_arrow.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	_hint_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_arrow.visible = false
	grid_root.add_child(_hint_arrow)

func _update_player_node() -> void:
	if _player_node == null:
		return
	var inset := _cell_size * 0.18
	_player_node.size = Vector2(_cell_size - inset * 2, _cell_size - inset * 2)
	_player_node.position = Vector2(
		state.player_pos.x * _cell_size + inset,
		state.player_pos.y * _cell_size + inset
	)

func _tile_color(tile: LevelData.Tile) -> Color:
	match tile:
		LevelData.Tile.WALL:             return C_WALL
		LevelData.Tile.EMPTY:            return C_EMPTY
		LevelData.Tile.BOX:              return C_BOX
		LevelData.Tile.GOAL:             return C_GOAL
		LevelData.Tile.BOX_ON_GOAL:      return C_BOX_DONE
		LevelData.Tile.BOX_RED:          return C_RED
		LevelData.Tile.GOAL_RED:         return C_GOAL_RED
		LevelData.Tile.BOX_RED_ON_GOAL:  return C_BOX_DONE
		LevelData.Tile.BOX_BLUE:         return C_BLUE
		LevelData.Tile.GOAL_BLUE:        return C_GOAL_BLUE
		LevelData.Tile.BOX_BLUE_ON_GOAL: return C_BOX_DONE
		LevelData.Tile.BOX_GOLD:         return C_GOLD
		LevelData.Tile.GOAL_GOLD:        return C_GOAL_GOLD
		LevelData.Tile.BOX_GOLD_ON_GOAL: return C_BOX_DONE
		LevelData.Tile.ICE:              return C_ICE
		LevelData.Tile.SWITCH:           return C_SWITCH
		LevelData.Tile.DOOR:             return C_DOOR
	return C_EMPTY

func _refresh_grid() -> void:
	_clear_hint()
	for r in range(level_data.rows):
		for c in range(level_data.cols):
			var pos := Vector2i(c, r)
			var rect: ColorRect = _cell_nodes.get(pos)
			if rect:
				rect.color = _tile_color(state.get_tile(pos))
	_update_player_node()
	move_label.text = str(state.move_count)

# ── Input ──────────────────────────────────────────────────────────────────

func _input(event: InputEvent) -> void:
	if win_panel.visible:
		return

	if event.is_action_pressed("move_up"):      _do_move(Vector2i(0, -1))
	elif event.is_action_pressed("move_down"):  _do_move(Vector2i(0, 1))
	elif event.is_action_pressed("move_left"):  _do_move(Vector2i(-1, 0))
	elif event.is_action_pressed("move_right"): _do_move(Vector2i(1, 0))
	elif event.is_action_pressed("undo"):       _on_undo()
	elif event.is_action_pressed("restart"):    _on_restart()
	elif event.is_action_pressed("hint"):       _on_hint()

	# Touch swipe
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_start = event.position
		else:
			_handle_swipe(event.position)

func _handle_swipe(end: Vector2) -> void:
	var delta := end - _touch_start
	if delta.length() < 24.0:
		return
	if abs(delta.x) > abs(delta.y):
		_do_move(Vector2i(1 if delta.x > 0 else -1, 0))
	else:
		_do_move(Vector2i(0, 1 if delta.y > 0 else -1))

func _do_move(dir: Vector2i) -> void:
	if state == null or not state.try_move(dir):
		return
	AudioManager.play_move()
	_refresh_grid()
	if state.is_solved():
		_on_solved()

func _on_solved() -> void:
	AudioManager.play_solve()
	SaveManager.mark_solved(level_data.id, state.move_count)
	win_moves_label.text = "%d moves" % state.move_count
	if level_data.par_moves > 0 and state.move_count <= level_data.par_moves:
		win_moves_label.text += "   ★ Par!"
	win_panel.visible = true

func _on_hint() -> void:
	if state == null or win_panel.visible:
		return
	hint_btn.disabled = true
	hint_btn.text = "…"
	# Let the button repaint before the (brief) synchronous search.
	await get_tree().process_frame
	var dir = PuzzleSolver.next_move(state)
	hint_btn.disabled = false
	hint_btn.text = "Hint"
	AudioManager.play_ui_click()
	if dir == null:
		_show_message("No way to solve from here — Undo or Restart")
	else:
		_show_hint_arrow(dir)

func _show_hint_arrow(dir: Vector2i) -> void:
	if _hint_arrow == null:
		return
	var glyph := "→"
	if dir == Vector2i(-1, 0): glyph = "←"
	elif dir == Vector2i(0, 1): glyph = "↓"
	elif dir == Vector2i(0, -1): glyph = "↑"
	_hint_arrow.text = glyph
	_hint_arrow.size = Vector2(_cell_size, _cell_size)
	_hint_arrow.position = Vector2(
		state.player_pos.x * _cell_size,
		state.player_pos.y * _cell_size
	)
	_hint_arrow.modulate = Color(1, 1, 1, 0)
	_hint_arrow.visible = true
	var tw := create_tween()
	tw.tween_property(_hint_arrow, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.3)
	tw.tween_property(_hint_arrow, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): if _hint_arrow: _hint_arrow.visible = false)

func _show_message(text: String) -> void:
	message_label.text = text
	message_label.modulate = Color(1, 1, 1, 0)
	message_label.visible = true
	var tw := create_tween()
	tw.tween_property(message_label, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.8)
	tw.tween_property(message_label, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func(): message_label.visible = false)

func _clear_hint() -> void:
	if _hint_arrow:
		_hint_arrow.visible = false
	if message_label:
		message_label.visible = false

func _on_undo() -> void:
	if state.undo():
		AudioManager.play_undo()
		_refresh_grid()

func _on_restart() -> void:
	_load_level(level_data)

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/LevelSelect.tscn")

func _on_next() -> void:
	var next := GameData.get_level(level_data.id + 1)
	if next:
		_load_level(next)
	else:
		_on_back()
