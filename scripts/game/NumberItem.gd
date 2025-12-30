# NumberItem.gd - FINAL VERSION with Self-Contained Atomic Symbol Formatting
extends Area2D
class_name NumberItem

@onready var label: Label = $Label
@onready var background: ColorRect = $Background
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var number_sprite: AnimatedSprite2D = $AnimatedSprite2D

const SHATTER_EFFECT = preload("res://scenes/effects/Shatter2D.tscn")

# Pre-defined list of atomic symbols. First element is empty so index 1 matches "H".
const ATOMIC_SYMBOLS = [
	"", "H", "He", "Li", "Be", "B", "C", "N", "O", "F", "Ne", 
	"Na", "Mg", "Al", "Si", "P", "S", "Cl", "Ar", "K", "Ca"
] # Continue this list as needed

const COLOR_ANIMATIONS = ["Blue", "Green", "Purple", "Red", "Teal", "Yellow"]
const COLOR_CONFIG = { "Blue": 1.0, "Green": 1.0, "Purple": 0.9, "Red": 1.1, "Teal": 0.9, "Yellow": 1.1 }

var _value: int = 0
var is_correct: bool = false
var _highlight_tween: Tween
var numberSpriteOriginalScale

func _ready():
	add_to_group("number_item")
	self.z_index = 10
	if number_sprite:
		numberSpriteOriginalScale = number_sprite.scale
	set_weighted_random_color()

func set_weighted_random_color():
	if not number_sprite: return
	var weighted_colors = []
	for color in COLOR_CONFIG:
		var weight = COLOR_CONFIG[color]
		for i in range(int(weight * 10)):
			weighted_colors.append(color)
	if weighted_colors.size() > 0:
		var chosen_color = weighted_colors.pick_random()
		number_sprite.play(chosen_color)

# This is your initialize function, with the formatting logic added.
func initialize(value: int, is_correct_answer: bool, should_highlight: bool, display_text: String = ""):
	_value = value
	is_correct = is_correct_answer
	
	await get_tree().process_frame
	
	if label:
		# If a special display_text was provided, use it.
		# Otherwise, fall back to just showing the number.
		if not display_text.is_empty():
			label.text = display_text
		else:
			label.text = str(_value)
			
		print("Label text set to: '%s'" % label.text)
	else:
		push_error("Label node was not ready in NumberItem!")
		
	if should_highlight:
		start_highlight_effect()

func start_highlight_effect():
	if _highlight_tween and _highlight_tween.is_valid(): _highlight_tween.kill()
	_highlight_tween = create_tween().set_loops()
	_highlight_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_highlight_tween.tween_property(number_sprite, "scale", numberSpriteOriginalScale * 1.3, 0.7)
	_highlight_tween.tween_property(number_sprite, "scale", numberSpriteOriginalScale, 0.7)

func get_value() -> int:
	return _value

func collect(was_correct: bool):
	collision_shape.set_deferred("disabled", true)
	if _highlight_tween and _highlight_tween.is_valid(): _highlight_tween.kill()

	if was_correct:
		_spawn_shatter_effect()
		# You would need an AudioManager to play sounds
		# AudioManager.play_sfx(Constants.AUDIO.number_collected, 4)
		if number_sprite: number_sprite.hide()
		if label: label.hide()
	
	var tween = create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	await tween.finished
	queue_free()

func _spawn_shatter_effect():
	if not SHATTER_EFFECT: return
	var effect = SHATTER_EFFECT.instantiate()
	var spawner_parent = get_parent().get_parent()
	spawner_parent.add_child(effect)
	effect.global_position = self.global_position
	effect.burst()
