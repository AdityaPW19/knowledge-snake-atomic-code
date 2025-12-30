extends Node2D

@onready var playButton: TextureButton = $StartingScreen/ButtonsContainer/PlayButton
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	# Use call_deferred to avoid the busy parent error
	#call_deferred("_load_game")
	await get_tree().create_timer(0.01).timeout
	AudioManager.play_music(Constants.AUDIO.starting_screen, 0.2, true, 1)
	animation_player.play("Starting_Anim")
	playButton.pressed.connect(_on_play_button_pressed)

#func _load_game():
	#get_tree().change_scene_to_file("res://scenes/game/Game.tscn")

func _on_play_button_pressed() -> void:
		get_tree().change_scene_to_file("res://scenes/game/Game.tscn")
