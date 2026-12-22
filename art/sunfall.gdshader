shader_type spatial;
render_mode blend_add,depth_draw_never,unshaded,cull_disabled,fog_disabled;
uniform sampler2D storm: repeat_enable,filter_linear;
uniform float clock;
uniform float power;
uniform float compression;
void fragment(){
 vec2 p=(UV-.5)*vec2(2.,1.);
 float v=clock*(1.+compression*.74);
 vec2 wind=vec2(p.x*1.24,p.y*.36-v*.64);
 float n=texture(storm,wind+vec2(0.,v*.18)).r;
 float mist=texture(storm,wind*2.4+vec2(n*.25,.0)).r;
 float w=p.x+.114*(mist-.5)+.059*sin(23.*p.y-8.*v);
 float radial=abs(w);
 float lip=pow(.5+.5*sin(w*39.+n*9.),5.);
 float hair=pow(.5+.5*cos(w*158.+n*17.+8.*v),12.);
 float sparks=pow(.5+.5*cos(w*173.+n*6.),12.)*pow(.5+.5*sin(32.*p.y-31.*v),9.);
 float core=exp(-6.*radial);
 float fall=(1.-smoothstep(.32,.5,abs(p.y)))*(1.-smoothstep(.52,.98,radial));
 float rays=mist*(lip+.79*hair)+sparks+.47*core;
 vec3 gold=vec3(1.,.58,.14)*(.53*core+rays*1.45)*n;
 vec3 pale=vec3(1.,.91,.62)*core*(rays*.936+compression*.28);
 ALBEDO=(gold+pale)*power*fall;
 ALPHA=fall;
}
