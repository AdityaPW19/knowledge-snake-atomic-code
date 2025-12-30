# PowersOfTwoSequence.gd - GOLD STANDARD VERSION
# Calculates the sequence of powers of 2 (1, 2, 4, 8, ...).
extends BaseSequence
class_name PowersOfTwoSequence

func _calculate_value_at_index(index: int) -> int:
    # The formula is 2 raised to the power of the index.
    # The sequence starts with 2^0=1, 2^1=2, etc., which maps perfectly to our 0-based index.
    var result = pow(2, index)
    
    # Check if the result exceeds the max value for this level from the config.
    var max_value = _config.get("maxValue", 1024)
    if result > max_value:
        return -1 # Signal that the sequence is complete.
        
    # Cast to int to ensure no floats are ever returned.
    return int(result)

func get_rule_text() -> String:
    return "Powers of 2"
