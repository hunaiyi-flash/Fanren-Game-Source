// Model-space portrait details. Coordinates are millimetres in the bind pose.
float blur_at(vec2 p,vec2 center,vec2 r) {
 vec2 d=(p-center)/r;
 return exp(-dot(d,d));
}
float ink_edge(float x,float halfwidth,float aa) {
 return 1.-smoothstep(halfwidth-aa,halfwidth+aa,x);
}
vec3 portrait(vec2 uv, float front, vec3 n, vec3 eye_dir, float key, float fill){
 vec2 p=(uv-vec2(.5,.0))*vec2(200.,263.157895);
 p.y+=570.;
 float raw=p.x;
 p.x=abs(raw);
 float x=p.x;
 float y=p.y;
 float aa=clamp(fwidth(p.y)*.47,.24,1.5);
 vec3 col=vec3(.928,.773,.68);
 float mask=smoothstep(.04,.25,front);
 if(mask>.01) {
  float shadow=blur_at(p,vec2(33.,692.),vec2(26.,12.4));
  col-=vec3(.17,.195,.18)*shadow;
  col+=vec3(.042,-.031,-.024)*blur_at(p,vec2(47.,669.),vec2(23.,16.));
  col-=vec3(.106,.117,.106)*blur_at(p,vec2(13.,665.),vec2(7.,22.));
  col-=vec3(.058,.087,.073)*blur_at(p,vec2(0.,647.),vec2(15.,4.2));
  col+=vec3(.069,.06,.051)*blur_at(p,vec2(0.,673.),vec2(5.4,28.));
  col+=vec3(.095)*blur_at(p,vec2(0.,657.),vec2(5.,3.8));
  // Broad facial planes, kept soft so the stylized surface does not look dirty.
  col+=vec3(.034,.025,.019)*blur_at(p,vec2(0.,753.),vec2(34.,27.));
  col-=vec3(.027,.023,.020)*blur_at(p,vec2(49.,716.),vec2(18.,22.));
  col+=vec3(.022,.010,.007)*blur_at(p,vec2(42.,665.),vec2(18.,14.));
  col-=vec3(.030,.027,.024)*blur_at(p,vec2(28.,636.),vec2(15.,17.));
  col-=vec3(.038,.029,.024)*blur_at(p,vec2(32.,678.),vec2(17.,4.0));
  col-=vec3(.022,.017,.014)*blur_at(p,vec2(16.,671.),vec2(5.5,22.));
  col+=vec3(.028,.019,.013)*blur_at(p,vec2(0.,676.),vec2(4.6,25.));
  col-=vec3(.036,.025,.021)*blur_at(p,vec2(0.,636.5),vec2(1.6,8.5));
  col-=vec3(.026,.019,.016)*blur_at(p,vec2(32.,699.),vec2(18.,4.5));
  col-=vec3(.040,.031,.026)*blur_at(p,vec2(0.,591.),vec2(25.,11.));
  col+=vec3(.018,.011,.009)*blur_at(p,vec2(0.,604.),vec2(15.,4.4));
  col-=vec3(.026,.021,.018)*blur_at(p,vec2(22.,632.),vec2(8.5,12.));
  col-=vec3(.042,.030,.025)*blur_at(p,vec2(12.,650.),vec2(3.,4.3));
  col-=vec3(.022,.018,.016)*smoothstep(50.,67.,x)*(1.-smoothstep(660.,690.,y))*smoothstep(596.,620.,y);
  col-=vec3(.47,.431,.398)*blur_at(p,vec2(7.5,648.9+.178*(x-7.5)),vec2(3.4,1.24));
  col-=vec3(.125,.115,.11)*blur_at(p,vec2(0.,614.),vec2(12.,3.3));
  // Soft mouth corners and a narrow upper lip, without a hard outline.
  float lip_y=622.3+.61*exp(-pow(abs((x-5.)*.26),2.))-.52*exp(-x*x*.15)+.0021*x*x;
  float lip_end=1.-smoothstep(16.,24.,x);
  float dy=y-lip_y;
  float lip=lip_end*exp(-dy*dy/(dy>.0?9.:16.));
  col=mix(col,dy>.0?vec3(.555,.268,.244):vec3(.767,.424,.384),lip*.95);
  float fold=.5+.5*sin(x*3.35+.7*sin(y*.9));
  col=mix(col,vec3(.43,.19,.16),.09*lip*fold);
  col+=vec3(.060,.028,.022)*lip*exp(-pow((y-617.8)*.74,2.))*exp(-x*x*.018);
  col-=vec3(.045,.023,.020)*lip_end*blur_at(p,vec2(23.,623.),vec2(4.0,1.8));
  col-=vec3(.33,.245,.225)*exp(-dy*dy/.91)*(1.-smoothstep(17.,24.,x));
  col+=vec3(.093,.069,.063)*blur_at(p,vec2(4.,621.2),vec2(9.,.94));
  // Outer corners rise. Iris, lids and catchlights share the same eye aperture.
  float u=(x-32.)/16.8;
  float curve=max(0.,1.-u*u);
  float axis=689.2+2.24*u;
  float upper=axis+4.94*pow(curve,.87);
  float lower=axis-2.87*pow(curve,.84);
  float inside=1.-smoothstep(.93,1.058,abs(u));
  float aperture=smoothstep(lower-aa,lower+aa,y)*ink_edge(y,upper,aa)*inside;
  // Eyelid fold, socket depth and the warm inner tear duct.
  col=mix(col,vec3(.46,.30,.24),.28*inside*exp(-pow((axis+8.2*pow(curve,.8)-y)*1.42,2.)));
  col-=vec3(.030,.022,.018)*blur_at(p,vec2(32.,696.5),vec2(17.,4.2));
  float inner_corner=inside*(1.-smoothstep(19.,26.,x));
  col=mix(col,vec3(.70,.41,.34),.30*inner_corner*exp(-pow((axis-y)*.52,2.)));
  vec3 iris=vec3(.91,.862,.792)*(.76+.24*smoothstep(.0,4.,upper-y));
  vec2 pupil=vec2(x-31.8,y-690.7);
  float r=length(pupil);
  vec3 brown=mix(vec3(.081,.049,.049),vec3(.359,.194,.096),smoothstep(-.6,4.,-pupil.y));
  float ang=atan(pupil.y,pupil.x);
  float fiber=.5+.5*sin(ang*25.+.9*sin(ang*7.));
  float fiber_band=smoothstep(3.3,5.9,r)*smoothstep(6.3,5.0,r);
  brown+=vec3(.095,.045,.020)*fiber*fiber_band;
  brown=mix(brown,vec3(.044,.032,.045),smoothstep(4.7,5.84,r));
  brown=mix(brown,vec3(.022,.017,.027),ink_edge(r,3.42,aa));
  iris=mix(iris,brown,ink_edge(r,6.15,aa));
  iris+=vec3(.89)*blur_at(pupil,vec2(-1.84*sign(raw),1.84),vec2(1.12,.94));
  iris+=vec3(.45)*blur_at(pupil,vec2(2.45*sign(raw),-1.9),vec2(.62,.58));
  col=mix(col,iris,aperture);
  col=mix(col,vec3(.12,.061,.055),.33*inside*exp(-pow(abs((y-upper-3.23)*.88),2.)));
  col=mix(col,vec3(.086,.045,.048),ink_edge(abs(y-upper-.45),.63+1.03*curve,aa)*inside);
  // A few fine upper lashes, mostly on the outer half of each eye.
  float lash=0.;
  for(int i=0;i<4;i++){
   float fi=float(i);
   float lx=33.+fi*4.3;
   float lu=(lx-32.)/16.8;
   float lc=max(0.,1.-lu*lu);
   float ly=689.2+2.24*lu+4.94*pow(lc,.87);
   vec2 d=vec2(x-lx,y-ly);
   vec2 ldir=normalize(vec2(.25+.12*fi,.96));
   float along=dot(d,ldir);
   float across=abs(d.x*ldir.y-d.y*ldir.x);
   float len=2.1+.35*fi;
   lash+=(1.-smoothstep(.16,.48,across))*smoothstep(-.35,.45,along)*(1.-smoothstep(len-.55,len,along));
  }
  col=mix(col,vec3(.050,.030,.036),.62*clamp(lash,0.,1.)*inside);
  col=mix(col,vec3(.32,.166,.137),.68*inside*ink_edge(abs(y-lower),.55,aa));
  col+=vec3(.09)*exp(-pow(abs((y-lower+2.6)*.81),2.))*inside;
  float q=clamp((x-11.)/50.,0.,1.);
  float brow=701.66+11.9*q+1.64*sin(q*3.65)-3.*q*q*q;
  float arch=smoothstep(9.,17.,x)*(1.-smoothstep(49.,60.,x));
  float thickness=1.03+1.74*sin(q*3.14159)+1.33*(1.-q);
  float wisps=sin(x*3.3-y*1.95)*.07;
  float brow_tex=.86+.14*sin(x*8.5+y*2.3+sin(q*9.));
  float brow_core=ink_edge(abs(y-brow),thickness,aa+.5)*arch;
  col=mix(col,vec3(.094,.064,.072),brow_core*(.91+wisps));
  col=mix(col,vec3(.060,.036,.041),.26*brow_core*(.3+.7*brow_tex));
  col=mix(col,vec3(.31,.20,.17),.10*arch*exp(-pow((y-brow+thickness+2.2)*.9,2.)));
  col*=1.-.29*smoothstep(53.,82.,x)-.26*smoothstep(729.,759.,y);
  float micro=sin(x*1.63+y*2.07)*sin(x*.47-y*1.17);
  col+=vec3(.008,.006,.005)*micro;
 }
 float edge=1.-clamp(dot(n,eye_dir),0.,1.);
 float under=1.-smoothstep(578.,617.,y);
 col*=vec3(.712,.705,.724)+.249*fill+.263*key+vec3(.068,.043,.047)*n.y;
 col*=1.-.24*under;
 return col+vec3(.089,.074,.066)*edge*edge;
}
