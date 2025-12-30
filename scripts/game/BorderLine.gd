@tool  # This makes it work in editor too
extends Line2D

func _ready():
	update_border()
	
func _enter_tree():
	if Engine.is_editor_hint():
		update_border()

func update_border():
	# Get the CollisionShape2D sibling
	var collision = get_parent().get_node_or_null("PlayBounds")
	if not collision:
		return
		
	var shape = collision.shape as RectangleShape2D
	if not shape:
		return
	
	# Clear existing points
	clear_points()
	
	# Create rectangle from shape
	var half_size = shape.size / 2
	
	# Add 4 corners of rectangle (local to PlayArea)
	add_point(Vector2(-half_size.x, -half_size.y))
	add_point(Vector2(half_size.x, -half_size.y))
	add_point(Vector2(half_size.x, half_size.y))
	add_point(Vector2(-half_size.x, half_size.y))
	
	# Set position to match collision shape
	position = collision.position
	
	# Visual settings
	width = 4.0
	default_color = Color.DARK_GREEN
	closed = true
