extends Control
## Diagnostic proportion study only. Replace with the approved original 3D character asset.

var body_frame := 2
var stature := 1.0
var skin := Color("#9b684d")
var hair := Color("#29201d")
var hair_style := 0
var outfit := Color("#263b4b")
var head_preset := "head_base_a"

func _ready() -> void:
	custom_minimum_size = Vector2(360, 520)
	queue_redraw()

func apply_profile(profile: CharacterAppearance) -> void:
	body_frame = profile.body_frame
	stature = profile.stature_scale
	skin = profile.skin_tone
	hair = profile.hair_color
	head_preset = String(profile.head_preset)
	queue_redraw()

func _draw() -> void:
	var s := size
	var cx := s.x * 0.5
	var scale_y := stature
	var head_r := minf(s.x * 0.105, 39.0)
	var head_y := s.y * (0.245 - (stature - 1.0) * 0.42)
	var shoulder_w := s.x * (0.19 if body_frame == 0 else 0.17)
	var waist_w := s.x * (0.115 if body_frame == 0 else 0.13)
	var hip_w := s.x * (0.15 if body_frame == 0 else 0.17)
	var torso_top := s.y * 0.34
	var torso_bottom := s.y * (0.61 + (stature - 1.0) * 0.18)
	var leg_bottom := s.y * (0.91 + (stature - 1.0) * 0.25)
		draw_rect(Rect2(Vector2.ZERO, s), Color("#111923"), true)
	draw_circle(Vector2(cx, s.y * 0.48), s.x * 0.38, Color("#182635"))
	draw_circle(Vector2(cx, s.y * 0.48), s.x * 0.29, Color("#1d3040"))
	# Temporary silhouette geometry is intentionally a proportion/colour study.
	var head := Vector2(cx, head_y)
	draw_circle(head + Vector2(0, 2), head_r + 2, Color("#070b10"))
	var face_width := 0.92 if head_preset == "head_strong_a" else (0.82 if head_preset == "head_soft_a" else 0.88)\n\tdraw_set_transform(head, 0.0, Vector2(face_width, 1.0))\n\tdraw_circle(Vector2.ZERO, head_r, skin)\n\tdraw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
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
		Vector2(cx + waist_w, torso_bottom),
		Vector2(cx - waist_w, torso_bottom)
	])
	draw_colored_polygon(torso, outfit)
	draw_line(Vector2(cx, torso_top + 8), Vector2(cx, torso_bottom - 4), Color("#ffffff22"), 1.0)
	# Arms
	draw_line(Vector2(cx - shoulder_w, torso_top + 8), Vector2(cx - shoulder_w * 1.38, torso_bottom - 12), skin.darkened(0.08), 13.0)
	draw_line(Vector2(cx + shoulder_w, torso_top + 8), Vector2(cx + shoulder_w * 1.38, torso_bottom - 12), skin.darkened(0.08), 13.0)
	# Legs
	var leg_gap := s.x * 0.045
	draw_line(Vector2(cx - leg_gap, torso_bottom), Vector2(cx - leg_gap * 1.5, leg_bottom), Color("#303b48"), s.x * 0.085)
	draw_line(Vector2(cx + leg_gap, torso_bottom), Vector2(cx + leg_gap * 1.5, leg_bottom), Color("#303b48"), s.x * 0.085)
	draw_line(Vector2(cx - leg_gap * 1.5, leg_bottom), Vector2(cx - leg_gap * 1.5 - 12, leg_bottom), Color("#0b1119"), 10.0)
	draw_line(Vector2(cx + leg_gap * 1.5, leg_bottom), Vector2(cx + leg_gap * 1.5 + 12, leg_bottom), Color("#0b1119"), 10.0)
	draw_string(ThemeDB.fallback_font, Vector2(18, s.y - 26), "PROPORTION STUDY  /  NOT FINAL CHARACTER ART", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#9aabbc"))
