extends CharacterBody2D
## Solid townsperson with occupation routines, navigation, and stuck recovery.

const WALK_SPEED := 78.0
const ARRIVE_DISTANCE := 14.0
const NPC_LAYER := 16
const NPC_MASK := 17

var npc_id := ""
var occupation := "villager"
var home_key := "square"
var workplace_key := "square"
var destinations: Array = []
var lines: PackedStringArray = PackedStringArray()
var activity := "idle"

var _art: Node2D
var _agent: NavigationAgent2D
var _target_key := "square"
var _state := "travel"
var _state_timer := 0.0
var _stuck_timer := 0.0
var _last_position := Vector2.ZERO
var _rng := RandomNumberGenerator.new()
var _player: Node2D
var _update_slot := 0


func setup(data: Dictionary, player: Node2D) -> void:
	npc_id = String(data["id"])
	occupation = String(data["occupation"])
	home_key = String(data["home"])
	workplace_key = String(data["workplace"])
	destinations = data["destinations"]
	activity = String(data["activity"])
	lines = PackedStringArray(data["lines"])
	_player = player
	_rng.seed = hash(npc_id)
	_update_slot = absi(hash(npc_id)) % 4
	collision_layer = NPC_LAYER
	collision_mask = NPC_MASK
	motion_mode = MOTION_MODE_FLOATING
	add_to_group("town_npc")
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 10.0 if bool(data.get("child", false)) else 13.0
	shape.shape = circle
	add_child(shape)
	_agent = NavigationAgent2D.new()
	_agent.path_desired_distance = 8.0
	_agent.target_desired_distance = ARRIVE_DISTANCE
	_agent.radius = 12.0
	_agent.avoidance_enabled = true
	_agent.neighbor_distance = 48.0
	_agent.max_neighbors = 6
	add_child(_agent)
	_art = load("res://scripts/town/town_npc_art.gd").new()
	add_child(_art)
	_art.configure(data)
	global_position = AshfordLayout.PATHS.get(workplace_key, Vector2.ZERO)
	_last_position = global_position
	_begin_work(_rng.randf_range(1.2, 3.4))


func speak_line() -> String:
	if lines.is_empty():
		return "Safe travels."
	return lines[_rng.randi_range(0, lines.size() - 1)]


func _physics_process(delta: float) -> void:
	if _player != null and global_position.distance_to(_player.global_position) > 920.0:
		if Engine.get_physics_frames() % 4 != _update_slot:
			return
		delta *= 4.0
	_state_timer -= delta
	match _state:
		"travel":
			_follow_navigation()
		"work", "idle", "rest":
			velocity = Vector2.ZERO
			move_and_slide()
			if _state_timer <= 0.0:
				_choose_next_destination()
	_update_art(delta)
	_recover_if_stuck(delta)


func _follow_navigation() -> void:
	var goal: Vector2 = AshfordLayout.PATHS.get(_target_key, global_position)
	if global_position.distance_to(goal) <= ARRIVE_DISTANCE or _agent.is_navigation_finished():
		_arrive()
		return
	var next := _agent.get_next_path_position()
	var direction := global_position.direction_to(next)
	if direction.length_squared() < 0.01:
		direction = global_position.direction_to(goal)
	if _player != null:
		var away := global_position - _player.global_position
		if away.length() < 36.0 and away.length() > 0.1:
			direction = (direction + away.normalized() * 0.55).normalized()
	velocity = direction * WALK_SPEED
	move_and_slide()
	if get_slide_collision_count() > 0:
		var slide := get_slide_collision(0).get_normal().orthogonal()
		velocity = (direction + slide * 0.8).normalized() * WALK_SPEED
		move_and_slide()


func _arrive() -> void:
	velocity = Vector2.ZERO
	if occupation == "farmer" or occupation == "merchant":
		_art.carrying = _target_key == "produce" or _art.carrying
	if global_position.distance_to(AshfordLayout.PATHS.get(workplace_key, global_position)) < 28.0:
		_begin_work(_rng.randf_range(3.5, 7.5))
	elif global_position.distance_to(AshfordLayout.PATHS.get(home_key, global_position)) < 28.0:
		_state = "rest"
		_state_timer = _rng.randf_range(2.4, 5.0)
		_art.working = false
	else:
		_state = "idle"
		_state_timer = _rng.randf_range(1.6, 3.8)
		_art.working = false


func _begin_work(duration: float) -> void:
	_state = "work"
	_state_timer = duration
	_art.working = occupation in ["blacksmith", "carpenter", "leatherworker", "butcher", "baker", "farmer", "innkeeper", "tailor"]
	_art.carrying = false


func _choose_next_destination() -> void:
	var next_key := workplace_key
	var roll := _rng.randf()
	if occupation == "guard":
		next_key = destinations[_rng.randi_range(0, destinations.size() - 1)]
	elif occupation == "villager" or occupation == "child":
		next_key = destinations[_rng.randi_range(0, destinations.size() - 1)]
	elif occupation == "farmer" and roll < 0.35:
		next_key = "produce"
		_art.carrying = true
	elif roll < 0.22:
		next_key = home_key
	elif roll < 0.4:
		next_key = "square"
	else:
		next_key = destinations[_rng.randi_range(0, destinations.size() - 1)]
	_set_destination(String(next_key))


func _set_destination(key: String) -> void:
	_target_key = key
	_agent.target_position = AshfordLayout.PATHS.get(key, global_position)
	_state = "travel"


func _recover_if_stuck(delta: float) -> void:
	if _state != "travel":
		_stuck_timer = 0.0
		_last_position = global_position
		return
	if global_position.distance_to(_last_position) < 1.2:
		_stuck_timer += delta
	else:
		_stuck_timer = 0.0
	_last_position = global_position
	if _stuck_timer < 1.1:
		return
	_stuck_timer = 0.0
	global_position += Vector2(_rng.randf_range(-18, 18), _rng.randf_range(-18, 18))
	_agent.target_position = AshfordLayout.PATHS.get(_target_key, global_position)


func _update_art(delta: float) -> void:
	_art.time += delta
	_art.stride = clampf(velocity.length() / WALK_SPEED, 0.0, 1.0)
	if velocity.length() > 8.0:
		_art.facing = velocity.normalized()
	_art.queue_redraw()
