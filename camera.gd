extends Camera3D

@export var CAM_FOV = 75
@export var MIN_FOV = 15
@export var MAX_FOV = 120


@onready var player = $"../Player"

func _process(delta: float) -> void:
	var player_pos = player.global_position
	var distance_to_player = player_pos.distance_to(self.global_position)
	
	self.look_at(player_pos)
	self.fov = clampf(CAM_FOV - distance_to_player * 5, MIN_FOV, MAX_FOV)
