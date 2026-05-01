extends CharacterBody2D

var direction: Vector2
var BASE_SPEED:= 500
var speed = BASE_SPEED
var MAX_Y_VECTOR := 0.6
var is_sped_up = false
var last_collided
var speed_mod := 1

signal speed_end

func _ready() -> void:
	random_direction()
	
func _physics_process(delta: float) -> void:
	velocity = direction * (speed + speed_mod)
	var collision = move_and_collide(velocity * delta,)
	if collision:
		speed_mod += int(0.025 * speed)
		direction = direction.bounce(collision.get_normal()).normalized()
		if collision.get_collider().name.contains("Paddle"):
			$AudioStreamPlayer2D.play()
			last_collided = collision.get_collider()
			var paddle_height = last_collided.get_node("Sprite2D").get_rect().size.y
			var dist = global_position.y - last_collided.global_position.y
			var new_y = (dist/(paddle_height / 2)) * MAX_Y_VECTOR
			direction.y = new_y
			direction.normalized()
			
			if is_sped_up && $PowerUp.get_time_left() == 0:
				speed *= 2.5
				$PowerUp.start()

func random_direction():
	var random_x = [-1, 1].pick_random()
	var random_y = randf_range(-0.6, 0.6)
	direction = Vector2(random_x, random_y).normalized()

func _on_power_up_timeout() -> void:
	is_sped_up = false
	speed = BASE_SPEED + speed_mod
	speed_end.emit()
