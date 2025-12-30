# SquaresSequence.gd - GOLD STANDARD VERSION
# Calculates the sequence of perfect squares (1, 4, 9, 16, ...).
extends BaseSequence
class_name SquaresSequence

func _calculate_value_at_index(index: int) -> int:
    # The sequence is 1-based (1*1, 2*2, ...), but our index is 0-based.
    # So, we calculate the value for (index + 1).
    var n = index + 1
    var result = n * n
    
    # Check if the result exceeds the max value for this level from the config.
    var max_value = _config.get("maxValue", 400)
    if result > max_value:
        return -1 # Signal that the sequence is complete.
        
    return result

func get_rule_text() -> String:
    return "Perfect Squares"
