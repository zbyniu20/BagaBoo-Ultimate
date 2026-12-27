shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 glaze;
void vertex(){
	vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	vec3 v=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
	float edge=1.0-abs(v.z);
	vec3 base=sqrt(max(COLOR.rgb,vec3(0.0)));
	float sun=max(dot(n,vec3(-.44,.69,.57)),0.0);
	float flash=max(0.,dot(v,vec3(-.43,.57,.694)));
	flash*=flash; flash*=flash; flash*=flash;
	vec3 c=base*(vec3(.54,.56,.63)+vec3(.64,.54,.39)*sun);
	c+=vec3(.079,.163,.194)*edge*edge+vec3(.28,.2,.11)*flash*flash;
	c+=base*max(0.,base.g-.69)*.89;
	glaze=OUTPUT_IS_SRGB?c:c*c;
}
void fragment(){ALBEDO=glaze;}
