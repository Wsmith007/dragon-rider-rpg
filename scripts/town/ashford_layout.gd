extends RefCounted
class_name AshfordLayout
## Spatial data for Ashford: districts, structures, collision, and walking graph.


const PLAYER_SPAWN := Vector2(-612, 508)
const DRAGON_SPAWN := Vector2(-658, 534)
const DRAGON_REST := Vector2(-704, 548)
const RIDGE_RETURN := Vector2(918, 42)
const EAST_GATE := Vector2(1008, 42)
const FOUNTAIN := Vector2(0, 0)
const MARKET_RADIUS := 168.0
const TOWN_HALF := Vector2(1120, 940)

const BUILDINGS := [
	{"id": "butcher", "kind": "butcher", "district": "commercial", "rect": Rect2(-338, -78, 124, 92), "roof": Color("#8a3d34"), "wall": Color("#c4a07a")},
	{"id": "baker", "kind": "baker", "district": "commercial", "rect": Rect2(-268, -268, 122, 90), "roof": Color("#b56a3a"), "wall": Color("#d2b48a")},
	{"id": "general", "kind": "general", "district": "commercial", "rect": Rect2(-62, -312, 136, 96), "roof": Color("#4d6d78"), "wall": Color("#cbb892")},
	{"id": "herbalist", "kind": "herbalist", "district": "commercial", "rect": Rect2(156, -268, 120, 88), "roof": Color("#3f6b4e"), "wall": Color("#c3b089")},
	{"id": "tailor", "kind": "tailor", "district": "commercial", "rect": Rect2(228, -82, 118, 90), "roof": Color("#6a4d86"), "wall": Color("#d0b89a")},
	{"id": "inn", "kind": "inn", "district": "commercial", "rect": Rect2(168, 148, 162, 108), "roof": Color("#7a4030"), "wall": Color("#c9a57a")},
	{"id": "produce", "kind": "produce", "district": "commercial", "rect": Rect2(-58, 198, 126, 86), "roof": Color("#6d7a38"), "wall": Color("#cbb07a")},
	{"id": "blacksmith", "kind": "blacksmith", "district": "workshop", "rect": Rect2(-648, -92, 148, 108), "roof": Color("#4a403c"), "wall": Color("#8d7a68")},
	{"id": "carpenter", "kind": "carpenter", "district": "workshop", "rect": Rect2(-662, 78, 142, 100), "roof": Color("#7a5530"), "wall": Color("#b08958")},
	{"id": "leather", "kind": "leather", "district": "workshop", "rect": Rect2(-636, -248, 132, 94), "roof": Color("#6b4a32"), "wall": Color("#a7845c")},
	{"id": "player_home", "kind": "player_home", "district": "residential", "rect": Rect2(-792, 392, 138, 100), "roof": Color("#3f5d6e"), "wall": Color("#cbb48c")},
	{"id": "home_a", "kind": "home", "district": "residential", "rect": Rect2(-430, -620, 108, 78), "roof": Color("#8d4a38"), "wall": Color("#c8ad86"), "variant": 0},
	{"id": "home_b", "kind": "home", "district": "residential", "rect": Rect2(-292, -648, 96, 86), "roof": Color("#4d6a62"), "wall": Color("#d0b894"), "variant": 1},
	{"id": "home_c", "kind": "home", "district": "residential", "rect": Rect2(-168, -612, 118, 74), "roof": Color("#6d5a88"), "wall": Color("#c4a882"), "variant": 2},
	{"id": "home_d", "kind": "home", "district": "residential", "rect": Rect2(-22, -656, 102, 90), "roof": Color("#8a6234"), "wall": Color("#d4bc96"), "variant": 3},
	{"id": "home_e", "kind": "home", "district": "residential", "rect": Rect2(112, -624, 124, 80), "roof": Color("#3f5a72"), "wall": Color("#c9ae88"), "variant": 4},
	{"id": "home_f", "kind": "home", "district": "residential", "rect": Rect2(262, -598, 110, 84), "roof": Color("#7a4038"), "wall": Color("#d1b48e"), "variant": 5},
	{"id": "home_g", "kind": "home", "district": "residential", "rect": Rect2(-868, -430, 114, 82), "roof": Color("#556b3e"), "wall": Color("#c6aa80"), "variant": 1},
	{"id": "home_h", "kind": "home", "district": "residential", "rect": Rect2(-900, 168, 120, 88), "roof": Color("#6a4a62"), "wall": Color("#d0b690"), "variant": 2},
	{"id": "home_i", "kind": "home", "district": "residential", "rect": Rect2(-868, 292, 104, 76), "roof": Color("#8a5a32"), "wall": Color("#cbb48a"), "variant": 0},
	{"id": "home_j", "kind": "home", "district": "residential", "rect": Rect2(430, -430, 116, 86), "roof": Color("#4a6270"), "wall": Color("#d2b892"), "variant": 3},
	{"id": "home_k", "kind": "home", "district": "residential", "rect": Rect2(448, 268, 122, 80), "roof": Color("#7a4e38"), "wall": Color("#c8ae84"), "variant": 4},
	{"id": "farmhouse_a", "kind": "farmhouse", "district": "agriculture", "rect": Rect2(-520, 620, 128, 92), "roof": Color("#6d5330"), "wall": Color("#c4a878")},
	{"id": "farmhouse_b", "kind": "farmhouse", "district": "agriculture", "rect": Rect2(210, 648, 120, 88), "roof": Color("#5d4a32"), "wall": Color("#cbb48a")},
	{"id": "barn_a", "kind": "barn", "district": "agriculture", "rect": Rect2(-360, 700, 150, 108), "roof": Color("#7a342c"), "wall": Color("#8d5a3a")},
	{"id": "barn_b", "kind": "barn", "district": "agriculture", "rect": Rect2(360, 710, 142, 102), "roof": Color("#6e3028"), "wall": Color("#845438")},
	{"id": "granary", "kind": "granary", "district": "agriculture", "rect": Rect2(-40, 700, 96, 84), "roof": Color("#8a7040"), "wall": Color("#b89860")},
	{"id": "watchtower", "kind": "watchtower", "district": "gate", "rect": Rect2(812, -118, 78, 118), "roof": Color("#4a433c"), "wall": Color("#7d7468")},
]

const FENCES := [
	Rect2(-760, 500, 86, 8), Rect2(-760, 568, 86, 8), Rect2(-760, 500, 8, 76),
	Rect2(-430, 618, 8, 150), Rect2(-250, 618, 8, 150), Rect2(-430, 618, 188, 8), Rect2(-430, 760, 188, 8),
	Rect2(40, 618, 8, 150), Rect2(188, 618, 8, 150), Rect2(40, 618, 156, 8), Rect2(40, 760, 156, 8),
	Rect2(-980, 620, 150, 8), Rect2(-980, 760, 150, 8), Rect2(-980, 620, 8, 148), Rect2(-838, 620, 8, 148),
	Rect2(560, 640, 130, 8), Rect2(560, 770, 130, 8), Rect2(560, 640, 8, 138), Rect2(682, 640, 8, 138),
]

const PALISADE := [
	Rect2(-1120, -940, 2140, 22),
	Rect2(-1120, 918, 2140, 22),
	Rect2(-1120, -940, 22, 1880),
	Rect2(1098, -940, 22, 900),
	Rect2(1098, 86, 22, 854),
]

const ROCKS := [
	Rect2(-1088, -180, 46, 70), Rect2(-1076, 40, 52, 64), Rect2(1048, -220, 50, 78),
	Rect2(1036, 210, 58, 66), Rect2(-240, 880, 70, 40), Rect2(120, 876, 64, 42),
]

const STREAM := Rect2(-1088, -40, 70, 220)

const PATHS := {
	"square": Vector2(0, 18),
	"square_n": Vector2(0, -150),
	"square_s": Vector2(0, 156),
	"square_e": Vector2(150, 18),
	"square_w": Vector2(-150, 18),
	"butcher": Vector2(-196, 8),
	"baker": Vector2(-196, -168),
	"general": Vector2(6, -198),
	"herbalist": Vector2(206, -168),
	"tailor": Vector2(214, 8),
	"inn": Vector2(168, 132),
	"produce": Vector2(8, 178),
	"workshop": Vector2(-430, 18),
	"smith": Vector2(-478, -20),
	"smith_anvil": Vector2(-500, 28),
	"smith_forge": Vector2(-560, -8),
	"carpenter": Vector2(-500, 128),
	"carpenter_bench": Vector2(-548, 188),
	"leather": Vector2(-478, -188),
	"leather_table": Vector2(-530, -148),
	"north_lane": Vector2(0, -360),
	"home_a": Vector2(-376, -528),
	"home_b": Vector2(-244, -548),
	"home_c": Vector2(-108, -524),
	"home_d": Vector2(28, -552),
	"home_e": Vector2(174, -530),
	"home_f": Vector2(318, -500),
	"west_lane": Vector2(-720, 18),
	"home_g": Vector2(-800, -334),
	"home_h": Vector2(-820, 150),
	"home_i": Vector2(-800, 280),
	"player_home": Vector2(-700, 500),
	"dragon_rest": Vector2(-704, 548),
	"east_lane": Vector2(430, 18),
	"home_j": Vector2(488, -330),
	"home_k": Vector2(500, 250),
	"gate": Vector2(760, 42),
	"tower": Vector2(790, 20),
	"farm_lane": Vector2(0, 430),
	"farm_a": Vector2(-456, 600),
	"farm_b": Vector2(270, 628),
	"field_a": Vector2(-340, 690),
	"field_b": Vector2(114, 700),
	"barn_a": Vector2(-286, 680),
	"barn_b": Vector2(430, 690),
	"coop": Vector2(-900, 690),
	"pen": Vector2(624, 700),
	"granary": Vector2(8, 680),
	"notice": Vector2(62, 78),
	"inn_yard": Vector2(250, 270),
}

const EDGES := [
	["square", "square_n"], ["square", "square_s"], ["square", "square_e"], ["square", "square_w"],
	["square", "notice"], ["square_w", "butcher"], ["square_n", "baker"], ["square_n", "general"],
	["square_n", "herbalist"], ["square_e", "tailor"], ["square_e", "inn"], ["square_s", "produce"],
	["square_w", "workshop"], ["workshop", "smith"], ["workshop", "carpenter"], ["workshop", "leather"],
	["smith", "smith_anvil"], ["smith", "smith_forge"], ["carpenter", "carpenter_bench"],
	["leather", "leather_table"], ["square_n", "north_lane"], ["north_lane", "home_a"],
	["north_lane", "home_b"], ["north_lane", "home_c"], ["north_lane", "home_d"],
	["north_lane", "home_e"], ["north_lane", "home_f"], ["workshop", "west_lane"],
	["west_lane", "home_g"], ["west_lane", "home_h"], ["west_lane", "home_i"],
	["west_lane", "player_home"], ["player_home", "dragon_rest"], ["square_e", "east_lane"],
	["east_lane", "home_j"], ["east_lane", "home_k"], ["east_lane", "gate"], ["gate", "tower"],
	["square_s", "farm_lane"], ["farm_lane", "farm_a"], ["farm_lane", "farm_b"],
	["farm_a", "field_a"], ["farm_a", "barn_a"], ["farm_b", "field_b"], ["farm_b", "barn_b"],
	["farm_lane", "granary"], ["farm_a", "coop"], ["farm_b", "pen"], ["inn", "inn_yard"],
	["produce", "farm_lane"], ["butcher", "workshop"],
]


static func building_count() -> int:
	return BUILDINGS.size()


static func collider_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for building in BUILDINGS:
		var rect: Rect2 = building["rect"]
		rects.append(rect.grow(-4.0))
	for fence in FENCES:
		rects.append(fence)
	for wall in PALISADE:
		rects.append(wall)
	for rock in ROCKS:
		rects.append(rock)
	rects.append(Rect2(FOUNTAIN - Vector2(28, 22), Vector2(56, 44)))
	rects.append(STREAM)
	return rects


static func nearest_waypoint(point: Vector2) -> String:
	var best := "square"
	var best_distance := INF
	for key in PATHS.keys():
		var distance := point.distance_squared_to(PATHS[key])
		if distance < best_distance:
			best_distance = distance
			best = String(key)
	return best


static func find_path(from_point: Vector2, to_key: String) -> PackedVector2Array:
	var start := nearest_waypoint(from_point)
	var goal := to_key if PATHS.has(to_key) else nearest_waypoint(PATHS.get(to_key, from_point))
	var came_from := {start: ""}
	var queue: Array[String] = [start]
	while not queue.is_empty():
		var current: String = queue.pop_front()
		if current == goal:
			break
		for neighbor in _neighbors(current):
			if came_from.has(neighbor):
				continue
			came_from[neighbor] = current
			queue.append(neighbor)
	var keys: Array[String] = []
	var walk := goal
	if not came_from.has(goal):
		return PackedVector2Array([PATHS.get(goal, from_point)])
	while walk != "":
		keys.push_front(walk)
		walk = String(came_from.get(walk, ""))
	var points := PackedVector2Array()
	for key in keys:
		points.append(PATHS[key])
	return points


static func _neighbors(key: String) -> Array[String]:
	var found: Array[String] = []
	for edge in EDGES:
		if edge[0] == key:
			found.append(edge[1])
		elif edge[1] == key:
			found.append(edge[0])
	return found
