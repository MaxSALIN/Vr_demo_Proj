extends Node3D


var player : Area3D
var head : BoneAttachment3D
var detection_area : Area3D
var ray : RayCast3D
var rotation_speed : float
var base_rotation : Vector3


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	head = $NexoITCH/char_grp/rig/Skeleton3D/Head
	detection_area = $DetectionArea
	ray = $NexoITCH/char_grp/rig/Skeleton3D/Head/RayCast3D
	rotation_speed = 0.5
	base_rotation = global_rotation


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not player:
		return
		
	if has_line_of_sight(player):
		head.override_pose = true
		head.look_at(player.get_node("../XRCamera3D").global_position, Vector3.UP, true)
	else:
		head.override_pose = false
		
		
func has_line_of_sight(target: Node3D) -> bool:
	ray.target_position = ray.to_local(target.global_position)
	ray.force_raycast_update()
	
	if ray.is_colliding():
		return ray.get_collider() == target
	return false


func _on_detection_area_area_entered(area: Area3D) -> void:
	if area.is_in_group("player"):
		player = area
		print("player IN")


func _on_detection_area_area_exited(area: Area3D) -> void:
	if area == player:
		player = null
		head.override_pose = false
		print("player OUT")
