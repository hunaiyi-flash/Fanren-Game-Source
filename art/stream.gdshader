shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
uniform sampler2D eddy : repeat_enable, filter_linear_mipmap;
uniform float clock;
void fragment(){
 float u=UV.x;
 float y=UV.y*2.-1.;
 float f=1.-u;
 float w=texture(eddy,vec2(u*.36-clock*.222,y*.041+clock*.04)).r-.5;
 float s=texture(eddy,vec2(u*.19-clock*.166,y*.216+w*.033)).g;
 float side=y+w*(.05+.37*u);
 float spine=abs(side);
 float haze=exp2(-6.6*spine*spine)*(.35+.56*s);
 float center=exp2(-32.*spine)*(.81+.26*w);
 float shine=exp2(-245.*spine*spine);
 float split=abs(side-.243*sin(7.*u+8.*clock)*u);
 float thread=exp2(-56.*split);
 float ripple=abs(fract(side*4.5+2.5*w+.5)-.5);
 float filament=exp2(-29.*ripple)*exp2(-13.*spine*spine)*s;
 float tip=1.-smoothstep(.0,.14,u);
 vec3 tone=COLOR.rgb;
 vec3 halo=tone*1.19*(.57*haze+.74*filament+.44*thread+.83*shine);
 vec3 core=mix(vec3(.9,.976,1.),tone,.18)*center;
 ALBEDO=halo+core+tone*tip*.31*exp(-9.*spine);
 ALPHA=COLOR.a*(1.-smoothstep(.34,1.,u))*(1.-smoothstep(.74,1.,abs(y)))*(1.-.31*u);
}
