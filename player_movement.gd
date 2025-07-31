extends CharacterBody3D

@export var MOVEMENT_SPEED = 500
@export var GRAVITY_STRENGTH = 5

@onready var player_model = $"Player Model"

func _process(delta: float) -> void:
	var input = Input.get_vector("LEFT","RIGHT","FORWARD","BACKWARD")
	velocity.x = input.x * MOVEMENT_SPEED * get_process_delta_time()
	velocity.z = input.y * MOVEMENT_SPEED * get_process_delta_time()
	#velocity.y = -GRAVITY_STRENGTH   #<-- Gravity disabled for testing
	
	player_model.look_at(self.global_position + Vector3(input.x,0,input.y))
	move_and_slide()
