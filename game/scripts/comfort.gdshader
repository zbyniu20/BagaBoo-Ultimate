shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;
void fragment() {
	ALBEDO=vec3(0.026,0.038,0.075);
	ALPHA=0.58*smoothstep(0.29,0.55,length(SCREEN_UV-vec2(0.5)));
}
