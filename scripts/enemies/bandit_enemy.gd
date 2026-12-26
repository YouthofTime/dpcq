extends CharacterBody2D
class_name BanditEnemy

enum EnemyState { IDLE, CHASE, ATTACK, STAGGER, DEAD }

@export var enemy_data: EnemyData
@export var target_path: NodePath

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var health: HealthComponent = $HealthComponent
@onready var posture: PostureComponent = $PostureComponent

var state: EnemyState = EnemyState.IDLE
var _target: PlayerCharacter
var _attack_cooldown_left: float = 0.0
var _stagger_left: float = 0.0


func _ready() -> void:
	if enemy_data == null:
		push_error("EnemyData 未配置。")
		return
	if target_path != NodePath():
		_target = get_node_or_null(target_path) as PlayerCharacter
	health.configure(enemy_data.max_health)
	posture.configure(
		enemy_data.max_posture,
		enemy_data.posture_regen_per_second,
		enemy_data.posture_regen_delay_after_hit
	)
	hurtbox.received_hit.connect(_on_hurtbox_received_hit)
	health.depleted.connect(_on_depleted)
	posture.broken.connect(_on_posture_broken)
	posture.changed.connect(_on_posture_changed)
	hitbox.monitoring = false
	_emit_posture()


func _physics_process(delta: float) -> void:
	if state == EnemyState.DEAD or enemy_data == null:
		return
	if _target == null:
		_target = get_tree().get_first_node_in_group("player") as PlayerCharacter
		posture.tick(delta)
		return
	posture.tick(delta)
	_attack_cooldown_left = maxf(0.0, _attack_cooldown_left - delta)
	if state == EnemyState.STAGGER:
		_stagger_left = maxf(0.0, _stagger_left - delta)
		if _stagger_left <= 0.0:
			_exit_stagger()
		return
	if state == EnemyState.ATTACK:
		return

	var to_target := _target.global_position - global_position
	var distance := to_target.length()
	if distance > enemy_data.attack_range:
		state = EnemyState.CHASE
		velocity = to_target.normalized() * enemy_data.move_speed
		move_and_slide()
		return

	velocity = Vector2.ZERO
	move_and_slide()
	state = EnemyState.IDLE
	if _attack_cooldown_left <= 0.0:
		_start_attack()


func _start_attack() -> void:
	if state == EnemyState.STAGGER or state == EnemyState.DEAD:
		return
	state = EnemyState.ATTACK
	_do_attack_async()


func _do_attack_async() -> void:
	await get_tree().create_timer(enemy_data.attack_windup).timeout
	if state != EnemyState.ATTACK:
		return
	hitbox.begin_swing(self, enemy_data.attack_damage, enemy_data.posture_damage)
	hitbox.monitoring = true
	await get_tree().create_timer(enemy_data.attack_active_time).timeout
	hitbox.end_swing()
	_attack_cooldown_left = enemy_data.attack_cooldown
	if state != EnemyState.DEAD and state != EnemyState.STAGGER:
		state = EnemyState.IDLE


func _on_hurtbox_received_hit(damage: float, posture_damage: float, source: Node, hit_position: Vector2) -> void:
	if state == EnemyState.DEAD:
		return
	health.damage(damage)
	apply_posture_damage(posture_damage, false)
	if source != null and source.is_in_group("player"):
		DaoQiManager.gain(enemy_data.daoqi_gain_on_hit, "light_hit")
	HitStop.request(4, 60.0, 0.06)
	CameraShake.add_impulse(3.0, 0.1)


func apply_posture_damage(amount: float, from_parry: bool = false) -> void:
	posture.damage(amount)
	if from_parry:
		CameraShake.add_impulse(2.6, 0.08)


func _on_posture_broken() -> void:
	if state == EnemyState.DEAD:
		return
	state = EnemyState.STAGGER
	_stagger_left = enemy_data.stagger_duration
	add_to_group("executable_enemies")
	GameEvents.enemy_staggered.emit(enemy_data.enemy_id, true)
	HitStop.request(4, 60.0, 0.04)


func _exit_stagger() -> void:
	if state == EnemyState.DEAD:
		return
	state = EnemyState.IDLE
	remove_from_group("executable_enemies")
	posture.restore_full()
	GameEvents.enemy_staggered.emit(enemy_data.enemy_id, false)


func execute_by_player(player: Node) -> bool:
	if state == EnemyState.DEAD:
		return false
	remove_from_group("executable_enemies")
	DaoQiManager.gain(enemy_data.execution_reward_daoqi, "execution")
	DaoQiManager.trigger_burst(enemy_data.execution_burst_duration, enemy_data.execution_burst_multiplier)
	GameEvents.execution_performed.emit(enemy_data.enemy_id, enemy_data.execution_reward_daoqi)
	health.damage(health.current_health + 9999.0)
	return true


func _on_posture_changed(current: float, maximum: float) -> void:
	_emit_posture(current, maximum)


func _emit_posture(current: float = -1.0, maximum: float = -1.0) -> void:
	if current < 0.0:
		current = posture.current_posture
	if maximum < 0.0:
		maximum = posture.max_posture
	GameEvents.enemy_posture_changed.emit(enemy_data.enemy_id, current, maximum)


func _on_depleted() -> void:
	if state == EnemyState.DEAD:
		return
	state = EnemyState.DEAD
	velocity = Vector2.ZERO
	hitbox.end_swing()
	remove_from_group("executable_enemies")
	GameEvents.enemy_staggered.emit(enemy_data.enemy_id, false)
	queue_free()
