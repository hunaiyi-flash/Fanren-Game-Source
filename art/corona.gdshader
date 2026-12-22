shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
uniform sampler2D clouds : repeat_enable, filter_linear;
uniform vec4 tint : source_color;
uniform float clock;
uniform float fullness;
void fragment() {
 vec2 p=UV*2.-1.;
 float r=length(p);
 float phase=atan(p.y,p.x);
 vec2 a=vec2(cos(phase),sin(phase));
 vec2 d=vec2(cos(phase+r*3.-clock*1.7),sin(phase+r*3.-clock*1.7));
 float warp=texture(clouds,d*.038+p*.021-vec2(clock*.054,.03)).r;
 float veil=texture(clouds,p*.118+d*.056+a*.014+warp*.023+vec2(clock*.023,0.)).r;
 float beam=texture(clouds,a*.203+vec2(.011*clock,r*.013)).r;
 float filament=abs(veil-.49);
 float line=exp(-filament*55.)+.36*exp(-filament*11.);
 float shock=exp(-34.*abs(r-.18-.35*fullness-.05*warp));
 float dust=pow(max(0.,1.-r),2.4);
 float flare=pow(max(0.,1.-r),5.)*(.23+pow(beam,5.)*2.);
 float trace=.35*line+.14*veil+.36*shock;
 float f=(trace*1.56+dust*.35)*dust+flare;
 f+=exp(-135.*abs(p.y+.12*p.x))*exp(-abs(p.x)*6.)*.87;
 ALBEDO=mix(tint.rgb,vec3(1.),exp(-11.*r));
 ALPHA=f*tint.a;
}
