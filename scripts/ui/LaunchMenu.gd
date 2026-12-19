extends Control
## Playtest entry menu for exported builds and editor runs.


class TitleAtmosphere extends Node2D:
	const COUNT := 42
	var viewport_size := Vector2.ONE
	var elapsed := 0.0

	func _process(delta: float) -> void:
		elapsed += delta
		viewport_size = get_viewport_rect().size
		queue_redraw()

	func _draw() -> void:
		var size := viewport_size
		# A graduated veil keeps the menu readable across window aspect ratios.
		for index in range(32):
			var ratio := float(index) / 32.0
			var opacity := 0.92 * pow(1.0 - ratio, 1.7)
			draw_rect(Rect2(ratio * size.x * 0.72, 0, size.x * 0.72 / 32.0 + 1, size.y),
				Color(0.056, 0.034, 0.056, opacity))
		for index in range(COUNT):
			var seed := float(index)
			var age := fposmod(elapsed * (0.12 + fmod(seed, 5.0) * 0.015) + seed * 0.37, 1.0)
			var lateral := fposmod(seed * 0.618 + age * 0.15, 1.0)
			var point := Vector2(size.x * (0.35 + lateral * 0.65) + sin(age * 8.0 + seed) * 16,
				size.y * (1.03 - age * 0.82))
			var alpha := sin(age * PI) * (0.24 + fmod(seed, 4.0) * 0.08)
			var radius := 1.4 + fmod(seed, 3.0)
			draw_circle(point, radius * 2.4, Color(1.0, 0.37, 0.12, alpha * 0.20), true)
			draw_circle(point, radius, Color(1.0, 0.71, 0.35, alpha), true)


func _ready() -> void:
	var atmosphere := TitleAtmosphere.new()
	add_child(atmosphere)
	move_child(atmosphere, $Artwork.get_index() + 1)
	%TestWorldButton.pressed.connect(_on_test_world_pressed)
	%VerticalSliceButton.pressed.connect(_on_vertical_slice_pressed)
	%CinderwatchButton.pressed.connect(_on_cinderwatch_pressed)
	%CinderwatchButton.grab_focus()


func _on_test_world_pressed() -> void:
	PlaytestNavigation.change_scene(get_tree(), PlaytestNavigation.TEST_WORLD_SCENE, "LaunchMenu")


func _on_vertical_slice_pressed() -> void:
	PlaytestNavigation.change_scene(get_tree(), PlaytestNavigation.VERTICAL_SLICE_SCENE, "LaunchMenu")


func _on_cinderwatch_pressed() -> void:
	PlaytestNavigation.ridge_cache_claimed = false
	PlaytestNavigation.change_scene(get_tree(), PlaytestNavigation.TOWN_SCENE, "LaunchMenu")
