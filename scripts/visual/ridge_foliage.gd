extends Node2D
## Stands of fir, grass, and a passable thicket rendered above the ground layer.

const FIR_TEXTURE := preload("res://assets/art/ridge_fir.webp")
const GROVES := [
	Vector2(-1025,-128), Vector2(-818,-234), Vector2(-686,-697),
	Vector2(-287,-773), Vector2(-173,-530), Vector2(-35,-392),
	Vector2(30,-406), Vector2(113,-386), Vector2(213,-399), Vector2(271,-344),
	Vector2(343,-257), Vector2(476,-233), Vector2(846,-218), Vector2(1137,-205),
	Vector2(1456,-139), Vector2(2067,430), Vector2(2409,441), Vector2(2630,470),
	Vector2(2768,458), Vector2(3016,-461), Vector2(3285,-267),
]
const THICKET := Vector2(-1112, -225)

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 157
	for grove in GROVES:
		for index in range(12):
			var grass: Vector2 = grove + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(16, 72)
			_draw_grass(grass, rng)
		for index in range(2):
			var root: Vector2 = grove + Vector2(index * 42 - 14, index * 15)
			_draw_fir(root, rng.randf_range(65, 112), rng.randf_range(0.81, 1.0))
	for index in range(4):
		var root := THICKET + Vector2(index * 22 - 30, (index % 2) * 7)
		_draw_fir(root, 45.0 + (index % 3) * 9.0, 0.83)


func _draw_grass(point: Vector2, rng: RandomNumberGenerator) -> void:
	for index in range(6):
		var foot := point + Vector2(rng.randf_range(-8, 8), rng.randf_range(-2, 3))
		var top := foot + Vector2(rng.randf_range(-6, 7), rng.randf_range(-13, -5))
		var color := Color("#747b43").lerp(Color("#a69b64"), rng.randf())
		draw_colored_polygon(PackedVector2Array([foot - Vector2(1.4, 0), top,
			foot + Vector2(1.2, 1)]), color)


func _draw_fir(root: Vector2, height: float, tint: float) -> void:
	var size := Vector2(height, height)
	draw_texture_rect(FIR_TEXTURE, Rect2(root - Vector2(size.x * 0.5, size.y * 0.79), size),
		false, Color(tint, tint, tint, 1))
