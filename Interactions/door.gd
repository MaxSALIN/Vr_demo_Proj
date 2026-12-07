extends Node3D


var opened : bool
var can_trigger_signal : bool


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	opened = false
	can_trigger_signal = true
	print(rotation)
	print(global_rotation)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
func _on_door_knob_clicked() -> void:
	if not can_trigger_signal:
		return
	can_trigger_signal = false
	
	if opened:
		print("CLOSING")
		rotation_degrees.y -= 90.0
	else:
		print("OPENING")
		rotation_degrees.y += 90.0
	opened = not opened
	print(rotation)
	print(global_rotation)
	
	await get_tree().create_timer(0.1).timeout
	can_trigger_signal = true
	
