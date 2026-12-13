## Current Development Status — 2026-12-13 Batch26 (America/Chicago)

- **Repo/branch:** `rerorriM-Mirrorer/enemybar2` / `test/target2-2026-12-13`. Package `EnemyBar2-1.1.1-a.20261213.26-Test26.zip` (only `bars.lua`, `enemybar2.lua`, README changed since Test25).
- **installed_base:** Test25 code `402a599` (Live, A 2026-12-13 06:58).
- **Live (A, Test25):** bar fade-in "looks good"; the dark outline on the main bar's distance number is missing at times.
- **Change:** the fade no longer touches the distance number's outline (only the number fades). Version 26.
- **Log findings (Verified, Cioara's log 06:48:56-06:58:04, Test25 part):**
  - `target_index` is 0 for every monster in every snapshot (`ti 0`), and it never changed. A's prediction holds: Windower gives monsters no target index (on this client and setup). Trust's checks that read it (Tanker loose enemies, party_targeted, Flank hold, AggroTarget's target_index branch) cannot fire for monsters (Inferred; verify in Trust).
  - Flicker: Test24 part 446 answer changes in 30.6 min against 109 hit changes, 81 blanks, 113 quick reversals; Test25 part 71 against 35, 0 blanks, 5 quick reversals.
  - Facing/turning predictions of the next hit: 24 right, 19 wrong; when right, 0.1 to 11 s ahead (median about 2.5 s). Useful as an early hint, not proof.
  - Hit angles: most hits land at 0-2 degrees (enemies face their victim closely, as A said). The repeated 101 degrees on Goobbue #201 is the angle between Clairvaux and Garuda, whom it alternated hitting; it turned each time and the turn was logged before each hit. Two hits at about 177 degrees (#199 on Qultada just before it died) are unexplained.
- **Checks (host):** `luac5.1 -p *.lua`; 12/12 specs pass.
- **Next:** port the resolver into Trust, where it matters most because target_index is empty; promote Test25/26 to master on A's word.

### Batch26 tests (live)

- [ ] `//eb status` shows `1.1.1-a.20261213.26`.
- [ ] Main bar distance number keeps its dark outline after fading in, after switching targets, and after the bar hides and reappears. If it still disappears, say when (right after a fade, after a target switch, or at random).

---

## Current Development Status — 2026-12-13 Batch25 (America/Chicago)

- **Repo/branch:** `rerorriM-Mirrorer/enemybar2` / `test/target2-2026-12-13`, branched from master `0f25ee9` (Batch24, Live). Package: `EnemyBar2-1.1.1-a.20261213.25-Test25.zip` (cumulative since Batch23 1e76338's file set: same seven .lua files + README).
- **installed_base:** `8c972b0` code (Test24, Live 2026-12-13).
- **Why:** A's three logs (Clairvaux, Myrr, Cioara, 06:18-06:28): the game reading never had a value; answers flickered several times a second with four wasps around the party; steady facing came 0.9-2.4 s before the first hit on a new person. A's question: is the flicker a multi-enemy effect rather than wasps moving? Likely partly (more people inside each enemy's front cone, enemies turning to each attacker); the new log lines measure it (Inferred until the next logs).
- **Changes:** resolver memo (`target_facing_hold` 0.6 s, `target_blank_seconds` 1 s, fresh hit stands alone, `turning` source); log/why show raw `ti` and the hit angle; log state survives brief gaps (10 s); per-bar `fade_in` (default on) and `fade_in_duration` (0.3 s), `preview fade`.
- **Checks run (host):** `luac5.1 -p *.lua tests/*.lua` OK; 12/12 specs pass (`target_resolver_spec` 37, `targeting_spec` 69; `impact_commands_spec` and `distance_spec` updated for fade-in).
- **Inferred, check live:** Windower's images and texts `:alpha()` with no argument returns the current alpha (the fade relies on it; nil is treated as 255).
- **Live:** none yet for Batch25.
- **Next:** A's next logs answer whether monsters ever have a `target_index`; then port the resolver into Trust.

### Batch25 tests (live)

- [ ] Load (`//lua u enemybar2`, `//lua l enemybar2`); `//eb status` shows `1.1.1-a.20261213.25`, a targeting line with `hold 0.6s` and `blank 1s`, and `fade in true 0.3s` on each bar.
- [ ] Target an enemy: the main bar fades in. Switch straight to another enemy: it fades in again. `//eb preview fade` shows the same thing three times. Report if it should be faster/slower (`//eb fade_in_duration 0.2 all`).
- [ ] Aggro rows: a new row fades in; rows trading places as HP changes do not blink.
- [ ] With `//eb why` on in a multi-enemy fight: names should change far less often; a `?` after a facing name means not steady yet.
- [ ] Watch the `ti` value in `//eb why`: is it always `nil`/`0` for monsters, or a number? Does it ever say `unresolved`?
- [ ] HP, ghost and kill previews still start fully visible.
- [ ] After a fight or two, send `data/logs/targets_<character>.log`.

---

## Current Development Status — 2026-12-13 (America/Chicago)

- **Repo/branch:** `rerorriM-Mirrorer/enemybar2` / `test/target-resolver-2026-12-13`, branched from `master` `d801f50` (docs only on top of Batch23 `1e76338`). Package: `EnemyBar2-1.1.1-a.20261213.24-Test24.zip`.
- **installed_base:** `1e76338` Batch23 (Live: A's `//eb status` shows 1.1.1-a.20251115.23 on 2026-12-13; "2025" read as the 20261115 version string).
- **Changes (Batch24, Target1):**
  - `targetResolver.lua` (new, no Windower calls; meant to be shared with Trust): readings hit / game `target_index` / facing; answer = fresh hit still faced, unless the game names someone else the enemy now faces; else game target (engaged only); else last answer while still faced; else someone an engaged enemy faces. Facing ignored while the party's sleep/petrify/stun/bind/terror is on it.
  - `actionTracking.lua`: `tracked_victim[mob] = {id, time}` from any enemy action whose first target is a party member/pet. Classic tracking untouched.
  - `//eb targetmode new|classic` (default new; classic = the original name-line path), `//eb why` (debug box), `//eb targetlog` (default on, `data/logs/targets_<name>.log`), `target_facing_tolerance` (0.15 rad), `target_hit_seconds` (4). New mode also adds engaged enemies whose game target is a party member to the aggro rows (1 s tick).
  - Name-line switch fade: same enemy, new target name fades in over `target_switch_duration` (0.3 s) and rises 4 px; `target_switch_fade` toggle (default on); a row that now shows a different enemy snaps. `//eb preview switch [bar]`.
  - Factory defaults: Cioara's main-bar ghost settings on every bar (alpha 100, contact 0, lift 0, hover .6, fade .3, drift -1 up/1 right, glow alpha 255 height 33 duration 10, flare 200/60/33, threshold 89); aggro `stack_dir` down; subtarget `show_target` on. Saved characters are unaffected.
- **Checks run (host, not FFXI):** `luac5.1 -p *.lua tests/*.lua` OK; `lua5.1 tests/<each>_spec.lua` from the addon root: 12/12 pass (new `target_resolver_spec` 26 checks, `targeting_spec` 56 checks). Stale default expectations updated in `entrypoint_spec`, `factory_layout_spec`, `impact_commands_spec` (aggro stack down, ghost timeline, threshold 89).
- **Live:** A 2026-12-13 06:29: the name switching fade is "so smooth" (general report); A asked that this build become master's known-good code, so master was fast-forwarded to it. Logs from Clairvaux, Myrr and Cioara received (wasp/goobbue fights): see the 2026-12-13 log findings below.
- **Pending:** live checklist below; how fast `target_index` changes compared with hits (from the log).
- **Next:** read A's target logs; tune the order; then port `targetResolver.lua` into Trust (Tanker loose enemies, Flank hold, AggroTarget), then healers.

### 2026-12-13 log findings (Verified from A's three logs)

- **game reading never had a value:** no `game X -> Y` line and `game -` in every snapshot, across about 10 minutes and 9 enemies. Either `target_index` is empty for monsters in Windower or it does not resolve with `get_mob_by_index`. Unknown which; next build logs the raw number. Trust's Tanker and Flank also read this field, so this matters for them too.
- **Flicker:** the answer often changes several times a second (`X -> none -> X`, `Myrr -> Sylvie -> Garuda`). Cause (Inferred): a fresh hit only counts while the enemy faces its victim within 0.15 rad, and the facing step picks whoever happens to be in front while the enemy turns or bobs.
- **Facing predicts switches:** when facing settles on someone new, the first hit on them follows about 0.9 to 2.4 s later (Myrr log 47-48, 110-117; Cioara log 236-237).

### Batch24 tests (live)

- [ ] Load: `//lua u enemybar2` then `//lua l enemybar2`; `//eb status` shows `1.1.1-a.20261213.24` and a `targeting:` line (mode new, log on, facing 0.15, hit 4s, fade on 0.3s).
- [ ] `//eb preview switch` on the main bar: the name changes every 1.5 s; each change fades in and rises slightly. Report if it feels too slow/fast (`//eb target_switch_duration 0.2`) or too visible.
- [ ] Turn on `//eb targetof on all` if needed, then `//eb why`. In a fight with one enemy on the tank: the line reads `hit <tank> ... | game <tank> | face <tank> > <tank> (hit)`.
- [ ] When the enemy switches to someone else: does the name change before, with, or after its first hit on the new person? Does the switch fade show?
- [ ] Two or three enemies on different party members: aggro rows show the right names; rows re-sorting by HP should not make names flicker-fade.
- [ ] Sleep an enemy: its name stays on whoever it last attacked.
- [ ] An enemy that aggroes but hasn't attacked yet: does it appear in the aggro rows (new mode) before its first hit?
- [ ] `//eb targetmode classic`, repeat one fight: names should behave as before Batch24. `//eb targetmode new` to return.
- [ ] After a few fights, send `data/logs/targets_<character>.log` from one or two characters (it shows which reading moved first).

---

## Current Development Status — 2026-11-20 (America/Chicago)

- Docs sync to canon 2026-11-20.1 (`agents_shared_version` and `workflow_version`); project-specific lines moved to the AGENTS REPO block: none; no runtime change, no FFXI test.

---

# Current testing batch — Batch23 ghost threshold (2026-11-15)

- **Repository/branch:** `rerorriM-Mirrorer/enemybar2` / `ghost-threshold-2026-11-15`, based on the Batch22 branch `cioara-defaults-2026-11-10` at `1db1eda`; feature commit `6322d6c`. The work started from the uploaded `enemybar2-snapshot-2026-11-15.zip`, which has no git history. ~~**No commit or push was made.** Do not merge to `master` before live verification.~~ Correction (2026-11-15): committed and pushed after the user's live report below, and `master` was fast-forwarded to this branch's tip; see "Live acceptance and master advance".
- **Request/source:** the user asked that ghost hits appear only on hits greater than 90%, chose the **literal rule** (the old "any observed kill" clause is removed), asked to **keep super shake as is**, and asked that **no settings file be changed**. The user will try ghost-setting adjustments on Cioara first; making the main bar's ghost values uniform across bars and making Cioara's settings global are the user's own manual follow-ups, not part of this batch.
- **Behavior changes:**
  - New per-bar `ghost_threshold` (default 90, range 1..100, HP percentage points). A detached ghost needs one observed loss **strictly greater** than it, compared with a 1e-9 tolerance, so exactly 90 does not qualify (FFXI integer HP% means 91 or more).
  - The `or killing_hit` clause is gone, so finishing chunks and kills from 90% or lower no longer ghost. A one-hit kill from full health (loss 100) still does. The closing death spark is independent and unchanged.
  - Super shake still triggers at loss >= 75 with `ghost_hit` (healthMotion.lua untouched). Ghost size scaling still references 75, so it is always full size at the default.
  - `//eb preview ghost [0..99] [bar]` now defaults to 100%->5% (the old 100%->20% would no longer ghost) and takes a final HP; `0` shows a one-hit kill. Chat reports the loss against the threshold. `preview kill` still plays 20%->0%.
  - Help and `//eb status` report the threshold; `defaults animations` and `defaults profile` carry it through the preset.
- **Code:** `animationSettings.lua`, `ffxiGauge.lua`, `defaultPreset.lua`, `animationPreview.lua`, `enemybar2.lua`, `helpText.lua`, `README.md`, `docs/ANIMATION.md`, `TESTING.md`, and specs `impact`, `dynamic`, `recovery_death`, `underbar`, `impact_commands`, `entrypoint`, `distance`. Version `1.1.1-a.20261115.23`. Not changed: `healthMotion.lua`, `ghostMotion.lua`, `deathSpark.lua`, `cioaraPreset.lua`, assets, `data/`.
- **Packaging:** the ZIP contains the addon folder **without `data/`**, with `WORKFLOW.md`, `TESTING.md` and `README.md` inside it. Overlay it on the installed addon and reload; existing `settings.xml` is not shipped or modified by this batch. A character's saved file gains `ghost_threshold` only when a command next saves.
- **Verification (offline, not game):** all ten suites in `tests/` were run under Lua 5.1 (`lupa.lua51`, each spec from the addon root) after the change and pass. New coverage: the strict boundary at 89/90/91 points, kills from 20/50/90/91/95/100%, one-hit kill ghost plus spark, suppression by threshold 100 and by `ghost_hit` off, a lowered threshold restoring finishing-chunk geometry, the command forms and validation, the status line, `defaults animations` resetting to 90, and the preview forms. A mutation check (original `ffxiGauge.lua` swapped back in) makes the new `recovery_death` and `underbar` assertions fail, so they do exercise the rule. Older ghost-geometry specs that used 80-point hits now set `ghost_threshold=75` explicitly so they still test the same geometry.
- **Baseline finding:** the Batch22 record said the Lua 5.1 runner was unavailable. Running the suites on the Batch22 snapshot unchanged gave seven passing and three failing: `distance_spec`, `entrypoint_spec`, `impact_commands_spec`. Each failure was a stale test expectation, not addon behavior: the preset gained a non-table `hide_native_target` (Batch21) and a status call needs a `native_target` mock; `saved==1` ignored the saves made by `hidetarget on/off`; the spec still expected Batch21 ghost values (lift 1, drift -2) and a centered main x rather than 30px left (Batch22); and the distance spec assumed the DistancePlus style and zero offsets that the Batch22 main preset no longer uses. Only the specs were edited to fix these.
- **Not verified:** ~~any live FFXI behavior~~ (see the live report below, which is general); that existing characters' saved settings pick up the default 90 on reload (expected from Windower's config merge, untested); how the preview and real hits look and feel; whether combined HP updates in real fights land above or below 90 as expected.

### Live acceptance and master advance — 2026-11-15

- **User report:** after running the Batch23 patch in game, the user reported it is "working great", said "I trust it", and asked that it all be pushed and merged to `master`.
- **Interpretation:** a general acceptance of the Batch23 build on the user's setup. No game logs, screenshots or per-item results were provided, so do **not** infer that each focused test below was run; in particular the default-90 merge into already-saved characters and 75-to-90 point hits are not individually recorded.
- **Master decision:** on that basis the user chose to advance `master` over the whole line (Batches 10 to 23). Live acceptance recorded for individual batches in the line is partial: Batch13 praised and Batch18 accepted earlier; Batches 14, 15, 19, 20 and 22 have no separate acceptance recorded, and Batch21 has the earlier first-in-game acceptance with lifecycle checks still listed as pending. The line has been in use since, as the user's saved settings show Batch21/22 keys, but that is not a test record.
- **Master advance:** `master` (`fb5373e`, version 1.1.0) was fast-forwarded to this branch's tip, with no conflicts. ~~Tags were added so the earlier states stay recoverable.~~ Correction: the tag push was refused with HTTP 403 from the authoring session, so **no tags exist on GitHub**. The old states stay recoverable by commit: old master `fb5373e` (version 1.1.0), Batch22 `1db1eda`, and the diverged early branch `ffxi-bar-skin-2026-10-07` at `816f6fc`, which still exists as a branch and alone has `tools/build_skin.py` and the texture provenance files. Intended tags, to be created by the user: `git tag v1.1.0 fb5373e`, `git tag batch22-cioara-defaults-2026-11-10 1db1eda`, `git tag archive-ffxi-bar-skin-2026-10-07 816f6fc`, then `git push origin --tags`. `data/` is now in `.gitignore` so a character's saved settings cannot be committed by accident.
- **Remaining pending:** the focused tests below as separate checks, and the Batch21 lifecycle checks.

### Batch23 focused tests

1. Install over the existing addon without touching `data/`. Reload. `//eb ghost_threshold` should report 90 for the main bar; `//eb ghost_threshold a` and `st`/`ft` should report 90 too; `//eb status` shows "needs loss > 90 points".
2. `//eb preview ghost`: ghost appears (95-point loss) and chat says loss 95, more than 90. `//eb preview ghost 10`: exactly 90, **no ghost**, though the super shake still plays. `//eb preview ghost 9`: ghost. `//eb preview ghost 0`: ghost plus the closing spark. `//eb preview ghost 40 st` and `100`/`-1`/`5.5`/`50 all` are accepted or rejected as the help text says.
3. `//eb preview kill`: red trail collapse and spark only, **no ghost**. Then `//eb ghost_threshold 15` and `//eb preview kill` again: the finishing chunk returns. Restore `//eb ghost_threshold 90`.
4. Real fights on the main bar: a heavy hit from high HP to under 10% ghosts; ordinary kills from lower HP do not (spark still appears); a 75 to 90 point hit shakes without a ghost. Record whether a "one hit" ever reports as two updates summing differently.
5. Try `//eb ghost_threshold 75 all`, then restore with `//eb ghost_threshold 90 all`. `//eb defaults animations` also returns to 90.
6. Confirm other tuning is unchanged: `//eb status` before and after should differ only in the added threshold. Restart, unload, zoning, target switching and previews clean up as before.

**Rollback:** install the Batch22 files again. A saved `ghost_threshold` key is ignored by Batch22.

## Cumulative Batch23 delivery record

| Date | Batch | Artifact | Branch / commit | Verification |
| --- | --- | --- | --- | --- |
| 2026-11-15 | 23 | EnemyBar2 addon folder without `data/`, plus a patch against the uploaded snapshot | `ghost-threshold-2026-11-15`, feature commit `6322d6c`; `master` fast-forwarded to the tip | Ten Lua 5.1 specs pass offline (lupa); user-reported live use "working great" (general) |

Earlier delivery records follow below and are unchanged.

## Batch23 user-supplied material

- `enemybar2-snapshot-2026-11-15.zip` — the user's working snapshot, including the user's `data/settings.xml`. It was read but not modified, and is not part of the delivery.
- Requests recorded in the order given: copy the main bar's ghost values to all bars and make Cioara's settings the global ones (deferred by the user, to be done manually); ghost hits only above 90%, literal rule, super shake unchanged, settings file untouched.

---

# Current testing batch — Batch22 Cioara defaults (2026-11-10)

- **Repository/branch:** `rerorriM-Mirrorer/enemybar2` / `cioara-defaults-2026-11-10`, based on the user-approved native-hide development branch `feature/native-target-hide-2026-11-09` at commit `105178747ca62f8906a9e96ca400862923eaefab`. Do not merge to `master` before live verification.
- **Request/source:** Use supplied `settings(20261110-095657).xml` to make Cioara's effective settings the new factory defaults for other characters. Resolve values by overlaying each `cioara` bar on the corresponding XML `global` bar, rather than copying only one section or shipping a user's saved settings file.
- **Changed values vs Batch21:** Main target `ghost_lift_up=0` (previously1), `ghost_drift_up=-1` (previously-2), `death_spark_h_cap=16` / `death_spark_v_cap=16` (previously5/7), and initial factory position x1490 rather than1520 at3840px width. Aggro stack direction `up` (previously down); 20px spacing and 200px width retained. Other Cioara preferences match the previous factory preset and its animation snapshot. No renderer/animation engine, DLL, or native hiding module modified.
- **User-controlled adoption:** Ordinary reload continues to merge factory defaults without overwriting existing saved character preferences. New `//eb defaults profile [t/st/ft/a/all]` resets selected bar groups to independent deep copies of the current factory preset, recomputes screen-relative positions and small-window width caps, and saves the current character. Default selection is `all`. The independent `hide_native_target` setting is preserved. Existing `defaults layout` / `defaults animations` behaviors are unchanged.
- **Code:** `defaultPreset.lua`, `factoryLayout.lua`, `enemybar2.lua`, `helpText.lua`, `tests/factory_layout_spec.lua`, `tests/entrypoint_spec.lua`, `README.md`, `TESTING.md`. Version `1.1.1-a.20261110.22`.
- **Packaging:** Use the complete feature branch source folder; do not overwrite `data/` or copy the uploaded personal XML into the addon. Retain `WORKFLOW.md` and this `TESTING.md` inside the installable addon folder when packaging. Keep PTHud unloaded and use HideParty's target-show configuration as recorded in Batch21.
- **Verification:** Source-level patch checks and XML cross-check are the available checks in this development session; Lua5.1 runner and FFXI were not available for execution. **In-game and automated Lua runtime testing remain pending.** Prior user-reported live acceptance concerns only the Batch21 native-hide baseline, not this revised profile.

### Batch22 focused tests

1. Back up `Windower/addons/enemybar2/data/settings.xml` and existing addon code. Install the full Batch22 branch over the addon, preserving data. Reload on Cioara; her saved positions, ghost animation, aggro direction, native hiding, and the other bars should remain unchanged.
2. On a character with older saved overrides, `//lua reload enemybar2` must **not** reset that character. Run `//eb defaults profile` to adopt Cioara's entire bar preset (not just animations), then reload. Check all four groups, including target width800, subtarget400, focus250, aggro200 (caps apply to small windows), aggro stacked up and the expected ghost timings. `//eb defaults profile t` should touch only main target settings.
3. At 3840x2160 expect fresh preset: target (1490,80), subtarget (1710,100), focus (1780,1800), aggro (2120,100), subsequent aggro rows 20px above. At1280x720 expect target (210,80), subtarget (430,100), focus (500,600), aggro (840,100). Confirm no clipping in small clients.
4. Preview `//eb preview ghost`, `//eb preview kill`, `//eb preview heal` and `//eb preview spark`. The main ghost should complete the .9s stationary vertical lift phase, then drift down1px over1s, without unexpectedly affecting horizontal motion; check the broader 16px-thickness closing glint.
5. Regression: test `//eb defaults animations` and `//eb defaults layout`, saved per-character isolation, target-of-target and distance text, aggro combat updates, native hide on/off, targeting cursor, zone/restart/unload, and no interference from PTHud/HideParty.

### Batch22 verification checklist

- `lua5.1 tests/factory_layout_spec.lua`
- `lua5.1 tests/entrypoint_spec.lua`
- `lua5.1 tests/native_target_spec.lua` and remaining existing regression suites
- `luac5.1 -p` on the changed Lua files and a code diff against feature/native-target-hide baseline
- Live character/resolution tests as above. Record actual results here without treating source checks as game execution.

## Cumulative Batch22 delivery record

| Date | Batch | Artifact | Branch / commit | Verification |
| --- | --- | --- | --- | --- |
| 2026-11-10 | 22 | Complete EnemyBar2 feature source (no personal XML or DLL) | `cioara-defaults-2026-11-10` (commit follows from branch history) | Source-level checks only; Lua5.1/live pending |

## Batch22 user-supplied material

- `settings(20261110-095657).xml` — user's exported settings, 2026-11-10. Cioara's `global` plus per-character values were combined; no saved data file was committed to the repository.

---

# TESTING.md

## Current testing batch — Batch21 native target hiding (2026-11-09)

- **Repository/branch:** `rerorriM-Mirrorer/enemybar2` / `feature/native-target-hide-2026-11-09`. Started from `cioara-appearance-2026-11-02`, retaining the complete Batch20 Cioara appearance and existing distance/animation behavior. `master` is unchanged.
- **Request:** Hide the built-in FFXI target bar while retaining the targeting arrow above the monster, controlled by EnemyBar2 rather than PTHud. Leave native party hiding with HideParty for now. No party-list changes and no changes to the C helper DLL.
- **Implementation:** New `nativeTarget.lua` uses the existing separately installed `hideparty_mem.dll` and PTHud's documented native offsets. Signature `66C78182000000????C7818C000000????????C781900000` resolves target pointer through `FFXiMain.dll`, and the helper follows the `base -> +0x08 -> render` chain. Set native background visibility `render+0x69=0`, keep text/cursor visibility `render+0x6A` unchanged, move native text Y `ptr+0x4E=0xFF`. Restore captured text Y and background visibility when disabling or unloading and when the same render object is still valid. No per-frame signature rescan; reset at zoning boundaries. Cutscenes temporarily restore the target UI.
- **Default/control:** New `settings.hide_native_target = true` global config default, merged without changing existing per-character bar settings. `//eb hidetarget [on/off]` or bare toggle; `//eb native_target [on/off]` alias. Status/help report it. If the helper DLL or signature is unavailable, this addition fails open (native target bar remains visible) and does not prevent the custom bars from working. Memory-only integration; the DLL is **not** copied into this repository or modified.
- **Code:** `nativeTarget.lua` (new), `enemybar2.lua`, `defaultPreset.lua`, `helpText.lua`, `README.md`, `tests/native_target_spec.lua` (new) and `tests/entrypoint_spec.lua`. Version `1.1.1-a.20261109.21`.
- **Dependency and conflict precautions:** Install trusted `hideparty_mem.dll` under `Windower/plugins/libs/`. Unload PTHud before testing; never run two native-target owners. With HideParty still managing party lists, run `//hp show target` and `//hp hide party0` (and party1/2 as needed) rather than `//hp hide all`: HideParty's target path also hides the 3D cursor. Do not overwrite personal `data/` or the existing settings.
- **Verification:** Code paths reviewed against current EnemyBar2, PTHud, and HideParty published source. Mocked test file authored for hide/restore, 3D cursor flag, repeated frames, changed target pointers, zone rescan, missing signature and missing DLL. These tests must be executed under Lua 5.1 before they can be recorded as passing. **Actual FFXI/Windower compatibility and cursor preservation remain unverified** as of this record.

### Batch21 first live acceptance — 2026-11-09

- **User report:** After installing the native target hiding integration, the user reported: "YES. IT WORKS GREAT AND I LOVE IT." This followed the explicit request to check whether FFXI's native target bar disappears while the 3D cursor remains visible.
- **Interpretation:** Initial in-game use was enthusiastically accepted; the primary target-hiding behavior is user-reported working. No independently captured game logs, screenshots or detailed test matrix were provided. Do **not** infer that toggle restoration, zone changes, logout, cutscenes, all target types, every character/window resolution, or DLL absence were each separately tested.
- **Milestone:** Preserve the installed `1.1.1-a.20261109.21` native-hide implementation as the first user-approved test baseline on the feature branch. The existing prior Batch20 Cioara appearance/animation baseline remains intact. Hold off on merging to `master` until broader lifecycle/regression checks are accepted.
- **Remaining checks:** Run the automated Lua suites and the live toggling/unload/zoning, multi-client, target-type, and helper-unavailable scenarios listed below before calling the change fully regression-verified.

### Batch21 live testing instructions

1. Back up the installed `enemybar2` directory and `data`. Download the feature branch ZIP, unpack, and copy the contained addon source over the installed `Windower/addons/enemybar2/` **without replacing data**. Confirm `hideparty_mem.dll` is in `Windower/plugins/libs/`. Unload PTHud; with HideParty loaded, do `//hp show target` followed by `//hp hide party0`.
2. `//lua reload enemybar2` and `//eb status`: confirm `.20261109.21`, hide native target ON, and no missing-helper/signature warning. Select and cycle through monsters, NPCs and party members in and out of combat; FFXI's native target panel/name should remain invisible, while the **3D target arrow** and EnemyBar2 target/subtarget/focus/aggro bars remain functional.
3. `//eb hidetarget off`: original FFXI target background and text return immediately. Arrow still appears. `//eb hidetarget on`: original target bar disappears again but arrow stays. Repeat with no target selected, subtarget menus, lock-on, camera movement, target changes and settings reload. Bare `//eb hidetarget` toggles. Check persistence after `//lua reload enemybar2`.
4. Zone, enter/exit cutscenes, log out/in, `//eb restart` and `//eb unload`; confirm the native target is restored when addon unloads and never remains displaced/missing unexpectedly. Re-enable and check hiding returns without flicker. Repeat on PC at 3840x2160 and a multibox/laptop window, confirming independent client state and no cross-client effects.
5. Test with helper DLL absent using a backed-up, disposable installation: EnemyBar2 should continue drawing its bars with an explicit warning; the native target stays visible and `//eb hidetarget off` remains possible. Restore helper afterward. Do not delete/move DLL while the game is running; change it between client sessions.
6. Regression: confirm Cioara bar positions, ghost motion, fade/flash/healing, target/subtarget/focus/aggro updates, distance readout, dragging, preview commands and status/help remain unchanged. Compare with Batch20 if there is a visual discrepancy.
7. If the targeting arrow disappears, first check that HideParty isn't hiding `target`: `//hp show target`. Report character, UI resolution, zone, whether PTHud was loaded, target type, and the exact behavior. Quick rollback: `//eb hidetarget off`; complete rollback: restore previous Batch20 code and reload.

### Batch21 source-level verification — 2026-11-09

- GitHub branch comparison against `cioara-appearance-2026-11-02` reports only eight intentional files changed: new `nativeTarget.lua` and its test; edits to `enemybar2.lua`, `defaultPreset.lua`, `helpText.lua`, `tests/entrypoint_spec.lua`, `README.md`, and `TESTING.md`. No renderer, animation, textures, DLL, or user data files modified.
- **11/11 static source-level assertions passed** against the committed feature branch: exposed helper functions; no writes to the shared cursor visibility byte `+0x6A`; restoration of original native text Y; pointer-identity guard; zone rescan mechanism; enabled default; saved command; per-frame enforcement; unload restoration; docs/tests present; version consistency.
- This is static inspection only. `lua5.1`/`luac5.1` was not available here, so neither `tests/native_target_spec.lua` nor the existing Lua suites were executed. Windower/FFXI loading, actual native rendering, DLL compatibility and crash-free operation remain **unverified**. Do not interpret the static assertions as gameplay or runtime test results.

### Batch21 automated checks

- Run `lua5.1 tests/native_target_spec.lua` in the addon repository directory; tests use a mocked helper module and do not touch a real process.
- Run `lua5.1 tests/entrypoint_spec.lua` and the existing test suite; confirm existing bar/command behavior and no change to player settings.
- Run `luac5.1 -p` on modified/new Lua files and compare the branch with its starting commit; ensure no changes to bar render/animation sources or `data/`.
- Capture results accurately, distinguishing simulated verification from live FFXI observations.

---


# Current testing batch — Batch20 Cioara appearance and high layout (2026-11-02)

- **Repository/branch:** `rerorriM-Mirrorer/enemybar2` / `cioara-appearance-2026-11-02`; forked from `distance-readout-2026-10-23` at `e4e13c024a171e6180de0603c9f9bde32e96311e`. The branch holds unverified development work; `master` stays unchanged.
- **User-supplied reference:** `settings(20261102-134803).xml`. Cioara's effective settings were read by merging the XML `global` frame sections with the `cioara` overrides. No character XML, data directory or literal character names are shipped as saved config.
- **Appearance:** main target width800, Arial14 bold/italic, ffxi skin, show target-of-target and distance. Distance `default` with x-24/y+9; color, trail/underbar glow, healing, shake, death spark and fade settings remain those of the effective reference. Subtarget width400; focus width250; aggro width200, target-of-target on, stacking down by20. All secondary roles use Cioara's 0.3s pulse; main uses0.25s. Existing character saves remain authoritative.
- **Ghost correction:** main and observed finishing ghosts lift 1px upward over0.9s, then descend 2px during1s fade. Same horizontal drift, fading, height fluctuation and attached flares; underlying ghost motion/rendering code unchanged. Closing glint stays at captured left endpoint. More fluttering is **deferred**.
- **Factory geometry (3840x2160 UI):** main x1520/y80 (centered), subtarget x1710/y100, aggro x2120/y100, focus x1780/y1800. UI-relative centering/reflow is resolved at first settings creation; main and related bar widths are capped only when too large for tiny clients. Existing saved positions are never silently replaced.
- **Opt-in adoption:** `//eb defaults layout` restores the arrangement for all groups, `//eb defaults layout t` for main only. Neither changes personal widths, colors or animation settings. The existing `//eb defaults animations` action retains its animation-only behavior. `//eb resetpos` still centers a selection; it does not restore the factory arrangement.
- **Code:** `defaultPreset.lua`, `factoryLayout.lua` (new), `enemybar2.lua`, `helpText.lua`, `README.md` and focused additions to `tests/entrypoint_spec.lua`, `tests/impact_commands_spec.lua`, `tests/factory_layout_spec.lua` (new). Version `1.1.1-a.20261102.20`.
- **Verification status:** source and command paths reviewed statically. Tests added for both 3840x2160 and 1280x720 factory positions, ghost height samples, the four bar presets, and explicit layout adoption. Lua5.1/Windower runtime and live visual checks are **not yet verified** in this authoring session. Prior tests remain historical, not new results.

### Batch20 live checks

1. On a fresh install (back up and temporarily isolate the existing addon `data` folder), confirm main centered high, sub/aggro just below and to the right, and focus lower center. Test a 3840x2160 client, a 1280x720 window and a small laptop client; confirm no bar clips after zoning/resolution changes.
2. On existing Cioara, reload and verify all saved bars remain unchanged. Run `//eb defaults layout t`: only the target position should move to the centered top. Run `//eb defaults layout`: all four bar groups take the new factory positions, retaining their existing widths, colors, text and animation tuning. Restart and verify persistence. Compare `resetpos` separately.
3. Test `//eb preview ghost`, `//eb preview kill` and observed killing hits. Both ghost types should shift up only1px and then travel down2px, with no extra y movement of the detached chunk. Vertical glow-height flicker should remain; glint stays anchored at its original endpoint. Compare upper/lower bright backgrounds for rectangular flare artifacts.
4. Recheck `//eb preview hp 5`, `preview heal`, `preview spark`, aggro row stacking/downward clipping, target switching, target-of-target labels, distance readout with main font and x-24/y+9 offset, dragging and Ctrl-grid snap. Verify existing animations, status/help formatting, and restart/unload behavior.
5. After visual acceptance, explore a flutterier opacity/edge animation as **a separate batch**; do not conflate it with this spatial correction.

---


## Current tests - Batch19 centered close emphasis and bands (2026-10-23)

- Request: enlarge near-band distance about its center with a small right/down nudge; expose near/far cutoffs in EnemyBar2. User reports Batch18 works great; that is live acceptance of the prior readout, not Batch19.
- Baseline public 0ab7f065c82d843cb2594081cd13ab972ad9a292, local cumulative b049ee8. Current GitHub AGENTS/WORKFLOW/TESTING read before editing. Working branch distance-readout-2026-10-23; version1.1.1-a.20261023.19. Cumulative presets retained in local delivery lineage.
- The drawing primitive remains right-justified for consistent bar attachment, but near enlargement measures normal and enlarged glyph widths and compensates half the difference. Vertical placement already centers measured text height. The enlarged number therefore grows around its normal center, then nudges +2px right/+1px down. Normal measurement is cached until the formatted label or emphasis state changes; unchanged readouts do not repeatedly resize the font.
- Per-bar defaults distance_near22/distance_far30, distance_close_x2/distance_close_y1. //eb near <yalms> [bar] and far aliases map to distance_near/far. Accept0..1000 with near<=far; all-frame validation precedes mutation. //eb distance_close_x/y <-500..500> [bar] changes the near-only nudge; zero removes it. General distance_x/y still offset both states. Omit values to report. All fields save normally and survive animation preset resets.
- Verification: Lua5.1 parsing and all eight mocked suites pass in cumulative and distance-only builds. Tests exercise measured center plus nudge, vertical center, exact boundaries, custom bands, invalid/inverted/NaN inputs, atomic all-bar rejection, aliases and preserved settings after animation reset. No live FFXI test performed for this revision.

### Focused live checks

1. Reload; status .20261023.19. Move across22 yalms slowly and compare normal/enlarged text: expansion should be balanced around the original number center, followed by a2px right/1px down nudge. Test both distance styles and two-/three-digit readouts; exact Windows font rendering remains a live check.
2. //eb distance_close_x 0 and distance_close_y0 remove the near-only nudge; restore2/1 if preferred. General distance_x/y remain independent. Test dragging, UI resize, target switching and reload persistence.
3. //eb near 18; //eb far 28. Check bright/enlarged <=18, lavender through28, muted beyond28. Restore22/30. Append all for every frame. Near above far or far below near must leave every selected frame unchanged.
4. Recheck previous readout placement, units-free formatting, hidden roles, missing target, and existing animation/cleanup smoke cases. Presets must retain bands and distance nudges.

---


## Current tests - Batch18 nested distance text (2026-10-23)

- User approved public publication of distance-only changes and requested distance nestled at the gauge end, with default bar text and regular DistancePlus text options, without a units marker.
- Baseline: local cumulative Batch17 bb9cf04; public distance-only Batch17 5f78c03 based on de9ffee. Current root guidance re-read directly from GitHub. Version 1.1.1-a.20261023.18. Distance-only publication uses distance-readout-2026-10-23; cumulative presets remain in the local delivery lineage.
- Reference image image(20261023-053517).png was inspected from the supplied attachment and appeared black. Exact reference placement therefore cannot be verified. Interpreted nesting as number centered in the gauge right tip, x+width-8 and vertical center y+5.5; measured text height determines top edge. New distance_x/y offsets permit adjustment. Action label retains its separate row above the bar.
- Verified DistancePlus defaults directly: Verdana11, bold=false, italic=false, 1px outline RGB20/10/12. distance_style distanceplus uses these; default follows bar font/bold/italic with rounded .8x size and original2px outline. Both retain proximity coloring and +1 close emphasis. Missing fields merge to distanceplus/0/0 without touching main font choices. No unit suffix.
- Commands: //eb distance_style <default|distanceplus> [bar], //eb distance_x <-500..500> [bar], //eb distance_y <-500..500> [bar]. Omit values to report. Positive x moves right, positive y down. all supported; legacy set forms work. These presentation fields are excluded from animation preset resets.
- Verification: all Lua files parse under Lua5.1; eight offline suites pass in cumulative and public distance builds. Added checks cover captured font flags/outlines, regular vs inherited styles, center anchoring, offsets, validation and preservation across animation resets. Real Windower rendering/in-game acceptance remains pending.
- Install complete cumulative overlay, reload, check .20261023.18. No settings/data XML shipped. Existing three presets included in download.

### Focused live checks

1. Compare //eb distance_style distanceplus and //eb distance_style default. Verdana should be regular; default should follow the bar font/bold/italic. Only distance changes. No apostrophe or other units suffix should appear.
2. The number should sit in the right tip. Adjust //eb distance_x -2 or //eb distance_y 1 one at a time if needed; reset each to0. Check close emphasis, three-digit distances, compact bars, long names, action labels, drag, UI resolution changes and reload persistence. Report overlap with long name/HP labels before final acceptance.
3. Apply animation presets; distance typography/offsets persist. Recheck distance on/off, colors across22/30, missing target, cutscene, zoning and restart cleanup. Screenshot reference is unavailable visually; exact match remains to be confirmed by user.

---


## Current tests - Batch17 integrated distance (2026-10-23)

- Repository rerorriM-Mirrorer/enemybar2; public branch distance-readout-2026-10-23 starts at de9ffee (spark-visibility-2026-10-19). Current AGENTS/WORKFLOW/TESTING read directly from GitHub. Version 1.1.1-a.20261023.17.
- Request: integrate DistancePlus Default into EnemyBar2 near the right bar end, retaining specialized modes in DistancePlus. Read DistancePlus source on Windower-Addons/distanceplus-ffxi-ui and compare raw value and presentation. Distance is sqrt(target.distance), with invalid/negative/nonfinite data displayed as --. No model-size or action-range adjustment.
- Presentation: one decimal, no suffix; Default bands near <=22 RGB254/251/255, mid <=30 RGB161/159/206, far >30 RGB88/85/132. Near text grows by1px from the rounded .8x bar font size. Number is right-aligned at x+width-4, above the bar at y-font_size+2. Action text reserves its measured width plus8px. Dragging/recovery recomputes anchors. Existing per-bar fonts retained.
- Main distance activates once on existing configurations using distance_display_revision=1. Later distance off persists. Other-role visibility retained. Commands: //eb distance on/off [t/st/ft/a/all]. Presets preserve visibility. Missing distance displays -- rather than inventing coordinate fallback.
- Verification: all Lua files parse under Lua5.1, eight mocked suites pass including new distance suite. Covers raw field vs conflicting coordinates, missing/negative/NaN/infinite input, zero, exact22/30 boundaries, font reset, action spacing, moving/resizing UI anchor, visibility and destruction. Additional actual-entrypoint smoke checks verify one-time activation and retained off marker. No live FFXI testing performed.
- Publication separates distance-only changes from private preset snapshots. Cumulative delivered package additionally retains previously delivered Batch16 presets; public distance branch contains no Cioara XML snapshot. Prior preset publication restriction remains unresolved.
- Install: complete overlay under enemybar2/; replace matching files then //lua reload enemybar2. No data/settings XML or literal saved coordinates shipped. Status should report .20261023.17.

### Focused live checks

1. Check main readout above right endpoint; compare against //dp default while both track the same target. One decimal should agree except possible update timing. Move across22 and30 boundaries, including slopes and stairs; inspect actual behavior without assuming client-field elevation semantics.
2. Enable //eb distance on st, ft or a only if desired. Drag each group and change UI resolution. The number follows its own bar; action text and HP/name remain legible. Test long actions and compact widths; exact native font extents/visual placement need in-game acceptance.
3. Try //eb distance off, reload, and verify it stays off; restore on. Other hidden role settings remain hidden. Test target switching, missing target, cutscenes, zoning, restart/unload and setup mode. Preview modes intentionally hide distance as before.
4. Recheck ghost/kill/heal/spark and existing presets in the cumulative build. DistancePlus retains specialized modes and has no dependency on EnemyBar2.

---


## Current tests — Batch15 spark visibility (2026-10-19)

- Branch: `spark-visibility-2026-10-19`, baseline `dc55ab2` from the current animation branch. Version `1.1.1-a.20261019.15`.
- User feedback: endpoint anchoring is correct; the death sparkle feels too subtle/incomplete. Independently capped arm thicknesses requested. Earlier acceptance statements remain historical below.
- Change: default new `death_spark_style vivid` increases horizontal/vertical thickness ceilings from 3/3 to 5/7px and uses square-root opacity falloff. Same two textures/primitives, same center, bloom geometry, onset, lifetime, snapshot ownership and trigger rules. Existing saved size/alpha/duration remain untouched. `classic` reproduces Batch14 rendering, ignoring the new caps.
- Controls: `//eb death_spark_style <classic|vivid> [bar]`, `//eb death_spark_h_cap <1..16> [bar]`, `//eb death_spark_v_cap <1..16> [bar]`. Omit values to report; `all` supported. Horizontal cap sets its height; vertical cap sets its width. Actual thickness also scales with size (5/16 and 7/16 respectively), minimum 1px. Caps are ceilings, not forced widths. Defaults 5/7px.
- Install: complete overlay under `enemybar2/`; back up installed addon/data, replace matching runtime files, then `//lua reload enemybar2`. No data/XML shipped. Status lists version, style and both caps. Do not run animation defaults to test this pass.
- Verification: all 25 Lua files parse in Lua 5.1; seven mocked suites pass. Focused comparisons cover classic 3/3 vs vivid 5/7 at size64, independent 2/11 caps, brighter mid-release, unchanged centers and expiry, captured cap ownership, enum/range validation and existing trigger/cleanup behavior. `ffxiGauge.lua`, hit tracking and all textures are unchanged. No live FFXI/Windower test performed.

### Focused live comparison

1. `//eb status`: verify `.20261019.15`; record character, UI resolution and current spark size/alpha/duration. Keep those three settings identical during A/B comparisons.
2. `//eb death_spark_style classic`, then `//eb preview spark`. Wait for it to finish. `//eb death_spark_style vivid`, then `//eb preview spark`. Repeat against bright and dark backgrounds. Both must bloom at the same fixed left HP closing foot, after the same red collapse; vivid should look fuller and retain brightness longer. Preview forces spark on, but respects saved alpha (zero still hides it).
3. In vivid mode compare `//eb death_spark_h_cap 3` with `5`, then `//eb death_spark_v_cap 3` with `7`, previewing after each. At small sizes actual thickness can remain below its cap. Optional size64 makes cap comparisons obvious; first record size and restore it afterward. Do not change alpha/duration between comparisons.
4. Repeat `//eb preview spark a` using `death_spark_style classic a` / `vivid a`. `//eb preview kill` checks the combined ghost; real small-HP kills check one spark per observed death, stationary center after shake/aggro reflow, and unchanged nonlethal hits. Switch target, zone and restart to check cleanup.
5. Restore caps5/7 if changed. Leave vivid enabled if preferred. Immediate visual rollback: `//eb death_spark_style classic all`. Full runtime rollback: reinstall the prior complete package and reload; no saved settings reset required.

- Delivery: complete ZIP named `enemybar2-2026-10-19-batch-15-spark-visibility-complete.zip`; archive snapshot comment records its exact Git commit. Package includes existing cumulative guides/tests. Live acceptance remains pending.

---


## Current Development Status — 2026-10-18 (attribution normalization)

- **Repository / branch:** `rerorriM-Mirrorer/enemybar2` / `underbar-glow-2026-10-17`; starting source `987a60a86fe75f48b39fcf484e443ad901da2566`.
- **Change:** Normalize collaborative author headers, comments, tests, and texture-adaptation credit to **A**. Preserve `mmckee` and `akaden` in `_addon.author`, Square Enix attribution, all existing tests and historical batch records.
- **Verification:** All 24 prior references removed; exact-word search, strict substitution-only diff review, and Git whitespace check passed. The change is text-only; animation logic, settings and textures are untouched.
- **Live FFXI status:** No additional in-game testing. Batch14 death-spark acceptance is still pending.
- **Next:** Perform existing Batch14 live checks and confirm the published branch head.

---

## Current tests — Batch14 BarFiller2 closing glint (2026-10-18)

- **Repository / branch:** `rerorriM-Mirrorer/enemybar2`, `underbar-glow-2026-10-17`; baseline Batch13 published `a435f46`. Root AGENTS/WORKFLOW/TESTING read directly from the current GitHub branch before editing. Local worktree started clean; prior source history remains preserved.
- **Version / install:** `1.1.1-a.20261018.14`. Complete install overlay, including Batch13 killing ghosts/main healing and the two sparkle PNGs. Overlay the `enemybar2/` folder, replace matching files and reload. No `data`, saved XML or character positions shipped; new settings merge without resetting existing experiments. BarFiller2 itself is not required at runtime.
- **Implementation source commit:** `c9e206c` (`Add closing death glint using BarFiller2 sparkle arms`). Documentation is committed separately; delivery identifies the published snapshot with the exact final tree.
- **Source inspected:** current `BarFiller2_CtrlDrag_Grid_Test3_Complete.zip`, Library identity `libfile_570d42b0b5288191a153a93acaa4be5a`. Read its `trust_gauge.lua` sparkle drawing and inspected the textures. Reuse the exact unchanged `assets/slider/sparkle_gain_arm_h.png` (33x9) and `sparkle_gain_arm_v.png` (9x33), confirmed byte-identical after copying. They provide the thin white/gold core and soft halo. No new raster artwork or DAT extraction was performed.
- **Behavior:** one glint on each observed visible positive-HP->0% transition, independent of `ghost_hit`. For animated damage trails, queue at observation and bloom after the existing.15s collapse. Without an animated damage trail, use immediate onset. Capture the unshaken left foot at x+6/y+5.5; aggro hide/reflow, target switching and bar destruction do not move or cancel it. Repeated0% updates do not duplicate it. Scene/lifecycle cleanup cancels queued and visible glints through the existing detached-effects cleanup path.
- **Default tuning:** all native roles enable `death_spark`; alpha230, horizontal peak16px/vertical12px, lifetime.2s. Fast20%-of-lifetime rise and softer80% release, without repeated pulsing. Two primitives per event; position/size/alpha are set before visibility. Scalars are captured at birth so later settings changes do not alter an existing accent.
- **Controls:** `death_spark [on/off] [bar]`, `death_spark_alpha <0..255> [bar]`, `death_spark_size <2..64> [bar]`, `death_spark_duration <.05..2> [bar]`. Optional bar defaults main; `all` supported. Bare numeric commands report. `//eb preview spark [bar]` shows20%->0% with ghost disabled and sparkle forced on only for that temporary preview; configured alpha/size/duration remain in force. `//eb preview kill` combines the ghost and enabled sparkle.
- **Offline verification:** all25 Lua sources parse under Lua5.1 (`lupa.lua51`); seven suites pass: death_spark, dynamic, entrypoint, impact_commands, impact, recovery_death and underbar. New checks cover pre-onset invisibility, peak/fade/expiry, geometry-before-reveal, original endpoint after hide/move/destruction, snapshot ownership, overlap cleanup, repeated zero, nonlethal/hidden/immediate suppression, independent ghost switch, zero opacity, per-role commands and isolated preview. Existing motion/healing/underbar/critical/lifecycle tests pass. ZIP is checked against committed bytes, including both PNGs.
- **Live status:** visual feel, brightness and actual Windower texture filtering await this test. Prior live praise remains recorded under Batch13; no new live result is inferred. Reported ghost-flare rectangular flashes, per-hit asymmetry, continuous-flash roles and essential-only help/message cleanup remain separate work.

### First live checks

1. Reload and verify `.20261018.14` with `//eb status`. `//eb preview spark`: watch the left closing endpoint after the red collapse; one small cross-shaped white/gold glint should bloom and fade. Reissue to compare. `preview spark a` checks the compact role.
2. `//eb preview kill` should show the finishing chunk plus a separate closing glint. Compare `//eb death_spark off`, then preview kill again; the ghost should remain. `//eb preview spark` still demonstrates the glint because it forces its switch on only in preview. Restore `//eb death_spark on` for live comparison.
3. Try `//eb death_spark_size 24`, `//eb death_spark_duration .3`, or `//eb death_spark_alpha 255`, previewing between changes. Defaults16/.2/230. Alpha0 suppresses the sparkle, including the sparkle-only preview. `//eb death_spark off all` disables every role independently of ghosts.
4. Kill main and aggro targets with small remaining HP. The glint should remain at the original left foot even after aggro removal/reflow; no glint should jump onto a replacement target. A large killing hit must still create only one finishing chunk and one glint per visible bar. Disappearance without an observed0% remains insufficient to infer death.
5. Check repeated previews, preview off/replacement, target switches, dragging during a kill, hide/show, settings recreation, zoning, cutscenes and restart/unload. Existing detached effects finish after ordinary hide; scene/lifecycle cleanup cancels all. Confirm no orphaned glints or destroyed-image errors.
6. Recheck `//eb preview heal` (main-only ornaments), `preview hp 5`, large-hit ghost tuning and setup/grid movement. Compare sparkle legibility against bright sand/sky and dark scenes on Cioara and the small clients.

## Current tests — Batch13 finishing ghosts and main recovery (2026-10-18)

- **Repository / branch:** `rerorriM-Mirrorer/enemybar2`, `underbar-glow-2026-10-17`; baseline published Batch12 `7103e741c96c667834aff95603db9e3db18ede2a`. Read current branch AGENTS/WORKFLOW/TESTING directly before editing; NPCMirror main WORKFLOW remains the same shared reference. Local worktree was clean at the start.
- **Version / install:** `1.1.1-a.20261018.13`. Complete install ZIP; overlay `enemybar2/`, replace matching files and reload. No saved `data`, settings XML or character positions included. New fields merge into existing saves; no animation-preset reset is required.
- **Implementation source commit:** `6bc39be` (`Add finishing-hit ghosts and main-bar recovery glow`). Documentation is committed separately. Publication preserves the exact final tree through authenticated GitHub access; published commit is reported with delivery.
- **Ghost rule:** observed loss >=75 HP percentage points OR observed positive HP->0, while visible with `ghost_hit` enabled. Repeated0% samples create no extra chunk; overlapping conditions create one ghost. Small finishing chunks use their remaining HP width and scale glow/flare height by sqrt(loss/.75), capped at1; their flare width is capped at half the chunk. Existing large ghosts keep their configured dimensions. Detached ghosts survive bar hide/destruction and end independently.
- **Recovery:** only the main native FFXI bar gains the green halo, moving white flare and pale-green destination flare. Geometry follows the exposed recovery interval from displayed fill to target HP; size and alpha settle as it closes. Uses saved `heal_duration` and `healing_effect`; new `healing_glow` controls the ornaments independently. Defaults: halo alpha160/height12px; flare alpha230/height24px/width6px. Other bars retain prior healing behavior. Runtime role, rather than character names or saved configuration markers, determines the main bar.
- **Previews:** `//eb preview kill [bar]` demonstrates20%->0%; `//eb preview heal [bar]` demonstrates35%->85%. Main preview receives the main role; focus/subtarget/aggro previews do not gain recovery ornaments. Existing HP and ghost previews remain.
- **Offline verification:** all23 Lua files parse under actual Lua5.1 (`lupa.lua51`); six suites pass: dynamic, entrypoint, impact_commands, impact, recovery_death, underbar. New tests exercise tiny/large finishing ghosts, exact lost width, duplicate-zero suppression, immediate/hidden reset suppression, surviving live-bar destruction, main-only recovery, geometry/drag, fade/size settling, damage and identity interruption, switches, zero-alpha behavior, previews and full image cleanup. Windower rendering and live FFXI cadence remain to be tested.
- **Live baseline feedback:** on2026-10-18 user reports the existing animations still looked good after another day of play. This confirms appearance feedback for the prior build, not live validation of Batch13.
- **Deferred:** separate death sparkle (asset brief in DESIGN-NOTES), per-hit asymmetry, role-based continuous flashing, reported ghost-flare rectangular flash investigation, essential-only help and consistent ordinary-message formatting. No confirmed diagnosis of that rectangular artifact is claimed.

### First live checks

1. Reload; `//eb status` should report `.20261018.13`. Retain saved tuning; the new recovery defaults merge automatically. `//eb preview kill` should produce a small finishing ghost; `//eb preview ghost` should retain the existing large ghost appearance. Repeat each to check cleanup.
2. Kill real targets from small remaining HP (including1–20%) on the main bar and aggro rows. Each observed positive->0 transition creates one ghost, even across repeated0% updates. Aggro rows still disappear promptly while detached ghosts finish. The client must expose0%; disappearance without an observed death cannot create a reliable killing ghost.
3. `//eb preview heal`: green halo across the recovering interval, white advancing edge, pale-green destination edge. Both follow its shrinking width; ornaments disappear when fill settles. If useful, compare `//eb heal_duration .6` then restore your prior duration (default.35s). Check against bright and dark scenes.
4. Compare `//eb preview heal ft`, `st`, and `a`: prior recovery behavior, without these new ornaments. `//eb healing_glow off` disables main ornaments while retaining normal healing growth; `on` restores. `//eb healing_effect off` disables the underlying recovery feedback as before. Restore on after comparison.
5. Tune `healing_glow_alpha`, `healing_glow_height`, `healing_flare_alpha`, `healing_flare_height`, and `healing_flare_width`; values are listed above and in README. Re-preview after each change. Integer alpha0..255; heights/width0..100px. Setting `heal_duration0` snaps with no transient ornaments.
6. Check repeated healing, healing interrupted by damage, target switching, hide/show, resizing/dragging, previews off/replacement, zoning/cutscenes and restart/unload. Check no green flare transfers to a new identity or remains after the live bar disappears. Retest critical foreground/red pulse, underbar proportional glow, setup/grid and basic multiclient layout.

The separate death sparkle remains proposed: one tiny four-point white glint with a faint rose-gold halo at the endpoint where the red trail closes, lasting roughly.15–.25s. Inspect BarFiller2 sparkle assets first; no FFXI DAT identifier has been verified.

## Current tests — Batch12 tunable flicker, latest preset and shared UI conventions (2026-10-17)

- **Repository / branch:** `rerorriM-Mirrorer/enemybar2`, `underbar-glow-2026-10-17`. Baseline published Batch11 `248454b` has the same tree as local implementation `8a5b2fe`. Existing local history is preserved.
- **Guidance:** read current branch AGENTS/WORKFLOW/TESTING directly from GitHub before editing. Read NPCMirror `ffxi-NPCmirror/main/WORKFLOW.md` after the user's reminder and compare: both are identical blob `bc17a173c779a7b921aed1d4bf8c539368aa3730`. No workflow rewrite was needed.
- **Version / install:** `1.1.1-a.20261017.12`. Complete install overlay with docs inside `enemybar2`; no `data` directory, uploaded XML or character names included. Reload after replacing matching files. Existing saved values remain in force; new fields merge normally.
- **Implementation commit:** local `d273ae6`; publication uses an equivalent GitHub snapshot with its exact tree because shell HTTPS write credentials are unavailable. The published commit message retains this source reference; delivery commit is reported with the package. Documentation is committed separately.
- **New defaults source:** supplied `settings(20261017-053248).xml` (Library identity `libfile_71925f2308988191ba3f7f8b8505a32d`), read from the attached local copy. Deep-merge globals plus Franklet overrides for each frame and omit literal positions. New installs use screen-relative positions. Lionstag's differing character overrides remain his own saved experiments; they are not hardcoded by character name.
- **New main defaults:** foreground/underbar period.1/.1s, trail alpha255,2s hold/.5s slide, text1.2s, classic/both shake. Ghost alpha100; contact0, lift distance0/0 during.9s, hover0, fade1s, drift-1up/1right, glow alpha255/height33/duration10, flares alpha200/height60/width33. Underbar alpha50/glow height33, flare alpha78/height45/width30. Width400/font14 are new-install defaults; animation-preset adoption retains installed widths/fonts/positions.
- **New default behaviors:** ghost chunk stays white while fading; flash alternate color white with main alpha0 (pink/off); underbar proportional sizing enabled at25% exposed-width reference, height curve.5/width curve1, minima2/4/1px; ghost height snap with minimum.35/strength1 and glow flicker enabled. Each has independent controls to compare or restore previous behavior. Other frame flash alpha remains255 unless explicitly changed.
- **Available checks:** all22 Lua sources parse under Lua5.1; five suites pass: impact, commands, underbar, dynamic, and entrypoint smoke. Render/game APIs are mocked; no live FFXI/Windower result is claimed. Default snapshot was checked against the supplied XML excluding positions; packet/tracker logic is unchanged. Further pixel/visual inspection is internal evidence only, not live cadence validation.

### First live checks

1. Overlay, `//lua reload enemybar2`, `//eb status`: verify .20261017.12. Existing characters can explicitly apply the new preset with `//eb defaults animations` (main) or `//eb defaults animations all` (each frame's own preset). Check that installed positions, widths, fonts and visibility remain in place. Do not run preset adoption if retaining current saved animation experiments.
2. `//eb preview hp 5`: main preset alternates pink/off at.1s. Compare `//eb foreground_flash_color 255 205 220`, `//eb foreground_flash_alpha 160`, then re-preview. Alpha255 gives full-opacity chosen color; alpha0 restores pink/off. Normal resource tint stays separately controlled by `color`. Underbar stays red through critical HP.
3. `//eb preview ghost`: compare white release with `//eb ghost_fade_to trail`, then restore `white`. Compare `//eb ghost_height_mode off`, `smooth`, `snap`; height minima/strength accept0..1. `//eb ghost_glow_flicker off` restores steady glow opacity independently of height modulation. `ghost_period 0` gives steady full size/opacity apart from contraction/final fade.
4. `//eb preview hp 50`, then `75`, then `95` to compare different exposed damage widths. Underbar size is capped at configured maxima; its reference25 means full size when25% of inner gauge width is exposed. Shrinking below that reduces height/width continuously. `//eb underbar_size_mode fixed` restores prior fixed maximum heights; `scaled` restores proportional sizing. Test during repeated real hits, trail interruption, healing and death.
5. `//eb`, `//eb help flash`, `//eb help underbar`, and an unknown command: deterministic chat-only help, with separately colored prefix/syntax/arrow/description and no console echo. Help/status list all new controls and reports. Use README for detailed ranges and definitions.
6. `//eb setup on`: reminder appears. Hold either Ctrl while dragging to snap the group anchor to10px increments; release Ctrl for free drag and release the mouse to save. `setup all` preserves relative spacing. Check at small-client boundaries where bounds may take precedence over grid alignment. The grid feature itself pre-existed; this batch adds the reminder and right-Ctrl support.
7. Start a preview and try `//eb restart`, including repeated requests; one lifecycle command should be dispatched and all live/preview/ghost images cleaned. `//eb unload` should likewise clean once. Reload after unloading. Retest setup exit on all four clients, native bar loading without dragging, target changes, main0% hold and immediate dead-aggro removal.
8. On Cioara's large screen compare readability against dark and bright scenes, actual bar width/UI resolution, and other visible bars. Report maximum-size glow, tiny-wisp behavior, ghost flicker, and critical foreground color/opacity separately. Ideas in `docs/DESIGN-NOTES.md` remain proposals, not silently enabled effects.

### Offline test scope

- `impact_spec`: prior impact timing, interruptions, detached snapshots and image cleanup.
- `impact_commands_spec`: real command parsing, enum/RGB/alpha validation, per-bar/all/report forms, preset layout preservation, help channels, bare/unknown commands and one-shot lifecycle dispatch.
- `underbar_spec`: exposed interval geometry, primitive layering, endpoint positions, shrinking, red pulse, healing, death/hide cleanup and75-point threshold boundaries.
- `dynamic_spec`: size-curve maxima/minima and monotonicity, fixed/scaled comparison, snapped/smooth/off height phases, contact/zero-period handling, custom foreground RGBA, white/trail fade snapshot ownership, glow flicker and lifecycle idempotence.
- `entrypoint_spec`: load the real addon entry point with mocked client/rendering dependencies; config initialization, help, both Ctrl keys, snapping/saving, preset application, full resource cleanup, duplicate restart, unload callback and queued prerender after cleanup.

## Current tests — Batch 11 HP-preview and exposed-underbar hotfix (2026-10-17)

- **Repository / branch:** `rerorriM-Mirrorer/enemybar2`, `underbar-glow-2026-10-17`; baseline published snapshot `ff65121`, identical tree to local Batch10 packaged source `8a035e3`. Current branch AGENTS/WORKFLOW/TESTING were read from GitHub before this fix. Original local history is retained on `underbar-glow-local-history-2026-10-17`.
- **User observation:** unable to see underbar glow/flares; `preview hp <1..100>` did not work. User clarified expected location as the red interval exposed immediately after the live HP fill shortens.
- **Confirmed parser defect:** `(is_hp and args[3] or args[2])` fell through to the HP number when the optional frame was absent. `preview hp 5 t` passed old tests, while bare-frame `preview hp 5` failed. Fixed with explicit frame selection; new regression tests cover both forms,50%, subtarget and invalid values.
- **Renderer correction:** prior decoration covered the entire underbar from its fixed origin and was created below the opaque trail. Now it covers only current HP edge to animated trail edge, draws above the trail/below foreground, and uses a brighter red tint. The glow disappears when the exposed interval reaches zero; it never gains a white critical pulse.
- **Version / install:** `1.1.1-a.20261017.11`; complete overlay ZIP with no data directory. Replace matching addon files and reload. All saved ghost, layout and underbar settings remain in force.
- **Offline verification:** all16 Lua sources parse under Lua5.1; all three regression suites pass. Underbar tests assert exposed interval geometry, endpoint positions, actual primitive creation order, brighter tint, shrinking and cleanup. Shipped textures were composited using actual mocked renderer geometry for visual inspection; this is not a live Windower rendering test. Live feel remains pending.

### Live retest

1. `//lua reload enemybar2`, then `//eb status`: version .20261017.11.
2. `//eb preview hp 50` without a final `t`: expect a chat confirmation and visible HP demonstration. Glow/flares should decorate the exposed red section during the saved trail hold/slide, then disappear once it catches up. Repeat `//eb preview hp 5` to compare the critical normal/white foreground while the underbar stays red.
3. For an obvious size/brightness comparison, optional main-bar values: `//eb underbar_glow_alpha 160`, `//eb underbar_glow_height 6`, `//eb underbar_flare_alpha 220`, `//eb underbar_flare_height 16`, `//eb underbar_flare_width 6`. Reissue `//eb preview hp 50`. Existing subtle defaults80/3/140/8/3 and saved experiments are not overridden by this update.
4. Check `//eb preview hp 5 t`, `//eb preview hp 10 st`, `//eb preview ghost`, preview replacement/off, setup exit, target changes and healing. Confirm >=75-point ghost hits remain unchanged and the red underbar/glow remain stationary during shakes.

### Publication correction / retained history

The Batch10 statement below that its commits remained local records the initial blocked attempt. After explicit user approval, snapshot `ff65121` was published to this branch through connected GitHub access; its Git tree matches the ZIP source exactly. Direct shell pushing lacks HTTPS credentials, so later publications use the same authenticated connector. Local commit IDs and original history are retained.

## Current tests — Batch 10 underbar glow and critical color flash (2026-10-17)

- **Repository / branch:** `rerorriM-Mirrorer/enemybar2`, `underbar-glow-2026-10-17`.
- **Baseline:** local Batch 9 package source, commit `83bee99`; current GitHub `master` AGENTS/WORKFLOW/TESTING read directly before editing. The animation branch had not previously been pushed. Current shared guidance was adopted in a separate commit; prior testing history below is retained.
- **Version:** `1.1.1-a.20261017.10`. Complete overlay install; merge the ZIP's `enemybar2` folder into `addons`, replacing matching files, then `//lua reload enemybar2`. No `data` folder or user XML is included.
- **Implementation commit:** `6356ff4`; shared-guidance adoption `4ef8646`. Both are local. Automatic approval review rejected the push to `origin` (`rerorriM-Mirrorer/enemybar2`) as an unverified publishing destination without authorization; no alternative publishing method was attempted. Delivery documentation is committed separately.
- **Requested behavior:** ghost remains triggered by observed losses >=75 HP percentage points; underbar pulses normal/brighter red from 50% downward, never switches to white; critical foreground alternates normal/white at <=10% while retaining opacity. Small underbar glow/flares follow its full width and both endpoints.
- **Available verification:** all Lua sources parse under Lua 5.1 via `lupa.lua51`; impact, command and underbar regressions pass with image/client mocks. These are offline checks, not live Windower or FFXI testing. Live filtering, perceived brightness and multiclient feel remain pending.

### Live comparison checklist

1. Reload and run `//eb status`: verify version .20261017.10, new underbar settings and your saved layout/ghost tuning. Enter/exit `//eb setup` on each client and confirm the prior placeholder-ID hotfix still holds.
2. `//eb preview hp 50`, then `//eb preview hp 5`. Each lasts 8 seconds. At <=50% the underbar stays normal/brighter red; at <=10% the foreground alternates normal/true white with no quarter-opacity phase. Compare `//eb preview hp 11` to confirm foreground stops flashing above 10%.
3. `//eb preview ghost`: compare the existing large ghost with the new smaller underbar glow. The underbar's right flare follows its held edge, then follows its shrinking edge; ~~the left flare stays at the underbar's origin~~. **Correction, Batch11:** the left flare now follows the stationary current-HP edge, bounding only the exposed damage interval. Neither follows the hit-shake offset. Drag in setup and change width to check both endpoints follow the gauge.
4. Tune one value, then preview again: `//eb underbar_glow_height 3`, `//eb underbar_glow_alpha 80`, `//eb underbar_flare_height 8`, `//eb underbar_flare_width 3`, `//eb underbar_flare_alpha 140`. Values shown are the new defaults. Append `all` for all bars; omit numeric values to report. Size ranges 0..100; alpha must be integer 0..255.
5. `//eb underbar_glow off`, then `on` to compare. Glow alpha 0 removes only the soft middle; flare alpha or width 0 removes only the flares. Compare `//eb low_hp_pulse off` / `on` separately; it retains its established control over both low-health layers.
6. Verify healing suppresses the red glow during green healing feedback; target switching, hide, zero HP, setup exit, cutscenes and unload leave no persistent flares. Repeated previews replace the demonstration; detached ghosts still finish. Main retains its brief 0% hold; dead aggro bars disappear immediately.
7. Actual >=75-point HP losses should still produce ghosts; smaller losses should not. The offline renderer test covers 74-point versus exactly 75-point boundaries. The tentative 100%-kill-only restriction was superseded by the user's clarification; no threshold change was made.

### Supplied tuning reference and observations

- `settings(20261017-043401).xml`, uploaded 2026-10-16 in America/Chicago, was read from the supplied file. Franklet inherits global settings and overrides the main bar: foreground/underbar .1/.1s; ghost alpha100, no contact/hover/lift distance, .9s lift phase, -1px upward drift (1px down) / inherited1px right during1s fade; glow alpha255/height33/duration10; flare alpha200/height60/width33. Glow duration is capped by the ghost's lifetime. Classic shake remains selected; saved impact-only `shake_hold 10` and `shake_super_px 1` therefore do not affect classic shake. Positions and all saved tuning are preserved.
- Franklet's `trail_color.alpha=255` overrides the global128, so his trail is already fully opaque and only its color pulses. The same .1-second clocks apply independently, while `pulse_period` retains a separate older saved shortcut value.
- This XML was supplied as a visual reference, not a request to overwrite every frame's defaults. No user-specific positions or XML are shipped in the package. Existing defaults and ghost settings are unchanged; only the six new underbar settings are introduced.
- The previous attachment `settings(20261017-043127).xml` was XIVParty configuration, not an EnemyBar2 tuning source.
- Bind/debuff correctness review, Trust-style skin, distinct full-health finishing effect and bottom-centre-relative saved position controls remain outside this batch.

## Agent entry-point adoption — 2026-10-16

- Added [`AGENTS.md`](AGENTS.md) to direct repository-aware coding agents to read the current `WORKFLOW.md` and `TESTING.md` before making changes.
- **Commit:** [`23103ed`](https://github.com/rerorriM-Mirrorer/enemybar2/commit/23103edd4d769fd7bdaf3336fad4649e4dfe41ea).
- **Scope:** Documentation only; no addon code changed, testing ZIP generated, or in-game test performed.
- **Continuity:** Earlier testing and development records below remain intact.

## Package layout convention — 2026-10-16

- **Repository:** Keep `WORKFLOW.md` and `TESTING.md` at the repository root.
- **Testing ZIPs:** Include both inside the installable addon folder alongside the README and code. For patch/test-only bundles without an addon folder, place both next to the delivered files. No redundant outer ZIP-root copies.
- **Reference commit:** [`17983fb`](https://github.com/rerorriM-Mirrorer/enemybar2/commit/17983fb57b589311bc36702064ec0a993edffe03).
- **Verification:** Documentation only; no game code changed and no in-game tests performed for this instruction update.
- **History:** Previous ZIP-root conventions remain below as historical records, with dated corrections where they were stated as current instructions.

# Current tests — Batch 9 impact shake and ghost glow (2026-10-13)

1. Reload, then `//eb status`: **1.1.1-a.20261013.9**. Your saved positions, widths, trail color/alpha, pulse periods, text timing and ghost movement should remain.
2. Run `//eb preview ghost`. New defaults use `shake_style impact`, a .05s solid white ghost contact, and contracting glow with bright edge flares. With `super_settle both`, the shake jumps 8, -4, 2, -1, then centre over .15s; the random initial direction may reverse it. Red underbar and text stay still. Preview uses the selected bar's actual tuning.
3. Compare `//eb shake_style classic`, then `//eb shake_style impact`. Try `//eb super_settle off`, `small`, and `both` between previews. In impact mode these choose 2, 3 or 4 phases rather than restarting weaker sequences. Ordinary/medium hits use the same decreasing pattern at smaller strengths; check those during combat.
4. Tune examples, previewing after each: `//eb shake_super_px 10`, `//eb shake_hold .06`, `//eb shake_step .04`, `//eb shake_horizontal .25`. Reset to 8, .05, .033333333, 0 to compare. There is no tween between shake positions.
5. Compare `//eb ghost_glow off` / `on`; tune `//eb ghost_glow_alpha 200`, `//eb ghost_flare_height 12`, `//eb ghost_flare_width 4`, `//eb ghost_glow_duration .6`. Try `//eb ghost_glow_color 255 50 75`. `ghost_glow_alpha 0` hides only the middle, `ghost_flare_alpha 0` hides only edges. Re-preview to see updated snapshots.
6. Try `//eb ghost_contact_duration .1`, then .05; set 0 to restore immediate lift/flicker. Existing ghost lift/hover/fade begin after this contact hold, adding it to total duration. The glow duration starts after contact and is capped by the chunk's lifetime.
7. Append `st`, `ft`, `a` or `all` to any tuning command; omission means main target. Bare numeric/color/style commands report values; bare `ghost_glow` toggles. Original `set <setting> <bar> <values>` and frame-first shorthand remain. Try invalid style, negative duration, fractional alpha and unknown bar; settings should stay unchanged. Reload after tuning and verify persistence.
8. Repeated previews, `preview off`, clearing/switching targets and changing settings should leave detached chunks finishing at their original positions. Zoning, cutscene, logout and unload should clean up all glow/flare/chunk images. Watch multiple consecutive ghosts for lingering images.
9. Retest zero-HP aggro removal and main's brief zero display; healing interrupted by damage; independent foreground/underbar pulses; basic setup and `setup all` dragging; repeated setup exits on all four clients. A distinct 100%-kill finisher and Bind/debuff review are deferred.

## New tuning commands

All use `//eb <command> <value> [t/st/ft/a/all]`, except the RGB and on/off forms shown. See `enemybar2/README.md` for the full existing command list, accepted ranges and examples.

| Command | Default | Purpose |
| --- | --- | --- |
| `shake_style impact/classic` | impact | New decreasing sequence / previous shake. |
| `shake_small_px`, `shake_large_px`, `shake_super_px` | 1, 4, 8 | First displacement in pixels for each tier. |
| `shake_hold`, `shake_step` | .05, .033333333 | First hold / subsequent holds in seconds. |
| `shake_rebound`, `shake_decay` | .5, .5 | First rebound ratio / subsequent reduction ratio. |
| `shake_horizontal` | 0 | Horizontal component relative to vertical; negative reverses it. |
| `super_settle off/small/both` | Existing setting; main both | Impact phase count 2/3/4; prior meaning in classic mode. |
| `ghost_contact_duration` | .05 | Solid white stationary contact hold before lift/flicker. |
| `ghost_glow on/off` | on | Both glow and edge flares; bare toggles. |
| `ghost_glow_color <r> <g> <b>` | 240 76 100 | RGB tint; flares use a paler version. |
| `ghost_glow_alpha`, `ghost_flare_alpha` | 160, 230 | Separate maximum opacity, integers 0..255. |
| `ghost_glow_height` | 6 | Additional reach above and below the chunk, pixels. |
| `ghost_flare_height`, `ghost_flare_width` | 18, 3 | Additional upward reach / width, pixels. |
| `ghost_glow_duration` | .4 | Glow contraction/fade after contact, seconds. |

## Batch record and verification

- **Baseline:** exact `enemybar2-2026-10-13-setup-hotfix.zip` contents, version .20261013.1; restored as local commit `4e89c7c` because earlier local-only development history was unavailable in this workspace. Root workflow uses the already-consolidated repository document.
- **Contents:** complete runtime `enemybar2/` overlay, including two new procedural gradient assets and three neutral ghost silhouettes, three neutral ghost silhouettes and `ghostMotion.lua`; root `TESTING.md` and consolidated `WORKFLOW.md`; no saved `data/settings.xml`.
- **Offline:** Lua 5.1 parsing and deterministic motion/renderer/command tests passed. Exact phase boundaries, interruption, stationary underbar, independent snapshots, false toggles, zero durations, invalid arguments and complete cleanup are exercised. This does not establish Windower's live image filtering or final animation feel.
- **Prior live result:** user reports all four clients entered/exited setup without errors on the .20261013.1 hotfix. That is the observed setup result, not certification of every prior feature.
- **Current live result:** awaiting this batch's in-game comparison.
- **Animation commit:** `5fc8457` on `impact-glow-2026-10-13`; committed locally, not pushed. Documentation/package records are a separate commit.

---

## Previous tests and deliveries (preserved)

# Current tests — setup exit hotfix (2026-10-13)

1. Reload and check `//eb status` for **1.1.1-a.20261013.1**.
2. On Franklet, enter `//eb setup`, then close with `//eb setup off`. Repeat twice. No get_mob_by_id string/number error should appear; unneeded aggro guides must disappear.
3. Repeat with `//eb setup all` and `//eb setup st`. Exit and confirm real aggro entries resume correctly. Try `//eb preview ghost` and confirm the latest shake/ghost settings remain.

Root cause: setup rendering uses the label "Aggro Target Name" as its identity. The new killing-hit scan passed that string to get_mob_by_id after setup closed, aborting each draw before the guides could hide. The scan now looks up only numeric entity IDs; setup-label identities are cleared by normal live update/hide handling.

A regression reproduces two setup exits using a numeric-only API mock, checks hidden guides, then verifies live aggro resumes. Offline Lua5.4 parse and regression checks pass; live Windower testing remains pending. Saved settings and animation behavior remain unchanged.

---

## Previous batches (preserved)

# Current tests — Batch 8 quicker super-hit jolt

1. Reload; `//eb status` reports **1.1.1-a.20261012.8**. Run `//eb preview ghost` using your current settings.
2. Super-hit jumps now hold6px for.05s, opposite8px for.05s, then rest for.03s. Settling begins at.13s. Compare `super_settle off`, `small`, `both`: total shake durations.13s/.25s/.43s respectively. Starting direction remains random.
3. Confirm ordinary small/medium hits retain their prior timings, the red underbar stays still, and the ghost's configured lift/hover/fade/flicker are preserved. All tuning commands and saved settings remain.

Offline Lua5.4 parsing and regression checks pass, including exact super-hit phase boundaries and settling modes. Live Windower comparison remains pending. Full runtime overlay without saved configuration.

---

## Previous batches (preserved)

# Current tests — Batch 7 discrete shakes and Franklet defaults

1. Reload and check `//eb status` for **1.1.1-a.20261012.7**. Saved settings remain authoritative. Run `//eb preview ghost`; use `//eb super_settle both t`, `small`, or `off` to compare.
2. Every hit shake now jumps immediately to its offsets and holds them: small+1/-1/0 over.12s; medium+3/-4/0 over.18s; super+6/-8/0 over.30s. First direction remains random; no tweening between offsets. Super settling uses the same discrete medium/small phases. Red underbar/text stay stationary. Ghost lift/drift and HP/text transitions stay smooth.
3. Observe ordinary small hits, medium hits and a real superhit. Repeated damage restarts the appropriate shake. New target identity resets shake. Preview repeatedly, switch targets and reload after tuning. All Batch6 tuning commands remain available.
4. New-install defaults use settings(7).xml global values merged with Franklet overrides: main400px, sub200px, focus250px, aggro100px/sixrows/up/20px spacing; trail alpha255 allframes. Main animation_duration3, text_duration1.2, trail_delay2, trail_duration.5, show_diston, super_settleboth; ghost1px up/0right in.1s, .3s hover, 2.5s fade, inherited9px up/1right drift and.1s flicker. Main foreground/underbar periods.25/.25; otherframes.2/.2. Other fonts, tints and toggles resolve from the supplied globals. Positions stay screen-relative for new installs; installed saved positions remain.
5. Existing configurations are not overwritten by adopting new defaults. Verify Franklet's supplied positions and Lionstag's own settings remain after overlay/reload. This package contains no data/settings.xml. No animation command was removed.

## Verification and reference

Offline Lua5.4 parse and deterministic regressions pass: exact held offsets at boundaries/intermediate times, both starting directions, settling/interruptions, default preset values, plus prior renderer/preview/death/migration/tracking checks. Windower/Lua5.1 live comparison remains pending. User reports Batch6 preview looking excellent and supplied settings(7).xml as the current candidate; subsequent nudging is expected.

Reference: settings(7).xml uploaded2026-10-12, read directly from supplied attachment. Defaults resolve global+franklet fields; do not import literal screen positions or character names into runtime settings. The source attachment is unmodified.

---

## Previous batches (preserved)

# Current tests — Batch 6 tuning and ghost preview

1. Reload and confirm **1.1.1-a.20261012.6** with `//eb status`. Existing layout, colors, text duration and saved pulse timing should remain. User reported Batch5 working well and observed the ghost in-game; this does not certify every edge case. This batch passes offline tests and awaits live testing.
2. Try `//eb foreground_period 0.25 all` and `//eb underbar_period 0.1 all`. At10% and below, foreground sharply alternates100%/25% alpha on its own clock; underbar smoothly pulses brighter red/white on its separate clock. At50–above10%, foreground is steady and underbar pulses normal/brighter red. `//eb pulse_period 0.2 all` sets BOTH clocks. Bare individual commands report values. Old saved shared periods seed missing split clocks; new installs default.25/.1, and the shared shortcut defaults.2.
3. Kill aggro enemies: entries disappear on the draw update observing0HP and remaining rows close the gap. A previously visible killing-hit ghost still finishes. A live1HP enemy must remain. No death hold remains on aggro/subtarget/focus; only main retains its accelerated countdown and.65s total0HP display/auto-detarget hold.
4. Run `//eb preview ghost` (main), or `//eb preview ghost a`. Observe6px up/1px right in.2s, .8s hover, then9px up/1px right while fading and returning to red in1s. Ghost opacity flickers smoothly100–0–100 on a.1s full cycle, multiplied by the final fade. Red trail stays in place. Reissue preview to replace the demonstration; already-detached ghosts finish. Preview requires ffxi skin and is unavailable during cutscenes. `//eb preview off` closes the demonstration; detached ghosts finish normally.
5. Tune initial movement with `ghost_lift_up`, `ghost_lift_right`; additional fading movement with `ghost_drift_up`, `ghost_drift_right`. All accept pixel values (negative reverses direction), then optionalbar. E.g. `//eb ghost_lift_up 3 t`. Tune seconds with `ghost_lift_duration`, `ghost_hover_duration`, `ghost_fade_duration`. Lift/hover may be0; fade must be positive. Changing settings preserves existing ghost snapshots; rerun preview for the new values.
6. Tune `//eb ghost_alpha 180 t` for maximum opacity; `//eb ghost_period 0 t` disables flicker; `.1` restores it. Bare commands report values; `all` applies to allframes. Alpha0..255 integer, movement-100..100px, durations0..10s (fade.01..10), split periods.02..10s. Try invalid inputs and confirm settings are unchanged.
7. Compare `//eb super_settle small t` (default), `both`, and `off` using preview. Super6/-8/0px in.3s; small adds a1px nudge in.12s (.42s total); both adds3/-4/0px in.18s then1px in.12s (.60s total). With hit_shake off, no shake. Text and red underbar remain stationary.
8. Switch/clear targets or change settings during real ghosts. Reload after tuning and inspect status. Test previews repeatedly, zoning/cutscenes/logout/unload cleanup, healing interruption, main death hold, setup/edit/move dragging and locks. Existing assets and tracking rules remain; Bind review is separate.

## Commands and defaults

| Command | New default | Unit |
| --- | --- | --- |
| foreground_period | .25 | seconds/full cycle |
| underbar_period | .1 | seconds/full cycle |
| ghost_lift_up / ghost_lift_right | 6 / 1 | pixels |
| ghost_drift_up / ghost_drift_right | 9 / 1 | additional pixels |
| ghost_lift_duration / ghost_hover_duration / ghost_fade_duration | .2 / .8 / 1 | seconds |
| ghost_alpha | 255 | maximum alpha |
| ghost_period | .1 | seconds/full cycle;0 disables |
| super_settle | small | off/small/both |

Every tuning command accepts a value then optional t/st/ft/a/all; omission of the value reports it. Existing saved split clocks take precedence over migration. Preview uses configured appearance/motion, forces ghost_hit on for demonstration, and draws at the selected frame's current position.

## Verification

Offline Lua5.4 parsing; renderer/identity/commands/ghost lifetime/flicker, independent clocks, settling sequences, main death hold, immediate aggro removal, settings migration, repeatable preview cleanup and prior tracking regressions pass. No Lua5.1/Windower live execution is claimed. Complete runtime overlay without saved data/settings; root development guides included.

---

## Previous batches (preserved)

# Current tests — Batch 5 ghost, critical HP and death display

1. Reload; `//eb status` should report **1.1.1-a.20261011.5**, all animation timings and switches. Keep your installed layout/settings. Try `//eb text_duration 1 all`; use `//eb pulse_period 0.3 all` to compare the new default with your saved period.
2. Observe a loss of **75 percentage points or more**. A separate lost-segment copy immediately turns white at full configured bar opacity. It lifts12px in.2 seconds, eases into a white hover until1 second, then drifts another10px up/10px right, turns back to the base trail red and fades over the final second. Total2 seconds. Main trough/foreground shake6px one way,8px the other and return in.3 seconds; red trail stays stationary. `ghost_hit off` disables the ghost and its extra shake tier, retaining normal hit shakes.
3. Switch/clear targets during any ghost phase, or change a setting that recreates gauges: ghost stays at its original position and finishes. Multiple chunks can coexist. Zone/cutscene/logout/unload clears ghosts. Existing cap/body assets are unchanged; no Trust skin is included.
4. Between50% and above10%, only the red underbar smoothly pulses normal red/brighter red. Foreground stays its normal resource tint and opacity. At exactly10% and below, underbar pulses brighter red/white while foreground sharply alternates100%/25% opacity. Baseline underbar opacity still increases linearly across100–0% HP; healing takes priority until its transition ends.
5. Observe death with a long text duration. Remaining displayed HPP counts to0 in at most.15 seconds; foreground empties immediately and red trail collapses in.15 seconds. The observed dead target remains for.65 seconds total, including at least.5 seconds at0%. Auto-detarget preserves this short hold. Repeated0HP observations must not restart it. Selecting a different target replaces the death display immediately, without transferring its count/hold. Ghosts remain independent. No hold can be created if0HP was never observed.
6. Check aggro death/recovery/reordering. Dead entries still have the1-second maximum cap; displayed death holds end sooner. Missing entries may retain their own brief death display in an unused slot; reassigned slots immediately display the new identity. Explicit hiding, cutscenes and logout cancel the hold. Renderer recreation resets death holds.
7. `//eb edit on`, `//eb move all on`, `//eb move off` are setup aliases: basic individual drag versus explicitall arrangement drag is preserved. `//eb help` is grouped by purpose; `//eb status` includes timings. `//eb trail_color 167 57 96 t` sets base trail RGB and preserves trail_alpha. Bare `//eb trail_color all` reports RGB. Test your current saved alpha200 and other frame colors remain separate.
8. Invalid colors outside0..255/fractional RGB, width outside16..4096, font size outside1..72, aggro count outside1..32, or spacing outside0..4096 must report an error without modifying settings (dimension controls require integers). Old syntax and short aliases remain compatible. Test reload, healing interrupted by damage, small hits and setup modes.

## Batch record

- Offline Lua5.4 parsing and deterministic/mock regressions pass, including death countdown/hold, identity replacement, ghost geometry/lifetime, critical thresholds, command validation and prior packet/debuff fixes. Live Windower/Lua5.1 testing remains pending.
- Supersedes Batch4 animation details; previous records are preserved below. User preferred text_duration1 and requested a stronger two-second white ghost plus underbar-only pulsing above criticalHP. New default text_duration remains.22; saved experiments remain intact.
- Current assets retained. Boundaries and Bind/debuff removal rules remain unchanged.

---

## Previous batch and historical record

# Current tests — Batch 4 animation and controls

1. Reload and check `//eb status` for **1.1.1-a.20261010.4**. Confirm your existing layout, widths, fonts and baseline trail alpha remain.
2. Set `//eb pulse_period 0.3 all` to try the new default on existing saved settings. A full cycle lasts .3 seconds; critical foreground states each last .15 seconds. Existing saved periods are deliberately preserved on reload.
3. Watch the red underbar: opacity rises linearly from the configured baseline at100% HP to full bar opacity at0%. Between50% and10% its color steadily brightens with falling HP, without a color pulse. Below10% it smoothly pulses toward an even brighter red, while the foreground sharply alternates full/25% opacity. The10–25% foreground retains its smooth white fade, now with a25% opacity floor. Healing temporarily takes priority.
4. Test an observed HP drop **greater than75 percentage points**: the lost segment flashes pale pink-white, returns toward its red tint, lifts4px and fades over.35 seconds. Switch targets immediately: the detached chunk must finish at its original screen position. Try `//eb ghost_hit off all` / `//eb ghost_hit on all` for comparison. Normal target clearing and bar recreation preserve it; zoning, cutscenes, logout and unload clear it.
5. Kill a target during either the red hold or its slide. The foreground empties immediately and the trail starts racing to zero over.15 seconds. A ghost, if triggered, finishes independently. A0HP aggro entry must disappear within1 second even if its enmity record remains; recovering HP re-enables it.
6. Try `//eb targetof a` (toggle whom aggro enemies target), `//eb targetof off a`, `//eb action on t`, `//eb distance off all`, `//eb debuffs a`, and `//eb targeticon t`. `//eb show st` / `//eb hide st` control bar visibility. Legacy commands still work.
7. Try `//eb fontsize 11 st`, `//eb spacing 27`, `//eb stack up`, then bare `//eb stack`. Spacing and short stack commands affect aggro only. `//eb width`, `//eb pos st`, `//eb font all`, `//eb trail_alpha all` report current values. A toggle with `all` uses the inverse of the main bar's setting as one shared state.
8. Regression: `//eb setup on` shows all bars with individual dragging; `//eb setup all on` moves the arrangement; `//eb setup st on` limits dragging to subtarget. Test healing interrupted by damage, small-hit shake without red name flash, and large-hit shake. Boundaries and Bind behavior are unchanged.
9. Observe tracked debuffs wearing off/expiring during play. Offline checks verify unrelated packet IDs never enter action-message parsing and sparse status IDs receive expiry cleanup. No live packet capture or FFXI execution is claimed here.

## Batch record

- Offline Lua5.4 parsing and mocked renderer, lifecycle, command, animation, aggro and tracking regressions pass. Lua5.1/Windower live validation remains pending.
- Full runtime package, with no saved settings/data. Keep your installed configuration. No installation walkthrough is repeated.
- New default pulse period.3 seconds; baseline trail alpha default remains128 (your saved200/255 is retained). Brightening endpoints are RGB224/86/130 and255/130/160 for this test; the original red remains167/57/96.
- User reports Batch3 working very well and brighter healing text looking better; prefers trail_alpha around200, and previously preferred a.4-second cycle. The new.3-second cycle is the requested comparison.
- Ghosts reflect observed HPP changes, which can combine several hits. Exactly75-point losses do not trigger them. No below2.5% effect or Bind-rule change is included.

---

## Historical testing record (preserved)

# TESTING.md

This document belongs in the repository root and in development/testing packages. Private development and testing record.

## Current testing batch — Batch 3 controls and feedback
- **Version:** `1.1.1-a.20261008.3`. Full runtime overlay; merge `enemybar2/` into the installed addon and reload. No `data` or saved settings included. Root development documents are included.
- **Status:** Lua5.4 parse and mocked regression checks pass; this batch awaits live FFXI testing. Lua5.1/Windower live execution has not been performed here.
- **Commit:** `Refine setup dragging, stack controls and health feedback` follows brighter-text commit `35b40ca`; see git history for SHA.
- **Layout reference:** Supplied `settings(6).xml` has Franklet main400 at470,688; sub300 at470,660; focus250 at470,630; aggro180 at890,563 with six rows and27 spacing, inheriting down. Character fonts12/10/10/10. Resolution not supplied in this file. Preserve installed configuration. Bounds can still reposition groups that exceed the current UI area.

### Live checks for this batch
1. `//eb setup on`: all bars visible; each group moves separately. `//eb setup all on`: entire arrangement moves together. `//eb setup st on`: all visible, only subtarget draggable. Exit with `//eb setup off`.
2. `//eb stack` toggles aggro up/down. `//eb stack up` and `//eb stack down` set it explicitly; legacy stack_dir remains. Bounds may move the stack to keep its full extent on screen.
3. Observe small hits: one-pixel nudge, percentage counts down, no red text flash. At>=25 percentage-point loss text flashes red; over50 retains larger shake. Underbar remains stationary.
4. Below50% red underbar grows progressively more opaque. Between10% and25% fill smoothly fades toward white/transparency; below10% fill blinks pink opaque/transparent with sharp edges, .7 seconds per state by default. Healing interrupts these effects until its transition finishes. ZeroHP hides the fill.
5. Try `//eb trail_alpha 166 all` for65% baseline opacity; `//eb trail_alpha 128 all` restores50%. Observe the difference both above and below50% health. `//eb low_hp_pulse off all` disables the low-health opacity/pulse/blink effects.
6. Reload on Franklet and confirm saved widths/positions/fonts remain. Try the bright healing-text green and damage interruption. Existing locks and bounds controls should still work.

## Previous testing patch — brighter healing text
- **Batch:** 2026-10-08 / Batch 2 color comparison.
- **Contents:** Only `enemybar2/bars.lua`, plus root development documents. Requires Batch 2 already installed; merge the runtime folder and reload enemybar2. Addon version remains `.20261008.2` because this patch does not replace the entry point.
- **Change:** Healing name/percentage flash uses RGB 53/242/100 (`#35F264`), sampled from the upper green reference. The linear .25-second fade, .22-second count-up, and existing healing underbar color remain unchanged.
- **Test:** Observe healing, then damage interrupting healing. Compare green legibility against the prior pale green. This color comparison awaits live feedback.
- **Live results, October 8:** User confirms Batch 1 working and Batch 2 animation looking good; this does not certify every individual edge-case check below.
- **Queued adjustments:** Small shake on all damage; red name flash only for losses >=25 percentage points; white/transparency pulse below25%; strengthen red underbar opacity from50% downward; setup visibility/dragging refinement. These are not included in this color-only comparison.

## Previous testing batch
- **Batch:** 2026-10-08 / Batch 2 — healing, text feedback, hit shakes and low-HP pulses.
- **Package type:** Separate testing overlay, `enemybar2-2026-10-08-batch-2.zip`. Contains Batch 1 controls plus additional animation; merge `enemybar2/` into Windower/addons. Development documents remain at package root; no saved settings are shipped.
- **Version:** `1.1.1-a.20261008.2`.
- **Status:** Offline regression and deterministic animation checks pass. ~~No live result is claimed for either new batch.~~ Correction: user subsequently confirmed Batch 1 working and praised Batch 2 animations in-game. Batch 1 package remains unchanged for separate testing.
- **Changes:** Healing extends a green underlay immediately while the white foreground grows and returns to its configured tint. Name/percentage flash green for healing or the sampled red for damage and fade to semantic color; percentage counts from the displayed number. Damage interrupts healing. >25/>50 percentage-point HP drops shake caps/trough/foreground by the specified small/large sequence; the underlay stays stationary. Below25/below10 opacity/color pulses follow the specification. No extra below2.5 effect has been invented.
- **Installation precautions:** Back up installed addon/data. Test Batch 1 first if isolating the red trail; install Batch 2 afterward. To return to Batch 1, restore its runtime files. Extra unused Batch 2 modules can remain, but new settings will be ignored by Batch 1. Existing widths, colors, locks and layout settings remain; previously migrated subtarget/focus presets do not migrate again.
- **Reference study:** See `docs/ANIMATION.md` for links and the distinction between source findings and our design choices. Reviewed summaries/abstracts and a developer health UI walkthrough; embedded videos were not watched.

## Live FFXI testing:
0. Reload and verify `.20261008.2` using `//eb status`. Repeat the Batch 1 regression guide retained below.
1. Observe an enemy receiving healing or a focus target recovering HP: green underlay should extend immediately, with white foreground growing back to its resource tint over .35 seconds. No healing effect should be borrowed from a previous target ID.
2. Name/percentage should flash green during recovery and the sampled red on damage, fading to normal status color in .25 seconds. Percentage should count up/down in .22 seconds; a new change starts at the displayed number, including damage during healing. Supporting labels retain their usual color.
3. Test recovery interrupted by a hit: green/white should switch directly into red damage feedback, with a held damage trail and count-down. Repeated recovery updates should continue from the displayed fill/number. Text can temporarily lag actual HP by the configured short count duration.
4. Observe an HP drop >25 points and >50 points of maximum health: small nudge or larger 3/4-pixel sequence should return to the saved base position. The trail and name text stay stationary. Test near screen edges and drag during a shake; the base position must not drift. HPP samples can combine multiple attacks, so thresholds apply to observed updates.
5. Below25%, foreground opacity cycles 100–50% while red underneath brightens. Below10%, foreground shifts toward white while fading to zero, then returns. At zero, pulse stops. Clear/reselect and switch between same-named targets to verify reset. Below2.5% currently keeps the below10 behavior.
6. Individually disable using `//eb healing_effect off`, `//eb text_effect off`, `//eb hit_shake off`, `//eb low_hp_pulse off`; append `all` for every frame. Restore with on. Check disabled feedback stays disabled after reload.
7. Tune `//eb heal_duration .35`, `//eb text_duration .22`, `//eb pulse_period 1.4`. A zero text/heal duration snaps that transition; pulse_period must be >0. Run on Franklet and Lionstag and report whether the pulses/shakes fit FFXI's pace. Current font, bold/italic and semantic colors should remain correct.

- **Next step:** Collect separate Batch 1 and Batch 2 live results. Tune restrained timing/intensity and decide below2.5% behavior together. Exact optional-text bounds and visual asset filtering remain live follow-ups; do not promote untested work to main/master.

---

## Previous batch — Batch 1 (retained guide)
- **Batch:** 2026-10-08 / Batch 1 — movement, native frame styles and delayed damage trail.
- **Package type:** Testing overlay, `enemybar2-ffxi-main-target-test.zip`; runtime files under `enemybar2/`, development documents at package root. Merge only `enemybar2/` into Windower/addons. No character settings are shipped.
- **Version:** `1.1.1-a.20261008.1`.
- **Status:** Offline checks pass; this batch awaits live FFXI testing. Existing native appearance has user-confirmed live results; new behavior does not yet.
- **Changes:** Always-draggable visible groups unless locked; optional bounds and runtime recovery on UI resolution changes; whole-layout dragging in setup/all, individual setup groups; shorter commands retaining legacy syntax; center-screen reset; native TP-blue subtarget and pink focus; bold/italic controls; delayed translucent red damage trail sampled from the supplied swatch, RGB 167/57/96, alpha 128.
- **Installation precautions:** Back up the installed addon and its `data` folder. Reload after merging files. Existing subtarget/focus skin and color are updated once to the requested presets, with a saved revision marker; subsequent customizations remain intact. Widths and saved positions are retained. Enabled bounds may recover an out-of-view position at runtime without saving it until you move/reset a frame.

### Batch 1 live FFXI testing:
0. Reload with `//lua reload enemybar2`; run `//eb status` to verify `.20261008.1`. Confirm all four frame types retain native caps at load-in.
1. Use `//eb setup on`. Drag one bar: all frames should move together without losing their arrangement. Toggle off with `//eb setup off`.
2. Use `//eb setup st on`, then `//eb setup a on`: only that group should appear and move; aggro row spacing and stack direction should remain intact. Exit setup.
3. Drag a visible live bar without setup. `//eb lock` should prevent live dragging; `//eb unlock` restores it. Setup deliberately overrides locks. Ctrl-drag still snaps to the grid.
4. Try `//eb pos 300 400`, `//eb width 400`, and `//eb bold off all`; legacy `//eb set width t 400` should still work. `//eb italic off st` controls name italics separately.
5. With `//eb bounds on all`, drag toward every screen edge and try a smaller UI resolution. Gauge geometry should stay reachable. `//eb bounds off all` allows deliberate off-screen placement; `//eb resetpos` recovers main at screen center and `//eb resetpos all` centers the arrangement while preserving spacing. Oversized groups cannot fit fully; their size is retained and they are anchored at an edge. Long names and optional target/action text may extend past gauge bounds; exact text-edge clipping remains a follow-up.
6. Fight a target: the foreground should jump immediately on damage; a 50%-opaque red trail should hold for 1.5 seconds, then shrink over .45 seconds. Repeated hits restart the hold. A hit during shrinking freezes that edge and restarts the hold. Name/percentage still report actual HP immediately in this batch.
7. Switch between same-named enemies, clear/reselect a target, and observe aggro row reorder: trails must reset rather than transfer between monsters. Test zero HP, hide/show, reload, and drag while a trail is active. Healing currently uses the earlier simple fill slide and clears the damage trail.
8. Tune with `//eb trail_delay 1.5` and `//eb trail_duration .45`; `//eb damage_trail off` returns to the previous foreground-slide behavior. Repeat on Franklet and Lionstag at their different resolutions.

- **Next step:** Report visual timing and dragging results. Batch 2 will add healing growth, name/percentage transitions, configurable large-hit shakes and low-HP pulses after animation reference study. The below-2.5% effect is undecided. Main/master remains the earlier baseline until live testing earns promotion.

---

## Previous tests and checks
- **Offline, Batch 2:** Batch 1 suite plus deterministic recovery growth/tint, counting interruptions, name/percentage color restoration, strict shake thresholds, stationary underlay, low-HP opacity/color and reset/disabled-effect checks pass. Ten runtime Lua files parsed using Lua5.4; Lua5.1-compatible code, with live Windower/LuaJIT behavior pending. No new live results claimed.
- **User-confirmed, 2026-10-07:** Revised native main bar loads correctly without dragging; user praised appearance. Green aggro stack appearance confirmed. Screenshot at 1280×720 shows setup layout. Existing .18-second HP motion described as nice on 2026-10-08.
- **User observation, 2026-10-07:** Off-screen saved main position on Franklet required editing global XML before setup dragging. This motivated resetpos and resolution recovery.
- **Offline, revision .4:** Geometry, deferred primitive-size reset, identity, aggro selection, settings commands, resetpos and cleanup passed with mocked Windower APIs under Lua 5.4. This does not verify game rendering or LuaJIT timing.
- **Offline, Batch 1:** Same regression suite extended for trail hold/restart/interrupt/completion, zero HP and identity reset; whole-layout and single-group mouse dragging; locks; shorter/legacy commands; text flags; UI recovery and disabled bounds. Nine runtime Lua files parsed with Lua 5.4; implementation uses Lua 5.1-compatible syntax. No live FFXI checks performed by Codex.

## Delivered packages and documents
| Date | Associated Batch | Item | Type | Commit / reference | Notes |
| --- | --- | --- | --- | --- | --- |
| 2026-10-07 | Native appearance revisions | enemybar2-ffxi-main-target-test.zip | Testing package | Chat: “That’s much better”; “I LOVE HOW THE BARS LOOK” | Actual native assets, load-size recovery, opacity, green aggro, initial HP slide. |
| 2026-10-07 | Revision .4 | Same package, updated | Testing package | Local commit `8464272`; chat: “I need that eeb resetpos” | Screen-aware defaults and resetpos; GitHub sync failed at delivery. |
| 2026-10-08 | Batch 1 | Same package; root development documents | Testing overlay | See branch Git history and version `.20261008.1` | First red-trail test, controls and styling. |
| 2026-10-08 | Batch 2 | enemybar2-2026-10-08-batch-2.zip; docs/ANIMATION.md | Testing overlay/reference notes | See branch Git history and version `.20261008.2` | Separate package preserves Batch 1 for isolated tests. |

## User-provided materials, observations, and requests
| Date | Associated Batch | Item | Type | Commit / reference | Notes |
| --- | --- | --- | --- | --- | --- |
| 2026-10-07 | Native appearance | 51.DAT; HP MP BARS COOL.jpg | Uploaded references | Native atlas provenance in assets/ffxi/source/provenance.json | Source artwork and desired native appearance. |
| 2026-10-07 | Recovery | img_20261007_113853.jpg; settings(4).xml | Screenshot/settings | Chat: “On Franklet’s current lower resolution” | Screenshot 1280×720; width600 and aggro stack up. |
| 2026-10-08 | Batch 1 | trailingbarred.bmp | Uploaded swatch | Chat: “This red, please :)” | Dominant flat RGB 167/57/96; translucent trail requested. |
| 2026-10-07–08 | Batch 1 / 2 | Movement, styles and animation specification | Chat requests | “Maybe Enemybar2”; “When hit”; “And while healing” | Preserve staged delivery. Trail first; recovery/text, shakes and low-HP effects follow. |
| 2026-10-08 | Development conventions | NPCMirror root TESTING.md, DESIGN.md, WORKFLOW.md, AGATHOS.md | Repository references | NPCMirror/main fetched 2026-10-08 | Format and shared conventions adopted. Keep history; correct using strikethrough and explanatory notes rather than deleting. |


## Repository documentation adoption record (preserved)

# TESTING.md

Read this first when preparing or evaluating a development/testing batch. This cumulative, project-specific record belongs at the repository and testing-package roots alongside `WORKFLOW.md`.

## Current testing batch — documentation adoption (2026-10-13)

- **Project:** EnemyBar2 (`rerorriM-Mirrorer/enemybar2`).
- **Batch:** Documentation-only adoption; no addon testing package or executable changes.
- **Starting default-branch commit:** `23f18c83bb776644e764be77f81a5955f6ebc56a` (`master`).
- **Documents:** Added root `WORKFLOW.md` and `TESTING.md`.
- **Reference:** [NPCMirror consolidated workflow](https://github.com/rerorriM-Mirrorer/ffxi-NPCmirror/blob/main/WORKFLOW.md).
- **Verification:** Check root filenames and links; compare migration against its starting commit and confirm only Markdown documentation changed.
- **In-game testing:** Not performed for this documentation-only change; existing addon behavior has not been revalidated.

- **Recorded migration commit:** [`7300e6b`](https://github.com/rerorriM-Mirrorer/enemybar2/commit/7300e6bae4cb7e0fd7d9b0b77deb9dcfeee2aace).
- **Verified result:** Git comparison against the recorded starting commit lists Markdown changes only; `WORKFLOW.md` and `TESTING.md` exist at the repository root. No Lua source paths changed.

## Tests for the next functional batch

List the requested change, actions to perform, expected outcomes, previously working behavior to retest, and results actually observed. For UI positioning tests, record the character, resolution, visibility state and actual observed behavior when relevant.

## Previous tests and checks

No historical test results were reconstructed or verified during this documentation migration. Preserve previous testing materials and bring forward only accurately attributed results when reviewed.

## Cumulative changelog

- **2026-10-13 — Navigation refinement:** Corrected the heading levels for the Testing Packages and Shared Development Conventions sections in `WORKFLOW.md` ([`660530d`](https://github.com/rerorriM-Mirrorer/enemybar2/commit/660530d853e8372e066a4829b828901107fa30f2)). Documentation only; no addon code changed.

- **2026-10-13:** Adopted the shared two-document development convention without changing executable addon behavior.

## Delivered packages and documents

| Date | Batch | Item | Type | Commit/reference | Notes |
| --- | --- | --- | --- | --- | --- |
| 2026-10-13 | Documentation adoption | WORKFLOW.md; TESTING.md | Repository documents | [`7300e6b`](https://github.com/rerorriM-Mirrorer/enemybar2/commit/7300e6bae4cb7e0fd7d9b0b77deb9dcfeee2aace) | No testing package or Lua changes |

## User-provided materials, observations, and requests

- **2026-10-13 — Shared conventions:** Combine Agathos, Design, and Workflow into one `WORKFLOW.md` with linked table of contents; retain `TESTING.md` as the project-specific historical record; both documents belong in each active repository and testing-package root.
- Add earlier requests, tests, screenshots, files, and observations only when their provenance is verified; record date, batch, and reference.

## Corrections and retention

Correct errors with ~~strikethrough~~, an explanation, and the replacement. Remove historical testing information only by mutual agreement.


## Batch 9 delivery

| Date | Package | Version | Animation commit | Verification |
| --- | --- | --- | --- | --- |
| 2026-10-13 | enemybar2-2026-10-13-batch-9-impact-glow.zip | 1.1.1-a.20261013.9 | 5fc8457 | Lua 5.1 parse, deterministic motion/renderer/commands, offline asset composition; live comparison pending. |
| 2026-10-17 | enemybar2-2026-10-17-batch-10-underbar-glow-complete.zip | 1.1.1-a.20261017.10 | 6356ff4 | Lua 5.1 parsing and three offline regression suites pass; live comparison pending. Push blocked by automatic approval review; source commits remain local. |
| 2026-10-17 | enemybar2-2026-10-17-batch-11-underbar-hotfix-complete.zip | 1.1.1-a.20261017.11 | local8a5b2fe / published248454b | Default-frame preview and exposed-interval glow correction. Source trees verified identical; live retest remains pending. |
| 2026-10-17 | enemybar2-2026-10-17-batch-12-luminous-complete.zip | 1.1.1-a.20261017.12 | locald273ae6; published snapshot retains source reference |22 Lua files parse; five offline suites pass;300 XML setting fields verified; live Cioara comparison pending. Includes latest preset, dynamic sizes/flicker, flash controls, help/lifecycle/grid reminders. |
