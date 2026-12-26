extends Node

var _target_camera: Camera2D
var _remaining_time: float = 0.0
var _strength: float = 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(_target_camera):
		return
	if _remaining_time <= 0.0:
		_target_camera.offset = Vector2.ZERO
		return
	_remaining_time = maxf(0.0, _remaining_time - delta)
	var noise := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	_target_camera.offset = noise * _strength
	_strength = lerpf(_strength, 0.0, minf(1.0, delta * 10.0))


func register_camera(camera: Camera2D) -> void:
	_target_camera = camera


func add_impulse(strength: float = 5.0, duration: float = 0.12) -> void:
	_strength = maxf(_strength, strength)
	_remaining_time = maxf(_remaining_time, duration)
