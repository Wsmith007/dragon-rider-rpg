extends Node2D
## Small arrival area for testing the overworld transition.

const BEACON := Vector2(259, -119)
const WALLS := [
	Rect2(-500, -315, 1020, 42), Rect2(-500, 217, 1020, 42),
	Rect2(-500, -315, 36, 574), Rect2(484, -315, 36, 574),
	Rect2(-384, -194, 208, 57), Rect2(356, 42, 112, 104),
	Rect2(233, -184, 53, 35),
]

var _reached_beacon := false
var _returning := false


func _ready() -> void:
	for wall in WALLS:
		var rock := StaticBody2D.new()
		rock.position = wall.get_center()
		var collider := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = wall.size
		collider.shape = box
		rock.add_child(collider)
		add_child(rock)
	var arrival := Area2D.new()
	var sensor := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 37
	sensor.shape = circle
	arrival.position = BEACON
	arrival.collision_layer = 0
	arrival.collision_mask = 1
	arrival.add_child(sensor)
	add_child(arrival)
	arrival.body_entered.connect(_on_beacon_entered)
	var exit := Area2D.new()
	var exit_shape := CollisionShape2D.new()
	var exit_box := RectangleShape2D.new()
	exit_box.size = Vector2(42, 94)
	exit.position = Vector2(-425, 150)
	exit.collision_layer = 0
	exit_shape.shape = exit_box
	exit.add_child(exit_shape)
	add_child(exit)
	exit.body_entered.connect(_on_ridge_exit)

	$UI/PlayerFeedbackUI.announce_area.call_deferred("Second Watch")
	$UI/PlayerFeedbackUI.show_toast.call_deferred("Follow the lantern path to the watchfire.")


func _on_beacon_entered(body: Node2D) -> void:
	if _reached_beacon or not body.is_in_group("player"):
		return
	_reached_beacon = true
	$UI/PlayerFeedbackUI.show_toast("The watchfire still burns. The road beyond lies quiet.")


func _on_ridge_exit(body: Node2D) -> void:
	if body.is_in_group("player") and not _returning:
		_returning = true
		_return_to_ridge.call_deferred()


func _return_to_ridge() -> void:
	if not PlaytestNavigation.travel(get_tree(), PlaytestNavigation.CINDERWATCH_RIDGE_SCENE, Vector2(3240, -185)):
		_returning = false


func _draw() -> void:
	draw_rect(Rect2(-1750, -1000, 3500, 2000), Color("#242832"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-520, -279), Vector2(310, -350), Vector2(509, -266),
		Vector2(526, 209), Vector2(314, 281), Vector2(-520, 252),
	]), Color("#505047"))
	var path := PackedVector2Array([
		Vector2(-442, 163), Vector2(-286, 99), Vector2(-122, 79),
		Vector2(-13, 12), Vector2(142, -41), BEACON,
	])
	draw_polyline(path, Color("#7b6d55"), 43, true)
	draw_string(ThemeDB.fallback_font, Vector2(-452, 210), "Cinderwatch Ridge", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#e2cda3"))
	for wall in WALLS:
		draw_rect(wall, Color("#36353b"))
		draw_line(wall.position, Vector2(wall.end.x, wall.position.y), Color("#796a5a"), 3, true)
	for point in [Vector2(-298, 85), Vector2(-119, 58), Vector2(79, -40), Vector2(171, -72)]:
		draw_circle(point, 11, Color(0.82, 0.51, 0.25, 0.23), true)
		draw_circle(point, 4, Color("#e4aa63"), true)
	for index in range(16):
		var angle := index * TAU / 16.0
		var stone := BEACON + Vector2.from_angle(angle) * 23
		draw_circle(stone, 5, Color("#817264"), true)
	draw_circle(BEACON, 14, Color("#bc693f"), true)
	draw_circle(BEACON - Vector2(0, 3), 7, Color("#ffd181"), true)
