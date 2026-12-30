-- Services.
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local workspaceService = workspace

local localPlayer = playersService.LocalPlayer

local newcclosure = typeof(newcclosure) == "function" and newcclosure or function(fn)
	return fn
end

-- Module table.
local Aurorat = {
	gameName = "Zee Hood",
	running = true,
	connections = {},
	hooks = {},
	guis = {},
	drawings = {},
	cleanups = {},
}

---@param signal RBXScriptSignal
---@param callback function
---@return RBXScriptConnection
local function connect(signal, callback)
	local connection = signal:Connect(callback)
	Aurorat.connections[#Aurorat.connections + 1] = connection
	return connection
end

---@param callback function
local function onCleanup(callback)
	Aurorat.cleanups[#Aurorat.cleanups + 1] = callback
end

function Aurorat.destroy()
	if shared.Aurorat ~= Aurorat then
		return
	end
	Aurorat.running = false
	for _, connection in ipairs(Aurorat.connections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(Aurorat.connections)
	for _, cleanup in ipairs(Aurorat.cleanups) do
		pcall(cleanup)
	end
	table.clear(Aurorat.cleanups)
	for _, target in ipairs(Aurorat.hooks) do
		pcall(function() restorefunction(target) end)
	end
	table.clear(Aurorat.hooks)
	pcall(function() runService:UnbindFromRenderStep("AuroratZeeRender") end)
	for _, drawing in ipairs(Aurorat.drawings) do
		pcall(function() drawing:Remove() end)
	end
	table.clear(Aurorat.drawings)
	for _, gui in ipairs(Aurorat.guis) do
		pcall(function() gui:Destroy() end)
	end
	table.clear(Aurorat.guis)
	if Aurorat.window then
		pcall(function() Aurorat.window:Destroy() end)
		Aurorat.window = nil
	end
	shared.Aurorat = nil
end

shared.Aurorat = Aurorat

-----------------------------------------------------------------------------------------------
-- Zee Hood anticheat bypass
-----------------------------------------------------------------------------------------------

local function installAnticheatBypass()
	pcall(function()
		if typeof(setthreadidentity) == "function" then
			pcall(setthreadidentity, 2)
		end
		local protectedFunctions = {}
		local hookedDetected = {}
		local hookedKill = {}
		local getgcFn = getgc
		local hookfunctionFn = hookfunction
		local newcclosureFn = newcclosure or function(fn) return fn end

		if typeof(getgcFn) == "function" and typeof(hookfunctionFn) == "function" then
			for _, object in getgcFn(true) do
				if typeof(object) == "table" then
					local detected = rawget(object, "Detected")
					local kill = rawget(object, "Kill")
					if typeof(detected) == "function" and not hookedDetected[detected] then
						hookedDetected[detected] = true
						pcall(function()
							hookfunctionFn(detected, newcclosureFn(function()
								return true
							end))
							protectedFunctions[detected] = true
							Aurorat.hooks[#Aurorat.hooks + 1] = detected
						end)
					end
					if typeof(kill) == "function" and not hookedKill[kill] then
						local variables = rawget(object, "Variables")
						local process = rawget(object, "Process")
						if typeof(detected) == "function" or (variables ~= nil and process ~= nil) then
							hookedKill[kill] = true
							pcall(function()
								hookfunctionFn(kill, newcclosureFn(function()
									return nil
								end))
								protectedFunctions[kill] = true
								Aurorat.hooks[#Aurorat.hooks + 1] = kill
							end)
						end
					end
				end
			end

			local gameEnv = getrenv and getrenv() or nil
			local debugLib = gameEnv and gameEnv.debug or debug
			local oldDebugInfo = debugLib and debugLib.info
			if typeof(oldDebugInfo) == "function" then
				pcall(function()
					hookfunctionFn(oldDebugInfo, newcclosureFn(function(...)
						local first = ...
						if first ~= nil and protectedFunctions[first] then
							return coroutine.yield(coroutine.running())
						end
						return oldDebugInfo(...)
					end))
					Aurorat.hooks[#Aurorat.hooks + 1] = oldDebugInfo
				end)
			end
		end

		if typeof(setthreadidentity) == "function" then
			pcall(setthreadidentity, 7)
		end
	end)
end

installAnticheatBypass()

-----------------------------------------------------------------------------------------------
-- Constants
-----------------------------------------------------------------------------------------------

local PART_OPTIONS = {
	"Head",
	"HumanoidRootPart",
	"UpperTorso",
	"LowerTorso",
	"LeftUpperArm",
	"RightUpperArm",
	"LeftLowerArm",
	"RightLowerArm",
	"LeftUpperLeg",
	"RightUpperLeg",
	"LeftLowerLeg",
	"RightLowerLeg",
	"LeftHand",
	"RightHand",
	"LeftFoot",
	"RightFoot",
}

local DEFAULT_GUNS = {
	"[Revolver]",
	"[Double-Barrel SG]",
	"[TacticalShotgun]",
}

local FOV_SPIN_DIRECTIONS = { "Clockwise", "CounterClockwise" }
local FOV_PLACEMENTS = { "mouse", "center" }
local RAGEBOT_SETTING_OPTIONS = { "view", "stomp", "random rotation" }

local RENDER_STEP_NAME = "AuroratZeeRender"

-----------------------------------------------------------------------------------------------
-- State
-----------------------------------------------------------------------------------------------

local State = {
	silentAim = false,
	silentSticky = false,
	silentStickyPlayer = nil,
	silentTargetPart = nil,
	silentHitparts = { "HumanoidRootPart" },
	silentUseFov = true,
	silentFov = 400,
	silentFovPlacement = "mouse",
	silentPrediction = 0,
	manipulation = false,
	manipTargetPart = nil,

	silentFovFill = true,
	silentFovColor = Color3.fromRGB(255, 255, 255),
	silentFovFillTransparency = 0.85,
	silentFovGradient = true,
	silentFovGradientStart = Color3.fromRGB(255, 60, 60),
	silentFovGradientEnd = Color3.fromRGB(60, 160, 255),
	silentFovSpin = true,
	silentFovSpinSpeed = 90,
	silentFovSpinDirection = "Clockwise",
	silentFovThickness = 2,
	silentFovCircleColor = Color3.fromRGB(255, 255, 255),
	silentFovInnerOutline = true,
	silentFovInnerWidth = 2,
	silentFovInnerColor = Color3.fromRGB(0, 0, 0),
	silentFovOuterOutline = true,
	silentFovOuterWidth = 2,
	silentFovOuterColor = Color3.fromRGB(0, 0, 0),

	aimbot = false,
	aimbotKeyDown = false,
	aimbotHitpart = "Head",
	aimbotSmoothness = 0.2,
	aimbotPrediction = 0,
	aimbotUseFov = true,
	aimbotFov = 400,
	aimbotFovPlacement = "mouse",
	aimbotFovColor = Color3.fromRGB(255, 255, 255),
	aimbotFovOutline = true,
	aimbotFovOutlineWidth = 1,
	aimbotFovOutlineColor = Color3.fromRGB(0, 0, 0),
	aimbotTargetPart = nil,
	aimbotTargetChar = nil,

	ragebot = false,
	ragebotManipulation = true,
	ragebotColor = Color3.fromRGB(255, 255, 255),
	ragebotStatus = "Idle",
	ragebotViewing = false,
	selectedGun = "[Revolver]",
	ragebotView = false,
	ragebotStomp = false,
	ragebotRandomRotation = false,
	stompHeight = 3,
	weldStomp = false,
	randomDistance = 15,
	noStrafe = false,
	autoBuyArmor = true,
	buyingArmor = false,
	selectedTargets = {},
	searchResultPlayer = nil,
	activeShootTarget = nil,
	ragebotTargetPart = nil,

	highlightEnabled = false,
	highlightColor = Color3.fromRGB(255, 255, 255),
	tracerEnabled = false,
	tracerColor = Color3.fromRGB(255, 255, 255),
	tracerThickness = 1,
	checkKO = false,
	checkGrab = false,
	checkWall = false,

	currentHighlight = nil,
	currentHighlightCharacter = nil,
	cameraPosition = nil,
	lastShotHookAt = 0,
}

Aurorat.State = State

-----------------------------------------------------------------------------------------------
-- Drawing / GUI helpers
-----------------------------------------------------------------------------------------------

local function newDrawing(class, props)
	local ok, drawing = pcall(function()
		return Drawing.new(class)
	end)
	if not ok or not drawing then
		return nil
	end
	for key, value in pairs(props or {}) do
		pcall(function() drawing[key] = value end)
	end
	Aurorat.drawings[#Aurorat.drawings + 1] = drawing
	return drawing
end

local function makeGui(name)
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.IgnoreGuiInset = true
	local parent = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
	gui.Parent = parent
	Aurorat.guis[#Aurorat.guis + 1] = gui
	return gui
end

local function colorSequence(a, b)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, a),
		ColorSequenceKeypoint.new(1, b),
	})
end

local tracerOutline = newDrawing("Line", {
	Thickness = 2,
	Color = Color3.new(0, 0, 0),
	Transparency = 1,
	Visible = false,
})
local tracerFill = newDrawing("Line", {
	Thickness = 1,
	Color = Color3.new(1, 1, 1),
	Transparency = 1,
	Visible = false,
})

-- Blossom interface state/labels created later in buildInterface.
local statusLabel = nil
local stickyBind = nil
local aimbotBind = nil
local ragebotBind = nil
local ui = {}

-----------------------------------------------------------------------------------------------
-- Zee Hood helpers
-----------------------------------------------------------------------------------------------

local function getMainEvent()
	local remotes = replicatedStorage:FindFirstChild("MainRemotes")
	if remotes and remotes:FindFirstChild("MainRemoteEvent") then
		return remotes.MainRemoteEvent
	end
	local main = replicatedStorage:FindFirstChild("MainRemoteEvent")
	if main then
		return main
	end
	main = replicatedStorage:FindFirstChild("MainEvent")
	if main then
		return main
	end
	local gameRemotes = replicatedStorage:FindFirstChild("GameRemotes")
	if gameRemotes and gameRemotes:FindFirstChild("MainGameEvent") then
		return gameRemotes.MainGameEvent
	end
	return nil
end

local function getCharacter(player)
	return player and player.Character or nil
end

local function findTargetPart(character, selectedParts)
	if not character then
		return nil
	end
	local list = selectedParts
	if type(list) ~= "table" or #list == 0 then
		list = { "HumanoidRootPart" }
	end
	for _, partName in ipairs(list) do
		local part = character:FindFirstChild(partName, true)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	local fallback = character:FindFirstChild("Head")
		or character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
	if fallback and fallback:IsA("BasePart") then
		return fallback
	end
	return nil
end

local function isTruthy(value)
	if typeof(value) == "boolean" then
		return value
	end
	if typeof(value) == "number" then
		return value ~= 0
	end
	return false
end

local function readBodyEffectFlag(character, names)
	if not character then
		return false
	end
	local bodyEffects = character:FindFirstChild("BodyEffects")
	if not bodyEffects then
		return false
	end
	for _, name in ipairs(names) do
		local object = bodyEffects:FindFirstChild(name)
		if object and (object:IsA("BoolValue") or object:IsA("NumberValue") or object:IsA("IntValue")) then
			if isTruthy(object.Value) then
				return true
			end
		end
		local attribute = bodyEffects:GetAttribute(name)
		if attribute ~= nil and isTruthy(attribute) then
			return true
		end
	end
	return false
end

local function isKO(player)
	local character = getCharacter(player)
	return readBodyEffectFlag(character, { "K.O" })
end

local function isActuallyDead(player)
	local character = getCharacter(player)
	return readBodyEffectFlag(character, { "SDeath", "Dead" })
end

local function isAlive(player)
	local character = getCharacter(player)
	if not character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false
	end
	return (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")) ~= nil
end

local function hasForceField(character)
	return character ~= nil and character:FindFirstChildOfClass("ForceField") ~= nil
end

local function isRagebotTargetValid(player)
	return player ~= nil
		and player ~= localPlayer
		and isAlive(player)
		and not hasForceField(player.Character)
		and not isKO(player)
		and not isActuallyDead(player)
end

local RAYCAST_EXCLUDE = Enum.RaycastFilterType.Exclude or Enum.RaycastFilterType.Blacklist

local function isVisible(part, character)
	if not part or not part.Parent then
		return false
	end
	local camera = workspace.CurrentCamera
	if not camera then
		return false
	end
	local origin = camera.CFrame.Position
	local direction = part.Position - origin
	local params = RaycastParams.new()
	params.FilterType = RAYCAST_EXCLUDE
	local ignore = {}
	if localPlayer.Character then
		ignore[#ignore + 1] = localPlayer.Character
	end
	if character then
		ignore[#ignore + 1] = character
	end
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true
	local result = workspaceService:Raycast(origin, direction, params)
	return result == nil
end

local function passesChecks(player, part)
	local character = getCharacter(player)
	if not character then
		return false
	end
	if State.checkKO and (isKO(player) or isActuallyDead(player)) then
		return false
	end
	if State.checkGrab and character:FindFirstChild("GRABBING_CONSTRAINT", true) then
		return false
	end
	if State.checkWall and part then
		if not isVisible(part, character) then
			return false
		end
	end
	return true
end

local function getClosestTarget(config)
	if not config then
		return nil, nil
	end
	local sticky = config.sticky == true
	if sticky and config.lockedPlayer then
		local locked = config.lockedPlayer
		local character = getCharacter(locked)
		if character and character.Parent then
			local part = findTargetPart(character, config.hitparts)
			if part and passesChecks(locked, part) then
				if config.onLock then
					config.onLock(locked, part)
				end
				return part, locked
			end
		end
		if config.onUnlock then
			config.onUnlock()
		end
	end
	local camera = workspace.CurrentCamera
	if not camera then
		return nil, nil
	end
	local radius = math.huge
	if config.useFov then
		radius = math.max(tonumber(config.radius) or 0, 1)
	end
	local placement = config.placement or "mouse"
	local reference = placement == "center"
		and Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
		or userInputService:GetMouseLocation()
	local bestPart, bestPlayer, bestDistance = nil, nil, radius
	for _, player in ipairs(playersService:GetPlayers()) do
		if player ~= localPlayer then
			local character = getCharacter(player)
			if character and character.Parent then
				local part = findTargetPart(character, config.hitparts)
				if part then
					local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
					if onScreen then
						local distance = (Vector2.new(screenPos.X, screenPos.Y) - reference).Magnitude
						if distance <= bestDistance and passesChecks(player, part) then
							if not bestPart or distance < bestDistance then
								bestDistance = distance
								bestPart = part
								bestPlayer = player
							end
						end
					end
				end
			end
		end
	end
	if bestPlayer then
		if sticky and config.onLock then
			config.onLock(bestPlayer, bestPart)
		end
		return bestPart, bestPlayer
	end
	return nil, nil
end

local silentTargetConfig = {
	sticky = false,
	onLock = function(player)
		State.silentStickyPlayer = player
	end,
	onUnlock = function()
		State.silentStickyPlayer = nil
	end,
}

local function findSilentTarget()
	silentTargetConfig.sticky = State.silentSticky
	silentTargetConfig.lockedPlayer = State.silentStickyPlayer
	silentTargetConfig.hitparts = State.silentHitparts
	silentTargetConfig.useFov = State.silentUseFov
	silentTargetConfig.radius = State.silentFov
	silentTargetConfig.placement = State.silentFovPlacement
	return getClosestTarget(silentTargetConfig)
end

local function getSilentTarget()
	if not State.silentAim then
		return nil, nil
	end
	return findSilentTarget()
end

local function isAimbotActive()
	if not State.aimbot then
		return false
	end
	if aimbotBind and aimbotBind.Key ~= nil then
		return State.aimbotKeyDown == true
	end
	return true
end

local aimbotTargetConfig = {
	sticky = false,
}

local function getAimbotTarget()
	if not isAimbotActive() then
		return nil, nil
	end
	aimbotTargetConfig.hitparts = { State.aimbotHitpart }
	aimbotTargetConfig.useFov = State.aimbotUseFov
	aimbotTargetConfig.radius = State.aimbotFov
	aimbotTargetConfig.placement = State.aimbotFovPlacement
	return getClosestTarget(aimbotTargetConfig)
end

local function isPartValid(part)
	return part ~= nil and part.Parent ~= nil
end

local function getCachedShootTarget()
	if State.ragebot and isPartValid(State.ragebotTargetPart) then
		return State.ragebotTargetPart, 0, "ragebot", State.ragebotManipulation ~= false
	end
	if isAimbotActive() and isPartValid(State.aimbotTargetPart) then
		return State.aimbotTargetPart, State.aimbotPrediction, "aimbot", State.manipulation == true
	end
	if State.silentAim and isPartValid(State.silentTargetPart) then
		return State.silentTargetPart, State.silentPrediction, "silent", State.manipulation == true
	end
	if State.manipulation and isPartValid(State.manipTargetPart) then
		return State.manipTargetPart, State.silentPrediction, "manipulation", true
	end
	return nil, nil, nil, false
end

local function findRagebotPart(player)
	local character = player and player.Character
	if not character then
		return nil
	end
	local part = character:FindFirstChild("Head")
		or character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild("UpperTorso")
	if part and part:IsA("BasePart") then
		return part
	end
	return nil
end

local function getRagebotTargetPart()
	if not State.ragebot or not State.activeShootTarget then
		return nil, nil
	end
	local player = playersService:FindFirstChild(tostring(State.activeShootTarget))
	if not player or not isRagebotTargetValid(player) then
		return nil, nil
	end
	local character = player.Character
	local part = character:FindFirstChild("Head")
		or character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild("UpperTorso")
	if part and part:IsA("BasePart") then
		return part, player
	end
	return nil, nil
end

local function predictedPosition(part, prediction)
	local position = part.Position
	if prediction and prediction ~= 0 then
		local velocity = part.AssemblyLinearVelocity or part.Velocity
		if velocity then
			position = position + velocity * prediction
		end
	end
	return position
end

local MANIPULATION_OFFSETS = {
	Vector3.new(0, 5, 0),
	Vector3.new(0, 4, 0),
	Vector3.new(0, 3, 0),
	Vector3.new(4, 0, 0),
	Vector3.new(-4, 0, 0),
	Vector3.new(0, 0, 4),
	Vector3.new(0, 0, -4),
	Vector3.new(4, 4, 0),
	Vector3.new(-4, 4, 0),
	Vector3.new(0, 4, 4),
	Vector3.new(0, 4, -4),
	Vector3.new(3, 2, 3),
	Vector3.new(-3, 2, 3),
	Vector3.new(3, 2, -3),
	Vector3.new(-3, 2, -3),
}

local function findManipulationOrigin(part, position)
	local ignore = {}
	if localPlayer.Character then
		ignore[#ignore + 1] = localPlayer.Character
	end
	if part and part.Parent then
		ignore[#ignore + 1] = part.Parent
	end
	local params = RaycastParams.new()
	params.FilterType = RAYCAST_EXCLUDE
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true
	for _, offset in ipairs(MANIPULATION_OFFSETS) do
		local candidate = position + offset
		if not workspaceService:Raycast(position, offset, params) then
			return candidate
		end
	end
	return position + Vector3.new(0, 6, 0)
end

local function applyShootTarget(params, part, prediction)
	if type(params) ~= "table" or not part or not part.Parent then
		return
	end
	local position = predictedPosition(part, prediction)
	local origin = params.ForcedOrigin or params.AimPosition
	if typeof(origin) ~= "Vector3" then
		local camera = workspace.CurrentCamera
		origin = camera and camera.CFrame.Position or position
	end
	local distance = (position - origin).Magnitude
	params.AimPosition = position
	params.HitPosition = position
	params.HitInstance = part
	params.HitNormal = Vector3.new(0, 1, 0)
	params.Hit = part
	params.Normal = Vector3.new(0, 1, 0)
	params.AimLockPart = part
	local originalRange = tonumber(params.Range) or 0
	params.Range = math.max(originalRange, distance + 25)
	params.Precomputed = true
end

local function getActiveShootTarget()
	local part, prediction, source, wallbang = getCachedShootTarget()
	if part and part.Parent then
		return part, prediction, source, wallbang
	end
	return nil, nil, nil, false
end

local function redirectShoot(params)
	local part, prediction = getActiveShootTarget()
	if part then
		applyShootTarget(params, part, prediction)
	end
end

local remoteHookInstalled = false

-- Fallback for gun clients that do not route through GunHandler.GetAim/Trace.
-- If our gun-handler hooks already redirected this shot, the remote args are
-- already valid and are passed through untouched.
local function installRemoteHook()
	if remoteHookInstalled then
		return true
	end
	if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then
		return false
	end
	local shootRemote = getMainEvent()
	if not shootRemote then
		return false
	end
	local oldNamecall = nil
	local ok = pcall(function()
		oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local method = getnamecallmethod()
			if method ~= "FireServer" or self ~= shootRemote then
				return oldNamecall(self, ...)
			end
			local argumentCount = select("#", ...)
			if argumentCount ~= 12 or select(1, ...) ~= "ShootGun" then
				return oldNamecall(self, ...)
			end
			local handledByGunHooks = os.clock() - (State.lastShotHookAt or 0) < 0.25
			local part, prediction, source, wallbang = getCachedShootTarget()
			if not part then
				return oldNamecall(self, ...)
			end
			if handledByGunHooks and not wallbang then
				return oldNamecall(self, ...)
			end
			if not wallbang then
				local visible = false
				if source == "aimbot" then
					visible = State.aimbotTargetVisible == true
				elseif source == "silent" then
					visible = State.silentTargetVisible == true
				elseif source == "manipulation" then
					visible = State.manipTargetVisible == true
				end
				if not visible then
					return oldNamecall(self, ...)
				end
			end

			local args = table.pack(...)
			local position = predictedPosition(part, prediction)
			local origin = args[3]
			if typeof(origin) ~= "Vector3" then
				origin = State.cameraPosition or position
			end
			local direction = position - origin
			local distance = direction.Magnitude
			if distance < 0.001 then
				return oldNamecall(self, ...)
			end
			local unit = direction / distance
			local range = tonumber(args[8]) or 250

			if wallbang then
				-- Manipulation: move the client-supplied bullet origin next to the
				-- target so the server's own trace starts past any walls.
				local forgedOrigin = State.manipOrigin
				if typeof(forgedOrigin) ~= "Vector3" or (forgedOrigin - position).Magnitude > 24 then
					forgedOrigin = position + Vector3.new(0, 6, 0)
				end
				local forgedDirection = position - forgedOrigin
				local forgedDistance = forgedDirection.Magnitude
				local forgedUnit = forgedDistance > 0.001 and (forgedDirection / forgedDistance) or unit
				args[3] = forgedOrigin
				args[5] = position
				args[6] = part
				args[7] = Vector3.new(0, 1, 0)
				args[8] = range
				args[10] = forgedOrigin + forgedUnit * range
			else
				args[5] = position
				args[6] = part
				args[7] = Vector3.new(0, 1, 0)
				args[8] = range
				args[10] = origin + unit * range
			end

			local camera = workspace.CurrentCamera
			local cameraPosition = camera and camera.CFrame.Position or origin
			local viewDirection = position - cameraPosition
			if viewDirection.Magnitude > 0.001 then
				viewDirection = viewDirection.Unit
			else
				viewDirection = unit
			end
			if type(args[12]) == "table" then
				args[12][1] = cameraPosition
				args[12][2] = cameraPosition
				args[12][3] = viewDirection
				args[12][4] = position
			end
			State.lastShotHookAt = os.clock()
			return oldNamecall(self, table.unpack(args, 1, argumentCount))
		end))
	end)
	if ok and typeof(oldNamecall) == "function" then
		remoteHookInstalled = true
		onCleanup(function()
			pcall(function()
				if typeof(hookmetamethod) == "function" then
					hookmetamethod(game, "__namecall", oldNamecall)
				end
			end)
		end)
		return true
	end
	return false
end

local shootHookInstalled = false

local function installShootHook()
	if shootHookInstalled then
		return true
	end
	if not Aurorat.running then
		return false
	end
	local modules = replicatedStorage:FindFirstChild("Modules")
	local gunHandlerModule = modules and modules:FindFirstChild("GunHandler")
	if not gunHandlerModule then
		gunHandlerModule = replicatedStorage:FindFirstChild("GunHandler")
	end
	if not gunHandlerModule then
		gunHandlerModule = replicatedStorage:FindFirstChild("WeaponHandler")
	end
	if not gunHandlerModule then
		gunHandlerModule = replicatedStorage:FindFirstChild("ShootHandler")
	end
	if not gunHandlerModule then
		return false
	end
	local ok, handler = pcall(function()
		return require(gunHandlerModule)
	end)
	if not ok or type(handler) ~= "table" or type(handler.Shoot) ~= "function" then
		return false
	end

	local installed = {}
	local function hookHandlerFunction(name, factory)
		local original = handler[name]
		if type(original) ~= "function" then
			return false
		end
		local wrapper = newcclosure(factory(original))
		handler[name] = wrapper
		installed[name] = { original = original, wrapper = wrapper }
		return true
	end

	-- Aim direction used by GunClient to compute the remote aim point.
	hookHandlerFunction("GetAim", function(originalGetAim)
		return function(...)
			local packed = table.pack(...)
			local originalDirection, originalDistance
			pcall(function()
				originalDirection, originalDistance = originalGetAim(table.unpack(packed, 1, packed.n))
			end)
			local origin = ...
			local part, prediction = getActiveShootTarget()
			if part and typeof(origin) == "Vector3" then
				local position = predictedPosition(part, prediction)
				local direction = position - origin
				local distance = direction.Magnitude
				if distance > 0.001 then
					State.lastShotHookAt = os.clock()
					return direction / distance, distance
				end
			end
			return originalDirection, originalDistance
		end
	end)

	-- Trace produces the exact hit position / hit part / normal sent to the server.
	hookHandlerFunction("Trace", function(originalTrace)
		return function(params)
			if params and params.Shooter and params.Shooter ~= localPlayer.Character then
				return originalTrace(params)
			end
			local hit = false
			local hitPosition, hitPart, hitNormal
			pcall(function()
				local part, prediction, _, wallbang = getActiveShootTarget()
				if not part then
					return
				end
				if wallbang or isVisible(part, part.Parent) then
					hitPosition = predictedPosition(part, prediction)
					hitPart = part
					hitNormal = Vector3.new(0, 1, 0)
					hit = true
					State.lastShotHookAt = os.clock()
					if wallbang then
						State.manipOrigin = findManipulationOrigin(part, hitPosition)
					end
				end
			end)
			if hit then
				return hitPosition, hitPart, hitNormal
			end
			return originalTrace(params)
		end
	end)

	-- ViewData stays consistent with the redirected aim so the server sees a normal shot.
	hookHandlerFunction("ViewData", function(originalViewData)
		return function(...)
			local part, prediction = getActiveShootTarget()
			if part then
				local camera = workspace.CurrentCamera
				if camera then
					local cameraPosition = camera.CFrame.Position
					local targetPosition = predictedPosition(part, prediction)
					local direction = targetPosition - cameraPosition
					local distance = direction.Magnitude
					local unit = distance > 0.001 and (direction / distance) or camera.CFrame.LookVector
					State.lastShotHookAt = os.clock()
					return { cameraPosition, cameraPosition, unit, targetPosition }
				end
			end
			return originalViewData(...)
		end
	end)

	-- Local bullet beam / sound / effects follow the same redirected hit.
	hookHandlerFunction("Shoot", function(originalShoot)
		return function(params)
			if type(params) ~= "table" or (params.Shooter ~= nil and params.Shooter ~= localPlayer.Character) then
				return originalShoot(params)
			end
			pcall(function()
				redirectShoot(params)
			end)
			return originalShoot(params)
		end
	end)

	if not installed.Shoot then
		for name, info in pairs(installed) do
			handler[name] = info.original
		end
		return false
	end

	shootHookInstalled = true
	onCleanup(function()
		for name, info in pairs(installed) do
			if handler[name] == info.wrapper then
				handler[name] = info.original
			end
		end
	end)
	return true
end

-----------------------------------------------------------------------------------------------
-- Ragebot helpers
-----------------------------------------------------------------------------------------------

local desync = {
	targetCF = nil,
	realCF = nil,
	hrp = nil,
	enabled = true,
}

local function initDesync()
	local oldIndex = nil
	pcall(function()
		if typeof(hookmetamethod) ~= "function" then
			return
		end
		local newcclosureFn = newcclosure or function(fn) return fn end
		local original = hookmetamethod(game, "__index", newcclosureFn(function(self, key)
			if not checkcaller() and key == "CFrame" and desync.enabled and desync.hrp and self == desync.hrp and desync.realCF then
				return desync.realCF
			end
			if oldIndex then
				return oldIndex(self, key)
			end
			return nil
		end))
		oldIndex = original
		onCleanup(function()
			if oldIndex then
				pcall(function()
					if typeof(hookmetamethod) == "function" then
						hookmetamethod(game, "__index", oldIndex)
					end
				end)
			end
		end)
	end)

	connect(runService.Heartbeat, function()
		if not Aurorat.running or not desync.enabled then
			return
		end
		local character = localPlayer.Character
		if not character then
			desync.hrp = nil
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local hrp = humanoid and humanoid.RootPart or character:FindFirstChild("HumanoidRootPart")
		if not hrp then
			desync.hrp = nil
			desync.realCF = nil
			return
		end
		desync.hrp = hrp
		if desync.targetCF == nil then
			desync.realCF = nil
			return
		end
		local realCF = hrp.CFrame
		desync.realCF = realCF
		hrp.CFrame = desync.targetCF
		runService.RenderStepped:Wait()
		if hrp and hrp.Parent then
			hrp.CFrame = realCF
		end
	end)
end

function desync.move(cfOrPosition)
	local valueType = typeof(cfOrPosition)
	if valueType == "CFrame" then
		desync.targetCF = cfOrPosition
	elseif valueType == "Vector3" then
		desync.targetCF = CFrame.new(cfOrPosition)
	else
		return nil
	end
	return desync.targetCF
end

function desync.sync()
	desync.targetCF = nil
	return desync.hrp and desync.hrp.CFrame
end

local function getPrimaryPart(character)
	if not character then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild("Torso")
		or character:FindFirstChild("UpperTorso")
end

local function resetCamera()
	if not State.ragebotViewing then
		return
	end
	State.ragebotViewing = false
	pcall(function()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		camera.CameraType = Enum.CameraType.Custom
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			camera.CameraSubject = humanoid
		end
	end)
end

local function IsToolEquipped(toolName, character)
	return character ~= nil and toolName ~= nil and character:FindFirstChild(toolName) ~= nil
end

local function getCurrentArmorValue()
	local character = localPlayer.Character
	local bodyEffects = character and character:FindFirstChild("BodyEffects")
	if bodyEffects then
		local armor = bodyEffects:FindFirstChild("Armor")
		if armor and (armor:IsA("IntValue") or armor:IsA("NumberValue")) then
			local value = tonumber(armor.Value)
			if value then
				return value
			end
		end
	end
	local dataFolder = localPlayer:FindFirstChild("DataFolder")
	if dataFolder then
		local infoFolder = dataFolder:FindFirstChild("Information")
		if infoFolder then
			local armorSave = infoFolder:FindFirstChild("ArmorSave")
			if armorSave then
				local value = tonumber(armorSave.Value)
				if value then
					return value
				end
			end
		end
	end
	return nil
end

local SELECTED_ARMOR_PATH = "[Full Armor] - $3639"

local function getArmorNameFromPath(path)
	return path:match("^%[.-%]") or path
end

local function alreadyOwnsArmor()
	local armorName = getArmorNameFromPath(SELECTED_ARMOR_PATH)
	local backpack = localPlayer:FindFirstChild("Backpack")
	local character = localPlayer.Character
	return (backpack and backpack:FindFirstChild(armorName) ~= nil)
		or (character and character:FindFirstChild(armorName) ~= nil)
end

local function unequipAllTools()
	local character = localPlayer.Character
	local backpack = localPlayer:FindFirstChild("Backpack")
	if not character or not backpack then
		return
	end
	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") then
			tool.Parent = backpack
		end
	end
end

local function findShop()
	local ignored = workspaceService:FindFirstChild("Ignored")
	local shop = ignored and ignored:FindFirstChild("Shop")
	if shop then
		return shop
	end
	for _, object in ipairs(workspaceService:GetDescendants()) do
		if object:IsA("Model") and object:FindFirstChildOfClass("ClickDetector") and object.Name:lower():find("shop") then
			return object
		end
	end
	return nil
end

local function findArmorModel(shop)
	if not shop then
		return nil, nil
	end
	local exact = shop:FindFirstChild(SELECTED_ARMOR_PATH)
	if exact then
		local clickDetector = exact:FindFirstChildOfClass("ClickDetector")
		if clickDetector then
			return exact, clickDetector
		end
	end
	local baseName = getArmorNameFromPath(SELECTED_ARMOR_PATH)
	for _, child in ipairs(shop:GetChildren()) do
		if child:IsA("Model") and baseName and child.Name:find(baseName, 1, true) then
			local clickDetector = child:FindFirstChildOfClass("ClickDetector")
			if clickDetector then
				return child, clickDetector
			end
		end
	end
	return nil, nil
end

local function getModelPart(model)
	local head = model:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head
	end
	local primary = model.PrimaryPart
	if primary and primary:IsA("BasePart") then
		return primary
	end
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

local function buyArmor()
	local shop = findShop()
	if not shop then
		return false
	end
	local armorModel, clickDetector = findArmorModel(shop)
	if not armorModel or not clickDetector then
		return false
	end
	local part = getModelPart(armorModel)
	if not part then
		return false
	end
	local targetPosition = part.Position + Vector3.new(0, -5, 0)
	pcall(function()
		desync.move(CFrame.new(targetPosition))
	end)
	runService.Heartbeat:Wait()
	local startArmor = getCurrentArmorValue()
	local success = false
	for _ = 1, 20 do
		if alreadyOwnsArmor() then
			success = true
			break
		end
		if startArmor then
			local currentArmor = getCurrentArmorValue()
			if currentArmor and currentArmor > startArmor then
				success = true
				break
			end
		end
		unequipAllTools()
		if typeof(fireclickdetector) == "function" then
			pcall(function()
				fireclickdetector(clickDetector)
			end)
		elseif typeof(clickDetector) == "userdata" and typeof(clickDetector.Fire) == "function" then
			pcall(function()
				clickDetector:Fire()
			end)
		end
		task.wait(0.2)
	end
	desync.sync()
	return success
end

local function setStatus(text)
	State.ragebotStatus = tostring(text)
	if statusLabel then
		statusLabel.Text = State.ragebotStatus
		statusLabel.TextColor3 = State.ragebotColor
	end
end

local function doStrafe(target)
	local targetRoot = getPrimaryPart(target and target.Character)
	if not targetRoot then
		desync.sync()
		return
	end
	local maxDistance = math.floor(tonumber(State.randomDistance) or 0)
	if maxDistance < 0 then
		maxDistance = 0
	end
	local function offsetComponent()
		if maxDistance <= 0 then
			return 0
		end
		return math.random(-maxDistance, maxDistance)
	end
	local desiredPosition = targetRoot.Position + Vector3.new(offsetComponent(), offsetComponent(), offsetComponent())
	local finalCF
	if State.ragebotRandomRotation then
		finalCF = CFrame.new(desiredPosition) * CFrame.Angles(
			math.rad(math.random(0, 360)),
			math.rad(math.random(0, 360)),
			math.rad(math.random(0, 360))
		)
	else
		finalCF = CFrame.new(desiredPosition)
	end
	desync.move(finalCF)
end

local lastReloadAttempt = 0

local function doReload(tool)
	if not tool then
		return
	end
	local now = os.clock()
	if now - lastReloadAttempt < 0.5 then
		return
	end
	lastReloadAttempt = now
	local mainEvent = getMainEvent()
	if mainEvent then
		pcall(function()
			tool:SetAttribute("ReloadRequested", now)
			mainEvent:FireServer("Reload", tool)
		end)
	end
end

local function doShoot(tool)
	if not tool then
		return
	end
	pcall(function()
		tool:Activate()
	end)
end

local function setViewOn(target)
	if State.ragebotView and target and target.Character then
		local head = target.Character:FindFirstChild("Head")
		local camera = workspace.CurrentCamera
		if head and camera then
			pcall(function()
				camera.CameraType = Enum.CameraType.Custom
				camera.CameraSubject = head
			end)
			State.ragebotViewing = true
			return
		end
	end
	if State.ragebotViewing then
		resetCamera()
	end
end

local function doVoidMove()
	desync.move(CFrame.new(
		math.random(-214748300, 214748300),
		math.random(-214748300, 214748300),
		math.random(-214748300, 214748300)
	))
end

local function doVoid(reason, tool, outOfAmmo)
	State.activeShootTarget = nil
	State.ragebotTargetPart = nil
	resetCamera()
	setStatus("voiding (" .. reason .. ")")
	doVoidMove()
	if outOfAmmo then
		doReload(tool)
	end
end

local function equipOnlyGun(gunName, character)
	if type(gunName) ~= "string" or gunName == "" or not character then
		return nil
	end
	local backpack = localPlayer:FindFirstChild("Backpack")
	local tool = character:FindFirstChild(gunName)
	if tool and tool:IsA("Tool") then
		for _, other in ipairs(character:GetChildren()) do
			if other:IsA("Tool") and other ~= tool then
				pcall(function()
					other.Parent = backpack
				end)
			end
		end
	else
		tool = backpack and backpack:FindFirstChild(gunName)
		if tool and tool:IsA("Tool") then
			for _, other in ipairs(character:GetChildren()) do
				if other:IsA("Tool") then
					pcall(function()
						other.Parent = backpack
					end)
				end
			end
			pcall(function()
				tool.Parent = character
			end)
		end
	end
	local equipped = character:FindFirstChild(gunName)
	if equipped and equipped:IsA("Tool") then
		return equipped
	end
	return nil
end

local function getAvailableGuns()
	local seen = {}
	local list = {}
	local function add(name)
		if type(name) == "string" and name ~= "" and not seen[name] then
			seen[name] = true
			list[#list + 1] = name
		end
	end
	for _, gunName in ipairs(DEFAULT_GUNS) do
		add(gunName)
	end
	local function scan(container)
		if not container then
			return
		end
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("Tool") then
				if child:FindFirstChild("GunScript")
					or child:FindFirstChild("GunClient")
					or child:FindFirstChild("GunClientShotgun") then
					add(child.Name)
				end
			end
		end
	end
	scan(localPlayer:FindFirstChild("Backpack"))
	scan(localPlayer.Character)
	table.sort(list)
	return list
end

local function getPlayerNames()
	local names = {}
	for _, player in ipairs(playersService:GetPlayers()) do
		if player ~= localPlayer then
			names[#names + 1] = player.Name
		end
	end
	table.sort(names)
	return names
end

local function multiToArray(value, options, default)
	local result = {}
	local seen = {}
	if type(value) == "table" then
		for _, option in ipairs(options) do
			local selected = value[option]
			if selected == nil then
				for _, item in ipairs(value) do
					if item == option then
						selected = true
						break
					end
				end
			end
			if selected then
				seen[option] = true
				result[#result + 1] = option
			end
		end
	end
	if #result == 0 and default then
		for _, option in ipairs(default) do
			if not seen[option] then
				result[#result + 1] = option
			end
		end
	end
	return result
end

-----------------------------------------------------------------------------------------------
-- FOV visuals
-----------------------------------------------------------------------------------------------

local function createFovVisual(name)
	local gui = makeGui(name)

	local function makeCircleFrame(zIndex)
		local frame = Instance.new("Frame")
		frame.Name = "Circle"
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.ZIndex = zIndex or 1
		frame.Visible = false
		frame.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = frame
		return frame
	end

	local main = makeCircleFrame(2)
	main.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	local mainStroke = Instance.new("UIStroke")
	mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	mainStroke.Thickness = 2
	mainStroke.Color = Color3.fromRGB(255, 255, 255)
	mainStroke.Parent = main
	local gradient = Instance.new("UIGradient")
	gradient.Parent = main

	local inner = makeCircleFrame(3)
	local innerStroke = Instance.new("UIStroke")
	innerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	innerStroke.Thickness = 2
	innerStroke.Color = Color3.fromRGB(0, 0, 0)
	innerStroke.Parent = inner

	local outer = makeCircleFrame(1)
	local outerStroke = Instance.new("UIStroke")
	outerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outerStroke.Thickness = 2
	outerStroke.Color = Color3.fromRGB(0, 0, 0)
	outerStroke.Parent = outer

	return {
		gui = gui,
		main = main,
		mainStroke = mainStroke,
		gradient = gradient,
		inner = inner,
		innerStroke = innerStroke,
		outer = outer,
		outerStroke = outerStroke,
		spinAngle = 0,
	}
end

local function updateFovVisual(visual, config, visible, dt)
	if not visual then
		return
	end
	if not visible or not config then
		visual.main.Visible = false
		visual.inner.Visible = false
		visual.outer.Visible = false
		return
	end
	local camera = workspace.CurrentCamera
	if not camera then
		visual.main.Visible = false
		visual.inner.Visible = false
		visual.outer.Visible = false
		return
	end
	local viewport = camera.ViewportSize
	local position = config.placement == "center"
		and Vector2.new(viewport.X / 2, viewport.Y / 2)
		or userInputService:GetMouseLocation()
	local radius = math.max(tonumber(config.radius) or 0, 1)

	visual.main.Visible = true
	visual.main.Position = UDim2.fromOffset(position.X, position.Y)
	visual.main.Size = UDim2.fromOffset(radius * 2, radius * 2)
	visual.main.BackgroundColor3 = config.fillColor or Color3.fromRGB(255, 255, 255)
	visual.main.BackgroundTransparency = config.fill and math.clamp(tonumber(config.fillTransparency) or 0.85, 0, 1) or 1
	visual.mainStroke.Color = config.circleColor or Color3.fromRGB(255, 255, 255)
	visual.mainStroke.Thickness = math.max(tonumber(config.thickness) or 1, 1)
	visual.mainStroke.Transparency = 0

	if config.fill then
		if config.gradient then
			visual.gradient.Enabled = true
			visual.gradient.Color = colorSequence(
				config.gradientStart or Color3.fromRGB(255, 60, 60),
				config.gradientEnd or Color3.fromRGB(60, 160, 255)
			)
			if config.spin then
				local direction = config.spinDirection == "CounterClockwise" and -1 or 1
				local speed = tonumber(config.spinSpeed) or 90
				visual.spinAngle = (visual.spinAngle + (dt or 0) * speed * direction) % 360
				visual.gradient.Rotation = visual.spinAngle
			end
		else
			visual.gradient.Enabled = false
		end
	else
		visual.gradient.Enabled = false
	end

	local innerVisible = config.innerOutline == true
	visual.inner.Visible = innerVisible
	if innerVisible then
		local width = math.clamp(tonumber(config.innerWidth) or 1, 1, math.max(1, radius * 0.5))
		local innerRadius = math.max(radius - width, 1)
		visual.inner.Position = UDim2.fromOffset(position.X, position.Y)
		visual.inner.Size = UDim2.fromOffset(innerRadius * 2, innerRadius * 2)
		visual.innerStroke.Color = config.innerColor or Color3.fromRGB(0, 0, 0)
		visual.innerStroke.Thickness = width
	end

	local outerVisible = config.outerOutline == true
	visual.outer.Visible = outerVisible
	if outerVisible then
		local width = math.clamp(tonumber(config.outerWidth) or 1, 1, 32)
		local outerRadius = radius + width
		visual.outer.Position = UDim2.fromOffset(position.X, position.Y)
		visual.outer.Size = UDim2.fromOffset(outerRadius * 2, outerRadius * 2)
		visual.outerStroke.Color = config.outerColor or Color3.fromRGB(0, 0, 0)
		visual.outerStroke.Thickness = width
	end
end

local silentFovVisual = createFovVisual("AuroratSilentFOV")
local aimbotFovVisual = createFovVisual("AuroratAimbotFOV")

local function getSilentFovConfig()
	return {
		placement = State.silentFovPlacement,
		radius = State.silentFov,
		fill = State.silentFovFill,
		fillColor = State.silentFovColor,
		fillTransparency = State.silentFovFillTransparency,
		gradient = State.silentFovGradient,
		gradientStart = State.silentFovGradientStart,
		gradientEnd = State.silentFovGradientEnd,
		spin = State.silentFovSpin,
		spinSpeed = State.silentFovSpinSpeed,
		spinDirection = State.silentFovSpinDirection,
		thickness = State.silentFovThickness,
		circleColor = State.silentFovCircleColor,
		innerOutline = State.silentFovInnerOutline,
		innerWidth = State.silentFovInnerWidth,
		innerColor = State.silentFovInnerColor,
		outerOutline = State.silentFovOuterOutline,
		outerWidth = State.silentFovOuterWidth,
		outerColor = State.silentFovOuterColor,
	}
end

local function getAimbotFovConfig()
	return {
		placement = State.aimbotFovPlacement,
		radius = State.aimbotFov,
		fill = false,
		thickness = 2,
		circleColor = State.aimbotFovColor,
		innerOutline = false,
		outerOutline = State.aimbotFovOutline,
		outerWidth = State.aimbotFovOutlineWidth,
		outerColor = State.aimbotFovOutlineColor,
	}
end

-----------------------------------------------------------------------------------------------
-- Highlight / tracer visuals
-----------------------------------------------------------------------------------------------

local function clearHighlight()
	if State.currentHighlight then
		pcall(function()
			State.currentHighlight:Destroy()
		end)
		State.currentHighlight = nil
	end
	State.currentHighlightCharacter = nil
end

local function updateHighlight(character)
	if not State.highlightEnabled or not character or not character.Parent then
		clearHighlight()
		return
	end
	if State.currentHighlightCharacter ~= character then
		clearHighlight()
		local highlight = Instance.new("Highlight")
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.FillTransparency = 0.5
		highlight.OutlineTransparency = 0.7
		highlight.Parent = character
		State.currentHighlight = highlight
		State.currentHighlightCharacter = character
	end
	if State.currentHighlight then
		State.currentHighlight.FillColor = State.highlightColor
		State.currentHighlight.OutlineColor = State.highlightColor
		State.currentHighlight.Enabled = true
	end
end

local function updateVisuals(dt)
	if not Aurorat.running then
		return
	end

	local activePart, activePlayer = nil, nil
	local ragebotPart, ragebotPlayer = getRagebotTargetPart()
	if ragebotPart then
		activePart, activePlayer = ragebotPart, ragebotPlayer
	else
		local aimPart = State.aimbotTargetPart
		if isAimbotActive() and aimPart and aimPart.Parent then
			activePart = aimPart
			activePlayer = playersService:GetPlayerFromCharacter(aimPart.Parent)
		elseif State.silentAim then
			local silentPart, silentPlayer = getSilentTarget()
			if silentPart then
				activePart, activePlayer = silentPart, silentPlayer
			end
		elseif State.manipulation and State.manipTargetPart and State.manipTargetPart.Parent then
			activePart = State.manipTargetPart
			activePlayer = playersService:GetPlayerFromCharacter(activePart.Parent)
		end
	end
	local activeCharacter = activePlayer and activePlayer.Character or (activePart and activePart.Parent) or nil

	updateHighlight(activeCharacter)

	if State.tracerEnabled and tracerOutline and tracerFill and activePart then
		local camera = workspace.CurrentCamera
		if camera then
			local screenPos, onScreen = camera:WorldToViewportPoint(activePart.Position)
			if onScreen then
				local from = userInputService:GetMouseLocation()
				local to = Vector2.new(screenPos.X, screenPos.Y)
				tracerOutline.From = from
				tracerOutline.To = to
				tracerFill.From = from
				tracerFill.To = to
				tracerOutline.Thickness = math.max(math.floor(State.tracerThickness) + 1, 2)
				tracerOutline.Color = Color3.new(0, 0, 0)
				tracerOutline.Visible = true
				tracerFill.Thickness = math.max(tonumber(State.tracerThickness) or 1, 1)
				tracerFill.Color = State.tracerColor
				tracerFill.Visible = true
			else
				tracerOutline.Visible = false
				tracerFill.Visible = false
			end
		else
			tracerOutline.Visible = false
			tracerFill.Visible = false
		end
	elseif tracerOutline and tracerFill then
		tracerOutline.Visible = false
		tracerFill.Visible = false
	end

	updateFovVisual(
		silentFovVisual,
		getSilentFovConfig(),
		State.silentAim and State.silentUseFov,
		dt
	)
	updateFovVisual(
		aimbotFovVisual,
		getAimbotFovConfig(),
		isAimbotActive() and State.aimbotUseFov,
		dt
	)
end

-----------------------------------------------------------------------------------------------
-- Combat update loop (aimbot camera + visuals)
-----------------------------------------------------------------------------------------------

local function updateAimbot(dt)
	local currentCamera = workspace.CurrentCamera
	State.cameraPosition = currentCamera and currentCamera.CFrame.Position or nil
	if State.silentAim or State.manipulation then
		local part = findSilentTarget()
		local visible = part ~= nil and isVisible(part, part.Parent)
		if State.silentAim then
			State.silentTargetPart = part
			State.silentTargetVisible = visible
		else
			State.silentTargetPart = nil
			State.silentTargetVisible = false
		end
		if State.manipulation then
			State.manipTargetPart = part
			State.manipTargetVisible = visible
		else
			State.manipTargetPart = nil
			State.manipTargetVisible = false
		end
	else
		State.silentTargetPart = nil
		State.silentTargetVisible = false
		State.manipTargetPart = nil
		State.manipTargetVisible = false
	end
	if isAimbotActive() then
		local part = getAimbotTarget()
		State.aimbotTargetPart = part
		State.aimbotTargetVisible = part ~= nil and isVisible(part, part.Parent)
		if part then
			State.aimbotTargetChar = part.Parent
			local camera = workspace.CurrentCamera
			if camera then
				local targetPosition = predictedPosition(part, State.aimbotPrediction)
				local targetCFrame = CFrame.new(camera.CFrame.Position, targetPosition)
				local smoothness = math.clamp(tonumber(State.aimbotSmoothness) or 0, 0, 1)
				camera.CFrame = camera.CFrame:Lerp(targetCFrame, smoothness)
			end
		else
			State.aimbotTargetChar = nil
		end
	else
		State.aimbotTargetPart = nil
		State.aimbotTargetVisible = false
		State.aimbotTargetChar = nil
	end
	updateVisuals(dt)
end

-----------------------------------------------------------------------------------------------
-- Ragebot heartbeat loop
-----------------------------------------------------------------------------------------------

local function runRagebotStep()
	if statusLabel then
		statusLabel.Visible = State.ragebot == true
		if State.ragebot then
			statusLabel.Text = State.ragebotStatus or "Idle"
			statusLabel.TextColor3 = State.ragebotColor
		end
	end

	if not State.ragebot then
		if State.ragebotViewing then
			resetCamera()
		end
		State.activeShootTarget = nil
		State.ragebotTargetPart = nil
		if desync.targetCF then
			desync.sync()
		end
		return
	end

	if State.buyingArmor then
		setStatus("buying armor...")
		return
	end

	if State.autoBuyArmor then
		local currentArmor = getCurrentArmorValue()
		if (currentArmor == nil or currentArmor < 199) and not alreadyOwnsArmor() then
			State.buyingArmor = true
			setStatus("buying armor...")
			unequipAllTools()
			local bought = buyArmor()
			State.buyingArmor = false
			if bought then
				return
			end
		end
	end

	local myCharacter = localPlayer.Character
	if not myCharacter then
		return
	end

	local selectedGun = State.selectedGun
	if type(selectedGun) ~= "string" or selectedGun == "" then
		selectedGun = nil
	end

	local currentTool = nil
	local outOfAmmo = false
	if selectedGun then
		local equippedTool = equipOnlyGun(selectedGun, myCharacter)
		if equippedTool then
			currentTool = equippedTool
			local ammo = equippedTool:FindFirstChild("Ammo")
			if ammo then
				local ammoValue = tonumber(ammo.Value)
				if ammoValue and ammoValue <= 0 then
					outOfAmmo = true
				end
			end
		end
	end

	local shootTarget, stompTarget, sdeathTarget = nil, nil, nil
	for _, name in ipairs(State.selectedTargets) do
		local player = playersService:FindFirstChild(tostring(name))
		if player and player ~= localPlayer and player.Character then
			if isRagebotTargetValid(player) then
				if not shootTarget then
					shootTarget = player
				end
			elseif isKO(player) and not isActuallyDead(player) then
				if not stompTarget then
					stompTarget = player
				end
			elseif isActuallyDead(player) then
				if not sdeathTarget then
					sdeathTarget = player
				end
			end
		end
	end

	local selectedCount = #State.selectedTargets
	local stompEnabled = State.ragebotStomp == true

	if State.noStrafe then
		if shootTarget and not outOfAmmo then
			desync.sync()
			State.activeShootTarget = shootTarget.Name
			State.ragebotTargetPart = findRagebotPart(shootTarget)
			setViewOn(shootTarget)
			setStatus("killing: " .. shootTarget.Name .. " (no strafe)")
			doShoot(currentTool)
		elseif stompEnabled and stompTarget then
			State.activeShootTarget = nil
			State.ragebotTargetPart = nil
			setViewOn(stompTarget)
			setStatus("stomping: " .. stompTarget.Name .. " (no strafe)")
			local mainEvent = getMainEvent()
			if mainEvent then
				pcall(function()
					mainEvent:FireServer("Stomp")
				end)
			end
			local torso = stompTarget.Character:FindFirstChild("LowerTorso") or stompTarget.Character:FindFirstChild("Torso")
			if torso then
				desync.move(torso.Position + Vector3.new(0, tonumber(State.stompHeight) or 3, 0))
			end
		else
			local reason
			if selectedCount == 0 then
				reason = "no target"
			elseif outOfAmmo then
				reason = "no ammo"
			elseif stompTarget then
				reason = "target ko"
			else
				reason = "all invalid"
			end
			doVoid(reason, currentTool, outOfAmmo)
		end
		return
	end

	if stompEnabled then
		if stompTarget then
			local statusMessage = "stomping: " .. stompTarget.Name
			if shootTarget then
				statusMessage = statusMessage .. " | shooting: " .. shootTarget.Name
			end
			setStatus(statusMessage)
			setViewOn(stompTarget)
			local mainEvent = getMainEvent()
			if State.weldStomp then
				local targetCharacter = stompTarget.Character
				if targetCharacter then
					local myRoot = myCharacter:FindFirstChild("HumanoidRootPart")
					local attachPart = targetCharacter:FindFirstChild("LowerTorso") or targetCharacter:FindFirstChild("Torso")
					if myRoot and attachPart then
						pcall(function()
							if typeof(sethiddenproperty) == "function" then
								sethiddenproperty(myRoot, "PhysicsRepRootPart", attachPart)
							end
							desync.move(attachPart.CFrame)
						end)
						if mainEvent then
							pcall(function()
								mainEvent:FireServer("Stomp")
							end)
						end
					end
				end
			else
				if mainEvent then
					pcall(function()
						mainEvent:FireServer("Stomp")
					end)
				end
				local torso = stompTarget.Character:FindFirstChild("LowerTorso") or stompTarget.Character:FindFirstChild("Torso")
				if torso then
					desync.move(torso.Position + Vector3.new(0, tonumber(State.stompHeight) or 3, 0))
				end
			end
			if shootTarget and not outOfAmmo then
				State.activeShootTarget = shootTarget.Name
				State.ragebotTargetPart = findRagebotPart(shootTarget)
				doShoot(currentTool)
			else
				State.activeShootTarget = nil
				State.ragebotTargetPart = nil
			end
		elseif shootTarget and not outOfAmmo then
			setStatus("killing: " .. shootTarget.Name)
			State.activeShootTarget = shootTarget.Name
			State.ragebotTargetPart = findRagebotPart(shootTarget)
			setViewOn(shootTarget)
			doStrafe(shootTarget)
			doShoot(currentTool)
		elseif sdeathTarget then
			doVoid("target stomped", currentTool, outOfAmmo)
		else
			local reason
			if selectedCount == 0 then
				reason = "no target"
			elseif outOfAmmo then
				reason = "no ammo"
			elseif stompTarget then
				reason = "target ko"
			else
				reason = "all invalid"
			end
			doVoid(reason, currentTool, outOfAmmo)
		end
	else
		if shootTarget and not outOfAmmo then
			setStatus("killing: " .. shootTarget.Name)
			State.activeShootTarget = shootTarget.Name
			State.ragebotTargetPart = findRagebotPart(shootTarget)
			setViewOn(shootTarget)
			doStrafe(shootTarget)
			doShoot(currentTool)
		else
			local reason
			if selectedCount == 0 then
				reason = "no target"
			elseif outOfAmmo then
				reason = "no ammo"
			elseif stompTarget then
				reason = "target ko"
			else
				reason = "all invalid"
			end
			doVoid(reason, currentTool, outOfAmmo)
		end
	end
end

-----------------------------------------------------------------------------------------------
-- Interface
-----------------------------------------------------------------------------------------------

local function parseHitparts(value, defaultParts)
	local selected = {}
	if type(value) == "table" then
		for _, name in ipairs(PART_OPTIONS) do
			local enabled = value[name]
			if enabled == nil then
				for _, item in ipairs(value) do
					if item == name then
						enabled = true
						break
					end
				end
			end
			if enabled then
				selected[#selected + 1] = name
			end
		end
	end
	if #selected == 0 then
		selected = { defaultParts or "HumanoidRootPart" }
	end
	return selected
end

local function buildInterface()
	local window = Blossom.new({
		Title = "Aurorat",
		Script = "aurorat recode",
		Build = "Zee Hood",
		Theme = "Obsidian",
		MenuKey = Enum.KeyCode.RightShift,
	})
	Aurorat.window = window

	task.defer(function()
		task.wait()
		if Aurorat.running and window.Screen and window.Screen.Parent and not window.Visible then
			window:SetVisible(true)
		end
	end)

	local logoAsset = nil
	pcall(function()
		if typeof(isfile) == "function" and (isfile("aurorat recode/assets/logo.png") or isfile("logo.png")) then
			logoAsset = getcustomasset(isfile("aurorat recode/assets/logo.png") and "aurorat recode/assets/logo.png" or "logo.png")
		end
	end)

	local function applyLogo(header)
		if not header or not logoAsset then
			return
		end
		local mark = header:FindFirstChild("Icon") or header:FindFirstChild("Icon", true)
		if mark then
			mark.Visible = false
		end
		if header:FindFirstChild("AuroratLogo") then
			return
		end
		local image = Instance.new("ImageLabel")
		image.Name = "AuroratLogo"
		image.BackgroundTransparency = 1
		image.Image = logoAsset
		image.ImageTransparency = 0
		image.ScaleType = Enum.ScaleType.Fit
		if mark then
			image.Position = mark.Position
			image.Size = mark.Size
			image.ZIndex = 20
		else
			image.Position = UDim2.fromOffset(18, 15)
			image.Size = UDim2.fromOffset(20, 20)
			image.ZIndex = 20
		end
		image.Parent = header
	end

	applyLogo(window.Sidebar)
	if window.Watermark then
		applyLogo(window.Watermark)
	end

	-----------------------------------------------------------------------------------------------
	-- Combat
	-----------------------------------------------------------------------------------------------
	window:Category("Combat", "swords")

	local silentTab = window:Tab({ Name = "Silent Aim", Icon = "crosshair" })
	local silentMain = silentTab:Section({ Name = "Silent Aim", Icon = "crosshair", Side = 1 })
	local silentFov = silentTab:Section({ Name = "FOV Style", Icon = "eye", Side = 2 })

	local stickyToggle
	local silentToggle = silentMain:Toggle({
		Name = "Enabled",
		Default = State.silentAim,
		Callback = function(value)
			State.silentAim = value
			if not value then
				State.silentStickyPlayer = nil
				State.silentTargetPart = nil
			end
		end,
	})
	silentMain:Divider()
	stickyToggle = silentMain:Toggle({
		Name = "Sticky Aim",
		Default = State.silentSticky,
		Callback = function(value)
			State.silentSticky = value
			if not value then
				State.silentStickyPlayer = nil
			end
		end,
	})
	stickyBind = silentMain:Keybind({
		Name = "Sticky Aim Key",
		Default = nil,
		Mode = "Toggle",
		Callback = function()
			if stickyToggle then
				stickyToggle:Set(not stickyToggle.Value)
			end
		end,
	})
	silentMain:Dropdown({
		Name = "Hitparts",
		Options = PART_OPTIONS,
		Default = State.silentHitparts,
		Multi = true,
		Callback = function(value)
			State.silentHitparts = parseHitparts(value, "HumanoidRootPart")
		end,
	})
	silentMain:Toggle({
		Name = "Use FOV",
		Default = State.silentUseFov,
		Callback = function(value)
			State.silentUseFov = value
		end,
	})
	silentMain:Slider({
		Name = "FOV Size",
		Min = 10,
		Max = 1000,
		Default = State.silentFov,
		Callback = function(value)
			State.silentFov = value
		end,
	})
	silentMain:Dropdown({
		Name = "FOV Placement",
		Options = FOV_PLACEMENTS,
		Default = State.silentFovPlacement,
		Callback = function(value)
			State.silentFovPlacement = value
		end,
	})
	silentMain:Slider({
		Name = "Prediction",
		Min = 0,
		Max = 1,
		Default = State.silentPrediction,
		Decimals = 2,
		Callback = function(value)
			State.silentPrediction = value
		end,
	})
	silentMain:Toggle({
		Name = "Manipulation",
		Default = State.manipulation,
		Callback = function(value)
			State.manipulation = value
			if not value then
				State.manipTargetPart = nil
			end
		end,
	})
	silentMain:Label({ Name = "Redirects shots through walls to Silent Aim FOV/hitpart target." })

	silentFov:Label({ Name = "Fill" })
	silentFov:Toggle({
		Name = "Fill Enabled",
		Default = State.silentFovFill,
		Callback = function(value)
			State.silentFovFill = value
		end,
	})
	silentFov:Colorpicker({
		Name = "Fill Color",
		Default = State.silentFovColor,
		Callback = function(value)
			State.silentFovColor = value
		end,
	})
	silentFov:Slider({
		Name = "Fill Transparency",
		Min = 0,
		Max = 1,
		Default = State.silentFovFillTransparency,
		Decimals = 2,
		Callback = function(value)
			State.silentFovFillTransparency = value
		end,
	})
	silentFov:Toggle({
		Name = "Gradient Fill",
		Default = State.silentFovGradient,
		Callback = function(value)
			State.silentFovGradient = value
		end,
	})
	silentFov:Colorpicker({
		Name = "Gradient Start",
		Default = State.silentFovGradientStart,
		Callback = function(value)
			State.silentFovGradientStart = value
		end,
	})
	silentFov:Colorpicker({
		Name = "Gradient End",
		Default = State.silentFovGradientEnd,
		Callback = function(value)
			State.silentFovGradientEnd = value
		end,
	})
	silentFov:Toggle({
		Name = "Spin Fill",
		Default = State.silentFovSpin,
		Callback = function(value)
			State.silentFovSpin = value
		end,
	})
	silentFov:Slider({
		Name = "Spin Speed",
		Min = 10,
		Max = 360,
		Default = State.silentFovSpinSpeed,
		Callback = function(value)
			State.silentFovSpinSpeed = value
		end,
	})
	silentFov:Dropdown({
		Name = "Spin Direction",
		Options = FOV_SPIN_DIRECTIONS,
		Default = State.silentFovSpinDirection,
		Callback = function(value)
			State.silentFovSpinDirection = value
		end,
	})
	silentFov:Divider()
	silentFov:Slider({
		Name = "Circle Thickness",
		Min = 1,
		Max = 10,
		Default = State.silentFovThickness,
		Callback = function(value)
			State.silentFovThickness = value
		end,
	})
	silentFov:Colorpicker({
		Name = "Circle Color",
		Default = State.silentFovCircleColor,
		Callback = function(value)
			State.silentFovCircleColor = value
		end,
	})
	silentFov:Divider()
	silentFov:Toggle({
		Name = "Inner Outline",
		Default = State.silentFovInnerOutline,
		Callback = function(value)
			State.silentFovInnerOutline = value
		end,
	})
	silentFov:Slider({
		Name = "Inner Outline Width",
		Min = 1,
		Max = 10,
		Default = State.silentFovInnerWidth,
		Callback = function(value)
			State.silentFovInnerWidth = value
		end,
	})
	silentFov:Colorpicker({
		Name = "Inner Outline Color",
		Default = State.silentFovInnerColor,
		Callback = function(value)
			State.silentFovInnerColor = value
		end,
	})
	silentFov:Toggle({
		Name = "Outer Outline",
		Default = State.silentFovOuterOutline,
		Callback = function(value)
			State.silentFovOuterOutline = value
		end,
	})
	silentFov:Slider({
		Name = "Outer Outline Width",
		Min = 1,
		Max = 10,
		Default = State.silentFovOuterWidth,
		Callback = function(value)
			State.silentFovOuterWidth = value
		end,
	})
	silentFov:Colorpicker({
		Name = "Outer Outline Color",
		Default = State.silentFovOuterColor,
		Callback = function(value)
			State.silentFovOuterColor = value
		end,
	})

	-----------------------------------------------------------------------------------------------
	-- Aimbot
	-----------------------------------------------------------------------------------------------
	local aimbotTab = window:Tab({ Name = "Aimbot", Icon = "target" })
	local aimbotSection = aimbotTab:Section({ Name = "Aimbot", Icon = "target", Side = 1 })
	local aimbotFovSection = aimbotTab:Section({ Name = "Aimbot FOV", Icon = "eye", Side = 2 })

	aimbotSection:Toggle({
		Name = "Enabled",
		Default = State.aimbot,
		Callback = function(value)
			State.aimbot = value
			if not value then
				State.aimbotTargetPart = nil
				State.aimbotTargetChar = nil
			end
		end,
	})
	aimbotSection:Dropdown({
		Name = "Hitpart",
		Options = PART_OPTIONS,
		Default = State.aimbotHitpart,
		Callback = function(value)
			State.aimbotHitpart = value
		end,
	})
	aimbotSection:Slider({
		Name = "Smoothness",
		Min = 0,
		Max = 1,
		Default = State.aimbotSmoothness,
		Decimals = 2,
		Callback = function(value)
			State.aimbotSmoothness = value
		end,
	})
	aimbotSection:Slider({
		Name = "Prediction",
		Min = 0,
		Max = 1,
		Default = State.aimbotPrediction,
		Decimals = 2,
		Callback = function(value)
			State.aimbotPrediction = value
		end,
	})
	aimbotBind = aimbotSection:Keybind({
		Name = "Aim Key (Hold)",
		Default = nil,
		Mode = "Hold",
	})
	if aimbotBind then
		aimbotBind.OnPress = function()
			State.aimbotKeyDown = true
		end
		aimbotBind.OnRelease = function()
			State.aimbotKeyDown = false
		end
	end

	aimbotFovSection:Toggle({
		Name = "Use FOV",
		Default = State.aimbotUseFov,
		Callback = function(value)
			State.aimbotUseFov = value
		end,
	})
	aimbotFovSection:Slider({
		Name = "FOV Size",
		Min = 10,
		Max = 1000,
		Default = State.aimbotFov,
		Callback = function(value)
			State.aimbotFov = value
		end,
	})
	aimbotFovSection:Dropdown({
		Name = "FOV Placement",
		Options = FOV_PLACEMENTS,
		Default = State.aimbotFovPlacement,
		Callback = function(value)
			State.aimbotFovPlacement = value
		end,
	})
	aimbotFovSection:Colorpicker({
		Name = "Circle Color",
		Default = State.aimbotFovColor,
		Callback = function(value)
			State.aimbotFovColor = value
		end,
	})
	aimbotFovSection:Toggle({
		Name = "Outline",
		Default = State.aimbotFovOutline,
		Callback = function(value)
			State.aimbotFovOutline = value
		end,
	})
	aimbotFovSection:Slider({
		Name = "Outline Width",
		Min = 1,
		Max = 10,
		Default = State.aimbotFovOutlineWidth,
		Callback = function(value)
			State.aimbotFovOutlineWidth = value
		end,
	})
	aimbotFovSection:Colorpicker({
		Name = "Outline Color",
		Default = State.aimbotFovOutlineColor,
		Callback = function(value)
			State.aimbotFovOutlineColor = value
		end,
	})

	-----------------------------------------------------------------------------------------------
	-- Ragebot
	-----------------------------------------------------------------------------------------------
	local ragebotTab = window:Tab({ Name = "Ragebot", Icon = "skull" })
	local ragebotSection = ragebotTab:Section({ Name = "Ragebot", Icon = "skull", Side = 1 })
	local ragebotTargets = ragebotTab:Section({ Name = "Target Selection", Icon = "user", Side = 2 })

	local ragebotToggle
	ragebotToggle = ragebotSection:Toggle({
		Name = "Enabled",
		Default = State.ragebot,
		Color = State.ragebotColor,
		ColorCallback = function(value)
			State.ragebotColor = value
		end,
		Callback = function(value)
			State.ragebot = value
			if not value then
				State.activeShootTarget = nil
				State.ragebotTargetPart = nil
				State.buyingArmor = false
				desync.sync()
				if State.ragebotViewing then
					resetCamera()
				end
			end
		end,
	})
	ragebotBind = ragebotSection:Keybind({
		Name = "Ragebot Key",
		Default = nil,
		Mode = "Toggle",
		Callback = function()
			if ragebotToggle then
				ragebotToggle:Set(not ragebotToggle.Value)
			end
		end,
	})
	ui.gunDropdown = ragebotSection:Dropdown({
		Name = "Gun",
		Options = getAvailableGuns(),
		Default = State.selectedGun,
		Callback = function(value)
			if type(value) == "string" and value ~= "" then
				State.selectedGun = value
			end
		end,
	})
	ragebotSection:Dropdown({
		Name = "Settings",
		Options = RAGEBOT_SETTING_OPTIONS,
		Default = {},
		Multi = true,
		Callback = function(value)
			local list = multiToArray(value, RAGEBOT_SETTING_OPTIONS)
			State.ragebotView = false
			State.ragebotStomp = false
			State.ragebotRandomRotation = false
			for _, option in ipairs(list) do
				if option == "view" then
					State.ragebotView = true
				elseif option == "stomp" then
					State.ragebotStomp = true
				elseif option == "random rotation" then
					State.ragebotRandomRotation = true
				end
			end
			if not State.ragebotView and State.ragebotViewing then
				resetCamera()
			end
		end,
	})
	ragebotSection:Slider({
		Name = "Stomp Height",
		Min = 2,
		Max = 5,
		Default = State.stompHeight,
		Callback = function(value)
			State.stompHeight = value
		end,
	})
	ragebotSection:Toggle({
		Name = "Weld Stomp",
		Default = State.weldStomp,
		Callback = function(value)
			State.weldStomp = value
		end,
	})
	ragebotSection:Slider({
		Name = "Random Distance",
		Min = 0,
		Max = 30,
		Default = State.randomDistance,
		Callback = function(value)
			State.randomDistance = value
		end,
	})
	ragebotSection:Toggle({
		Name = "No Strafe",
		Default = State.noStrafe,
		Callback = function(value)
			State.noStrafe = value
		end,
	})
	ragebotSection:Toggle({
		Name = "Auto Buy Armor",
		Default = State.autoBuyArmor,
		Callback = function(value)
			State.autoBuyArmor = value
		end,
	})
	ragebotSection:Toggle({
		Name = "Manipulation",
		Default = State.ragebotManipulation,
		Callback = function(value)
			State.ragebotManipulation = value
		end,
	})

	ragebotTargets:Label({ Name = "Target Selection" })
	ui.targetDropdown = ragebotTargets:Dropdown({
		Name = "Select Target",
		Options = getPlayerNames(),
		Default = {},
		Multi = true,
		Callback = function(value)
			State.selectedTargets = multiToArray(value, getPlayerNames())
		end,
	})
	ragebotTargets:Textbox({
		Name = "Search Username/DisplayName",
		Placeholder = "enter part of a name...",
		Default = "",
		NoSave = true,
		Callback = function(value)
			local inputText = string.lower((value or ""):gsub("^%s*(.-)%s*$", "%1"))
			State.searchResultPlayer = nil
			if inputText == "" then
				if ui.resultLabel then
					ui.resultLabel:Set("result: none")
				end
				return
			end
			for _, player in ipairs(playersService:GetPlayers()) do
				if player ~= localPlayer then
					local nameLower = string.lower(player.Name or "")
					local displayLower = string.lower(player.DisplayName or "")
					if string.find(nameLower, inputText, 1, true) or string.find(displayLower, inputText, 1, true) then
						State.searchResultPlayer = player
						if ui.resultLabel then
							ui.resultLabel:Set("result: " .. player.DisplayName .. " (@" .. player.Name .. ")")
						end
						return
					end
				end
			end
			if ui.resultLabel then
				ui.resultLabel:Set("result: no match found")
			end
		end,
	})
	ui.resultLabel = ragebotTargets:Label({ Name = "result: none" })
	ragebotTargets:Button({
		Name = "Target",
		Callback = function()
			local player = State.searchResultPlayer
			if not player or player == localPlayer then
				if ui.resultLabel then
					ui.resultLabel:Set("result: no valid target selected")
				end
				return
			end
			local name = player.Name
			local exists = false
			for _, existing in ipairs(State.selectedTargets) do
				if existing == name then
					exists = true
					break
				end
			end
			if not exists then
				State.selectedTargets[#State.selectedTargets + 1] = name
			end
			if ui.targetDropdown then
				ui.targetDropdown:Set(State.selectedTargets, true)
			end
			if ui.resultLabel then
				ui.resultLabel:Set("result: targeted " .. name)
			end
		end,
	})
	ragebotTargets:Button({
		Name = "Clear Targets",
		Callback = function()
			State.selectedTargets = {}
			State.activeShootTarget = nil
			State.ragebotTargetPart = nil
			if ui.targetDropdown then
				ui.targetDropdown:Set({}, true)
			end
			if ui.resultLabel then
				ui.resultLabel:Set("result: none")
			end
		end,
	})

	-----------------------------------------------------------------------------------------------
	-- Visuals
	-----------------------------------------------------------------------------------------------
	window:Category("Visuals", "eye")

	local visualsTab = window:Tab({ Name = "Visuals", Icon = "eye" })
	local visualMain = visualsTab:Section({ Name = "Highlight & Tracer", Icon = "scan", Side = 1 })
	local visualChecks = visualsTab:Section({ Name = "Target Checks", Icon = "check", Side = 2 })

	visualMain:Toggle({
		Name = "Highlight",
		Default = State.highlightEnabled,
		Callback = function(value)
			State.highlightEnabled = value
			if not value then
				clearHighlight()
			end
		end,
	})
	visualMain:Colorpicker({
		Name = "Highlight Color",
		Default = State.highlightColor,
		Callback = function(value)
			State.highlightColor = value
		end,
	})
	visualMain:Divider()
	visualMain:Toggle({
		Name = "Tracer",
		Default = State.tracerEnabled,
		Callback = function(value)
			State.tracerEnabled = value
			if not value then
				if tracerOutline then
					tracerOutline.Visible = false
				end
				if tracerFill then
					tracerFill.Visible = false
				end
			end
		end,
	})
	visualMain:Colorpicker({
		Name = "Tracer Color",
		Default = State.tracerColor,
		Callback = function(value)
			State.tracerColor = value
		end,
	})
	visualMain:Slider({
		Name = "Tracer Thickness",
		Min = 1,
		Max = 5,
		Default = State.tracerThickness,
		Callback = function(value)
			State.tracerThickness = value
		end,
	})

	visualChecks:Label({ Name = "Checks" })
	visualChecks:Toggle({
		Name = "KO Check",
		Default = State.checkKO,
		Callback = function(value)
			State.checkKO = value
		end,
	})
	visualChecks:Toggle({
		Name = "Grab Check",
		Default = State.checkGrab,
		Callback = function(value)
			State.checkGrab = value
		end,
	})
	visualChecks:Toggle({
		Name = "Wall Check",
		Default = State.checkWall,
		Callback = function(value)
			State.checkWall = value
		end,
	})
	visualChecks:Divider()
	visualChecks:Label({ Name = "Filters silent aim and aimbot targets." })

	-----------------------------------------------------------------------------------------------
	-- Settings
	-----------------------------------------------------------------------------------------------
	window:Category("Settings", "settings")

	local settingsTab = window:Tab({ Name = "Settings", Icon = "settings" })
	window:BuildSettings(settingsTab)
	local unloadSection = settingsTab:Section({ Name = "Script", Icon = "power", Side = 2 })
	unloadSection:Button({
		Name = "Unload Script",
		Callback = function()
			Aurorat.destroy()
		end,
	})

	-----------------------------------------------------------------------------------------------
	-- Ragebot status indicator
	-----------------------------------------------------------------------------------------------
	local statusGui = makeGui("AuroratZeeStatus")
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromOffset(460, 36)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.BuilderSansBold
	label.TextSize = 16
	label.TextColor3 = State.ragebotColor
	label.TextStrokeTransparency = 0.4
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.Text = ""
	label.Visible = false
	label.Parent = statusGui
	statusLabel = label
	Aurorat.statusLabel = label
end

-----------------------------------------------------------------------------------------------
-- Runtime loops
-----------------------------------------------------------------------------------------------

local function initUIRefreshers()
	task.spawn(function()
		local lastPlayerKey = ""
		local lastGunKey = ""
		while Aurorat.running do
			local playerNames = getPlayerNames()
			local playerKey = table.concat(playerNames, "\0")
			if playerKey ~= lastPlayerKey then
				lastPlayerKey = playerKey
				if ui.targetDropdown then
					ui.targetDropdown:SetOptions(playerNames)
					local validSelection = {}
					local nameSet = {}
					for _, name in ipairs(playerNames) do
						nameSet[name] = true
					end
					for _, name in ipairs(State.selectedTargets) do
						if nameSet[name] then
							validSelection[#validSelection + 1] = name
						end
					end
					State.selectedTargets = validSelection
					ui.targetDropdown:Set(State.selectedTargets, true)
				end
			end
			local gunNames = getAvailableGuns()
			local gunKey = table.concat(gunNames, "\0")
			if gunKey ~= lastGunKey then
				lastGunKey = gunKey
				if ui.gunDropdown then
					ui.gunDropdown:SetOptions(gunNames)
				end
			end
			task.wait(1)
		end
	end)
end

local function initRuntime()
	initDesync()
	installRemoteHook()
	if not installShootHook() then
		task.spawn(function()
			if Aurorat.running and installShootHook() then
				return
			end
			for _ = 1, 20 do
				if not Aurorat.running then
					return
				end
				task.wait(0.5)
				if installShootHook() then
					return
				end
			end
		end)
	end

	connect(runService.Heartbeat, function()
		if not Aurorat.running then
			return
		end
		pcall(runRagebotStep)
	end)

	runService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not Aurorat.running then
			return
		end
		local ok = pcall(updateAimbot, dt)
		if not ok then
			-- Keep the render step alive even if one target changes mid-frame.
		end
	end)

	onCleanup(function()
		if tracerOutline then
			pcall(function() tracerOutline:Remove() end)
		end
		if tracerFill then
			pcall(function() tracerFill:Remove() end)
		end
		clearHighlight()
		desync.enabled = false
		desync.sync()
		if statusLabel then
			pcall(function() statusLabel.Parent:Destroy() end)
		end
	end)
end

-----------------------------------------------------------------------------------------------
-- Boot
-----------------------------------------------------------------------------------------------

local function onInitializeError(errorMessage)
	warn("Aurorat Zee Hood failed to initialize.")
	warn(errorMessage)
	warn(debug.traceback())
end

xpcall(buildInterface, onInitializeError)
if Aurorat.running then
	pcall(initRuntime)
	initUIRefreshers()
end

return Aurorat
