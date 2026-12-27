shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D frontage : source_color, filter_linear_mipmap, repeat_disable;
varying float orientation;
varying vec3 pos;
varying vec4 style;
varying vec3 seed;
varying vec3 wall;
varying vec2 block;
varying float sun;
void vertex(){
	style=INSTANCE_CUSTOM;
	orientation=NORMAL.z-NORMAL.x;
	if(style.a>.31 && style.a<.44 && VERTEX.y>0.) VERTEX.x*=.033;
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	seed=MODEL_MATRIX[3].xyz;
	wall=abs(mat3(MODEL_MATRIX)*NORMAL);
	sun=.78+dot(NORMAL,vec3(-.12,.18,.16));
	vec2 h=fract(seed.xz*vec2(.1837,.3641));
	block=vec2(fract(17.37*h.x+3.4*h.y),length(MODEL_MATRIX[1].xyz));
}
float hash(vec2 p){
	vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment(){
	float lot=block.x;
	vec3 trim=mix(style.rgb,vec3(.95,.86,.63),.45);
	vec3 slate=vec3(.085,.12,.17);
	vec3 brick=mix(vec3(.35,.176,.146),vec3(.49,.39,.286),step(.63,lot));
	if(lot<.34) brick=vec3(.175,.244,.315);
	vec3 paint=slate;
	if(style.a<.12 && wall.y<.01){
		float x=wall.x>.01 ? pos.z-seed.z : pos.x-seed.x;
		float y=pos.y;
		float edge=abs(x);
		float district=floor(style.a*100.+.5);
		bool civic=district==4. || district==2.;
		bool glass=district==5. || district==9.;
		if(district==1.) brick=vec3(.69,.58,.46);
		if(district==3.) brick=mix(vec3(.37,.08,.105),vec3(.21,.09,.19),lot);
		if(district==6.) brick=vec3(.23,.18,.27);
		if(district==7.) brick=mix(vec3(.07,.24,.31),vec3(.42,.55,.57),lot);
		float u=clamp(.5+x*orientation/4.24,.005,.995);
		float level=(y-2.91)/2.42;
		float floor_id=floor(level);
		float id=mod(floor(lot*16.)+district*3.,16.);
		// Different patterns for living floors. Explicit gradients keep
		// the mip level stable where buildings and floors meet.
		bool street=y<2.91 && district!=12.;
		float variant=street?id:mod(id+floor_id*3.+4.,16.);
		vec2 tile=vec2(mod(variant,4.),floor(variant*.25));
		vec2 scale=vec2(.25/4.24,.25*(street?.20:.17));
		float v=street?mix(218.,3.,clamp(y/2.42,0.,1.)):mix(380.,228.,fract(level));
		vec2 coords=(tile+vec2(u,v/384.))*.25;
		vec2 offset=vec2(x,y);
		vec3 baked=textureGrad(frontage,coords,dFdx(offset)*scale,dFdy(offset)*scale).rgb;
		baked=OUTPUT_IS_SRGB?baked:sqrt(max(baked,vec3(0.)));
		float floor_lamp=hash(vec2(seed.x+floor_id,seed.z));
		paint=baked*(.72+.35*floor_lamp);
		if(floor_lamp<.41) paint=mix(paint,paint*vec3(.18,.31,.52),.82);
		if(street){
			paint=baked*(.81+.21*lot);
			if(wall.x>.01 && mod(id,3.)<.5 && y<2.11){
				float rib=smoothstep(.72,.86,fract(y*7.7));
				paint=mix(slate,style.rgb*.38,.44*step(edge,1.76)+.42*rib);
				if(edge>1.82) paint=brick;
				if(y<.4) paint*=.42;
			}
			if(y>2.42) paint=mix(slate,style.rgb*.48,step(.6,fract(y*8.)));
			if(y>2.17 && y<2.36) paint*=1.33;
			if(wall.z>.01 && district>0. && edge<.64 && y<1.98){
				if(edge>.59 || y>1.92)paint=vec3(.18,.94,.76);
			}
			paint*=.49+.51*smoothstep(.04,.62,y);
		}else if(civic || district==12.){
			float bay=fract(x*.94);
			paint=mix(slate,style.rgb*.37,step(.76,bay));
			if(fract(level)<.54 && bay>.085 && bay<.741)
				paint=mix(vec3(.12,.22,.33),vec3(.99,.48,.21),step(.46,floor_lamp))*(.62+.38*step(.165,fract(y*2.9)));
			if(y<2.33) paint=slate*(.55+.39*step(.79,fract(y*5.)));
			if(edge>1.84) paint=vec3(.55,.28,.14);
		}else if(glass){
			vec2 grid=fract(vec2(x*1.52,level));
			float reflection=.48+.32*sin(pos.y*.52+pos.z*.7+pos.x);
			paint=mix(vec3(.021,.065,.132),style.rgb*.71,reflection);
			paint+=.47*baked*step(.56,floor_lamp);
			if(grid.x>.906 || grid.y>.95) paint=slate*.52;
			if(grid.y<.048) paint=trim;
			if(grid.y<.31) paint*=.53;
		}else if(district==6.){
			float bay=abs(fract(x*.57+.5)-.5);
			float arch=fract((y-3.)/4.84);
			paint*=.47;
			if(bay<.26 && arch>.15 && arch<.92-1.24*bay)
				paint=mix(vec3(.98,.26,.59),vec3(.38,.47,1.),fract(y*1.13))*step(.024,bay);
		}else{
			paint*=mix(vec3(1.),style.rgb+vec3(.28),.41);
			paint*=.74+.26*smoothstep(.0,.18,1.-fract(level));
		}
		paint*=.55+.45*smoothstep(.0,.45,block.y-y);
	}else if(style.a>.895){
		vec2 uv=fract(pos.xz/12.);
		float zone=round((style.a-.91)*100.);
		vec2 tile=fract((pos.xz+vec2(floor(pos.z*1.2)*.34,0.))*1.2);
		float grout=step(.05,min(tile.x,tile.y));
		float ring=abs(length(uv-.5)-.335);
		paint=mix(slate,style.rgb*.48,.18+.18*grout);
		vec2 v=abs(uv-.5);
		float edge=max(v.x,v.y);
		float stripe=fract((pos.x+pos.z)*.62);
		bool mark=false;
		if(zone==0.) mark=v.y>.41 && stripe<.4;
		else if(zone==1.) mark=abs(edge-.4)<.009 || abs(v.x-.26)<.005;
		else if(zone==2.) mark=abs(v.x+v.y-.38)<.014;
		else if(zone==3.) mark=edge>.38 && edge<.46 && stripe<.54;
		else if(zone==4.) mark=abs(fract(pos.x*.42)-.5)<.027 && v.y<.34;
		else if(zone==5.) mark=abs(uv.x-uv.y)<.008 || abs(uv.x+uv.y-1.)<.008;
		else if(zone==6.) mark=ring<.009;
		else if(zone==7.) mark=abs(v.y-.22)<.015 && fract(pos.x*.54)>.41;
		else mark=abs(v.y-.21-.035*sin(pos.x*1.6))<.012;
		if(mark) paint=mix(trim,slate,.36);
	}else if(style.a>.81){
		paint=mix(vec3(.47,.067,.093),trim,step(.49,fract((pos.x+pos.z)*2.65)));
	}else if(style.a>.63) paint=style.rgb;
	else if(style.a>.31 && style.a<.44){
		float line=step(.16,fract(pos.y*5.5));
		float stagger=step(.07,fract(pos.z*3.+floor(pos.y*5.5)*.49));
		paint=wall.z>.1 ? brick*(.78+.22*line) : slate*(.72+.39*line*stagger);
		if(wall.z>.1 && abs(pos.x-seed.x)<.38 && abs(pos.y-seed.y+.25)<.44){
			paint=vec3(.88,.52,.21)*step(.039,abs(pos.x-seed.x))*step(.036,abs(pos.y-seed.y+.25));
		}
	}else if(style.a<.31) paint=trim*.63;
	vec3 col=paint*sun;
	ALBEDO=OUTPUT_IS_SRGB?col:col*col;
}
