class_name TestScript extends Node


@export var node : Node3D


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("test"):
		node.play()
	if Input.is_action_just_pressed("test2"):
		node.stop()
