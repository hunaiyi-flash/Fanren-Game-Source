shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D mountains: source_color, filter_linear_mipmap;
uniform sampler2D noise_tex:repeat_enable, filter_linear;
uniform float era;
uniform float apex;
uniform vec3 center;
uniform float clock;
varying vec3 p;
float noise(vec2 a){
 vec2 f=fract(a);
 return texture(noise_tex,(floor(a)+f*f*(3.-2.*f)+.5)/128.).r;
}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 d=normalize(p-CAMERA_POSITION_WORLD);
 float h=asin(d.y);
 float a=atan(d.x,-d.z);
 float u=abs(fract(a*.322+.17)*2.-1.);
 vec2 uv=vec2(u,clamp(.616-h*.95,.06,.918));
 vec3 far=texture(mountains,uv).rgb;
 float grains=noise(vec2(a*32.,h*63.))*.5+noise(vec2(a*116.,h*84.))*.34+noise(vec2(a*190.,h*146.))*.16;
 float cloud=noise(vec2(a*5.+clock*.008,h*12.))*.54+grains*.46;
 float haze=exp(-abs(h-.036)*5.);
 float ridge=.035+.17*noise(vec2(a*3.,6.))+.046*grains-.167*exp(-abs(a)*2.);
 float w=1.-smoothstep(ridge-.009,ridge,h);
 float near=1.-smoothstep(.004,.007,h-.11*noise(vec2(a*5.,11.))-.046*grains+.039);
 vec3 sunset=mix(vec3(.105,.173,.321),vec3(.677,.381,.301),pow(haze,.74))*(.59+.48*cloud);
 vec3 blue=vec3(.025,.05,.111)+vec3(.082,.129,.18)*cloud+vec3(.067,.17,.26)*haze;
 vec3 sky=mix(sunset,blue,era);
 sky+=far*mix(vec3(.42,.27,.26),vec3(.11,.13,.16),era)*(1.-smoothstep(.08,.26,abs(h-.14)));
 float disk=length(d-normalize(vec3(.738,.217,-1.)));
 sky+=mix(vec3(1.,.47,.19),vec3(.327,.494,.68),era)*(.56*exp(-disk*5.)+.61*exp(-disk*18.));
 vec3 lunar=mix(vec3(1.,.94,.8),vec3(.47,.62,.76),era);
 sky+=lunar*(1.-smoothstep(.03,.032,disk))*(.68+.22*grains+.18*noise(vec2(a,h)*262.));
 vec3 jade=mix(vec3(.423,.298,.321),vec3(.07,.138,.18),era);
 sky=mix(sky,jade*(.46+grains*.81)+far*.075,w);
 sky=mix(sky,jade*(.183+.48*grains),near);
 sky+=jade*.38*exp(-abs(h+.022)*13.);
 sky+=vec3(.081,.092,.115)*smoothstep(.62,.92,grains)*smoothstep(.16,.48,h);
 sky*=mix(vec3(1.),vec3(.63,.696,.728),era);
 sky+=era*vec3(.061,.086,.107)*smoothstep(.21,.71,cloud)*exp(-abs(h-.067)*11.);
 if(apex>0.){
  vec3 axis=normalize(center+vec3(0.,10.,0.)-CAMERA_POSITION_WORLD);
  float focus=length(d-axis);
  float flash=smoothstep(2.92,3.34,apex)*(1.-smoothstep(3.36,3.92,apex));
  float dusk=smoothstep(.82,1.4,apex)*(1.-smoothstep(3.32,4.12,apex));
  float streaks=noise(vec2(a*27.,h*8.-clock*.21));
  sky*=1.-.36*dusk;
  sky+=vec3(.99,.64,.22)*(exp(-2.7*focus)*dusk*(.29+.59*flash)+flash*.18)*(.62*streaks+1.23*grains);
  // Rotating break in the cloud deck, centred on the actual world-space tip.
  vec3 side=normalize(cross(axis,vec3(0.,1.,.001)));
  vec3 above=cross(side,axis);
  float angle=atan(dot(d,above),dot(d,side)+.00001);
  float spin=angle+focus*4.-apex*.66;
  vec2 swirl=vec2(cos(spin),sin(spin))*(.6+focus);
  float ridge_light=noise(swirl*5.4+vec2(.47*apex,4.1));
  float wisp=noise(swirl*14.+ridge_light*3.);
  float storm=exp(-abs(focus-.49+.166*(ridge_light-.5))*6.4);
  float halo=pow(.5+.5*sin(spin*11.+wisp*7.),3.);
  sky+=vec3(1.,.697,.242)*dusk*storm*ridge_light*(.076+.45*halo+.76*flash)*wisp;
 }
 ALBEDO=sky*(1.-.14*length(SCREEN_UV-.5));
}
