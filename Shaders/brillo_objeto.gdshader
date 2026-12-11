shader_type canvas_item;

uniform vec4 shine_color : source_color = vec4(1.0, 0.95, 0.7, 0.75);
uniform float shine_speed : hint_range(0.1, 5.0) = 0.75;
uniform float shine_width : hint_range(0.01, 0.5) = 0.22;
uniform float pause_duration : hint_range(0.0, 5.0) = 2.5;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float cycle = mod(TIME * shine_speed, 1.5 + pause_duration);
	float pos = (UV.x + UV.y * 0.5) - cycle;
	float shine = smoothstep(shine_width, 0.0, abs(pos));
	tex.rgb = mix(tex.rgb, shine_color.rgb, shine * shine_color.a * tex.a);
	COLOR = tex;
}