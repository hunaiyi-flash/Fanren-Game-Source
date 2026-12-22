shader_type spatial;
render_mode blend_add, cull_disabled, depth_draw_never, unshaded, fog_disabled;
uniform sampler2D smoke : repeat_enable, filter_linear;
uniform vec3 hue;
uniform float energy;
uniform float phase;
uniform float kind;
float fb(vec2 p){
 float a=texture(smoke,p*.017).r;
 float b=texture(smoke,p*.041+vec2(a*.056,0.)).r;
 float c=texture(smoke,p*.089+vec2(.0,b*.046)).r;
 return a*.42+b*.36+c*.22;
}
void fragment(){
 vec2 p=UV*2.-1.;
 float r=length(p);
 float a=atan(p.y,p.x+.00001);
 vec2 spin=vec2(cos(a+phase*.55),sin(a+phase*.55));
 vec2 swirl=vec2(cos(a-r*1.8+phase*.17),sin(a-r*1.8+phase*.17));
 float v=fb(spin*4.+swirl*r*8.-phase*.41);
 float n=fb(p*7.-swirl*(v*2.+phase*.23));
 float mist=max(0.,n*1.8-.41);
 float smoke_r=r-.60+v*.082;
 float edge=exp(-abs(smoke_r)*29.);
 float threads=pow(max(.0,cos(smoke_r*38.+n*9.)),8.)*exp(-abs(smoke_r)*6.);
 float fan=pow(.5+.5*sin(a*31.+n*5.+phase*2.),9.);
 float fall=1.-smoothstep(.54,1.,r);
 float power=0.;
 float pearl=0.;
 if(kind<.5){
  // A veil of drifting gold and long light shafts behind the lock.
  power=mist*mist*.67+(.21+fan*.32)*v+edge*.52*mist+threads*.44;
  pearl=.19*edge+.16*threads;
 }else if(kind<1.5){
  // Hollow membrane with spiralling ribbons of pink light.
  float lip=r-.718+.047*(n-.5);
  float arc=pow(max(.0,cos(45.*lip-6.*v+phase)),4.)*exp(-abs(lip)*7.);
  power=(mist*.64+.47*arc+.38*fan)*smoothstep(.22,.79,r)+.71*exp(-abs(lip)*33.);
  pearl=.69*exp(-abs(lip)*113.)+.19*arc;
 }else if(kind<2.5){
  // Fire between the caster's hands.
  power=(mist+.16)*exp(-r*1.73)+exp(-r*6.)*1.46+threads*.49;
  pearl=exp(-r*9.)*2.3+pow(mist,4.)*.64;
 }else if(kind<3.5){
  float wave=abs(r-.72+.058*(v-.5));
  power=exp(-wave*10.)*(mist+.38*fan)+.37*threads;
  pearl=.59*exp(-wave*75.);
 }else{
  // A polished mirror with a scalloped lip and a moving band of reflected light.
  float border=r-.70+.029*cos(8.*a+phase*.46);
  float rim=exp(-abs(border)*92.)+.65*exp(-abs(border+.069)*138.);
  float plane=p.x-.45*p.y+.65*sin(phase*1.84);
  float flash=exp(-abs(plane)*12.)+.61*exp(-abs(plane-.13)*57.);
  float petals=abs(r-.546-.066*cos(a*8.+phase*.46));
  float glass=1.-smoothstep(.53,.71,r);
  float gleam=pow(max(0.,cos(a*8.+phase*.46)),6.)*exp(-abs(border)*13.);
  power=glass*(.24+.45*mist+.79*flash)+rim*1.32+.87*gleam+exp(-petals*64.)*.66;
  pearl=.73*rim+.51*gleam+.42*flash*glass;
 }
 ALBEDO=hue*power+vec3(1.,.94,.84)*pearl;
 ALPHA=energy*fall;
}
