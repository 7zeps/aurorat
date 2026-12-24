--[=[
	Aurorat (Remix) - autoplay for Basically FNF: Remix (6520999642).

		Reads the note widgets inside MatchFrame.KeySyncN and reports each hit
		through ReplicatedStorage.Remotes.Notes with the payload the client sends.
		Pressing = Keys lets the client judge the press itself.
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
local gameName = "Remix"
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


-- Basically FNF: Remix layout.
---Return the playfield for the active match, if one is running.
---@return Frame?
local function getMatchFrame()
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local main = playerGui and playerGui:FindFirstChild("Main")
	local matchFrame = main and main:FindFirstChild("MatchFrame")
	if not matchFrame or not matchFrame.Visible then
		return nil
	end
	return matchFrame
end

---Return the note remote the client reports judgments through.
---@return RemoteEvent?
local function getNotesRemote()
	local remotes = replicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild("Notes")
	return remote and remote:IsA("RemoteEvent") and remote or nil
end

---Report a hit with the exact payload the client builds on a real press.
---@param name string
---@param lane number
---@param errorScale number
---@param travel number?
---@return boolean
local function sendHit(name, lane, errorScale, travel)
	local remote = getNotesRemote()
	if not remote then
		return false
	end
	-- The client sends { noteName, T }; a table without T is silently rejected upstream.
	local payload = { name }
	if travel then
		payload[2] = travel
	end
	local ok, err = pcall(function()
		remote:FireServer(payload, errorScale, lane)
	end)
	if not ok then
		warn("Aurorat hit failed: " .. tostring(err))
	end
	return ok
end

---Read the key a settings slot shows, if it names a real KeyCode.
---@param slot Instance?
---@return EnumItem?
local function readSlot(slot)
	local input = slot and slot:FindFirstChild("Input")
	if not input then
		return nil
	end
	local okKey, keyCode = pcall(function()
		return Enum.KeyCode[input.Text]
	end)
	return okKey and keyCode or nil
end

---KeyCode the game listens for on this lane, read live so a rebind is picked up.
---@param lane number
---@return EnumItem?
local controlsCache
local function keyForLane(lane)
	local controls = controlsCache
	if not controls or not controls.Parent then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		local main = playerGui and playerGui:FindFirstChild("Main")
		local frame = main and main:FindFirstChild("MainFrame")
		local menu = frame and frame:FindFirstChild("Menu")
		local settings = menu and menu:FindFirstChild("Settings")
		controls = settings and settings:FindFirstChild("Controls")
		controlsCache = controls
	end
	local slots = KEY_SLOTS[gameName]
	return controls and slots and slots[lane] and readSlot(controls:FindFirstChild(slots[lane])) or nil
end

---Lane index the server expects, taken from where the arrow sits on screen.
---@param arrow Instance
---@return number
local function laneOf(arrow)
	local x = arrow.Position.X.Scale
	if x < 0.25 then
		return 1
	elseif x < 0.5 then
		return 2
	elseif x < 0.75 then
		return 3
	end
	return 4
end

-- Basically FNF: Remix driver. A note is pressed a fixed travel time after it spawns, like the game's own timing.
-- Every pending note and hold lives in two small lists served by ONE Heartbeat connection,
-- so the cost per frame stays flat no matter how many notes are on screen.
local heartbeat = runService.Heartbeat
local TRAVEL_TIME = 2
local remix = { sync = nil, conns = {}, tokens = {}, queue = {}, holds = {}, step = nil, hidden3d = false }

-- The game's own input handlers: calling them makes the client judge, animate and report the hit itself.
local gameInput = nil

local gameInputSearching = false

---Look for the game's KeyPress / KeyLift functions in the background, yielding often so no frame is lost.
local function searchGameInput()
	if gameInput or gameInputSearching then
		return
	end
	if type(getgc) ~= "function" or not (debug and debug.getinfo) then
		return
	end
	gameInputSearching = true
	task.spawn(function()
		local ok, list = pcall(getgc)
		if ok and type(list) == "table" then
			local press, lift
			for i = 1, #list do
				local candidate = list[i]
				if type(candidate) == "function" then
					local okName, name = pcall(function()
						return debug.getinfo(candidate).name
					end)
					if okName and name == "KeyPress" then
						press = candidate
					elseif okName and name == "KeyLift" then
						lift = candidate
					end
					if press and lift then
						break
					end
				end
				if i % 1000 == 0 then
					task.wait()
				end
			end
			if press and lift then
				gameInput = { press = press, lift = lift }
			else
				warn("Aurorat: game input functions not found, Remote mode will report hits without animations.")
			end
		end
		gameInputSearching = false
	end)
end

---The handlers once the background search has found them.
---@return table?
local function findGameInput()
	return gameInput
end

---Press or lift a key: through the game's own handlers in Remote mode, through input events otherwise.
---@param keyCode EnumItem
---@param pressed boolean
local function pressKey(keyCode, pressed)
	local handlers = Aurorat.pressMode == "remote" and findGameInput() or nil
	if handlers then
		task.spawn(pressed and handlers.press or handlers.lift, {
			UserInputType = Enum.UserInputType.Keyboard,
			KeyCode = keyCode,
		}, false)
		return
	end
	sendKey(keyCode, pressed)
end

---Release a lane's key, but only if no newer press has taken it over.
---@param laneIndex number
---@param token number
local function releaseLane(laneIndex, token)
	if remix.tokens[laneIndex] ~= token then
		return
	end
	local keyCode = keyForLane(laneIndex)
	if keyCode then
		pressKey(keyCode, false)
	end
	Aurorat.held[laneIndex] = false
end

---Whether the receptor sits at the bottom, so notes scroll down onto it.
---@param receptor GuiObject
---@return boolean
local function isDownScroll(receptor)
	return workspace.CurrentCamera.ViewportSize.Y / 2 <= receptor.AbsolutePosition.Y
end

local function releaseAllRemix()
	for _, hold in ipairs(remix.holds) do
		releaseLane(hold.index, hold.token)
	end
	table.clear(remix.holds)
	table.clear(remix.queue)
end

---Serve everything that is due this frame, then drop the connection when idle.
---@param dt number
local function serve(dt)
	local queue = remix.queue
	local limit = os.clock() + dt
	while queue[1] and queue[1].at <= limit do
		local job = table.remove(queue, 1)
		local ok, message = pcall(job.run, job)
		if not ok then
			warn("Aurorat note: " .. tostring(message))
		end
	end

	local holds = remix.holds
	for i = #holds, 1, -1 do
		local hold = holds[i]
		local note = hold.note
		local finished = not note.Parent or not Aurorat.enabled
		if not finished then
			local receptor = hold.receptor
			local line = receptor.AbsolutePosition.Y + receptor.AbsoluteSize.Y / 2
			local down = isDownScroll(receptor)
			local tail = down and note.AbsolutePosition.Y or (note.AbsolutePosition.Y + note.AbsoluteSize.Y)
			finished = (down and tail >= line) or (not down and tail <= line)
		end
		if finished then
			releaseLane(hold.index, hold.token)
			holds[i] = holds[#holds]
			holds[#holds] = nil
		end
	end

	if not queue[1] and not holds[1] and remix.step then
		remix.step:Disconnect()
		remix.step = nil
	end
end

---Queue a job at a clock time, keeping the list sorted so only its head is ever looked at.
---@param at number
---@param run function
---@param note Instance
---@param lane table
---@param extra boolean?
---@param spawned number?
local function schedule(at, run, note, lane, extra, spawned)
	local queue = remix.queue
	local low, high = 1, #queue + 1
	while low < high do
		local mid = (low + high) // 2
		if queue[mid].at <= at then
			low = mid + 1
		else
			high = mid
		end
	end
	table.insert(queue, low, { at = at, run = run, note = note, lane = lane, hold = extra, spawned = spawned })
	if not remix.step then
		remix.step = heartbeat:Connect(serve)
	end
end

---Press (or report) a note that has reached its time.
---@param job table
local function pressJob(job)
	local note, lane = job.note, job.lane
	if not Aurorat.enabled or not note.Parent then
		return
	end
	local index = lane.index
	local useKeys = Aurorat.pressMode ~= "remote" or findGameInput() ~= nil
	local keyCode = useKeys and keyForLane(index) or nil
	if keyCode then
		if Aurorat.held[index] then
			pressKey(keyCode, false)
		end
		pressKey(keyCode, true)
		Aurorat.held[index] = true
		remix.tokens[index] = (remix.tokens[index] or 0) + 1
		local token = remix.tokens[index]
		if job.hold then
			table.insert(remix.holds, { note = note, receptor = lane.receptor, index = index, token = token })
		else
			-- A tap is lifted one frame later.
			schedule(os.clock() + 1 / 60, function()
				releaseLane(index, token)
			end, note, lane)
		end
	else
		-- Remote mode without the game's handlers, or no readable key for this lane.
		sendHit(note.Name, index, 0, tonumber(note:GetAttribute("T")))
		pcall(function() note:Destroy() end)
	end
end

---Classify a freshly spawned note, roll its accuracy, and queue its press.
---@param job table
local function classifyJob(job)
	local note, lane = job.note, job.lane
	if not Aurorat.enabled or not note.Parent then
		return
	end

	local isHold = false
	if note:IsA("Frame") then
		local height = note.Size.Y.Scale
		isHold = height ~= 0 and height ~= 1
	else
		-- A hold's head shares its name with the body frame, and the body is what gets played.
		for _, other in ipairs(lane.notes:GetChildren()) do
			if other ~= note and other.Name == note.Name and other:IsA("Frame") then
				return
			end
		end
	end

	local drop = accuracyDrop()
	if drop > 0 and math.random() < drop then
		return
	end

	local jitter = Aurorat.humanize and (math.random() - 0.5) * 0.03 or 0
	-- Land the press one frame early, like a player's input would.
	schedule(job.spawned + TRAVEL_TIME + Aurorat.offset / 1000 + jitter - 1 / 60, pressJob, note, lane, isHold)
end

---Drop every connection to the current playfield.
local function remixUnhook()
	for _, connection in ipairs(remix.conns) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(remix.conns)
	remix.sync = nil
end

---Connect to the lanes of the local player's side of the match.
---@param keySync Instance
local function remixHook(keySync)
	remixUnhook()
	remix.sync = keySync
	if Aurorat.pressMode == "remote" then
		searchGameInput()
	end
	for _, arrow in ipairs(keySync:GetChildren()) do
		local notes = arrow.Name ~= "Underlay" and arrow:FindFirstChild("Notes")
		if notes then
			local lane = { notes = notes, receptor = arrow, index = laneOf(arrow) }
			table.insert(remix.conns, notes.ChildAdded:Connect(function(note)
				local now = os.clock()
				-- Give the note a moment to settle its size before it is classified.
				schedule(now + 0.02, classifyJob, note, lane, nil, now)
			end))
		end
	end
end

-- Rendering the 3D world costs frames and a rhythm match never needs it.
local blackScreen

---Switch 3D rendering off during a match when the option is on, and back on otherwise.
---@param inMatch boolean
local function applyRemixRender(inMatch)
	local hide = Aurorat.disable3D == true and inMatch
	if hide == remix.hidden3d then
		return
	end
	remix.hidden3d = hide
	pcall(function() runService:Set3dRenderingEnabled(not hide) end)
	if hide and not blackScreen then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			blackScreen = Instance.new("ScreenGui")
			blackScreen.Name = "AuroratBlack"
			blackScreen.DisplayOrder = -999
			blackScreen.ResetOnSpawn = false
			blackScreen.IgnoreGuiInset = true
			local fill = Instance.new("Frame")
			fill.BackgroundColor3 = Color3.new()
			fill.BorderSizePixel = 0
			fill.Size = UDim2.fromScale(1, 1)
			fill.ZIndex = -999
			fill.Parent = blackScreen
			blackScreen.Parent = playerGui
		end
	end
	if blackScreen then
		blackScreen.Enabled = hide
	end
end

---Keeps the hooks on the right playfield. Runs a few times a second, not every frame.
local function stepRemix()
	local matchFrame = getMatchFrame()
	local file = localPlayer:FindFirstChild("File")
	local current = file and file:FindFirstChild("CurrentPlayer")
	local digit = current and current.Value and tonumber(string.match(current.Value.Name, "(%d+)$"))
	local side = Aurorat.forceSide or digit
	local keySync = matchFrame and side and matchFrame:FindFirstChild("KeySync" .. side)
	if keySync ~= remix.sync then
		if keySync then
			remixHook(keySync)
		else
			remixUnhook()
		end
	end
	applyRemixRender(keySync ~= nil)
end

local function remixCleanup()
	remixUnhook()
	releaseAllRemix()
	if remix.step then
		remix.step:Disconnect()
		remix.step = nil
	end
	applyRemixRender(false)
	if blackScreen then
		blackScreen:Destroy()
		blackScreen = nil
	end
end

local funkyApi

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
	Remix = {
		step = stepRemix,
		KeyForLane = keyForLane,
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


local function buildInterface()
	-- Window.
	local window = Blossom.new({
		Title = "Aurorat",
		Script = "Aurorat",
		Build = "release",
		Theme = "Obsidian",
		MenuKey = Enum.KeyCode.RightShift,
	})

	Aurorat.window = window

	-- Path to the shipped logo, resolved once.
	local logoAsset = nil
	pcall(function()
		if typeof(isfile) == "function" and isfile("logo.png") then
			logoAsset = getcustomasset("logo.png")
		end
	end)

	-- Swap a Blossom drawn mark for the logo artwork.
	local function applyLogo(header)
		if not header or not logoAsset then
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
		image.Image = logoAsset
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

	applyLogo(window.Sidebar)
	if window.Watermark then
		applyLogo(window.Watermark)
	end

	---Explain a control on hover; the library ships no tooltip of its own.
	---@param object table
	---@param hint string
	local function addTooltip(object, hint)
		local root = (object.Item and object.Item.Frame) or object.Instance
		if not root then
			return
		end
		local tip = Instance.new("Frame")
		tip.Name = "AuroratTooltip"
		tip.Visible = false
		tip.ZIndex = 50
		tip.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
		tip.BackgroundTransparency = 1
		tip.BorderSizePixel = 0
		tip.AutomaticSize = Enum.AutomaticSize.XY
		tip.Parent = window.Screen

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = tip

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(48, 48, 54)
		stroke.Transparency = 1
		stroke.Parent = tip

		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 8)
		padding.PaddingRight = UDim.new(0, 8)
		padding.PaddingTop = UDim.new(0, 4)
		padding.PaddingBottom = UDim.new(0, 4)
		padding.Parent = tip

		local text = Instance.new("TextLabel")
		text.BackgroundTransparency = 1
		text.AutomaticSize = Enum.AutomaticSize.XY
		text.Font = Enum.Font.Gotham
		text.TextSize = 12
		text.TextColor3 = Color3.fromRGB(228, 228, 231)
		text.TextTransparency = 1
		text.Text = hint
		text.Parent = tip
		text.ZIndex = 51

		-- Nesting makes enter and leave fire per child, so the counter keeps the hint steady.
		local depth = 0
		local info = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local function fade(show)
			if show then
				tip.Visible = true
			end
			tweenService:Create(tip, info, { BackgroundTransparency = show and 0 or 1 }):Play()
			tweenService:Create(text, info, { TextTransparency = show and 0 or 1 }):Play()
			tweenService:Create(stroke, info, { Transparency = show and 0 or 1 }):Play()
			if not show then
				task.delay(0.12, function()
					if depth == 0 then
						tip.Visible = false
					end
				end)
			end
		end
		local targets = { root }
		for _, child in ipairs(root:GetDescendants()) do
			if child:IsA("GuiObject") then
				table.insert(targets, child)
			end
		end
		for _, target in ipairs(targets) do
			target.MouseEnter:Connect(function()
				depth += 1
				local mouse = userInputService:GetMouseLocation()
				local viewport = workspace.CurrentCamera.ViewportSize
				tip.Position = UDim2.fromOffset(math.min(mouse.X + 14, viewport.X - 260), mouse.Y + 12)
				fade(true)
			end)
			target.MouseLeave:Connect(function()
				depth = math.max(depth - 1, 0)
				if depth == 0 then
					fade(false)
				end
			end)
		end
		-- Closing the window hides the holder without firing leave, so the hint is dropped too.
		window.Holder:GetPropertyChangedSignal("Visible"):Connect(function()
			if not window.Holder.Visible then
				depth = 0
				tip.Visible = false
			end
		end)
	end

	window:Category("Gameplay")

	local autoplayTab = window:Tab({ Name = "Autoplay", Icon = "target" })
	local autoplaySection = autoplayTab:Section({ Name = "Autoplay", Icon = "robot", Side = 1 })

	local enabledToggle = autoplaySection:Toggle({
		Name = "Enabled",
		Default = true,
		Keybind = Enum.KeyCode.F,
		Callback = function(value)
			Aurorat.enabled = value
			if funkyApi then
				funkyApi.AutoPlay = value
			end
		end,
	})

	-- Only Basically FNF: Remix exposes a note remote; Funky Friday has to press keys.
	if gameName == "Remix" then
		-- Keys lets the client judge the press itself, which is what plays the sing animation.
		local pressingDropdown = autoplaySection:Dropdown({
			Name = "Pressing",
			Options = { "Keys", "Remote" },
			Default = "Keys",
			Callback = function(value)
				Aurorat.pressMode = string.lower(value)
				if Aurorat.pressMode == "remote" then
					searchGameInput()
				end
			end,
		})
		addTooltip(pressingDropdown, "Keys sends key events. Remote drives the game's own input handlers (animations, ratings) and falls back to the raw note remote.")
	end


	-- Frame-rate savers.
	local performanceSection = autoplayTab:Section({ Name = "Performance", Icon = "gear", Side = 2 })
	local disable3D = performanceSection:Toggle({
		Name = "Disable 3D",
		Default = false,
		Callback = function(value)
			Aurorat.disable3D = value
			if funkyApi then
				funkyApi.Performance.Disable3D = value
			end
		end,
	})
	addTooltip(disable3D, "Stops rendering the 3D world during a match and shows a black screen. Big FPS gain.")

	local timingSection = autoplayTab:Section({ Name = "Timing", Icon = "gear", Side = 1 })

	-- Lower accuracy presses earlier and wider, which reads as a worse player.
	local accuracySlider = timingSection:Slider({
		Name = "Accuracy",
		Min = 1,
		Max = 100,
		Default = 100,
		Suffix = "%",
		Callback = function(value)
			Aurorat.accuracy = value
			if funkyApi then
				funkyApi.Chances = funkyChances(value)
			end
		end,
	})

	-- Only Basically FNF: Remix reads a note offset; Funky Friday presses at the line.
	local offsetSlider
	if gameName == "Remix" then
		-- Anything past 130 ms is a miss in game, so the slider stops just short of that.
		offsetSlider = timingSection:Slider({
			Name = "Note Offset",
			Min = -130,
			Max = 130,
			Default = 0,
			Suffix = "ms",
			Callback = function(value)
				Aurorat.offset = value
			end,
		})
	end

	local humanizeToggle = timingSection:Toggle({
		Name = "Humanize",
		Default = false,
		Callback = function(value)
			Aurorat.humanize = value
			if funkyApi then
				funkyApi.Spray = value
			end
		end,
	})

	addTooltip(enabledToggle, "Hits every note in the chart.")
	addTooltip(accuracySlider, "Lower values press earlier and wider, like a worse player.")
	if offsetSlider then
		addTooltip(offsetSlider, "Shifts every press, in milliseconds.")
	end
	addTooltip(humanizeToggle, "Adds small timing variation to each press.")
end


---Handle initialization failures.
---@param errorMessage string
local function onInitializeError(errorMessage)
	warn("Aurorat failed to initialize.")
	warn(errorMessage)
	warn(debug.traceback())
end


-- Build the Blossom window for the rhythm games.
if gameName ~= "NicosNextbots" then
	xpcall(buildInterface, onInitializeError)
end

return Aurorat
