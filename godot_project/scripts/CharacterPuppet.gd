class_name CharacterPuppet
extends Node2D

signal clicked(kind: String)
signal jump_started(pos: Vector2)
signal jump_landed(pos: Vector2)

var kind: String = "boy" # "boy" | "girl" | "chipy" | "buho"
var is_walking: bool = false
var is_jumping: bool = false
var is_speaking: bool = false
var beak_open: bool = false
var facing_left: bool = false

var walk_target: Vector2 = Vector2.ZERO
var walk_speed: float = 225.0
var jump_start: Vector2 = Vector2.ZERO
var jump_elapsed: float = 0.0
var jump_duration: float = 0.54
var path_queue: Array = []
var on_arrive_cb: Callable = Callable()
var anim_time: float = 0.0

var visual_root: Node2D
var idle_rig_root: Node2D
var walk_sprite: AnimatedSprite2D
var shadow_poly: Polygon2D
var name_label: Label
var hit_btn: Button

var joints: Dictionary = {}
var base_scale: float = 1.0
var tex_size: Vector2 = Vector2(305, 1050)

func setup(p_kind: String, label_text: String, interactive: bool = true) -> void:
	kind = p_kind
	for c in get_children():
		c.queue_free()
	joints.clear()
	walk_sprite = null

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

	idle_rig_root = Node2D.new()
	visual_root.add_child(idle_rig_root)

	if kind == "boy" or kind == "girl":
		_build_human_rig(kind)
		_build_side_walk_sprite(kind)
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

func _build_side_walk_sprite(prefix: String) -> void:
	var frames := SpriteFrames.new()
	frames.add_animation("walk")
	frames.set_animation_loop("walk", true)
	frames.set_animation_speed("walk", 6.6)
	for i in range(4):
		frames.add_frame("walk", load("res://assets/walk/%s_walk_%d.png" % [prefix, i]))

	walk_sprite = AnimatedSprite2D.new()
	walk_sprite.sprite_frames = frames
	walk_sprite.centered = false
	# Walk canvas is 560x1050 with feet aligned at y=1040 and torso centered at x=280
	walk_sprite.position = Vector2(-280.0, -1042.0)
	walk_sprite.visible = false
	visual_root.add_child(walk_sprite)

func _build_human_rig(prefix: String) -> void:
	var sample_tex: Texture2D = load("res://assets/rig/%s_torso.png" % prefix)
	tex_size = sample_tex.get_size()

	var hip_l := _make_joint(idle_rig_root, "res://assets/rig/%s_thigh_l.png" % prefix, Vector2(0.40, 0.50), Vector2.ZERO, true)
	var knee_l := _make_joint(hip_l, "res://assets/rig/%s_shin_l.png" % prefix, Vector2(0.39, 0.71), Vector2(0.40, 0.50))
	var ankle_l := _make_joint(knee_l, "res://assets/rig/%s_foot_l.png" % prefix, Vector2(0.39, 0.90), Vector2(0.39, 0.71))

	var hip_r := _make_joint(idle_rig_root, "res://assets/rig/%s_thigh_r.png" % prefix, Vector2(0.58, 0.50), Vector2.ZERO, true)
	var knee_r := _make_joint(hip_r, "res://assets/rig/%s_shin_r.png" % prefix, Vector2(0.60, 0.71), Vector2(0.58, 0.50))
	var ankle_r := _make_joint(knee_r, "res://assets/rig/%s_foot_r.png" % prefix, Vector2(0.63, 0.90), Vector2(0.60, 0.71))

	var torso := _make_joint(idle_rig_root, "res://assets/rig/%s_torso.png" % prefix, Vector2(0.50, 0.49), Vector2.ZERO, true)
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

	var tail := _make_joint(idle_rig_root, "res://assets/rig/chipy_tail.png", Vector2(0.56, 0.74), Vector2.ZERO, true)
	var body := _make_joint(idle_rig_root, "res://assets/rig/chipy_body.png", Vector2(0.45, 0.88), Vector2.ZERO, true)
	var head := _make_joint(body, "res://assets/rig/chipy_head.png", Vector2(0.38, 0.48), Vector2(0.45, 0.88))
	joints = {"tail": tail, "body": body, "head": head}

func _build_buho_rig() -> void:
	var sample_tex: Texture2D = load("res://assets/rig/buho_body.png")
	tex_size = sample_tex.get_size()

	var cane := _make_joint(idle_rig_root, "res://assets/rig/buho_cane.png", Vector2(0.24, 0.38), Vector2.ZERO, true)
	var body := _make_joint(idle_rig_root, "res://assets/rig/buho_body.png", Vector2(0.50, 0.88), Vector2.ZERO, true)
	var head := _make_joint(body, "res://assets/rig/buho_head.png", Vector2(0.49, 0.34), Vector2(0.50, 0.88))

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

func _set_walking_visual(walking_now: bool) -> void:
	is_walking = walking_now
	if walk_sprite != null:
		walk_sprite.visible = walking_now
		idle_rig_root.visible = not walking_now
		if walking_now:
			if not walk_sprite.is_playing():
				walk_sprite.play("walk")
		else:
			walk_sprite.stop()

func set_facing_left(face_l: bool) -> void:
	facing_left = face_l
	_apply_flip_scale()

func walk_to(dest: Vector2, target_height: float, arrive_cb: Callable = Callable()) -> void:
	walk_path([{"pos": dest, "height": target_height, "jump": false}], arrive_cb)

func walk_path(steps: Array, arrive_cb: Callable = Callable()) -> void:
	path_queue = steps.duplicate()
	on_arrive_cb = arrive_cb
	is_jumping = false
	if visual_root:
		visual_root.position.y = 0.0
	_begin_next_path_step()

func _begin_next_path_step() -> void:
	if path_queue.is_empty():
		is_jumping = false
		_set_walking_visual(false)
		if visual_root:
			visual_root.position.y = 0.0
		if on_arrive_cb.is_valid():
			var cb := on_arrive_cb
			on_arrive_cb = Callable()
			cb.call()
		return

	var step: Dictionary = path_queue.pop_front()
	var dest: Vector2 = step["pos"]
	var target_height: float = step["height"]
	var do_jump: bool = step.get("jump", false)
	walk_target = dest

	if absf(dest.x - position.x) > 4.0:
		facing_left = dest.x < position.x
		_apply_flip_scale()

	var dist := position.distance_to(dest)
	if dist <= 6.0 and not do_jump:
		position = dest
		set_target_height_px(target_height)
		_begin_next_path_step()
		return

	set_meta("goal_height", target_height)
	set_meta("start_height", base_scale * tex_size.y)
	set_meta("total_dist", maxf(1.0, dist))

	if do_jump:
		is_jumping = true
		is_walking = true
		jump_start = position
		jump_elapsed = 0.0
		jump_duration = clampf(dist / 520.0, 0.44, 0.62)
		if walk_sprite != null:
			walk_sprite.visible = true
			idle_rig_root.visible = false
			walk_sprite.stop()
			walk_sprite.frame = 1
		jump_started.emit(position)
	else:
		is_jumping = false
		_set_walking_visual(true)

func stop_walk() -> void:
	path_queue.clear()
	is_jumping = false
	if visual_root:
		visual_root.position.y = 0.0
	_set_walking_visual(false)
	on_arrive_cb = Callable()

func _process(delta: float) -> void:
	anim_time += delta

	if is_jumping:
		jump_elapsed += delta
		var t := clampf(jump_elapsed / maxf(0.05, jump_duration), 0.0, 1.0)
		position = jump_start.lerp(walk_target, t)
		var h_now := lerpf(get_meta("start_height"), get_meta("goal_height"), t)
		set_target_height_px(h_now)
		var arc := sin(t * PI) * 96.0
		if visual_root:
			visual_root.position.y = -arc
		if walk_sprite != null:
			if t < 0.14:
				walk_sprite.frame = 1
			elif t < 0.84:
				walk_sprite.frame = 0
			else:
				walk_sprite.frame = 3
		if shadow_poly:
			var sw := (h_now / 430.0) * (1.0 - 0.38 * sin(t * PI))
			shadow_poly.scale = Vector2(sw, sw)
		if t >= 1.0:
			is_jumping = false
			if visual_root:
				visual_root.position.y = 0.0
			set_target_height_px(get_meta("goal_height"))
			jump_landed.emit(position)
			_begin_next_path_step()
		return

	if is_walking:
		var to_dest := walk_target - position
		var dist := to_dest.length()
		var step := walk_speed * delta
		if dist <= step:
			position = walk_target
			if has_meta("goal_height"):
				set_target_height_px(get_meta("goal_height"))
			_begin_next_path_step()
		else:
			position += (to_dest / dist) * step
			if has_meta("goal_height"):
				var total_d: float = get_meta("total_dist")
				var prog := clampf(1.0 - (dist / total_d), 0.0, 1.0)
				var h_now := lerpf(get_meta("start_height"), get_meta("goal_height"), prog)
				set_target_height_px(h_now)

	if kind == "boy" or kind == "girl":
		_animate_human_idle()
	elif kind == "chipy":
		_animate_chipy()
	elif kind == "buho":
		_animate_buho()

func _animate_human_idle() -> void:
	if is_walking:
		# Subtle organic step cadence bob on top of the drawn 4-frame side walk cycle
		visual_root.position.y = -absf(sin(anim_time * 10.3)) * 2.2
		return
	if not joints.has("torso"):
		return
	var idle_head := sin(anim_time * 1.5) * 0.030 + (sin(anim_time * 11.0) * 0.045 if is_speaking else 0.0)
	var idle_arm := sin(anim_time * 1.7) * 0.035 + (-0.16 * (0.5 + 0.5 * sin(anim_time * 7.5)) if is_speaking else 0.0)
	var idle_elbow := -0.04 + (-0.22 * (0.5 + 0.5 * sin(anim_time * 7.5)) if is_speaking else 0.0)
	var idle_bob := sin(anim_time * 1.9) * 1.6

	(joints["shoulder"] as Node2D).rotation = idle_arm
	(joints["elbow"] as Node2D).rotation = idle_elbow
	(joints["head"] as Node2D).rotation = idle_head
	visual_root.position.y = idle_bob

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
	(joints["head"] as Node2D).rotation = 0.0
	(joints["cane"] as Node2D).rotation = sin(anim_time * (5.2 if is_speaking else 1.4)) * (0.055 if is_speaking else 0.018)
	visual_root.position.y = sin(anim_time * 1.6) * 1.4
