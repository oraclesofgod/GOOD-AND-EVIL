extends Control
## Diagnostic proportion study only. Replace with the approved original 3D character asset.

var body_frame := 2
var stature := 1.0
var skin := Color("#9b684d")
var hair := Color("#29201d")
var hair_style := 0
var outfit := Color("#263b4b")
var head_preset := "head_base_a"
var jaw_width := 0.5
var cheek_fullness := 0.5
var eye_spacing := 0.5
var eye_size := 0.5
var nose_width := 0.5
var lip_fullness := 0.5
var eye_color := Color("#24170f")
var shoulder_scale := 1.0
var torso_scale := 1.0
var leg_scale := 1.0
var hip_scale := 1.0
var arm_scale := 1.0

func _ready() -> void:
	custom_minimum_size = Vector2(360, 520)
	queue_redraw()

func apply_profile(profile: CharacterAppearance) -> void:
	body_frame = profile.body_frame
	stature = profile.stature_scale
	skin = profile.skin_tone
	hair = profile.hair_color
	head_preset = String(profile.head_preset)
	jaw_width = profile.jaw_width
	cheek_fullness = profile.cheek_fullness
	eye_spacing = profile.eye_spacing
	eye_size = profile.eye_size
	nose_width = profile.nose_width
	lip_fullness = profile.lip_fullness
	eye_color = profile.eye_color
	shoulder_scale = profile.shoulder_scale
	torso_scale = profile.torso_scale
	leg_scale = profile.leg_scale
	hip_scale = profile.hip_scale
	arm_scale = profile.arm_scale
	queue_redraw()

func _draw() -> void:
	var s := size
	var cx := s.x * 0.5
		var head_r := minf(s.x * 0.105, 39.0)
	var head_y := s.y * (0.245 - (stature - 1.0) * 0.42)
	var shoulder_w := s.x * (0.19 if body_frame == 0 else 0.17) * shoulder_scale
	var waist_w := s.x * (0.115 if body_frame == 0 else 0.13) * torso_scale
	var hip_w := s.x * (0.15 if body_frame == 0 else 0.17) * hip_scale
	var torso_top := s.y * 0.34
	var torso_bottom := s.y * (0.61 + (stature - 1.0) * 0.18) * torso_scale
	var leg_bottom := s.y * (0.91 + (stature - 1.0) * 0.25) * leg_scale
	draw_rect(Rect2(Vector2.ZERO, s), Color("#111923"), true)
	draw_circle(Vector2(cx, s.y * 0.48), s.x * 0.38, Color("#182635"))
	draw_circle(Vector2(cx, s.y * 0.48), s.x * 0.29, Color("#1d3040"))
	# Temporary silhouette geometry is intentionally a proportion/colour study.
	var head := Vector2(cx, head_y)
	draw_circle(head + Vector2(0, 2), head_r + 2, Color("#070b10"))
	var preset_width := 0.92 if head_preset == "head_strong_a" else (0.82 if head_preset == "head_soft_a" else 0.88)
	var face_width := preset_width * lerpf(0.82, 1.08, jaw_width)
	draw_set_transform(head, 0.0, Vector2(face_width, 1.0))
	draw_circle(Vector2.ZERO, head_r, skin)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var eye_y := head_y + head_r * 0.02
	var eye_offset := head_r * (0.25 + (eye_spacing - 0.5) * 0.22)
	var eye_radius := head_r * (0.045 + eye_size * 0.035)
	
	draw_circle(Vector2(cx - eye_offset, eye_y), eye_radius, eye_color)
	draw_circle(Vector2(cx + eye_offset, eye_y), eye_radius, eye_color)
	var nose_top := Vector2(cx, head_y + head_r * 0.12)
	var nose_bottom := Vector2(cx, head_y + head_r * (0.34 + nose_width * 0.05))
	draw_line(nose_top, nose_bottom, skin.darkened(0.32), maxf(1.2, head_r * (0.035 + nose_width * 0.025)))
	var mouth_width := head_r * (0.18 + lip_fullness * 0.13)
	var mouth_y := head_y + head_r * 0.48
	draw_line(Vector2(cx - mouth_width, mouth_y), Vector2(cx + mouth_width, mouth_y), Color("#673d36"), maxf(1.2, head_r * (0.025 + lip_fullness * 0.035)))
	var cheek_alpha := 0.08 + cheek_fullness * 0.12
	var cheek_color := Color(0.55, 0.22, 0.18, cheek_alpha)
	draw_circle(Vector2(cx - head_r * 0.43, head_y + head_r * 0.28), head_r * 0.16, cheek_color)
	draw_circle(Vector2(cx + head_r * 0.43, head_y + head_r * 0.28), head_r * 0.16, cheek_color)
	var hair_rect := Rect2(cx - head_r, head_y - head_r * 0.72, head_r * 2.0, head_r * 0.72)
	draw_arc(head, head_r, PI, TAU, 32, hair, 8.0, true)
	if hair_style == 1:
		draw_rect(Rect2(cx - head_r * 1.12, head_y - head_r * 0.15, head_r * 0.38, head_r * 1.05), hair, true)
	elif hair_style == 2:
		draw_circle(head + Vector2(0, -head_r * 0.72), head_r * 0.72, hair)
	else:
		draw_arc(head, head_r * 1.02, PI, TAU, 32, hair, head_r * 0.42, true)
	var torso := PackedVector2Array([
		Vector2(cx - shoulder_w, torso_top),
		Vector2(cx + shoulder_w, torso_top),
		Vector2(cx + hip_w, torso_bottom),
		Vector2(cx - hip_w, torso_bottom)
	])
	draw_colored_polygon(torso, outfit)
	draw_line(Vector2(cx, torso_top + 8), Vector2(cx, torso_bottom - 4), Color("#ffffff22"), 1.0)
	# Arms
	draw_line(Vector2(cx - shoulder_w, torso_top + 8), Vector2(cx - shoulder_w * 1.38, torso_bottom - 12), skin.darkened(0.08), 13.0 * arm_scale)
	draw_line(Vector2(cx + shoulder_w, torso_top + 8), Vector2(cx + shoulder_w * 1.38, torso_bottom - 12), skin.darkened(0.08), 13.0)
	# Legs
	var leg_gap := s.x * 0.045
	draw_line(Vector2(cx - leg_gap, torso_bottom), Vector2(cx - leg_gap * 1.5, leg_bottom), Color("#303b48"), s.x * 0.085 * leg_scale)
	draw_line(Vector2(cx + leg_gap, torso_bottom), Vector2(cx + leg_gap * 1.5, leg_bottom), Color("#303b48"), s.x * 0.085)
	draw_line(Vector2(cx - leg_gap * 1.5, leg_bottom), Vector2(cx - leg_gap * 1.5 - 12, leg_bottom), Color("#0b1119"), 10.0)
	draw_line(Vector2(cx + leg_gap * 1.5, leg_bottom), Vector2(cx + leg_gap * 1.5 + 12, leg_bottom), Color("#0b1119"), 10.0)
	draw_string(ThemeDB.fallback_font, Vector2(18, s.y - 26), "PROPORTION STUDY  /  NOT FINAL CHARACTER ART", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#9aabbc"))
