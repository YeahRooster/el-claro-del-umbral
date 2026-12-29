class_name AmbientVFX
extends Node2D

var leaf_textures: Array[Texture2D] = []
var bird_frames: SpriteFrames
var current_scene: String = "claro_dia"

var leaves: Array = []
var birds: Array = []
var dust_motes: Array = []
var splash_drops: Array = []

var leaf_timer: float = 0.4
var bird_timer: float = 1.8

func _ready() -> void:
	for i in range(1, 4):
		leaf_textures.append(load("res://assets/vfx/hoja_%d.png" % i))

	bird_frames = SpriteFrames.new()
	bird_frames.add_animation("flap")
	bird_frames.set_animation_loop("flap", true)
	bird_frames.set_animation_speed("flap", 11.5)
	for i in range(6):
		bird_frames.add_frame("flap", load("res://assets/vfx/bird_%d.png" % i))

	bird_frames.add_animation("glide")
	bird_frames.set_animation_loop("glide", true)
	bird_frames.set_animation_speed("glide", 2.0)
	bird_frames.add_frame("glide", load("res://assets/vfx/bird_2.png"))

	set_scene_mode("claro_dia")

func set_scene_mode(scene_name: String) -> void:
	current_scene = scene_name
	for item in leaves:
		(item["node"] as Node).queue_free()
	leaves.clear()

	for item in birds:
		(item["node"] as Node).queue_free()
	birds.clear()

	for item in dust_motes:
		(item["node"] as Node).queue_free()
	dust_motes.clear()

	for item in splash_drops:
		(item["node"] as Node).queue_free()
	splash_drops.clear()

	if scene_name.begins_with("cabana"):
		_spawn_cabin_dust(scene_name.ends_with("noche"))
	elif scene_name == "claro_dia" or scene_name == "compuerta_dia" or scene_name.begins_with("invernadero"):
		# Pre-seed a few leaves already falling so the forest feels alive immediately
		for _i in range(5):
			_spawn_leaf(randf_range(80.0, 680.0))
		_spawn_bird_flock()

func trigger_water_splash(origin: Vector2) -> void:
	for _i in range(28):
		var drop := Polygon2D.new()
		var rad := randf_range(3.0, 7.5)
		drop.polygon = PackedVector2Array([
			Vector2(-rad, 0), Vector2(0, -rad), Vector2(rad, 0), Vector2(0, rad)
		])
		drop.color = Color(0.94, 0.99, 0.98, 0.86)
		drop.position = origin + Vector2(randf_range(-65.0, 65.0), randf_range(-10.0, 14.0))
		add_child(drop)
		splash_drops.append({
			"node": drop,
			"vel": Vector2(randf_range(-95.0, 95.0), randf_range(-190.0, -65.0)),
			"life": 0.0,
			"max_life": randf_range(0.55, 1.15)
		})

func _spawn_leaf(start_y: float = -30.0) -> void:
	if leaf_textures.is_empty():
		return
	var spr := Sprite2D.new()
	spr.texture = leaf_textures[randi() % leaf_textures.size()]
	var base_sc := randf_range(0.24, 0.42)
	if current_scene.ends_with("noche"):
		spr.modulate = Color(0.55, 0.68, 0.88, 0.72)
	else:
		spr.modulate = Color(1.0, 0.98, 0.92, 0.88)
	spr.position = Vector2(randf_range(90.0, 1830.0), start_y)
	spr.scale = Vector2(base_sc, base_sc)
	add_child(spr)
	leaves.append({
		"node": spr,
		"base_sc": base_sc,
		"vy": randf_range(34.0, 58.0),
		"vx": randf_range(10.0, 26.0),
		"sway_amp": randf_range(32.0, 64.0),
		"sway_spd": randf_range(1.2, 2.1),
		"phase": randf_range(0.0, TAU)
	})

func _spawn_bird_flock() -> void:
	if current_scene != "claro_dia" and current_scene != "compuerta_dia" and not current_scene.begins_with("invernadero"):
		return
	var going_right := randf() > 0.35
	var count := 1 + (randi() % 3)
	var base_y := randf_range(95.0, 265.0)
	var base_sc := randf_range(0.22, 0.36)
	var base_spd := randf_range(78.0, 118.0) * (1.0 if going_right else -1.0)

	for i in range(count):
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = bird_frames
		anim.play("flap")
		anim.frame = randi() % 6
		var sc := base_sc * randf_range(0.88, 1.08)
		anim.scale = Vector2(sc if going_right else -sc, sc)
		anim.modulate = Color(0.92, 0.90, 0.84, 0.76)
		var start_x := (-60.0 - i * 42.0) if going_right else (1980.0 + i * 42.0)
		anim.position = Vector2(start_x, base_y + i * randf_range(-22.0, 24.0))
		add_child(anim)
		birds.append({
			"node": anim,
			"vx": base_spd * randf_range(0.95, 1.06),
			"base_y": anim.position.y,
			"state_timer": randf_range(0.8, 1.7),
			"gliding": false,
			"phase": randf_range(0.0, TAU)
		})

func _spawn_cabin_dust(is_night: bool = false) -> void:
	for _i in range(26):
		var mote := Polygon2D.new()
		mote.polygon = PackedVector2Array([Vector2(-2.5, 0), Vector2(0, -2.5), Vector2(2.5, 0), Vector2(0, 2.5)])
		var alpha := randf_range(0.14, 0.38) if is_night else randf_range(0.25, 0.62)
		mote.color = Color(1.0, 0.90, 0.64, alpha)
		# Sunbeam / desk lantern area on the right side of the cabin
		mote.position = Vector2(randf_range(980.0, 1680.0), randf_range(260.0, 740.0))
		add_child(mote)
		dust_motes.append({
			"node": mote,
			"phase": randf_range(0.0, TAU),
			"spd": randf_range(0.6, 1.3)
		})

func _process(delta: float) -> void:
	# Spawn falling forest leaves outdoors
	if not current_scene.begins_with("cabana"):
		leaf_timer -= delta
		if leaf_timer <= 0.0:
			_spawn_leaf(-30.0)
			leaf_timer = randf_range(1.6, 3.4) if current_scene.ends_with("noche") else randf_range(0.85, 1.9)

	# Spawn distant flying birds during daytime / misty dawn
	if current_scene == "claro_dia" or current_scene == "compuerta_dia" or current_scene.begins_with("invernadero"):
		bird_timer -= delta
		if bird_timer <= 0.0:
			_spawn_bird_flock()
			bird_timer = randf_range(7.5, 14.0)

	# Update falling leaves
	var li := leaves.size() - 1
	while li >= 0:
		var lf: Dictionary = leaves[li]
		var spr := lf["node"] as Sprite2D
		lf["phase"] = (lf["phase"] as float) + delta * (lf["sway_spd"] as float)
		var ph: float = lf["phase"]
		spr.position.y += (lf["vy"] as float) * delta
		spr.position.x += ((lf["vx"] as float) + cos(ph) * (lf["sway_amp"] as float)) * delta
		spr.rotation = sin(ph) * 0.62
		var bsc: float = lf["base_sc"]
		spr.scale.x = bsc * (0.45 + 0.55 * absf(cos(ph * 0.65)))
		if spr.position.y > 880.0:
			spr.modulate.a = move_toward(spr.modulate.a, 0.0, delta * 0.9)
		if spr.position.y > 960.0 or spr.modulate.a <= 0.01:
			spr.queue_free()
			leaves.remove_at(li)
		li -= 1

	# Update distant flapping/gliding songbirds
	var bi := birds.size() - 1
	while bi >= 0:
		var bd: Dictionary = birds[bi]
		var anim := bd["node"] as AnimatedSprite2D
		bd["phase"] = (bd["phase"] as float) + delta * 3.2
		bd["state_timer"] = (bd["state_timer"] as float) - delta
		if (bd["state_timer"] as float) <= 0.0:
			var now_glide := not (bd["gliding"] as bool)
			bd["gliding"] = now_glide
			if now_glide:
				anim.play("glide")
				bd["state_timer"] = randf_range(0.45, 0.85)
			else:
				anim.play("flap")
				bd["state_timer"] = randf_range(1.0, 1.8)
		anim.position.x += (bd["vx"] as float) * delta
		var wave := sin(bd["phase"] as float) * (3.5 if not (bd["gliding"] as bool) else 1.5)
		anim.position.y = (bd["base_y"] as float) + wave
		if anim.position.x < -180.0 or anim.position.x > 2100.0:
			anim.queue_free()
			birds.remove_at(bi)
		bi -= 1

	# Update cabin dust motes
	for dm in dust_motes:
		var m := dm["node"] as Polygon2D
		dm["phase"] = (dm["phase"] as float) + delta * (dm["spd"] as float)
		var p: float = dm["phase"]
		m.position.x += sin(p) * 8.0 * delta
		m.position.y -= 7.5 * delta
		if m.position.y < 240.0:
			m.position.y = 740.0

	# Update water splash droplets
	var si := splash_drops.size() - 1
	while si >= 0:
		var sd: Dictionary = splash_drops[si]
		var drop := sd["node"] as Polygon2D
		sd["life"] = (sd["life"] as float) + delta
		var vel: Vector2 = sd["vel"]
		vel.y += 420.0 * delta
		sd["vel"] = vel
		drop.position += vel * delta
		var u := (sd["life"] as float) / (sd["max_life"] as float)
		drop.modulate.a = clampf(1.0 - u, 0.0, 1.0)
		if u >= 1.0:
			drop.queue_free()
			splash_drops.remove_at(si)
		si -= 1
