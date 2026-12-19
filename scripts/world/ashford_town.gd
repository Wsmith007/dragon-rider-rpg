extends Node2D
## Ashford starting town: districts, collision, living residents, and ridge travel.

var _leaving := false
var _life: Node


func _ready() -> void:
	y_sort_enabled = true
	$Entities.y_sort_enabled = true
	$Entities/Player.position = AshfordLayout.PLAYER_SPAWN
	$Entities/Dragon.position = AshfordLayout.DRAGON_SPAWN
	_build_collision()
	_build_navigation()
	_build_art()
	_build_world()
	_spawn_residents()
	_build_gate()
	_life = load("res://scripts/town/town_life.gd").new()
	_life.name = "TownLife"
	add_child(_life)
	_life.setup(self, $Entities/Player, $Entities/Dragon)
	$UI/PlayerFeedbackUI.announce_area.call_deferred("Ashford")
	$UI/PlayerFeedbackUI.show_toast.call_deferred("Your home is southwest. The east gate leads to Cinderwatch Ridge.")


func _build_collision() -> void:
	for rect in AshfordLayout.collider_rects():
		var body := StaticBody2D.new()
		body.position = rect.get_center()
		body.collision_layer = 1
		var wall := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		wall.shape = shape
		body.add_child(wall)
		add_child(body)


func _build_navigation() -> void:
	var nav: NavigationRegion2D = load("res://scripts/town/ashford_nav.gd").new()
	nav.name = "TownNav"
	add_child(nav)
	nav.build()


func _build_art() -> void:
	var art: Node2D = load("res://scripts/town/ashford_art.gd").new()
	art.name = "TownArt"
	art.z_index = -20
	add_child(art)
	move_child(art, 0)


func _build_world() -> void:
	for building in AshfordLayout.BUILDINGS:
		var node: Node2D = load("res://scripts/town/ashford_building.gd").new()
		node.name = String(building["id"])
		add_child(node)
		node.setup(building)
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	for index in range(46):
		var side := index % 4
		var point := Vector2.ZERO
		match side:
			0:
				point = Vector2(rng.randf_range(-1100, 1080), rng.randf_range(-930, -860))
			1:
				point = Vector2(rng.randf_range(-1100, 1080), rng.randf_range(860, 920))
			2:
				point = Vector2(rng.randf_range(-1110, -1040), rng.randf_range(-900, 900))
			_:
				if rng.randf() < 0.5:
					point = Vector2(rng.randf_range(1040, 1100), rng.randf_range(-900, -40))
				else:
					point = Vector2(rng.randf_range(1040, 1100), rng.randf_range(120, 900))
		var tree: Node2D = load("res://scripts/town/ashford_tree.gd").new()
		add_child(tree)
		tree.setup(point, rng.randf_range(70, 118), rng.randf_range(0.82, 1.0))
	var fx: Node2D = load("res://scripts/town/ashford_fx.gd").new()
	fx.name = "TownFx"
	fx.z_index = 8
	add_child(fx)


func _spawn_residents() -> void:
	var folder := Node2D.new()
	folder.name = "Residents"
	folder.y_sort_enabled = true
	$Entities.add_child(folder)
	for data in TownNpcCatalog.residents():
		var npc := CharacterBody2D.new()
		npc.name = String(data["id"])
		npc.set_script(load("res://scripts/town/town_npc.gd"))
		folder.add_child(npc)
		npc.setup(data, $Entities/Player)


func _build_gate() -> void:
	var exit := Area2D.new()
	exit.position = AshfordLayout.EAST_GATE
	var collider := CollisionShape2D.new()
	var gate := RectangleShape2D.new()
	gate.size = Vector2(45, 110)
	collider.shape = gate
	exit.collision_layer = 0
	exit.collision_mask = 1
	exit.add_child(collider)
	add_child(exit)
	exit.body_entered.connect(_on_gate_entered)


func _on_gate_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not _leaving:
		_leaving = true
		_travel.call_deferred()


func _travel() -> void:
	if not PlaytestNavigation.travel(get_tree(), PlaytestNavigation.CINDERWATCH_RIDGE_SCENE, Vector2(-1060, 10)):
		_leaving = false
