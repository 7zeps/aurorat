-- Aurorat loader: picks the build for this place, run anywhere.
local FILES = {
	[6520999642] = "aurorat-remix.lua", -- Basically FNF: Remix
	[6447798030] = "aurorat-funkyfriday.lua", -- Funky Friday
	[10118559731] = "aurorat-nicosnextbots.lua", -- Nico's Nextbots
}
local file = FILES[game.PlaceId]
if not file then
	return warn("Aurorat does not support this game yet. (" .. game.PlaceId .. ")")
end
local url = "https://raw.githubusercontent.com/7zeps/aurorat/main/" .. file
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
