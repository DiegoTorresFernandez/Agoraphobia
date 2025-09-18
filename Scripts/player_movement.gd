extends CharacterBody3D

@export var MOVEMENT_SPEED := 300
@export var CLIMB_SPEED := 100
@export var CLIMB_SENSITIVITY := 500
@export var GRAVITY_STRENGTH := 7
@export var MODEL_ROTATION_SPEED := 1 #Seconds it will take to rotate
@export var MODEL_ROTATION_TOLERANCE = 45 #Measured in degrees
@export var HEALTH_LOSS_COEFFICIENT = 1
@export var HEALTH_GAIN_COEFFICIENT = 2 #this means it will come back twice as fast

@export var MAX_HEALTH = 10 #Measured in seconds

@onready var player_model = $"Player Model"
@onready var camera = $Camera3D

var wish_direction: Vector3
var input_vector: Vector3
var MODEL_ROTATION_TIME := 0.0 #The time the model has been rotating
var CLIMBING := false
var IN_CLIMB_ZONE := false
var IN_SHADOW = true;
var current_health = MAX_HEALTH

func _ready() -> void:
	wish_direction = self.global_position + Vector3.FORWARD * 100
	$SubViewport/ProgressBar.max_value = MAX_HEALTH
	GlobalSignal.connect("updatePlayerClimbZone", update_in_climb_zone)
	GlobalSignal.connect("entered_shadow", entered_shadow)
	GlobalSignal.connect("exited_shadow", exited_shadow)

func entered_shadow():
	IN_SHADOW = true
	
func exited_shadow():
	IN_SHADOW = false

func _process(delta: float) -> void:
	handle_health(delta)
	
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
	input_vector = (right * input_dir.x + forward * input_dir.y)
		
	#Apply velocity (Rigid as of now // use += instead for more realistic movement)
	self.velocity = input_vector.normalized() * MOVEMENT_SPEED * delta
	handle_climb(delta)
	
	#Apply gravity if needed
	if not CLIMBING and not self.is_on_floor():
		self.velocity.y = -GRAVITY_STRENGTH
	
	#Update the playermodel rotation
	update_model_rotation(input_vector)
	
	move_and_slide()

##This function runs every frame. Absolutely disgusting!!!
##Maybe make it check for a change in the player's inputs
##and update rotation from there?
func update_model_rotation(passed_input_vector: Vector3):
	
	MODEL_ROTATION_TIME += get_process_delta_time() * MODEL_ROTATION_SPEED
	
	#if there is an input
	if passed_input_vector.length() > 0:
		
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
		var y_rotation_difference = abs(new_wish_rotation.y - old_wish_rotation.y)
		
		if y_rotation_difference >= deg_to_rad(MODEL_ROTATION_TOLERANCE):
			#update the wish direction and reset the rotation time
			wish_direction = self.global_position + input_vector
			MODEL_ROTATION_TIME = 0

		#find the current and wish rotations of the model
		var current_y_rotation = player_model.rotation.y
		if not player_model.global_position.is_equal_approx(wish_direction):
			player_model.look_at(wish_direction)
		var target_rotation = player_model.rotation.y
		
		##as of right now, the player does not need to be
		##rotated on the X or Z axes, so I am forcing them back to zero.
		player_model.rotation.x = 0
		player_model.rotation.z = 0
		
		#use linear interpolation to transition between the angles
		player_model.rotation.y = lerp_angle(current_y_rotation, target_rotation, MODEL_ROTATION_TIME)
		
		#reset rotation time if it's over 1
		if MODEL_ROTATION_TIME >= 1:
			MODEL_ROTATION_TIME = 0

func update_in_climb_zone(player_is_climbing: bool):
	IN_CLIMB_ZONE = player_is_climbing
	
func handle_climb(delta: float):
	#True if the player is inputting something
	var trying_to_move = input_vector.length() > 0
	
	#I am checking if the player wants to climb by checking if
	#their velocity is less than their max move speed
	#because they should be slowed by friction if running into a climb wall
	var max_move_speed = MOVEMENT_SPEED * delta
	var trying_to_climb = self.velocity.length() <= max_move_speed
	
	if IN_CLIMB_ZONE and trying_to_move and trying_to_climb:
		CLIMBING = true
		self.velocity.y = CLIMB_SPEED * delta
	elif CLIMBING:
		CLIMBING = false

func handle_health(delta: float):
	if IN_SHADOW:
		var health_gained = delta * HEALTH_GAIN_COEFFICIENT
		current_health = clampf(current_health+health_gained,0,MAX_HEALTH)
	else:
		var health_lost = delta * HEALTH_LOSS_COEFFICIENT
		current_health = clampf(current_health-health_lost,0,MAX_HEALTH)
	
	#update health bar
	$SubViewport/ProgressBar.value = current_health
