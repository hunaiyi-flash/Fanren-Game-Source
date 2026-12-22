shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled;
uniform float time;
uniform vec3 caster;
uniform vec3 target;
uniform float warm;
uniform float purple;
uniform float apex;
varying float wave;
varying vec3 p;
void vertex(){
 p= (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float since=max(.0,apex-3.29);
 float radius=13.*(1.-exp(-since*2.9));
 float ring=abs(length(p.xz-target.xz)-radius);
 wave=smoothstep(.0,.056,since)*(1.-smoothstep(.43,.83,since))*exp(-ring*1.54);
 float stem=smoothstep(-.22,.05,VERTEX.y);
 vec2 dir=p.xz-target.xz;
 vec3 blow=vec3(dir.x,-1.1,dir.y)/max(length(dir),1.);
 float gather=smoothstep(.59,.95,apex)*(1.-smoothstep(1.06,1.79,apex));
 vec2 to_caster=caster.xz-p.xz;
 float curl=length(to_caster);
 vec3 inward=vec3(to_caster.x-to_caster.y,1.31,to_caster.x+to_caster.y)/max(1.,curl);
 VERTEX+=transpose(mat3(MODEL_MATRIX))*(blow*.38*wave+inward*.27*gather*exp(-.21*curl))*stem;
 wave+=.64*exp(-curl*.42)*gather;
 VERTEX.x+=.019*sin(time*1.85+p.x*.84+p.z*.37)*stem;
}
void fragment(){
 float d=length(p-CAMERA_POSITION_WORLD);
 float light=.62+.28*sin(p.x*.711+p.z*.872)+.1*cos(p.z*.84);
 vec3 tone=COLOR.rgb*vec3(.51,.589,.638)*light;
 tone+=COLOR.rgb*vec3(.96,.66,.23)*warm*exp(-length(p.xz-caster.xz)*.32);
 tone+=COLOR.rgb*vec3(.91,.18,.53)*purple*exp(-length(p.xz-target.xz)*.32);
 tone+=vec3(1.,.89,.44)*wave*1.34;
 ALBEDO=mix(tone,vec3(.044,.091,.111),smoothstep(9.,31.,d)*.76);
}
