class_name ShapeUtil



# Returns the outline of the area's first enabled collision shape, in the area's local space.
static func get_local_polygon(area: Area2D) -> PackedVector2Array:
	for shape in area.get_children():
		if shape is CollisionPolygon2D and not shape.disabled:
			return shape.transform * shape.polygon
	push_warning("No usable collision shape on " + area.name)
	return PackedVector2Array()
	
# Evenly spaced points along the perimeter, each with an INWARD normal.
static func sample_perimeter(polygon: PackedVector2Array, spacing: float, corner_margin := 14.0) -> Array[Dictionary]:
	var perimeter: Array[Dictionary] = []
	var carry := 0.0
	for i in polygon.size():
		var a := polygon[i]
		var b := polygon[(i + 1) % polygon.size()]
		var length := a.distance_to(b)
		if length == 0.0:
			continue
		var dir := (b - a) / length
		var n := dir.orthogonal()
		if not Geometry2D.is_point_in_polygon((a + b) * 0.5 + n, polygon):
			n = -n
		var d := carry
		while d < length:
			# Only keep samples that are away from both ends of this edge.
			if d >= corner_margin and d <= length - corner_margin:
				perimeter.append({"pos": a + dir * d, "normal": n, "tangent": dir})
			d += spacing
		carry = d - length
	return perimeter
