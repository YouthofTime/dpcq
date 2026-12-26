extends Node

@export var base_max_daoqi: float = 100.0
@export var base_gain_multiplier: float = 1.0

var current_daoqi: float = 0.0
var max_daoqi: float = 100.0
var gain_multiplier: float = 1.0
var _burst_timer: float = 0.0


func _ready() -> void:
	max_daoqi = base_max_daoqi
	gain_multiplier = base_gain_multiplier
	_emit_changed()


func _process(delta: float) -> void:
	if _burst_timer <= 0.0:
		return
	_burst_timer = maxf(0.0, _burst_timer - delta)
	if _burst_timer == 0.0:
		gain_multiplier = base_gain_multiplier


func set_capacity(new_max: float) -> void:
	max_daoqi = maxf(1.0, new_max)
	current_daoqi = clampf(current_daoqi, 0.0, max_daoqi)
	_emit_changed()


func gain(amount: float, reason: String) -> void:
	var final_amount := maxf(0.0, amount) * gain_multiplier
	current_daoqi = clampf(current_daoqi + final_amount, 0.0, max_daoqi)
	GameEvents.daoqi_gained.emit(final_amount, reason)
	_emit_changed()


func consume(amount: float) -> bool:
	if current_daoqi < amount:
		return false
	current_daoqi -= amount
	_emit_changed()
	return true


func trigger_burst(duration: float, multiplier: float) -> void:
	_burst_timer = maxf(_burst_timer, duration)
	gain_multiplier = maxf(base_gain_multiplier, multiplier)


func _emit_changed() -> void:
	GameEvents.daoqi_changed.emit(current_daoqi, max_daoqi)
