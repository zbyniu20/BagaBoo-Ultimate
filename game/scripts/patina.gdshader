shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
varying vec3 pigment;
varying float shade;
uniform int surface;
varying vec2 tile;
varying float roll;
varying vec3 location;
varying float up_face;
varying vec2 panel;
varying vec2 half_size;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 normal=abs(normalize(mat3(MODEL_MATRIX)*NORMAL));
	vec2 v=normal.y>.65 ? p.xz : vec2(normal.x>.65 ? p.z : p.x,p.y);
	if(normal.y>.65 && length(MODEL_MATRIX[0].xyz)>length(MODEL_MATRIX[2].xyz)) v=v.yx;
	tile=v;
	location=p;
	up_face=max(0.,(MODEL_NORMAL_MATRIX*NORMAL).y);
	pigment=OUTPUT_IS_SRGB ? INSTANCE_CUSTOM.rgb : INSTANCE_CUSTOM.rgb*INSTANCE_CUSTOM.rgb;
	// Cold skylight along upper edges, ambient occlusion below the waist.
	shade=.54+.35*smoothstep(-.4,2.4,p.y)+.11*normal.y;
	shade*=.92+.08*VERTEX.y;
	// Local face coordinates keep the wear on the same edge after rotation.
	vec3 size3=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	vec3 local=VERTEX*size3;
	panel=abs(NORMAL.y)>.5 ? local.xz : (abs(NORMAL.x)>.5 ? local.zy : local.xy);
	half_size=.5*(abs(NORMAL.y)>.5 ? size3.xz : (abs(NORMAL.x)>.5 ? size3.zy : size3.xy));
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
		float plank=abs(fract(tile.x*3.1)-.5);
		c*=1.+(.089*rings+.065*b.r-.22*smoothstep(.45,.5,plank))*detail;
		grain=a.g;
		ROUGHNESS=.77;
	}else if(surface==2){
		float oxide=smoothstep(.45,.94,a.b*.73+b.b*.27);
		c=mix(c*(.76+.53*b.r),vec3(.30,.154,.105)*(.62+dirt),oxide*.62);
		grain=b.b;
		METALLIC=.58-.42*oxide;
		ROUGHNESS=.34+.59*oxide;
	}else{
		vec2 uv=tile*vec2(1.56,3.8);
		uv.x+=mod(floor(uv.y),2.)*.5;
		vec2 f=abs(fract(uv)-.5);
		c*=(.73+.54*dirt)*(.53+.47*smoothstep(.0,.052,.5-max(f.x,f.y)));
		grain=a.r;
		ROUGHNESS=.93;
	}
	vec2 dist=half_size-abs(panel);
	float polish=(1.-smoothstep(.0,.022,min(dist.x,dist.y)))*detail*smoothstep(.02,.095,min(half_size.x,half_size.y));
	c+=polish*(.42+.58*dirt)*(surface==2 ? vec3(.23,.18,.13) : vec3(.077,.059,.042));
	// Only horizontal surfaces receive the grounding bands. No second view.
	float upward=step(.73,up_face);
	float seam=min(dist.x,dist.y);
	float falloff=1.-smoothstep(.0,.11,seam);
	float broad=smoothstep(.19,.62,min(half_size.x,half_size.y));
	float grounding=1.-.26*falloff*broad*detail;
	vec2 repeat_pos=mod(location.xz+2.,4.)-2.;
	float bounce=clamp(1.-dot(repeat_pos,repeat_pos)*.26,0.,1.);
	// Subtle dark bevel and mineral spotting, using the existing sample.
	float lip=smoothstep(.022,.069,seam)*(1.-smoothstep(.069,.129,seam));
	c*=grounding*(1.-.071*lip*detail);
	c+=vec3(.058,.096,.118)*polish*(.39+.61*upward);
	c+=vec3(.038,.021,.009)*bounce*bounce*upward*detail;
	ALBEDO=c*shade;
	// A soft floor bounce preserves detail at the far end of an unlit passage.
	EMISSION=c*vec3(.119,.141,.205)*(.5+shade)+c*.13*roll;
	NORMAL_MAP=vec3(.5+.18*(grain-.5),.5+.13*(b.r-.5),1.);
}
