extends CharacterBody3D

@export var MOVEMENT_SPEED := 5
@export var GRAVITY_STRENGTH := 5
@export var MODEL_ROTATION_SPEED := 1 #Seconds it will take to rotate
@export var MODEL_ROTATION_TOLERANCE = 5 #Measured in degrees

@onready var player_model = $"Player Model"
@onready var camera = $Camera3D

var wish_direction: Vector3
var MODEL_ROTATION_TIME := 0.0 #The time the model has been rotating
var CLIMBING := false
var IN_CLIMB_ZONE := false


func _ready() -> void:
	wish_direction = self.global_position + Vector3.FORWARD * 100


func _process(_delta: float) -> void:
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
	
	if not CLIMBING:
		#Apply velocity (Rigid as of now // use += instead for more realistic movement)
		self.velocity = input_vector.normalized() * MOVEMENT_SPEED
	
	#Update the playermodel rotation
	update_model_rotation(input_vector)
	
	move_and_slide()


func update_model_rotation(input_vector: Vector3):
	MODEL_ROTATION_TIME += get_process_delta_time() * MODEL_ROTATION_SPEED
	
	#if there is an input
	if input_vector.length() > 0:
		
		#store current rotation
		var current_rotation = player_model.rotation
		
		#get new and old wish rotations (in radians)
		if not player_model.global_position.is_equal_approx(wish_direction):
			player_model.look_at(wish_direction)
		var old_wish_rotation = player_model.rotation
		
		var new_target = self.global_position + input_vector
		if not player_model.global_position.is_equal_approx(new_target):
			player_model.look_at(new_target)
		var new_wish_rotation = player_model.rotation
		
		#reset the model's rotation
		player_model.rotation = current_rotation
		
		#find the difference between the angles 
		var difference = abs(new_wish_rotation.y - old_wish_rotation.y)
		if difference >= deg_to_rad(MODEL_ROTATION_TOLERANCE):
			#update the wish direction and reset the rotation time
			wish_direction = self.global_position + input_vector
			MODEL_ROTATION_TIME = 0
	
		#find the current and wish rotations of the model
		var current_y_rotation = player_model.rotation.y
		if not player_model.global_position.is_equal_approx(wish_direction):
			player_model.look_at(wish_direction)
		var target_rotation = player_model.rotation.y
		
		#use linear interpolation to transition between the angles
		player_model.rotation.y = lerp_angle(current_y_rotation, target_rotation, MODEL_ROTATION_TIME)
		
		#reset rotation time if it's over 1
		if MODEL_ROTATION_TIME >= 1:
			MODEL_ROTATION_TIME = 0
