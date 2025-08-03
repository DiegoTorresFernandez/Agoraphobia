extends Node3D

#Higher number --> smaller shadow
#this is being used to divide. No zero!
@export var shadow_length_strength = 2.4

##As of right now, I'm rotating the area 
##because it's rotating at the origin!!!
##Smooth sailing so far!
@onready var area = $Area3D
@onready var collision = $Area3D/CollisionShape3D
@onready var sun = $"../Sun"

#The original X and Y transforms of the collision shape.
#X should pretty much always be 0
const x_position := 0
const y_position := 0.75


func _ready() -> void:
	
	#Match Y rotation to sun
	area.rotation.y = sun.rotation.y
	
	#Match size to shadow length uasing the sun's X rotation
	collision.shape.size.z = int(abs(sun.rotation_degrees.x / shadow_length_strength))
	print("Wish Size: ", int(sun.rotation_degrees.x / shadow_length_strength), " | Actual: ", collision.shape.size.z)
	
	#Adjust newly sized collisionshape to fit the object
	##Dont you dare ask why I'm using the number 3. I don't know.
	var z_position = -0.5 * (collision.shape.size.z - 3)
	collision.transform.origin = Vector3(x_position,y_position,z_position)
	print("Wish Pos: ", -0.5 * (collision.shape.size.z - 3), " | Actual Pos: ", collision.transform)
