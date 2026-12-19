extends Node2D
## Y-sorted fir with trunk collision handled separately by the town.

const FIR := preload("res://assets/art/ridge_fir.webp")

var height := 90.0
var tint := 1.0


func setup(root: Vector2, tree_height: float, tree_tint: float) -> void:
	position = root
	height = tree_height
	tint = tree_tint


func _draw() -> void:
	draw_circle(Vector2(4, 6), height * 0.16, Color(0.06, 0.05, 0.04, 0.28))
	draw_texture_rect(
		FIR,
		Rect2(Vector2(-height * 0.5, -height * 0.79), Vector2(height, height)),
		false,
		Color(tint, tint, tint, 1)
	)
