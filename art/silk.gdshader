shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never,shadows_disabled;
uniform vec4 tint:source_color=vec4(1.0);
void fragment(){
 float f=clamp(1.0-length(UV-.5)*2.,0.,1.);
 ALBEDO=tint.rgb;
 ALPHA=pow(f,2.)*tint.a;
}
