# GameManager.gd (Autoload) - WITH DEBUG PRINTS
extends Node

signal game_started
signal game_ended(score, reason)
signal game_paused
signal game_resumed
signal score_updated(new_score)

enum GameState { MENU, PLAYING, PAUSED, GAME_OVER }

var current_state = GameState.MENU
var current_score: int = 0

const MAIN_MENU_SCENE = "res://scenes/main/Main.tscn"
const GAME_SCENE = "res://scenes/game/Game.tscn"

#const GameConfig = preload("res://scripts/utils/GameConfig.gd")
var active_config: GameConfig = null
const LEVEL_ID = "snake_infinite_mode"
var _level_start_time_ms: int = 0

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	SequenceManager.sequence_started.connect(_on_sequence_started)
		# Initialize Analytics using the existing 'session_name' parameter
	var current_session_name = "session-" + str(Time.get_unix_time_from_system())
	Analytics.initialize("knowledge-snake-atomic", current_session_name)
	print(current_session_name)
	print("🧠 GameManager: Ready and waiting for sequence.")
	
# (Inside GameManager.gd)

func signal_scene_is_ready():
	""" Called by the game scene once it has loaded and is ready to play. """
	print("🧠 GameManager: Scene is ready. Setting state to PLAYING.")
	set_game_state(GameState.PLAYING)
	
	# Reset the run score here so every entry path starts at 0. The main-menu
	# Play button loads the Game scene directly (bypassing start_game()), so
	# without this a score from an abandoned run would carry into the next one.
	current_score = 0
	emit_signal("score_updated", current_score)
	
	# Analytics: Start a fresh run. Clearing here (rather than only on submit)
	# discards any data from a run abandoned via the pause menu, which never
	# triggers end_game()/submit_report().
	Analytics.reset_report_data()
	_level_start_time_ms = Time.get_ticks_msec()
	Analytics.start_level(LEVEL_ID)

func _on_sequence_started(sequence_data):
	print("🧠 GameManager: Sequence started ('%s'). Creating active config." % sequence_data.title)
	var json_config = SequenceManager.sequence_config
	active_config = GameConfig.new(json_config)
	
func start_game():
	print("🧠 GameManager: start_game() called. Loading Game Scene.")
	# Reset score here, before the scene loads.
	current_score = 0
	emit_signal("score_updated", current_score)
	get_tree().change_scene_to_file(GAME_SCENE)

	
func set_game_state(new_state):
	current_state = new_state
	if new_state == GameState.PLAYING:
		get_tree().paused = false
		emit_signal("game_started")
		print("🧠 GameManager: State set to PLAYING. Game is now active.")

func end_game(reason: String):
	if current_state != GameState.PLAYING: return

	# Analytics: End Level & Submit Report
	var duration = Time.get_ticks_msec() - _level_start_time_ms
	var is_success = (reason == "Sequence Completed!")
	
	Analytics.end_level(LEVEL_ID, is_success, duration, current_score)
	Analytics.add_raw_metric("fps", str(Engine.get_frames_per_second()))
	Analytics.submit_report()

	current_state = GameState.GAME_OVER
	print("🧠 GameManager: end_game() called. Reason: %s" % reason)
	emit_signal("game_ended", current_score, reason) 
	print("🏁 GAME OVER! Final Score: %d" % current_score)

func go_to_main_menu():
	print("🧠 GameManager: Returning to Main Menu.")
	get_tree().paused = false 
	current_state = GameState.MENU
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func add_score(amount: int):
	if current_state != GameState.PLAYING: return
	current_score += amount
	emit_signal("score_updated", current_score)
	print("🧠 GameManager: Score updated. New score: %d" % current_score)

# In GameManager.gd - Update pause functions
# In GameManager.gd - Ensure these functions exist
func pause_game():
	if current_state != GameState.PLAYING:
		return
	current_state = GameState.PAUSED
	get_tree().paused = true 
	emit_signal("game_paused")
	print("⏸️ GameManager: Game Paused.")

func resume_game():
	if current_state != GameState.PAUSED:
		return
	current_state = GameState.PLAYING
	get_tree().paused = false
	emit_signal("game_resumed")
	print("▶️ GameManager: Game Resumed.")

func toggle_pause():
	if current_state == GameState.PLAYING:
		pause_game()
	elif current_state == GameState.PAUSED:
		resume_game()

func restart_level():
	print("🧠 GameManager: Restarting level.")
	current_score = 0
	emit_signal("score_updated", current_score)
	get_tree().paused = false
	current_state = GameState.MENU
	get_tree().reload_current_scene()
