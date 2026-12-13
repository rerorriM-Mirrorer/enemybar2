-- A: preview bars have separate identities/lifetimes from combat bars.
local preview={}
local animation_settings=require('animationSettings')
local ghost_motion=require('ghostMotion')
local active
local function copy(t)
    local out={}
    for k,v in pairs(t) do out[k]=type(v)=='table' and copy(v) or v end
    return out
end
function preview.clear()
    if active then bars.destroy(active.bar);active=nil end
end
function preview.start(frame,x,y,hpp,mode,main_bar)
    preview.clear()
    local options=copy(frame)
    mode=mode or (hpp and 'hp' or 'ghost')
    options.pos={x=x,y=y};options.ghost_hit=mode=='ghost' or mode=='kill'
    if mode=='spark' then options.death_spark=true end
    local label=({hp='HP Preview',ghost='Ghost Preview',heal='Healing Preview',kill='Killing Hit Preview',spark='Death Sparkle Preview',
        switch='Target Switch Preview',fade='Fade-in Preview'})[mode]
    options.show_dist,options.show_target,options.show_target_icon=false,mode=='switch',false
    -- A: Target2. HP/ghost/kill previews start fully visible so their timing is
    -- judged on its own; the fade-in shows on 'switch' and its own 'fade' preview.
    options.fade_in=(mode=='switch' or mode=='fade') and frame.fade_in~=false
    options.show_action,options.show_debuff=false,false
    local b=bars.new(options,main_bar~=false)
    local death=mode=='kill' or mode=='spark'
    if mode=='fade' then
        bars.update_target(b,label,72,0,nil,'preview')
        active={bar=b,expires=os.clock()+preview.FadeCycles*(preview.FadeShown+preview.FadeHidden),
            fade_start=os.clock()}
        preview.update()
        return
    end
    if mode=='switch' then
        -- A: Target1. The target name changes every SwitchEvery seconds so the
        -- fade can be judged without a fight; the bar itself stays still.
        bars.update_target(b,label,64,0,nil,'preview')
        bars.show(b)
        active={bar=b,expires=os.clock()+preview.SwitchCount*preview.SwitchEvery+.5,switch_start=os.clock()}
        preview.update()
        return
    end
    local initial=mode=='heal' and 35 or (death and 20 or 100)
    -- A ghost preview must exceed the default 89-point threshold: 100%->5% unless chosen.
    local final=mode=='heal' and 85 or (death and 0 or (hpp or (mode=='ghost' and 5 or 20)))
    bars.update_target(b,label,initial,0,nil,'preview')
    bars.show(b)
    bars.update_target(b,label,final,0,nil,'preview')
    local duration=ghost_motion.duration(animation_settings.snapshot(options))
    local lifetime=mode=='hp' and 8 or math.max(duration,(options.trail_delay or 1.5)+(options.trail_duration or .45),options.heal_duration or .35,
        .15+(options.death_spark_duration or .2))+.3
    active={bar=b,expires=os.clock()+lifetime}
end
-- Tunables for `preview switch`: names shown in turn, seconds each, how many.
preview.SwitchNames={'Clairvaux','Myrr','Cioara'}
preview.SwitchEvery=1.5 -- seconds per name
preview.SwitchCount=4   -- names shown before the preview closes
-- Tunables for `preview fade`: the bar appears FadeCycles times.
preview.FadeShown=1.5   -- seconds visible each time
preview.FadeHidden=0.6  -- seconds hidden between appearances
preview.FadeCycles=3
local switch_colors={{red=102,green=255,blue=255},{red=102,green=255,blue=255},{red=255,green=255,blue=255}}
function preview.update()
    if not active then return end
    if os.clock()>=active.expires then preview.clear();return end
    if active.fade_start then
        local t=(os.clock()-active.fade_start)%(preview.FadeShown+preview.FadeHidden)
        if t<preview.FadeShown then
            bars.show(active.bar);bars.update_target(active.bar,'Fade-in Preview',72,0,nil,'preview')
            bars.apply_fade(active.bar)
        else bars.hide(active.bar) end
        return
    end
    bars.show(active.bar)
    if active.switch_start then
        local step=math.floor((os.clock()-active.switch_start)/preview.SwitchEvery)
        local i=step%#preview.SwitchNames+1
        bars.update_enmity(active.bar,preview.SwitchNames[i],switch_colors[i])
    end
    bars.apply_fade(active.bar)
end
return preview
