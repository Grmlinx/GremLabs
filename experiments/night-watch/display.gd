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
func leg(hip:Vector2,ankle:Vector2):
    var knee:=bend(hip,ankle,66.,1.)
    limb(4,hip,knee,Vector2(1383,536) if old else Vector2(1389,80),Vector2(1374,815) if old else Vector2(1382,364))
    limb(5,knee,ankle,Vector2(1644,528) if old else Vector2(1643,66),Vector2(1627,783) if old else Vector2(1633,341))
    var shin:=clipbox[clipbox.size()-1]
    shin.w=792. if old else 352.
    clipbox[clipbox.size()-1]=shin
    var lifted:=smoothstep(0.,14.,517.-ankle.y)
    bone(5,ankle,Vector2(1627,783) if old else Vector2(1633,341),lifted*.18,.215 if old else .23)
    var shoe:=clipbox[clipbox.size()-1]
    shoe.y=745. if old else 305.
    clipbox[clipbox.size()-1]=shoe
func arm(shoulder:Vector2,palm:Vector2):
    var elbow:=bend(shoulder,palm,49.,-1.)
    limb(2,shoulder,elbow,Vector2(844,570) if old else Vector2(846,117),Vector2(838,798) if old else Vector2(823,343))
    limb(3,elbow,palm,Vector2(1108,533) if old else Vector2(1106,92),Vector2(1145,783) if old else Vector2(1145,349))
func rig(u:float,archive:bool):
    old=archive
    joint.clear()
    clipbox.clear()
    pivots.clear()
    var goal:=445. if old else 560.
    var step_time:=.68 if old else .49
    var length:=36. if old else 46.
    var forward:=clampf((u-.7)/step_time,0.,8.)
    var back:=clampf((u-26.)/(step_time*1.28),0.,2.)
    var walk:=forward-back
    var x:=goal+(walk-8.)*length
    var stride:=sin(walk*PI)
    var moving:=smoothstep(0.,.65,forward)*(1.-smoothstep(7.25,8.,forward))+smoothstep(0.,.4,back)*(1.-smoothstep(1.55,2.,back))
    var kneel:=arch(u,10.6,13.1,19.8,22.2)
    var reach:=arch(u,6.4,7.8,9.2,10.45)+arch(u,22.6,24.,25.,25.9)
    var bow:=arch(u,13.6,14.35,16.4,17.6)
    var baseline:=530.
    var feet:=[Vector2.ZERO,Vector2.ZERO]
    for j in range(2):
        var h:=fmod(walk+float(j),2.)
        var frac:=clampf(h,0.,1.)
        var dx:=.5-h+2.*smoothstep(0.,1.,frac)-1.
        feet[j]=Vector2(x+length*dx,baseline-13.-17.*sin(PI*frac))
    var hip:=Vector2(x-13.*kneel,baseline-141.+49.*kneel-3.8*stride*stride+1.3*sin(u*2.4))
    var tilt:=.04+.07*moving+.42*kneel+.085*bow-.11*reach+(.075 if old else 0.)+.017*sin(u*2.4)
    var shoulder:=hip+Vector2(-8.,-54.).rotated(tilt)
    var neck:=hip+Vector2(1.,-72.).rotated(tilt)
    var swing:=cos(PI*walk)*moving
    var far_hand:=shoulder+Vector2(39.+29.*swing+24.*kneel,58.-10.*swing-20.*kneel)
    var palm:=shoulder+Vector2(61.-10.*moving-19.*swing+18.*kneel+7.*reach,36.+14.*moving-67.*reach+9.*bow+2.*sin(2.4*u))
    # Arm swing is limited by arm span, even on the last stride.
    palm=shoulder+(palm-shoulder).limit_length(96.)
    far_hand=shoulder+(far_hand-shoulder).limit_length(96.)
    arm(shoulder+Vector2(12.,0.),far_hand)
    leg(hip+Vector2(5.,0.),feet[1])
    leg(hip-Vector2(3.,0.),feet[0])
    bone(1,hip,Vector2(536,704) if old else Vector2(538,259),tilt,.29 if old else .30)
    var nod:=.06+.16*kneel+.18*bow-.18*reach+.036*sin(u*2.)+.04*stride
    bone(0,neck,Vector2(194,737) if old else Vector2(211,332),nod,.233 if old else .225)
    arm(shoulder,palm)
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
    var offer:=arch(fmod(u,12.),3.,5.8,7.4,9.6) if seated else 0.
    var hip:=Vector2(0.,-141.-3.*h*h)
    if seated:
        hip=Vector2(0.,0.)
        tilt+=offer*.16
    var neck:=hip+Vector2(-1.,-73.).rotated(tilt)
    var shoulder:=hip+Vector2(-10.,-50.).rotated(tilt)
    var hand:=shoulder+Vector2(70.+15.*offer,14.+14.*offer+sin(2.4*u)*2.)
    var other:=shoulder+Vector2(33.+38.*cos(steps*PI),55.)
    if not seated:hand+=Vector2(5.*sin(u*3.),11.+5.*cos(steps*PI))
    else:other=shoulder+Vector2(76.,45.)
    joint.clear()
    clipbox.clear()
    pivots.clear()
    wander_arm(shoulder+Vector2(12.,0.),other)
    for j in [1,0]:
        var frac:=fmod(steps+float(j),2.)
        var dx:=40.*(-.5-frac+2.*smoothstep(0.,1.,frac))
        var foot:=Vector2(dx,-13.-16.*sin(PI*minf(frac,1.)))
        var start:=hip+Vector2(6.*float(j)-3.,0.)
        var knee:=bend(start,foot,66.,1.)
        if seated:
            knee=start+Vector2(63.,-14.+j*9.)
            foot=knee+Vector2(8.,66.)
        limb(4,start,knee,Vector2(1368.,119.),Vector2(1353.,475.))
        limb(5,knee,foot,Vector2(1624.,85.),Vector2(1606.,408.))
        bone(5,foot,Vector2(1606.,408.),0.,.145)
    bone(1,hip,Vector2(566.,304.),tilt,.252)
    bone(0,neck,Vector2(173.,371.),.045+.19*offer+.044*sin(u*1.3)+.032*h,.25)
    wander_arm(shoulder,hand)
    var rects:=[Vector4(14,82,352,420),Vector4(355,0,708,550),Vector4(738,38,948,438),Vector4(1030,41,1223,522),Vector4(1264,37,1474,511),Vector4(1537,40,1774,424),Vector4(1537,368,1774,515)]
    for i in range(12):
        clipbox[i]=rects[[2,3,4,5,6,4,5,6,1,0,2,3][i]]
    mat.set_shader_parameter("joints",joint)
    mat.set_shader_parameter("pivots",pivots)
    mat.set_shader_parameter("boxes",clipbox)
    mat.set_shader_parameter("person",Vector4(128. if seated else travel-90.,566. if seated else 510.,hand.x,hand.y))
    mat.set_shader_parameter("gesture",Vector4(offer,travel,unit,0.))
func wander_arm(start:Vector2,end:Vector2):
    var elbow:=bend(start,end,48.,-1.)
    limb(2,start,elbow,Vector2(844.,129.),Vector2(820.,379.))
    limb(3,elbow,end,Vector2(1094.,110.),Vector2(1137.,432.))

func raw(file:String,w:int,h:int)->ImageTexture:
    var b:=FileAccess.get_file_as_bytes(file)
    assert(b.size()==w*h*4)
    return ImageTexture.create_from_image(Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,b))
func _initialize():
    var args:=OS.get_cmdline_user_args()
    path="res://pier.raw"
    preview=args[1]=="preview"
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
    mat.set_shader_parameter("saloon",raw("res://saloon.raw",512,300))
    panel=args[0]+"/panel.rgba"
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
func _process(delta):
    t+=delta
    var clock:=t+224.8
    if preview:
        clock=[17.0, 27.0, 48.0, 55.0, 56.0, 57.0, 58.0, 59.0, 60.0, 61.0, 62.0, 63.0, 80.0, 90.0, 99.0, 120.0, 130.0, 17.0, 27.0, 17.0, 80.0, 6.0, 155.0, 158.0, 167.0, 176.0, 184.0, 191.0, 194.0, 203.0, 212.0, 220.0, 227.0, 230.0, 239.0, 248.0, 256.0, 263.0, 266.0, 275.0, 284.0, 292.0, 299.0, 306.0, 311.0, 320.0, 330.0, 225.5, 226.45, 228.3, 231.9, 234.69, 236.5, 238.95, 239.35, 240.8, 242.9, 244.7, 250.6, 253.2, 261.5, 262.45, 264.3, 267.9, 270.69, 272.5, 274.95, 275.35, 276.8, 278.9, 280.7, 286.6, 289.2, 53.0, 53.083333333333336, 53.166666666666664, 53.25, 53.333333333333336, 53.416666666666664, 53.5, 53.583333333333336, 53.666666666666664, 53.75, 53.833333333333336, 53.916666666666664, 54.0, 54.083333333333336, 54.166666666666664, 54.25, 54.333333333333336, 54.416666666666664, 54.5, 54.583333333333336, 54.666666666666664, 54.75, 54.833333333333336, 54.916666666666664, 55.0, 55.083333333333336, 55.166666666666664, 55.25, 55.333333333333336, 55.416666666666664, 55.5, 55.583333333333336, 55.666666666666664, 55.75, 55.833333333333336, 55.916666666666664, 75.0, 75.08333333333333, 75.16666666666667, 75.25, 75.33333333333333, 75.41666666666667, 75.5, 75.58333333333333, 75.66666666666667, 75.75, 75.83333333333333, 75.91666666666667, 76.0, 76.08333333333333, 76.16666666666667, 76.25, 76.33333333333333, 76.41666666666667, 76.5, 76.58333333333333, 76.66666666666667, 76.75, 76.83333333333333, 76.91666666666667, 77.0, 77.08333333333333, 77.16666666666667, 77.25, 77.33333333333333, 77.41666666666667, 77.5, 77.58333333333333, 77.66666666666667, 77.75, 77.83333333333333, 77.91666666666667, 225.0, 225.08333333333334, 225.16666666666666, 225.25, 225.33333333333334, 225.41666666666666, 225.5, 225.58333333333334, 225.66666666666666, 225.75, 225.83333333333334, 225.91666666666666, 226.0, 226.08333333333334, 226.16666666666666, 226.25, 226.33333333333334, 226.41666666666666, 226.5, 226.58333333333334, 226.66666666666666, 226.75, 226.83333333333334, 226.91666666666666, 227.0, 227.08333333333334, 227.16666666666666, 227.25, 227.33333333333334, 227.41666666666666, 227.5, 227.58333333333334, 227.66666666666666, 227.75, 227.83333333333334, 227.91666666666666, 234.0, 234.08333333333334, 234.16666666666666, 234.25, 234.33333333333334, 234.41666666666666, 234.5, 234.58333333333334, 234.66666666666666, 234.75, 234.83333333333334, 234.91666666666666, 235.0, 235.08333333333334, 235.16666666666666, 235.25, 235.33333333333334, 235.41666666666666, 235.5, 235.58333333333334, 235.66666666666666, 235.75, 235.83333333333334, 235.91666666666666, 236.0, 236.08333333333334, 236.16666666666666, 236.25, 236.33333333333334, 236.41666666666666, 236.5, 236.58333333333334, 236.66666666666666, 236.75, 236.83333333333334, 236.91666666666666, 237.0, 237.08333333333334, 237.16666666666666, 237.25, 237.33333333333334, 237.41666666666666, 237.5, 237.58333333333334, 237.66666666666666, 237.75, 237.83333333333334, 237.91666666666666, 238.0, 238.08333333333334, 238.16666666666666, 238.25, 238.33333333333334, 238.41666666666666, 238.5, 238.58333333333334, 238.66666666666666, 238.75, 238.83333333333334, 238.91666666666666, 239.0, 239.08333333333334, 239.16666666666666, 239.25, 239.33333333333334, 239.41666666666666, 239.5, 239.58333333333334, 239.66666666666666, 239.75, 239.83333333333334, 239.91666666666666, 274.0, 274.0833333333333, 274.1666666666667, 274.25, 274.3333333333333, 274.4166666666667, 274.5, 274.5833333333333, 274.6666666666667, 274.75, 274.8333333333333, 274.9166666666667, 275.0, 275.0833333333333, 275.1666666666667, 275.25, 275.3333333333333, 275.4166666666667, 275.5, 275.5833333333333, 275.6666666666667, 275.75, 275.8333333333333, 275.9166666666667, 276.0, 276.0833333333333, 276.1666666666667, 276.25, 276.3333333333333, 276.4166666666667, 276.5, 276.5833333333333, 276.6666666666667, 276.75, 276.8333333333333, 276.9166666666667, 277.0, 277.0833333333333, 277.1666666666667, 277.25, 277.3333333333333, 277.4166666666667, 277.5, 277.5833333333333, 277.6666666666667, 277.75, 277.8333333333333, 277.9166666666667, 278.0, 278.0833333333333, 278.1666666666667, 278.25, 278.3333333333333, 278.4166666666667, 278.5, 278.5833333333333, 278.6666666666667, 278.75, 278.8333333333333, 278.9166666666667][mini(step,312)]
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
