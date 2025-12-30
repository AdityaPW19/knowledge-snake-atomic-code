extends Node

signal direction_changed(new_direction: Vector2)
signal pause_toggled

# We no longer need to track the current direction here.

func _ready():
	# We want this node to run all the time, even when the game is paused,
	# so we can catch the "unpause" action.
	process_mode = Node.PROCESS_MODE_ALWAYS

# --- Keyboard input is handled here for maximum responsiveness ---
func _process(delta: float):
	# First, check for the pause action. We always want this to be available.
	if Input.is_action_just_pressed("pause_toggle"):
		emit_signal("pause_toggled")
		# The GameManager can handle the actual pausing logic.
		
	# --- THIS IS THE FIX FOR THE START-OF-GAME BUG ---
	# Before processing any game movement input, check the game's state.
	# If we are not actively PLAYING, ignore all movement input.
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	# --------------------------------------------------
	
	# Use Input.get_vector for smooth, responsive, and diagonal-friendly movement.
	var input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if not input_direction.is_zero_approx():
		# We don't check for 180-degree turns here. We just report what the player wants.
		# The Snake itself is responsible for validating the turn.
		emit_signal("direction_changed", input_direction)

# --- Touch and Mouse input is handled here because it is event-based ---
func _unhandled_input(event: InputEvent):
	# Only process swipes if the game is actively playing.
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
		
		# --- Pause Action ---
	if Input.is_action_just_pressed("pause_toggle"):
		emit_signal("pause_toggled")
		GameManager.pause_game()  # GameManager will handle menu coordination
		
	# --- Correct Touch Handling (for mobile) ---
	if event is InputEventScreenDrag:
		_handle_swipe(event.relative)
	
	# --- Correct Mouse Drag Handling (for desktop testing) ---
	elif event is InputEventMouseMotion:
		# To detect a DRAG, we check if the mouse is moving WHILE the left button is held down.
		# The correct constant in Godot 4 is MouseButtonMask.MOUSE_BUTTON_MASK_LEFT.
		if event.button_mask == MouseButtonMask.MOUSE_BUTTON_MASK_LEFT:
			_handle_swipe(event.relative)

func _handle_swipe(swipe_vector: Vector2):
	# We only care about the direction, not the length of the swipe.
	if swipe_vector.is_zero_approx():
		return
		
	var new_direction: Vector2
	# Determine swipe direction based on the dominant axis
	if abs(swipe_vector.x) > abs(swipe_vector.y):
		new_direction = Vector2.RIGHT if swipe_vector.x > 0 else Vector2.LEFT
	else:
		new_direction = Vector2.DOWN if swipe_vector.y > 0 else Vector2.UP
		
	emit_signal("direction_changed", new_direction)
