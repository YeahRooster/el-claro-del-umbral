class_name CharacterPuppet
extends Node2D

signal clicked(kind: String)

var kind: String = "boy" # "boy" | "girl" | "chipy" | "buho"
var is_walking: bool = false
var is_speaking: bool = false
var beak_open: bool = false
var facing_left: bool = false

var walk_target: Vector2 = Vector2.ZERO
var walk_speed: float = 235.0
var on_arrive_cb: Callable = Callable()
var anim_time: float = 0.0
var walk_blend: float = 0.0

var visual_root: Node2D
var shadow_poly: Polygon2D
var name_label: Label
var hit_btn: Button

# Articulated joint pivots
var joints: Dictionary = {}
var base_scale: float = 1.0
var tex_size: Vector2 = Vector2(305, 1050)

func setup(p_kind: String, label_text: String, interactive: bool = true) -> void:
	kind = p_kind
	for c in get_children():
		c.queue_free()
	joints.clear()

	# Soft elliptical ground shadow beneath feet
	shadow_poly = Polygon2D.new()
	var s_pts := PackedVector2Array()
	for i in range(20):
		var a := TAU * float(i) / 20.0
		s_pts.append(Vector2(cos(a) * 68.0, sin(a) * 16.0))
	shadow_poly.polygon = s_pts
	shadow_poly.color = Color(0.08, 0.07, 0.05, 0.34)
	shadow_poly.position = Vector2(0, -6)
	add_child(shadow_poly)

	visual_root = Node2D.new()
	add_child(visual_root)

	if kind == "boy" or kind == "girl":
		_build_human_rig(kind)
	elif kind == "chipy":
		_build_chipy_rig()
	elif kind == "buho":
		_build_buho_rig()

	# Character name pill below feet
	name_label = Label.new()
	name_label.text = label_text
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.13, 0.10, 0.86)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	name_label.add_theme_stylebox_override("normal", sb)
	name_label.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	name_label.add_theme_font_size_override("font_size", 15)
	name_label.position = Vector2(-80, 4)
	name_label.custom_minimum_size = Vector2(160, 24)
	add_child(name_label)

	if interactive:
		hit_btn = Button.new()
		hit_btn.flat = true
		hit_btn.focus_mode = Control.FOCUS_NONE
		hit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit_btn.modulate = Color(1, 1, 1, 0)
		hit_btn.size = tex_size
		hit_btn.position = Vector2(-tex_size.x * 0.5, -tex_size.y)
		hit_btn.pressed.connect(func() -> void: clicked.emit(kind))
		visual_root.add_child(hit_btn)

func set_display_name(new_name: String) -> void:
	if name_label:
		name_label.text = new_name

func set_target_height_px(target_h: float) -> void:
	base_scale = target_h / maxf(1.0, tex_size.y)
	_apply_flip_scale()
	if shadow_poly:
		var sw := (target_h / 430.0)
		shadow_poly.scale = Vector2(sw, sw)

func _apply_flip_scale() -> void:
	if visual_root:
		var sx := -base_scale if facing_left else base_scale
		visual_root.scale = Vector2(sx, base_scale)

func _make_joint(parent_node: Node2D, tex_path: String, pivot_uv: Vector2, parent_pivot_uv: Vector2 = Vector2.ZERO, is_root_part: bool = false) -> Node2D:
	var tex: Texture2D = load(tex_path)
	var pivot_px := Vector2(tex_size.x * pivot_uv.x, tex_size.y * pivot_uv.y)
	var j := Node2D.new()
	if is_root_part:
		# Root coordinates: bottom-center of canvas is (0, 0)
		j.position = Vector2(pivot_px.x - tex_size.x * 0.5, pivot_px.y - tex_size.y)
	else:
		var parent_px := Vector2(tex_size.x * parent_pivot_uv.x, tex_size.y * parent_pivot_uv.y)
		j.position = pivot_px - parent_px

	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = false
	spr.position = -pivot_px
	j.add_child(spr)
	parent_node.add_child(j)
	return j

func _build_human_rig(prefix: String) -> void:
	var sample_tex: Texture2D = load("res://assets/rig/%s_torso.png" % prefix)
	tex_size = sample_tex.get_size()

	# Left Leg hierarchy (Hip -> Knee -> Ankle)
	var hip_l := _make_joint(visual_root, "res://assets/rig/%s_thigh_l.png" % prefix, Vector2(0.40, 0.50), Vector2.ZERO, true)
	var knee_l := _make_joint(hip_l, "res://assets/rig/%s_shin_l.png" % prefix, Vector2(0.39, 0.71), Vector2(0.40, 0.50))
	var ankle_l := _make_joint(knee_l, "res://assets/rig/%s_foot_l.png" % prefix, Vector2(0.39, 0.90), Vector2(0.39, 0.71))

	# Right Leg hierarchy (Hip -> Knee -> Ankle)
	var hip_r := _make_joint(visual_root, "res://assets/rig/%s_thigh_r.png" % prefix, Vector2(0.58, 0.50), Vector2.ZERO, true)
	var knee_r := _make_joint(hip_r, "res://assets/rig/%s_shin_r.png" % prefix, Vector2(0.60, 0.71), Vector2(0.58, 0.50))
	var ankle_r := _make_joint(knee_r, "res://assets/rig/%s_foot_r.png" % prefix, Vector2(0.63, 0.90), Vector2(0.60, 0.71))

	# Torso -> Neck/Head & Right Shoulder -> Elbow
	var torso := _make_joint(visual_root, "res://assets/rig/%s_torso.png" % prefix, Vector2(0.50, 0.49), Vector2.ZERO, true)
	var shoulder := _make_joint(torso, "res://assets/rig/%s_arm_upper.png" % prefix, Vector2(0.22, 0.24), Vector2(0.50, 0.49))
	var elbow := _make_joint(shoulder, "res://assets/rig/%s_arm_lower.png" % prefix, Vector2(0.15, 0.395), Vector2(0.22, 0.24))
	var head := _make_joint(torso, "res://assets/rig/%s_head.png" % prefix, Vector2(0.49, 0.195), Vector2(0.50, 0.49))

	joints = {
		"hip_l": hip_l, "knee_l": knee_l, "ankle_l": ankle_l,
		"hip_r": hip_r, "knee_r": knee_r, "ankle_r": ankle_r,
		"torso": torso, "shoulder": shoulder, "elbow": elbow, "head": head
	}

func _build_chipy_rig() -> void:
	var sample_tex: Texture2D = load("res://assets/rig/chipy_body.png")
	tex_size = sample_tex.get_size()

	var tail := _make_joint(visual_root, "res://assets/rig/chipy_tail.png", Vector2(0.56, 0.74), Vector2.ZERO, true)
	var body := _make_joint(visual_root, "res://assets/rig/chipy_body.png", Vector2(0.45, 0.88), Vector2.ZERO, true)
	var head := _make_joint(body, "res://assets/rig/chipy_head.png", Vector2(0.38, 0.48), Vector2(0.45, 0.88))
	joints = {"tail": tail, "body": body, "head": head}

func _build_buho_rig() -> void:
	var sample_tex: Texture2D = load("res://assets/rig/buho_body.png")
	tex_size = sample_tex.get_size()

	var cane := _make_joint(visual_root, "res://assets/rig/buho_cane.png", Vector2(0.24, 0.38), Vector2.ZERO, true)
	var body := _make_joint(visual_root, "res://assets/rig/buho_body.png", Vector2(0.50, 0.88), Vector2.ZERO, true)
	var head := _make_joint(body, "res://assets/rig/buho_head.png", Vector2(0.49, 0.34), Vector2(0.50, 0.88))

	# Add open-beak sprite layer directly inside head joint (steady head, moving beak!)
	var open_spr := Sprite2D.new()
	open_spr.texture = load("res://assets/rig/buho_head_open.png")
	open_spr.centered = false
	open_spr.position = -Vector2(tex_size.x * 0.49, tex_size.y * 0.34)
	open_spr.visible = false
	head.add_child(open_spr)

	joints = {
		"cane": cane, "body": body, "head": head,
		"closed_spr": head.get_child(0), "open_spr": open_spr
	}

func set_beak_open(open_state: bool) -> void:
	beak_open = open_state
	if kind == "buho" and joints.has("open_spr"):
		(joints["open_spr"] as Sprite2D).visible = open_state
		(joints["closed_spr"] as Sprite2D).visible = not open_state

func walk_to(dest: Vector2, target_height: float, arrive_cb: Callable = Callable()) -> void:
	walk_target = dest
	on_arrive_cb = arrive_cb
	if absf(dest.x - position.x) > 4.0:
		facing_left = dest.x < position.x
		_apply_flip_scale()
	is_walking = position.distance_to(dest) > 6.0
	if not is_walking:
		set_target_height_px(target_height)
		if on_arrive_cb.is_valid():
			var cb := on_arrive_cb
			on_arrive_cb = Callable()
			cb.call()
	else:
		set_meta("goal_height", target_height)
		set_meta("start_height", base_scale * tex_size.y)
		set_meta("total_dist", maxf(1.0, position.distance_to(dest)))

func stop_walk() -> void:
	is_walking = false
	on_arrive_cb = Callable()

func _process(delta: float) -> void:
	anim_time += delta

	if is_walking:
		var to_dest := walk_target - position
		var dist := to_dest.length()
		var step := walk_speed * delta
		if dist <= step:
			position = walk_target
			is_walking = false
			if has_meta("goal_height"):
				set_target_height_px(get_meta("goal_height"))
			if on_arrive_cb.is_valid():
				var cb := on_arrive_cb
				on_arrive_cb = Callable()
				cb.call()
		else:
			position += (to_dest / dist) * step
			if has_meta("goal_height"):
				var total_d: float = get_meta("total_dist")
				var prog := clampf(1.0 - (dist / total_d), 0.0, 1.0)
				var h_now := lerpf(get_meta("start_height"), get_meta("goal_height"), prog)
				set_target_height_px(h_now)

	walk_blend = move_toward(walk_blend, 1.0 if is_walking else 0.0, delta * 5.5)

	if kind == "boy" or kind == "girl":
		_animate_human(delta)
	elif kind == "chipy":
		_animate_chipy()
	elif kind == "buho":
		_animate_buho()

func _animate_human(_delta: float) -> void:
	if not joints.has("torso"):
		return
	# Gait cycle frequency (~1.55 strides/sec — natural unhurried human pace)
	var ph := anim_time * 8.4

	# Idle subtle breathing & gestures
	var idle_head := sin(anim_time * 1.5) * 0.032 + (sin(anim_time * 11.0) * 0.045 if is_speaking else 0.0)
	var idle_arm := sin(anim_time * 1.7) * 0.038 + (-0.16 * (0.5 + 0.5 * sin(anim_time * 7.5)) if is_speaking else 0.0)
	var idle_elbow := -0.05 + (-0.22 * (0.5 + 0.5 * sin(anim_time * 7.5)) if is_speaking else 0.0)
	var idle_bob := sin(anim_time * 1.9) * 1.8

	# Realistic multi-joint human gait kinematics (hip, knee bend on lift, ankle flex, arm & elbow swing)
	# Note: visual sprites natively face right; negative rotation swings forward (rightward), positive swings back!
	var stride_l := sin(ph)
	var lift_l := maxf(0.0, cos(ph)) # peaks during forward swing!
	var stride_r := sin(ph + PI)
	var lift_r := maxf(0.0, cos(ph + PI))

	var w_hip_l := -stride_l * 0.30
	var w_knee_l := lift_l * 0.56 + maxf(0.0, stride_l) * 0.10 # knee bends backwards naturally during swing
	var w_ankle_l := -lift_l * 0.24 + stride_l * 0.14

	var w_hip_r := -stride_r * 0.30
	var w_knee_r := lift_r * 0.56 + maxf(0.0, stride_r) * 0.10
	var w_ankle_r := -lift_r * 0.24 + stride_r * 0.14

	var w_shoulder := stride_l * 0.34 # opposite phase to left leg
	var w_elbow := -0.14 - maxf(0.0, -stride_l) * 0.38 # bends forward at elbow!
	var w_torso := 0.04 + sin(ph * 2.0) * 0.018
	var w_head := -0.02 + sin(ph * 2.0 + 0.6) * 0.022
	var w_bob := -absf(cos(ph)) * 6.5

	(joints["hip_l"] as Node2D).rotation = lerpf(0.0, w_hip_l, walk_blend)
	(joints["knee_l"] as Node2D).rotation = lerpf(0.0, w_knee_l, walk_blend)
	(joints["ankle_l"] as Node2D).rotation = lerpf(0.0, w_ankle_l, walk_blend)

	(joints["hip_r"] as Node2D).rotation = lerpf(0.0, w_hip_r, walk_blend)
	(joints["knee_r"] as Node2D).rotation = lerpf(0.0, w_knee_r, walk_blend)
	(joints["ankle_r"] as Node2D).rotation = lerpf(0.0, w_ankle_r, walk_blend)

	(joints["shoulder"] as Node2D).rotation = lerpf(idle_arm, w_shoulder, walk_blend)
	(joints["elbow"] as Node2D).rotation = lerpf(idle_elbow, w_elbow, walk_blend)
	(joints["torso"] as Node2D).rotation = lerpf(0.0, w_torso, walk_blend)
	(joints["head"] as Node2D).rotation = lerpf(idle_head, w_head, walk_blend)

	visual_root.position.y = lerpf(idle_bob, w_bob, walk_blend)

func _animate_chipy() -> void:
	if not joints.has("tail"):
		return
	var tail_spd := 11.5 if is_speaking else 3.8
	var tail_amp := 0.16 if is_speaking else 0.09
	(joints["tail"] as Node2D).rotation = sin(anim_time * tail_spd) * tail_amp
	var head_spd := 13.0 if is_speaking else 2.4
	(joints["head"] as Node2D).rotation = sin(anim_time * head_spd) * (0.075 if is_speaking else 0.06)
	visual_root.position.y = -absf(sin(anim_time * (7.0 if is_speaking else 2.6))) * (3.2 if is_speaking else 1.5)

func _animate_buho() -> void:
	if not joints.has("cane"):
		return
	# Steady dignified posture: no sideways head wobble, gentle breathing & subtle cane gesture
	(joints["head"] as Node2D).rotation = 0.0
	(joints["cane"] as Node2D).rotation = sin(anim_time * (5.2 if is_speaking else 1.4)) * (0.055 if is_speaking else 0.018)
	visual_root.position.y = sin(anim_time * 1.6) * 1.4
