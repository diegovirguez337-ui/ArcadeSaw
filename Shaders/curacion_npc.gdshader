shader_type canvas_item;

uniform vec4 color_cura : source_color = vec4(0.15, 1.0, 0.45, 1.0);
uniform float intensidad : hint_range(0.0, 1.0) = 0.0;
uniform float velocidad_ondas : hint_range(1.0, 15.0) = 6.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	
	// Crea bandas/ondas suaves que suben desde los pies hacia la cabeza
	float onda = sin((UV.y * 12.0) + (TIME * velocidad_ondas)) * 0.5 + 0.5;
	onda = smoothstep(0.35, 0.95, onda);
	
	// Realza el borde de la silueta del personaje
	float borde = 1.0 - smoothstep(0.0, 0.85, tex.a);
	float brillo_total = clamp((onda * 0.75) + (borde * 0.6), 0.0, 1.0);
	
	// Mezcla el color original del NPC con el brillo verde según la intensidad
	vec3 color_final = mix(tex.rgb, color_cura.rgb, brillo_total * intensidad);
	
	// Añade un ligero destello luminoso extra en el punto máximo
	color_final += color_cura.rgb * (onda * 0.35 * intensidad);
	
	COLOR = vec4(color_final, tex.a);
}