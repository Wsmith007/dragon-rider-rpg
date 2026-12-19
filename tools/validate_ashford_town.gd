extends SceneTree
## Headless checks for Ashford town expansion. Not a substitute for visual playtest.


const LAYOUT := preload("res://scripts/town/ashford_layout.gd")
const CATALOG := preload("res://scripts/town/town_npc_catalog.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures: PackedStringArray = PackedStringArray()
	var packed := load("res://scenes/world/AshfordTownGame.tscn") as PackedScene
	if packed == null:
		_finish(["AshfordTownGame.tscn failed to load"])
		return
	var game := packed.instantiate() as Node2D
	root.add_child(game)
	await process_frame
	await process_frame
	await process_frame

	if LAYOUT.building_count() < 25 or LAYOUT.building_count() > 30:
		failures.append("Building count is %d, expected 25-30" % LAYOUT.building_count())

	var residents := get_nodes_in_group("town_npc")
	if residents.size() < 16:
		failures.append("NPC count is %d, expected at least 16" % residents.size())

	var player := game.get_node_or_null("Entities/Player") as CharacterBody2D
	var dragon := game.get_node_or_null("Entities/Dragon") as CharacterBody2D
	if player == null or dragon == null:
		failures.append("Player or dragon missing from town scene")
	else:
		if player.collision_mask & 16 == 0:
			failures.append("Player collision mask does not include NPC layer")
		if dragon.collision_mask & 16 != 0:
			failures.append("Dragon should not be blocked by NPC layer")
		if player.global_position.distance_to(LAYOUT.PLAYER_SPAWN) > 4.0:
			failures.append("Player did not spawn at the home yard")

	var solid_npcs := 0
	for node in residents:
		var npc := node as CharacterBody2D
		if npc != null and npc.collision_layer == 16:
			solid_npcs += 1
	if solid_npcs != residents.size():
		failures.append("Some NPCs are missing solid collision")

	var start_positions: Dictionary = {}
	for node in residents:
		start_positions[node.name] = (node as Node2D).global_position

	for _i in range(180):
		await physics_frame

	var moved := 0
	for node in residents:
		var npc := node as Node2D
		if npc.global_position.distance_to(start_positions[node.name]) > 6.0:
			moved += 1
	if moved < 4:
		failures.append("Too few NPCs moved during the observation window (%d)" % moved)

	var occupations: Dictionary = {}
	for data in CATALOG.residents():
		occupations[String(data["occupation"])] = true
	for needed in ["blacksmith", "carpenter", "leatherworker", "farmer", "guard", "innkeeper", "butcher", "baker"]:
		if not occupations.has(needed):
			failures.append("Missing occupation: %s" % needed)

	if game.get_node_or_null("TownArt") == null:
		failures.append("Town art node missing")
	if game.get_node_or_null("TownLife") == null:
		failures.append("Town life node missing")
	if game.get_node_or_null("TownNav") == null:
		failures.append("Town navigation region missing")
	if game.get_node_or_null("TownFx") == null:
		failures.append("Town effects node missing")
	if game.get_node_or_null("blacksmith") == null:
		failures.append("Y-sorted blacksmith building missing")

	for data in CATALOG.residents():
		for key in [data["home"], data["workplace"]] + data["destinations"]:
			if not LAYOUT.PATHS.has(String(key)):
				failures.append("NPC %s references missing waypoint %s" % [data["id"], key])

	for rect in LAYOUT.collider_rects():
		if rect.has_point(LAYOUT.PLAYER_SPAWN):
			failures.append("Player spawn overlaps a collider")
			break
		if rect.has_point(LAYOUT.RIDGE_RETURN):
			failures.append("Ridge return spawn overlaps a collider")
			break

	print("ASHFORD_VALIDATION buildings=", LAYOUT.building_count(), " npcs=", residents.size(), " moved=", moved)
	_finish(failures)


func _finish(failures: PackedStringArray) -> void:
	if failures.is_empty():
		print("ASHFORD_VALIDATION PASS")
		quit(0)
	else:
		for failure in failures:
			print("ASHFORD_VALIDATION FAIL: ", failure)
		quit(1)
