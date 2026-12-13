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
    return R.resolve(t)
end

-- 1. Fresh hit on the character it faces.
local r=run{hit={id=10,time=99}}
ok(r.id==10 and r.source=='hit','fresh faced hit wins')
-- Hit agrees with game.
r=run{hit={id=10,time=99},game=east}
ok(r.id==10 and r.source=='hit','hit and game agree')
-- Game names someone else, but the enemy hasn't turned yet: keep the hit.
r=run{hit={id=10,time=99},game=west}
ok(r.id==10 and r.source=='hit','game switch not yet faced keeps hit')
-- Enemy has turned to the new game target: switch early.
local turned={id=1,x=0,y=0,facing=facing_to(0,0,0,10),status=1}
r=run{mob=turned,hit={id=10,time=99},game=north}
ok(r.id==12 and r.source=='game','turned to new game target switches before next hit')
-- 2. Stale hit falls to game.
r=run{hit={id=10,time=90},game=east}
ok(r.id==10 and r.source=='game','stale hit -> game')
-- Fresh hit but enemy no longer faces that character and no game: held/facing.
r=run{mob=turned,hit={id=10,time=99}}
ok(r.id==12 and r.source=='facing','faces someone else, engaged -> facing')
-- 3. Previous answer held while faced.
r=run{previous={id=10}}
ok(r.id==10 and r.source=='held','held while still faced')
-- Not engaged, facing someone it never acted on: no answer.
r=run{mob={id=1,x=0,y=0,facing=mob.facing,status=0}}
ok(r.id==nil,'idle enemy facing someone is not a target')
-- Can't turn (asleep): last hit kept even though not faced.
r=run{mob=turned,hit={id=10,time=99},can_turn=false}
ok(r.id==10 and r.source=='hit','asleep keeps hit without facing')
-- Can't turn and game differs: game does not steal it early.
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
local line=R.describe(run{hit={id=10,time=98.8},game=east},function(id) return ({[10]='Myrr'})[id] or '?' end)
ok(line=='hit Myrr 1.2s | game Myrr | face Myrr > Myrr (hit)',line)
ok(not line:find('[\128-\255]'),'ascii')
print('target_resolver_spec: '..checks..' checks passed')
