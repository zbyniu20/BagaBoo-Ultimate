shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec2 world;
uniform vec4 tint:source_color;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float noise(vec2 v){
	vec3 p=fract(v.xyx*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);
}
void fragment(){
	vec2 m=abs(mod(world+6.,12.)-6.);
	float a=min(m.x,m.y);
	float b=max(m.x,m.y);
	float d=m.x<m.y ? world.y : world.x;
	float width=max(.021,fwidth(a)*.8);
	float grain=noise(floor(world*24.));
	vec3 base=vec3(.069,.096,.155)*(.84+.29*grain);
	vec3 col=mix(vec3(.24,.62,.75),tint.rgb,.72);
	float wet=.5+.38*sin(d*2.+sin(a*4.))+.18*noise(floor(vec2(a*3.,d*15.)));
	float glow=exp(-abs(a-2.35+wet*.5)*1.6)*smoothstep(2.,4.,b)*wet;
	base+=col*(.065+.36*glow);
	float dash=(1.-smoothstep(.035,.035+width,a))*step(.4,fract(d*.41))*smoothstep(2.,3.,b);
	float border=1.-smoothstep(.025,.025+width,abs(a-3.18));
	base=mix(base,vec3(.86,.61,.32),max(dash,border)*.87);
	float cross=step(2.55,b)*step(b,3.09)*step(.44,fract(a*1.9))*step(a,2.5);
	base=mix(base,vec3(.52,.61,.64),cross*.68);
	if(a>3.32) base=vec3(.23,.27,.34)*(.56+.36*step(.04,fract(d*1.3)));
	ALBEDO=base;
}
