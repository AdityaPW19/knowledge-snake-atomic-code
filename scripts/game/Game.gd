# Game.gd - FINAL PLAYABLE VERSION
extends Node2D

@onready var snake: Snake = $Snake
@onready var number_spawner = $NumberSpawner
@onready var play_bounds = $Arena
@onready var how_to_play = $UI/HowToPlay

var tutorial_shown: bool = false
var _is_first_spawn_of_level: bool = true
var _last_task_time_ms: int = 0

func _ready():
	print("🎬 GameScene: Ready. Connecting signals.")
	
	# Connect to GameManager signals
	GameManager.game_started.connect(start_level)
	GameManager.game_ended.connect(_on_game_ended)
	
	# Connect snake signals
	snake.number_eaten.connect(_on_snake_ate_number)
	snake.collision_detected.connect(_on_snake_collision)
	
	# Connect input manager
	InputManager.direction_changed.connect(snake.set_target_direction)
	
	# Connect HowToPlay signals
	if how_to_play:
		how_to_play.tutorial_completed.connect(_on_tutorial_completed)
	
	print("🎬 GameScene: Loading sequence...")
	var default_level_path = "res://assets/data/sequences/atomic_numbers.json"
	SequenceManager.load_and_start_sequence(default_level_path)
	
	# Instead of starting the game immediately, show the tutorial first
	_show_initial_tutorial()

func _show_initial_tutorial():
	"""Shows the tutorial on first game start."""
	if how_to_play and not tutorial_shown:
		print("🎬 GameScene: Showing HowToPlay tutorial.")
		how_to_play.show_for_first_time()
		tutorial_shown = true
	else:
		# If no tutorial or already shown, start the game
		GameManager.signal_scene_is_ready()

func _on_tutorial_completed():
	"""Called when player clicks Start on the tutorial."""
	print("🎬 GameScene: Tutorial completed, starting game.")
	GameManager.signal_scene_is_ready()

func start_level():
	print("🎬 GameScene: start_level() called by GameManager.")
	_last_task_time_ms = Time.get_ticks_msec() # Reset task timer
	_is_first_spawn_of_level = true 
	var config = GameManager.active_config
	if not config:
		push_error("Game Scene: Cannot start level, active_config is missing!")
		return
		
	var play_area_rect = Rect2(
		play_bounds.global_position,
		Vector2(config.arena.width, config.arena.height)
	)
	snake.set_play_area(play_area_rect)
	number_spawner.set_spawn_area(play_area_rect)

	print("🎬 GameScene: Resetting snake and spawner.")
	snake.reset_snake((play_area_rect.get_center()))
	number_spawner.clear_all_numbers()
	
	await get_tree().create_timer(0.2).timeout
	if GameManager.current_state == GameManager.GameState.PLAYING:
		spawn_next_set()
		
func spawn_next_set():
	var target = SequenceManager.get_current_target()
	print("🎬 GameScene: Spawning next set. Target is: %d" % target)
	if target == -1:
		GameManager.end_game("Sequence Completed!")
		return
		
	var num_options = SequenceManager.get_options_count()
	var distractors = SequenceManager.generate_distractors(target, num_options - 1)
	
	number_spawner.spawn_numbers(target, distractors, _is_first_spawn_of_level)
	_is_first_spawn_of_level = false

#func _on_snake_ate_number(number_node):
	#var picked_value = number_node.get_value()
	#print("🎬 GameScene: Snake ate number %d." % picked_value)
	#number_node.collect()
	#
	#var is_correct = SequenceManager.check_number(picked_value)
	#
	#if is_correct:
		#print("    ✅ Correct!")
		#var config = GameManager.active_config
		#GameManager.add_score(config.scoring.xpPerCorrect)
		#snake.add_segments(config.snake.growthPerCorrect)
		#
		#var current_speed = snake.get_speed()
		#var speed_increment = config.snake.speedPerCorrect
		#var max_speed = config.snake.maxSpeed
		#var new_speed = min(current_speed + speed_increment, max_speed)
		#snake.set_speed(new_speed)
		#
		#spawn_next_set()
	#else:
		#print("    ❌ Incorrect!")
		#GameManager.end_game("Ate wrong number: %d" % picked_value)
func _on_snake_ate_number(number_node):
	var picked_value = number_node.get_value()
	print("🎬 GameScene: Snake ate number %d." % picked_value)
	
	# --- THIS IS THE CORRECTED LOGIC FLOW ---
	
	# STEP 1: Check if the number is correct BEFORE doing anything else.
	# The SequenceManager is already on the correct target.
	var is_correct = SequenceManager.check_number(picked_value)
	
	# Analytics: Record Task
	var current_time = Time.get_ticks_msec()
	var time_taken = current_time - _last_task_time_ms
	_last_task_time_ms = current_time # Reset for next task
	
	var target_val = SequenceManager.get_current_target()
	var xp_gained = 0
	if is_correct:
		xp_gained = GameManager.active_config.scoring.xpPerCorrect
		
	Analytics.record_task(
		GameManager.LEVEL_ID,
		"eat_" + str(current_time), # Unique Task ID
		"Find " + str(target_val),  # Question Context
		str(target_val),            # Correct Choice
		str(picked_value),          # Actual Choice
		time_taken,
		xp_gained
	)
	
	
	# STEP 2: Now that we have the result, make the number disappear.
	number_node.collect(is_correct)
	
	# STEP 3: Handle the consequences of the result.
	if is_correct:
		print("    ✅ Correct!")
		var config = GameManager.active_config
		GameManager.add_score(config.scoring.xpPerCorrect)
		snake.add_segments(config.snake.growthPerCorrect)
		AudioManager.play_sfx(Constants.AUDIO.number_collected, 4)
		
		var current_speed = snake.get_speed()
		var speed_increment = config.snake.speedPerCorrect
		var max_speed = config.snake.maxSpeed
		var new_speed = min(current_speed + speed_increment, max_speed)
		snake.set_speed(new_speed)
		
		# STEP 4: Only if it was correct, spawn the NEXT set of numbers.
		spawn_next_set()
	else:
		print("    ❌ Incorrect!")
		# If it was incorrect, end the game. Do not spawn new numbers.
		GameManager.end_game("Ate wrong number: %d" % picked_value)

func _on_snake_collision(collision_type: String):
	print("🎬 GameScene: Snake collision detected: %s." % collision_type)
	
	# --- THIS IS THE NEW LOGIC ---
	# If the collision was with a wall, shake the arena.
	if collision_type == "wall":
		# We call the function we created in NodeShake.gd.
		# Parameters: duration (in seconds), intensity (in pixels).
		AudioManager.play_sfx(Constants.AUDIO.hit, 20)
		play_bounds.start_shake(0.2, 20.0) # 0.4 seconds, 25 pixel intensity
	
	GameManager.end_game("Collided with %s" % collision_type)

func _on_game_ended(_score: int, _reason: String):
	print("🎬 GameScene: Received game_ended signal. Disabling snake movement.")
	snake.set_movement_enabled(false)


func _on_start_button_pressed() -> void:
	pass # Replace with function body.
