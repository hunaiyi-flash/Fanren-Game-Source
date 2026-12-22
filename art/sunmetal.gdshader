shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float time;
uniform bool reptile=false;
uniform float force = 0.0;
uniform float fade = 1.0;
varying vec3 local;
varying float scale_id;
void vertex(){local=VERTEX;scale_id=float(INSTANCE_ID);}
void fragment(){
 vec3 nv=normalize(NORMAL);
 float rim=pow(1.-abs(dot(nv,VIEW)),2.);
 float refl=pow(max(0.,dot(nv,normalize(vec3(.21,.59,.76)))),14.);
 float gleam=.5+.5*cos(9.*local.z-11.*time+sin(local.x*16.));
 vec3 c=COLOR.rgb;
 float g=clamp(.52+dot(nv,normalize(vec3(-.59,.86,.19)))*.59,0.,1.);
 vec3 outc=c*(.69+.51*g+.41*force)+vec3(1.,.68,.23)*(.12+force*.24)*gleam*length(c);
 outc+=vec3(1.,.86,.52)*(.54*refl+rim*(.26+.43*force));
 if(reptile){
  // Soft sky reflection, dark bronze hollows and amber scale rims.
  vec3 N=faceforward(nv,-VIEW,nv);
  vec3 ray=reflect(-VIEW,N);
  float sky=smoothstep(-.32,.5,ray.y);
  float sheen=pow(max(0.,dot(ray,normalize(vec3(-.68,.51,.39)))),12.);
  float back=pow(max(0.,dot(ray,normalize(vec3(.79,.29,-.375)))),9.);
  float striae=.5+.5*sin(local.z*39.+4.*sin(local.y*22.+local.x*12.)+time*3.);
  float glint=smoothstep(.72,1.,striae)*smoothstep(.48,.96,gleam);
  float lightness=length(c);
  vec3 fire=vec3(1.,.786,.424);
  outc=c*c*(.38+.45*g+.28*sky)+fire*(.091+.12*sky+.11*glint)*lightness;
  outc+=vec3(1.,.877,.58)*(.68*sheen+.39*back+.49*rim)*min(1.,lightness);
  float flow=pow(max(0.,cos(.324*scale_id+local.z*.276-time*9.)),6.);
  float line=pow(1.-abs(dot(N,VIEW)),3.);
  outc=mix(outc,vec3(dot(outc,vec3(.31,.55,.14))),.143);
  outc+=vec3(1.,.87,.55)*flow*(.089+.279*line)*min(1.,lightness);
  outc+=fire*pow(max(0.,dot(N,normalize(vec3(-.45,.36,.82)))),28.)*.22;
  float arc=cos(8.*local.y+4.*local.x+scale_id*.29+time*6.);
  float running=pow(max(.0,cos(scale_id*.183+local.z*.146-time*10.+arc*.21)),7.);
  float seams=abs(sin(23.*local.z+8.*local.x+arc*1.9));
  float vein=smoothstep(.952,.997,seams)*running;
  outc+=vec3(1.,.66,.2)*(.24*line+.42*vein+.19*running)*min(1.,lightness);
  float grain=.5+.5*sin(132.*local.z+19.*local.y+3.*sin(local.x*122.));
  outc*=.763+.109*grain+.062*sky;
  outc+=vec3(1.,.81,.43)*.32*glint*grain*lightness;
 }
 ALBEDO=outc*fade;
}
