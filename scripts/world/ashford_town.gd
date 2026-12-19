extends Node2D
## A walkable foothill village with local ambient routines.

const FIR := preload("res://assets/art/ridge_fir.webp")

const HOUSES := [
	Rect2(-389, -196, 113, 73), Rect2(-243, -204, 103, 71),
	Rect2(-105, -191, 110, 66), Rect2(159, -187, 123, 80),
	Rect2(-348, 121, 116, 73), Rect2(-76, 156, 127, 77),
	Rect2(194, 150, 126, 70),
]
const BOUNDS := [
	Rect2(-560, -278, 1105, 28), Rect2(-560, 257, 1105, 28),
	Rect2(-560, -278, 30, 560), Rect2(518, -278, 30, 560),
	Rect2(63, -87, 41, 29),
]
const COLORS := [Color("#a54e38"), Color("#477b78"), Color("#b18551"), Color("#656c9a")]
const PATROLS := [
	[Vector2(-222, 35), Vector2(-161, 38), Vector2(-161, 95), Vector2(-224, 90)],
	[Vector2(-74, -37), Vector2(39, -36), Vector2(77, -23), Vector2(-27, -40)],
	[Vector2(263, 94), Vector2(170, 88), Vector2(171, 37), Vector2(266, 40)],
	[Vector2(79, -113), Vector2(114, -103), Vector2(110, -45), Vector2(58, -44)],
]
var _time := 0.0
var _leaving := false


func _ready() -> void:
	$Entities/Player.position = Vector2(-363, 53)
	$Entities/Dragon.position = Vector2(-406, 76)
	for rect in HOUSES + BOUNDS:
		var body := StaticBody2D.new()
		body.position = rect.get_center()
		var wall := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		wall.shape = shape
		body.add_child(wall)
		add_child(body)
	var exit := Area2D.new()
	exit.position = Vector2(440, 70)
	var collider := CollisionShape2D.new()
	var gate := RectangleShape2D.new()
	gate.size = Vector2(45, 110)
	collider.shape = gate
	exit.collision_layer = 0
	exit.add_child(collider)
	add_child(exit)
	exit.body_entered.connect(_on_gate_entered)
	$UI/PlayerFeedbackUI.announce_area.call_deferred("Ashford")
	$UI/PlayerFeedbackUI.show_toast.call_deferred("The east gate leads to Cinderwatch Ridge.")


func _on_gate_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not _leaving:
		_leaving = true
		_travel.call_deferred()


func _travel() -> void:
	if not PlaytestNavigation.travel(get_tree(), PlaytestNavigation.CINDERWATCH_RIDGE_SCENE, Vector2(-1060, 10)):
		_leaving = false


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-1900, -1150, 3800, 2300), Color("#3e493b"))
	draw_polyline(PackedVector2Array([Vector2(-530, 62), Vector2(-281, 45), Vector2(-91, 33),
		Vector2(76, 42), Vector2(260, 75), Vector2(518, 70)]), Color("#97856a"), 84, true)
	draw_rect(Rect2(-125, -109, 281, 224), Color("#897d6b"))
	for x in range(-120, 158, 18):
		for y in range(-106, 109, 13):
			draw_line(Vector2(x + posmod(y, 10), y), Vector2(x + 12 + posmod(y, 10), y + 1), Color("#a99a80"), 1)
	for tree in [Vector2(-468,-191), Vector2(-435,-205), Vector2(352,-194),
			Vector2(410,-184), Vector2(-445,180), Vector2(380,199)]:
		draw_texture_rect(FIR, Rect2(tree - Vector2(37,63),Vector2(84,84)), false)
	for bench in [Vector2(-116,105),Vector2(110,100),Vector2(296,-62)]:
		draw_rect(Rect2(bench,Vector2(27,6)),Color("#6b4c37"))
		draw_line(bench + Vector2(3,6),bench + Vector2(3,10),Color("#41352f"),2,true)
		draw_line(bench + Vector2(23,6),bench + Vector2(23,10),Color("#41352f"),2,true)
	for index in range(HOUSES.size()):
		_house(HOUSES[index], COLORS[index % COLORS.size()])
	for center in [Vector2(-169, 105), Vector2(179, 105)]:
		draw_rect(Rect2(center - Vector2(30, 11), Vector2(60, 22)), Color("#51392f"))
		for index in range(6):
			draw_rect(Rect2(center + Vector2(-29 + 10 * index, -12), Vector2(9, 18)),
				Color("#d2a477") if index % 2 == 0 else Color("#6f4651"))
		for index in range(4):
			draw_circle(center + Vector2(-18 + index * 12, 14), 4, Color("#a78243"), true)
	draw_circle(Vector2(83, -72), 21, Color("#4f4540"), true)
	draw_circle(Vector2(83, -72), 14, Color("#536f74"), true)
	draw_arc(Vector2(83, -72), 19, 0, TAU, 20, Color("#a99c87"), 3, true)
	draw_rect(Rect2(433, -4, 19, 40), Color("#6a5543"))
	draw_rect(Rect2(433, 106, 19, 40), Color("#6a5543"))
	draw_string(ThemeDB.fallback_font, Vector2(347, 172), "Cinderwatch gate", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f1d1a1"))
	for index in range(PATROLS.size()):
		_villager(index)


func _house(rect: Rect2, tint: Color) -> void:
	draw_rect(Rect2(rect.position + Vector2(5, 10), rect.size), Color(0.12, 0.09, 0.09, 0.57))
	draw_rect(rect, Color("#c0a381"))
	var roof := rect.grow(6.0)
	draw_rect(Rect2(roof.position, Vector2(roof.size.x, roof.size.y - 13)), tint.darkened(0.32))
	draw_colored_polygon(PackedVector2Array([roof.position, Vector2(roof.end.x, roof.position.y),
		Vector2(roof.end.x - 14, roof.get_center().y), Vector2(roof.position.x + 14, roof.get_center().y)]), tint)
	for y in range(int(roof.position.y) + 5, int(roof.end.y) - 13, 7):
		draw_line(Vector2(roof.position.x + 2, y), Vector2(roof.end.x - 2, y), tint.darkened(0.17), 1.0)
	var door := Vector2(rect.get_center().x, rect.end.y)
	draw_rect(Rect2(door - Vector2(9, 18), Vector2(18, 18)), Color("#493629"))
	draw_rect(Rect2(door - Vector2(29, 17), Vector2(9, 8)), Color("#f1aa61"))


func _villager(index: int) -> void:
	var route: Array = PATROLS[index]
	var cycle := fposmod(_time * 0.52 + index * 1.7, float(route.size()))
	var point: Vector2 = route[int(cycle)].lerp(route[(int(cycle) + 1) % route.size()], smoothstep(0.15, 0.84, fmod(cycle, 1)))
	var step := sin(_time * 10.0 + index) * 2.0
	draw_circle(point + Vector2(1, 5), 10, Color(0.18, 0.12, 0.13, 0.37), true)
	for side in [-1, 1]:
		draw_line(point + Vector2(side * 3, 2), point + Vector2(side * 4, 9 + side * step), Color("#49372f"), 4, true)
	draw_colored_polygon(PackedVector2Array([point + Vector2(-7, -4), point + Vector2(7, -4),
		point + Vector2(8, 6), point + Vector2(-8, 6)]), COLORS[index])
	draw_circle(point - Vector2(0, 7), 5.5, Color("#cf9f7e"), true)
	draw_arc(point - Vector2(0, 8), 5.2, PI, TAU, 10, Color("#594033"), 2.5, true)
	if index == 3:
		draw_rect(Rect2(point + Vector2(6, 1), Vector2(6, 7)), Color("#92a5a4"))
	elif index == 0:
		draw_rect(Rect2(point + Vector2(5, 0), Vector2(8, 7)), Color("#b39561"))
