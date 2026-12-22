shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 light_color = vec3(0.32,0.96,0.86);
uniform vec3 light_point;
uniform float power = 0.0;
uniform float hurt = 0.0;
varying vec3 pos;
varying vec3 normal;
varying vec3 to_cam;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normal=MODEL_NORMAL_MATRIX*NORMAL;
 to_cam=CAMERA_POSITION_WORLD-pos;
}
void fragment(){
 vec3 n=normalize(normal);
 vec3 v=normalize(to_cam);
 if(dot(n,v)<0.) n=-n;
 vec3 sun=normalize(vec3(.82,.52,-.27));
 vec3 fill=normalize(vec3(-.64,.73,.42));
 float diff=.51+.39*max(0.,dot(n,sun))+.34*max(0.,dot(n,fill));
 float rim=pow(clamp(1.-dot(n,v),.0,1.),3.);
 vec3 base=pow(max(COLOR.rgb,vec3(.002)),vec3(.454545));
 vec3 silk=base*diff;
 vec3 cool=vec3(.5,.79,1.);
 vec3 gold=vec3(1.,.81,.59);
 float glint=max(0.,dot(n,normalize(v+sun)));
 float edge=max(0.,dot(n,normalize(v+fill)));
 float y=UV.x;
 float fabric=round(UV.y);
 if(fabric==4.){
  // Directional banding through the locks, cooler on the sky-facing side.
  float band=dot(n,vec3(.25,.77,.14))+.12*sin(y*20.);
  silk=base*(.67+.22*diff)+vec3(.091,.11,.146)*exp(-34.*pow(abs(band-.39),2.))*(.79+.21*sin(pos.x*184.+y*4.));
  silk+=gold*.128*pow(glint,26.)+cool*.09*pow(edge,25.);
 }else if(fabric==2.){
  silk=base*(diff*.89+.073)+gold*.41*pow(glint,9.)+vec3(.53)*pow(edge,19.);
 }else if(fabric==3.){
  silk+=gold*.33*pow(glint,14.)+cool*.27*pow(edge,19.);
 }else if(fabric==1.){
  float wave=sin(41.*y+sin(pos.x*27.)*3.1+sin(70.*pos.z)*1.44);
  float pattern=smoothstep(.83,.99,wave);
  silk*=.97+.047*cos(y*109.)+.071*pattern;
  silk+=cool*(.097+.066*pattern)*pow(edge,8.)+vec3(.14,.19,.19)*pow(glint,9.);
 }else{
  silk=base*(.402+.504*diff)+gold*.041*pow(glint,6.);
 }
 vec3 aura=light_point-pos;
 float atten=power/(1.+5.2*dot(aura,aura));
 vec3 result=silk+mix(cool,gold,smoothstep(-.55,.4,n.x))*rim*(.14+max(0.,n.y)*.18);
 result+=light_color*atten*(.077+.25*max(0.,dot(n,normalize(aura)))+.211*rim);
 result+=hurt*vec3(.55,.27,.23);
 ALBEDO=OUTPUT_IS_SRGB?result:pow(max(result,vec3(.0)),vec3(2.2));
}
