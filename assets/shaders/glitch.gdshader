// ============================================================
// glitch.gdshader - Digital Glitch Effect Shader
// ============================================================
// Shader untuk efek glitch digital yang keren pada UI panel.
// Pasang di ColorRect atau Control yang ingin di-glitch.
// ============================================================
shader_type canvas_item;

uniform float glitch_intensity : hint_range(0.0, 1.0) = 0.15;
uniform float glitch_speed : hint_range(0.1, 20.0) = 5.0;
uniform float block_height : hint_range(0.01, 0.3) = 0.05;
uniform vec4 glitch_color_1 : source_color = vec4(0.0, 1.0, 0.9, 1.0); // Cyan
uniform vec4 glitch_color_2 : source_color = vec4(1.0, 0.0, 0.5, 1.0); // Magenta

// Random func
float rand(vec2 co) {
	return fract(sin(dot(co.xy ,vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;

	// Time-based glitch triggering
	float time = floor(TIME * glitch_speed) / glitch_speed;

	// Random block displacement
	float block = floor(uv.y / block_height);
	float r = rand(vec2(block, time));
	float trigger = step(1.0 - glitch_intensity, r);

	// Horizontal offset for glitched blocks
	float offset = (rand(vec2(block * 0.1, time)) - 0.5) * 0.08 * trigger;
	vec2 glitch_uv = uv + vec2(offset, 0.0);
	glitch_uv = clamp(glitch_uv, vec2(0.0), vec2(1.0));

	// Sample texture with offset
	vec4 base_col = texture(TEXTURE, glitch_uv);

	// RGB split on glitched blocks
	float r_split = texture(TEXTURE, glitch_uv + vec2(0.006, 0.0) * trigger).r;
	float b_split = texture(TEXTURE, glitch_uv - vec2(0.006, 0.0) * trigger).b;

	vec4 col = vec4(
		mix(base_col.r, r_split, trigger * 0.8),
		base_col.g,
		mix(base_col.b, b_split, trigger * 0.8),
		base_col.a
	);

	// Color flash on glitch
	float flash_r = rand(vec2(time * 0.3, block));
	float flash_trigger = step(0.95, flash_r) * trigger;

	col.rgb = mix(col.rgb, glitch_color_1.rgb, flash_trigger * 0.4);

	// Scanline artifact on glitch
	float scan_artifact = mod(uv.y * 4.0, 1.0) * trigger * 0.15;
	col.rgb += scan_artifact * glitch_color_2.rgb;

	COLOR = col;
}
