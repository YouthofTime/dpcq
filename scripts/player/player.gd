extends CharacterBody2D
class_name PlayerCharacter

enum PlayerState { IDLE, MOVE, ATTACK, BLOCK, EXECUTE, DEAD }

@export var base_move_speed: float = 92.0
@export var block_move_multiplier: float = 0.45
@export var max_health: float = 120.0
@export var perfect_block_window: float = 0.14
@export var block_damage_reduction: float = 0.65
@export var execute_range: float = 28.0
@export var perfect_block_posture_damage: float = 34.0
@export var perfect_block_daoqi_gain: float = 10.0
@export var realm_data: RealmData
@export var weapon_data: WeaponData

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var camera_2d: Camera2D = $Camera2D

var state: PlayerState = PlayerState.IDLE
var current_health: float = 100.0
var _current_move_speed: float = 92.0
var _action_locked: bool = false
var _block_window_timer: float = 0.0
var _block_pressed_last_frame: bool = false


func _ready() -> void:
	add_to_group("player")
	_apply_realm_data()
	current_health = max_health
	hurtbox.received_hit.connect(_on_hurtbox_received_hit)
	CameraShake.register_camera(camera_2d)
	GameEvents.player_health_changed.emit(current_health, max_health)


func _physics_process(delta: float) -> void:
	if state == PlayerState.DEAD:
		return
	_tick_block_window(delta)
	_handle_combat_inputs()
	_handle_movement()
	move_and_slide()


func _apply_realm_data() -> void:
	_current_move_speed = base_move_speed
	if realm_data == null:
		return
	max_health += realm_data.bonus_max_health
	_current_move_speed = base_move_speed * realm_data.move_speed_multiplier
	if realm_data.bonus_max_daoqi > 0.0:
		DaoQiManager.set_capacity(DaoQiManager.max_daoqi + realm_data.bonus_max_daoqi)


func _tick_block_window(delta: float) -> void:
	var is_blocking := Input.is_action_pressed("block")
	if is_blocking and not _block_pressed_last_frame:
		_block_window_timer = perfect_block_window
	if _block_window_timer > 0.0:
		_block_window_timer = maxf(0.0, _block_window_timer - delta)
	_block_pressed_last_frame = is_blocking


func _handle_combat_inputs() -> void:
	if Input.is_action_just_pressed("execute"):
		_try_execute()
	if _action_locked or state == PlayerState.EXECUTE:
		return
	if Input.is_action_just_pressed("light_attack"):
		_start_light_attack()
		return
	if Input.is_action_pressed("block"):
		state = PlayerState.BLOCK
	elif state == PlayerState.BLOCK:
		state = PlayerState.IDLE


func _handle_movement() -> void:
	if _action_locked:
		velocity = Vector2.ZERO
		return
	var input_vector := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var speed := _current_move_speed
	if state == PlayerState.BLOCK:
		speed *= block_move_multiplier
	velocity = input_vector * speed
	if input_vector.length() > 0.01 and state == PlayerState.IDLE:
		state = PlayerState.MOVE
	elif input_vector.length() <= 0.01 and state == PlayerState.MOVE:
		state = PlayerState.IDLE


func _start_light_attack() -> void:
	if _action_locked or weapon_data == null:
		return
	_action_locked = true
	state = PlayerState.ATTACK
	velocity = Vector2.ZERO
	hitbox.begin_swing(self, weapon_data.light_attack_damage, weapon_data.light_attack_posture_damage)
	hitbox.monitoring = false
	_do_light_attack_async()


func _do_light_attack_async() -> void:
	await get_tree().create_timer(weapon_data.light_attack_windup).timeout
	hitbox.monitoring = true
	await get_tree().create_timer(weapon_data.light_attack_active_time).timeout
	hitbox.end_swing()
	await get_tree().create_timer(weapon_data.light_attack_recovery).timeout
	_action_locked = false
	if state != PlayerState.DEAD and state != PlayerState.BLOCK:
		state = PlayerState.IDLE


func _try_execute() -> void:
	if _action_locked:
		return
	var nearest: Node2D
	var nearest_distance := execute_range
	for node in get_tree().get_nodes_in_group("executable_enemies"):
		if not (node is Node2D):
			continue
		var distance := global_position.distance_to(node.global_position)
		if distance <= nearest_distance:
			nearest = node
			nearest_distance = distance
	if nearest == null:
		return
	if nearest.has_method("execute_by_player") and nearest.execute_by_player(self):
		_action_locked = true
		state = PlayerState.EXECUTE
		HitStop.request(9, 60.0, 0.04)
		CameraShake.add_impulse(6.0, 0.18)
		_finish_execute_async()


func _finish_execute_async() -> void:
	await get_tree().create_timer(0.22).timeout
	_action_locked = false
	if state != PlayerState.DEAD:
		state = PlayerState.IDLE


func receive_enemy_strike(damage: float, posture_damage: float, enemy: Node) -> bool:
	if state == PlayerState.DEAD:
		return false
	if state == PlayerState.BLOCK:
		if _block_window_timer > 0.0:
			DaoQiManager.gain(perfect_block_daoqi_gain, "perfect_block")
			if enemy and enemy.has_method("apply_posture_damage"):
				enemy.apply_posture_damage(perfect_block_posture_damage, true)
			HitStop.request(5, 60.0, 0.05)
			CameraShake.add_impulse(4.0, 0.12)
			return false
		var chip_damage := maxf(1.0, damage * (1.0 - block_damage_reduction))
		_apply_damage(chip_damage)
		return true
	_apply_damage(damage)
	return true


func _on_hurtbox_received_hit(damage: float, posture_damage: float, source: Node, hit_position: Vector2) -> void:
	receive_enemy_strike(damage, posture_damage, source)


func _apply_damage(amount: float) -> void:
	current_health = maxf(0.0, current_health - amount)
	GameEvents.player_health_changed.emit(current_health, max_health)
	HitStop.request(3, 60.0, 0.08)
	CameraShake.add_impulse(3.0, 0.08)
	if current_health <= 0.0:
		state = PlayerState.DEAD
		velocity = Vector2.ZERO
