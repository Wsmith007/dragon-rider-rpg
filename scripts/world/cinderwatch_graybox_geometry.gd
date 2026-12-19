extends Node2D
class_name CinderwatchGrayboxGeometry
## Cinderwatch Ridge terrain, landmarks, and collision.


const WALL_T := 22.0
const CLIFF := Color(0.22, 0.20, 0.18, 0.96)
const CLIFF_LIP := Color(0.30, 0.28, 0.24, 0.95)
const WATCH_STONE := Color(0.40, 0.38, 0.34, 1.0)
const SCAVENGER := Color(0.48, 0.38, 0.26, 0.92)
const ROAD := Color("#78644d")
const ROAD_EDGE := Color(0.20, 0.18, 0.14, 0.55)
const SCRUB := Color(0.16, 0.18, 0.12, 0.5)
const GROVE := Color(0.11, 0.20, 0.15, 0.7)
const HOLD_DIRT := Color(0.24, 0.18, 0.12, 0.55)
const VOID := Color(0.04, 0.05, 0.06, 1.0)
const ASH := Color(0.22, 0.16, 0.12, 0.45)

const WORLD_X0 := -1200.0
const WORLD_X1 := 3440.0
const WORLD_Y0 := -760.0
const WORLD_Y1 := 325.0

const ROAD_N := -55.0

# Collapse ravine -- see across; cannot cross; routes around north/south
const RAVINE_X0 := -490.0
const RAVINE_X1 := -370.0
const RAVINE_Y0 := -105.0
const RAVINE_Y1 := 72.0

# Sheltered grove depression (north of ridge)
const GROVE_X0 := -60.0
const GROVE_X1 := 310.0
const GROVE_Y0 := -480.0
const GROVE_Y1 := -95.0
const GROVE_SW0 := 30.0
const GROVE_SW1 := 120.0
const GROVE_SE0 := 200.0
const GROVE_SE1 := 290.0

# Watch knoll -- north of road, tall silhouette readable from approach
const WATCH_X := 130.0
const WATCH_Y := -210.0
const WATCH_W := 56.0
const WATCH_H := 150.0

const BELLCOURT := Vector2(1340, -200)
const CISTERN := Vector2(2525, 118)
const OUTLOOK := Vector2(3240, -205)
const EMBER_STONE := Vector2(55.0, -300.0)

# Soft zone rects for announce only -- NOT drawn as room boxes
const ZONE_LAYOUT: Array[Dictionary] = [
	{"name": "Western Approach", "rect": Rect2(-1180, -90, 300, 180), "kind": "approach"},
	{"name": "Scrub Flank", "rect": Rect2(-880, -80, 240, 160), "kind": "scrub"},
	{"name": "Broken Signal Span", "rect": Rect2(-620, -100, 280, 200), "kind": "span"},
	{"name": "Occupied Road", "rect": Rect2(-340, -70, 260, 160), "kind": "occupied"},
	{"name": "Hearth Grove", "rect": Rect2(GROVE_X0, GROVE_Y0, GROVE_X1 - GROVE_X0, GROVE_Y1 - GROVE_Y0), "kind": "grove"},
	{"name": "Ashroad Watch", "rect": Rect2(40, -100, 280, 180), "kind": "watch"},
	{"name": "Waystation Hold", "rect": Rect2(300, -80, 320, 170), "kind": "hold"},
	{"name": "Old Watch Gate", "rect": Rect2(580, -70, 180, 150), "kind": "gate"},
	{"name": "Bellkeeper’s Rest", "rect": Rect2(1100, -105, 330, 210), "kind": "rest"},
	{"name": "Ash Kilns", "rect": Rect2(1470, -455, 560, 400), "kind": "kilns"},
	{"name": "Rainwater Cistern", "rect": Rect2(2130, -30, 515, 270), "kind": "cistern"},
	{"name": "Last Beacon Steps", "rect": Rect2(2720, -405, 310, 430), "kind": "beacon"},
	{"name": "Ridge Outlook", "rect": Rect2(3090, -395, 220, 355), "kind": "outlook"},
]

var _walls: Array[Rect2] = []
var _scavenger: Array[Rect2] = []
var _void_rects: Array[Rect2] = []


func _ready() -> void:
	_walls = _build_walls()
	_scavenger = _build_scavenger()
	_void_rects = _build_voids()
	for rect in _walls:
		_add_body(rect)
	for rect in _scavenger:
		_add_body(rect)
	for rect in _void_rects:
		_add_body(rect)
	queue_redraw()


func _build_walls() -> Array[Rect2]:
	var w: Array[Rect2] = []
	var t := WALL_T

	# Outer bounds (world envelope)
	w.append(Rect2(WORLD_X0, WORLD_Y0, WORLD_X1 - WORLD_X0, t))
	w.append(Rect2(WORLD_X0, WORLD_Y1 - t, WORLD_X1 - WORLD_X0, t))
	w.append(Rect2(WORLD_X0, WORLD_Y0, t, WORLD_Y1 - WORLD_Y0))
	w.append(Rect2(WORLD_X1 - t, WORLD_Y0, t, WORLD_Y1 - WORLD_Y0))

	# Lower the cliff edge around the span so the ledge has room for both companions.
	w.append(Rect2(WORLD_X0, 95, 590, WORLD_Y1 - 95))
	w.append(Rect2(-610, 132, 320, WORLD_Y1 - 132))
	w.append(Rect2(-290, 95, 1070, WORLD_Y1 - 95))
	w.append(Rect2(780, 85, 800, WORLD_Y1 - 85))

	# Raised ash banks contain the western approach and break up unused flats.
	w.append(Rect2(-1200, -760, 365, 526))
	w.append(Rect2(-835, -760, 445, 466))
	w.append(Rect2(-390, -760, 330, 457))
	w.append(Rect2(-60, -760, 390, 280))
	w.append(Rect2(330, -760, 366, 481))
	w.append(Rect2(696, -760, 364, 452))

	# Scrub banks guide the turn onto the shelf immediately west of the span.
	w.append(Rect2(-910, -160, 220, 44))
	w.append(Rect2(-630, -222, 270, 32))
	w.append(Rect2(-350, -235, 180, 40))

	# Grove depression enclosure
	w.append(Rect2(GROVE_X0, GROVE_Y0, GROVE_X1 - GROVE_X0, t))
	w.append(Rect2(GROVE_X0 - t, GROVE_Y0, t, 270))
	w.append(Rect2(GROVE_X0 - t, -138, t, 43))
	w.append(Rect2(GROVE_X1, GROVE_Y0, t, 250))
	w.append(Rect2(GROVE_X1, -158, t, 63))
	w.append(Rect2(GROVE_X0, GROVE_Y1 - t, GROVE_SW0 - GROVE_X0, t))
	w.append(Rect2(GROVE_SW1, GROVE_Y1 - t, GROVE_SE0 - GROVE_SW1, t))
	w.append(Rect2(GROVE_SE1, GROVE_Y1 - t, GROVE_X1 - GROVE_SE1, t))

	# Watch knoll -- set back from road so silhouette reads without pinching travel
	w.append(Rect2(WATCH_X - 35.0, ROAD_N - 55.0, 150.0, 22.0))
	w.append(Rect2(WATCH_X, WATCH_Y, WATCH_W, WATCH_H))
	w.append(Rect2(WATCH_X - 8.0, WATCH_Y - 14.0, WATCH_W + 28.0, 14.0))

	# North highland continues unevenly toward outlook
	w.append(Rect2(320.0, ROAD_N - t - 40.0, 180.0, t))
	w.append(Rect2(540.0, ROAD_N - t - 22.0, 70.0, t))
	w.append(Rect2(700.0, ROAD_N - t - 50.0, 180.0, t))
	w.append(Rect2(980.0, ROAD_N - t - 60.0, 280.0, t))

	# Old watch gate -- ruined gatehouse (asymmetric), not arena pillars
	w.append(Rect2(610.0, ROAD_N - 10.0, 28.0, 48.0))
	w.append(Rect2(655.0, 15.0, 22.0, 55.0))
	w.append(Rect2(600.0, ROAD_N - 18.0, 80.0, 14.0))

	# Switchbacks past the gate are shaped by three long shoulders of rock.
	w.append(Rect2(1100, -140, 200, 22))
	w.append(Rect2(1060, -760, 410, 468))
	w.append(Rect2(1500, -760, 410, 257))
	w.append(Rect2(1900, -760, 700, 414))
	w.append(Rect2(2600, -760, 840, 290))
	w.append(Rect2(1880, -245, 165, 570))
	w.append(Rect2(2220, -346, 490, 218))
	w.append(Rect2(2380, -128, 290, 61))
	w.append(Rect2(2810, -82, 630, 407))
	w.append(Rect2(2240, 209, 570, 116))
	w.append(Rect2(2045, 245, 205, 80))
	w.append(Rect2(3350, -465, 90, 383))

	# Broken structures shape short local loops.
	w.append(Rect2(1580, -323, 54, 58))
	w.append(Rect2(1710, -423, 61, 70))
	w.append(Rect2(2175, 85, 132, 45))
	w.append(Rect2(2370, 174, 90, 28))
	w.append(Rect2(2900, -274, 85, 67))
	w.append(Rect2(3130, -320, 68, 58))

	return w


func _build_voids() -> Array[Rect2]:
	# Ravine abyss -- blocks walking; drawn as collapse (far road visible beyond)
	return [
		Rect2(RAVINE_X0, RAVINE_Y0, RAVINE_X1 - RAVINE_X0, RAVINE_Y1 - RAVINE_Y0),
	]


func _build_scavenger() -> Array[Rect2]:
	# Crude wood unlike watch stone -- occupation of Hold only
	return [
		Rect2(340.0, -62.0, 14.0, 46.0),
		Rect2(410.0, 43.0, 48.0, 12.0),
		Rect2(500.0, -59.0, 16.0, 40.0),
		Rect2(480.0, 54.0, 30.0, 10.0),
	]


func _add_body(rect: Rect2) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = rect.position + rect.size * 0.5
	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = rect.size
	shape.shape = rect_shape
	body.add_child(shape)
	add_child(body)


func _draw() -> void:
	_draw_terrain_bands()
	_draw_road()
	_draw_grove_floor()
	_draw_detours()
	_draw_ravine()
	_draw_hold_stain()
	_draw_watch_beacon()
	_draw_eastern_landmarks()
	_draw_outlook_haze()

	for rect in _walls:
		var col := CLIFF
		# Watch tower stone reads differently from cliff
		if rect.position.x >= WATCH_X - 1.0 and rect.position.x <= WATCH_X + 1.0 and rect.size.y > 80.0:
			col = WATCH_STONE
		elif rect.size.y <= 16.0 and rect.position.y < ROAD_N:
			col = CLIFF_LIP
		draw_rect(rect, col, true)
		draw_line(rect.position, Vector2(rect.end.x, rect.position.y), col.lightened(0.25), 3, true)
		draw_line(Vector2(rect.position.x, rect.end.y - 2.0), rect.end - Vector2(0, 2), col.darkened(0.30), 4, true)
		if rect.size.y >= 60.0 and rect.size.x >= 32.0:
			var end_x := rect.end.x - 8.0
			for band in range(1, int(rect.size.y / 36.0) + 1):
				var y := rect.position.y + 28.0 * band
				draw_line(Vector2(rect.position.x + 6, y), Vector2(end_x, y + 7), col.lightened(0.10), 2, true)

	for rect in _scavenger:
		draw_rect(rect, SCAVENGER, true)

	_draw_landmarks()
	_draw_structure_details()
	# No zone name plates, no START/END markers, no route polylines


func _draw_terrain_bands() -> void:
	# Layered slopes extend beyond the ridge to give its edge depth.
	draw_rect(Rect2(-2600, -1600, 7300, 2650), Color("#241e29"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-1850, 260), Vector2(-1000, 305), Vector2(-400, 205),
		Vector2(360, 260), Vector2(1030, 140), Vector2(1700, 220),
		Vector2(4600, 110), Vector2(4600, 950), Vector2(-1850, 720),
	]), Color("#363044"))
	draw_rect(Rect2(WORLD_X0, WORLD_Y0, WORLD_X1 - WORLD_X0, WORLD_Y1 - WORLD_Y0), Color("#494438"))
	draw_rect(Rect2(WORLD_X0, WORLD_Y0, WORLD_X1 - WORLD_X0, 290), SCRUB)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2716
	for index in range(1200):
		var point := Vector2(rng.randf_range(WORLD_X0, WORLD_X1), rng.randf_range(WORLD_Y0, WORLD_Y1))
		draw_line(point, point + Vector2(rng.randf_range(3, 14), -2), Color(0.7, 0.62, 0.49, 0.17), 2)


func _draw_road() -> void:
	_draw_trail(PackedVector2Array([
		Vector2(-1180, 31), Vector2(-1010, 12), Vector2(-820, 27),
		Vector2(-675, 4), Vector2(RAVINE_X0, 10),
	]), 76, Color("#78644d"))
	_draw_trail(PackedVector2Array([
		Vector2(RAVINE_X1, 10), Vector2(-220, 33), Vector2(-70, 42),
		Vector2(155, 5), Vector2(360, 6), Vector2(565, -8),
		Vector2(632, 0), Vector2(720, -8), Vector2(990, 15),
		Vector2(1280, 10), Vector2(1470, -55), Vector2(1500, -233),
		Vector2(1535, -393), Vector2(1658, -455), Vector2(1837, -462), Vector2(1860, -314),
		Vector2(1973, -305), Vector2(2108, -292), Vector2(2124, -60),
		Vector2(2300, 15), Vector2(2500, 52), Vector2(2746, 44),
		Vector2(2749, -145), Vector2(2770, -320), Vector2(2868, -387),
		Vector2(3096, -391), Vector2(3275, -355), OUTLOOK,
	]), 72, Color("#78644d"))


func _draw_detours() -> void:
	_draw_trail(PackedVector2Array([
		Vector2(-625, 8), Vector2(-590, -55), Vector2(-539, -151),
		Vector2(-391, -151), Vector2(-240, -155), Vector2(-105, -166),
		Vector2(22, -175), Vector2(65, -242),
	]), 46, Color("#8a7753"))
	_draw_trail(PackedVector2Array([
		Vector2(-240, -155), Vector2(-212, -60), Vector2(-166, 31),
	]), 37, Color("#78694f"))
	_draw_trail(PackedVector2Array([
		Vector2(65, -242), Vector2(107, -282), Vector2(238, -277),
		Vector2(279, -193), Vector2(387, -190), Vector2(549, -187),
		Vector2(706, -185), Vector2(912, -163), Vector2(980, 9),
	]), 36, Color("#6d634a"))
	_draw_trail(PackedVector2Array([
		Vector2(-647, 15), Vector2(-562, 101), Vector2(-361, 102),
		Vector2(-315, 94), Vector2(-256, 40),
	]), 33, Color("#a18a63"))
	for marker in [Vector2(-551, -59), Vector2(-516, -177), Vector2(-558, 82), Vector2(-354, 124)]:
		draw_circle(marker, 8, Color("#302b27"))
		draw_circle(marker + Vector2(-2, -3), 5, Color("#c0a780"))


func _draw_trail(points: PackedVector2Array, width: float, color: Color) -> void:
	draw_polyline(points, color.darkened(0.25), width + 8, true)
	draw_polyline(points, color, width, true)
	for point in points:
		draw_circle(point, width * 0.5, color, true, -1, true)


func _draw_ravine() -> void:
	# Abyss -- readable as collapse, not a hallway wall
	for rect in _void_rects:
		draw_rect(rect, VOID, true)

	# Broken deck stubs reaching into the void from both sides
	draw_rect(Rect2(RAVINE_X0 - 8.0, -8.0, 28.0, 16.0), Color(0.34, 0.30, 0.24, 0.95), true)
	draw_rect(Rect2(RAVINE_X0 - 4.0, 12.0, 18.0, 10.0), Color(0.28, 0.25, 0.20, 0.9), true)
	draw_rect(Rect2(RAVINE_X1 - 20.0, -5.0, 32.0, 14.0), Color(0.34, 0.30, 0.24, 0.95), true)
	draw_rect(Rect2(RAVINE_X1 - 12.0, 18.0, 22.0, 11.0), Color(0.28, 0.25, 0.20, 0.9), true)

	# Fallen beam in the void (historical debris)
	draw_rect(Rect2(RAVINE_X0 + 35.0, 5.0, 55.0, 8.0), Color(0.25, 0.22, 0.18, 0.85), true)

	# Far road clearly continues beyond the collapse
	draw_rect(Rect2(RAVINE_X1 + 4.0, -25.0, 90.0, 70.0), ROAD_EDGE, true)
	draw_rect(Rect2(RAVINE_X1 + 10.0, -15.0, 75.0, 50.0), ROAD, true)



func _draw_grove_floor() -> void:
	draw_rect(Rect2(GROVE_X0, GROVE_Y0, GROVE_X1 - GROVE_X0, GROVE_Y1 - GROVE_Y0), GROVE, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 307
	for index in range(38):
		var point := Vector2(rng.randf_range(-42, 290), rng.randf_range(-463, -330))
		draw_circle(point + Vector2(6, 8), 19, Color(0.06, 0.12, 0.10, 0.6))
		draw_circle(point, rng.randf_range(8, 18), Color("#35493a"))
	# Cold hearth ring
	draw_circle(Vector2(120.0, -280.0), 22.0, Color(0.18, 0.16, 0.12, 0.7))
	draw_circle(Vector2(120.0, -280.0), 10.0, Color(0.12, 0.11, 0.09, 0.8))


func _draw_hold_stain() -> void:
	draw_rect(Rect2(320, -55, 260, 120), HOLD_DIRT, true)


func _draw_watch_beacon() -> void:
	for point in [Vector2(365, -26), Vector2(525, 27)]:
		for index in range(3):
			draw_circle(point + Vector2(index * 5, -14 - index * 11), 8 + index * 2, Color(0.59, 0.52, 0.45, 0.23))
		draw_circle(point, 13, Color("#56362b"))
		draw_circle(point, 5, Color("#ef9c56"))


func _draw_eastern_landmarks() -> void:
	# Abandoned bellcourt, kiln shelves, and a small reservoir beside the road.
	_draw_trail(PackedVector2Array([Vector2(1220, 8), Vector2(1350, -60), BELLCOURT]),
		35, Color("#736747"))
	draw_circle(BELLCOURT, 41, Color("#665743"))
	draw_arc(BELLCOURT, 31, 0, TAU, 28, Color("#bca380"), 4, true)
	draw_circle(BELLCOURT, 10, Color("#a27945"))
	draw_line(Vector2(1308, -218), Vector2(1371, -218), Color("#332825"), 7, true)

	_draw_trail(PackedVector2Array([Vector2(1510, -274), Vector2(1670, -216), Vector2(1800, -263),
		Vector2(1822, -445)]), 35, Color("#745247"))
	_draw_trail(PackedVector2Array([Vector2(2300, 15), Vector2(2340, 105), Vector2(2510, 153),
		Vector2(2640, 132), Vector2(2746, 44)]), 46, Color("#697064"))
	_oval_pool(CISTERN, Vector2(68, 36))
	for index in range(7):
		var x := 2483.0 + index * 12.0
		draw_line(Vector2(x, 110 + sin(index * 2.0) * 12), Vector2(x + 13, 110 + sin(index * 2.0) * 12),
			Color("#78a49e"), 1.5, true)
	for index in range(10):
		var tread := Vector2(2726, -109 - index * 13)
		draw_line(tread, tread + Vector2(53, -3), Color("#ad9680"), 2.5, true)


func _oval_pool(center: Vector2, radii: Vector2) -> void:
	var lip := PackedVector2Array()
	var water := PackedVector2Array()
	for index in range(24):
		var dir := Vector2.from_angle(TAU * index / 24.0)
		lip.append(center + dir * (radii + Vector2(6, 6)))
		water.append(center + dir * radii)
	draw_colored_polygon(lip, Color("#554e48"))
	draw_colored_polygon(water, Color("#365954"))


func _draw_structure_details() -> void:
	for center in [Vector2(1607, -294), Vector2(1740, -385), Vector2(2942, -240)]:
		draw_arc(center, 23, PI, TAU, 16, Color("#a98b72"), 7, true)
		draw_circle(center + Vector2(0, 9), 14, Color("#27202a"))
		draw_circle(center + Vector2(0, 9), 4, Color("#c36941"))
	for center in [Vector2(352, -16), Vector2(461, 59), Vector2(838, -69), Vector2(1353, -159),
			Vector2(2214, 74), Vector2(2683, 119), Vector2(3024, -367)]:
		draw_line(center, center + Vector2(0, -22), Color("#33282a"), 3, true)
		draw_colored_polygon(PackedVector2Array([center + Vector2(0, -22), center + Vector2(17, -19),
			center + Vector2(12, -10), center + Vector2(0, -12)]), Color("#a45d43"))


func _draw_outlook_haze() -> void:
	draw_circle(OUTLOOK, 61, Color(0.82, 0.68, 0.49, 0.24))
	draw_arc(OUTLOOK, 55, -PI * 0.5, PI * 0.5, 20, Color("#ad9471"), 5, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(3440, -15), Vector2(3560, -125), Vector2(3690, -147),
		Vector2(3830, -253), Vector2(4010, -213), Vector2(4300, -85), Vector2(4340, 240),
	]), Color("#5e5266"))
	draw_rect(Rect2(3815, -316, 27, 68), Color("#403646"))
	draw_rect(Rect2(3811, -320, 35, 8), Color("#403646"))
	draw_circle(Vector2(3828, -308), 4, Color("#edb478"))


func _draw_landmarks() -> void:
	# Ashroad Watch -- tall knoll tower, sealed upper ledge
	draw_rect(Rect2(WATCH_X, WATCH_Y, WATCH_W, WATCH_H), WATCH_STONE, true)
	draw_rect(Rect2(WATCH_X + 12.0, WATCH_Y + 30.0, 16.0, 36.0), Color(0.12, 0.11, 0.10, 1.0), true)
	draw_rect(Rect2(WATCH_X - 8.0, WATCH_Y - 14.0, WATCH_W + 28.0, 14.0), Color(0.45, 0.42, 0.36, 1.0), true)
	draw_circle(Vector2(WATCH_X + 14.0, WATCH_Y + 12.0), 5.0, Color(0.25, 0.23, 0.20, 1.0))
	draw_circle(Vector2(WATCH_X + 40.0, WATCH_Y + 18.0), 5.0, Color(0.25, 0.23, 0.20, 1.0))
	draw_string(
		ThemeDB.fallback_font,
		Vector2(WATCH_X - 20.0, WATCH_Y - 28.0),
		"Ashroad Watch",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		Color(0.95, 0.88, 0.68, 0.92)
	)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(WATCH_X + WATCH_W + 6.0, WATCH_Y - 6.0),
		"sealed ledge",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		10,
		Color(0.78, 0.72, 0.52, 0.7)
	)

	# Ember-scar stone
	draw_circle(EMBER_STONE, 15.0, Color(0.55, 0.28, 0.16, 0.95))
	draw_circle(EMBER_STONE, 7.0, Color(0.78, 0.38, 0.18, 0.9))

	# Hold occupation marks
	draw_rect(Rect2(390, -15, 34, 11), Color(0.42, 0.30, 0.20, 0.85), true)
	draw_rect(Rect2(455, 28, 26, 9), Color(0.38, 0.28, 0.18, 0.8), true)


func get_ember_stone_position() -> Vector2:
	return EMBER_STONE


func get_span_wait_position() -> Vector2:
	# Lip of the collapse -- look across the ravine with the rider
	return Vector2(RAVINE_X0 - 35.0, -20.0)

