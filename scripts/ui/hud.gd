extends CanvasLayer

@onready var player_hp_bar: ProgressBar = %PlayerHpBar
@onready var player_hp_label: Label = %PlayerHpLabel
@onready var daoqi_bar: ProgressBar = %DaoQiBar
@onready var daoqi_label: Label = %DaoQiLabel
@onready var enemy_posture_bar: ProgressBar = %EnemyPostureBar
@onready var enemy_posture_label: Label = %EnemyPostureLabel
@onready var stagger_hint: Label = %StaggerHint


func _ready() -> void:
	GameEvents.player_health_changed.connect(_on_player_health_changed)
	GameEvents.daoqi_changed.connect(_on_daoqi_changed)
	GameEvents.enemy_posture_changed.connect(_on_enemy_posture_changed)
	GameEvents.enemy_staggered.connect(_on_enemy_staggered)
	stagger_hint.visible = false


func _on_player_health_changed(current: float, maximum: float) -> void:
	player_hp_bar.max_value = maximum
	player_hp_bar.value = current
	player_hp_label.text = "血量 %.0f / %.0f" % [current, maximum]


func _on_daoqi_changed(current: float, maximum: float) -> void:
	daoqi_bar.max_value = maximum
	daoqi_bar.value = current
	daoqi_label.text = "斗气 %.0f / %.0f" % [current, maximum]


func _on_enemy_posture_changed(enemy_id: String, current: float, maximum: float) -> void:
	enemy_posture_bar.max_value = maximum
	enemy_posture_bar.value = current
	enemy_posture_label.text = "敌方架势 %.0f / %.0f" % [current, maximum]


func _on_enemy_staggered(enemy_id: String, is_staggered: bool) -> void:
	stagger_hint.visible = is_staggered
	if is_staggered:
		stagger_hint.text = "破防！按 E 处决"
