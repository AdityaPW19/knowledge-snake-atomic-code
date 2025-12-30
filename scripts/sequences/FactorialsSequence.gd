# FactorialsSequence.gd - FINAL CORRECTED VERSION
# This version uses a clearer calculation and fixes the off-by-one error.
extends BaseSequence
class_name FactorialsSequence

var _sequence_cache: Array[int] = []

func _calculate_value_at_index(index: int) -> int:
    # On the very first run, populate the cache from the preview.
    if _sequence_cache.is_empty():
        for number in _preview_numbers:
            _sequence_cache.append(int(number))

    # Build the cache until it's big enough for the requested index.
    while _sequence_cache.size() <= index:
        if _sequence_cache.is_empty():
            push_error("Factorials preview cannot be empty.")
            return -1
        
        # --- THIS IS THE FIX ---
        # To calculate the term at a given index, we need the (index+1) factorial.
        # e.g., for index 4, we need 5!.
        # The multiplier is simply (index + 1).
        # However, it's safer to use the cache's current size as the multiplier
        # for the *next* term.
        var last_factorial = _sequence_cache[-1]
        var next_term_number = _sequence_cache.size() + 1
        
        var next_val = last_factorial * next_term_number
        # --- END OF FIX ---
        
        var max_value = _config.get("maxValue", 5040) # Increased max value
        if next_val > max_value:
            return -1
        
        _sequence_cache.append(next_val)
        
    return _sequence_cache[index]

func get_rule_text() -> String:
    return "Factorials"
