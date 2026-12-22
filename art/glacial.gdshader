shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float clock;
uniform float opening;
varying vec3 point;
void vertex(){
 point=VERTEX;
 float r=length(VERTEX.xy);
 VERTEX.xy*=mix(1.,opening,smoothstep(.1,.84,r));
 VERTEX.z+=(1.-opening)*r*.86;
}
void fragment(){
 float r=length(point.xy);
 float a=atan(point.y,point.x);
 float sheen=sin(10.*a+r*9.-clock*3.);
 float line=pow(.5+.5*cos(22.*r+1.8*sheen+clock*4.),9.);
 float rim=1.-abs(dot(NORMAL,VIEW));
 vec3 col=COLOR.rgb*(.86+.14*sheen+.1*line);
 col+=vec3(.32,.62,1.)*(.48*rim+.24*line);
 col+=vec3(.06,.12,.19)*smoothstep(.67,1.,r);
 col+=vec3(.49,.79,1.)*exp(-r*r*62.);
 ALBEDO=OUTPUT_IS_SRGB?col:pow(max(col,vec3(0.)),vec3(2.2));
}
