extends Node3D


var player : Area3D
var head : BoneAttachment3D
var detection_area : Area3D
var ray : RayCast3D
var animation_player : AnimationPlayer
var look_modifier: LookAtModifier3D
var look_speed : float


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	head = $NexoITCH/char_grp/rig/Skeleton3D/Head
	detection_area = $DetectionArea
	ray = $NexoITCH/char_grp/rig/Skeleton3D/Head/RayCast3D
	animation_player = $NexoITCH/AnimationPlayer
	look_modifier = $NexoITCH/char_grp/rig/Skeleton3D/LookAtModifier3D
	animation_player.play("Idle")
	look_modifier.influence = 0.0
	look_speed = 1.5


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if player and has_line_of_sight(player):
		var cam = player.get_node("../XRCamera3D")
		look_modifier.target_node = look_modifier.get_path_to(cam)
	
		look_modifier.influence = move_toward(look_modifier.influence, 1.0, delta * look_speed)
	else:
		look_modifier.influence = move_toward(look_modifier.influence, 0.0, delta * look_speed)
		
		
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
		print("player OUT")
