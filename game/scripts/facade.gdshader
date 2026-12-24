shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 pos;
varying vec4 style;
varying vec3 seed;
varying vec3 wall;
varying vec2 block;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	seed=MODEL_MATRIX[3].xyz;
	wall=abs(mat3(MODEL_MATRIX)*NORMAL);
	style=INSTANCE_CUSTOM;
	vec2 h=fract(seed.xz*vec2(.1837,.3641));
	block=vec2(fract(17.37*h.x+3.4*h.y),length(MODEL_MATRIX[1].xyz));
}
float hash(vec2 p){
	vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment(){
	vec3 neon=mix(vec3(.12,.87,.94),style.rgb,step(.41,block.x));
	if(block.x>.78) neon=vec3(1.,.24,.39);
	vec3 dark=vec3(.055,.078,.136);
	vec3 stone=dark+.068*neon;
	vec3 paint=stone;
	if(style.a<.12 && wall.y<.01){
		float x=wall.x>.01 ? pos.z : pos.x;
		float district=block.x;
		vec2 cell=vec2(x*(district>.54 ? .76 : 1.14), (pos.y-2.65)*.59);
		vec2 pane=abs(fract(cell)-.5);
		float light=hash(floor(cell)+seed.xz);
		float window=1.-smoothstep(.338,.365,max(pane.x,pane.y));
		float glass=step(.024,pane.x)*step(.026,pane.y);
		float warm=step(.74,light);
		vec3 lit=mix(neon*vec3(.82,.98,1.),vec3(1.,.72,.38),warm);
		paint=stone*(.76+step(.066,pane.y)*.19+district*.43);
		paint=mix(paint,mix(dark*.6,lit,step(.67,light)*glass*(.7+light*.23)),window);
		float sill=step(.351,pane.y)*step(pane.y,.39)*step(pane.x,.4);
		paint+=sill*neon*.21;
		paint+=lit*.085*step(.67,light)*smoothstep(.2,.48,pane.y);
		paint*=.82+.18*step(.035,abs(fract(pos.y*2.36)-.5));
		// Shop windows, ribbed shutters and illuminated harbour marquees.
		float local=x-(wall.x>.01 ? seed.z : seed.x);
		float edge=abs(local);
		float y=pos.y;
		paint*=.64+.31*smoothstep(1.,block.y,y);
		paint+=neon*.29*step(1.86,edge);
		if(y<2.66){
			float bay=fract(local*.75+.5);
			float shutter=step(.24,fract(y*5.));
			float jamb=step(.06,bay)*step(bay,.94)*step(edge,1.81);
			float warmbay=step(.46,fract(floor(local*.75+.5)*.381+district));
			vec3 tint=mix(neon,vec3(1.,.61,.29),warmbay);
			float panel=jamb*step(.28,y)*step(y,1.94);
			float shade=1.-.71*step(.88,y)*step(y,1.51)*step(.38,bay)*step(bay,.76);
			paint=dark*.66+panel*mix(stone*.6*shutter,tint*(.17+.54*y)*shade,step(.34,district));
			paint+=neon*(.12+.72*step(2.07,y)*step(y,2.13)+.58*step(2.56,y))*jamb;
			vec2 logo=vec2(local*1.52,y-2.34);
			float glyph=abs(abs(fract(logo.x)-.5)+abs(logo.y)*2.-.32);
			paint+=step(2.13,y)*step(y,2.56)*step(glyph,.056)*step(edge,1.94)*neon;
			paint*=.43+.57*smoothstep(0.,1.4,y);
		}
	} else if(style.a>.63) paint=neon;
	else if(style.a<.37) paint=dark+neon*.36;
	ALBEDO=paint;
}
