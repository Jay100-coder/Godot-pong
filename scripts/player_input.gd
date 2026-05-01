class_name PlayerInput extends Node

var direction_y : float
var speed := 500
var screen_size
@onready var parent := get_parent() 

func _ready() -> void:
	screen_size = get_window().size

func _physics_process(delta: float) -> void:
	if not parent.is_frozen:
		direction_y = Input.get_axis('up', 'down')
		parent.position.x = 0
		parent.position.y += direction_y * speed * delta
		#Check Bottom Boundary
		if parent.global_position.y > (screen_size.y / 2) - 110:
			direction_y = -1
			parent.global_position.y = (screen_size.y / 2) - 110 
		#Check Top Boundary
		elif parent.global_position.y < 125:
			direction_y = 1
			parent.global_position.y = 125
		
