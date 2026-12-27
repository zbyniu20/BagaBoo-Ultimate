shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec4 paint : source_color;
varying vec3 enamel;
varying float pane;
varying vec3 where;
void vertex() {
	float tag=round(UV.x*4.);
	vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	vec3 to_eye=normalize(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
	float angle=max(dot(n,to_eye),0.);
	vec3 r=reflect(-to_eye,n);
	vec3 accent=mix(vec3(.24,.47,.77),vec3(.99,.48,.21),.5+.5*r.x);
	float horizon=1.-smoothstep(.0,.48,abs(r.y-.13));
	float glint=1.-smoothstep(.02,.14,abs(r.y-.38));
	float rim=(1.-angle)*(1.-angle);
	vec3 c=sqrt(max(COLOR.rgb,vec3(0.)));
	float key=.54+.29*n.y+.18*abs(n.z)+.29*max(dot(n,vec3(.55,.32,-.77)),0.);
	if(tag==1.){
		c=paint.rgb*(key*1.12+.014)+accent*(.21*rim+.21*horizon)+glint*.16;
		c+=vec3(.055,.105,.17)*max(n.y,0.);
	} else if(tag==2.){
		c=vec3(.026,.078,.152)+accent*(.43*rim+.17*glint+.26*horizon);
	} else if(tag<.5) c*=key+.2*rim;
	else c*=1.24;
	enamel=c;
	pane=tag==2.?1.:0.;
	where=VERTEX;
}
void fragment(){
	vec3 c=enamel;
	if(pane>.5){
		float streak=fract((where.x*.9+where.z+where.y*.63)*1.76);
		c+=vec3(.076,.124,.144)*smoothstep(.65,.94,streak);
	}
	ALBEDO=OUTPUT_IS_SRGB?c:c*c;
}
