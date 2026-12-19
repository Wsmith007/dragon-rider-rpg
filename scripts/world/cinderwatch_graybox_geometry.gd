extends Node2D
class_name CinderwatchGrayboxGeometry
## Cinderwatch Ridge terrain, landmarks, and collision.


const WaterShader := preload("res://scripts/visual/ridge_water.gdshader")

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
const WORLD_Y0 := -1100.0
const WORLD_Y1 := 620.0

const ROAD_N := -55.0

# Collapse ravine -- see across; cannot cross; routes around north/south
const RAVINE_X0 := -490.0
const RAVINE_X1 := -370.0
const RAVINE_Y1 := WORLD_Y1
const EXIT := Vector2(3235, -112)
const GULLY_WEST := [
	Vector2(-452, -650), Vector2(-517, -581), Vector2(-564, -475),
	Vector2(-548, -349), Vector2(-510, -231), Vector2(-530, -115),
	Vector2(-490, -18), Vector2(-490, 36), Vector2(-545, 138),
	Vector2(-585, 275), Vector2(-659, 458), Vector2(-675, RAVINE_Y1),
]
const GULLY_EAST := [
	Vector2(-433, -650), Vector2(-402, -579), Vector2(-377, -474),
	Vector2(-354, -328), Vector2(-373, -225), Vector2(-351, -113),
	Vector2(-370, -19), Vector2(-370, 37), Vector2(-363, 145),
	Vector2(-348, 255), Vector2(-314, 410), Vector2(-303, RAVINE_Y1),
]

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
var _gully := PackedVector2Array()
var _cliffs: Array[PackedVector2Array] = []


func _ready() -> void:
	_walls = _build_walls()
	_scavenger = _build_scavenger()
	_gully.append_array(PackedVector2Array(GULLY_WEST))
	var east := GULLY_EAST.duplicate()
	east.reverse()
	_gully.append_array(PackedVector2Array(east))
	_add_cliff_collision(_gully)
	for rect in _walls:
		if _is_terrain_mass(rect):
			var cliff := _cliff_outline(rect)
			_cliffs.append(cliff)
			_add_cliff_collision(cliff)
		else:
			_add_body(rect)
	for rect in _scavenger:
		_add_body(rect)
	queue_redraw()

	_install_water()
	_install_foliage()


func _install_foliage() -> void:
	var foliage := preload("res://scripts/visual/ridge_foliage.gd").new()
	foliage.z_as_relative = false
	foliage.z_index = 1
	add_child(foliage)


func _install_water() -> void:
	var basin := PackedVector2Array()
	for index in range(42):
		basin.append(CISTERN + Vector2.from_angle(index * TAU / 42.0) * Vector2(67, 35))
	_add_water(basin)
	var west := PackedVector2Array()
	var east := PackedVector2Array()
	for index in range(GULLY_WEST.size()):
		var left: Vector2 = GULLY_WEST[index]
		var right: Vector2 = GULLY_EAST[index]
		var center := left.lerp(right, 0.53 + sin(index * 1.6) * 0.13)
		var width := minf(left.distance_to(right) * 0.21, 26.0)
		west.append(center - Vector2(width * 0.5, 0))
		east.append(center + Vector2(width * 0.5, 0))
	east.reverse()
	west.append_array(east)
	_add_water(west)


func _add_water(shape: PackedVector2Array) -> void:
	var water := Polygon2D.new()
	water.polygon = shape
	var material := ShaderMaterial.new()
	material.shader = WaterShader
	water.material = material
	add_child(water)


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

	# The ravine cuts through the low road and cliffs. The old survey track
	# climbs around its head through terraces formerly used by bridge crews.
	w.append(Rect2(-1200, -1100, 240, 557))
	w.append(Rect2(-1200, -543, 41, 265))
	w.append(Rect2(-1056, -543, 96, 266))
	w.append(Rect2(-261, -94, 24, 194))
	w.append(Rect2(-367, -105, 123, 22))
	w.append(Rect2(-365, 89, 128, 23))
	w.append(Rect2(-960, -1100, 125, 690))
	w.append(Rect2(-835, -1100, 445, 281))
	w.append(Rect2(-390, -1100, 455, 271))
	w.append(Rect2(65, -1100, 265, 620))
	w.append(Rect2(330, -1100, 366, 821))
	w.append(Rect2(696, -1100, 364, 792))
	w.append(Rect2(-925, -204, 198, 55))
	w.append(Rect2(-785, -446, 110, 42))
	w.append(Rect2(-820, -637, 86, 102))
	w.append(Rect2(-360, -580, 98, 44))
	w.append(Rect2(-203, -430, 71, 48))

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
	w.append(Rect2(WATCH_X - 35.0, ROAD_N - 55.0, 107.0, 22.0))
	w.append(Rect2(WATCH_X, WATCH_Y, WATCH_W, WATCH_H))
	w.append(Rect2(WATCH_X - 8.0, WATCH_Y - 14.0, WATCH_W + 28.0, 14.0))

	# North highland continues unevenly toward outlook
	w.append(Rect2(318, -143, 46, 39))
	w.append(Rect2(496, -142, 72, 38))
	w.append(Rect2(540.0, ROAD_N - t - 22.0, 70.0, t))
	w.append(Rect2(700.0, ROAD_N - t - 50.0, 180.0, t))
	w.append(Rect2(980.0, ROAD_N - t - 60.0, 280.0, t))

	# Old watch gate -- ruined gatehouse (asymmetric), not arena pillars
	w.append(Rect2(610.0, ROAD_N - 10.0, 28.0, 48.0))
	w.append(Rect2(655.0, 15.0, 22.0, 55.0))
	w.append(Rect2(600.0, ROAD_N - 18.0, 80.0, 14.0))

	# Switchbacks past the gate are shaped by three long shoulders of rock.
	w.append(Rect2(1100, -140, 200, 22))
	w.append(Rect2(1060, -1100, 410, 808))
	w.append(Rect2(1500, -1100, 410, 597))
	w.append(Rect2(1900, -1100, 700, 754))
	w.append(Rect2(2600, -1100, 840, 630))
	w.append(Rect2(1880, -245, 165, 865))
	w.append(Rect2(2220, -346, 490, 218))
	w.append(Rect2(2380, -128, 290, 61))
	w.append(Rect2(2810, -82, 630, 702))
	w.append(Rect2(2210, 254, 163, 106))
	w.append(Rect2(2530, 218, 147, 92))
	w.append(Rect2(2460, 504, 345, 116))
	w.append(Rect2(2045, 488, 350, 132))
	w.append(Rect2(3350, -465, 90, 383))

	# Broken structures shape short local loops.
	w.append(Rect2(1580, -323, 54, 58))
	w.append(Rect2(1710, -423, 61, 70))
	w.append(Rect2(2175, 85, 132, 45))
	w.append(Rect2(2370, 174, 90, 28))
	w.append(Rect2(2900, -274, 85, 67))
	w.append(Rect2(3130, -320, 68, 58))

	return w


func _is_terrain_mass(rect: Rect2) -> bool:
	return rect.size.x >= 85.0 and rect.size.y >= 48.0


func _cliff_outline(rect: Rect2) -> PackedVector2Array:
	var corners := PackedVector2Array([
		rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
		Vector2(rect.position.x, rect.end.y),
	])
	var outline := PackedVector2Array()
	var limit := minf(24.0, minf(rect.size.x, rect.size.y) * 0.14)
	for edge in range(4):
		var start := corners[edge]
		var end := corners[(edge + 1) % 4]
		var direction := (end - start).normalized()
		var inward := direction.orthogonal() * -1.0
		var edge_length := start.distance_to(end)
		var segments := maxi(2, ceili(edge_length / 95.0))
		outline.append(start + direction * limit)
		for index in range(1, segments):
			var distance := edge_length * index / segments
			var inset := limit * (0.5 + 0.5 * sin(start.x * 0.1 + edge * 2.1 + index * 1.61))
			outline.append(start + direction * distance + inward * inset)
		outline.append(end - direction * limit)
	return outline


func _add_cliff_collision(points: PackedVector2Array) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionPolygon2D.new()
	shape.polygon = points
	body.add_child(shape)
	add_child(body)


func _build_scavenger() -> Array[Rect2]:
	# Crude wood unlike watch stone -- occupation of Hold only
	return [
		Rect2(334, -65, 14, 28),
		Rect2(382, 74, 35, 10),
		Rect2(524, -59, 20, 24),
		Rect2(537, 60, 33, 12),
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

	for cliff in _cliffs:
		_draw_cliff(cliff)
	for rect in _walls:
		if _is_terrain_mass(rect):
			continue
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
	_draw_survey_ruins()
	_draw_cache_sites()
	# No zone name plates, no START/END markers, no route polylines


func _draw_terrain_bands() -> void:
	# Layered slopes extend beyond the ridge to give its edge depth.
	draw_rect(Rect2(-2600, -2200, 7300, 3300), Color("#241e29"))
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
		Vector2(-628, 11), Vector2(-648, -95), Vector2(-610, -207),
		Vector2(-668, -318), Vector2(-635, -469), Vector2(-704, -572),
		Vector2(-671, -694), Vector2(-557, -741), Vector2(-421, -729),
		Vector2(-294, -716), Vector2(-213, -647), Vector2(-196, -518),
		Vector2(-116, -465), Vector2(-115, -338), Vector2(-109, -248), Vector2(-109, -169),
		Vector2(24, -174), Vector2(65, -242),
	]), 46, Color("#8a7753"))
	_draw_trail(PackedVector2Array([
		Vector2(-109, -169), Vector2(-128, -73), Vector2(-166, 31),
	]), 37, Color("#78694f"))
	_draw_trail(PackedVector2Array([
		Vector2(65, -242), Vector2(107, -282), Vector2(238, -277),
		Vector2(279, -193), Vector2(387, -190), Vector2(549, -187),
		Vector2(706, -185), Vector2(912, -163), Vector2(980, 9),
	]), 36, Color("#6d634a"))
	_draw_trail(PackedVector2Array([
		Vector2(2124, -60), Vector2(2120, 97), Vector2(2147, 202),
		Vector2(2140, 382), Vector2(2290, 401), Vector2(2472, 383),
		Vector2(2670, 410), Vector2(2737, 304), Vector2(2734, 170), Vector2(2746, 44),
	]), 44, Color("#786951"))
	for marker in [Vector2(-653, -59), Vector2(-630, -192), Vector2(-694, -580),
			Vector2(-504, -753), Vector2(-216, -618), Vector2(-116, -365), Vector2(2141, 201)]:
		_draw_cairn(marker)


func _draw_trail(points: PackedVector2Array, width: float, color: Color) -> void:
	var spline := Curve2D.new()
	spline.bake_interval = 12.0
	for index in range(points.size()):
		var prior := points[maxi(index - 1, 0)]
		var next := points[mini(index + 1, points.size() - 1)]
		var handle := (next - prior).limit_length(130.0) * 0.17
		spline.add_point(points[index], -handle, handle)
	var baked := spline.get_baked_points()
	var west := PackedVector2Array()
	var east := PackedVector2Array()
	for index in range(baked.size()):
		var point := baked[index]
		var prior := baked[maxi(index - 1, 0)]
		var next := baked[mini(index + 1, baked.size() - 1)]
		var side := (next - prior).normalized().orthogonal()
		var wave := sin(index * 0.49) * 3.6 + sin(index * 1.7) * 1.5
		west.append(point + side * (width * 0.5 + wave))
		east.append(point - side * (width * 0.5 - wave))
		if index % 4 == 1:
			_draw_path_shoulder(point + side * (width * 0.58 + 5.0), index)
			_draw_path_shoulder(point - side * (width * 0.58 + 4.0), index + 14)
	for index in range(1, west.size()):
		draw_colored_polygon(PackedVector2Array([west[index - 1], east[index - 1], west[index]]), color)
		draw_colored_polygon(PackedVector2Array([east[index - 1], east[index], west[index]]), color)
	draw_polyline(baked, Color(0.26, 0.21, 0.16, 0.16), width * 0.18, true)
	for index in range(2, baked.size() - 1, 2):
		var offset := Vector2(sin(index * 2.72), cos(index * 1.89)) * width * 0.24
		var pebble := baked[index] + offset
		draw_line(pebble, pebble + Vector2(3.0 + (index % 5), -1), color.lightened(0.14), 1.5, true)


func _draw_path_shoulder(point: Vector2, seed: int) -> void:
	if seed % 3 == 0:
		draw_circle(point, 3.0 + seed % 4, Color("#595041"), true)
		draw_line(point + Vector2(-2, -1), point + Vector2(2, -2), Color("#87755c"), 1, true)
	else:
		for blade in [-4.0, 0.0, 4.0]:
			draw_line(point, point + Vector2(blade, -6.0 - seed % 4), Color("#777655"), 1.4, true)


func _draw_cairn(point: Vector2) -> void:
	draw_circle(point + Vector2(2, 2), 11, Color("#322c2b"), true)
	for tier in range(3):
		var base := point - Vector2(0, tier * 4.0)
		var radius := 8.0 - tier * 1.6
		draw_colored_polygon(PackedVector2Array([
			base + Vector2(-radius, 2), base + Vector2(-radius + 2, -3),
			base + Vector2(radius - 1, -4), base + Vector2(radius, 1),
		]), Color("#958269").lightened(tier * 0.07))


func _draw_cliff(cliff: PackedVector2Array) -> void:
	draw_colored_polygon(cliff, Color("#383439"))
	var outline := cliff.duplicate()
	outline.append(cliff[0])
	draw_polyline(outline, Color("#756456"), 3.0, true)
	for index in range(outline.size() - 1):
		var start := outline[index]
		var end := outline[index + 1]
		var inward := (end - start).normalized().orthogonal() * -1.0
		draw_colored_polygon(PackedVector2Array([start, end, end + inward * 14, start + inward * 14]),
			Color("#574a44") if index % 2 == 0 else Color("#635347"))
		if start.distance_to(end) > 22.0:
			draw_line(start.lerp(end, 0.2) + inward * 18, start.lerp(end, 0.82) + inward * 20,
				Color("#77665a"), 1.5, true)


func _draw_ravine() -> void:
	draw_colored_polygon(_gully, Color("#231d2a"))
	var stream := PackedVector2Array()
	for index in range(GULLY_WEST.size()):
		var left: Vector2 = GULLY_WEST[index]
		var right: Vector2 = GULLY_EAST[index]
		stream.append(left.lerp(right, 0.53 + sin(index * 1.6) * 0.13))
		if index == 0:
			continue
		var prior_left: Vector2 = GULLY_WEST[index - 1]
		var prior_right: Vector2 = GULLY_EAST[index - 1]
		for band in range(3):
			var inner := band * 0.105
			var outer := inner + 0.105
			var shade := Color("#8a6e59").lerp(Color("#352c3c"), band * 0.39)
			draw_colored_polygon(PackedVector2Array([
				prior_left.lerp(prior_right, inner), left.lerp(right, inner),
				left.lerp(right, outer), prior_left.lerp(prior_right, outer),
			]), shade)
			draw_colored_polygon(PackedVector2Array([
				prior_right.lerp(prior_left, inner), right.lerp(left, inner),
				right.lerp(left, outer), prior_right.lerp(prior_left, outer),
			]), shade.darkened(0.17))
	draw_polyline(stream, Color("#34446a"), 11, true)
	draw_polyline(stream, Color("#607586"), 3, true)
	draw_polyline(PackedVector2Array(GULLY_WEST), Color("#baa082"), 3, true)
	draw_polyline(PackedVector2Array(GULLY_EAST), Color("#baa082"), 3, true)
	for bank in [RAVINE_X0, RAVINE_X1]:
		var reach := 24.0 if bank == RAVINE_X0 else -22.0
		for plank in range(6):
			var y := -17.0 + plank * 7.0
			var end: float = bank + reach * (0.65 + sin(plank * 1.7) * 0.27)
			draw_line(Vector2(bank - reach * 0.7, y), Vector2(end, y + sin(plank) * 4),
				Color("#a17e58").darkened((plank % 3) * 0.11), 4.5, true)
		for side in [-1.0, 1.0]:
			var pier := Vector2(bank - reach * 0.75, side * 29.0 + 1.0)
			draw_rect(Rect2(pier - Vector2(7, 7), Vector2(14, 14)), Color("#423b3c"))
			draw_circle(pier, 4.0, Color("#cfa779"), true)
	draw_line(Vector2(-454, 43), Vector2(-411, 87), Color("#5c473d"), 5, true)
	draw_line(Vector2(-412, 62), Vector2(-431, 95), Color("#6c534a"), 4, true)

	# The survey crew's anchors mark where the deck once met the piers.
	for anchor in [Vector2(-507, 52), Vector2(-347, 50)]:
		draw_circle(anchor, 11, Color("#625249"), true)
		draw_arc(anchor, 6, 0, TAU, 14, Color("#46444a"), 2.5, true)
		draw_circle(anchor, 2.5, Color("#cc9567"), true)


func _draw_grove_floor() -> void:
	draw_rect(Rect2(GROVE_X0, GROVE_Y0, GROVE_X1 - GROVE_X0, GROVE_Y1 - GROVE_Y0), GROVE, true)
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


func _draw_survey_ruins() -> void:
	for site in [Vector2(-708, -472), Vector2(-587, -764), Vector2(-149, -581), Vector2(2320, 466)]:
		draw_arc(site, 23, -PI * 0.86, PI * 0.69, 14, Color("#94836e"), 5, true)
		draw_arc(site, 17, -PI * 0.86, PI * 0.69, 14, Color("#675c56"), 2, true)
		draw_rect(Rect2(site - Vector2(5, 5), Vector2(10, 10)), Color("#584734"))


func _draw_structure_details() -> void:
	for center in [Vector2(1607, -294), Vector2(1740, -385), Vector2(2942, -240)]:
		draw_arc(center, 23, PI, TAU, 16, Color("#a98b72"), 7, true)
		draw_circle(center + Vector2(0, 9), 14, Color("#27202a"))
		draw_circle(center + Vector2(0, 9), 4, Color("#c36941"))


func _draw_outlook_haze() -> void:
	_draw_trail(PackedVector2Array([OUTLOOK, Vector2(3248, -166), EXIT]), 35, Color("#8a7561"))
	draw_arc(EXIT, 22, PI, TAU, 12, Color("#ceb18c"), 6, true)
	draw_circle(EXIT - Vector2(17, 8), 4.0, Color("#f2ae60"), true)
	draw_circle(EXIT - Vector2(-17, 8), 4.0, Color("#f2ae60"), true)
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
	# Batter walls, arched entrance, and exposed stair on the courtyard side.
	var stone := Color("#908071")
	draw_colored_polygon(PackedVector2Array([Vector2(128,-220),Vector2(188,-220),
		Vector2(198,-73),Vector2(120,-73)]), Color("#4e4547"))
	for row in range(11):
		var y := -211.0 + row * 12.0
		for column in range(4):
			var x := 127.0 + column * 15.0 + (row % 2) * 5.0
			draw_rect(Rect2(x, y, 13, 10), stone.darkened(0.15 + (row * 3 + column) % 7 * 0.045))
	for y in [-176.0, -147.0, -118.0]:
		draw_rect(Rect2(153, y, 6, 14), Color("#2c2730"))
		draw_line(Vector2(152, y + 15), Vector2(160, y + 15), stone.lightened(0.25), 2, true)
	draw_rect(Rect2(146,-104,24,31), Color("#2c2528"))
	draw_arc(Vector2(158,-104), 12, PI, TAU, 15, stone.lightened(0.2), 4, true)
	draw_rect(Rect2(107,-277,138,54), Color("#6c6058"))
	for column in range(8):
		draw_rect(Rect2(107 + column * 18,-283,11,13), stone.lightened(0.12))
	for x in [106.0, 243.0]:
		draw_line(Vector2(x,-277), Vector2(x,-224), stone.lightened(0.08), 4, true)
	for step in range(10):
		draw_rect(Rect2(207,-135 + step * 4,33,3), stone.lightened(step * 0.025))
	for step in range(5):
		draw_rect(Rect2(203,-235 + step * 3,28,2), stone.lightened(0.2))
	draw_string(ThemeDB.fallback_font, Vector2(198, -78), "Watch stair", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#e7ca9c"))

	var rock := EMBER_STONE
	draw_colored_polygon(PackedVector2Array([rock + Vector2(-16,8), rock + Vector2(-12,-8),
		rock + Vector2(-3,-18), rock + Vector2(13,-11),rock + Vector2(15,7),
		rock + Vector2(1,14)]), Color("#786353"))
	draw_polyline(PackedVector2Array([rock + Vector2(-9,2),rock + Vector2(3,-7),
		rock + Vector2(-1,3),rock + Vector2(8,8)]), Color("#d78750"), 2.5, true)
	_draw_hold_props()


func _draw_hold_props() -> void:
	for center in [Vector2(378,-65), Vector2(552,37)]:
		draw_colored_polygon(PackedVector2Array([center + Vector2(-23,13), center + Vector2(-10,-18),
			center + Vector2(18,-17),center + Vector2(29,14)]), Color("#7d5543"))
		draw_line(center + Vector2(-10,-18), center + Vector2(-7,13), Color("#bc906c"), 2, true)
		draw_colored_polygon(PackedVector2Array([center + Vector2(-7,13), center + Vector2(4,-7),
			center + Vector2(16,14)]), Color("#45352e"))
	for point in [Vector2(378,69),Vector2(397,66),Vector2(548,57)]:
		_draw_chest(point, false)
	draw_string(ThemeDB.fallback_font, Vector2(-1175, 79), "Ashford road", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#e7ca9c"))


func _draw_cache_sites() -> void:
	_draw_trail(PackedVector2Array([Vector2(-1110,-241),Vector2(-1118,-309),
		Vector2(-1100,-375),Vector2(-1108,-457)]), 22, Color("#5a5744"))
	_draw_chest(Vector2(-1108,-479), PlaytestNavigation.ridge_cache_claimed)
	_draw_chest(Vector2(-331,13), false)
	draw_line(Vector2(-355,-68),Vector2(-278,-74),Color("#a68d73"),3,true)
	draw_line(Vector2(-355,66),Vector2(-278,73),Color("#a68d73"),3,true)


func _draw_chest(point: Vector2, opened: bool) -> void:
	var base := Rect2(point - Vector2(13,8),Vector2(26,16))
	draw_rect(base.grow(2),Color("#332921"))
	draw_rect(base,Color("#815638"))
	draw_rect(Rect2(base.position, Vector2(base.size.x, 5)),Color("#a57a4e") if not opened else Color("#32291f"))
	for band in [-7.0, 6.0]:
		draw_line(point + Vector2(band,-8),point + Vector2(band,7),Color("#c9a46b"),2,true)
	draw_rect(Rect2(point + Vector2(-2,-2),Vector2(4,5)),Color("#e2c495"))


func get_ember_stone_position() -> Vector2:
	return EMBER_STONE


func get_span_wait_position() -> Vector2:
	# Lip of the collapse -- look across the ravine with the rider
	return Vector2(RAVINE_X0 - 35.0, -20.0)

