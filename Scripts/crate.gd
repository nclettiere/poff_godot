@tool

extends Node3D

@export var with_cloth = false

@onready var cloth_mesh: MeshInstance3D = $Cloth
@onready var crate_mesh: MeshInstance3D = $Crate

func _ready() -> void:
	if with_cloth:
		cloth_mesh.visible = true
	else:
		cloth_mesh.visible = false
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
