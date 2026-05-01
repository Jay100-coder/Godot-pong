class_name AIInput extends Node

var direction_y : float
var speed := 500
var screen_size
@onready var parent := get_parent() 

func _ready() -> void:
	screen_size = get_window().size
	
func _physics_process(delta: float) -> void:
	var ball = get_tree().get_first_node_in_group("Balls")
	if ball and not parent.is_frozen:
		if abs(ball.global_position.x - parent.global_position.x) < 100:
			direction_y = 0
		elif (ball.global_position.y - parent.global_position.y) > 8:
			direction_y = 1
		elif (ball.global_position.y - parent.global_position.y) < -8:
			direction_y = -1
		else: 
			direction_y = 0
		
		#Check Bottom Boundary
		if parent.global_position.y > (screen_size.y / 2) - 110:
			parent.global_position.y = (screen_size.y / 2) - 110 
		#Check Top Boundary
		elif parent.global_position.y < 125:
			parent.global_position.y = 125
		
		parent.position.y += direction_y * speed * delta
