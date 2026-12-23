shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 pos;
varying vec4 style;
varying vec3 seed;
varying vec3 wall;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	seed=MODEL_MATRIX[3].xyz;
	wall=abs(mat3(MODEL_MATRIX)*NORMAL);
	style=INSTANCE_CUSTOM;
}
float hash(vec2 p){
	vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment(){
	vec3 neon=style.rgb;
	vec3 dark=vec3(.055,.078,.136);
	vec3 stone=dark+.12*neon;
	vec3 paint=stone;
	if(style.a<.12 && wall.y<.01){
		float x=wall.x>.01 ? pos.z : pos.x;
		float district=hash(seed.xz);
		vec2 cell=vec2(x*(district>.54 ? .76 : 1.14), (pos.y-2.65)*.59);
		vec2 pane=abs(fract(cell)-.5);
		float light=hash(floor(cell)+seed.xz);
		float window=1.-smoothstep(.338,.365,max(pane.x,pane.y));
		float glass=step(.024,pane.x)*step(.026,pane.y);
		float warm=step(.74,light);
		vec3 lit=mix(neon*vec3(.82,.98,1.),vec3(1.,.72,.38),warm);
		paint=stone*(.76+step(.066,pane.y)*.19+district*.43);
		paint=mix(paint,mix(dark*.6,lit,step(.57,light)*glass*(.7+light*.23)),window);
		float sill=step(.351,pane.y)*step(pane.y,.39)*step(pane.x,.4);
		paint+=sill*neon*.21;
		paint+=lit*.085*step(.57,light)*smoothstep(.2,.48,pane.y);
		paint*=.82+.18*step(.035,abs(fract(pos.y*2.36)-.5));
		if(pos.y<2.66){
			float slat=step(.22,fract(pos.y*5.));
			float panel=step(.145,abs(fract(x*.5)-.5));
			paint=dark*(.79+.5*panel*slat)+neon*.06;
			paint+=neon*(.26*exp(-abs(pos.y-2.35)*3.)+.77*step(2.34,pos.y)*step(pos.y,2.45));
			paint+=neon*.38*step(.38,fract(x*3.))*step(.64,pos.y)*step(pos.y,1.75)*panel*step(.63,district);
		}
		float frame=abs(fract((x+.53)*.92)-.5);
		float canopy=step(1.97,pos.y)*step(pos.y,2.31);
		paint=mix(paint,mix(neon,vec3(.89,.59,.32),step(.23,frame)),canopy*step(.47,district)*.68);
		paint*=.67+.33*smoothstep(0.,1.7,pos.y);
	} else if(style.a>.63) paint=neon;
	else if(style.a<.37) paint=dark+neon*.36;
	ALBEDO=paint;
}
