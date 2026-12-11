shader_type canvas_item;

uniform vec4 line_color : source_color = vec4(0.35, 0.9, 0.45, 0.85);
uniform float line_thickness : hint_range(0.0, 5.0) = 1.0;

void fragment() {
	vec2 size = TEXTURE_PIXEL_SIZE * line_thickness;
	float outline = 0.0;
	
	// Muestrea 8 direcciones (ortogonales + diagonales) para silueta suave
	outline += step(0.1, texture(TEXTURE, UV + vec2(-size.x, 0.0)).a);
	outline += step(0.1, texture(TEXTURE, UV + vec2(size.x, 0.0)).a);
	outline += step(0.1, texture(TEXTURE, UV + vec2(0.0, -size.y)).a);
	outline += step(0.1, texture(TEXTURE, UV + vec2(0.0, size.y)).a);
	outline += step(0.1, texture(TEXTURE, UV + vec2(-size.x, -size.y)).a);
	outline += step(0.1, texture(TEXTURE, UV + vec2(size.x, -size.y)).a);
	outline += step(0.1, texture(TEXTURE, UV + vec2(-size.x, size.y)).a);
	outline += step(0.1, texture(TEXTURE, UV + vec2(size.x, size.y)).a);
	outline = clamp(outline, 0.0, 1.0);
	
	vec4 color = texture(TEXTURE, UV);
	float pulse = 0.65 + 0.35 * sin(TIME * 3.0);
	vec4 final_outline = vec4(line_color.rgb, line_color.a * pulse);
	
	// Dibuja el contorno solo donde el sprite original es transparente
	COLOR = mix(vec4(0.0), final_outline, outline * (1.0 - step(0.1, color.a)));
	COLOR = mix(COLOR, color, color.a);
}