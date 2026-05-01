extends Node2D

func _ready() -> void:
	var string = "Game Over\n%s\n\nPress Space For Menu" % Global.winner
	$"PanelContainer/VBoxContainer/GameOver Text".text = string

func _process(_delta: float) -> void:
	if Input.is_action_just_released("ui_accept"):
		get_tree().change_scene_to_file("res://scenes/start_screen.tscn")
