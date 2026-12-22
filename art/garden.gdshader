shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D field:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D noise_tex:repeat_enable,filter_linear_mipmap;
uniform vec3 hero;
uniform vec3 guest;
uniform float clock;
uniform float era;
uniform float apex;
uniform float pressure;
varying vec3 world;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float r=length(world.xz);
 VERTEX.y+=era*smoothstep(17.,48.,r)*(.92+2.82*sin(.14*world.x)*cos(.113*world.z));
}
void fragment(){
 vec2 p=world.xz;
 float d=length(CAMERA_POSITION_WORLD-world);
 vec2 cell=abs(fract(p*vec2(.25,.5))-.5);
 float edge=min((.5-cell.x)*2.,.5-cell.y);
 float seam=smoothstep(.0,.012,edge);
 float n=texture(noise_tex,p*.006).r;
 float grit=texture(noise_tex,p*.059).g+texture(noise_tex,p*.038).r;
 vec3 tile=mix(vec3(.103,.128,.17),vec3(.332,.285,.296),n)*(.67+.31*grit)*(.42+.56*seam);
 tile+=vec3(.57,.32,.15)*exp(-abs(edge-.016)*244.);
 float r=length(p);
 float a=atan(p.y,p.x);
 float ring=exp(-abs(r-13.)*26.)+exp(-abs(r-14.)*25.)+exp(-abs(r-13.5-.36*sin(a*48.))*26.);
 tile+=vec3(.56,.31,.09)*ring;
 if(era<.5){
  float band=abs(mod(r+60.,120.)-60.);
  float rays=abs(sin(12.*a))*r/12.;
  float aa=clamp(fwidth(r),.03,2.);
  float filigree=abs(band-4.2-2.1*cos(96.*a));
  float line=min(min(abs(band-8.),filigree),min(band,abs(rays-3.)));
  float gold=1.-smoothstep(.12,.19+aa,line);
  float road=1.-smoothstep(3.,5.,min(rays,band));
  vec3 slate=mix(vec3(.091,.13,.172),vec3(.26,.198,.194),n);
  tile=mix(tile,slate*(.76+.28*grit),smoothstep(17.,67.,d));
  tile+=vec3(.49,.28,.104)*gold*(.74+.27*grit)+vec3(.089,.059,.043)*road;
  tile+=vec3(.16,.082,.036)*pow(abs(cos(a*12.)),16.)*smoothstep(380.,480.,r);
  tile+=vec3(.86,.38,.052)*exp(-abs(r-480.)*.42);
 }
 tile+=vec3(.362,.194,.088)*exp(-abs(p.x-.34*(8.-p.y))*.29)*(.29+grit);
 vec3 fl=texture(field,p*.055).rgb;
 vec3 moon=vec3(.015,.042,.052)+fl*vec3(.29,.38,.60)*(.62+grit*.59);
 moon+=vec3(.024,.066,.036)*n;
 vec3 col=mix(tile,moon,smoothstep(.81,.97,era));
 col+=vec3(.13,.043,.089)*exp(-distance(guest.xz,p)*.46);
 col+=vec3(.15,.105,.035)*exp(-distance(hero.xz,p)*.64);
 if(apex>0.){
  float gather=smoothstep(.62,1.12,apex)*(1.-smoothstep(1.16,1.89,apex));
  float fire=smoothstep(2.28,3.35,apex)*(1.-smoothstep(3.45,4.14,apex));
  float t=max(.0,apex-3.29);
  float wave=13.*(1.-exp(-t*2.9));
  float d1=length(guest.xz-p);
  float d2=length(hero.xz-p);
  float plume=exp(-d2*.49)+exp(-abs(d2-(apex-.73)*7.)*2.);
  float lip=exp(-abs(d1-wave-.48*(grit-1.))*2.5)*smoothstep(.0,.1,t);
  float sweep=.76*exp(-d1*.34)+.19*exp(-abs(d1-wave)*.42)+.94*lip;
  col+=vec3(1.,.64,.245)*(fire*sweep+gather*plume)*(.487+.32*grit+.27*fl.r);
  float wet=abs(d1-13.8*sqrt(smoothstep(.068,.806,t)));
  col+=vec3(.99,.77,.337)*exp(-wet*1.07)*fire*smoothstep(.068,.189,t)*(.24+.81*fl.r+.38*grit);
 }
 col+=vec3(.48,.036,.43)*exp(-distance(guest.xz,p)*.72)*pressure*(.64+.47*grit);
 float mist=mix(smoothstep(76.,820.,d),smoothstep(16.,53.,d),era);
 ALBEDO=mix(col,mix(vec3(.224,.16,.195),vec3(.047,.091,.12),era),mist);
}
