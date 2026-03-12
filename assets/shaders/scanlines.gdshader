// ============================================================
// scanlines.gdshader - CRT Scanline Overlay
// ============================================================
// Godot 4 compatible — menggunakan SCREEN_TEXTURE dengan hint
// yang diperlukan agar bekerja di Forward Mobile renderer.
// ============================================================
shader_type canvas_item;

// Wajib di Godot 4: gunakan hint_screen_texture
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

uniform float scanline_intensity  : hint_range(0.0, 1.0)    = 0.10;
uniform float scanline_count      : hint_range(100.0, 800.0) = 300.0;
uniform float vignette_strength   : hint_range(0.0, 2.0)    = 0.5;
uniform float vignette_softness   : hint_range(0.1, 2.0)    = 0.8;
uniform vec4  tint_color          : source_color             = vec4(0.0, 0.9, 1.0, 1.0);
uniform float tint_strength       : hint_range(0.0, 0.3)    = 0.04;
uniform float flicker_speed       : hint_range(1.0, 30.0)   = 8.0;

void fragment() {
	vec2 uv = SCREEN_UV;

	// Sample screen behind this overlay
	vec4 col = texture(SCREEN_TEXTURE, uv);

	// Scanlines — horizontal dark lines berulang
	float scan = sin(uv.y * scanline_count * PI * 2.0) * 0.5 + 0.5;
	scan = pow(scan, 0.5);
	col.rgb *= mix(1.0 - scanline_intensity, 1.0, scan);

	// Moving sweep line (slow glow yang bergerak ke bawah)
	float sweep = mod(TIME * 0.12, 1.0);
	float sweep_line = smoothstep(sweep - 0.005, sweep, uv.y)
	                 * smoothstep(sweep + 0.04,  sweep, uv.y);
	col.rgb += sweep_line * vec3(0.0, 0.5, 0.6) * 0.12;

	// Vignette (edge darkening)
	vec2 vig_uv = uv * (1.0 - uv.yx);
	float vig    = clamp(pow(vig_uv.x * vig_uv.y * 15.0, vignette_softness), 0.0, 1.0);
	col.rgb     *= mix(1.0 - vignette_strength, 1.0, vig);

	// Cyan tint
	col.rgb = mix(col.rgb, col.rgb * tint_color.rgb, tint_strength);

	// Subtle flicker
	float flicker = sin(TIME * flicker_speed * 3.7) * 0.004 + 0.996;
	col.rgb *= flicker;

	COLOR = vec4(col.rgb, 1.0);
}
