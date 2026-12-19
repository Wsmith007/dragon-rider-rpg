extends Polygon2D
## Draws the complete weapon at the existing animated grip origin.

enum Form { DAGGER, SWORD, POLEARM, HAMMER }

const EDGE := Color("#d8dedc")
const STEEL := Color("#78909b")
const DARK := Color("#29323a")
const BRASS := Color("#c69a59")
const LEATHER := Color("#6e4334")

var _form := Form.SWORD


func set_form(form: Form) -> void:
	_form = form
	queue_redraw()


func _draw() -> void:
	match _form:
		Form.DAGGER:
			_grip(-2, 8)
			_inlay([Vector2(-3, -3), Vector2(-2, -13), Vector2(0, -18),
				Vector2(2, -13), Vector2(3, -3)], STEEL)
			draw_line(Vector2(0, -5), Vector2(0, -16), EDGE, 1.3, true)
			_guard(5, -2)
		Form.SWORD:
			_grip(-3, 11)
			_inlay([Vector2(-4, -5), Vector2(-3, -26), Vector2(0, -32),
				Vector2(3, -26), Vector2(4, -5)], STEEL)
			draw_polyline(PackedVector2Array([Vector2(-3, -6), Vector2(-2.6, -25), Vector2(0, -30)]), EDGE, 1.5, true)
			draw_line(Vector2(1, -8), Vector2(1, -24), DARK.lightened(0.16), 1, true)
			_guard(7, -4)
			draw_circle(Vector2(0, 11), 2.6, BRASS, true)
		Form.POLEARM:
			_grip(-22, 26)
			_inlay([Vector2(-3, -18), Vector2(-6, -27), Vector2(0, -46),
				Vector2(6, -27), Vector2(3, -18)], STEEL)
			draw_line(Vector2(0, -20), Vector2(0, -43), EDGE, 1.5, true)
			_guard(4, -19)
			draw_line(Vector2(-1.7, 23), Vector2(1.7, 23), BRASS, 2.5, true)
		Form.HAMMER:
			_grip(-24, 16)
			_inlay([Vector2(-10, -18), Vector2(-12, -22), Vector2(-10, -29),
				Vector2(9, -29), Vector2(12, -24), Vector2(9, -18)], STEEL.darkened(0.18))
			draw_line(Vector2(-9, -27), Vector2(8, -27), EDGE, 1.6, true)
			draw_line(Vector2(-6, -19), Vector2(-6, -27), BRASS, 2.0, true)
			draw_line(Vector2(6, -19), Vector2(6, -27), BRASS, 2.0, true)
			draw_circle(Vector2(0, -23), 2, DARK, true)


func _grip(top: float, bottom: float) -> void:
	draw_line(Vector2(0, top), Vector2(0, bottom), DARK, 5.2, true)
	draw_line(Vector2(0, top), Vector2(0, bottom), LEATHER, 3.2, true)
	for band in range(int(maxf(0, top)), int(bottom), 3):
		draw_line(Vector2(-1.5, band), Vector2(1.2, band + 1.0), LEATHER.lightened(0.37), 1, true)


func _guard(half_width: float, y: float) -> void:
	draw_line(Vector2(-half_width, y + 2), Vector2(half_width, y + 2), DARK, 4, true)
	draw_line(Vector2(-half_width, y + 1), Vector2(half_width, y + 1), BRASS, 2.4, true)
	draw_circle(Vector2(0, y), 2.6, BRASS.lightened(0.3), true)


func _inlay(points: Array, color_value: Color) -> void:
	var outline := PackedVector2Array(points)
	draw_colored_polygon(outline, color_value)
	outline.append(outline[0])
	draw_polyline(outline, DARK, 1.4, true)
