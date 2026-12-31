# Changelog

~ Aurorat AEGIS Update (v1.1.2)

[+] Security / anti-cheat bypass rework: SceneLink telemetry (`SceneTick` reliable channel) now filters detector payloads (code 8) and client error-report payloads (code 4) while leaving canary, audit and look-blend traffic intact; every hooked module remains outside AEGIS' tracked `Gun`/`Recoil`/`Bullet`/`WorldRay` fields
[+] Magic Bullet reworked: removed the local `Ballistics.CreateTrajectory` / `TraceWorld` / `PenetrationAt` hooks that caused client-predicted ghost hits and server rejections. Magic Bullet now checks whether the selected target is actually occluded by world geometry; if blocked, it raycast-verifies a clear bullet origin next to the target and rewrites the outgoing command's `fo` (origin) plus `fa`/`mantleYaw`/`aimPitch`/`aimTrace` so the server simulates the same unobstructed shot. Visible targets keep their normal shot origin and only use the regular aim redirect; Magic Bullet also auto-selects a target near the crosshair when Silent Aim/Ragebot has no active target
[+] Aimbot: added `Mode` dropdown (`Toggle`, `Always`, `Hold`) and a configurable keybind (default `E`); Toggle flips aimbot on key press, Hold aims only while held, Always aims whenever enabled
[+] ESP: removed the armor bar (AEGIS has no armor stat) from widgets, render loop, settings and UI; bot targets now show `[BOT] <username>` in name ESP
[+] Silent aim anti-detection rework: the spoofed `aimTrace` no longer overwrites `turnYaw`/`turnPitch`/`inputYaw`/`inputPitch`/`viewYaw`/`viewPitch` all with the absolute target angle (an obvious spoof signature that violated AEGIS' `turn + aim = constant` and `input - turn = constant` camera invariants). Silent-aim redirects now adjust every trace column by the same signed aim delta so the full look-blend trace stays kinematically consistent; spoofed aim is held through AEGIS' 0.3s look-blend capture window and eased back to the real camera afterward, preventing one-frame snap-back detection
[+] Added the Blossom Settings tab with config profiles (save/load/unload/delete/overwrite), autoload configs, theming, menu key, watermark, hotkey list, menu font and text weight
[+ UI category fix: a new `Menu` category now holds the Settings tab (it previously appeared under Visuals)
[+ Workspace reorganization: AEGIS config folders and the loader now follow the new layout (`aurorat recode/assets/...`, `aurorat recode/themes`, `aurorat recode/welcomed.txt`, and `aurorat recode/aurorat recode/settings/games/<profile>`; the loader only creates/downloads missing files)
[+ Config path fix: all game scripts now save configs under `aurorat recode/aurorat recode/settings/games/<profile>` instead of the old per-game folder
[+ ESP visibility: added a `Visible / Invisible` toggle plus visible/invisible colors (defaults green/red); box, gradient and name/distance/tool text colors follow whether the target is occluded from camera
[+ Aimbot head lock fix: fresh Head part center from `Ballistics.PartCenter` is nudged down slightly so the aim lock is no longer higher than the head
[+ Shoot sounds: toggle + sound selector + test button; throttled local mp3 playback from `aurorat recode/assets/hitsounds/`
[+ Hit sounds: GunHitConfirm hit listening (targetUserId ~= 0) with toggle + sound selector + test button
[+ World visuals: Ambient, Outdoor Ambient, Fog/Fog start/end/color, Remove Fog, Fullbright, all applied through Lighting and restored on disable/destroy
[+] Live synthetic tests verified: SceneLink filter installed on `SceneTick`, keybind Toggle/Hold transitions, bot `[BOT] TestBot` naming, no armor widgets, Magic Bullet blocked-target origin teleport vs. visible-target normal origin, and aim-trace hold/release kinematic invariants (`turn + aim` and `input - turn` preserved)

~ Aurorat AEGIS Update (v1.1.1)

[+] AEGIS support rebuilt around the live client modules instead of the removed fake tool/UI-only bridge (place id 125269738749167; Blossom UI engine still embedded; loader profile `aurorat recode/aegis/`)
[+] Silent Aim: multi hitpart selection (no hitchance rolls), target selection checks body and enabled hitparts inside the FOV circle, then redirects the outgoing `GenerateCommand` aim ray (`fa`) toward the closest enabled hitbox part while preserving `fo` and the 2000-stud aim-ray length so CommandWire keeps quantizing/sending the shot normally. Team check via AEGIS side marks, visible-only raycast, max distance. Live FOV circle HUD (fill, gradient, spin direction/speed, inside/outside/both outlines with width and color) is visible whenever Silent Aim is enabled
[+] Silent Aim / Ragebot anti-cheat consistency fix: redirected shots now also rewrite the command's server-visible `mantleYaw`, `aimPitch` and `aimTrace` aim angles to the same direction as the redirected `fa`, removing the aim-direction mismatch that got flagged as cheating
[+] Aimbot: camera-based aimlock through `CameraModule.SetAimLookVector` with smoothing, hitpart, FOV, max distance and team check
[+] Ragebot: targets nearest live player/bot within range, forces fire through the same outgoing command pipeline (semi-auto/burst alternating trigger so it retriggers properly), redirects aim to the selected hitpart, pauses while game text input/mouse gate/game menu is open, centered status indicator only shown while Ragebot is enabled with selectable font
[+] Ragebot auto-enables No Spread, Magic Bullet and No Recoil while active and restores the previous toggle states when disabled
[+] Exploits: Magic Bullet (extends local bullet trajectories to 100000 range, skips world stops and passes penetration checks so local bullets go through walls), Rapid Fire (advances outgoing command `deltaTime` relative to weapon `fireInterval`/Rapid Fire Delay, alternating trigger on semi-auto), Infinite Ammo (`Tuning.SetInfinite` on the local player, re-applied when the server refreshes tuning), No Spread (`Spread.ShotDirections`/`Spread.Current` hooks), No Recoil + Recoil Control 0-100% (`CameraInput.injectRotation` scaling and `GunRecoilRoll` visual layer scaling/skip)
[+] Target collection reads AEGIS' live character table, PositionSeal positions, CharacterData stance/angle and Ballistics.PartCenter hitboxes (players + negative-userId bots, skips dead/corpse/destroyed characters)
[+] Visuals > ESP tab (modeled on unnamed esp.txt): Full/Corner box with black outline + inline, box color, filled box with rotating gradient start/end color + transparency; name, distance (meters) and tool labels with separate colors and toggleable text/font; health + armor bars with vertical 3-color gradients and lerping from CombatLifeState; team check; pooled PlayerGui widget rendering (no per-frame instance churn)
[-] Removed hitpart hitchance system, UI sliders and per-part roll cache from Silent Aim
[+] Full Blossom UI tabs: Silent Aim (Enabled, Hitparts, Max Distance, Team Check, Visible Only, FOV Size/Fill/Gradient/Transparency/Spin/Outline), Aimbot (Enabled, Hitpart, Smoothness, Max Distance, Team Check, FOV Size), Ragebot (Enabled, Hitpart, Range, Team Check, Status Indicator/Font), Exploits (No Spread, Magic Bullet, No Recoil, Recoil Control, Rapid Fire + Delay, Infinite Ammo), Visuals > ESP (Enabled, Team Check, Font, Box + Type/Color/Filled/Gradient/Spin, Text + Name/Distance/Tool colors, Bars + Health/Armor colors)

~ Aurorat GUNFIGHT Update (v1.0.0)

[+] New game support: GUNFIGHT (place id 78246366006885) — clean standalone `aurorat_gunfight.lua` using the Blossom UI library and GUNFIGHT's native combat stack (WeaponController, FireSystem, ByteNet FireWeapon, AudioSystem, SkinPainter)
[+] Silent Aim: multi hitpart selection with per-hitpart hitchance, FOV circle (size, fill, gradient + spin, inside/outside/both outlines with width + color), team check, visible-only, max distance, prediction; redirects hits through walls with Magic Bullet; bullets are redirected through the FireSystem payload (origin/dir/target) without spoofing the gameplay camera frame
[-] Removed Aimbot fully (code, UI tab, keybind, State settings, render and input hooks)
[+] Ragebot: players + LocalTrainingBots, hitpart, range, team check, centered status indicator with selectable font; automatically enables No Spread, Magic Bullet and No Recoil while active and restores them when disabled
[+] Exploits: No Spread (spread encode/resolve, pellet spread, SpreadSystem state and payload), Magic Bullet, No Recoil (animation-safe: zeroes recoil/camera kick inputs instead of resetting viewmodel/camera state, keeps receiver/action animations intact), Recoil Control (partial scaling of camera, sway, shake and kick)
[+] Visuals: reorganized into ESP, Misc and World tabs under the Visuals category; ESP reworked with pooled PlayerGui entries (no per-frame CoreGui instance creation, clamped offscreen bounds); Misc holds Shoot Sound, Hit Sound and Weapon Skins (per-weapon skins via SkinPainter); World holds all world/weather visuals restored on disable
[+] Spoofer: Username, Display name and Avatar spoofer now work across PlayerGui, CoreGui and workspace GUI labels (Blossom watermark, menus, lobby/party UI, Cmdr, billboards) and restore cleanly on disable; avatar spoofer is Roblox userid based and restores appearance on disable
[+] Blossom settings: config save/load/unload/delete, autoload, themes, menu key; clean unload restores all hooks and UI

~ Aurorat STRAFE FPS Update (v1.0.0)

[+] New game support: STRAFE FPS (universe 9187332740) — all 10 queue/lobby place IDs mapped in loader.lua, profile `aurorat recode/strafe/`
[+] Clean standalone rewrite on the Blossom interface (no rapid fire, no stale module hooks)
[+] Silent aim rewritten around live ShootEvent raycasts: rewrites direction, endpoint, hit part/model and view time only when the raycast actually reaches the target; targets players and NPCs (Target NPCs toggle)
[+] Silent aim options: FOV size, fill, gradient + spin, thickness, inner/outer outlines, hitparts (players + R6/R15 NPCs), sticky aim + keybind, prediction, visible check, FOV placement
[+] Aimbot: hitpart, smoothness, prediction, visible check, target NPCs, FOV circle with outline, always-active or hold keybind
[+] Ragebot: NPC + player targeting, hitpart, max distance, visible check, FOV, priority target list, hold key, auto reload, status indicator with font/color, game-native fire rate
[+] Exploits: Magic Bullet (raycast-verified bullet teleport through walls), No Spread, No Recoil, Recoil Control + strength, Infinite Ammo, Auto Reload
[+] ESP: box, name, health bar, distance, tracer, chams (with through-walls DepthMode), colors, player + NPC targets
[+] Team awareness via TeamStateEvent (teammates ignored by default, toggle to target)
[+] Configs / autoload / themes / watermark via Blossom settings tab; unload restores all hooks cleanly

~ Workspace folder update (all scripts)
[+] Loader and every per-game script now create `aurorat recode/` (settings, themes, assets/ui|icons|audio|hitsounds|fonts|ue, ue/assets, custom, addons) in any executor's workspace
[+] Configs now save to `aurorat recode/<game>/settings/` (remix, funkyfriday, nicosnextbots, hypershot; Da Hood stays `aurorat recode/aurorat_v3/settings/`), autoload at `aurorat recode/<game>/autoload.txt` — old `Blossom/` configs are not migrated
[+] Loader downloads missing `logo.png` (workspace root and `aurorat recode/assets/logo.png`) and, for Hypershot, the 20 hitsounds into `aurorat recode/assets/hitsounds/`

~ Aurorat Zee Hood Update (v1.0.0)

[+] New game support: Zee Hood (place id 138014591158268)
[+] Blossom interface with Aurorat sidebar/watermark logo, saved configs in `aurorat recode/zeehood/`
[+] Zee Hood anticheat bypass (Detected/Kill/debug.info hooks, identity handling)
[+] Silent aim: FOV size, fill color/transparency, gradient fill, spin speed/direction, inner + outer FOV outlines with width/color, hitparts selector, sticky aim + keybind, FOV placement, prediction
[+] Aimbot: hitpart selector, smoothness 0-1, prediction, FOV circle/outline, optional hold keybind
[+] Ragebot: gun selection, multi-target selection + search, view/stomp/random rotation settings, stomp height, weld stomp, random strafe distance, no strafe, auto-buy armor, status indicator with color
[+] Zee Hood ShootGun remote interception for silent aim / aimbot / ragebot, live ReloadRequested + Reload remote support
[+] Silent aim / aimbot / ragebot and manipulation shots now rewrite the live ShootGun remote args (origin, hit position, hit part, hit normal, range, aim point, ViewData) so shots actually register: ammo is consumed and the target takes damage
[+] Visuals: active-target Highlight, tracer, KO check, grab check, wall check
[+] Zee Hood desync CFrame hook and anti-detection cleanup on unload

~ Aurorat Hypershot Update (v1.0.0)

[+] New game support: Hypershot (place id 100040622766961)
[+] Box types: Full, Corner, Horizontal, Vertical
[+] Config save/load, auto load, unload, delete
[+] 3D ESP preview using asset rbxassetid://138151705692565
[+] icons.rest asset icons for tabs, sections, and controls
[+] Effect test buttons (hit sound, hit effect, hit chams, damage number, shoot sound, weapon sounds, kill FX)
[+] FOV outline toggle, thickness, and color

~ New game support: Da Hood (Aurorat v1.0.0)
# Aimbot & Silent Aim
[+] Silent aim with FOV circle (separate left/middle/right colors, fill + gradient)
[+] Aimbot with smoothing, radius and hit chance
[+] Closest part / match Y axis / sticky aim
[+] Visible check, ignore protected, allow knocked, ignore crew/team
[+] Distance limit + player whitelist + target part selection
[+] Triggerbot with delay
# Exploits & Gun
[+] Magic bullet
[+] Manipulation (origin shifting)
[+] Kill target's vehicle
[+] Extra pellet
[+] Firerate modifier
[+] No shoot animation / no reload animation / full auto / auto reload
[+] Auto-buy ammo with spare ammo count
[+] Recoil percent control
[+] AUG burst mode (burst amount)
# Kill Aura
[+] Target view / stomp / strafe with random offset
[+] Movement prediction (multiplier + base)
[+] Strafe speed (rps), random radius, offset X/Y
[+] Focus target, target source, distance scaling
# Ragebot
[+] Autobuy weapon selection (Deagle, LMG, Rifle, AUG, Flintlock, DB)
[+] Ragebot settings: view, look at, stomp, enable on shot, add shooters to list, random rotation, reload before stomp, bounty target
[+] Stomp height + stomp random offset
[+] Spare ammo buy amount
[+] Resolver (static + adaptive modes, refresh/forgiveness/void bonus/distance penalty)
[+] Void + void modes (random, deep, up down, deep v2) and void spam (in/out void timings)
[+] Bait system (presets, custom positions, follow target, bait-until-following)
[+] Abuse spawn with extra time
[+] Strafe modes: random, spiral variants, orbit, figure eight, zigzag, bounce (distance + speed)
[+] Flamethrower support
[+] Target/whitelist lists with player search, add-target keybind, clear buttons
[+] Status display, target indicator, 3D circle, tracer (gun/humanoid/mouse origin)
# Visuals
[+] Player ESP: boxes (dynamic/fixed sizing), outline, gradient box fill (spin + direction + speed)
[+] ESP text: names (username/displayname), distance format, ammo, tool
[+] Health + armor bars with 3-stop gradient colors and outlines
[+] Self ESP, fade out on distance, max distance
[+] Minecraft textures + random map colors
[+] Self visuals: custom HUD colors (energy/health/armor), auras (15 styles)
[+] Self chams + tool chams (all materials incl. wireframe)
[+] Desync indicator: server clone ghost, icon styles, spin easing, background
[+] Bullet tracers with width/lifetime/outline
[+] Crosshair: styles (cross/T-shape/dot), cursor/screen-center position, spin, pulse, reactive gap, dynamic click, animation presets, ammo indicator, hide-in-menu/cursor
[+] Hit detect: hit sounds, hit/self notify with custom text, hit chams, hit effects (particles/blood/lightning/etc.), damage numbers (styles + colors)
[+] Skinchanger with preview and persistent cosmetics
[+] First-person arms, china hat
# World
[+] Lighting: time, brightness, exposure, sun latitude, ambient, shadows
[+] Atmosphere + fog controls (density, decay, haze, glare, fog start/end)
[+] Skybox presets (pastel, sunset, night, deep nebula, minecraft, space, cosmo...) + sun/moon/stars sizes and rotation
[+] Camera FOV + view stretch
[+] Terrain texture overrides + random map colors
[+] Weather system (rain/sakura/etc. with intensity + colors)
[+] Spoofers: server name, money, respect
# Misc
[+] Movement: fly (CFrame/velocity), jump power, walkspeed, noclip, no jump cooldown, no slow
[+] Player: teleport to player, bring player, view player info
[+] Emotes: built-in list + custom ID, speed trim (start/end)
[+] Protection: anti-stomp, perfect block, no flintlock knockback, anti-RPG, shield
[+] Fake position + void (spam, in/out void timings)
[+] Utility: return to death position, random tool position, tool grip, one-hand gun, animation breaker/speed/jitter, redeem codes
[+] Auto stomp with animation + delay
[+] Mod detector (notify / kick / server hop)
[+] Chat spy
[+] Multigun (equip selected backpack guns, 18 weapons)
[+] Automation: auto mask, auto armor, auto fire armor, auto food, respawn buy
[+] Shop: category/search, buy selected, buy held ammo
# Settings
[+] Themes: 8 color presets + custom background/main/accent/outline/text pickers
[+] UI font picker, watermark + keybind list (All/Active/Toggled), custom cursor toggle
[+] Config save/load (defaults in a long list of controls), loading screen, multi-tab Obsidian UI

~ Aurorat Da Hood Update (v1.0.1)

[+] Config autoload button (loads selected config on execute) + delete config button
[+] Config save/load now shows success/failure notifications instead of failing silently
[+] Shoot sound replacement ported from sleepy.gg: AK47, Bow, Crossbow, G36c, M249, MP40, Plasma Machine, Plasma Pistol, Plasma Shotgun (+ custom asset/file), replaces the ShootSound inside your gun's Handle
[+] Shoot sound volume, speed and start offset controls
[+] Ambience sounds (sleepy.gg loops): Rain, Rain 2, Thunder, Forest Rain Night, Light Rain Thunder, Melody, City, Windy Day, with volume control
[+] Weather: heavy rain + blizzard effects with sleepy.gg textures, rain/snow/sakura colors
[-] Fortnite damage + Phantom Forces removed from the Hit Effects dropdown (they now live only inside Damage Numbers styles)
[*] Fixed M249 shoot sound asset id typo (2924844996 -> 2934844996)
[*] Fixed shoot sound replacement being blocked when the skinchanger was enabled
[*] Fixed shoot sounds only applying to sounds directly under Handle (now any ShootSound under a gun tool in backpack/character)
[*] Fixed welcome notification showing on every execute (now only once, via aurorat recode/welcomed.txt)
[*] Performance: shoot sound inventory rescan throttled from 0.2s to 1s (new guns still caught instantly)

~ Aurorat Da Hood Update (v1.0.2)

[+] Bullet tracer styles ported from sleepy.gg: default, lightning, laser, core, comet, plasma, ribbon, custom (custom texture input + texture speed multiplier, taper/pulse/core outline)
[+] Damage numbers: Fortnite style ported from UE (per-digit labels, elastic pop, velocity/gravity/spin physics, stacking with cumulative damage)
[+] Damage numbers: Phantom Forces style ported from UE (golden-angle drift, shadow label, color modes: by part / cycle / original)
[+] Fortnite damage numbers now use the real Burbank Big Condensed Black font (embedded in script, installed to aurorat recode/aurorat_v3/fonts/ on first run - same font UE uses)
[+] Damage number colors trimmed to UE parity: 3 pickers total (start color / middle color / end color), shared by all styles
[-] Removed separate damage number color picker and phantom shadow color picker (shadow now fixed grey like UE)
[+] FOV spin fill: speed slider (0-360 deg/s, 0 freezes) + direction dropdown (clockwise / counter clockwise), separate for Silent FOV and Aim FOV
[*] Performance: shoot sound tick no longer rescans inventory (records only, new guns still caught instantly)
[*] Performance: static resolver clustering capped to newest 80 samples

~ Aurorat Da Hood Update (v1.0.3)

[*] Fixed Phantom Forces shadow rendering on top of the main text (shadow now ZIndex 1, main text ZIndex 2, same as UE)
[*] Fixed damage number color pickers showing white defaults while numbers used pink (middle/end pickers now created with their real default colors: start white, middle #F6B9F4, end #F296EE - matching UE's embedded config)
[*] Fixed "test damage number" button using the end color for Phantom Forces (now passes PartName="Head", so the head/start color is used)
[*] Faster buy queues and less detectable buying (no detector property writes, desync only moves on click frames)
[+] Config reset current / reset saved; disable autoload button

~ Aurorat Da Hood Update (v1.0.4)

[+] Silent FOV fill transparency slider; fill options now only show when fill is enabled
[*] Skinchanger fixed for most guns (default mesh no longer shows through, skins stay applied after equipping)
