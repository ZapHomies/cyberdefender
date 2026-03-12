// ============================================================
// neon_border.gdshader - Neon Glow Border Shader
// ============================================================
// Shader untuk efek neon glowing border yang pulse.
// Pasang di Panel atau Control sebagai material.
// ============================================================
shader_type canvas_item;

uniform vec4 border_color : source_color = vec4(0.0, 1.0, 0.9, 1.0);
uniform float border_thickness : hint_range(1.0, 20.0) = 2.0;
uniform float glow_radius : hint_range(0.0, 30.0) = 8.0;
uniform float glow_strength : hint_range(0.0, 3.0) = 1.5;
uniform float pulse_speed : hint_range(0.0, 5.0) = 1.2;
uniform float pulse_amplitude : hint_range(0.0, 0.5) = 0.2;
uniform vec4 bg_color : source_color = vec4(0.04, 0.07, 0.12, 0.92);
uniform float corner_radius : hint_range(0.0, 50.0) = 4.0;

// Smooth min
float smin(float a, float b, float k) {
	float h = max(k - abs(a - b), 0.0) / k;
	return min(a, b) - h * h * k * 0.25;
}

void fragment() {
	vec2 uv = UV;
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;

	// Convert UV ke pixel coords
	vec2 px = uv * size;

	// Distance from edge (corners rounded)
	vec2 q = abs(px - size * 0.5) - size * 0.5 + corner_radius;
	float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - corner_radius;

	// Inside/outside mask
	float inside = step(dist, -border_thickness);
	float border_mask = (1.0 - step(dist, -border_thickness)) * step(dist, 0.0);
	float glow_mask = smoothstep(glow_radius, 0.0, -dist - border_thickness);

	// Pulse animation
	float pulse = sin(TIME * pulse_speed) * pulse_amplitude + (1.0 - pulse_amplitude);
	float glow_intensity = glow_strength * pulse;

	// Compose colors
	vec4 bg = bg_color * inside;
	vec4 border = border_color * border_mask;
	vec4 glow   = border_color * glow_mask * glow_intensity * (1.0 - inside);

	vec4 col = bg + border + glow;
	col.a = max(bg.a * inside, max(border_mask, glow_mask * glow_intensity * 0.6));

	COLOR = col;
}
