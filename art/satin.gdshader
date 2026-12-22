shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
#include "res://art/visage.gdshaderinc"
#include "res://art/garment14.gdshaderinc"
uniform float role=0.;
uniform vec4 duel_lamp;
uniform sampler2D groom : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D weave : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mesh_links : repeat_enable, filter_linear_mipmap;
uniform vec3 light_point;
uniform vec3 light_color;
uniform vec3 secondary;
uniform float power;
uniform float hurt;
uniform float fire;
uniform vec3 backlight;
varying vec3 pos;
varying vec3 world_n;
varying vec3 eye;
varying vec3 grain_dir;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(role>.5 && thorax.w>.01){
  vec3 corrected=tailor_vertex(pos,UV);
  VERTEX+=transpose(mat3(MODEL_MATRIX))*(corrected-pos)/max(.001,dot(MODEL_MATRIX[0].xyz,MODEL_MATRIX[0].xyz));
  pos=corrected;
 }
 eye=CAMERA_POSITION_WORLD-pos;
 world_n=MODEL_NORMAL_MATRIX*NORMAL;
 grain_dir=MODEL_NORMAL_MATRIX*TANGENT;
}
float sat(float u){return clamp(u,0.,1.);}
float lobe(float x,float width){return exp2(-width*x*x);}
void fragment(){
 vec3 n=normalize(world_n);
 vec3 v=normalize(eye);
 if(dot(n,v)<0.) n=-n;
 vec3 rim_light=normalize(vec3(.94,.55,-.46));
 vec3 bounce=normalize(vec3(-.55,.91,.18));
 vec3 warm=vec3(1.,.724,.47);
 vec3 cool=vec3(.51,.735,.99);
 vec3 h=normalize(rim_light+v);
 vec3 h2=normalize(bounce+v);
 float y=UV.x;
 float fabric=round(UV.y);
 vec3 pigment=pow(max(COLOR.rgb,vec3(.0012)),vec3(.45455));
 vec2 st=UV2;
 // Smooth growth tangents are embedded in the mesh and skinned by Godot.
 vec3 tangent=normalize(grain_dir);
 vec3 side=cross(n,tangent);
 float edge=pow(1.-sat(dot(n,v)),3.);
 float sunset=sat(n.x*.78+.45);
 vec3 silk;
 vec3 key=light_point-pos;
 float lamp=power/(1.+9.*dot(key,key));
 vec3 dir=normalize(key+vec3(0.,.0001,0.));
 float flash=fire/(1.+2.*distance(secondary,pos));
 float glint=sat(dot(h,n));
 float sky=sat(dot(h2,n));
 float facing=sat(dot(n,rim_light));
 float fill=sat(dot(n,bounce));
 float reflectivity=.19;
 if(fabric==13.){
  silk=portrait(st,y,n,v,facing,fill);
  if(role>0.5){
   vec2 p=(st-vec2(.5,0.))*vec2(200.,263.157895);
   p.y+=570.;
   float x=abs(p.x);
   if(role<1.5){
    silk*=vec3(.88,.864,.85);
    float stubble=smoothstep(.0,1.,(619.+.77*x-p.y)*.082)*smoothstep(21.,52.,x);
    silk*=1.-.61*stubble;
    silk+=vec3(.057,.047,.043)*blur_at(vec2(x,p.y),vec2(37.,669.),vec2(18.,13.));
    float crease=sin((p.y-.003*x*x)*1.04+x*.049);
    silk-=.085*vec3(1.,.9,.8)*smoothstep(.49,.98,crease)*blur_at(p,vec2(0.,725.),vec2(43.,11.));
    silk-=vec3(.16,.13,.11)*blur_at(vec2(x,p.y),vec2(32.,683.),vec2(18.,3.1));
    silk-=.17*blur_at(vec2(x,p.y),vec2(23.+.52*(647.-p.y),636.),vec2(1.7,15.));
    silk-=.16*blur_at(p,vec2(0.,704.),vec2(4.,8.));
   }else{
    silk=mix(silk,silk*vec3(1.065,1.018,1.09),.8);
    silk+=vec3(.07,-.022,.014)*blur_at(vec2(x,p.y),vec2(39.,656.),vec2(19.,8.));
    silk-=vec3(.03,.091,.049)*blur_at(vec2(x,p.y),vec2(30.,681.),vec2(15.,4.));
    silk*=1.-.15*blur_at(vec2(x,p.y),vec2(14.,652.),vec2(4.,14.));
    vec2 q=vec2(x,p.y-714.);
    float gem=abs(q.x)*1.58+abs(q.y);
    float bud=abs(length(vec2(q.x*1.3,q.y-7.))-4.);
    silk=mix(silk,vec3(.58,.026,.101),max(1.-smoothstep(3.,4.5,gem),1.-smoothstep(.3,1.03,bud))*smoothstep(.4,.88,y));
    silk+=vec3(.61,.34,.54)*lamp*blur_at(vec2(x,p.y),vec2(31.7,690.),vec2(11.,3.2));
   }
  }
  reflectivity=.04;
 }else if(fabric==4.||fabric==6.||fabric==7.){
  bool long_hair=fabric>5.;
  vec2 coords=st*vec2(fabric==6.?1.:(fabric==7.?.189:.41),1.);
  vec3 fiber=texture(groom,coords).rgb;
  float strand=fiber.r*1.71+.066;
  float variation=(fiber.b-.5)*.37;
  vec3 hair_t=normalize(tangent+side*(fiber.g-.5)*.095+n*(.065+variation));
  float bright=lobe(dot(hair_t,h)+.23,64.);
  float soft=lobe(dot(hair_t,h2)+.39,19.);
  float narrow=lobe(dot(hair_t,h2)+.32,67.);
  float trans=lobe(dot(hair_t,normalize(dir+v))+.125,48.);
  float grad=long_hair?.85+.16*cos(11.*st.y+variation*8.):.95;
  float lock=sat(.76+.33*dot(n,bounce)+.15*dot(n,rim_light));
  silk=pigment*vec3(.84,.77,.72)*grad*strand*(.54+.61*lock);
  silk+=warm*bright*(.025+.163*facing)*strand+cool*(.083*soft+.054*narrow)*strand*(.54+.81*fill);
  silk+=mix(cool,warm,sunset)*(.037+edge*.24)*pow(sat(dot(n,normalize(vec3(.66,.83,-.45)))),3.);
  silk+=light_color*lamp*trans*.36;
  if(role>.5 && role<1.5) {
   silk*=vec3(.64,.74,.91);
   silk+=vec3(.023,.041,.066)*lock*soft;
  }
  reflectivity=.12;
 }else if(fabric==2.){
  // Brushed gilt edge with separate cool and sun-facing reflections.
  float grain=texture(weave,st*vec2(.25,1.52)).b;
  float metallic=.83+grain*.28;
  silk=pigment*(.31+.36*fill+.52*facing+.12*sat(n.y));
  silk+=warm*pow(glint,21.)*.72+vec3(.69,.74,.73)*pow(sky,38.)*.52;
  silk+=pigment*(.15*lobe(n.y,.195*91.)+.28*lobe(n.y-.36,83.));
  silk*=metallic;
  reflectivity=.31;
 }else if(fabric==9.){
  vec2 uv=st*vec2(34.,10.);
  vec3 tile=texture(mesh_links,uv).rgb;
  vec3 ns=normalize(n+.68*(tile.g-.5)*tangent+.57*(tile.b-.5)*side);
  silk=pigment*(.24+.94*tile.r)+pow(sat(dot(ns,h)),19.)*warm*.39*tile.r+cool*(.04+tile.r*.21)*pow(sat(dot(ns,h2)),7.);
 }else if(fabric==1.||fabric==8.||fabric>=10.){
  vec2 scale=vec2(4.,2.3);
  if(fabric==12.) scale=vec2(3.,1.51);
  if(fabric==11.) scale=vec2(2.62,4.16);
  if(fabric==10.) scale=vec2(.58,4.1);
  if(fabric==8.) scale=vec2(1.49,.81);
  vec3 twill=texture(weave,st*scale).rgb;
  float emb=smoothstep(.265,.654,twill.r);
  float thread=twill.g-.5;
  vec3 ns=normalize(n+tangent*thread*.324+side*(twill.b-.5)*.38);
  float grazing=pow(1.-sat(dot(ns,v)),1.67);
  float k=sat(dot(ns,rim_light));
  float b=sat(dot(ns,bounce));
  float spec=pow(sat(dot(ns,h)),13.);
  float cold=pow(sat(dot(ns,h2)),9.);
  float cuff=fabric==12.?smoothstep(.43,.85,st.y):0.;
  float hem=fabric==11.?smoothstep(.56,.93,st.y):0.;
  float embroidery=emb*(.18+hem*.53+cuff*.31);
  if(fabric==8.) embroidery=emb*.37;
  silk=pigment*(.43+cool*.55*b+warm*.64*k+.091*ns.y)*(1.+(twill.b-.5)*.74);
  silk+=vec3(.078,.177,.203)*(cold*.84+spec*.81+.26*grazing);
  silk+=mix(vec3(.11,.225,.24),vec3(.59,.5,.29),max(cuff,hem))*embroidery*(.44+b*.69+k*.84);
  silk+=vec3(.12,.175,.19)*thread;
  if(fabric==8.) silk+=warm*.33*pow(glint,26.)+cool*.24*pow(sky,15.);
  if(fabric==10.) silk+=vec3(.067,.12,.149)*lobe(st.x-.59,14.)*(.41+fill);
  if(fabric==11.||fabric==12.)silk*=.72+.29*smoothstep(.0,.28,st.y);
  if(role>.5 && role<1.5){
   silk*=vec3(.876,.837,.78);
   if(fabric==10.)silk*=vec3(.93,.96,1.06);
   if(fabric==12. || fabric==8.) silk*=1.-.58*smoothstep(.37,.66,twill.r);
  }
  if(role>1.5){
   silk*=vec3(.97,.944,.902);
   float petals=cos(st.x*56.+cos(st.y*48.)*3.)*sin(st.y*90.);
   silk+=vec3(.098,.084,.069)*smoothstep(.52,.99,petals)*facing;
  }
  reflectivity=.22;
 }else if(fabric==3.){
  silk=pigment*(.57+.41*fill+.38*facing)+warm*.26*pow(glint,19.)+cool*.26*pow(sky,21.);
 }else{
  silk=pigment*(vec3(.73,.665,.629)+.26*fill+.303*facing)+warm*.054*pow(glint,9.);
  reflectivity=.08;
 }
 vec3 rim=mix(cool,warm,sunset);
 silk+=rim*edge*(fabric==13.?.24:1.)*(.062+max(0.,n.y)*.104+.054*facing);
 silk+=vec3(.22,.08,.024)*pow(facing,3.)*.52;
 silk+=light_color*lamp*(reflectivity*.55+.29*max(0.,dot(n,dir))+.31*edge);
 silk+=backlight*flash*(.11+.49*edge+.14*facing);
 silk+=hurt*vec3(.55,.27,.23);
 if(role>.5){
  if(fabric==6. || fabric==4.){
   silk*=.82;
   silk+=vec3(.042,.063,.103)*edge;
  }
  vec3 night=vec3(.65,.729,.858);
  float cloth=step(7.9,fabric)*(1.-step(12.1,fabric));
  float under=step(.9,fabric)*(1.-step(1.5,fabric));
  float local=sat(lamp+flash*.59);
  vec3 dark=mix(night,vec3(.99,.927,.873),min(1.,.4+local*.75));
  silk*=mix(dark,night,cloth*(1.-local)*.43);
  vec3 delta=duel_lamp.xyz-pos;
  float facing_fx=max(0.,dot(n,delta/max(.03,length(delta))));
  vec3 light_fx=duel_lamp.w>0.?vec3(1.,.69,.24):vec3(.79,.23,.88);
  silk+=light_fx*abs(duel_lamp.w)*(.057+.36*facing_fx+.293*edge)/(1.+.08*dot(delta,delta));
  silk+=edge*vec3(.034,.067,.113)*(.66+.49*n.y);
  if(role<1.5){
   silk*=1.-.145*under;
   if(fabric==10.)silk=mix(silk,vec3(dot(silk,vec3(.31,.5,.19))),.55);
   silk+=light_color*lamp*(.10+.23*edge+.27*sat(dot(n,dir)));
  }
 }
 ALBEDO=OUTPUT_IS_SRGB?silk:pow(max(silk,vec3(.0)),vec3(2.2));
}
