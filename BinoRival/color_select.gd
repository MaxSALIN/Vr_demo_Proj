
@tool
extends MeshInstance3D

@export var left_color: Color = Color.REBECCA_PURPLE:
	set(value):
		left_color = value
		update_shader_colors()


@export_group("CIELAB Color Difference")

# Perceptual distance between the two colors (Delta E 76).
@export_range(0.0, 100.0, 0.5)
var color_difference: float = 40.0:
	set(value):
		color_difference = value
		update_shader_colors()

# Direction of the color change in the a*b* plane.
@export_range(0.0, 360.0, 1.0)
var color_direction: float = 45.0:
	set(value):
		color_direction = value
		update_shader_colors()


var right_color: Color


func _ready() -> void:
	update_shader_colors()


func update_shader_colors() -> void:
	calculate_second_color()

	var mat = get_active_material(0) as ShaderMaterial

	if mat == null:
		return

	mat.set_shader_parameter("left_color", left_color)
	mat.set_shader_parameter("right_color", right_color)


# --------------------------------------------------
# COLOR CALCULATION
# --------------------------------------------------

func calculate_second_color() -> void:

	# Convert original color to CIELAB.
	var lab = rgb_to_lab(left_color)

	var L = lab.x
	var a = lab.y
	var b = lab.z

	# Calculate the direction of the color difference.
	var angle = deg_to_rad(color_direction)

	var delta_a = color_difference * cos(angle)
	var delta_b = color_difference * sin(angle)

	# Modify a* and b*, keeping lightness unchanged.
	var new_a = a + delta_a
	var new_b = b + delta_b

	# Convert modified Lab back to RGB.
	right_color = lab_to_rgb(Vector3(L, new_a, new_b))

	print("Left color: ", left_color)
	print("Right color: ", right_color)


# --------------------------------------------------
# RGB TO CIELAB
# Assumes input RGB values are linear.
# Uses D65 reference white.
# --------------------------------------------------

func rgb_to_lab(color: Color) -> Vector3:

	var r = color.r
	var g = color.g
	var b = color.b

	# Linear RGB to XYZ (D65).
	var x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047
	var y = (0.2126729 * r + 0.7151522 * g + 0.0721750 * b)
	var z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883

	var fx = lab_f(x)
	var fy = lab_f(y)
	var fz = lab_f(z)

	var L = 116.0 * fy - 16.0
	var a = 500.0 * (fx - fy)
	var lab_b = 200.0 * (fy - fz)

	return Vector3(L, a, lab_b)


func lab_f(t: float) -> float:

	if t > 0.008856451679:
		return pow(t, 1.0 / 3.0)

	return (903.2962963 * t + 16.0) / 116.0


# --------------------------------------------------
# CIELAB TO RGB
# --------------------------------------------------

func lab_to_rgb(lab: Vector3) -> Color:

	var L = lab.x
	var a = lab.y
	var b = lab.z

	var fy = (L + 16.0) / 116.0
	var fx = fy + a / 500.0
	var fz = fy - b / 200.0

	var x = 0.95047 * lab_f_inverse(fx)
	var y = lab_f_inverse(fy)
	var z = 1.08883 * lab_f_inverse(fz)

	# XYZ to linear RGB.
	var r =  3.2404542 * x - 1.5371385 * y - 0.4985314 * z
	var g = -0.9692660 * x + 1.8760108 * y + 0.0415560 * z
	var blue = 0.0556434 * x - 0.2040259 * y + 1.0572252 * z

	# Clamp values to the RGB gamut.
	r = clamp(r, 0.0, 1.0)
	g = clamp(g, 0.0, 1.0)
	blue = clamp(blue, 0.0, 1.0)

	return Color(r, g, blue, left_color.a)


func lab_f_inverse(t: float) -> float:

	var t3 = t * t * t

	if t3 > 0.008856451679:
		return t3

	return (116.0 * t - 16.0) / 903.2962963
