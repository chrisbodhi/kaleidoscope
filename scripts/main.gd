## main.gd
## Entry point. Creates the GraceTracker autoload and loads the space scene.

extends Node

func _ready() -> void:
	# Load the space scene where the game happens
	get_tree().change_scene_to_file("res://scenes/space.tscn")
