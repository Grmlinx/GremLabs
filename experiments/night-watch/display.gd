extends SceneTree
var panel:String
var signboard:ImageTexture
var tex:ImageTexture
var mat:ShaderMaterial
var path:String
var t:=0.0
var next:=0.0
var preview:=false
var step:=0
var down_since:=-1.0
var storm_start:=-100.0
var clear_since:=-1.0
var until:=36.0
var last_alert:=-1000.0
func observe(down:bool,now:float):
    if down:
        clear_since=-1.
        if down_since<0.:down_since=now
        if now-down_since>=3. and now-last_alert>296.:
            storm_start=now+0.8
            last_alert=now
            until=36.
    else:
        down_since=-1.
        if clear_since<0.:clear_since=now
        if now-clear_since>=2.:
            until=minf(until,maxf(1.6,now-storm_start+.8))
            last_alert=-1000.
func check_timing():
    observe(true,0.)
    observe(true,2.9)
    assert(storm_start<0.)
    observe(true,3.1)
    assert(abs(storm_start-3.9)<.001)
    observe(false,6.)
    observe(true,7.)
    assert(until==36.)
    observe(false,8.)
    observe(false,10.1)
    assert(until>6.9 and until<7.1)
    observe(true,10.2)
    observe(true,13.3)
    observe(true,13.4)
    assert(storm_start>14.)
    down_since=-1.
    last_alert=-1000.
    storm_start=-100.
    until=36.
    clear_since=-1.
    print("PASS debounce, recovery fade and new incident")
func marked_down(buf:PackedByteArray)->bool:
    for x in [80,213,811,944]:
        var hits:=0
        for k in [-5,-3,0,3,5]:
            for direction in [-1,1]:
                var j:int=((365+k*direction)*1024+x+k)*4
                if buf[j]==255 and buf[j+1]==137 and buf[j+2]==172:
                    hits+=1
        if hits==10:return true
    return false

# Each bone stores its screen origin and the two coefficients of its inverse rotation.
var joint:=PackedVector4Array()
var clipbox:=PackedVector4Array()
var pivots:=PackedVector2Array()
var old:=false
func bone(part:int,where:Vector2,anchor:Vector2,rotation:float,scale_by:float):
    var bounds:=[Vector4(9,12,379,406),Vector4(391,6,665,422),Vector4(746,23,941,395),Vector4(1054,37,1192,409),Vector4(1297,23,1475,413),Vector4(1575,13,1766,412),Vector4(5,440,363,852),Vector4(369,438,693,881),Vector4(732,470,950,852),Vector4(1030,475,1209,852),Vector4(1285,474,1479,863),Vector4(1555,470,1773,854)]
    joint.append(Vector4(where.x,where.y,cos(rotation)/scale_by,sin(rotation)/scale_by))
    clipbox.append(bounds[part+(6 if old else 0)])
    pivots.append(anchor)
func limb(part:int,start:Vector2,end:Vector2,a:Vector2,b:Vector2):
    bone(part,start,a,(end-start).angle()-(b-a).angle(),(end-start).length()/(b-a).length())
func bend(a:Vector2,b:Vector2,r:float,direction:float)->Vector2:
    var v:=b-a
    return (a+b)*.5+Vector2(v.y,-v.x).normalized()*direction*sqrt(maxf(0.,r*r-v.length_squared()*.25))
func arch(u:float,a:float,b:float,c:float,d:float)->float:
    return smoothstep(a,b,u)*(1.-smoothstep(c,d,u))
# Keep world-space contacts stationary across acceleration and braking.
func progress(elapsed:float,duration:float,count:float)->float:
    var v:=clampf(elapsed/duration,0.,count+.6)
    if v<.6:return v*v/1.2
    if v>count:return count-pow(count+.6-v,2.)/1.2
    return v-.3
func sole(phase:float,length:float)->Vector3:
    var q:=clampf((phase-.08)/.84,0.,1.)
    var air:=sin(PI*q)
    var roll:=.31*sin(TAU*q)*air
    return Vector3(length*(-.5-phase+2.*smoothstep(0.,1.,q)),15.*air*air+maxf(0.,roll)*16.,roll)
func leg(hip:Vector2,ankle:Vector2,roll:float):
    var knee:=bend(hip,ankle,66.,1.)
    limb(4,hip,knee,Vector2(1383,536) if old else Vector2(1389,80),Vector2(1374,815) if old else Vector2(1382,364))
    limb(5,knee,ankle,Vector2(1644,528) if old else Vector2(1643,66),Vector2(1627,783) if old else Vector2(1633,341))
    var shin:=clipbox[clipbox.size()-1]
    shin.w=792. if old else 352.
    clipbox[clipbox.size()-1]=shin
    bone(5,ankle,Vector2(1627,783) if old else Vector2(1633,341),roll,.198 if old else .205)
    var shoe:=clipbox[clipbox.size()-1]
    shoe.y=745. if old else 305.
    clipbox[clipbox.size()-1]=shoe
# Separate the weight of the prop from the wrist. Keep both segments
# rigid and solve the elbow behind the hand, with only a little wrist flex.
# The index leads the release. The last finger settles first on a grip.
func curl(time:float,release:float,hold:float)->Vector4:
    var result:=Vector4.ZERO
    for i in range(4):
        var k:=float(i)
        var opening:=smoothstep(.13+.11*k,.63+.11*k,release)
        result[i]=clampf(hold+.052*k-.55*opening+.045*sin(time*2.2-.57*k),.04,.97)
    return result
var hands:=PackedVector4Array()
func grip(shoulder:Vector2,palm:Vector2,flex:float,glove:bool)->Vector2:
    if joint.is_empty():hands.clear()
    var upper:=48.
    var lower:=37.
    var finger:=10. if glove else 9.
    var delta:=(palm-shoulder).limit_length(upper+lower+finger-2.)
    var span:=Vector2(lower,0.)+Vector2(finger,0.).rotated(flex)
    var a:=clampf((upper*upper+delta.length_squared()-span.length_squared())/(2.*upper*delta.length()),-1.,1.)
    var elbow:=shoulder+Vector2(upper,0.).rotated(delta.angle()+acos(a))
    var axis:=(shoulder+delta-elbow).angle()-span.angle()
    var wrist:=elbow+Vector2(lower,0.).rotated(axis)
    var scale_by:=.117 if glove else .135 if old else .144
    var turn:=axis+flex-(1.31 if glove else 1.41)
    hands.append(Vector4(wrist.x,wrist.y,cos(turn)/scale_by,sin(turn)/scale_by))
    if glove:
        limb(2,shoulder,elbow,Vector2(844.,129.),Vector2(820.,379.))
        limb(3,elbow,wrist,Vector2(1094.,110.),Vector2(1117.,359.))
    else:
        limb(2,shoulder,elbow,Vector2(844,570) if old else Vector2(846,117),Vector2(838,798) if old else Vector2(823,343))
        limb(3,elbow,wrist,Vector2(1108,533) if old else Vector2(1106,92),Vector2(1134,715) if old else Vector2(1133,289))
    return shoulder+delta

func rig(u:float,archive:bool):
    old=archive
    joint.clear()
    clipbox.clear()
    pivots.clear()
    var goal:=445. if old else 560.
    var step_time:=.68 if old else .49
    var length:=36. if old else 46.
    var forward:=progress(u-.45,step_time,8.)
    var back:=progress(u-26.,step_time*1.28,2.)
    var walk:=forward-back
    var x:=goal+(walk-8.)*length
    var stride:=sin(walk*PI)
    var moving:=smoothstep(0.,.65,forward)*(1.-smoothstep(7.25,8.,forward))+smoothstep(0.,.4,back)*(1.-smoothstep(1.55,2.,back))
    var kneel:=arch(u,10.1 if old else 10.8,13.3,19.1 if old else 18.4,22.3)
    var reach:=arch(u,6.8,8.4,9.4,10.7)*.58 if old else arch(u,5.7,7.35,8.6,10.4)+.46*arch(u,21.1,23.,24.1,25.55)
    var bow:=arch(u,13.4,14.8,15.3,16.7)
    var follow:=arch(u,17.1,18.95,21.6,23.4)
    var listen:=arch(u,27.2,27.7,29.2,30.4)
    var feet:=[Vector2.ZERO,Vector2.ZERO]
    var angles:=[0.,0.]
    for j in range(2):
        var shoe:=sole(fmod(walk+float(j),2.),length)
        feet[j]=Vector2(x+shoe.x,517.-shoe.y)
        angles[j]=shoe.z
    # Reserve knee flexion even on the longest double-support pose.
    # Roll over the ball of the rear boot as the weight comes forward.
    var toe:=Vector2(22.,13.)
    var lift:=.54*kneel
    feet[0]+=toe-toe.rotated(lift)
    angles[0]+=lift
    var hip:=Vector2(x-10.*kneel+4.*bow,393.+51.*kneel-3.6*stride*stride)
    for j in range(2):
        var dx:float=feet[j].x-hip.x-(5. if j==1 else -3.)
        hip.y=maxf(hip.y,feet[j].y-sqrt(130.*130.-dx*dx))
    var tilt:=.045+.055*moving+.43*kneel+.092*bow-.09*reach+(.065 if old else 0.)+.014*sin(u*2.4)
    var shoulder:=hip+Vector2(-8.,-61.).rotated(tilt)
    var neck:=hip+Vector2(0.,-79.).rotated(tilt)
    var swing:=cos(PI*walk-.21)*moving
    var far:=shoulder+Vector2(10.,0.)
    var far_hand:=far+Vector2(2.-29.*swing+31.*kneel,90.-8.*swing*swing-35.*kneel)
    var palm:=shoulder+Vector2(58.-9.*moving+7.*swing+16.*kneel+6.*reach,44.+10.*moving-63.*reach+9.*kneel+6.*bow+1.6*sin(2.4*u))
    palm=shoulder+(palm-shoulder).limit_length(96.)
    far_hand=far+(far_hand-far).limit_length(96.)
    grip(far,far_hand,.16+.14*sin(PI*walk-.55)*moving,false)
    leg(hip+Vector2(5.,0.),feet[1],angles[1])
    leg(hip-Vector2(3.,0.),feet[0],angles[0])
    bone(1,hip,Vector2(536,704) if old else Vector2(538,259),tilt,.323 if old else .335)
    var nod:=.07+.19*kneel+.14*bow-.19*reach-.32*follow+.17*listen+.023*sin(u*2.)+.023*stride
    bone(0,neck,Vector2(194,737) if old else Vector2(211,332),nod,.174 if old else .162)
    var flex:=.13+.12*sin(PI*walk-.66)*moving+.29*kneel-.21*reach+.082*bow
    var release:=arch(u,14.65,15.55,16.4,17.45)+.66*reach
    mat.set_shader_parameter("curl",curl(u,release,.72 if old else .68))
    palm=grip(shoulder,palm,flex,false)
    mat.set_shader_parameter("hands",hands)
    mat.set_shader_parameter("joints",joint)
    mat.set_shader_parameter("pivots",pivots)
    mat.set_shader_parameter("boxes",clipbox)
    mat.set_shader_parameter("person",Vector4(hip.x,hip.y,palm.x,palm.y))
    mat.set_shader_parameter("steps",Vector4(feet[0].x,feet[0].y,feet[1].x,feet[1].y))
    mat.set_shader_parameter("gesture",Vector4(kneel,bow,reach,swing))

func traveller(chapter:float):
    old=false
    var seated:=chapter>=72.
    var u:=chapter-72. if seated else chapter-42.
    var speed:=49.
    var travel:=maxf(0.,u)*speed if not seated else 0.
    var unit:=.625
    var steps:=travel/(40.*unit)
    var h:=sin(steps*PI)
    var tilt:=.07+.022*sin(u*2.6)
    var offer:=arch(u,4.2,7.7,10.4,13.2) if seated else 0.
    var attend:=arch(u,3.4,5.3,11.3,14.) if seated else 0.
    var glance:=arch(u,18.,20.,24.,26.) if seated else 0.
    var hip:=Vector2(0.,-137.-3.*h*h)
    if seated:
        hip=Vector2(0.,0.)
        tilt=.075+.20*attend+.025*sin(u*1.6)-.095*glance
    var neck:=hip+Vector2(-1.,-78.).rotated(tilt)
    var shoulder:=hip+Vector2(-10.,-55.).rotated(tilt)
    var hand:=shoulder+Vector2(70.+15.*offer,14.+14.*offer+sin(2.4*u)*2.)
    var swing:=cos(steps*PI-.21)
    var other:=shoulder+Vector2(23.-37.*swing,87.-12.*swing*swing)
    if not seated:hand+=Vector2(3.*swing,11.-2.*swing)
    else:
        # Seated targets are measured from the cushion, independent of breathing.
        other=Vector2(56.,-12.)
        hand=Vector2(46.,-19.).lerp(Vector2(84.,-36.),offer)
        hand.y-=8.*sin(PI*offer)
    joint.clear()
    clipbox.clear()
    pivots.clear()
    grip(shoulder+Vector2(12.,0.),other,.08 if seated else .18*sin(steps*PI-.5),true)
    for j in [1,0]:
        var frac:=fmod(steps+float(j),2.)
        var shoe:=sole(frac,40.)
        var foot:=Vector2(shoe.x,-13.-shoe.y)
        var start:=hip+Vector2(6.*float(j)-3.,0.)
        var knee:=bend(start,foot,66.,1.)
        if seated:
            foot=Vector2(55.+float(j)*29.,70.)
            knee=bend(start,foot,66.,1.)
        limb(4,start,knee,Vector2(1368.,119.),Vector2(1353.,475.))
        limb(5,knee,foot,Vector2(1624.,85.),Vector2(1606.,408.))
        bone(5,foot,Vector2(1606.,408.),shoe.z,.145)
    bone(1,hip,Vector2(566.,304.),tilt,.278)
    bone(0,neck,Vector2(173.,371.),(.28-.16*attend-.44*glance+.022*sin(u*1.36) if seated else .045+.044*sin(u*1.3)+.024*h),.188)
    mat.set_shader_parameter("curl",curl(u,offer if seated else .32+.14*sin(u*1.4),.53))
    hand=grip(shoulder,hand,.15+.21*offer+.056*sin(u*2.1),true)
    var rects:=[Vector4(14,82,352,420),Vector4(355,0,708,550),Vector4(738,38,948,438),Vector4(1030,41,1223,522),Vector4(1264,37,1474,511),Vector4(1537,40,1774,424),Vector4(1537,368,1774,515)]
    for i in range(12):
        clipbox[i]=rects[[2,3,4,5,6,4,5,6,1,0,2,3][i]]
    mat.set_shader_parameter("hands",hands)
    mat.set_shader_parameter("joints",joint)
    mat.set_shader_parameter("pivots",pivots)
    mat.set_shader_parameter("boxes",clipbox)
    mat.set_shader_parameter("person",Vector4(202. if seated else travel-90.,476. if seated else 510.,hand.x,hand.y))
    mat.set_shader_parameter("gesture",Vector4(offer,travel,2.22 if seated else unit,0.))
func raw(file:String,w:int,h:int)->ImageTexture:
    var b:=FileAccess.get_file_as_bytes(file)
    assert(b.size()==w*h*4)
    return ImageTexture.create_from_image(Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,b))
func _initialize():
    var args:=OS.get_cmdline_user_args()
    path="res://pier.raw"
    preview=args.size()>1 and args[1]=="preview"
    root.content_scale_size=Vector2i(1024,600)
    root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
    root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_KEEP
    Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
    print("District / GPU ",RenderingServer.get_video_adapter_name()," ",RenderingServer.get_video_adapter_api_version())
    var screen:=TextureRect.new()
    screen.size=Vector2(1024,600)
    screen.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    tex=raw(path,1024,600)
    screen.texture=tex
    mat=ShaderMaterial.new()
    mat.shader=Shader.new()
    mat.shader.code=FileAccess.get_file_as_string("res://rain.gdshader")
    mat.set_shader_parameter("sky",raw("res://district.raw",1024,440))
    var plumage:=Image.load_from_file("res://rook.png")
    plumage.generate_mipmaps()
    mat.set_shader_parameter("raven",ImageTexture.create_from_image(plumage))
    mat.set_shader_parameter("boat",raw("res://boat.raw",242,72))
    mat.set_shader_parameter("saloon",ImageTexture.create_from_image(Image.load_from_file("res://booth.png")))
    panel=args[0]+"/panel.rgba" if args.size()>0 else "res://panel.rgba"
    mat.set_shader_parameter("garden",raw("res://garden.raw",512,300))
    mat.set_shader_parameter("moth",raw("res://moth.raw",384,48))
    mat.set_shader_parameter("cook",raw("res://cook.raw",1760,232))
    mat.set_shader_parameter("world",ImageTexture.create_from_image(Image.load_from_file("res://world.png")))
    var skin:=Image.load_from_file("res://actors.png")
    skin.generate_mipmaps()
    mat.set_shader_parameter("actors",ImageTexture.create_from_image(skin))
    mat.set_shader_parameter("storm",ImageTexture.create_from_image(Image.load_from_file("res://storm.png")))
    var traveller_art:=Image.load_from_file("res://traveller.png")
    traveller_art.generate_mipmaps()
    mat.set_shader_parameter("kit",ImageTexture.create_from_image(traveller_art))
    screen.material=mat
    root.add_child(screen)

    if preview:check_timing()
    if preview:RenderingServer.frame_post_draw.connect(capture)
func sample_time(index:int)->float:
    var probes:=[17.0, 27.0, 48.0, 55.0, 56.0, 57.0, 58.0, 59.0, 60.0, 61.0, 62.0, 63.0, 80.0, 90.0, 99.0, 120.0, 130.0, 17.0, 27.0, 17.0, 80.0, 6.0, 155.0, 158.0, 167.0, 176.0, 184.0, 191.0, 194.0, 203.0, 212.0, 220.0, 227.0, 230.0, 239.0, 248.0, 256.0, 263.0, 266.0, 275.0, 284.0, 292.0, 299.0, 306.0, 311.0, 320.0, 330.0, 225.5, 226.45, 228.3, 231.9, 234.69, 236.5, 238.95, 239.35, 240.8, 242.9, 244.7, 250.6, 253.2, 261.5, 262.45, 264.3, 267.9, 270.69, 272.5, 274.95, 275.35, 276.8, 278.9, 280.7, 286.6, 289.2]
    if index<73:return probes[index]
    return 72.+(index-73)/12.
func _process(delta):
    t+=delta
    var clock:=t+224.8
    if preview:
        clock=sample_time(step)
    var chapter:=fmod(clock,296.)
    if preview or t>=next:
        var source:=panel
        if preview:
            source="res://panel.rgba" if step<17 or step>=21 else "res://offline.rgba" if step<19 else "res://missing.rgba"
            if (step>=42 and step<47):source="res://outage.rgba"
        var strip:=Image.create(1024,600,false,Image.FORMAT_RGBA8)
        strip.fill(Color("111926"))
        var valid:=false
        var down:=false
        if FileAccess.file_exists(source):
            var age:=Time.get_unix_time_from_system()-FileAccess.get_modified_time(source)
            if preview:age=0.0
            if age>=-1. and age<4.:
                var file:=FileAccess.open(source,FileAccess.READ)
                if file and file.get_length()==2457600:
                    file.seek(0)
                    var data:=file.get_buffer(600*4096)
                    if data.size()==2457600:
                        strip=Image.create_from_data(1024,600,false,Image.FORMAT_RGBA8,data)
                        mat.set_shader_parameter("mood",float(data[1]) if data[1]<=3 and data[2]<=15 else 0.)
                        mat.set_shader_parameter("lift",float(data[2]) if data[1]<=3 and data[2]<=15 else 0.)
                        valid=true
                        down=marked_down(data)
        observe(down,t)
        if preview and ((step>=42 and step<47)):
            assert(down)
        if preview and step<42:assert(not down)
        if not valid:
            mat.set_shader_parameter("mood",3.)
            mat.set_shader_parameter("lift",0.)
        mat.set_shader_parameter("valid_board",float(int(valid)))
        if not signboard:
            signboard=ImageTexture.create_from_image(strip)
            mat.set_shader_parameter("signboard",signboard)
        else:signboard.update(strip)
    if preview or t>=next:
        var hour:=fmod(Time.get_unix_time_from_system()/3600.+10.,24.)
        if preview:hour=5.75
        var sunrise:=smoothstep(4.,5.45,hour)*(1.-smoothstep(5.6,8.1,hour))
        mat.set_shader_parameter("dawn",sunrise)
        var night:=maxf(1.-smoothstep(4.5,7.,hour),smoothstep(17.,20.,hour))
        mat.set_shader_parameter("dusk",night*.3)
        next=t+0.125

    if not preview:
        step=int(t*12.)
        if Engine.get_process_frames()%150==0:print('Exchange frames=',Engine.get_process_frames(),' fps=',Engine.get_frames_per_second())
    var since:=t-storm_start
    var shade:=1.0
    if preview:
        if (step>=42 and step<47):chapter=clock
    elif since>=-0.8 and since<until+.8:
        if since<0.:shade=smoothstep(0.,.8,-since)
        elif since<until:
            chapter=296.+since
            shade=smoothstep(0.,.8,until-since)
        else:shade=smoothstep(0.,.8,since-until)
    mat.set_shader_parameter("shade",shade)
    mat.set_shader_parameter("view",chapter)
    if chapter>=224. and chapter<296.:rig(fmod(chapter-224.,36.),chapter>=260.)
    if chapter<108.:traveller(chapter)
    var scene:=chapter
    var phase:=fmod(scene,12.)
    var breath:=int(round(.84*sin(clock*2.34)+.15*sin(clock*3.71)))
    var closed:=(phase>2.38 and phase<2.55) or (phase>7.12 and phase<7.26) or (phase>7.44 and phase<7.56)
    var tailphase:=fmod(scene+1.2,7.3)
    var flick:=int(round(2.*sin(PI*tailphase/.5))) if tailphase<.5 else 0
    var attentive:=fmod(scene,22.)<7. if scene>=108. else phase>=7. if scene>=72. else fmod(clock,20.74)<5.5
    mat.set_shader_parameter("pose",float(18*int(attentive)+9*int(closed)+(breath+1)*3+flick))
    mat.set_shader_parameter("clock",clock)
    return false
func capture():
    if step>=0 and step<313:
        root.get_texture().get_image().save_png("res://frame%03d.png"%step)
    step+=1
    if step>=313:quit()
