extends Node

var _restore_tween: Tween


func request(frames: int = 6, fps: float = 60.0, minimum_scale: float = 0.06) -> void:
	var duration := maxf(0.0, float(frames) / maxf(1.0, fps))
	if duration <= 0.0:
		return
	if _restore_tween and _restore_tween.is_running():
		_restore_tween.kill()
	Engine.time_scale = clampf(minimum_scale, 0.01, 1.0)
	_restore_tween = create_tween()
	_restore_tween.tween_interval(duration)
	_restore_tween.tween_callback(_restore_time_scale)


func _restore_time_scale() -> void:
	Engine.time_scale = 1.0
