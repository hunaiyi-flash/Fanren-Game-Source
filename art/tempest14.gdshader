shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,fog_disabled;
// World-space motes. Each instance follows a continuous path and builds
// a tapered streak along its projected velocity, independent of frame rate.
uniform float stage;
uniform vec3 caster;
uniform vec3 target;
uniform vec3 path[32];
uniform bool serpent;
varying vec3 energy;
float noise1(float x){
 vec3 p3=fract(vec3(x)*vec3(.1031,.11369,.13787));
 p3+=dot(p3,p3.yzx+19.19);
 return fract((p3.x+p3.y)*p3.z);
}
void vertex(){
 float i=float(INSTANCE_ID);
 float a=noise1(i+21.);
 float b=noise1(i+139.);
 float c=noise1(i+310.);
 float k=6.2831853*a;
 float t=stage;
 float light=0.;
 float width=.016+.026*b*b;
 float len=.1+.38*c;
 vec3 p;
 vec3 tangent;
 vec3 up=vec3(0.,1.,0.);
 vec3 warm=vec3(1.,.47,.092);
 vec3 pearl=vec3(1.,.944,.69);
 if(serpent){
  float u=fract(b+t*(.89+c*.48));
  float f=clamp(u*30.,.0,29.999);
  int j=int(floor(f));
  vec3 center=mix(path[j],path[j+1],fract(f));
  vec3 d=normalize(path[j+2]-path[j]+vec3(.00001,0.,0.));
  vec3 x=normalize(cross(d,vec3(.16,1.,.002))+vec3(0.,0.,.0001));
  vec3 y=cross(d,x);
  float theta=k+u*7.+t*3.8;
  vec3 ray=x*cos(theta)+y*sin(theta);
  float spread=(.57+.61*c*c+.18*sin(t*14.+u*8.))*(1.-u*.77);
  p=center+ray*spread;
  tangent=d+cross(d,ray)*.32;
  width*=.71;
  len*=.57+1.31*c*c;
  light=smoothstep(.035,.13,t)*(1.-smoothstep(.95,1.154,t))*sin(3.14159*u)*(.44+.66*c);
  if(i<164.){
   float u2=fract(t*2.06+b);
   p=path[0]+ray*(.78+1.94*u2)+d*(u2*3.4+.35);
   len=.32+.93*c;
   tangent=d+ray*.47;
   light=smoothstep(.18,.44,t)*(1.-smoothstep(.91,1.1,t))*(1.-u2);
  }
 }else if(t<3.296){
  float age=fract(b+t*(.55+.72*c));
  float collapse=smoothstep(1.94,2.98,t);
  float dive=smoothstep(2.88,3.33,t);
  float top=11.43-3.95*dive;
  float radius=(2.1+6.*c*c)*(1.-collapse*.85);
  float angle=k+2.11*t+age*1.6;
  vec3 ray=vec3(cos(angle),0.,sin(angle));
  vec3 spin=vec3(-ray.z,0.,ray.x);
  if(i<850.){
   // Updraft from the caster twists into the sword guard.
   p=mix(caster-up*1.3,target+up*top,age)+ray*(.21+radius*sin(age*3.141593));
   tangent=target+up*top-caster+spin*(radius*1.64)+ray*(radius*3.142*cos(age*3.141593));
   len=.14+c*c*.89;
   light=(.32+.79*c)*sin(age*3.141593)*(1.-smoothstep(2.8,3.125,t));
  }else{
   // The outer storm shears inwards in three distinct bands.
   float v=fract(t*.535+b);
   float r=.67+(.43+v*.88)*radius;
   float h=top-1.21+sin(3.*k+t*4.)*.29-v*v*5.9;
   p=target+up*h+ray*r;
   tangent=spin*.78-ray*.63+up*v;
   len=.16+.78*c;
   light=sin(v*3.141593)*(.36+.57*a)*(1.-dive);
   if(t>2.89){
    p=target+up*(.47+v*15.-dive*3.)+ray*(.77+1.41*c);
    tangent=-up+spin*.081;
    len=.44+2.1*c;
    light*=sin(3.141593*dive);
   }
  }
  light*=smoothstep(.91,1.45,t);
 }else{
  float q=clamp((t-3.296-.072*b)/.81,0.,1.);
  vec3 ray=vec3(cos(k),0.,sin(k));
  float speed=3.+12.*c;
  float r=.28+speed*q*(2.-q);
  float lift=b*b*(i<1460.?2.13:6.4);
  p=target+ray*r+up*(-.82+lift*4.*q*(1.-q)-1.8*q*q);
  tangent=ray*speed*(2.-2.*q)+up*((4.-8.*q)*lift-3.6*q);
  width*=1.42;
  len=(.12+.85*c)*(1.-q);
  light=smoothstep(.0,.055,q)*(1.-smoothstep(.34,.948,q))*(.47+.43*c);
 }
 vec3 axis=normalize(tangent+vec3(.00001));
 vec3 side=normalize(cross(CAMERA_POSITION_WORLD-p,axis)+vec3(.00001));
 VERTEX=p+axis*(UV.y-.5)*len+side*(UV.x-.5)*width;
 energy=mix(warm,pearl,c)*light*smoothstep(.41,2.,distance(CAMERA_POSITION_WORLD,p));
}
void fragment(){
 vec2 q=UV*2.-1.;
 float blaze=pow(max(0.,1.-abs(q.x)),1.76)*(1.-q.y*q.y);
 ALBEDO=energy*(.4+blaze);
 ALPHA=blaze;
}
