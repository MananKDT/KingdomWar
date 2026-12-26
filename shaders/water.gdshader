shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.16, 0.48, 0.55, 0.88);
uniform vec4 deep_color : source_color = vec4(0.035, 0.20, 0.31, 0.96);
uniform float wave_strength = 0.035;
uniform float wave_speed = 0.45;

void vertex() {
	float wave = sin(VERTEX.x * 0.22 + TIME * wave_speed) * cos(VERTEX.z * 0.17 + TIME * wave_speed * 0.8);
	VERTEX.y += wave * wave_strength;
}

void fragment() {
	float ripple = sin(UV.x * 65.0 + TIME) * cos(UV.y * 48.0 - TIME * 0.7);
	ALBEDO = mix(deep_color.rgb, shallow_color.rgb, 0.42 + ripple * 0.045);
	ROUGHNESS = 0.24;
	METALLIC = 0.08;
	ALPHA = shallow_color.a;
}
