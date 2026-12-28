shader_type canvas_item;

// scene_kind: 0 = Scene 2 (Sluice Gate + Downstream), 1 = Scene 1 (Restored Daytime Stream), 2 = Scene 1 Night Stream
uniform int scene_kind = 0;
uniform float gate_lift : hint_range(0.0, 1.0) = 0.0;
uniform float stream_flow : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D closed_tex : source_color, filter_linear;

void fragment() {
	vec2 uv = UV;

	if (scene_kind == 0) {
		// SCENE 2: Sluice gate physical lift + advancing foaming water front + continuous flowing water
		vec4 closed_col = texture(closed_tex, uv);

		// 1. Inside the sluice gate timber frame (x: 0.540..0.644, y: 0.520..0.822)
		bool in_gate_x = uv.x > 0.540 && uv.x < 0.644;
		bool in_gate_y = uv.y > 0.520 && uv.y < 0.822;

		// Water pixel detection on the open-gate plate (turquoise/cyan water & white foam)
		vec4 open_raw = texture(TEXTURE, uv);
		float water_ness = clamp((open_raw.b + open_raw.g * 0.45 - open_raw.r * 1.05) * 3.2, 0.0, 1.0);
		float foam_ness = smoothstep(0.74, 0.92, min(open_raw.r, min(open_raw.g, open_raw.b)));

		// Continuous directional water refraction along downstream vector (down-right)
		float t = TIME;
		vec2 flow_dir = normalize(vec2(0.78, 0.62));
		float wave1 = sin(dot(uv, vec2(42.0, -28.0)) - t * 5.2);
		float wave2 = cos(dot(uv, vec2(26.0, 48.0)) - t * 6.8);
		float is_downstream = smoothstep(0.52, 0.56, uv.x) * smoothstep(0.68, 0.74, uv.y);
		float distort_mask = clamp(water_ness + foam_ness * 0.7, 0.0, 1.0) * is_downstream;

		vec2 anim_uv = uv - flow_dir * (wave1 * 0.0032 + wave2 * 0.0022) * distort_mask * stream_flow;
		vec4 open_anim = texture(TEXTURE, anim_uv);

		// Animated waterfall streaks right under the raised gate (x: 0.545..0.642, y: 0.70..0.84)
		float under_gate = smoothstep(0.542, 0.555, uv.x) * smoothstep(0.645, 0.630, uv.x)
		                 * smoothstep(0.69, 0.73, uv.y) * smoothstep(0.86, 0.81, uv.y);
		float fall_streaks = 0.5 + 0.5 * sin(uv.x * 130.0 + sin(uv.y * 40.0 - t * 14.0) * 2.0 - t * 11.0);
		open_anim.rgb += vec3(0.16, 0.20, 0.21) * under_gate * fall_streaks * stream_flow;

		// Sparkling ripples downstream
		float sparkle = smoothstep(0.76, 0.96, wave1 * 0.5 + wave2 * 0.5) * distort_mask * stream_flow;
		open_anim.rgb += vec3(0.13, 0.17, 0.18) * sparkle;

		if (in_gate_x && in_gate_y) {
			// Bottom of closed plank starts at y=0.815 and lifts up to y=0.695 as gate_lift goes 0->1
			float lift_offset = gate_lift * 0.122;
			float plank_bottom = 0.815 - lift_offset;
			if (uv.y < plank_bottom && uv.y > 0.635 - lift_offset) {
				// Sample the wooden plank from closed_tex shifted upward so the real plank slides UP!
				vec2 shifted_uv = vec2(uv.x, uv.y + lift_offset);
				COLOR = texture(closed_tex, shifted_uv);
			} else if (uv.y >= plank_bottom) {
				// Below the rising plank: pure open archway & rushing waterfall (NO ghost closed gate!)
				float reveal = smoothstep(0.0, 0.12, gate_lift);
				COLOR = mix(closed_col, open_anim, reveal);
			} else {
				COLOR = mix(closed_col, open_anim, gate_lift);
			}
		} else {
			// Downstream streambed progressive water front advancing from gate (0.54, 0.74) to bottom-right (1.0, 1.0)
			float dist_along = clamp(((uv.x - 0.535) * 1.15 + (uv.y - 0.725) * 1.35), 0.0, 1.0);
			float edge_wave = sin(uv.y * 38.0 + uv.x * 24.0 - t * 6.0) * 0.025;
			float front_pos = stream_flow * 1.18;
			float wet_mask = smoothstep(front_pos, front_pos - 0.13, dist_along + edge_wave);

			// Also blend the upper gate wheel/screw smoothly with gate_lift
			if (uv.x > 0.53 && uv.x < 0.65 && uv.y <= 0.520) {
				COLOR = mix(closed_col, open_anim, gate_lift);
			} else {
				vec4 mixed = mix(closed_col, open_anim, wet_mask);
				// Bright white foaming surge right at the advancing leading water front!
				float surge_foam = smoothstep(front_pos - 0.09, front_pos - 0.02, dist_along + edge_wave)
				                 * smoothstep(front_pos + 0.01, front_pos - 0.02, dist_along + edge_wave)
				                 * is_downstream * distort_mask * step(0.02, stream_flow) * step(stream_flow, 0.96);
				mixed.rgb = mix(mixed.rgb, vec3(0.95, 0.99, 0.98), surge_foam * 0.82);
				COLOR = mixed;
			}
		}
	} else {
		// SCENE 1 (Daytime Restored Stream or Night Stream): continuous gentle flowing water ripples
		vec4 base = texture(TEXTURE, uv);
		float in_channel = smoothstep(0.38, 0.43, uv.x) * smoothstep(0.76, 0.68, uv.x)
		                 * smoothstep(0.46, 0.52, uv.y) * smoothstep(0.84, 0.76, uv.y);
		if (scene_kind == 2) {
			// Night clearing stream covers center-bottom (x: 0.28..0.82, y: 0.62..0.98)
			in_channel = smoothstep(0.26, 0.34, uv.x) * smoothstep(0.84, 0.74, uv.x)
			           * smoothstep(0.60, 0.66, uv.y);
		}
		float water_ness = clamp((base.b + base.g * 0.4 - base.r * 0.95) * 3.0, 0.0, 1.0) * in_channel;
		float t = TIME;
		float w1 = sin(uv.x * 46.0 + uv.y * 34.0 - t * 4.0);
		float w2 = cos(uv.x * 32.0 - uv.y * 44.0 - t * 5.1);
		vec2 anim_uv = uv - normalize(vec2(0.55, 0.83)) * (w1 * 0.0024 + w2 * 0.0018) * water_ness;
		vec4 anim_col = texture(TEXTURE, anim_uv);
		float shimmer = smoothstep(0.78, 0.97, 0.5 * w1 + 0.5 * w2) * water_ness;
		anim_col.rgb += vec3(0.11, 0.15, 0.16) * shimmer;
		COLOR = anim_col;
	}
}
