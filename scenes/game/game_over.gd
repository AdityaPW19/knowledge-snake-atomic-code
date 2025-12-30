# GameOver.gd
extends Control

# --- Node References ---
@onready var score_label: Label = $ScoresContainer/ScoreLabel
@onready var restart_button: TextureButton = $ButtonsContainer/RestartButton
@onready var home_button: TextureButton = $ButtonsContainer/HomeButton
#@onready var game_over_banner: TextureRect = $GameOverBanner  # Optional banner/title
#@onready var container: Control = $Container  # Optional container for all elements

var is_animating: bool = false
var final_score: int = 0
var death_reason: String = ""

func _ready():
	# Make sure this node processes even when paused
	#process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	
	# Initially hide the game over screen
	hide()
	
	# Connect to GameManager signals
	if GameManager.has_signal("game_ended"):
		GameManager.game_ended.connect(_on_game_ended)
	
	# Connect button signals
	if restart_button:
		restart_button.pressed.connect(_on_restart_button_pressed)
	if home_button:
		home_button.pressed.connect(_on_home_button_pressed)
	
	# Initially disable buttons
	_set_buttons_disabled(true)

func _on_game_ended(score: int, reason: String):
	"""Called when the game ends."""
	print("GameOver: Received game_ended signal. Score: %d, Reason: %s" % [score, reason])
	final_score = score
	death_reason = reason
	
	# Update the score display
	if score_label:
		score_label.text = "XP: %d" % score
	
	# Show the game over screen with animation
	show_animated()

func show_animated():
	"""Shows the game over screen with animation."""
	if is_animating or is_visible():
		return
	
	is_animating = true
	AudioManager.play_sfx(Constants.AUDIO.game_over, 4)
	# Reset initial state for animation
	_reset_to_start_state()
	show()
	
	# Create animation sequence
	var tween = create_tween().set_parallel(false)
	tween.set_ease(Tween.EASE_OUT)
	
	# Wait a brief moment before starting animation
	tween.tween_interval(0.3)
	
	# Fade in the whole screen
	tween.tween_property(self, "modulate:a", 1.0, 0.3)
	
	## If you have a banner, animate it
	#if game_over_banner:
		#tween.parallel().tween_property(game_over_banner, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK)
	
	# Animate score label if needed
	if score_label:
		tween.parallel().tween_property(score_label, "modulate:a", 1.0, 0.3)
	
	# Animate buttons
	if restart_button:
		tween.tween_property(restart_button, "modulate:a", 1.0, 0.2)
	if home_button:
		tween.parallel().tween_property(home_button, "modulate:a", 1.0, 0.2)
	
	await tween.finished
	
	# Enable buttons after animation
	_set_buttons_disabled(false)
	is_animating = false

func hide_animated():
	"""Hides the game over screen with animation."""
	if is_animating or not is_visible():
		return
	
	is_animating = true
	_set_buttons_disabled(true)
	
	var tween = create_tween().set_parallel(false)
	tween.set_ease(Tween.EASE_IN)
	
	# Fade out everything
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	
	await tween.finished
	
	hide()
	is_animating = false

func _reset_to_start_state():
	"""Resets all UI elements to their pre-animation state."""
	modulate.a = 0.0
	
	#if game_over_banner:
		#game_over_banner.scale = Vector2.ZERO
	
	if score_label:
		score_label.modulate.a = 0.0
	
	if restart_button:
		restart_button.modulate.a = 0.0
	
	if home_button:
		home_button.modulate.a = 0.0

func _set_buttons_disabled(disabled: bool):
	"""Enable or disable all buttons."""
	if restart_button:
		restart_button.disabled = disabled
	if home_button:
		home_button.disabled = disabled

# --- Button Handlers ---
func _on_restart_button_pressed():
	"""Handle restart button press."""
	if is_animating:
		return
	
	print("GameOver: Restart button pressed")
	
	# Optional: Add button click sound here
	# AudioManager.play_sfx("button_click")
	
	# Hide the game over screen
	hide()
	
	# Reset and restart the level
	GameManager.restart_level()

func _on_home_button_pressed():
	"""Handle home button press."""
	if is_animating:
		return
	
	print("GameOver: Home button pressed")
	
	# Optional: Add button click sound here
	# AudioManager.play_sfx("button_click")
	
	# Hide the game over screen
	hide()
	
	# Go to main menu
	GameManager.go_to_main_menu()

# --- Optional: Input handling for quick restart ---
func _input(event):
	"""Optional: Allow quick restart with a key press."""
	if not is_visible() or is_animating:
		return
	
	if event is InputEventKey and event.pressed and not event.echo:
		# Press R to restart
		if event.keycode == KEY_R:
			_on_restart_button_pressed()
		# Press H or ESC to go home
		elif event.keycode == KEY_H or event.keycode == KEY_ESCAPE:
			_on_home_button_pressed()
