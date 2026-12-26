extends Node
class_name PostureComponent

signal changed(current: float, maximum: float)
signal broken

@export var max_posture: float = 100.0
@export var regen_per_second: float = 14.0
@export var regen_delay_after_hit: float = 1.5

var current_posture: float = 100.0
var _regen_delay_timer: float = 0.0
var _already_broken: bool = false


func _ready() -> void:
	current_posture = max_posture
	changed.emit(current_posture, max_posture)


func configure(maximum: float, regen_speed: float, regen_delay: float) -> void:
	max_posture = maxf(1.0, maximum)
	regen_per_second = maxf(0.0, regen_speed)
	regen_delay_after_hit = maxf(0.0, regen_delay)
	current_posture = max_posture
	_already_broken = false
	changed.emit(current_posture, max_posture)


func tick(delta: float) -> void:
	if _already_broken:
		return
	if _regen_delay_timer > 0.0:
		_regen_delay_timer = maxf(0.0, _regen_delay_timer - delta)
		return
	if current_posture >= max_posture:
		return
	current_posture = minf(max_posture, current_posture + regen_per_second * delta)
	changed.emit(current_posture, max_posture)


func damage(amount: float) -> void:
	if amount <= 0.0:
		return
	if _already_broken:
		return
	_regen_delay_timer = regen_delay_after_hit
	current_posture = maxf(0.0, current_posture - amount)
	changed.emit(current_posture, max_posture)
	if current_posture <= 0.0:
		_already_broken = true
		broken.emit()


func restore_full() -> void:
	current_posture = max_posture
	_already_broken = false
	changed.emit(current_posture, max_posture)
