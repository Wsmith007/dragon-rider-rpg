extends Node2D
## Player-scale townsperson rig with occupation clothing, tools, and work motion.

const INK := Color("#211c23")
const SKIN := Color("#d2a484")
const LEATHER := Color("#52362d")

var cloth := Color("#8d4a38")
var accent := Color("#c8ad86")
var hair := Color("#4a3024")
var occupation := "villager"
var activity := "idle"
var working := false
var child := false
var facing := Vector2.DOWN
var stride := 0.0
var time := 0.0
var carrying := false


func configure(data: Dictionary) -> void:
	cloth = data["cloth"]
	accent = data["accent"]
	hair = data["hair"]
	occupation = String(data["occupation"])
	activity = String(data["activity"])
	child = bool(data.get("child", false))
	queue_redraw()


func _draw() -> void:
	var body_scale := 0.72 if child else 1.0
	var flip := -1.0 if facing.x < -0.15 else 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(body_scale * flip, body_scale))
	var step := sin(time * 10.0) * 7.0 * stride
	var breath := sin(time * 2.4) * 0.8
	var work := 0.0
	if working:
		work = sin(time * (14.0 if occupation == "blacksmith" else 10.0))
	var lean := breath + (2.4 if working and occupation == "farmer" else 0.0)
	_oval(Vector2(2, 6), Vector2(17, 19), Color(0.06, 0.04, 0.06, 0.4))
	for side in [-1.0, 1.0]:
		var boot := Vector2(side * 6.2, 12.0 + side * step)
		_limb(Vector2(side * 5.5, 4), boot, LEATHER, 5.4)
	_draw_clothes(lean)
	_draw_arms(lean, step, work)
	_draw_head(lean)
	_draw_tool(work)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_clothes(lean: float) -> void:
	var shoulders := 11.5
	_plate([
		Vector2(-shoulders, lean - 3), Vector2(shoulders, lean - 3),
		Vector2(shoulders - 2, lean + 11), Vector2(0, lean + 13), Vector2(-shoulders + 2, lean + 11)
	], cloth)
	match occupation:
		"blacksmith", "butcher", "leatherworker":
			_plate([Vector2(-8, lean + 1), Vector2(8, lean + 1), Vector2(9, lean + 13), Vector2(-9, lean + 13)], accent.darkened(0.15))
		"baker", "innkeeper":
			_plate([Vector2(-7, lean + 2), Vector2(7, lean + 2), Vector2(8, lean + 12), Vector2(-8, lean + 12)], Color("#efe4cc"))
		"guard":
			_plate([Vector2(-10, lean - 2), Vector2(10, lean - 2), Vector2(9, lean + 8), Vector2(-9, lean + 8)], Color("#6d7380"))
		"farmer":
			draw_line(Vector2(-6, lean + 4), Vector2(6, lean + 4), accent, 2.2, true)
		_:
			draw_rect(Rect2(-7, lean + 3, 14, 3.4), accent)
	draw_line(Vector2(-6, lean + 8), Vector2(6, lean + 8), LEATHER, 2.2, true)


func _draw_arms(lean: float, step: float, work: float) -> void:
	for side in [-1.0, 1.0]:
		var shoulder := Vector2(side * 11.0, lean - 2)
		var hand := Vector2(side * 12.5, lean + 6 - side * step * 0.4)
		if working and side > 0.0:
			hand = Vector2(13.0, lean + 2 + work * 8.0)
		_limb(shoulder, hand, SKIN.darkened(0.08), 4.4)
		_oval(shoulder, Vector2(4.6, 5.0), cloth.darkened(0.1))
		draw_circle(hand, 2.4, SKIN, true)


func _draw_head(lean: float) -> void:
	var head := Vector2(0, lean - 11)
	_oval(head, Vector2(6.6, 7.4), INK)
	_oval(head + Vector2(0, 0.3), Vector2(5.5, 6.2), SKIN)
	match occupation:
		"guard":
			_plate([head + Vector2(-6, -1), head + Vector2(-4, -7), head + Vector2(4, -7), head + Vector2(6, -1)], Color("#6d7380"))
		"baker", "innkeeper":
			_plate([head + Vector2(-6, -2), head + Vector2(-3, -8), head + Vector2(3, -8), head + Vector2(6, -2)], Color("#efe4cc"))
		"farmer":
			draw_arc(head + Vector2(0, -1), 7.2, PI, TAU, 10, Color("#c2a15a"), 3.0, true)
		_:
			draw_arc(head + Vector2(0, -1.2), 5.8, PI, TAU, 10, hair, 3.0, true)
			if occupation == "herbalist" or occupation == "tailor":
				draw_circle(head + Vector2(-4.5, -1), 2.0, hair, true)
	draw_line(head + Vector2(-2.6, -0.6), head + Vector2(-1.2, -0.6), INK, 1.4, true)
	draw_line(head + Vector2(1.2, -0.6), head + Vector2(2.6, -0.6), INK, 1.4, true)


func _draw_tool(work: float) -> void:
	var grip := Vector2(13, 4 + work * 7.0)
	match occupation:
		"blacksmith":
			draw_line(grip, grip + Vector2(2, -12), Color("#6a4a30"), 2.2, true)
			draw_rect(Rect2(grip + Vector2(-2, -16), Vector2(10, 5)), Color("#8a8d92"))
		"carpenter":
			draw_line(grip + Vector2(-2, 2), grip + Vector2(12, -2 + work * 3.0), Color("#c4a06a"), 2.0, true)
			draw_line(grip + Vector2(10, -3), grip + Vector2(14, 1), Color("#8a8d92"), 1.6, true)
		"farmer":
			if carrying:
				draw_circle(Vector2(12, 6), 5.2, Color("#c2b15a"))
				draw_circle(Vector2(12, 4), 3.0, Color("#d8c878"))
			else:
				draw_line(Vector2(12, -2), Vector2(15, 13), Color("#8a6234"), 2.2, true)
				draw_line(Vector2(12, 12), Vector2(18, 14), Color("#8a8d92"), 2.0, true)
		"guard":
			draw_line(Vector2(12, -12), Vector2(12, 16), Color("#8a8d92"), 2.2, true)
			draw_colored_polygon(PackedVector2Array([Vector2(12, -16), Vector2(16, -10), Vector2(8, -10)]), Color("#cfd3d6"))
		"innkeeper":
			draw_line(Vector2(12, 0), Vector2(17, 13), Color("#c4b089"), 2.0, true)
			draw_line(Vector2(14, 12), Vector2(20, 14), Color("#8a7656"), 2.4, true)
		"baker":
			draw_circle(Vector2(13, 7), 4.4, Color("#d8b06a"))
		"butcher":
			draw_rect(Rect2(11, 2, 9, 3), Color("#cfd3d6"))
		"herbalist":
			draw_circle(Vector2(13, 6), 3.4, Color("#6a8a3a"))
		_:
			if carrying:
				_plate([Vector2(10, 2), Vector2(18, 2), Vector2(18, 10), Vector2(10, 10)], Color("#b08958"))


func _plate(points: Array, fill: Color) -> void:
	var outline := PackedVector2Array(points)
	draw_colored_polygon(outline, fill)
	outline.append(outline[0])
	draw_polyline(outline, INK, 1.25, true)


func _limb(start: Vector2, end: Vector2, fill: Color, width: float) -> void:
	draw_line(start, end, INK, width + 1.8, true)
	draw_circle(end, width * 0.5 + 0.8, INK, true)
	draw_line(start, end, fill, width, true)
	draw_circle(end, width * 0.5, fill, true)


func _oval(center: Vector2, radius: Vector2, fill: Color) -> void:
	var points := PackedVector2Array()
	for index in range(20):
		points.append(center + Vector2.from_angle(index * TAU / 20.0) * radius)
	draw_colored_polygon(points, fill)
