# NumberSpawner.gd - FINAL CORRECTED VERSION
# Correctly calls the sequence to get display text.
extends Node2D
class_name NumberSpawner

@export var number_item_scene: PackedScene

@export_group("Spawning Behavior")
@export var head_exclusion_radius: float = 150.0
@export var score_base: float = 100.0
@export var score_snake_quad: float = 5.0
@export var score_next_quad: float = 20.0

var _active_numbers: Array[Node] = []
var _spawn_area: Rect2 = Rect2(0, 0, 0, 0)

func set_spawn_area(rect: Rect2):
    _spawn_area = rect.grow(-40)

func spawn_numbers(target_value: int, distractor_values: Array, is_first_spawn: bool = false):
    clear_all_numbers()

    if not number_item_scene or _spawn_area.get_area() <= 0:
        push_error("NumberSpawner is not configured correctly.")
        return

    var values_to_spawn = [target_value] + distractor_values
    values_to_spawn.shuffle()
    
    var spawn_positions = _generate_spawn_positions(values_to_spawn.size())
    
    if spawn_positions.is_empty():
        push_warning("Spawner failed to find any valid positions. Aborting spawn.")
        return

    for i in range(values_to_spawn.size()):
        var value = values_to_spawn[i]
        var spawn_pos = spawn_positions[i]
        var is_correct = (value == target_value)
        var should_highlight = is_correct and is_first_spawn
        
        _spawn_single_number(value, spawn_pos, is_correct, should_highlight)

func clear_all_numbers():
    for number_item in _active_numbers:
        if is_instance_valid(number_item):
            number_item.queue_free()
    _active_numbers.clear()

# This is the single, correct version of this function.
func _spawn_single_number(value: int, pos: Vector2, is_correct: bool, should_highlight: bool):
    var number_item = number_item_scene.instantiate()
    add_child(number_item)
    number_item.global_position = pos
    
    # --- FINALIZED LOGIC ---
    var display_text = "" # Default to empty string.

    # 1. Check if the current sequence wants to provide special text.
    if SequenceManager.current_sequence.has_method("get_display_text_for_value"):
        # 2. If so, get the special text (e.g., "1H").
        display_text = SequenceManager.current_sequence.get_display_text_for_value(value)
    
    # 3. Call the NumberItem's initialize function with ALL parameters.
    number_item.initialize(value, is_correct, should_highlight, display_text) 	
    # --- END OF FINALIZED LOGIC ---
    
    _active_numbers.append(number_item)

func _generate_spawn_positions(count: int) -> Array[Vector2]:
    # ... (This entire function from your provided code is excellent and does not need changes)
    var positions: Array[Vector2] = []
    if not GameManager.active_config: return [] 
    var min_distance_between_numbers = GameManager.active_config.spawner.get("minDistanceBetweenOptions", 100)
    var min_distance_sq = min_distance_between_numbers * min_distance_between_numbers
    var snake_head = get_tree().get_first_node_in_group("snake")
    if not snake_head:
        push_error("NumberSpawner could not find the snake!")
        return []
    var exclusion_radius_sq = head_exclusion_radius * head_exclusion_radius
    var half_size = _spawn_area.size / 2.0
    var center_pos = _spawn_area.position + half_size
    var quadrants: Array[Rect2] = [
        Rect2(_spawn_area.position, half_size), Rect2(Vector2(center_pos.x, _spawn_area.position.y), half_size),
        Rect2(Vector2(_spawn_area.position.x, center_pos.y), half_size), Rect2(center_pos, half_size)
    ]
    var space_state = get_world_2d().direct_space_state
    var query = PhysicsPointQueryParameters2D.new()
    query.collision_mask = 1 << 4
    query.collide_with_areas = true
    query.collide_with_bodies = true
    for i in range(count):
        var position_found = false
        var attempts = 0
        while not position_found and attempts < 500:
            attempts += 1
            var snake_quad_index = _get_quadrant_index(snake_head.global_position, quadrants)
            var predicted_pos = snake_head.global_position + snake_head.velocity.normalized() * 75
            var next_quad_index = _get_quadrant_index(predicted_pos, quadrants)
            var quadrant_scores = [score_base, score_base, score_base, score_base]
            if snake_quad_index != -1: quadrant_scores[snake_quad_index] = score_snake_quad
            if next_quad_index != -1: quadrant_scores[next_quad_index] = score_next_quad
            for pos in positions:
                var used_quad_index = _get_quadrant_index(pos, quadrants)
                if used_quad_index != -1: quadrant_scores[used_quad_index] = 1.0 
            var chosen_quad_index = _pick_weighted_random(quadrant_scores)
            var chosen_quad_rect = quadrants[chosen_quad_index]
            var random_pos = Vector2(
                randf_range(chosen_quad_rect.position.x, chosen_quad_rect.end.x),
                randf_range(chosen_quad_rect.position.y, chosen_quad_rect.end.y)
            )
            if random_pos.distance_squared_to(snake_head.global_position) < exclusion_radius_sq:
                continue
            query.position = random_pos
            if not space_state.intersect_point(query).is_empty():
                continue
            var is_too_close = false
            for pos in positions:
                if random_pos.distance_squared_to(pos) < min_distance_sq:
                    is_too_close = true
                    break
            if is_too_close:
                continue
            positions.append(random_pos)
            position_found = true
    if positions.size() < count:
        push_warning("Spawner could not find enough valid spawn positions! Found %d out of %d" % [positions.size(), count])
    return positions

func _get_quadrant_index(point: Vector2, quadrants: Array[Rect2]) -> int:
    for i in range(quadrants.size()):
        if quadrants[i].has_point(point):
            return i
    return -1

func _pick_weighted_random(scores: Array) -> int:
    var total_score = 0.0
    for score in scores:
        total_score += score
    if total_score <= 0:
        return randi() % scores.size()
    var roll = randf() * total_score
    var current_score = 0.0
    for i in range(scores.size()):
        current_score += scores[i]
        if roll < current_score:
            return i
    return scores.size() - 1
