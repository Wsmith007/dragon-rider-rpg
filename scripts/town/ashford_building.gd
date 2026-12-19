extends Node2D
## One y-sorted Ashford structure with occupation-readable architecture.

const INK := Color("#2a221c")

var building: Dictionary = {}
var _time := 0.0


func setup(data: Dictionary) -> void:
	building = data
	var rect: Rect2 = data["rect"]
	position = Vector2(rect.get_center().x, rect.end.y)
	z_as_relative = true
	set_process(String(data["kind"]) in ["blacksmith", "baker", "inn", "player_home", "farmhouse_a", "watchtower"])


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if building.is_empty():
		return
	var rect: Rect2 = building["rect"]
	var local := Rect2(rect.position - position, rect.size)
	var kind := String(building["kind"])
	_shadow(local)
	_foundation(local)
	_walls(local, building["wall"], kind)
	_roof(local, building["roof"], int(building.get("variant", 0)), kind)
	_openings(local, kind)
	_identity(local, kind)
	if kind == "watchtower":
		_watchtower(local)


func _shadow(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position + Vector2(7, 8), rect.size), Color(0.07, 0.05, 0.04, 0.38))


func _foundation(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position + Vector2(-2, rect.size.y - 8), Vector2(rect.size.x + 4, 10)), Color("#6d675c"))
	draw_rect(Rect2(rect.position + Vector2(-2, rect.size.y - 8), Vector2(rect.size.x + 4, 10)), INK, false, 1.2)


func _walls(rect: Rect2, wall: Color, kind: String) -> void:
	draw_rect(rect, wall)
	draw_rect(rect, INK, false, 1.4)
	if kind in ["blacksmith", "watchtower", "barn"]:
		for y in range(int(rect.position.y) + 8, int(rect.end.y) - 10, 10):
			draw_line(Vector2(rect.position.x + 2, y), Vector2(rect.end.x - 2, y), wall.darkened(0.12), 1.0)
	else:
		draw_line(Vector2(rect.position.x + 8, rect.position.y + 4), Vector2(rect.position.x + 8, rect.end.y - 8), wall.darkened(0.18), 2.0)
		draw_line(Vector2(rect.end.x - 8, rect.position.y + 4), Vector2(rect.end.x - 8, rect.end.y - 8), wall.darkened(0.18), 2.0)
		draw_line(Vector2(rect.position.x + 3, rect.get_center().y), Vector2(rect.end.x - 3, rect.get_center().y), wall.darkened(0.1), 1.4)


func _roof(rect: Rect2, tint: Color, variant: int, kind: String) -> void:
	var roof := rect.grow(6.0)
	if kind == "barn":
		draw_colored_polygon(PackedVector2Array([
			Vector2(roof.position.x, roof.position.y + 10),
			Vector2(roof.get_center().x, roof.position.y - 22),
			Vector2(roof.end.x, roof.position.y + 10),
			Vector2(roof.end.x - 8, roof.position.y + 28),
			Vector2(roof.position.x + 8, roof.position.y + 28),
		]), tint)
	elif variant % 3 == 1:
		draw_colored_polygon(PackedVector2Array([
			roof.position, Vector2(roof.end.x, roof.position.y), Vector2(roof.get_center().x, roof.position.y - 22)
		]), tint)
		draw_rect(Rect2(roof.position, Vector2(roof.size.x, 14)), tint.darkened(0.1))
	else:
		draw_rect(Rect2(roof.position, Vector2(roof.size.x, roof.size.y - 14)), tint.darkened(0.22))
		draw_colored_polygon(PackedVector2Array([
			roof.position + Vector2(-2, 0), Vector2(roof.end.x + 2, roof.position.y),
			Vector2(roof.end.x - 14, roof.position.y + 26), Vector2(roof.position.x + 14, roof.position.y + 26)
		]), tint)
	for y in range(int(roof.position.y) + 4, int(roof.position.y) + 24, 5):
		draw_line(Vector2(roof.position.x + 4, y), Vector2(roof.end.x - 4, y), tint.darkened(0.18), 1.0)
	draw_line(Vector2(roof.position.x, roof.position.y + 1), Vector2(roof.end.x, roof.position.y + 1), INK, 1.3, true)


func _openings(rect: Rect2, kind: String) -> void:
	var door := Vector2(rect.get_center().x, rect.end.y)
	draw_rect(Rect2(door - Vector2(10, 22), Vector2(20, 22)), Color("#493629"))
	draw_rect(Rect2(door - Vector2(10, 22), Vector2(20, 22)), INK, false, 1.2)
	draw_circle(door + Vector2(6, -11), 1.5, Color("#d7b06a"))
	_window(rect.position + Vector2(16, rect.size.y - 40))
	if kind != "watchtower":
		_window(rect.position + Vector2(rect.size.x - 30, rect.size.y - 40))
	if kind in ["inn", "player_home", "general"]:
		_window(rect.position + Vector2(rect.size.x * 0.5 - 7, 18))


func _window(origin: Vector2) -> void:
	draw_rect(Rect2(origin, Vector2(14, 12)), Color("#f1c27a"))
	draw_rect(Rect2(origin, Vector2(14, 12)), INK, false, 1.1)
	draw_line(origin + Vector2(7, 0), origin + Vector2(7, 12), INK, 1.0)
	draw_line(origin + Vector2(0, 6), origin + Vector2(14, 6), INK, 1.0)
	draw_rect(Rect2(origin + Vector2(-2, 12), Vector2(18, 3)), Color("#6a4a32"))


func _identity(rect: Rect2, kind: String) -> void:
	match kind:
		"butcher":
			_sign(rect, Color("#8a2f2a"))
			draw_rect(Rect2(rect.position + Vector2(14, 16), Vector2(16, 26)), Color("#8a2f2a"))
			draw_rect(Rect2(rect.position + Vector2(34, 20), Vector2(12, 20)), Color("#a3443a"))
			_crate(rect.position + Vector2(rect.size.x - 26, rect.size.y + 2))
		"baker":
			_chimney(rect, Vector2(rect.size.x - 26, -20))
			_basket(rect.position + Vector2(16, rect.size.y + 2), Color("#d8b06a"))
			_basket(rect.position + Vector2(36, rect.size.y + 2), Color("#c4924a"))
			draw_circle(rect.position + Vector2(22, 22), 7, Color("#6a4030"))
		"general":
			_sign(rect, Color("#4d6d78"))
			_crate(rect.position + Vector2(10, rect.size.y + 2))
			_sack(rect.position + Vector2(32, rect.size.y + 6))
			_barrel(rect.position + Vector2(rect.size.x - 18, rect.size.y + 6))
		"herbalist":
			for index in range(4):
				draw_line(rect.position + Vector2(16 + index * 18, 6), rect.position + Vector2(16 + index * 18, 26), Color("#6a8a3a"), 2, true)
				draw_circle(rect.position + Vector2(16 + index * 18, 28), 4.2, Color("#4f7a38"))
			draw_rect(Rect2(rect.position + Vector2(rect.size.x - 24, 42), Vector2(8, 14)), Color("#7aa0b0"))
		"tailor":
			draw_rect(Rect2(rect.position + Vector2(12, 18), Vector2(20, 28)), Color("#c9b48a"))
			draw_rect(Rect2(rect.position + Vector2(38, 22), Vector2(16, 24)), Color("#8aa0b8"))
			_sign(rect, Color("#6a4d86"))
		"inn":
			_sign(rect, Color("#d7b06a"))
			_bench(rect.position + Vector2(16, rect.size.y + 6))
			_barrel(rect.position + Vector2(rect.size.x - 18, rect.size.y + 8))
			draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.5 - 10, -28), Vector2(20, 16)), Color("#d7b06a"))
		"produce":
			_basket(rect.position + Vector2(16, rect.size.y + 2), Color("#d07040"))
			_basket(rect.position + Vector2(38, rect.size.y + 2), Color("#6a9a3a"))
			_sack(rect.position + Vector2(62, rect.size.y + 6))
		"blacksmith":
			_chimney(rect, Vector2(rect.size.x - 28, -24))
			var glow := 0.65 + sin(_time * 6.0) * 0.2
			draw_circle(rect.position + Vector2(30, rect.size.y - 16), 11, Color(0.85, 0.38, 0.16, glow))
			draw_rect(Rect2(rect.position + Vector2(50, rect.size.y - 14), Vector2(24, 8)), Color("#6a6e72"))
			draw_rect(Rect2(rect.position + Vector2(78, 20), Vector2(8, 28)), Color("#8a8d92"))
		"carpenter":
			draw_rect(Rect2(rect.position + Vector2(8, rect.size.y + 2), Vector2(44, 8)), Color("#8a6234"))
			draw_rect(Rect2(rect.position + Vector2(58, rect.size.y - 4), Vector2(10, 18)), Color("#c4a06a"))
			draw_rect(Rect2(rect.position + Vector2(rect.size.x - 28, 16), Vector2(18, 8)), Color("#a07840"))
		"leather":
			draw_line(rect.position + Vector2(16, 8), rect.position + Vector2(16, 36), Color("#5a4030"), 2, true)
			draw_rect(Rect2(rect.position + Vector2(20, 12), Vector2(30, 16)), Color("#8a5a38"))
			draw_rect(Rect2(rect.position + Vector2(54, 14), Vector2(22, 14)), Color("#6b4a32"))
		"player_home":
			_chimney(rect, Vector2(rect.size.x - 26, -18))
			draw_circle(rect.position + Vector2(18, 16), 5, Color("#d7c48a"))
			draw_rect(Rect2(rect.position + Vector2(12, rect.size.y + 4), Vector2(22, 8)), Color("#6a8a3a"))
		"barn":
			draw_rect(Rect2(rect.position + Vector2(rect.size.x * 0.5 - 18, rect.size.y - 38), Vector2(36, 38)), Color("#5a3020"))
			draw_line(rect.position + Vector2(rect.size.x * 0.5, rect.size.y - 38), rect.position + Vector2(rect.size.x * 0.5, rect.size.y), INK, 1.4)
		"granary":
			draw_rect(Rect2(rect.position + Vector2(16, 18), Vector2(rect.size.x - 32, 16)), Color("#c4a45a"))
		"farmhouse":
			_chimney(rect, Vector2(rect.size.x - 24, -16))
		"home":
			if int(building.get("variant", 0)) % 2 == 0:
				draw_rect(Rect2(rect.position + Vector2(10, rect.size.y + 3), Vector2(16, 7)), Color("#6a8a3a"))
			else:
				draw_line(rect.position + Vector2(8, 8), rect.position + Vector2(rect.size.x - 8, 8), Color("#d8d0c0"), 1.4)
		_:
			pass


func _watchtower(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position + Vector2(8, -40), Vector2(rect.size.x - 16, 44)), Color("#6e675c"))
	draw_rect(Rect2(rect.position + Vector2(4, -52), Vector2(rect.size.x - 8, 16)), Color("#4a433c"))
	draw_rect(Rect2(rect.position + Vector2(4, -52), Vector2(rect.size.x - 8, 16)), INK, false, 1.2)
	_window(rect.position + Vector2(16, -34))
	_window(rect.position + Vector2(rect.size.x - 32, -34))
	for step in range(7):
		draw_rect(Rect2(rect.position + Vector2(-18, rect.size.y - 10 - step * 10), Vector2(18, 6)), Color("#8a7a62"))
	draw_line(rect.position + Vector2(8, 6), rect.position + Vector2(8, rect.size.y - 6), Color("#5a5048"), 3, true)
	draw_line(rect.position + Vector2(rect.size.x - 8, 6), rect.position + Vector2(rect.size.x - 8, rect.size.y - 6), Color("#5a5048"), 3, true)


func _chimney(rect: Rect2, offset: Vector2) -> void:
	draw_rect(Rect2(rect.position + offset, Vector2(14, 26)), Color("#5a4a40"))
	draw_rect(Rect2(rect.position + offset + Vector2(-2, -3), Vector2(18, 5)), Color("#4a403c"))


func _sign(rect: Rect2, color: Color) -> void:
	draw_line(rect.position + Vector2(rect.size.x - 8, 10), rect.position + Vector2(rect.size.x + 10, 10), Color("#5a4030"), 2, true)
	draw_rect(Rect2(rect.position + Vector2(rect.size.x + 4, 12), Vector2(16, 14)), color)


func _bench(origin: Vector2) -> void:
	draw_rect(Rect2(origin, Vector2(28, 7)), Color("#6b4c37"))
	draw_line(origin + Vector2(3, 7), origin + Vector2(3, 12), Color("#41352f"), 2, true)
	draw_line(origin + Vector2(24, 7), origin + Vector2(24, 12), Color("#41352f"), 2, true)


func _crate(origin: Vector2) -> void:
	draw_rect(Rect2(origin, Vector2(16, 14)), Color("#8a6234"))
	draw_rect(Rect2(origin + Vector2(2, 2), Vector2(12, 10)), Color("#a07840"))


func _barrel(origin: Vector2) -> void:
	draw_circle(origin, 8, Color("#6a4a30"))
	draw_arc(origin, 8, 0, TAU, 12, Color("#c4a06a"), 1.5, true)


func _sack(origin: Vector2) -> void:
	draw_circle(origin, 7, Color("#c2b48a"))
	draw_circle(origin + Vector2(0, -5), 3, Color("#a89870"))


func _basket(origin: Vector2, fill: Color) -> void:
	draw_circle(origin, 7, Color("#8a6234"))
	draw_circle(origin + Vector2(0, -2), 4, fill)
