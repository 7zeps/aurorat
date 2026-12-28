# Changelog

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
