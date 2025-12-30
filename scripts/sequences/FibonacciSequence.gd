# FibonacciSequence.gd - GOLD STANDARD VERSION (Type-Safe)
# Uses the "preview" array as the starting cache for the sequence.
extends BaseSequence
class_name FibonacciSequence

# A cache to store the generated sequence for performance.
var _sequence_cache: Array[int] = []

func _calculate_value_at_index(index: int) -> int:
    # On the very first run, populate our cache from the preview.
    if _sequence_cache.is_empty():
        # --- THIS IS THE FIX ---
        # Instead of direct assignment, we create a new typed array
        # and append the items from the preview. This is type-safe.
        _sequence_cache.clear()
        for number in _preview_numbers:
            _sequence_cache.append(int(number))
        # --- END OF FIX ---

    # Now, build the cache until it's big enough for the requested index.
    while _sequence_cache.size() <= index:
        if _sequence_cache.size() < 2:
            push_error("Fibonacci preview must have at least 2 numbers.")
            return -1

        var last_num = _sequence_cache[-1]
        var second_to_last_num = _sequence_cache[-2]
        
        var next_val = last_num + second_to_last_num
        
        var max_value = _config.get("maxValue", 200)
        if next_val > max_value:
            return -1
        
        _sequence_cache.append(next_val)
        
    return _sequence_cache[index]

func get_rule_text() -> String:
    return "Fibonacci Sequence"
