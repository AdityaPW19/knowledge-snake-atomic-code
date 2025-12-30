extends CharacterBody2D
class_name Snake
#this final fixed version
# --- Signals ---
signal number_eaten(number_node)
signal collision_detected(collision_type) # "wall" or "self"

# --- Properties ---
@export_group("Snake Feel")
@export var move_speed: float = 300.0   # Speed in pixels per second.
@export var turn_speed: float = 4.0     # Turn speed in radians per second.
@export_group("Snake Shape")
@export var head_gap: int = 15          # <-- ADDED: Space between head and first body segment.
@export var segment_spacing: int = 10   # Space between each body segment.
@export var initial_body_length: int = 4

# --- Scene References ---
const BODY_SCENE = preload("res://scenes/components/SnakeSegment.tscn")

# --- Internal State ---
var body_segments: Array[Area2D] = []
var positions_history: Array[Vector2] = []
var target_direction: Vector2 = Vector2.RIGHT # The snake's current, actual direction.
var _input_direction: Vector2 = Vector2.RIGHT # The player's desired direction from input.
var _is_movement_enabled: bool = false
var _is_self_collision_enabled: bool = false
var _play_area_rect: Rect2

# --- Node References ---
@onready var invincibility_timer: Timer = $InvincibilityTimer
@onready var head_area: Area2D = $HeadArea

func _ready():
	invincibility_timer.timeout.connect(_enable_self_collision)
	head_area.area_entered.connect(_on_head_area_entered)
	self.add_to_group("snake_body")
	self.add_to_group("snake")

func _physics_process(delta: float):
	if not _is_movement_enabled:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# --- SMOOTH, TIME-BASED TURNING LOGIC ---
	if not _input_direction.is_zero_approx():
		target_direction = target_direction.lerp(_input_direction, turn_speed * delta).normalized()
	# ----------------------------------------

	velocity = target_direction * move_speed
	move_and_slide()
	rotation = velocity.angle()

	# Boundary checks
	#if _play_area_rect:
		#global_position.x = clamp(global_position.x, _play_area_rect.position.x, _play_area_rect.end.x)
		#global_position.y = clamp(global_position.y, _play_area_rect.position.y, _play_area_rect.end.y)
	
	if get_slide_collision_count() > 0:
		emit_signal("collision_detected", "wall")

	# Record history
	positions_history.push_front(global_position)
	if positions_history.size() > 2000:
		positions_history.pop_back()
	
	_update_body_positions()


# --- Public API ---

func reset_snake(start_position: Vector2):
	for segment in body_segments:
		segment.queue_free()
	body_segments.clear()
	positions_history.clear()
	
	global_position = start_position
	target_direction = Vector2.RIGHT
	_input_direction = Vector2.RIGHT
	
	# Pre-fill history to account for the full initial length of the snake
	var required_history_size = head_gap + (initial_body_length * segment_spacing) # <-- UPDATED
	for i in range(required_history_size):
		positions_history.append(start_position)

	for i in range(initial_body_length):
		add_body_segment()
	
	set_movement_enabled(true)
	_is_self_collision_enabled = false
	invincibility_timer.start()

func set_target_direction(new_direction: Vector2):
	""" Sets the player's DESIRED direction of movement. """
	if not new_direction.is_zero_approx():
		_input_direction = new_direction.normalized()

func add_segments(amount: int):
	for i in range(amount):
		add_body_segment()

func add_body_segment():
	var new_segment = BODY_SCENE.instantiate()
	get_parent().add_child(new_segment)
	body_segments.append(new_segment)
	_update_body_positions()

func set_movement_enabled(is_enabled: bool):
	_is_movement_enabled = is_enabled

func set_play_area(rect: Rect2):
	_play_area_rect = rect

func set_speed(new_speed: float):
	move_speed = new_speed

func get_speed() -> float:
	return move_speed

# --- Internal Logic ---

func _update_body_positions():
	for i in range(body_segments.size()):
		# <-- UPDATED LOGIC: The index now includes the head_gap.
		# The first segment (i=0) is at 'head_gap'.
		# The second (i=1) is at 'head_gap + segment_spacing', and so on.
		var history_index = head_gap + (i * segment_spacing)
		
		if history_index < positions_history.size():
			var segment = body_segments[i]
			var target_pos = positions_history[history_index]
			segment.global_position = target_pos
			
			# The segment should look at a point further ahead on its path.
			var look_at_pos: Vector2
			if i == 0:
				# The first segment looks towards the head (position 0 in the history).
				look_at_pos = positions_history[0]
			else:
				# Subsequent segments look at the position of the segment in front of them.
				var segment_in_front_index = head_gap + ((i - 1) * segment_spacing)
				look_at_pos = positions_history[segment_in_front_index]
			
			# Avoid `look_at` error if the points are identical (e.g., at the start of the game)
			if not target_pos.is_equal_approx(look_at_pos):
				segment.look_at(look_at_pos)

# --- Signal Callbacks ---

func _on_head_area_entered(area: Area2D):
	if area.is_in_group("number_item"):
		emit_signal("number_eaten", area)
	
	elif area.is_in_group("snake_body") and _is_self_collision_enabled:
		if body_segments.size() > 0 and area == body_segments[0]:
			return
		
		emit_signal("collision_detected", "self")

func _enable_self_collision():
	_is_self_collision_enabled = true


func _on_head_area_area_entered(area: Area2D) -> void:
	pass # Replace with function body.
