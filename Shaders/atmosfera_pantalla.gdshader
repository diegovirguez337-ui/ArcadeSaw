shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float vignette_intensity : hint_range(0.0, 1.5) = 0.75;
uniform float vignette_smoothness : hint_range(0.1, 1.0) = 0.55;
uniform vec4 tint_color : source_color = vec4(0.85, 0.95, 0.80, 1.0);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.25;
uniform float dust_amount : hint_range(0.0, 1.0) = 0.35;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec4 screen = texture(screen_texture, SCREEN_UV);
	
	// Viñeta marcada en los bordes
	vec2 dist = SCREEN_UV - 0.5;
	float vignette = smoothstep(0.8, 0.8 - vignette_smoothness, length(dist));
	vignette = mix(1.0 - vignette_intensity, 1.0, vignette);
	
	// Tinte atmosférico
	vec3 col = mix(screen.rgb, screen.rgb * tint_color.rgb, tint_strength) * vignette;
	
	// Motas de polvo/esporas flotando lentamente
	vec2 grid = SCREEN_UV * vec2(28.0, 16.0);
	vec2 id = floor(grid);
	vec2 gv = fract(grid) - 0.5;
	float n = hash(id);
	vec2 offset = vec2(sin(TIME * 0.7 + n * 6.28), cos(TIME * 0.5 + n * 6.28)) * 0.3;
	float speck = smoothstep(0.08, 0.01, length(gv - offset)) * step(0.75, n);
	
	col += vec3(0.9, 0.95, 0.75) * speck * dust_amount;
	
	COLOR = vec4(col, 1.0);
}