extends Node2D

var ball_scene := preload("res://scenes/ball.tscn")
@export var lightning_powerup_scene : PackedScene
@export var frozen_powerup_scene : PackedScene
@export var duplicate_powerup_scene : PackedScene
var player_scene := preload("res://scenes/player.tscn")
var computer_scene := preload("res://scenes/computer.tscn")
@onready var score_panel := $Score

var screen_size
var scores := [0, 0]
var power_up := []
var current_power_up = null
var direction := 1
var speed := 400
var powerup_in_play = false
var player
var computer
var timer
var time_left = 120

func _ready() -> void:
	power_up = [lightning_powerup_scene, duplicate_powerup_scene,  frozen_powerup_scene]
	screen_size = get_viewport_rect().size
	timer = score_panel.get_child(0).get_child(0).get_node("Time")
	$"Game Time".start()

func _on_left_body_entered(body: Node2D) -> void:
	$AudioStreamPlayer2D.play()
	var new_score = scores[1] + 1
	scores[1] = new_score
	score_panel.get_node("PanelContainer/HBoxContainer/TextureRect2/SecondScore").text = str(new_score)
	body.queue_free()
	body.remove_from_group("Balls")
	if get_tree().get_nodes_in_group("Balls").size() <= 0:
		new_game()
	
	if new_score == 10:
		gameOver()
		Global.winner = "Computer Wins"


func _on_right_body_entered(body: Node2D) -> void:
	$AudioStreamPlayer2D.play()
	var new_score = scores[0] + 1
	scores[0] = new_score
	score_panel.get_node("PanelContainer/HBoxContainer/TextureRect/FirstScore").text = str(new_score)
	body.queue_free()
	body.remove_from_group("Balls")
	if get_tree().get_nodes_in_group("Balls").size() <= 0:
		new_game()
		
	if new_score == 10:
		gameOver()
		Global.winner = "Player Wins"

func _on_powerup_timer_timeout() -> void:
	if not powerup_in_play and current_power_up == null:
		powerup_in_play = true
		var rand_scene = power_up.pick_random()
		current_power_up = rand_scene.instantiate()
		current_power_up.get_node("Area2D").connect("body_entered", handleCollection)
		current_power_up.position = screen_size / 2
		call_deferred("add_child", current_power_up)
		
func _process(delta: float) -> void:
	if not Global.is_playing and not Global.is_gameOver:
		new_game()
	if Global.is_playing:
		time_left -= delta
		timer.text = str(int(time_left))
		if current_power_up:
			move_power_up(current_power_up, delta)
	
func new_game():
	Global.is_playing = true
	if not player or not computer:
		player = player_scene.instantiate()
		computer = computer_scene.instantiate()
		player.position = Vector2(screen_size.x * 0.05, screen_size.y / 2)
		computer.position = Vector2(screen_size.x - screen_size.x * 0.05, screen_size.y / 2)
		player.add_to_group("Paddles")
		computer.add_to_group("Paddles")
		add_child(player)
		add_child(computer)
	if current_power_up:
		current_power_up.queue_free()
		current_power_up = null
		powerup_in_play = false
	handleStart()
	var ball = ball_scene.instantiate()
	ball.speed_end.connect(handleStart)
	ball.add_to_group("Balls")
	ball.position = screen_size / 2
	call_deferred("add_child", ball)
	
func move_power_up(powerup, delta):
	powerup.position.y += (direction * speed * delta)
	if powerup.position.y > screen_size.y - 30:
		direction = -1
	if powerup.position.y < 70:
		direction = 1
		
func handleCollection(body):
	if current_power_up.name.contains("Lightning"):
		body.is_sped_up = true
		$Lightning.play()
	elif current_power_up.name.contains("Frozen"):
		$Frost.play()
		var paddle = get_tree().get_nodes_in_group("Paddles")
		paddle.erase(body.last_collided.get_parent())
		paddle[0].get_children()[0].is_frozen = true
		for connection in $"Frozen Timer".timeout.get_connections():
			$"Frozen Timer".timeout.disconnect(connection.callable)
		$"Frozen Timer".timeout.connect(unfreeze_paddle.bind(paddle[0].get_children()[0]))
		$"Frozen Timer".start()
	elif current_power_up.name.contains("Duplicate"):
		$Pop.play()
		for i in range(2):
			var double = body.duplicate()
			double.add_to_group("Balls")
			call_deferred("add_child", double)
	if current_power_up:
		current_power_up.queue_free()
		current_power_up = null
		powerup_in_play = false
		handleStart()
	
func handleStart():
	$"Powerup Timer".start()
	
func unfreeze_paddle(paddle) -> void:
	paddle.is_frozen = false
	
func gameOver():
	if scores[0] == 10:
		Global.winner = "Player Wins"
	else:
		Global.winner = "Computer Wins"
		
	Global.is_gameOver = true
	Global.is_playing = false
	player.queue_free()
	computer.queue_free()
	player = null
	computer = null
	get_tree().call_deferred("change_scene_to_file", "res://scenes/game_over.tscn")
	
