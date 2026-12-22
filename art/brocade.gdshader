shader_type spatial;
render_mode cull_disabled,unshaded;
uniform float time_s;
uniform float flight;
uniform float drift;
uniform float flex;
uniform float art;
uniform float hurt;
uniform float spark;
uniform float light;
varying vec3 pt;
varying vec3 norm;
varying float shimmer;
void vertex(){
 pt=VERTEX;
 float h=0.;
 float w=0.;
 if (flex>.5){
  h=clamp((flex>1.5?.839:-.092)-VERTEX.y,0.,1.61);
  float k=flex>1.5?.9:1.;
  w=h*h/(.29+h);
  float a=2.64*time_s-5.*h+VERTEX.x*4.;
  float b=.054*sin(a)+.033*sin(1.51*a+2.57*VERTEX.z);
  VERTEX.z+=w*(.055+.51*flight+b)*k;
  VERTEX.x+=w*(b*1.3-.33*drift+sin(time_s*1.89-3.51*h)*.069);
  VERTEX.y+=w*(.051+.21*flight+.33*b)*h;
 }
 shimmer=COLOR.a;
 norm=(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 n=normalize(norm);
 vec3 view=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 if(dot(n,view)<0.) n=-n;
 vec3 sun=normalize(vec3(.76,.48,-.32));
 vec3 soft=normalize(vec3(-.61,.59,.62));
 float edge=pow(1.-abs(dot(n,view)),3.2);
 vec3 base=COLOR.rgb;
 float grain=sin(pt.x*1300.+pt.y*260.)*sin(pt.y*985.-pt.z*725.);
 float gold=smoothstep(.11,.26,base.r-base.b);
 float jewel=smoothstep(.14,.42,base.g-base.r);
 float hair=art;
 float diff=.13+.39*abs(dot(n,soft))+.3*max(0.,n.y)+.57*max(0.,dot(n,sun));
 vec3 r=reflect(-view,n);
 float env=pow(max(0.,dot(r,soft)),12.)+.45*pow(1.-abs(r.y-.32)*.5,19.);
 float hot=pow(max(0.,dot(r,sun)),17.);
 vec3 accent=vec3(.53,.81,1.)*env+vec3(1.,.81,.51)*hot;
 vec3 raw=base*(diff+grain*.058);
 raw+=accent*(.13+.55*gold)+gold*base*(.22+.29*sin(17.*r.y));
 raw+=edge*(vec3(.21,.44,.51)+gold*vec3(.4,.16,.02))*.47;
 raw+=jewel*(.44+.23*sin(time_s*2.4))*base;
 if (hair>.5){
  float sheen=pow(max(0.,cos(pt.y*8.-pt.z*5.+pt.x*.8)),22.);
  float lines=sin(726.*pt.x+18.*sin(4.*pt.y)+11.*pt.z)*.5+.5;
  raw=base*(diff+.29+lines*.32)+vec3(.17,.145,.175)*(env*.47+sheen*(.3+.35*lines))+vec3(.24,.24,.33)*edge;
 }
 if(art<.5 && flex>.5){
  float stripe=.49+.5*sin(pt.x*69.+pt.y*3.3+sin(pt.z*16.+time_s)*.64);
  raw+=vec3(.019,.042,.057)*stripe*(.5+.5*cos(5.*pt.y+1.));
 }
 raw+=light*vec3(.13,.36,.37)*(.4+edge);
 raw+=spark*vec3(.6,.86,.94)*(.08+.25*edge+.26*gold);
 ALBEDO=raw+hurt*vec3(.51,.071,.032);
}
