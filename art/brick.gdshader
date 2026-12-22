shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float clock;
uniform sampler2D faces: filter_linear_mipmap_anisotropic,repeat_disable;
varying flat float tile;
uniform sampler2D veins : repeat_enable, filter_linear_mipmap;
varying vec3 pt;
varying vec3 facet;
varying float seed;
const vec3 HALF_SIZE=vec3(.465,.354,.799);
void vertex(){
 // Pull a subdivided box onto a rounded surface. The rolled rim catches a moving highlight.
 vec3 q=VERTEX/HALF_SIZE;
 vec3 p=sign(q)*min(abs(q)*1.12,vec3(1.0))*HALF_SIZE;
 vec3 core=clamp(p,-HALF_SIZE+.065,HALF_SIZE-.065);
 vec3 n=normalize(p-core);
 VERTEX=core+.065*n;
 NORMAL=n;
 facet=n;
 pt=VERTEX/HALF_SIZE;
 tile=mod(float(INSTANCE_ID),18.);
 seed=float(INSTANCE_ID)*.714;
}
float stroke(float x,float w){return 1.-smoothstep(w,w+max(.003,fwidth(x)),abs(x));}
void fragment(){
 vec3 a=abs(facet);
 vec2 uv=a.z>.5 ? pt.xy : (a.y>.5 ? pt.zx : pt.zy);
 float rim=max(abs(uv.x),abs(uv.y));
 vec2 p=uv;
 p.x*=a.z>.5?1.31:(a.y>.5?1.72:2.25);
 vec2 xy=p+vec2(seed);
 float m=texture(veins,xy*.069+vec2(.0,clock*.017)).b;
 float n=texture(veins,xy*.173+m*.075).r;
 float etch=stroke(rim-.832,.015)+.65*stroke(rim-.747,.009);
 vec2 cell=vec2(mod(tile,6.),floor(tile/6.));
 // The long and short edges carry a jade lamination. Ink is confined to the front.
 vec2 deck=clamp(pt.xz*.52+.5,0.,1.);
 vec3 pattern=texture(faces,(cell+.02+deck*.96)/vec2(6.,3.)).rgb;
 float ink=dot(pattern,vec3(1.));
 vec3 N=normalize(NORMAL);
 float glint=pow(max(dot(N,normalize(vec3(.44,.47,.85))),0.),27.);
 float sky=.5+.5*dot(N,normalize(vec3(.43,.82,.44)));
 float bar=pow(.5+.5*sin(7.*N.x+9.*N.y+2.2*p.x+.65*p.y+clock*2.+seed),4.);
 float bevel=1.-smoothstep(.925,1.,max(a.x,max(a.y,a.z)));
 vec3 honey=vec3(.93,.729,.298);
 vec3 tone=mix(honey,vec3(.39,.43,.146),1.-smoothstep(-.433,-.371,pt.y));
 float veins_n=(m-.46)*.39+(n-.46)*.26;
 if(facet.y>.67){
  vec3 marks=vec3(.49,.085,.035)*pattern.r+vec3(.225,.136,.028)*pattern.g+vec3(.029,.199,.139)*pattern.b;
  tone=mix(vec3(.94,.84,.61),marks,clamp(ink,0.,1.));
  tone-=vec3(.15,.169,.18)*etch*.53;
  veins_n*=.22;
 }else{
  float sweep=sin(dot(p,vec2(3.,2.))+m*9.);
  tone+=.06*sweep;
 }
 tone*=clamp(.67+sky*.43+veins_n,.37,1.25);
 float hot=bevel*.49+glint*.54+smoothstep(.88,.998,rim)*.39+bar*.044;
 ALBEDO=tone+vec3(1.,.85,.56)*hot;
}
