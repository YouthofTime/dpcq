extends Resource
class_name EnemyData

@export var enemy_id: String = "outer_disciple_bandit"
@export var display_name: String = "外门流寇"
@export var max_health: float = 120.0
@export var max_posture: float = 80.0
@export var posture_regen_per_second: float = 14.0
@export var posture_regen_delay_after_hit: float = 1.5
@export var move_speed: float = 56.0
@export var attack_range: float = 24.0
@export var attack_damage: float = 12.0
@export var posture_damage: float = 24.0
@export var attack_windup: float = 0.35
@export var attack_active_time: float = 0.08
@export var attack_cooldown: float = 1.0
@export var stagger_duration: float = 2.4
@export var daoqi_gain_on_hit: float = 8.0
@export var execution_reward_daoqi: float = 36.0
@export var execution_burst_duration: float = 5.0
@export var execution_burst_multiplier: float = 1.5
