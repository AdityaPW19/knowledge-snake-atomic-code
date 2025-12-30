# Constants.gd (Autoload)
# Contains default, fallback configuration values for the entire game.
# This script should have NO dependencies on other scripts.
extends Node

# --- Game Logic Defaults ---
const GAME_DEFAULTS = {
	"base_snake_speed": 250.0,
	"speed_increment_per_correct": 5.0,
	"max_speed": 400.0,
	"initial_snake_length": 4,
	"growth_per_correct": 1,
}

# --- Arena Defaults ---
const ARENA_DEFAULTS = {
	"width": 1280,
	"height": 720,
	"spawn_padding": 80,
	"min_distance_between_options": 120,
}

# --- Sequence Defaults ---
const SEQUENCE_DEFAULTS = {
	"preview_count": 4,
}

# --- Scoring Defaults ---
const SCORING_DEFAULTS = {
	"xp_per_correct": 10,
	"streak_bonuses": [
	  { "streak": 5, "bonusXp": 20 },
	  { "streak": 10, "bonusXp": 40 }
	]
}

# --- Input Config (Likely won't change) ---
const SWIPE_CONFIG = {
	"min_distance": 50,
	"timeout": 0.5,
}

const AUDIO = {
	#"game_audio": "res://assets/audio/Sakhiyaan.mp3",
	"game_audio": "res://assets/audio/gaming-game-minecraft-background.mp3",
	"starting_screen": "res://assets/audio/8-bit-retro-game-music-233964.mp3",
	"number_collected": "res://assets/audio/level-up-02-199574.mp3",
	"game_over": "res://assets/audio/game-level-complete-143022.mp3",
	"hit": "res://assets/audio/hit-rock-02-266304.mp3"
}

# --- Visuals ---
# This MUST be a 'var' because Color.from_string() is a function call
# and cannot be evaluated at compile-time for a 'const'.
var COLORS: Dictionary

func _ready():
	# We initialize the colors here, at runtime.
	COLORS = {
		"snake_head": Color.from_string("#2E7D32", Color.GREEN),
		"snake_body": Color.from_string("#4CAF50", Color.GREEN),
		"correct_number": Color.from_string("#FFD700", Color.GOLD),
		"wrong_number": Color.from_string("#FF6B6B", Color.RED),
		"background": Color.from_string("#E8F5E9", Color.LIGHT_GRAY),
		"grid_lines": Color.from_string("#C8E6C9", Color.GRAY),
	}
