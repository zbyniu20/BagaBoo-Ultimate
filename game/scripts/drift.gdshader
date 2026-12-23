shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec3 origin;
uniform float coverage;
uniform float rate;
uniform vec4 tint : source_color;
void vertex() {
	vec3 point = MODEL_MATRIX[3].xyz;
	float seed = float(INSTANCE_ID);
	vec3 shift = vec3(sin(TIME + seed)*.46, -TIME * rate, .16 * TIME);
	vec3 span = vec3(22.,12.,22.);
	vec3 center = origin + vec3(0.,3.,0.);
	vec3 rel = mod(point + shift - center + span*.5,span)-span*.5;
	float shown = step(fract(seed*.618),coverage)*smoothstep(1.3,2.9,length(rel.xz));
	vec3 delta = center + rel - point;
	VERTEX = VERTEX * shown + transpose(mat3(MODEL_MATRIX)) * delta;
}
void fragment() {
	ALBEDO = tint.rgb * .64;
}
