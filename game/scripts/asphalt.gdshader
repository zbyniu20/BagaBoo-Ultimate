shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec2 world;
uniform sampler2D tarmac : repeat_enable, filter_linear_mipmap;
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
	vec3 grit=texture(tarmac,world*.117).rgb;
	float grain=mix(.5,noise(floor(world*24.)),1.-smoothstep(.015,.07,width));
	vec3 base=vec3(.041,.062,.105)*(.76+.47*grain);
	vec3 col;
	float wave=abs(fract(d*.32+grit.r*.31)-.5);
	float wet=.24+.57*grit.b+.156*grit.g+.21*(4.*wave-1.);
	float stripe=texture(tarmac,vec2(a*.31,d*.77)).r;
	wet+=.62*(stripe-.5);
	base+=vec3(.074,.062,.047)*grit.b*smoothstep(.34,.75,grit.r);
	float falloff=1./(1.+abs(a-2.35+wet*.5));
	float glow=falloff*falloff*smoothstep(2.,4.,b)*wet;
	float curb=smoothstep(2.93,3.4,a);
	float runnel=smoothstep(.57,.84,wet)*smoothstep(.64,1.8,a);
	float lobe=max(0.,1.-abs(a-2.45)*.46);
	float reflection=lobe*lobe*lobe;
	col=mix(vec3(.066,.61,.89),vec3(.99,.23,.27),step(.5,fract(d*.083+grain*.08)));
	col=mix(col,tint.rgb,.27);
	float smear=step(.46,wet)*(.3+.7*grain);
	base+=col*reflection*smear*.54*smoothstep(1.85,3.8,b);
	base+=col*(.065+.52*glow+.53*runnel*reflection);
	base+=vec3(.27,.12,.04)*glow*step(.5,fract(d*.083));
	float cone=max(0.,1.-length(vec2((a-2.52)*.61,(b-4.19)*.75)));
	base+=vec3(.86,.5,.195)*cone*cone*(.4+stripe);
	float puddle=smoothstep(.44,.67,grit.b*.75+stripe*.25);
	base+=vec3(.17,.133,.216)*puddle*(1.-smoothstep(.1,.37,abs(fract(d*.4)-.5)));
	base*=1.-.11*curb;
	float dash=(1.-smoothstep(.035,.035+width,a))*step(.4,fract(d*.41))*smoothstep(2.,3.,b);
	float border=1.-smoothstep(.025,.025+width,abs(a-3.18));
	base=mix(base,vec3(.86,.61,.32),max(dash,border)*.87);
	float cross=step(2.55,b)*step(b,3.09)*step(.44,fract(a*1.9))*step(a,2.5);
	base=mix(base,vec3(.52,.61,.64),cross*.68);
	if(a>3.32){
		float row=(a-3.32)*2.8;
		float joint=min(fract(row),fract(d*1.28+.5*floor(row)));
		float edge=1.-smoothstep(.028,.07,joint);
		vec3 flag=mix(vec3(.146,.17,.22),tint.rgb,.09);
		base=flag*(.88+.23*grain-.41*edge);
		if(a<3.41) base=vec3(.37,.39,.45)*(.6+.4*grain);
		base*=1.-.56*smoothstep(3.47,3.92,a);
		base+=col*.094*wet;
		base+=vec3(.42,.27,.11)*cone*grain;
	}
	float drain=step(2.69,a)*step(a,3.06)*step(4.87,b)*step(b,5.75);
	base=mix(base,vec3(.018,.04,.055),drain*step(.32,fract(d*8.))*.85);
	ALBEDO=base;
}
