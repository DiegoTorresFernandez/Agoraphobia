extends Node3D

@export var shadow_size_x = 1
@export var shadow_size_y = 1
@export var shadow_size_z = 1

@onready var mesh = $MeshInstance3D
@onready var collision = $Area3D/CollisionShape3D

func _ready() -> void:
	$MeshInstance3D.mesh.size.x = shadow_size_x
	$MeshInstance3D.mesh.size.y = shadow_size_y
	$MeshInstance3D.mesh.size.z = shadow_size_z
	$Area3D/CollisionShape3D.shape.size.x = shadow_size_x
	$Area3D/CollisionShape3D.shape.size.y = shadow_size_y
	$Area3D/CollisionShape3D.shape.size.z = shadow_size_z


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.emit_signal("entered_shadow")


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.emit_signal("exited_shadow")
