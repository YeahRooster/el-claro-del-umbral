class_name NatureAudio
extends Node

var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var mix_rate: float = 22050.0

var mode: String = "day" # "day" | "gate" | "cabin" | "night" | "night_gate" | "night_cabin"
var muted: bool = false
var stream_unlocked: bool = false

# Pink noise state
var b0: float = 0.0
var b1: float = 0.0
var b2: float = 0.0
var lp_left: float = 0.0
var lp_right: float = 0.0
var water_lp: float = 0.0
var time_sec: float = 0.0

# Active melodic voices (birds, crickets, owl, sfx)
var voices: Array = []

var bird_timer: float = 1.4
var cricket_timer_a: float = 0.8
var cricket_timer_b: float = 1.3
var owl_timer: float = 9.0

func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = mix_rate
	gen.buffer_length = 0.14
	player.stream = gen
	player.volume_db = -3.0
	add_child(player)
	player.play()
	playback = player.get_stream_playback()

func set_mode(new_mode: String) -> void:
	mode = new_mode

func toggle_mute() -> bool:
	muted = not muted
	player.volume_db = -80.0 if muted else -3.0
	return muted

func play_sfx(kind: String) -> void:
	if muted:
		return
	if kind == "chime":
		_add_tone(587.33, 587.33, 0.36, 0.11, 0.0)
		_add_tone(880.0, 880.0, 0.42, 0.10, 0.0, 0.08)
	elif kind == "orb":
		var notes := [523.25, 659.25, 783.99, 1046.5]
		for i in range(notes.size()):
			_add_tone(notes[i], notes[i], 0.45, 0.09, (i - 1.5) * 0.25, i * 0.07)
	elif kind == "click":
		_add_tone(340.0, 165.0, 0.055, 0.13, 0.0)
	elif kind == "paper":
		_add_noise_burst(0.22, 0.14)
	elif kind == "water_open":
		_add_noise_burst(1.1, 0.22)
		_add_tone(392.0, 523.25, 0.5, 0.09, 0.0, 0.15)
		_add_tone(659.25, 783.99, 0.6, 0.09, 0.0, 0.30)
	elif kind == "jump":
		_add_noise_burst(0.10, 0.09)
		_add_tone(210.0, 390.0, 0.14, 0.08, 0.0)
	elif kind == "land":
		_add_noise_burst(0.09, 0.11)
		_add_tone(155.0, 92.0, 0.08, 0.10, 0.0)

func _add_tone(f_start: float, f_end: float, dur: float, amp: float, pan: float, delay: float = 0.0) -> void:
	voices.append({
		"type": "tone",
		"f0": f_start,
		"f1": f_end,
		"dur": dur,
		"amp": amp,
		"pan": clampf(pan, -0.85, 0.85),
		"delay": delay,
		"t": 0.0,
		"phase": 0.0
	})

func _add_noise_burst(dur: float, amp: float) -> void:
	voices.append({
		"type": "noise",
		"dur": dur,
		"amp": amp,
		"pan": 0.0,
		"delay": 0.0,
		"t": 0.0,
		"flt": 0.0
	})

func _spawn_bird_phrase() -> void:
	var pan := randf_range(-0.75, 0.75)
	var style := randi() % 3
	var gain_scale := 0.42 if mode == "cabin" else 1.0
	if style == 0:
		var n := 2 + (randi() % 2)
		var base := randf_range(2400.0, 3500.0)
		for i in range(n):
			_add_tone(base, base * randf_range(1.18, 1.34), 0.11, 0.075 * gain_scale, pan, i * 0.15)
	elif style == 1:
		var base := randf_range(3000.0, 3900.0)
		_add_tone(base, base * 0.74, 0.28, 0.065 * gain_scale, pan, 0.0)
		_add_tone(base * 0.82, base * 0.96, 0.16, 0.055 * gain_scale, pan, 0.30)
	else:
		var base := randf_range(2700.0, 3700.0)
		for i in range(4):
			var f := base * (1.0 + (i % 2) * 0.16)
			_add_tone(f, f * 1.08, 0.075, 0.06 * gain_scale, pan, i * 0.085)

func _spawn_cricket_burst_scaled(vol_scale: float = 1.0) -> void:
	var pan := randf_range(-0.8, 0.8)
	var carrier := randf_range(4150.0, 4750.0)
	var pulses := 3 + (randi() % 2)
	for i in range(pulses):
		_add_tone(carrier, carrier, 0.042, 0.042 * vol_scale, pan, i * 0.062)

func _spawn_distant_owl() -> void:
	var pan := 0.6 if randf() > 0.5 else -0.6
	_add_tone(392.0, 362.0, 0.34, 0.055, pan, 0.0)
	_add_tone(365.0, 345.0, 0.22, 0.048, pan, 0.54)
	_add_tone(348.0, 318.0, 0.48, 0.052, pan, 0.86)

func _process(delta: float) -> void:
	if playback == null:
		return

	# Schedule natural wildlife calls
	var is_night := mode.begins_with("night")
	if not is_night:
		bird_timer -= delta
		if bird_timer <= 0.0:
			_spawn_bird_phrase()
			bird_timer = randf_range(2.2, 5.2)
	else:
		var c_scale := 0.38 if mode == "night_cabin" else 1.0
		cricket_timer_a -= delta
		if cricket_timer_a <= 0.0:
			_spawn_cricket_burst_scaled(c_scale)
			cricket_timer_a = randf_range(0.72, 1.28)
		cricket_timer_b -= delta
		if cricket_timer_b <= 0.0:
			_spawn_cricket_burst_scaled(c_scale)
			cricket_timer_b = randf_range(1.05, 1.85)
		owl_timer -= delta
		if owl_timer <= 0.0 and mode != "night_cabin":
			_spawn_distant_owl()
			owl_timer = randf_range(15.0, 25.0)

	var frames := playback.get_frames_available()
	if frames <= 0:
		return

	var dt := 1.0 / mix_rate
	var is_cabin := (mode == "cabin" or mode == "night_cabin")
	var wind_amp := 0.014 if is_cabin else (0.022 if is_night else 0.032)
	var water_amp := 0.0
	if mode == "gate" or mode == "night_gate":
		water_amp = 0.052 if stream_unlocked else 0.020
	elif mode == "night":
		water_amp = 0.040
	elif mode == "day" and stream_unlocked:
		water_amp = 0.038

	var alpha_lp := 0.06 if is_cabin else 0.16

	for _f in range(frames):
		time_sec += dt
		var white := randf_range(-1.0, 1.0)
		b0 = 0.99765 * b0 + white * 0.0990460
		b1 = 0.96300 * b1 + white * 0.2965164
		b2 = 0.57000 * b2 + white * 1.0526913
		var pink := (b0 + b1 + b2 + white * 0.1848) * 0.14

		var breeze_lfo := 0.68 + 0.32 * sin(time_sec * 0.55)
		lp_left += alpha_lp * (pink * wind_amp * breeze_lfo - lp_left)
		lp_right += alpha_lp * (pink * wind_amp * (0.72 + 0.28 * cos(time_sec * 0.43)) - lp_right)

		var left := lp_left
		var right := lp_right

		if water_amp > 0.001:
			var w_white := randf_range(-1.0, 1.0)
			var ripple_mod := 0.72 + 0.28 * sin(time_sec * 3.4 + sin(time_sec * 1.3))
			water_lp += 0.34 * ((w_white - pink) * water_amp * ripple_mod - water_lp)
			left += water_lp * 0.95
			right += water_lp * 1.05

		# Mix active voices
		var idx := voices.size() - 1
		while idx >= 0:
			var v: Dictionary = voices[idx]
			if v["delay"] > 0.0:
				v["delay"] -= dt
				idx -= 1
				continue

			v["t"] += dt
			var t: float = v["t"]
			var dur: float = v["dur"]
			if t >= dur:
				voices.remove_at(idx)
				idx -= 1
				continue

			var u := t / dur
			var env := sin(u * PI)
			if u < 0.12:
				env = u / 0.12
			else:
				env = pow(1.0 - (u - 0.12) / 0.88, 1.55)

			var sample := 0.0
			if v["type"] == "tone":
				var freq: float = lerpf(v["f0"], v["f1"], u)
				v["phase"] += TAU * freq * dt
				sample = sin(v["phase"]) * (v["amp"] as float) * env
			else:
				var nw := randf_range(-1.0, 1.0)
				v["flt"] = (v["flt"] as float) * 0.62 + nw * 0.38
				sample = (v["flt"] as float) * (v["amp"] as float) * env

			var pan: float = v["pan"]
			left += sample * sqrt(0.5 * (1.0 - pan))
			right += sample * sqrt(0.5 * (1.0 + pan))
			idx -= 1

		playback.push_frame(Vector2(clampf(left, -0.95, 0.95), clampf(right, -0.95, 0.95)))
