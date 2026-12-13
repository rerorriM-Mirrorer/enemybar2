-- A: Target1 wiring checks: switch fade on the name line, hit recording from
-- action packets, the resolver glue in enemybar2.lua, the log and the commands.
package.path='./?.lua;'..package.path
local checks=0
local function ok(cond,msg) checks=checks+1;assert(cond,msg) end
function S(t)
    function t:contains(v) for _,x in ipairs(self) do if x==v then return true end end;return false end
    return t
end
function L(t) return t end
package.preload.chat=function() function string:color() return self end;return {} end

-- Minimal drawable mocks with the calls bars.lua makes.
local function drawable(kind)
    local d={kind=kind,_visible=false}
    function d:pos(x,y) self.x,self.y=x,y end
    function d:show() self._visible=true end
    function d:hide() self._visible=false end
    function d:color(r,g,b) self.rgb={r,g,b} end
    function d:alpha(a) if a then self.a=a end;return self.a end
    function d:stroke_alpha(a) self.sa=a end
    function d:destroy() self.dead=true end
    function d:size() end
    function d:extents() return 10,10 end
    function d:path() end
    function d:hover() return false end
    function d:text(t) self.body=t end
    return d
end
local entities,by_index={},{}
local logs={}
windower={addon_path='./tests_tmp/',get_windower_settings=function() return {ui_x_res=1280,ui_y_res=720} end,
    add_to_chat=function(_,s) logs[#logs+1]=s end,
    dir_exists=function() return true end,create_dir=function() end,
    ffxi={get_mob_by_id=function(id) return entities[id] end,get_mob_by_index=function(i) return by_index[i] end,
        get_player=function() return {name='Cioara'} end,get_mob_array=function() return entities end}}
images={new=function() return drawable('image') end}
texts={new=function() return drawable('text') end}
package.loaded.ffxiGauge={new=function()
    local g=drawable('gauge');function g:move() end;function g:set_value() end
    -- Parts start at the alpha the real gauge gives them (trough 255, fill 200).
    g.trough={drawable('image'),drawable('image')};g.trough[1].a=255;g.trough[2].a=255
    g.fill={drawable('image')};g.fill[1].a=200
    return g end}
require('bars')

-- 1. Switch fade --------------------------------------------------------------
local now=0
bars.clock=function() return now end
local b=bars.new({width=200,color={alpha=255,red=1,green=2,blue=3},font_size=10,pos={x=0,y=0},show_target=true,skin='ffxi'})
bars.update_target(b,'Mandragora',80,5,nil,500)
bars.update_enmity(b,'Myrr',{red=1,green=1,blue=1})
ok(b.target_name_text.a==255 and b.enmity_at==nil,'first name on a newly shown enemy snaps')
bars.update_enmity(b,'Clairvaux',{red=1,green=1,blue=1})
ok(b.enmity_at==0 and b.target_name_text.a==0,'target change starts the fade at alpha 0')
ok(b.target_name_text.y==b.enmity_y+4,'starts 4px below its place')
now=0.15;bars.update_enmity(b,'Clairvaux')
ok(b.target_name_text.a>0 and b.target_name_text.a<255,'mid fade')
now=0.31;bars.update_enmity(b,'Clairvaux')
ok(b.target_name_text.a==255 and b.target_name_text.y==b.enmity_y and b.enmity_at==nil,'fade finishes in place')
bars.update_enmity(b,nil)
ok(not b.target_name_text._visible,'no target hides the name')
now=1;bars.update_enmity(b,'Myrr')
ok(b.enmity_at==1,'same enemy regaining a target fades in')
now=2;bars.update_target(b,'Crawler',50,5,nil,501);bars.update_enmity(b,'Cioara')
ok(b.enmity_at==nil and b.target_name_text.a==255,'row now showing a different enemy snaps')
bars.switch_fade.enabled=false
bars.update_enmity(b,'Myrr')
ok(b.enmity_at==nil and b.target_name_text.a==255,'fade off: instant switch')
bars.switch_fade.enabled=true
bars.hide(b);ok(b.enmity_mob==nil,'hide forgets the enemy')

-- 1b. Bar fade-in ---------------------------------------------------------------
now=10
local fb=bars.new({width=200,color={alpha=255,red=1,green=2,blue=3},font_size=10,pos={x=0,y=0},show_target=true,skin='ffxi'})
ok(fb.fade_in and fb.fade_duration==0.3,'fade_in on by default')
bars.show(fb);bars.update_target(fb,'Mandragora',80,5,nil,600);bars.apply_fade(fb)
ok(fb.gauge.trough[1].a==0 and fb.gauge.fill[1].a==0 and fb.name_text.a==0,'bar starts transparent')
now=10.15;bars.show(fb);bars.apply_fade(fb)
local mid=fb.gauge.fill[1].a
ok(mid>0 and mid<200 and fb.gauge.trough[1].a>mid,'mid fade keeps each part relative to its own alpha')
-- The gauge rewrites the fill alpha this frame (as the real one does with effects): still faded from 200.
fb.gauge.fill[1].a=200;now=10.2;bars.apply_fade(fb)
ok(fb.gauge.fill[1].a<200 and fb.gauge.fill[1].a>mid,'fresh gauge writes are faded, not compounded')
now=10.31;bars.show(fb);bars.apply_fade(fb)
ok(fb.gauge.fill[1].a==200 and fb.gauge.trough[1].a==255 and fb.name_text.a==255 and fb.fade_at==nil,'ends at the original alphas')
bars.show(fb);ok(fb.fade_at==nil,'staying visible does not fade again')
-- Main bar switching to another enemy fades again; an aggro row does not.
now=11;bars.update_target(fb,'Crawler',60,5,nil,601);ok(fb.fade_at==11,'new enemy fades in')
now=12;bars.apply_fade(fb)
local row=bars.new({width=200,color={alpha=255,red=1,green=2,blue=3},font_size=10,pos={x=0,y=0},skin='ffxi'})
row.fade_on_change=false
bars.show(row);bars.update_target(row,'A',50,5,nil,700);now=13;bars.apply_fade(row)
bars.update_target(row,'B',40,5,nil,701);ok(row.fade_at==nil,'aggro row re-sort does not fade')
-- Hiding mid-fade restores alphas; next appearance fades from zero again.
bars.hide(row);bars.show(row);bars.update_target(row,'B',40,5,nil,701);now=13.1;bars.apply_fade(row)
bars.hide(row)
ok(row.gauge.fill[1].a==200 and row.gauge.trough[1].a==255,'hide mid-fade restores original alphas')
-- fade_in off: no fade at all.
local off=bars.new({width=200,color={alpha=255,red=1,green=2,blue=3},font_size=10,pos={x=0,y=0},skin='ffxi',fade_in=false})
bars.show(off);ok(off.fade_at==nil,'fade_in off')

-- 2. Hit recording from action packets ---------------------------------------
res={spells={},items={},monster_abilities={},job_abilities={},weapon_skills={}}
package.loaded.resources=res
party_members={[100]={is_pc=true,party=1},[101]={is_pc=true,party=1}}
function is_party_member_or_pet(id) return party_members[id]~=nil,1 end
function is_npc(id) return id>=0x01000000 end
require('actionTracking')
local mob_id=0x01000005
track_enmity({actor_id=mob_id,targets={{id=100},{id=101}}})
ok(tracked_victim[mob_id].id==100,'enemy action records its first target')
track_enmity({actor_id=100,targets={{id=mob_id}}})
ok(tracked_victim[mob_id].id==100,'party member acting on the enemy is not an enemy hit')
track_enmity({actor_id=mob_id,targets={{id=mob_id}}})
ok(tracked_victim[mob_id].id==100,'enemy self-buff leaves the hit alone')
track_enmity({actor_id=mob_id,targets={{id=101}}})
ok(tracked_victim[mob_id].id==101,'new victim replaces old')
reset_tracked_actions();ok(next(tracked_victim)==nil,'reset clears hits')

-- 3. Resolver glue in enemybar2.lua --------------------------------------------
local source=assert(io.open('enemybar2.lua')):read('*a')
local first=assert(source:find('-- A: Target1 helpers',1,true))
local last=assert(source:find('-- sort by hpp (lowest -> highest)',first,true))
local cmd_first=assert(source:find('-- Global targeting commands.',1,true))
local cmd_last=assert(source:find('function handle_command(c, ...)',cmd_first,true))
settings=require('defaultPreset')()
function settings:save() self.saved=(self.saved or 0)+1 end
function normalize_boolean(v)
    v=v:lower();if v=='on' then return true elseif v=='off' then return false end
end
local prelude=[[local target_resolver=require('targetResolver')
local target_state={memo={},log={},cache={},why_lines={},frame=1}
local why_text
local state={why=true,in_cs=false}
player_id=100
]]
local chunk=assert(loadstring(prelude..source:sub(first,last-1)..source:sub(cmd_first,cmd_last-1)..
    '\nreturn {state=state,target_state=target_state,handle=handle_target_command,tick=target_tick}'))
local env=chunk()
os.execute('mkdir -p tests_tmp/data/logs')
local function facing_to(x,y,tx,ty) return -math.atan2(ty-y,tx-x) end
entities[100]={id=100,index=1,name='Myrr',x=10,y=0,hpp=100}
entities[101]={id=101,index=2,name='Clairvaux',x=0,y=10,hpp=100}
by_index[1],by_index[2]=entities[100],entities[101]
local mob={id=mob_id,index=50,name='Mandragora',x=0,y=0,facing=facing_to(0,0,10,0),status=1,hpp=90,
    spawn_type=16,target_index=2,distance=25}
entities[mob_id]=mob;by_index[50]=mob
-- A controlled clock for the glue (it reads os.clock).
local real_clock=os.clock
local clock=500;os.clock=function() return clock end
local function frame(t) clock=t;env.target_state.frame=env.target_state.frame+1 end
-- Game says Clairvaux but the enemy still faces Myrr, whom it just hit: keep Myrr.
tracked_victim[mob_id]={id=100,time=499.5}
local r=resolve_enemy_target(mob)
ok(r.id==100 and r.source=='hit','glue: fresh hit')
ok(env.target_state.why_lines[1]:find('Mandragora: hit Myrr 0.5s 0deg | game Clairvaux (ti 2)',1,true),'why line with ti: '..env.target_state.why_lines[1])
ok(resolve_enemy_target(mob)==r,'cached within a frame')
-- Turns to Clairvaux and stays turned 0.6 s: the game target wins before the next hit.
frame(500.1);mob.facing=facing_to(0,0,0,10)
r=resolve_enemy_target(mob);ok(r.id==100,'turn not steady yet')
frame(500.7);r=resolve_enemy_target(mob)
ok(r.id==101 and r.source=='game','glue: steady turn to the game target')
-- Unengaged, no hit: holds the last answer while facing it.
frame(510);mob.status=0;tracked_victim[mob_id]=nil
r=resolve_enemy_target(mob)
ok(r.id==101 and r.source=='held','idle: holds last answer while facing')
-- Asleep (party Sleep landed): facing ignored, last answer kept.
frame(511);mob.facing=facing_to(0,0,-10,0);tracked_debuff[mob_id]={[2]={}}
r=resolve_enemy_target(mob)
ok(r.id==101,'asleep keeps the last answer')
tracked_debuff[mob_id]=nil
-- target_index that does not resolve is reported as such.
frame(512);mob.target_index=77
r=resolve_enemy_target(mob)
ok(env.target_state.why_lines[#env.target_state.why_lines]:find('(ti 77 unresolved)',1,true),'unresolved ti shown')
mob.target_index=2
os.clock=real_clock
local log=assert(io.open('tests_tmp/data/logs/targets_Cioara.log')):read('*a')
ok(log:find('Mandragora #50 first seen (new): hit Myrr 0.5s 0deg | game Clairvaux (ti 2)',1,true),'log first seen')
ok(log:find('Mandragora #50 answer Myrr -> Clairvaux (game) [hit Myrr 90deg]',1,true),'log answer change with hit angle')
ok(log:find('Mandragora #50 hit Myrr -> none',1,true),'log hit change')
ok(log:find('Mandragora #50 target_index 2 -> 77 (not found)',1,true),'log ti change')
-- Log off writes nothing more.
settings.target_log=false
local size=#log
env.target_state.frame=env.target_state.frame+1;tracked_victim[mob_id]={id=100,time=os.clock()};mob.facing=facing_to(0,0,10,0);mob.status=1
resolve_enemy_target(mob)
ok(#assert(io.open('tests_tmp/data/logs/targets_Cioara.log')):read('*a')==size,'targetlog off')
settings.target_log=true
-- Tick: an engaged enemy targeting a party member joins the aggro rows before acting.
tracked_enmity={}
local other={id=0x01000009,index=60,name='Crawler',x=5,y=5,facing=0,status=1,hpp=100,spawn_type=16,target_index=1,distance=100}
entities[other.id]=other
env.tick()
ok(tracked_enmity[other.id] and tracked_enmity[other.id].pc==nil,'tick adds game-targeting enemy to aggro rows')
settings.target_mode='classic';tracked_enmity={};env.target_state.next_tick=nil
env.tick();ok(tracked_enmity[other.id]==nil,'classic mode adds nothing')
settings.target_mode='new'

-- 4. Commands ----------------------------------------------------------------
logs={}
ok(env.handle('targetmode',L{'classic'}) and settings.target_mode=='classic','targetmode classic')
ok(logs[#logs]:find('targetmode classic',1,true),'reported')
env.handle('targetmode',L{'new'});ok(settings.target_mode=='new','targetmode new')
env.handle('targetmode',L{'bogus'});ok(settings.target_mode=='new' and logs[#logs]:find('targetmode %[new|classic%]'),'bad mode refused')
env.handle('why',L{});ok(env.state.why==false,'why bare toggles')
env.handle('why',L{'on'});ok(env.state.why==true,'why on')
env.handle('targetlog',L{'off'});ok(settings.target_log==false,'targetlog off');env.handle('targetlog',L{'on'})
env.handle('target_facing_tolerance',L{'0.2'});ok(settings.target_facing_tolerance==0.2,'tolerance set')
env.handle('target_facing_tolerance',L{'5'});ok(settings.target_facing_tolerance==0.2,'tolerance range')
env.handle('target_hit_seconds',L{'6'});ok(settings.target_hit_seconds==6,'hit seconds')
env.handle('target_switch_fade',L{'off'});ok(settings.target_switch_fade==false and bars.switch_fade.enabled==false,'fade off')
env.handle('target_switch_fade',L{});ok(settings.target_switch_fade==true and bars.switch_fade.enabled,'fade bare toggles back on')
env.handle('target_switch_duration',L{'0.5'});ok(bars.switch_fade.duration==0.5,'duration')
ok(env.handle('status',L{})==false,'other commands pass through')
for _,line in ipairs(logs) do ok(not line:find('[\128-\255]'),'ascii chat') end
-- 5. preview switch (the real animationPreview path) --------------------------
local real_clock=os.clock
local t=100;os.clock=function() return t end;bars.clock=os.clock
local preview=require('animationPreview')
local frame=require('defaultPreset')().target_bar;frame.pos={x=0,y=0}
preview.start(frame,10,20,nil,'switch',true)
local real_update=bars.update_enmity
local shown,fades={},0
bars.update_enmity=function(o,name,color)
    real_update(o,name,color)
    if shown[#shown]~=name then shown[#shown+1]=name end
    if o.enmity_at==t then fades=fades+1 end
end
for step=1,7 do t=100+step*0.75;preview.update() end
bars.update_enmity=real_update
os.clock=real_clock
ok(table.concat(shown,',')=='Clairvaux,Myrr,Cioara,Clairvaux','preview cycles names: '..table.concat(shown,','))
ok(fades==3,'each change after the first fades: '..fades)
t=1e9;os.clock=function() return t end;preview.update();os.clock=real_clock
os.execute('rm -rf tests_tmp')
print('targeting_spec: '..checks..' checks passed')
