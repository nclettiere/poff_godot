extends Node3D

@export var target: Node3D
@export var follow_speed: float = 8.0

var initial_offset: Vector3


func _ready() -> void:
	# Preserve the camera's starting distance
	initial_offset = global_position - target.global_position


func _physics_process(delta: float) -> void:
	if target == null:
		return

	var desired_pos = target.global_position + Vector3(0, initial_offset.y, initial_offset.z)
	global_position = global_position.lerp(desired_pos, follow_speed * delta)
