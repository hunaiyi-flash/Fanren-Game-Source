// Actor-scaled collision volumes follow the animated skeleton. UV.y's
// fractional part binds trims, folds and lining to the same constraints.
uniform vec4 thorax; // xyz chest, w metres per model unit
uniform vec3 cloth_up;
uniform vec3 cloth_back;
uniform vec3 crown;
uniform vec3 sleeve_r;
uniform vec3 sleeve_l;
uniform vec3 hand_r;
uniform vec3 hand_l;
uniform vec3 wrist_r;
uniform vec3 wrist_l;
uniform float flutter;
vec3 keep_clear(vec3 p,vec3 a,vec3 b,float r,vec3 bias){
 vec3 axis=b-a;
 vec3 delta=p-a-axis*clamp(dot(p-a,axis)/max(.0001,dot(axis,axis)),0.,1.);
 float d=length(delta);
 float inside=max(0.,r-d);
 return p+normalize(delta+bias*.001)*inside;
}
vec3 tailor_vertex(vec3 world, vec2 code){
 float tag=code.y-round(code.y);
 float kind=abs(tag);
 bool fall=round(code.y)==6.;
 if(!fall && kind<.08)return world;
 float units=max(.001,thorax.w);
 vec3 p=(world-thorax.xyz)/units;
 float h=dot(p,cloth_up);
 float z=dot(p,cloth_back);
 vec3 side=cross(cloth_up,cloth_back);
 float x=dot(p,side);
 float y=code.x;
 if(fall){
  // Long hair is anchored over the collar. Clamp depth in chest space,
  // leaving the ends and the combed crown free to swing independently.
  float wet=1.-smoothstep(.585,.724,y);
  float mantle=.186+.073*(1.-smoothstep(-.44,.02,h))-.077*smoothstep(.23,.39,h);
  float spread=max(.0,abs(x)-.109);
  p+=cloth_back*max(0.,mantle-z-.15*spread)*wet;
  p+=side*(clamp(x,-.205,.205)-x)*wet*.59;
 }else if(kind>.27){
  // Front locks ride over the stole and stay inside the sleeve line.
  float drop=1.-smoothstep(.462,.692,y);
  float edge=.239-.081*smoothstep(.134,.313,h);
  p-=cloth_back*max(0.,z+edge)*drop;
  float bias=sign(tag)*(.098+.018*sin(11.*h+flutter));
  p+=side*(bias-x)*(.35*drop);
 }else{
  vec3 outer=side*sign(tag);
  float lower=1.-smoothstep(.165,.264,y);
  vec3 reach=(tag>0.?sleeve_l:sleeve_r);
  vec3 wrist=(tag>0.?hand_l:hand_r);
  vec3 elbow=(tag>0.?sleeve_r:sleeve_l);
  vec3 hinge=(tag>0.?wrist_r:wrist_l);
  vec3 forearm=normalize(hinge-elbow);
  vec3 c=p;
  // The opening drapes down from the wrist when the sword arm is
  // extended. Keep the hand clear, even with a twisted forearm.
  float forward=dot(p-hinge,forearm);
  float hem=smoothstep(-.17,.024,forward);
  float lifted=1.-smoothstep(.39,.97,-forearm.y);
  vec3 down=vec3(0.,-1.,0.)+forearm*forearm.y;
  c+=down*(.053*hem*lifted);
  c-=forearm*max(.0,forward+.056)*(.38+.62*lifted);
  c=keep_clear(c,elbow,hinge,.061,outer);
  // The cloth may fold behind the hand but never cut into a cheek.
  c=keep_clear(c,reach,wrist,.088,outer);
  c=keep_clear(c,crown-.072*cloth_up,crown+.045*cloth_up,.155,outer);
  c=keep_clear(c,-.34*cloth_up,.16*cloth_up,.222,outer);
  p=mix(p,c,lower);
 }
 return thorax.xyz+p*units;
}
