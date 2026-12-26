extends "res://display.gd"

func check_grips():
    assert(hands.size()==2)
    for idx in range(2):
        var i:=idx*10
        var shoulder:=Vector2(joint[i].x,joint[i].y)
        var elbow:=Vector2(joint[i+1].x,joint[i+1].y)
        var wrist:=Vector2(hands[idx].x,hands[idx].y)
        assert(absf(shoulder.distance_to(elbow)-48.)<.002)
        assert(absf(elbow.distance_to(wrist)-37.)<.002)

func _initialize():
    mat=ShaderMaterial.new()
    var closed:=curl(0.,0.,.68)
    var opening:=curl(0.,.44,.68)
    var loose:=curl(0.,1.,.68)
    assert(closed.x-opening.x>.25 and absf(closed.w-opening.w)<.001)
    assert(opening.w-loose.w>.45)
    var previous:=closed
    for i in range(61):
        var shape:=curl(i/30.,arch(i/30.,0.,.8,1.,2.),.68)
        for j in range(4):
            assert(shape[j]>=.039 and shape[j]<=.971)
            assert(absf(shape[j]-previous[j])<.12)
        previous=shape
    print("PASS finger lead, range and continuity")
    var peak:=0.
    var slide:=0.
    for elderly in [false,true]:
        var last:=[Vector2.ZERO,Vector2.ZERO]
        for frame in range(1080):
            rig(frame/30.,elderly)
            check_grips()
            assert(joint.size()==12)
            for i in [2,5]:
                var hip:=Vector2(joint[i].x,joint[i].y)
                var knee:=Vector2(joint[i+1].x,joint[i+1].y)
                var shoe:=Vector2(joint[i+2].x,joint[i+2].y)
                var idx:=int(i==5)
                assert(absf(hip.distance_to(knee)-66.)<.002)
                assert(absf(shoe.distance_to(knee)-66.)<.002)
                peak=maxf(peak,hip.distance_to(shoe))
                if shoe.y==517. and last[idx].y==517.:
                    slide=maxf(slide,absf(shoe.x-last[idx].x))
                last[idx]=shoe
    for frame in range(1980):
        traveller(42.+frame/30.)
        check_grips()
        for i in [2,5]:
            var hip:=Vector2(joint[i].x,joint[i].y)
            var knee:=Vector2(joint[i+1].x,joint[i+1].y)
            var shoe:=Vector2(joint[i+2].x,joint[i+2].y)
            assert(absf(hip.distance_to(knee)-66.)<.002)
            assert(absf(shoe.distance_to(knee)-66.)<.002)
            if frame>=900:
                assert(shoe==Vector2(84. if i==2 else 55.,70.))
                assert(knee.x>60. and knee.y<10.)
    print("1980 traveller poses checked")
    print("2160 poses, maximum hip to ankle ",peak,", planted drift ",slide)
    quit(0 if peak<130.01 and slide<.01 else 1)

func _process(_delta):
    return true
