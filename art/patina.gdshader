shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grit:repeat_enable,filter_linear_mipmap;
uniform float night;
varying vec3 pos;
varying vec3 raw;
void vertex(){
 raw=VERTEX;
 vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(night>0.){
  VERTEX.x+=.48*sin(world.y*.72+world.z);
  VERTEX.z+=.46*sin(world.x*1.6+world.y*.45);
 }
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 uv=vec2(pos.x+pos.z*.64,pos.y);
 float a=texture(grit,uv*vec2(.022,.007)).r;
 float b=texture(grit,uv*.069).r;
 float l=texture(grit,uv*.204).r;
 float w=.39*a+.39*b+.22*l;
 float d=distance(pos,CAMERA_POSITION_WORLD);
 vec3 color=COLOR.rgb;
 if(night>.1){
  float light=dot(NORMAL,vec3(-.52,.44,.57));
  vec3 rock=vec3(.09,.16,.22)*(.057+.87*w*w+.38*max(.0,light));
  color=mix(rock,vec3(.065,.122,.17),smoothstep(23.,63.,d)*.82);
  color+=vec3(.036,.064,.084)*(1.-smoothstep(-4.,5.,pos.y))*w;
 }else{
  color*=.46+.44*w+.26*abs(dot(NORMAL,vec3(.764,.28,.40)));
  if(COLOR.r>.81 && COLOR.g<.66){
   float window=step(.22,fract(uv.x*4.))*step(.23,fract(pos.y*4.));
   color*=.44+.89*window;
  }
  if(COLOR.r>.4 && COLOR.b<.3 && COLOR.g<.24){
   color*=.62+.68*pow(abs(cos(uv.x*10.)),3.);
   color+=vec3(.31,.176,.079)*step(.84,sin(uv.y*16.+sin(uv.x*6.)*5.))*step(.7,b);
  }
  color=mix(color,vec3(.351,.233,.253),smoothstep(36.,826.,d)*.94);
 }
 ALBEDO=color;
}
