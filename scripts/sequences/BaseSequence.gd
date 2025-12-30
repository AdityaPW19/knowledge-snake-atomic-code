# BaseSequence.gd - FINAL VERSION
class_name BaseSequence
extends RefCounted

var _config: Dictionary
var _current_index: int = 0
var _preview_numbers: Array = []

func initialize(config: Dictionary):
	_config = config
	reset()

func is_correct(picked_value: int) -> bool:
	return picked_value == get_current_target()

func advance():
	_current_index += 1

func reset():
	# First, the preview is generated as usual.
	# For our example, _preview_numbers becomes [15, 18, 21, 24].
	_generate_preview()
	
	# THIS IS THE CRITICAL FIX:
	# We set the starting index of the game to be the size of the preview array.
	# In our example, the size is 4. So the game will start at index 4.
	_current_index = _preview_numbers.size()

func get_current_target() -> int:
	return _calculate_value_at_index(_current_index)

func get_preview_numbers() -> Array:
	return _preview_numbers

func get_current_index() -> int:
	return _current_index

# This function correctly expects 3 arguments, matching the call in SequenceManager
func generate_distractors(target: int, count: int, distractor_config: Dictionary) -> Array:
	var distractors = []
	var used_values = [target]
	
	var generators = distractor_config.get("generators", [])
	
	for generator in generators:
		if distractors.size() >= count: break
		
		match generator.type:
			"offsetFromTarget":
				var offsets = generator.get("offsets", [-1, 1])
				offsets.shuffle()
				for offset in offsets:
					if distractors.size() >= count: break
					var val = target + offset
					if val > 0 and val not in used_values:
						distractors.append(val)
						used_values.append(val)
			
			"randomInRange":
				var max_val = _config.get("maxValue", 100)
				var attempts = 0
				while distractors.size() < count and attempts < 20:
					var val = randi_range(1, max_val)
					if val not in used_values:
						distractors.append(val)
						used_values.append(val)
					attempts += 1
	return distractors

# This is the CORRECTED function
func _generate_preview():
	_preview_numbers.clear()
	# This function's ONLY job is to read your manual preview array from the JSON.
	_preview_numbers = _config.get("preview", [])

func get_rule_text() -> String:
	push_warning("get_rule_text() not implemented in subclass.")
	return "No rule text defined."

func _calculate_value_at_index(_index: int) -> int:
	push_error("_calculate_value_at_index() must be implemented!")
	return -1
