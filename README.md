# enemybar2

Native FFXI target, subtarget, focus and aggro health bars for Windower4. Current working test build: **Batch26 Target2 steadier targeting and bar fade-in, 1.1.1-a.20261213.26** (on top of the Batch24 known-good build on master). Read `TESTING.md` first for installation, current checks and the cumulative test record.

The complete install contains no `data` directory. Overlay its `enemybar2` folder onto the installed addon and reload. Existing saved character settings always take precedence. Fresh-install defaults now follow Cioara's supplied 2026-11-10 effective appearance; coordinates are derived from each client's UI dimensions, not copied from the uploaded character-specific XML.

## Who is the enemy targeting? (Batch24, Target1)

The small name to the right of a bar (turn it on with `//eb targetof on [bar]`) shows whom that enemy is attacking. In the new mode (default) EnemyBar2 works it out from three readings:

- **hit**: the party member or pet the enemy last acted on (a melee round, a TP move, a spell, including the "readies" and "starts casting" messages), counted as current for `target_hit_seconds` (default 4).
- **game**: the game's own target field for an engaged enemy (`target_index`), the same one Trust uses.
- **facing**: whom the enemy faces, within `target_facing_tolerance` radians either side (default 0.15, about 8.6 degrees). Only the front counts.

The answer is: a fresh hit on someone it still faces; but if the game already names someone else and the enemy has turned to face them, that person straight away. Otherwise the game target; otherwise the last answer while the enemy still faces that person; otherwise someone an engaged enemy faces. Enemies the party has put to sleep, petrified, stunned, bound or terrorized can't turn, so facing is ignored for them. In the new mode, engaged enemies whose game target is a party member also join the aggro rows before they act.

- `//eb targetmode classic` puts back the original behaviour (action packets plus the old "looking at" check); `//eb targetmode new` returns. Bare `//eb targetmode` reports.
- `//eb why` shows a debug box under the main bar with each enemy's three readings and the answer, for example `Mandragora: hit Myrr 1.2s | game Myrr | face Myrr > Myrr (hit)`. The box can be dragged.
- `//eb targetlog [on/off]` (default on) writes every change to `data/logs/targets_<character>.log` with times, so we can see which reading moves first when an enemy switches.
- `//eb target_switch_fade [on/off]` (default on) and `//eb target_switch_duration <seconds>` (default 0.3): when the same enemy's target changes, the new name fades in and rises 4 pixels into place. `//eb preview switch [bar]` cycles a few names so you can judge it.

`targetResolver.lua` has no Windower calls inside, so the same file can later be used by Trust.

### Steadier answers (Batch25, Target2)

After the first logs: a fresh hit now stands on its own, facing only counts once it has stayed on the same person for `target_facing_hold` seconds (default 0.6), and a name only goes blank after `target_blank_seconds` (default 1) with nothing supporting it. If the enemy steadily turns to someone else after its last hit, the name switches early (source `turning`). In `//eb why` a `?` after the facing name means it is not steady yet, and the game reading shows the raw `ti` number. The log adds `target_index` changes and, on each answer change, how far (in degrees) the enemy faced its last victim.

## Bar fade-in (Batch25)

Every bar fades in when it appears, and the target, subtarget and focus bars also fade in when they switch to a different enemy (aggro rows only when a row appears, since they re-sort by HP). On by default for every bar: `//eb fadein [on/off] [bar]`, `//eb fade_in_duration <seconds> [bar]` (default 0.3; 0 is instant). `//eb preview fade [bar]` shows a bar appearing three times. HP, ghost and kill previews still start fully visible so their timing can be judged on its own.

## Ghost-hit factory defaults from Cioara's main bar (Batch24)

Fresh installs (and `//eb defaults animations`) now use Cioara's main-bar ghost settings of 2026-12-13 on every bar: chunk alpha 100, no lift, 0.6 s hover, 0.3 s fade, glow 33 px and flares 60x33 px held for 10 s, threshold 89. Aggro rows stack downward and the subtarget bar shows its target's target, as on Cioara. Saved characters keep their own values.

## Cioara's November 10 factory defaults (Batch22)

Cioara's effective settings combine the uploaded `settings(20261110-095657).xml` `global` bar values with her `cioara` overrides. The baked factory preset now matches the changed preferences: aggro bars stack **up** every 20px; the main ghost begins with **0px vertical lift** and drifts **1px downward** during its fade; the main death sparkle's horizontal and vertical thickness caps are both **16px**; and the 800px main bar's 3840px-wide position moves from x1520 to **x1490**. The other bar colors, width, visible indicators, distance readout, animation/effect settings and native target suppression are retained. On smaller clients, initial positions still reflow relative to the UI rather than copying fixed 3840x2160 coordinates.

Already-saved character profiles win on ordinary reload, as before. To **adopt the entire new bar preset** for one character, including bar widths, visibility, colors, animation timings and placement, back up that character's `data/settings.xml` and run:

```text
//eb defaults profile
//eb defaults profile t
```

The first command resets all four bar groups for the current character and saves them; the second resets only its target group (other choices: `st`, `ft`, `a`). Neither modifies another character's settings or toggles the separately saved `hide_native_target` preference. Unlike `//eb defaults layout` (positions only) and `//eb defaults animations` (animation settings only), the profile command intentionally replaces existing bar preferences. Reload after applying it to confirm persistence.

## Native target hiding with cursor preserved (Batch21)

EnemyBar2 can now hide FFXI's original target bar while retaining the targeting arrow above the monster's head. This is **on by default**, including existing character profiles whose settings have no saved override. It never hides the EnemyBar2 bars and does not touch the native party or alliance lists.

**One-time dependency:** install the unchanged `hideparty_mem.dll` from [DSGarrett/HideParty](https://github.com/DSGarrett/HideParty) into `Windower/plugins/libs/`. That helper DLL gives Windower's Lua addon a way to locate the native target UI and change its visibility/text position. The companion `nativeTarget.lua` module is included with EnemyBar2. If the DLL is absent, the addon keeps rendering its own bars and leaves FFXI's native target display intact; the chat/status output explains the missing helper.

```text
//eb hidetarget on
//eb hidetarget off
//eb hidetarget
//eb status
```

Explicit on/off saves persistently; bare `hidetarget` toggles. `//eb native_target on/off` is an alias. To recover immediately, use `//eb hidetarget off`, `//lua unload enemybar2`, or remove the test build and reload the previous one. Normal unload, logout, zone transitions, and entering cutscenes restore the native target display if the original object is still valid. EnemyBar2 reapplies hiding after return to gameplay.

**Do not leave PTHud running simultaneously**: it also manipulates the target bar. If you keep HideParty for the party list, use `//hp show target` and `//hp hide party0` (plus party1/party2 if needed), **not** `//hp hide all`; otherwise HideParty can suppress the 3D cursor by hiding the target primitive's shared text/cursor flag. No changes to HideParty or its DLL were made.

This follows the documented approach of [DSGarrett/PTHud](https://github.com/DSGarrett/PTHud): hide the target background at render visibility byte `+0x69`, leave the cursor/text visibility byte `+0x6A` alone, and shift only the native text off-screen via its Y byte at `+0x4E`. Signature scanning is done once per zone instead of every rendered frame. It is a memory modification and requires live FFXI testing for current-client compatibility and restoration behavior.

## New factory appearance and layout (Batch22, updated from Batch20)

At 3840x2160, the 800px main target gauge sits at x1490/y80 (30px left of horizontal center), subtarget 400px at x1710/y100, aggro 200px at x2120/y100 stacking up by 20px, and focus 250px at x1780/y1800. The focus position is 5/6 of the UI height. Other top positions use the same small pixel offsets from the main center, including the aggro bar's rightward placement. Smaller client windows derive their own x coordinates; initial widths are capped to leave a 40px margin when necessary.

All four bars retain the FFXI skin and their existing role colors. Main uses Arial14 bold/italic, `distance_style default` with offsets -24/+9, target-of-target visible, and all of Cioara's large underbar, trail, flash and healing settings. Focus/subtarget/aggro retain their own inherited appearance and periods (.3s shared pulse). New ghosts hold vertical position during their .9s lift phase, then drift **1px down** during the 1s fade, retaining horizontal drift, opacity flutter, glow and flares. Both large ghost hits and small observed finishing-hit chunks use this main-bar motion. The closing death sparkle remains fixed at the original left endpoint.

For an existing character, reloading alone will **not** change saved positions, widths, fonts, or animation tuning. To opt into only the new positions, run `//eb defaults layout` (all four bars) or `//eb defaults layout t` (main bar only). This saves positions, preserving widths, colors, distance and animations. `//eb resetpos` is different: it centers a selection on screen, not at the factory high arrangement.

## Integrated distance

EnemyBar2 now displays the same raw client distance as DistancePlus Default: sqrt(target.distance), one decimal. The readout is centered in the gauge right tip; action text keeps its row above it. Near <=22 is bright, 22..30 lavender, >30 muted purple; near adds one font-size step. These are proximity bands, not action-range guarantees. Model size is not subtracted. Missing or invalid data shows --.

Main distance activates once for this update. Use `//eb distance off` to hide it persistently, or `//eb distance on [t/st/ft/a/all]` to enable a chosen role. Other bars retain their visibility settings. Per-bar fonts remain. DistancePlus still provides its independent Magic/Ninjutsu/ranged/ability/pet/height features.

### Distance text style and placement

```text
//eb distance_style distanceplus
//eb distance_style default
//eb distance_x 0
//eb distance_y 0
```

`distanceplus` (other bars' initial choice) uses Verdana11, regular, with a thin outline. `default` follows the bar font, bold/italic, rounded .8x size and2px outline. Close range adds one size step in both. The number has no units suffix. Offsets are pixels relative to the right-tip anchor; positive x moves right, positive y down. Each accepts a final bar role or all; omit the value to report. Offsets -500..500. Animation presets retain these text choices. Check long labels on compact bars for overlap before settling the layout.

### Distance bands and centered emphasis

```text
//eb near 22
//eb far 30
//eb distance_close_x 2
//eb distance_close_y 1
```

Near sets the bright/enlarged cutoff; far sets the upper edge of the middle band. Valid0..1000, near <= far. Aliases distance_near/distance_far and legacy set syntax also work. Each command takes an optional final bar role or all; omit its value to report. Changes save and survive animation preset resets.

The enlarged text grows about its normal measured center, then moves2px right/1px down. Near-only distance_close_x/y change that nudge (-500..500); use0/0 for centered growth without a nudge. General distance_x/y still move both states together.

## Start here

```text
//lua reload enemybar2
//eb defaults animations
//eb preview hp 5
//eb preview ghost
//eb preview kill
//eb preview heal
//eb preview spark
```

`defaults animations` is an explicit opt-in for existing characters who want to adopt the latest animation settings. It replaces animation/timing/effect/trail-color settings for the main bar, retaining positions, widths, font and other layout/visibility choices. Append `all` to apply each frame's own defaults to all four groups. Omit this command to retain your saved experiments. A reload alone merges missing settings without replacing existing values.

Commands take values first, then optional `t`, `st`, `ft`, `a`, or `all`; default is `t`. Numeric, color and style commands report settings when their value is omitted. Switches toggle when entered bare; explicit on/off is idempotent. Legacy `//eb set <setting> <bar> <values>` and frame-first shorthand remain supported.

| Everyday command | Behavior |
| --- | --- |
| `//eb` / `//eb help [topic]` | BattleStations-style chat-only help; bare and unknown commands show help. Topics: general, flash, ghost, underbar, shake, timing, layout, appearance, all. |
| `//eb status` | Version, layout, switches, timings and animation controls. |
| `//eb restart` | Dispose previews, detached ghosts and live bars, then dispatch one reload. |
| `//eb unload` | Same cleanup, then dispatch one unload. |
| `//eb defaults animations [bar]` | Apply the baked animation preset explicitly. |
| `//eb defaults layout [bar]` | Restore the high factory arrangement explicitly (default all); preserve other settings. |
| `//eb defaults profile [bar]` | Apply full Cioara factory bar preset to this character (default all), replacing its saved bar settings; independent native hiding preference is retained. |
| `//eb preview hp <1..100> [bar]` | Present chosen HP for8s; exposed-trail glow lasts through the configured hold/slide. |
| `//eb preview ghost [0..99] [bar]` | Demonstrate 100% to the chosen HP (default 5, a 95-point loss) with the selected bar's saved ghost settings. `0` shows a one-hit kill. Chat reports the loss and the threshold, so a missing ghost is explained. |
| `//eb preview kill [bar]` | Demonstrate a 20%->0% finish with its closing spark. At the default threshold there is no ghost; lower `ghost_threshold` below 20 to see a finishing chunk. |
| `//eb preview heal [bar]` | Demonstrate35%->85% recovery; extra glow/flares appear on main only. |
| `//eb preview spark [bar]` | Demonstrate the death glint without a detached ghost; forces sparkle on for this preview only. |
| `//eb preview off` | Close the demonstration; detached ghosts finish naturally. |

The new main preset uses an 800px configured width, .1s foreground/underbar clocks, full trail opacity,2s trail hold/.5s slide,1.2s numeric counting and classic shake with both settling stages. Its ghost has alpha100, no contact/hover, .9s lift phase and1s final fade with no vertical lift followed by 1px downward/1px right drift. Glow maximum extension33px, flare extension60px/width33px; underbar glow alpha50/extension33px, flare alpha78/extension45px/width30px. Existing Lionstag/Cioara saves remain their own until explicitly changed.

## Critical foreground and red pulse

From50% downward the red underbar smoothly pulses between its normal and brighter red; it never switches to white below10%. Its opacity still increases linearly as HP falls, unless the saved base trail alpha already equals full opacity. Healing retains its green/white feedback priority. At10% and below, the foreground sharply alternates normal fill and a neutral silhouette tinted with the chosen flash color/opacity.

| Command after `//eb` | Main preset / behavior |
| --- | --- |
| `foreground_period <seconds> [bar]` | .1; full cycle, half normal and half alternate state. Range.02..10. |
| `foreground_flash_color <r> <g> <b> [bar]` |255255255; channels are integers0..255. Neutral textures avoid the native fill's cyan cast. |
| `foreground_flash_alpha <0..255> [bar]` |0: pink/off.255: full-opacity flash. Multiplied by the frame's overall opacity. |
| `underbar_period <seconds> [bar]` |.1; independent red pulse clock, range.02..10. |
| `pulse_period <seconds> [bar]` | Shortcut setting both clocks together. |
| `low_hp_pulse [on/off] [bar]` | Toggle both low-health effects. |

For white flashing: `//eb foreground_flash_color 255 255 255`, then `//eb foreground_flash_alpha 255`. For pink/off: set alpha0. A softer alternate example is RGB255205220 with alpha160. Reissue `//eb preview hp 5` to compare.

## Detached ghost: movement, color and flickering height

Ghosts trigger on a single **observed loss strictly greater than `ghost_threshold` HP percentage points (default 90)** while that bar is visible and `ghost_hit` is enabled. FFXI reports whole-number HP%, so the default means a loss of 91 points or more; exactly 90 does not qualify. **Reaching 0% no longer creates a ghost by itself** (Batch23): a kill from 90% or less shows only the closing spark, and a one-hit kill from full health still qualifies as a loss of 100. The super shake keeps its own separate 75-point trigger, so hits of 75 to 90 points still shake without a ghost. The threshold is per bar, accepts 1..100, and is read when the loss is observed. A sample may combine updates; the addon does not label it as a proven individual attack. A ghost copies the lost slice, with glow and flare height scaled by the loss relative to 75 points (always full size at the default). Snapshots retain their tuning and screen position across target changes, live-bar recreation and preview replacement. Scene transitions/unload clean them up.

| Command after `//eb` | Default / meaning |
| --- | --- |
| `ghost_threshold <1..100> [bar]` | 90: a single observed loss must exceed this many HP points to make a ghost. Lower it (for example 75 or 20) to compare older behavior; 100 suppresses ghosts without touching `ghost_hit`. |
| `ghost_fade_to <white\|trail> [bar]` |white: stay white through opacity fade; trail restores the previous white-to-red transition. Affects the chunk; glow RGB remains separately controlled. |
| `ghost_height_mode <off\|snap\|smooth> [bar]` |snap: held short/tall jumps on the opacity clock; smooth follows its cosine wave; off restores steady height apart from contraction. |
| `ghost_height_min <0..1> [bar]` |.35: minimum fraction of the current glow/flare extension. Existing height settings are the maxima. |
| `ghost_height_strength <0..1> [bar]` |1: full modulation;0 disables height variation. |
| `ghost_glow_flicker [on/off] [bar]` |on: glow/flare opacity follows chunk flicker; off restores steady glow opacity. |
| `ghost_period <seconds> [bar]` |.1 full opacity cycle;0 disables opacity flicker and holds height at full size. Contact stays solid. |
| `ghost_alpha <0..255> [bar]` | Main100. Limits chunk and glow/flare opacity together. |
| `ghost_glow [on/off] [bar]` | Toggle middle glow and both edge flares. |
| `ghost_glow_color <r> <g> <b> [bar]` |24076100; edges use a paler version. |
| `ghost_glow_alpha <0..255> [bar]` | Main255. |
| `ghost_flare_alpha <0..255> [bar]` | Main200. |
| `ghost_glow_height <pixels> [bar]` | Main33; extra reach above/below the9px foot. |
| `ghost_flare_height <pixels> [bar]` | Main60; extra upward reach. |
| `ghost_flare_width <pixels> [bar]` | Main33; each edge's width. |
| `ghost_glow_duration <seconds> [bar]` | Main10; vertical contraction, bounded by the entire ghost lifetime. |

Movement commands remain `ghost_lift_up`, `ghost_lift_right`, `ghost_drift_up`, `ghost_drift_right` (signed pixels,-100..100). Negative up values travel down. Timing commands remain `ghost_contact_duration`, `ghost_lift_duration`, `ghost_hover_duration` (0..10s), and `ghost_fade_duration` (.01..10s). Glow/flare sizes accept0..100px; alpha values are integers.

To reproduce the previous rendering style, combine `ghost_fade_to trail`, `ghost_height_mode off`, and `ghost_glow_flicker off`. All can be compared independently.

## Main-bar recovery glow

Healing adds a soft green halo over the exposed recovery interval, a white flare at the advancing foreground edge and a pale green flare at the destination. Both ends follow the shrinking interval as the fill catches up; height, width and opacity settle with it. The ornaments use the existing `heal_duration` and `healing_effect` switch. They appear only on the main native FFXI bar, including its healing preview. Secondary/focus/aggro bars retain their earlier recovery behavior.

| Command after `//eb` | Default / meaning |
| --- | --- |
| `healing_glow [on/off]` |on; toggle the main recovery halo and flares together. |
| `healing_glow_alpha <0..255>` |160; halo opacity, multiplied by bar opacity and recovery fade. |
| `healing_glow_height <0..100>` |12; maximum extension above/below the interval, pixels. |
| `healing_flare_alpha <0..255>` |230; flare opacity. |
| `healing_flare_height <0..100>` |24; maximum upward extension, pixels. |
| `healing_flare_width <0..100>` |6; maximum width, capped for tiny recovery intervals. |

Use `//eb preview heal` after changing tuning. `//eb heal_duration .6` slows the recovery for comparison; existing saves keep their configured duration. Setting the duration to0 snaps recovery and produces no transient ornament. Damage, identity changes, hide, scene transitions and destruction hide or release these images.

## Closing death sparkle

Every observed positive-HP->0% transition on a visible native bar can schedule one small white/gold glint at its unshaken left closing endpoint. It uses BarFiller2's actual horizontal/vertical gain-sparkle arm textures, unchanged. The long horizontal ray and shorter vertical ray bloom once and fade, independently of the finishing ghost. With an animated damage trail, the glint starts after its.15s collapse; without that trail, it starts immediately.

It defaults on for every native bar role and remains independent of `ghost_hit`. Hide, aggro-row reflow, target switching and gauge recreation preserve its captured position and scalar settings; scene transitions and lifecycle cleanup cancel it. Repeated0% updates do not duplicate it. `//eb preview spark` isolates the glint; `//eb preview kill` shows the same 20%->0% finish and adds a ghost only if `ghost_threshold` is below 20. `//eb preview ghost 0` shows a one-hit kill with ghost and glint together.

| Command after `//eb` | Default / meaning |
| --- | --- |
| `death_spark [on/off] [bar]` |on; bare toggles. `death_spark off all` disables every role. |
| `death_spark_alpha <0..255> [bar]` |230; multiplied by the bar's overall alpha.0 suppresses it. |
| `death_spark_size <2..64> [bar]` |16; maximum horizontal length in pixels; vertical length is75% of this. |
| `death_spark_duration <.05..2> [bar]` |.2s; glint lifetime after the trail closes. |

The sparkle-only preview forces the switch on locally but retains configured alpha/size/duration. It does not save that override. No sparkle can be inferred from disappearance if0% was never observed. Asset provenance is recorded in `assets/ffxi/README.md`.

## Exposed underbar: proportional size

The glow spans the exposed red interval from current HP edge to delayed trail edge. It is drawn above the red trail and below the live foreground. Both edges stay stationary during shakes, follow new damage/dragging/width changes, and converge as the red trail catches up. Decorations hide when the exposed interval reaches zero, during green healing feedback, or with the bar.

| Command after `//eb` | Default / meaning |
| --- | --- |
| `underbar_glow [on/off] [bar]` |on; toggles glow and both flares. |
| `underbar_size_mode <fixed\|scaled> [bar]` |scaled; fixed restores the previous maximum-size decoration. |
| `underbar_size_reference <1..100> [bar]` |25: percent of inner gauge width exposed where full size is reached. |
| `underbar_glow_height <pixels> [bar]` | Main33; maximum extra middle reach above/below the foot. |
| `underbar_flare_height <pixels> [bar]` | Main45; maximum upward extension. |
| `underbar_flare_width <pixels> [bar]` | Main30; maximum edge width. |
| `underbar_glow_min_height <pixels> [bar]` |2; minimum extra middle reach. |
| `underbar_flare_min_height <pixels> [bar]` |4; minimum upward flare reach. |
| `underbar_flare_min_width <pixels> [bar]` |1; minimum width, subject to available space. |
| `underbar_height_curve <0.1..4> [bar]` |.5; below1 keeps taller wisps as width shrinks;1 is linear. |
| `underbar_width_curve <0.1..4> [bar]` |1; width scales linearly. |
| `underbar_glow_alpha <0..255> [bar]` | Main50; middle opacity, limited by trail opacity. |
| `underbar_flare_alpha <0..255> [bar]` | Main78; edge opacity, limited by trail opacity. |
| `trail_alpha <0..255> [bar]` | Main255; baseline trail opacity. |
| `trail_color <r> <g> <b> [bar]` |1675796; preserves the separately saved alpha. |

Minimum sizes are capped at their configured maxima. Flare width is also capped at half the actual exposed interval to avoid excessively overlapping edges. At zero width everything hides rather than leaving a minimum-size orphan. Alpha and red pulse behavior remain independent of size. Reference size uses a fraction of bar width; heights remain UI pixels for comparison on different client resolutions.

## Shake and timing

The supplied main preset chooses `shake_style classic` and `super_settle both`. Main saved impact-only `shake_hold 10` and `shake_super_px 1` are retained in the new defaults but do not affect classic mode. Other frames use impact mode. Switch with `//eb shake_style impact` to test the decreasing impulse sequence.

Impact controls: `shake_small_px`, `shake_large_px`, `shake_super_px` (0..100px); `shake_hold` (0..10s), `shake_step` (.001..10s), `shake_rebound` (0..2), `shake_decay` (0..1), `shake_horizontal` (-2..2). `super_settle off/small/both` controls the weaker aftermath. All shakes use held integer jumps; text and red trail remain still.

Shared animation commands: `animation_duration`, `trail_delay`, `trail_duration`, `heal_duration`, `text_duration` (seconds0..10); switches `damage_trail`, `healing_effect`, `text_effect`, `hit_shake`, `low_hp_pulse`, `ghost_hit`. Damage restarts the trail hold from its current edge. Zero HP collapses the trail in.15s; main briefly retains0%, while dead aggro entries disappear immediately.

## Position, grid reminder and appearance

`//eb setup` shows guides and permits individual group dragging. `//eb setup all` drags the full arrangement together; `setup st` restricts dragging to subtarget. `edit` and `move` are aliases. Setup feedback and `//eb help layout` remind you about the grid.

**Hold either Ctrl key while dragging to snap the dragged group's anchor to a10px grid.** Release Ctrl for free movement; release the mouse to save positions. In setup-all mode the arrangement keeps its relative offsets; it does not snap every element separately. At a client boundary, bounds recovery can take priority over the grid.

Other layout commands: `pos <x> <y> [bar]`, `resetpos [bar]`, `lock/unlock [bar]` (default all), `bounds [on/off] [bar]`, `stack [up/down]` (bare toggles), `spacing <pixels>` (aggro), `count <1..32> a`.

Appearance commands: `width <pixels>`, `color <r> <g> <b>`, `background_alpha <0..255>`, `font "name"`, `fontsize <size>`, `bold`, `italic`, `show`, `hide`, `skin ffxi/classic`, `targetof`, `targeticon`, `action`, `distance`, `debuffs` with the usual optional bar/on-off forms. `ft [name/id/clear]` pins focus. Animation overlays require the native ffxi renderer; status-effect correctness review remains deferred.

## Verification and design notes

Run all ten `tests/*_spec.lua` files under Lua5.1 from the repository root. Suites cover motion, rendering geometry, commands, dynamic curves/tint, recovery/death, the ghost threshold, detached glint timing/cleanup, distance, native-target hiding, factory layout, and the real entry point with mocked client/rendering dependencies. They do not establish live Windower texture filtering, frame cadence or visual feel.

`WORKFLOW.md` was read directly from GitHub and compared with NPCMirror's canonical copy: identical blob `bc17a173c779a7b921aed1d4bf8c539368aa3730`. Shared formatting uses fragment colors140/167/200/207/0 via Windower chat; help is not echoed to the console. See `docs/ANIMATION.md` for references and `docs/DESIGN-NOTES.md` for proposed future refinements, kept separate from delivered behavior.

## Cumulative changelog

- **2026-11-02 / Batch20:** Cioara's saved appearance becomes the fresh-install default: centered high 800px target, surrounding subtarget/aggro/focus layout, native distance typography and visibility, and subtle 1px-up/2px-down ghost movement. New explicit `//eb defaults layout` restores initial positions without overwriting established character customizations. No flutter redesign or runtime texture changes.

- **2026-10-18 / Batch14:** Closing death glint using BarFiller2's unchanged gain-sparkle arm sprites; independent snapshot/lifetime, trail-close timing, per-role switch and size/alpha/duration controls, isolated sparkle preview. Retains Batch13 finishing ghosts and main healing effects.

- **2026-10-18 / Batch13:** Ghosts on all observed killing hits alongside the75-point trigger; small finishing ghosts have scaled glow/flares. Main-only green recovery halo and white/pale-green edge flares, tunable dimensions/alpha, and dedicated kill/heal previews. Existing settings remain authoritative.

- **2026-10-17 / Batch12:** Latest supplied preset as new defaults; opt-in animation preset adoption; adjustable foreground flash RGB/alpha; white/trail ghost fade; phase-linked ghost height/opacity; proportional underbar size; formatted help/topics; idempotent restart/unload cleanup and Ctrl-grid reminders.

- **2026-10-17 / Batch 11 hotfix:** Fixed HP preview without an explicit bar argument, added preview confirmation, moved the underbar glow above its trail and bounded it to the exposed damage interval. Brighter red glow/flare tints improve separation from the red fill; all saved tuning retained.
- **2026-10-17 / Batch 10:** Optional small underbar glow and endpoint flares with independent size/alpha controls; red-only pulse through critical HP; constant-opacity normal/white critical foreground; chosen-HP preview. Ghost threshold and saved tuning preserved.
- **2026-10-08 / Batch 1:** Delayed red damage trail with interruption handling; live dragging and locks; whole-layout/individual setup; optional bounds and resolution recovery; center-screen reset; shorter commands; native TP-blue subtarget and pink focus; bold/italic controls and status. Added shared development documents and root testing record.
- **2026-10-07 / .4:** UI-aware default positions and resetpos recovery.
- **2026-10-07 / .3:** 50%-opaque empty trough, native green aggro stack, primary-target exclusion, and .18-second HP slide.
- **2026-10-07 / .2:** Actual native DAT slices and load-size recovery, confirmed visually by user.
- **2026-10-08 / Batch 2:** Healing underlay/white growth; name and percentage color/count transitions; interruption handling; strict large-drop shakes; low-HP color/opacity pulses; individual switches and timing; reference study notes. Batch 1 package retained separately.

- **2026-10-08 / Batch 2 color comparison:** Healing text flashes brighter green (#35F264), sampled from the upper supplied swatch; timing and underbar tint retained.

- **2026-10-08 / Batch 3:** Basic setup restores individual dragging with all frames visible; explicit setup all moves arrangement. `//eb stack` toggles aggro direction; `stack up/down` sets it. Every damage hit nudges; text flashes red only for losses >=25 percentage points. Below25% fill fades toward white/transparency; below10% pink blinks sharply on/off (half of the 1.4-second period per state). Red underbar strengthens from50% HP toward configured overall opacity near zero, controlled with low_hp_pulse. `//eb trail_alpha 166 all` tries65% base trail opacity;128 restores50%. Healing text uses brighter #35F264.


### 2026-10-10 — Batch 4 (`1.1.1-a.20261010.4`)

- Optional `ghost_hit` overlays on observed losses >75 percentage points: pale flash, red return,4px lift and.35-second fade. They finish independently across target switches and gauge recreation.
- ZeroHP cancels trail holding and collapses the trail in.15 seconds. Dead aggro entries are displayed for at most1 second after observation.
- Red opacity scales across100–0% HP; red color brightens steadily across50–10%, then pulses below10%. Foreground critical blinking retains25% minimum opacity. Default full cycle.3 seconds; saved periods remain.
- Short feature aliases: `targetof`, `targeticon`, `action`, `distance`, `debuffs`; omit state to toggle. `show/hide [bar]`, `fontsize <size> [bar]`, `spacing <pixels>` for aggro. Bare value commands report settings. Short `stack` always affects aggro. Old setting syntax remains compatible.
- Action-message parsing is restricted to incoming0x029; expiry cleanup iterates sparse debuff keys correctly. Bind rules and boundaries are unchanged.
- Current test checklist appears first in TESTING.md; earlier records remain below it.


### 2026-10-11 — Batch 5 (`1.1.1-a.20261011.5`)

- Ghost loss threshold now includes75 percentage points. White copy appears immediately, lifts12px in.2s, hovers until1s, then drifts10px up/right and returns to red while fading through2s total. It is additional to the stationary damage trail. Ghost-enabled large hits use a stronger6/-8px shake over.3s.
- Foreground stays steady above10%. Red underbar pulses normal/brighter red at50–10%; at10% and below it pulses brighter red/white with sharp foreground100%/25% blinking. Saved pulse periods/alphas remain intact.
- Observed death accelerates numeric countdown to at most.15s and briefly displays0% after auto-detarget; a new target takes priority. Death trail still collapses in.15s. Ghosts finish independently.
- `edit`/`move` alias setup; help groups controls; status includes timings. `trail_color <r> <g> <b> [bar]` changes base RGB while preserving per-frame alpha. RGB/dimension validation added; existing command forms remain.


### 2026-10-12 — Batch 6 (`1.1.1-a.20261012.6`)

- Immediate removal of observed0HP aggro entries; main-target-only death hold. Capture a visible killing-hit ghost before compacting surviving aggro rows.
- Separate `foreground_period` (.25s) / `underbar_period` (.1s); `pulse_period` sets both. Existing shared saved periods seed missing split settings. New shared shortcut default.2s.
- Ghost tuning commands: `ghost_lift_up/right`, `ghost_drift_up/right`, `ghost_lift_duration`, `ghost_hover_duration`, `ghost_fade_duration`, `ghost_alpha`, `ghost_period`. Defaults6up/1right then9up/1right, .2s lift/.8s hover/1s fade, alpha255, .1s smooth flicker. ghost_period0 disables flicker. Each takes value then optionalbar; bare reports. Independent snapshots preserve animations during setting changes.
- `super_settle off/small/both [bar]` follows the super hit with no settling, small nudge, or medium then small; default small.
- `preview ghost [bar]` replays the configured ghost/trail/shake on a temporary demonstration; previewoff closes it, detached ghosts finish. Requires ffxi skin. Help/status/current tests cover new controls. Assets unchanged.


### 2026-10-12 — Batch 7 (`1.1.1-a.20261012.7`)

- All hit/settling shakes use immediate held-position jumps, preserving stage timing and random first direction. Ghost, fill and text transitions remain smooth.
- New-install defaults resolve the supplied settings(7).xml global+Franklet candidate, including compact widths, upward aggro stacking, opaque trail and main-target timing/ghost tuning. defaultPreset.lua records that preset; saved settings take precedence and default positions remain screen-relative.
- All animation commands/preview controls retained; no saved configuration shipped or modified.


### 2026-10-12 — Batch 8 (`1.1.1-a.20261012.8`)

- Shorten super-hit held offsets to.05s/.05s with.03s at rest before settling (.13s core). Small/both settling finishes at.25s/.43s. Ordinary hit shakes, ghost tuning, defaults and saved settings remain.


### 2026-10-13 — setup exit hotfix (`1.1.1-a.20261013.1`)

- Restrict the aggro killing-hit scan to numeric entity IDs. Closing setup no longer passes a placeholder label to get_mob_by_id or leaves guides visible after the draw aborts. Animation/settings behavior is preserved.


### 2026-10-13 — Batch 9 (`1.1.1-a.20261013.9`)

- Adjustable decreasing impact shake, with the previous style retained for comparison. Strengths, rebound/decay, first/later holds and optional horizontal component are configurable. Existing `super_settle` selects phase count in impact mode.
- Detached ghosts gain a solid white contact hold, soft contracting glow and bright edge flares. Color, alphas, heights, flare width and glow duration are exposed; existing trajectory and fade settings are preserved.
- Lua 5.1 deterministic tests cover motion, interruptions, snapshot ownership, renderer cleanup and actual command parsing. Live visual testing remains required.
- User reported all four clients successfully entering and exiting setup with the prior hotfix. Keep that numeric-ID guard. Status-effect review and Trust skin are deferred; distinct full-health finisher is a later experiment.

### 2026-10-19 — Batch15 spark visibility

The new default `death_spark_style vivid` uses fuller arms and a brighter release at the same closing endpoint. Saved alpha, size and duration are retained. Compare `//eb death_spark_style classic` then `//eb preview spark` with `//eb death_spark_style vivid` then the same preview. `classic` restores the original rendering. Optional bar suffixes: t/st/ft/a/all.

`//eb death_spark_h_cap <1..16> [bar]` and `//eb death_spark_v_cap <1..16> [bar]` independently cap horizontal-arm height and vertical-arm width in UI pixels (defaults5/7). Vivid thickness scales with size up to these ceilings; classic retains its original3px ceiling. Omit values to report. Endpoint, death detection, hit effects, delay and total lifetime are unchanged. See TESTING.md for comparison and rollback.

- **2026-10-23 - Batch17:** Integrate client-reported distance, Default proximity bands and near emphasis; anchor above right bar end with action spacing and one-time main visibility adoption.

- **2026-10-23 - Batch18:** Nest distance in right tip; add regular DistancePlus/inherited text styles and saved x/y offsets.

- **2026-10-23 - Batch19:** Center near-band text growth with saved right/down nudges; add configurable near/far bands and atomic validation.

### 2026-11-09 — Batch21 native target hiding (`1.1.1-a.20261109.21`)

- Optional default-on native target suppression using HideParty's unmodified helper DLL, preserving the 3D cursor. Independent saved `//eb hidetarget [on/off]` control, help/status reporting, and fail-open behavior without the helper. Restores its native changes on disable, unload/restart, logout, zone changes, and cutscenes when the original object remains valid. Party hiding remains in HideParty. Cioara appearance/positions, animation code, and existing settings are unchanged.
- Development/testing branch `feature/native-target-hide-2026-11-09`; mocked native memory tests included. No live FFXI validation yet.

### 2026-11-10 — Batch22 Cioara settings as factory defaults (`1.1.1-a.20261110.22`)

- Read the uploaded November 10 XML by overlaying Cioara's character settings on global values. Revised aggro stacking to up; main ghost 0px vertical lift, 1px downward drift, death spark H/V caps16px; target factory position 30px left of center. Retained screen-relative positioning, existing effects and Batch21 native target hiding.
- Added `//eb defaults profile [t/st/ft/a/all]`, defaulting to all, to apply a deep-copied, resolution-aware factory profile explicitly to existing characters. Ordinary reload remains non-destructive; native-target hiding setting is preserved.
- Updated entry-point and factory-layout regression specs and cumulative testing instructions. Live FFXI tests remain pending.

### 2026-11-15 — Batch23 ghost threshold (`1.1.1-a.20261115.23`)

- Detached ghosts now require one observed loss **strictly greater than 90 HP points** (new per-bar `ghost_threshold`, range 1..100). The previous "or any observed killing hit" rule and its small finishing chunks are removed; the closing death spark is unchanged and independent. Super shake still triggers at 75 points. Saved settings, positions and `settings.xml` are untouched: reloads merge the new default, and existing characters see 90 unless they set their own.
- `//eb preview ghost [0..99] [bar]` now defaults to 100%->5% and accepts a chosen final HP (`0` is a one-hit kill), and reports the loss against the threshold. Help, status and tests report the new setting.
- Tests: ghost-geometry specs that used 80-point hits are pinned to `ghost_threshold=75`; new specs cover the strict boundary (90 versus 91), kills from 20/50/90/91/95/100%, suppression, the setting's commands and preview forms. Three suites that were already failing at the Batch22 baseline were corrected (see TESTING.md). Live FFXI testing is pending.

### 2026-12-13 — Batch24 Target1 targeting (`1.1.1-a.20261213.24`)

- New `targetResolver.lua` and `//eb targetmode new|classic` (default new): the enemy's-target name comes from the last hit, the game's target field and facing (front only, wraps correctly; the classic check also accepted an enemy facing directly away and missed on one side of the +/-pi seam). Engaged enemies targeting the party join the aggro rows early in new mode.
- `//eb why`, `//eb targetlog`, `target_facing_tolerance`, `target_hit_seconds`; name-line switch fade with its own toggle and `preview switch`.
- Factory ghost defaults follow Cioara's main bar on every bar; threshold 89; aggro rows stack down; subtarget shows target-of-target.
- Tests: new `target_resolver_spec` and `targeting_spec`; stale default expectations updated in three specs. Live FFXI testing is pending.

### 2026-12-13 — Batch25 Target2 steadier targeting and bar fade-in (`1.1.1-a.20261213.25`)

- Resolver keeps a per-enemy memory: facing must hold 0.6 s (`target_facing_hold`), a fresh hit no longer needs facing, a steady turn after the last hit switches early (`turning`), and an answer blanks only after 1 s unsupported (`target_blank_seconds`). Logs gain raw `target_index` changes and the hit's facing angle; an enemy briefly out of view no longer logs "first seen" again.
- Per-bar fade-in (`fadein`, `fade_in_duration`, on by default for every bar) and `preview fade`.
- Tests: resolver spec rewritten for the memo rules (37 checks, including a flicker check), targeting spec 69 checks, fade-in and command checks. Live FFXI testing is pending.

### 2026-12-13 — Batch26 distance outline (`1.1.1-a.20261213.26`)

- The bar fade-in no longer changes the distance number's outline, which sometimes went missing after a fade (A's report). Logs confirmed monsters have no `target_index` (always 0).
