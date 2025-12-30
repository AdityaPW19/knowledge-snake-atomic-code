# HowToPlay.gd - Updated version
extends Control

@onready var close_button: TextureButton = $CloseButton
@onready var start_button: TextureButton = $StartButton

signal tutorial_completed
signal tutorial_closed

var is_first_time: bool = true
var opened_from_pause: bool = false
var pause_menu_ref = null  # Store reference to pause menu

func _ready():
	# Make sure this node processes even when paused
	#process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	
	# Add to group for easy finding
	add_to_group("how_to_play")
	
	# Initially hide the HowToPlay screen
	hide()
	
	# Connect button signals
	if close_button:
		close_button.pressed.connect(_on_close_button_pressed)
	if start_button:
		start_button.pressed.connect(_on_start_button_pressed)
	
	# Try to find and connect to pause menu
	_connect_to_pause_menu()

func _connect_to_pause_menu():
	"""Find and connect to the pause menu."""
	# Try to find pause menu
	pause_menu_ref = get_node_or_null("../PauseMenu")
	if not pause_menu_ref:
		pause_menu_ref = get_parent().get_node_or_null("PauseMenu")
	
	if pause_menu_ref:
		print("HowToPlay: Connected to PauseMenu at: ", pause_menu_ref.get_path())
		# Connect our closed signal to pause menu's handler
		if not tutorial_closed.is_connected(pause_menu_ref._on_how_to_closed):
			tutorial_closed.connect(pause_menu_ref._on_how_to_closed)

func show_for_first_time():
	"""Shows the tutorial at game start with Start button."""
	is_first_time = true
	opened_from_pause = false
	
	# Show Start button, hide Close button
	if start_button:
		start_button.show()
	if close_button:
		close_button.hide()
	
	show()

func show_from_pause():
	"""Shows the tutorial from pause menu with Close button."""
	is_first_time = false
	opened_from_pause = true
	
	print("HowToPlay: Showing from pause menu")
	
	# Hide Start button, show Close button
	if start_button:
		start_button.hide()
	if close_button:
		close_button.show()
	
	show()

func _on_start_button_pressed():
	"""Handle Start button - begins the game."""
	print("HowToPlay: Start button pressed")
	AudioManager.play_music(Constants.AUDIO.game_audio, 0, true, 1)
	hide()
	tutorial_completed.emit()

func _on_close_button_pressed():
	"""Handle Close button - returns to pause menu."""
	print("HowToPlay: Close button pressed, returning to pause menu")
	hide()
	tutorial_closed.emit()
