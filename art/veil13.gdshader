shader_type spatial;
render_mode blend_add,depth_draw_never,unshaded,fog_disabled,cull_disabled;
uniform sampler2D clouds: repeat_enable, filter_linear;
uniform float time;
uniform float intensity;
uniform float style;
float field(vec2 st){
 return .52*texture(clouds,st*.21).r+.31*texture(clouds,st*.58).r+.17*texture(clouds,st*1.41).r;
}
void fragment(){
 vec2 p=UV*2.-1.;
 float r=length(p);
 float theta=atan(p.y,p.x+.00001);
 float s=time;
 vec3 glow=vec3(0.);
 float soft=1.-smoothstep(.6,1.,r);
 if(style<.5){
  // Torn violet streamers rising behind the sleeve.
  vec2 flow=vec2(p.x*1.76,p.y*.61+s*.69);
  float storm=field(flow+vec2(sin(3.*p.y+s)*.125,0.));
  float warp=p.x+.49*(storm-.51)+.061*sin(5.*p.y+3.*s);
  float filaments=field(vec2(5.6*warp,p.y+s*1.8));
  float fog=smoothstep(.24,.79,filaments)*smoothstep(.26,.68,storm);
  float line=exp(-abs(abs(warp)-.45)*18.)*filaments;
  glow=vec3(.58,.071,.92)*(.76*fog+.55*line)*soft;
  glow+=vec3(.87,.11,.51)*(.34*storm+.16)*exp(-r*r*3.4);
 }else{
  float swirl=theta-s*1.45+r*3.1;
  vec2 st=vec2(cos(swirl),sin(swirl))*(.6+.9*r);
  float mist=field(st-vec2(s*.41,.0));
  float knots=field(st*2.74+vec2(.11,mist-s*.87));
  float blaze=pow(max(.0,.5+.5*sin(swirl*13.+12.*mist+3.*knots)),4.);
  float lip=r-.46+.21*(.46-mist)+.073*(.46-knots);
  float band=exp(-abs(lip)*18.);
  float swirl_light=pow(smoothstep(.31,.87,mist+.14*knots),2.)*(blaze*.36+.63);
  float knot=exp(-abs(lip)*62.)+exp(-abs(lip+.12+.04*sin(7.*theta+s*4.))*57.);
  if(style<1.5){
   glow=vec3(.514,.12,.94)*(swirl_light+.55*band+.73*exp(-3.*r));
   glow+=vec3(1.,.26,.79)*(.54*knot+.28*blaze)*mist;
   glow+=vec3(.98,.78,1.)*(.83*exp(-14.*r)+.21*knot);
  }else{
   float edge=r-.52+(.57-knots)*.095;
   float rays=pow(.5+.5*sin(63.*theta+12.*mist+4.*knots),5.);
   float arcs=exp(-abs(edge)*27.)*mist+.36*exp(-abs(edge-.061)*31.);
   glow=vec3(1.,.63,.17)*(swirl_light*.74+arcs*.78+blaze*.43+rays*.41)*mist;
   glow+=vec3(1.,.91,.61)*exp(-abs(edge)*96.)*.68;
   if(style>2.5)glow*=smoothstep(.29,.57,r);
  }
  glow*=soft;
 }
 ALBEDO=glow*intensity;
 ALPHA=1.;
}
