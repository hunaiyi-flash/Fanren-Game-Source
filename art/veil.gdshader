shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D horizon: source_color, filter_linear_mipmap;
uniform float crimson=0.;
uniform float cut=0.;
uniform float clock=0.;
uniform vec3 exit_axis;
uniform float eye=0.;
uniform float impact=0.;
varying vec3 pos;
uniform sampler2D clouds: repeat_enable, filter_linear;
float value(vec2 p){
 vec2 f=fract(p);
 vec2 point=floor(p)+f*f*(3.-2.*f);
 return texture(clouds,(point+.5)/128.).r;
}
float fb(vec2 p){
 mat2 rot=mat2(vec2(1.71,1.03),vec2(-1.03,1.71));
 float v=value(p)*.55;
 p=rot*p; v+=value(p)*.26; p=rot*p;v+=value(p)*.13;return v+.06*value(rot*p);
}
void vertex(){pos=VERTEX;}
void fragment(){
 vec3 ray=normalize(pos-CAMERA_POSITION_WORLD);
 vec3 origin=CAMERA_POSITION_WORLD;
 float along=dot(origin,ray);
 vec3 shell=normalize(origin+ray*(sqrt(max(0.01,along*along+625.-dot(origin,origin)))-along));
 float u=atan(ray.x,-ray.z);
 float v=asin(ray.y);
 float t=clock;
 vec2 uv=vec2(abs(fract(u*.31831+.215)*2.-1.),.41-v*1.01);
 vec3 base=texture(horizon,vec2(uv.x,clamp(uv.y,.106,.947))).rgb;
 base=mix(base,vec3(.073,.089,.135),smoothstep(.78,1.17,uv.y));
 base=mix(base,vec3(.052,.065,.116),1.-smoothstep(-.03,.187,uv.y));
 base=base*vec3(.96,1.04,1.19)+vec3(.008,.019,.038);
 vec2 st=shell.xy*vec2(3.7,3.2)+vec2(.6,.9)*shell.z;
 float m=fb(st+vec2(t*.029,-t*.038));
 vec2 q=st+vec2(m-.4,m*.65)+vec2(.013,-.033)*t;
 float flow=fb(q*2.+vec2(m,.06*t));
 float wall=1.-smoothstep(.178,.243,length(shell-exit_axis));
 float a=crimson*(1.-cut*wall);
 float line=abs(flow-.515);
 float vein=1.-smoothstep(.0,.035,line);
 float pulse=pow(1.-min(abs(flow-.43)*2.9,1.),5.);
 vec3 milk=vec3(.39,.6,.75);
 vec3 white=base*.92+milk*(vein*.032+pow(pulse,4.)*.055)+vec3(.009,.014,.019);
 float fog=smoothstep(-.04,.53,-ray.y);
 white=mix(white,vec3(.064,.176,.232)+vec3(.06,.099,.11)*m,.48*fog);
 white+=vec3(.008,.032,.036)*(1.-smoothstep(.18,.45,base.r));
 white*=1.-.23*smoothstep(.32,.73,length(SCREEN_UV-.5));
 vec3 col=white;
 if (crimson>0.001) {
 vec3 red=base*vec3(.38,.115,.18)+vec3(.039,.002,.013);
 red+=vec3(.41,.014,.05)*(pulse*.65+m*m*.68)+vec3(.49,.033,.045)*vein*flow;
 red+=vec3(.18,.004,.012)*smoothstep(.4,.63,m);
 float fibrils=value(q*vec2(17.,4.)+flow*4.);
 red*=.77+.24*fibrils;
 red+=vec3(.43,.03,.011)*pow(max(0.,1.-abs(fibrils-.59)*4.),6.)*pulse;
 col=mix(white,red,a);
 }
 col+=wall*cut*vec3(.09,.19,.21);
 col+=vec3(.24,.73,.88)*cut*smoothstep(.25,.8,wall)*(1.-wall)*2.7;
 col+=vec3(.32,.04,.018)*impact;
 ALBEDO=mix(col,col*vec3(.44,.91,1.1)+vec3(.005,.055,.12),eye*.92);
}
