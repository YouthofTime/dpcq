extends Node
class_name HealthComponent

signal changed(current: float, maximum: float)
signal depleted

@export var max_health: float = 100.0
var current_health: float = 100.0


func _ready() -> void:
	current_health = max_health
	changed.emit(current_health, max_health)


func configure(maximum: float) -> void:
	max_health = maxf(1.0, maximum)
	current_health = max_health
	changed.emit(current_health, max_health)


func damage(amount: float) -> void:
	if amount <= 0.0:
		return
	current_health = maxf(0.0, current_health - amount)
	changed.emit(current_health, max_health)
	if current_health <= 0.0:
		depleted.emit()


func heal(amount: float) -> void:
	if amount <= 0.0:
		return
	current_health = minf(max_health, current_health + amount)
	changed.emit(current_health, max_health)
