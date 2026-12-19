extends Polygon2D
## Local-space character rigs. Existing actors retain facing, weapon arcs and hit tint.

enum Role { RIDER, DRAGON, ENEMY }

@export var role := Role.RIDER

const INK := Color("#211c23")
const STEEL := Color("#a7a9ad")
const LEATHER := Color("#52362d")
const BRASS := Color("#d7a36a")
const EMBER := Color("#ffbc67")

var _actor: CharacterBody2D
var _phase := 0.0
var _elapsed := 0.0
var _stride := 0.0
var _pose := 0.0
var _fallen := 0.0


func _ready() -> void:
	var ancestor := get_parent()
	while ancestor != null and not ancestor is CharacterBody2D:
		ancestor = ancestor.get_parent()
	_actor = ancestor as CharacterBody2D
	if _actor == null:
		set_process(false)


func _process(delta: float) -> void:
	var speed := _actor.velocity.length()
	_elapsed += delta
	_phase = fmod(_phase + speed * delta * 0.105, TAU)
	_stride = move_toward(_stride, minf(speed / 100.0, 1.0), delta * 8.0)
	var target_pose := 0.0
	var down := false
	match role:
		Role.RIDER:
			down = _actor._is_dead
			target_pose = 1.0 - _actor.get_attack_phase_move_multiplier()
		Role.DRAGON:
			down = _actor.survivability.is_knocked_out()
			target_pose = 1.0 if speed > 290.0 else 0.0
		Role.ENEMY:
			down = _actor.is_dead
			target_pose = 0.7 if _actor._attack_phase != 0 else 0.0
	_pose = move_toward(_pose, target_pose, delta * 7.0)
	_fallen = move_toward(_fallen, 1.0 if down else 0.0, delta * 4.0)
	queue_redraw()


func _draw() -> void:
	if _actor == null:
		return
	draw_set_transform(Vector2(0, 3 * _fallen), _fallen * 1.1, Vector2(1.0, 1.0 - _fallen * 0.16))
	if role == Role.DRAGON:
		_draw_dragon()
	else:
		_draw_humanoid()


func _draw_humanoid() -> void:
	var cloak := Color("#9d473b")
	var armor := Color("#54647a")
	var shoulders := 12.0
	var enemy_kind := -1
	if role == Role.ENEMY:
		enemy_kind = int(_actor.get_meta("slice_archetype", VerticalSliceArchetypePresets.Archetype.RAIDER))
		match enemy_kind:
			VerticalSliceArchetypePresets.Archetype.SCOUT:
				cloak = Color("#61734e")
				armor = Color("#696742")
				shoulders = 9.0
			VerticalSliceArchetypePresets.Archetype.BRUTE:
				cloak = Color("#704330")
				armor = Color("#75605f")
				shoulders = 15.0
			_:
				cloak = Color("#a67437")
				armor = Color("#605765")

	var step := sin(_phase) * 7.0 * _stride
	var breath := sin(_elapsed * 2.4) * 0.8
	var lean := -_pose * 4.0 + breath
	_oval(Vector2(2, 5), Vector2(18, 20), Color(0.06, 0.04, 0.06, 0.42))
	for side in [-1.0, 1.0]:
		var boot := Vector2(side * 6.5, 11.0 + side * step)
		_limb(Vector2(side * 6, 4), boot, LEATHER, 6)
		_limb(boot, boot + Vector2(0, -4), STEEL.darkened(0.35), 4)
	var sweep := sin(_elapsed * 4.0) * (1.5 + _stride * 2.3)
	if role == Role.RIDER:
		_plate([Vector2(-shoulders, -3), Vector2(shoulders, -3), Vector2(shoulders + sweep, 16),
			Vector2(sweep + 4, 21), Vector2(sweep - 2, 16), Vector2(sweep - 11, 20)], cloak)
		draw_polyline(PackedVector2Array([Vector2(-9, 1), Vector2(sweep - 6, 14), Vector2(sweep - 2, 16)]),
			cloak.lightened(0.25), 1.3, true)
	elif enemy_kind == VerticalSliceArchetypePresets.Archetype.SCOUT:
		_plate([Vector2(-8,-5),Vector2(5,-6),Vector2(10,5),Vector2(1,12),Vector2(-10,6)], cloak)
	else:
		_plate([Vector2(-shoulders,-3),Vector2(shoulders,-3),Vector2(shoulders-3,10),
			Vector2(-shoulders+3,10)], LEATHER)
	for side in [-1.0, 1.0]:
		var shoulder := Vector2(side * shoulders, lean - 3)
		var hand := Vector2(side * (shoulders + 1), lean + 5 - side * step * 0.48 - _pose * 3)
		_limb(shoulder, hand, LEATHER, 5)
		_oval(shoulder, Vector2(5.5, 6), INK)
		_oval(shoulder + Vector2(-0.8, -1), Vector2(4.1, 4.6), armor.lightened(0.28))
		draw_line(shoulder + Vector2(-2, -2), shoulder + Vector2(2, -3), BRASS, 1.1, true)
		draw_circle(hand, 2.7, BRASS.darkened(0.32), true)
	_plate([Vector2(-10, lean - 4), Vector2(10, lean - 4), Vector2(8, lean + 7),
		Vector2(0, lean + 10), Vector2(-8, lean + 7)], armor)
	draw_line(Vector2(-7, lean + 6), Vector2(7, lean + 6), LEATHER, 2.5, true)
	draw_rect(Rect2(-1.6, lean + 4.7, 3.2, 2.6), BRASS)
	draw_line(Vector2(-6, lean - 4), Vector2(5, lean + 6), LEATHER.lightened(0.35), 1.9, true)
	var head := Vector2(0, lean - 8)
	if role == Role.RIDER:
		_oval(head, Vector2(7.5, 8.5), INK)
		_oval(head + Vector2(0, -0.5), Vector2(6, 7), cloak.darkened(0.4))
		_plate([head + Vector2(-5, 0), head + Vector2(-3, -6), head + Vector2(3, -6),
			head + Vector2(5, 0), head + Vector2(0, 3)], armor.lightened(0.30))
		draw_line(head + Vector2(-3.6, -2.5), head + Vector2(3.6, -2.5), INK, 2, true)
		draw_line(head + Vector2(0, -6), head + Vector2(0, 0), BRASS, 1, true)
	elif enemy_kind == VerticalSliceArchetypePresets.Archetype.SCOUT:
		_plate([head + Vector2(-8,4),head + Vector2(-5,-7),head + Vector2(1,-10),
			head + Vector2(6,-5),head + Vector2(7,5),head + Vector2(0,8)], Color("#58684a"))
		draw_line(head + Vector2(-4,-3),head + Vector2(4,-3),INK,3,true)
		draw_line(head + Vector2(-4,-1),head + Vector2(4,-1),Color("#a29a68"),1,true)
	elif enemy_kind == VerticalSliceArchetypePresets.Archetype.RAIDER:
		_oval(head,Vector2(6.6,8.1),INK)
		_oval(head + Vector2(0,-2),Vector2(5.4,5.8),Color("#be876b"))
		draw_line(head + Vector2(-5,0),head + Vector2(5,0),Color("#e1b268"),3,true)
		draw_line(head + Vector2(5,0),head + Vector2(9,4),Color("#e1b268"),2,true)
	else:
		_plate([head + Vector2(-9,3),head + Vector2(-8,-7),head + Vector2(8,-7),
			head + Vector2(9,3),head + Vector2(6,7),head + Vector2(-6,7)],Color("#8b7775"))
		for side in [-1.0,1.0]:
			_plate([head + Vector2(side*6,-4),head + Vector2(side*13,-11),
				head + Vector2(side*11,0)],Color("#cfb08c"))
		draw_line(head + Vector2(-6,-3),head + Vector2(6,-3),INK,2.3,true)


func _draw_dragon() -> void:
	var scales := Color("#454453")
	var ridge := Color("#727082")
	var membrane := Color("#9b5649")
	var gait := sin(_phase) * 4.5 * _stride
	var wing_spread := 1.0 + sin(_elapsed * 3.0) * 0.08 + _pose * 0.32 - _fallen * 0.25
	_oval(Vector2(2, 9), Vector2(29, 32), Color(0.05, 0.04, 0.05, 0.40))
	var tail := Vector2(sin(_elapsed * 3.0) * (5.0 + _stride * 4.0), 42)
	_limb(Vector2(0, 12), Vector2(-2, 28), scales, 8)
	_limb(Vector2(-2, 28), tail, scales, 4.6)
	_plate([tail + Vector2(-3, -6), tail + Vector2(5, -4), tail + Vector2(0, 4)], membrane)
	# Ground contact sits behind the shoulder-mounted wings.
	for side in [-1.0, 1.0]:
		for end in [-1.0, 1.0]:
			var foot := Vector2(side * 16, end * 11 + gait * side * end)
			_limb(Vector2(side * 6, end * 8), foot, scales, 5)
			for claw in range(3):
				draw_line(foot + Vector2(side * claw * 1.25, 0),
					foot + Vector2(side * (claw * 1.25 + 1), -3), BRASS, 1, true)
	for side in [-1.0, 1.0]:
		var shoulder := Vector2(side * 5.5, -11)
		var elbow := Vector2(side * 22 * wing_spread, -20 + _pose * 2)
		var tip := Vector2(side * 38 * wing_spread, 3 - _pose * 10)
		var curved_edge := Vector2(side * 24 * wing_spread, 6)
		_plate([shoulder, elbow, tip, curved_edge, Vector2(side * 19, 14),
			Vector2(side * 12, 9), Vector2(side * 8, 18)], membrane.darkened(0.15) if side < 0 else membrane)
		draw_polyline(PackedVector2Array([shoulder, elbow, tip]), ridge, 2.1, true)
		draw_line(elbow, curved_edge, Color("#b97960"), 1.5, true)
		draw_line(elbow, Vector2(side * 12, 9), Color("#b97960"), 1.1, true)
	_oval(Vector2(0, 2), Vector2(11, 19), INK)
	_oval(Vector2(0, 0), Vector2(9.2, 17.2), scales)
	for side in [-1.0, 1.0]:
		_limb(Vector2(side * 3, -9), Vector2(side * 12, -15 + _pose * 2), ridge, 4)
	for index in range(7):
		var back := Vector2(0, -12 + index * 4.5)
		_plate([back + Vector2(0, -4), back + Vector2(3, 2), back + Vector2(-3, 2)], ridge)
	var head := Vector2(0, -21 - _pose * 6 + sin(_elapsed * 2.0))
	_limb(Vector2(0, -8), head, scales, 10)
	for side in [-1.0, 1.0]:
		_plate([head + Vector2(side * 5, 3), head + Vector2(side * 11, 9),
			head + Vector2(side * 7, -2)], BRASS)
	_plate([head + Vector2(-8, 4), head + Vector2(-6, -4), head + Vector2(-3, -11),
		head + Vector2(3, -11), head + Vector2(6, -4), head + Vector2(8, 4)], scales.lightened(0.12))
	for side in [-1.0, 1.0]:
		draw_circle(head + Vector2(side * 4.3, -3), 1.65, EMBER, true)
		draw_circle(head + Vector2(side * 4.3, -3), 0.65, INK, true)
	draw_line(head + Vector2(-2.2, -7), head + Vector2(2.2, -7), INK, 1.5, true)


func _plate(points: Array, fill: Color) -> void:
	var outline := PackedVector2Array(points)
	draw_colored_polygon(outline, fill)
	outline.append(outline[0])
	draw_polyline(outline, INK, 1.35, true)


func _limb(start: Vector2, end: Vector2, fill: Color, width: float) -> void:
	draw_line(start, end, INK, width + 2.0, true)
	draw_circle(end, width * 0.5 + 1.0, INK, true)
	draw_line(start, end, fill, width, true)
	draw_circle(end, width * 0.5, fill, true)


func _oval(center: Vector2, radius: Vector2, fill: Color) -> void:
	var points := PackedVector2Array()
	for index in range(24):
		points.append(center + Vector2.from_angle(index * TAU / 24.0) * radius)
	draw_colored_polygon(points, fill)
