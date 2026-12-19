extends Node2D
## Textured Ashford ground, paths, fields, market dressing, and water.

const WATER_SHADER := preload("res://scripts/visual/ridge_water.gdshader")

var _time := 0.0
var _grass: Texture2D
var _dirt: Texture2D
var _cobble: Texture2D
var _soil: Texture2D


func _ready() -> void:
	_grass = _noise_texture(Color("#4a5a38"), Color("#6a7a48"), 11)
	_dirt = _noise_texture(Color("#7a684c"), Color("#9a8460"), 19)
	_cobble = _noise_texture(Color("#8a7b66"), Color("#b0a088"), 27)
	_soil = _noise_texture(Color("#5a4a30"), Color("#7a6840"), 33)
	_make_water(AshfordLayout.FOUNTAIN - Vector2(18, 14), Vector2(36, 28))
	_make_water(AshfordLayout.STREAM.position, AshfordLayout.STREAM.size)
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _make_water(origin: Vector2, size: Vector2) -> void:
	var rect := ColorRect.new()
	rect.position = origin
	rect.size = size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = WATER_SHADER
	rect.material = material
	add_child(rect)


func _noise_texture(base: Color, accent: Color, seed_value: int) -> Texture2D:
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for y in range(64):
		for x in range(64):
			var n := rng.randf()
			var color := base.lerp(accent, n * 0.45)
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _draw() -> void:
	if _grass == null:
		return
	draw_texture_rect(_grass, Rect2(-1600, -1300, 3200, 2600), true)
	_draw_district_grounds()
	_draw_paths()
	_draw_fields()
	_draw_market()
	_draw_stream_banks()
	_draw_player_yard()
	_draw_workshop_props()
	_draw_farm_props()
	_draw_palisade()
	_draw_grass_tufts()


func _draw_district_grounds() -> void:
	draw_circle(AshfordLayout.FOUNTAIN, AshfordLayout.MARKET_RADIUS + 18.0, Color(0.55, 0.5, 0.42, 0.55))
	_stamp(_dirt, Rect2(-700, -280, 280, 500), Color(1, 1, 1, 0.45))
	_stamp(_grass, Rect2(-980, -700, 1400, 280), Color(1, 1, 1, 0.35))
	_stamp(_grass, Rect2(-980, 360, 420, 280), Color(1, 1, 1, 0.35))
	_stamp(_soil, Rect2(-1040, 560, 1760, 340), Color(1, 1, 1, 0.4))
	_stamp(_dirt, Rect2(700, -180, 380, 360), Color(1, 1, 1, 0.4))


func _stamp(texture: Texture2D, rect: Rect2, modulate: Color) -> void:
	draw_texture_rect(texture, rect, true, modulate)


func _draw_paths() -> void:
	var roads := [
		[Vector2(-700, 500), Vector2(-720, 18), Vector2(-150, 18)],
		[Vector2(-150, 18), Vector2(150, 18), Vector2(760, 42), Vector2(1008, 42)],
		[Vector2(0, -150), Vector2(0, -360)],
		[Vector2(0, 156), Vector2(0, 430), Vector2(0, 680)],
		[Vector2(-430, 18), Vector2(-500, 128)],
		[Vector2(-430, 18), Vector2(-478, -188)],
		[Vector2(0, 430), Vector2(-456, 600)],
		[Vector2(0, 430), Vector2(270, 628)],
	]
	for road in roads:
		_draw_road(road)


func _draw_road(points: Array) -> void:
	for index in range(points.size() - 1):
		var start: Vector2 = points[index]
		var finish: Vector2 = points[index + 1]
		var steps := maxi(1, int(start.distance_to(finish) / 7.0))
		for step in range(steps + 1):
			var point := start.lerp(finish, float(step) / float(steps))
			draw_circle(point, 24.0, Color("#6f5c42"))
			draw_circle(point, 17.0, Color("#8d7654"))
			draw_texture_rect(_dirt, Rect2(point - Vector2(12, 12), Vector2(24, 24)), false, Color(1, 1, 1, 0.28))


func _draw_fields() -> void:
	_crop_field(Rect2(-430, 618, 188, 150), Color("#c2b15a"))
	_crop_field(Rect2(40, 618, 156, 150), Color("#d0c06a"))
	draw_rect(Rect2(-980, 628, 134, 124), Color(0.42, 0.48, 0.24, 0.55))
	for x in range(-968, -850, 16):
		draw_line(Vector2(x, 636), Vector2(x + 6, 744), Color("#88a04a"), 2, true)


func _crop_field(rect: Rect2, crop: Color) -> void:
	_stamp(_soil, rect, Color(1, 1, 1, 0.8))
	var y := rect.position.y + 10.0
	while y < rect.end.y - 8.0:
		draw_line(Vector2(rect.position.x + 8, y), Vector2(rect.end.x - 8, y), crop, 3, true)
		y += 12.0


func _draw_market() -> void:
	for x in range(-150, 151, 16):
		for y in range(-150, 151, 14):
			if Vector2(x, y).length() > AshfordLayout.MARKET_RADIUS:
				continue
			draw_texture_rect(_cobble, Rect2(x, y, 14, 12), false)
			draw_rect(Rect2(x, y, 14, 12), Color(0.2, 0.16, 0.12, 0.18), false, 1.0)
	_draw_fountain()
	_stall(Vector2(-92, 70), Color("#b84a3a"), Color("#d8c39a"))
	_stall(Vector2(78, 74), Color("#3f6d78"), Color("#e0c48a"))
	_stall(Vector2(-70, -78), Color("#c4843a"), Color("#efe0b4"))
	_stall(Vector2(86, -70), Color("#6a4d86"), Color("#d7c4a0"))
	_bench(Vector2(-118, 18))
	_bench(Vector2(108, 22))
	_bench(Vector2(8, 118))
	_noticeboard(Vector2(62, 78))
	_crate(Vector2(-40, 96))
	_barrel(Vector2(48, -108))
	_sack(Vector2(-108, -20))
	_basket(Vector2(120, 48), Color("#c45a3a"))


func _draw_fountain() -> void:
	var center := AshfordLayout.FOUNTAIN
	draw_circle(center + Vector2(3, 5), 34, Color(0.08, 0.07, 0.06, 0.35))
	draw_circle(center, 32, Color("#8d8476"))
	draw_circle(center, 24, Color("#6d675c"))
	draw_arc(center, 30, 0, TAU, 28, Color("#cfc3ae"), 3, true)
	draw_circle(center, 8, Color("#b7aa96"))
	draw_circle(center + Vector2(0, -10), 5, Color("#d7ecf0"))
	for index in range(6):
		var angle := _time * 1.4 + index * TAU / 6.0
		draw_circle(center + Vector2.from_angle(angle) * 14.0, 2.2, Color(0.75, 0.88, 0.9, 0.7))


func _stall(origin: Vector2, cloth: Color, goods: Color) -> void:
	draw_rect(Rect2(origin, Vector2(54, 22)), Color("#6a4a32"))
	draw_colored_polygon(PackedVector2Array([
		origin + Vector2(-4, 0), origin + Vector2(58, 0),
		origin + Vector2(50, -16), origin + Vector2(4, -16)
	]), cloth)
	draw_rect(Rect2(origin + Vector2(6, 6), Vector2(12, 10)), goods)
	draw_rect(Rect2(origin + Vector2(22, 7), Vector2(10, 9)), goods.darkened(0.15))
	draw_rect(Rect2(origin + Vector2(36, 6), Vector2(12, 10)), goods.lightened(0.1))


func _draw_player_yard() -> void:
	_stamp(_grass, Rect2(-760, 500, 86, 76), Color(1, 1, 1, 0.7))
	draw_rect(Rect2(-748, 528, 54, 28), Color("#6b5340"))
	draw_circle(AshfordLayout.DRAGON_REST, 22, Color("#6a5a40"))
	draw_arc(AshfordLayout.DRAGON_REST, 24, 0, TAU, 18, Color("#8a7656"), 2, true)
	_bench(Vector2(-742, 512))
	draw_rect(Rect2(-700, 512, 18, 10), Color("#7a5a32"))


func _draw_workshop_props() -> void:
	_crate(Vector2(-470, 40))
	_barrel(Vector2(-500, -40))
	draw_rect(Rect2(-620, 188, 46, 10), Color("#8a6234"))
	draw_rect(Rect2(-600, 176, 8, 22), Color("#6a4a28"))
	draw_rect(Rect2(-560, -168, 36, 8), Color("#7a5538"))


func _draw_farm_props() -> void:
	for x in [-400, -360, -320]:
		draw_circle(Vector2(x, 640), 10, Color("#c2b15a"))
	for x in [70, 110, 150]:
		draw_rect(Rect2(x, 640, 16, 12), Color("#d0c06a"))
	draw_rect(Rect2(-968, 700, 28, 18), Color("#8a6234"))
	draw_rect(Rect2(600, 710, 22, 10), Color("#6a8aaa"))
	_sack(Vector2(-20, 690))


func _draw_palisade() -> void:
	for wall in AshfordLayout.PALISADE:
		draw_rect(wall, Color("#5a4634"))
		var x: float = wall.position.x
		while x < wall.end.x:
			draw_line(Vector2(x, wall.position.y), Vector2(x + 2, wall.end.y), Color("#3f3024"), 2, true)
			x += 8.0
	draw_rect(Rect2(996, -8, 18, 28), Color("#6a5543"))
	draw_rect(Rect2(996, 70, 18, 28), Color("#6a5543"))
	draw_string(ThemeDB.fallback_font, Vector2(860, 118), "Cinderwatch gate", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f1d1a1"))
	for rock in AshfordLayout.ROCKS:
		draw_circle(rock.get_center() + Vector2(3, 4), rock.size.x * 0.4, Color(0.08, 0.07, 0.06, 0.3))
		draw_circle(rock.get_center(), rock.size.x * 0.42, Color("#6d675c"))
		draw_circle(rock.get_center() + Vector2(-8, -6), rock.size.x * 0.22, Color("#8a8478"))


func _draw_stream_banks() -> void:
	draw_rect(AshfordLayout.STREAM.grow(10), Color("#4d5a3c"))
	draw_rect(AshfordLayout.STREAM.grow(4), Color("#6a5a40"))


func _draw_grass_tufts() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 44
	for index in range(80):
		var point := Vector2(rng.randf_range(-980, 980), rng.randf_range(-820, 820))
		if point.length() < 190.0:
			continue
		_draw_grass(point, rng)


func _draw_grass(point: Vector2, rng: RandomNumberGenerator) -> void:
	for index in range(5):
		var foot := point + Vector2(rng.randf_range(-8, 8), rng.randf_range(-2, 3))
		var top := foot + Vector2(rng.randf_range(-6, 7), rng.randf_range(-13, -5))
		draw_colored_polygon(PackedVector2Array([foot - Vector2(1.4, 0), top, foot + Vector2(1.2, 1)]), Color("#747b43").lerp(Color("#a69b64"), rng.randf()))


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


func _noticeboard(origin: Vector2) -> void:
	draw_rect(Rect2(origin, Vector2(8, 22)), Color("#5a4030"))
	draw_rect(Rect2(origin + Vector2(-14, -18), Vector2(36, 22)), Color("#c4b089"))
	draw_rect(Rect2(origin + Vector2(-10, -14), Vector2(10, 8)), Color("#efe6d2"))
	draw_rect(Rect2(origin + Vector2(4, -12), Vector2(12, 10)), Color("#e7dcc4"))
