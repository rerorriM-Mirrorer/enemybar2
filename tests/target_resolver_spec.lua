-- A: Target1 offline checks for targetResolver.lua (no Windower needed).
package.path='./?.lua;'..package.path
local R=require('targetResolver')
local checks=0
local function ok(cond,msg) checks=checks+1;assert(cond,msg) end

-- An entity at (x,y) facing toward (tx,ty), using FFXI's convention (facing = -atan2).
local function facing_to(x,y,tx,ty) return -math.atan2(ty-y,tx-x) end
local mob={id=1,x=0,y=0,facing=facing_to(0,0,10,0),status=1}
local east={id=10,x=10,y=0}
local west={id=11,x=-10,y=0}
local north={id=12,x=0,y=10}

-- Facing math.
ok(R.faces(mob,east),'faces straight ahead')
ok(not R.faces(mob,west),'directly behind no longer counts (classic bug 1)')
ok(not R.faces(mob,north),'90 degrees off')
for _,deg in ipairs({2,8}) do
    local a=math.rad(deg)
    ok(R.faces(mob,{x=10*math.cos(a),y=10*math.sin(a)}),deg..' deg one side')
    ok(R.faces(mob,{x=10*math.cos(-a),y=-10*math.sin(a)}),deg..' deg other side (classic bug 2)')
end
ok(not R.faces(mob,{x=10*math.cos(math.rad(10)),y=10*math.sin(math.rad(10))}),'10 deg is outside 0.15 rad')
ok(R.faces(mob,{x=10*math.cos(math.rad(10)),y=10*math.sin(math.rad(10))},0.2),'tolerance is tunable')
-- The seam: facing near +pi and target near -pi.
local seam={id=2,x=0,y=0,facing=math.pi-0.01}
ok(R.faces(seam,{x=-10*math.cos(0.02),y=-10*math.sin(0.02)}) or R.faces(seam,{x=-10*math.cos(0.02),y=10*math.sin(0.02)}),'wraps across +/-pi')
ok(R.facing_delta(seam,{x=-10,y=0})<0.02,'delta wraps')

local ents={[10]=east,[11]=west,[12]=north}
local function get(id) return ents[id] end
local cands={east,west,north}
local function run(t)
    t.mob=t.mob or mob;t.now=t.now or 100;t.get=get;t.candidates=t.candidates or cands
    t.memo=t.memo or {}
    return R.resolve(t)
end
local turned={id=1,x=0,y=0,facing=facing_to(0,0,0,10),status=1}

-- 1. A fresh hit stands on its own, faced or not (Target2).
local r=run{hit={id=10,time=99}}
ok(r.id==10 and r.source=='hit','fresh hit wins')
r=run{mob=turned,hit={id=10,time=99}}
ok(r.id==10 and r.source=='hit','fresh hit wins even while the enemy faces elsewhere briefly')
-- Steady turn after the hit: switches early ('turning'), or 'game' when the game agrees.
local memo={}
run{mob=turned,hit={id=10,time=99},now=100,memo=memo}
r=run{mob=turned,hit={id=10,time=99},now=100.5,memo=memo}
ok(r.id==10,'turn not yet steady at 0.5 s')
r=run{mob=turned,hit={id=10,time=99},now=100.6,memo=memo}
ok(r.id==12 and r.source=='turning','steady 0.6 s turn after the hit switches early')
memo={}
run{mob=turned,hit={id=10,time=99},game=north,now=100,memo=memo}
r=run{mob=turned,hit={id=10,time=99},game=north,now=100.7,memo=memo}
ok(r.id==12 and r.source=='game','steady turn that the game agrees with')
-- A new hit after the turn wins again.
r=run{mob=turned,hit={id=10,time=100.8},now=100.9,memo=memo}
ok(r.id==10 and r.source=='hit','newer hit beats the earlier turn')
-- Facing steady on someone else from BEFORE the hit does not override it.
memo={}
run{mob=turned,now=98,memo=memo}
r=run{mob=turned,hit={id=10,time=99},now=99.5,memo=memo}
ok(r.id==10,'turn that started before the hit does not override it')
-- 2. Stale hit falls to game.
r=run{hit={id=10,time=90},game=east}
ok(r.id==10 and r.source=='game','stale hit -> game')
-- 3. Held: last answer kept while faced; blanks only after blank_seconds unfaced.
memo={answer=10}
r=run{memo=memo};ok(r.id==10 and r.source=='held','held while faced')
local away={id=1,x=0,y=0,facing=facing_to(0,0,5,-10),status=1} -- faces nobody
memo={answer=10}
r=run{mob=away,memo=memo,now=100};ok(r.id==10,'held at the moment it stops facing')
r=run{mob=away,memo=memo,now=100.9};ok(r.id==10,'still held at 0.9 s')
r=run{mob=away,memo=memo,now=101};ok(r.id==nil,'blank after 1 s with nothing')
-- A steady turn replaces a held answer.
memo={answer=10}
run{mob=turned,memo=memo,now=100}
r=run{mob=turned,memo=memo,now=100.6};ok(r.id==12 and r.source=='facing','steady turn replaces held answer')
-- 4. Facing alone needs to be steady and engaged.
memo={}
r=run{mob=turned,memo=memo,now=100};ok(r.id==nil,'momentary facing is not an answer')
r=run{mob=turned,memo=memo,now=100.6};ok(r.id==12 and r.source=='facing','steady facing on an engaged enemy')
memo={}
local idle={id=1,x=0,y=0,facing=mob.facing,status=0}
run{mob=idle,memo=memo,now=100}
r=run{mob=idle,memo=memo,now=101};ok(r.id==nil,'idle enemy facing someone is not a target')
-- Flicker check: facing jumping between people every 0.2 s never becomes an answer.
memo={}
local flips=0
for i=0,20 do
    local m=(i%2==0) and turned or mob
    r=run{mob=m,memo=memo,now=100+i*0.2}
    if r.id then flips=flips+1 end
end
ok(flips==0,'alternating facing never settles: '..flips)
-- Can't turn (asleep): facing ignored; hit then held without facing.
memo={}
r=run{mob=turned,hit={id=10,time=99},can_turn=false,memo=memo}
ok(r.id==10 and r.source=='hit','asleep keeps hit')
r=run{mob=turned,hit={id=10,time=80},can_turn=false,memo=memo,now=110}
ok(r.id==10 and r.source=='held','asleep holds without facing')
r=run{mob=turned,hit={id=10,time=99},game=north,can_turn=false}
ok(r.id==10,'asleep: no early switch')
-- Game naming the enemy itself is ignored.
r=run{game=mob}
ok(r.readings.game==nil,'self target ignored')
-- Out of range candidate is never faced.
r=run{candidates={{id=20,x=100,y=0}}}
ok(r.readings.facing==nil,'facing_range')
-- Nearest faced candidate wins.
local near={id=21,x=3,y=0}
r=run{candidates={east,near}}
ok(r.readings.facing.id==21,'nearest faced')
-- Describe line is ASCII and complete.
local m2={face_id=10,face_since=90}
local line=R.describe(run{hit={id=10,time=98.8},game=east,memo=m2},function(id) return ({[10]='Myrr'})[id] or '?' end,' (ti 7)')
ok(line=='hit Myrr 1.2s 0deg | game Myrr (ti 7) | face Myrr > Myrr (hit)',line)
line=R.describe(run{memo={}},function(id) return ({[10]='Myrr'})[id] or '?' end)
ok(line:find('face Myrr?',1,true),'unsteady facing marked with ?')
ok(not line:find('[\128-\255]'),'ascii')
print('target_resolver_spec: '..checks..' checks passed')
