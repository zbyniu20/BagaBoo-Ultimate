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
	vec3 base=vec3(.041,.062,.105)*(.76+.47*grain);
	vec3 col=mix(vec3(.24,.62,.75),tint.rgb,.72);
	float wet=.5+.38*sin(d*2.+sin(a*4.))+.18*noise(floor(vec2(a*3.,d*15.)));
	float glow=exp(-abs(a-2.35+wet*.5)*1.6)*smoothstep(2.,4.,b)*wet;
	float curb=smoothstep(2.93,3.4,a);
	float runnel=smoothstep(.57,.84,wet)*smoothstep(.64,1.8,a);
	float lobe=max(0.,1.-abs(a-2.45)*.46);
	float reflection=lobe*lobe*lobe;
	col=mix(vec3(.066,.61,.89),vec3(.99,.23,.27),step(.5,fract(d*.083+grain*.08)));
	float smear=step(.46,wet)*(.3+.7*grain);
	base+=col*reflection*smear*.54*smoothstep(1.85,3.8,b);
	base+=col*(.065+.52*glow+.53*runnel*reflection);
	base+=vec3(.27,.12,.04)*glow*step(.5,fract(d*.083));
	base*=1.-.11*curb;
	float dash=(1.-smoothstep(.035,.035+width,a))*step(.4,fract(d*.41))*smoothstep(2.,3.,b);
	float border=1.-smoothstep(.025,.025+width,abs(a-3.18));
	base=mix(base,vec3(.86,.61,.32),max(dash,border)*.87);
	float cross=step(2.55,b)*step(b,3.09)*step(.44,fract(a*1.9))*step(a,2.5);
	base=mix(base,vec3(.52,.61,.64),cross*.68);
	if(a>3.32) base=vec3(.14,.18,.24)*(.56+.36*step(.04,fract(d*1.3)));
	float drain=step(2.69,a)*step(a,3.06)*step(4.87,b)*step(b,5.75);
	base=mix(base,vec3(.018,.04,.055),drain*step(.32,fract(d*8.))*.85);
	ALBEDO=base;
}
