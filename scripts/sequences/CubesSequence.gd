# CubesSequence.gd - GOLD STANDARD VERSION
# Calculates the sequence of perfect cubes (1, 8, 27, 64, ...).
extends BaseSequence
class_name CubesSequence

func _calculate_value_at_index(index: int) -> int:
    # The sequence is 1-based (1*1*1, 2*2*2, ...), but our index is 0-based.
    # So, we calculate the value for (index + 1).
    var n = index + 1
    var result = n * n * n
    
    # Check if the result exceeds the max value for this level from the config.
    var max_value = _config.get("maxValue", 1000)
    if result > max_value:
        return -1 # Signal that the sequence is complete.
        
    return result

func get_rule_text() -> String:
    return "Perfect Cubes"
