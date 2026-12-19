extends Node
## Ambient dialogue, intentional NPC talk, livestock, and town audio.

const INTERACT_ACTION := &"interact"
const TALK_RANGE := 52.0
const AMBIENT_RANGE := 78.0
const BUBBLE_SECONDS := 3.5

var _town: Node2D
var _player: CharacterBody2D
var _dragon: CharacterBody2D
var _bubble: Label
var _bubble_timer := 0.0
var _ambient_cooldown := 4.0
var _speaker: Node2D
var _spoken_ids: Dictionary = {}
var _audio_timer := 2.5
var _chickens: Array[Node2D] = []
var _rng := RandomNumberGenerator.new()


func setup(town: Node2D, player: CharacterBody2D, dragon: CharacterBody2D) -> void:
	_town = town
	_player = player
	_dragon = dragon
	_rng.randomize()
	_bubble = Label.new()
	_bubble.visible = false
	_bubble.z_index = 20
	_bubble.add_theme_color_override("font_color", Color("#f4ead4"))
	_bubble.add_theme_color_override("font_outline_color", Color("#2a221c"))
	_bubble.add_theme_constant_override("outline_size", 4)
	town.add_child(_bubble)
	_spawn_livestock()


func _process(delta: float) -> void:
	if _player == null:
		return
	_bubble_timer -= delta
	_ambient_cooldown -= delta
	_audio_timer -= delta
	if _bubble_timer <= 0.0:
		_bubble.visible = false
		_speaker = null
	elif _speaker != null:
		_bubble.global_position = _speaker.global_position + Vector2(-36, -42)
	_try_ambient_dialogue()
	_try_intentional_talk()
	_update_chickens(delta)
	_play_town_audio()


func _try_ambient_dialogue() -> void:
	if _bubble.visible or _ambient_cooldown > 0.0:
		return
	var nearby := _nearest_npc(AMBIENT_RANGE, false)
	if nearby == null:
		return
	var npc_id := String(nearby.get("npc_id"))
	if _spoken_ids.has(npc_id) and float(_spoken_ids[npc_id]) > 0.0:
		return
	if _rng.randf() > 0.012:
		return
	_show_bubble(nearby, nearby.speak_line())
	_spoken_ids[npc_id] = 14.0
	_ambient_cooldown = _rng.randf_range(5.5, 9.0)


func _try_intentional_talk() -> void:
	if not Input.is_action_just_pressed(INTERACT_ACTION):
		return
	if _dragon != null and _dragon.get("survivability") != null and _dragon.survivability.is_knocked_out():
		return
	var npc := _nearest_npc(TALK_RANGE, true)
	if npc == null:
		return
	_show_bubble(npc, npc.speak_line())
	_ambient_cooldown = 3.0


func _nearest_npc(max_range: float, require_facing: bool) -> Node2D:
	var best: Node2D = null
	var best_distance := max_range
	var facing: Vector2 = _player.get_facing_direction()
	for node in _town.get_tree().get_nodes_in_group("town_npc"):
		var npc := node as Node2D
		if npc == null:
			continue
		var offset: Vector2 = npc.global_position - _player.global_position
		var distance := offset.length()
		if distance > best_distance:
			continue
		if require_facing and distance > 8.0 and facing.dot(offset.normalized()) < 0.35:
			continue
		best = npc
		best_distance = distance
	return best


func _show_bubble(npc: Node2D, text: String) -> void:
	_speaker = npc
	_bubble.text = text
	_bubble.visible = true
	_bubble_timer = BUBBLE_SECONDS
	_bubble.global_position = npc.global_position + Vector2(-36, -42)


func _spawn_livestock() -> void:
	for index in range(4):
		var chicken := Node2D.new()
		chicken.position = Vector2(-930 + index * 16, 680 + (index % 2) * 18)
		chicken.set_script(load("res://scripts/town/town_chicken.gd"))
		_town.add_child(chicken)
		_chickens.append(chicken)
	var cow := StaticBody2D.new()
	cow.position = Vector2(624, 700)
	cow.collision_layer = 1
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 16
	shape.shape = circle
	cow.add_child(shape)
	var visual := Node2D.new()
	visual.set_script(load("res://scripts/town/town_cow.gd"))
	cow.add_child(visual)
	_town.add_child(cow)


func _update_chickens(_delta: float) -> void:
	for npc_id in _spoken_ids.keys():
		_spoken_ids[npc_id] = float(_spoken_ids[npc_id]) - get_process_delta_time()


func _play_town_audio() -> void:
	if _audio_timer > 0.0:
		return
	_audio_timer = _rng.randf_range(2.8, 5.4)
	var audio := get_node_or_null("/root/GameAudio") as GameAudioService
	if audio == null:
		return
	var roll := _rng.randf()
	if roll < 0.28:
		audio.play(GameAudioEvent.Event.TOWN_HAMMER, Vector2(-560, -8))
	elif roll < 0.46:
		audio.play(GameAudioEvent.Event.TOWN_FOUNTAIN, AshfordLayout.FOUNTAIN)
	elif roll < 0.68:
		audio.play(GameAudioEvent.Event.TOWN_BIRDS, _player.global_position + Vector2(40, -80))
	elif roll < 0.84:
		audio.play(GameAudioEvent.Event.TOWN_LIVESTOCK, Vector2(-900, 690))
	else:
		audio.play(GameAudioEvent.Event.TOWN_SAW, Vector2(-548, 188))
