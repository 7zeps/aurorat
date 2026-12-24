--[=[
	Aurorat - autoplay for the games it has layouts for.

	Basically FNF: Remix (6520999642)
		Reads the note widgets inside MatchFrame.KeySyncN and reports each hit
		through ReplicatedStorage.Remotes.Notes with the payload the client sends.
		Pressing = Keys lets the client judge the press itself.

	Funky Friday (6447798030)
		Driven by the embedded Autoplayer API (Kawi): it hooks the game's own VSRG
		input contexts, so hits, animations and judgments stay the game's own.

	Nico's Nextbots (10118559731)
		Runs the bundled Nico's Menu (ESP, bhop, freecam, etc.).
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

-- Funky Friday layout: the Autoplayer API (by Kawi) is embedded and drives the match itself.
local function loadFunkyApi()
-- Autoplayer API
-- Made with love
-- By Kawi

local settings = {
    Version = "2.18 [beta]", -- autoplayer version

    Author = {
        DiscordServer = "https://discord.gg/4bexJD6WVT",
        Discord = "@its_kawi"
    },

    Playing = false,
    Core = false,
    AutoPlay = false,
    CopyEnemyNotes = false, -- When your lane has no arrows, it autoplays enemy's notes
    HitOffset = 0,

    SVEnabled = false,
    PressKeyMode = false,

    UseFramework = false, -- when true, it tries to connect to the framework
    IsFrameworkConnected = false, -- read only
    Unfair = 0, -- 'time travel', in seconds, positive only | can be buggy
    ScoreGenerator = 0, -- generates score out of thin air
    ForceFairRatings = false, -- forces all your hits to be "Sick", even the misses
    PerfectTimings = false, -- tricks the game into giving you some other ms value rather the one you've actually hit
    MaximumScore = false, -- makes all your hits give the maximum score, including misses
    NeverMiss = false, -- turns any miss into a perfect hit
    PreferNativeAutoPlay = true, -- makes framework don't use it's autoplayer

    Performance = {
        Notes = 2, -- 0 - 10. 0-8 decrease amount of notes that can be rendered, 9 hides opponent's side, 10 hides your's
        UI = 0, -- 0 - 3. 1 removes accuracy gauge, 2 removes indicators (sick, good, etc.), 3 hides the whole HUD 

        Disable3D = false
    },

    KPS = { -- limits your keys per second
        PerKey = 0, -- 0 = inf
        Global = 0, -- 0 = inf
    },

    HoldDuration = {
        Value = 0.05, -- in seconds
        Random = 0 -- range: -25% to 100% | in seconds
    },

    MoreStats = false, -- if true, stats will have autoplayer stats also, if string, it will act as its "true", but will contain that one string on top of the stats

    TimeLeft = 0,
    TimePassed = 0,
    SongRealDuration = 0,
    SongDuration = 0,

    ScrollSpeed = 0,

    Display = {
        Lanes = {
            Me = {
                TotalNotes = 0,
                NotesRendered = 0,
                NotesVisible = 0
            },
            Enemy = {
                TotalNotes = 0,
                NotesRendered = 0,
                NotesVisible = 0
            }
        },

        TotalNotes = 0,
        NotesRendered = 0,
        NotesVisible = 0,

        FPS = 0,
        KPS = 0,

        IsModChart = false,
        IsSV = false,

        Rate = 1,
        SongDifficulty = "",
        SongNameColor = Color3.new(1, 1, 1),
        SongName = "",
        TimeLeft = 0,
        SongDuration = 0,
        SongRealDuration = 0,
        TimePassed = 0,
    },

    Spray = false, -- aka Legit | makes ms splat when you hit notes, e.g. static 40 ms will turn into from 40 to -20 ms
    PerfectSick = 0, -- 0 to 2

    Chances = {
        Sick = 100,
        Good = 0,
        Ok = 0,
        Bad = 0,
        Miss = 0
    },

    Supported = { -- 3 = supported, 2 = kinda supported, 1 = poorly supported, 0 = not supported
        ["SV"] = 2,
        ["Mod Charts"] = 3,
        ["Multi-Key"] = 3,
        ["Down & Up Scroll"] = 3,
        ["Start Auto Play during a song"] = 3,
        ["Solara/Solara/Mobile"] = 3,
        ["Keep Auto-Playing while buzy"] = 2,
        ["Boss Fights"] = 2
    }
}

local canUseFramework = getfenv().create_comm_channel and getfenv().get_comm_channel and getfenv().run_on_actor and true
settings.CanUseFramework = canUseFramework

local global = getfenv().getgenv and getfenv().getgenv() or _G
local key = "FFAutoPlayLib"

if global[key] then
    return global[key]
end

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function()
    local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua"
    local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file
    return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))()
end)()

if global[key] then
    return global[key]
end

local event = util:Event()
local message = event.new()
local songStarted = event.new()
local songStopped = event.new()
local noteAdded = event.new()
local noteRemoved = event.new()

settings.Message = message

settings.Events = {
    SongStarted = songStarted, -- (<CORE>)
    SongStopped = songStopped, -- (<CORE>)
    Message = message, -- (text, title)
    NoteAdded = noteAdded, -- (<NOTE>)
    NoteRemoved = noteRemoved, -- (<NOTE>)
    FrameworkConnected = event.new() -- ()
}

local plrs = game:GetService("Players")
local plr = plrs.LocalPlayer or plrs.PlayerAdded:Wait()
local pgui = plr:WaitForChild("PlayerGui")

local tick = tick
local defer = task.defer
local spawn = task.spawn
local delay = task.delay
local _wait = task.wait
local pcall = pcall
local max = math.max
local min = math.min
local error = error
local tonumber = tonumber
local insert = table.insert
local remove = table.remove
local find = table.find
local c3n = Color3.new
local random = math.random
local sort = table.sort
local abs = math.abs
local v2 = vector.create
local round = math.round
local keypress = getfenv().keypress or getfenv().key_press
local keyrelease = getfenv().keyrelease or getfenv().key_release
local run_on_actor = getfenv().run_on_actor

local display = settings.Display

local function clone(a)
    local b = { }

    for i, v in a do
        b[i] = v
    end

    return b
end

local inf = 1 / 0

local lastOffset = 0
local function wait(t)
    t = max(tonumber(t) or 0, 0)
    local took = _wait(t)

    if t == 0 then
        lastOffset = took - t
    end

    return took
end

local globalScrollSpeedBuffer = { }
local globalScrollSpeed = 0

local songId = 0
local rate = 1
local timePassed = 0

spawn(function()
    local unpack = unpack or table.unpack
    local c3r, c3h = Color3.fromRGB, Color3.fromHex

    local function decodeTime(time)
        local split = time:split(":")
        if #split == 1 then return tonumber(time) end

        while #split < 4 do
            insert(split, 1, 0)
        end

        return (split[1] * 86400) + (split[2] * 3600) + (split[3] * 60) + split[4]
    end

    local topLabel = pgui:WaitForChild("GameGui"):WaitForChild("Screen"):WaitForChild("TopLabel"):WaitForChild("Label")
    topLabel:GetPropertyChangedSignal("Text"):Connect(function()
        local text = topLabel.Text
        local splitted = text:split("\n")

        if #splitted == 3 then
            local l1, l3 = splitted[1], splitted[3]
            if l1:sub(-2, -1) == "x)" then
                local endBracket = -3
                while true do
                    if l1:sub(endBracket, endBracket) == "(" then
                        rate = tonumber(l1:sub(endBracket + 1, -3))
                        display.Rate = rate
                        break
                    end

                    endBracket -= 1
                    if -endBracket > #l1 then
                        display.Rate = 1
                        break
                    end
                end
            else
                display.Rate = 1
            end

            local difficultyStart = l1:find("</font> (", 0, true)
            if difficultyStart then
                local difficultyEnd = l1:find(")", difficultyStart, true)
                display.SongDifficulty = l1:sub(difficultyStart + 9, difficultyEnd - 1)
            end

            local colorStart = l1:find("><font color='", 0, true)
            if colorStart then
                local colorEnd = l1:find("'>", colorStart, true) + 1
                local color = l1:sub(colorStart + 14, colorEnd - 2):gsub("\n\r\f\t\s\0 ", ""):lower()

                if color:sub(1, 3) == "rgb" then
                    display.SongNameColor = c3r(unpack(color:sub(5, -2):split(",")))
                elseif color:sub(1, 1) == "#" then
                    display.SongNameColor = c3h(color:sub(2, -1))
                end
            end

            display.SongName = l1:sub((l1:find(")'>", 0, true)) + 3, (l1:find("</f", 0, true)) - 1)

            local s, r = pcall(decodeTime, l3:sub(1, -10))
            display.TimeLeft = s and r or 0
            settings.TimeLeft = display.TimeLeft
            display.SongDuration = max(display.TimeLeft, display["Song" .. "Duration"], 0)
            display.SongRealDuration = round(display.SongDuration * display.Rate)
            settings.SongRealDuration = display.SongRealDuration

            timePassed = round((display.SongDuration - display.TimeLeft) * display.Rate)
            display.TimePassed = timePassed
            settings.TimePassed = display.TimePassed
        end
    end)
end)

spawn(function()
    delay(0, game.Destroy, workspace:WaitForChild("Map", 9e9):WaitForChild("Stages", 9e9):WaitForChild("Boss", 9e9):WaitForChild("Teams", 9e9):WaitForChild("Left", 9e9))
end)

local mode = false
local kbs = { }
local KPS = 0

local guiServ = game:GetService("GuiService")
local uis = game:GetService("UserInputService")
local escOpen, buzy = guiServ.MenuIsOpen, uis:GetFocusedTextBox() ~= nil
local onWindow = (getfenv().isrbxactive or getfenv().is_rbx_active or function() return true end)()

uis.WindowFocused:Connect(function()
    onWindow = true
end)

uis.WindowFocusReleased:Connect(function()
    onWindow = false
end)

guiServ.MenuClosed:Connect(function()
    escOpen = false
end)

guiServ.MenuOpened:Connect(function()
    escOpen = true
end)

uis.TextBoxFocused:Connect(function(tb)
    wait()
    buzy = true
end)

uis.TextBoxFocusReleased:Connect(function()
    buzy = false
end)

local bridge
if canUseFramework then
    spawn(function()
        local actor = plr:WaitForChild("PlayerScripts"):WaitForChild("ClientActor")
        local actorBridge = util:ActorBridge()

        while not settings.UseFramework do wait(0.1) end

        local conn = actorBridge.new(actor)

        spawn(run_on_actor, actor, (util:HttpGet(GITHUB .. "Null-Fire/refs/heads/main/Core/Loaders/Funky-Friday/FrameworkAutoplay.lua")), conn.ID)

        local br = actorBridge.newSyncedTable(conn, {
            [0] = false,                -- [POST] Failed
            [1] = false,                -- [POST] Ready
            [2] = false,                -- [BOTH] Connection test
            [3] = { },                  -- [POST] KPS per lane
            [4] = 0,                    -- [POST] KPS
            [5] = false,                -- [POST] Playing

            [6] = false,                -- [READ] Auto play
            [7] = false,                -- [READ] Copy enemy notes
            [8] = false,                -- [READ] KeyPress mode
            [9] = { },                  -- [READ] Keycodes
            [10] = 0,                   -- [READ] KPS limit per lane
            [11] = 0,                   -- [READ] KPS limit
            [12] = 0,                   -- [READ] Holding time
            [13] = 0,                   -- [READ] Random holding time
            [14] = false,               -- [READ] Spray
            [15] = 0,                   -- [READ] Perfect Sick
            [16] = { 100, 0, 0, 0, 0 }, -- [READ] Chances
            [17] = 0,                   -- [READ] Unfair range
            [18] = false,               -- [READ] Score generator
            [19] = false,               -- [READ] Force fair ratings
            [20] = false,               -- [READ] Perfect timings value
            [21] = false,               -- [READ] Maximum score per hit
            [22] = false,               -- [READ] Never miss
            [23] = true,                -- [READ] Use Framework

            [24] = false,               -- [POST] Is SV
            [25] = false,               -- [BOTH] Scroll speed changed
            [26] = 0,                   -- [POST] Hitbox Offset
        })

        while not br[1] and not br[0] do wait() end
        br[2] = 1
        while br[2] ~= 2 and not br[0] do wait() end
        br[2] = 1
        while br[2] ~= true and not br[0] do wait() end

        if br[0] then
            warn("Bridge failed")
            return
        end

        bridge = br
        settings.Events.FrameworkConnected:Fire()
        settings.IsFrameworkConnected = true

        for i, k in kbs do
            bridge[9][i] = k
        end

        bridge[9] = bridge[9]

        while wait(1 / 10) do
            KPS = bridge[4]
            display.KPS = KPS

            bridge[6] = settings.AutoPlay and ((not settings.PreferNativeAutoPlay) or escOpen or buzy or not onWindow or bridge[24])
            bridge[7] = settings.CopyEnemyNotes
            bridge[8] = mode
            --     9
            bridge[10] = settings.KPS.PerKey
            bridge[11] = settings.KPS.Global
            bridge[12] = settings.HoldDuration.Value
            bridge[13] = settings.HoldDuration.Random
            bridge[14] = settings.Spray
            bridge[15] = settings.PerfectSick
            bridge[16][1] = settings.Chances.Sick
            bridge[16][2] = settings.Chances.Good
            bridge[16][3] = settings.Chances.Ok
            bridge[16][4] = settings.Chances.Bad
            bridge[16][5] = settings.Chances.Miss
            bridge[16] = bridge[16]
            bridge[17] = settings.Unfair
            bridge[18] = settings.ScoreGenerator
            bridge[19] = settings.ForceFairRatings
            bridge[20] = settings.PerfectTimings
            bridge[21] = settings.MaximumScore
            bridge[22] = settings.NeverMiss
            bridge[23] = settings.UseFramework
        end
    end)
end

local inputs = { }
local tempConns = { }
local vsrgConnection, vsrgConn2

local scr = Enum.InputBindingType.Scriptable
local inpFire

local onInput; function onInput(v, overwrite)
    local input
    local laneNum = tonumber(v.Name:sub(5))
    local start = tick()

    while not input and vsrgConnection do
        for idx, val in v:GetChildren() do
            if val.Name:match("Gamepad") or tick() - start > 2 and val.Name:match("Keyboard") or tick() - start > 4 then
                input = val
                break
            end
        end

        if input then
            break
        end

        wait()
    end

    if not input then return end
    input.Type = scr

    if not overwrite then
        tempConns[#tempConns + 1] = input:GetPropertyChangedSignal("Type"):Connect(function()
            input.Type = scr
        end)

        local lastRefresh = 0
        tempConns[#tempConns + 1] = v.ChildAdded:Connect(function()
            local ct = tick()
            if ct - lastRefresh > 0.02 then
                lastRefresh = ct
                onInput(v, true)
            end
        end)
    end

    inputs[laneNum] = input
    inpFire = input.Fire
end

local function hookInputs(vsrgContext)
    inputs = { }

    vsrgConnection = vsrgContext:GetPropertyChangedSignal("Parent"):Connect(function()
        if not vsrgContext.Parent then
            for _, v in tempConns do
                if v.Connected then
                    v:Disconnect()
                end
            end

            inputs = { }
            vsrgConnection:Disconnect()
            vsrgConn2:Disconnect()
            vsrgConnection = nil
        end
    end)

    for i, v in vsrgContext:GetChildren() do
        onInput(v)
    end

    vsrgConn2 = vsrgContext.ChildAdded:Connect(onInput)
end

local kbVals = { }
local function getUnrepeated(data)
    local n = #data
    local assignment = { }
    local used = { }

    local sortedIndices = { }
    for i = 1, n do sortedIndices[i] = i end

    local function sortF(a, b)
        if #a == #b then
            return a < b
        end

        return #a < #b
    end

    sort(sortedIndices, function(a, b) return #data[a] < #data[b] end)

    local backtrack; backtrack = function(idx)
        if idx > n then return true end

        local setIdx = sortedIndices[idx]
        local candidates = { }

        for _, val in ipairs(data[setIdx]) do
            if not used[val] then
                insert(candidates, val)
            end
        end

        sort(candidates, sortF)

        for _, val in ipairs(candidates) do
            assignment[setIdx] = val
            used[val] = true

            if backtrack(idx + 1) then
                return true
            end

            used[val] = nil
            assignment[setIdx] = nil
        end

        return false
    end

    if backtrack(1) then
        local result = { }
        for i = 1, n do result[i] = assignment[i] end

        return result
    end

    return { }
end

local _fireLane
function _fireLane(laneIndex, state)
    local inp = inputs[laneIndex]
    if not inp then return end

    local s = pcall(inpFire, inp, state)
    if not s then
        inp.Type = scr
        _fireLane(laneIndex, state)
    end
end

local keyEnums = util:Keys()
local _keyPressLane
function _keyPressLane(laneIndex, state)
    if escOpen or buzy or not onWindow then
        _fireLane(laneIndex, state)
        return
    end

    local kb = kbs[laneIndex]
    if not kb then
        _fireLane(laneIndex, state)
        return
    end

    if state then
        keypress(kb)
    else
        keyrelease(kb)
    end
end

local fireLane = _fireLane

local kbsRefreshing = false
local ekc = Enum.KeyCode

local function refreshKbs()
    wait()
    if kbsRefreshing then return end

    kbsRefreshing = true
    kbs = getUnrepeated(kbVals)
    for i, v in kbs do
        local k = keyEnums[ekc:FromName(v)]
        kbs[i] = k

        if bridge and k then
            bridge[9][i] = k
        end
    end

    if bridge then
        bridge[9] = bridge[9]
    end

    wait()
    kbsRefreshing = false
end

local laneStates = { }
local laneHitIndexes = { }
local perLaneKPS = { }

local function appendKPS(lane)
    KPS += 1
    perLaneKPS[lane] = (perLaneKPS[lane] or 0) + 1
    display.KPS = KPS

    wait(1)

    KPS -= 1
    perLaneKPS[lane] -= 1
    display.KPS = KPS
end

local function hitLane(laneIndex, duration)
    duration = duration or 0

    if laneStates[laneIndex] then
        fireLane(laneIndex, false)
        laneStates[laneIndex] = false
    end

    spawn(appendKPS, laneIndex)
    fireLane(laneIndex, true)
    laneStates[laneIndex] = true

    laneHitIndexes[laneIndex] = (laneHitIndexes[laneIndex] or -1) + 1
    local myIndex = laneHitIndexes[laneIndex]

    if duration > 0 then
        wait(duration)
    end

    if laneHitIndexes[laneIndex] == myIndex then
        fireLane(laneIndex, false)
        laneStates[laneIndex] = false
    end
end

local kpsBuffers = { }
local kpsK, kpsG = settings.KPS.PerKey, settings.KPS.Global
if kpsK == 0 then kpsK = inf end
if kpsG == 0 then kpsG = inf end

local function tryHitLane(laneIndex, duration, skipWait)
    local current = tick()
    if (perLaneKPS[laneIndex] or 0) > round(kpsK / 2.5) or 1 / kpsK > current - (kpsBuffers[laneIndex] or 0) or KPS > kpsG then return false end
    kpsBuffers[laneIndex] = current

    if skipWait then
        spawn(hitLane, laneIndex, duration)
    else
        hitLane(laneIndex, duration)
    end

    return true
end

local function waitForChildError(object, childName, timeout)
    timeout = timeout or 30

    local ret = object:WaitForChild(childName, timeout)
    if not ret then
        error("Failed to find child \"" .. childName .. "\" in " .. object:GetFullName() .. " in " .. timeout .. " seconds", 0)
    end

    return ret
end

local function getAverage(t)
    local avg = 0
    local l = #t

    for i = 1, l do
        avg += t[i]
    end

    avg /= l
    return avg ~= avg and 0 or avg
end

local function append(table, value, limit)
    local size = round(max(tonumber(limit) or 0, 1))

    while #table >= size do
        remove(table, #table)
    end

    insert(table, 1, value)
    return getAverage(table)
end

local rng = random()

local badNoteAssets = { "rbxassetid://103483801062498", "rbxassetid://88530467220950", "rbxassetid://109130876544260", "rbxassetid://120222801097284", "rbxassetid://101951481332606", "" }
local black = c3n()
local ch = settings.Chances

local function rollChance()
    local total = 0
    for _, weight in ch do
        total += weight
    end

    local r = rng * total
    local sum = 0

    for k, weight in ch do
        sum += weight
        if r <= sum then
            return k
        end
    end

    return "Sick"
end

local useX = false
local function UDimToVector2(ud)
    return v2(useX and ud.X.Scale or 0, ud.Y.Scale, 0)
end

local function isDownS(data)
    local topOnes = 0
    local receptor = data.Receptor

    for laneIndex, note in data.Notes do
        if note.Note.Position.Y.Scale < receptor.Position.Y.Scale + 0.5 then
            topOnes += 1
        end
    end

    return topOnes / #data.Notes > 0.75
end

local function sortLane(data)
    local function sortF(a, b)
        local cond = a.Note.Position.Y.Scale < b.Note.Position.Y.Scale
        if data.IsDownScroll then
            cond = not cond
        end

        return cond
    end

    sort(data.Notes, sortF)
    sort(data.BadNotes, sortF)
end

local boolIdx = {
    [true] = "Me",
    [false] = "Enemy"
}

local total = 0
local sperf = settings.Performance
local notesperf = sperf.Notes
local renderQueue = {
    [true] = { }, -- mine
    [false] = { } -- enemy
}

local alreadyRendered = {
    [true] = 0,
    [false] = 0
}

local function calcRender(isMine)
    return round(notesperf <= 0 and inf or (notesperf >= 9 and not isMine or notesperf >= 10 and isMine) and 0 or (1000 / globalScrollSpeed) / min(notesperf, 8))
end

local dlanes = display.Lanes
local function flushRenderQueue(queue, isMine)
    local maxRendersAllowed = calcRender(isMine)
    local canRender = maxRendersAllowed - alreadyRendered[isMine]

    for i = min(canRender, #queue), 1, -1 do
        local note = remove(queue, i)
        note.Visible = true

        alreadyRendered[isMine] += 1
    end

    dlanes[boolIdx[isMine]].NotesVisible = alreadyRendered[isMine]
    display.NotesVisible = dlanes[boolIdx[true]].NotesVisible + dlanes[boolIdx[false]].NotesVisible
end

noteAdded:Connect(function(note)
    local isMine = note.IsMine
    local queue = renderQueue[isMine]
    local noteGui = note.Note

    noteGui.Visible = notesperf <= 0
    insert(queue, noteGui)
    flushRenderQueue(queue, isMine)
end)

noteRemoved:Connect(function(note)
    local isMine = note.IsMine
    local queue = renderQueue[isMine]

    local found = find(queue, note.Note)
    if found then
        remove(queue, found)
    else
        alreadyRendered[isMine] -= 1
    end

    flushRenderQueue(queue, isMine)
end)

local dataIndex = {
    [true] = "My",
    [false] = "Enemy"
}

local offsets = {
    Sick = 0.05,
    Good = 0.1,
    Ok = 0.15,
    Bad = 0.2,
    Miss = 0.3
}

local offsetOffset = 0.01
local hitOffset0 = offsets.Sick
local hitOffset01 = hitOffset0 - offsetOffset
local hitOffset02 = offsetOffset * 2
local rendered = 0
local spr = settings.Spray

local side = "Left"

local function getDistance(a, b)
    return (a - b).Magnitude
end

local function getClosest(toIterate)
    if not plr.Character then return end

    local c, d = nil, inf

    for _, v in toIterate:GetChildren() do
        local m = getDistance(v:GetPivot().Position, plr.Character:GetPivot().Position)
        if m < d then
            c, d = v, m
        end
    end

    return c, d
end

local function getMyStage()
    if workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Stages") then
        return getClosest(workspace.Map.Stages)
    end

    return nil
end

local function getMySide()
    local stage = getMyStage()
    if stage then
        local node = getClosest(stage.Nodes)
        if node then
            return node.Name:sub(1, node.Name:find("_") - 1)
        end
    end

    return nil
end

local su, si = pcall(getMySide)
if su and si then
    side = si
end

spawn(function()
    while true do
        -- The side only matters between songs, so nothing is scanned while one is playing.
        if settings.Playing then
            wait(1)
        else
            su, si = pcall(getMySide)
            if su and si then
                side = si
                wait(1)
            else
                wait(0.5)
            end
        end
    end
end)

local function onNote(note, data, sharedData, isNew, s)
    local isMine = s == side
    local sprite = note:WaitForChild("LayeredSprite"):WaitForChild("1")
    local isBlack = sprite.ImageColor3 == black

    local uiGr = sprite:WaitForChild("UIGradient", 0.025)

    local n = dataIndex[isMine] .. "Notes"
    local n2 = dataIndex[isMine] .. "BlackNotes"

    sharedData.Notes += 1
    sharedData[n] += 1
    sharedData[n2] += isBlack and isMine and 1 or 0

    local isGood = (uiGr and uiGr.Transparency.Keypoints[1].Value ~= 1 or not uiGr) and note.Visible and (not isBlack or sharedData[n2] / sharedData[n] > 0.75) and not find(badNoteAssets, (sprite.Image:gsub("[\n\r\f\t \0]", "")))
    local toInsert
    if isGood then
        toInsert = data.Notes
    else
        toInsert = data.BadNotes
    end

    local catName = boolIdx[isMine]
    local cat = dlanes[catName]
    local destroying = event.new()
    local rolled = rollChance()
    local noteData = {
        Note = note,
        Rolled = rolled,
        HitDistance = spr and (rolled == "Sick" and (rng * 0.075) - 0.025 - offsetOffset or max(offsets[rolled] - hitOffset0, 0) + hitOffset02 + (rng * hitOffset01)) or offsets[rolled] or hitOffset01,
        IsBad = not isGood,
        IsNew = isNew,
        IsMine = isMine,
        Hit = false,
        Lane = data,
        LaneIndex = data.LaneIndex,
        Destroyed = false,
        Destroying = destroying,
        DisplayCategory = cat,
        CategoryName = catName
    }

    local m = isMine and 1 or 0

    total += 1
    cat.TotalNotes += 1
    cat.NotesRendered += 1
    display.TotalNotes += 1
    display.NotesRendered += 1
    rendered += 1

    defer(noteAdded.Fire, noteAdded, noteData)

    toInsert[#toInsert + 1] = noteData
    if isNew then
        local isDownScrollSpawn = note.Position.Y.Scale < data.Receptor.Position.Y.Scale + 0.5
        if isDownScrollSpawn ~= data.IsDownScroll then
            data.IsDownScroll = isDownScrollSpawn
            sortLane(data)
        end
    end

    while note.Parent do
        note:GetPropertyChangedSignal("Parent"):Wait()
    end

    cat.NotesRendered -= 1
    display.NotesRendered -= 1
    rendered -= m
    noteData.Hit = true

    noteRemoved:Fire(noteData)
    destroying:Fire()
    noteData.Destroyed = true

    local found = find(toInsert, noteData)
    if found then
        remove(toInsert, found)
    end
end

local keybindConversionTable = {
    ["rbxassetid://74240184806752"] = "B",
    ["rbxassetid://103833570390385"] = "LeftAlt",
    ["rbxassetid://84928053516510"] = "T",
    ["rbxassetid://118154874008577"] = "Eight",
    ["rbxassetid://124296271633821"] = "Four",
    ["rbxassetid://82538882842843"] = "C",
    ["rbxassetid://88664182995815"] = "P",
    ["rbxassetid://102727136552610"] = "K",
    ["rbxassetid://120654253925338"] = "Tab",
    ["rbxassetid://118934070598089"] = "BackSlash",
    ["rbxassetid://76790652760322"] = "U",
    ["rbxassetid://97875781838959"] = "Seven",
    ["rbxassetid://73737606937170"] = "BackSlash",
    ["rbxassetid://74201786595324"] = "Return",
    ["rbxassetid://117056368827812"] = "A",
    ["rbxassetid://71797374210606"] = "B",
    ["rbxassetid://72710523580760"] = "Minus",
    ["rbxassetid://134840693415879"] = "Slash",
    ["rbxassetid://93529738918008"] = "I",
    ["rbxassetid://96276376151138"] = "MouseWheel",
    ["rbxassetid://121167459905524"] = "G",
    ["rbxassetid://80336371710031"] = "Equals",
    ["rbxassetid://133737689745106"] = "Two",
    ["rbxassetid://93170822046983"] = "Left",
    ["rbxassetid://89764155405691"] = "Space",
    ["rbxassetid://70745421534594"] = "RightShift",
    ["rbxassetid://70940498695801"] = "N",
    ["rbxassetid://134453542370649"] = "MouseLeftButton",
    ["rbxassetid://105304552225188"] = "J",
    ["rbxassetid://77246949610418"] = "LeftBracket",
    ["rbxassetid://108618186995505"] = "D",
    ["rbxassetid://116343842082255"] = "Z",
    ["rbxassetid://92134154592936"] = "M",
    ["rbxassetid://134893867998488"] = "C",
    ["rbxassetid://73897952889874"] = "Up",
    ["rbxassetid://98159144653775"] = "LeftAlt",
    ["rbxassetid://98332276730837"] = "MousePosition",
    ["rbxassetid://122218623301349"] = "One",
    ["rbxassetid://110882385671303"] = "Quote",
    ["rbxassetid://111147051811336"] = "L",
    ["rbxassetid://92827049116197"] = "LeftControl",
    ["rbxassetid://81820256521313"] = "I",
    ["rbxassetid://78842430541437"] = "Q",
    ["rbxassetid://92383953543805"] = "X",
    ["rbxassetid://79569752543462"] = "V",
    ["rbxassetid://115983763764735"] = "Space",
    ["rbxassetid://95344243159989"] = "V",
    ["rbxassetid://75624002057911"] = "RightBracket",
    ["rbxassetid://103470608391752"] = "Y",
    ["rbxassetid://111395652448359"] = "Comma",
    ["rbxassetid://76798444457243"] = "E",
    ["rbxassetid://104398689526274"] = "A",
    ["rbxassetid://80044456855672"] = "D",
    ["rbxassetid://104506943002977"] = "MouseMiddleButton",
    ["rbxassetid://103541450758854"] = "Nine",
    ["rbxassetid://84276065519842"] = "Zero",
    ["rbxassetid://108606980704267"] = "Escape",
    ["rbxassetid://121406042598339"] = "Six",
    ["rbxassetid://134661708600022"] = "Four",
    ["rbxassetid://135509714173919"] = "MouseWheel",
    ["rbxassetid://94325811716381"] = "Zero",
    ["rbxassetid://84445570401620"] = "T",
    ["rbxassetid://94871807316049"] = "X",
    ["rbxassetid://118186771648691"] = "Down",
    ["rbxassetid://102976382579175"] = "E",
    ["rbxassetid://137785336022756"] = "F",
    ["rbxassetid://134561665832722"] = "K",
    ["rbxassetid://90030362564732"] = "G",
    ["rbxassetid://87081803070385"] = "Comma",
    ["rbxassetid://79980400196669"] = "Period",
    ["rbxassetid://84838695691184"] = "Three",
    ["rbxassetid://71234710698800"] = "J",
    ["rbxassetid://122607321919048"] = "Equals",
    ["rbxassetid://89069980957897"] = "Q",
    ["rbxassetid://125930299934408"] = "Tab",
    ["rbxassetid://105645092608912"] = "Return",
    ["rbxassetid://82165867267635"] = "Minus",
    ["rbxassetid://71889030564789"] = "Two",
    ["rbxassetid://135586063697514"] = "Five",
    ["rbxassetid://138621289635525"] = "Three",
    ["rbxassetid://81758762928714"] = "H",
    ["rbxassetid://104434335592978"] = "Six",
    ["rbxassetid://117793273384123"] = "N",
    ["rbxassetid://80966158840089"] = "R",
    ["rbxassetid://115416894165573"] = "One",
    ["rbxassetid://91471231368645"] = "Right",
    ["rbxassetid://114599863405615"] = "M",
    ["rbxassetid://125164090215512"] = "S",
    ["rbxassetid://78963800528156"] = "U",
    ["rbxassetid://94696199282401"] = "Backspace",
    ["rbxassetid://97142677621868"] = "Eight",
    ["rbxassetid://91918700897573"] = "Seven",
    ["rbxassetid://139241682501673"] = "MouseLeftButton",
    ["rbxassetid://138197215401985"] = "R",
    ["rbxassetid://77623295463078"] = "H",
    ["rbxassetid://88143811733942"] = "W",
    ["rbxassetid://94423893574799"] = "Semicolon",
    ["rbxassetid://85918269651235"] = "RightShift",
    ["rbxassetid://134576521694894"] = "Escape",
    ["rbxassetid://104550025350648"] = "RightBracket",
    ["rbxassetid://91169200639336"] = "MouseRightButton",
    ["rbxassetid://128602121339347"] = "L",
    ["rbxassetid://112705697052895"] = "Quote",
    ["rbxassetid://74661262421333"] = "Right",
    ["rbxassetid://95974057320489"] = "MouseMiddleButton",
    ["rbxassetid://83681913510182"] = "F",
    ["rbxassetid://86421726145705"] = "O",
    ["rbxassetid://84613979245106"] = "Period",
    ["rbxassetid://106886604825861"] = "LeftBracket",
    ["rbxassetid://79218337335602"] = "Z",
    ["rbxassetid://95075536667694"] = "Semicolon",
    ["rbxassetid://128752908798496"] = "LeftControl",
    ["rbxassetid://128940969777614"] = "Backspace",
    ["rbxassetid://134565645380672"] = "S",
    ["rbxassetid://123246874130197"] = "Slash",
    ["rbxassetid://77313799643884"] = "Down",
    ["rbxassetid://138433132203807"] = "P",
    ["rbxassetid://116104736435064"] = "Nine",
    ["rbxassetid://116965407895701"] = "O",
    ["rbxassetid://136543253392020"] = "Up",
    ["rbxassetid://82730120866630"] = "Left",
    ["rbxassetid://106003416234413"] = "MouseRightButton",
    ["rbxassetid://91941670549554"] = "Five",
    ["rbxassetid://91700639605543"] = "Y",
    ["rbxassetid://136947297277727"] = "W",
}

local function labelS1(laneNum, label, cons)
    local textL = label:WaitForChild("Text", 10)
    if not textL then return end

    kbVals[laneNum] = kbVals[laneNum] or { }
    local myIdx = #kbVals[laneNum] + 1

    if textL.Text:gsub("\n\r\f\t \0", "") ~= "" then
        kbVals[laneNum][myIdx] = textL.Text
    end

    cons[#cons + 1] = textL:GetPropertyChangedSignal("Text"):Connect(function()
        if textL.TextTransparency >= 0.95 or textL.Text:gsub("\n\r\f\t \0", "") == "" then return end

        kbVals[laneNum][myIdx] = textL.Text
        refreshKbs()
    end)

    refreshKbs()
end

local function labelS2(laneNum, label, cons)
    local image = label:WaitForChild("Image", 10)
    if not image then return end

    kbVals[laneNum] = kbVals[laneNum] or { }
    local myIdx = #kbVals[laneNum] + 1

    if keybindConversionTable[image.Image] then
        kbVals[laneNum][myIdx] = keybindConversionTable[image.Image]
    end

    cons[#cons + 1] = image:GetPropertyChangedSignal("Image"):Connect(function()
        if image.ImageTransparency >= 0.95 or not keybindConversionTable[image.Image] then return end

        kbVals[laneNum][myIdx] = keybindConversionTable[image.Image]
        refreshKbs()
    end)

    refreshKbs()
end

local function labelAdded(laneNum, label, cons)
    spawn(labelS1, laneNum, label, cons)
    spawn(labelS2, laneNum, label, cons)
end

local function onLane(lane, data, sharedData, side)
    local laneNum = tonumber(lane.Name:sub(5))
    if not laneNum then return end

    data.LanesCount = max(data.LanesCount, laneNum)

    local Notes = { }
    local receptor = lane:WaitForChild("Receptor")

    local myData = {
        ScrollSpeed = 0,
        ScrollSpeedBuffer = { },
        LaneIndex = laneNum,
        Lane = lane,
        Notes = Notes,
        BadNotes = { },
        IsDownScroll = true,
        Receptor = receptor
    }

    data.Lanes[laneNum] = myData
    local notes = lane:WaitForChild("Notes")

    if not sharedData.Working then return end

    for i, v in notes:GetChildren() do
        spawn(onNote, v, myData, sharedData, false, side)
    end

    if #Notes > 0 then
        myData.IsDownScroll = isDownS(myData)
        sortLane(myData)
    end

    local cons = { }
    cons[#cons + 1] = notes.ChildAdded:Connect(function(v)
        onNote(v, myData, sharedData, true, side)
    end)

    local labels = lane:WaitForChild("Labels", 9e9)
    for i, v in labels:GetChildren() do
        spawn(labelAdded, laneNum, v, cons)
    end

    cons[#cons + 1] = labels.ChildAdded:Connect(function(v)
        spawn(labelAdded, laneNum, v, cons)
    end)

    delay(0.1, refreshKbs)

    sharedData.StoppedWorking:Wait()
    for i, v in cons do
        v:Disconnect()
    end
end

local function onField(field, myData, sharedData, side)
    local lanes = field:WaitForChild("Inner")
    if not sharedData.Working then return end

    for i, v in lanes:GetChildren() do
        spawn(onLane, v, myData, sharedData, side)
    end
end
local renderDelta = 0
local fps = 0
local estFps = 0
local fpsBuffer = { }

local rs = game:GetService("RunService")
local re = rs.RenderStepped

local ticks = 0

local alwaysSV = true
local modChart = false
local isSV = false
local doSV = false
local sve = false

local function tonum(n)
    return tonumber(n) or n == true and 1 or 0
end

local ho = settings.HitOffset
local psick = tonum(settings.PerfectSick)
local hdv = settings.HoldDuration.Value
local hdr = settings.HoldDuration.Random
local ap = settings.AutoPlay

spawn(function()
    while true do
        local start = tick()
        re:Wait()
        renderDelta = tick() - start

        ticks += 1

        fps = 1 / renderDelta

        estFps = append(fpsBuffer, fps, fps)
        settings.FPS = estFps

        local newChances = clone(settings.Chances)
        local onlySick = false

        for i, v in newChances do
            if v <= 0 then
                newChances[i] = nil
            elseif i ~= "Sick" then
                onlySick = false
            end
        end

        if onlySick then
            newChances.Sick = nil
        end

        mode = keypress and keyrelease and settings.PressKeyMode
        fireLane = mode and _keyPressLane or _fireLane

        sve = settings.SVEnabled
        doSV = (isSV or alwaysSV) and sve
        ch = newChances
        ho = bridge and bridge[26] / 1000 or settings.HitOffset
        spr = settings.Spray
        notesperf = settings.Performance.Notes
        psick = tonum(settings.PerfectSick)
        hdv = settings.HoldDuration.Value
        hdr = settings.HoldDuration.Random
        ap = settings.AutoPlay
        rng = random()

        kpsK, kpsG = settings.KPS.PerKey, settings.KPS.Global
        if kpsK == 0 then kpsK = inf end
        if kpsG == 0 then kpsG = inf end
    end
end)

local function isBehind(data, x, y)
    local is = x.Y > y.Y
    if data.IsDownScroll then
        is = not is
    end

    return is
end

for i, v in offsets do
    offsets[i] = v - offsetOffset
end

local sickOffset  = offsets.Sick
local sickOffset2 = offsets.Sick / 2
local badOffset   = offsets.Bad
local missOffset2 = offsets.Miss * 2
local SVD = 0

local function lerp(a, b, c)
    return (a + (b - a) * c)
end

local canHit; canHit = function(note, data, far)
    local x = UDimToVector2(data.Receptor.Position) + v2(useX and 0.5 or 0, 0.5, 0)
    local y = UDimToVector2(note.Note.Position)

    local dist = getDistance(x, y) / data.ScrollSpeed
    local behind = isBehind(data, x, y)

    dist -= ho / lerp(1, 1.08, abs(ho))

    if dist < 0 then
        dist = -dist
        behind = not behind
    end

    if note.IsBad then
        return dist, behind
    else
        if far then
            return dist <= missOffset2
        else
            local rolled = note.Rolled
            local sick = rolled == "Sick"

            if doSV or modChart then
                if behind and sick then
                    return true, true, dist, false, 0
                end

                if (modChart or sick) and not doSV then
                    return rolled ~= "Miss" and (sick and dist <= sickOffset2 or dist <= note.HitDistance / (doSV and 1.5 or 1)), false, dist, sick, modChart and 0.25 or 0
                else
                    return false, false, dist, false, 0
                end
            else
                if behind then
                    return dist <= badOffset, true, dist, dist <= sickOffset, 0
                end

                return rolled ~= "Miss" and (sick and sve and SVD ~= 0 and dist <= note.HitDistance / ((SVD + 1.25) / 2) or (not sve or SVD == 0) and dist <= note.HitDistance), false, dist, sick, 0
            end
        end
    end
end

local longNoteIndex
local function calc(v, data)
    return abs(v.Size.Y.Scale / data.ScrollSpeed) + (doSV and 0.25 or 0.075)
end

local function raceEvents(events, timeout)
    timeout = timeout or 1

    local last = tick()
    local cons = { }
    local winner

    for i, v in events do
        cons[#cons + 1] = v:Once(function()
            winner = i

            for idx, val in cons do
                val:Disconnect()
            end
        end)
    end

    repeat wait() until winner or tick() - last > timeout

    winner = winner or 0
    for idx, val in cons do
        val:Disconnect()
    end

    return winner
end

local one = UDim2.fromScale(1, 1)
local playLane

local function hitNote(note, data, dist, sick)
    local Note = note.Note
    local isBehind = Note.Position.Y.Scale < data.Receptor.Position.Y.Scale + 0.5
    if data.IsDownScroll then
        isBehind = not isBehind
    end

    if sick and psick and psick > 0 then
        local t = isBehind and (psick <= 1 and 0 or (sickOffset - dist) * (psick - 1) - (0.001 - lastOffset)) or (psick <= 1 and (dist * psick) + (lastOffset / 1.5) or (dist + (sickOffset * (psick - 1)) - (0.001 + (lastOffset * 2))))
        if t > 0 then
            wait(t)
        end
    end

    if note.Hit then return end
    note.Hit = true

    local time = hdv
    if hdr > 0 then
        time = max(time + (((rng * 1.25) - 0.25) * hdr), 0)
    end

    local holdTime = 0
    local children = Note:GetChildren()
    if not longNoteIndex then
        for i, v in children do
            if v and v.Size ~= one then
                holdTime = calc(v, data)
                longNoteIndex = i
                break
            end
        end
    else
        local v = children[longNoteIndex]
        if v and v.Size ~= one then
            holdTime = calc(v, data)
        end
    end

    time += holdTime

    while true do
        if not Note.Parent then return end

        local s = tryHitLane(data.LaneIndex, time, holdTime == 0)
        if s then break end

        wait()
    end

    raceEvents({ Note:GetPropertyChangedSignal("Parent"), Note:GetPropertyChangedSignal("Position") }, 0)

    if note.Parent then
        local notes = data.Notes
        if not find(notes, note) then
            notes[#notes + 1] = note

            sortLane(data)
            playLane(data)
        end

        note.Hit = false
    end
end

function playLane(lane)
    local notes = lane.Notes
    local toRemove = { }
    for i = 1, #notes do
        local note = notes[i]
        local hit, _far, dist, sick = canHit(note, lane)
        if hit then
            toRemove[#toRemove + 1] = i
            defer(hitNote, note, lane, dist, sick)
        else
            break
        end
    end

    for i = #toRemove, 1, -1 do
        remove(notes, toRemove[i])
    end
end

local finishes = 0
local fe = event.new()
local modChartDetectBuffer = 0
local function mcdf()
    local mySongId = songId
    modChartDetectBuffer += 1

    wait(30 / rate)

    if songId == mySongId then
        modChartDetectBuffer -= 1
    end
end

local function processLane(lane, sharedData, doAutoPlay)
    local note = lane.Notes[1]
    if not note then
        re:Wait()

        finishes += 1
        fe:Fire()

        return
    end

    local receptor = lane.Receptor

    local noteStart, receptorStart = UDimToVector2(note.Note.Position), UDimToVector2(receptor.Position)
    local start = tick()

    re:Wait()

    local took = tick() - start
    local receptorEnd = UDimToVector2(receptor.Position)
    local receptorTravel = receptorEnd - receptorStart
    if not modChart and receptorTravel.Magnitude > 0.001 then
        spawn(mcdf)
        if modChartDetectBuffer > estFps * 10 then
            modChart = true
            display.IsModChart = true
        end
    end

    if modChart then
        local isDown = isDownS(lane)
        if isDown ~= lane.IsDownScroll then
            lane.IsDownScroll = isDown
            noteStart, receptorStart = v2(-(noteStart.X - 0.5) + 0.5, -(noteStart.Y - 0.5) + 0.5, 0), v2(-receptorStart.X, -receptorStart.Y, 0)
            receptorTravel = receptorEnd - receptorStart

            sortLane(lane)
        end
    end

    local rawSpeed = getDistance(noteStart, UDimToVector2(note.Note.Position) - receptorTravel) / took
    lane.ScrollSpeed = append(lane.ScrollSpeedBuffer, rawSpeed, estFps / (doSV and 5 or 2))
    globalScrollSpeed = append(globalScrollSpeedBuffer, rawSpeed, inf)

    if ap and doAutoPlay then
        playLane(lane)
    end

    finishes += 1
    fe:Fire()
end

local function SVDTC(first)
    local mySongId = songId

    SVD += 1

    isSV = SVD >= 4
    display.IsSV = display.IsSV or isSV

    wait((first and 50 or 30) / rate)

    if songId == mySongId then
        SVD -= 1
        display.IsSV = isSV
    end
end

spawn(function()
    while true do
        repeat wait(0.1) until settings.Playing

        local lastGlobal = globalScrollSpeed
        local first = true
        while wait(0.15) and re:Wait() and settings.Playing and not (bridge and bridge[5] and settings.UseFramework) do
            local jump = globalScrollSpeed / lastGlobal
            lastGlobal = globalScrollSpeed
            globalScrollSpeedBuffer = { }

            if abs(1 - jump) > 0.1 / lerp(rate, 1, 0.67) and rendered / lastGlobal < 175 * rate then
                spawn(SVDTC, first)
                first = false
            end
        end
    end
end)

local function statsAdded(stats, cons)
    if stats:FindFirstChild("Title") then return end

    local row = stats:WaitForChild("Combo"):Clone()
    local rows = { }
    local totalRows = 0

    local function addRow(name, isFirst)
        local safeName = name:gsub(" ", "")
        local row = row:Clone()
        row.Name = safeName
        row.LayoutOrder = isFirst and -999 or 999 + totalRows
        row.Parent = stats

        totalRows += 1

        local label = row.Label
        label.Text = name .. ": null"

        local fn = function(_, value, prefix)
            row.Visible = true
            if typeof(value) == "string" then
                label.Text = value
            elseif tonumber(value) then
                label.Text = name .. ": " .. (prefix or "") .. value
            else
                row.Visible = false
            end
        end

        rows[safeName] = fn
        return fn
    end

    addRow("Title", true)
    addRow("Total Notes")
    addRow("Rendered")
    addRow("Autoplay KPS")
    addRow("FPS")

    local shown = false
    local lastFps = 0
    cons[#cons + 1] = re:Connect(function()
        local hs = settings.MoreStats
        if hs then
            shown = true
            rows:Title(typeof(hs) == "string" and hs or false)
            rows:Rendered(display.NotesRendered == display.NotesVisible and display.NotesRendered or "Rendered: " .. display.NotesVisible .. " (" .. display.NotesRendered .. ")")
            rows:TotalNotes(total)
            rows:AutoplayKPS(KPS)
            -- The coloured FPS line only needs a few updates a second.
            local clock = os.clock()
            if clock - lastFps >= 0.25 then
                lastFps = clock
                rows:FPS("FPS: <font color=\"#" .. (estFps < 60 and c3n(1):Lerp(c3n(0, 1), estFps / 60) or estFps < 120 and c3n(0, 1):Lerp(c3n(1, 0, 1), (estFps - 60) / 60) or estFps < 240 and c3n(1, 0, 1):Lerp(c3n(0.33, 0, 1), (estFps - 120) / 120) or c3n(0.6, 0.2, 1)):ToHex() .. "\">" .. ("%.1f"):format(estFps) .. "</font>")
            end
        elseif shown then
            shown = false
            for i, v in rows do
                rows[i](nil, false)
            end
        end
    end)
end

local function set3d(enabled)
    rs:Set3dRenderingEnabled(enabled)
end

local gui = Instance.new("ScreenGui", pgui)
gui.Name = "Black"
gui.DisplayOrder = -999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ResetOnSpawn = false

local blackFrame = Instance.new("Frame", gui)
blackFrame.BackgroundColor3 = c3n()
blackFrame.Size = UDim2.fromScale(2, 2)
blackFrame.Position = UDim2.fromScale(0.5, 0.5)
blackFrame.AnchorPoint = Vector2.new(0.5, 0.5)
blackFrame.ZIndex = -999
blackFrame.Visible = false

local function resetState(sharedData)
    songId += 1

    modChartDetectBuffer = 0
    globalScrollSpeed = 0
    SVD = 0
    isSV = false
    modChart = false
    total = 0
    kbs = { }
    kbVals = { }

    for _, lane in display.Lanes do
        for i in lane do
            lane[i] = 0
        end
    end

    display.TotalNotes = 0
    display.NotesRendered = 0
    display.NotesVisible = 0
    display.IsModChart = false
    display.IsSV = false

    set3d(true)
    blackFrame.Visible = false
end

local can3d = pcall(set3d, true)
songStarted:Connect(function(sharedData)
    resetState(sharedData)
    settings.Playing = true

    local cons = { }
    local hud = sharedData.Window.Game:WaitForChild("HUD")
    if hud:FindFirstChild("Stats") then
        spawn(statsAdded, hud.Stats, cons)
    end

    local sideSet = false
    cons[#cons + 1] = hud.ChildAdded:Connect(function(child)
        if child.Name == "Stats" then
            statsAdded(child, cons)
        elseif child.Name == "Scores" then
            while not sideSet do
                local me = child:FindFirstChild(plr.Name, true)
                if not me then
                    wait(0.1)
                else
                    side = me.Parent.Name
                    sideSet = true
                    break
                end
            end
        elseif child.Name == "Healthbar" then
            while not sideSet do
                local me = child:FindFirstChild(plr.Name, true)
                if not me then
                    wait(0.1)
                else
                    side = me.Parent.Name:gsub("Icons", "")
                    sideSet = true
                    break
                end
            end
        end
    end)

    spawn(function()
        wait(5)
        sideSet = true
    end)

    local working = true
    songStopped:Once(function()
        working = false
        for i, v in cons do
            v:Disconnect()
        end
    end)

    local indicators = { }
    for i, v in hud:GetChildren() do
        if v.Name == "Indicator" then
            indicators[#indicators + 1] = v
        end
    end

    cons[#cons + 1] = hud.ChildAdded:Connect(function(child)
        if child.Name == "Indicator" then
            indicators[#indicators + 1] = child
        end
    end)

    while wait(0.1) and working do
        local gauge = hud:FindFirstChild("AccuracyGauge")
        if gauge then
            if can3d then
                set3d(not sperf.Disable3D)
                blackFrame.Visible = sperf.Disable3D
            end

            hud.Visible = sperf.UI < 3
            hud.AccuracyGauge.Visible = sperf.UI < 1

            for i, v in indicators do
                v.Parent = sperf.UI < 2 and hud or nil
            end
        end
    end

    for i, v in indicators do
        v:Destroy()
    end

    set3d(true)
    blackFrame.Visible = false
end)

songStopped:Connect(function(a)
    settings.Playing = false
    a.Working = false

    resetState(a)
    settings.Core = nil
end)

local function onWindowAdded(window)
    local fields = window.Game.Fields

    local sharedData = {
        Fields = {
            Left = {
                LanesCount = 0,
                Lanes = { },
            },
            Right = {
                LanesCount = 0,
                Lanes = { }
            },
        },

        MyBlackNotes = 0,
        EnemyBlackNotes = 0,
        MyNotes = 0,
        EnemyNotes = 0,

        Notes = 0,

        Working = true,
        StoppedWorking = event.new(),
        Window = window
    }

    songStarted:Fire(sharedData)
    sharedData.StoppedWorking:Once(function()
        songStopped:Fire(sharedData)
    end)

    for i, v in sharedData.Fields do
        local s, obj = pcall(waitForChildError, fields, i)
        if not s then
            sharedData.StoppedWorking:Fire()
            return
        else
            spawn(onField, obj, sharedData.Fields[i], sharedData, i)
        end
    end

    while window.Parent do
        if bridge and bridge[5] and bridge[6] and settings.UseFramework then
            wait(1 / 30)
            continue
        end

        local needsFlush = false
        if bridge and bridge[25] then
            bridge[25] = false

            globalScrollSpeed = 0
            globalScrollSpeedBuffer = { }
            needsFlush = true

            for _, field in sharedData.Fields do
                for _, lane in field.Lanes do
                    lane.ScrollSpeed = 0
                    lane.ScorllSpeedBuffer = { }
                end
            end
        end

        local myField = sharedData.Fields[side]
        local oppositeField = sharedData.Fields[side == "Left" and "Right" or "Left"]

        local mineHasNotes = not settings.CopyEnemyNotes
        if not mineHasNotes then        
            for _, lane in myField.Lanes do
                for _, note in lane.Notes do
                    if canHit(note, lane, true) then
                        mineHasNotes = true
                        break
                    end
                end

                if mineHasNotes then
                    break
                end
            end
        end

        local targetField = mineHasNotes and myField or oppositeField

        finishes = 0
        local need = 0

        for i, v in myField.Lanes do
            need += 1
            spawn(processLane, v, sharedData, myField == targetField)
        end

        for i, v in oppositeField.Lanes do
            need += 1
            spawn(processLane, v, sharedData, oppositeField == targetField)
        end

        if needsFlush then
            for i, v in renderQueue do
                flushRenderQueue(v, i)
            end
        end

        while finishes ~= need do
            fe:Wait()
        end
    end

    sharedData.StoppedWorking:Fire()
end

local function vf(ch)
    if ch.ClassName == "InputContext" then
        hookInputs(ch)
    elseif ch.Name == "Window" and ch:WaitForChild("Game", 1) and ch.Game:WaitForChild("Fields", 1) then
        onWindowAdded(ch)
    end
end

pgui.ChildAdded:Connect(vf)
for i, v in pgui:GetChildren() do
    spawn(vf, v)
end

global[key] = settings
re:Wait()

return settings

end

local funkyApi

-- Accuracy 100 = all Sick; the rest is spread over the lower judgments.
local function funkyChances(accuracy)
	local sick = math.clamp(accuracy, 1, 100)
	local rest = 100 - sick
	return { Sick = sick, Good = rest * 0.5, Ok = rest * 0.3, Bad = rest * 0.15, Miss = rest * 0.05 }
end

---Load the API once and push the current Aurorat state into it.
local function startFunky()
	local ok, result = pcall(loadFunkyApi)
	if not ok or type(result) ~= "table" then
		warn("Aurorat: Funky Friday autoplayer failed to load: " .. tostring(result))
		return
	end
	funkyApi = result
	Aurorat.funky = result
	result.AutoPlay = Aurorat.enabled
	result.Spray = Aurorat.humanize
	result.Chances = funkyChances(Aurorat.accuracy)
end

-- The API runs its own loops, so the frame driver has nothing to do here.
local function stepFunkyFriday() end

if gameName == "FunkyFriday" then
	task.spawn(startFunky)
end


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
	FunkyFriday = {
		step = stepFunkyFriday,
		KeyForLane = function() end,
	},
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

---Build the window and wire the controls to the module state.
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


	-- Funky Friday only: options the Autoplayer API exposes.
	if gameName == "FunkyFriday" then
		local funkySection = autoplayTab:Section({ Name = "Funky Friday", Icon = "gear", Side = 2 })

		local pressKeys = funkySection:Toggle({
			Name = "Press Keys",
			Default = false,
			Callback = function(value)
				if funkyApi then
					funkyApi.PressKeyMode = value
				end
			end,
		})
		addTooltip(pressKeys, "Presses real keys instead of firing the input contexts directly.")

		local copyEnemy = funkySection:Toggle({
			Name = "Copy Enemy Notes",
			Default = false,
			Callback = function(value)
				if funkyApi then
					funkyApi.CopyEnemyNotes = value
				end
			end,
		})
		addTooltip(copyEnemy, "When your lane has no arrows, plays the opponent's notes.")

		funkySection:Slider({
			Name = "Hit Offset",
			Min = -50,
			Max = 50,
			Default = 0,
			Suffix = "ms",
			Callback = function(value)
				if funkyApi then
					funkyApi.HitOffset = value / 1000
				end
			end,
		})

		funkySection:Slider({
			Name = "Hold Time",
			Min = 10,
			Max = 200,
			Default = 50,
			Suffix = "ms",
			Callback = function(value)
				if funkyApi then
					funkyApi.HoldDuration.Value = value / 1000
				end
			end,
		})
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

	if gameName == "FunkyFriday" then
		performanceSection:Slider({
			Name = "Hide HUD",
			Min = 0,
			Max = 3,
			Default = 0,
			Callback = function(value)
				if funkyApi then
					funkyApi.Performance.UI = value
				end
			end,
		})
		performanceSection:Slider({
			Name = "Note Render Limit",
			Min = 0,
			Max = 10,
			Default = 2,
			Callback = function(value)
				if funkyApi then
					funkyApi.Performance.Notes = value
				end
			end,
		})
	end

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

-- Build the interface last so the module is already answering.


-- Nico's Nextbots features are driven through the shared Blossom UI below.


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

-- Build the Blossom window for the rhythm games.
if gameName ~= "NicosNextbots" then
	xpcall(buildInterface, onInitializeError)
end

return Aurorat
