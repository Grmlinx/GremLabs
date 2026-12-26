shader_type canvas_item;
render_mode unshaded;
uniform sampler2D sky : source_color,filter_nearest,repeat_disable;
uniform sampler2D raven : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D kit : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D boat : source_color,filter_nearest,repeat_disable;
uniform sampler2D saloon : source_color,filter_linear,repeat_disable;
uniform sampler2D signboard : source_color,filter_nearest,repeat_disable;
uniform sampler2D artist : source_color,filter_linear,repeat_disable;
uniform sampler2D garden : source_color,filter_linear,repeat_disable;
uniform sampler2D moth : source_color,filter_linear,repeat_disable;
uniform sampler2D cook : source_color,filter_linear,repeat_disable;
uniform sampler2D dog : source_color,filter_linear,repeat_disable;
uniform sampler2D world : source_color,filter_linear,repeat_disable;
uniform sampler2D actors : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D storm : source_color,filter_linear,repeat_disable;
uniform float shade;
uniform vec4 joints[12];
uniform vec4 curl;
uniform vec4 hands[2];
uniform vec4 boxes[12];
uniform vec2 pivots[12];
uniform vec4 person;
uniform vec4 steps;
uniform vec4 gesture;
uniform float view;
uniform float valid_board;
uniform float clock;
uniform float dusk;
uniform float dawn;
uniform float pose;
uniform float mood;
uniform float lift;
const vec3 cyan=vec3(.31,.89,1.);
const vec3 pink=vec3(1.,.23,.51);
const vec3 amber=vec3(1.,.57,.23);
float hash(vec2 p){
    vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
    v+=dot(v,v.yzx+33.33);
    return fract((v.x+v.y)*v.z);
}
float lantern(vec2 p,vec2 at,float r){
    vec2 v=(p-at)/r;
    return 1./(1.+dot(v,v)*3.);
}
float rain(vec2 p,float time,float spacing,float speed){
    float x=p.x-p.y*.16+time*3.;
    float col=floor(x/spacing);
    float u=hash(vec2(col,spacing));
    float h=80.+u*95.;
    float y=mod(p.y+u*900.-time*(speed+u*80.),h);
    return (abs(mod(x,spacing)-spacing*u)<.66 && y<4.+u*11.)?(1.-y/15.):0.;
}
vec3 rail(vec3 c,vec2 p,float t){
    float x=p.x-1080.+floor(mod(t*94.+310.,1950.));
    float y=p.y-276.;
    if(x>=0. && x<414. && y>=0. && y<24.){
        float a=mod(x,83.);
        float i=floor(x/83.);
        if(a<81. && x+y*.8>13. && x+y*.1<413.){
            c=vec3(.075,.086,.21);
            if(y<3.)c=vec3(.42,.47,.68);
            if(y==2.)c=cyan;
            if(y>=16. && y<19.)c=pink;
            if(y>=20.)c=vec3(.06,.05,.13);
            if(y==21.)c=vec3(.29,.21,.4);
            if(y>=5. && y<=12. && a>4. && a<76. && mod(a,12.)<9.){
                c=mod(floor(a/12.)+i,4.)==0.?cyan:vec3(1.,.74,.48);
                if(y>9.)c*=.59;
            }
            if(a>=65. && a<74. && y>4. && y<20.)c*=.5;
            if(x<9. && y>13. && y<17.)c=vec3(1.);
        }
    }
    c+=cyan*lantern(vec2(x,y),vec2(6.,16.),16.)*.72;
    c+=pink*lantern(vec2(x,y),vec2(410.,16.),10.);
    return c;
}
vec2 flight(float phase){
    float act=mod(phase,22.);
    float second=step(22.,phase);
    float settle=smoothstep(5.8,9.,act)*(1.-smoothstep(12.,16.,act));
    vec2 path=vec2(572.+94.*cos(act*.2856)+17.*sin(act*1.714),318.+36.*sin(act*.5712)+8.*sin(act*2.856));
    path+=vec2(42.,-46.)*second*pow(sin(act*.1428),2.);
    // The moth tests the air above the bill before committing to a blossom.
    float near_beak=smoothstep(1.,3.8,act)*(1.-smoothstep(4.4,6.8,act));
    path=mix(path,vec2(543.+5.*sin(act*5.),303.+7.*cos(act*4.)-second*18.),near_beak);
    return mix(path,mix(vec2(676.,390.),vec2(742.,446.),second),settle);
}
vec3 skyline(vec3 c,vec2 p,float u,float card){
    vec3 brass=vec3(.91,.63,.39);
    vec3 ice=vec3(.50,.83,1.);
    // The roving points are air taxis, paired position lights with a warm engine trail.
    if(card==3. || card==0.){
        for(int j=0;j<3;j++){
            float a=float(j);
            float x=mod(u*(17.+a*9.)+237.*a+114.,1010.)-50.;
            vec2 d=p-vec2(x,137.+a*36.+sin(x*.012+a)*9.);
            if(card==0.)d.y+=32.;
            if((card==3. && p.x<656. && (p.x>178. || p.y<78.)) || (card==0. && p.x>46. && p.x<292. && c.b>c.r*1.22 && c.b>.28)){
                c+=ice*.63*lantern(d,vec2(0.),5.);
                c+=amber*.62*lantern(d,vec2(-9.,0.),4.);
                if(abs(d.y)<1.7 && abs(d.x+4.)<6.)c=vec3(.21,.25,.45);
                if(abs(d.y)<.9 && abs(d.x)<2.)c=vec3(.93,1.,1.);
                if(abs(d.y)<.8 && d.x< -9.)c+=pink*.8*exp((d.x+9.)*.12);
            }
        }
    }
    if(card==3.){
        float y=289.+p.x*.119;
        // A bank of new canal apartments behind the open rail deck.
        if(p.x>=190. && p.x<386. && p.y<y+2.){
            float id=floor((p.x-190.)/28.);
            float roof=265.+id*3.+hash(vec2(id,15.))*12.;
            float window=mod(p.x-190.,28.);
            float top=roof-3.*step(9.,window)*step(window,20.);
            if(abs(window-14.)<.8 && p.y>top-9. && p.y<top)c=vec3(.22,.26,.43);
            c+=pink*lantern(vec2(window,p.y),vec2(14.,top-8.),2.8)*(.29+.24*sin(id*71.+u));
            if(p.y>=top){
                c=mix(vec3(.12,.18,.36),vec3(.31,.36,.56),hash(vec2(id,3.))*.6);
                if(window<4.)c*=.75;
                if(p.y<top+1.3)c+=vec3(.17,.10,.16);
                c+=vec3(.08,.11,.17)*smoothstep(roof,roof+35.,p.y);
                if(mod(window,7.)<1.)c*=.82;
                vec2 a=floor(vec2(p.x/7.,(p.y-roof)/8.));
                float n=hash(a);
                if(mod(p.x,7.)<3. && mod(p.y-roof,8.)<4. && p.y>roof+5. && n>.49)c+=mix(ice,brass,step(.78,n))*(.28+.16*sin(u*.7+n*43.));
                c+=vec3(.08,.10,.18)*exp(-abs(p.y-307.)*.041);
                if(mod(window,7.)<3. && n>.79 && p.y>roof+6.)c+=pink*.16;
                if(window<1.5)c+=ice*.17;
            }
        }
        if(p.x<574.){
            float opacity=(1.-smoothstep(374.,522.,p.x))*(1.-(1.-smoothstep(4.,8.,abs(p.x-393.)))*smoothstep(328.,335.,p.y));
            float height=p.y-y;
            if(abs(height)<4.)c=mix(c,height< -1.?vec3(.42,.46,.66):vec3(.12,.14,.29),opacity);
            float front=640.-mod(u*72.+86.,1296.);
            float k=p.x-front;
            float h=height+25.;
            vec3 train=c;
            if(k>=0. && k<332. && h>=0. && h<24. && k+h*.55>9. && mod(k,83.)<81.){
                float pane=mod(k,83.);
                train=vec3(.10,.13,.24);
                if(h<2.)train=vec3(.56,.63,.78);
                if(h>=16. && h<18.)train=vec3(.95,.36,.53);
                if(pane>6. && pane<76. && mod(pane,11.)<7. && h>5. && h<14.)train=mix(brass,ice,step(.65,hash(vec2(floor(k/11.),2.))))*(h<11.?1.:.74);
                if(k<8. && h>12. && h<17.)train=vec3(1.);
            }
            if(k>0. && k<332. && h>0. && h<24.){
                if(h>19. && h<20.5)train+=vec3(.22,.18,.28);
                if(h>4. && h<16.)train+=brass*.08;
                if(h<3.)train+=ice*.21;
            }
            c=mix(c,train,opacity);
            c+=ice*lantern(vec2(k,h),vec2(5.,14.),20.)*opacity;
            c+=pink*.64*lantern(vec2(k,h),vec2(328.,14.),15.)*opacity;
            if(p.y>413. && p.y<455. && p.x<318.)c+=amber*.18*exp(-abs(k+9.*sin(p.y*3.))*.035)*hash(floor(p/vec2(13.,2.)));
        }
    }else if(card==1.){
        // Reader crossing the upper gallery. The balustrade stays in front.
        float stroll=mod(u,18.);
        float k=stroll<9.?stroll:18.-stroll;
        float dir=stroll<9.?1.:-1.;
        vec2 z=p-vec2(341.+k*38.,299.);
        z.x*=dir;
        float gait=k*10.;
        float bob=1.35*abs(sin(gait));
        z.y+=bob;
        if(p.y<274.){
            float silhouette=min(length(z-vec2(0.,-56.))-6.,length((z-vec2(-2.,-33.))*vec2(1.,.44))-9.);
            vec2 arm=z-vec2(0.,-42.);
            silhouette=min(silhouette,length(arm-clamp(dot(arm,vec2(14.,6.))/232.,0.,1.)*vec2(14.,6.))-2.);
            c=mix(c,vec3(.12,.083,.22),(1.-smoothstep(-.3,1.,silhouette))*smoothstep(0.,.4,k)*(1.-smoothstep(8.6,9.,k)));
            vec2 wick=z-vec2(14.+sin(gait)*1.7,-30.);
            float fade=smoothstep(0.,.65,k)*(1.-smoothstep(8.35,9.,k)); c+=amber*lantern(wick,vec2(0.),11.)*.85*fade;
            if(abs(wick.x)<2.5 && abs(wick.y)<3.)c=mix(c,vec3(1.,.93,.64),fade);
        }
    }else if(card==0.){
        // A real luminous trace and a moving workbench diagnostic scan.
        vec2 scope=p-vec2(563.,351.);
        if(abs(scope.x)<7. && abs(scope.y)<6.){
            float v=scope.y+sin(scope.x*.35+u*4.)*(2.+2.*sin(u+scope.x*.15));
            float scan=mod(u*28.-scope.x+27.,54.);
            c=vec3(.04,.13,.21)+cyan*(.17+exp(-abs(v)*.79))*(1.-scan/64.);
        }
        for(int j=0;j<12;j++){
            float n=float(j);
            float a=.45*u+n*.523599;
            vec2 v=p-vec2(872.+53.*cos(a),319.-mod(u*24.+n*15.,188.)+sin(a)*7.);
            c+=cyan*.76*lantern(v,vec2(0.),3.);
        }
        if(p.y>411. && p.y<501.)c+=cyan*.21*lantern((p-vec2(869.,435.+sin(u*2.)*9.))*vec2(.5,1.),vec2(0.),33.);
    }else{
        // Air bubbles rise at three depths. Sweep an escapement around the hub.
        for(int k=0;k<4;k++){
            float x=abs(p.x-512.);
            float side=p.x<512.?0.:1.;
            float n=float(k);
            vec2 v=vec2(x-232.-9.*sin(u*2.+n*7.+p.y*.032),mod(p.y+u*(33.+9.*n)+61.*n+side*22.,248.)-208.);
            float r=2.+n;
            if((p.y>103. && p.y<164.) || (p.y>240. && p.y<341.))c+=ice*(.62*exp(-abs(length(v)-r)*1.54)+.32*lantern(v,vec2(-2.,-2.),2.));
        }
        vec2 hub=p-vec2(512.,80.);
        float a=atan(hub.y,hub.x)+u*.31;
        float r=length(hub);
        if(r>52. && r<75.)c+=brass*pow(abs(cos(a*10.)),13.)*.34;
        for(int j=0;j<2;j++){
            float side=float(j);
            float k=mod(u*22.+side*180.,396.);
            vec2 launch_local=p-vec2(side<.5?k-100.:1124.-k,435.+2.*sin(u*1.7));
            if(abs(p.x-512.)>341. && abs(p.x-512.)<448. && abs(launch_local.x)<31. && abs(launch_local.y)<15.){
                if(abs(launch_local.y)<1. && abs(launch_local.x)<27.)c=vec3(.38,.29,.41);
                if(launch_local.y>8. && abs(launch_local.x)<20.)c+=brass*.32*hash(floor(p+u));
                if(launch_local.y>=0. && launch_local.y<7. && abs(launch_local.x)<29.-launch_local.y)c=vec3(.09,.08,.18);
                if(launch_local.y<0. && launch_local.y> -10. && abs(launch_local.x)<15.)c=mod(launch_local.x,6.)<4. && launch_local.y> -8.?brass:vec3(.15,.16,.22);
                c+=cyan*lantern(launch_local,vec2(side<.5?24.:-24.,0.),7.);
            }
        }
    }
    return c;
}





mat2 spin(float a){
    return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
}
vec4 layer(vec2 src,vec4 bounds,float lod){
    vec4 hit=textureLod(raven,(src+.5)/vec2(1536.,1024.),lod);
    hit.a*=step(bounds.x,src.x)*step(bounds.y,src.y)*step(src.x,bounds.z)*step(src.y,bounds.w);
    hit.a=smoothstep(.06,.94,hit.a);
    return hit;
}
vec2 skull(float spring){
    return vec2(18.,-65.+sin(clock*2.86)*1.3+spring);
}
vec2 bill(float yaw,float spring){
    return skull(spring)+spin(-yaw)*vec2(45.,-17.);
}
float load_hop(float t,float flight){
    float push=smoothstep(-.17,-.055,t)*(1.-smoothstep(-.055,.02,t));
    float land=smoothstep(flight-.03,flight+.052,t)*(1.-smoothstep(flight+.052,flight+.24,t));
    return 7.*push+6.*land;
}
vec3 rook(vec3 c,vec2 p,float yaw,float spring,float effort,float gape,vec3 tint){
    if(abs(p.x)<128. && p.y<12. && p.y> -132.){
        vec2 b=spin(.37*effort)*(p-vec2(-4.,-16.))+vec2(-4.,-16.+13.*effort-0.55*spring);
        float breath=sin(clock*2.86);
        vec4 feet=layer(vec2(1153.,934.)+b/.116,vec4(920.,638.,1440.,994.),2.35);
        c=mix(c,feet.rgb*1.22,feet.a);
        vec2 chest=vec2(0.,-39.+breath*.72+spring*.62);
        vec4 body=layer(vec2(1287.,312.)+spin(.12+.024*breath+.09*effort)*(p-chest)/.164,vec4(716.,34.,1528.,497.),2.12);
        c=mix(c,body.rgb*1.06,body.a);
        vec2 pin=vec2(8.,-57.+breath+spring*.72);
        float sweep=.047*sin(clock*2.86+.57)+.54*effort+.12*pow(max(0.,sin(clock*.96)),17.);
        vec4 feathers=layer(vec2(633.,660.)+spin(-sweep)*(p-pin)/.126,vec4(13.,541.,748.,1001.),2.17);
        c=mix(c,feathers.rgb*1.04+cyan*.04,feathers.a);
        vec2 local=spin(yaw)*(p-skull(spring));
        vec2 src=vec2(313.,320.)+local/.138;
        float split=168.+max(0.,src.x-474.)*.15;
        if(src.x>466. && src.y>split){
            src=vec2(466.,168.)+spin(-gape*.22)*(src-vec2(466.,168.));
            if(src.y<168.+max(0.,src.x-474.)*.15)src=vec2(1.);
        }
        vec4 head=layer(src,vec4(73.,24.,669.,504.),2.04);
        vec2 eye=(src-vec2(442.,126.))/vec2(23.,18.);
        float lid=mod(floor(pose/9.),2.);
        if(length(eye)<1. && lid>.5)head.rgb=mix(vec3(.04,.046,.11),vec3(.30,.39,.60),exp(-10.*abs(eye.y-.28+.4*eye.x*eye.x)));
        if(lid<.5)head.rgb+=tint*lantern(src,vec2(442.,126.),29.)*.18;
        head.rgb+=tint*lantern(src,vec2(421.,451.),48.)*(mood==1.?.51+.19*sin(clock*4.):.24);
        c=mix(c,head.rgb*1.06,head.a);
    }
    return c;
}

vec2 hand_uv(vec2 p,int index,vec2 pivot){
    vec4 h=hands[index];
    vec2 v=p-h.xy;
    return pivot+vec2(dot(v,h.zw),dot(v,vec2(-h.w,h.z)));
}
// Two phalanges per digit in hand-local coordinates. Stagger the joints
// and keep the thumb across the grip while the index relaxes.
float joint_distance(vec2 p,vec2 a,vec2 b){
    vec2 v=b-a;
    return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}
vec3 digits(vec3 c,vec2 q,bool leather,bool far_side){
    vec3 ink=vec3(.065,.033,.065);
    vec3 mid=leather?vec3(.28,.147,.115):vec3(.88,.555,.395);
    vec3 rim=leather?vec3(.85,.58,.29):vec3(1.,.83,.64);
    // Draw a single silhouette. A black border around every finger
    // breaks a ten-pixel hand into stripes at native resolution.
    float nearest=100.;
    vec3 fill=mid;
    for(int i=0;i<4;i++){
        float k=float(i);
        float bend=far_side?.32+.08*k+.1*sin(clock*3.-k*.6):curl[i];
        vec2 base=vec2(3.45-2.19*k,5.7-.34*k);
        float ang=.34+.065*(1.-k)-bend*.57+(leather?.33*(1.-bend):0.);
        float span=3.95-.27*abs(k-1.)-.36*max(0.,k-2.);
        vec2 hinge=base+span*vec2(sin(ang),cos(ang));
        float end_angle=ang-bend*1.72;
        vec2 tip=hinge+span*.92*vec2(sin(end_angle),cos(end_angle));
        float d=min(joint_distance(q,base,hinge),joint_distance(q,hinge,tip));
        vec3 col=mix(mid,rim,.62*exp(-length(q-hinge-vec2(.38,-.5))));
        col*=1.-.31*k/3.;
        if(d<nearest){
            nearest=d;
            fill=col*(1.-(leather?.39:.23)*smoothstep(.47,1.16,d));
        }
    }
    float pinch=far_side?.2:curl.y;
    vec2 thumb=vec2(6.7-pinch*2.,5.);
    float dist=min(joint_distance(q,vec2(2.,2.),thumb),joint_distance(q,thumb,thumb+vec2(1.2-4.1*pinch,3.)));
    float edge=min(nearest,dist-.33);
    fill=mix(fill,mid*1.16,1.-smoothstep(.95,1.55,dist));
    if(far_side)fill*=.68;
    else if(leather)fill+=vec3(.11,.21,.25)*smoothstep(1.,6.,q.x);
    return mix(c,mix(fill,ink,smoothstep(.9,1.48,edge)),1.-smoothstep(1.28,1.72,edge));
}
vec3 coat(vec3 c,vec2 p,bool cabin){
    float z=gesture.z;
    vec2 point=(p-person.xy)/z;
    bool reflected=point.y>0. && !cabin;
    if(reflected){point.y*=-1.3;point.x+=sin(p.y*3.+clock)*4.;}
    if(abs(point.x)<155.){
        for(int i=0;i<12;i++){
            vec4 r=joints[i];
            vec2 v=point-r.xy;
            vec2 src=pivots[i]+vec2(dot(v,r.zw),dot(v,vec2(-r.w,r.z)));
            vec4 clip=boxes[i];
            if(i==1 || i==11){
                vec2 uv=hand_uv(point,i==1?0:1,vec2(1117.,359.));
                if(uv.x>1077. && uv.x<1223. && uv.y>352. && uv.y<411.){
                    vec4 glove=textureLod(kit,uv/vec2(1774.,887.),cabin?1.3:2.65);
                    c=mix(c,glove.rgb*(i==1?.82:1.18),glove.a*(reflected?.14:1.));
                }
                vec2 q=(uv-vec2(1117.,359.))*.117;
                if(abs(q.x)<12. && q.y>1. && q.y<16.)c=mix(c,digits(c,q,true,i==1),reflected?.14:1.);
                clip.w=369.;
            }
            if(src.x>clip.x && src.y>clip.y && src.x<clip.z && src.y<clip.w){
                vec4 texel=textureLod(kit,src/vec2(1774.,887.),cabin?.95:2.5);
                if(cabin && i==8){
                    // Fold the hem at the hip. Leave the pack on the quay.
                    float back=489.-13.*smoothstep(103.,212.,src.y)+max(0.,src.y-206.)*.21;
                    texel.a*=smoothstep(back,back+3.,src.x);
                    if(src.x<back || point.y>13.-max(0.,-point.x-7.)*.42)texel.a=0.;
                }
                vec3 col=texel.rgb*(i<5?.8:1.14)+cyan*.14*lantern(point,person.zw-vec2(0.,33.),62.);
                if(!cabin)col+=amber*.19*lantern(p,vec2(772.,394.),105.);
                c=mix(c,col,texel.a*(reflected?.19:1.));
            }
        }
        if(cabin)return c;
        vec2 compass=person.zw+vec2(7.,-30.+2.8*sin(clock*2.2));
        vec2 v=point-compass;
        float a=sin(clock*1.57);
        float rad=length(v);
        float ring=length(vec2(v.x,v.y*3.2+v.x*a));
        vec3 shine=cyan*(.5*lantern(v,vec2(0.),28.)+exp(-abs(rad-15.)*1.2)+.9*exp(-abs(ring-22.)*.8));
        if(abs(v.x)+abs(v.y)*.47<6. || abs(v.x)*.43+abs(v.y)<4.)shine+=vec3(1.,.95,.71);
        // Brass gimbal with engraved divisions and a counter-rotating needle.
        if(rad<18. && rad>14.){
            float phase=atan(v.y,v.x)*24.+clock*1.5;
            vec3 metal=mix(vec3(.32,.135,.055),vec3(1.,.77,.4),.5+.48*cos(phase*.125));
            if(rad<16. && cos(phase)>.48)metal*=.24;
            c=mix(c,metal,reflected?.1:.94);
        }
        if(abs(length(spin(.63*a)*v*vec2(1.,2.4))-17.)<.8)c+=amber*.68;
        shine*=.65;
        c+=shine*(reflected?.14:1.);
    }
    return c;
}
vec4 porcelain(vec2 xy,vec4 box,float lod){
    vec4 sample_a=textureLod(kit,xy/vec2(1774.,887.),lod);
    if(xy.x<box.x || xy.y<box.y || xy.x>box.z || xy.y>box.w)sample_a.a=0.;
    return sample_a;
}
vec3 hound(vec3 c,vec2 p,bool cabin){
    vec2 origin=cabin?vec2(811.,514.):vec2(person.x-101.,511.);
    float z=cabin?1.32:.65;
    vec3 path_color=c;
    bool wet=!cabin && p.y>512.;
    if(wet){
        p.y=512.-(p.y-512.)*1.45;
        p.x+=sin(clock*2.+p.y*1.61)*3.;
    }
    vec2 b=(p-origin)/z;
    if(cabin)b.x=-b.x;
    if(abs(b.x)<96. && b.y<7. && b.y> -110.){
        float walk=cabin?0.:gesture.y/(z*22.);
        float pet_bob=cabin?sin(clock*2.4):1.7*abs(sin(walk*3.14159));
        float lod=cabin?2.05:2.74;
        for(int i=0;i<4;i++){
            float sign_x=mod(float(i),2.)*2.-1.;
            float h=mod(walk+mod(float(i)+floor(float(i)*.5),2.),2.);
            float u=clamp((h-.06)/.88,0.,1.);
            float dx=cabin?0.:22.*(-.5-h+2.*smoothstep(0.,1.,u));
            vec2 shoulder=vec2(sign_x*23.+(i<2?5.:-4.),-33.-pet_bob);
            vec2 foot=vec2(shoulder.x+dx,-4.-8.*pow(sin(u*3.14159),2.));
            vec2 v=foot-shoulder;
            vec2 hinge=.5*(foot+shoulder)-sign_x*normalize(vec2(v.y,-v.x))*sqrt(max(0.,289.-.25*dot(v,v)));
            for(int k=0;k<3;k++){
                vec2 axis=k==0?hinge-shoulder:foot-hinge;
                vec2 src=k==2?(b-foot)/.17+vec2(1148.,829.):spin(atan(axis.x,axis.y))*(b-(k==0?shoulder:hinge))/.19+vec2(1148.,650.+89.*float(k));
                vec4 leg=porcelain(src,vec4(1078.,k==0?575.:k==1?727.:811.,1249.,k==0?751.:k==1?835.:873.),lod);
                c=mix(c,leg.rgb*(i<2?.54:1.),leg.a);
            }
        }
        vec2 d=b+vec2(0.,pet_bob);
        vec4 tail=porcelain(spin(.46*sin(clock*5.))*(d+vec2(32.,43.))/.165+vec2(1497.,790.),vec4(1382.,607.,1542.,819.),lod);
        c=mix(c,tail.rgb,tail.a);
        vec4 body=porcelain((d+vec2(0.,49.))/.18+vec2(735.,736.),vec4(528.,598.,952.,854.),lod);
        c=mix(c,body.rgb,body.a);
        float tilt=cabin?.12+.19*gesture.x:.07*sin(clock*3.);
        vec4 head=porcelain(spin(tilt)*(d-vec2(32.,-60.))/.183+vec2(206.,802.),vec4(125.,558.,434.,866.),lod);
        c=mix(c,head.rgb,head.a);
    }
    if(wet)c=mix(path_color,c,.19*(1.-smoothstep(6.,66.,-b.y)));
    return c;
}




void fragment(){
    vec2 p=floor(UV*vec2(1024.,600.));
    float t=clock;
    vec2 pixel=p;
    bool house=view>=108.;
    bool inside=view>=72. && !house;
    if(inside){
        p.x=floor(52.+p.x*.88+sin((view-72.)*.083-1.5)*44.);
        p.y+=round(sin(t*.86)*2.);
    }
    vec4 hud=texture(TEXTURE,UV);
    vec3 c=hud.rgb;
    vec3 state=mood==2.?pink:(mood==3.?vec3(.39,.4,.65):cyan);
    if(view>=152.){
        float chapter=floor((view-152.)/36.);
        float u=mod(view-152.,36.);
        float card=mod(chapter+2.,4.);
        vec2 tile=vec2(mod(card,2.),floor(card/2.));
        vec2 art=(tile+UV*vec2(.995,.99)+vec2(.0025,.005))*.5;
        c=texture(world,art).rgb;
        if(view<296.){
            if((card==3. && p.y>232. && p.y<367. && p.x<579.) || (card==2. && p.y>412. && p.y<456.)){
                c=.25*(skyline(c,p+vec2(-.37,-.31),u,card)+skyline(c,p+vec2(.37,-.16),u,card)+skyline(c,p+vec2(.18,.37),u,card)+skyline(c,p+vec2(-.29,.19),u,card));
            }else c=skyline(c,p,u,card);
        }
        vec2 perch=vec2(232.,550.);
        float yaw=0.;
        float facing=1.;
        float spring=0.;
        float effort=0.;
        float gape=0.;
        float flicker=.86+.08*sin(t*4.2)+.045*sin(t*7.41);
        if(view>=296.){
            c=texture(storm,UV).rgb;
            perch=vec2(292.,543.);
            if(p.x>310. && p.x<845.){
                for(int j=0;j<3;j++){
                    float a=float(j);
                    float h=mod(u*(34.+a*7.)+a*232.,740.);
                    vec2 cab=p-vec2(j==1?923.-h:207.+h,413.-p.x*.009+2.*a);
                    if(abs(cab.x)<9. && abs(cab.y)<3.)c=vec3(.12,.12,.22);
                    c+=amber*lantern(cab,vec2(j==1?-7.:7.,-1.),5.)+pink*.58*lantern(cab,vec2(j==1?7.:-7.,-1.),4.);
                }
            }
            float crossing=mod(u*22.+92.,862.);
            vec2 tug=p-vec2(89.+crossing,482.+1.3*sin(2.*u));
            if(p.x>246. && p.x<778.){
                if(abs(tug.x)<39.-tug.y && tug.y>=0. && tug.y<10.)c=vec3(.06,.05,.13);
                if(abs(tug.x+6.)<18. && tug.y<0. && tug.y> -13.)c=mod(tug.x,8.)<5. && tug.y> -10. && tug.y< -3.?amber:vec3(.12,.16,.24);
                c+=cyan*.64*lantern(tug,vec2(31.,0.),7.);
                if(tug.x< -35.)c+=cyan*exp((tug.x+35.)*.024-abs(tug.y-8.+sin(tug.x*.14+u*3.)*.86+hash(floor(p/vec2(5.,1.)))*1.6)*.6)*.4;
            }
            float pulse=.5+.5*sin(t*2.6);
            c+=pink*(.24+.64*pulse)*lantern(p,vec2(533.,21.),35.);
            c+=amber*.25*flicker*lantern(p,vec2(537.,349.),78.);
            float phase=mod(u+4.,13.);
            float energy=smoothstep(0.,.35,phase)*(1.-smoothstep(.4,1.75,phase));
            if(p.y<280. && energy>.0){
                float x=254.+p.y*.58+sin(p.y*.074)*13.+sin(p.y*.208)*4.+sin(p.y*.79)*.75;
                float shaft=abs(p.x-x);
                c+=vec3(.52,.68,1.)*energy*(.64*exp(-shaft*.77)+.18*exp(-shaft*.046))*(1.-smoothstep(192.,280.,p.y));
            }
            c+=vec3(.45,.53,1.)*energy*.28*lantern(p,vec2(319.,125.),170.);
            c+=vec3(.64,.78,.96)*(.26*rain(p,t,14.,380.)+.4*rain(p,t,33.,620.));
            if(p.y>451. && p.y<535.){
                float rip=hash(floor(vec2(p.x/18.+sin(t*1.9+p.y),p.y/2.)));
                c+=mix(cyan,pink,step(526.,p.x))*.14*rip*lantern(p*vec2(1.,.35),vec2(p.x<526.?425.:629.,173.),43.);
            }
            yaw=.19-.24*energy;
        }else if(card<2.){
            bool library=card>.5;
            float goal=library?445.:560.;
            float meet=gesture.x;
            float bow=gesture.y;
            float offer=gesture.z;
            float look=smoothstep(9.,10.,u)*(1.-smoothstep(19.,21.,u));
            float tap=smoothstep(14.6,15.1,u)*(1.-smoothstep(15.4,16.1,u));
            float first=clamp((u-10.4)/.39,0.,1.);
            float second=clamp((u-11.54)/.34,0.,1.);
            float follow=clamp((u-27.4)/.36,0.,1.);
            vec3 xhop=vec3(first,second,follow);
            float hop=dot(4.*xhop*(1.-xhop),vec3(29.,22.,24.));
            perch=vec2(goal+258.-43.*first-44.*second-42.*follow,533.-hop);
            facing=-1.;
            yaw=.19+.043*sin(t*1.68)+.14*offer-.15*meet-.24*tap+.076*look-.11*hop/29.;
            vec2 palm=person.zw;
            vec2 lamp=palm+vec2(3.-10.*meet+gesture.w*8.+sin(t*2.)*1.7,40.);
            float angle=-.93-.2*offer+.049*gesture.w+1.54*meet+.09*bow;
            vec2 tip=palm+vec2(cos(angle),sin(angle))*54.;
            vec2 target=library?lamp:tip;
            spring=3.*tap+load_hop(u-10.4,.39)+load_hop(u-11.54,.34)+load_hop(u-27.4,.36);
            effort=hop/29.;
            gape=smoothstep(14.2,14.85,u)*(1.-smoothstep(15.2,15.8,u))+smoothstep(17.,17.5,u)*(1.-smoothstep(17.7,18.2,u));
            vec2 mouth=perch+.71*bill(yaw,spring)*vec2(-1.,1.);
            float give=smoothstep(13.5,15.,u);
            float send=smoothstep(17.5,20.5,u);
            vec2 receiver=library?vec2(903.,380.):vec2(865.,234.);
            vec2 spark=mix(mix(target,mouth,give),receiver,send)-vec2(0.,sin(send*3.14159)*125.+sin(give*3.14159)*17.);
            vec3 hue=library?amber:cyan;
            float pulse=smoothstep(12.1,13.6,u)*(1.-smoothstep(20.55,21.3,u));
            float arrive=smoothstep(20.,20.6,u)*(1.-smoothstep(23.5,25.,u));
            c*=1.-.60*lantern((p-vec2(person.x,531.))*vec2(.15,1.),vec2(0.),13.);
            for(int j=0;j<2;j++){
                vec2 foot=j==0?steps.xy:steps.zw;
                c*=1.-.74*lantern((p-vec2(foot.x+8.,530.))*vec2(.23,1.),vec2(0.),5.)*smoothstep(492.,516.,foot.y);
            }
            if(abs(p.x-person.x)<178. && p.y>194.){
                vec2 pos=p;
                if(p.y>531.)pos.y=1062.-p.y;
                for(int j=0;j<12;j++){
                    vec4 tr=joints[j];
                    vec2 v=pos-tr.xy;
                    vec2 src=pivots[j]+vec2(dot(v,tr.zw),dot(v,vec2(-tr.w,tr.z)));
                    vec4 box=boxes[j];
                    if(j==1 || j==11){
                        vec2 pivot=library?vec2(1134.,715.):vec2(1133.,289.);
                        vec2 uv=hand_uv(pos,j==1?0:1,pivot);
                        if(uv.x>1105. && uv.x<1205. && uv.y>pivot.y-7. && uv.y<pivot.y+43.){
                            vec4 fingers=textureLod(actors,uv/vec2(1774.,887.),1.75);
                            c=mix(c,fingers.rgb*(j==1?.68:1.)+hue*.16*lantern(pos,target,50.),fingers.a);
                        }
                        vec2 q=(uv-pivot)*(library?.135:.144);
                        if(abs(q.x)<12. && q.y>1. && q.y<16.)c=digits(c,q,false,j==1);
                        box.w=pivot.y+9.;
                    }
                    if(src.x>box.x && src.y>box.y && src.x<box.z && src.y<box.w){
                        vec4 img=textureLod(actors,src/vec2(1774.,887.),1.43);
                        vec3 cloth=img.rgb*(j<5?.69:1.09);
                        cloth+=hue*.41*lantern(pos,target,72.)+.025*cyan;
                        c=mix(c,cloth,img.a*(p.y>531.?.22*(1.-smoothstep(531.,552.,p.y)):1.));
                    }
                }
            }
            if(library){
                vec2 d=p-lamp;
                vec2 axis=normalize(lamp-palm);
                vec2 line=p-palm;
                if(abs(dot(line,vec2(-axis.y,axis.x)))<1.15 && dot(line,axis)>4. && dot(line,axis)<24.)c=amber;
                // Rounded oil reservoir, brass cage and an independently flickering wick.
                float globe=length(d/vec2(14.,18.));
                if(globe<1.12)c=vec3(.18,.077,.069);
                if(globe<1.)c=mix(vec3(.44,.13,.10),amber,1.-smoothstep(.58,1.,globe));
                if(globe<.83)c+=vec3(.86,.67,.52)*lantern(d,vec2(sin(t*6.)*2.,-1.),11.)*flicker;
                if(abs(d.y)<15. && abs(abs(d.x)-(10.-d.y*d.y*.019))<1.25)c=vec3(.19,.08,.10);
                if(abs(d.y)>13. && abs(d.y)<21. && abs(d.x)<14.-(abs(d.y)-13.)*1.35)c=vec3(.22,.095,.105);
                if(abs(d.x)<15. && abs(abs(d.y)-15.)<1.4)c=vec3(.99,.76,.34);
                if(globe<1. && abs(abs(d.x)-5.5-.09*d.y)<.73)c=vec3(.54,.27,.084);
                if(abs(d.y+16.)<5. && abs(d.x)<10.+.76*(d.y+16.))c=mix(vec3(.19,.08,.06),amber,.4+.31*cos(d.x*.66));
                if(length(d-vec2(0.,-20.))<3.5)c=amber;
                if(length(d-vec2(0.,20.))<3.5)c=amber;
                c+=amber*flicker*(.31*lantern(p,lamp,51.)+.17*lantern(p,vec2(lamp.x,531.),52.));
                c+=amber*(.17+.81*arrive)*lantern(p,receiver,116.);
                c+=vec3(.52,.41,.89)*(.1+.15*arrive)*lantern(p,vec2(512.,228.),255.);
                for(int j=0;j<6;j++){
                    float tt=clamp((u-20.5-float(j)*.47)*1.7,0.,1.);
                    c+=amber*sin(tt*3.14159)*lantern(p,vec2(836.-float(j)*127.,250.-sin(float(j)*.62)*87.),41.);
                }
            }else{
                vec2 baton=tip-palm;
                float fraction=clamp(dot(p-palm,baton)/dot(baton,baton),-.19,1.);
                float rod=length(p-palm-fraction*baton);
                if(rod<2.25 && length(p-palm)>4.){
                    c=rod>1.7?vec3(.115,.058,.083):mix(vec3(.36,.15,.07),amber,.42+.36*cos(fraction*11.));
                    if(fraction<.25 || fraction>.84)c*=.68+.59*cos(129.*fraction);
                }
                if(length(p-tip)<4.1)c=length(p-tip)<2.6?cyan:amber;
                c+=cyan*(lantern(p,tip,8.)+.3*lantern(p,tip,42.));
                float wind=smoothstep(7.,8.8,u)*(1.-smoothstep(9.,9.65,u));
                vec2 spool=mix(tip,receiver,wind)-vec2(0.,sin(wind*3.14159)*76.);
                c+=cyan*lantern(p,spool,11.)*sin(wind*3.14159);
                c+=cyan*(.13+.58*arrive+.28*wind)*lantern(p,receiver,121.);
                if(p.x>700. && p.y>130. && p.y<335.)c+=cyan*(.32+.66*arrive)*exp(-abs(p.y-330.+mod(u,6.)*32.)*.22)*smoothstep(.22,.84,c.r);
                c+=amber*flicker*.27*lantern(p,vec2(475.,91.),90.);
                if(p.x<314. && p.y<392.)c+=cyan*.15*rain(p,t,21.,231.);
            }
            c+=hue*pulse*(.94*lantern(p,spark,28.)+.67*lantern(p,spark,12.));
            float radius=length(p-spark);
            if(radius<6.2 && pulse>.35){
                c=mix(c,vec3(.17,.08,.19),1.-smoothstep(5.1,6.2,radius));
                c=mix(c,vec3(1.,.97,.78),1.-smoothstep(3.8,4.6,radius));
            }
        }else if(card==2.){
            // Justice. Two counter-rotating fields with a shared centre of gravity.
            float beat=.5+.5*cos(u*.66);
            for(int j=0;j<2;j++){
                float side=float(j)*2.-1.;
                vec3 light=mix(cyan,pink,float(j));
                vec2 bowl=vec2(512.+side*148.,300.);
                vec2 orb=bowl-vec2(0.,38.+side*(beat-.5)*25.);
                vec2 v=p-orb;
                float rad=length(v);
                float a=atan(v.y,v.x)+t*side;
                float fil=length(vec2(v.x,v.y*2.+v.x*sin(t*.6)*side));
                c+=light*(.55*lantern(p,orb,40.)+.67*exp(-abs(rad-13.)*1.5)*(.73+.27*cos(3.*a))+.64*exp(-abs(fil-27.)*1.1));
                c+=vec3(.93,.88,.74)*lantern(p,orb,6.);
                c+=light*.41*lantern(p,bowl,47.);
                vec2 tube=vec2(abs(p.x-512.)-232.,mod(p.y+side*t*25.,161.)-80.);
                if(abs(p.x-512.)>197. && p.y<345.)c+=light*.21*lantern(tube,vec2(0.),19.);
                if(p.y>467.)c+=light*.21*lantern(vec2(p.x+sin(p.y*3.+t)*13.,p.y*.22),vec2(orb.x,111.),42.)*hash(floor(p/vec2(9.,2.)));
            }
            vec2 axle=p-vec2(512.,118.);
            if(abs(length(axle)-38.)<1.4)c+=amber*.61*pow(abs(cos(atan(axle.y,axle.x)*12.+t*.75)),6.);
            yaw=.18+.15*sin(t*.54);
        }else if(card==3.){
            perch=vec2(450.,549.);
            // A passing meteor, with eight stars lighting from the lowest point up.
            vec2 stars[8]={vec2(543.,186.),vec2(560.,156.),vec2(603.,132.),vec2(589.,96.),vec2(647.,59.),vec2(688.,62.),vec2(731.,31.),vec2(349.,43.)};
            for(int i=0;i<8;i++){
                float k=mod(u+12.-float(i)*.55,12.);
                float f=.15+.8*smoothstep(.0,.55,k)*(1.-smoothstep(.7,3.6,k));
                vec2 v=p-stars[i];
                c+=cyan*f*(lantern(v,vec2(0.),17.)+.8*exp(-min(abs(v.x),abs(v.y))*1.8-length(v)*.071));
            }
            float run=mod(u+32.,36.);
            vec2 meteor=p-vec2(821.-167.*run,12.+52.*run);
            float trail=abs(meteor.y+.31*meteor.x);
            if(meteor.x>=0. && run<4.)c+=vec3(.9,.72,1.)*exp(-trail*.87-meteor.x*.009)*(1.-smoothstep(2.6,4.,run));
            c+=pink*lantern(p,vec2(112.,85.),36.)*(.24+.18*sin(t*2.));
            c+=amber*lantern(p,vec2(960.,255.),90.)*flicker*.24;
            yaw=.24+.15*sin(t*.59);
            if(run<4.)yaw+=.14*sin(run*.78);
        }
        // Fine particles in depth, attenuated in front of the rail.
        for(int j=0;j<2;j++){
            vec2 g=p+vec2(t*(6.+float(j)*3.),t*(12.+float(j)*4.));
            vec2 id=floor(g/76.);
            float n=hash(id);
            vec2 at=mod(g,76.)-vec2(34.+18.*sin(n*35.+t),14.+49.*n);
            c+=mix(amber,cyan,step(2.5,card))*.6*lantern(at,vec2(0.),1.6)*pow(abs(sin(n*72.+t*.64)),4.);
        }
        // Companion's feet remain registered to the stone lip.
        vec2 shadowFoot=perch;
        if(view<296. && card<2.)shadowFoot.y=533.;
        c*=1.-(.65-.42*effort)*lantern((p-shadowFoot)*vec2(.15,1.),vec2(0.),7.+effort*5.);
        float size_bird=(view<296. && card<2.)?.71:1.;
        c=rook(c,(p-perch)*vec2(facing,1.)/size_bird,yaw,spring,effort,gape,state);
    }else{
    if(inside || p.y<600.){
        vec2 s=p; if(p.y>=354.) s.y=354.+floor((p.y-354.)*.68);
        if(p.y>=354.){
            s.x+=floor(sin(t*2.7+p.y*1.8)*3.+sin(.18*p.y-t)*2.);
            s.y+=round(sin(t*2.+p.x*.09+p.y*.4));
        }
        c=texture(sky,(s+.5)/vec2(1024.,440.)).rgb;
        if(p.y>=354.) {
            c*=.55;
            for(int j=0;j<5;j++){
                float x=73.+float(j)*213.+sin(p.y*4.+t)*6.;
                float v=exp(-abs(s.x-x)*.042)*(.14+.22*hash(floor(s/vec2(14.,2.))));
                c+=mix(pink,cyan,mod(float(j),2.))*v;
            }
        }
        float haze=sin(t*.32+s.x*.023)+cos(t*.4+s.x*.044);
        c+=vec3(.12,.053,.16)*exp(-abs(s.y-246.-haze*10.)*.044);
        vec3 before_airship=c;
        if(s.y<206.){
            float a=s.x-floor(mod(t*19.+424.,1320.))+108.;
            float b=s.y-123.-floor(4.*sin(.65*t));
            if(abs(a)<45. && abs(b)<17.){
                float hull=length(vec2(a/36.,b/10.));
                if(hull<=1.) {
                    c=vec3(.12,.10,.25);
                    if(b< -3.)c=vec3(.29,.24,.47);
                    if(hull>.89 && b<0.)c=vec3(.97,.62,.64);
                    if(mod(a,9.)==1.)c*=.6;
                    if(b==3.)c=vec3(.94,.42,.39);
                }
                if(a< -25. && a> -40. && abs(b)<abs(a+24.))c=vec3(.14,.09,.23);
                if(abs(a)<11. && b>=9. && b<=14.)c=b==11. && mod(a,4.)<2.?cyan:vec3(.12,.08,.24);
                if(abs(a+38.)<=1. && abs(b+11.)<=1. && sin(5.*t)>0.)c=pink;
            }
        }
        c=mix(c,before_airship,smoothstep(.01,.19,dawn));
        if(s.y>160. && s.y<350.){
            float z=hash(floor(s/vec2(5.,4.)));
            if(z>.72 && c.b>.58 && c.b>c.r*1.21 && c.g>.49)c*=.84+.16*sin(t*(.2+z)+z*500.);
        }
        for(int i=0;i<3;i++){
            float n=float(i);
            float x=mod(t*(23.+n*18.)+n*234.,1184.)-80.;
            float y=188.+n*34.+floor(sin(t+n)*3.);
            vec2 v=s-vec2(floor(x),y);
            if(abs(v.y)<=1. && v.x<4. && v.x> -9.)c=v.x>0.?cyan:vec3(.15,.08,.22);
            if(v.y==0. && v.x< -7. && v.x> -25.)c+=pink*(.6+v.x*.024);
            c+=cyan*lantern(v,vec2(2.,0.),4.)*.46;
        }
        // Time-of-day tint, isolated from lettering and telemetry.
        c=mix(c,c.bgr*vec3(.66,.87,1.08)+vec3(.02,.05,.08),dusk*.61);
        // The halo lights distant roofs first. Canal glints move with the existing displacement.
        if(dawn>.001){
            float day=dawn;
            float radius=length((s-vec2(552.,138.))*vec2(.55,1.2));
            float halo=exp(-radius*.005);
            float depth=smoothstep(.08,.42,c.b);
            float air=smoothstep(14.,206.,s.y)*(1.-smoothstep(206.,355.,s.y));
            float stripe=hash(vec2(floor((s.x+t*2.)/94.),floor(s.y/3.)));
            vec3 tint=mix(vec3(.20,.48,.69),vec3(1.,.40,.22),halo*.95+air*.15);
            vec3 wash=tint*(.09+.53*depth+.38*air)*(.48+halo);
            c=mix(c,c*vec3(.89,.81,.72)+wash*.61,day);
            c+=day*vec3(.24,.16,.09)*pow(halo,2.)*(.9+stripe*.2);
            if(p.y>=354.){
                float glint=exp(-abs(s.x-552.)*.009);
                float river=hash(vec2(floor((s.x+t*8.)/17.),p.y));
                c+=day*vec3(.94,.43,.14)*glint*(.10+.62*pow(river,4.));
            }
            // A small staggered flock climbs across the solar disc.
            for(int j=0;j<5;j++){
                float n=float(j);
                float dx=mod(t*42.+286.,1650.)-176.-abs(n-2.)*39.-n*5.;
                float dy=165.+(n-2.)*13.-dx*.094+4.*sin(n+t*.92);
                vec2 q=s-floor(vec2(dx,dy));
                float w=9.+mod(n,3.);
                if(abs(q.x)<w && abs(q.y)<12.){
                    float flap=sin(t*5.3+n*1.84);
                    float k=abs(q.x)/w;
                    float back=flap*7.*k-3.*sin(k*3.14);
                    if(abs(q.y-back)<1.31 || (abs(q.x)<3. && abs(q.y-1.)<1.5))
                        c=mix(c,vec3(.056,.07,.15),smoothstep(.05,.45,day));
                }
            }
        }
        c=rail(c,p,t);
        // Reflected carriage light travels down the canal.
        if(p.y>=354.){
            float pos=p.x-1080.+floor(mod(t*94.+310.,1950.));
            if(pos>0. && pos<414.){
                float wave=hash(vec2(floor(s.x/14.),p.y));
                c+=mix(amber,pink,wave)*wave*wave*.29*exp((354.-p.y)*.023);
            }
        }
        float beam=exp(-abs(p.x-427.-(365.-p.y)*.16)*.022);
        c+=vec3(.10,.18,.24)*beam*smoothstep(210.,330.,p.y);
        c+=vec3(.48,.67,.96)*rain(p,t,9.,99.)*.28;
        if(p.y<471.)c+=vec3(.095,.075,.19)*exp(-abs(p.y-354.)*.027);
        if(house){
            c=mix(c,vec3(.025,.15,.19),.32);
            vec4 foliage=texture(garden,UV);
            c=mix(c,foliage.rgb,foliage.a);
            c+=amber*.48*(lantern(p,vec2(140.,218.),64.)+lantern(p,vec2(206.,174.),40.)+lantern(p,vec2(842.,244.),51.)+lantern(p,vec2(888.,166.),46.));
            float act=mod(view-108.,22.);
            float settle=smoothstep(5.8,9.,act)*(1.-smoothstep(12.,16.,act));
            vec2 loc=floor(flight(view-108.));
            vec2 z=p-loc+vec2(32.,20.);
            float wing=mod(floor(t*24.-settle*6.),6.);
            if(settle>.99)wing=floor(1.6+1.5*sin(act*3.));
            c+=vec3(.26,1.,.79)*lantern(p,loc,49.)*.27;
            if(z.x>=0. && z.x<64. && z.y>=0. && z.y<48.){
                vec4 w=texture(moth,(z+vec2(wing*64.,0.)+.5)/vec2(384.,48.));
                c=mix(c,w.rgb,w.a);
            }
            vec2 cell=floor(p/vec2(118.,92.));
            float seed=hash(cell);
            vec2 mote=mod(p,vec2(118.,92.))-vec2(59.+43.*sin(t*.37+seed*71.),46.+34.*cos(t*.46+seed*16.));
            c+=vec3(.7,1.,.4)*(.45+.42*sin(t*1.2+seed*13.))*lantern(mote,vec2(0.),2.5);
        }else if(!inside){
        // Inbound river launch, behind the quay. Displace the reflection only.
        // Integrate constant deceleration over 12 seconds. The final bow is at x 403.
        float braking=clamp((view-51.)/12.,0.,1.);
        float motion=min(view,63.)-6.*braking*braking;
        float bow=1090.-floor(mod(motion*33.+654.,1848.));
        float arrival=smoothstep(62.8,63.55,view);
        float door=smoothstep(63.6,64.7,view);
        float line_y=408.+round(6.*braking+(1.35-.6*braking)*sin(t*1.9));
        vec2 q=p-vec2(bow,line_y);
        if(q.y>0. && q.y<44. && q.x>9. && q.x<388.){
            float crest=q.y-abs(q.x-21.)*.095;
            if(abs(crest+2.*sin(q.x*.07-t*4.))<2.3)
                c+=cyan*.37*(1.-braking)*hash(floor(vec2(q.x*.22+t*6.,q.y)))*(1.-q.x/388.);
        }
        bool reflected=q.y>0.;
        float fade=exp(-max(0.,q.y)*.044);
        if(reflected){
            q.y=-floor(q.y*1.48);
            q.x+=floor(6.*sin(p.y*2.1+t*3.)+3.*cos(p.y*.9-t));
        }
        if(q.x>=0. && q.x<242. && q.y>=-71. && q.y<=0.){
            vec4 cabin=texture(boat,(q+vec2(.5,71.5))/vec2(242.,72.));
            c=mix(c,cabin.rgb,cabin.a*(reflected?fade*.64:1.));
        }
        c+=fade*(cyan*.55*lantern(q,vec2(17.,-22.),9.)+pink*.6*lantern(q,vec2(225.,-22.),10.));
        // Open the cabin exit after stopping. Broken vertical highlights share the water distortion.
        if(arrival>0.){
            vec2 gate=q-vec2(157.,-27.);
            float k=reflected?fade*.47:1.;
            if(abs(gate.x)<9. && gate.y>=-10. && gate.y<12.){
                vec3 frame=vec3(.055,.070,.15);
                if(abs(gate.x)<=floor(7.*door) && gate.y> -9. && gate.y<10.)
                    frame=mix(vec3(1.,.8,.43),vec3(.99,.47,.16),.05*(gate.y+9.));
                if(gate.y< -8.)frame=vec3(.72,1.,.85);
                if(gate.y>8.)frame=vec3(.8,.48,.28);
                c=mix(c,frame,k*arrival);
            }
            c+=amber*k*door*.49*lantern(gate,vec2(0.),26.);
        }
        c=mix(c,hud.rgb,hud.a);
        // Brass marker lights turn on from the berth toward the street.
        for(int post=0;post<3;post++){
            float lag=float(post)*.32;
            float light=smoothstep(62.+lag,62.42+lag,view);
            vec2 post_pos=vec2(537.+88.*float(post),425.);
            if(abs(p.x-post_pos.x)<4. && abs(p.y-post_pos.y)<3.)c=mix(c,vec3(1.,.86,.55),light);
            c+=amber*light*lantern(p,post_pos,17.)*.47;
            vec2 puddle=(p-vec2(post_pos.x,493.))*vec2(.63,1.62);
            c+=amber*light*lantern(puddle,vec2(0.),23.)*(.064+.18*hash(floor(p/vec2(12.,2.))));
        }
        // Reuse the existing ferry blade. Two short readings per 30 s of quay time.
        float board_age=mod(view,30.);
        float reveal=smoothstep(4.,4.42,board_age)*(1.-smoothstep(11.58,12.,board_age))*valid_board;
        if(reveal>0. && p.x>=19. && p.x<232. && p.y>=129. && p.y<184.){
            vec3 face=vec3(.041,.075,.126);
            if(p.x>=51. && p.x<229.){
                float source_x=p.y<156.?178.:761.;
                vec2 at=vec2(source_x+p.x-51.,26.+p.y-(p.y<156.?143.:169.));
                vec3 letters=texture(signboard,(at+vec2(.5,542.5))/vec2(1024.,600.)).rgb;
                face=mix(face,letters,smoothstep(.30,.48,max(letters.b,letters.r)));
            }else if(abs(p.x-36.)<15. && abs(p.y-157.)<22.){
                vec2 at=p-vec2(36.,157.)+vec2(134.,22.);
                vec3 plume=texture(signboard,(at+vec2(.5,542.5))/vec2(1024.,600.)).rgb;
                face=mix(face,plume,smoothstep(.32,.52,max(plume.r,plume.b)));
            }
            float wipe=smoothstep(p.y-4.,p.y+4.,123.+reveal*66.);
            c=mix(c,face,wipe);
        }
        float tx=1080.-mod(t*94.+310.,1950.);
        float wash=smoothstep(290.,430.,p.y)*exp(-abs(tx-p.x)*.012);
        c+=cyan*wash*.17;
        vec2 shop=p-vec2(780.,274.);
        if(shop.x>=0. && shop.x<220. && shop.y>=0. && shop.y<116.){
            float phase=mod(t,31.);
            if(phase>=20.)phase-=20.;else if(phase>=8.)phase-=8.;
            float frame=phase<2.?floor(phase*4.):phase<3.7?8.+mod(floor(phase*3.),2.):min(15.,10.+floor((phase-3.7)*5.));
            vec2 uv=(shop+vec2(220.*mod(frame,8.),116.*floor(frame/8.))+.5)/vec2(1760.,232.);
            c=texture(cook,uv).rgb;
            vec2 lamp=p-vec2(978.,327.);
            if(abs(lamp.y)<26. && abs(lamp.x)<8.)c=vec3(.12,.07,.14);
            if(length(lamp/vec2(14.,23.))<1.)c=mix(vec3(1.,.32,.13),vec3(1.,.86,.47),1.-abs(lamp.x)/14.)*(mod(p.y,5.)==0.?.72:1.);
            c+=amber*.22*lantern(shop,vec2(87.,63.),52.);
        }
        if(view>=42.){
            c=coat(c,p,false);
            c=hound(c,p,false);
        }
        c+=amber*(lantern(p,vec2(768.,328.),54.)+lantern(p,vec2(978.,328.),61.))*.36;
        c+=pink*lantern(p,vec2(884.,213.),73.)*.24;
        c+=cyan*lantern(p,vec2(117.,155.),61.)*.25;
        vec2 steam=p-vec2(856.,375.);
        if(steam.y<0. && steam.y> -80.){
            float f=-steam.y/80.;
            float drift=sin(t*2.+f*6.)*6.+cos(t*1.7+f*11.)*4.;
            c+=vec3(1.,.8,.6)*exp(-abs(steam.x-drift+f*14.)*.13)*(1.-f)*(.3+.16*sin(14.*f-t*5.));
        }
        float glow=.49+.035*sin(t*4.)+.02*sin(t*7.);
        c+=amber*glow*(lantern(p,vec2(768.,329.),27.)+lantern(p,vec2(976.,326.),27.));

        }else{
            p=pixel;
            c*=vec3(.74,.91,1.);
            vec2 glass=floor(p*.5);
            vec2 group=floor(glass/vec2(13.,35.));
            float seed=hash(group);
            vec2 drip=mod(glass,vec2(13.,35.))-vec2(floor(seed*12.),floor(mod(seed*815.+t*(1.+7.*seed),35.)));
            if(abs(drip.x)<.5 && drip.y<=0. && drip.y> -6.)c+=vec3(.37,.51,.62)*(.7+drip.y*.12);
            vec4 wall=texture(saloon,UV);
            c=mix(c,wall.rgb,wall.a);
            for(int k=0;k<2;k++){
                vec2 lamp=vec2(108.+800.*float(k),150.);
                c+=amber*.51*lantern(p,lamp,83.);
                c+=amber*.24*lantern(p,vec2(lamp.x,410.),104.);
            }
            vec2 plate=abs(pixel-vec2(512.,36.));
            if(plate.x<91. && plate.y<23.)c=plate.y>20. || plate.x>88.?vec3(.71,.42,.19):vec3(.04,.025,.055);
            if(plate.x<89. && plate.y<20.){
                c=texture(signboard,(pixel-vec2(245.,10.)+vec2(.5,542.5))/vec2(1024.,600.)).rgb;
            }
            // The traveller sits behind the table rim, the raven on top.
            vec3 table=c;
            c*=1.-.66*lantern((p-vec2(216.,511.))*vec2(.074,1.),vec2(0.),10.);
            c*=1.-.59*lantern((p-vec2(814.,514.))*vec2(.16,1.),vec2(0.),7.);
            c=coat(c,p,true);
            if(p.x>331. && p.y>453. && p.y<507. && wall.a>.8){
                float edge=length(vec2((p.x-512.)/174.,(clamp(p.y,0.,473.)-473.)/19.));
                if(edge<1. && p.y<488.+18.*sqrt(max(0.,1.-pow(abs(p.x-512.)/174.,2.))))c=table;
            }
            c*=1.-.54*lantern((p-vec2(461.,470.))*vec2(.17,1.),vec2(0.),6.);
            c=hound(c,p,true);
            float h=(439.-p.y)/90.;
            if(h>0. && h<1.){
                float v=sin(t*1.4+h*8.)*(3.+7.*h);
                c+=vec3(.79,.74,.69)*(.4-.36*h)*exp(-abs(p.x-557.-v)*.133);
            }
        }
        // The bird is on the near side of the canal, above every passing train.
        vec2 footline=house?vec2(432.,434.):inside?vec2(461.,470.):vec2(313.,555.-lift);
        float scale_bird=house?1.17:inside?.97:.59;
        vec2 relative=(p-footline)/scale_bird;
        float head_angle=.025+.053*sin(t*1.52);
        vec3 gem=state;
        if(house){
            vec2 moth_at=flight(max(0.,view-108.-.16));
            vec2 target=moth_at-footline-vec2(24.,-77.);
            head_angle=clamp(-atan(target.y,max(target.x,1.))*.58,-.38,.4);
            gem=mix(gem,vec3(.24,1.,.71),.68);
        }else if(inside){
            relative.x=-relative.x;
            float peck=smoothstep(80.25,81.25,view)*(1.-smoothstep(81.8,82.55,view));
            head_angle=.12-.29*peck+.055*sin(t*1.79)+.14*smoothstep(85.,87.,view);
        }else{
            float train=1080.-mod(t*94.+310.,1950.);
            head_angle+=.24*smoothstep(240.,390.,train)*(1.-smoothstep(650.,840.,train));
        }
        float take=inside?smoothstep(80.65,81.1,view)*(1.-smoothstep(81.4,81.8,view)):0.;
        c=rook(c,relative,head_angle,0.,0.,take,gem);
        if(inside){
            // A single white rose passes from the traveller to the bird.
            float transfer=smoothstep(81.05,81.48,view);
            vec2 beak=footline+bill(head_angle,0.)*vec2(-scale_bird,scale_bird);
            vec2 stem=mix(person.xy+person.zw*gesture.z,beak,transfer);
            // Keep the stalk rigid. Turn it over the beak only once the wrist recedes.
            float turn=smoothstep(82.95,84.7,view);
            float angle=mix(-1.18,-3.44+.07*sin(clock*2.),turn);
            vec2 bud=stem+24.*vec2(cos(angle),sin(angle));
            if(distance(p,stem)<45.){
                float branch=joint_distance(p,stem,bud);
                if(branch<1.4)c=vec3(.18,.32,.16);
                vec2 d=p-bud;
                for(int k=0;k<7;k++){
                    vec2 leaf=spin(float(k)*2.4)*d-vec2(5.-float(k)*.67,0.);
                    float r=length(leaf/vec2(4.,5.));
                    if(r<1.)c=mix(vec3(.52,.37,.43),vec3(1.,.94,.79),smoothstep(.0,.83,r));
                }
                if(length(d)<1.8)c=amber;
            }
        }
        if(!inside && !house && !(p.x<236. && p.x>13. && p.y>=125. && p.y<190.))c+=cyan*rain(p,t,27.,243.)*(.32-.18*dawn);
        if(!inside && !house && p.y>=474. && p.y<=481.){
            float a=hash(vec2(floor(p.x/22.),1.));
            float phase=fract(a*51.+t*.92);
            float dist=abs(mod(p.x,22.)-a*22.);
            if(phase<.2 && abs(dist-phase*32.)<1.2 && abs(p.y-479.+sin(phase*15.)*3.)<=1.)c+=cyan*.5;
        }
    }
    }
    // The brass station indicator alternates named machines and lab totals.
    float cycle=mod(view>=152.?view-152.:view,36.);
    float age=cycle-(view>=296.?2.:12.);
    float open_amt=smoothstep(0.,.6,age)*(1.-smoothstep(16.4,17.,age))*valid_board;
    bool counts=view>=296.?age<=9.:age>9.;
    float change=smoothstep(.0,.27,abs(age-9.));
    vec2 q=pixel-vec2(512.,floor(47.-112.*(1.-open_amt)));
    if(open_amt>0. && abs(q.y)<46. && abs(q.x)+max(0.,abs(q.y)-32.)<463.){
        float bevel=min(45.-abs(q.y),462.-abs(q.x)-max(0.,abs(q.y)-32.));
        vec3 face=vec3(.036,.051,.105);
        if(bevel<5.) face=bevel<2.?vec3(.16,.10,.15):vec3(.62,.36,.24);
        if(abs(q.y)==36. && abs(q.x)<439.)face=vec3(.31,.19,.2);
        if(abs(q.x)>438. && length(vec2(abs(q.x)-447.,abs(q.y)-26.))<3.)face=amber;
        vec2 src=vec2(-1.);
        if(counts){
            float col=floor((q.x+440.)/220.);
            float x=q.x+330.-220.*col;
            if(col>=0. && col<4. && abs(x)<102. && abs(q.y)<35.)
                src=vec2(137.+249.*col+x, q.y< -9.?482.+q.y:494.+q.y);
        }else{
            float x=q.x+(q.x<0.?222.:-222.);
            float anchor=q.x<0.?155.:869.;
            if(abs(x+144.)<62. && abs(q.y)<20.)src=vec2(anchor+x+144.,45.+q.y);
            for(int k=0;k<2;k++){
                float dx=x+56.-143.*float(k);
                if(abs(q.y)<22. && dx>=-23. && dx<116.)
                    src=vec2((dx<25.?155.+dx-83.:anchor+dx-5.),150.+82.*float(k)+q.y);
            }
            if(abs(q.x)<2. && abs(q.y)<23.)face=amber*.68;
        }
        if(src.x>=0.){
            vec3 letters=texture(signboard,(src+.5)/vec2(1024.,600.)).rgb;
            if(view>=296. && counts && q.x< -220. && letters.b>.4)letters=vec3(1.,.51,.64);
            face=mix(face,letters,change*smoothstep(.22,.45,max(letters.r,letters.b)));
        }
        c=face;
    }
    if(view>=152.)c*=smoothstep(0.,.8,min(mod(view-152.,36.),36.-mod(view-152.,36.)));
    else c*=smoothstep(0.,.65,min(abs(view-72.),min(abs(view-108.),min(view,152.-view))));
    COLOR=vec4(c*shade,1.);
}
