# SequenceManager.gd (Autoload) - FINAL VERSION
extends Node

signal sequence_started(sequence_data)
signal correct_number_collected(target_value)
signal wrong_number_collected(picked_value)

const SEQUENCE_TYPE_REGISTRY = {
	"arithmetic": preload("res://scripts/sequences/ArithmeticSequence.gd")
	#"geometric": preload("res://scripts/sequences/GeometricSequence.gd"),
	#"fibonacci": preload("res://scripts/sequences/FibonacciSequence.gd"),
	#"squares": preload("res://scripts/sequences/SquaresSequence.gd"),
	#"cubes": preload("res://scripts/sequences/CubesSequence.gd"),
	#"powers_of_two": preload("res://scripts/sequences/PowersOfTwoSequence.gd"),
	#"primes": preload("res://scripts/sequences/PrimesSequence.gd"),
	#"factorials": preload("res://scripts/sequences/FactorialsSequence.gd"),
   
}

var current_sequence = null
var sequence_config: Dictionary = {}
var collected_numbers: Array = []

func load_and_start_sequence(path: String):
	var file = FileAccess.open(path, FileAccess.READ)
	if not FileAccess.file_exists(path):
		push_error("Sequence file not found: " + path)
		return

	var json_string = file.get_as_text()
	file.close()
	
	var json_data = JSON.parse_string(json_string)
	
	if typeof(json_data) != TYPE_DICTIONARY:
		push_error("Failed to parse JSON: " + path)
		return

	sequence_config = json_data
	_create_sequence_from_config(sequence_config)

func _create_sequence_from_config(config: Dictionary):
	collected_numbers.clear()
	var seq_type = config.get("sequence", {}).get("type", "")
	if not SEQUENCE_TYPE_REGISTRY.has(seq_type):
		push_error("Unknown sequence type in JSON: '%s'." % seq_type)
		return

	var sequence_script = SEQUENCE_TYPE_REGISTRY[seq_type]
	current_sequence = sequence_script.new() # Creates an instance
	
	# Passes the config data to the new instance
	current_sequence.initialize(config.get("sequence", {}))

	var start_data = {
		"title": config.get("title", "Knowledge Snake"),
		"rule_text": current_sequence.get_rule_text(),
		"preview": current_sequence.get_preview_numbers()
	}
	emit_signal("sequence_started", start_data)

func check_number(picked_value: int) -> bool:
	if not current_sequence: return false
	var is_correct = current_sequence.is_correct(picked_value)
	
	if is_correct:
		collected_numbers.append(picked_value)
		emit_signal("correct_number_collected", picked_value)
		current_sequence.advance()
	else:
		emit_signal("wrong_number_collected", picked_value)
	return is_correct

func get_current_target() -> int:
	return current_sequence.get_current_target() if current_sequence else -1

func generate_distractors(target: int, count: int) -> Array:
	if current_sequence:
		# This now correctly passes 3 arguments
		var distractor_config = sequence_config.get("distractors", {})
		return current_sequence.generate_distractors(target, count, distractor_config)
	return []

func get_options_count() -> int:
	if not current_sequence or not sequence_config.has("optionsSchedule"):
		return 3

	var schedule = sequence_config.optionsSchedule
	var current_index = current_sequence.get_current_index()

	for option_tier in schedule:
		var from_index = option_tier.fromCorrectIndex - 1
		var to_index = option_tier.toCorrectIndex - 1
		if current_index >= from_index and current_index <= to_index:
			return option_tier.optionsCount
	return 3
