shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float clock;
varying vec3 blade;
varying vec3 eye;
varying vec3 norm;
void vertex(){
 blade=VERTEX;
 if(blade.y<-.31){
  VERTEX.x+=pow(-blade.y-.31,1.31)*(.46+.22*sin(7.*clock+35.*blade.y+float(INSTANCE_ID)));
 }
 vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 eye=CAMERA_POSITION_WORLD-world;
 norm=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 n=normalize(norm);
 vec3 v=normalize(eye);
 vec3 light=normalize(vec3(.63,.79,-.12));
 float d=abs(dot(n,light));
 float l=pow(abs(dot(n,normalize(v+light))),28.);
 float stripe=exp(-38.*abs(fract(.62*blade.y-clock*.42)-.5));
 float blade_mask=smoothstep(.10,.17,blade.y);
 vec3 color=COLOR.rgb*(.73+.4*d)+vec3(1.,.93,.71)*l*.6;
 color+=vec3(.21,.58,.39)*stripe*blade_mask;
 color+=blade_mask*vec3(.056,.181,.14)*(.63+.37*cos(106.*blade.x+blade.y*7.6));
 // Moving reflection along the two bevels, finer wire winding on the grip.
 float bevel=smoothstep(.022,.039,abs(blade.x));
 float flash=pow(.5+.5*cos(blade.y*16.+blade.x*66.+clock*2.33),5.);
 color+=vec3(.42,.51,.39)*blade_mask*(.2+.8*bevel)*flash;
 if(blade.y<-.04 && blade.y>-.242){
  float cord=cos(blade.y*530.+blade.x*78.);
  color+=vec3(.12,.13,.09)*smoothstep(.19,1.,cord);
 }
 if(COLOR.r>COLOR.b*1.21){
  float wave=pow(.5+.5*cos(38.*blade.y-48.*blade.x+dot(n,v)*3.+.8*clock),4.);
  color=color*(.74+.32*d)+vec3(.59,.51,.31)*wave;
 }
 ALBEDO=OUTPUT_IS_SRGB?color:pow(max(color,vec3(0.)),vec3(2.2));
}
