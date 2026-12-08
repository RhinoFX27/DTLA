extends Line2D
class_name MapTentacle

var polygon: PackedVector2Array
var base: Vector2
var normal: Vector2
var tangent: Vector2
var max_length := 60.0
var segments := 14
var wiggle := 8.0
var speed := 4.0
var grow := 0.0
var rand_phase := randf() * TAU

func _ready() -> void:
	width = 6.0
	begin_cap_mode = Line2D.LINE_CAP_ROUND
	end_cap_mode = Line2D.LINE_CAP_ROUND
	joint_mode = Line2D.LINE_JOINT_ROUND
	default_color = Color.INDIGO
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0.05))
	width_curve = curve

func _process(delta: float) -> void:
	rand_phase += delta * speed
	var pts := PackedVector2Array()
	for k in segments + 1:
		var f := float(k) / segments
		var s := f * max_length * grow
		var sway := sin(rand_phase + f * 4.0) * wiggle * f * grow
		var p := base + normal * s + tangent * sway
		if k > 0 and not Geometry2D.is_point_in_polygon(p, polygon):
			break
		pts.append(p)
	points = pts
