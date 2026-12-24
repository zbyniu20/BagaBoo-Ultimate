shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
varying vec3 pigment;
varying float shade;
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
	pigment=OUTPUT_IS_SRGB ? INSTANCE_CUSTOM.rgb : INSTANCE_CUSTOM.rgb*INSTANCE_CUSTOM.rgb;
	// Cold skylight along upper edges, ambient occlusion below the waist.
	shade=.54+.35*smoothstep(-.4,2.4,p.y)+.11*normal.y;
	shade*=.92+.08*VERTEX.y;
	height=p.y;
	roll=normal.y;
}
void fragment(){
	vec3 a=texture(patina,tile*.61).rgb;
	vec3 b=a.gbr;
	float dirt=a.r*.65+b.r*.35;
	vec3 c=pigment;
	// Antialiased mineral veins and staggered grout instead of a uniform grid.
	float detail=1.-smoothstep(.032,.21,max(fwidth(tile.x),fwidth(tile.y)));
	float grain=0.;
	if(surface==0){
		vec2 unit=tile*vec2(1.36,.91);
		unit.x+=.5*mod(floor(unit.y),2.);
		float seam=.5-max(abs(fract(unit.x)-.5),abs(fract(unit.y)-.5));
		float veins=1.-smoothstep(.0,.052,abs(a.r+b.g*.26-.67));
		c*=1.+detail*(veins*.09-.2*(1.-smoothstep(.0,.035,seam)));
		c*=.77+.55*dirt;
		c*=1.-.26*detail*(1.-smoothstep(.001,.014,seam));
		grain=a.r;
		ROUGHNESS=.88;
	}else if(surface==1){
		c*=.53+.68*a.g+.36*b.g;
		c+=vec3(.11,.061,.035)*smoothstep(.76,.97,b.g);
		float rings=sin(21.*tile.x+7.*a.g+3.*b.r);
		c*=1.+(.085*rings+.065*b.r)*detail;
		grain=a.g;
		ROUGHNESS=.77;
	}else if(surface==2){
		float oxide=smoothstep(.45,.94,a.b*.73+b.b*.27);
		c=mix(c*(.76+.53*b.r),vec3(.30,.154,.105)*(.62+dirt),oxide*.62);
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
	ALBEDO=c*shade;
	// A soft floor bounce preserves detail at the far end of an unlit passage.
	EMISSION=c*vec3(.095,.12,.17)*(.5+shade)+c*.13*roll;
	NORMAL_MAP=vec3(.5+.18*(grain-.5),.5+.13*(b.r-.5),1.);
}
