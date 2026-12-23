shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform sampler2D atlas : source_color, filter_nearest_mipmap, repeat_disable;
uniform vec4 coat : source_color = vec4(0.14, 0.13, 0.16, 1.0);
void fragment(){
    vec2 sample_uv=UV;
    if (UV.y<-.01) {
        sample_uv=vec2(UV.x*.96+UV.y*.01,.24+UV.y*.074);
    }
    vec3 sample_color=texture(atlas,sample_uv).rgb;
    if (UV.y<.5) {
        float grain=sample_color.r/(OUTPUT_IS_SRGB ? .14118 : .01764);
        if (UV.y<-.01){
            float rim=1.0-clamp(dot(NORMAL,VIEW),0.0,1.0);
            grain=1.07+(grain-1.)*.80+rim*rim*.58;
        }
        ALBEDO=coat.rgb*clamp(grain,.48,2.1);
    } else {
        ALBEDO=sample_color;
    }
    ROUGHNESS=1.;
}
