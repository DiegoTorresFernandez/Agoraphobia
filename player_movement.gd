extends CharacterBody3D

@export var MOVEMENT_SPEED = 5
@export var GRAVITY_STRENGTH = 5

@onready var player_model = $"Player Model"
@onready var model_look_guide = $"Model Look Guide"
@onready var camera = $"../Camera"

func _process(delta: float) -> void:
	#Get Player Movement Inputs and Camera's orientation
	var input_dir = Input.get_vector("LEFT", "RIGHT", "FORWARD", "BACKWARD")
	var cam_basis = camera.global_transform.basis

	#Find what 'Forward' and 'Right' are from the player's POV
	var forward = cam_basis.z
	var right = cam_basis.x
	#Nullify the Y
	forward.y = 0
	right.y = 0

	#Calculate the according vector
	var input_vector = (right * input_dir.x + forward * input_dir.y)
	
	#Apply velocity (Rigid as of now // use += instead for more realistic movement)
	self.velocity = input_vector.normalized() * MOVEMENT_SPEED
	#Update the playermodel rotation
	player_model.look_at(self.global_position + input_vector)
	
	move_and_slide()
