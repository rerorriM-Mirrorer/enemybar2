local ffxi_gauge = require('ffxiGauge')
local health_motion = require('healthMotion')
local distance_display = require('distanceDisplay')

-- Meta class
bars = {x_res = windower.get_windower_settings().ui_x_res,y_res = windower.get_windower_settings().ui_y_res}

-- A: Target1 target-switch animation. When the "enemy's target" name changes
-- (or appears), the new name fades in while sliding up into place.
-- enemybar2.lua copies the saved settings in here; these are the defaults.
bars.switch_fade = {
    enabled = true,  -- target_switch_fade on/off
    duration = 0.3,  -- seconds for the fade (target_switch_duration)
    slide = 4,       -- pixels the new name rises while fading in
}
bars.clock = function() return os.clock() end

-- A: Target2 bar fade-in (A 2026-12-13: "all of the target bars fade in the
-- same way"). A bar fades in when it appears and, except aggro rows (which
-- re-sort by HP every frame), when it starts showing a different enemy.
-- Per bar: fade_in (default on) and fade_in_duration (seconds, default 0.3).
-- Images keep the alpha the gauge last wrote; the fade multiplies it, and
-- fade_memory remembers that base so a value we wrote is never faded twice.
local fade_memory = setmetatable({}, {__mode='k'})
local function fade_images(o)
	local list = {}
	if o.gauge then
		local g = o.gauge
		for _,group in ipairs({g.trough or {}, g.trail or {}, g.trail_glow or {}, g.fill or {}, g.critical_fill or {}, g.heal_glow or {}}) do
			for _,p in ipairs(group) do list[#list+1] = p end
		end
	else
		list = {o.left_cap_image, o.background_body_image, o.foreground_body_image, o.right_cap_image}
	end
	list[#list+1] = o.target_indicator_image
	list[#list+1] = o.target_status_image
	-- The enemy's-target name and arrow fade with the bar too; their own switch
	-- fade writes a fresh alpha each frame, which the memory below respects.
	list[#list+1] = o.attention_arrow_image
	list[#list+1] = o.target_name_text
	return list
end
local function set_text_alpha(o, k)
	o.name_text:alpha(math.floor(255*k+.5))
	o.name_text:stroke_alpha(math.floor(180*k+.5))
	o.action_text:alpha(math.floor(255*k+.5))
	o.action_text:stroke_alpha(math.floor(180*k+.5))
	-- A 2026-12-13 (Test25): the distance number's dark outline sometimes went
	-- missing after a fade, so the fade no longer touches that outline at all;
	-- only the number itself fades. If the outline still vanishes, the cause is
	-- elsewhere (Unknown).
	o.distance_text:alpha(math.floor(255*k+.5))
end
local function write_fade(o, k)
	for _,p in ipairs(fade_images(o)) do
		local current = p:alpha() or 255
		local mem = fade_memory[p]
		local base = (mem and mem.written == current) and mem.base or current
		local written = math.floor(base*k+.5)
		p:alpha(written)
		fade_memory[p] = k < 1 and {base=base, written=written} or nil
	end
	set_text_alpha(o, k)
	o.target_name_text:stroke_alpha(math.floor(180*k+.5))
end
-- Starts a fade from transparent.
function bars.start_fade(o)
	if o.fade_in and o.fade_duration > 0 then o.fade_at = bars.clock() end
end
-- Call once per frame after the bar has been laid out for that frame.
function bars.apply_fade(o)
	if not o or not o.fade_at then return end
	local k = math.min(1, (bars.clock()-o.fade_at)/o.fade_duration)
	write_fade(o, 1-(1-k)*(1-k))
	if k >= 1 then o.fade_at = nil end
end
local function finish_fade(o)
	if o.fade_at then o.fade_at = nil; write_fade(o, 1) end
end

-- Base class method new

function bars.new(bar_settings, main_bar)
   local o = {}
   o.main_bar = main_bar == true
   o.skin = bar_settings.skin or 'classic'
   o.background_alpha = bar_settings.background_alpha or 128
   o.animation_duration = bar_settings.animation_duration or 0.18
   o.damage_trail = bar_settings.damage_trail ~= false
   o.trail_delay = bar_settings.trail_delay or 1.5
   o.trail_duration = bar_settings.trail_duration or .45
   o.trail_color = bar_settings.trail_color
   o.ghost_hit = bar_settings.ghost_hit
   o.ghost_options = bar_settings
   o.bold = bar_settings.bold ~= false
   o.italic = bar_settings.italic ~= false
   o.effects = (bar_settings.healing_effect or bar_settings.text_effect or bar_settings.hit_shake or bar_settings.low_hp_pulse) and bar_settings or nil
   o.width = bar_settings.width
   o.color = bar_settings.color
   o.font = bar_settings.font
   o.font_size = bar_settings.font_size
   o.distance_near = bar_settings.distance_near or 22
   o.distance_far = bar_settings.distance_far or 30
   o.distance_close_x = bar_settings.distance_close_x or 2
   o.distance_close_y = bar_settings.distance_close_y or 1
   o.distance_style = bar_settings.distance_style or 'distanceplus'
   o.distance_x = bar_settings.distance_x or 0
   o.distance_y = bar_settings.distance_y or 0
   o.show_dist = bar_settings.show_dist
   o.show_target = bar_settings.show_target
   o.show_target_icon = bar_settings.show_target_icon
   o.show_action = bar_settings.show_action
   o.show_debuff = bar_settings.show_debuff
   o.fade_in = bar_settings.fade_in ~= false
   o.fade_duration = bar_settings.fade_in_duration or 0.3
   o.fade_on_change = true -- initialize_bars turns this off for aggro rows
   bars.initialize(o)
   bars.move(o, bar_settings.pos.x, bar_settings.pos.y)
   bars.hide(o)
   return o
end

function bars.destroy(o)
	if not o then return end
	o.target_indicator_image:destroy()
	if o.gauge then
		o.gauge:destroy()
	else
		o.left_cap_image:destroy()
		o.background_body_image:destroy()
		o.foreground_body_image:destroy()
		o.right_cap_image:destroy()
	end
	o.name_text:destroy()
	o.action_text:destroy()
	o.attention_arrow_image:destroy()
	o.target_name_text:destroy()
	o.distance_text:destroy()
	o.target_status_image:destroy()
end

function bars.initialize(o)
	o.target_indicator_image = images.new({
			pos = {x=0,y=0},
			visible = true,
			color = {alpha=o.color.alpha,red=255,green=50,blue=50},
			size = {width=12,height=12},
			texture = {path=windower.addon_path.. 'target.png',fit=true},
			repeatable = {x=1,y=1},
			draggable = false
		})
	if o.skin == 'ffxi' then
		o.gauge = ffxi_gauge.new(o.width, o.color, {
            background_alpha=o.background_alpha, animation_duration=o.animation_duration,
            damage_trail=o.damage_trail,trail_delay=o.trail_delay,
            trail_duration=o.trail_duration,trail_color=o.trail_color,effects=o.effects,ghost_hit=o.ghost_hit,ghost_options=o.ghost_options,
            main_bar=o.main_bar})
	else
		o.left_cap_image = images.new({
				pos = {x=0,y=0},
				visible = true,
				color = {alpha=o.color.alpha,red=o.color.red,green=o.color.green,blue=o.color.blue},
				size = {width=1,height=12},
				texture = {path=windower.addon_path.. 'bg_cap.png',fit=true},
				repeatable = {x=1,y=1},
				draggable = false
			})
		o.background_body_image = images.new({
				pos = {x=0,y=0},
				visible = true,
				color = {alpha=o.color.alpha,red=o.color.red,green=o.color.green,blue=o.color.blue},
				size = {width=o.width,height=12},
				texture = {path=windower.addon_path.. 'bg_body.png',fit=true},
				repeatable = {x=1,y=1},
				draggable = false
			})
		o.foreground_body_image = images.new({
				pos = {x=0,y=0},
				visible = true,
				color = {alpha=o.color.alpha,red=o.color.red,green=o.color.green,blue=o.color.blue},
				size = {width=o.width,height=12},
				texture = {path=windower.addon_path.. 'fg_body.png',fit=true},
				repeatable = {x=1,y=1},
				draggable = false
			})
		o.right_cap_image = images.new({
				pos = {x=0,y=0},
				visible = true,
				color = {alpha=o.color.alpha,red=o.color.red/2,green=o.color.green/2,blue=o.color.blue/2},
				size = {width=1,height=12},
				texture = {path=windower.addon_path.. 'bg_cap.png',fit=true},
				repeatable = {x=1,y=1},
				draggable = false
			})
	end
	local stroke = o.gauge and 12 or 50
	o.name_text = texts.new('${name|(Name)}: ${hpp|(100)}%', {
			pos = {x=0,y=0},
			text = { size=o.font_size,font=o.font,stroke={width=2,alpha=180,red=stroke,green=stroke,blue=stroke}},
			flags = {bold=o.bold,draggable=false,italic=o.italic},
			bg = {visible=false}
		})
	o.action_text = texts.new('${action|(Action)}', {
			pos = {x=0,y=0},
			text = { size=o.font_size*0.8,font=o.font,stroke={width=2,alpha=180,red=stroke,green=stroke,blue=stroke}},
			flags = {bold=o.bold,draggable=false,right=true},
			bg = {visible=false}
		})
	o.attention_arrow_image = images.new({
			pos = {x=0,y=0},
			visible = true,
			color = {alpha=o.color.alpha,red=o.color.red,green=o.color.green,blue=o.color.blue},
			size = {width=12,height=12},
			texture = {path=windower.addon_path.. 'attention.png',fit=true},
			repeatable = {x=1,y=1},
			draggable = false
		})
	o.target_name_text = texts.new('${pc|(Target)}', {
			pos = {x=0,y=0},
			text = { size=o.font_size,font=o.font,stroke={width=2,alpha=180,red=stroke,green=stroke,blue=stroke}},
			flags = {bold=o.bold,draggable=false},
			bg = {visible=false}
		})
    o.distance_appearance=distance_display.text_style(o)
    local d=o.distance_appearance
    o.distance_text = texts.new('${dist|(--)}', {
            pos={x=0,y=0},
            text={size=d.size,font=d.font,stroke=d.stroke},
            flags={bold=d.bold,italic=d.italic,draggable=false,right=true},
            bg={visible=false}
        })
	o.target_status_image = images.new({
			pos = {x=0,y=0},
			visible = true,
			size = {width=18,height=12},
			texture = {path=windower.addon_path.. 'icons/sleep.png',fit=true},
			repeatable = {x=1,y=1},
			draggable = false
		})
end

function bars.move(o,x,y)
	if not o then return end
	o.x = x
	o.y = y
	o.target_indicator_image:pos(x-16,y)
	if o.gauge then
		o.gauge:move(x,y)
	else
		o.left_cap_image:pos(x,y)
		o.background_body_image:pos(x+1,y)
		o.foreground_body_image:pos(x+1,y)
		o.right_cap_image:pos(x+1+o.width,y)
	end
	o.name_text:pos(x+math.floor(o.width/100), y+3+(14-o.font_size)/4)
	o.action_text:pos(-(bars.x_res-(x+o.width-math.floor(o.width/100))),y-o.font_size+2)
	o.attention_arrow_image:pos(x+o.width+8, y)
	o.enmity_x,o.enmity_y = x+o.width+24,y-math.floor(o.font_size/2)+2
	o.target_name_text:pos(o.enmity_x,o.enmity_y)
	bars.position_distance(o)
	o.target_status_image:pos(x+o.width + 4, y)
end

-- Nest the number in the gauge's right tip. Use actual text height so both
-- font choices stay centered; offsets are relative to this moving anchor.
function bars.position_distance(o)
    local right=o.x+o.width-8+o.distance_x
    local width,height=o.distance_text:extents()
    height=height or o.distance_appearance.size
    -- Compensate half of the extra width: the larger glyphs expand about
    -- the normal text center instead of growing entirely toward the left.
    if o.distance_close then
        right=right+(width-(o.distance_base_width or width))/2+o.distance_close_x
    end
    local nudge_y=o.distance_close and o.distance_close_y or 0
    o.distance_text:pos(right-bars.x_res,o.y+5.5-height/2+o.distance_y+nudge_y)
    -- Action text keeps its own row above the bar.
    local action_right=o.x+o.width-math.floor(o.width/100)
    o.action_text:pos(action_right-bars.x_res,o.y-o.font_size+2)
end

function bars.update_distance(o,value)
    o.distance_value=value
    local label=value and string.format('%.1f',value) or '--'
    o.distance_text.dist=label
    local base_size=o.distance_appearance.size
    local color,size,close=distance_display.style(value,base_size,o.distance_near,o.distance_far)
    o.distance_close=close
    o.distance_text:color(color[1],color[2],color[3])
    -- Measure the base label only when its characters or emphasis changes.
    -- No repeated font-size toggles are needed while the readout is unchanged.
    if o.distance_label~=label or o.distance_font_size~=size then
        o.distance_text:size(base_size)
        o.distance_base_width=o.distance_text:extents()
        if size~=base_size then o.distance_text:size(size) end
        o.distance_font_size=size;o.distance_label=label
    end
    bars.position_distance(o)
end

function bars.show(o)
	if not o then return end
	if not o.shown then o.shown = true; bars.start_fade(o) end
	if o.show_dist then	o.distance_text:show() end
	if o.gauge then
		o.gauge:show()
	else
		o.left_cap_image:show()
		o.background_body_image:show()
		o.foreground_body_image:show()
		o.right_cap_image:show()
	end
	o.name_text:show()
    bars.refresh_text(o)
end

function bars.hide(o)
	if not o then return end
	finish_fade(o)
	o.shown = false
    o.target_id = nil
    o.enmity_mob, o.enmity_name, o.enmity_at = nil, nil, nil
	o.distance_text:hide()
	o.target_indicator_image:hide()
	if o.gauge then
		o.gauge:hide()
	else
		o.left_cap_image:hide()
		o.background_body_image:hide()
		o.foreground_body_image:hide()
		o.right_cap_image:hide()
	end
	o.name_text:hide()
	o.action_text:hide()
	o.attention_arrow_image:hide()
	o.target_name_text:hide()
	o.target_status_image:hide()
end

function bars.set_value(o, v, immediate)
	if not o then return end
	if o.gauge then
		o.gauge:set_value(v, immediate)
	else
		o.foreground_body_image:width(v*o.width)
		o.background_body_image:width(o.width)
	end
end

function bars.set_name_color(o, color)
	if not o then return end
    o.name_color=color
    bars.refresh_text(o)
	o.action_text:color(color.red, color.green, color.blue)
end

function bars.refresh_text(o)
    local color=o.name_color or {red=255,green=255,blue=255}
    if o.gauge and o.gauge.motion then
        local feedback=o.gauge.motion:sample()
        o.name_text.hpp=math.floor(feedback.text_value*100+.5)
        -- A: brighter text-only healing flash sampled from the upper reference swatch.
        local flash=feedback.flash_kind=='heal' and {red=53,green=242,blue=100} or
            (o.trail_color or {red=167,green=57,blue=96})
        color=health_motion.mix(color,flash,feedback.flash)
    end
    o.name_text:color(color.red,color.green,color.blue)
end

function bars.update_target(o, name, hpp, dist, target_type, target_id)
	if not o then return end
	o.name_text.name = name
	o.name_text.hpp = hpp
    local identity = target_id or name
    -- A: Target2. A visible bar switching to a different enemy fades in again.
    if o.fade_on_change and o.target_id ~= nil and o.target_id ~= identity and o.shown then bars.start_fade(o) end
    -- Keep death timing separate from target_id: hide clears rendering identity.
    if hpp==0 then
        if o.death_id~=identity then o.death_id,o.death_at=identity,os.clock() end
    else o.death_id,o.death_at=nil,nil end
	bars.set_value(o, hpp/100, o.target_id ~= identity)
    o.target_id = identity
    bars.refresh_text(o)

	bars.update_distance(o,dist)

	if target_type == 1 and o.show_target_icon then
		o.target_indicator_image:color(255,100,100,255)
		o.target_indicator_image:show()
	elseif target_type == 2 and o.show_target_icon then
		o.target_indicator_image:color(100,100,255,255)
		o.target_indicator_image:show()
	else
		o.target_indicator_image:hide()
	end
end

function bars.update_action(o, a, debug)
	if not o then return end
	if a and o.show_action then
		o.action_text.action = a
		o.action_text:show()
	else
		-- hide action text
		o.action_text:hide()
	end
end

-- Applies the switch fade for this frame: k runs 0..1 over the duration.
local function apply_switch_fade(o)
	local fade = bars.switch_fade
	local k = 1
	if o.enmity_at and fade.enabled and fade.duration > 0 then
		k = math.min(1, (bars.clock()-o.enmity_at)/fade.duration)
	end
	if k >= 1 then o.enmity_at = nil end
	local eased = 1-(1-k)*(1-k) -- quick start, gentle landing
	local base = o.color.alpha or 255
	o.target_name_text:alpha(math.floor(255*eased+.5))
	o.target_name_text:stroke_alpha(math.floor(180*eased+.5))
	o.attention_arrow_image:alpha(math.floor(base*eased+.5))
	if o.enmity_x then
		o.target_name_text:pos(o.enmity_x, o.enmity_y+math.floor((1-eased)*(fade.slide or 0)+.5))
	end
end

function bars.update_enmity(o, name, color)
	if not o then return end
	if name and o.show_target then
		if color then
			o.attention_arrow_image:color(color.red, color.green, color.blue)
			o.target_name_text:color(color.red, color.green, color.blue)
		end
		-- A: the same enemy getting a new target name (or one appearing from
		-- nothing) starts the switch fade. A row that now shows a different
		-- enemy (aggro rows re-sort by HP) just snaps, like the rest of the row.
		if o.enmity_mob ~= o.target_id then
			o.enmity_mob, o.enmity_name, o.enmity_at = o.target_id, name, nil
		elseif o.enmity_name ~= name then
			o.enmity_at = bars.switch_fade.enabled and bars.clock() or nil
			o.enmity_name = name
		end
		o.target_name_text.pc = name
		apply_switch_fade(o)
		o.target_name_text:show()
		o.attention_arrow_image:show()
	else
		-- Remember the enemy: when it gains a target name, the name fades in.
		o.enmity_mob, o.enmity_name, o.enmity_at = o.target_id, nil, nil
		o.target_name_text:hide()
		o.attention_arrow_image:hide()
	end
end

function bars.update_status(o, status)
	if not o then return end
	if status and o.show_debuff then
		for id,effect in pairs(status) do
			if S{2,19}:contains(id) then
				--sleep
				o.target_status_image:path(windower.addon_path.. 'icons/sleep.png')
				o.target_status_image:show()
				o.attention_arrow_image:hide()
				o.target_name_text:hide()
				return
			elseif id == 7 then
				-- petrification
				o.target_status_image:path(windower.addon_path.. 'icons/petrified.png')
				o.target_status_image:show()
				o.attention_arrow_image:hide()
				o.target_name_text:hide()
				return
			elseif id == 11 then
				--bind
				o.target_status_image:path(windower.addon_path.. 'icons/bound.png')
				o.target_status_image:show()
				o.attention_arrow_image:hide()
				o.target_name_text:hide()
				return
			elseif id == 28 then
				-- terror
				o.target_status_image:path(windower.addon_path.. 'icons/terror.png')
				o.target_status_image:show()
				o.attention_arrow_image:hide()
				o.target_name_text:hide()
				return
			end
		end
	end
	o.target_status_image:hide()
end

local function gauge_hover(o, x, y)
	if o.gauge then return o.gauge:hover(x,y) end
	return o.foreground_body_image:hover(x,y) or
	       o.background_body_image:hover(x,y) or
	       o.left_cap_image:hover(x,y) or o.right_cap_image:hover(x,y)
end

function bars.hover(o, x, y)
	if not o then return false end
	return gauge_hover(o,x,y) or
		   o.distance_text:hover(x,y) or
		   o.target_indicator_image:hover(x,y) or
		   o.name_text:hover(x,y) or
		   o.action_text:hover(x,y) or
		   o.attention_arrow_image:hover(x,y) or
		   o.target_name_text:hover(x,y) or
		   o.target_status_image:hover(x,y)
end
