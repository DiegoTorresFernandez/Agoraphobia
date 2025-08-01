extends Camera3D

@export var CAM_FOV = 75
#@export var FOV_EFFECT_STRENGTH = 5
#@export var MIN_FOV = 15
#@export var MAX_FOV = 120


@onready var player = $"../Player"


func _process(_delta: float) -> void:
	var player_position = player.global_position
	var distance_to_player = player_position.distance_to(self.global_position)
	
	#Aim the camera at the player's center of mass
	self.look_at(player_position)
	##FOV EFFECT DISABLED FOR NOW
	#Update the camera's FOV according to the player's distance
	#self.fov = clampf(CAM_FOV - distance_to_player * FOV_EFFECT_STRENGTH, MIN_FOV, MAX_FOV)
