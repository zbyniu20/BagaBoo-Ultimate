shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec3 dye = vec3(1.);
uniform vec3 tint = vec3(1.);
uniform bool custom_fur = false;
uniform int kit = 0;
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
	COLOR.rgb=mix(base,fur*(.93+.13*n.y)+vec3(.046,.095,.123)*edge*edge,UV.x);
	int part=int(round(UV.y*4.0));
	if (part>0) {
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
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.;
}
