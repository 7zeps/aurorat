--[=[
	Aurorat - Zee Hood (138014591158268)

	Standalone Zee Hood build using the game's live gun protocol and anticheat
	bypass, with silent aim, aimbot, ragebot and highlight/tracer checks on the
	Blossom interface.
]=]

local PLACE_ID = 138014591158268
if game.PlaceId ~= PLACE_ID then
	return warn("Aurorat: this build is for Zee Hood only.")
end

if not shared then
	return warn("No shared, no script.")
end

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
local CONFIG_FOLDER = "aurorat recode/zeehood"
local CONFIG_SETTINGS_FOLDER = CONFIG_FOLDER .. "/settings"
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
	ensureFolder("aurorat recode/settings")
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
