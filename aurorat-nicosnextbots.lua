--[=[
	Aurorat (Nico's Nextbots) - features for Nico's Nextbots (10118559731).

		Runs the bundled Nico's Menu (ESP, bhop, freecam, etc.).
	UI library: blossom.lua (same folder / workspace root).
]=]

-- Layouts this script drives, the first entry is the default.
local GAMES = { "Remix", "FunkyFriday", "NicosNextbots" }
local PLACE_IDS = {
	Remix = 6520999642,
	FunkyFriday = 6447798030,
	NicosNextbots = 10118559731,
}

-- Number of lanes a playfield holds, per layout.
local LANE_COUNTS = { Remix = 4, FunkyFriday = 4, NicosNextbots = 0 }

-- Check for table that is shared between executions.
if not shared then
	return warn("No shared, no script.")
end


-- This build drives one layout only.
local gameName = "NicosNextbots"
if game.PlaceId ~= PLACE_IDS[gameName] then
	return warn("Aurorat does not support this game yet.")
end

local LANE_COUNT = LANE_COUNTS[gameName]
-- Only run where a layout is known.
local gameName
for _, name in ipairs(GAMES) do
	if game.PlaceId == PLACE_IDS[name] then
		gameName = name
		break
	end
end
if not gameName then
	return warn("Aurorat does not support this game yet.")
end

local LANE_COUNT = LANE_COUNTS[gameName]

-- Detach a previous execution before it keeps driving keys.
if shared.Aurorat then
	pcall(shared.Aurorat.destroy)
end

-- UI library lives in its own file next to this one (workspace root).
local Blossom
do
	local candidates = { "blossom.lua", "Blossom.luau", "_blossom.lua" }
	for _, path in ipairs(candidates) do
		if type(isfile) == "function" and isfile(path) then
			local chunk, err = loadstring(readfile(path))
			if not chunk then
				return warn("Blossom failed to compile: " .. tostring(err))
			end
			Blossom = chunk()
			break
		end
	end
end
if type(Blossom) ~= "table" then
	return warn("Blossom library missing: place blossom.lua next to aurorat.lua in the workspace.")
end



-- Services.
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local tweenService = game:GetService("TweenService")
local userInputService = game:GetService("UserInputService")
local virtualInputManager = game:GetService("VirtualInputManager")

local localPlayer = playersService.LocalPlayer

-- Module table.
local Aurorat = {
	gameName = gameName,
	enabled = true,
	disable3D = false,
	accuracy = 100,
	humanize = false,

	keys = {},
	held = {},
	holdUntil = {},
	tracked = setmetatable({}, { __mode = "k" }),
	connections = {},
}

-- Settings-page slot names holding each lane's key, and the keys used when a slot can't be read.
local KEY_SLOTS = {
	Remix = { "KeyL", "KeyD", "KeyU", "KeyR" },
}

---Send a key state the way the client reports its own input.
---@param keyCode EnumItem
---@param pressed boolean
local function sendKey(keyCode, pressed)
	local ok = pcall(function()
		virtualInputManager:SendKeyEvent(pressed, keyCode, false, game)
	end)
	if ok then
		return true
	end
	local sender = pressed and (keypress or key_press) or (keyrelease or key_release)
	if type(sender) == "function" then
		return pcall(sender, keyCode)
	end
	return false
end

---How far the accuracy setting leans away from a clean read, 0 = perfect, 1 = sloppy.
---@return number
local function accuracyDrop()
	return (100 - math.clamp(Aurorat.accuracy, 1, 100)) / 100
end

---Turn a lane failure into a single warning line.
---@param error string
---@return string
local function onLaneError(error)
	return tostring(error) .. "\n" .. debug.traceback()
end

local funkyApi
local function remixCleanup() end
local function pressKey() end

-- Per-layout state the shared functions touch.
Aurorat.forceSide = nil
Aurorat.side = 1
Aurorat.window = nil
Aurorat.fields = nil
Aurorat.lanes = nil
Aurorat.pressMode = "keys"
Aurorat.offset = 0
Aurorat.handled = setmetatable({}, { __mode = "k" })
Aurorat.probes = setmetatable({}, { __mode = "k" })
Aurorat.holdBody = {}
Aurorat.holdCap = {}
Aurorat.frames = {}
Aurorat.screen = nil
Aurorat.laneFrames = nil

-- Lane keys come from each layout's own settings page, so the resolver is per game.
local gameModules = {
	NicosNextbots = {
		step = function() end,
		KeyForLane = function() end,
	},
}

local activeModule = gameModules[gameName]

---Frame driver shared by every layout.
local function onFrame()
	if not Aurorat.enabled then
		return
	end
	local ok, message = xpcall(activeModule.step, onLaneError, os.clock())
	if not ok then
		warn("Aurorat frame: " .. message)
	end
end

---Release the loop and the window.
function Aurorat.destroy()
	Aurorat.running = false
	for _, connection in ipairs(Aurorat.connections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(Aurorat.connections)

	if funkyApi then
		funkyApi.AutoPlay = false
	end
	remixCleanup()
	if _G.NicosMenuCleanup then
		pcall(function() _G.NicosMenuCleanup() end)
		_G.NicosMenuCleanup = nil
	end

	-- A key left down would keep the game holding a lane after the script stops.
	for lane = 1, LANE_COUNT do
		if Aurorat.held[lane] then
			local keyCode = activeModule.KeyForLane(lane)
			if keyCode then
				pcall(pressKey, keyCode, false)
			end
			Aurorat.held[lane] = false
		end
	end
	Aurorat.screen = nil
	Aurorat.lanes = {}
	Aurorat.frames = {}
	Aurorat.laneFrames = nil
	if Aurorat.window then
		pcall(Aurorat.window.Destroy, Aurorat.window)
		Aurorat.window = nil
	end
	if shared.Aurorat == Aurorat then
		shared.Aurorat = nil
	end
end

shared.Aurorat = Aurorat

Aurorat.running = true
if gameName == "Remix" then
	task.spawn(function()
		while Aurorat.running do
			onFrame()
			task.wait(0.15)
		end
	end)
end


-- Nico's Nextbots: feature logic only, UI is the shared Blossom base.
if gameName == "NicosNextbots" then
-- services
local Services = {
	Players = game:GetService("Players"),
	UserInput = game:GetService("UserInputService"),
	Run = game:GetService("RunService"),
	Workspace = game:GetService("Workspace"),
	Lighting = game:GetService("Lighting"),
	StarterGui = game:GetService("StarterGui"),
	ContextAction = game:GetService("ContextActionService"),
	CoreGui = game:GetService("CoreGui")
}
pcall(function() Services.VirtualInput = game:GetService("VirtualInputManager") end)

-- locals
local LocalPlayer = Services.Players.LocalPlayer

-- phone or pc doesnt matter cause the script is mobile friendly now
local isMobile = Services.UserInput.TouchEnabled
if _G.NicosMenuMobile ~= nil then isMobile = _G.NicosMenuMobile and true or false end

local FONT = Enum.Font.Code
local SIDEBAR_WIDTH = isMobile and 100 or 150
local ROW_H = isMobile and 34 or 36
local TAB_H = isMobile and 32 or 34
local SLIDER_H = isMobile and 50 or 50
local TRACK_H = isMobile and 16 or 10
local BOT_SCAN_INTERVAL = 0.5
local BORDER_DARK = Color3.fromRGB(60, 60, 60)
local BORDER_LIGHT = Color3.fromRGB(90, 90, 90)
local DANGER = Color3.fromRGB(150, 50, 50)

-- settings
local Config = {
	Version = "2.03",
	Changelog = {
		{
			version = "2.03 (09/10/2026)",
			notes = {
				"big and cool update!!!",
				"Added Complete Stable Mobile Support",
				"Added a Teleport For a Godmode Spot",
			}
		},		
		{
			version = "2.02 (04/10/2026)",
			notes = {
				"Added a Keybind for auto slide",
				"Fixed a bug where the changelog viewer wouldn't show up on some executers",
			}
		},
		{
			version = "2.01 (03/10/2026)",
			notes = {
				"Added a changelog Viewer",
				"Added an Fps Boost Toggle",
			}
		},
		{
			version = "2.00 (29/09/2026)",
			notes = {
				"Completely Revamped The Menu",
				"Performance go brrr now",
				"Added Auto Slide",
				"Added Bot esp",
				"Added Tracer esp"
			}
		},
		{
			version = "1.00 (03/05/2026)",
			notes = {
				"Old ahh Menu, but it still works so i guess it counts",
				"Performance doesnt go brrr"
			}

		}
	},
	Colors = {
		Bg = Color3.fromRGB(22, 18, 28),
		Sidebar = Color3.fromRGB(28, 24, 35),
		TabOff = Color3.fromRGB(35, 30, 45),
		TabOn = Color3.fromRGB(110, 70, 160),
		Element = Color3.fromRGB(35, 30, 45),
		Text = Color3.fromRGB(230, 225, 240),
		ToggleOff = Color3.fromRGB(50, 40, 65),
		ToggleOn = Color3.fromRGB(140, 90, 210),
		PlayerESP = Color3.fromRGB(200, 200, 200),
		BotESP = Color3.fromRGB(200, 50, 50)
	},
	Keybinds = {
		["Menu Toggle"] = "Insert"
	},
	States = {
		fullbright = false,
		lightBoost = false,
		megaBoost = false,
		bhop = false,
		esp = false,
		botEsp = false,
		tracerEsp = false,
		freecam = false,
		autoSlide = false,
		speedMult = 1.0,
		socialAnxiety = false,
		espMaxDist = 1500,
		tracerMaxDist = 800
	}
}
local Colors = Config.Colors
local States = Config.States

local Features = {}
local Connections = {}
local alive = true

-- this cleans
if _G.NicosMenuCleanup then pcall(_G.NicosMenuCleanup) end
if _G.NicosMenuInput then pcall(function() _G.NicosMenuInput:Disconnect() end) _G.NicosMenuInput = nil end
pcall(function() Services.CoreGui.NicosMenu:Destroy() end)
if typeof(gethui) == "function" then pcall(function() gethui().NicosMenu:Destroy() end) end
_G.NicosMenuLoaded = true

-- helpers
local function connect(signal, callback)
	local conn = signal:Connect(callback)
	Connections[#Connections + 1] = conn
	return conn
end

local function applyDefaults(props, defaults)
	for key, value in pairs(defaults) do
		if props[key] == nil then props[key] = value end
	end
	return props
end

local function create(class, props, parent)
	local inst = Instance.new(class)
	for key, value in pairs(props) do inst[key] = value end
	if parent then inst.Parent = parent end
	return inst
end

local function newLabel(parent, props)
	return create("TextLabel", applyDefaults(props, {
		BackgroundTransparency = 1,
		TextColor3 = Colors.Text,
		Font = FONT,
		TextSize = 13
	}), parent)
end

local function newButton(parent, props)
	return create("TextButton", applyDefaults(props, {
		BackgroundColor3 = Colors.Element,
		BorderSizePixel = 0,
		TextColor3 = Colors.Text,
		Font = FONT,
		TextSize = 13
	}), parent)
end

local function getHrp(char) return char and char:FindFirstChild("HumanoidRootPart") end
local function getHumanoid(char) return char and char:FindFirstChildOfClass("Humanoid") end

local function newDrawing(class, props)
	local drawing = Drawing.new(class)
	for key, value in pairs(props) do drawing[key] = value end
	return drawing
end

-- some mobile executors use this
local hasDrawing = false
pcall(function()
	local env = (typeof(getgenv) == "function" and getgenv())
	hasDrawing = env.Drawing ~= nil
end)

local function getViewport()
	local camera = Services.Workspace.CurrentCamera
	return camera and camera.ViewportSize or Vector2.new(800, 400)
end

-- stores something
local function hideDrawings(entry)
	for _, drawing in pairs(entry) do drawing.Visible = false end
end

local function dropDrawings(store, key)
	local entry = store[key]
	if not entry then return end
	for _, drawing in pairs(entry) do drawing:Remove() end
	store[key] = nil
end

local function clearDrawings(store)
	for key in pairs(store) do dropDrawings(store, key) end
end

local tracers = {}
local botBoxes = {}
local highlights = {}

local function isAlive(char)
	local hum = getHumanoid(char)
	return hum ~= nil and hum.Health > 0
end

local function inRange(hrp, lpHrp)
	return not lpHrp or (hrp.Position - lpHrp.Position).Magnitude <= States.espMaxDist
end

-- player esp
local function destroyESP(char)
	local cache = highlights[char]
	if not cache then return end
	cache.highlight:Destroy()
	cache.billboard:Destroy()
	highlights[char] = nil
end

local function clearESP()
	for char in pairs(highlights) do destroyESP(char) end
end

local function createESP(plr, lpHrp)
	local char = plr.Character
	if not char or highlights[char] then return end
	local root = getHrp(char)
	if not root or not isAlive(char) or not inRange(root, lpHrp) then return end

	local color = Colors.PlayerESP
	local hl = create("Highlight", {
		Adornee = char,
		FillColor = color,
		OutlineColor = Color3.fromRGB(255, 255, 255),
		FillTransparency = 0.65,
		OutlineTransparency = 0.05
	}, char)
	local bb = create("BillboardGui", {
		Adornee = root,
		Size = UDim2.new(0, 200, 0, 50),
		StudsOffset = Vector3.new(0, 3.2, 0),
		AlwaysOnTop = true
	}, char)
	local nl = create("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = plr.Name,
		TextColor3 = color,
		TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		TextStrokeTransparency = 0.3,
		TextSize = 14,
		Font = Enum.Font.GothamBold
	}, bb)

	highlights[char] = {highlight = hl, billboard = bb, label = nl}
end

function Features.UpdateESP()
	if not States.esp then
		clearESP()
		return
	end

	local lpHrp = getHrp(LocalPlayer.Character)
	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= LocalPlayer then createESP(plr, lpHrp) end
	end

	for char, cache in pairs(highlights) do
		local hrp = getHrp(char)
		if not char.Parent or not hrp or not isAlive(char) or not inRange(hrp, lpHrp) then
			destroyESP(char)
		else
			cache.highlight.FillColor = Colors.PlayerESP
			cache.label.TextColor3 = Colors.PlayerESP
		end
	end
end

-- hide players 
local othersHidden = false
function Features.SetOthersHidden(hidden)
	if not hidden and not othersHidden then return end
	othersHidden = hidden

	for _, plr in ipairs(Services.Players:GetPlayers()) do
		local char = plr ~= LocalPlayer and plr.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if hidden then
					if (part:IsA("BasePart") or part:IsA("Decal")) and part.Transparency < 1 then
						part:SetAttribute("OriginalTrans", part.Transparency)
						part.Transparency = 1
					end
				else
					local orig = part:GetAttribute("OriginalTrans")
					if orig then
						part.Transparency = orig
						part:SetAttribute("OriginalTrans", nil)
					end
				end
			end
		end
	end
end

--ok
local OverrideLayers = {}
local originals = {}

local function isAnyClass(inst, classes)
	for _, class in ipairs(classes) do
		if inst:IsA(class) then return true end
	end
	return false
end

local function refreshOverrides()
	local desired = {}
	for _, layer in pairs(OverrideLayers) do
		for inst, props in pairs(layer) do
			local merged = desired[inst]
			if not merged then
				merged = {}
				desired[inst] = merged
			end
			for prop, value in pairs(props) do merged[prop] = value end
		end
	end

	-- and this
	for inst, saved in pairs(originals) do
		local wanted = desired[inst]
		for prop, original in pairs(saved) do
			if not wanted or wanted[prop] == nil then
				pcall(function() inst[prop] = original end)
				saved[prop] = nil
			end
		end
		if next(saved) == nil then originals[inst] = nil end
	end

	-- this 
	for inst, props in pairs(desired) do
		local saved = originals[inst]
		if not saved then
			saved = {}
			originals[inst] = saved
		end
		for prop, value in pairs(props) do
			local ok, current = pcall(function() return inst[prop] end)
			if ok then
				if saved[prop] == nil then saved[prop] = current end
				pcall(function() inst[prop] = value end)
			end
		end
	end
end

local function addEffectOverrides(layer, classes, props)
	for _, child in ipairs(Services.Lighting:GetChildren()) do
		if isAnyClass(child, classes) then layer[child] = props end
	end
end

local FULLBRIGHT = {
	Brightness = 2,
	Ambient = Color3.fromRGB(178, 178, 178),
	OutdoorAmbient = Color3.fromRGB(178, 178, 178),
	GlobalShadows = false,
	FogEnd = 100000,
	FogStart = 100000,
	ClockTime = 14
}
local EFFECT_OFF = {Enabled = false}

local LayerBuilders = {
	fullbright = function()
		local layer = {[Services.Lighting] = FULLBRIGHT}
		addEffectOverrides(layer, {"BloomEffect", "ColorCorrectionEffect", "SunRaysEffect"}, EFFECT_OFF)
		addEffectOverrides(layer, {"Atmosphere"}, {Density = 0, Haze = 0})
		return layer
	end,

	lightBoost = function()
		local layer = {
			[Services.Lighting] = {GlobalShadows = false},
			[Services.Workspace.Terrain] = {WaterWaveSize = 0, WaterWaveSpeed = 0},
			[Services.Workspace] = {GlobalWind = Vector3.zero}
		}
		addEffectOverrides(layer, {"BloomEffect", "DepthOfFieldEffect", "SunRaysEffect", "BlurEffect"}, EFFECT_OFF)
		return layer
	end
}

function Features.SetLayer(name, on)
	if (OverrideLayers[name] ~= nil) == on then return end
	OverrideLayers[name] = on and LayerBuilders[name]() or nil
	refreshOverrides()
end

function Features.ClearOverrides()
	table.clear(OverrideLayers)
	refreshOverrides()
end

function Features.SetFullbright(on)
	Features.SetLayer("fullbright", on)
end

-- mass fps stuff
local MASS_BATCH = 400
local humanoidModels = setmetatable({}, {__mode = "k"})

local function isCharacterPart(inst)
	local model = inst.Parent
	while model and model ~= Services.Workspace do
		if humanoidModels[model] then return true end
		if model:FindFirstChildOfClass("Humanoid") then
			humanoidModels[model] = true
			return true
		end
		model = model.Parent
	end
	return false
end

local function skipPart(inst)
	return inst:IsA("Terrain") or isCharacterPart(inst)
end

local MASS_RULES = {
	{classes = {"ParticleEmitter", "Trail", "Smoke", "Fire", "Sparkles"}, prop = "Enabled", value = false},
	{classes = {"Decal"}, prop = "Transparency", value = 1},
	{classes = {"BasePart"}, prop = "CastShadow", value = false, skip = skipPart},
	{classes = {"BasePart"}, prop = "Material", value = Enum.Material.SmoothPlastic, skip = skipPart}
}

local massOriginals = {}
local massConn, massToken

local function applyMassRules(inst)
	for _, rule in ipairs(MASS_RULES) do
		if isAnyClass(inst, rule.classes) and not (rule.skip and rule.skip(inst)) then
			local prop = rule.prop
			local current = inst[prop]
			if current ~= rule.value then
				local store = massOriginals[prop]
				if not store then
					store = setmetatable({}, {__mode = "k"})
					massOriginals[prop] = store
				end
				if store[inst] == nil then store[inst] = current end
				inst[prop] = rule.value
			end
		end
	end
end

local function restoreMassTweaks()
	for prop, store in pairs(massOriginals) do
		for inst, original in pairs(store) do
			if inst.Parent then inst[prop] = original end
		end
	end
	table.clear(massOriginals)
end

function Features.SetMassTweaks(on)
	if on == (massConn ~= nil) then return end

	if on then
		local token = {}
		massToken = token
		massConn = Services.Workspace.DescendantAdded:Connect(function(inst)
			pcall(applyMassRules, inst)
		end)
		task.spawn(function()
			for i, inst in ipairs(Services.Workspace:GetDescendants()) do
				if massToken ~= token then return end
				pcall(applyMassRules, inst)
				if i % MASS_BATCH == 0 then task.wait() end
			end
		end)
	else
		massToken = nil
		massConn:Disconnect()
		massConn = nil
		restoreMassTweaks()
	end
end

-- the mega boost that does fps
function Features.UpdateFpsBoost()
	Features.SetLayer("lightBoost", States.lightBoost or States.megaBoost)
	Features.SetMassTweaks(States.megaBoost)
end

-- freecam
local freecamPart
function Features.SetFreecam(on)
	local camera = Services.Workspace.CurrentCamera
	local char = LocalPlayer.Character
	local hrp = getHrp(char)

	if on then
		if freecamPart then return end
		if hrp then hrp.Anchored = true end
		freecamPart = create("Part", {
			Name = "FreecamPart",
			Anchored = true,
			CanCollide = false,
			Transparency = 1,
			CFrame = camera.CFrame
		}, Services.Workspace)
		camera.CameraSubject = freecamPart
	elseif freecamPart then
		freecamPart:Destroy()
		freecamPart = nil
		local hum = getHumanoid(char)
		if hum then
			camera.CameraSubject = hum
			if hrp then hrp.Anchored = false end
		end
	end
end

local FREECAM_KEYS = {
	{Enum.KeyCode.W, "LookVector", 1},
	{Enum.KeyCode.S, "LookVector", -1},
	{Enum.KeyCode.A, "RightVector", -1},
	{Enum.KeyCode.D, "RightVector", 1}
}

function Features.UpdateFreecam(camera, dt)
	if not freecamPart then return end
	local dir = Vector3.new()
	for _, bind in ipairs(FREECAM_KEYS) do
		if Services.UserInput:IsKeyDown(bind[1]) then
			dir = dir + camera.CFrame[bind[2]] * bind[3]
		end
	end

	-- thumbsticks for mobile and something
	if isMobile then
		local hum = getHumanoid(LocalPlayer.Character)
		local move = hum and hum.MoveDirection or Vector3.zero
		local look = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
		if move.Magnitude > 0 and look.Magnitude > 0 then
			look = look.Unit
			local right = look:Cross(Vector3.yAxis)
			dir = dir + camera.CFrame.LookVector * move:Dot(look) + camera.CFrame.RightVector * move:Dot(right)
		end
	end

	if dir.Magnitude > 0 then dir = dir.Unit end
	freecamPart.CFrame = freecamPart.CFrame + (dir * 65 * dt)
end

-- speed vroom vroom
local baseSpeed
local function captureBase()
	task.wait(1)
	local hum = getHumanoid(LocalPlayer.Character)
	if hum then baseSpeed = hum.WalkSpeed end
end
task.spawn(captureBase)

connect(LocalPlayer.CharacterAdded, function()
	States.speedMult = 1.0
	baseSpeed = nil
	task.spawn(captureBase)
end)

function Features.UpdateSpeed()
	if States.speedMult <= 1.0 or not baseSpeed then return end
	local hum = getHumanoid(LocalPlayer.Character)
	if hum then hum.WalkSpeed = baseSpeed * States.speedMult end
end

-- bhop
local function tapKey(keyCode)
	local vim = Services.VirtualInput
	vim:SendKeyEvent(true, keyCode, false, game)
	task.delay(0.05, function() vim:SendKeyEvent(false, keyCode, false, game) end)
end

-- teleporting
local function teleport()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if not (char and hrp and hum and hum.Health > 0) then
		return false
	end

	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero

	char:PivotTo(CFrame.new(-430, 85, -996))
	return true
end

-- hello why are you looking in MY code??
if isMobile then
	task.spawn(function()
		local touchGui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("TouchGui", 15)
		local frame = touchGui and touchGui:WaitForChild("TouchControlFrame", 5)
		local button = frame and frame:WaitForChild("JumpButton", 5)
		if not button then return end
		connect(button.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				jumpHeld, jumpInput = true, input
			end
		end)
	end)

	-- im not sure if this is the best way to do it but it works so meh
	task.spawn(function()
		local ok, controls = pcall(function()
			local module = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 15)
			return require(module):GetControls()
		end)
		if not ok or not controls then return end

		local tj
		for _ = 1, 100 do
			tj = controls.touchJumpController
			if tj or not alive then break end
			task.wait(0.1)
		end
		if not tj then return end

		local original = tj.GetIsJumping
		tj.GetIsJumping = function(self, ...)
			if alive and States.bhop then return false end
			return original(self, ...)
		end
		connect(Services.Run.Heartbeat, function()
			if alive and States.bhop then tj.isJumping = false end
		end)
	end)
end

-- this is slidebutton
local slideButton, nextSlideScan, slideReported = nil, 0, false
local SLIDE_NAMES = {"slide", "crouch"}

local function findSlideButton()
	if slideButton and slideButton.Parent then return slideButton end
	local now = os.clock()
	if now < nextSlideScan then return nil end
	nextSlideScan = now + 3

	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then return nil end
	for _, inst in ipairs(pg:GetDescendants()) do
		if inst:IsA("GuiButton") and not inst:IsDescendantOf(Gui) then
			local label = inst.Name:lower() .. " " .. (inst:IsA("TextButton") and inst.Text:lower() or "")
			for _, word in ipairs(SLIDE_NAMES) do
				if label:find(word) then
					slideButton = inst
					return inst
				end
			end
		end
	end
	return nil
end

local function doSlide()
	if isMobile then
		-- this slides
		local btn = typeof(firesignal) == "function" and findSlideButton()
		if not slideReported then
			slideReported = true
			if btn then
				print("Auto Slide: " .. btn:GetFullName())
			else
				warn("Auto Slide: no slide/crouch button found")
			end
		end
		if btn then
			for _, sig in ipairs({"MouseButton1Down", "Activated", "MouseButton1Click"}) do
				pcall(firesignal, btn[sig])
			end
			task.delay(0.1, function() pcall(firesignal, btn.MouseButton1Up) end)
		end
		return
	end
	if Services.VirtualInput then tapKey(Enum.KeyCode.C) end
end

local wasAirborne = true

function Features.UpdateBhop()
	local hum = getHumanoid(LocalPlayer.Character)
	if not hum or not (jumpHeld or Services.UserInput:IsKeyDown(Enum.KeyCode.Space)) then
		wasAirborne = true
		return
	end

	if hum.FloorMaterial == Enum.Material.Air or hum:GetState() == Enum.HumanoidStateType.Jumping then
		wasAirborne = true
		return
	end

	-- slides
	if wasAirborne then
		wasAirborne = false
		if States.autoSlide then doSlide() end
	end
	hum.Jump = true
end

-- tracers 
local function updateTracers(camera, lpHrp)
	local origin = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)

	for _, plr in ipairs(Services.Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local hrp = getHrp(plr.Character)
			local pos, visible
			if hrp and lpHrp and (hrp.Position - lpHrp.Position).Magnitude <= States.tracerMaxDist then
				pos, visible = camera:WorldToViewportPoint(hrp.Position)
			end

			local entry = tracers[plr]
			if visible then
				if not entry then
					entry = {line = newDrawing("Line", {Thickness = 1})}
					tracers[plr] = entry
				end
				local line = entry.line
				line.Color = Colors.PlayerESP
				line.Visible = true
				line.From = origin
				line.To = Vector2.new(pos.X, pos.Y)
			elseif entry then
				hideDrawings(entry)
			end
		end
	end
end

-- bot esp cause why not
local botList, botSet = {}, {}
local botScanTimer = BOT_SCAN_INTERVAL

local function isBot(inst)
	return inst:IsA("Model") and inst:FindFirstChild("HumanoidRootPart") ~= nil
end

local function addBot(bot)
	botList[#botList + 1] = bot
	botSet[bot] = true
end

local function scanBots()
	table.clear(botList)
	table.clear(botSet)

	local folder = Services.Workspace:FindFirstChild("bots")
	if folder then
		for _, child in ipairs(folder:GetChildren()) do
			if isBot(child) then
				addBot(child)
			elseif child:IsA("Folder") or child:IsA("Model") then
				for _, bot in ipairs(child:GetChildren()) do
					if isBot(bot) then addBot(bot) end
				end
			end
		end
	end

	for bot in pairs(botBoxes) do
		if not botSet[bot] then dropDrawings(botBoxes, bot) end
	end
end

local function drawBot(bot, hrp, dist, pos, camera)
	local entry = botBoxes[bot]
	if not entry then
		entry = {
			box = newDrawing("Square", {Thickness = 1, Filled = false}),
			txt = newDrawing("Text", {Size = 16, Center = true, Outline = true})
		}
		botBoxes[bot] = entry
	end

	local top = camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 5, 0))
	local bottom = camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 5, 0))
	local height = math.abs(top.Y - bottom.Y)
	local width = height * 0.85
	local color = dist < 60 and Color3.new(1, 0, 0) or Colors.BotESP

	local box, txt = entry.box, entry.txt
	box.Visible = true
	box.Color = color
	box.Size = Vector2.new(width, height)
	box.Position = Vector2.new(pos.X - width / 2, pos.Y - height / 2)

	txt.Visible = true
	txt.Color = color
	txt.Text = math.floor(dist) .. "s"
	txt.Position = Vector2.new(pos.X, pos.Y - height / 2 - 20)
end

local function updateBots(dt, camera, lpHrp)
	botScanTimer = botScanTimer + dt
	if botScanTimer >= BOT_SCAN_INTERVAL then
		botScanTimer = 0
		scanBots()
	end

	for _, bot in ipairs(botList) do
		local hrp = bot.Parent and bot:FindFirstChild("HumanoidRootPart")
		if not hrp then
			dropDrawings(botBoxes, bot)
		else
			local dist = lpHrp and (hrp.Position - lpHrp.Position).Magnitude
			local pos, onScreen
			if dist and dist <= States.espMaxDist then
				pos, onScreen = camera:WorldToViewportPoint(hrp.Position)
			end

			if onScreen then
				drawBot(bot, hrp, dist, pos, camera)
			elseif botBoxes[bot] then
				hideDrawings(botBoxes[bot])
			end
		end
	end
end

-- shutdown   
function Features.Shutdown()
	Features.SetFreecam(false)
	Features.SetMassTweaks(false)
	Features.ClearOverrides()
	Features.SetOthersHidden(false)
	clearESP()
	clearDrawings(tracers)
	clearDrawings(botBoxes)
end

_G.NicosMenuCleanup = function()
	alive = false
	if Aurorat.nico then Aurorat.nico.alive = false end
	for _, conn in ipairs(Connections) do conn:Disconnect() end
	table.clear(Connections)
	Features.Shutdown()
	for _, action in ipairs({"MenuLock", "BhopBlock"}) do
		pcall(function() Services.ContextAction:UnbindAction(action) end)
	end
end

	Aurorat.nico = { States = States, Features = Features, Services = Services, Colors = Colors, alive = alive }
end
if gameName == "NicosNextbots" then
	local nico = Aurorat.nico
	local States = nico.States
	local Features = nico.Features
	local Services = nico.Services
	local Colors = nico.Colors
	local localPlayer = playersService.LocalPlayer
	local isMobile = nico.isMobile

	local window = Blossom.new({
		Title = "Aurorat",
		Script = "Aurorat",
		Build = "release",
		Theme = "Obsidian",
		MenuKey = Enum.KeyCode.RightShift,
	})
	Aurorat.window = window

	-- Replace the drawn marks with the shipped logo.
	local nicoLogo = nil
	pcall(function()
		if typeof(isfile) == "function" and isfile("logo.png") then
			nicoLogo = getcustomasset("logo.png")
		end
	end)
	local function applyNicoLogo(header)
		if not header or not nicoLogo then
			return
		end
		local mark = header:FindFirstChild("Icon", true)
		if mark then
			mark.Visible = false
		end
		if header:FindFirstChild("AuroratLogo") then
			return
		end
		local image = Instance.new("ImageLabel")
		image.Name = "AuroratLogo"
		image.BackgroundTransparency = 1
		image.Image = nicoLogo
		image.ScaleType = Enum.ScaleType.Fit
		if mark then
			image.Position = mark.Position
			image.Size = mark.Size
			image.ZIndex = mark.ZIndex
		else
			image.Position = UDim2.fromOffset(18, 15)
			image.Size = UDim2.fromOffset(20, 20)
			image.ZIndex = 12
		end
		image.Parent = header
	end
	applyNicoLogo(window.Sidebar)
	applyNicoLogo(window.Watermark)

	window:Category("Gameplay")

	local visualsTab = window:Tab({ Name = "Visuals", Icon = "rbxassetid://127234874352422" })
	local visualsSection = visualsTab:Section({ Name = "Visuals", Icon = "rbxassetid://127234874352422", Side = 1 })

	visualsSection:Toggle({
		Name = "Player ESP",
		Default = States.esp,
		Callback = function(value) States.esp = value end,
	})
	visualsSection:Colorpicker({
		Name = "Player ESP Color",
		Default = Colors.PlayerESP,
		Callback = function(color) Colors.PlayerESP = color end,
	})
	visualsSection:Toggle({
		Name = "Bot ESP",
		Default = States.botEsp,
		Callback = function(value) States.botEsp = value end,
	})
	visualsSection:Colorpicker({
		Name = "Bot ESP Color",
		Default = Colors.BotESP,
		Callback = function(color) Colors.BotESP = color end,
	})
	visualsSection:Slider({
		Name = "ESP Max Distance",
		Min = 100,
		Max = 3000,
		Default = States.espMaxDist,
		Callback = function(value) States.espMaxDist = value end,
	})
	visualsSection:Toggle({
		Name = "Tracer ESP",
		Default = States.tracerEsp,
		Callback = function(value) States.tracerEsp = value end,
	})
	visualsSection:Slider({
		Name = "Tracer Max Distance",
		Min = 100,
		Max = 3000,
		Default = States.tracerMaxDist,
		Callback = function(value) States.tracerMaxDist = value end,
	})
	visualsSection:Toggle({
		Name = "Fullbright",
		Default = States.fullbright,
		Callback = function(value)
			States.fullbright = value
			Features.SetFullbright(value)
		end,
	})
	visualsSection:Toggle({
		Name = "Light FPS Boost",
		Default = States.lightBoost,
		Callback = function(value)
			States.lightBoost = value
			Features.UpdateFpsBoost()
		end,
	})
	visualsSection:Toggle({
		Name = "Big Super Mega FPS Boost",
		Default = States.megaBoost,
		Callback = function(value)
			States.megaBoost = value
			Features.UpdateFpsBoost()
		end,
	})

	local movementTab = window:Tab({ Name = "Movement", Icon = "rbxassetid://101118444346965" })
	local movementSection = movementTab:Section({ Name = "Movement", Icon = "rbxassetid://101118444346965", Side = 1 })

	movementSection:Toggle({
		Name = "Auto-Bhop",
		Default = States.bhop,
		Callback = function(value) States.bhop = value end,
	})
	movementSection:Toggle({
		Name = "Auto Slide",
		Default = States.autoSlide,
		Callback = function(value) States.autoSlide = value end,
	})
	movementSection:Toggle({
		Name = "Freecam",
		Default = States.freecam,
		Callback = function(value)
			States.freecam = value
			Features.SetFreecam(value)
		end,
	})
	movementSection:Button({
		Name = "TP: Godmode Spot",
		Callback = function()
			local ok = Features and true
			local char = localPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not (char and hrp and hum and hum.Health > 0) then return end
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			char:PivotTo(CFrame.new(-430, 85, -996))
		end,
	})
	movementSection:Slider({
		Name = "Speed Multiplier",
		Min = 10,
		Max = 100,
		Default = math.floor(States.speedMult * 10),
		Callback = function(value) States.speedMult = value / 10 end,
	})

	local settingsTab = window:Tab({ Name = "Settings", Icon = "rbxassetid://106205298246017" })
	local settingsSection = settingsTab:Section({ Name = "Settings", Icon = "rbxassetid://106205298246017", Side = 1 })

	settingsSection:Toggle({
		Name = "Remove Other Players",
		Default = States.socialAnxiety,
		Callback = function(value) States.socialAnxiety = value end,
	})
	if not isMobile then
		for _, name in ipairs({ "Player ESP", "Bot ESP", "Auto-Bhop", "Auto Slide", "Freecam" }) do
			settingsSection:Keybind({ Name = name })
		end
	end

	-- Blossom's input handler already toggles on window.MenuKey, so this only rebinds that key.
	local menuToggleBind = settingsSection:Keybind({
		Name = "Menu Toggle",
		Default = Enum.KeyCode.RightShift,
	})
	menuToggleBind.OnKeyChanged = function() window.MenuKey = menuToggleBind.Key end

	-- loops
	Services.ContextAction:BindAction("BhopBlock", function(_, state)
		if States.bhop and state == Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.Space)

	Services.Players.PlayerRemoving:Connect(function(plr)
		destroyESP(plr.Character)
		dropDrawings(tracers, plr)
	end)

	Services.Run.Heartbeat:Connect(Features.UpdateSpeed)

	Services.Run.RenderStepped:Connect(function(dt)
		local camera = Services.Workspace.CurrentCamera
		local lpHrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if States.bhop then Features.UpdateBhop() end
		if States.freecam then Features.UpdateFreecam(camera, dt) end
		if States.tracerEsp and hasDrawing then updateTracers(camera, lpHrp) else clearDrawings(tracers) end
		if States.botEsp and hasDrawing then
			updateBots(dt, camera, lpHrp)
		else
			clearDrawings(botBoxes)
			botScanTimer = BOT_SCAN_INTERVAL
		end
	end)

	task.spawn(function()
		while nico.alive do
			Features.UpdateESP()
			Features.SetOthersHidden(States.socialAnxiety)
			task.wait(1)
		end
	end)
end

return Aurorat
