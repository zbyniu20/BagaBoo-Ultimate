shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform vec4 base : source_color;
uniform int surface;
varying vec2 tile;
varying float roll;
varying float height;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 normal=abs(normalize(mat3(MODEL_MATRIX)*NORMAL));
	vec2 v=normal.y>.65 ? p.xz : vec2(normal.x>.65 ? p.z : p.x,p.y);
	if(normal.y>.65 && length(MODEL_MATRIX[0].xyz)>length(MODEL_MATRIX[2].xyz)) v=v.yx;
	tile=v;
	height=p.y;
	roll=normal.y;
}
void fragment(){
	vec3 a=texture(patina,tile*.61).rgb;
	vec3 b=texture(patina,tile*1.47+vec2(.31,.43)).rgb;
	float dirt=a.r*.65+b.r*.35;
	vec3 c=base.rgb;
	float grain=0.;
	if(surface==0){
		float seam=min(abs(fract(tile.x*1.8)-.5),abs(fract(tile.y*.92)-.5));
		c*=.77+.55*dirt;
		c*=.63+.37*smoothstep(.001,.014,seam);
		grain=a.r;
		ROUGHNESS=.88;
	}else if(surface==1){
		c*=.53+.68*a.g+.36*b.g;
		c+=vec3(.11,.061,.035)*smoothstep(.76,.97,b.g);
		grain=a.g;
		ROUGHNESS=.77;
	}else if(surface==2){
		float oxide=smoothstep(.45,.94,a.b*.73+b.b*.27);
		c=mix(c*(.76+.53*b.r),vec3(.44,.195,.112)*(.62+dirt),oxide*.81);
		grain=b.b;
		METALLIC=.58-.42*oxide;
		ROUGHNESS=.39+.55*oxide;
	}else{
		vec2 uv=tile*vec2(1.56,3.8);
		uv.x+=mod(floor(uv.y),2.)*.5;
		vec2 f=abs(fract(uv)-.5);
		c*=(.73+.54*dirt)*(.53+.47*smoothstep(.0,.052,.5-max(f.x,f.y)));
		grain=a.r;
		ROUGHNESS=.93;
	}
	ALBEDO=c*(.74+.26*smoothstep(.05,1.,height)+roll*.11);
	// A soft floor bounce preserves detail at the far end of an unlit passage.
	EMISSION=c*(.14+.15*roll);
	NORMAL_MAP=vec3(.5+.18*(grain-.5),.5+.13*(b.r-.5),1.);
}
