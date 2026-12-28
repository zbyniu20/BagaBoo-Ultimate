shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec3 dye = vec3(1.);
uniform vec3 tint = vec3(1.);
uniform bool custom_fur = false;
uniform bool speaking = false;
uniform int kit = 0;
uniform sampler2D fibres : repeat_enable, filter_linear_mipmap;
varying vec2 fur_tile;
varying float fur_mask;
varying float bounce;
varying float highlight;
// Each accessory's vertices have the same UV.y. Collapse hidden parts to
// a single point before rasterization. No discarded fragments or alpha pass.
void vertex(){
	vec3 base = OUTPUT_IS_SRGB ? sqrt(COLOR.rgb) : COLOR.rgb;
	vec3 fur = base * (OUTPUT_IS_SRGB ? dye : dye*dye);
	if (custom_fur) {
		vec3 painted=tint*(base.r*1.35+.07)+vec3(.07*base.g);
		fur=OUTPUT_IS_SRGB ? painted : painted*painted;
	}
	// Soft frost along the outward edges of the fur. No extra pass.
	vec3 n=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
	float edge=1.-abs(n.z);
	fur_tile=vec2(VERTEX.x+.44*VERTEX.z+.19*VERTEX.y,VERTEX.y-.24*VERTEX.z)*vec2(2.28,1.12);
	fur_mask=UV.x;
	// Follow the grain across the shoulder, without expanding the silhouette.
	fur_tile.x+=.052*NORMAL.y+.027*NORMAL.z;
	fur_tile.y+=.08*NORMAL.x*NORMAL.z;
	bounce=.18+.12*max(0.,n.z)+.08*max(0.,n.y);
	highlight=.41*edge*edge+.09*max(n.y,0.);
	if(UV.y>=1.22 && UV.y<1.7) highlight+=1.36*pow(max(dot(n,vec3(-.35,.48,.8)),0.),12.);
	COLOR.rgb=mix(base,fur*(.93+.21*n.y)+vec3(.081,.138,.18)*edge*edge,UV.x);
	int part=int(round(UV.y*4.0));
	if (part==5 || part==6) {
		// Local head forward is -Z. Limit the pupil to the sclera in both eyes.
		float phase=mod(TIME+tint.g*3.2+tint.b,4.7);
		float blink=smoothstep(.0,.083,abs(phase-.11));
		if (speaking) blink*=.92+.08*sin(TIME*9.);
		if (part==6) VERTEX.x+=.0024*sin(TIME*2.7+tint.g);
		if (part==6) {
			vec3 viewer=normalize(-MODELVIEW_MATRIX[3].xyz)*mat3(MODELVIEW_MATRIX);
			VERTEX.x+=clamp(viewer.x,-.6,.6)*.015;
			VERTEX.y+=clamp(viewer.y,-.35,.35)*.012;
		}
		VERTEX.y=.026+(VERTEX.y-.026)*(.063+.937*blink);
	} else if (part==7 && !speaking) {
		float cheek=smoothstep(.03,.13,abs(VERTEX.x));
		VERTEX.y+=cheek*(.003+.0015*sin(TIME*1.8+tint.r));
	} else if (part==7 && speaking) {
		float lip=1.-smoothstep(.0,.12,abs(VERTEX.x));
		VERTEX.y-=lip*(.008+.006*sin(TIME*31.));
		VERTEX.z+=.003*lip;
	} else if (part>0 && part<=4) {
		int mode=kit%8;
		if (mode==1 || (mode==2 && part<=2) || (mode==3 && part==2)
			|| (mode==4 && part==1) || (part==3 && (kit&8)!=0)
			|| (part==1 && kit>=16)) VERTEX=vec3(0.);
		if (mode>=5) {
			vec3 accent=mode==5 ? vec3(.16,1.,.86) : (mode==6 ? vec3(1.,.72,.24) : vec3(.82,.43,1.));
			COLOR.rgb=max(max(base.r,base.g),base.b)*(OUTPUT_IS_SRGB ? accent : accent*accent);
		}
	}
}
void fragment(){
	float hair=texture(fibres,fur_tile).g;
	vec3 fur_color=COLOR.rgb*(1.+(hair-.5)*.53*fur_mask);
	fur_color+=vec3(.035,.025,.014)*smoothstep(.59,.86,hair)*fur_mask;
	ALBEDO=fur_color;
	EMISSION=fur_color*bounce+vec3(.064,.103,.155)*highlight;
	if (UV.y>=1.22 && UV.y<1.7) EMISSION+=COLOR.rgb*.27;
	ROUGHNESS = 1.;
}
