# GeometricSequence.gd - GOLD STANDARD VERSION
# Derives its starting value from the manually defined "preview" array.
extends BaseSequence
class_name GeometricSequence

var _start_value: int
var _ratio: float

func initialize(config: Dictionary):
    # The true starting value of the sequence is the FIRST number in the "preview" array.
    var preview_array = config.get("preview", [1])
    if preview_array.is_empty():
        push_warning("GeometricSequence: 'preview' array is empty. Defaulting start value to 1.")
        _start_value = 1
    else:
        _start_value = preview_array[0]

    _ratio = config.get("ratio", 2.0)
    
    # Let the base class do its job.
    super.initialize(config)

func _calculate_value_at_index(index: int) -> int:
    # Use the simple, direct mathematical formula.
    var result = _start_value * pow(_ratio, index)
    
    # Round the result and cast to an integer to prevent any float issues.
    return int(round(result))

func get_rule_text() -> String:
    var ratio_str = str(_ratio)
    if ratio_str.ends_with(".0"):
        ratio_str = ratio_str.left(ratio_str.length() - 2)
        
    return "Geometric Progression: ×%s" % ratio_str
