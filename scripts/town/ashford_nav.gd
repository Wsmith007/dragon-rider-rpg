extends NavigationRegion2D
## Walkable Ashford mesh with holes for buildings, fences, and obstacles.


func build() -> void:
	var nav := NavigationPolygon.new()
	nav.add_outline(PackedVector2Array([
		Vector2(-1090, -910), Vector2(1090, -910), Vector2(1090, 910), Vector2(-1090, 910)
	]))
	for rect in _hole_rects():
		nav.add_outline(PackedVector2Array([
			rect.position,
			Vector2(rect.end.x, rect.position.y),
			rect.end,
			Vector2(rect.position.x, rect.end.y),
		]))
	var source := NavigationMeshSourceGeometryData2D.new()
	NavigationServer2D.parse_source_geometry_data(nav, source, self)
	NavigationServer2D.bake_from_source_geometry_data(nav, source)
	navigation_polygon = nav


func _hole_rects() -> Array[Rect2]:
	var holes: Array[Rect2] = []
	for building in AshfordLayout.BUILDINGS:
		holes.append((building["rect"] as Rect2).grow(6.0))
	for fence in AshfordLayout.FENCES:
		holes.append((fence as Rect2).grow(2.0))
	for rock in AshfordLayout.ROCKS:
		holes.append((rock as Rect2).grow(4.0))
	holes.append(Rect2(AshfordLayout.FOUNTAIN - Vector2(30, 24), Vector2(60, 48)))
	holes.append(AshfordLayout.STREAM.grow(4.0))
	return holes
