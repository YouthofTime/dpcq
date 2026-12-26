extends Area2D
class_name Hitbox

@export var base_damage: float = 10.0
@export var base_posture_damage: float = 10.0

var _attacker: Node
var _already_hit: Dictionary = {}


func _ready() -> void:
	monitoring = false
	area_entered.connect(_on_area_entered)


func begin_swing(attacker: Node, damage_override: float = -1.0, posture_override: float = -1.0) -> void:
	_attacker = attacker
	_already_hit.clear()
	if damage_override >= 0.0:
		base_damage = damage_override
	if posture_override >= 0.0:
		base_posture_damage = posture_override
	monitoring = true


func end_swing() -> void:
	monitoring = false
	_already_hit.clear()


func _on_area_entered(area: Area2D) -> void:
	if not area.has_method("receive_hit"):
		return
	var key := area.get_instance_id()
	if _already_hit.has(key):
		return
	_already_hit[key] = true
	area.receive_hit(base_damage, base_posture_damage, _attacker, global_position)
