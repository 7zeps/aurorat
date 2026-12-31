-- Aurorat loader: picks the build for this place, run anywhere.
local FILES = {
	[6520999642] = "aurorat_remix.lua", -- Basically FNF: Remix
	[6447798030] = "aurorat_funkyfriday.lua", -- Funky Friday
	[10118559731] = "aurorat_nicosnextbots.lua", -- Nico's Nextbots
	[2788229376] = "aurorat_dahood.lua", -- Da Hood
	[78246366006885] = "aurorat_gunfight.lua", -- GUNFIGHT
	[100040622766961] = "aurorat_hypershot.lua", -- Hypershot
	[138014591158268] = "aurorat_zeehood.lua", -- Zee Hood
	[74249038520828] = "aurorat_strafe.lua", -- STRAFE FPS: Beginner (PC & Console)
	[87112530596739] = "aurorat_strafe.lua", -- STRAFE FPS: Casual (PC & Console)
	[109020905733214] = "aurorat_strafe.lua", -- STRAFE FPS
	[71844878339984] = "aurorat_strafe.lua", -- STRAFE FPS: Casual (Mobile)
	[75011364376233] = "aurorat_strafe.lua", -- STRAFE FPS: Beginner (Mobile)
	[91597066346541] = "aurorat_strafe.lua", -- STRAFE FPS: Beginner (Console)
	[102877964026974] = "aurorat_strafe.lua", -- STRAFE FPS: Casual (Console)
	[116118286829936] = "aurorat_strafe.lua", -- STRAFE FPS: Nuketown 24/7
	[117605306053829] = "aurorat_strafe.lua", -- STRAFE FPS: Duels
	[133687195677358] = "aurorat_strafe.lua", -- STRAFE FPS: Casual (Crossplay)
	[125269738749167] = "aurorat_aegis.lua", -- AEGIS
}
local PROFILES = {
	["aurorat_remix.lua"] = "basicallyfnfremix",
	["aurorat_funkyfriday.lua"] = "funkyfriday",
	["aurorat_nicosnextbots.lua"] = "nicosnextbots",
	["aurorat_dahood.lua"] = "dahood",
	["aurorat_gunfight.lua"] = "gunfight",
	["aurorat_hypershot.lua"] = "hypershot",
	["aurorat_zeehood.lua"] = "zeehood",
	["aurorat_strafe.lua"] = "strafefps",
	["aurorat_aegis.lua"] = "aegis",
}
local HIT_SOUNDS = {
	"AmongUs.mp3", "Bameware.mp3", "Bonk.mp3", "Bow.mp3", "Bubble.mp3",
	"Bubble2.mp3", "Cod.mp3", "CSGO.mp3", "Fairy1.mp3", "Fairy2.mp3",
	"Fatality.mp3", "Fatality2.mp3", "MarioCoins.mp3", "MinecraftXP.mp3",
	"Neverlose.mp3", "OSU.mp3", "RustHeadshot.mp3", "Skeet.mp3",
	"TF2Crit.mp3", "TF2Default.mp3",
}
local file = FILES[game.PlaceId]
if not file then
	return warn("Aurorat doesn't support this game yet, but you still can make a suggestion in the discord server, dc.gg/aurorat")
end

-- Create the Aurorat workspace layout if it does not exist yet.
local function ensureFolder(path)
	if typeof(makefolder) ~= "function" or typeof(isfolder) ~= "function" then return end
	local current = ""
	for part in string.gmatch(path, "[^/]+") do
		current = current == "" and part or (current .. "/" .. part)
		if not isfolder(current) then pcall(makefolder, current) end
	end
end

local PREFIX = "aurorat recode/"

local function ensureFolders()
	for _, path in ipairs({
		PREFIX,
		PREFIX .. "assets",
		PREFIX .. "assets/fonts",
		PREFIX .. "assets/hitsounds",
		PREFIX .. "assets/icons",
		PREFIX .. "themes",
		PREFIX .. "aurorat recode",
		PREFIX .. "aurorat recode/settings",
		PREFIX .. "aurorat recode/settings/games",
	}) do
		ensureFolder(path)
	end
	for _, profile in pairs(PROFILES) do
		ensureFolder(PREFIX .. "aurorat recode/settings/games/" .. profile)
	end
end

ensureFolders()

local function ensureTextFile(path, contents)
	if typeof(isfile) == "function" and isfile(path) then
		return true
	end
	local parent = path:match("^(.*)/[^/]*$")
	if parent then ensureFolder(parent) end
	if typeof(writefile) ~= "function" then
		return false
	end
	return pcall(writefile, path, contents)
end

-- Download a file from the repo raw URL into the workspace if it is missing.
local function ensureFile(path, url)
	if typeof(isfile) == "function" and isfile(path) then
		return true
	end
	local parent = path:match("^(.*)/[^/]*$")
	if parent then ensureFolder(parent) end
	local ok, data = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or type(data) ~= "string" or data == "" or data == "404: Not Found" then
		return false
	end
	if typeof(writefile) ~= "function" then
		return false
	end
	local wrote = pcall(writefile, path, data)
	return wrote
end

local RAW = "https://raw.githubusercontent.com/7zeps/aurorat/main/"

-- Workspace files.
ensureTextFile(PREFIX .. "welcomed.txt", "1")
ensureFile(PREFIX .. "assets/logo.png", RAW .. "logo.png")
ensureFile(PREFIX .. "assets/logo_v2.png", RAW .. "assets/logo_v2.png")
ensureFile(PREFIX .. "assets/fonts/burbankbigcondensedblack.otf", RAW .. "assets/fonts/burbankbigcondensedblack.otf")
ensureFile(PREFIX .. "assets/fonts/burbankbigcondensedblack.font", RAW .. "assets/fonts/burbankbigcondensedblack.font")
ensureFile(PREFIX .. "assets/icons/aurorat_desync_juju_v6.png", RAW .. "assets/icons/aurorat_desync_juju_v6.png")

for _, name in ipairs(HIT_SOUNDS) do
	ensureFile(PREFIX .. "assets/hitsounds/" .. name, RAW .. "assets/hitsounds/" .. name)
end

local url = RAW .. "src/" .. file
local ok, source = pcall(function()
	return game:HttpGet(url)
end)
if not ok then
	return warn("Aurorat failed to download (" .. file .. "): " .. tostring(source))
end
local chunk, err = loadstring(source)
if not chunk then
	return warn("Aurorat failed to compile: " .. tostring(err))
end
return chunk()
