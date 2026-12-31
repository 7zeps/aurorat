--[=[
	Aurorat - Hypershot (100040622766961)

	Standalone Hypershot build using the game's entity/weapon protocol:
	silent aim, aimbot, ragebot, weapon exploits, entity ESP for players and
	NPC bots, world visuals, hit feedback and a Blossom interface.
]=]

-- Only run in Hypershot (main place and seasonal event sub-places).
local PLACE_IDS = {
	[100040622766961] = true,
	[17516596118] = true,
}
if not PLACE_IDS[game.PlaceId] then
	return warn("Aurorat: this build is for Hypershot only.")
end

-- Check for table that is shared between executions.
if not shared then
	return warn("No shared, no script.")
end

-- Detach a previous execution before it keeps driving the game.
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

-- Icons from icons.rest (Lucide mapped to Roblox asset IDs).
local IconAssets = {
	target = "rbxassetid://121091323240554",
	crosshair = "rbxassetid://83752373575368",
	skull = "rbxassetid://101060850237115",
	eye = "rbxassetid://127234874352422",
	layers = "rbxassetid://114499998778667",
	scan = "rbxassetid://125367266780285",
	palette = "rbxassetid://127369887384101",
	globe = "rbxassetid://125685532120024",
	settings = "rbxassetid://106205298246017",
	folder = "rbxassetid://77937190465422",
	folderOpen = "rbxassetid://112237915867403",
	folderSync = "rbxassetid://137088423628527",
	save = "rbxassetid://122894934359450",
	trash = "rbxassetid://94712995845562",
	download = "rbxassetid://109698732019071",
	upload = "rbxassetid://118488857289315",
	power = "rbxassetid://89331085993646",
	timer = "rbxassetid://120164083411828",
	type = "rbxassetid://70694319369829",
	volume = "rbxassetid://127607149758269",
	sliders = "rbxassetid://105166722651208",
	play = "rbxassetid://76386816441302",
	flask = "rbxassetid://115528123394259",
	box = "rbxassetid://117371753006597",
	image = "rbxassetid://114022611279795",
	monitor = "rbxassetid://70520152532392",
	swords = "rbxassetid://99199363807265",
	wrench = "rbxassetid://85345725497834",
	sparkles = "rbxassetid://105634041692696",
	layout = "rbxassetid://75056433029964",
	file = "rbxassetid://108499043987115",
	search = "rbxassetid://72296609649861",
	user = "rbxassetid://114567720540659",
	key = "rbxassetid://83474888140571",
	grip = "rbxassetid://88188569450143",
	check = "rbxassetid://86817768619372",
	reset = "rbxassetid://75086444429266",
	run = "rbxassetid://101118444346965",
	chevronDown = "rbxassetid://71457658246709",
	circleDot = "rbxassetid://122878673716704",
	smile = "rbxassetid://129431925610335",
	bomb = "rbxassetid://85112456002145",
}

local function makeIcon(parent, name, size, color, hole, props)
	props = props or {}
	local root = new("Frame", { Name = "Icon", Size = Offset(size, size), Position = props.Position, AnchorPoint = props.AnchorPoint, ZIndex = props.ZIndex }, parent)
	local icon = { Root = root, Parts = {} }
	local asset = type(name) == "string" and (IconAssets[name] or (string.find(name, "rbxasset", 1, true) and name or nil)) or nil
	if asset then
		local image = new("ImageLabel", {
			Size = Dim2(1, 0, 1, 0), BackgroundTransparency = 1, Image = asset, ScaleType = Enum.ScaleType.Fit,
		}, root)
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
	makeIcon(input, "chevronDown", 14, "InactiveText", "Element", { AnchorPoint = Vec2(1, 0), Position = Dim2(1, -5, 0, 5) })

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

function Window:Category(name, icon)
	local y = self.SidebarY + (self.SidebarHasTabs and Metrics.TabToCategory or 0)
	if icon then
		local art = makeIcon(self.Sidebar, icon, 11, "InactiveText", "Background", { Position = Offset(Metrics.Pad + 2, y - 5) })
		self.CategoryIcons = self.CategoryIcons or {}
		table.insert(self.CategoryIcons, art)
		label(self.Sidebar, { Fg = "InactiveText", Text = name, TextSize = 9, X = Metrics.Pad + 18, RowH = 12, Y = y - 6, W = 110 })
	else
		label(self.Sidebar, { Fg = "InactiveText", Text = name, TextSize = 9, X = Metrics.Pad, RowH = 12, Y = y - 6, W = 120 })
	end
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
	self.CasingName = name
	applyTextSettings()
	if not silent then self:Notify(('Set casing to "%s".'):format(name)) end
end

function Window:SetFont(name)
	FontFamily = Fonts[name] or name
	self.FontName = name
	applyTextSettings()
end

function Window:SetTextWeight(name)
	BodyWeight = Enum.FontWeight[name] or BodyWeight
	self.WeightName = name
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
local CONFIG_FOLDER = "aurorat recode/aurorat recode/settings/games/hypershot"
local CONFIG_SETTINGS_FOLDER = CONFIG_FOLDER
local function ensureFolder(path)
	if typeof(makefolder) ~= "function" or typeof(isfolder) ~= "function" then return end
	local current = ""
	for part in string.gmatch(path, "[^/]+") do
		current = current == "" and part or (current .. "/" .. part)
		if not isfolder(current) then pcall(makefolder, current) end
	end
end
local function ensureConfigFolders()
	ensureFolder("aurorat recode")
	ensureFolder("aurorat recode/aurorat recode")
	ensureFolder("aurorat recode/aurorat recode/settings")
	ensureFolder("aurorat recode/aurorat recode/settings/games")
	ensureFolder("aurorat recode/themes")
	ensureFolder("aurorat recode/assets")
	ensureFolder("aurorat recode/assets/ui")
	ensureFolder("aurorat recode/assets/icons")
	ensureFolder("aurorat recode/assets/audio")
	ensureFolder("aurorat recode/assets/hitsounds")
	ensureFolder("aurorat recode/assets/fonts")
	ensureFolder("aurorat recode/assets/ue")
	ensureFolder("aurorat recode/ue")
	ensureFolder("aurorat recode/ue/assets")
	ensureFolder("aurorat recode/custom")
	ensureFolder("aurorat recode/addons")
	ensureFolder(CONFIG_FOLDER)
	ensureFolder(CONFIG_SETTINGS_FOLDER)
end
ensureConfigFolders()
local function configPath(name) return CONFIG_SETTINGS_FOLDER .. "/" .. name .. ".json" end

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
	local meta = {
		theme = self.ThemeName,
		font = self.FontName,
		casing = self.CasingName,
		weight = self.WeightName,
		colors = {},
	}
	for _, pair in ThemeKeys do
		local value = Current[pair[2]]
		if typeof(value) == "Color3" then
			meta.colors[pair[2]] = value:ToHex()
		end
	end
	data.__meta = meta
	if type(self.SerializeExtra) == "function" then
		local ok, extra = pcall(self.SerializeExtra)
		if ok and type(extra) == "table" then
			data.__extra = extra
		end
	end
	return HttpService:JSONEncode(data)
end

function Window:_deserialize(json)
	local data = HttpService:JSONDecode(json)
	local meta = data.__meta
	local extra = data.__extra
	data.__meta = nil
	data.__extra = nil
	for flag, value in data do
		local object = self.Flags[flag]
		if object then
			pcall(function()
				if object.Swatch then
					if type(value) == "table" and type(value.Color) == "string" then
						object:Set(Color3.fromHex(value.Color), value.Alpha)
					end
				elseif object.Chip then
					if type(value) == "table" then
						object.Mode = value.Mode or object.Mode
						local key = nil
						if type(value.Key) == "string" then
							local mouseIndex = string.match(value.Key, "MouseButton(%d)")
							if mouseIndex then
								key = Enum.UserInputType["MouseButton" .. mouseIndex]
							else
								key = Enum.KeyCode[value.Key]
							end
						end
						object:Set(key)
					end
				elseif object.Multi then
					if type(value) == "table" then
						object:Set(value)
					end
				else
					object:Set(value)
				end
			end)
		end
	end
	if type(meta) == "table" then
		if type(meta.theme) == "string" and Themes[meta.theme] then
			self:ApplyTheme(meta.theme, true)
		end
		if type(meta.colors) == "table" then
			for key, hex in pairs(meta.colors) do
				if type(key) == "string" and type(hex) == "string" then
					local ok, color = pcall(Color3.fromHex, hex)
					if ok then
						Current[key] = color
					end
				end
			end
		end
		if type(meta.casing) == "string" then
			self:SetCasing(meta.casing, true)
		end
		if type(meta.weight) == "string" and Enum.FontWeight[meta.weight] then
			self:SetTextWeight(meta.weight)
		end
		if type(meta.font) == "string" then
			self:SetFont(meta.font)
		end
		if self.ThemeDropdown then self.ThemeDropdown:Set(self.ThemeName or "", true) end
		if self.CasingDropdown then self.CasingDropdown:Set(self.CasingName or "Normal", true) end
		if self.FontDropdown then self.FontDropdown:Set(self.FontName or "", true) end
		if self.WeightDropdown then self.WeightDropdown:Set(self.WeightName or "Normal", true) end
		for inst in Bound do
			refresh(inst, false)
		end
		for _, row in self.ThemeRows do
			row.Color:Set(Current[row.Key], nil, true)
		end
	end
	if type(self.DeserializeExtra) == "function" and type(extra) == "table" then
		pcall(self.DeserializeExtra, extra)
	end
end

function Window:CaptureDefaultConfig()
	self.DefaultConfig = self:_serialize()
end

function Window:UnloadConfig()
	if not self.DefaultConfig then
		return false
	end
	self:_deserialize(self.DefaultConfig)
	self.LoadedConfig = nil
	return true
end

function Window:ListConfigs()
	local names = {}
	if typeof(listfiles) == "function" and typeof(isfolder) == "function" and isfolder(CONFIG_SETTINGS_FOLDER) then
		for _, path in listfiles(CONFIG_SETTINGS_FOLDER) do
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
		ensureConfigFolders()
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

local AUTOLOAD_PATH = CONFIG_FOLDER .. "/autoload.txt"
local AutoloadMemory

local function readAutoload()
	local name
	if typeof(readfile) == "function" and typeof(isfile) == "function" then
		name = isfile(AUTOLOAD_PATH) and readfile(AUTOLOAD_PATH) or nil
	else
		name = AutoloadMemory
	end
	if type(name) == "string" then
		name = string.gsub(name, "^%s*(.-)%s*$", "%1")
		if name == "" then
			return nil
		end
		return name
	end
	return nil
end

local function writeAutoload(name)
	if typeof(writefile) ~= "function" then
		AutoloadMemory = name
	elseif name then
		ensureConfigFolders()
		writefile(AUTOLOAD_PATH, name)
	elseif typeof(delfile) == "function" and isfile(AUTOLOAD_PATH) then
		delfile(AUTOLOAD_PATH)
	end
end

function Window:BuildSettings(tab)
	local selected
	local saved = readAutoload()
	local autoloadOn, autoloadName = saved ~= nil, saved
	local autoloadList, autoloadToggle
	local profiles = tab:Section({ Name = "Profiles", Icon = "folder", Side = 1 })
	profiles:Label({ Name = "Configs" })
	local listbox = profiles:Listbox({ Height = 155, Empty = "No configs yet", Options = self:ListConfigs(), Callback = function(value) selected = value end })
	local nameBox = profiles:Textbox({ Placeholder = "Config name", NoSave = true })
	local function refreshList(selectName)
		local names = self:ListConfigs()
		listbox:SetOptions(names)
		if autoloadList then autoloadList:SetOptions(names) end
		if selectName then
			selected = selectName
			listbox:Set(selectName, true)
		end
	end
	profiles:Button({ Name = "Save Config", Callback = function()
		local name = string.gsub(nameBox.Instance.Text or "", "^%s*(.-)%s*$", "%1")
		if name == "" then self:Notify({ Text = "Enter a config name first." }); return end
		self:SaveConfig(name)
		self.LoadedConfig = name
		if autoloadOn and not autoloadName then
			autoloadName = name
			writeAutoload(name)
			if autoloadList then autoloadList:Set(name, true) end
		end
		refreshList(name)
		self:Notify(('Saved "%s".'):format(name))
	end })
	profiles:Button({ Name = "Load Config", Callback = function()
		if not selected then self:Notify({ Text = "Select a config first." }); return end
		if self:LoadConfig(selected) then
			self.LoadedConfig = selected
			self:Notify(('Loaded "%s".'):format(selected))
		end
	end })
	profiles:Button({ Name = "Unload Config", Callback = function()
		if self:UnloadConfig() then
			self:Notify({ Text = "Unloaded config." })
		else
			self:Notify({ Text = "No config to unload." })
		end
	end })
	profiles:Button({ Name = "Delete Config", Callback = function()
		if not selected then self:Notify({ Text = "Select a config first." }); return end
		self:DeleteConfig(selected)
		if autoloadName == selected then
			autoloadOn, autoloadName = false, nil
			writeAutoload(nil)
			if autoloadToggle then autoloadToggle:Set(false, true) end
			if autoloadList then autoloadList:Set(nil, true) end
		end
		self:Notify(('Deleted "%s".'):format(selected))
		selected = nil
		listbox:Set(nil, true)
		refreshList()
	end })
	profiles:Button({ Name = "Overwrite Config", Callback = function()
		if not selected then self:Notify({ Text = "Select a config first." }); return end
		self:SaveConfig(selected)
		self.LoadedConfig = selected
		self:Notify(('Overwrote "%s".'):format(selected))
	end })

	local autoload = tab:Section({ Name = "Autoload", Icon = "folderSync", Side = 1 })
	autoloadToggle = autoload:Toggle({ Name = "Auto Load", Default = autoloadOn, NoSave = true, Callback = function(value)
		autoloadOn = value
		if autoloadOn and not autoloadName then
			local names = self:ListConfigs()
			autoloadName = names[1]
			if autoloadList and autoloadName then autoloadList:Set(autoloadName, true) end
		end
		if autoloadOn and not autoloadName then
			autoloadOn = false
			autoloadToggle:Set(false, true)
			self:Notify({ Text = "Save a config first." })
		end
		writeAutoload(autoloadOn and autoloadName or nil)
	end })
	autoloadList = autoload:Dropdown({ Name = "Auto Load Config", Options = self:ListConfigs(), Default = saved, Empty = "No configs yet", NoSave = true, Callback = function(value)
		autoloadName = value
		if autoloadOn and autoloadName then writeAutoload(autoloadName) end
	end })
	autoload:Button({ Name = "Clear Autoload", Callback = function()
		autoloadOn, autoloadName = false, nil
		writeAutoload(nil)
		autoloadToggle:Set(false, true)
		autoloadList:Set(nil, true)
		self:Notify({ Text = "Cleared autoload config." })
	end })

	local theming = tab:Section({ Name = "Theming", Icon = "palette", Side = 2 })
	self.ThemeDropdown = theming:Dropdown({ Name = "Theme", Options = ThemeOrder, Default = self.ThemeName, MaxRows = 11, NoSave = true, Callback = function(value) self:ApplyTheme(value) end })
	self.CasingDropdown = theming:Dropdown({ Name = "Casing", Options = Casings, Default = "Normal", NoSave = true, Callback = function(value) self:SetCasing(value) end })
	theming:Divider()
	for _, pair in ThemeKeys do
		local key = pair[2]
		local color = theming:Colorpicker({ Name = pair[1], Default = Current[key], NoSave = true, Callback = function(value) self:SetThemeColor(key, value) end })
		table.insert(self.ThemeRows, { Key = key, Color = color })
	end

	local menu = tab:Section({ Name = "Menu", Icon = "sliders", Side = 2 })
	local menuBind = menu:Keybind({ Name = "Menu Key", Default = self.MenuKey, NoSave = true })
	menuBind.OnKeyChanged = function() self.MenuKey = menuBind.Key end
	menu:Toggle({ Name = "Watermark", Default = true, NoSave = true, Callback = function(value) self.Watermark.Visible = value end })
	menu:Toggle({ Name = "Hotkey List", Default = true, NoSave = true, Callback = function(value) self.Hotkeys.Visible = value end })
	self.FontDropdown = menu:Dropdown({ Name = "Menu Font", Options = FontOrder, Default = self.FontName or "Inter", NoSave = true, Callback = function(value) self:SetFont(value) end })
	self.WeightDropdown = menu:Dropdown({ Name = "Text Weight", Options = WeightOrder, Default = BodyWeight.Name, NoSave = true, Callback = function(value) self:SetTextWeight(value) end })

	self:CaptureDefaultConfig()
	if autoloadOn and autoloadName then
		task.defer(function()
			if self:LoadConfig(autoloadName) then
				self.LoadedConfig = autoloadName
				self:Notify(('Autoloaded "%s".'):format(autoloadName))
			end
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
		FontName = options.Font or "Inter", CasingName = "Normal", WeightName = BodyWeight.Name,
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
local userInputService = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local lightingService = game:GetService("Lighting")
local soundService = game:GetService("SoundService")
local guiService = game:GetService("GuiService")
local tweenService = game:GetService("TweenService")
local virtualInputManager = game:GetService("VirtualInputManager")
local workspaceService = workspace

local localPlayer = playersService.LocalPlayer

-- Module table.
local Aurorat = {
	gameName = "Hypershot",
	running = true,
	connections = {},
	hooks = {},
	drawings = {},
	guis = {},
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

-- Register a callback that undoes a feature when the script unloads.
---@param callback function
local function onCleanup(callback)
	Aurorat.cleanups[#Aurorat.cleanups + 1] = callback
end

-- Destroy every resource the script owns.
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
	pcall(function() runService:UnbindFromRenderStep("AuroratRender") end)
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
-- Hypershot modules
-----------------------------------------------------------------------------------------------

---Require a game module under game identity so executor globals stay hidden.
---@param moduleScript ModuleScript?
---@return table?
local function requireModule(moduleScript)
	if not moduleScript or not moduleScript:IsA("ModuleScript") then
		return nil
	end
	if setthreadidentity then
		pcall(setthreadidentity, 2)
	end
	local ok, result = pcall(require, moduleScript)
	if setthreadidentity then
		pcall(setthreadidentity, 8)
	end
	if ok then
		return result
	end
	return nil
end

local entityFolder = replicatedStorage:FindFirstChild("Entity")
local modulesFolder = replicatedStorage:FindFirstChild("Modules")

local EntityClient = requireModule(entityFolder and entityFolder:FindFirstChild("EntityClient"))
local EntityRender = requireModule(entityFolder and entityFolder:FindFirstChild("EntityRender"))
local EntityPrediction = requireModule(entityFolder and entityFolder:FindFirstChild("EntityPrediction"))
local EntityCodec = requireModule(entityFolder and entityFolder:FindFirstChild("EntityCodec"))
local ShotClient = requireModule(entityFolder and entityFolder:FindFirstChild("ShotClient"))
local WeaponSim = requireModule(entityFolder and entityFolder:FindFirstChild("WeaponSim"))
local GlobalStuff = requireModule(modulesFolder and modulesFolder:FindFirstChild("GlobalStuff"))
local skinModulesFolder = modulesFolder and modulesFolder:FindFirstChild("SkinModules")
local skinModuleScript = skinModulesFolder and skinModulesFolder:FindFirstChild("SkinModule")
local SkinModule = requireModule(skinModuleScript)
local GunSkins = requireModule(skinModuleScript and skinModuleScript:FindFirstChild("GunSkins"))
local abilitySimFolder = entityFolder and entityFolder:FindFirstChild("AbilitySim")
local AbilityClient = requireModule(entityFolder and entityFolder:FindFirstChild("AbilityClient"))
local AbilityCharges = requireModule(abilitySimFolder and abilitySimFolder:FindFirstChild("Charges"))
local movementSimFolder = entityFolder and entityFolder:FindFirstChild("MovementSim")
local Momentum = requireModule(entityFolder and entityFolder:FindFirstChild("Momentum"))
	or requireModule(movementSimFolder and movementSimFolder:FindFirstChild("Momentum"))
local playerGuiFolder = localPlayer:FindFirstChild("PlayerGui")
local firstPersonGuiFolder = playerGuiFolder and playerGuiFolder:FindFirstChild("FirstPersonGUI")
local actionHandlerFolder = firstPersonGuiFolder and firstPersonGuiFolder:FindFirstChild("ActionHandler")
local ActionHandler = requireModule(actionHandlerFolder)
local ToolActions = ActionHandler
if not (ToolActions and type(ToolActions.Equip) == "function") then
	ToolActions = requireModule(actionHandlerFolder and actionHandlerFolder:FindFirstChild("ToolActions"))
end
local KillPredictor = requireModule(playerGuiFolder and playerGuiFolder:FindFirstChild("KillPredictor", true))

local entityRemotes = replicatedStorage:FindFirstChild("EntityRemotes")

-----------------------------------------------------------------------------------------------
-- Constants
-----------------------------------------------------------------------------------------------

local PART_OPTIONS = {
	"Head",
	"UpperTorso",
	"LowerTorso",
	"HumanoidRootPart",
	"LeftUpperArm",
	"RightUpperArm",
	"LeftUpperLeg",
	"RightUpperLeg",
}

local WEAPON_FIELDS = {
	"Debounce",
	"Spread",
	"BaseSpread",
	"MaxCamRecoil",
	"MinCamRecoil",
	"MaxRotRecoil",
	"MinRotRecoil",
	"MaxTransRecoil",
	"MinTransRecoil",
}

local RECOIL_FIELDS = {
	"MaxCamRecoil",
	"MinCamRecoil",
	"MaxRotRecoil",
	"MinRotRecoil",
	"MaxTransRecoil",
	"MinTransRecoil",
}

local HIT_SOUNDS = {
	"AmongUs.mp3",
	"Bameware.mp3",
	"Bonk.mp3",
	"Bow.mp3",
	"Bubble.mp3",
	"Bubble2.mp3",
	"Cod.mp3",
	"CSGO.mp3",
	"Fairy1.mp3",
	"Fairy2.mp3",
	"Fatality.mp3",
	"Fatality2.mp3",
	"MarioCoins.mp3",
	"MinecraftXP.mp3",
	"Neverlose.mp3",
	"OSU.mp3",
	"RustHeadshot.mp3",
	"Skeet.mp3",
	"TF2Crit.mp3",
	"TF2Default.mp3",
}

local SHOOT_SOUNDS = {
	"Bow.mp3",
	"AmongUs.mp3",
	"CSGO.mp3",
	"TF2Default.mp3",
	"Bonk.mp3",
	"Cod.mp3",
}

local CHAM_MATERIALS = {}
for _, material in ipairs(Enum.Material:GetEnumItems()) do
	CHAM_MATERIALS[#CHAM_MATERIALS + 1] = material.Name
end

local RENDER_STEP_NAME = "AuroratRender"
local FOV_SPIN_DIRECTIONS = { "Clockwise", "CounterClockwise" }
local ESP_BOX_TYPES = { "Full", "Corner", "Horizontal", "Vertical" }
local RAGEBOT_STATUS_FONTS = {}
for _, fontItem in ipairs(Enum.Font:GetEnumItems()) do
	RAGEBOT_STATUS_FONTS[#RAGEBOT_STATUS_FONTS + 1] = fontItem.Name
end
table.sort(RAGEBOT_STATUS_FONTS)

-----------------------------------------------------------------------------------------------
-- State
-----------------------------------------------------------------------------------------------

local State = {
	-- Silent aim.
	silentAim = false,
	silentHitparts = { "Head" },
	silentFov = 150,
	silentFovThickness = 2,
	silentFovColor = Color3.fromRGB(255, 255, 255),
	silentFovFill = false,
	silentFovFillTransparency = 0.8,
	silentFovGradient = true,
	silentFovGradientStart = Color3.fromRGB(255, 60, 60),
	silentFovGradientEnd = Color3.fromRGB(60, 160, 255),
	silentFovSpin = true,
	silentFovSpinSpeed = 90,
	silentFovSpinDirection = "Clockwise",
	silentFovOutline = true,
	silentFovOutlineThickness = 2,
	silentFovOutlineColor = Color3.fromRGB(0, 0, 0),
	silentTeamCheck = true,
	silentMaxDistance = 400,
	magicBullet = false,

	-- Aimbot.
	aimbot = false,
	aimbotKeyDown = false,
	aimbotHitpart = "Head",
	aimbotFov = 200,
	aimbotSmoothing = 0.35,
	aimbotMaxDistance = 400,
	aimbotTeamCheck = true,
	aimbotVisibleCheck = false,

	-- Ragebot.
	ragebot = false,
	ragebotHitpart = "Head",
	ragebotRange = 300,
	ragebotTeamCheck = true,
	ragebotVisibleCheck = false,
	ragebotThroughWalls = true,

	-- Exploits.
	infiniteAmmo = false,
	rapidFire = false,
	rapidFireDelay = 0.035,
	noSpread = true,
	noRecoil = true,
	autoReload = false,
	noAbilityCooldown = false,
	noSlideCooldown = false,

	-- ESP.
	esp = false,
	espPlayers = true,
	espNPCs = true,
	espTeamCheck = false,
	espFont = "Code",
	espBox = true,
	espBoxType = "Full",
	espBoxColor = Color3.fromRGB(255, 255, 255),
	espBoxFilled = false,
	espBoxFilledGradient = true,
	espBoxGradientStart = Color3.fromRGB(255, 70, 70),
	espBoxGradientEnd = Color3.fromRGB(90, 140, 255),
	espBoxGradientTransparency = 0.6,
	espBoxGradientRotation = true,
	espBoxGradientAuto = true,
	espBoxGradientAngle = 45,
	espText = true,
	espName = true,
	espNameTeamCheck = false,
	espNameDisplayName = false,
	espNameColor = Color3.fromRGB(255, 255, 255),
	espStuds = true,
	espStudsColor = Color3.fromRGB(200, 200, 200),
	espTool = true,
	espToolColor = Color3.fromRGB(255, 210, 90),
	espBars = true,
	espHealth = true,
	espHealthLerp = true,
	espHealthOutline = true,
	espHealthColor1 = Color3.fromRGB(0, 255, 120),
	espHealthColor2 = Color3.fromRGB(255, 220, 0),
	espHealthColor3 = Color3.fromRGB(255, 50, 50),
	espArmor = true,
	espArmorLerp = true,
	espArmorOutline = true,
	espArmorColor1 = Color3.fromRGB(0, 140, 255),
	espArmorColor2 = Color3.fromRGB(90, 200, 255),
	espArmorColor3 = Color3.fromRGB(10, 10, 20),

	-- World visuals.
	ambientEnabled = false,
	ambientColor = Color3.fromRGB(150, 150, 150),
	outdoorAmbientEnabled = false,
	outdoorAmbientColor = Color3.fromRGB(150, 150, 150),
	fogEnabled = false,
	fogStart = 0,
	fogEnd = 1000,
	fogColor = Color3.fromRGB(128, 128, 128),
	removeFog = false,
	fullbright = false,

	-- Effects.
	hitSoundEnabled = false,
	hitSoundName = "CSGO.mp3",
	hitEffectEnabled = false,
	hitEffectVariant = "Explosion",
	hitChamsEnabled = false,
	hitChamsColor = Color3.fromRGB(255, 0, 0),
	hitChamsMaterial = Enum.Material.ForceField,
	damageNumbersEnabled = false,
	damageNumberStyle = "Phantom Forces",
	shootSoundEnabled = false,
	weaponSoundsEnabled = false,
	shootSoundName = "Bow.mp3",

	-- Skins / kill FX.
	skinChangerEnabled = true,
	weaponSkins = {},
	skinWeapon = nil,
	killVfxEnabled = true,
	killVfxName = "None",

	statusIndicator = true,
	ragebotStatusFont = "SciFi",
}

local runtime = {
	camera = nil,
	localModel = nil,
	silentTarget = nil,
	aimbotTarget = nil,
	ragebotTarget = nil,
	mouseIsDown = false,
	lastMouseEvent = 0,
	lastShotTime = 0,
	nextRagebotShot = 0,
	uiBlocked = false,
	status = "Idle",
}

local toolOriginals = setmetatable({}, { __mode = "k" })
local espEntries = {}
local trackedHealth = setmetatable({}, { __mode = "k" })
local sharedModuleRef = nil
local sharedTools = nil

-- Expose the runtime tables for inspection.
Aurorat.state = State
Aurorat.runtime = runtime

-----------------------------------------------------------------------------------------------
-- Drawing / GUI / sound helpers
-----------------------------------------------------------------------------------------------

local hasDrawing = false
pcall(function()
	local env = typeof(getgenv) == "function" and getgenv()
	hasDrawing = env ~= nil and env.Drawing ~= nil
end)

---@param class string
---@param props table?
---@return any
local function newDrawing(class, props)
	if not hasDrawing then
		return nil
	end
	local ok, drawing = pcall(function() return Drawing.new(class) end)
	if not ok or not drawing then
		return nil
	end
	for key, value in pairs(props or {}) do
		pcall(function() drawing[key] = value end)
	end
	return drawing
end

---@param name string
---@return Instance
local function makeGui(name)
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.IgnoreGuiInset = true
	gui.Parent = gethui and gethui() or game:GetService("CoreGui")
	Aurorat.guis[#Aurorat.guis + 1] = gui
	return gui
end

---@param a Color3
---@param b Color3
---@return ColorSequence
local function colorSequence(a, b)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, a),
		ColorSequenceKeypoint.new(1, b),
	})
end

---Resolve one of the repo's mp3s through custom assets.
local soundAssetCache = {}

---@param name string
---@return string?
local function soundPath(name)
	local cached = soundAssetCache[name]
	if cached ~= nil then
		return cached or nil
	end
	local path = "aurorat recode/assets/hitsounds/" .. name
	if typeof(isfile) ~= "function" then
		soundAssetCache[name] = false
		return nil
	end
	if not isfile(path) and isfile(name) then path = name end
	if not isfile(path) then
		soundAssetCache[name] = false
		return nil
	end
	local ok, asset = pcall(getcustomasset, path)
	soundAssetCache[name] = ok and asset or false
	if ok then
		return asset
	end
	return nil
end

---@param name string
---@param volume number?
local function playSound(name, volume)
	local asset = soundPath(name)
	if not asset then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = asset
	sound.Volume = volume or 0.5
	sound.Parent = workspaceService
	sound:Play()
	task.delay(3, function()
		sound:Destroy()
	end)
end

local function getLocalModel()
	if EntityClient and type(EntityClient.GetLocalModel) == "function" then
		local ok, model = pcall(function() return EntityClient:GetLocalModel() end)
		if ok then
			if model then
				runtime.localModel = model
			elseif runtime.localModel and runtime.localModel.Parent == nil then
				runtime.localModel = nil
			end
		end
	end
	return runtime.localModel
end

local function getEntityName(model, preferDisplay)
	local ownerId = model:GetAttribute("OwnerUserId")
	if ownerId then
		local player = playersService:GetPlayerByUserId(ownerId)
		if player then
			if preferDisplay then
				return player.DisplayName
			end
			return player.Name
		end
	end
	local name = string.gsub(model.Name, "__Bot$", "")
	return name
end

-----------------------------------------------------------------------------------------------
-- Weapon tools / exploits
-----------------------------------------------------------------------------------------------

---Locate the controller's shared tool table that the game keeps for the local player.
---@return table?
local function getShared()
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	local firstPersonGui = playerGui and playerGui:FindFirstChild("FirstPersonGUI")
	local actionHandler = firstPersonGui and firstPersonGui:FindFirstChild("ActionHandler")
	local controllerGui = playerGui and playerGui:FindFirstChild("ControllerGUI")
	local controllerNewMain = controllerGui and controllerGui:FindFirstChild("NewMainLocal")
	local controllerStuff = replicatedStorage:FindFirstChild("ControllerStuff")
	local stuffNewMain = controllerStuff and controllerStuff:FindFirstChild("NewMainLocal")
	local candidates = {
		controllerNewMain and controllerNewMain:FindFirstChild("Shared"),
		actionHandler and actionHandler:FindFirstChild("Shared"),
		stuffNewMain and stuffNewMain:FindFirstChild("Shared"),
	}
	for index = 1, 3 do
		local sharedModule = candidates[index]
		if sharedModule then
			if sharedModule == sharedModuleRef then
				return sharedTools
			end
			local data = requireModule(sharedModule)
			if type(data) == "table" and type(data.Tools) == "table" then
				sharedModuleRef = sharedModule
				sharedTools = data
				return sharedTools
			end
		end
	end
	return sharedTools
end

---Locate the ActionHandler shared state used by the first-person viewmodel.
---@return table?
local function getActionHandlerShared()
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	local firstPersonGui = playerGui and playerGui:FindFirstChild("FirstPersonGUI")
	local actionHandler = firstPersonGui and firstPersonGui:FindFirstChild("ActionHandler")
	local sharedModule = actionHandler and actionHandler:FindFirstChild("Shared")
	if not sharedModule then
		return nil
	end
	local data = requireModule(sharedModule)
	if type(data) == "table" and type(data.Tools) == "table" then
		return data
	end
	return nil
end

---Collect every live local weapon object across gameplay and viewmodel shared states.
---@return table[]
local function collectLocalTools()
	local tools = {}
	local seen = setmetatable({}, { __mode = "k" })
	local function addFrom(shared)
		if type(shared) ~= "table" or type(shared.Tools) ~= "table" then
			return
		end
		for _, tool in pairs(shared.Tools) do
			if type(tool) == "table" and type(tool.WSettings) == "table" and not seen[tool] then
				seen[tool] = true
				tools[#tools + 1] = tool
			end
		end
	end
	addFrom(getShared())
	addFrom(getActionHandlerShared())
	return tools
end

---List the local player's current weapon names in loadout slot order.
---@return string[]
local function getLocalWeaponNames()
	local names = {}
	local seen = {}
	local function add(tool)
		if type(tool) ~= "table" then
			return
		end
		local name = tool.Name
		if type(name) == "string" and name ~= "" and not seen[name] then
			seen[name] = true
			names[#names + 1] = name
		end
	end
	local function addFrom(shared)
		if type(shared) ~= "table" or type(shared.Tools) ~= "table" then
			return
		end
		local ordered = {}
		for index, tool in pairs(shared.Tools) do
			if type(tool) == "table" then
				ordered[#ordered + 1] = { index = type(index) == "number" and index or 999, tool = tool }
			end
		end
		table.sort(ordered, function(a, b)
			if a.index == b.index then
				return tostring(a.tool.Name) < tostring(b.tool.Name)
			end
			return a.index < b.index
		end)
		for _, entry in ipairs(ordered) do
			add(entry.tool)
		end
	end
	addFrom(getShared())
	addFrom(getActionHandlerShared())
	if #names == 0 then
		local shared = getShared() or getActionHandlerShared()
		local mcd = shared and shared.MenuCoreData
		if type(mcd) == "table" and type(mcd.EquippedWeaponItems) == "table" then
			for weaponName in pairs(mcd.EquippedWeaponItems) do
				if type(weaponName) == "string" and weaponName ~= "" and not seen[weaponName] then
					seen[weaponName] = true
					names[#names + 1] = weaponName
				end
			end
			table.sort(names)
		end
	end
	return names
end

local gunSkinCache = nil

---List every skin name supported by the game's SkinModule.
---@return string[]
local function getGunSkinNames()
	if gunSkinCache then
		return gunSkinCache
	end
	local names = {}
	if type(GunSkins) == "table" then
		for name in pairs(GunSkins) do
			if type(name) == "string" and name ~= "Random" then
				names[#names + 1] = name
			end
		end
		table.sort(names)
	end
	gunSkinCache = names
	return names
end

local killVfxCache = nil

---List every kill effect module name shipped by the game.
---@return string[]
local function getKillVfxNames()
	if killVfxCache then
		return killVfxCache
	end
	local names = {}
	local root = replicatedStorage:FindFirstChild("KillVFX")
	local folder = root and root:FindFirstChild("Modules")
	if folder then
		for _, child in ipairs(folder:GetChildren()) do
			if child.Name ~= "None" and child.Name ~= "Random" then
				names[#names + 1] = child.Name
			end
		end
		table.sort(names)
	end
	killVfxCache = names
	return names
end

-----------------------------------------------------------------------------------------------
-- Local sound replacement
-----------------------------------------------------------------------------------------------

local soundOriginals = {}
local soundTemplateCache = {}
local lastSoundSignature = ""
local lastSoundScan = 0

local function isHitSoundName(name)
	local lower = string.lower(tostring(name))
	return string.find(lower, "hit", 1, true) ~= nil
		or string.find(lower, "headshot", 1, true) ~= nil
		or string.find(lower, "kill", 1, true) ~= nil
end

local function isShotSoundName(name)
	local lower = string.lower(tostring(name))
	return string.find(lower, "shot", 1, true) ~= nil
		or string.find(lower, "shoot", 1, true) ~= nil
end

local function isWeaponMarkerName(name)
	if type(name) ~= "string" then
		return false
	end
	local lower = string.lower(name)
	for _, marker in ipairs({ "equip", "inspect", "foley", "rack", "eject", "mag", "bolt", "slide", "reload", "shoot" }) do
		if string.find(lower, marker, 1, true) then
			return true
		end
	end
	return false
end

---Scan the game's cached hit and shot sounds so their IDs can be swapped locally.
local function refreshSoundTemplates()
	local found = {}
	local function scan(container)
		if not container then
			return
		end
		for _, descendant in ipairs(container:GetDescendants()) do
			if descendant:IsA("Sound") then
				local kind = nil
				if isHitSoundName(descendant.Name) then
					kind = "hit"
				elseif isShotSoundName(descendant.Name) then
					kind = "shot"
				end
				if kind then
					found[descendant] = kind
				end
			end
		end
	end
	scan(lightingService:FindFirstChild("Sounds"))
	scan(soundService:FindFirstChild("ShotSoundCache"))
	scan(workspaceService:FindFirstChild("Sounds"))
	soundTemplateCache = found
end

---Swap cached sound IDs so the game itself plays our local files.
local function applySoundReplacements()
	local hitAsset = State.hitSoundEnabled and soundPath(State.hitSoundName) or nil
	local shootAsset = State.shootSoundEnabled and soundPath(State.shootSoundName) or nil
	local replacedHits = 0
	for sound, kind in pairs(soundTemplateCache) do
		if sound.Parent then
			if soundOriginals[sound] == nil then
				soundOriginals[sound] = sound.SoundId
			end
			if kind == "hit" then
				if hitAsset then
					sound.SoundId = hitAsset
					replacedHits += 1
				else
					sound.SoundId = soundOriginals[sound]
				end
			elseif kind == "shot" then
				if shootAsset then
					sound.SoundId = shootAsset
				else
					sound.SoundId = soundOriginals[sound]
				end
			end
		end
	end
	Aurorat.hitSoundReplaced = replacedHits > 0
end

onCleanup(function()
	for sound, id in pairs(soundOriginals) do
		if sound and sound.Parent then
			pcall(function() sound.SoundId = id end)
		end
	end
	table.clear(soundOriginals)
	Aurorat.hitSoundReplaced = false
end)

local function classifyCreatedSound(name, id)
	local shared = getShared()
	local tool = shared and shared.CurrTool
	if tool and type(tool.WSettings) == "table" then
		local settings = tool.WSettings
		if type(id) == "number" and settings.SoundID == id then
			return "shoot"
		end
		local audio = settings.Sounds
		if type(audio) == "table" and type(id) == "number" then
			for key, entry in pairs(audio) do
				local entryId = type(entry) == "table" and entry.ID or entry
				if entryId == id then
					if type(key) == "string" and string.find(string.lower(key), "shoot", 1, true) then
						return "shoot"
					end
					return "weapon"
				end
			end
		end
	end
	if isShotSoundName(name) then
		return "shoot"
	end
	if isWeaponMarkerName(name) then
		return "weapon"
	end
	return nil
end

local function installSoundHooks()
	if not GlobalStuff or type(GlobalStuff.CreateSound) ~= "function" or GlobalStuff.__auroratSoundHooked then
		return
	end
	local original = GlobalStuff.CreateSound
	local holder = { original = nil }
	local wrapper = newcclosure(function(self, parent, name, id, volume, rolloffMax, extra)
		local kind = classifyCreatedSound(name, id)
		local asset = nil
		if kind == "shoot" and State.shootSoundEnabled then
			asset = soundPath(State.shootSoundName)
		elseif kind == "weapon" and State.weaponSoundsEnabled then
			asset = soundPath(State.shootSoundName)
		end
		local sound = holder.original(self, parent, name, id, volume, rolloffMax, extra)
		if asset and sound then
			sound.SoundId = asset
		end
		return sound
	end)
	local ok, old = pcall(hookfunction, original, wrapper)
	if ok then
		holder.original = old or original
		Aurorat.hooks[#Aurorat.hooks + 1] = original
		pcall(function()
			GlobalStuff.__auroratSoundHooked = true
		end)
		onCleanup(function()
			pcall(function()
				GlobalStuff.__auroratSoundHooked = nil
			end)
		end)
	end
end

local function getAmmoLabel()
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	local firstPersonGui = playerGui and playerGui:FindFirstChild("FirstPersonGUI")
	local abilityFrames = firstPersonGui and firstPersonGui:FindFirstChild("AbilityFrames")
	local ammoFrame = abilityFrames and abilityFrames:FindFirstChild("AmmoFrame")
	return ammoFrame and ammoFrame:FindFirstChild("AmmoLabel")
end

-- Apply client weapon overrides (fire rate, spread, recoil, ammo).
local function applyWeaponMods()
	local shared = getShared()
	if not shared or type(shared.Tools) ~= "table" then
		return
	end
	local zeroVec = Vector3.new(0, 0, 0)
	for _, tool in pairs(shared.Tools) do
		if type(tool) == "table" and type(tool.WSettings) == "table" then
			local settings = tool.WSettings
			local originals = toolOriginals[settings]
			if not originals then
				originals = {}
				for _, field in ipairs(WEAPON_FIELDS) do
					originals[field] = settings[field]
				end
				toolOriginals[settings] = originals
			end

			-- Rapid fire speeds the client up while staying near the server's legal cadence.
			if type(originals.Debounce) == "number" then
				if State.rapidFire then
					settings.Debounce = math.max(originals.Debounce * 0.6, 0.02)
				else
					settings.Debounce = originals.Debounce
				end
			end

			-- No spread clears the cone values.
			for _, field in ipairs({ "Spread", "BaseSpread" }) do
				if type(originals[field]) == "number" then
					settings[field] = State.noSpread and 0 or originals[field]
				end
			end

			-- No recoil clears every recovery vector.
			for _, field in ipairs(RECOIL_FIELDS) do
				local original = originals[field]
				if original ~= nil then
					if State.noRecoil then
						if typeof(original) == "Vector3" then
							settings[field] = zeroVec
						elseif type(original) == "number" then
							settings[field] = 0
						end
					else
						settings[field] = original
					end
				end
			end

			-- Infinite ammo keeps the clip and reserve topped up.
			if State.infiniteAmmo and not tool.IsMelee and not settings.NoAmmo then
				local maxClip = settings.Ammo
				local maxReserve = settings.FillAmmo
				local changed = false
				if type(maxClip) == "number" and tool.Ammo ~= maxClip then
					tool.Ammo = maxClip
					changed = true
				end
				if type(maxReserve) == "number" and tool.FillAmmo ~= maxReserve then
					tool.FillAmmo = maxReserve
					changed = true
				end
				if changed and shared.CurrTool == tool then
					local label = getAmmoLabel()
					if label then
						label.Text = tostring(tool.Ammo) .. " | " .. tostring(tool.FillAmmo)
					end
				end
			end
		end
	end
end

-- Restore the original weapon values on unload.
onCleanup(function()
	local shared = getShared()
	if shared and type(shared.Tools) == "table" then
		for _, tool in pairs(shared.Tools) do
			if type(tool) == "table" and type(tool.WSettings) == "table" then
				local originals = toolOriginals[tool.WSettings]
				if originals then
					for _, field in ipairs(WEAPON_FIELDS) do
						if originals[field] ~= nil then
							pcall(function() tool.WSettings[field] = originals[field] end)
						end
					end
				end
			end
		end
	end
end)

----------------------------------------------------------------------------------------------
-- Skin changer, kill FX changer, cooldown bypasses
----------------------------------------------------------------------------------------------

local skinOriginals = setmetatable({}, { __mode = "k" })
local lastSkinSignature = nil
local lastSkinTool = nil
local skinTouched = false
local skinRefreshPending = false

---Keep the pre-modification skin values so the changer can be undone.
---@param tool table
---@return table
local function rememberToolSkin(tool)
	local existing = skinOriginals[tool]
	if existing then
		return existing
	end
	local data = tool.SkinData
	local original = {
		hadData = type(data) == "table",
		skinName = type(data) == "table" and data.SkinName or tool.SkinName,
		isCE = type(data) == "table" and data.IsCE or tool.IsCE,
		aura = type(data) == "table" and data.Aura or tool.Aura,
	}
	skinOriginals[tool] = original
	return original
end

---Write one skin selection (or the saved original) onto a local tool object.
---@param tool table
---@param skinName string
local function setToolSkin(tool, skinName)
	local original = rememberToolSkin(tool)
	local changed = false
	if skinName and skinName ~= "None" then
		local current = tool.SkinData
		if
			tool.SkinName ~= skinName
			or tool.IsCE ~= false
			or type(current) ~= "table"
			or current.SkinName ~= skinName
			or current.IsCE ~= false
			or current.Aura ~= (original.aura or false)
		then
			changed = true
		end
		tool.SkinName = skinName
		tool.IsCE = false
		tool.SkinData = { SkinName = skinName, IsCE = false, Aura = original.aura or false }
		return changed
	end
	if original.hadData then
		local current = tool.SkinData
		if
			type(current) ~= "table"
			or current.SkinName ~= original.skinName
			or current.IsCE ~= original.isCE
			or current.Aura ~= original.aura
			or tool.SkinName ~= original.skinName
			or tool.IsCE ~= original.isCE
		then
			changed = true
			tool.SkinData = { SkinName = original.skinName, IsCE = original.isCE, Aura = original.aura }
		end
	else
		if tool.SkinData ~= nil then
			changed = true
			tool.SkinData = nil
		end
	end
	if tool.SkinName ~= original.skinName or tool.IsCE ~= original.isCE or tool.Aura ~= original.aura then
		changed = true
	end
	tool.SkinName = original.skinName
	tool.IsCE = original.isCE
	tool.Aura = original.aura
	return changed
end

---Rebuild the first-person weapon rig so SkinModule re-applies the new skin immediately.
---@param tool table
local function refreshToolViewModelSkin(tool)
	if not ToolActions or type(tool) ~= "table" then
		return
	end
	local actionShared = getActionHandlerShared()
	if not actionShared then
		return
	end
	local previous = actionShared.CurrTool
	actionShared.CurrTool = nil
	local ok = pcall(function()
		ToolActions:Equip(tool.Index, true)
	end)
	if not ok and actionShared.CurrTool == nil then
		actionShared.CurrTool = previous
	end
end

---Return the configured skin for one weapon name.
---@param weaponName string
---@return string
local function getWeaponSkinSelection(weaponName)
	if not State.skinChangerEnabled or not SkinModule or type(weaponName) ~= "string" then
		return "None"
	end
	local chosen = State.weaponSkins and State.weaponSkins[weaponName]
	if type(chosen) == "string" and chosen ~= "" then
		return chosen
	end
	return "None"
end

---Apply each weapon's own skin selection and refresh the current viewmodel.
local function applySkinChanger()
	local shared = getShared()
	if not shared or type(shared.Tools) ~= "table" then
		return
	end
	local currentTool = shared.CurrTool
	local signatureParts = { State.skinChangerEnabled and "1" or "0", SkinModule and "1" or "0" }
	for weaponName, skin in pairs(State.weaponSkins or {}) do
		signatureParts[#signatureParts + 1] = tostring(weaponName) .. "=" .. tostring(skin)
	end
	table.sort(signatureParts)
	local signature = table.concat(signatureParts, "|")
	if signature == lastSkinSignature and currentTool == lastSkinTool then
		return
	end
	local currentChanged = false
	local changedAny = false
	for _, tool in ipairs(collectLocalTools()) do
		local changed = setToolSkin(tool, getWeaponSkinSelection(tool.Name))
		if changed then
			changedAny = true
			skinTouched = true
			if tool == currentTool then
				currentChanged = true
			end
		end
	end
	if type(currentTool) == "table" and type(currentTool.WSettings) == "table" then
		if currentChanged or skinRefreshPending then
			refreshToolViewModelSkin(currentTool)
			skinRefreshPending = false
		end
	elseif changedAny then
		skinRefreshPending = true
	end
	lastSkinSignature = signature
	lastSkinTool = currentTool
end

onCleanup(function()
	local shared = getShared()
	local currentTool = shared and shared.CurrTool
	for tool, original in pairs(skinOriginals) do
		if type(tool) == "table" then
			if original.hadData then
				tool.SkinData = { SkinName = original.skinName, IsCE = original.isCE, Aura = original.aura }
			else
				tool.SkinData = nil
			end
			tool.SkinName = original.skinName
			tool.IsCE = original.isCE
			tool.Aura = original.aura
		end
	end
	if type(currentTool) == "table" and skinTouched then
		refreshToolViewModelSkin(currentTool)
	end
end)

local killVfxState = { snapshot = nil, signature = nil, active = false }

local function snapshotKillVfx(mcd)
	if killVfxState.snapshot then
		return killVfxState.snapshot
	end
	local snapshot = { equipped = {}, loadouts = {}, ownedTouched = {}, ownedValue = {} }
	if type(mcd.EquippedKillVFX) == "table" then
		for weaponName, effectName in pairs(mcd.EquippedKillVFX) do
			snapshot.equipped[weaponName] = effectName
		end
	end
	if type(mcd.Loadouts) == "table" then
		for index, loadout in pairs(mcd.Loadouts) do
			if type(loadout) == "table" then
				snapshot.loadouts[index] = loadout.KillVFX
			end
		end
	end
	killVfxState.snapshot = snapshot
	return snapshot
end

local function restoreKillVfxData()
	local snapshot = killVfxState.snapshot
	if not snapshot then
		return
	end
	local shared = getShared()
	local mcd = shared and shared.MenuCoreData
	if type(mcd) ~= "table" then
		return
	end
	if type(mcd.EquippedKillVFX) == "table" then
		table.clear(mcd.EquippedKillVFX)
		for weaponName, effectName in pairs(snapshot.equipped) do
			mcd.EquippedKillVFX[weaponName] = effectName
		end
	end
	if type(mcd.Loadouts) == "table" then
		for index, effectName in pairs(snapshot.loadouts) do
			local loadout = mcd.Loadouts[index]
			if type(loadout) == "table" then
				loadout.KillVFX = effectName
			end
		end
	end
	if type(mcd.OwnedKillVFX) == "table" then
		for effectName in pairs(snapshot.ownedTouched) do
			local previous = snapshot.ownedValue[effectName]
			mcd.OwnedKillVFX[effectName] = previous
		end
	end
end

local function applyKillVfxSelection()
	local shared = getShared()
	local mcd = shared and shared.MenuCoreData
	local want = State.killVfxEnabled and State.killVfxName or "None"
	local signature = tostring(want) .. ":" .. tostring(shared and shared.CurrTool and shared.CurrTool.Name)
	if signature == killVfxState.signature then
		return
	end
	if want == "None" then
		if killVfxState.active then
			restoreKillVfxData()
			killVfxState.active = false
		end
		killVfxState.signature = signature
		return
	end
	if type(mcd) ~= "table" then
		return
	end
	local snapshot = snapshotKillVfx(mcd)
	if type(mcd.OwnedKillVFX) ~= "table" then
		mcd.OwnedKillVFX = {}
	end
	if type(mcd.EquippedKillVFX) ~= "table" then
		mcd.EquippedKillVFX = {}
	end
	if not snapshot.ownedTouched[want] then
		snapshot.ownedTouched[want] = true
		snapshot.ownedValue[want] = mcd.OwnedKillVFX[want]
	end
	mcd.OwnedKillVFX[want] = true
	local equippedWeapons = type(mcd.EquippedWeaponItems) == "table" and mcd.EquippedWeaponItems or {}
	local selectedWeapon = shared.CurrTool and shared.CurrTool.Name
	if not selectedWeapon then
		for weaponName in pairs(equippedWeapons) do
			selectedWeapon = weaponName
			break
		end
	end
	for weaponName in pairs(equippedWeapons) do
		mcd.EquippedKillVFX[weaponName] = want
	end
	if selectedWeapon then
		mcd.EquippedKillVFX[selectedWeapon] = want
	end
	local selectedIndex = mcd.SelectedLoadoutIndex or 1
	if type(mcd.Loadouts) == "table" then
		for _, loadout in pairs(mcd.Loadouts) do
			if type(loadout) == "table" then
				loadout.KillVFX = want
			end
		end
	end
	local network = replicatedStorage:FindFirstChild("Network")
	local remotes = network and network:FindFirstChild("Remotes")
	if remotes then
		local equipWeapon = remotes:FindFirstChild("EquipKillVFX")
		if equipWeapon and selectedWeapon then
			pcall(function()
				equipWeapon:FireServer(selectedWeapon, want)
			end)
		end
		local equipLoadout = remotes:FindFirstChild("EquipLoadoutKillVFX")
		if equipLoadout then
			pcall(function()
				equipLoadout:FireServer(selectedIndex, want)
			end)
		end
	end
	killVfxState.active = true
	killVfxState.signature = signature
end

onCleanup(function()
	if killVfxState.active then
		restoreKillVfxData()
		killVfxState.active = false
	end
end)

---Force predicted kills to use the selected kill effect locally.
local function installKillVfxHook()
	if not KillPredictor or type(KillPredictor.GetKillVFX) ~= "function" then
		return
	end
	if KillPredictor.__auroratKillVfxHooked then
		return
	end
	local original = KillPredictor.GetKillVFX
	local holder = { original = original }
	local wrapper = newcclosure(function(self, data, weaponName, settings)
		if State.killVfxEnabled and State.killVfxName and State.killVfxName ~= "None" then
			if State.killVfxName == "Random" then
				local names = getKillVfxNames()
				if #names > 0 then
					return names[math.random(1, #names)]
				end
			else
				return State.killVfxName
			end
		end
		return holder.original(self, data, weaponName, settings)
	end)
	local ok, old = pcall(hookfunction, original, wrapper)
	if ok then
		holder.original = old or original
		Aurorat.hooks[#Aurorat.hooks + 1] = original
		pcall(function()
			KillPredictor.__auroratKillVfxHooked = true
		end)
		onCleanup(function()
			pcall(function()
				KillPredictor.__auroratKillVfxHooked = nil
			end)
		end)
	end
end

local abilityChargeOriginals = nil
local abilitySettingsCache = {}

---Override the shared charge helpers so the client treats abilities as always ready.
local function installAbilityCooldownBypass()
	if abilityChargeOriginals or not AbilityCharges then
		return
	end
	abilityChargeOriginals = {
		Available = AbilityCharges.Available,
		Earliest = AbilityCharges.Earliest,
		CooldownTicks = AbilityCharges.CooldownTicks,
		Consume = AbilityCharges.Consume,
	}
	if type(abilityChargeOriginals.Available) == "function" then
		AbilityCharges.Available = function(charges, tick, forgiveness)
			if State.noAbilityCooldown and type(charges) == "table" then
				local count, first = 0, nil
				for index in pairs(charges) do
					count += 1
					if first == nil then
						first = index
					end
				end
				if count > 0 then
					return count, first
				end
			end
			return abilityChargeOriginals.Available(charges, tick, forgiveness)
		end
	end
	if type(abilityChargeOriginals.Earliest) == "function" then
		AbilityCharges.Earliest = function(charges)
			if State.noAbilityCooldown then
				return -1
			end
			return abilityChargeOriginals.Earliest(charges)
		end
	end
	if type(abilityChargeOriginals.CooldownTicks) == "function" then
		AbilityCharges.CooldownTicks = function(settings)
			if State.noAbilityCooldown then
				return 0
			end
			return abilityChargeOriginals.CooldownTicks(settings)
		end
	end
	if type(abilityChargeOriginals.Consume) == "function" then
		AbilityCharges.Consume = function(charges, tick, cooldownTicks, forgiveness)
			if State.noAbilityCooldown and type(charges) == "table" then
				local first = nil
				for index in pairs(charges) do
					first = index
					break
				end
				return first
			end
			return abilityChargeOriginals.Consume(charges, tick, cooldownTicks, forgiveness)
		end
	end
	onCleanup(function()
		if not abilityChargeOriginals or not AbilityCharges then
			return
		end
		for key, original in pairs(abilityChargeOriginals) do
			AbilityCharges[key] = original
		end
	end)
end

local abilityOverrideSaved = false
local originalAbilityCooldownOverride = nil

---Keep the client's local ability charge tables and timers at ready.
local function updateAbilityCooldownBypass()
	if State.noAbilityCooldown then
		if not abilityOverrideSaved then
			abilityOverrideSaved = true
			originalAbilityCooldownOverride = replicatedStorage:GetAttribute("AbilityCooldownOverride")
		end
		pcall(function()
			if replicatedStorage:GetAttribute("AbilityCooldownOverride") ~= 0 then
				replicatedStorage:SetAttribute("AbilityCooldownOverride", 0)
			end
		end)
	elseif abilityOverrideSaved then
		pcall(function()
			replicatedStorage:SetAttribute("AbilityCooldownOverride", originalAbilityCooldownOverride)
		end)
		abilityOverrideSaved = false
	end
	if not State.noAbilityCooldown or not AbilityClient or not AbilityCharges then
		return
	end
	local model = getLocalModel()
	local abilities = model and model:FindFirstChild("Abilities")
	local abilityModules = replicatedStorage:FindFirstChild("Abilities")
	abilityModules = abilityModules and abilityModules:FindFirstChild("Modules")
	for index = 1, 3 do
		local charges = AbilityClient:GetCharges(index)
		local abilityName = nil
		local abilityFolder = abilities and abilities:FindFirstChild("Ability" .. tostring(index))
		if abilityFolder then
			abilityName = abilityFolder:GetAttribute("AbilityName")
		end
		local maxCharges = 1
		if abilityName then
			local settings = abilitySettingsCache[abilityName]
			if settings == nil then
				local moduleScript = abilityModules and abilityModules:FindFirstChild(abilityName)
				settings = requireModule(moduleScript) or false
				abilitySettingsCache[abilityName] = settings
			end
			if type(settings) == "table" and type(settings.MaxCharges) == "number" then
				maxCharges = settings.MaxCharges
			end
		end
		if type(charges) == "table" then
			if #charges == 0 and abilityName then
				AbilityCharges.Reset(charges, maxCharges, -1)
			else
				for slot = 1, #charges do
					if type(charges[slot]) == "number" and charges[slot] > -1 then
						charges[slot] = -1
					end
				end
			end
		end
	end
	local frames = firstPersonGuiFolder and firstPersonGuiFolder:FindFirstChild("AbilityFrames")
	if frames then
		for index = 1, 3 do
			local frame = frames:FindFirstChild("Ability" .. tostring(index))
			local timer = frame and frame:FindFirstChild("CDTimer")
			if timer and timer.Visible then
				timer.Visible = false
			end
		end
	end
end

onCleanup(function()
	if abilityOverrideSaved then
		pcall(function()
			replicatedStorage:SetAttribute("AbilityCooldownOverride", originalAbilityCooldownOverride)
		end)
		abilityOverrideSaved = false
	end
end)

local slideWrapped = nil

local function clearSlideCooldownState(state)
	if type(state) ~= "table" then
		return
	end
	if state.Sliding ~= true then
		if type(state.SlideCDTicks) == "number" and state.SlideCDTicks ~= 0 then
			state.SlideCDTicks = 0
		end
		if type(state.LastSlideTick) == "number" and state.LastSlideTick > -1000000 then
			state.LastSlideTick = -1000000
		end
		if type(state.SlideStartTick) == "number" and state.SlideStartTick > -1000000 then
			state.SlideStartTick = -1000000
		end
	end
	if state.SlideCancelled == true then
		state.SlideCancelled = false
	end
end

---Wrap the slide cooldown helpers so the local prediction state never blocks sliding.
local function installSlideCooldownBypass()
	if slideWrapped or not Momentum then
		return
	end
	slideWrapped = {}
	for name, fn in pairs(Momentum) do
		local lower = type(name) == "string" and string.lower(name) or ""
		if type(fn) == "function" and (string.find(lower, "slide", 1, true) or name == "StepMomentum") then
			local original = fn
			Momentum[name] = function(a, b, ...)
				if State.noSlideCooldown then
					clearSlideCooldownState(a)
					clearSlideCooldownState(b)
				end
				local result = original(a, b, ...)
				if State.noSlideCooldown then
					clearSlideCooldownState(a)
					clearSlideCooldownState(b)
					if type(result) == "table" then
						clearSlideCooldownState(result)
					end
				end
				return result
			end
			slideWrapped[name] = original
		end
	end
	onCleanup(function()
		if not slideWrapped or not Momentum then
			return
		end
		for name, original in pairs(slideWrapped) do
			Momentum[name] = original
		end
	end)
end

local function updateSlideCooldownBypass()
	if not State.noSlideCooldown then
		return
	end
	if EntityPrediction and type(EntityPrediction.GetState) == "function" then
		local ok, state = pcall(EntityPrediction.GetState, EntityPrediction)
		if ok then
			clearSlideCooldownState(state)
		end
	end
end

local function currentDebounce()
	local shared = getShared()
	local tool = shared and shared.CurrTool
	if tool and type(tool.WSettings) == "table" and type(tool.WSettings.Debounce) == "number" then
		return tool.WSettings.Debounce
	end
	return 0.15
end

local function tapKey(keyCode)
	pcall(function()
		virtualInputManager:SendKeyEvent(true, keyCode, false, game)
	end)
	task.delay(0.05, function()
		pcall(function()
			virtualInputManager:SendKeyEvent(false, keyCode, false, game)
		end)
	end)
end

local lastReloadAttempt = 0
local function updateAutoReload()
	if not State.autoReload then
		return
	end
	local now = os.clock()
	if now - lastReloadAttempt < 1 then
		return
	end
	local shared = getShared()
	local tool = shared and shared.CurrTool
	if tool and not tool.IsMelee and type(tool.Ammo) == "number" and tool.Ammo <= 0 then
		lastReloadAttempt = now
		tapKey(Enum.KeyCode.R)
	end
end

-----------------------------------------------------------------------------------------------
-- Target selection
-----------------------------------------------------------------------------------------------

local function resolveHitpoint(model, hitparts)
	local function partPos(partName)
		local part = model:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			return part.Position, part
		end
		return nil
	end

	if type(hitparts) == "string" then
		local pos, part = partPos(hitparts)
		if pos then
			return pos, part
		end
	elseif type(hitparts) == "table" then
		for _, partName in ipairs(hitparts) do
			local pos, part = partPos(partName)
			if pos then
				return pos, part
			end
		end
	end

	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position, root
	end
	local head = model:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head.Position, head
	end
	return nil
end

local function isVisible(model, origin, targetPos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { model }
	local localModel = runtime.localModel
	if localModel then
		ignore[#ignore + 1] = localModel
	end
	local ignoreFolder = workspaceService:FindFirstChild("IgnoreThese")
	if ignoreFolder then
		ignore[#ignore + 1] = ignoreFolder
	end
	params.FilterDescendantsInstances = ignore
	local result = workspaceService:Raycast(origin, targetPos - origin, params)
	return result == nil
end

---@param options table
---@return table?
local function findBestTarget(options)
	local camera = runtime.camera
	if not camera then
		return nil
	end
	local entities = workspaceService:FindFirstChild("Entities")
	if not entities then
		return nil
	end
	local localModel = runtime.localModel
	local localTeam = localModel and localModel:GetAttribute("Team") or localPlayer:GetAttribute("Team")
	local origin = camera.CFrame.Position
	local viewport = camera.ViewportSize
	local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
	local best, bestScore = nil, math.huge

	for _, model in ipairs(entities:GetChildren()) do
		if model:IsA("Model") and model ~= localModel then
			local ownerId = model:GetAttribute("OwnerUserId")
			if ownerId ~= localPlayer.UserId and model:GetAttribute("Alive") ~= false then
				local health = model:GetAttribute("Health")
				if type(health) ~= "number" or health > 0 then
					local isEnemy = true
					if options.teamCheck then
						local team = model:GetAttribute("Team")
						if team ~= nil and localTeam ~= nil and team == localTeam then
							isEnemy = false
						end
					end
					local root = model:FindFirstChild("HumanoidRootPart")
					if isEnemy and root and root:IsA("BasePart") then
						local hitPos = resolveHitpoint(model, options.hitparts)
						if hitPos then
							local worldDist = (root.Position - origin).Magnitude
							if worldDist <= options.maxDistance then
								local screenPos, onScreen = camera:WorldToViewportPoint(hitPos)
								local screenDist = math.huge
								if onScreen and screenPos.Z > 0 then
									screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
								end
								local accepted, score = false, math.huge
								if options.mode == "nearest" then
									accepted = true
									score = worldDist
								else
									if screenDist < math.huge and (options.fov <= 0 or screenDist <= options.fov) then
										accepted, score = true, screenDist
									elseif options.ignoreFov then
										accepted = true
										score = screenDist < math.huge and screenDist or 100000 + worldDist
									end
								end
								if accepted then
									local visible = true
									if options.visibleCheck then
										visible = isVisible(model, origin, hitPos)
									end
									if visible and score < bestScore then
										bestScore = score
										best = {
											model = model,
											hitPos = hitPos,
											rootPos = root.Position,
											worldDist = worldDist,
											screenPos = screenPos,
											onScreen = onScreen,
										}
									end
								end
							end
						end
					end
				end
			end
		end
	end
	return best
end

-----------------------------------------------------------------------------------------------
-- Shooting hooks (silent aim / spread)
-----------------------------------------------------------------------------------------------

local function getShotOrigin()
	if ShotClient and type(ShotClient.Origin) == "function" then
		local ok, origin = pcall(function() return ShotClient:Origin() end)
		if ok and origin then
			return origin
		end
	end
	local state = EntityPrediction and EntityPrediction.GetState and select(2, pcall(function() return EntityPrediction:GetState() end))
	if type(state) == "table" and state.Pos then
		return state.Pos + Vector3.new(0, 1.7, 0)
	end
	if runtime.camera then
		return runtime.camera.CFrame.Position
	end
	return nil
end

---Find a state position right next to the target so the ray has no wall in the way.
---@param origin Vector3
---@param targetPos Vector3
---@param targetModel Model
---@return Vector3?
local function findBulletTPState(origin, targetPos, targetModel)
	local offsets = {
		Vector3.new(0, 2, 0),
		Vector3.new(0, 1.2, 0),
		Vector3.new(2, 0.5, 0),
		Vector3.new(-2, 0.5, 0),
		Vector3.new(0, 0.5, 2),
		Vector3.new(0, 0.5, -2),
	}
	for _, offset in ipairs(offsets) do
		local eye = targetPos + offset
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { workspaceService:FindFirstChild("IgnoreThese"), targetModel }
		local entities = workspaceService:FindFirstChild("Entities")
		if entities then
			ignore[#ignore + 1] = entities
		end
		params.FilterDescendantsInstances = ignore
		local hit = workspaceService:Raycast(eye, targetPos - eye, params)
		if not hit then
			return eye - Vector3.new(0, 1.7, 0)
		end
	end
	return targetPos + Vector3.new(0, 0.3, 0)
end

local function installShotHook()
	if not ShotClient or type(ShotClient.Prepare) ~= "function" then
		return
	end
	-- Avoid stacking a second hook when re-executed.
	if ShotClient.__auroratHooked then
		return
	end
	local original = ShotClient.Prepare
	local holder = { original = nil }
	local wrapper = newcclosure(function(self, weapon, dir, flags)
		local target = runtime.silentTarget
		local result
		local tpState = nil
		local state = nil
		local oldPos, oldVel = nil, nil
		local record = nil
		local oldRecordPos, oldRecordVel = nil, nil

		if target and target.model and target.model.Parent then
			local origin = getShotOrigin()
			local wallbang = State.magicBullet or (State.ragebot and State.ragebotThroughWalls)
			-- Bullet TP: briefly move the shot origin next to a wall-blocked target.
			if origin and wallbang and not isVisible(target.model, origin, target.hitPos) and EntityPrediction then
				tpState = findBulletTPState(origin, target.hitPos, target.model)
				state = EntityPrediction:GetState()
				if tpState and state and state.Pos then
					oldPos, oldVel = state.Pos, state.Vel
					state.Pos = tpState
					state.Vel = Vector3.new(0, 0, 0)
					local tick = EntityPrediction.GetTick and EntityPrediction:GetTick()
					record = tick and EntityPrediction.GetStateAt and EntityPrediction:GetStateAt(tick)
					if record then
						oldRecordPos, oldRecordVel = record.Pos, record.Vel
						record.Pos = tpState
						record.Vel = Vector3.new(0, 0, 0)
					end
					origin = getShotOrigin()
				end
			end
			if origin then
				local newDir = target.hitPos - origin
				if newDir.Magnitude > 0.5 then
					dir = newDir.Unit
				end
			end
		end

		runtime.lastShotTime = os.clock()
		result = holder.original(self, weapon, dir, flags)

		-- Restore the local state right away so the player never stays teleported.
		if state and oldPos then
			state.Pos = oldPos
			if state.Vel and oldVel then
				state.Vel = oldVel
			end
			if record then
				task.delay(0.08, function()
					if record then
						record.Pos = oldRecordPos
						if oldRecordVel then
							record.Vel = oldRecordVel
						end
					end
				end)
			end
		end

		return result
	end)
	local ok, old = pcall(hookfunction, original, wrapper)
	if ok then
		holder.original = old or original
		Aurorat.hooks[#Aurorat.hooks + 1] = original
		pcall(function()
			ShotClient.__auroratHooked = true
		end)
		onCleanup(function()
			pcall(function()
				ShotClient.__auroratHooked = nil
			end)
		end)
	end
end

local function installSpreadHook()
	if not WeaponSim or type(WeaponSim.SpreadDirections) ~= "function" then
		return
	end
	if WeaponSim.__auroratSpreadHooked then
		return
	end
	local original = WeaponSim.SpreadDirections
	local holder = { original = nil }
	local wrapper = newcclosure(function(seed, dir, spread, count)
		if State.noSpread then
			spread = 0
		end
		return holder.original(seed, dir, spread, count)
	end)
	local ok, old = pcall(hookfunction, original, wrapper)
	if ok then
		holder.original = old or original
		Aurorat.hooks[#Aurorat.hooks + 1] = original
		pcall(function()
			WeaponSim.__auroratSpreadHooked = true
		end)
		onCleanup(function()
			pcall(function()
				WeaponSim.__auroratSpreadHooked = nil
			end)
		end)
	end
end

-----------------------------------------------------------------------------------------------
-- FOV circle
-----------------------------------------------------------------------------------------------

local fovGui = makeGui("AuroratFOV")
local fovOutlineFrame = Instance.new("Frame")
fovOutlineFrame.Name = "Outline"
fovOutlineFrame.BackgroundTransparency = 1
fovOutlineFrame.BorderSizePixel = 0
fovOutlineFrame.Visible = false
fovOutlineFrame.ZIndex = 0
fovOutlineFrame.Parent = fovGui
local fovOutlineCorner = Instance.new("UICorner")
fovOutlineCorner.CornerRadius = UDim.new(1, 0)
fovOutlineCorner.Parent = fovOutlineFrame
local fovOutlineStroke = Instance.new("UIStroke")
fovOutlineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
fovOutlineStroke.Thickness = 2
fovOutlineStroke.Color = Color3.fromRGB(0, 0, 0)
fovOutlineStroke.Parent = fovOutlineFrame

local fovFrame = Instance.new("Frame")
fovFrame.Name = "Circle"
fovFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
fovFrame.BackgroundTransparency = 1
fovFrame.BorderSizePixel = 0
fovFrame.Visible = false
fovFrame.ZIndex = 1
fovFrame.Parent = fovGui
local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovFrame
local fovStroke = Instance.new("UIStroke")
fovStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
fovStroke.Thickness = 2
fovStroke.Color = Color3.fromRGB(255, 255, 255)
fovStroke.Parent = fovFrame
local fovGradient = Instance.new("UIGradient")
fovGradient.Parent = fovFrame

local fovSpinAngle = 0

local function updateFov(dt)
	local camera = runtime.camera
	local visible = State.silentAim and State.silentFov > 0 and camera ~= nil
	fovFrame.Visible = visible
	if not visible then
		fovOutlineFrame.Visible = false
		return
	end
	local viewport = camera.ViewportSize
	local radius = State.silentFov
	fovFrame.Position = UDim2.fromOffset(viewport.X / 2 - radius, viewport.Y / 2 - radius)
	fovFrame.Size = UDim2.fromOffset(radius * 2, radius * 2)
	fovStroke.Color = State.silentFovColor
	fovStroke.Thickness = State.silentFovThickness
	fovStroke.Transparency = 0
	local outlineVisible = State.silentFovOutline == true
	fovOutlineFrame.Visible = outlineVisible
	if outlineVisible then
		local outlineThickness = math.clamp(State.silentFovOutlineThickness, 1, 8)
		local outlineRadius = radius + outlineThickness
		fovOutlineFrame.Position = UDim2.fromOffset(viewport.X / 2 - outlineRadius, viewport.Y / 2 - outlineRadius)
		fovOutlineFrame.Size = UDim2.fromOffset(outlineRadius * 2, outlineRadius * 2)
		fovOutlineStroke.Color = State.silentFovOutlineColor
		fovOutlineStroke.Thickness = outlineThickness
		fovOutlineStroke.Transparency = 0
	end

	if State.silentFovFill then
		fovFrame.BackgroundTransparency = math.clamp(State.silentFovFillTransparency, 0, 1)
		if State.silentFovGradient then
			fovFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			fovGradient.Enabled = true
			fovGradient.Color = colorSequence(State.silentFovGradientStart, State.silentFovGradientEnd)
			if State.silentFovSpin then
				local direction = State.silentFovSpinDirection == "CounterClockwise" and -1 or 1
				fovSpinAngle = (fovSpinAngle + dt * State.silentFovSpinSpeed * direction) % 360
				fovGradient.Rotation = fovSpinAngle
			end
		else
			fovFrame.BackgroundColor3 = State.silentFovColor
			fovGradient.Enabled = false
		end
	else
		fovFrame.BackgroundTransparency = 1
		fovGradient.Enabled = false
	end
end

-----------------------------------------------------------------------------------------------
-- ESP
-----------------------------------------------------------------------------------------------

local espGui = makeGui("AuroratESP")
local ESP_CORNER_RATIO = 0.22
local ESP_FONTS = {
	["ProggyClean"] = Enum.Font.Code,
	Code = Enum.Font.Code,
	GothamBold = Enum.Font.GothamBold,
	GothamBlack = Enum.Font.GothamBlack,
	SciFi = Enum.Font.SciFi,
	Arcade = Enum.Font.Arcade,
	RobotoMono = Enum.Font.RobotoMono,
}
local ESP_FONT_NAMES = { "ProggyClean", "Code", "GothamBold", "GothamBlack", "SciFi", "Arcade", "RobotoMono" }

local function resolveESPFont()
	return ESP_FONTS[State.espFont] or Enum.Font.Code
end

local function gradientThree(a, b, c)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, a),
		ColorSequenceKeypoint.new(0.5, b),
		ColorSequenceKeypoint.new(1, c),
	})
end

local function newBoxDrawing(props)
	local drawing = newDrawing("Square", props)
	if drawing then
		Aurorat.drawings[#Aurorat.drawings + 1] = drawing
	end
	return drawing
end

local function createTextLabel()
	local label = Instance.new("TextLabel")
	label.Parent = espGui
	label.Size = UDim2.fromOffset(4, 4)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextSize = 11
	label.Font = resolveESPFont()
	label.Text = ""
	label.Visible = false
	label.ZIndex = 4
	return label
end

local function createBar()
	local outline = Instance.new("Frame")
	outline.Name = "AuroratBar"
	outline.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	outline.BorderSizePixel = 0
	outline.Visible = false
	outline.ZIndex = 2
	outline.Parent = espGui
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BorderSizePixel = 0
	fill.Position = UDim2.fromOffset(1, 1)
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.ZIndex = 3
	fill.Parent = outline
	local gradient = Instance.new("UIGradient")
	gradient.Parent = fill
	return { outline = outline, fill = fill, gradient = gradient }
end

local function createESPEntry()
	local entry = {
		square = newBoxDrawing({ Visible = false, Thickness = 2, Filled = false, Transparency = 0 }),
		outline = newBoxDrawing({ Visible = false, Thickness = 1, Filled = false, Color = Color3.new(0, 0, 0), Transparency = 0 }),
		inline = newBoxDrawing({ Visible = false, Thickness = 1, Filled = false, Color = Color3.new(0, 0, 0), Transparency = 0 }),
		corners = {},
		shown = false,
	}
	for index = 1, 8 do
		entry.corners[index] = newBoxDrawing({ Visible = false, Thickness = 1, Filled = true, Transparency = 0 })
	end

	entry.fill = Instance.new("Frame")
	entry.fill.Name = "AuroratFill"
	entry.fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	entry.fill.BackgroundTransparency = 1
	entry.fill.BorderSizePixel = 0
	entry.fill.Visible = false
	entry.fill.ZIndex = 1
	entry.fill.Parent = espGui
	entry.fillGradient = Instance.new("UIGradient")
	entry.fillGradient.Parent = entry.fill

	entry.name = createTextLabel()
	entry.tool = createTextLabel()
	entry.studs = createTextLabel()
	entry.health = createBar()
	entry.armor = createBar()
	return entry
end

local function hideBar(bar)
	bar.outline.Visible = false
	bar.fill.Visible = false
	bar.value = nil
end

local function hideESPEntry(entry)
	if entry.square then
		entry.square.Visible = false
	end
	if entry.outline then
		entry.outline.Visible = false
	end
	if entry.inline then
		entry.inline.Visible = false
	end
	for _, corner in ipairs(entry.corners) do
		corner.Visible = false
	end
	entry.fill.Visible = false
	entry.name.Visible = false
	entry.tool.Visible = false
	entry.studs.Visible = false
	hideBar(entry.health)
	hideBar(entry.armor)
end

local function destroyESPEntry(entry)
	for _, drawing in ipairs({ entry.square, entry.outline, entry.inline }) do
		if drawing then
			pcall(function() drawing:Remove() end)
		end
	end
	for _, corner in ipairs(entry.corners) do
		pcall(function() corner:Remove() end)
	end
	for _, instance in ipairs({ entry.fill, entry.name, entry.tool, entry.studs, entry.health.outline, entry.armor.outline }) do
		pcall(function() instance:Destroy() end)
	end
end

local function shouldRenderESP(model, localModel)
	if not model:IsA("Model") or model == localModel then
		return false
	end
	if model:GetAttribute("OwnerUserId") == localPlayer.UserId then
		return false
	end
	if model:GetAttribute("Alive") == false then
		return false
	end
	local health = model:GetAttribute("Health")
	if type(health) == "number" and health <= 0 then
		return false
	end
	if model:GetAttribute("Bot") then
		if not State.espNPCs then
			return false
		end
	else
		if not State.espPlayers then
			return false
		end
	end
	if State.espTeamCheck then
		local team = model:GetAttribute("Team")
		local localTeam = localModel and localModel:GetAttribute("Team") or localPlayer:GetAttribute("Team")
		if team ~= nil and localTeam ~= nil and team == localTeam then
			return false
		end
	end
	return model:FindFirstChild("HumanoidRootPart") ~= nil
end

local function setBar(bar, x, y, width, height, fraction, c1, c2, c3, lerp, showOutline)
	if not bar then
		return
	end
	fraction = math.clamp(fraction, 0, 1)
	if bar.value == nil then
		bar.value = fraction
	elseif lerp then
		bar.value = bar.value + (fraction - bar.value) * 0.05
	else
		bar.value = fraction
	end
	local value = math.clamp(bar.value, 0, 1)
	local outline = bar.outline
	outline.Visible = true
	outline.BackgroundTransparency = showOutline and 0 or 1
	outline.Position = UDim2.fromOffset(x - 1, y - 1)
	outline.Size = UDim2.fromOffset(width + 2, height + 2)
	local fill = bar.fill
	fill.Visible = true
	fill.Position = UDim2.fromOffset(1, (1 - value) * height + 1)
	fill.Size = UDim2.fromOffset(width, math.max(value * height, 0.01))
	fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	fill.BackgroundTransparency = 0
	bar.gradient.Color = gradientThree(c1, c2, c3)
	bar.gradient.Rotation = 90
end

local function renderESPEntry(entry, model, camera)
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end
	local rootPos = root.Position
	local screenPos, onScreen = camera:WorldToViewportPoint(rootPos)
	local bottomPos, bottomOn = camera:WorldToViewportPoint(rootPos - Vector3.new(0, 1, 0))
	local topPos, topOn = camera:WorldToViewportPoint(rootPos + Vector3.new(0, 3, 0))
	if not onScreen or not bottomOn or not topOn or screenPos.Z <= 0 then
		return false
	end
	local charSize = (bottomPos.Y - topPos.Y) / 2
	if charSize <= 0 then
		return false
	end
	local boxWidth = charSize * 1.5
	local boxHeight = charSize * 3.2
	if boxWidth < 2 or boxHeight < 2 then
		return false
	end
	local baseX = screenPos.X - boxWidth / 2
	local baseY = screenPos.Y - boxHeight / 2
	local centerX = screenPos.X

	local function hideBoxParts()
		if entry.square then
			entry.square.Visible = false
		end
		if entry.outline then
			entry.outline.Visible = false
		end
		if entry.inline then
			entry.inline.Visible = false
		end
		for index = 1, 8 do
			if entry.corners[index] then
				entry.corners[index].Visible = false
			end
		end
	end
	if State.espBox then
		local boxType = State.espBoxType
		if boxType ~= "Corner" and boxType ~= "Horizontal" and boxType ~= "Vertical" then
			boxType = "Full"
		end
		if boxType == "Full" then
			hideBoxParts()
			if entry.outline then
				entry.outline.Visible = true
				entry.outline.Position = Vector2.new(baseX - 1, baseY - 1)
				entry.outline.Size = Vector2.new(boxWidth + 2, boxHeight + 2)
				entry.outline.Color = Color3.new(0, 0, 0)
				entry.outline.Thickness = 1
			end
			if entry.square then
				entry.square.Visible = true
				entry.square.Position = Vector2.new(baseX, baseY)
				entry.square.Size = Vector2.new(boxWidth, boxHeight)
				entry.square.Color = State.espBoxColor
				entry.square.Thickness = 2
			end
			if entry.inline then
				entry.inline.Visible = true
				entry.inline.Position = Vector2.new(baseX + 1, baseY + 1)
				entry.inline.Size = Vector2.new(math.max(boxWidth - 2, 1), math.max(boxHeight - 2, 1))
				entry.inline.Color = Color3.new(0, 0, 0)
				entry.inline.Thickness = 1
			end
		else
			hideBoxParts()
			local thickness = 2
			local sprites = {}
			if boxType == "Corner" then
				local cornerLength = math.max(math.min(boxWidth, boxHeight) * ESP_CORNER_RATIO, 4)
				sprites = {
					{ baseX, baseY, cornerLength, thickness },
					{ baseX, baseY, thickness, cornerLength },
					{ baseX + boxWidth - cornerLength, baseY, cornerLength, thickness },
					{ baseX + boxWidth - thickness, baseY, thickness, cornerLength },
					{ baseX, baseY + boxHeight - thickness, cornerLength, thickness },
					{ baseX, baseY + boxHeight - cornerLength, thickness, cornerLength },
					{ baseX + boxWidth - cornerLength, baseY + boxHeight - thickness, cornerLength, thickness },
					{ baseX + boxWidth - thickness, baseY + boxHeight - cornerLength, thickness, cornerLength },
				}
			elseif boxType == "Horizontal" then
				sprites = {
					{ baseX, baseY, boxWidth, thickness },
					{ baseX, baseY + boxHeight - thickness, boxWidth, thickness },
				}
			elseif boxType == "Vertical" then
				sprites = {
					{ baseX, baseY, thickness, boxHeight },
					{ baseX + boxWidth - thickness, baseY, thickness, boxHeight },
				}
			end
			for index, sprite in ipairs(sprites) do
				local corner = entry.corners[index]
				if corner then
					corner.Visible = true
					corner.Position = Vector2.new(sprite[1], sprite[2])
					corner.Size = Vector2.new(sprite[3], sprite[4])
					corner.Color = State.espBoxColor
					corner.Transparency = 0
				end
			end
		end
	else
		hideBoxParts()
	end

	if State.espBox and State.espBoxFilled then
		entry.fill.Visible = true
		entry.fill.Position = UDim2.fromOffset(baseX, baseY)
		entry.fill.Size = UDim2.fromOffset(boxWidth, boxHeight)
		entry.fill.BackgroundTransparency = math.clamp(State.espBoxGradientTransparency, 0, 1)
		if State.espBoxFilledGradient then
			entry.fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			entry.fillGradient.Enabled = true
			entry.fillGradient.Color = colorSequence(State.espBoxGradientStart, State.espBoxGradientEnd)
			if State.espBoxGradientRotation then
				if State.espBoxGradientAuto then
					entry.fillGradient.Rotation = math.sin(os.clock() * 2) * 180
				else
					entry.fillGradient.Rotation = State.espBoxGradientAngle
				end
			else
				entry.fillGradient.Rotation = 0
			end
		else
			entry.fill.BackgroundColor3 = State.espBoxColor
			entry.fillGradient.Enabled = false
		end
	else
		entry.fill.Visible = false
	end

	local font = resolveESPFont()
	local localModel = runtime.localModel
	local localTeam = localModel and localModel:GetAttribute("Team") or localPlayer:GetAttribute("Team")
	local team = model:GetAttribute("Team")
	local sameTeam = team ~= nil and localTeam ~= nil and team == localTeam

	if State.espText and State.espName and not (State.espNameTeamCheck and sameTeam) then
		entry.name.Font = font
		entry.name.Visible = true
		entry.name.Position = UDim2.fromOffset(centerX, baseY - 10)
		entry.name.TextColor3 = State.espNameColor
		entry.name.Text = getEntityName(model, State.espNameDisplayName)
	else
		entry.name.Visible = false
	end

	if State.espText and State.espTool then
		local weapon = model:GetAttribute("Weapon") or model:GetAttribute("Weapon1")
		if type(weapon) ~= "string" or weapon == "" then
			weapon = "none"
		end
		entry.tool.Font = font
		entry.tool.Visible = true
		entry.tool.Position = UDim2.fromOffset(centerX, baseY + boxHeight + 15)
		entry.tool.TextColor3 = State.espToolColor
		entry.tool.Text = weapon
	else
		entry.tool.Visible = false
	end

	if State.espText and State.espStuds then
		local distance = (camera.CFrame.Position - rootPos).Magnitude
		entry.studs.Font = font
		entry.studs.Visible = true
		entry.studs.Position = UDim2.fromOffset(centerX, baseY + boxHeight + 5)
		entry.studs.TextColor3 = State.espStudsColor
		entry.studs.Text = string.format("[%.0fm]", distance * 0.28)
	else
		entry.studs.Visible = false
	end

	if State.espBars and State.espHealth then
		local health = model:GetAttribute("Health")
		local maxHealth = model:GetAttribute("MaxHealth")
		if type(health) == "number" then
			if type(maxHealth) ~= "number" or maxHealth <= 0 then
				maxHealth = math.max(health, 100)
			end
			local barWidth = 3
			setBar(
				entry.health,
				baseX - (barWidth + 4),
				baseY,
				barWidth,
				boxHeight,
				health / maxHealth,
				State.espHealthColor1,
				State.espHealthColor2,
				State.espHealthColor3,
				State.espHealthLerp,
				State.espHealthOutline
			)
		else
			hideBar(entry.health)
		end
	else
		hideBar(entry.health)
	end

	if State.espBars and State.espArmor then
		local armor = model:GetAttribute("Armor") or model:GetAttribute("Shield")
		local maxArmor = model:GetAttribute("MaxArmor") or model:GetAttribute("MaxShield") or 100
		if type(armor) == "number" and armor > 0 then
			local barWidth = 3
			setBar(
				entry.armor,
				baseX - (barWidth * 2 + 8),
				baseY,
				barWidth,
				boxHeight,
				armor / maxArmor,
				State.espArmorColor1,
				State.espArmorColor2,
				State.espArmorColor3,
				State.espArmorLerp,
				State.espArmorOutline
			)
		else
			hideBar(entry.armor)
		end
	else
		hideBar(entry.armor)
	end

	return true
end

local function refreshESP()
	local camera = runtime.camera
	if not camera then
		return
	end
	local entities = workspaceService:FindFirstChild("Entities")
	local rendered = {}
	if State.esp and entities then
		local localModel = getLocalModel()
		for _, model in ipairs(entities:GetChildren()) do
			if shouldRenderESP(model, localModel) then
				local entry = espEntries[model]
				if not entry then
					entry = createESPEntry()
					espEntries[model] = entry
				end
				local ok, visible = pcall(renderESPEntry, entry, model, camera)
				if ok and visible then
					rendered[entry] = true
					entry.shown = true
				end
			end
		end
	end
	for model, entry in pairs(espEntries) do
		if not rendered[entry] then
			hideESPEntry(entry)
			entry.shown = false
			if model.Parent == nil or not model:IsDescendantOf(workspaceService) then
				destroyESPEntry(entry)
				espEntries[model] = nil
			end
		end
	end
end

-----------------------------------------------------------------------------------------------
-- Hit feedback (health attribute polling)
-----------------------------------------------------------------------------------------------

local damageCounter = 0

local function spawnDamageNumber(amount, position)
	local anchor = Instance.new("Part")
	anchor.Name = "AuroratDamageAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.1, 0.1, 0.1)
	anchor.Position = position + Vector3.new(0, 1.2, 0)
	anchor.Parent = workspaceService

	local gui = Instance.new("BillboardGui")
	gui.Name = "AuroratDamageGui"
	gui.Size = UDim2.fromOffset(140, 60)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 1000
	gui.Adornee = anchor
	gui.Parent = anchor

	local scale = Instance.new("UIScale")
	scale.Scale = 0.6
	scale.Parent = gui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = tostring(amount)
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.new(0, 0, 0)
	label.TextColor3 = Color3.fromRGB(255, 80, 80)
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 28
	label.Parent = gui

	local fortnite = State.damageNumberStyle == "Fortnite"
	if fortnite then
		label.TextColor3 = amount >= 60 and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(255, 255, 255)
		label.TextSize = 26
	else
		label.TextColor3 = amount >= 60 and Color3.fromRGB(255, 200, 60) or Color3.fromRGB(255, 80, 80)
		label.TextSize = 24
	end

	damageCounter += 1
	local sideOffset = ((damageCounter % 2 == 0) and 1 or -1) * 0.25
	local startPos = anchor.Position
	task.spawn(function()
		local started = os.clock()
		local duration = fortnite and 0.85 or 0.7
		local peakScale = fortnite and 1.15 or 1.0
		while anchor.Parent and os.clock() - started < duration do
			local alpha = (os.clock() - started) / duration
			anchor.Position = startPos + Vector3.new(sideOffset * alpha, (fortnite and 2.2 or 1.6) * alpha, 0)
			if alpha < 0.15 then
				scale.Scale = 0.6 + (peakScale - 0.6) * (alpha / 0.15)
			else
				scale.Scale = peakScale - (alpha - 0.15) * 0.25
			end
			if alpha > 0.6 then
				local fade = (alpha - 0.6) / 0.4
				label.TextTransparency = fade
				label.TextStrokeTransparency = fade
			end
			task.wait()
		end
		anchor:Destroy()
	end)
end

local function spawnHitEffect(position, variant)
	local anchor = Instance.new("Part")
	anchor.Name = "AuroratHitEffect"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.1, 0.1, 0.1)
	anchor.Position = position
	anchor.Parent = workspaceService

	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 0
	emitter.Lifetime = NumberRange.new(0.4, 0.8)
	emitter.Speed = NumberRange.new(8, 16)
	emitter.SpreadAngle = Vector2.new(180, 180)
	if variant == "Sparkle" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 200))
		emitter.Size = NumberSequence.new(0.5)
	elseif variant == "Smoke" then
		emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
		emitter.Color = ColorSequence.new(Color3.fromRGB(120, 120, 120))
		emitter.Size = NumberSequence.new(6)
	else
		emitter.Texture = "rbxasset://textures/particles/fire_main.dds"
		emitter.Color = ColorSequence.new(Color3.fromRGB(255, 160, 40))
		emitter.Size = NumberSequence.new(4)
	end
	emitter.Enabled = false
	emitter.Parent = anchor
	emitter:Emit(12)

	task.delay(2, function()
		anchor:Destroy()
	end)
end

local activeHitChams = {}

local function restoreHitCham(model, data)
	for part, original in pairs(data.originals) do
		if part and part.Parent then
			pcall(function()
				part.Material = original.material
				part.Color = original.color
			end)
		end
	end
end

local function applyHitChams(model)
	local now = os.clock()
	local active = activeHitChams[model]
	if active then
		active.expire = now + 0.4
		return
	end
	local originals = {}
	local any = false
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			originals[descendant] = { material = descendant.Material, color = descendant.Color }
			any = true
		end
	end
	if not any then
		return
	end
	activeHitChams[model] = { expire = now + 0.4, originals = originals }
	for part in pairs(originals) do
		if part.Parent then
			pcall(function()
				part.Material = State.hitChamsMaterial
				part.Color = State.hitChamsColor
			end)
		end
	end
end

---Re-apply active hit chams each frame so the game cannot overwrite them.
local function updateHitChams()
	local now = os.clock()
	for model, data in pairs(activeHitChams) do
		if not model.Parent or now >= data.expire then
			restoreHitCham(model, data)
			activeHitChams[model] = nil
		else
			for part in pairs(data.originals) do
				if part.Parent then
					part.Material = State.hitChamsMaterial
					part.Color = State.hitChamsColor
				end
			end
		end
	end
end

onCleanup(function()
	for model, data in pairs(activeHitChams) do
		restoreHitCham(model, data)
	end
	table.clear(activeHitChams)
end)

local function updateHitFeedback()
	local entities = workspaceService:FindFirstChild("Entities")
	if not entities then
		return
	end
	local now = os.clock()
	local localModel = runtime.localModel
	local recentShot = now - runtime.lastShotTime <= 1.5
	for _, model in ipairs(entities:GetChildren()) do
		if model:IsA("Model") then
			local health = model:GetAttribute("Health")
			if type(health) == "number" then
				local previous = trackedHealth[model]
				if previous and health < previous and recentShot and model ~= localModel and model:GetAttribute("OwnerUserId") ~= localPlayer.UserId then
					local damage = previous - health
					local head = model:FindFirstChild("Head")
					local root = model:FindFirstChild("HumanoidRootPart")
					local position = ((head and head:IsA("BasePart")) and head or (root and root:IsA("BasePart")) and root or nil)
					if position then
						local hitPos = position.Position
						if State.damageNumbersEnabled then
							spawnDamageNumber(math.floor(damage + 0.5), hitPos)
						end
						if State.hitEffectEnabled then
							spawnHitEffect(hitPos, State.hitEffectVariant)
						end
						if State.hitChamsEnabled then
							applyHitChams(model)
						end
						if State.hitSoundEnabled and not Aurorat.hitSoundReplaced then
							playSound(State.hitSoundName, 0.6)
						end
					end
				end
				trackedHealth[model] = health
			end
		end
	end
end

-----------------------------------------------------------------------------------------------
-- Effect test helpers
-----------------------------------------------------------------------------------------------

local function getEffectTestPosition()
	local camera = workspaceService.CurrentCamera
	if camera then
		return (camera.CFrame * CFrame.new(0, -0.8, -5)).Position
	end
	local model = runtime.localModel
	local root = model and model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position + Vector3.new(0, 2, -4)
	end
	return Vector3.new(0, 10, 0)
end

local function getTestChamModel()
	local entities = workspaceService:FindFirstChild("Entities")
	local camera = workspaceService.CurrentCamera
	local origin = camera and camera.CFrame.Position or Vector3.zero
	local best, bestDistance = nil, math.huge
	if entities then
		for _, model in ipairs(entities:GetChildren()) do
			if model:IsA("Model") and model ~= runtime.localModel then
				local root = model:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") then
					local distance = (root.Position - origin).Magnitude
					if distance < bestDistance then
						best, bestDistance = model, distance
					end
				end
			end
		end
	end
	return best or runtime.localModel
end

local killVfxPreviewer = nil

local function testKillVfx()
	local effectName = State.killVfxName
	if not effectName or effectName == "None" then
		local names = getKillVfxNames()
		effectName = #names > 0 and names[math.random(1, #names)] or nil
	end
	if not effectName then
		return false
	end
	if killVfxPreviewer == nil then
		local playerGui = localPlayer:FindFirstChild("PlayerGui")
		local module = playerGui and playerGui:FindFirstChild("KillVFXPreviewer", true)
		if not module then
			module = replicatedStorage:FindFirstChild("KillVFXPreviewer", true)
		end
		if not module then
			local okSearch, found = pcall(function()
				for _, inst in ipairs(game:GetDescendants()) do
					if inst.Name == "KillVFXPreviewer" then
						return inst
					end
				end
			end)
			if okSearch and found then
				module = found
			end
		end
		if module then
			local ok, result = pcall(requireModule, module)
			if ok and type(result) == "table" and type(result.PreviewKillVFX) == "function" then
				killVfxPreviewer = result
			end
		end
	end
	if killVfxPreviewer then
		local ok = pcall(function()
			killVfxPreviewer:PreviewKillVFX(effectName, nil)
		end)
		if ok then
			return true
		end
	end
	return false
end

-----------------------------------------------------------------------------------------------
-- World visuals
-----------------------------------------------------------------------------------------------

local WORLD_ORIGINAL = {}

local function setLighting(property, value)
	if WORLD_ORIGINAL[property] == nil then
		WORLD_ORIGINAL[property] = lightingService[property]
	end
	lightingService[property] = value
end

local function restoreLighting(property)
	if WORLD_ORIGINAL[property] ~= nil then
		lightingService[property] = WORLD_ORIGINAL[property]
		WORLD_ORIGINAL[property] = nil
	end
end

local function applyWorldVisuals()
	if State.ambientEnabled then
		setLighting("Ambient", State.ambientColor)
	else
		restoreLighting("Ambient")
	end
	if State.outdoorAmbientEnabled then
		setLighting("OutdoorAmbient", State.outdoorAmbientColor)
	else
		restoreLighting("OutdoorAmbient")
	end
	if State.fogEnabled then
		setLighting("FogStart", State.fogStart)
		setLighting("FogEnd", State.fogEnd)
		setLighting("FogColor", State.fogColor)
	else
		restoreLighting("FogStart")
		restoreLighting("FogEnd")
		restoreLighting("FogColor")
	end
	if State.removeFog then
		setLighting("FogStart", 100000)
		setLighting("FogEnd", 100000)
	end
	if State.fullbright then
		setLighting("Brightness", 2)
		setLighting("GlobalShadows", false)
		setLighting("ClockTime", 14)
	else
		restoreLighting("Brightness")
		restoreLighting("GlobalShadows")
		restoreLighting("ClockTime")
	end
end

onCleanup(function()
	for property in pairs(WORLD_ORIGINAL) do
		restoreLighting(property)
	end
end)

-----------------------------------------------------------------------------------------------
-- Ragebot firing
-----------------------------------------------------------------------------------------------

local function isGuiVisibleChain(object)
	local node = object
	while node and node ~= game do
		if node:IsA("GuiObject") and not node.Visible then
			return false
		end
		if node:IsA("ScreenGui") and not node.Enabled then
			return false
		end
		node = node.Parent
	end
	return true
end

local function isOwnScriptUi(object)
	local screen = Aurorat.window and Aurorat.window.Screen
	if not screen then
		return false
	end
	local node = object
	while node and node ~= game do
		if node == screen then
			return true
		end
		node = node.Parent
	end
	return false
end

local function isInteractiveGui(object)
	local node = object
	while node and node ~= game do
		if node:IsA("GuiButton") or node:IsA("TextBox") or node:IsA("ScrollingFrame") then
			return true
		end
		if node:IsA("GuiObject") and node.Active then
			return true
		end
		if node:IsA("ScreenGui") then
			break
		end
		node = node.Parent
	end
	return false
end

local function getGuiObjectsAtPoint(x, y)
	local ok, objects = pcall(function()
		return userInputService:GetGuiObjectsAtPosition(x, y)
	end)
	if ok and type(objects) == "table" then
		return objects
	end
	if playerGuiFolder then
		ok, objects = pcall(function()
			return playerGuiFolder:GetGuiObjectsAtPosition(x, y)
		end)
		if ok and type(objects) == "table" then
			return objects
		end
	end
	return nil
end

local function scanForeignInteractiveUi(x, y)
	if not playerGuiFolder then
		return false
	end
	local insetY = 0
	pcall(function()
		insetY = guiService:GetGuiInset().Y
	end)
	local function pointInside(object)
		local position = object.AbsolutePosition
		local size = object.AbsoluteSize
		if x >= position.X and x <= position.X + size.X then
			if y >= position.Y and y <= position.Y + size.Y then
				return true
			end
			if y + insetY >= position.Y and y + insetY <= position.Y + size.Y then
				return true
			end
		end
		return false
	end
	for _, screen in ipairs(playerGuiFolder:GetChildren()) do
		if screen:IsA("ScreenGui") and screen.Enabled then
			for _, object in ipairs(screen:GetDescendants()) do
				if
					(object:IsA("GuiButton") or object:IsA("TextBox") or (object:IsA("GuiObject") and object.Active))
					and isGuiVisibleChain(object)
					and not isOwnScriptUi(object)
					and pointInside(object)
				then
					return true
				end
			end
		end
	end
	return false
end

local function pointInsideObject(x, y, object)
	local position = object.AbsolutePosition
	local size = object.AbsoluteSize
	return x >= position.X and x <= position.X + size.X and y >= position.Y and y <= position.Y + size.Y
end

---Return true when the pointer is on our own Blossom menu or its controls.
local function isPointerOverOwnUi(x, y)
	local screen = Aurorat.window and Aurorat.window.Screen
	if not screen or not screen.Enabled then
		return false
	end
	local root = Aurorat.window.Root
	if root and typeof(root) == "Instance" and root:IsA("GuiObject") and root.Visible and pointInsideObject(x, y, root) then
		return true
	end
	for _, object in ipairs(screen:GetDescendants()) do
		if
			object:IsA("GuiObject")
			and object.Visible
			and (object:IsA("GuiButton") or object:IsA("TextBox") or object:IsA("ScrollingFrame") or object.Active)
		then
			local size = object.AbsoluteSize
			if (size.X < 1800 or size.Y < 950) and pointInsideObject(x, y, object) then
				return true
			end
		end
	end
	return false
end

---Return true when the pointer is over a game UI control (but not our own menu).
local function isMouseOverForeignUi()
	local mouse = userInputService:GetMouseLocation()
	if isPointerOverOwnUi(mouse.X, mouse.Y) then
		return false
	end
	local objects = getGuiObjectsAtPoint(mouse.X, mouse.Y)
	if type(objects) == "table" then
		for _, object in ipairs(objects) do
			if typeof(object) == "Instance" and object:IsA("GuiObject") and isGuiVisibleChain(object) then
				if isOwnScriptUi(object) then
					return false
				end
				if isInteractiveGui(object) then
					return true
				end
			end
		end
	end
	if scanForeignInteractiveUi(mouse.X, mouse.Y) then
		return true
	end
	local focused = nil
	pcall(function()
		focused = userInputService:GetFocusedTextBox()
	end)
	if focused and not isOwnScriptUi(focused) then
		return true
	end
	return false
end

-- Manual clicks also count as our shot for hit feedback timing.
connect(userInputService.InputBegan, function(input, processed)
	if not processed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		runtime.lastShotTime = os.clock()
	end
end)

local function getRagebotTool()
	local shared = getShared()
	local tool = shared and shared.CurrTool
	if type(tool) ~= "table" or tool.IsMelee then
		return nil
	end
	local settings = tool.WSettings
	if type(settings) ~= "table" or settings.Type == "Melee" or type(tool.Shoot) ~= "function" then
		return nil
	end
	return tool, shared, settings
end

local function refillRagebotAmmo(tool, settings)
	if not State.infiniteAmmo or settings.NoAmmo then
		return
	end
	local maxClip = settings.Ammo or tool.WeaponFullClipAmmo
	if type(maxClip) == "number" and maxClip > 0 then
		tool.Ammo = maxClip
	end
	if type(settings.FillAmmo) == "number" then
		tool.FillAmmo = settings.FillAmmo
	end
end

---Fire the held weapon directly through the game's shot remote pipeline.
local function updateRagebotFiring()
	local now = os.clock()
	local target = runtime.ragebotTarget
	runtime.uiBlocked = false
	if not (State.ragebot and target and target.model and target.model.Parent) then
		runtime.nextRagebotShot = 0
		return
	end
	if isMouseOverForeignUi() then
		runtime.uiBlocked = true
		return
	end
	local tool, shared, settings = getRagebotTool()
	if not tool then
		return
	end
	if shared.Swapping or shared.Reloading or shared.UsingAbility or shared.Disabled or shared.Firing then
		return
	end
	refillRagebotAmmo(tool, settings)
	if not settings.NoAmmo and type(tool.Ammo) == "number" and tool.Ammo <= 0 then
		return
	end
	if now < runtime.nextRagebotShot then
		return
	end
	if type(tool.CanFire) == "function" then
		local ok, canFire = pcall(tool.CanFire, tool)
		if ok and not canFire then
			return
		end
	end
	local ok = pcall(tool.Shoot, tool)
	if ok then
		local delay = currentDebounce()
		if State.rapidFire then
			delay = math.max(math.min(delay, State.rapidFireDelay), 0.02)
		end
		runtime.nextRagebotShot = now + math.clamp(delay, 0.02, 0.5)
		runtime.lastShotTime = now
	else
		runtime.nextRagebotShot = now + 0.1
	end
end

-----------------------------------------------------------------------------------------------
-- Aimbot camera
-----------------------------------------------------------------------------------------------

local function angleDelta(from, to)
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

local function aimCameraAt(target, dt)
	local camera = runtime.camera
	if not camera or not target then
		return
	end
	local origin = camera.CFrame.Position
	local direction = target.hitPos - origin
	if direction.Magnitude < 0.1 then
		return
	end
	direction = direction.Unit
	local targetYaw = math.atan2(-direction.X, -direction.Z)
	local targetPitch = math.asin(math.clamp(direction.Y, -1, 1))
	local look = camera.CFrame.LookVector
	local currentYaw = math.atan2(-look.X, -look.Z)
	local currentPitch = math.asin(math.clamp(look.Y, -1, 1))
	local smoothing = math.clamp(State.aimbotSmoothing, 0, 1)
	local alpha = smoothing >= 1 and 1 or 1 - (1 - smoothing) ^ (math.clamp(dt, 0.001, 0.05) * 60)
	local yaw = currentYaw + angleDelta(currentYaw, targetYaw) * alpha
	local pitch = currentPitch + (targetPitch - currentPitch) * alpha
	if EntityPrediction and type(EntityPrediction.SetLook) == "function" then
		pcall(function() EntityPrediction:SetLook(yaw, pitch) end)
	end
	camera.CFrame = CFrame.new(origin) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
end

-----------------------------------------------------------------------------------------------
-- Main render loop
-----------------------------------------------------------------------------------------------

local function updateStatus()
	local text = "Idle"
	if State.ragebot then
		if runtime.ragebotTarget then
			text = "Locked - " .. getEntityName(runtime.ragebotTarget.model, true)
		else
			text = "Scanning"
		end
	elseif State.aimbot and runtime.aimbotTarget then
		text = "Aimbot - " .. getEntityName(runtime.aimbotTarget.model, true)
	elseif State.silentAim then
		if runtime.silentTarget then
			text = "Target - " .. getEntityName(runtime.silentTarget.model, true)
		else
			text = "Ready"
		end
	end
	runtime.status = text
end

local function renderStep(dt)
	if not Aurorat.running then
		return
	end
	runtime.camera = workspaceService.CurrentCamera
	if not runtime.camera then
		return
	end
	getLocalModel()

	-- Silent aim target follows the crosshair FOV; magic bullet targets anywhere.
	if State.silentAim or State.magicBullet then
		runtime.silentTarget = findBestTarget({
			hitparts = State.silentHitparts,
			fov = State.silentFov,
			teamCheck = State.silentTeamCheck,
			maxDistance = State.magicBullet and math.huge or State.silentMaxDistance,
			visibleCheck = false,
			ignoreFov = State.magicBullet,
			mode = "fov",
		})
	else
		runtime.silentTarget = nil
	end

	-- Ragebot picks the closest enemy and reuses the silent aim redirect.
	if State.ragebot then
		runtime.ragebotTarget = findBestTarget({
			hitparts = State.ragebotHitpart,
			fov = 0,
			teamCheck = State.ragebotTeamCheck,
			maxDistance = State.ragebotRange,
			visibleCheck = State.ragebotVisibleCheck and not State.ragebotThroughWalls,
			ignoreFov = true,
			mode = "nearest",
		})
		if runtime.ragebotTarget then
			runtime.silentTarget = runtime.ragebotTarget
		end
	else
		runtime.ragebotTarget = nil
	end

	-- Aimbot rotates the camera when its key is held.
	runtime.aimbotTarget = nil
	if State.aimbot and State.aimbotKeyDown then
		local target = findBestTarget({
			hitparts = State.aimbotHitpart,
			fov = State.aimbotFov,
			teamCheck = State.aimbotTeamCheck,
			maxDistance = State.aimbotMaxDistance,
			visibleCheck = State.aimbotVisibleCheck,
			ignoreFov = false,
			mode = "fov",
		})
		if target then
			runtime.aimbotTarget = target
			aimCameraAt(target, dt)
		end
	end

	updateSlideCooldownBypass()
	updateRagebotFiring()
	updateFov(dt)
	refreshESP()
	updateStatus()
end

runService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, renderStep)

-- Background loop keeps weapon overrides, reload and hit feedback alive.
connect(runService.Heartbeat, function()
	if not Aurorat.running then
		return
	end
	applyWeaponMods()
	updateAutoReload()
	updateAbilityCooldownBypass()
	updateSlideCooldownBypass()
	applySkinChanger()
	applyKillVfxSelection()
	updateHitFeedback()
	updateHitChams()
	applyWorldVisuals()
	local now = os.clock()
	local soundSignature = tostring(State.hitSoundEnabled) .. ":" .. tostring(State.hitSoundName) .. ":" .. tostring(State.shootSoundEnabled) .. ":" .. tostring(State.shootSoundName)
	if soundSignature ~= lastSoundSignature or now - lastSoundScan >= 1 then
		lastSoundSignature = soundSignature
		lastSoundScan = now
		refreshSoundTemplates()
		applySoundReplacements()
	end
end)

-- Install combat hooks after modules are resolved.
installShotHook()
installSpreadHook()
installSoundHooks()
installKillVfxHook()
installAbilityCooldownBypass()
installSlideCooldownBypass()

-----------------------------------------------------------------------------------------------
-- Interface
-----------------------------------------------------------------------------------------------

---Build the window and wire every control to the module state.
local function buildInterface()
	local window = Blossom.new({
		Title = "Aurorat",
		Script = "aurorat recode",
		Build = "release",
		Theme = "Obsidian",
		MenuKey = Enum.KeyCode.RightShift,
	})
	Aurorat.window = window
	local refreshWeaponSkinDropdown = function() end
	window.SerializeExtra = function()
		local weaponSkins = {}
		for weaponName, skin in pairs(State.weaponSkins or {}) do
			if type(weaponName) == "string" and type(skin) == "string" then
				weaponSkins[weaponName] = skin
			end
		end
		return { weaponSkins = weaponSkins }
	end
	window.DeserializeExtra = function(extra)
		State.weaponSkins = {}
		if type(extra) == "table" and type(extra.weaponSkins) == "table" then
			for weaponName, skin in pairs(extra.weaponSkins) do
				if type(weaponName) == "string" and type(skin) == "string" then
					State.weaponSkins[weaponName] = skin
				end
			end
			if not State.skinWeapon then
				for weaponName in pairs(State.weaponSkins) do
					State.skinWeapon = weaponName
					break
				end
			end
		end
		refreshWeaponSkinDropdown()
	end

	-- Make sure the window is shown after a reload race with the old window.
	task.defer(function()
		task.wait()
		if Aurorat.running and window.Screen and window.Screen.Parent and not window.Visible then
			window:SetVisible(true)
		end
	end)

	-- Path to the shipped logo, resolved once.
	local logoAsset = nil
	pcall(function()
		if typeof(isfile) == "function" and (isfile("aurorat recode/assets/logo.png") or isfile("logo.png")) then
			logoAsset = getcustomasset(isfile("aurorat recode/assets/logo.png") and "aurorat recode/assets/logo.png" or "logo.png")
		end
	end)

	-- Swap a Blossom drawn mark for the logo artwork.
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
		text.ZIndex = 51
		text.Parent = tip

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
				local viewport = workspaceService.CurrentCamera.ViewportSize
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
		window.Holder:GetPropertyChangedSignal("Visible"):Connect(function()
			if not window.Holder.Visible then
				depth = 0
				tip.Visible = false
			end
		end)
	end

	local function parseHitparts(value)
		local selected = {}
		for _, name in ipairs(PART_OPTIONS) do
			if value[name] or value == name then
				selected[#selected + 1] = name
			end
		end
		if #selected == 0 then
			selected = { "Head" }
		end
		return selected
	end

	-----------------------------------------------------------------------------------------------
	-- Combat
	-----------------------------------------------------------------------------------------------
	window:Category("Combat", "swords")

	local silentTab = window:Tab({ Name = "Silent Aim", Icon = "crosshair" })
	local silentMain = silentTab:Section({ Name = "Silent Aim", Icon = "crosshair", Side = 1 })
	local silentFov = silentTab:Section({ Name = "FOV", Icon = "eye", Side = 2 })

	silentMain:Toggle({ Name = "Enabled", Default = State.silentAim, Callback = function(value) State.silentAim = value end })
	local hitpartsDropdown = silentMain:Dropdown({
		Name = "Hitparts",
		Options = PART_OPTIONS,
		Default = State.silentHitparts,
		Multi = true,
		Callback = function(value) State.silentHitparts = parseHitparts(value) end,
	})
	addTooltip(hitpartsDropdown, "Pick one or more body parts; the shot is redirected to the first available part.")
	silentMain:Slider({ Name = "FOV Size", Min = 10, Max = 500, Default = State.silentFov, Callback = function(value) State.silentFov = value end })
	silentMain:Toggle({ Name = "Team Check", Default = State.silentTeamCheck, Callback = function(value) State.silentTeamCheck = value end })
	silentMain:Slider({ Name = "Max Distance", Min = 50, Max = 1000, Default = State.silentMaxDistance, Callback = function(value) State.silentMaxDistance = value end })
	silentMain:Toggle({ Name = "Magic Bullet", Default = State.magicBullet, Callback = function(value) State.magicBullet = value end })

	silentFov:Toggle({ Name = "Fill", Default = State.silentFovFill, Callback = function(value) State.silentFovFill = value end })
	silentFov:Colorpicker({ Name = "Fill Color", Default = State.silentFovColor, Callback = function(value) State.silentFovColor = value end })
	silentFov:Toggle({ Name = "Gradient Fill", Default = State.silentFovGradient, Callback = function(value) State.silentFovGradient = value end })
	silentFov:Colorpicker({ Name = "Gradient Start", Default = State.silentFovGradientStart, Callback = function(value) State.silentFovGradientStart = value end })
	silentFov:Colorpicker({ Name = "Gradient End", Default = State.silentFovGradientEnd, Callback = function(value) State.silentFovGradientEnd = value end })
	silentFov:Slider({ Name = "Fill Transparency", Min = 0, Max = 1, Default = State.silentFovFillTransparency, Decimals = 2, Callback = function(value) State.silentFovFillTransparency = value end })
	silentFov:Toggle({ Name = "Spin Fill", Default = State.silentFovSpin, Callback = function(value) State.silentFovSpin = value end })
	silentFov:Slider({ Name = "Spin Speed", Min = 10, Max = 360, Default = State.silentFovSpinSpeed, Callback = function(value) State.silentFovSpinSpeed = value end })
	silentFov:Dropdown({ Name = "Spin Direction", Options = FOV_SPIN_DIRECTIONS, Default = State.silentFovSpinDirection, Callback = function(value) State.silentFovSpinDirection = value end })
	silentFov:Slider({ Name = "Circle Thickness", Min = 1, Max = 6, Default = State.silentFovThickness, Callback = function(value) State.silentFovThickness = value end })
	silentFov:Colorpicker({ Name = "Circle Color", Default = State.silentFovColor, Callback = function(value) State.silentFovColor = value end })
	silentFov:Toggle({ Name = "Outline", Default = State.silentFovOutline, Callback = function(value) State.silentFovOutline = value end })
	silentFov:Slider({ Name = "Outline Thickness", Min = 1, Max = 6, Default = State.silentFovOutlineThickness, Callback = function(value) State.silentFovOutlineThickness = value end })
	silentFov:Colorpicker({ Name = "Outline Color", Default = State.silentFovOutlineColor, Callback = function(value) State.silentFovOutlineColor = value end })

	local aimbotTab = window:Tab({ Name = "Aimbot", Icon = "target" })
	local aimbotSection = aimbotTab:Section({ Name = "Aimbot", Icon = "target", Side = 1 })

	aimbotSection:Toggle({ Name = "Enabled", Default = State.aimbot, Callback = function(value) State.aimbot = value end })
	local aimbotBind = aimbotSection:Keybind({ Name = "Aim Key", Default = Enum.KeyCode.E })
	aimbotBind.OnPress = function() State.aimbotKeyDown = true end
	aimbotBind.OnRelease = function() State.aimbotKeyDown = false end
	aimbotSection:Dropdown({ Name = "Hitpart", Options = PART_OPTIONS, Default = State.aimbotHitpart, Callback = function(value) State.aimbotHitpart = value end })
	aimbotSection:Slider({ Name = "FOV Size", Min = 10, Max = 500, Default = State.aimbotFov, Callback = function(value) State.aimbotFov = value end })
	aimbotSection:Slider({ Name = "Smoothing", Min = 0, Max = 1, Default = State.aimbotSmoothing, Decimals = 2, Callback = function(value) State.aimbotSmoothing = value end })
	aimbotSection:Slider({ Name = "Max Distance", Min = 50, Max = 1000, Default = State.aimbotMaxDistance, Callback = function(value) State.aimbotMaxDistance = value end })
	aimbotSection:Toggle({ Name = "Team Check", Default = State.aimbotTeamCheck, Callback = function(value) State.aimbotTeamCheck = value end })
	aimbotSection:Toggle({ Name = "Visible Only", Default = State.aimbotVisibleCheck, Callback = function(value) State.aimbotVisibleCheck = value end })

	local ragebotTab = window:Tab({ Name = "Ragebot", Icon = "skull" })
	local ragebotSection = ragebotTab:Section({ Name = "Ragebot", Icon = "skull", Side = 1 })

	ragebotSection:Toggle({ Name = "Enabled", Default = State.ragebot, Callback = function(value) State.ragebot = value end })
	ragebotSection:Dropdown({ Name = "Hitpart", Options = PART_OPTIONS, Default = State.ragebotHitpart, Callback = function(value) State.ragebotHitpart = value end })
	ragebotSection:Slider({ Name = "Range", Min = 50, Max = 2000, Default = State.ragebotRange, Callback = function(value) State.ragebotRange = value end })
	ragebotSection:Toggle({ Name = "Team Check", Default = State.ragebotTeamCheck, Callback = function(value) State.ragebotTeamCheck = value end })
	ragebotSection:Toggle({ Name = "Visible Only", Default = State.ragebotVisibleCheck, Callback = function(value) State.ragebotVisibleCheck = value end })
	ragebotSection:Toggle({ Name = "Through Walls", Default = State.ragebotThroughWalls, Callback = function(value) State.ragebotThroughWalls = value end })
	ragebotSection:Divider()
	ragebotSection:Toggle({ Name = "Ragebot Status", Default = State.statusIndicator, Callback = function(value) State.statusIndicator = value end })
	local statusFontDropdown = ragebotSection:Dropdown({
		Name = "Status Font",
		Options = RAGEBOT_STATUS_FONTS,
		Default = State.ragebotStatusFont,
		MaxRows = 12,
		Callback = function(value) State.ragebotStatusFont = value end,
	})
	addTooltip(statusFontDropdown, "Font used for the centered ragebot status label.")

	local exploitsTab = window:Tab({ Name = "Exploits", Icon = "wrench" })
	local exploitsSection = exploitsTab:Section({ Name = "Weapon", Icon = "wrench", Side = 1 })

	exploitsSection:Toggle({ Name = "Infinite Ammo", Default = State.infiniteAmmo, Callback = function(value) State.infiniteAmmo = value end })
	exploitsSection:Toggle({ Name = "Rapid Fire", Default = State.rapidFire, Callback = function(value) State.rapidFire = value end })
	exploitsSection:Slider({ Name = "Rapid Fire Delay", Min = 10, Max = 200, Default = State.rapidFireDelay * 1000, Suffix = "ms", Callback = function(value) State.rapidFireDelay = value / 1000 end })
	exploitsSection:Toggle({ Name = "No Spread", Default = State.noSpread, Callback = function(value) State.noSpread = value end })
	exploitsSection:Toggle({ Name = "No Recoil", Default = State.noRecoil, Callback = function(value) State.noRecoil = value end })
	exploitsSection:Toggle({ Name = "Auto Reload", Default = State.autoReload, Callback = function(value) State.autoReload = value end })

	local cooldownSection = exploitsTab:Section({ Name = "Cooldowns", Icon = "timer", Side = 2 })
	cooldownSection:Toggle({ Name = "No Ability Cooldown", Default = State.noAbilityCooldown, Callback = function(value) State.noAbilityCooldown = value end })
	cooldownSection:Toggle({ Name = "No Slide Cooldown", Default = State.noSlideCooldown, Callback = function(value) State.noSlideCooldown = value end })

	-----------------------------------------------------------------------------------------------
	-- Visuals
	-----------------------------------------------------------------------------------------------
	window:Category("Visuals", "eye")

	local espTab = window:Tab({ Name = "ESP", Icon = "scan" })
	local espSection = espTab:Section({ Name = "ESP", Icon = "scan", Side = 1 })
	local espTextSection = espTab:Section({ Name = "ESP Text", Icon = "type", Side = 2 })

	espSection:Toggle({ Name = "ESP Enabled", Default = State.esp, Callback = function(value) State.esp = value end })
	espSection:Toggle({ Name = "Players", Default = State.espPlayers, Callback = function(value) State.espPlayers = value end })
	espSection:Toggle({ Name = "NPCs", Default = State.espNPCs, Callback = function(value) State.espNPCs = value end })
	espSection:Toggle({ Name = "Team Check", Default = State.espTeamCheck, Callback = function(value) State.espTeamCheck = value end })
	espSection:Dropdown({ Name = "ESP Font", Options = ESP_FONT_NAMES, Default = State.espFont, Callback = function(value) State.espFont = value end })
	espSection:Toggle({ Name = "Box", Default = State.espBox, Callback = function(value) State.espBox = value end })
	espSection:Dropdown({ Name = "Box Type", Options = ESP_BOX_TYPES, Default = State.espBoxType, Callback = function(value) State.espBoxType = value end })
	espSection:Colorpicker({ Name = "Box Color", Default = State.espBoxColor, Callback = function(value) State.espBoxColor = value end })
	espSection:Toggle({ Name = "Box Filled", Default = State.espBoxFilled, Callback = function(value) State.espBoxFilled = value end })
	espSection:Toggle({ Name = "Filled Gradient", Default = State.espBoxFilledGradient, Callback = function(value) State.espBoxFilledGradient = value end })
	espSection:Colorpicker({ Name = "Gradient Start", Default = State.espBoxGradientStart, Callback = function(value) State.espBoxGradientStart = value end })
	espSection:Colorpicker({ Name = "Gradient End", Default = State.espBoxGradientEnd, Callback = function(value) State.espBoxGradientEnd = value end })
	espSection:Slider({ Name = "Filled Transparency", Min = 0, Max = 1, Default = State.espBoxGradientTransparency, Decimals = 2, Callback = function(value) State.espBoxGradientTransparency = value end })
	espSection:Toggle({ Name = "Gradient Rotation", Default = State.espBoxGradientRotation, Callback = function(value) State.espBoxGradientRotation = value end })
	espSection:Toggle({ Name = "Gradient Auto Rotate", Default = State.espBoxGradientAuto, Callback = function(value) State.espBoxGradientAuto = value end })
	espSection:Slider({ Name = "Gradient Angle", Min = 0, Max = 360, Default = State.espBoxGradientAngle, Callback = function(value) State.espBoxGradientAngle = value end })
	espSection:Toggle({ Name = "Bars", Default = State.espBars, Callback = function(value) State.espBars = value end })
	espSection:Toggle({ Name = "Health Bar", Default = State.espHealth, Callback = function(value) State.espHealth = value end })
	espSection:Toggle({ Name = "Health Lerp", Default = State.espHealthLerp, Callback = function(value) State.espHealthLerp = value end })
	espSection:Toggle({ Name = "Health Outline", Default = State.espHealthOutline, Callback = function(value) State.espHealthOutline = value end })
	espSection:Colorpicker({ Name = "Health Color 1", Default = State.espHealthColor1, Callback = function(value) State.espHealthColor1 = value end })
	espSection:Colorpicker({ Name = "Health Color 2", Default = State.espHealthColor2, Callback = function(value) State.espHealthColor2 = value end })
	espSection:Colorpicker({ Name = "Health Color 3", Default = State.espHealthColor3, Callback = function(value) State.espHealthColor3 = value end })
	espSection:Toggle({ Name = "Armor Bar", Default = State.espArmor, Callback = function(value) State.espArmor = value end })
	espSection:Toggle({ Name = "Armor Lerp", Default = State.espArmorLerp, Callback = function(value) State.espArmorLerp = value end })
	espSection:Toggle({ Name = "Armor Outline", Default = State.espArmorOutline, Callback = function(value) State.espArmorOutline = value end })
	espSection:Colorpicker({ Name = "Armor Color 1", Default = State.espArmorColor1, Callback = function(value) State.espArmorColor1 = value end })
	espSection:Colorpicker({ Name = "Armor Color 2", Default = State.espArmorColor2, Callback = function(value) State.espArmorColor2 = value end })
	espSection:Colorpicker({ Name = "Armor Color 3", Default = State.espArmorColor3, Callback = function(value) State.espArmorColor3 = value end })

	espTextSection:Toggle({ Name = "Text", Default = State.espText, Callback = function(value) State.espText = value end })
	espTextSection:Toggle({ Name = "Names", Default = State.espName, Callback = function(value) State.espName = value end })
	espTextSection:Toggle({ Name = "Name Team Check", Default = State.espNameTeamCheck, Callback = function(value) State.espNameTeamCheck = value end })
	espTextSection:Toggle({ Name = "Display Name", Default = State.espNameDisplayName, Callback = function(value) State.espNameDisplayName = value end })
	espTextSection:Colorpicker({ Name = "Name Color", Default = State.espNameColor, Callback = function(value) State.espNameColor = value end })
	espTextSection:Toggle({ Name = "Studs", Default = State.espStuds, Callback = function(value) State.espStuds = value end })
	espTextSection:Colorpicker({ Name = "Studs Color", Default = State.espStudsColor, Callback = function(value) State.espStudsColor = value end })
	espTextSection:Toggle({ Name = "Tool", Default = State.espTool, Callback = function(value) State.espTool = value end })
	espTextSection:Colorpicker({ Name = "Tool Color", Default = State.espToolColor, Callback = function(value) State.espToolColor = value end })

	local previewSection = espTab:Section({ Name = "ESP Preview", Icon = "monitor", Side = 2 })
	local previewItem = previewSection:_item(238, "Preview", "ESP Preview", false)
	local previewFrame = Instance.new("Frame")
	previewFrame.Name = "ESPPreview"
	previewFrame.BackgroundColor3 = Color3.fromRGB(11, 11, 16)
	previewFrame.BorderSizePixel = 0
	previewFrame.Position = UDim2.fromOffset(1, 1)
	previewFrame.Size = UDim2.new(1, -2, 1, -2)
	previewFrame.ClipsDescendants = true
	previewFrame.Parent = previewItem.Frame
	local previewCorner = Instance.new("UICorner")
	previewCorner.CornerRadius = UDim.new(0, 6)
	previewCorner.Parent = previewFrame
	local previewStroke = Instance.new("UIStroke")
	previewStroke.Color = Color3.fromRGB(48, 48, 56)
	previewStroke.Thickness = 1
	previewStroke.Parent = previewFrame

	local previewViewport = Instance.new("ViewportFrame")
	previewViewport.Name = "Viewport"
	previewViewport.BackgroundTransparency = 1
	previewViewport.Size = UDim2.fromScale(1, 1)
	previewViewport.Ambient = Color3.fromRGB(180, 180, 180)
	previewViewport.LightColor = Color3.fromRGB(255, 255, 255)
	previewViewport.LightDirection = Vector3.new(-1, -2, -1)
	previewViewport.Parent = previewFrame
	local previewWorld = Instance.new("WorldModel")
	previewWorld.Parent = previewViewport
	local previewCamera = Instance.new("Camera")
	previewCamera.FieldOfView = 28
	previewCamera.Parent = previewViewport
	previewViewport.CurrentCamera = previewCamera

	local previewOverlay = Instance.new("Frame")
	previewOverlay.Name = "Overlay"
	previewOverlay.BackgroundTransparency = 1
	previewOverlay.Size = UDim2.fromScale(1, 1)
	previewOverlay.ZIndex = 5
	previewOverlay.Parent = previewFrame

	local function newPreviewFrame(parent, name, zindex)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BorderSizePixel = 0
		frame.BackgroundTransparency = 0
		frame.Visible = false
		frame.ZIndex = zindex or 3
		frame.Parent = parent
		return frame
	end
	local previewFill = newPreviewFrame(previewOverlay, "Fill", 1)
	local previewFillGradient = Instance.new("UIGradient")
	previewFillGradient.Parent = previewFill
	local previewOutline = newPreviewFrame(previewOverlay, "Outline", 2)
	previewOutline.BackgroundTransparency = 1
	local previewOutlineStroke = Instance.new("UIStroke")
	previewOutlineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	previewOutlineStroke.Color = Color3.fromRGB(0, 0, 0)
	previewOutlineStroke.Thickness = 1
	previewOutlineStroke.Parent = previewOutline
	local previewBox = newPreviewFrame(previewOverlay, "Box", 3)
	previewBox.BackgroundTransparency = 1
	local previewBoxStroke = Instance.new("UIStroke")
	previewBoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	previewBoxStroke.Thickness = 2
	previewBoxStroke.Parent = previewBox
	local previewCornerParts = {}
	for index = 1, 8 do
		local part = newPreviewFrame(previewOverlay, "Corner" .. index, 3)
		part.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		previewCornerParts[index] = part
	end

	local function newPreviewLabel(name, zindex)
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency = 1
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.fromOffset(0, 16)
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.TextSize = 11
		label.TextStrokeTransparency = 0
		label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.Text = ""
		label.Visible = false
		label.ZIndex = zindex or 4
		label.Parent = previewOverlay
		return label
	end
	local previewName = newPreviewLabel("Name", 4)
	local previewTool = newPreviewLabel("Tool", 4)
	local previewStuds = newPreviewLabel("Studs", 4)

	local previewHealthOutline = newPreviewFrame(previewOverlay, "HealthOutline", 2)
	previewHealthOutline.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	local previewHealthFill = newPreviewFrame(previewOverlay, "HealthFill", 3)
	previewHealthFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	local previewHealthGradient = Instance.new("UIGradient")
	previewHealthGradient.Parent = previewHealthFill
	local previewArmorOutline = newPreviewFrame(previewOverlay, "ArmorOutline", 2)
	previewArmorOutline.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	local previewArmorFill = newPreviewFrame(previewOverlay, "ArmorFill", 3)
	previewArmorFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	local previewArmorGradient = Instance.new("UIGradient")
	previewArmorGradient.Parent = previewArmorFill

	local previewSubject = nil
	local previewBaseRotation = CFrame.new()
	task.spawn(function()
		local ok, objects = pcall(function()
			return game:GetObjects("rbxassetid://138151705692565")
		end)
		if (not ok or type(objects) ~= "table") then
			ok, objects = pcall(function()
				local insertService = game:GetService("InsertService")
				return { insertService:LoadAsset(138151705692565) }
			end)
		end
		local asset = ok and type(objects) == "table" and objects[1] or nil
		if not asset then
			return
		end
		local clonedOk, cloned = pcall(function()
			return asset:Clone()
		end)
		local subject = clonedOk and cloned or asset
		if subject:IsA("Model") then
			local base = subject:FindFirstChildWhichIsA("BasePart", true)
			if not base then
				subject:Destroy()
				return
			end
			for _, descendant in ipairs(subject:GetDescendants()) do
				if descendant:IsA("BasePart") then
					descendant.Anchored = true
					descendant.CanCollide = false
					descendant.CanQuery = false
					descendant.CanTouch = false
				end
			end
			subject.Parent = previewWorld
			local height = 4
			local sizeOk, extents = pcall(function()
				return subject:GetExtentsSize()
			end)
			if sizeOk and extents then
				height = math.max(extents.X, extents.Y, extents.Z, 0.5)
			end
			previewBaseRotation = subject:GetPivot().Rotation
			subject:PivotTo(CFrame.new(0, 0, 0))
			previewSubject = subject
			local distance = height / (2 * 0.58 * math.tan(math.rad(previewCamera.FieldOfView / 2)))
			previewCamera.CFrame = CFrame.lookAt(Vector3.new(0, 0, distance), Vector3.new(0, 0, 0))
		elseif subject:IsA("BasePart") then
			subject.Anchored = true
			subject.CanCollide = false
			subject.CanQuery = false
			subject.CanTouch = false
			previewBaseRotation = subject.CFrame.Rotation
			subject.CFrame = CFrame.new(0, 0, 0)
			subject.Parent = previewWorld
			previewSubject = subject
			local height = math.max(subject.Size.X, subject.Size.Y, subject.Size.Z, 0.5)
			local distance = height / (2 * 0.58 * math.tan(math.rad(previewCamera.FieldOfView / 2)))
			previewCamera.CFrame = CFrame.lookAt(Vector3.new(0, 0, distance), Vector3.new(0, 0, 0))
		else
			subject:Destroy()
		end
	end)

	local previewAngle = 0
	local function updateESPPreview(dt)
		if not Aurorat.running then
			return
		end
		previewAngle = (previewAngle + (dt or 0.016) * 38) % 360
		if previewSubject and previewSubject.Parent then
			local spin = CFrame.Angles(0, math.rad(previewAngle), 0)
			if previewSubject:IsA("Model") then
				previewSubject:PivotTo(previewBaseRotation * spin)
			else
				previewSubject.CFrame = previewBaseRotation * spin
			end
		end
		local size = previewFrame.AbsoluteSize
		if size.X < 40 or size.Y < 40 then
			return
		end
		local w, h = size.X, size.Y
		local boxHeight = h * 0.62
		local boxWidth = math.max(boxHeight * 0.47, 42)
		local baseX = (w - boxWidth) / 2
		local baseY = (h - boxHeight) / 2
		local centerX = w / 2

		local function hidePreviewBox()
			previewBox.Visible = false
			previewOutline.Visible = false
			for index = 1, 8 do
				previewCornerParts[index].Visible = false
			end
		end
		if State.espBox then
			hidePreviewBox()
			local boxType = State.espBoxType
			if boxType ~= "Corner" and boxType ~= "Horizontal" and boxType ~= "Vertical" then
				boxType = "Full"
			end
			if boxType == "Full" then
				previewBox.Visible = true
				previewBox.Position = UDim2.fromOffset(baseX, baseY)
				previewBox.Size = UDim2.fromOffset(boxWidth, boxHeight)
				previewBoxStroke.Color = State.espBoxColor
				previewBoxStroke.Thickness = 2
				previewOutline.Visible = true
				previewOutline.Position = UDim2.fromOffset(baseX - 1, baseY - 1)
				previewOutline.Size = UDim2.fromOffset(boxWidth + 2, boxHeight + 2)
			else
				local thickness = 2
				local sprites = {}
				if boxType == "Corner" then
					local cornerLength = math.max(math.min(boxWidth, boxHeight) * ESP_CORNER_RATIO, 4)
					sprites = {
						{ baseX, baseY, cornerLength, thickness },
						{ baseX, baseY, thickness, cornerLength },
						{ baseX + boxWidth - cornerLength, baseY, cornerLength, thickness },
						{ baseX + boxWidth - thickness, baseY, thickness, cornerLength },
						{ baseX, baseY + boxHeight - thickness, cornerLength, thickness },
						{ baseX, baseY + boxHeight - cornerLength, thickness, cornerLength },
						{ baseX + boxWidth - cornerLength, baseY + boxHeight - thickness, cornerLength, thickness },
						{ baseX + boxWidth - thickness, baseY + boxHeight - cornerLength, thickness, cornerLength },
					}
				elseif boxType == "Horizontal" then
					sprites = {
						{ baseX, baseY, boxWidth, thickness },
						{ baseX, baseY + boxHeight - thickness, boxWidth, thickness },
					}
				else
					sprites = {
						{ baseX, baseY, thickness, boxHeight },
						{ baseX + boxWidth - thickness, baseY, thickness, boxHeight },
					}
				end
				for index, sprite in ipairs(sprites) do
					local part = previewCornerParts[index]
					if part then
						part.Visible = true
						part.Position = UDim2.fromOffset(sprite[1], sprite[2])
						part.Size = UDim2.fromOffset(sprite[3], sprite[4])
						part.BackgroundColor3 = State.espBoxColor
					end
				end
			end
			if State.espBoxFilled then
				previewFill.Visible = true
				previewFill.Position = UDim2.fromOffset(baseX, baseY)
				previewFill.Size = UDim2.fromOffset(boxWidth, boxHeight)
				previewFill.BackgroundTransparency = math.clamp(State.espBoxGradientTransparency, 0, 1)
				if State.espBoxFilledGradient then
					previewFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					previewFillGradient.Enabled = true
					previewFillGradient.Color = colorSequence(State.espBoxGradientStart, State.espBoxGradientEnd)
					if State.espBoxGradientRotation then
						if State.espBoxGradientAuto then
							previewFillGradient.Rotation = math.sin(os.clock() * 2) * 180
						else
							previewFillGradient.Rotation = State.espBoxGradientAngle
						end
					else
						previewFillGradient.Rotation = 0
					end
				else
					previewFill.BackgroundColor3 = State.espBoxColor
					previewFillGradient.Enabled = false
				end
			else
				previewFill.Visible = false
			end
		else
			hidePreviewBox()
			previewFill.Visible = false
		end

		local font = resolveESPFont()
		if State.espText and State.espName then
			previewName.Visible = true
			previewName.Font = font
			previewName.Position = UDim2.fromOffset(centerX, baseY - 10)
			previewName.TextColor3 = State.espNameColor
			previewName.Text = State.espNameDisplayName and "Preview Target" or "PreviewTarget"
		else
			previewName.Visible = false
		end
		if State.espText and State.espTool then
			previewTool.Visible = true
			previewTool.Font = font
			previewTool.Position = UDim2.fromOffset(centerX, baseY + boxHeight + 15)
			previewTool.TextColor3 = State.espToolColor
			previewTool.Text = "Bolt Sniper"
		else
			previewTool.Visible = false
		end
		if State.espText and State.espStuds then
			previewStuds.Visible = true
			previewStuds.Font = font
			previewStuds.Position = UDim2.fromOffset(centerX, baseY + boxHeight + 5)
			previewStuds.TextColor3 = State.espStudsColor
			previewStuds.Text = "[18m]"
		else
			previewStuds.Visible = false
		end

		local function updatePreviewBar(outline, fill, gradient, x, fraction, c1, c2, c3, showOutline)
			outline.Visible = true
			outline.BackgroundTransparency = showOutline and 0 or 1
			outline.Position = UDim2.fromOffset(x - 1, baseY - 1)
			outline.Size = UDim2.fromOffset(5, boxHeight + 2)
			fill.Visible = true
			fill.Position = UDim2.fromOffset(x, baseY + (1 - fraction) * boxHeight)
			fill.Size = UDim2.fromOffset(3, math.max(fraction * boxHeight, 0.01))
			fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			fill.BackgroundTransparency = 0
			gradient.Color = gradientThree(c1, c2, c3)
			gradient.Rotation = 90
		end
		if State.espBars and State.espHealth then
			updatePreviewBar(previewHealthOutline, previewHealthFill, previewHealthGradient, baseX - 7, 0.78, State.espHealthColor1, State.espHealthColor2, State.espHealthColor3, State.espHealthOutline)
		else
			previewHealthOutline.Visible = false
			previewHealthFill.Visible = false
		end
		if State.espBars and State.espArmor then
			updatePreviewBar(previewArmorOutline, previewArmorFill, previewArmorGradient, baseX - 14, 0.62, State.espArmorColor1, State.espArmorColor2, State.espArmorColor3, State.espArmorOutline)
		else
			previewArmorOutline.Visible = false
			previewArmorFill.Visible = false
		end
	end
	connect(runService.RenderStepped, updateESPPreview)

	local skinsTab = window:Tab({ Name = "Skins", Icon = "palette" })
	local skinsSection = skinsTab:Section({ Name = "Weapon Skins", Icon = "palette", Side = 1 })
	local killFxSection = skinsTab:Section({ Name = "Kill FX", Icon = "skull", Side = 2 })

	local skinOptions = { "None" }
	for _, skinName in ipairs(getGunSkinNames()) do
		skinOptions[#skinOptions + 1] = skinName
	end
	local killVfxOptions = { "None", "Random" }
	for _, effectName in ipairs(getKillVfxNames()) do
		if effectName ~= "None" and effectName ~= "Random" then
			killVfxOptions[#killVfxOptions + 1] = effectName
		end
	end

	skinsSection:Toggle({ Name = "Skin Changer", Default = State.skinChangerEnabled, Callback = function(value) State.skinChangerEnabled = value end })
	local placeholderWeapon = "No Weapon"
	local weaponNames = getLocalWeaponNames()
	if #weaponNames == 0 then
		weaponNames = { placeholderWeapon }
	end
	local function hasWeaponOption(name)
		for _, value in ipairs(weaponNames) do
			if value == name then
				return true
			end
		end
		return false
	end
	local initialWeapon = type(State.skinWeapon) == "string" and State.skinWeapon or nil
	if not initialWeapon or not hasWeaponOption(initialWeapon) then
		local sharedState = getShared()
		local currentName = sharedState and sharedState.CurrTool and sharedState.CurrTool.Name
		if currentName and hasWeaponOption(currentName) then
			initialWeapon = currentName
		elseif weaponNames[1] ~= placeholderWeapon then
			initialWeapon = weaponNames[1]
		else
			initialWeapon = nil
		end
	end
	State.skinWeapon = initialWeapon
	local skinDropdown
	local weaponDropdown = skinsSection:Dropdown({
		Name = "Skin Weapon",
		Options = weaponNames,
		Default = initialWeapon or placeholderWeapon,
		Callback = function(value)
			State.skinWeapon = value ~= placeholderWeapon and value or nil
			if skinDropdown then
				skinDropdown:Set((State.skinWeapon and State.weaponSkins[State.skinWeapon]) or "None", true)
			end
		end,
	})
	addTooltip(weaponDropdown, "Choose which weapon to configure a separate skin for.")
	skinDropdown = skinsSection:Dropdown({
		Name = "Weapon Skin",
		Options = skinOptions,
		Default = (initialWeapon and State.weaponSkins[initialWeapon]) or "None",
		Callback = function(value)
			local weaponName = State.skinWeapon
			if type(weaponName) ~= "string" then
				return
			end
			if value == "None" then
				State.weaponSkins[weaponName] = nil
			else
				State.weaponSkins[weaponName] = value
			end
		end,
	})
	addTooltip(skinDropdown, "Applies only to the weapon selected in Skin Weapon.")
	refreshWeaponSkinDropdown = function()
		if skinDropdown then
			skinDropdown:Set((State.skinWeapon and State.weaponSkins[State.skinWeapon]) or "None", true)
		end
	end
	local lastWeaponOptionsKey = ""
	task.spawn(function()
		while Aurorat.running do
			local names = getLocalWeaponNames()
			if #names == 0 then
				names = { placeholderWeapon }
			end
			local key = table.concat(names, "\0")
			if key ~= lastWeaponOptionsKey then
				lastWeaponOptionsKey = key
				weaponDropdown:SetOptions(names)
				local valid = false
				for _, name in ipairs(names) do
					if name == State.skinWeapon then
						valid = true
						break
					end
				end
				if not valid then
					local sharedState = getShared()
					local currentName = sharedState and sharedState.CurrTool and sharedState.CurrTool.Name
					local fallback = nil
					for _, name in ipairs(names) do
						if name == currentName then
							fallback = currentName
							break
						end
					end
					if not fallback and names[1] ~= placeholderWeapon then
						fallback = names[1]
					end
					State.skinWeapon = fallback
					weaponDropdown:Set(fallback or placeholderWeapon, true)
					skinDropdown:Set((fallback and State.weaponSkins[fallback]) or "None", true)
				end
			end
			task.wait(0.5)
		end
	end)

	killFxSection:Toggle({ Name = "Kill FX Changer", Default = State.killVfxEnabled, Callback = function(value) State.killVfxEnabled = value end })
	local killVfxDropdown = killFxSection:Dropdown({
		Name = "Kill VFX",
		Options = killVfxOptions,
		Default = State.killVfxName,
		Callback = function(value) State.killVfxName = value end,
	})
	addTooltip(killVfxDropdown, "Overrides the kill effect played for your kills.")
	killFxSection:Button({ Name = "Test Kill FX", Callback = function()
		if testKillVfx() then
			window:Notify({ Text = "Playing Kill FX preview.", Icon = "play" })
		else
			window:Notify({ Text = "Kill FX preview is unavailable here." })
		end
	end })

	local worldTab = window:Tab({ Name = "World", Icon = "globe" })
	local worldSection = worldTab:Section({ Name = "World Visuals", Icon = "globe", Side = 1 })
	local effectsSection = worldTab:Section({ Name = "Effects", Icon = "sparkles", Side = 2 })

	worldSection:Toggle({ Name = "Ambient", Default = State.ambientEnabled, Callback = function(value) State.ambientEnabled = value end })
	worldSection:Colorpicker({ Name = "Ambient Color", Default = State.ambientColor, Callback = function(value) State.ambientColor = value end })
	worldSection:Toggle({ Name = "Outdoor Ambient", Default = State.outdoorAmbientEnabled, Callback = function(value) State.outdoorAmbientEnabled = value end })
	worldSection:Colorpicker({ Name = "Outdoor Color", Default = State.outdoorAmbientColor, Callback = function(value) State.outdoorAmbientColor = value end })
	worldSection:Toggle({ Name = "Fog", Default = State.fogEnabled, Callback = function(value) State.fogEnabled = value end })
	worldSection:Slider({ Name = "Fog Start", Min = 0, Max = 10000, Default = State.fogStart, Callback = function(value) State.fogStart = value end })
	worldSection:Slider({ Name = "Fog End", Min = 0, Max = 100000, Default = State.fogEnd, Callback = function(value) State.fogEnd = value end })
	worldSection:Colorpicker({ Name = "Fog Color", Default = State.fogColor, Callback = function(value) State.fogColor = value end })
	worldSection:Toggle({ Name = "Remove Fog", Default = State.removeFog, Callback = function(value) State.removeFog = value end })
	worldSection:Toggle({ Name = "Fullbright", Default = State.fullbright, Callback = function(value) State.fullbright = value end })

	effectsSection:Toggle({ Name = "Hit Sound", Default = State.hitSoundEnabled, Callback = function(value) State.hitSoundEnabled = value end })
	effectsSection:Dropdown({ Name = "Hit Sound Select", Options = HIT_SOUNDS, Default = State.hitSoundName, Callback = function(value) State.hitSoundName = value end })
	effectsSection:Toggle({ Name = "Hit Effect", Default = State.hitEffectEnabled, Callback = function(value) State.hitEffectEnabled = value end })
	effectsSection:Dropdown({ Name = "Hit Effect Variant", Options = { "Explosion", "Sparkle", "Smoke" }, Default = State.hitEffectVariant, Callback = function(value) State.hitEffectVariant = value end })
	effectsSection:Toggle({ Name = "Hit Chams", Default = State.hitChamsEnabled, Callback = function(value) State.hitChamsEnabled = value end })
	effectsSection:Colorpicker({ Name = "Chams Color", Default = State.hitChamsColor, Callback = function(value) State.hitChamsColor = value end })
	effectsSection:Dropdown({
		Name = "Chams Material",
		Options = CHAM_MATERIALS,
		Default = tostring(State.hitChamsMaterial),
		Callback = function(value)
			State.hitChamsMaterial = Enum.Material[value] or Enum.Material.ForceField
		end,
	})
	effectsSection:Toggle({ Name = "Damage Numbers", Default = State.damageNumbersEnabled, Callback = function(value) State.damageNumbersEnabled = value end })
	effectsSection:Dropdown({ Name = "Damage Number Style", Options = { "Phantom Forces", "Fortnite" }, Default = State.damageNumberStyle, Callback = function(value) State.damageNumberStyle = value end })
	effectsSection:Toggle({ Name = "Shoot Sound", Default = State.shootSoundEnabled, Callback = function(value) State.shootSoundEnabled = value end })
	effectsSection:Toggle({ Name = "Replace Weapon Sounds", Default = State.weaponSoundsEnabled, Callback = function(value) State.weaponSoundsEnabled = value end })
	effectsSection:Dropdown({ Name = "Shoot Sound Select", Options = SHOOT_SOUNDS, Default = State.shootSoundName, Callback = function(value) State.shootSoundName = value end })
	effectsSection:Divider()
	effectsSection:Label({ Name = "Effect Tests" })
	effectsSection:Button({ Name = "Test Hit Sound", Callback = function()
		if State.hitSoundName == "None" then
			window:Notify({ Text = "Select a hit sound first." })
			return
		end
		playSound(State.hitSoundName, 0.7)
		window:Notify({ Text = 'Playing hit sound: ' .. State.hitSoundName, Icon = "play" })
	end })
	effectsSection:Button({ Name = "Test Hit Effect", Callback = function()
		spawnHitEffect(getEffectTestPosition(), State.hitEffectVariant)
		window:Notify({ Text = 'Playing hit effect: ' .. State.hitEffectVariant, Icon = "sparkles" })
	end })
	effectsSection:Button({ Name = "Test Hit Chams", Callback = function()
		local model = getTestChamModel()
		if model then
			applyHitChams(model)
			window:Notify({ Text = "Applied test hit chams.", Icon = "eye" })
		else
			window:Notify({ Text = "No target available for chams test." })
		end
	end })
	effectsSection:Button({ Name = "Test Damage Number", Callback = function()
		spawnDamageNumber(100, getEffectTestPosition())
		window:Notify({ Text = 'Damage number style: ' .. State.damageNumberStyle, Icon = "play" })
	end })
	effectsSection:Button({ Name = "Test Shoot Sound", Callback = function()
		if State.shootSoundName == "None" then
			window:Notify({ Text = "Select a shoot sound first." })
			return
		end
		playSound(State.shootSoundName, 0.7)
		window:Notify({ Text = 'Playing shoot sound: ' .. State.shootSoundName, Icon = "play" })
	end })
	effectsSection:Button({ Name = "Test Weapon Sounds", Callback = function()
		local names = {}
		for _, soundName in ipairs(SHOOT_SOUNDS) do
			if soundName ~= "None" then
				names[#names + 1] = soundName
			end
		end
		if #names == 0 then
			window:Notify({ Text = "No weapon sounds available." })
			return
		end
		local picked = names[math.random(1, #names)]
		playSound(picked, 0.6)
		window:Notify({ Text = 'Playing weapon sound: ' .. picked, Icon = "volume" })
	end })

	-----------------------------------------------------------------------------------------------
	-- Settings
	-----------------------------------------------------------------------------------------------
	window:Category("Settings", "settings")

	local settingsTab = window:Tab({ Name = "Settings", Icon = "settings" })
	window:BuildSettings(settingsTab)
	local unloadSection = settingsTab:Section({ Name = "Script", Icon = "power", Side = 2 })
	unloadSection:Button({ Name = "Unload Script", Callback = function() Aurorat.destroy() end })

	-----------------------------------------------------------------------------------------------
	-- Status indicator label
	-----------------------------------------------------------------------------------------------
	local statusGui = makeGui("AuroratStatus")
	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.fromOffset(460, 36)
	statusLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	statusLabel.Position = UDim2.fromScale(0.5, 0.5)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Font = Enum.Font.SciFi
	statusLabel.TextSize = 16
	statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	statusLabel.TextStrokeTransparency = 0
	statusLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	statusLabel.Text = "Ragebot: Idle"
	statusLabel.Parent = statusGui
	statusLabel.Visible = State.statusIndicator and State.ragebot
	task.spawn(function()
		while Aurorat.running do
			statusLabel.Visible = State.statusIndicator and State.ragebot
			local fontName = State.ragebotStatusFont
			if type(fontName) == "string" then
				local ok, resolvedFont = pcall(function() return Enum.Font[fontName] end)
				if ok and resolvedFont then
					statusLabel.Font = resolvedFont
				end
			end
			statusLabel.Text = "Ragebot: " .. runtime.status
			task.wait(0.1)
		end
	end)
end

---Handle initialization failures.
---@param errorMessage string
local function onInitializeError(errorMessage)
	warn("Aurorat failed to initialize.")
	warn(errorMessage)
	warn(debug.traceback())
end

-- Build the interface last so the module is already answering.
xpcall(buildInterface, onInitializeError)

return Aurorat
