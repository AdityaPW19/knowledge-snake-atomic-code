# PauseMenu.gd - Updated with HowToPlay integration
extends Control

# --- Node References ---
@onready var buttons_container: BoxContainer = $BoxContainer
@onready var resume_button: TextureButton = $BoxContainer/VBoxContainer/ResumeButton
@onready var home_button: TextureButton = $BoxContainer/VBoxContainer2/HomeButton
@onready var restart_button: TextureButton = $BoxContainer/VBoxContainer2/RestartButton
@onready var banner: TextureRect = $Banner
@onready var how_to_button: TextureButton = $BoxContainer/VBoxContainer/HowToPlayButton

# Add reference to HowToPlay screen (adjust path as needed)
@onready var how_to_play = get_node_or_null("/root/Game/HowToPlay")

var is_animating: bool = false
var banner_final_scale: Vector2 = Vector2.ONE
var is_paused: bool = false

func _ready():
	# Make sure this node processes even when paused
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	
	banner_final_scale = banner.scale
	hide()
	reset_to_start_state()
	
	# Connect to GameManager signals
	if GameManager.has_signal("game_paused"):
		GameManager.game_paused.connect(show_animated)
	
	# Connect button signals
	resume_button.pressed.connect(_on_resume_button_pressed)
	home_button.pressed.connect(_on_home_button_pressed)
	restart_button.pressed.connect(_on_restart_button_pressed)
	if how_to_button:
		how_to_button.pressed.connect(_on_how_to_button_pressed)
	
	# Connect to HowToPlay's closed signal if it exists
	if how_to_play:
		how_to_play.tutorial_closed.connect(_on_how_to_closed)

func _input(event):
	# Handle ESC key for pause/unpause
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			handle_escape_key()

func handle_escape_key():
	"""Handle ESC key press based on current state."""
	# Don't handle ESC if HowToPlay is visible
	if how_to_play and how_to_play.is_visible():
		return
		
	if GameManager.current_state == GameManager.GameState.PLAYING:
		# Game is playing, pause it
		GameManager.pause_game()
	elif GameManager.current_state == GameManager.GameState.PAUSED and is_visible() and not is_animating:
		# Game is paused and menu is visible, resume it
		_on_resume_button_pressed()

func reset_to_start_state():
	"""Puts all UI elements in their initial, pre-animation state."""
	buttons_container.modulate.a = 0.0
	banner.scale = Vector2.ZERO
	
	# Disable buttons until animation is done
	set_buttons_disabled(true)

func set_buttons_disabled(disabled: bool):
	"""Helper to enable/disable all buttons."""
	resume_button.disabled = disabled
	home_button.disabled = disabled
	restart_button.disabled = disabled
	if how_to_button:
		how_to_button.disabled = disabled

func show_animated():
	"""Called by the game_paused signal."""
	if is_animating or is_visible(): 
		return
	
	is_animating = true
	is_paused = true
	reset_to_start_state()
	show()
	
	var tween = create_tween().set_parallel(false)
	tween.set_ease(Tween.EASE_OUT)
	
	# Animate the pause menu elements
	tween.tween_property(buttons_container, "modulate:a", 1.0, 0.2)
	tween.tween_property(banner, "scale", banner_final_scale, 0.4).set_trans(Tween.TRANS_BACK)
	
	await tween.finished
	
	set_buttons_disabled(false)
	is_animating = false

func hide_animated():
	"""Plays the hiding animation."""
	if is_animating or not is_visible(): 
		return
		
	is_animating = true
	set_buttons_disabled(true)
	
	var tween = create_tween().set_parallel(false)
	tween.set_ease(Tween.EASE_IN)
	
	tween.tween_property(banner, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_SINE)
	tween.tween_property(buttons_container, "modulate:a", 0.0, 0.1)
	
	await tween.finished
	
	hide()
	is_animating = false
	is_paused = false

func hide_instantly():
	"""Hides the pause menu instantly without animation."""
	hide()
	is_animating = false
	is_paused = false

# --- Button Handlers ---
func _on_resume_button_pressed():
	"""Handle resume - animate out first, then resume game."""
	if is_animating: 
		return
	
	# First hide the menu with animation
	await hide_animated()
	
	# Then resume the game
	GameManager.resume_game()

func _on_restart_button_pressed():
	if is_animating: 
		return
	
	# Hide menu instantly for restart
	hide()
	
	# Make sure game is unpaused before restarting
	if GameManager.current_state == GameManager.GameState.PAUSED:
		GameManager.resume_game()
	
	GameManager.restart_level()

func _on_home_button_pressed():
	"""Handle home button press."""
	if is_animating:
		return
	
	# Optional: Add button click sound here
	# AudioManager.play_sfx("button_click")
	
	# Hide the game over screen
	hide()
	
	# Go to main menu
	GameManager.go_to_main_menu()

func _on_how_to_button_pressed():
	"""Opens the HowToPlay screen from pause menu."""
	if is_animating: 
		return
	
	print("PauseMenu: Looking for HowToPlay screen...")
	
	# Try multiple paths to find HowToPlay
	var how_to_play = null
	
	# Try direct path first
	how_to_play = get_node_or_null("../HowToPlay")
	
	# If not found, try from Game root
	if not how_to_play:
		how_to_play = get_node_or_null("/root/Game/HowToPlay")
	
	# Try getting from parent's children
	if not how_to_play:
		var parent = get_parent()
		if parent:
			how_to_play = parent.get_node_or_null("HowToPlay")
	
	# Try using groups (add HowToPlay to a group in the editor)
	if not how_to_play:
		var how_to_nodes = get_tree().get_nodes_in_group("how_to_play")
		if how_to_nodes.size() > 0:
			how_to_play = how_to_nodes[0]
	
	if not how_to_play:
		push_error("HowToPlay screen not found! Check scene structure.")
		print("Current node path: ", get_path())
		print("Parent: ", get_parent().get_path() if get_parent() else "No parent")
		return
	
	print("PauseMenu: Found HowToPlay at: ", how_to_play.get_path())
	
	# Hide the pause menu instantly
	hide_instantly()
	
	# Show the HowToPlay screen with Close button
	if how_to_play.has_method("show_from_pause"):
		how_to_play.show_from_pause()
	else:
		push_error("HowToPlay doesn't have show_from_pause method!")

func _on_how_to_closed():
	"""Called when HowToPlay is closed, shows pause menu again."""
	print("PauseMenu: HowToPlay closed, showing pause menu again")
	show_animated()
