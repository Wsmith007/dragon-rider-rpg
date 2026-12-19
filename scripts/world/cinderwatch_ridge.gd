extends Node2D
## Cinderwatch Ridge area flow, encounters, and exploration moments.


const SPAWN_PLAYER := Vector2(-1050, 10)
const SPAWN_DRAGON := Vector2(-1050, 48)
const HEARTH_GROVE_ZONE := "Hearth Grove"

const CORE_MEMORY_WAIT_SECONDS := 4.5
const STONE_WAIT_SECONDS := 2.8

@onready var _player: CharacterBody2D = $Entities/Player
@onready var _dragon: CharacterBody2D = $Entities/Dragon
@onready var _enemies: Node2D = $Entities/Enemies
@onready var _player_feedback: Control = $UI/PlayerFeedbackUI
@onready var _geometry: CinderwatchGrayboxGeometry = $GrayboxGeometry

var _core_memory_staged := false
var _ember_stone_staged := false
var _outlook_reached := false
var _leaving := false
var _visited_landmarks: Dictionary = {}
var _moment_wait_position := Vector2.ZERO
@onready var _moment_timer: Timer = $DragonMomentTimer


func _ready() -> void:
	_configure_encounters()
	_bind_zone_notifiers()
	_bind_dragon_staging_areas()
	_moment_timer.timeout.connect(_release_dragon_moment)
	call_deferred("_announce_starting_area")


func _configure_encounters() -> void:
	# Scrub Flank -- Scout hunting / ambushing travelers on the abandoned road
	_setup_encounter(
		$Encounters/ScrubAmbush,
		"Scrub Ambush",
		[{"archetype": VerticalSliceArchetypePresets.Archetype.SCOUT, "offset": Vector2(40, -15)}],
	)
	# Occupied Road -- Raider scavenging / occupying the "easy" detour past the span
	_setup_encounter(
		$Encounters/OccupiedRoad,
		"Occupied Road",
		[{"archetype": VerticalSliceArchetypePresets.Archetype.RAIDER, "offset": Vector2(20, -20)}],
	)
	# Waystation Hold -- scavengers living in the hold
	_setup_encounter(
		$Encounters/WaystationHold,
		"Waystation Hold",
		[
			{"archetype": VerticalSliceArchetypePresets.Archetype.RAIDER, "offset": Vector2(-28, -9)},
			{"archetype": VerticalSliceArchetypePresets.Archetype.RAIDER, "offset": Vector2(56, 5)},
		],
	)
	# Old Watch Gate -- Brute guarding the fortified pinch
	_setup_encounter(
		$Encounters/OldWatchGate,
		"Old Watch Gate",
		[{"archetype": VerticalSliceArchetypePresets.Archetype.BRUTE, "offset": Vector2(0, 0)}],
	)

	_setup_encounter(
		$Encounters/AshKilns,
		"Ash Kilns",
		[
			{"archetype": VerticalSliceArchetypePresets.Archetype.SCOUT, "offset": Vector2(29, 24)},
			{"archetype": VerticalSliceArchetypePresets.Archetype.RAIDER, "offset": Vector2(57, -3)},
		],
	)


func _setup_encounter(encounter: VerticalSliceEncounter, encounter_name: String, specs: Array) -> void:
	if encounter == null:
		return
	encounter.bind_enemies_container(_enemies)
	encounter.configure(encounter_name, specs)


func _bind_zone_notifiers() -> void:
	var container := $ZoneNotifiers
	for child in container.get_children():
		child.queue_free()

	for zone in CinderwatchGrayboxGeometry.ZONE_LAYOUT:
		var zone_name: String = zone.get("name", "")
		var rect: Rect2 = zone.get("rect", Rect2())
		var area := Area2D.new()
		area.name = zone_name.replace(" ", "_")
		area.collision_layer = 0
		area.collision_mask = 1
		area.monitorable = false
		area.position = rect.get_center()
		var shape := CollisionShape2D.new()
		var rect_shape := RectangleShape2D.new()
		rect_shape.size = rect.size
		shape.shape = rect_shape
		area.add_child(shape)
		container.add_child(area)
		area.body_entered.connect(_on_zone_entered.bind(zone_name))
		area.body_exited.connect(_on_zone_exited.bind(zone_name))


func _bind_dragon_staging_areas() -> void:
	# Temporary Pass 1 staging only -- not a permanent exploration AI system.
	var staging := $DragonStaging
	for child in staging.get_children():
		child.queue_free()

	_add_staging_trigger(
		staging,
		"CoreMemorySpan",
		Rect2(-620, -181, 260, 300),
		_on_core_memory_span_entered
	)
	_add_staging_trigger(
		staging,
		"EmberScarStone",
		Rect2(10, -310, 70, 70),
		_on_ember_stone_entered
	)
	_add_staging_trigger(
		staging,
		"Bellcourt",
		Rect2(CinderwatchGrayboxGeometry.BELLCOURT - Vector2(34, 34), Vector2(68, 68)),
		_on_landmark_entered.bind("bellcourt", "The bell is cracked. Its rope still bears the old watch’s knot.")
	)
	_add_staging_trigger(
		staging,
		"Cistern",
		Rect2(CinderwatchGrayboxGeometry.CISTERN - Vector2(42, 22), Vector2(84, 44)),
		_on_landmark_entered.bind("cistern", "Rainwater still gathers in the basin beneath the ash.")
	)
	_add_staging_trigger(
		staging,
		"OutlookArrival",
		Rect2(CinderwatchGrayboxGeometry.OUTLOOK - Vector2(40, 39), Vector2(80, 78)),
		_on_outlook_entered
	)

	_add_staging_trigger(staging, "SecondWatchExit",
		Rect2(CinderwatchGrayboxGeometry.EXIT - Vector2(18, 13), Vector2(36, 26)),
		_on_area_exit.bind(PlaytestNavigation.SECOND_WATCH_SCENE, Vector2(-340, 114)))
	_add_staging_trigger(staging, "TownExit", Rect2(-1175, -14, 30, 78),
		_on_area_exit.bind(PlaytestNavigation.TOWN_SCENE, AshfordLayout.RIDGE_RETURN))
	_add_staging_trigger(staging, "HiddenCache", Rect2(-1145, -505, 82, 60), _on_cache_entered)
	_add_staging_trigger(staging, "WatchtowerStair", Rect2(211, -143, 38, 48),
		_on_tower_stair.bind(Vector2(187, -243), "Ashroad Watch · upper landing"))
	_add_staging_trigger(staging, "WatchtowerDescent", Rect2(226, -254, 27, 29),
		_on_tower_stair.bind(Vector2(223, -66), "Ashroad Watch · ridge road"))


func _add_staging_trigger(parent: Node2D, trigger_name: String, rect: Rect2, callback: Callable) -> void:
	var area := Area2D.new()
	area.name = trigger_name
	area.collision_layer = 0
	area.collision_mask = 1
	area.monitorable = false
	area.position = rect.get_center()
	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = rect.size
	shape.shape = rect_shape
	area.add_child(shape)
	parent.add_child(area)
	area.body_entered.connect(func(body: Node2D) -> void: callback.call(body))


func _on_zone_entered(body: Node2D, zone_name: String) -> void:
	if not body.is_in_group("player"):
		return
	_announce_area(zone_name)
	if zone_name == HEARTH_GROVE_ZONE:
		_apply_hearth_grove_rest()


func _on_zone_exited(body: Node2D, zone_name: String) -> void:
	if not body.is_in_group("player"):
		return
	if zone_name == HEARTH_GROVE_ZONE:
		_player.set_combat_safe_zone(false)


func _on_core_memory_span_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if _core_memory_staged:
		return
	_core_memory_staged = true
	_show_moment("The bridge is gone. Follow the survey cairns around the head of the ravine.")
	_stage_dragon_wait(_geometry.get_span_wait_position(), CORE_MEMORY_WAIT_SECONDS)
	print("CINDERWATCH | Core Memory staging | shared observation at ravine")


func _on_ember_stone_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _ember_stone_staged:
		return
	_ember_stone_staged = true
	var stone := _geometry.get_ember_stone_position()
	_stage_dragon_wait(stone + Vector2(28, 10), STONE_WAIT_SECONDS)
	_show_moment("Your dragon studies the ember-scarred stone.")
	print("CINDERWATCH | Ember-scar Stone staging")


func _on_landmark_entered(body: Node2D, landmark: String, detail: String) -> void:
	if not body.is_in_group("player") or _visited_landmarks.has(landmark):
		return
	_visited_landmarks[landmark] = true
	_show_moment(detail)


func _on_outlook_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _outlook_reached:
		return
	_outlook_reached = true
	_stage_dragon_wait(CinderwatchGrayboxGeometry.OUTLOOK + Vector2(28, 13), 4.0)
	_show_moment("Ridge Outlook reached. Enter the lantern arch to follow the watchfire.")
	print("CINDERWATCH | Ridge Outlook reached")


func _on_area_exit(body: Node2D, destination: String, arrival: Vector2) -> void:
	if not body.is_in_group("player") or _leaving:
		return
	_leaving = true
	_travel.call_deferred(destination, arrival)


func _travel(destination: String, arrival: Vector2) -> void:
	if not PlaytestNavigation.travel(get_tree(), destination, arrival):
		_leaving = false
		_show_moment("The path could not be loaded.")


func _on_cache_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or PlaytestNavigation.ridge_cache_claimed:
		return
	PlaytestNavigation.ridge_cache_claimed = true
	_geometry.queue_redraw()
	_show_moment("Cache recovered: the surveyor’s brass compass.")


func _on_tower_stair(body: Node2D, landing: Vector2, label: String) -> void:
	if not body.is_in_group("player"):
		return
	body.set_deferred("global_position", landing)
	_announce_area(label)


func _stage_dragon_wait(position: Vector2, seconds: float) -> void:
	if _dragon.survivability.is_knocked_out():
		return
	var command = _dragon.command_behavior
	if command.has_pending_command():
		return
	# A new landmark may supersede a scripted wait. Respect the rider's wait order.
	if command.is_waiting and (_moment_timer.is_stopped() or command.wait_position != _moment_wait_position):
		return
	_moment_wait_position = position
	command.set_wait(position)
	_moment_timer.start(seconds)


func _release_dragon_moment() -> void:
	var command = _dragon.command_behavior
	if command.is_waiting and command.wait_position == _moment_wait_position:
		command.recall()


func _apply_hearth_grove_rest() -> void:
	_player.set_combat_safe_zone(true)
	var player_health := _player.get_node("Health") as Health
	if player_health != null and player_health.is_alive():
		player_health.restore_full()


func _announce_area(area_name: String) -> void:
	if _player_feedback != null and _player_feedback.has_method("announce_area"):
		_player_feedback.announce_area(area_name)


func _show_moment(text: String) -> void:
	if _player_feedback != null and _player_feedback.has_method("show_toast"):
		_player_feedback.show_toast(text)
	elif _player_feedback != null and _player_feedback.has_method("announce_area"):
		_player_feedback.announce_area(text)


func _announce_starting_area() -> void:
	_announce_area("Western Approach")
	_show_moment("Follow the old signal road to Ridge Outlook.")


func restart_slice() -> void:
	_core_memory_staged = false
	_ember_stone_staged = false
	_outlook_reached = false
	_visited_landmarks.clear()
	_moment_timer.stop()
	_player.global_position = SPAWN_PLAYER
	_player.velocity = Vector2.ZERO
	_dragon.global_position = SPAWN_DRAGON
	_dragon.velocity = Vector2.ZERO
	_dragon.survivability.reset_to_full()
	if _dragon.command_behavior.is_waiting:
		_dragon.command_behavior.recall()

	var player_health: Health = _player.get_node("Health") as Health
	if player_health != null:
		player_health._death_handled = false
		player_health.current_health = player_health.max_health
		player_health.health_changed.emit(player_health.current_health, player_health.max_health)

	_player._is_dead = false
	_player._combat_stagger_remaining = 0.0
	_player.set_combat_safe_zone(false)
	_player.set_physics_process(true)
	_player.reset_attack_move_speed_multiplier()
	_player.velocity = Vector2.ZERO
	var melee := _player.get_node("MeleeAttack")
	if melee != null:
		melee.set_physics_process(true)
	var visual := _player.get_node_or_null("VisualPivot/SpinLayer/Visual") as CanvasItem
	if visual != null:
		visual.modulate = Color.WHITE

	for child in _enemies.get_children():
		child.queue_free()

	for encounter in $Encounters.get_children():
		if encounter is VerticalSliceEncounter:
			(encounter as VerticalSliceEncounter).reset_encounter()

	_announce_starting_area()
	print("CINDERWATCH | restart | Shift+R")
