-- Aurorat loader: picks the build for this place, run anywhere (workspace folder: aurorat recode).
local FILES = {
	[6520999642] = "aurorat_remix.lua", -- Basically FNF: Remix
	[6447798030] = "aurorat_funkyfriday.lua", -- Funky Friday
	[10118559731] = "aurorat_nicosnextbots.lua", -- Nico's Nextbots
	[2788229376] = "aurorat_dahood.lua", -- Da Hood
	[100040622766961] = "aurorat_hypershot.lua", -- Hypershot
}
local file = FILES[game.PlaceId]
if not file then
	return warn("Aurorat doesn't support this game yet, but you still can make a suggestion in the discord server, dc.gg/aurorat")
end

-- Download a file from the repo raw URL into the current directory if it is missing.
local function ensureFile(path, url)
	if typeof(isfile) == "function" and isfile(path) then
		return true
	end
	local ok, data = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or type(data) ~= "string" then
		return false
	end
	if typeof(writefile) == "function" then
		writefile(path, data)
	end
	return true
end

-- The game scripts check for logo.png in the current directory.
ensureFile("logo.png", "https://raw.githubusercontent.com/7zeps/aurorat/main/logo.png")

local url = "https://raw.githubusercontent.com/7zeps/aurorat/main/src/" .. file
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
