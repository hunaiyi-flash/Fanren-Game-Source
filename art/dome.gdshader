shader_type spatial;
render_mode unshaded,cull_back,depth_draw_never,shadows_disabled;
uniform float blood=0.;
uniform float clock=0.;
void fragment(){
 float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.);
 float u=UV.x*6.283185;
 float h=UV.y*17.+sin(u*4.+clock*.35)*.45+cos(u*7.+UV.y*4.)*.67;
 float lines=pow(abs(sin(h)),35.)*.4;
 float threads=pow(abs(cos(u*14.+h*.83+sin(h*1.96))),15.)*.41;
 vec3 day=vec3(.59,.84,.99);
 vec3 dusk=vec3(.21,.009,.041);
 ALBEDO=mix(day,dusk,blood)+mix(day,vec3(.66,.079,.09),blood)*(lines+threads+rim)*1.22;
 ALPHA=.106+.38*blood+rim*.88+lines*.26+threads*.40;
}
