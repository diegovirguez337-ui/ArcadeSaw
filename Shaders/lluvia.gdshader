shader_type canvas_item;

uniform float cantidad_lluvia : hint_range(10.0, 150.0) = 45.0;
uniform float velocidad : hint_range(0.2, 5.0) = 1.6;
uniform float inclinacion : hint_range(-1.0, 1.0) = 0.18;
uniform float largo_gota : hint_range(0.05, 0.8) = 0.28;
uniform float opacidad_lluvia : hint_range(0.0, 1.0) = 0.28;
uniform vec4 color_lluvia : source_color = vec4(0.75, 0.85, 0.95, 1.0);
uniform float oscuridad_ambiente : hint_range(0.0, 0.8) = 0.15;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float capa_gotas(vec2 uv, float columnas, float vel, float escala_y) {
	vec2 grid = vec2(uv.x * columnas, uv.y * escala_y);
	float col_id = floor(grid.x);
	float desfase = hash(vec2(col_id, columnas));
	float vel_col = vel * (0.85 + 0.3 * desfase);
	
	grid.y -= TIME * vel_col + desfase * 15.0;
	
	vec2 celda = floor(grid);
	vec2 local = fract(grid);
	float rnd = hash(celda);
	
	// Menos densidad y bordes más difuminados (suaves)
	float existe = step(0.65, rnd);
	float ancho = smoothstep(0.28, 0.0, abs(local.x - 0.5));
	float alto = smoothstep(0.0, largo_gota, local.y) * smoothstep(1.0, 1.0 - largo_gota, local.y);
	
	return existe * ancho * alto;
}

void fragment() {
	vec2 uv = UV;
	uv.x += uv.y * inclinacion;
	
	// Dos capas: una frontal suave y otra lejana más lenta para dar profundidad
	float lluvia_frente = capa_gotas(uv, cantidad_lluvia, velocidad, 4.5);
	float lluvia_fondo = capa_gotas(uv + vec2(0.37, 0.0), cantidad_lluvia * 1.4, velocidad * 0.65, 6.5) * 0.5;
	
	float gota_total = clamp(lluvia_frente + lluvia_fondo, 0.0, 1.0);
	
	vec3 color_final = mix(vec3(0.05, 0.08, 0.12), color_lluvia.rgb, gota_total);
	float alfa_final = clamp(oscuridad_ambiente + gota_total * opacidad_lluvia, 0.0, 1.0);
	
	COLOR = vec4(color_final, alfa_final);
}