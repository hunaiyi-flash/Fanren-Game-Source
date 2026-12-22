shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float clock;
uniform float pressure;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 float z=-p.z;
 float streak=cos(21.*p.x+4.*sin(z*2.-clock*4.));
 float pulse=exp(-abs(z-mod(clock*9.,11.)+2.)*1.4);
 float gleam=pow(max(.0,1.-abs(dot(NORMAL,VIEW))),2.5);
 float fine=pow(.5+.5*sin(86.*p.x+7.*z+clock*12.+streak*2.),5.);
 vec3 ember=vec3(1.,.58,.115);
 float value=length(COLOR.rgb);
 vec3 source=COLOR.rgb*COLOR.rgb;
 vec3 c=source*(.82+.15*streak+.17*pressure)+ember*(.035+.079*value+.12*fine+.108*pulse);
 c+=vec3(1.,.88,.57)*(.34*gleam+.2*pressure)*value;
 float vein=abs(p.x)-.21*(1.-smoothstep(.64,8.7,z));
 float knot=abs(vein+.064*sin(z*8.+clock*2.));
 float river=pow(.5+.5*cos(z*5.3-14.*clock),6.);
 float lit=(.31+.55*pulse)*exp(-knot*49.)+.14*river;
 float core=exp(-abs(p.x)*30.);
 c+=vec3(1.,.79,.46)*(lit+.48*core)*smoothstep(.28,.93,z);
 ALBEDO=c;
}
