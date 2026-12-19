extends "res://scripts/world/playtest_shell.gd"
## Shared playtest shell for the ridge and the Second Watch arrival area.


const GAME_SCENE: PackedScene = preload("res://scenes/world/CinderwatchRidgeGame.tscn")

@export var game_scene: PackedScene = GAME_SCENE


func _ready() -> void:
	super._ready()
	set_developer_reload_enabled(true)
	call_deferred("_wire_when_ready")


func _wire_when_ready() -> void:
	var game := game_scene.instantiate() as Node2D
	get_game_viewport().add_child(game)
	_apply_arrival(game)
	_wire_game_scene(game)


func _apply_arrival(game: Node2D) -> void:
	var arrival: Variant = PlaytestNavigation.take_arrival()
	if arrival is Vector2:
		game.get_node("Entities/Player").position = arrival
		game.get_node("Entities/Dragon").position = arrival + Vector2(-30, 24)


func _wire_game_scene(game_root: Node2D) -> void:
	if game_root == null:
		return

	RelationshipSystem.setup_from_scene(game_root)

	var player := game_root.get_node("Entities/Player") as CharacterBody2D
	var dragon := game_root.get_node("Entities/Dragon") as CharacterBody2D
	var camera := game_root.get_node("Camera2D") as Camera2D
	var dragon_command := player.get_node("DragonCommand")
	var player_hud := game_root.get_node("UI/PlayerHud") as Control
	var bond_debug_ui := get_bond_debug_ui()
	var health_debug := game_root.get_node("UI/HealthDebugControls")
	var enemy_spawn_debug := game_root.get_node("UI/EnemySpawnDebug")
	var enemies_container := game_root.get_node("Entities/Enemies") as Node2D
	var enemy_indicators := game_root.get_node_or_null("UI/EnemyOffscreenIndicators") as Control
	var player_feedback_ui := game_root.get_node_or_null("UI/PlayerFeedbackUI") as Control

	dragon.set_follow_target(player)
	if camera.has_method("set_follow_target"):
		camera.set_follow_target(player)
	set_game_camera(camera)
	dragon_command.command_toggle_requested.connect(dragon.handle_command_toggle)

	if player_hud.has_method("bind"):
		player_hud.bind(game_root)
	if bond_debug_ui != null and bond_debug_ui.has_method("bind_to_dragon"):
		bond_debug_ui.bind_to_dragon(dragon)
	if health_debug.has_method("bind_to_player"):
		health_debug.bind_to_player(player)
	if health_debug.has_method("bind_to_dragon"):
		health_debug.bind_to_dragon(dragon)
	if enemy_spawn_debug.has_method("bind"):
		enemy_spawn_debug.bind(player, enemies_container)
	if enemy_indicators != null and enemy_indicators.has_method("bind_to_player"):
		enemy_indicators.bind_to_player(player)
	if player_feedback_ui != null and player_feedback_ui.has_method("bind"):
		player_feedback_ui.bind(game_root)
	var game_audio := get_node_or_null("/root/GameAudio") as GameAudioService
	if game_audio != null:
		game_audio.bind_game_root(game_root)

	configure_developer_input(build_developer_input_bindings(game_root, game_root))


func reload_gameplay_from_debug() -> void:
	_restart_gameplay()


func _restart_gameplay() -> void:
	var game_audio := get_node_or_null("/root/GameAudio") as GameAudioService
	if game_audio != null:
		game_audio.unbind_game_root()
	for child in get_game_viewport().get_children():
		child.queue_free()
	await get_tree().process_frame
	var game := game_scene.instantiate() as Node2D
	get_game_viewport().add_child(game)
	_wire_game_scene(game)
	print("CINDERWATCH | full reload | Ctrl+Shift+R")
