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
            if frame<900:
                assert(absf(hip.distance_to(knee)-66.)<.002)
                assert(absf(shoe.distance_to(knee)-66.)<.002)
            assert(hip.distance_to(knee)<66.1 and knee.distance_to(shoe)<67.)
    print("1980 traveller poses checked")
    print("2160 poses, maximum hip to ankle ",peak,", planted drift ",slide)
    quit(0 if peak<130.01 and slide<.01 else 1)

func _process(_delta):
    return true
