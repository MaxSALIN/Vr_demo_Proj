@tool
extends MeshInstance3D
@export var left_color : Color =Color.REBECCA_PURPLE :
	set(value):
		left_color = value
		update_shader_colors()

var right_color : Color


@export_group("Experimental parameters")

# Red starting color
@export var rq1: float = 22.50 :
	set(value):
		rq1 = value
		update_shader_colors()
@export var rq3: float = 30.50:
	set(value):
		rq1 = value
		update_shader_colors()

# Green starting color
@export var gq1: float = 22.20:
	set(value):
		rq1 = value
		update_shader_colors()
@export var gq3: float = 32.92:
	set(value):
		rq1 = value
		update_shader_colors()

# Blue starting color
@export var bq1: float = 18.65:
	set(value):
		rq1 = value
		update_shader_colors()
@export var bq3: float = 30.73:
	set(value):
		rq1 = value
		update_shader_colors()

func _ready() -> void:
	randomize()
	update_shader_colors()

func update_shader_colors() -> void:
	
	var suitable_colors = select_suitable_colors()

	if suitable_colors.is_empty():
		print("No suitable colors found!")
		return

	right_color = suitable_colors.pick_random()	
	
	var mat = get_active_material(0) as ShaderMaterial

	if mat == null:
		return
	print("Updating shader colors")
	print("Left: ", left_color)
	print("Right: ", right_color)
	mat.set_shader_parameter("left_color", left_color)
	mat.set_shader_parameter("right_color", right_color)
	

func calculate_suitable_range() -> Vector2:

	var r = left_color.r
	var g = left_color.g
	var b = left_color.b

	var total = r + g + b

	var r_ratio = 1.0 / 3.0
	var g_ratio = 1.0 / 3.0
	var b_ratio = 1.0 / 3.0

	if total > 0.0001:
		r_ratio = r / total
		g_ratio = g / total
		b_ratio = b / total

	var delta_eq1 = (r_ratio * rq1 + g_ratio * gq1 + b_ratio * bq1)

	var delta_eq3 = (r_ratio * rq3 + g_ratio * gq3 + b_ratio * bq3)

	return Vector2(delta_eq1, delta_eq3)


func generate_candidate_colors() -> Array[Color]:
	var candidates: Array[Color] = []
	for i in range(10000):
		var candidate = Color(randf(), randf(), randf(), 1.0)
		candidates.append(candidate)
		
	return candidates


func select_suitable_colors() -> Array[Color]:

	var suitable_colors: Array[Dictionary] = []

	var suitable_range = calculate_suitable_range()
	var delta_min = suitable_range.x
	var delta_max = suitable_range.y

	var left_color_lab = rgb_to_cielab(left_color)

	var candidates = generate_candidate_colors()

	for candidate in candidates:

		var candidate_lab = rgb_to_cielab(candidate)

		var delta_e = ciede2000(left_color_lab, candidate_lab)

		if delta_e >= delta_min and delta_e <= delta_max:

			suitable_colors.append({
				"color": candidate,
				"delta_e": delta_e
			})

	suitable_colors.sort_custom(
		func(a, b):
			return a["delta_e"] < b["delta_e"]
	)

	var result: Array[Color] = []

	var count = min(100, suitable_colors.size())

	for i in range(count):
		result.append(suitable_colors[i]["color"])

	return result
	
func ciede2000(lab1: Vector3, lab2: Vector3) -> float:

	var L1 = lab1.x
	var a1 = lab1.y
	var b1 = lab1.z

	var L2 = lab2.x
	var a2 = lab2.y
	var b2 = lab2.z

	var C1 = sqrt(a1 * a1 + b1 * b1)
	var C2 = sqrt(a2 * a2 + b2 * b2)

	var C_bar = (C1 + C2) / 2.0

	var G = 0.5 * (
		1.0 - sqrt(
			pow(C_bar, 7.0) /
			(pow(C_bar, 7.0) + pow(25.0, 7.0))
		)
	)

	var a1p = (1.0 + G) * a1
	var a2p = (1.0 + G) * a2

	var C1p = sqrt(a1p * a1p + b1 * b1)
	var C2p = sqrt(a2p * a2p + b2 * b2)

	var h1p = rad_to_deg(atan2(b1, a1p))
	var h2p = rad_to_deg(atan2(b2, a2p))

	if h1p < 0.0:
		h1p += 360.0

	if h2p < 0.0:
		h2p += 360.0

	var delta_Lp = L2 - L1
	var delta_Cp = C2p - C1p

	var delta_hp = h2p - h1p

	if C1p * C2p == 0.0:
		delta_hp = 0.0
	elif delta_hp > 180.0:
		delta_hp -= 360.0
	elif delta_hp < -180.0:
		delta_hp += 360.0

	var delta_Hp = 2.0 * sqrt(C1p * C2p) * sin(deg_to_rad(delta_hp / 2.0))

	var L_bar = (L1 + L2) / 2.0
	var C_bar_p = (C1p + C2p) / 2.0

	var h_bar = h1p + h2p

	if C1p * C2p == 0.0:
		h_bar = h1p + h2p
	elif abs(h1p - h2p) <= 180.0:
		h_bar = (h1p + h2p) / 2.0
	elif h1p + h2p < 360.0:
		h_bar = (h1p + h2p + 360.0) / 2.0
	else:
		h_bar = (h1p + h2p - 360.0) / 2.0

	var T = (
		1.0
		- 0.17 * cos(deg_to_rad(h_bar - 30.0))
		+ 0.24 * cos(deg_to_rad(2.0 * h_bar))
		+ 0.32 * cos(deg_to_rad(3.0 * h_bar + 6.0))
		- 0.20 * cos(deg_to_rad(4.0 * h_bar - 63.0))
	)

	var delta_theta = 30.0 * exp(
		-pow((h_bar - 275.0) / 25.0, 2.0)
	)

	var R_C = 2.0 * sqrt(
		pow(C_bar_p, 7.0) /
		(pow(C_bar_p, 7.0) + pow(25.0, 7.0))
	)

	var S_L = 1.0 + (
		0.015 * pow(L_bar - 50.0, 2.0) /
		sqrt(20.0 + pow(L_bar - 50.0, 2.0))
	)

	var S_C = 1.0 + 0.045 * C_bar_p
	var S_H = 1.0 + 0.015 * C_bar_p * T

	var R_T = -sin(deg_to_rad(2.0 * delta_theta)) * R_C

	var term_L = delta_Lp / S_L
	var term_C = delta_Cp / S_C
	var term_H = delta_Hp / S_H

	var delta_E = sqrt(
		term_L * term_L +
		term_C * term_C +
		term_H * term_H +
		R_T * term_C * term_H
	)

	return delta_E

# Convert sRGB (0-1) to CIELAB (D65)
func rgb_to_cielab(color: Color) -> Vector3:

	# STEP 1: sRGB -> Linear RGB

	var r = srgb_to_linear(color.r)
	var g = srgb_to_linear(color.g)
	var b = srgb_to_linear(color.b)

	# STEP 2: Linear RGB -> XYZ (D65)

	var x = 0.4124564 * r + 0.3575761 * g + 0.1804375 * b
	var y = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b
	var z = 0.0193339 * r + 0.1191920 * g + 0.9503041 * b

	# Normalize using D65 reference white

	x /= 0.95047
	y /= 1.00000
	z /= 1.08883

	# STEP 3: XYZ -> CIELAB

	var fx = xyz_to_lab_f(x)
	var fy = xyz_to_lab_f(y)
	var fz = xyz_to_lab_f(z)

	var L = 116.0 * fy - 16.0
	var a = 500.0 * (fx - fy)
	var lab_b = 200.0 * (fy - fz)

	return Vector3(L, a, lab_b)


# Remove sRGB gamma correction
func srgb_to_linear(value: float) -> float:

	if value <= 0.04045:
		return value / 12.92

	return pow((value + 0.055) / 1.055, 2.4)


# XYZ -> CIELAB helper function
func xyz_to_lab_f(value: float) -> float:

	var epsilon = 216.0 / 24389.0
	var kappa = 24389.0 / 27.0

	if value > epsilon:
		return pow(value, 1.0 / 3.0)

	return (kappa * value + 16.0) / 116.0
