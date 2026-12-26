extends Area2D
class_name Hurtbox

signal received_hit(damage: float, posture_damage: float, source: Node, hit_position: Vector2)


func receive_hit(damage: float, posture_damage: float, source: Node, hit_position: Vector2) -> void:
	received_hit.emit(damage, posture_damage, source, hit_position)
