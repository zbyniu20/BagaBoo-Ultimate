shader_type spatial;
render_mode unshaded, shadows_disabled;
// Colour and lamp flag travel with each instance. No per-pixel lighting on trim.
varying vec3 finish;
void vertex(){
	vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	vec3 rgb=INSTANCE_CUSTOM.rgb;
	float sky=clamp(dot(n,vec3(-.34,.81,.47)),0.,1.);
	vec3 rim=vec3(.048,.095,.15)*max(0.,-n.z+n.y*.55);
	float warm=max(0.,dot(n,vec3(.59,-.34,.71)));
	vec3 c=rgb*(.46+.55*sky)+rim+vec3(.078,.039,.017)*warm;
	c=mix(c,rgb*(.89+.21*sky)+vec3(.06,.029,.009),INSTANCE_CUSTOM.a);
	finish=OUTPUT_IS_SRGB ? c : c*c;
}
void fragment(){ ALBEDO=finish; }
