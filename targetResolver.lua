-- A: Target1 (2026-12-13). Works out whom an enemy is targeting from three
-- separate readings, so EnemyBar2 and (later) Trust can share one answer.
--
-- This file is plain Lua 5.1 with no Windower calls inside: the caller passes
-- the game data in. That keeps it testable offline and lets the same file be
-- copied into Trust unchanged (planned: cylibs/util/target_resolver.lua).
--
-- The three readings:
--   hit    - the last character this enemy acted on (melee round, TP move,
--            spell, including "readies"/"starts casting" packets), and how long ago.
--   game   - the game's own target field (mob.target_index), resolved to an entity.
--   facing - which candidate (party member or pet) the enemy is facing, within
--            facing_tolerance radians either side, nearest first.
local resolver={}

-- Tunables (all overridable per call through opts; enemybar2 saves them in settings).
resolver.defaults={
    facing_tolerance=0.15, -- radians either side of straight ahead (about 8.6 degrees)
    hit_seconds=4,         -- seconds a hit still counts as current
    facing_range=30,       -- yalms; candidates further away are never "faced"
}

-- Status ids that stop an enemy turning: sleep 2/19, petrify 7, stun 10, bind 11, terror 28.
-- (A 2026-11-24: skip facing for enemies that can't turn.)
resolver.no_turn_status={[2]=true,[19]=true,[7]=true,[10]=true,[11]=true,[28]=true}

local TWO_PI=2*math.pi

-- FFXI facing runs the opposite way to math.atan2: an entity with facing f looks
-- along (cos(-f), sin(-f)). This matches Trust's flanking_util (confirmed live).
-- Returns the absolute angle in radians (0..pi) between where `mob` looks and the
-- direction to `other`, or nil when either position is missing.
function resolver.facing_delta(mob,other)
    if not mob or not other or mob.facing==nil or mob.x==nil or other.x==nil then return nil end
    local dx,dy=other.x-mob.x,other.y-mob.y
    if dx*dx+dy*dy<1e-6 then return 0 end -- standing on top of each other
    local wanted=-math.atan2(dy,dx)
    -- Wrap the difference into 0..pi, so the seam at +/-pi causes no false misses.
    local d=(mob.facing-wanted)%TWO_PI
    if d>math.pi then d=TWO_PI-d end
    return d
end

-- True only when `other` is in FRONT of `mob` within the tolerance.
-- (The classic check folded the angle in half, so "directly away" also passed.)
function resolver.faces(mob,other,tolerance)
    local d=resolver.facing_delta(mob,other)
    return d~=nil and d<=(tolerance or resolver.defaults.facing_tolerance)
end

local function dist2(a,b)
    local dx,dy=a.x-b.x,a.y-b.y
    return dx*dx+dy*dy
end

-- The nearest candidate the enemy faces, or nil.
function resolver.faced(mob,candidates,tolerance,range)
    local best,best_d
    local max2=(range or resolver.defaults.facing_range)^2
    for _,c in ipairs(candidates or {}) do
        if c and c.x and c.id~=mob.id then
            local d=dist2(mob,c)
            if d<=max2 and resolver.faces(mob,c,tolerance) and (not best_d or d<best_d) then best,best_d=c,d end
        end
    end
    return best
end

-- input fields:
--   mob        the enemy entity (needs id, x, y, facing; status 1 = engaged)
--   now        seconds (any clock, same one used for hit.time)
--   hit        {id=, time=} last character the enemy acted on, or nil
--   game       entity from mob.target_index, or nil when unset/unknown
--   previous   {id=} last answer for this enemy, or nil
--   candidates list of party members and pets (entities with id, x, y)
--   get        function(id) -> entity or nil, to look up hit/previous positions
--   can_turn   false while asleep/petrified/stunned/bound/terrorized
--   opts       optional {facing_tolerance=, hit_seconds=, facing_range=}
-- returns {id=, source='hit'|'game'|'held'|'facing'|nil, readings={...}}
function resolver.resolve(input)
    local opts=input.opts or {}
    local tol=opts.facing_tolerance or resolver.defaults.facing_tolerance
    local hit_seconds=opts.hit_seconds or resolver.defaults.hit_seconds
    local mob,get=input.mob,input.get or function() return nil end
    local can_turn=input.can_turn~=false
    local function facing_ok(entity)
        -- An enemy that can't turn keeps its last target; facing proves nothing then.
        if not can_turn then return true end
        return entity~=nil and resolver.faces(mob,entity,tol)
    end

    local readings={}
    local hit=input.hit
    if hit and hit.id then
        local age=input.now-(hit.time or input.now)
        local entity=get(hit.id)
        readings.hit={id=hit.id,age=age,fresh=age<=hit_seconds,faces=entity and resolver.faces(mob,entity,tol) or false}
    end
    local game=input.game
    if game and game.id and game.id~=mob.id then
        readings.game={id=game.id,faces=resolver.faces(mob,game,tol)}
    end
    local faced=resolver.faced(mob,input.candidates,tol,opts.facing_range)
    if faced then readings.facing={id=faced.id} end

    local result={readings=readings}
    local h,g=readings.hit,readings.game
    -- 1. A fresh hit, unless the game already names someone else the enemy has
    --    turned to face (the switch shows in target_index before the next hit lands).
    if h and h.fresh and facing_ok(get(h.id)) then
        if g and g.id~=h.id and can_turn and g.faces then
            result.id,result.source=g.id,'game'
        else
            result.id,result.source=h.id,'hit'
        end
    -- 2. The game's own target field.
    elseif g then
        result.id,result.source=g.id,'game'
    -- 3. Keep the last answer while the enemy still faces that character.
    elseif input.previous and input.previous.id and facing_ok(get(input.previous.id)) then
        result.id,result.source=input.previous.id,'held'
    -- 4. An engaged enemy facing a party member it hasn't acted on yet.
    elseif faced and mob.status==1 then
        result.id,result.source=faced.id,'facing'
    end
    return result
end

-- Short one-line summary for //eb why: "hit Myrr 1.2s | game Myrr | face Myrr > Myrr (hit)".
function resolver.describe(result,name_of)
    name_of=name_of or function(id) return tostring(id) end
    local r=result.readings or {}
    local parts={}
    if r.hit then
        parts[#parts+1]=string.format('hit %s %.1fs%s',name_of(r.hit.id),r.hit.age,r.hit.faces and '' or ' (not faced)')
    else parts[#parts+1]='hit -' end
    parts[#parts+1]=r.game and ('game '..name_of(r.game.id)) or 'game -'
    parts[#parts+1]=r.facing and ('face '..name_of(r.facing.id)) or 'face -'
    local answer=result.id and (name_of(result.id)..' ('..result.source..')') or 'none'
    return table.concat(parts,' | ')..' > '..answer
end

return resolver
