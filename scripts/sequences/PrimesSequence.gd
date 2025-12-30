# PrimesSequence.gd - GOLD STANDARD VERSION
# Finds prime numbers by searching and uses the "preview" as the starting cache.
extends BaseSequence
class_name PrimesSequence

# A cache to store the generated prime numbers for performance.
var _prime_cache: Array[int] = []

func _calculate_value_at_index(index: int) -> int:
    # On the very first run, populate our cache from the preview.
    if _prime_cache.is_empty():
        # Type-safe way to copy the preview array.
        for number in _preview_numbers:
            _prime_cache.append(int(number))

    # Now, build the cache until it's big enough for the requested index.
    while _prime_cache.size() <= index:
        if _prime_cache.is_empty():
            push_error("Primes preview cannot be empty.")
            return -1

        # Start searching for the next prime from the last number in our cache.
        var search_from = _prime_cache[-1] + 1
        
        var found_next_prime = false
        while not found_next_prime:
            if _is_prime(search_from):
                # We found the next prime.
                var max_value = _config.get("maxValue", 100)
                if search_from > max_value:
                    return -1 # Signal that the sequence is complete.
                
                _prime_cache.append(search_from)
                found_next_prime = true
            else:
                # Keep searching.
                search_from += 1
                
    return _prime_cache[index]

# Helper function to check if a number is prime.
func _is_prime(n: int) -> bool:
    if n <= 1: return false
    if n <= 3: return true
    if n % 2 == 0 or n % 3 == 0: return false
    
    var i = 5
    while i * i <= n:
        if n % i == 0 or n % (i + 2) == 0:
            return false
        i += 6
        
    return true

func get_rule_text() -> String:
    return "Prime Numbers"
