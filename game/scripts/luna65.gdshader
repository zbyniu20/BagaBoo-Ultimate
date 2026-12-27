shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D stone : repeat_enable, filter_linear_mipmap;
uniform vec4 tint : source_color;
varying vec3 world_normal;
void vertex(){world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
	vec3 n=normalize(world_normal);
	vec2 shell=n.xy*.54+n.z*.16;
	vec3 rock=texture(stone,shell).rgb;
	float phase=smoothstep(-.42,.51,dot(n,vec3(-.69,.32,.71)));
	float ridge=smoothstep(.43,.58,rock.b+.12*rock.r);
	float fresnel=1.-abs(n.z);
	vec3 halo=mix(vec3(.26,.26,.41),tint.rgb,phase);
	ALBEDO=halo*(1.-.19*ridge+.095*rock.g)+tint.rgb*.23*fresnel*fresnel;
}
