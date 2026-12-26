extends Node2D

@onready var player: PlayerCharacter = $Player
@onready var enemy: BanditEnemy = $BanditEnemy


func _ready() -> void:
	_ensure_input_actions()
	if is_instance_valid(enemy) and is_instance_valid(player):
		enemy.target_path = enemy.get_path_to(player)


func _ensure_input_actions() -> void:
	_ensure_action("light_attack", [KEY_J, KEY_Z])
	_ensure_action("block", [KEY_K, KEY_X])
	_ensure_action("execute", [KEY_E])


func _ensure_action(action_name: String, key_list: Array[int]) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var existing_events := InputMap.action_get_events(action_name)
	if not existing_events.is_empty():
		return
	for keycode in key_list:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		InputMap.action_add_event(action_name, event)
