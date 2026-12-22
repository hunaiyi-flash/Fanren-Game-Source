shader_type spatial;
render_mode cull_disabled,unshaded;
uniform float clock;
uniform float power;
uniform float flap;
varying vec3 pt;
void vertex(){
 pt=VERTEX;
 float reach=clamp(abs(VERTEX.x)*.34,0.,1.);
 VERTEX.y+=reach*reach*(.19*sin(clock*7.-reach*3.)+.44*flap);
 VERTEX.z+=reach*(.25*sin(clock*5.-reach*1.4)+.52*flap);
}
void fragment(){
 vec3 base=COLOR.rgb;
 float rim=pow(max(0.,1.-abs(dot(VIEW,NORMAL))),3.0);
 float q=abs(pt.x);
 float streak=pow(max(0.,sin(35.*pt.y-13.*q+pt.z*18.-clock*5.)),12.);
 float trace=sin(q*6.-clock*13.+pt.y*1.8)*.5+.5;
 vec3 tint=mix(vec3(1.,.71,.26),vec3(.16,.86,1.),smoothstep(.59,1.6,q));
 vec3 col=base*(.63+.42*abs(NORMAL.y)+.36*power+.19*trace);
 col+=tint*(.19*rim+.17*streak+.09*power+.11*pow(trace,4.));
 ALBEDO=col*(.73+.27*smoothstep(.16,1.31,q));
}
