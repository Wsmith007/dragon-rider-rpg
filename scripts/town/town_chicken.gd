extends Node2D
## Simple penned chicken wander.

var _target := Vector2.ZERO
var _rng := RandomNumberGenerator.new()
var _time := 0.0


func _ready() -> void:
	_rng.randomize()
	_pick_target()
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6
	shape.shape = circle
	body.add_child(shape)
	add_child(body)


func _process(delta: float) -> void:
	_time += delta
	position = position.move_toward(_target, 18.0 * delta)
	if position.distance_to(_target) < 2.0:
		_pick_target()
	queue_redraw()


func _pick_target() -> void:
	_target = Vector2(_rng.randf_range(-968, -850), _rng.randf_range(636, 744))


func _draw() -> void:
	var bob := sin(_time * 10.0) * 1.4
	draw_circle(Vector2(1, 3), 5, Color(0.1, 0.08, 0.06, 0.3))
	draw_circle(Vector2(0, bob), 5, Color("#e8dcc0"))
	draw_circle(Vector2(4, -3 + bob), 2.4, Color("#e8dcc0"))
	draw_colored_polygon(PackedVector2Array([Vector2(6, -3 + bob), Vector2(10, -2 + bob), Vector2(6, -1 + bob)]), Color("#d08030"))
