extends Node2D
## Chimney smoke, forge sparks, fountain spray, and local town lights.

var _light_texture: Texture2D


func _ready() -> void:
	_light_texture = _make_light_texture()
	_add_smoke(Vector2(-214, -286), Color(0.75, 0.74, 0.7, 0.45))
	_add_smoke(Vector2(-526, -114), Color(0.7, 0.68, 0.64, 0.5))
	_add_smoke(Vector2(-768, 376), Color(0.74, 0.72, 0.68, 0.4))
	_add_smoke(Vector2(-492, 606), Color(0.72, 0.7, 0.66, 0.4))
	_add_sparks(Vector2(-560, -8))
	_add_spray(AshfordLayout.FOUNTAIN + Vector2(0, -8))
	_add_light(Vector2(-560, -8), Color("#ff9a4a"), 1.4, 1.8)
	_add_light(Vector2(851, -150), Color("#f1d19a"), 1.1, 1.5)
	_add_light(AshfordLayout.FOUNTAIN, Color("#9fd4dc"), 0.7, 1.3)
	_add_light(Vector2(-723, 442), Color("#f1c27a"), 0.8, 1.2)
	_add_light(Vector2(249, 202), Color("#f1c27a"), 0.9, 1.3)


func _add_smoke(origin: Vector2, color: Color) -> void:
	var particles := CPUParticles2D.new()
	particles.position = origin
	particles.amount = 10
	particles.lifetime = 2.2
	particles.preprocess = 1.0
	particles.direction = Vector2(0, -1)
	particles.spread = 18.0
	particles.gravity = Vector2(0, -12)
	particles.initial_velocity_min = 8.0
	particles.initial_velocity_max = 16.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.5
	particles.color = color
	add_child(particles)


func _add_sparks(origin: Vector2) -> void:
	var particles := CPUParticles2D.new()
	particles.position = origin
	particles.amount = 14
	particles.lifetime = 0.45
	particles.direction = Vector2(0, -1)
	particles.spread = 50.0
	particles.gravity = Vector2(0, 40)
	particles.initial_velocity_min = 20.0
	particles.initial_velocity_max = 48.0
	particles.scale_amount_min = 1.0
	particles.scale_amount_max = 2.0
	particles.color = Color("#ffb15a")
	add_child(particles)


func _add_spray(origin: Vector2) -> void:
	var particles := CPUParticles2D.new()
	particles.position = origin
	particles.amount = 12
	particles.lifetime = 0.7
	particles.direction = Vector2(0, -1)
	particles.spread = 28.0
	particles.gravity = Vector2(0, 50)
	particles.initial_velocity_min = 18.0
	particles.initial_velocity_max = 32.0
	particles.scale_amount_min = 1.0
	particles.scale_amount_max = 2.2
	particles.color = Color(0.75, 0.9, 0.92, 0.7)
	add_child(particles)


func _add_light(origin: Vector2, color: Color, energy: float, scale_value: float) -> void:
	var light := PointLight2D.new()
	light.position = origin
	light.texture = _light_texture
	light.color = color
	light.energy = energy
	light.texture_scale = scale_value
	add_child(light)


func _make_light_texture() -> Texture2D:
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var distance := Vector2(x - 32, y - 32).length() / 32.0
			var alpha := clampf(1.0 - distance, 0.0, 1.0)
			image.set_pixel(x, y, Color(1, 1, 1, alpha * alpha))
	return ImageTexture.create_from_image(image)
