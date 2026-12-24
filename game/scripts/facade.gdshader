shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 pos;
varying vec4 style;
varying vec3 seed;
varying vec3 wall;
varying vec2 block;
varying float sun;
void vertex(){
	style=INSTANCE_CUSTOM;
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
		float aa=1.-smoothstep(.034,.12,fwidth(x)+fwidth(y));
		float mortar=step(.93,fract(y*5.7))+step(.952,fract(x*2.7+.5*mod(floor(y*5.7),2.)));
		paint=brick*(1.-.19*mortar*aa);
		if(y>2.91){
			vec2 bay=vec2(x*(lot>.6 ? .73 : .51)+.5,(y-2.91)/2.42);
			vec2 pane=abs(fract(bay)-.5);
			float lamp=hash(floor(bay)+seed.xz);
			float window=step(pane.x,.308)*step(pane.y,.316)*step(edge,1.85);
			vec3 glass=mix(vec3(.055,.108,.172),vec3(1.,.693,.37),step(.58,lamp));
			glass*=.72+.28*fract(bay.y)+.11*step(.19,pane.x);
			paint=mix(paint,trim*.83,step(pane.x,.35)*step(pane.y,.347)*step(edge,1.93));
			paint=mix(paint,glass,window*step(.021,pane.x)*step(.015,pane.y));
			paint+=.16*step(.445,pane.y);
			paint*=.71+.29*smoothstep(.02,.23,fract(bay.y));
			if(lot>.44 && fract(bay.y)<.29 && edge<1.84){
				float rail=max(step(.78,fract(x*6.)),step(.25,fract(bay.y)));
				paint=mix(paint,slate*.56,rail);
			}
		}else{
			float door=step(abs(x-.94),.51);
			float pane=step(edge,1.77)*step(.28,y)*step(y,2.11);
			vec3 shop=mix(vec3(.137,.248,.338),vec3(1.,.69,.36),step(.35,lot));
			float jamb=max(step(.93,fract(x*1.41)),step(1.71,y)*step(y,1.8));
			shop*=.52+.5*y-.29*step(.33,fract(x*2.4))*step(y,1.22);
			if(lot<.19) shop=slate*(.68+step(.86,fract(y*6.))*.74);
			paint=mix(paint,mix(shop,slate,jamb),pane);
			if(door>.5 && y<2.18){
				paint=slate*(1.+step(1.,y)*step(abs(x-.94),.36)*2.);
				paint+=step(abs(x-1.23),.038)*step(abs(y-1.),.14)*trim;
			}
			if(y>2.18 && y<2.82) paint=mix(slate,trim,.32*step(.25,lot));
			if(y>2.51 && y<2.72 && edge<1.71) paint+=trim*(lot>.55 ? .8 : .22);
			paint*=.44+.56*smoothstep(.04,1.52,y);
		}
		if(civic || district==12.){
			float bars=step(.87,fract(x*2.4));
			paint=mix(vec3(.084,.102,.136),style.rgb*.38,.41+bars*.4);
			if(y>2.65 && fract((y-2.65)/2.42)<.39)
				paint=mix(vec3(.98,.54,.24),slate,step(.86,fract(x*1.8)));
			if(y<2.33 && edge<1.6) paint=slate*(.55+.39*step(.79,fract(y*5.)));
			if(edge>1.82) paint=vec3(.49,.25,.12);
		}
		if(glass){
			vec2 glassUV=fract(vec2(x*1.23,y*.416));
			float reflection=.58+.33*sin(pos.y*.52+pos.z*.7+pos.x);
			paint=mix(vec3(.021,.079,.123),style.rgb*.64,reflection);
			if(glassUV.x>.93 || glassUV.y>.93) paint=slate*.52;
			if(fract(y*.416)<.045) paint=trim;
			if(y<2.4) paint*=.56;
		}
		if(district==6. && y>3.){
			float bay=abs(fract(x*.57+.5)-.5);
			float arch=fract((y-3.)/4.84);
			paint=brick*(1.0-.17*mortar*aa);
			if(bay<.26 && arch>.15 && arch<.92-1.24*bay)
				paint=mix(vec3(.77,.22,.59),vec3(.38,.47,1.),fract(y*1.13))*step(.024,bay);
		}
		if(district>0. && district<11. && wall.z>.01 && edge<.77 && y<2.32){
			paint=vec3(.033,.07,.111);
			if(edge>.682 || y>2.22) paint=vec3(.16,.91,.73);
			if(y>.89 && y<1.11 && abs(x-.45)<.046) paint=vec3(1.,.72,.23);
			if(y>1.35 && y<2.05 && edge<.535) paint=mix(slate,trim,.38);
		}
		paint*=.55+.45*smoothstep(.0,.68,block.y-y);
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
		paint=wall.z>.1 ? brick : slate*(.85+.22*step(.15,fract(pos.y*5.)));
	}else if(style.a<.31) paint=trim*.63;
	ALBEDO=paint*sun;
}
