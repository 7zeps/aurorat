-- Aurorat loader: picks the build for this place, run anywhere (workspace folder: aurorat recode).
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
}
local PROFILES = {
	["aurorat_remix.lua"] = "remix",
	["aurorat_funkyfriday.lua"] = "funkyfriday",
	["aurorat_nicosnextbots.lua"] = "nicosnextbots",
	["aurorat_dahood.lua"] = "aurorat_v3",
	["aurorat_gunfight.lua"] = "gunfight",
	["aurorat_hypershot.lua"] = "hypershot",
	["aurorat_zeehood.lua"] = "zeehood",
	["aurorat_strafe.lua"] = "strafe",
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

-- Create "aurorat recode" and its subfolders in any executor's workspace.
local function ensureFolder(path)
	if typeof(makefolder) ~= "function" or typeof(isfolder) ~= "function" then return end
	local current = ""
	for part in string.gmatch(path, "[^/]+") do
		current = current == "" and part or (current .. "/" .. part)
		if not isfolder(current) then pcall(makefolder, current) end
	end
end

local function ensureFolders(profile)
	for _, path in ipairs({
		"aurorat recode",
		"aurorat recode/settings",
		"aurorat recode/themes",
		"aurorat recode/assets",
		"aurorat recode/assets/ui",
		"aurorat recode/assets/icons",
		"aurorat recode/assets/audio",
		"aurorat recode/assets/hitsounds",
		"aurorat recode/assets/fonts",
		"aurorat recode/assets/ue",
		"aurorat recode/ue",
		"aurorat recode/ue/assets",
		"aurorat recode/custom",
		"aurorat recode/addons",
	}) do
		ensureFolder(path)
	end
	if profile then
		ensureFolder("aurorat recode/" .. profile)
		ensureFolder("aurorat recode/" .. profile .. "/settings")
	end
end

local profile = PROFILES[file]
ensureFolders(profile)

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

-- The game scripts check for logo.png in the current directory and in aurorat recode/assets.
ensureFile("logo.png", RAW .. "logo.png")
ensureFile("aurorat recode/assets/logo.png", RAW .. "logo.png")

-- Hypershot hit/shoot sounds live in aurorat recode/assets/hitsounds.
if file == "aurorat_hypershot.lua" then
	for _, name in ipairs(HIT_SOUNDS) do
		ensureFile("aurorat recode/assets/hitsounds/" .. name, RAW .. "assets/hitsounds/" .. name)
	end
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
