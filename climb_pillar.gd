extends Node3D

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.emit_signal("updatePlayerClimbZone", true)


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		GlobalSignal.emit_signal("updatePlayerClimbZone", false)
