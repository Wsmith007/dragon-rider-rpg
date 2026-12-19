extends Node2D
## Simple penned cow drawing.

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var breath := sin(_time * 2.0) * 0.8
	draw_circle(Vector2(3, 8), 16, Color(0.08, 0.06, 0.05, 0.3))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18, -6 + breath), Vector2(14, -8 + breath), Vector2(18, 8), Vector2(-16, 10)
	]), Color("#d8d0c4"))
	draw_circle(Vector2(16, -2 + breath), 7, Color("#d8d0c4"))
	draw_circle(Vector2(-6, 0), 4, Color("#6a5344"))
	draw_circle(Vector2(6, 3), 3.2, Color("#6a5344"))
	draw_line(Vector2(-10, 8), Vector2(-11, 16), Color("#5a4030"), 3, true)
	draw_line(Vector2(8, 8), Vector2(9, 16), Color("#5a4030"), 3, true)
	draw_circle(Vector2(19, -4 + breath), 1.3, Color("#211c23"))
