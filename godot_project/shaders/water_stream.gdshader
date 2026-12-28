shader_type canvas_item;

uniform float flow_progress : hint_range(0.0, 1.0) = 0.0;
uniform float flow_speed = 0.65;
uniform vec4 shallow_color : source_color = vec4(0.36, 0.68, 0.66, 0.58);
uniform vec4 deep_color : source_color = vec4(0.18, 0.45, 0.52, 0.72);
uniform vec4 foam_color : source_color = vec4(0.95, 0.98, 0.96, 0.88);

void fragment() {
	// UV.x runs from 0.0 (upstream at the sluice gate) to 1.0 (downstream foreground)
	float front = smoothstep(flow_progress, flow_progress - 0.14, UV.x);
	if (flow_progress <= 0.001 || UV.x > flow_progress) {
		COLOR = vec4(0.0);
	} else {
		float t = TIME * flow_speed;
		float w1 = sin((UV.x * 18.0 - t * 4.2) + sin(UV.y * 9.0 + t * 1.8) * 1.4);
		float w2 = cos((UV.x * 29.0 - t * 6.0) - UV.y * 14.0);
		float ripple = (w1 * 0.55 + w2 * 0.45) * 0.5 + 0.5;

		// Soft watercolor shore feathering along top & bottom banks (UV.y near 0 or 1)
		float bank_alpha = smoothstep(0.0, 0.22, UV.y) * smoothstep(1.0, 0.78, UV.y);

		vec4 base_col = mix(deep_color, shallow_color, ripple);

		// Foam at leading water front + upstream splash near gate + sparkling ripples
		float leading_foam = smoothstep(flow_progress - 0.09, flow_progress, UV.x) * 0.75;
		float gate_splash = smoothstep(0.18, 0.0, UV.x) * (0.45 + 0.35 * sin(t * 9.0 + UV.y * 22.0));
		float crests = smoothstep(0.78, 0.95, ripple) * 0.42;

		float foam_amt = clamp(leading_foam + gate_splash + crests, 0.0, 1.0);
		vec4 final_col = mix(base_col, foam_color, foam_amt);
		final_col.a *= bank_alpha * front;
		COLOR = final_col;
	}
}
