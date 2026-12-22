extends RefCounted
const F=preload("res://scripts/forge.gd")
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const light=Color("fff4bd")
const amber=Color("eba337")
const bronze=Color("a5550e")
const deep=Color("712c0c")
const pearl=Color("fffce1")
var sword
var pillar
var edge=ShaderMaterial.new()
var sheet=ShaderMaterial.new()
var rng=RandomNumberGenerator.new()
var seeds=[]

func mesh():
 # Cross-section of a double edged jian. The central groove carries the
 # moving highlights while the surrounding ridges stay dark enough to read.
 var m=F.new()
 var tip=-Z*8.74
 for sign_x in [1.,-1.]:
  var h=X*sign_x
  for sign_y in [1.,-1.]:
   var v=U*sign_y
   var start=[]
   var end=[]
   for q in [Vector2(0.,.146),Vector2(.084,.212),Vector2(.32,.144),Vector2(.368,.108),Vector2(.52,.077),Vector2(.604,.0)]:
    start.append(h*q.x+v*q.y-Z*.34)
    end.append(h*q.x*.58+v*q.y*.63-Z*7.12)
   for j in 5:
    var col=[deep,bronze,light,amber,pearl][j]
    m.quad(start[j],end[j],end[j+1],start[j+1],col)
    m.tri(end[j],tip,end[j+1],col)
   m.tube(start[1],end[1],.023,.011,light)
   for j in 9:
    var at=-Z*(.73+j*.703)+v*(.24-j*.009)
    var offset=h*(.246-.011*j)
    m.tube(at,at+offset+Z*.233,.021,.008,light,5)
    m.tube(at,at+offset*.54-Z*.186,.021,.009,amber,5)
   # Faceted, swept wings with stepped tips and an inset pearl at the guard.
   var node=h*.21+v*.173
   for j in 3:
    var a=node+h*(.17*j)+Z*(.08-.232*j)
    var b=h*(1.14+.17*j)+Z*(.28-.191*j)
    var point=h*(2.23-.24*j)+Z*(.74-.684*j)
    var left=h*(1.06+.15*j)+v*.07+Z*(-.11-.24*j)
    var ridge=b+v*.234-Z*.18
    m.tri(a,b,ridge,amber)
    m.tri(a,ridge,left,bronze)
    m.tri(b,point,ridge,light)
    m.tri(left,ridge,point,amber)
    m.tube(a,b,.065,.041,light)
    m.tube(b,point,.041,.009,light)
    m.tube(left,point,.041,.004,bronze)
   for i in 13:
    var a=PI*i/13.
    var b=PI*(i+1)/13.
    var p=v*.249+(h*sin(a)+Z*cos(a))*.51
    var q=v*.249+(h*sin(b)+Z*cos(b))*.51
    m.tube(p,q,.058,.058,light)
   m.ball(v*.251,Vector3(.256,.098,.33),pearl,12)
 m.tube(Z*.04,Z*1.94,.173,.141,bronze,12)
 for i in 12:
  var at=Z*(.41+i*.124)
  m.tube(at,at+Z*.056,.182,.17,light,10)
 m.ball(Z*1.93,Vector3(.27,.226,.34),amber,12)
 m.ball(Z*2.17,Vector3(.121,.132,.21),pearl,10)
 return m.upload()

func build(sc,c):
 edge.shader=preload("res://art/celestial.gdshader")
 sheet.shader=preload("res://art/sunfall.gdshader")
 sheet.set_shader_parameter("storm",sc.sky.get_shader_parameter("clouds"))
 sword=sc.obj(mesh(),edge,Vector3.ZERO,c)
 pillar=sc.obj(QuadMesh.new(),sheet,Vector3.ZERO,c)
 rng.seed=571638
 for i in 164:
  seeds.append(Vector3(rng.randf()*TAU,rng.randf(),rng.randf()))
 reset()

func reset():
 sword.hide()
 pillar.hide()

func light_column(sc,at,width,height,age,power,pressure):
 if power<=.003:return
 var x=sc.camera.global_basis.x
 var frame=Basis(x,U,x.cross(U))
 pillar.visible=true
 pillar.transform=Transform3D(frame*Basis.from_scale(Vector3(width,height,1.)),at)
 sheet.set_shader_parameter("clock",age)
 sheet.set_shader_parameter("compression",pressure)
 sheet.set_shader_parameter("power",power)

func charge(sc,c,g,age):
 var a=c.li.joint("D10R").lerp(c.li.joint("D10L"),.5)
 var p=a+sc.camera.global_basis.z*.086
 var power=smoothstep(.28,.81,age)
 var radius=.022+power*.053
 var x=sc.camera.global_basis.x
 var y=sc.camera.global_basis.y
 sc.circle(p,x,y,radius,.004,light)
 sc.circle(p,x,y,radius*.74,.003,amber)
 c.magic.aura(p,sc.camera.global_basis,.18*power,amber,.68,1)
 # Threads collapse between the hands, then peel vertically into the column.
 for i in 5:
  var angle=i*2.4+age*5.3
  var ray=x*cos(angle)+y*sin(angle)
  var axis=ray.cross(sc.camera.global_basis.z)
  var filament=PackedVector3Array()
  for j in 17:
   var u=j/16.
   var spin=age*4.+u*4.1
   var r=radius*(1.+u*u*3.7)
   filament.append(p+(ray*cos(spin)+axis*sin(spin))*r+y*u*u*smoothstep(.69,1.,age)*.83)
  c.trail.trail(filament,.009,light,power*.42)
 for j in 17:
  var ray=x*cos(j*2.4+age)+y*sin(j*2.4+age)
  sc.line(p+ray*radius,p+ray*radius*(1.31+.22*sin(j+age*17.)),.006,Color(light,power))
 c.combat.pressure.veil(sc,p,radius*4.47,radius*4.47,.89*power,3.,-age*1.5)
 var wake=smoothstep(.73,1.05,age)
 if wake>.01:light_column(sc,p,1.88,3.46,age,wake*1.46,.73)

func blade(sc,c,g,age):
 var base=g.enemy
 var cam=sc.camera.global_basis
 var x=cam.x
 var face=x.cross(U)
 var fall=smoothstep(2.966,3.36,age)
 var fade=1.-smoothstep(3.612,4.11,age)
 var grow=smoothstep(1.295,2.675,age)
 var pitch=.42*sin((age-2.6)*1.8)
 var rot=Basis(x,-face,U)*Basis(Z,pitch)
 var root=base+U*(11.37-3.84*fall)
 var point=root-U*8.74*grow
 var flash=smoothstep(2.83,3.33,age)
 var power=grow*fade
 if grow>.002:
  sword.show()
  sword.transform=Transform3D(rot*Basis.from_scale(Vector3(power*1.27,power*1.12,grow)),root)
  edge.set_shader_parameter("clock",age)
  edge.set_shader_parameter("pressure",flash)
  # The descending core retains its solid outline against a separate
  # curtain of ascending motes and silk-like light.
  var plume=power*(.31+.84*flash+.45*sin(PI*grow))
  light_column(sc,root.lerp(point,.51)-face*.44,5.61+flash*2.1,15.8*grow,age,plume,flash)
  var sun=power*(1.-smoothstep(3.03,3.411,age))
  c.combat.pressure.veil(sc,root-face*.678,7.89*power,7.89*power,.93*sun,3.,-age*.23)
  c.combat.pressure.veil(sc,point,2.12*power,2.12*power,sun*.83,2.,age*.51)
  sc.glow(point,light,1.24*power,.57*power)
  # Filigree travels from the crossguard to the point. Deliberately leave
  # negative space around the fuller so it reads even during the flare.
  for j in 34:
   var f=fposmod(j*.717+age*(.336+.193*(j%3)),1.)
   var phase=j*2.4+f*3.7+.61*age
   var dir=rot.x*cos(phase)+rot.y*sin(phase)
   var start=root.lerp(point,f)+dir*(1.-f)*(.62+sin(f*PI)*.73)*power
   var normal=dir.rotated(U,.51)
   var tail=start.lerp(root,.113)+normal*.16
   c.trail.arc(start,tail,normal*.051,.027,light,.52*power)
   sc.line(start,start+U*.29,.023,Color(light,power))
  for j in 19:
   var angle=j*TAU/19.+age*.239
   var arc=cam.x*cos(angle)+cam.y*sin(angle)
   var p=root+arc*power*1.16
   sc.line(p,p+arc*(1.3+.91*sin(age*2.+j)),.023,Color(amber,.49*sun))
  sc.glow(root,amber,3.96*power,.43*power)
  c.magic.aura(root,cam,2.26*power,amber,.58*power,1)
  for j in 2:
   var wing=rot.x*(1. if j else -1.)
   var tip=root+wing*2.83*power+U*.74*grow
   for k in 7:
    var f=k/7.
    var toe=root+wing*(2.76-1.92*f)*power+U*(.707-1.22*f)*grow
    var feather=toe+wing*(2.93-1.11*f)*power+U*(1.93-1.16*f)*grow
    c.trail.arc(toe,feather,-U*(.66-.27*f),.14-.01*k,amber,sun*.41,13)
    sc.line(feather,feather+wing*1.14*power+U*.816,.013,Color(light,.6*sun))
   sc.glow(tip,light,1.15*power,.34*power)
   c.trail.arc(tip,tip-wing*.21+U*(.4+fall*3.2),wing*.227,.071,amber,power)
  for j in 8:
   var a=TAU*j/8.+age*2.24
   var ray=x.rotated(U,a)
   var start=root+ray*1.13*power
   var dest=point.lerp(root,.04)
   var reach=ray.rotated(U,1.46)*(.53+.37*sin(age*5.+j))*power
   c.trail.arc(start,dest,reach,.045 if j%2 else .08,light if j%2 else amber,power*.55,13)
   sc.line(start,dest,.014,Color(light,.43*power))
 # Golden dust flows upward between the summoning column and the clouds.
 var lift=(1.-smoothstep(2.84,3.37,age))*smoothstep(.96,1.37,age)
 var ground=g.p-U*.89
 if lift>.01:
  var rise=1.-smoothstep(1.12,1.91,age)
  if rise>.01:
   var pos=ground+U*4.6
   if grow<.33:light_column(sc,pos,6.47,20.,age,1.52*rise,.81)
   c.magic.aura(ground,Basis(X,-PI*.5),7.6*smoothstep(.92,1.98,age),amber,rise,3)
  for j in 95:
   var seed_v=seeds[j]
   var f=fposmod(seed_v.y+age*(.37+.31*seed_v.z),1.)
   var ray=x.rotated(U,seed_v.x+age+f*.751)
   var p=ground.lerp(root,f)+ray*(.44+seed_v.z*2.87)*sin(PI*f)
   sc.line(p,p-U*(.09+seed_v.z*.344),.014,Color(light,lift*.71))
 if age<3.29:return
 var phase=clampf((age-3.29)/.839,0.,1.)
 var wave=1.-pow(1.-phase,2.)
 var impact=exp(-phase*6.1)
 var rot_x=Basis(X,-PI*.5)
 var hit=base-U*.64
 var field=Vector3(base.x,-3.048,base.z)
 var radius=1.4+wave*9.7
 # A second, lower front sweeps across the blossoms after the aerial hit.
 var ground_phase=smoothstep(.081,.96,phase)
 var spread=sqrt(ground_phase)*13.8
 if ground_phase>.0001:
  var strength=smoothstep(.082,.24,phase)*(1.-smoothstep(.59,.984,phase))
  c.magic.aura(field+U*.23,rot_x,spread*3.2,amber,.97*strength,3)
  for i in 5:
   var ribbon=PackedVector3Array()
   for j in 64:
    var theta=j*TAU/63.
    var ray=x.rotated(U,theta)
    var lobe=sin(theta*7.+i+phase*9.)
    var height=.175+i*.093+.27*(.5+.5*lobe)*strength
    ribbon.append(field+ray*(spread*(1.-i*.061)+lobe*.13)+U*height)
   c.trail.trail(ribbon,.28-.047*i,light if i<2 else amber,.56*strength)
 c.combat.pressure.veil(sc,hit-cam.z*.415,radius,radius,.86*fade,3.,phase*.625)
 sc.glow(base,light,8.94,.61*impact)
 for i in 11:
  var angle=i*2.4
  var ray=x*cos(angle)+face*sin(angle)
  var spray=PackedVector3Array()
  for j in 18:
   var dt=j/17.
   var pos=hit+ray*(.27+wave*7.61*dt)+U*(sin(dt*PI)*(.4+i%4*.265)-dt*2.02)
   spray.append(pos+U*.07*sin(dt*31.+i))
  c.trail.trail(spray,.067,light,fade*.74)
 c.magic.aura(hit,cam,1.76+wave*3.21,light,1.28*impact,2)
 c.magic.aura(hit,rot_x,1.2+wave*12.,amber,fade,3)
 c.magic.aura(field,rot_x,.4+wave*17.,light,fade,3)
 for i in 3:
  var r=wave*(7.19+i*.67)+.08
  sc.circle(hit-U*i*.159,x,face,r,.054 if i==0 else .021,Color(light,fade*(.84-.2*i)),0.,TAU,90)
 for j in seeds.size():
  var seed_v=seeds[j]
  var ray=x.rotated(U,seed_v.x)
  var dist=wave*(3.4+seed_v.z*7.61)
  var height=sin(phase*PI)*(.53+4.73*pow(seed_v.y,3.))
  var pos=hit+ray*dist+U*(height-1.64*phase*phase)
  var speed=ray+U*(.45-phase)*seed_v.y*3.
  sc.line(pos,pos-speed*(.08+seed_v.y*(.16+.86*impact)),.011+seed_v.y*.013,Color(light if j%2 else amber,fade))
  if j%3==0:c.petal(pos,.21*fade,seed_v.z+phase*4.)
  if j%9==0:
   var bolt=ray*(wave*6.71+.4)
   c.trail.arc(hit+bolt,hit+bolt*.2,U*(.61*seed_v.y),.073,amber,impact)
