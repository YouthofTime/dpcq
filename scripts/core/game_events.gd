extends Node

signal player_health_changed(current: float, maximum: float)
signal daoqi_changed(current: float, maximum: float)
signal daoqi_gained(amount: float, reason: String)
signal enemy_posture_changed(enemy_id: String, current: float, maximum: float)
signal enemy_staggered(enemy_id: String, is_staggered: bool)
signal execution_performed(enemy_id: String, reward: float)
