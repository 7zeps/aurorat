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

local Blossom = (function()
--[[
	Blossom UI Library (single file)

	local Blossom = loadstring(readfile("Blossom.luau"))()      -- executor
	local Blossom = require(path.to.Blossom)                    -- Studio

	local Window = Blossom.new({ Title = "Blossom", Script = "blossom.lua", Build = "operation one" })
	Window:Category("Combat")
	local Rage = Window:Tab({ Name = "Rage", Icon = "target" })
	local Main = Rage:Section({ Name = "Main", Icon = "robot", Side = 1 })
	Main:Toggle({ Name = "Enabled", Default = true, Keybind = Enum.KeyCode.C, Callback = print })

	Elements: Toggle, Slider, RangeSlider, Dropdown, Colorpicker, Keybind, Button,
	          Textbox, Label, Divider, Listbox.
	Toggle and Label also accept Keybind = and Color = for inline controls.
	Every element returns an object with .Value and :Set(value, silent).

	Options for Blossom.new: Title, Script, Build, Theme, MenuKey, Font (a font family string),
	Size and MinSize (Vector2), Resizable (default true). Window:SetSize(width, height) resizes from code.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local INTER = "rbxassetid://12187365364"
local Vec2, Dim2 = Vector2.new, UDim2.new
local Offset = UDim2.fromOffset
local RGB = Color3.fromRGB
local floor, round = math.floor, math.round
local FULL = 99

-- Spacing rule: Pad around every surface, Gap between stacked items. Sizes are even so centring stays on whole pixels.
local Metrics = {
	Pad = 10, Gap = 6, SectionGap = 10,
	Radius = 3, SmallRadius = 2, CardRadius = 4, PillRadius = 5, PopupRadius = 5, FloatRadius = 6, WindowRadius = 6,
	WindowW = 586, WindowH = 466, MinWindowW = 520, MinWindowH = 380, SidebarW = 141, ContentX = 142, ColumnW = 207,
	TabW = 121, TabH = 28, TabPitch = 32, CategoryToTab = 25, TabToCategory = 25, FirstCategory = 56, SearchH = 28,
	Row = 16, HeaderH = 24, HeaderDescH = 40,
	DividerH = 9, SliderH = 33, DropdownH = 47, InputH = 26, ButtonH = 28, ListRowH = 24,
	ToggleW = 28, ToggleH = 16, ToggleKnob = 10, Knob = 11, PickerKnob = 8, TrackH = 9, TrackY = 24, TrackInset = 5,
	ChipH = 16, ValueChipH = 17, Swatch = 14, ChipGap = 2,
}

local Themes = {
	Blossom = {
		Background = RGB(42, 44, 52), Tab = RGB(48, 50, 58), Outline = RGB(65, 68, 80), Inline = RGB(56, 58, 68),
		Text = RGB(232, 234, 245), InactiveText = RGB(126, 130, 148), Accent = RGB(113, 159, 226), Element = RGB(54, 57, 68),
		Gradient = RGB(172, 187, 209), Shadow = RGB(0, 0, 0), HoveredElement = RGB(72, 77, 90),
	},
	Afterglow = {
		Background = RGB(34, 28, 25), Tab = RGB(30, 23, 20), Outline = RGB(60, 46, 38), Inline = RGB(42, 33, 29),
		Text = RGB(240, 232, 226), InactiveText = RGB(140, 122, 110), Accent = RGB(255, 145, 60), Element = RGB(49, 34, 27),
		Gradient = RGB(172, 167, 163), Shadow = RGB(0, 0, 0), HoveredElement = RGB(70, 51, 42),
	},
	Frostbite = {
		Background = RGB(22, 30, 38), Tab = RGB(16, 25, 32), Outline = RGB(42, 58, 72), Inline = RGB(27, 38, 47),
		Text = RGB(228, 240, 248), InactiveText = RGB(114, 136, 152), Accent = RGB(86, 219, 255), Element = RGB(28, 39, 52),
		Gradient = RGB(164, 172, 178), Shadow = RGB(0, 0, 0), HoveredElement = RGB(44, 60, 74),
	},
	Volt = {
		Background = RGB(24, 24, 20), Tab = RGB(18, 18, 14), Outline = RGB(54, 54, 40), Inline = RGB(32, 32, 26),
		Text = RGB(242, 242, 226), InactiveText = RGB(134, 134, 112), Accent = RGB(255, 250, 76), Element = RGB(32, 32, 26),
		Gradient = RGB(170, 170, 158), Shadow = RGB(0, 0, 0), HoveredElement = RGB(58, 58, 44),
	},
	Obsidian = {
		Background = RGB(16, 16, 18), Tab = RGB(12, 11, 14), Outline = RGB(44, 42, 52), Inline = RGB(24, 24, 29),
		Text = RGB(234, 232, 244), InactiveText = RGB(118, 114, 134), Accent = RGB(159, 109, 255), Element = RGB(24, 23, 31),
		Gradient = RGB(166, 164, 175), Shadow = RGB(0, 0, 0), HoveredElement = RGB(236, 240, 248),
	},
	["Sakura Drift"] = {
		Background = RGB(38, 28, 34), Tab = RGB(32, 23, 29), Outline = RGB(70, 50, 62), Inline = RGB(48, 35, 43),
		Text = RGB(248, 234, 242), InactiveText = RGB(150, 122, 138), Accent = RGB(255, 155, 205), Element = RGB(44, 46, 48),
		Gradient = RGB(176, 166, 172), Shadow = RGB(0, 0, 0), HoveredElement = RGB(77, 53, 67),
	},
	["Neon Mirage"] = {
		Background = RGB(22, 16, 34), Tab = RGB(17, 12, 28), Outline = RGB(54, 40, 82), Inline = RGB(32, 23, 48),
		Text = RGB(238, 232, 252), InactiveText = RGB(128, 114, 160), Accent = RGB(255, 86, 255), Element = RGB(30, 21, 46),
		Gradient = RGB(144, 163, 182), Shadow = RGB(0, 0, 0), HoveredElement = RGB(56, 39, 84),
	},
	["Copper Dust"] = {
		Background = RGB(39, 30, 25), Tab = RGB(34, 25, 20), Outline = RGB(72, 54, 42), Inline = RGB(49, 36, 28),
		Text = RGB(244, 232, 220), InactiveText = RGB(148, 124, 104), Accent = RGB(243, 152, 86), Element = RGB(51, 34, 22),
		Gradient = RGB(173, 164, 155), Shadow = RGB(0, 0, 0), HoveredElement = RGB(77, 56, 42),
	},
	Abyss = {
		Background = RGB(12, 20, 28), Tab = RGB(8, 15, 22), Outline = RGB(30, 48, 62), Inline = RGB(18, 30, 40),
		Text = RGB(222, 236, 246), InactiveText = RGB(100, 128, 148), Accent = RGB(52, 176, 238), Element = RGB(16, 28, 38),
		Gradient = RGB(158, 169, 176), Shadow = RGB(0, 0, 0), HoveredElement = RGB(32, 51, 67),
	},
	Porcelain = {
		Background = RGB(250, 248, 244), Tab = RGB(236, 234, 230), Outline = RGB(214, 212, 208), Inline = RGB(255, 255, 255),
		Text = RGB(44, 46, 54), InactiveText = RGB(140, 142, 150), Accent = RGB(133, 176, 255), Element = RGB(255, 255, 255),
		Gradient = RGB(214, 218, 226), Shadow = RGB(120, 120, 120), HoveredElement = RGB(255, 255, 255),
	},
	Graphite = {
		Background = RGB(32, 30, 30), Tab = RGB(40, 40, 40), Outline = RGB(58, 60, 62), Inline = RGB(42, 45, 46),
		Text = RGB(236, 236, 250), InactiveText = RGB(128, 128, 134), Accent = RGB(105, 159, 237), Element = RGB(44, 46, 46),
		Gradient = RGB(190, 190, 190), Shadow = RGB(0, 0, 0), HoveredElement = RGB(67, 70, 72),
	},
}
local ThemeOrder = { "Blossom", "Afterglow", "Frostbite", "Volt", "Obsidian", "Sakura Drift", "Neon Mirage", "Copper Dust", "Abyss", "Porcelain", "Graphite" }
local ThemeKeys = {
	{ "Background", "Background" }, { "Tab", "Tab" }, { "Outline", "Outline" }, { "Inline", "Inline" },
	{ "Text", "Text" }, { "Inactive Text", "InactiveText" }, { "Accent", "Accent" }, { "Element", "Element" },
	{ "Gradient", "Gradient" }, { "Shadow", "Shadow" }, { "Hovered Element", "HoveredElement" },
}
local Casings = { "Normal", "Lower Case", "Upper Case", "Bold Case" }
local Fonts = {
	Inter = INTER,
	["Builder Sans"] = "rbxasset://fonts/families/BuilderSans.json",
	Roboto = "rbxasset://fonts/families/Roboto.json",
	Montserrat = "rbxasset://fonts/families/Montserrat.json",
	["Source Sans Pro"] = "rbxasset://fonts/families/SourceSansPro.json",
	Ubuntu = "rbxasset://fonts/families/Ubuntu.json",
	Nunito = "rbxasset://fonts/families/Nunito.json",
	Arimo = "rbxasset://fonts/families/Arimo.json",
}
local FontOrder = { "Inter", "Builder Sans", "Roboto", "Montserrat", "Source Sans Pro", "Ubuntu", "Nunito", "Arimo" }
local WeightOrder = { "Regular", "Medium", "SemiBold", "Bold" }

local Current = table.clone(Themes.Blossom)
local Casing = "Normal"
local FontFamily = INTER
local BodyWeight = Enum.FontWeight.SemiBold

-------------------------------------------------------------------------------
-- Animator: one render-step loop driving springs. Retargeting keeps velocity,
-- so interrupted motion stays continuous, and it costs far less than TweenService.
-------------------------------------------------------------------------------

local Presets = {
	Fast = { W = 42, Z = 1 },      -- hover and colour feedback
	Knob = { W = 44, Z = 0.86 },   -- toggles and slider knobs
	Follow = { W = 34, Z = 1 },    -- things attached to the pointer
	Smooth = { W = 26, Z = 1 },    -- layout and popups
	Soft = { W = 19, Z = 1 },      -- page transitions, theme morphs
	Settle = { W = 24, Z = 0.8 },  -- small overshoot for reflow
}

local Active, Tracks, Jobs = {}, {}, {}
local EPS = { number = 0.0015, Color3 = 0.003, UDim2 = 0.4, Vector2 = 0.4 }

local function encode(v)
	local kind = typeof(v)
	if kind == "number" then return { v } end
	if kind == "Color3" then return { v.R, v.G, v.B } end
	if kind == "UDim2" then return { v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset } end
	if kind == "Vector2" then return { v.X, v.Y } end
	error("cannot animate " .. kind)
end

local function decode(kind, x)
	if kind == "number" then return x[1] end
	if kind == "Color3" then return Color3.new(math.clamp(x[1], 0, 1), math.clamp(x[2], 0, 1), math.clamp(x[3], 0, 1)) end
	if kind == "UDim2" then return Dim2(x[1], round(x[2]), x[3], round(x[4])) end
	return Vec2(round(x[1]), round(x[2]))
end

local function untrack(entry)
	entry.Dead = true
	local map = Tracks[entry.Target]
	if map and map[entry.Prop] == entry then
		map[entry.Prop] = nil
		if next(map) == nil then Tracks[entry.Target] = nil end
	end
end

local function animate(target, prop, goal, preset, opts)
	local map = Tracks[target]
	if not map then map = {}; Tracks[target] = map end
	local entry = map[prop]
	if not entry then
		local from = encode(target[prop])
		local vel = {}
		for i = 1, #from do vel[i] = 0 end
		entry = { Target = target, Prop = prop, Kind = typeof(goal), X = from, V = vel }
		map[prop] = entry
		table.insert(Active, entry)
	end
	entry.G, entry.Goal = encode(goal), goal
	entry.P = Presets[preset or "Smooth"]
	entry.Done = opts and opts.Done or nil
	entry.Step = opts and opts.Step or nil
end

local function snap(target, prop, value)
	local map = Tracks[target]
	local entry = map and map[prop]
	if entry then untrack(entry) end
	target[prop] = value
end

local function place(target, prop, value, animated, preset)
	if animated then animate(target, prop, value, preset) else snap(target, prop, value) end
end

local function stepAnimator(dt)
	dt = math.min(dt, 1 / 20)
	local cache = {}
	local i = 1
	while i <= #Active do
		local e = Active[i]
		if e.Dead then
			Active[i] = Active[#Active]
			Active[#Active] = nil
		else
			local c = cache[e.P]
			if not c then
				local w, z = e.P.W, e.P.Z
				local t = dt
				if z >= 1 then
					local k = math.exp(-w * t)
					c = { k * (1 + w * t), k * t, -k * w * w * t, k * (1 - w * t) }
				else
					local wd = w * math.sqrt(1 - z * z)
					local k, co, si = math.exp(-z * w * t), math.cos(wd * t), math.sin(wd * t)
					c = { k * (co + z * w * si / wd), k * si / wd, -k * w * w * si / wd, k * (co - z * w * si / wd) }
				end
				cache[e.P] = c
			end
			local x, v, g = e.X, e.V, e.G
			local eps, settled = EPS[e.Kind], true
			local velEps = eps * e.P.W
			for n = 1, #x do
				local d = x[n] - g[n]
				local nv = c[3] * d + c[4] * v[n]
				local nd = c[1] * d + c[2] * v[n]
				x[n], v[n] = g[n] + nd, nv
				local channelEps = (e.Kind == "UDim2" and n % 2 == 1) and 0.0005 or eps
				if math.abs(nd) > channelEps or math.abs(nv) > velEps then settled = false end
			end
			if settled then
				e.Target[e.Prop] = e.Goal
				if e.Step then e.Step(e.Goal) end
				local done = e.Done
				untrack(e)
				Active[i] = Active[#Active]
				Active[#Active] = nil
				if done then task.spawn(done) end
			else
				local value = decode(e.Kind, x)
				if value ~= e.Last then
					e.Last = value
					e.Target[e.Prop] = value
					if e.Step then e.Step(value) end
				end
				i += 1
			end
		end
	end
end

local FrameConnection
local sweepHover
local function ensureLoop()
	if FrameConnection then return end
	FrameConnection = RunService.RenderStepped:Connect(function(dt)
		stepAnimator(dt)
		for job in Jobs do job(dt) end
		sweepHover()
	end)
end

-------------------------------------------------------------------------------
-- Theme, casing and font registries
-------------------------------------------------------------------------------

local Bound, ByKey, Dynamic, Cased, NoFade = {}, {}, {}, {}, {}

local function resolve(source)
	if type(source) == "function" then return source() end
	return Current[source]
end

local function forget(inst)
	local bindings = Bound[inst]
	if bindings then
		for prop, source in bindings do
			if type(source) == "string" then
				local set = ByKey[source]
				if set then set[inst] = nil end
			end
		end
	end
	Bound[inst], Dynamic[inst], Cased[inst], Tracks[inst], NoFade[inst] = nil, nil, nil, nil, nil
end

local function bind(inst, prop, source)
	local bindings = Bound[inst]
	if not bindings then
		bindings = {}
		Bound[inst] = bindings
		inst.Destroying:Once(function() forget(inst) end)
	end
	bindings[prop] = source
	if type(source) == "string" then
		local set = ByKey[source]
		if not set then set = {}; ByKey[source] = set end
		set[inst] = prop
	else
		Dynamic[inst] = true
	end
	inst[prop] = resolve(source)
end

local function refresh(inst, preset)
	local bindings = Bound[inst]
	if not bindings then return end
	for prop, source in bindings do
		local value = resolve(source)
		if preset == false or typeof(value) == "ColorSequence" then
			snap(inst, prop, value)
		else
			animate(inst, prop, value, preset or "Fast")
		end
	end
end

local function applyCase(text)
	if Casing == "Lower Case" then return string.lower(text) end
	if Casing == "Upper Case" or Casing == "Bold Case" then return string.upper(text) end
	return text
end

local function fontOf(weight)
	if Casing == "Bold Case" then weight = Enum.FontWeight.Bold end
	return Font.new(FontFamily, weight or BodyWeight, Enum.FontStyle.Normal)
end

local function setText(inst, text, prop)
	prop = prop or "Text"
	local entry = Cased[inst]
	if not entry then entry = {}; Cased[inst] = entry end
	entry[prop] = text
	inst[prop] = applyCase(text)
end

local function applyTextSettings()
	for inst, entry in Cased do
		for prop, raw in entry do
			if prop == "Text" or prop == "PlaceholderText" then inst[prop] = applyCase(raw) end
		end
		inst.FontFace = fontOf(entry.Weight)
	end
end

local TEXT_CLASSES = { TextLabel = true, TextButton = true, TextBox = true }

local function new(class, props, parent)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		inst.BackgroundTransparency = 1
	end
	if class == "TextButton" then
		inst.AutoButtonColor = false
		inst.Text = ""
	end
	if TEXT_CLASSES[class] then
		if class ~= "TextButton" then Cased[inst] = {} end
		inst.FontFace = fontOf(nil)
		inst.TextSize = 13
		inst.TextXAlignment = Enum.TextXAlignment.Left
		inst.TextYAlignment = Enum.TextYAlignment.Top
	end
	local bg, fg, radius, border
	if props then
		for key, value in props do
			if key == "Bg" then bg = value
			elseif key == "Fg" then fg = value
			elseif key == "Radius" then radius = value
			elseif key == "Border" then border = value
			elseif key == "Weight" then
				Cased[inst].Weight = value
				inst.FontFace = fontOf(value)
			elseif (key == "Text" and class ~= "TextBox" or key == "PlaceholderText") and TEXT_CLASSES[class] then
				setText(inst, value, key)
			else
				inst[key] = value
			end
		end
	end
	if bg then
		if not (props and props.BackgroundTransparency) then inst.BackgroundTransparency = 0 end
		bind(inst, "BackgroundColor3", bg)
	end
	if fg then bind(inst, "TextColor3", fg) end
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = radius >= FULL and UDim.new(0.5, 0) or UDim.new(0, radius)
		corner.Parent = inst
	end
	if border then
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Thickness = 1
		bind(stroke, "Color", border)
		stroke.Parent = inst
	end
	if parent then inst.Parent = parent end
	return inst
end

-- Top-aligned text at a computed whole-pixel offset. Roblox blurs glyphs that land on half pixels,
-- which is what centred alignment produces when the free space is odd.
local function capOffset(rowH, size)
	local capHeight = round(size * 0.7)
	return math.ceil((rowH - capHeight) / 2 - round(size * 0.16))
end

local function label(parent, o)
	local size, rowH = o.TextSize or 12, o.RowH or Metrics.Row
	local x = o.X or 0
	return new("TextLabel", {
		Fg = o.Fg or "Text", Text = o.Text or "", TextSize = size, Weight = o.Weight, TextTruncate = o.Truncate,
		TextTransparency = o.TextTransparency, ZIndex = o.ZIndex,
		Position = Offset(x, (o.Y or 0) + capOffset(rowH, size)),
		Size = o.W and Offset(o.W, rowH) or Dim2(1, -x - (o.Right or 0), 0, rowH),
	}, parent)
end

-- Centres text inside a fixed width using its measured bounds, floored to a whole pixel.
local function centeredLabel(parent, width, o)
	o.Truncate = Enum.TextTruncate.AtEnd
	local text = label(parent, o)
	local y, rowH = text.Position.Y.Offset, o.RowH or Metrics.Row
	local function fit()
		-- The box keeps the full available width. Sizing a truncating label from its own
		-- bounds shrinks it further each time, because truncated text measures narrower.
		text.Size = Offset(width - 12, rowH)
		text.Position = Offset(floor((width - math.min(math.ceil(text.TextBounds.X), width - 12)) / 2), y)
	end
	text:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
	return text, function(newWidth)
		width = newWidth
		fit()
	end
end

local function addGradient(inst)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	bind(gradient, "Color", function() return ColorSequence.new(Color3.new(1, 1, 1), Current.Gradient) end)
	gradient.Parent = inst
	return gradient
end

-- Native UIShadow styles, fitted to the original: a CSS-like blur (2 sigma) with Spread split across both sides.
local Shadows = {
	Large = { Blur = 10, Spread = 0, Transparency = 0.3 },    -- window and popup windows
	PickerKnob = { Blur = 6, Spread = 6, Transparency = 0.5 }, -- colour picker knobs only
}

-- UIShadow is still rolling out, so clients without it simply draw no shadow.
local ShadowsAvailable = pcall(function() Instance.new("UIShadow"):Destroy() end)

local function addShadow(inst, style)
	if not ShadowsAvailable then return nil end
	local preset = Shadows[style]
	local shadow = Instance.new("UIShadow")
	shadow.BlurRadius = UDim.new(0, preset.Blur)
	shadow.Spread = Offset(preset.Spread, preset.Spread)
	shadow.Transparency = preset.Transparency
	bind(shadow, "Color", "Shadow")
	shadow.Parent = inst
	return shadow
end

local function fire(callback, ...)
	if callback then task.spawn(callback, ...) end
end

local function clamp01(n) return math.clamp(n, 0, 1) end

local function isClick(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

-- AbsolutePosition and GetMouseLocation use different origins whenever a top bar inset exists.
-- Offsetting by the ScreenGui's own AbsolutePosition puts the pointer in AbsolutePosition space.
local ScreenRef

local function mousePos()
	local location = UserInputService:GetMouseLocation()
	if ScreenRef then return location + ScreenRef.AbsolutePosition end
	return location
end

local function toLayer(point)
	return ScreenRef and point - ScreenRef.AbsolutePosition or point
end

local function inside(frame, point, margin)
	margin = margin or 0
	local p, s = frame.AbsolutePosition, frame.AbsoluteSize
	return point.X >= p.X - margin and point.X <= p.X + s.X + margin and point.Y >= p.Y - margin and point.Y <= p.Y + s.Y + margin
end

-- Polls once per rendered frame, so dragging costs one update per frame however fast the mouse reports.
local function beginDrag(onMove, onEnd, onFrame)
	local last
	local function job(dt)
		local point = mousePos()
		if not last or point ~= last then
			last = point
			if onMove then onMove(point) end
		end
		if onFrame then onFrame(point, dt) end
	end
	Jobs[job] = true
	local ended
	ended = UserInputService.InputEnded:Connect(function(input)
		if isClick(input) then
			ended:Disconnect()
			Jobs[job] = nil
			local point = mousePos()
			if onMove and point ~= last then onMove(point) end
			if onEnd then onEnd(point) end
		end
	end)
end

-- Roblox skips MouseLeave on fast movement and fires MouseEnter for covered objects, so hover
-- is confirmed against the pointer every frame instead of trusting those events alone.
local Focus
local HoverSet = {}

local function isShown(inst)
	local node = inst
	while node and node:IsA("GuiObject") do
		if not node.Visible then return false end
		node = node.Parent
	end
	return true
end

local function covered(inst, point)
	local win = Focus
	if not win then return false end
	local dropdown = win.OpenDropdown
	if dropdown then
		if inst:IsDescendantOf(dropdown.Panel) then return false end
		if inside(dropdown.Panel, point) then return true end
	end
	local popup = win.ActivePopup
	if popup and inside(popup.Frame, point) and not inst:IsDescendantOf(popup.Frame) then return true end
	if win.Search and win.Search.Open and not inst:IsDescendantOf(win.Search.Overlay) then return true end
	return false
end

local function hoverable(inst, onEnter, onLeave)
	local entered = false
	local function leave()
		if not entered then return end
		entered = false
		HoverSet[inst] = nil
		onLeave()
	end
	inst.MouseEnter:Connect(function()
		if entered or covered(inst, mousePos()) then return end
		entered = true
		HoverSet[inst] = leave
		onEnter()
	end)
	inst.MouseLeave:Connect(leave)
	inst.Destroying:Once(function() HoverSet[inst] = nil end)
end

function sweepHover()
	if next(HoverSet) == nil then return end
	local point = mousePos()
	for inst, leave in HoverSet do
		if not inside(inst, point) or not isShown(inst) or covered(inst, point) then leave() end
	end
end

-------------------------------------------------------------------------------
-- Fader: one animated alpha drives every transparency beneath a root
-------------------------------------------------------------------------------

local Fader = {}
Fader.__index = Fader

local function newFader(root)
	return setmetatable({ Root = root, Alpha = 1, Entries = nil }, Fader)
end

local function captureFade(root)
	local entries = {}
	local function add(inst, prop)
		-- A value that's still animating would be restored stale when the fade ends.
		if NoFade[inst] or (Tracks[inst] and Tracks[inst][prop]) then return end
		local base = inst[prop]
		if base < 1 then table.insert(entries, { inst, prop, base }) end
	end
	local function visit(inst)
		if inst:IsA("GuiObject") then
			if inst ~= root and not inst.Visible then return end
			add(inst, "BackgroundTransparency")
			if TEXT_CLASSES[inst.ClassName] then add(inst, "TextTransparency") end
			if inst:IsA("ImageLabel") then add(inst, "ImageTransparency") end
		elseif inst:IsA("UIStroke") or inst.ClassName == "UIShadow" then
			add(inst, "Transparency")
		end
		for _, child in inst:GetChildren() do visit(child) end
	end
	visit(root)
	return entries
end

function Fader:_apply(alpha)
	local entries = self.Entries
	if not entries then return end
	for _, e in entries do
		e[1][e[2]] = 1 - (1 - e[3]) * alpha
	end
end

function Fader:Show(onDone, preset)
	if not self.Entries then
		self.Entries = captureFade(self.Root)
		self.Alpha = 0
		self:_apply(0)
	end
	self.Root.Visible = true
	animate(self, "Alpha", 1, preset or "Smooth", {
		Step = function(value) self:_apply(value) end,
		Done = function()
			self.Entries = nil
			if onDone then onDone() end
		end,
	})
end

function Fader:Hide(onDone, preset)
	if not self.Entries then
		self.Entries = captureFade(self.Root)
		self.Alpha = 1
	end
	animate(self, "Alpha", 0, preset or "Fast", {
		Step = function(value) self:_apply(value) end,
		Done = function()
			self.Root.Visible = false
			self:_apply(1)
			self.Entries = nil
			if onDone then onDone() end
		end,
	})
end

-------------------------------------------------------------------------------
-- Icons: drawn from frames on a 16x16 grid, so no decals have to be uploaded
-- { kind, x, y, w, h, radius, rotation }   kind: f = fill, h = hole, r = ring
-------------------------------------------------------------------------------

local Icons = {
	target = { { "f", 0.5, 0.5, 15, 15, FULL }, { "h", 3, 3, 10, 10, FULL }, { "f", 4.8, 4.8, 6.4, 6.4, FULL } },
	bullet = { { "f", 1, 4, 3, 8, 1 }, { "f", 5, 4, 6, 8, 1 }, { "f", 8.2, 5.2, 5.6, 5.6, 1, 45 } },
	smile = {
		{ "f", 1, 1, 14, 14, FULL }, { "h", 4.4, 5, 2.6, 2.6, FULL }, { "h", 9, 5, 2.6, 2.6, FULL },
		{ "h", 4.6, 9.8, 6.8, 2, FULL },
	},
	globe = {
		{ "f", 1, 1, 14, 14, FULL }, { "h", 3, 3.2, 4.4, 3, FULL, -20 }, { "h", 8.2, 8, 4.6, 3.8, FULL, 20 },
		{ "h", 9.8, 2.8, 2.6, 2, FULL }, { "h", 3.4, 9.6, 2.6, 2.6, FULL },
	},
	bomb = { { "f", 1, 4, 11, 11, FULL }, { "f", 9.2, 2.8, 4, 3, 0.5, 45 }, { "f", 12.8, 0.8, 2.4, 2.4, FULL } },
	file = {
		{ "f", 3, 1, 10, 14, 1.5 }, { "h", 10.6, -0.8, 4.2, 4.2, 0, 45 }, { "h", 5.5, 7.5, 5, 1.1, 0 },
		{ "h", 5.5, 10.3, 5, 1.1, 0 },
	},
	gear = {
		{ "f", 6.5, 0.8, 3, 14.4, 0.6, 0 }, { "f", 6.5, 0.8, 3, 14.4, 0.6, 45 }, { "f", 6.5, 0.8, 3, 14.4, 0.6, 90 },
		{ "f", 6.5, 0.8, 3, 14.4, 0.6, 135 }, { "f", 2.6, 2.6, 10.8, 10.8, FULL }, { "h", 5.6, 5.6, 4.8, 4.8, FULL },
	},
	robot = {
		{ "f", 7.2, 2, 1.6, 3.5, 0 }, { "f", 6.4, 0.5, 3.2, 3.2, FULL }, { "f", 2.2, 5, 11.6, 9.4, 2 },
		{ "f", 0.2, 8, 1.4, 4, 0.5 }, { "f", 14.4, 8, 1.4, 4, 0.5 }, { "h", 4.6, 7.6, 2.5, 2.5, FULL },
		{ "h", 8.9, 7.6, 2.5, 2.5, FULL }, { "h", 5.4, 11.4, 5.2, 1.1, 0 },
	},
	wrench = {
		{ "f", 5.6, 4.2, 3.8, 12.6, 1.4, 45 }, { "f", 8.8, 0.8, 6.6, 6.6, FULL },
		{ "h", 11.4, -1.2, 3.2, 5.8, 0, 45 },
	},
	cube = {
		{ "f", 4, 1.1, 8, 13.8, 0, 0 }, { "f", 4, 1.1, 8, 13.8, 0, 60 }, { "f", 4, 1.1, 8, 13.8, 0, 120 },
		{ "h", 7.5, 8, 1, 6.6, 0, 0 }, { "h", 4.6, 2.6, 1, 6.8, 0, 120 }, { "h", 10.4, 2.6, 1, 6.8, 0, 60 },
	},
	search = { { "r", 2, 2, 9, 9, FULL, 0, 1.7 }, { "f", 9.6, 11.2, 5.6, 2, FULL, 45 } },
	user = { { "f", 5, 1, 6, 6, FULL }, { "f", 2.5, 8.5, 11, 6.5, 3 } },
	key = {
		{ "f", 1, 8.5, 7, 7, FULL }, { "f", 6.2, 5, 9, 2.2, 0.6, -45 }, { "f", 11.2, 4.6, 3.4, 2, 0.4, 45 },
		{ "h", 3.1, 10.6, 2.8, 2.8, FULL },
	},
	grip = { { "f", 5.5, 11.3, 11, 1.5, FULL, -45 }, { "f", 10.2, 12.7, 5.6, 1.5, FULL, -45 } },
	check = { { "f", 2, 8.4, 6.2, 2, FULL, 45 }, { "f", 5.2, 6.8, 10, 2, FULL, -45 } },
	layout = { { "f", 0.5, 1, 15, 4.5, 1 }, { "f", 0.5, 6.5, 7, 8.5, 1 }, { "f", 8.5, 6.5, 7, 8.5, 1 } },
	reset = { { "r", 2.6, 2.6, 10.8, 10.8, FULL, 0, 1.8 }, { "h", 9.5, 0.5, 6, 5.5, 0 }, { "f", 9.2, 1.2, 4.6, 4.6, 0.5, 45 } },
	eye = { { "r", 1, 3, 14, 10, FULL, 0, 1.6 }, { "f", 5.5, 5.5, 5, 5, FULL } },
	run = { { "f", 5.5, 1, 5, 5, FULL }, { "f", 4, 6, 8, 4, 2 }, { "f", 2.5, 9.5, 3.5, 5.5, 1.2, 20 }, { "f", 10, 9.5, 3.5, 5.5, 1.2, -20 } },
	logo = (function()
		local parts = { { "f", 0.6, 0.6, 14.8, 14.8, FULL } }
		for arm = 0, 2 do
			for step = 0, 3 do
				local degrees = arm * 120 + step * 42
				local angle, radius = math.rad(degrees), 6.3 - step * 1.45
				local cx, cy = 8 + math.cos(angle) * radius, 8 + math.sin(angle) * radius
				table.insert(parts, { "h", cx - 2, cy - 0.6, 4, 1.2, FULL, degrees + 118 })
			end
		end
		table.insert(parts, { "h", 7, 7, 2, 2, FULL })
		return parts
	end)(),
}

local function makeIcon(parent, name, size, color, hole, props)
	props = props or {}
	local root = new("Frame", { Name = "Icon", Size = Offset(size, size), Position = props.Position, AnchorPoint = props.AnchorPoint, ZIndex = props.ZIndex }, parent)
	local icon = { Root = root, Parts = {} }
	if type(name) == "string" and string.find(name, "rbxasset", 1, true) then
		local image = new("ImageLabel", { Size = Dim2(1, 0, 1, 0), Image = name }, root)
		bind(image, "ImageColor3", color)
		table.insert(icon.Parts, image)
	else
		local scale = size / 16
		for _, part in Icons[name] or Icons.cube do
			local kind, x, y, w, h, radius, rotation, thickness = table.unpack(part, 1, 8)
			local frame = new("Frame", {
				Position = UDim2.fromScale(x / 16, y / 16), Size = UDim2.fromScale(w / 16, h / 16),
				Rotation = rotation or 0, Radius = radius and radius > 0 and (radius >= FULL and FULL or math.max(1, round(radius * scale))) or nil,
			}, root)
			if kind == "r" then
				local stroke = new("UIStroke", { Thickness = (thickness or 1.5) * scale }, frame)
				bind(stroke, "Color", color)
				table.insert(icon.Parts, stroke)
			else
				frame.BackgroundTransparency = 0
				bind(frame, "BackgroundColor3", kind == "h" and hole or color)
				table.insert(icon.Parts, frame)
			end
		end
	end
	function icon.Update(preset)
		for _, part in icon.Parts do refresh(part, preset) end
	end
	return icon
end

-- Hover and press colours resolved through the theme, so a theme change can't strand a stale colour.
local function interactive(target, base, hover, press, handle)
	local state = { Hover = false, Press = false }
	local source = handle or target
	bind(target, "BackgroundColor3", function()
		if state.Press and press then return Current[press] end
		if state.Hover then return Current[hover or "HoveredElement"] end
		return Current[base]
	end)
	hoverable(source, function() state.Hover = true; refresh(target) end, function() state.Hover, state.Press = false, false; refresh(target) end)
	if source:IsA("GuiButton") then
		source.MouseButton1Down:Connect(function() state.Press = true; refresh(target) end)
		source.MouseButton1Up:Connect(function() state.Press = false; refresh(target) end)
	end
	return state
end

-------------------------------------------------------------------------------
-- Classes
-------------------------------------------------------------------------------

local Window, Tab, Section, Column = {}, {}, {}, {}
Window.__index, Tab.__index, Section.__index, Column.__index = Window, Tab, Section, Column

local function formatNumber(value, decimals)
	if decimals and decimals > 0 then return string.format("%." .. decimals .. "f", value) end
	return tostring(floor(value + 0.5))
end

local function keyName(key)
	if key == nil then return "-" end
	local short = {
		LeftShift = "LS", RightShift = "RS", LeftControl = "LC", RightControl = "RC", LeftAlt = "LA", RightAlt = "RA",
		MouseButton1 = "M1", MouseButton2 = "M2", MouseButton3 = "M3", Return = "Ent", Backspace = "Bk",
		One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
	}
	return short[key.Name] or key.Name
end

local function makeChip(parent, text, anchorRight, outerHeight)
	local height = (outerHeight or Metrics.ChipH) - 2
	local chip = new("Frame", {
		Bg = "Element", Radius = Metrics.Radius, Border = "Outline", Size = Offset(16, height),
		AnchorPoint = anchorRight and Vec2(1, 0) or nil,
	}, parent)
	addGradient(chip)
	local caption = label(chip, { Fg = "InactiveText", Text = text, TextSize = 11, X = 4, RowH = height })
	return chip, caption
end

-- Sizes a chip around its text. Widths given to onFit are outer widths, borders included.
local function fitChip(chip, text, minimum, onFit)
	local height = chip.Size.Y.Offset
	local function apply(bounds)
		local width = math.max((minimum or 2) - 2, bounds + 8)
		chip.Size = Offset(width, height)
		text.Position = Offset(floor((width - bounds) / 2), text.Position.Y.Offset)
		if onFit then onFit(width + 2) end
		return width
	end
	local function fit() apply(math.ceil(text.TextBounds.X)) end
	text:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
	return apply, fit
end

-- Click a slider amount to type a value; Enter or clicking away commits, anything non-numeric reverts.
local function makeEditable(chip, text, read, write, apply, fit)
	local height = chip.Size.Y.Offset
	local hit = new("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 2 }, chip)
	interactive(chip, "Element", nil, nil, hit)
	local editing = false
	local stroke = chip:FindFirstChildOfClass("UIStroke")
	bind(stroke, "Color", function() return editing and Current.Accent or Current.Outline end)
	local box = new("TextBox", {
		Fg = "Text", TextSize = 11, Visible = false, ZIndex = 3, ClearTextOnFocus = false,
		Position = Offset(4, capOffset(height, 11)), Size = Dim2(1, -8, 0, height),
	}, chip)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if editing then apply(math.ceil(box.TextBounds.X)) end
	end)
	hit.MouseButton1Click:Connect(function()
		editing = true
		refresh(stroke)
		box.Text = read()
		text.Visible, box.Visible = false, true
		box:CaptureFocus()
		box.CursorPosition = #box.Text + 1
		box.SelectionStart = 1
	end)
	box.FocusLost:Connect(function()
		if not editing then return end
		editing = false
		refresh(stroke)
		local number = tonumber(string.match(box.Text, "%-?%d*%.?%d+") or "")
		box.Visible, text.Visible = false, true
		if number then write(number) end
		fit()
	end)
end

-------------------------------------------------------------------------------
-- Column
-------------------------------------------------------------------------------

function Column:Layout(animated)
	local y = 0
	for _, section in self.Sections do
		section.Y = y
		if not section.Dragging and not section.Dropping then
			place(section.Root, "Position", Offset(0, y), animated, "Settle")
		end
		y += section.TotalH + Metrics.SectionGap
	end
	self.ContentH = math.max(0, y - Metrics.SectionGap)
	self.Scroll.CanvasSize = Offset(0, self.ContentH)
	self:ClampScroll()
end

function Column:ClampScroll()
	-- Uses the window's own height so it's right on the same frame as a resize.
	self.Target = math.clamp(self.Target, 0, math.max(0, self.ContentH - (self.Tab.Window.Height - Metrics.Pad * 2)))
end

function Column:ScrollTo(y)
	self.Target = y
	self:ClampScroll()
	animate(self.Scroll, "CanvasPosition", Vec2(0, self.Target), "Soft")
end

-------------------------------------------------------------------------------
-- Section
-------------------------------------------------------------------------------

function Section:Layout(animated)
	local y, any = Metrics.Pad, false
	for _, item in self.Items do
		if item.Visible then
			item.Y, any = y, true
			place(item.Frame, "Position", Offset(0, y), animated)
			y += item.Height + Metrics.Gap
		end
	end
	if any then y -= Metrics.Gap end
	self.CardH = y + Metrics.Pad
	self.TotalH = self.HeaderH + self.CardH
	place(self.Card, "Size", Dim2(1, -2, 0, self.CardH - 2), animated)
	if not self.Dragging then place(self.Root, "Size", Dim2(1, 0, 0, self.TotalH), animated) end
	if self.Column then self.Column:Layout(animated) end
end

function Section:_item(height, kind, name, indexed)
	local frame = new("Frame", { Size = Dim2(1, 0, 0, height) }, self.Body)
	local item = { Frame = frame, Height = height, Kind = kind, Name = name, Section = self, Slots = {}, Visible = true, Y = 0 }
	table.insert(self.Items, item)
	if name and indexed ~= false then table.insert(self.Window.Index, item) end
	self:Layout(false)
	return item
end

local function layoutSlots(item)
	local x = 0
	for _, slot in item.Slots do
		x += slot.Gap
		slot.Frame.Position = Dim2(1, -x - 1, 0, floor((Metrics.Row - slot.Height) / 2) + 1)
		x += slot.Width
	end
	if item.Label then item.Label.Size = Dim2(1, -(x + Metrics.Gap), 0, Metrics.Row) end
end

local function addSlot(item, frame, width, height, gap)
	local slot = { Frame = frame, Width = width, Height = height, Gap = #item.Slots == 0 and 0 or gap }
	frame.AnchorPoint = Vec2(1, 0)
	table.insert(item.Slots, slot)
	layoutSlots(item)
	return slot
end

local function attachKeybind(section, item, options)
	local win = section.Window
	local object = {
		Key = options.Key, Mode = options.Mode or "Toggle", Listening = false,
		OnPress = options.OnPress, OnRelease = options.OnRelease, Name = options.Name,
	}
	local chip, text = makeChip(item.Frame, keyName(object.Key))
	local button = new("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 2 }, chip)
	local slot = addSlot(item, chip, 18, Metrics.ChipH, Metrics.Gap + 2)
	fitChip(chip, text, 18, function(width)
		slot.Width = width
		layoutSlots(item)
	end)
	interactive(chip, "Element", nil, nil, button)
	bind(text, "TextColor3", function()
		if object.Listening then return Current.Accent end
		return Current.InactiveText
	end)
	function object.Refresh()
		setText(text, object.Listening and "..." or keyName(object.Key))
		refresh(text)
		if object.OnKeyChanged then object.OnKeyChanged() end
	end
	function object:Set(key)
		object.Key = key
		object.Refresh()
	end
	button.MouseButton1Click:Connect(function()
		object.Listening = true
		win.Listening = object
		object.Refresh()
	end)
	button.MouseButton2Click:Connect(function() win:OpenKeybindMenu(chip, object) end)
	object.Chip, object.Label = chip, text
	table.insert(win.Binds, object)
	return object
end

local function attachColor(section, item, options)
	local win = section.Window
	local color = {
		Value = options.Default or Color3.new(1, 1, 1), Alpha = options.Alpha or 0, Animation = "None",
		Callback = options.Callback, Flag = options.Flag,
	}
	local swatch = new("TextButton", {
		Size = Offset(Metrics.Swatch - 2, Metrics.Swatch - 2), Radius = Metrics.Radius, BackgroundTransparency = 0,
		BackgroundColor3 = color.Value, Border = "Outline",
	}, item.Frame)
	addSlot(item, swatch, Metrics.Swatch, Metrics.Swatch, Metrics.Gap + 2)
	color.Swatch = swatch
	function color:Set(value, alpha, silent)
		color.Value = value
		if alpha ~= nil then color.Alpha = alpha end
		swatch.BackgroundColor3 = value
		if win.Picker.Target == color and not win.Picker.Dragging then win.Picker.Sync() end
		if not silent then fire(color.Callback, value, color.Alpha) end
	end
	swatch.MouseButton1Click:Connect(function() win:OpenPicker(swatch, color) end)
	table.insert(win.Colors, color)
	return color
end

local function addInlineControls(section, item, options, name)
	local keybind, color
	if options.Color then
		color = attachColor(section, item, { Default = options.Color, Alpha = options.ColorAlpha, Callback = options.ColorCallback })
	end
	if options.Keybind ~= nil then
		keybind = attachKeybind(section, item, { Key = options.Keybind, Mode = options.KeybindMode, Name = options.KeybindName or name })
	end
	return keybind, color
end

-- Every element joins configs automatically under Tab/Section/Name unless NoSave is set.
local function register(section, object, options, item)
	local win = section.Window
	win.FlagOwners[item] = object
	if options.NoSave then return nil end
	local base = options.Flag or (section.Tab.Name .. "/" .. section.Name .. "/" .. tostring(options.Name or item.Kind))
	local flag, count = base, 1
	while win.Flags[flag] do
		count += 1
		flag = base .. "#" .. count
	end
	win.Flags[flag] = object
	object.Flag = flag
	return flag
end

function Section:Toggle(options)
	local win, name = self.Window, options.Name
	local item = self:_item(Metrics.Row, "Toggle", name)
	local toggle: any = { Value = options.Default == true, Item = item, Callback = options.Callback }
	local hit = new("TextButton", { Position = Offset(0, -3), Size = Dim2(1, 0, 1, 6) }, item.Frame)
	local hovering = false
	local text = label(item.Frame, {
		Text = name, Truncate = Enum.TextTruncate.AtEnd,
		Fg = function()
			if toggle.Value then return Current.Text end
			return hovering and Current.InactiveText:Lerp(Current.Text, 0.45) or Current.InactiveText
		end,
	})
	item.Label = text
	local track = new("Frame", {
		Bg = function() return toggle.Value and Current.Accent or Current.Element end,
		Size = Offset(Metrics.ToggleW - 2, Metrics.ToggleH - 2), Radius = FULL, Border = "Outline",
	}, item.Frame)
	addGradient(track)
	local knob = new("Frame", {
		Bg = function() return toggle.Value and Current.Text or Current.InactiveText end,
		Size = Offset(Metrics.ToggleKnob, Metrics.ToggleKnob), Radius = FULL,
	}, track)
	addSlot(item, track, Metrics.ToggleW, Metrics.ToggleH, 0)

	local function render(animated)
		local x = toggle.Value and Metrics.ToggleW - 2 - Metrics.ToggleKnob - 2 or 2
		place(knob, "Position", Offset(x, 2), animated, "Knob")
		local preset = animated and "Fast" or false
		refresh(track, preset); refresh(knob, preset); refresh(text, preset)
	end
	local function syncHotkey()
		if toggle.Keybind then win:SetHotkeyActive(toggle.Keybind, toggle.Value) end
	end

	function toggle:Set(value, silent)
		value = value == true
		if value == toggle.Value then return end
		toggle.Value = value
		render(true)
		syncHotkey()
		if not silent then fire(toggle.Callback, value) end
	end

	hoverable(hit, function()
		hovering = true
		refresh(text)
	end, function()
		hovering = false
		refresh(text)
	end)
	hit.MouseButton1Click:Connect(function() toggle:Set(not toggle.Value) end)

	local hotkeyName = options.KeybindName or (name == "Enabled" and self.Name) or name
	options.KeybindName = hotkeyName
	toggle.Keybind, toggle.Color = addInlineControls(self, item, options, hotkeyName)
	if toggle.Keybind then
		toggle.Keybind.OnPress = function()
			if toggle.Keybind.Mode == "Hold" then toggle:Set(true) else toggle:Set(not toggle.Value) end
		end
		toggle.Keybind.OnRelease = function()
			if toggle.Keybind.Mode == "Hold" then toggle:Set(false) end
		end
		toggle.Keybind.OnKeyChanged = syncHotkey
	end
	render(false)
	syncHotkey()
	local flag = register(self, toggle, options, item)
	if flag and toggle.Keybind then win.Flags[flag .. "/Key"] = toggle.Keybind end
	if flag and toggle.Color then win.Flags[flag .. "/Color"] = toggle.Color end
	return toggle
end

function Section:Label(options)
	local name = options.Name or options.Text
	local item = self:_item(Metrics.Row, "Label", name, false)
	local text = label(item.Frame, { Text = name, Truncate = Enum.TextTruncate.AtEnd })
	item.Label = text
	local object = { Item = item, Instance = text }
	function object:Set(value) setText(text, value) end
	object.Keybind, object.Color = addInlineControls(self, item, options, name)
	return object
end

function Section:Divider()
	local item = self:_item(Metrics.DividerH, "Divider", nil, false)
	new("Frame", { Bg = "Element", Position = Offset(1, 1), Size = Dim2(1, -2, 1, -2), Radius = FULL, Border = "Outline" }, item.Frame)
	return item
end

function Section:Keybind(options)
	local item = self:_item(Metrics.Row, "Keybind", options.Name)
	item.Label = label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local object = attachKeybind(self, item, { Key = options.Default, Mode = options.Mode, Name = options.Name, OnPress = options.Callback })
	object.Item = item
	register(self, object, options, item)
	return object
end

function Section:Colorpicker(options)
	local item = self:_item(Metrics.Row, "Colorpicker", options.Name, options.Indexed)
	item.Label = label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local object = attachColor(self, item, options)
	object.Item = item
	register(self, object, options, item)
	return object
end

local function trackWidth(win)
	return win.ColumnW - Metrics.Pad * 2 - 2
end

local function makeTrack(parent)
	local track = new("Frame", {
		Bg = "Element", Position = Offset(1, Metrics.TrackY + 1), Size = Dim2(1, -2, 0, Metrics.TrackH - 2),
		Radius = FULL, Border = "Outline",
	}, parent)
	addGradient(track)
	local fill = new("Frame", { Name = "Fill", Bg = "Accent", Radius = FULL, Size = Dim2(0, 0, 1, 0) }, track)
	addGradient(fill)
	local hit = new("TextButton", { Position = Offset(-4, Metrics.Row), Size = Dim2(1, 8, 0, Metrics.Row + 1), ZIndex = 4 }, parent)
	return track, fill, hit
end

local function makeKnob(track)
	return new("Frame", { Name = "Knob", Bg = "Text", Size = Offset(Metrics.Knob, Metrics.Knob), Radius = FULL, ZIndex = 3 }, track)
end

local function knobPixels(alpha, width)
	return round(Metrics.TrackInset + alpha * (width - Metrics.TrackInset * 2))
end

-- Pixel positions keep the knob centred exactly: the same overhang above and below the track.
local function placeKnob(knob, pixels, animated)
	place(knob, "Position", Offset(pixels - floor(Metrics.Knob / 2), floor((Metrics.TrackH - 2 - Metrics.Knob) / 2)), animated, "Follow")
end

local function alphaAt(track, point)
	local inset = Metrics.TrackInset
	return clamp01((point.X - track.AbsolutePosition.X - inset) / (track.AbsoluteSize.X - inset * 2))
end

function Section:Slider(options)
	local item = self:_item(Metrics.SliderH, "Slider", options.Name)
	local caption = label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local minimum, maximum = options.Min or 0, options.Max or 100
	local decimals, suffix = options.Decimals or 0, options.Suffix or ""
	local slider = { Value = minimum, Item = item, Callback = options.Callback }
	local chip, chipText = makeChip(item.Frame, "", true, Metrics.ValueChipH)
	chip.Position = Dim2(1, -1, 0, 0)
	local apply, fit = fitChip(chip, chipText, 24, function(width) caption.Size = Dim2(1, -(width + Metrics.Gap), 0, Metrics.Row) end)
	local track, fill, hit = makeTrack(item.Frame)
	local knob = makeKnob(track)

	local function render(animated)
		local alpha = maximum == minimum and 0 or (slider.Value - minimum) / (maximum - minimum)
		local pixels = knobPixels(alpha, trackWidth(self.Window))
		placeKnob(knob, pixels, animated)
		place(fill, "Size", Dim2(0, pixels, 1, 0), animated, "Follow")
	end

	function slider:Set(value, silent, animated)
		local step = 10 ^ -decimals
		value = math.clamp(floor(value / step + 0.5) * step, minimum, maximum)
		local changed = value ~= slider.Value
		slider.Value = value
		setText(chipText, formatNumber(value, decimals) .. suffix)
		render(animated ~= false)
		if changed and not silent then fire(slider.Callback, value) end
	end

	makeEditable(chip, chipText, function() return formatNumber(slider.Value, decimals) end, function(number) slider:Set(number) end, apply, fit)

	local function fromMouse(point)
		slider:Set(minimum + (maximum - minimum) * alphaAt(track, point))
	end
	hit.InputBegan:Connect(function(input)
		if not isClick(input) then return end
		fromMouse(mousePos())
		beginDrag(fromMouse)
	end)

	table.insert(self.Window.ResizeJobs, function() render(false) end)
	slider:Set(options.Default or minimum, true, false)
	register(self, slider, options, item)
	return slider
end

function Section:RangeSlider(options)
	local item = self:_item(Metrics.SliderH, "Range Slider", options.Name)
	local caption = label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local minimum, maximum = options.Min or 0, options.Max or 100
	local decimals, suffix = options.Decimals or 0, options.Suffix or ""
	local default = options.Default or { minimum, maximum }
	local range = { Value = { default[1], default[2] }, Item = item, Callback = options.Callback }
	local highChip, highText = makeChip(item.Frame, "", true, Metrics.ValueChipH)
	local lowChip, lowText = makeChip(item.Frame, "", true, Metrics.ValueChipH)
	highChip.Position = Dim2(1, -1, 0, 0)
	local highWidth, lowWidth = 24, 24
	local function layoutChips()
		lowChip.Position = Dim2(1, -(highWidth + Metrics.ChipGap + 1), 0, 0)
		caption.Size = Dim2(1, -(highWidth + lowWidth + Metrics.ChipGap + Metrics.Gap), 0, Metrics.Row)
	end
	local applyHigh, fitHigh = fitChip(highChip, highText, 24, function(width) highWidth = width; layoutChips() end)
	local applyLow, fitLow = fitChip(lowChip, lowText, 24, function(width) lowWidth = width; layoutChips() end)
	local track, fill, hit = makeTrack(item.Frame)
	local lowKnob, highKnob = makeKnob(track), makeKnob(track)

	local function alphaOf(value) return (value - minimum) / (maximum - minimum) end

	local function render(animated)
		local width = trackWidth(self.Window)
		local low, high = knobPixels(alphaOf(range.Value[1]), width), knobPixels(alphaOf(range.Value[2]), width)
		placeKnob(lowKnob, low, animated)
		placeKnob(highKnob, high, animated)
		place(fill, "Position", Dim2(0, low, 0, 0), animated, "Follow")
		place(fill, "Size", Dim2(0, high - low, 1, 0), animated, "Follow")
	end

	function range:Set(value, silent, animated)
		range.Value = { math.min(value[1], value[2]), math.max(value[1], value[2]) }
		setText(lowText, formatNumber(range.Value[1], decimals) .. suffix)
		setText(highText, formatNumber(range.Value[2], decimals) .. suffix)
		render(animated ~= false)
		if not silent then fire(range.Callback, range.Value) end
	end

	local function snapped(value)
		local step = 10 ^ -decimals
		return math.clamp(floor(value / step + 0.5) * step, minimum, maximum)
	end

	makeEditable(lowChip, lowText, function() return formatNumber(range.Value[1], decimals) end, function(number)
		range:Set({ math.min(snapped(number), range.Value[2]), range.Value[2] })
	end, applyLow, fitLow)
	makeEditable(highChip, highText, function() return formatNumber(range.Value[2], decimals) end, function(number)
		range:Set({ range.Value[1], math.max(snapped(number), range.Value[1]) })
	end, applyHigh, fitHigh)

	local active = 1
	local function valueAt(point)
		return snapped(minimum + (maximum - minimum) * alphaAt(track, point))
	end
	local function fromMouse(point)
		local value, nextValue = valueAt(point), { range.Value[1], range.Value[2] }
		if active == 1 then
			nextValue[1] = math.min(value, nextValue[2])
		else
			nextValue[2] = math.max(value, nextValue[1])
		end
		range:Set(nextValue)
	end
	hit.InputBegan:Connect(function(input)
		if not isClick(input) then return end
		local point = mousePos()
		local value = valueAt(point)
		active = math.abs(value - range.Value[1]) <= math.abs(value - range.Value[2]) and 1 or 2
		fromMouse(point)
		beginDrag(fromMouse)
	end)

	table.insert(self.Window.ResizeJobs, function() render(false) end)
	range:Set(range.Value, true, false)
	register(self, range, options, item)
	return range
end

-- The option list is its own floating panel above the UI, so opening it never moves the section.
local function buildDropdown(win, parent, options)
	local dropdown = {
		Options = options.Options or {}, Multi = options.Multi == true, Open = false,
		Value = options.Multi and {} or options.Default, Callback = options.Callback,
	}
	if options.Multi and options.Default then
		for _, value in options.Default do dropdown.Value[value] = true end
	end

	local input = new("TextButton", {
		Position = Offset(1, (options.Y or 0) + 1), Size = Dim2(1, -2, 0, Metrics.InputH - 2), Radius = Metrics.Radius, BackgroundTransparency = 0,
	}, parent)
	interactive(input, "Element")
	addGradient(input)
	local stroke = new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1 }, input)
	bind(stroke, "Color", function() return dropdown.Open and Current.Accent or Current.Outline end)
	local value = label(input, { Fg = "InactiveText", TextSize = 13, X = 7, RowH = Metrics.InputH - 2, Right = 28, Truncate = Enum.TextTruncate.AtEnd })
	makeIcon(input, "layout", 14, "InactiveText", "Element", { AnchorPoint = Vec2(1, 0), Position = Dim2(1, -5, 0, 5) })

	local panel = new("TextButton", { Bg = "Background", BackgroundTransparency = 1, Radius = Metrics.Radius, Visible = false, Size = Offset(10, 0) }, win.Dropdowns)
	local panelStroke = new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 1 }, panel)
	bind(panelStroke, "Color", "Outline")
	local list = new("ScrollingFrame", { Size = Dim2(1, 0, 1, 0), ScrollBarThickness = 0, CanvasSize = Offset(0, 0) }, panel)
	local rows, panelH, flipped = {}, 0, false
	local emptyText = label(panel, { Fg = "InactiveText", Text = options.Empty or "No options", TextSize = 13, X = 9, RowH = Metrics.ListRowH, Right = 8, TextTransparency = 1 })
	dropdown.Reveal = 0

	local function isSelected(option)
		if dropdown.Multi then return dropdown.Value[option] == true end
		return dropdown.Value == option
	end

	local function caption()
		if not dropdown.Multi then return dropdown.Value and tostring(dropdown.Value) or "None" end
		local names = {}
		for _, option in dropdown.Options do
			if dropdown.Value[option] then table.insert(names, tostring(option)) end
		end
		return #names > 0 and table.concat(names, ", ") or "None"
	end

	-- Selection, hover and the panel's reveal are separate numbers combined on every write.
	-- Nothing stores a transparency to restore later, so interrupted animations can't leave stale rows.
	local function applyRow(row)
		local reveal = dropdown.Reveal
		row.Button.BackgroundTransparency = 1 - math.max(row.Sel, row.Hov) * reveal
		row.Bar.BackgroundTransparency = 1 - row.Sel * reveal
		row.Text.TextTransparency = 1 - reveal
	end

	local function applyReveal()
		local reveal = dropdown.Reveal
		panel.BackgroundTransparency = 1 - reveal
		panelStroke.Transparency = 1 - reveal
		emptyText.TextTransparency = 1 - reveal
		for _, row in rows do applyRow(row) end
	end

	local function paint(animated)
		local preset = animated and "Fast" or false
		for _, row in rows do
			local selected = isSelected(row.Option)
			if animated then
				animate(row, "Sel", selected and 1 or 0, "Fast", { Step = function() applyRow(row) end })
			else
				snap(row, "Sel", selected and 1 or 0)
				applyRow(row)
			end
			place(row.Text, "Position", Offset(selected and 17 or 8, row.TextY), animated, "Smooth")
			refresh(row.Text, preset)
			refresh(row.Button, preset)
		end
		setText(value, caption())
	end

	local function rebuild()
		for _, row in rows do row.Button:Destroy() end
		rows = {}
		local count = #dropdown.Options
		for index, option in dropdown.Options do
			local row = { Option = option, Sel = 0, Hov = 0, Hovering = false }
			row.Button = new("TextButton", {
				Bg = function() return row.Hovering and Current.Inline or Current.Tab end,
				BackgroundTransparency = 1, Position = Offset(0, (index - 1) * Metrics.ListRowH), Size = Dim2(1, 0, 0, Metrics.ListRowH),
				Radius = (index == 1 or index == count) and Metrics.Radius or nil,
			}, list)
			row.Bar = new("Frame", { Bg = "Accent", BackgroundTransparency = 1, Position = Offset(7, 6), Size = Offset(2, 12) }, row.Button)
			row.Text = label(row.Button, {
				Text = tostring(option), X = 8, TextSize = 13, RowH = Metrics.ListRowH, Right = 18, Truncate = Enum.TextTruncate.AtEnd, TextTransparency = 1,
				Fg = function() return isSelected(option) and Current.Text or Current.InactiveText end,
			})
			row.TextY = row.Text.Position.Y.Offset
			local function step() applyRow(row) end
			hoverable(row.Button, function()
				row.Hovering = true
				refresh(row.Button)
				animate(row, "Hov", 1, "Fast", { Step = step })
			end, function()
				row.Hovering = false
				refresh(row.Button)
				animate(row, "Hov", 0, "Fast", { Step = step })
			end)
			row.Button.MouseButton1Click:Connect(function()
				if dropdown.Multi then
					dropdown.Value[option] = not dropdown.Value[option] or nil
					paint(true)
					fire(dropdown.Callback, dropdown.Value)
				else
					dropdown:Set(option)
					dropdown:Toggle(false)
				end
			end)
			table.insert(rows, row)
		end
		list.CanvasSize = Offset(0, count * Metrics.ListRowH)
		emptyText.Visible = count == 0
		paint(false)
	end

	local function measure()
		panelH = math.clamp(#dropdown.Options, 1, options.MaxRows or 10) * Metrics.ListRowH
	end

	-- Called each frame while open, so the panel stays attached while the page scrolls or the window moves.
	local function follow()
		local p, s = input.AbsolutePosition, input.AbsoluteSize
		local screen = win.Screen.AbsolutePosition.Y + win.Screen.AbsoluteSize.Y
		flipped = p.Y + s.Y + 6 + panelH > screen - 8 and p.Y - 6 - panelH > win.Screen.AbsolutePosition.Y + 8
		local goal = toLayer(Vec2(p.X, flipped and p.Y - 6 or p.Y + s.Y + 6))
		panel.AnchorPoint = flipped and Vec2(0, 1) or Vec2(0, 0)
		panel.Position = Offset(goal.X, goal.Y)
	end
	dropdown.Follow = follow

	function dropdown:Toggle(open)
		if open == nil then open = not dropdown.Open end
		if open == dropdown.Open then return end
		dropdown.Open = open
		refresh(stroke)
		local width = input.AbsoluteSize.X
		if open then
			if win.OpenDropdown and win.OpenDropdown ~= dropdown then win.OpenDropdown:Toggle(false) end
			win.OpenDropdown = dropdown
			measure()
			follow()
			panel.Visible = true
			panel.Size = Offset(width, panelH)
			animate(dropdown, "Reveal", 1, "Fast", { Step = applyReveal })
			local selectedIndex = not dropdown.Multi and table.find(dropdown.Options, dropdown.Value)
			local furthest = math.max(0, #dropdown.Options * Metrics.ListRowH - panelH)
			list.CanvasPosition = Vec2(0, selectedIndex and math.clamp(floor((selectedIndex - 1) * Metrics.ListRowH - (panelH - Metrics.ListRowH) / 2), 0, furthest) or 0)
			for index, row in rows do
				local y = (index - 1) * Metrics.ListRowH
				row.Button.Position = Offset(0, y + 6)
				task.delay(math.min(index, 10) * 0.012, function()
					if row.Button.Parent then place(row.Button, "Position", Offset(0, y), dropdown.Open, "Smooth") end
				end)
			end
		else
			if win.OpenDropdown == dropdown then win.OpenDropdown = nil end
			animate(dropdown, "Reveal", 0, "Fast", {
				Step = applyReveal,
				Done = function() panel.Visible = false end,
			})
		end
	end

	function dropdown:Set(newValue, silent)
		if dropdown.Multi then
			dropdown.Value = {}
			for _, option in newValue do dropdown.Value[option] = true end
		else
			dropdown.Value = newValue
		end
		paint(true)
		if not silent then fire(dropdown.Callback, dropdown.Multi and dropdown.Value or newValue) end
	end

	function dropdown:SetOptions(newOptions)
		dropdown.Options = newOptions
		rebuild()
		if dropdown.Open then
			measure()
			panel.Size = Offset(input.AbsoluteSize.X, panelH)
		end
	end

	dropdown.Input, dropdown.Panel = input, panel
	input.MouseButton1Click:Connect(function()
		-- The press that closes an open list must not reopen it on release.
		if win.DropdownClosedBy == input and os.clock() - win.DropdownClosedAt < 0.25 then return end
		dropdown:Toggle()
	end)
	rebuild()
	return dropdown
end

function Section:Dropdown(options)
	local item = self:_item(Metrics.DropdownH, "Dropdown", options.Name)
	label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd })
	options.Y = Metrics.DropdownH - Metrics.InputH
	local dropdown = buildDropdown(self.Window, item.Frame, options)
	dropdown.Item = item
	register(self, dropdown, options, item)
	return dropdown
end

function Section:Button(options)
	local item = self:_item(Metrics.ButtonH, "Button", options.Name)
	local win = self.Window
	local button = new("TextButton", { Position = Offset(1, 1), Size = Dim2(1, -2, 0, Metrics.ButtonH - 2), Radius = Metrics.Radius, Border = "Outline", BackgroundTransparency = 0 }, item.Frame)
	interactive(button, "Element", "HoveredElement", "Inline")
	addGradient(button)
	local _, setWidth = centeredLabel(button, trackWidth(win), { Text = options.Name, TextSize = 13, RowH = Metrics.ButtonH - 2 })
	table.insert(win.ResizeJobs, function() setWidth(trackWidth(win)) end)
	local object = { Item = item, Instance = button, Callback = options.Callback }
	button.MouseButton1Click:Connect(function() fire(object.Callback) end)
	return object
end

function Section:Textbox(options)
	local item = self:_item(Metrics.InputH, "Textbox", options.Name or options.Placeholder)
	local frame = new("Frame", { Bg = "Element", Position = Offset(1, 1), Size = Dim2(1, -2, 0, Metrics.InputH - 2), Radius = Metrics.Radius, Border = "Outline" }, item.Frame)
	addGradient(frame)
	local box = new("TextBox", {
		Fg = "Text", PlaceholderText = options.Placeholder or options.Name or "", Text = options.Default or "", TextSize = 13,
		Position = Offset(7, capOffset(Metrics.InputH - 2, 13)), Size = Dim2(1, -14, 0, 18), ClearTextOnFocus = false,
	}, frame)
	bind(box, "PlaceholderColor3", "InactiveText")
	local object = { Item = item, Instance = box, Value = box.Text, Callback = options.Callback }
	function object:Set(text, silent)
		box.Text = text
		object.Value = text
		if not silent then fire(object.Callback, text) end
	end
	local stroke = frame:FindFirstChildOfClass("UIStroke")
	local focused = false
	bind(stroke, "Color", function() return focused and Current.Accent or Current.Outline end)
	box.Focused:Connect(function() focused = true; refresh(stroke) end)
	box.FocusLost:Connect(function()
		focused = false
		refresh(stroke)
		object:Set(box.Text)
	end)
	register(self, object, options, item)
	return object
end

function Section:Listbox(options)
	local height = options.Height or 177
	local item = self:_item(height, "Listbox", options.Name, false)
	local frame = new("ScrollingFrame", {
		Bg = "Inline", Position = Offset(1, 1), Size = Dim2(1, -2, 0, height - 2), Radius = Metrics.Radius, Border = "Outline",
		ScrollBarThickness = 0, CanvasSize = Offset(0, 0),
	}, item.Frame)
	local listbox = { Options = {}, Value = nil, Item = item, Callback = options.Callback }
	local rows = {}
	local emptyText = label(frame, { Fg = "InactiveText", Text = options.Empty or "Nothing here yet", TextSize = 13, X = 10, Y = 2, RowH = Metrics.ListRowH, Right = 8 })

	local function paint(animated)
		local preset = animated and "Fast" or false
		for _, row in rows do
			local selected = listbox.Value == row.Option
			refresh(row.Text, preset)
			place(row.Text, "Position", Offset(selected and 17 or 8, row.TextY), animated, "Smooth")
			place(row.Bar, "BackgroundTransparency", selected and 0 or 1, animated, "Fast")
		end
	end

	function listbox:Set(value, silent)
		listbox.Value = value
		paint(true)
		if not silent then fire(listbox.Callback, value) end
	end

	function listbox:SetOptions(optionsList)
		for _, row in rows do row.Button:Destroy() end
		rows, listbox.Options = {}, optionsList
		for index, option in optionsList do
			local row = { Option = option }
			row.Button = new("TextButton", {
				Bg = "HoveredElement", BackgroundTransparency = 1, Position = Offset(2, 2 + (index - 1) * Metrics.ListRowH),
				Size = Dim2(1, -4, 0, Metrics.ListRowH), Radius = Metrics.SmallRadius,
			}, frame)
			NoFade[row.Button] = true
			row.Bar = new("Frame", { Bg = "Accent", BackgroundTransparency = 1, Position = Offset(6, 6), Size = Offset(2, 12) }, row.Button)
			row.Text = label(row.Button, {
				Text = option, X = 8, TextSize = 13, RowH = Metrics.ListRowH, Right = 18, Truncate = Enum.TextTruncate.AtEnd,
				Fg = function() return listbox.Value == option and Current.Text or Current.InactiveText end,
			})
			row.TextY = row.Text.Position.Y.Offset
			hoverable(row.Button, function() animate(row.Button, "BackgroundTransparency", 0, "Fast") end, function() animate(row.Button, "BackgroundTransparency", 1, "Fast") end)
			row.Button.MouseButton1Click:Connect(function() listbox:Set(option) end)
			table.insert(rows, row)
		end
		frame.CanvasSize = Offset(0, 4 + #optionsList * Metrics.ListRowH)
		emptyText.Visible = #optionsList == 0
		paint(false)
	end

	listbox:SetOptions(options.Options or {})
	return listbox
end

function Section:_beginDrag()
	if self.Dropping then return end
	local win, start = self.Window, mousePos()
	local grab = start - self.Root.AbsolutePosition
	local stroke = self.Card:FindFirstChildOfClass("UIStroke")
	local lifted, ghost, ghostFader = false, nil, nil

	local function slotPosition(column)
		return column.Scroll.AbsolutePosition + Vec2(0, self.Y - column.Scroll.CanvasPosition.Y)
	end

	local function targetFor(point)
		local page = self.Tab
		local left, right = page.Columns[1], page.Columns[2]
		local boundary = (left.Scroll.AbsolutePosition.X + left.Scroll.AbsoluteSize.X + right.Scroll.AbsolutePosition.X) / 2
		local column = point.X < boundary and left or right
		local current = table.find(column.Sections, self)
		local index = 1
		for position, other in column.Sections do
			if other ~= self then
				local middle = column.Scroll.AbsolutePosition.Y - column.Scroll.CanvasPosition.Y + other.Y + other.TotalH / 2
				-- A dead zone either side of each midpoint stops sections trading places repeatedly.
				local bias = (current and position < current) and -14 or 14
				if point.Y > middle + bias then index += 1 end
			end
		end
		return column, index
	end

	local function lift()
		lifted = true
		self.Dragging = true
		win:CloseFloating()
		local absolute, size = self.Root.AbsolutePosition, self.Root.AbsoluteSize
		local layer = toLayer(absolute)
		self.Root.Parent = win.DragLayer
		self.Root.Size = Offset(size.X, self.TotalH)
		self.Root.Position = Offset(layer.X, layer.Y)
		refresh(stroke)
		ghost = new("Frame", {
			Bg = "Accent", BackgroundTransparency = 0.92, Radius = Metrics.CardRadius, Border = "Accent",
			Position = Offset(layer.X, layer.Y), Size = Offset(size.X, self.TotalH), ZIndex = -1,
		}, win.DragLayer)
		ghostFader = newFader(ghost)
		ghost.Visible = false
		ghostFader:Show(nil, "Fast")
	end

	local function move(point)
		if not lifted then
			if (point - start).Magnitude < 5 then return end
			lift()
		end
		local goal = toLayer(point - grab)
		animate(self.Root, "Position", Offset(goal.X, goal.Y), "Follow")
		local column, index = targetFor(point)
		local current = table.find(column.Sections, self)
		if column ~= self.Column or current ~= index then
			local previous = self.Column
			table.remove(previous.Sections, table.find(previous.Sections, self))
			table.insert(column.Sections, math.min(index, #column.Sections + 1), self)
			self.Column = column
			if previous ~= column then previous:Layout(true) end
			column:Layout(true)
		end
	end

	local function frame(point)
		if not lifted then return end
		-- Scroll the column while the pointer rests near its top or bottom edge.
		local column = self.Column
		local scroll = column.Scroll
		local top, bottom = scroll.AbsolutePosition.Y, scroll.AbsolutePosition.Y + scroll.AbsoluteSize.Y
		if point.X >= scroll.AbsolutePosition.X and point.X <= scroll.AbsolutePosition.X + scroll.AbsoluteSize.X then
			if point.Y < top + 36 then column:ScrollTo(column.Target - 8)
			elseif point.Y > bottom - 36 then column:ScrollTo(column.Target + 8) end
		end
		local slot = toLayer(slotPosition(column))
		animate(ghost, "Position", Offset(slot.X, slot.Y), "Smooth")
	end

	beginDrag(move, function()
		if not lifted then return end
		local column = self.Column
		column:Layout(true)
		self.Dragging = false
		self.Dropping = true
		refresh(stroke)
		local goal = toLayer(slotPosition(column))
		local doomed = ghost
		ghostFader:Hide(function() doomed:Destroy() end)
		animate(self.Root, "Position", Offset(goal.X, goal.Y), "Smooth", {
			Done = function()
				self.Dropping = false
				self.Root.Parent = column.Scroll
				self.Root.Size = Dim2(1, 0, 0, self.TotalH)
				self.Root.Position = Offset(0, self.Y)
			end,
		})
	end, frame)
end

-------------------------------------------------------------------------------
-- Tab
-------------------------------------------------------------------------------

function Tab:Section(options)
	local win = self.Window
	local column = self.Columns[options.Side or 1]
	local headerH = options.Description and Metrics.HeaderDescH or Metrics.HeaderH
	local root = new("Frame", { Name = options.Name, Size = Dim2(1, 0, 0, headerH) }, column.Scroll)
	local header = new("TextButton", { Size = Dim2(1, 0, 0, headerH - 8) }, root)
	local hovering = false
	local titleColor = function() return hovering and Current.Text or Current.InactiveText end
	local icon = makeIcon(header, options.Icon or "cube", 16, titleColor, "Tab")
	local title = label(header, { Text = options.Name, X = 27, Fg = titleColor, Truncate = Enum.TextTruncate.AtEnd })
	if options.Description then
		label(header, { Fg = "InactiveText", Text = options.Description, TextSize = 11, RowH = 14, Y = 18, Truncate = Enum.TextTruncate.AtEnd })
	end
	local section
	local card = new("Frame", {
		Bg = "Inline", Active = true, Position = Offset(1, headerH + 1), Size = Dim2(1, -2, 0, 0),
		Radius = Metrics.CardRadius,
	}, root)
	local stroke = new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1 }, card)
	bind(stroke, "Color", function() return section and section.Dragging and Current.Accent or Current.Outline end)
	local body = new("Frame", { Position = Offset(Metrics.Pad - 1, -1), Size = Dim2(1, -(Metrics.Pad - 1) * 2, 1, 2) }, card)
	section = setmetatable({
		Window = win, Tab = self, Column = column, Name = options.Name, Root = root, Card = card, Body = body,
		Items = {}, HeaderH = headerH, TotalH = headerH, CardH = 0, Y = 0, Dragging = false, Dropping = false, Title = title,
	}, Section)
	table.insert(column.Sections, section)
	table.insert(win.Sections, section)
	hoverable(header, function() hovering = true; icon.Update(); refresh(title) end, function() hovering = false; icon.Update(); refresh(title) end)
	header.MouseButton1Down:Connect(function() section:_beginDrag() end)
	section:Layout(false)
	return section
end

-------------------------------------------------------------------------------
-- Window
-------------------------------------------------------------------------------

local function guiParent(screen)
	local ok = false
	if typeof(gethui) == "function" then
		ok = pcall(function() screen.Parent = gethui() end)
	end
	if not ok then
		ok = pcall(function() screen.Parent = game:GetService("CoreGui") end)
	end
	if not ok or not screen.Parent then
		screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
end

function Window:Category(name)
	local y = self.SidebarY + (self.SidebarHasTabs and Metrics.TabToCategory or 0)
	label(self.Sidebar, { Fg = "InactiveText", Text = name, TextSize = 9, X = Metrics.Pad, RowH = 12, Y = y - 6, W = 120 })
	self.SidebarY = y
	self.SidebarAfterCategory = true
end

function Window:Tab(options)
	local y = self.SidebarY + (self.SidebarAfterCategory and Metrics.CategoryToTab or Metrics.TabPitch)
	self.SidebarAfterCategory, self.SidebarHasTabs = false, true
	self.SidebarY = y

	local tab = setmetatable({ Window = self, Name = options.Name, Y = y - Metrics.TabH / 2 }, Tab)
	local button = new("TextButton", { Position = Offset(Metrics.Pad, tab.Y), Size = Offset(Metrics.TabW, Metrics.TabH), ZIndex = 2 }, self.Sidebar)
	tab.Button = button
	local hovering = false
	local isActive = function() return self.CurrentTab == tab end
	local color = function() return (isActive() or hovering) and Current.Text or Current.InactiveText end
	local hole = function() return isActive() and Current.Inline or Current.Background end
	tab.Icon = makeIcon(button, options.Icon or "cube", 16, color, hole, { Position = Offset(6, 6) })
	tab.Label = label(button, { Text = options.Name, X = 33, TextSize = 13, RowH = Metrics.TabH, Fg = color, Right = 6, Truncate = Enum.TextTruncate.AtEnd })
	tab.LabelY = tab.Label.Position.Y.Offset

	tab.Page = new("Frame", { Name = options.Name, Size = Dim2(1, 0, 1, 0), Visible = false }, self.Pages)
	tab.Columns = {}
	for index = 1, 2 do
		local scroll = new("ScrollingFrame", {
			Position = Offset(Metrics.Pad + (index - 1) * (self.ColumnW + Metrics.Pad), 0),
			Size = Dim2(0, self.ColumnW, 1, 0), ScrollBarThickness = 0, CanvasSize = Offset(0, 0),
			ScrollingEnabled = not UserInputService.MouseEnabled, ClipsDescendants = true,
		}, tab.Page)
		local column = setmetatable({ Scroll = scroll, Sections = {}, Target = 0, ContentH = 0, Tab = tab, ShowTop = false, ShowBottom = false }, Column)
		local function edge(position, rotation)
			local frame = new("Frame", { Bg = "Tab", BackgroundTransparency = 1, Position = position, Size = Offset(self.ColumnW, 14), ZIndex = 4 }, tab.Page)
			new("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new(1, 0) }, frame)
			return frame
		end
		local edgeX = Metrics.Pad + (index - 1) * (self.ColumnW + Metrics.Pad)
		column.FadeTop, column.FadeBottom = edge(Offset(edgeX, 0), 270), edge(Dim2(0, edgeX, 1, -14), 90)
		table.insert(self.Columns, column)
		tab.Columns[index] = column
	end

	local function paint()
		tab.Icon.Update()
		refresh(tab.Label)
		animate(tab.Label, "Position", Offset(hovering and not isActive() and 35 or 33, tab.LabelY), "Smooth")
	end
	tab.Paint = paint
	hoverable(button, function() hovering = true; paint() end, function() hovering = false; paint() end)
	button.MouseButton1Click:Connect(function() self:SelectTab(tab) end)
	table.insert(self.Tabs, tab)
	if not self.CurrentTab then self:SelectTab(tab, true) end
	return tab
end

function Window:SelectTab(tab, instant)
	if self.CurrentTab == tab then return end
	local previous = self.CurrentTab
	self.CurrentTab = tab
	self:CloseFloating()
	if previous then
		previous.Page.Visible = false
		previous.Paint()
	end
	tab.Page.Visible = true
	tab.Paint()
	self.Indicator.Visible = true
	place(self.Indicator, "Position", Offset(Metrics.Pad + 1, tab.Y + 1), not instant, "Soft")
	if not instant then
		self.Veil.BackgroundTransparency = 0
		animate(self.Veil, "BackgroundTransparency", 1, "Soft")
		tab.Page.Position = Offset(0, 10)
		animate(tab.Page, "Position", Offset(0, 0), "Soft")
	end
end

function Window:SetHotkeyActive(object, active)
	local entry = self.HotkeyEntries[object]
	local shouldShow = active and object.Key ~= nil
	if shouldShow and not entry then
		local frame = new("Frame", { Bg = "Background", Size = Offset(40, 24), Radius = Metrics.FloatRadius, Border = "Outline", Visible = false }, self.Hotkeys)
		new("Frame", { Bg = "Accent", Position = Offset(1, 5), Size = Offset(2, 14), Radius = Metrics.SmallRadius }, frame)
		local text = label(frame, { TextSize = 12, X = Metrics.Pad, RowH = 24, Weight = Enum.FontWeight.SemiBold })
		entry = { Frame = frame, Label = text, Fader = newFader(frame) }
		self.HotkeyEntries[object] = entry
		table.insert(self.HotkeyOrder, object)
		text:GetPropertyChangedSignal("TextBounds"):Connect(function()
			frame.Size = Offset(math.ceil(text.TextBounds.X) + Metrics.Pad * 2, 24)
		end)
		setText(text, (object.Name or "Key") .. " - " .. keyName(object.Key))
		frame.Size = Offset(math.ceil(text.TextBounds.X) + Metrics.Pad * 2, 24)
		frame.Position = Offset(-14, 33 * #self.HotkeyOrder + 1)
		entry.Fader:Show()
	elseif entry and shouldShow then
		setText(entry.Label, (object.Name or "Key") .. " - " .. keyName(object.Key))
		return
	elseif entry then
		self.HotkeyEntries[object] = nil
		table.remove(self.HotkeyOrder, table.find(self.HotkeyOrder, object))
		animate(entry.Frame, "Position", Offset(-14, entry.Frame.Position.Y.Offset), "Smooth")
		entry.Fader:Hide(function() entry.Frame:Destroy() end)
	else
		return
	end
	for index, key in self.HotkeyOrder do
		animate(self.HotkeyEntries[key].Frame, "Position", Offset(1, 33 * index + 1), "Settle")
	end
end

function Window:Notify(options)
	if type(options) == "string" then options = { Text = options } end
	local frame = new("Frame", { Bg = "Background", Size = Offset(60, 28), Radius = Metrics.FloatRadius, Border = "Outline", Visible = false }, self.Notifications)
	makeIcon(frame, options.Icon or "check", 14, function() return RGB(112, 205, 132) end, "Background", { Position = Offset(8, 7) })
	local text = label(frame, { Text = options.Text, TextSize = 12, X = 28, RowH = 28, W = 340, Truncate = Enum.TextTruncate.AtEnd })
	local entry: any = { Frame = frame, Fader = newFader(frame) }
	local function fit() frame.Size = Offset(math.min(math.ceil(text.TextBounds.X), 340) + 38, 28) end
	text:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
	table.insert(self.NotifyStack, 1, entry)
	local function stack()
		local count = #self.NotifyStack
		for index, item in self.NotifyStack do
			local y = (count - index) * 36
			if not item.Placed then
				item.Placed = true
				item.Frame.Position = Offset(-36, y)
			end
			animate(item.Frame, "Position", Offset(0, y), "Settle")
		end
	end
	function entry.Dismiss()
		if entry.Gone then return end
		entry.Gone = true
		table.remove(self.NotifyStack, table.find(self.NotifyStack, entry))
		animate(frame, "Position", Offset(-36, frame.Position.Y.Offset), "Smooth")
		entry.Fader:Hide(function() frame:Destroy() end)
		stack()
	end
	stack()
	entry.Fader:Show()
	-- Rapid actions shouldn't bury the screen.
	if #self.NotifyStack > 6 then self.NotifyStack[#self.NotifyStack].Dismiss() end
	task.delay(options.Duration or 3, entry.Dismiss)
end

function Window:ApplyTheme(name, silent)
	local theme = Themes[name]
	if not theme then return end
	for key, value in theme do Current[key] = value end
	self.ThemeName = name
	-- Off-screen pages take the new colours immediately, so only what's visible animates.
	local hidden = {}
	for _, tab in self.Tabs do
		if tab ~= self.CurrentTab then
			for _, inst in tab.Page:GetDescendants() do hidden[inst] = true end
		end
	end
	for inst in Bound do refresh(inst, not hidden[inst] and "Soft" or false) end
	for _, row in self.ThemeRows do row.Color:Set(Current[row.Key], nil, true) end
	if not silent then self:Notify(('Applied "%s" theme.'):format(name)) end
end

-- Dragging a theme colour would otherwise repaint hundreds of instances per mouse movement.
function Window:SetThemeColor(key, color)
	Current[key] = color
	self.PendingThemeKeys[key] = true
end

function Window:_flushThemeColors(dt)
	self.ThemeClock += dt
	if next(self.PendingThemeKeys) == nil or self.ThemeClock < 1 / 30 then return end
	self.ThemeClock = 0
	for key in self.PendingThemeKeys do
		local set = ByKey[key]
		if set then
			for inst, prop in set do snap(inst, prop, Current[key]) end
		end
		self.PendingThemeKeys[key] = nil
	end
	for inst in Dynamic do refresh(inst, false) end
end

function Window:SetCasing(name, silent)
	Casing = name
	applyTextSettings()
	if not silent then self:Notify(('Set casing to "%s".'):format(name)) end
end

function Window:SetFont(name)
	FontFamily = Fonts[name] or name
	applyTextSettings()
end

function Window:SetTextWeight(name)
	BodyWeight = Enum.FontWeight[name]
	applyTextSettings()
end

function Window:CloseFloating()
	if self.OpenDropdown then self.OpenDropdown:Toggle(false) end
	self:ClosePopup()
end

function Window:ClosePopup()
	local popup = self.ActivePopup
	if not popup then return end
	self.ActivePopup = nil
	self.LastPopupAnchor, self.LastPopupTime = popup.Anchor, os.clock()
	if popup.OnClose then popup.OnClose() end
	local position = popup.Frame.Position
	animate(popup.Frame, "Position", Offset(position.X.Offset, position.Y.Offset - 4), "Fast")
	popup.Fader:Hide()
end

function Window:_openPopup(popup, anchor, absolute)
	if self.LastPopupAnchor == anchor and os.clock() - self.LastPopupTime < 0.2 then return false end
	self:ClosePopup()
	local point = toLayer(absolute)
	local viewport, size = self.Screen.AbsoluteSize, popup.Frame.Size
	local x = math.clamp(floor(point.X), 8, math.max(8, viewport.X - size.X.Offset - 8))
	local y = math.clamp(floor(point.Y), 8, math.max(8, viewport.Y - size.Y.Offset - 8))
	popup.Anchor = anchor
	popup.Frame.Position = Offset(x, y - 6)
	animate(popup.Frame, "Position", Offset(x, y), "Settle")
	popup.Fader:Show()
	self.ActivePopup = popup
	return true
end

function Window:OpenKeybindMenu(chip, object)
	local menu = self.KeybindMenu
	menu.Target = object
	menu.Paint(false)
	local p, s = chip.AbsolutePosition, chip.AbsoluteSize
	self:_openPopup(menu, chip, Vec2(p.X, p.Y + s.Y + Metrics.Gap))
end

function Window:OpenPicker(swatch, color)
	local picker = self.Picker
	if self.LastPopupAnchor == swatch and os.clock() - self.LastPopupTime < 0.2 then return end
	local p, s = swatch.AbsolutePosition, swatch.AbsoluteSize
	picker.Target = color
	picker.Sync()
	self:_openPopup(picker, swatch, Vec2(p.X - 8, p.Y + s.Y + Metrics.Pad))
end

function Window:_clamped(target, x, y)
	local screen, size, anchor = self.Screen.AbsoluteSize, target.AbsoluteSize, target.AnchorPoint
	local keep = math.min(60, size.X)
	local left = math.clamp(x - anchor.X * size.X, keep - size.X, math.max(keep - size.X, screen.X - keep))
	local top = math.clamp(y - anchor.Y * size.Y, 0, math.max(0, screen.Y - 30))
	return Offset(round(left + anchor.X * size.X), round(top + anchor.Y * size.Y))
end

function Window:_modalPosition(offsetY)
	return Offset(floor((self.Width - 420) / 2), floor((self.Height - 340) / 2) + offsetY)
end

-- Sizes stay even so a centre anchor still lands on whole pixels.
local function evenClamp(value, minimum, maximum)
	local clamped = math.clamp(floor(value), minimum, math.max(minimum, maximum))
	return clamped - clamped % 2
end

-- The tab list and search box must both fit, however many tabs were added.
function Window:_minHeight()
	local needed = math.ceil(self.SidebarY + Metrics.TabH / 2 + Metrics.Gap + Metrics.SearchH + Metrics.Pad)
	return evenClamp(math.max(self.MinSize.Y, needed + needed % 2), 0, math.huge)
end

function Window:_applySize(width, height)
	self.Width, self.Height = width, height
	self.ColumnW = (width - Metrics.ContentX - Metrics.Pad * 3) / 2
	self.Holder.Size = Offset(width, height)
	for _, tab in self.Tabs do
		for index, column in tab.Columns do
			local x = Metrics.Pad + (index - 1) * (self.ColumnW + Metrics.Pad)
			column.Scroll.Position = Offset(x, 0)
			column.Scroll.Size = Dim2(0, self.ColumnW, 1, 0)
			column.FadeTop.Position, column.FadeTop.Size = Offset(x, 0), Offset(self.ColumnW, 14)
			column.FadeBottom.Position, column.FadeBottom.Size = Dim2(0, x, 1, -14), Offset(self.ColumnW, 14)
			column:ClampScroll()
			if column.Scroll.CanvasPosition.Y > column.Target then
				snap(column.Scroll, "CanvasPosition", Vec2(0, column.Target))
			end
		end
	end
	for _, job in self.ResizeJobs do job() end
	if self.Search and not self.Search.Open then self.Search.Modal.Position = self:_modalPosition(0) end
end

-- Resizes from code, keeping the window's top-left corner where it is.
function Window:SetSize(width, height)
	width = evenClamp(width, self.MinSize.X, math.huge)
	height = evenClamp(height, self:_minHeight(), math.huge)
	local position = self.Holder.Position
	snap(self.Holder, "Position", Offset(position.X.Offset + (width - self.Width) / 2, position.Y.Offset + (height - self.Height) / 2))
	self.Moved[self.Holder] = true
	self:_applySize(width, height)
end

function Window:_beginResize(axisX, axisY, onEnd)
	if self.Search.Open then return end
	self:CloseFloating()
	local start, startW, startH = mousePos(), self.Width, self.Height
	local minHeight = self:_minHeight()
	local position = self.Holder.Position
	local left, top = position.X.Offset - startW / 2, position.Y.Offset - startH / 2
	beginDrag(function(point)
		local delta, screen = point - start, self.Screen.AbsoluteSize
		local width = axisX == 1 and evenClamp(startW + delta.X, self.MinSize.X, screen.X - left - 4) or startW
		local height = axisY == 1 and evenClamp(startH + delta.Y, minHeight, screen.Y - top - 4) or startH
		if width == self.Width and height == self.Height then return end
		self.Moved[self.Holder] = true
		snap(self.Holder, "Position", Offset(left + width / 2, top + height / 2))
		self:_applySize(width, height)
	end, onEnd)
end

function Window:_buildResize()
	local hovering, resizing = 0, false
	local color = function() return (hovering > 0 or resizing) and Current.InactiveText or Current.Outline end
	local grip = makeIcon(self.Root, "grip", 12, color, "Tab", { AnchorPoint = Vec2(1, 1), Position = Dim2(1, -2, 1, -2), ZIndex = 15 })
	local function handle(name, position, size, anchor, axisX, axisY)
		local button = new("TextButton", { Name = name, AnchorPoint = anchor, Position = position, Size = size, ZIndex = 16 }, self.Root)
		hoverable(button, function() hovering += 1; grip.Update() end, function() hovering -= 1; grip.Update() end)
		button.MouseButton1Down:Connect(function()
			resizing = true
			grip.Update()
			self:_beginResize(axisX, axisY, function()
				resizing = false
				grip.Update()
			end)
		end)
		table.insert(self.ResizeHandles, button)
	end
	handle("ResizeRight", Dim2(1, 3, 0, 12), Dim2(0, 6, 1, -30), Vec2(1, 0), 1, 0)
	handle("ResizeBottom", Dim2(0, 12, 1, 3), Dim2(1, -30, 0, 6), Vec2(0, 1), 0, 1)
	handle("ResizeCorner", Dim2(1, 3, 1, 3), Offset(18, 18), Vec2(1, 1), 1, 1)
end

function Window:_makeDraggable(handle, target, allowed)
	handle.InputBegan:Connect(function(input)
		if not isClick(input) then return end
		local start, origin = mousePos(), target.Position
		if allowed and not allowed(start) then return end
		beginDrag(function(point)
			local delta = point - start
			if delta.Magnitude < 1 and not self.Moved[target] then return end
			self.Moved[target] = true
			animate(target, "Position", self:_clamped(target, origin.X.Offset + delta.X, origin.Y.Offset + delta.Y), "Follow")
		end)
	end)
end

-- Input can reach the window background through anything above it, so check the pointer directly.
function Window:_overControl(point)
	if self.Search.Open then return true end
	if self.OpenDropdown and inside(self.OpenDropdown.Panel, point) then return true end
	if self.ActivePopup and inside(self.ActivePopup.Frame, point) then return true end
	if inside(self.SearchButton, point) then return true end
	for _, handle in self.ResizeHandles do
		if inside(handle, point) then return true end
	end
	for _, tab in self.Tabs do
		if inside(tab.Button, point) then return true end
	end
	if self.CurrentTab then
		for _, column in self.CurrentTab.Columns do
			if inside(column.Scroll, point) then
				for _, section in column.Sections do
					if inside(section.Root, point) then return true end
				end
			end
		end
	end
	return false
end

function Window:_popupFrame(width, height)
	local wrapper = new("Frame", { Size = Offset(width, height), Visible = false, Active = true }, self.Popups)
	-- A button, so nothing beneath the popup can take the click.
	local body = new("TextButton", { Bg = "Background", Size = Dim2(1, 0, 1, 0), Radius = Metrics.PopupRadius, Border = "Outline" }, wrapper)
	addShadow(body, "Large")
	local controls = {}
	self:_makeDraggable(body, wrapper, function(point)
		for _, control in controls do
			if inside(control, point, 6) then return false end
		end
		return true
	end)
	return wrapper, body, controls
end

function Window:_buildKeybindMenu()
	local pad, gap, rowH = Metrics.Pad, Metrics.Gap, Metrics.InputH
	local width = 202
	local inner = width - pad * 2
	local half = (inner - gap) / 2
	local frame, body, controls = self:_popupFrame(width, pad * 2 + rowH * 2 + gap)
	local menu = { Frame = frame, Fader = newFader(frame), Target = nil }
	local pill = new("Frame", { Bg = "Accent", Size = Offset(half - 2, rowH - 2), Position = Offset(pad + half + gap + 1, pad + 1), Radius = Metrics.Radius, Border = "Outline" }, body)
	addGradient(pill)
	local onToggle = new("TextButton", { Position = Offset(pad, pad), Size = Offset(half, rowH), ZIndex = 2 }, body)
	centeredLabel(onToggle, half, { Text = "On Toggle", RowH = rowH })
	local onHold = new("TextButton", { Position = Offset(pad + half + gap, pad), Size = Offset(half, rowH), ZIndex = 2 }, body)
	centeredLabel(onHold, half, { Text = "On Hold", RowH = rowH })
	local reset = new("TextButton", { Position = Offset(pad + 1, pad + rowH + gap + 1), Size = Offset(inner - 2, rowH - 2), Radius = Metrics.Radius, Border = "Outline", BackgroundTransparency = 0 }, body)
	interactive(reset, "Element")
	addGradient(reset)
	table.insert(controls, onToggle)
	table.insert(controls, onHold)
	table.insert(controls, reset)
	local center = floor(inner / 2)
	makeIcon(reset, "reset", 14, "Text", "Element", { Position = Offset(center - 32, 5) })
	label(reset, { Text = "Reset", X = center - 12, RowH = rowH - 2, W = 50 })

	function menu.Paint(animated)
		local target = menu.Target
		if not target then return end
		local x = target.Mode == "Hold" and pad + half + gap or pad
		place(pill, "Position", Offset(x + 1, pad + 1), animated, "Knob")
	end
	onToggle.MouseButton1Click:Connect(function()
		if menu.Target then menu.Target.Mode = "Toggle"; menu.Paint(true) end
	end)
	onHold.MouseButton1Click:Connect(function()
		if menu.Target then menu.Target.Mode = "Hold"; menu.Paint(true) end
	end)
	reset.MouseButton1Click:Connect(function()
		if menu.Target then menu.Target:Set(nil) end
		self:ClosePopup()
	end)
	self.KeybindMenu = menu
end

function Window:_buildPicker()
	local pad, gap = Metrics.Pad, Metrics.Gap
	local width = 216
	local svW, svH, barW = width - pad * 3 - 12, 168, 12
	local alphaY = pad + svH + pad
	local labelY = alphaY + barW + pad
	local inputY = labelY + Metrics.Row + gap
	local frame, body, controls = self:_popupFrame(width, inputY + Metrics.InputH + pad)
	local picker = { Frame = frame, Fader = newFader(frame), Target = nil, H = 0, S = 0, V = 1, Alpha = 0, Dragging = false }

	local sv = new("Frame", { BackgroundTransparency = 0, Position = Offset(pad + 1, pad + 1), Size = Offset(svW - 2, svH - 2), Radius = Metrics.Radius, Border = "Outline" }, body)
	local white = new("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = Dim2(1, 0, 1, 0), Radius = Metrics.Radius }, sv)
	new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, white)
	local black = new("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(0, 0, 0), Size = Dim2(1, 0, 1, 0), Radius = Metrics.Radius }, sv)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, black)

	local function ringKnob(parent)
		local size = Metrics.PickerKnob
		local knob = new("Frame", { Name = "Knob", BackgroundTransparency = 0, AnchorPoint = Vec2(0.5, 0.5), Size = Offset(size, size), Radius = FULL, ZIndex = 3 }, parent)
		local ring = new("UIStroke", { Thickness = 2 }, knob)
		bind(ring, "Color", "Text")
		addShadow(knob, "PickerKnob")
		return knob
	end
	local svKnob = ringKnob(sv)
	picker.SVKnob = svKnob
	-- The knob's centre travels 6px inside each edge, matching the original.
	local INSET = (Metrics.PickerKnob + 4) / 2 - 1
	local function along(scale) return round(INSET - INSET * 2 * scale) end
	local function fromPointer(position, origin, length)
		return clamp01((position - origin - INSET) / (length - INSET * 2))
	end

	local hue = new("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Position = Offset(pad * 2 + svW + 1, pad + 1), Size = Offset(barW - 2, svH - 2), Radius = Metrics.Radius, Border = "Outline" }, body)
	local keys = {}
	for index = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV((index / 6) % 1, 1, 1)))
	end
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys) }, hue)
	local hueKnob = ringKnob(hue)

	local alphaBar = new("Frame", { Bg = "Background", Position = Offset(pad + 1, alphaY + 1), Size = Offset(width - pad * 2 - 2, barW - 2), Radius = Metrics.Radius, Border = "Outline" }, body)
	-- A CanvasGroup is the only container whose UICorner clips its children, so the square
	-- checker cells stay inside the rounded ends.
	local alphaClip = new("CanvasGroup", { Name = "AlphaClip", BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = Dim2(1, 0, 1, 0), Radius = Metrics.Radius }, alphaBar)
	for column = 0, 48 do
		for row = 0, 2 do
			if (column + row) % 2 == 1 then
				new("Frame", { BackgroundTransparency = 0, BackgroundColor3 = RGB(190, 190, 190), Position = Offset(column * 4, row * 4), Size = Offset(4, 4) }, alphaClip)
			end
		end
	end
	local alphaFill = new("Frame", { BackgroundTransparency = 0, Size = Dim2(1, 0, 1, 0) }, alphaClip)
	new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, alphaFill)
	local alphaKnob = ringKnob(alphaBar)

	label(body, { Text = "Animations", X = pad, Y = labelY })
	local holder = new("Frame", { Position = Offset(pad, inputY), Size = Offset(width - pad * 2, Metrics.InputH) }, body)
	for _, control in { sv, hue, alphaBar, holder } do table.insert(controls, control) end

	local function paint()
		local color = Color3.fromHSV(picker.H, picker.S, picker.V)
		local pure = Color3.fromHSV(picker.H, 1, 1)
		sv.BackgroundColor3 = pure
		svKnob.BackgroundColor3 = color
		svKnob.Position = Dim2(picker.S, along(picker.S), 1 - picker.V, along(1 - picker.V))
		hueKnob.Position = Dim2(0.5, 0, picker.H, along(picker.H))
		hueKnob.BackgroundColor3 = pure
		alphaFill.BackgroundColor3 = color
		alphaKnob.Position = Dim2(picker.Alpha, along(picker.Alpha), 0.5, 0)
		alphaKnob.BackgroundColor3 = color
	end

	local function commit()
		paint()
		if picker.Target then picker.Target:Set(Color3.fromHSV(picker.H, picker.S, picker.V), picker.Alpha) end
	end

	function picker.Sync()
		local target = picker.Target
		if not target then return end
		local h, s, v = target.Value:ToHSV()
		if s > 0 and v > 0 then picker.H = h end
		picker.S, picker.V, picker.Alpha = s, v, target.Alpha or 0
		paint()
		if picker.Animation then picker.Animation:Set(target.Animation or "None", true) end
	end

	-- Each hit area overhangs its control so knobs resting on an edge can still be grabbed.
	local function dragArea(area, knob, update)
		local hit = new("TextButton", { Position = Offset(-6, -6), Size = Dim2(1, 12, 1, 12), ZIndex = 5 }, area)
		hit.InputBegan:Connect(function(input)
			if not isClick(input) then return end
			picker.Dragging = true
			update(mousePos())
			beginDrag(update, function() picker.Dragging = false end)
		end)
	end
	dragArea(sv, svKnob, function(point)
		picker.S = fromPointer(point.X, sv.AbsolutePosition.X, sv.AbsoluteSize.X)
		picker.V = 1 - fromPointer(point.Y, sv.AbsolutePosition.Y, sv.AbsoluteSize.Y)
		commit()
	end)
	dragArea(hue, hueKnob, function(point)
		picker.H = math.min(fromPointer(point.Y, hue.AbsolutePosition.Y, hue.AbsoluteSize.Y), 0.9999)
		commit()
	end)
	dragArea(alphaBar, alphaKnob, function(point)
		picker.Alpha = fromPointer(point.X, alphaBar.AbsolutePosition.X, alphaBar.AbsoluteSize.X)
		commit()
	end)

	self.Picker = picker
	picker.Animation = buildDropdown(self, holder, {
		Options = { "None", "Rainbow", "Pulse" }, Default = "None", MaxRows = 3,
		Callback = function(value)
			if picker.Target then picker.Target.Animation = value end
		end,
	})
	picker.OnClose = function() picker.Animation:Toggle(false) end
end

function Window:_buildSearch()
	local width, height, pad = 420, 340, Metrics.Pad
	local overlay = new("TextButton", {
		BackgroundTransparency = 0.45, BackgroundColor3 = Color3.new(0, 0, 0), Size = Dim2(1, 0, 1, 0), Visible = false,
		ZIndex = 20, Radius = Metrics.WindowRadius,
	}, self.Root)
	local modal = new("TextButton", {
		Bg = "Background", Position = self:_modalPosition(0), Size = Offset(width, height), Radius = Metrics.WindowRadius, Border = "Outline",
	}, overlay)
	local title = label(modal, { Text = "Search", TextSize = 14, Weight = Enum.FontWeight.SemiBold, X = pad * 2, Y = pad + 2, RowH = 20 })
	local field = new("Frame", { Bg = "Inline", Position = Offset(pad * 2 + 1, 43), Size = Offset(width - pad * 4 - 2, 34), Radius = Metrics.PillRadius, Border = "Outline" }, modal)
	makeIcon(field, "search", 14, "InactiveText", "Inline", { Position = Offset(10, 10) })
	local box = new("TextBox", {
		Fg = "Text", PlaceholderText = "Type to search...", Position = Offset(34, capOffset(34, 13)), Size = Dim2(1, -45, 0, 20), ClearTextOnFocus = false,
	}, field)
	bind(box, "PlaceholderColor3", "InactiveText")
	local results = new("ScrollingFrame", {
		Position = Offset(pad * 2, 88), Size = Offset(width - pad * 4 + 6, height - 88 - pad), CanvasSize = Offset(0, 0),
		ScrollBarThickness = 2, ScrollBarImageTransparency = 0,
	}, modal)
	bind(results, "ScrollBarImageColor3", "Accent")

	local noResults = centeredLabel(modal, width, { Fg = "InactiveText", Text = "No results", Y = 170 })
	noResults.Visible = false
	local search = { Overlay = overlay, Modal = modal, Fader = newFader(overlay), Open = false, Rows = {}, Dirty = false, Box = box, Order = {} }

	local function goTo(entry)
		self:CloseSearch()
		local section = entry.Section or entry
		self:SelectTab(section.Tab)
		section.Column:ScrollTo(section.Y + (entry.Section and section.HeaderH + entry.Y or 0) - 40)
		if entry.Frame then
			local flash = new("Frame", {
				Bg = "Accent", BackgroundTransparency = 0.7, Position = Offset(-6, -3), Size = Dim2(1, 12, 1, 6), Radius = Metrics.Radius, ZIndex = 0,
			}, entry.Frame)
			task.delay(0.2, function()
				animate(flash, "BackgroundTransparency", 1, "Soft", { Done = function() flash:Destroy() end })
			end)
		end
	end

	local function retire(row)
		row.Retired = true
		row.Frame:Destroy()
	end

	local function makeRow(entry, name, sub, y)
		local frame = new("TextButton", {
			Bg = "HoveredElement", BackgroundTransparency = 1, Position = Offset(10, y), Size = Offset(width - pad * 4, 44), Radius = Metrics.Radius,
		}, results)
		NoFade[frame] = true
		local row = { Frame = frame, Y = y, Retired = false }
		row.Bar = new("Frame", { Bg = "Accent", BackgroundTransparency = 1, Position = Offset(4, 8), Size = Offset(3, 28), Radius = Metrics.SmallRadius }, frame)
		row.Name = label(frame, { Text = name, TextSize = 13, X = 14, Y = 5, RowH = 18, TextTransparency = 1, Right = 10, Truncate = Enum.TextTruncate.AtEnd })
		row.Sub = label(frame, { Fg = "InactiveText", Text = sub, TextSize = 11, X = 14, Y = 22, RowH = 16, TextTransparency = 1, Right = 10, Truncate = Enum.TextTruncate.AtEnd })
		hoverable(frame, function() animate(frame, "BackgroundTransparency", 0.4, "Fast") end, function() animate(frame, "BackgroundTransparency", 1, "Fast") end)
		frame.MouseButton1Click:Connect(function() goTo(entry) end)
		return row
	end

	-- Rows are matched to results and reused, so a keystroke only touches what actually changed.
	local function sync()
		local text = box.Text
		setText(title, text ~= "" and text or "Search")
		setText(self.SearchLabel, text ~= "" and text or "Search...")
		local wanted, order = {}, {}
		if text ~= "" then
			local needle = string.lower(text)
			local function add(entry, name, sub)
				if #order < 30 and name and string.find(string.lower(name), needle, 1, true) then
					wanted[entry] = true
					table.insert(order, { entry, name, sub })
				end
			end
			for _, section in self.Sections do
				add(section, section.Name, section.Tab.Name .. " / " .. section.Name .. "  \u{00B7}  Section")
			end
			for _, item in self.Index do
				add(item, item.Name, item.Section.Tab.Name .. " / " .. item.Section.Name .. "  \u{00B7}  " .. item.Kind)
			end
		end
		for entry, row in search.Rows do
			if not wanted[entry] then
				search.Rows[entry] = nil
				retire(row)
			end
		end
		local fresh = 0
		for index, data in order do
			local entry, y = data[1], (index - 1) * 48
			local row = search.Rows[entry]
			if row then
				row.Y = y
				animate(row.Frame, "Position", Offset(0, y), "Smooth")
			else
				row = makeRow(entry, data[2], data[3], y)
				search.Rows[entry] = row
				fresh += 1
				task.delay(math.min(fresh, 8) * 0.025, function()
					if row.Retired then return end
					animate(row.Frame, "Position", Offset(0, row.Y), "Smooth")
					animate(row.Bar, "BackgroundTransparency", 0, "Smooth")
					animate(row.Name, "TextTransparency", 0, "Smooth")
					animate(row.Sub, "TextTransparency", 0, "Smooth")
				end)
			end
		end
		results.CanvasSize = Offset(0, #order * 48)
		search.Order = order
		noResults.Visible = text ~= "" and #order == 0
	end

	box:GetPropertyChangedSignal("Text"):Connect(function() search.Dirty = true end)
	box.FocusLost:Connect(function(enterPressed)
		if UserInputService:IsKeyDown(Enum.KeyCode.Escape) then
			self:CloseSearch()
		elseif enterPressed then
			if search.Dirty then
				search.Dirty = false
				sync()
			end
			if search.Order[1] then goTo(search.Order[1][1]) end
		end
	end)
	overlay.MouseButton1Click:Connect(function() self:CloseSearch() end)
	search.Sync = sync
	self.Search = search
end

function Window:OpenSearch()
	local search = self.Search
	if search.Open then return end
	search.Open = true
	self:CloseFloating()
	search.Modal.Position = self:_modalPosition(10)
	animate(search.Modal, "Position", self:_modalPosition(0), "Smooth")
	search.Fader:Show()
	search.Box:CaptureFocus()
end

function Window:CloseSearch()
	local search = self.Search
	if not search.Open then return end
	search.Open = false
	search.Box:ReleaseFocus()
	animate(search.Modal, "Position", self:_modalPosition(7), "Fast")
	search.Fader:Hide()
end

function Window:SetVisible(visible)
	if self.Visible == visible then return end
	self.Visible = visible
	self:CloseFloating()
	self.ModalButton.Visible = visible
	if not self.Scale.Parent then
		if not visible then self.Scale.Scale = 1 end
		self.Scale.Parent = self.Holder
	end
	if visible then
		animate(self.Scale, "Scale", 1, "Smooth", {
			-- A UIScale is removed once idle so text is never resampled at rest.
			Done = function()
				if self.Visible then self.Scale.Parent = nil end
			end,
		})
		self.Fader:Show()
	else
		animate(self.Scale, "Scale", 0.97, "Fast")
		self.Fader:Hide()
	end
end

function Window:Toggle()
	self:SetVisible(not self.Visible)
end

local ConfigMemory = {}
local function configPath(name) return "Blossom/" .. name .. ".json" end

function Window:_serialize()
	local data = {}
	for flag, object in self.Flags do
		local value = object.Value
		if object.Swatch then
			value = { Color = object.Value:ToHex(), Alpha = object.Alpha }
		elseif object.Chip then
			value = { Key = object.Key and object.Key.Name or false, Mode = object.Mode }
		elseif object.Multi then
			local list = {}
			for option, enabled in object.Value do
				if enabled then table.insert(list, option) end
			end
			value = list
		end
		if value ~= nil then data[flag] = value end
	end
	return HttpService:JSONEncode(data)
end

function Window:_deserialize(json)
	local data = HttpService:JSONDecode(json)
	for flag, value in data do
		local object = self.Flags[flag]
		if object then
			if object.Swatch then
				object:Set(Color3.fromHex(value.Color), value.Alpha)
			elseif object.Chip then
				object.Mode = value.Mode or object.Mode
				local key = nil
				if value.Key then
					key = string.find(value.Key, "MouseButton", 1, true) and Enum.UserInputType[value.Key] or Enum.KeyCode[value.Key]
				end
				object:Set(key)
			else
				object:Set(value)
			end
		end
	end
end

function Window:ListConfigs()
	local names = {}
	if typeof(listfiles) == "function" and typeof(isfolder) == "function" and isfolder("Blossom") then
		for _, path in listfiles("Blossom") do
			local name = string.match(path, "([^/\\]+)%.json$")
			if name then table.insert(names, name) end
		end
	else
		for name in ConfigMemory do table.insert(names, name) end
	end
	table.sort(names)
	return names
end

function Window:SaveConfig(name)
	local json = self:_serialize()
	if typeof(writefile) == "function" then
		if typeof(isfolder) == "function" and not isfolder("Blossom") then makefolder("Blossom") end
		writefile(configPath(name), json)
	else
		ConfigMemory[name] = json
	end
end

function Window:LoadConfig(name)
	local json
	if typeof(readfile) == "function" and typeof(isfile) == "function" and isfile(configPath(name)) then
		json = readfile(configPath(name))
	else
		json = ConfigMemory[name]
	end
	if json then self:_deserialize(json); return true end
	return false
end

function Window:DeleteConfig(name)
	if typeof(delfile) == "function" and typeof(isfile) == "function" and isfile(configPath(name)) then
		delfile(configPath(name))
	end
	ConfigMemory[name] = nil
end

local AUTOLOAD_PATH = "Blossom/autoload.txt"
local AutoloadMemory

local function readAutoload()
	if typeof(readfile) == "function" and typeof(isfile) == "function" then
		return isfile(AUTOLOAD_PATH) and readfile(AUTOLOAD_PATH) or nil
	end
	return AutoloadMemory
end

local function writeAutoload(name)
	if typeof(writefile) ~= "function" then
		AutoloadMemory = name
	elseif name then
		if typeof(isfolder) == "function" and not isfolder("Blossom") then makefolder("Blossom") end
		writefile(AUTOLOAD_PATH, name)
	elseif typeof(delfile) == "function" and isfile(AUTOLOAD_PATH) then
		delfile(AUTOLOAD_PATH)
	end
end

function Window:BuildSettings(tab)
	local selected
	local saved = readAutoload()
	local autoloadOn, autoloadName = saved ~= nil, saved
	local autoloadList
	local profiles = tab:Section({ Name = "Profiles", Icon = "cube", Side = 1 })
	profiles:Label({ Name = "Configs" })
	local listbox = profiles:Listbox({ Height = 177, Empty = "No configs yet", Options = self:ListConfigs(), Callback = function(value) selected = value end })
	local nameBox = profiles:Textbox({ Placeholder = "Config name", NoSave = true })
	local function refreshList()
		local names = self:ListConfigs()
		listbox:SetOptions(names)
		autoloadList:SetOptions(names)
	end
	profiles:Button({ Name = "Create", Callback = function()
		local name = nameBox.Instance.Text
		if name == "" then self:Notify({ Text = "Enter a config name first." }); return end
		self:SaveConfig(name)
		refreshList()
		self:Notify(('Created "%s".'):format(name))
	end })
	profiles:Button({ Name = "Load", Callback = function()
		if selected and self:LoadConfig(selected) then self:Notify(('Loaded "%s".'):format(selected)) end
	end })
	profiles:Button({ Name = "Delete", Callback = function()
		if selected then
			self:DeleteConfig(selected)
			self:Notify(('Deleted "%s".'):format(selected))
			selected = nil
			refreshList()
		end
	end })
	profiles:Button({ Name = "Overwrite", Callback = function()
		if selected then
			self:SaveConfig(selected)
			self:Notify(('Overwrote "%s".'):format(selected))
		end
	end })

	local function storeAutoload() writeAutoload(autoloadOn and autoloadName or nil) end
	local autoload = tab:Section({ Name = "Autoload", Icon = "cube", Side = 1 })
	autoload:Toggle({ Name = "Load on start", Default = autoloadOn, NoSave = true, Callback = function(value)
		autoloadOn = value
		storeAutoload()
	end })
	autoloadList = autoload:Dropdown({ Name = "Config", Options = self:ListConfigs(), Default = saved, Empty = "No configs yet", NoSave = true, Callback = function(value)
		autoloadName = value
		storeAutoload()
	end })

	local theming = tab:Section({ Name = "Theming", Icon = "cube", Side = 2 })
	theming:Dropdown({ Name = "Theme", Options = ThemeOrder, Default = self.ThemeName, MaxRows = 11, NoSave = true, Callback = function(value) self:ApplyTheme(value) end })
	theming:Dropdown({ Name = "Casing", Options = Casings, Default = "Normal", NoSave = true, Callback = function(value) self:SetCasing(value) end })
	theming:Divider()
	for _, pair in ThemeKeys do
		local key = pair[2]
		local color = theming:Colorpicker({ Name = pair[1], Default = Current[key], NoSave = true, Callback = function(value) self:SetThemeColor(key, value) end })
		table.insert(self.ThemeRows, { Key = key, Color = color })
	end

	local menu = tab:Section({ Name = "Menu", Icon = "cube", Side = 2 })
	local menuBind = menu:Keybind({ Name = "Menu Key", Default = self.MenuKey, NoSave = true })
	menuBind.OnKeyChanged = function() self.MenuKey = menuBind.Key end
	menu:Toggle({ Name = "Watermark", Default = true, NoSave = true, Callback = function(value) self.Watermark.Visible = value end })
	menu:Toggle({ Name = "Hotkey List", Default = true, NoSave = true, Callback = function(value) self.Hotkeys.Visible = value end })
	menu:Dropdown({ Name = "Font", Options = FontOrder, Default = "Inter", NoSave = true, Callback = function(value) self:SetFont(value) end })
	menu:Dropdown({ Name = "Text Weight", Options = WeightOrder, Default = BodyWeight.Name, NoSave = true, Callback = function(value) self:SetTextWeight(value) end })

	if saved then
		task.defer(function()
			if self:LoadConfig(saved) then self:Notify(('Autoloaded "%s".'):format(saved)) end
		end)
	end
end

function Window:_buildWatermark(options)
	local player = Players.LocalPlayer
	local frame = new("Frame", { Bg = "Background", Size = Offset(298, 28), Radius = Metrics.FloatRadius, Border = "Outline", Active = true }, self.Screen)
	makeIcon(frame, "logo", 16, "Accent", "Background", { Position = Offset(8, 6) })
	local function text(value, size, weight)
		return label(frame, { Text = value, TextSize = size, Weight = weight, RowH = 28, W = 10 })
	end
	local function sep()
		return new("Frame", { Bg = "Outline", Position = Offset(0, 7), Size = Offset(1, 14) }, frame)
	end
	local first, firstSep = text(options.Script or "blossom.lua", 12, Enum.FontWeight.Medium), sep()
	local second, secondSep = text(options.Build or "release", 12, Enum.FontWeight.SemiBold), sep()
	local userIcon = makeIcon(frame, "user", 13, "Text", "Background")
	local third = text(("%s (@%s)"):format(player.DisplayName, player.Name), 11, Enum.FontWeight.SemiBold)
	local function layout()
		local x = 31
		for _, entry in { { first, firstSep }, { second, secondSep } } do
			local width = math.ceil(entry[1].TextBounds.X)
			entry[1].Size = Offset(width + 1, 28)
			entry[1].Position = Offset(x, entry[1].Position.Y.Offset)
			x += width + 8
			entry[2].Position = Offset(x, 7)
			x += 9
		end
		userIcon.Root.Position = Offset(x, 7)
		x += 20
		local width = math.ceil(third.TextBounds.X)
		third.Size = Offset(width + 1, 28)
		third.Position = Offset(x, third.Position.Y.Offset)
		frame.Size = Offset(x + width + Metrics.Pad, 28)
		self:_placeOverlays()
	end
	for _, entry in { first, second, third } do
		entry:GetPropertyChangedSignal("TextBounds"):Connect(layout)
	end
	self.Watermark = frame
	self.WatermarkLayout = layout
	self:_makeDraggable(frame, frame)
end

function Window:_buildHotkeys()
	local holder = new("Frame", { Size = Offset(200, 300) }, self.Screen)
	local head = new("Frame", { Bg = "Background", Position = Offset(1, 1), Size = Offset(88, 25), Radius = Metrics.FloatRadius, Border = "Outline", Active = true }, holder)
	makeIcon(head, "key", 14, "Accent", "Background", { Position = Offset(9, 5) })
	local text = label(head, { Text = "Hotkeys", TextSize = 12, Weight = Enum.FontWeight.SemiBold, X = 31, RowH = 25 })
	local function fit() head.Size = Offset(math.ceil(text.TextBounds.X) + 41, 25) end
	text:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
	self.Hotkeys = holder
	self:_makeDraggable(head, holder)
end

-- Everything anchored to the screen is placed at whole pixels, the main defence against blurry text.
function Window:_placeOverlays()
	local size = self.Screen.AbsoluteSize
	if size.X <= 0 then return end
	if not self.Moved[self.Holder] then self.Holder.Position = Offset(floor(size.X / 2), floor(size.Y / 2)) end
	if self.Watermark and not self.Moved[self.Watermark] then
		self.Watermark.Position = Offset(floor((size.X - self.Watermark.Size.X.Offset) / 2), size.Y - 44)
	end
	if self.Hotkeys and not self.Moved[self.Hotkeys] then self.Hotkeys.Position = Offset(14, floor((size.Y - 300) / 2)) end
end

function Window:Destroy()
	for _, connection in self.Connections do connection:Disconnect() end
	table.clear(Jobs)
	table.clear(HoverSet)
	for _, entry in Active do entry.Dead = true end
	table.clear(Active)
	table.clear(Tracks)
	if FrameConnection then
		FrameConnection:Disconnect()
		FrameConnection = nil
	end
	if Focus == self then Focus = nil end
	if ScreenRef == self.Screen then ScreenRef = nil end
	self.Screen:Destroy()
end

local Blossom = { Themes = Themes, ThemeOrder = ThemeOrder, Metrics = Metrics, Fonts = Fonts }

local LastWindow

function Blossom.new(options)
	options = options or {}
	local globalEnv = typeof(getgenv) == "function" and getgenv() or nil
	local previous = LastWindow or (globalEnv and globalEnv.__BlossomWindow)
	if previous then pcall(previous.Destroy, previous) end
	if options.Theme and Themes[options.Theme] then
		for key, value in Themes[options.Theme] do Current[key] = value end
	end
	if options.Font then FontFamily = Fonts[options.Font] or options.Font end
	local minSize = options.MinSize or Vec2(Metrics.MinWindowW, Metrics.MinWindowH)
	minSize = Vec2(minSize.X - minSize.X % 2, minSize.Y - minSize.Y % 2)
	local startSize = options.Size or Vec2(Metrics.WindowW, Metrics.WindowH)
	local startW, startH = evenClamp(startSize.X, minSize.X, math.huge), evenClamp(startSize.Y, minSize.Y, math.huge)
	local win = setmetatable({
		Width = startW, Height = startH, MinSize = minSize, ColumnW = (startW - Metrics.ContentX - Metrics.Pad * 3) / 2,
		ResizeJobs = {}, ResizeHandles = {},
		Title = options.Title or "Blossom", Tabs = {}, Sections = {}, Columns = {}, Index = {}, Binds = {}, Colors = {}, Flags = {},
		ThemeRows = {}, HotkeyEntries = {}, HotkeyOrder = {}, NotifyStack = {}, Connections = {}, Jobs = {}, Moved = {}, PendingThemeKeys = {}, FlagOwners = {},
		ThemeClock = 0, SidebarY = Metrics.FirstCategory, SidebarHasTabs = false, SidebarAfterCategory = false,
		Visible = true, ThemeName = options.Theme or "Blossom", MenuKey = options.MenuKey or Enum.KeyCode.RightShift,
		LastPopupTime = 0, DropdownClosedAt = 0,
	}, Window)
	ensureLoop()
	LastWindow, Focus = win, win
	if globalEnv then globalEnv.__BlossomWindow = win end

	local screen = new("ScreenGui", { Name = "Blossom", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100 })
	guiParent(screen)
	win.Screen = screen
	ScreenRef = screen

	local holder = new("Frame", {
		Name = "Window", AnchorPoint = Vec2(0.5, 0.5), Size = Offset(win.Width, win.Height), ZIndex = 10,
	}, screen)
	win.Holder = holder
	win.Scale = new("UIScale", { Scale = 0.97 })
	local root = new("Frame", { Bg = "Background", Active = true, Size = Dim2(1, 0, 1, 0), Radius = Metrics.WindowRadius, Border = "Outline" }, holder)
	addShadow(root, "Large")
	win.Root = root
	win.Fader = newFader(holder)
	-- A Modal button frees the cursor from first-person camera lock while the menu is open.
	win.ModalButton = new("TextButton", { Modal = true, Size = Offset(1, 1) }, holder)

	local sidebar = new("Frame", { Size = Dim2(0, Metrics.SidebarW, 1, 0) }, root)
	win.Sidebar = sidebar
	makeIcon(sidebar, "logo", 20, "Accent", "Background", { Position = Offset(Metrics.Pad * 2, 15) })
	label(sidebar, { Text = win.Title, TextSize = 16, Weight = Enum.FontWeight.Bold, X = 51, Y = 11, RowH = 28, W = 85 })
	win.Indicator = new("Frame", { Bg = "Inline", Size = Offset(Metrics.TabW - 2, Metrics.TabH - 2), Radius = Metrics.PillRadius, Border = "Outline", Visible = false }, sidebar)
	local searchButton = new("TextButton", {
		Position = Dim2(0, Metrics.Pad + 1, 1, -(Metrics.Pad + Metrics.SearchH) + 1), Size = Offset(Metrics.TabW - 2, Metrics.SearchH - 2), Radius = Metrics.PillRadius, Border = "Outline", BackgroundTransparency = 0,
	}, sidebar)
	interactive(searchButton, "Inline")
	win.SearchButton = searchButton
	makeIcon(searchButton, "search", 14, "InactiveText", "Inline", { Position = Offset(6, 6) })
	win.SearchLabel = label(searchButton, { Fg = "InactiveText", Text = "Search...", X = 30, RowH = Metrics.SearchH - 2, Right = 6 })
	searchButton.MouseButton1Click:Connect(function() win:OpenSearch() end)

	new("Frame", { Bg = "Outline", Position = Offset(Metrics.SidebarW, 0), Size = Dim2(0, 1, 1, 0) }, root)
	local content = new("Frame", { Bg = "Tab", Position = Offset(Metrics.ContentX, 0), Size = Dim2(1, -Metrics.ContentX, 1, 0), Radius = Metrics.WindowRadius }, root)
	new("Frame", { Name = "CornerPatch", Bg = "Tab", Size = Dim2(0, 12, 1, 0) }, content)
	win.Pages = new("Frame", {
		Name = "Pages", Position = Offset(0, Metrics.Pad), Size = Dim2(1, 0, 1, -Metrics.Pad * 2), ClipsDescendants = true,
	}, content)
	win.Veil = new("Frame", { Bg = "Tab", BackgroundTransparency = 1, Size = Dim2(1, 0, 1, 0), ZIndex = 5 }, win.Pages)

	win.DragLayer = new("Frame", { Name = "Drag", Size = Dim2(1, 0, 1, 0), ZIndex = 30 }, screen)
	win.Popups = new("Frame", { Name = "Popups", Size = Dim2(1, 0, 1, 0), ZIndex = 40 }, screen)
	win.Dropdowns = new("Frame", { Name = "Dropdowns", Size = Dim2(1, 0, 1, 0), ZIndex = 45 }, screen)
	win.Notifications = new("Frame", { Name = "Notifications", Position = Offset(16, 16), Size = Offset(400, 600), ZIndex = 50 }, screen)

	win:_buildWatermark(options)
	win:_buildHotkeys()
	win:_buildKeybindMenu()
	win:_buildPicker()
	win:_buildSearch()
	if options.Resizable ~= false then win:_buildResize() end
	win:_placeOverlays()
	win.WatermarkLayout()
	table.insert(win.Connections, screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() win:_placeOverlays() end))

	win:_makeDraggable(root, holder, function(point) return not win:_overControl(point) end)

	table.insert(win.Connections, UserInputService.InputBegan:Connect(function(input, processed)
		if isClick(input) then
			local point = mousePos()
			local dropdown = win.OpenDropdown
			local overDropdown = dropdown and inside(dropdown.Panel, point)
			if dropdown and not overDropdown then
				if inside(dropdown.Input, point) then
					win.DropdownClosedBy, win.DropdownClosedAt = dropdown.Input, os.clock()
				end
				dropdown:Toggle(false)
			end
			if win.ActivePopup and not overDropdown and not inside(win.ActivePopup.Frame, point, 6) then
				win:ClosePopup()
			end
		end
		local listening = win.Listening
		if listening then
			local isKey = input.UserInputType == Enum.UserInputType.Keyboard
			local isMouse = input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3
			if isKey or isMouse then
				win.Listening = nil
				listening.Listening = false
				if isKey and input.KeyCode == Enum.KeyCode.Escape then
					listening.Key = nil
				else
					listening.Key = isKey and input.KeyCode or input.UserInputType
				end
				listening.Refresh()
			elseif isClick(input) then
				win.Listening = nil
				listening.Listening = false
				listening.Refresh()
			end
			return
		end
		if processed then return end
		if input.KeyCode == win.MenuKey then win:Toggle() end
		for _, object in win.Binds do
			if object.Key and (object.Key == input.KeyCode or object.Key == input.UserInputType) and object.OnPress then
				object.OnPress()
			end
		end
	end))

	table.insert(win.Connections, UserInputService.InputEnded:Connect(function(input)
		for _, object in win.Binds do
			if object.Key and (object.Key == input.KeyCode or object.Key == input.UserInputType) and object.OnRelease then
				object.OnRelease()
			end
		end
	end))

	table.insert(win.Connections, UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseWheel or not win.Visible or win.Search.Open or not win.CurrentTab then return end
		local point = mousePos()
		local dropdown = win.OpenDropdown
		if dropdown then
			if inside(dropdown.Panel, point) then return end
			dropdown:Toggle(false)
		end
		for _, column in win.CurrentTab.Columns do
			if inside(column.Scroll, point) then
				column:ScrollTo(column.Target - input.Position.Z * 60)
			end
		end
	end))

	local clock, colorClock = 0, 0
	local function perFrame(dt)
		clock += dt
		colorClock += dt
		win:_flushThemeColors(dt)
		if win.OpenDropdown then win.OpenDropdown.Follow() end
		if win.Visible and win.CurrentTab then
			for _, column in win.CurrentTab.Columns do
				local y = column.Scroll.CanvasPosition.Y
				local showTop, showBottom = y > 1, y < column.ContentH - column.Scroll.AbsoluteSize.Y - 1
				if showTop ~= column.ShowTop then
					column.ShowTop = showTop
					animate(column.FadeTop, "BackgroundTransparency", showTop and 0 or 1, "Fast")
				end
				if showBottom ~= column.ShowBottom then
					column.ShowBottom = showBottom
					animate(column.FadeBottom, "BackgroundTransparency", showBottom and 0 or 1, "Fast")
				end
			end
		end
		if win.Search.Dirty then
			win.Search.Dirty = false
			win.Search.Sync()
		end
		if colorClock >= 1 / 30 then
			colorClock = 0
			for _, color in win.Colors do
				if color.Animation == "Rainbow" then
					local _, s, v = color.Value:ToHSV()
					color:Set(Color3.fromHSV((clock * 0.25) % 1, math.max(s, 0.5), math.max(v, 0.6)))
				elseif color.Animation == "Pulse" then
					local h, s = color.Value:ToHSV()
					color:Set(Color3.fromHSV(h, s, 0.65 + math.sin(clock * 4) * 0.35))
				end
			end
		end
	end
	Jobs[perFrame] = true
	table.insert(win.Jobs, perFrame)

	holder.Visible, win.Visible = false, false
	win.Watermark.Visible, win.Hotkeys.Visible = false, false
	task.defer(function()
		if win.Screen.Parent == nil then return end
		win:SetVisible(true)
		newFader(win.Watermark):Show()
		newFader(win.Hotkeys):Show()
	end)

	return win
end

return Blossom
end)()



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
