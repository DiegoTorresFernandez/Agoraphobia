extends Node3D

# Reference to the pillar's own collision shape
@onready var area := $Area3D
@onready var collision := $Area3D/CollisionShape3D
@onready var sun := $"../../Sun"
@onready var pillar_collision := $"../Mesh/StaticBody3D/CollisionShape3D"

# Fixed anchor positions
const x_position := 0.0
const y_position := 0.75

func _ready() -> void:
	# Match Y-axis rotation to sun
	area.rotation.y = sun.rotation.y

	# Get sun elevation angle and clamp to avoid extreme values
	var sun_angle_degrees = sun.rotation_degrees.x
	
	# Get pillar height from its collision shape
	var pillar_height := get_pillar_height()

	# Use a normalized curve to calculate shadow length
	##Trigonometry! awesome!!
	##since the pillar and the sun make a right triangle, we can use that
	##to calculate the size of the shadow
	##     /|  <--- Interior angle (top corner)
	##    / |
	##   /  |  <---  pillar height
	##  /   |
	## /    |
	##/_____|
	if sun_angle_degrees > 0:
		push_error("Should the sun be pointing up?! This may break things.")
	#the line below assumes the angle is negative 
	#(that the sun is not pointing up!) It shouldn't break, but not recommended
	var interior_angle_radians = deg_to_rad(90-abs(sun_angle_degrees))
	var shadow_length = tan(interior_angle_radians) * pillar_height
	collision.shape.size.z = shadow_length

	# Offset the collision shape so it starts at the base of the pillar
	var z_offset = -0.5 * shadow_length
	collision.transform.origin = Vector3(x_position, y_position, z_offset)


func get_pillar_height() -> float:
	var shape = pillar_collision.shape
	if shape is BoxShape3D:
		return shape.size.y
	elif shape is CapsuleShape3D:
		return shape.height + shape.radius * 2
	elif shape is CylinderShape3D:
		return shape.height
	else:
		push_error("Unsupported shape type for height calculation.")
		return 1.0 # Fallback

func _on_area_3d_body_entered(_body: Node3D) -> void:
	GlobalSignal.emit_signal("entered_shadow")

func _on_area_3d_body_exited(_body: Node3D) -> void:
	GlobalSignal.emit_signal("exited_shadow")
