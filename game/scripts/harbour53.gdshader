shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D ripples : repeat_enable, filter_linear_mipmap;
varying vec2 shore;
varying float top;
uniform float drift=0.;
void vertex(){
	shore=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	top=max(NORMAL.y,0.);
}
void fragment(){
	// One opaque surface follows the existing flood level. The broken bands
	// suggest reflected harbour lamps without reading the framebuffer.
	vec2 p=shore*vec2(.085,.42);
	vec3 grain=texture(ripples,p+vec2(.014,.048)*TIME*drift).rgb;
	float band=abs(fract(p.x+.09*(grain.b-.5))-.5);
	float shine=(1.-smoothstep(.0,.13,band))*smoothstep(.46,.79,grain.g);
	vec3 c=mix(vec3(.045,.15,.23),vec3(.11,.39,.45),grain.r*top);
	c+=vec3(.81,.46,.23)*shine*top;
	c+=vec3(.13,.25,.27)*smoothstep(.73,.97,grain.b)*top;
	float ripple=smoothstep(.28,.65,grain.r)*smoothstep(.18,.62,grain.b);
	float neon=1.-smoothstep(.01,.13,abs(fract(p.y*.38+grain.b*.124)-.5));
	c+=vec3(.37,.105,.15)*neon*ripple*top;
	c+=vec3(.12,.22,.28)*ripple*(1.-smoothstep(.018,.056,abs(fract(p.x*3.+grain.g*.647)-.5)))*top;
	ALBEDO=OUTPUT_IS_SRGB ? c : c*c;
}
