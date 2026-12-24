shader_type spatial;
render_mode unshaded, shadows_disabled;
// Colour and lamp flag travel with each instance. No per-pixel lighting on trim.
varying vec3 finish;
void vertex(){
	vec3 n=normalize(mat3(MODEL_MATRIX)*NORMAL);
	vec3 rgb=INSTANCE_CUSTOM.rgb;
	float sky=clamp(dot(n,vec3(-.34,.81,.47)),0.,1.);
	vec3 rim=vec3(.048,.095,.15)*max(0.,-n.z+n.y*.55);
	vec3 c=rgb*(.43+.58*sky)+rim;
	c=mix(c,rgb*(.89+.21*sky)+vec3(.06,.029,.009),INSTANCE_CUSTOM.a);
	finish=OUTPUT_IS_SRGB ? c : c*c;
}
void fragment(){ ALBEDO=finish; }
