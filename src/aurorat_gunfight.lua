--[==[
	Aurorat - GUNFIGHT
	Standalone support using the Blossom UI library.
]==]

local GF_PLACE_ID = 78246366006885
if game.PlaceId ~= GF_PLACE_ID then
	return warn("[Aurorat] aurorat_gunfight.lua only supports GUNFIGHT (" .. tostring(GF_PLACE_ID) .. ").")
end

if typeof(getgenv) == "function" then
	local old = getgenv().AuroratDaHoodV3
	if type(old) == "table" and type(old.Destroy) == "function" then
		pcall(old.Destroy, old)
	end
end
if shared.Aurorat and type(shared.Aurorat) == "table" and type(shared.Aurorat.destroy) == "function" then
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
	local object: any = {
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
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		ok = pcall(function() screen.Parent = playerGui end)
	end
	if not ok or not screen.Parent then
		if typeof(gethui) == "function" then
			ok = pcall(function() screen.Parent = gethui() end)
		end
		if not ok or not screen.Parent then
			ok = pcall(function() screen.Parent = game:GetService("CoreGui") end)
		end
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
local CONFIG_FOLDER = "aurorat recode/aurorat recode/settings/games/gunfight"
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
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer

local function screenCenter(camera)
	local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	return Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
end

-- Module table and shared teardown state.
local Aurorat: any = {
	running = true,
	connections = {},
	cleanups = {},
	runtime = {},
}
if shared.Aurorat and shared.Aurorat.destroy then
	pcall(shared.Aurorat.destroy)
end
shared.Aurorat = Aurorat

local function connect(signal, callback)
	local connection = signal:Connect(callback)
	Aurorat.connections[#Aurorat.connections + 1] = connection
	return connection
end

local function onCleanup(callback)
	Aurorat.cleanups[#Aurorat.cleanups + 1] = callback
end

-- Part names used across combat, ESP and feedback.
local PART_OPTIONS = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
local PART_ALIASES = {
	["Head"] = { "Head" },
	["Torso"] = { "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart" },
	["Left Arm"] = { "LeftUpperArm", "Left Arm", "LeftArm" },
	["Right Arm"] = { "RightUpperArm", "Right Arm", "RightArm" },
	["Left Leg"] = { "LeftUpperLeg", "Left Leg", "LeftLeg" },
	["Right Leg"] = { "RightUpperLeg", "Right Leg", "RightLeg" },
}

-- All user-facing settings. Blossom controls write into this table.
local State = {
	-- Silent aim
	silentEnabled = false,
	silentHitparts = { Head = true },
	silentChances = { Head = 100, Torso = 75, ["Left Arm"] = 60, ["Right Arm"] = 60, ["Left Leg"] = 60, ["Right Leg"] = 60 },
	silentFov = 150,
	silentMaxDistance = 500,
	silentTeamCheck = true,
	silentVisible = false,

	-- Silent aim FOV visuals
	silentFovFill = false,
	silentFovColor = Color3.new(1, 1, 1),
	silentFovGradient = false,
	silentFovGradientStart = Color3.fromRGB(255, 255, 255),
	silentFovGradientEnd = Color3.fromRGB(0, 0, 0),
	silentFovFillTransparency = 0.85,
	silentFovSpin = false,
	silentFovSpinSpeed = 90,
	silentFovSpinDirection = "Clockwise",
	silentFovOutline = true,
	silentFovOutlineType = "Outside",
	silentFovOutlineWidth = 2,
	silentFovOutlineColor = Color3.new(1, 1, 1),

	-- Ragebot
	ragebotEnabled = false,
	ragebotHitpart = "Head",
	ragebotRange = 500,
	ragebotTeamCheck = true,
	rageStatusEnabled = true,
	rageStatusFont = "SciFi",

	-- Exploits
	noSpread = false,
	noRecoil = false,
	magicBullet = false,
	recoilControl = 0,

	-- ESP
	espEnabled = false,
	espPlayers = true,
	espBots = true,
	espTeamCheck = true,
	espMaxDistance = 500,
	espBoxes = true,
	espBoxSize = "dynamic",
	espBoxColor1 = Color3.new(1, 1, 1),
	espBoxColor2 = Color3.new(1, 1, 1),
	espBoxColor3 = Color3.new(1, 1, 1),
	espOutline = true,
	espOutlineColor = Color3.new(0, 0, 0),
	espBoxFill = false,
	espBoxFillTransparency = 85,
	espBoxFillColor1 = Color3.new(1, 1, 1),
	espBoxFillColor2 = Color3.new(1, 1, 1),
	espBoxFillColor3 = Color3.new(1, 1, 1),
	espBoxFillColor4 = Color3.new(1, 1, 1),
	espNames = true,
	espNameType = "displayname",
	espNameColor1 = Color3.new(1, 1, 1),
	espNameColor2 = Color3.new(1, 1, 1),
	espNameColor3 = Color3.new(1, 1, 1),
	espNameOutline = true,
	espNameOutlineColor = Color3.new(0, 0, 0),
	espDistance = true,
	espDistanceFormat = "{distance}m",
	espDistanceColor1 = Color3.new(1, 1, 1),
	espDistanceColor2 = Color3.new(1, 1, 1),
	espDistanceColor3 = Color3.new(1, 1, 1),
	espDistanceOutline = true,
	espDistanceOutlineColor = Color3.new(0, 0, 0),
	espTool = true,
	espToolColor1 = Color3.new(1, 1, 1),
	espToolColor2 = Color3.new(1, 1, 1),
	espToolColor3 = Color3.new(1, 1, 1),
	espToolOutline = true,
	espToolOutlineColor = Color3.new(0, 0, 0),
	espHealth = true,
	espHealthColor1 = Color3.fromRGB(255, 80, 90),
	espHealthColor2 = Color3.fromRGB(255, 220, 100),
	espHealthColor3 = Color3.fromRGB(90, 225, 120),
	espHealthOutline = true,
	espHealthOutlineColor = Color3.new(0, 0, 0),
	espArmor = false,
	espArmorColor1 = Color3.fromRGB(90, 120, 255),
	espArmorColor2 = Color3.fromRGB(120, 220, 255),
	espArmorColor3 = Color3.fromRGB(225, 245, 255),
	espArmorOutline = true,
	espArmorOutlineColor = Color3.new(0, 0, 0),

	-- Hitsounds
	hitSoundEnabled = false,
	hitSound = "minecraft bow",
	hitSoundVolume = 30,
	hitSoundPitch = 1,

	-- Shoot sounds
	shootSoundEnabled = false,
	shootSoundAsset = "ak105",
	shootSoundCustomAsset = "",
	shootSoundVolume = 100,
	shootSoundSpeed = 100,
	shootSoundStart = 0,

	-- Skin changer
	skinEnabled = false,
	skinWeapon = "AKM",
	skinWeapons = {},

	-- Spoofers
	usernameSpooferEnabled = false,
	usernameSpooferName = "aurorat",
	displayNameSpooferEnabled = false,
	displayNameSpooferName = "aurorat",
	avatarSpooferEnabled = false,
	avatarSpooferUserId = "",

	-- World visuals.
	LightingEnabled = false, Time = 14, Brightness = 2, Exposure = 0, Latitude = 41,
	AmbientEnabled = false, Ambient = Color3.fromRGB(128, 128, 128), OutdoorAmbient = Color3.fromRGB(128, 128, 128),
	ColorTop = Color3.new(1, 1, 1), ColorBottom = Color3.new(1, 1, 1),
	ShadowsEnabled = false, Shadows = true,
	ShadowSoftEnabled = false, ShadowSoftPercent = 20,
	AtmosphereEnabled = false, AtmosphereColor = Color3.new(1, 1, 1), AtmosphereDecay = Color3.fromRGB(106, 112, 125), Density = 0.3,
	AtmosphereOffset = 0, Haze = 1, Glare = 0,
	FogEnabled = false, FogColor = Color3.new(1, 1, 1), FogStart = 0, FogEnd = 500,
	SkyEnabled = false, SkyPreset = "default", Celestial = true, Stars = 3000, SunSize = 21, MoonSize = 11, SkyYaw = 0,
	FovEnabled = false, Fov = 70,
	AspectEnabled = false, Aspect = "native", ViewStretch = 1,
	ZoomEnabled = false, ZoomMin = 0.5, ZoomMax = 128,
	CameraOffsetEnabled = false, CameraX = 0, CameraY = 0, CameraZ = 0,
	ColorEnabled = false, Tint = Color3.new(1, 1, 1), Contrast = 0, Saturation = 0, ColorBrightness = 0,
	BloomEnabled = false, BloomIntensity = 1, BloomSize = 24, BloomThreshold = 2,
	SunRaysEnabled = false, SunIntensity = 0.2, SunSpread = 1,
	BlurEnabled = false, BlurSize = 6,
	DepthEnabled = false, FocusDistance = 42, FocusRadius = 26, NearIntensity = 0.12, FarIntensity = 0.38,
	EnvEnabled = false, EnvDiffuse = 1, EnvSpecular = 1,
	AmbienceEnabled = false, AmbienceType = "Rain", AmbienceVolume = 50,
	WaterEnabled = false, WaterColor = Color3.new(1, 1, 1), WaterTransparency = 0.3, WaterReflectance = 1, WaveSize = 0.15, WaveSpeed = 10,
	CloudsEnabled = false, CloudColor = Color3.new(1, 1, 1), CloudCover = 0.5, CloudDensity = 0.5,
	WindEnabled = false, WindSpeed = 10, WindDirection = 0,

	-- Weather.
	WeatherEnabled = false, WeatherType = "Snow", WeatherDensity = 100, WeatherSize = 100, WeatherSpeed = 100,
	WeatherLifetime = 100, WeatherOpacity = 85, WeatherTimeScale = 1, WeatherRadius = 50, WeatherHeight = 22,
	WeatherIntensity = 1, WeatherStartColor = Color3.new(1, 1, 1), WeatherMidColor = Color3.new(1, 1, 1), WeatherEndColor = Color3.new(1, 1, 1),
}
Aurorat.State = State

-- Shared runtime containers.
local R = Aurorat.runtime
R.botWrappers = setmetatable({}, { __mode = "k" })
R.recentTargets = setmetatable({}, { __mode = "k" })
R.lastHP = setmetatable({}, { __mode = "k" })
R.lastStates = {}

-----------------------------------------------------------------------------------------------
-- Entity helpers
-----------------------------------------------------------------------------------------------

local function botEntity(model)
	local wrapper = R.botWrappers[model]
	if not wrapper then
		wrapper = {
			Name = model.Name,
			DisplayName = model.Name,
			Character = model,
			Parent = model.Parent,
			UserId = -1,
			Neutral = true,
			IsAuroratNPC = true,
		}
		wrapper.FindFirstChild = function() return nil end
		wrapper.GetAttribute = function() return nil end
		R.botWrappers[model] = wrapper
	end
	wrapper.Character = model
	wrapper.Parent = model.Parent
	return wrapper
end
Aurorat.botEntity = botEntity

local function collectEntities()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			list[#list + 1] = player
		end
	end
	local folder = workspace:FindFirstChild("LocalTrainingBots")
	if folder then
		for _, model in ipairs(folder:GetChildren()) do
			if model:IsA("Model") then
				local humanoid = model:FindFirstChildOfClass("Humanoid")
				if humanoid then
					list[#list + 1] = botEntity(model)
				end
			end
		end
	end
	return list
end
Aurorat.collectEntities = collectEntities

local function characterOf(entity)
	return entity and entity.Character
end

local function humanoidOf(entity)
	local character = characterOf(entity)
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function isAlive(entity)
	local character = characterOf(entity)
	if not character or not character.Parent then return false end
	local humanoid = humanoidOf(entity)
	return humanoid ~= nil and humanoid.Health > 0
end
Aurorat.isAlive = isAlive

local relationModule
pcall(function()
	local controllers = ReplicatedStorage:FindFirstChild("Controllers")
	local sharedFolder = controllers and controllers:FindFirstChild("Shared")
	local core = sharedFolder and sharedFolder:FindFirstChild("Core")
	local match = core and core:FindFirstChild("MatchController")
	local relation = match and match:FindFirstChild("Relation")
	if relation then relationModule = require(relation) end
end)

local function isBotEntity(entity)
	return type(entity) == "table" and entity.IsAuroratNPC == true
end

local function isAlly(entity)
	if not entity or entity == LocalPlayer then return true end
	if isBotEntity(entity) or entity.UserId == -1 then return false end
	if relationModule and type(relationModule.of) == "function" then
		local ok, relation = pcall(relationModule.of, entity.UserId)
		if ok and relation == "ally" then return true end
	end
	if LocalPlayer.Team and entity.Team == LocalPlayer.Team and not LocalPlayer.Neutral and not entity.Neutral then
		return true
	end
	local myTeam = LocalPlayer:GetAttribute("Team") or LocalPlayer:GetAttribute("TeamId")
	local theirTeam = entity.GetAttribute and (entity:GetAttribute("Team") or entity:GetAttribute("TeamId"))
	if myTeam ~= nil and theirTeam == myTeam then return true end
	return false
end
Aurorat.isAlly = isAlly

local function resolvePart(character, partName)
	if not character then return nil end
	local names = PART_ALIASES[partName] or { partName }
	for _, name in ipairs(names) do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") then return part end
	end
	local wanted = tostring(partName or ""):lower():gsub("[^%w]", "")
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("BasePart") and child.Name:lower():gsub("[^%w]", "") == wanted then
			return child
		end
	end
	return nil
end
Aurorat.resolvePart = resolvePart

local function closestPart(entity, mouse, camera)
	local character = characterOf(entity)
	if not character then return nil end
	local best, bestDistance
	for _, part in ipairs(character:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			local score
			if camera and mouse then
				local screen, onScreen = camera:WorldToViewportPoint(part.Position)
				if onScreen and screen.Z > 0 then
					score = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
				end
			end
			if not score then
				local root = character:FindFirstChild("HumanoidRootPart")
				score = 10000 + ((root or part).Position - part.Position).Magnitude
			end
			if not bestDistance or score < bestDistance then
				best, bestDistance = part, score
			end
		end
	end
	return best or resolvePart(character, "Head")
end

local function pickPart(entity, partName)
	local character = characterOf(entity)
	if not character then return nil end
	if partName == "Closest" or not partName then
		local camera = workspace.CurrentCamera
		return closestPart(entity, screenCenter(camera), camera)
	end
	return resolvePart(character, partName) or resolvePart(character, "Head")
end
Aurorat.pickPart = pickPart

local function isVisible(camera, part, targetCharacter)
	if not camera or not part then return false end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude = {}
	local localCharacter = LocalPlayer.Character
	if localCharacter then exclude[#exclude + 1] = localCharacter end
	if targetCharacter then exclude[#exclude + 1] = targetCharacter end
	pcall(function()
		for _, descendant in ipairs(camera:GetDescendants()) do
			if descendant:IsA("BasePart") then exclude[#exclude + 1] = descendant end
		end
	end)
	params.FilterDescendantsInstances = exclude
	local origin = camera.CFrame.Position
	local result = workspace:Raycast(origin, part.Position - origin, params)
	return result == nil
end

-----------------------------------------------------------------------------------------------
-- GUNFIGHT native objects
-----------------------------------------------------------------------------------------------

local function scanGunfight()
	local weaponState, fireSystem, controller, audio
	local ok = pcall(function()
		for _, value in ipairs(getgc(true)) do
			if type(value) == "table" then
				if type(rawget(value, "weaponType")) == "string"
					and type(rawget(value, "config")) == "table"
					and type(rawget(value, "currentAmmo")) == "number" then
					if not weaponState or (rawget(value, "equipped") == true and rawget(weaponState, "equipped") ~= true) then
						weaponState = value
					end
				end
				if not fireSystem and type(rawget(value, "tryFire")) == "function" then
					fireSystem = value
				end
				if not controller and type(rawget(value, "GetGameplayCameraCFrame")) == "function" then
					controller = value
				end
				if not audio and type(rawget(value, "play")) == "function" and type(rawget(value, "playCue")) == "function" then
					audio = value
				end
			end
		end
	end)
	if not ok then return nil end
	return weaponState, fireSystem, controller, audio
end

local function getDefinitions()
	if R.defs and R.defs.FireWeapon then return R.defs end
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
	local net = sharedFolder and sharedFolder:FindFirstChild("Net")
	local definitions = net and net:FindFirstChild("Definitions")
	if not definitions then return nil end
	local ok, result = pcall(require, definitions)
	if ok and type(result) == "table" and result.FireWeapon then
		R.defs = result
		return result
	end
	return nil
end

-----------------------------------------------------------------------------------------------
-- Target selection and silent aim
-----------------------------------------------------------------------------------------------

local function silentCandidate(entity)
	local character = characterOf(entity)
	if not character then return nil end
	local best, bestDistance
	local camera = workspace.CurrentCamera
	local mouse = screenCenter(camera)
	for _, partName in ipairs(PART_OPTIONS) do
		if State.silentHitparts[partName] then
			local part = resolvePart(character, partName)
			if part then
				local distance = math.huge
				if camera then
					local screen, onScreen = camera:WorldToViewportPoint(part.Position)
					if onScreen and screen.Z > 0 then
						distance = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
					end
				end
				if distance == math.huge then
					local root = character:FindFirstChild("HumanoidRootPart")
					distance = 5000 + ((root or part).Position - part.Position).Magnitude
				end
				if not bestDistance or distance < bestDistance then
					best, bestDistance = part, distance
				end
			end
		end
	end
	return best
end

-- Per-hitpart hitchance roll. Result is cached briefly so the camera hook and payload hook agree.
local function rollSilentPart(entity, force)
	local character = characterOf(entity)
	if not character then return nil end
	if force then
		return resolvePart(character, State.ragebotHitpart ~= "Closest" and State.ragebotHitpart or nil)
			or resolvePart(character, "Head")
	end
	local now = os.clock()
	if R.rollEntity == entity and now - (R.rollAt or 0) < 0.01 then
		return R.rollPart
	end
	R.rollEntity = entity
	R.rollAt = now
	local camera = workspace.CurrentCamera
	local mouse = screenCenter(camera)
	local best, bestDistance
	for _, partName in ipairs(PART_OPTIONS) do
		if State.silentHitparts[partName] then
			local chance = tonumber(State.silentChances[partName]) or 100
			if math.random(1, 100) <= chance then
				local part = resolvePart(character, partName)
				if part then
					local distance = math.huge
					if camera then
						local screen, onScreen = camera:WorldToViewportPoint(part.Position)
						if onScreen and screen.Z > 0 then
							distance = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
						end
					end
					if distance == math.huge then
						local root = character:FindFirstChild("HumanoidRootPart")
						distance = 5000 + ((root or part).Position - part.Position).Magnitude
					end
					if not bestDistance or distance < bestDistance then
						best, bestDistance = part, distance
					end
				end
			end
		end
	end
	R.rollPart = best
	return best
end

local function findFovTarget(pickFunction, fov, teamCheck, visibleOnly, maxDistance)
	local camera = workspace.CurrentCamera
	if not camera then return nil, nil end
	local mouse = screenCenter(camera)
	local bestEntity, bestPart, bestDistance
	for _, entity in ipairs(collectEntities()) do
		if isAlive(entity) and not (teamCheck and isAlly(entity)) then
			local part = pickFunction(entity)
			if part then
				local distance = (part.Position - camera.CFrame.Position).Magnitude
				if distance <= maxDistance then
					local screen, onScreen = camera:WorldToViewportPoint(part.Position)
					if onScreen and screen.Z > 0 then
						local screenDistance = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
						if screenDistance <= fov then
							local allowed = true
							if visibleOnly then
								allowed = isVisible(camera, part, characterOf(entity))
							end
							if allowed and (not bestDistance or screenDistance < bestDistance) then
								bestEntity, bestPart, bestDistance = entity, part, screenDistance
							end
						end
					end
				end
			end
		end
	end
	return bestEntity, bestPart
end

local function findRageTarget()
	local camera = workspace.CurrentCamera
	local mouse = screenCenter(camera)
	local bestEntity, bestPart, bestScore
	local range = tonumber(State.ragebotRange) or 500
	for _, entity in ipairs(collectEntities()) do
		if isAlive(entity) and not (State.ragebotTeamCheck and isAlly(entity)) then
			local part = pickPart(entity, State.ragebotHitpart)
			if part then
				local distance = camera and (part.Position - camera.CFrame.Position).Magnitude or (part.Position - (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position or part.Position)).Magnitude
				if distance <= range then
					local score = distance
					if camera then
						local screen, onScreen = camera:WorldToViewportPoint(part.Position)
						if onScreen and screen.Z > 0 then
							score = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
						end
					end
					if not bestScore or score < bestScore then
						bestEntity, bestPart, bestScore = entity, part, score
					end
				end
			end
		end
	end
	return bestEntity, bestPart
end

-- Resolve the entity/part a shot should be redirected to right now.
local function activeShotTarget()
	local entity
	local force = false
	if State.ragebotEnabled and R.rageEntity and isAlive(R.rageEntity) then
		entity = R.rageEntity
		force = true
	elseif State.silentEnabled and R.silentEntity and isAlive(R.silentEntity) then
		entity = R.silentEntity
	else
		return nil, false, nil
	end
	local part
	if force then
		part = pickPart(entity, State.ragebotHitpart)
		if tostring(State.ragebotHitpart):lower() == "closest" then
			local camera = workspace.CurrentCamera
			part = closestPart(entity, screenCenter(camera), camera)
		end
	else
		part = rollSilentPart(entity, false)
	end
	if not part then return nil, force, nil end
	return entity, force, part
end

-----------------------------------------------------------------------------------------------
-- Native hooks: camera redirect, recoil, payload, audio
-----------------------------------------------------------------------------------------------

local function installController(controller)
	if not controller or R.controller == controller then return end
	R.controller = controller

	if type(controller.GetGameplayCameraCFrame) == "function" then
		local original = controller.GetGameplayCameraCFrame
		R.originalGetCamera = original
		local wrapper = function(self, ...)
			local cf = original(self, ...)
			if not Aurorat.running then return cf end
			local weaponState = R.state
			local isRage = State.ragebotEnabled and R.rageEntity ~= nil and isAlive(R.rageEntity)
			local shooting = isRage or (weaponState and (weaponState.shootHeld == true or weaponState.triggerPressPending == true))
			if not shooting then return cf end
			local entity, _, part = activeShotTarget()
			if not entity or not part then return cf end
			local aimPos = part.Position
			if part.AssemblyLinearVelocity then
				aimPos = aimPos + part.AssemblyLinearVelocity * 0.015
			end
			R.aimPart, R.aimPos, R.aimModel = part, aimPos, part.Parent
			R.recentTargets[part.Parent] = os.clock() + 2
			-- Silent aim redirects bullets via the FireSystem payload (installSendHook).
			-- Do not spoof the gameplay camera frame with the aim target.
			return cf
		end
		controller.GetGameplayCameraCFrame = wrapper
		R.cameraWrapper = wrapper
	end

	local function recoilScale()
		if State.noRecoil or State.ragebotEnabled then return 0 end
		local control = math.clamp(tonumber(State.recoilControl) or 0, 0, 100)
		if control > 0 then return 1 - control / 100 end
		return 1
	end

	local function findLocalRecoilState()
		if R.localRecoilState and rawget(R.localRecoilState, "_viewmodel") ~= nil then
			return R.localRecoilState
		end
		for _, source in ipairs({ R.originalApplyRecoil, R.originalApplyFireKick }) do
			if type(source) == "function" then
				for i = 1, 12 do
					local ok, value = pcall(debug.getupvalue, source, i)
					if not ok then break end
					if type(value) == "table" and rawget(value, "_viewmodel") ~= nil
						and (rawget(value, "_recoilSpr") ~= nil or rawget(value, "_fireKickPushbackSpr") ~= nil) then
						R.localRecoilState = value
						return value
					end
				end
			end
		end
		return nil
	end

	local function resetLocalRecoilVisual(state)
		state = state or findLocalRecoilState()
		if not state then return end
		local appliedX = tonumber(rawget(state, "_recoilAppliedX")) or 0
		local appliedY = tonumber(rawget(state, "_recoilAppliedY")) or 0
		local sens = rawget(state, "_sensController")
		if (appliedX ~= 0 or appliedY ~= 0) and type(sens) == "table" and type(sens.AddRotation) == "function" then
			pcall(function() sens:AddRotation(-appliedX, -appliedY, "recovery") end)
		end
		local recoilSpr = rawget(state, "_recoilSpr")
		if type(recoilSpr) == "table" then
			pcall(function() recoilSpr:Reset(Vector2.zero) end)
		end
		local kickSpr = rawget(state, "_fireKickPushbackSpr")
		if type(kickSpr) == "table" then
			pcall(function() kickSpr:Reset(0) end)
		end
		if rawget(state, "_recoilPendingX") ~= nil then state._recoilPendingX = 0 end
		if rawget(state, "_recoilPendingY") ~= nil then state._recoilPendingY = 0 end
		if rawget(state, "_recoilAppliedX") ~= nil then state._recoilAppliedX = 0 end
		if rawget(state, "_recoilAppliedY") ~= nil then state._recoilAppliedY = 0 end
		R.localRecoilState = state
	end
	R.findLocalRecoilState = findLocalRecoilState
	R.resetLocalRecoilVisual = resetLocalRecoilVisual

	-- Scale only recoil/kick amplitudes; keep animation state, timings, damping and
	-- receiver/action fields untouched so viewmodel animations keep playing.
	local function scaleKickData(kickData, scale)
		if type(kickData) ~= "table" then return kickData end
		local copy = {}
		for key, value in pairs(kickData) do copy[key] = value end
		for _, key in ipairs({ "fovPunch", "viewmodelPushback", "pushbackSide", "pushbackDown" }) do
			if type(copy[key]) == "number" then copy[key] = copy[key] * scale end
		end
		if type(copy.cameraShake) == "table" then
			local shake = {}
			for key, value in pairs(copy.cameraShake) do shake[key] = value end
			for _, key in ipairs({ "pitch", "yaw", "roll" }) do
				if type(shake[key]) == "number" then shake[key] = shake[key] * scale end
			end
			copy.cameraShake = shake
		end
		if type(copy.actionCycle) == "table" then
			local cycle = {}
			for key, value in pairs(copy.actionCycle) do cycle[key] = value end
			for _, key in ipairs({ "pushback", "pitch" }) do
				if type(cycle[key]) == "number" then cycle[key] = cycle[key] * scale end
			end
			copy.actionCycle = cycle
		end
		if type(copy.gunShake) == "table" then
			local shake = {}
			for key, value in pairs(copy.gunShake) do shake[key] = value end
			if type(shake.peak) == "number" then shake.peak = shake.peak * scale end
			copy.gunShake = shake
		end
		return copy
	end

	if type(controller.ApplyRecoil) == "function" then
		local original = controller.ApplyRecoil
		R.originalApplyRecoil = original
		local wrapper = function(self, vertical, horizontal, adsPresentation, ...)
			if not Aurorat.running then return original(self, vertical, horizontal, adsPresentation, ...) end
			local scale = recoilScale()
			if scale <= 0 then
				-- Skip only the recoil impulses; never touch camera/applied recoil state here.
				return
			end
			if scale < 1 then
				vertical = (tonumber(vertical) or 0) * scale
				horizontal = (tonumber(horizontal) or 0) * scale
			end
			return original(self, vertical, horizontal, adsPresentation, ...)
		end
		controller.ApplyRecoil = wrapper
		R.recoilWrapper = wrapper
	end

	if type(controller.ApplyFireKick) == "function" then
		local original = controller.ApplyFireKick
		R.originalApplyFireKick = original
		local wrapper = function(self, kickData, ...)
			if not Aurorat.running then return original(self, kickData, ...) end
			local scale = recoilScale()
			if scale >= 1 then return original(self, kickData, ...) end
			local scaledKick = if scale > 0 then scaleKickData(kickData, scale) else scaleKickData(kickData, 0)
			-- Temporarily scale trauma additions so camera trauma also follows recoil scale.
			local jump = type(self) == "table" and rawget(self, "_jumpLandSprs") or nil
			local trauma = type(jump) == "table" and rawget(jump, "trauma") or nil
			local addFn = type(trauma) == "table" and rawget(trauma, "add") or nil
			local addHeavyFn = type(trauma) == "table" and rawget(trauma, "addHeavy") or nil
			if type(addFn) == "function" then
				trauma.add = function(amount, ...)
					return addFn((tonumber(amount) or 0) * scale, ...)
				end
			end
			if type(addHeavyFn) == "function" then
				trauma.addHeavy = function(amount, ...)
					return addHeavyFn((tonumber(amount) or 0) * scale, ...)
				end
			end
			local results = table.pack(pcall(original, self, scaledKick, ...))
			if type(addFn) == "function" then trauma.add = addFn end
			if type(addHeavyFn) == "function" then trauma.addHeavy = addHeavyFn end
			if not results[1] then error(results[2], 0) end
			return table.unpack(results, 2, results.n)
		end
		controller.ApplyFireKick = wrapper
		R.fireKickWrapper = wrapper
	end
end

Aurorat.installController = installController

local function installSendHook(definitions)
	local fireWeapon = definitions and definitions.FireWeapon
	if type(fireWeapon) ~= "table" or type(fireWeapon.send) ~= "function" then return end
	if fireWeapon.send == R.sendWrapper then return end
	local original = fireWeapon.send
	if not R.originalSend or R.sendDefinition ~= fireWeapon then
		R.originalSend = original
		R.sendDefinition = fireWeapon
	end
	local wrapper = function(payload, ...)
		if Aurorat.running and type(payload) == "table" then
			pcall(function()
				local entity, _, part = activeShotTarget()
				if entity and part then
					local aimPos = part.Position
					if part.AssemblyLinearVelocity then
						aimPos = aimPos + part.AssemblyLinearVelocity * 0.015
					end
					local ox = tonumber(payload.originX) or 0
					local oy = tonumber(payload.originY) or 0
					local oz = tonumber(payload.originZ) or 0
					local dx, dy, dz = aimPos.X - ox, aimPos.Y - oy, aimPos.Z - oz
					local magnitude = math.sqrt(dx * dx + dy * dy + dz * dz)
					if magnitude > 0.001 then
						dx, dy, dz = dx / magnitude, dy / magnitude, dz / magnitude
						if State.magicBullet or State.ragebotEnabled then
							payload.originX, payload.originY, payload.originZ = aimPos.X - dx * 2.0, aimPos.Y - dy * 2.0, aimPos.Z - dz * 2.0
						end
						payload.dirX, payload.dirY, payload.dirZ = dx, dy, dz
						if type(entity.UserId) == "number" and entity.UserId > 0 then
							payload.tgtId = entity.UserId
						end
						payload.tgtX, payload.tgtY, payload.tgtZ = aimPos.X, aimPos.Y, aimPos.Z
						payload.spread = 0
						payload.pattern = nil
						R.lastShotAt = os.clock()
						R.aimPart, R.aimPos, R.aimModel = part, aimPos, part.Parent
						R.recentTargets[part.Parent] = os.clock() + 2
					end
				end
				if State.noSpread or State.ragebotEnabled then
					payload.spread = 0
					payload.pattern = nil
				end
			end)
		end
		return original(payload, ...)
	end
	fireWeapon.send = wrapper
	R.sendWrapper = wrapper
	R.sendDefinition = fireWeapon
end

-----------------------------------------------------------------------------------------------
-- No Spread hooks
----------------------------------------------------------------------------------------------

local function noSpreadActive()
	return Aurorat.running and (State.noSpread == true or State.ragebotEnabled == true)
end

local function getSharedUtilModule(name)
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
	local util = sharedFolder and sharedFolder:FindFirstChild("Util")
	local module = util and util:FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" then return result end
	end
	return nil
end

local function installSpreadHooks()
	if not R.shotSpreadHooked then
		local shot = getSharedUtilModule("ShotSpread")
		if shot then
			if type(shot.encode) == "function" then
				local original = shot.encode
				local wrapper = function(...)
					if noSpreadActive() then
						local _, ads = original(...)
						return 0, ads, 0
					end
					return original(...)
				end
				shot.encode = wrapper
				R.shotSpread = shot
				R.shotEncodeWrapper = wrapper
				R.originalShotEncode = original
			end
			if type(shot.resolve) == "function" then
				local original = shot.resolve
				local wrapper = function(...)
					if noSpreadActive() then return 0 end
					return original(...)
				end
				shot.resolve = wrapper
				R.shotResolveWrapper = wrapper
				R.originalShotResolve = original
			end
			R.shotSpreadHooked = true
		end
	end

	if not R.pelletSpreadHooked then
		local pellet = getSharedUtilModule("PelletSpread")
		if pellet then
			local changed = false
			for _, key in ipairs({ "compute", "computePellet" }) do
				local original = pellet[key]
				if type(original) == "function" then
					local wrapper = function(vec, ...)
						if noSpreadActive() then return vec end
						return original(vec, ...)
					end
					pellet[key] = wrapper
					R["originalPellet" .. key] = original
					R["pellet" .. key .. "Wrapper"] = wrapper
					changed = true
				end
			end
			if changed then
				R.pelletSpread = pellet
				R.pelletSpreadHooked = true
			end
		end
	end

	if not R.spreadSystemHooked then
		local found
		local ok = pcall(function()
			for _, value in ipairs(getgc(true)) do
				if type(value) == "table"
					and type(rawget(value, "resolveBloom")) == "function"
					and type(rawget(value, "updateCrosshair")) == "function"
					and type(rawget(value, "update")) == "function" then
					found = value
					break
				end
			end
		end)
		if ok and found then
			local original = found.update
			local wrapper = function(weaponState, dt, ...)
				if noSpreadActive() and type(weaponState) == "table" then
					weaponState.currentSpread = 0
					weaponState.firingPenalty = 0
					weaponState.airSpreadPenalty = 0
					weaponState.sprintSpreadPenalty = 0
					return
				end
				return original(weaponState, dt, ...)
			end
			found.update = wrapper
			R.spreadSystem = found
			R.spreadUpdateWrapper = wrapper
			R.originalSpreadUpdate = original
			R.spreadSystemHooked = true
		end
	end
end

----------------------------------------------------------------------------------------------
-- Viewmodel visual recoil hook
----------------------------------------------------------------------------------------------

local function scaleSpringVelocity(spring, scale)
	if type(spring) ~= "table" then return end
	local velocity = spring.Velocity
	if typeof(velocity) == "Vector2" or typeof(velocity) == "Vector3" then
		spring.Velocity = velocity * scale
	elseif type(velocity) == "number" then
		spring.Velocity = velocity * scale
	end
end

local function visualRecoilScale()
	if State.noRecoil or State.ragebotEnabled then return 0 end
	local control = math.clamp(tonumber(State.recoilControl) or 0, 0, 100)
	if control > 0 then return 1 - control / 100 end
	return 1
end

local function installViewmodelHook()
	if R.viewmodelHooked then return end
	local module
	pcall(function()
		for _, descendant in ipairs(ReplicatedStorage:GetDescendants()) do
			if descendant:IsA("ModuleScript") and descendant.Name == "RemoteViewmodel" then
				local ok, result = pcall(require, descendant)
				if ok and type(result) == "table" and type(result.OnShotFired) == "function" then
					module = result
					break
				end
			end
		end
	end)
	if not module then return end
	local original = module.OnShotFired
	local wrapper = function(self, ...)
		local result = original(self, ...)
		if Aurorat.running and type(self) == "table" then
			R.lastShotViewmodel = self
			pcall(function()
				local scale = visualRecoilScale()
				if scale <= 0 then
					if self._recoilSpr and self._recoilSpr.Reset then
						self._recoilSpr:Reset(Vector2.zero)
					end
					if self._fireKickPushbackSpr and self._fireKickPushbackSpr.Reset then
						self._fireKickPushbackSpr:Reset(0)
					end
					if self._swaySpr and self._swaySpr.Reset then
						self._swaySpr:Reset(Vector3.zero)
					end
					if type(self._sprayHeat) == "number" then
						self._sprayHeat = 0
					end
				elseif scale < 1 then
					scaleSpringVelocity(self._recoilSpr, scale)
					scaleSpringVelocity(self._fireKickPushbackSpr, scale)
					scaleSpringVelocity(self._swaySpr, scale)
					if type(self._sprayHeat) == "number" then
						self._sprayHeat = self._sprayHeat * scale
					end
				end
			end)
		end
		return result
	end
	module.OnShotFired = wrapper
	R.viewmodelModule = module
	R.originalViewmodelOnShotFired = original
	R.viewmodelWrapper = wrapper
	R.viewmodelHooked = true
end

----------------------------------------------------------------------------------------------
-- Hitsounds
-----------------------------------------------------------------------------------------------

local HIT_SOUNDS = {
	stone = "rbxassetid://3581383408",
	weeb = "rbxassetid://6442965016",
	bamboo = "rbxassetid://3769434519",
	["call of duty"] = "rbxassetid://5952120301",
	["old fatality"] = "rbxassetid://6607142036",
	fart = "rbxassetid://130833677",
	click = "rbxassetid://8053704437",
	fatality = "rbxassetid://6534947869",
	mario = "rbxassetid://2815207981",
	pop = "rbxassetid://198598793",
	rifk7 = "rbxassetid://9102080552",
	uwu = "rbxassetid://8679659744",
	lazer = "rbxassetid://130791043",
	bruh = "rbxassetid://4578740568",
	bonk = "rbxassetid://5766898159",
	skeet = "rbxassetid://5633695679",
	tf2 = "rbxassetid://2868331684",
	sans = "rbxassetid://3188795283",
	big = "rbxassetid://5332005053",
	rust = "rbxassetid://1255040462",
	bat = "rbxassetid://3333907347",
	crowbar = "rbxassetid://546410481",
	snow = "rbxassetid://6455527632",
	slime = "rbxassetid://6916371803",
	osu = "rbxassetid://7149255551",
	baimware = "rbxassetid://3124331820",
	saber = "rbxassetid://8415678813",
	bambi = "rbxassetid://8437203821",
	bubble = "rbxassetid://6534947588",
	neverlose = "rbxassetid://6534948092",
	steve = "rbxassetid://4965083997",
	beep = "rbxassetid://8177256015",
	pick = "rbxassetid://1347140027",
	laser = "rbxassetid://7837461331",
	["tf2 critical"] = "rbxassetid://296102734",
	ding = "rbxassetid://7149516994",
	minecraft = "rbxassetid://5869422451",
	gamesense = "rbxassetid://4817809188",
	vine = "rbxassetid://5332680810",
	["minecraft bow"] = "rbxassetid://6361963422",
	["bow hit"] = "rbxassetid://1053296915",
	bow = "rbxassetid://135478009117226",
}
Aurorat.hitSounds = HIT_SOUNDS

local function playHitSound(force)
	if not (force or State.hitSoundEnabled) then return end
	local asset = HIT_SOUNDS[State.hitSound or "stone"] or HIT_SOUNDS.stone
	local sound = Instance.new("Sound")
	sound.Name = "aurorat hit sound"
	sound.SoundId = asset
	sound.Volume = math.clamp((tonumber(State.hitSoundVolume) or 30) / 10, 0, 10)
	sound.PlaybackSpeed = math.clamp(tonumber(State.hitSoundPitch) or 1, 0.1, 3)
	sound.Parent = SoundService
	pcall(function() sound:Play() end)
	task.delay(4, function()
		if sound then sound:Destroy() end
	end)
end
Aurorat.playHitSound = playHitSound

local function triggerHitSound()
	if not State.hitSoundEnabled then return end
	local now = os.clock()
	if now - (R.lastHitSoundAt or 0) < 0.03 then return end
	R.lastHitSoundAt = now
	playHitSound()
end

local function installDamageListener(definitions)
	if not definitions or R.damageListenerDefinition == definitions then return end
	local packet = definitions.DamageDealt
	if not packet or type(packet.listen) ~= "function" then return end
	R.damageListenerDefinition = definitions
	local ok, connection = pcall(function()
		return packet.listen(function()
			if Aurorat.running then triggerHitSound() end
		end)
	end)
	if ok and connection then
		R.damageConnection = connection
		onCleanup(function()
			pcall(function()
				if type(connection) == "table" and type(connection.Disconnect) == "function" then
					connection:Disconnect()
				elseif type(connection) == "function" then
					connection()
				end
			end)
		end)
	end
end

local nextHealthSweep = 0
connect(RunService.Heartbeat, function()
	if not Aurorat.running then return end
	local now = os.clock()
	if now < nextHealthSweep then return end
	nextHealthSweep = now + 0.05
	for _, entity in ipairs(collectEntities()) do
		local character = characterOf(entity)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if character and humanoid then
			local previous = R.lastHP[character]
			local current = humanoid.Health
			if previous and current < previous - 0.01 and (R.recentTargets[character] or 0) >= now then
				triggerHitSound()
				R.recentTargets[character] = nil
			end
			R.lastHP[character] = current
		end
	end
end)

-----------------------------------------------------------------------------------------------
-- Shoot sounds
-----------------------------------------------------------------------------------------------

local SHOOT_ASSETS = {
	ak105 = "rbxassetid://801142899",
	bow = "rbxassetid://3442683707",
	crossbow = "rbxassetid://8616930816",
	g36c = "rbxassetid://4759267374",
	m249 = "rbxassetid://2934844996",
	mp40 = "rbxassetid://103807799095792",
	plasmaMachine = "rbxassetid://2605256561",
	plasmaPistol = "rbxassetid://5312934759",
	plasmaShotgun = "rbxassetid://2605233927",
	custom = "",
}
Aurorat.shootAssets = SHOOT_ASSETS

local function resolveCustomAsset(value)
	value = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if value == "" then return nil end
	if value:match("^rbxassetid://%d+$") or value:match("^rbxasset://.*$") then return value end
	if value:match("^%d+$") then return "rbxassetid://" .. value end
	if type(isfile) == "function" and isfile(value) then
		local ok, result = pcall(getcustomasset, value)
		if ok and type(result) == "string" and result ~= "" then return result end
	end
	return value
end

local function resolveShootAsset()
	if State.shootSoundAsset == "custom" then
		return resolveCustomAsset(State.shootSoundCustomAsset)
	end
	return SHOOT_ASSETS[State.shootSoundAsset] or SHOOT_ASSETS.ak105
end

local function playShootSound(force)
	if not (force or State.shootSoundEnabled) then return end
	local asset = resolveShootAsset()
	if not asset then return end
	local sound = Instance.new("Sound")
	sound.Name = "aurorat shoot sound"
	sound.SoundId = asset
	sound.Volume = math.clamp((tonumber(State.shootSoundVolume) or 100) / 100, 0, 10)
	sound.PlaybackSpeed = math.clamp((tonumber(State.shootSoundSpeed) or 100) / 100, 0.05, 10)
	sound.Parent = SoundService
	pcall(function() sound:Play() end)
	task.delay(5, function()
		if sound then sound:Destroy() end
	end)
	local start = math.clamp((tonumber(State.shootSoundStart) or 0) / 100, 0, 0.99)
	if start > 0 then
		task.spawn(function()
			for _ = 1, 12 do
				if not sound.Parent or not sound.Playing then break end
				local length = tonumber(sound.TimeLength) or 0
				if length > 0 then
					pcall(function() sound.TimePosition = length * start end)
					break
				end
				task.wait(0.03)
			end
		end)
	end
end
Aurorat.playShootSound = playShootSound

local function installAudio(audio)
	if not audio or R.audio == audio then return end
	R.audio = audio
	if type(audio.play) ~= "function" then return end
	local original = audio.play
	R.originalAudioPlay = original
	local wrapper = function(a1, a2, ...)
		if Aurorat.running and State.shootSoundEnabled then
			local cue = type(a1) == "table" and a2 or a1
			if cue == "Shot" then
				playShootSound()
				return
			end
		end
		return original(a1, a2, ...)
	end
	audio.play = wrapper
	R.audioWrapper = wrapper
end

-----------------------------------------------------------------------------------------------
-- Skin changer
-----------------------------------------------------------------------------------------------

local Skin = {
	ready = false,
	painter = nil,
	originalPaint = nil,
	wrapper = nil,
	weaponConfig = {},
	skinTypes = {},
	weaponNames = {},
	skinNames = {},
	originals = setmetatable({}, { __mode = "k" }),
	lastApply = 0,
}
Aurorat.skin = Skin

local function initSkinChanger()
	if Skin.ready then return true end
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
	local enums = ReplicatedStorage:FindFirstChild("Enums")
	local data = ReplicatedStorage:FindFirstChild("Data")
	local painterModule = sharedFolder and sharedFolder:FindFirstChild("SkinPainter")
	local skinsModule = enums and enums:FindFirstChild("SkinTypes")
	local weaponModule = data and data:FindFirstChild("WeaponConfig")
	if not (painterModule and skinsModule and weaponModule) then return false end
	local okPainter, painter = pcall(require, painterModule)
	local okSkins, skinTypes = pcall(require, skinsModule)
	local okWeapons, weaponConfig = pcall(require, weaponModule)
	if not (okPainter and okSkins and okWeapons) then return false end
	if type(painter) ~= "table" or type(painter.Paint) ~= "function" then return false end
	Skin.painter = painter
	Skin.originalPaint = painter.Paint
	Skin.skinTypes = skinTypes
	Skin.weaponConfig = weaponConfig
	local weaponNames = {}
	for name in pairs(weaponConfig) do
		if type(name) == "string" then weaponNames[#weaponNames + 1] = name end
	end
	table.sort(weaponNames)
	if #weaponNames == 0 then weaponNames = { "AKM" } end
	Skin.weaponNames = weaponNames
	local skinNames = {}
	if type(skinTypes) == "table" then
		for key, value in pairs(skinTypes) do
			if type(key) == "string" and (type(value) == "string" or type(value) == "number") and key ~= "Kinds" and key ~= "Sources" then
				skinNames[key] = true
			elseif type(value) == "string" and key ~= "Kinds" and key ~= "Sources" and type(key) == "number" then
				skinNames[value] = true
			end
		end
	end
	local sortedSkins = {}
	for name in pairs(skinNames) do sortedSkins[#sortedSkins + 1] = name end
	table.sort(sortedSkins)
	if #sortedSkins == 0 then sortedSkins = { "DEFAULT_SKIN" } end
	Skin.skinNames = sortedSkins

	local originalPaint = Skin.originalPaint
	local wrapper = function(model, weaponType, skinId, ...)
		if Aurorat.running and State.skinEnabled and type(weaponType) == "string" then
			local wanted = State.skinWeapons[weaponType]
			if wanted and wanted ~= "" then
				if Skin.originals[model] == nil then
					Skin.originals[model] = skinId or "DEFAULT_SKIN"
				end
				return originalPaint(model, weaponType, wanted, ...)
			end
		end
		return originalPaint(model, weaponType, skinId, ...)
	end
	Skin.wrapper = wrapper
	painter.Paint = wrapper
	Skin.ready = true
	return true
end
Aurorat.initSkinChanger = initSkinChanger

local function applySkins(force)
	if not Skin.ready then return end
	local now = os.clock()
	if not force and now - Skin.lastApply < 0.12 then return end
	Skin.lastApply = now
	local camera = workspace.CurrentCamera
	if not camera then return end
	for _, instance in ipairs(camera:GetDescendants()) do
		if instance:IsA("Model") then
			local applied = instance:GetAttribute("_SkinApplied")
			if type(applied) == "string" then
				local weaponType, currentSkin = applied:match("^([^|]+)|(.+)$")
				if weaponType then
					local wanted = State.skinEnabled and State.skinWeapons[weaponType] or nil
					if wanted and wanted ~= "" then
						if Skin.originals[instance] == nil then
							Skin.originals[instance] = currentSkin ~= wanted and currentSkin or "DEFAULT_SKIN"
						end
						if applied ~= (weaponType .. "|" .. wanted) then
							pcall(Skin.originalPaint, instance, weaponType, wanted)
						end
					elseif Skin.originals[instance] ~= nil then
						local original = Skin.originals[instance] or "DEFAULT_SKIN"
						if applied ~= (weaponType .. "|" .. original) then
							pcall(Skin.originalPaint, instance, weaponType, original)
						end
						Skin.originals[instance] = nil
					end
				end
			end
		end
	end
end
Aurorat.applySkins = applySkins

-----------------------------------------------------------------------------------------------
-- Spoofers
-----------------------------------------------------------------------------------------------

local NameSpoofer = {
	saved = setmetatable({}, { __mode = "k" }),
}
Aurorat.nameSpoofer = NameSpoofer

local function restoreSavedLabels()
	for label, row in pairs(NameSpoofer.saved) do
		if label.Parent then
			if label.Text == row.Applied then
				pcall(function() label.Text = row.Original end)
			end
		end
		NameSpoofer.saved[label] = nil
	end
end

local function buildNameTargets()
	local targets = {}
	local username = State.usernameSpooferName
	local displayName = State.displayNameSpooferName
	if State.usernameSpooferEnabled and type(username) == "string" and username ~= "" then
		targets[#targets + 1] = { match = LocalPlayer.Name, value = username }
	end
	if State.displayNameSpooferEnabled and type(displayName) == "string" and displayName ~= "" then
		local currentDisplay = LocalPlayer.DisplayName
		if type(currentDisplay) == "string" and currentDisplay ~= "" and currentDisplay ~= LocalPlayer.Name then
			targets[#targets + 1] = { match = currentDisplay, value = displayName }
		elseif #targets == 0 then
			targets[#targets + 1] = { match = LocalPlayer.Name, value = displayName }
		end
	end
	table.sort(targets, function(a, b)
		return #a.match > #b.match
	end)
	return targets
end

local function applyNameReplacements(text, targets)
	local result = text
	local used = {}
	for index, target in ipairs(targets) do
		if target.match and target.match ~= "" and target.value ~= target.match then
			local token = "\1" .. index .. "\1"
			local replaced = false
			local startAt = 1
			while true do
				local startIndex, endIndex = result:find(target.match, startAt, true)
				if not startIndex then break end
				result = result:sub(1, startIndex - 1) .. token .. result:sub(endIndex + 1)
				replaced = true
				startAt = startIndex + #token
			end
			if replaced then used[index] = true end
		end
	end
	for index, target in ipairs(targets) do
		if used[index] then
			result = result:gsub("\1" .. index .. "\1", function()
				return target.value
			end)
		end
	end
	return result
end

local function refreshNameSpoofers()
	local targets = buildNameTargets()
	if #targets == 0 then
		restoreSavedLabels()
		return
	end
	local roots = {}
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then roots[#roots + 1] = playerGui end
	local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if okCore and coreGui then roots[#roots + 1] = coreGui end

	local now = os.clock()
	if not R.spoofWorkspaceGuiRefresh or now >= R.spoofWorkspaceGuiRefresh then
		R.spoofWorkspaceGuiRefresh = now + 1.5
		local guis = {}
		pcall(function()
			for _, descendant in ipairs(workspace:GetDescendants()) do
				if (descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui")) and descendant.Enabled then
					guis[#guis + 1] = descendant
				end
			end
		end)
		R.spoofWorkspaceGuis = guis
	end
	for _, gui in ipairs(R.spoofWorkspaceGuis or {}) do
		if gui.Parent then roots[#roots + 1] = gui end
	end

	local seen = {}
	local function processObject(object)
		if seen[object] then return end
		seen[object] = true
		if not (object:IsA("TextLabel") or object:IsA("TextButton")) then return end
		local current = object.Text
		if type(current) ~= "string" or current == "" then return end
		local row = NameSpoofer.saved[object]
		if not row then
			local firstPass = applyNameReplacements(current, targets)
			if firstPass == current then return end
			row = { Original = current, Applied = current, Kind = "multi" }
			NameSpoofer.saved[object] = row
		elseif current ~= row.Applied then
			row.Original = current
			row.Applied = current
		end
		local desired = applyNameReplacements(row.Original, targets)
		if desired == row.Original then
			if current ~= row.Original then
				pcall(function() object.Text = row.Original end)
			end
			if row.Kind == "multi" then NameSpoofer.saved[object] = nil end
			return
		end
		row.Applied = desired
		if current ~= desired then
			local ok = pcall(function() object.Text = desired end)
			if not ok then NameSpoofer.saved[object] = nil end
		end
	end

	for _, root in ipairs(roots) do
		local ok, descendants = pcall(function() return root:GetDescendants() end)
		if ok then
			for _, object in ipairs(descendants) do
				processObject(object)
			end
		end
	end
	for label in pairs(NameSpoofer.saved) do
		if not label.Parent then NameSpoofer.saved[label] = nil end
	end
end
Aurorat.refreshNameSpoofers = refreshNameSpoofers

-- Avatar spoofer: copies appearance locally from any Roblox userid.
local Avatar = {
	saved = {},
	added = {},
	addedAccessories = {},
	hiddenAccessories = {},
	appearanceCache = {},
	descriptionCache = {},
	failedAt = {},
	lastUid = nil,
	lastCharacter = nil,
	found = false,
}
Aurorat.avatarSpoofer = Avatar

local function restoreAvatar()
	for accessory, saved in pairs(Avatar.hiddenAccessories) do
		if accessory.Parent then
			local handle = accessory:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				pcall(function()
					handle.Transparency = saved.Transparency
					handle.LocalTransparencyModifier = saved.LocalTransparencyModifier
				end)
			end
		end
		Avatar.hiddenAccessories[accessory] = nil
	end
	for instance in pairs(Avatar.added) do
		pcall(function() instance:Destroy() end)
	end
	table.clear(Avatar.added)
	table.clear(Avatar.addedAccessories)
	for object, properties in pairs(Avatar.saved) do
		if object.Parent then
			for property, row in pairs(properties) do
				pcall(function() object[property] = row.Original end)
			end
		end
		Avatar.saved[object] = nil
	end
	table.clear(Avatar.saved)
	Avatar.found = false
	Avatar.lastCharacter = nil
end

local function savedAssign(object, property, value)
	local properties = Avatar.saved[object]
	if not properties then
		properties = {}
		Avatar.saved[object] = properties
	end
	local row = properties[property]
	if not row then
		local ok, original = pcall(function() return object[property] end)
		if not ok then return end
		row = { Original = original }
		properties[property] = row
	end
	if object[property] ~= value then
		pcall(function() object[property] = value end)
	end
end

local function getAvatarSource(uid)
	local target
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.UserId == uid then target = player break end
	end
	local template = target and target.Character
	if not template then
		template = Avatar.appearanceCache[uid]
		if not template then
			if Avatar.failedAt[uid] and os.clock() - Avatar.failedAt[uid] < 5 then return nil, nil end
			if type(Players.GetCharacterAppearanceAsync) == "function" then
				local ok, model = pcall(function() return Players:GetCharacterAppearanceAsync(uid) end)
				if ok and model then
					Avatar.appearanceCache[uid] = model
					template = model
				else
					Avatar.failedAt[uid] = os.clock()
				end
			end
		end
	end
	local description = Avatar.descriptionCache[uid]
	if description == nil and type(Players.GetHumanoidDescriptionFromUserId) == "function" then
		local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(uid) end)
		if ok and desc then
			description = desc
			Avatar.descriptionCache[uid] = desc
		else
			Avatar.failedAt[uid] = os.clock()
		end
	end
	return template, description
end

local function applyAvatar()
	local character = LocalPlayer.Character
	if not character then return end
	local raw = tostring(State.avatarSpooferUserId or ""):gsub("[%s,]", "")
	local uid = tonumber(raw)
	if not uid or uid < 0 then restoreAvatar() return end
	if Avatar.lastCharacter ~= character or Avatar.lastUid ~= uid then
		restoreAvatar()
		Avatar.lastCharacter = character
		Avatar.lastUid = uid
	end
	local template, description = getAvatarSource(uid)
	if not template and not description then Avatar.found = false return end
	local copied = 0

	local function assignScale(name, value)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local object = humanoid and humanoid:FindFirstChild(name)
		if object and object:IsA("NumberValue") and type(value) == "number" then
			savedAssign(object, "Value", value)
		end
	end

	if description then
		local info = {
			Head = { description.Head, description.HeadColor, true },
			Torso = { description.Torso, description.TorsoColor, true },
			UpperTorso = { description.Torso, description.TorsoColor, true },
			LowerTorso = { description.Torso, description.TorsoColor, false },
			LeftArm = { description.LeftArm, description.LeftArmColor, true },
			LeftUpperArm = { description.LeftArm, description.LeftArmColor, true },
			LeftLowerArm = { description.LeftArm, description.LeftArmColor, false },
			RightArm = { description.RightArm, description.RightArmColor, true },
			RightUpperArm = { description.RightArm, description.RightArmColor, true },
			RightLowerArm = { description.RightArm, description.RightArmColor, false },
			LeftLeg = { description.LeftLeg, description.LeftLegColor, true },
			LeftUpperLeg = { description.LeftLeg, description.LeftLegColor, true },
			LeftLowerLeg = { description.LeftLeg, description.LeftLegColor, false },
			RightLeg = { description.RightLeg, description.RightLegColor, true },
			RightUpperLeg = { description.RightLeg, description.RightLegColor, true },
			RightLowerLeg = { description.RightLeg, description.RightLegColor, false },
		}
		for _, part in ipairs(character:GetChildren()) do
			if part:IsA("BasePart") then
				local row = info[part.Name]
				if row then
					copied += 1
					local meshId = row[1]
					if row[3] and type(meshId) == "string" and meshId ~= "" then
						if meshId:match("^%d+$") then meshId = "rbxassetid://" .. meshId end
						if part:IsA("MeshPart") and part.MeshId ~= meshId then
							savedAssign(part, "MeshId", meshId)
						end
					end
					if typeof(row[2]) == "Color3" then
						savedAssign(part, "Color", row[2])
					end
				end
			end
		end
		assignScale("BodyHeightScale", description.HeightScale)
		assignScale("BodyWidthScale", description.WidthScale)
		assignScale("BodyDepthScale", description.DepthScale)
		assignScale("HeadScale", description.HeadScale)
		assignScale("BodyTypeScale", description.BodyTypeScale)
		local okProportion, proportion = pcall(function() return description.BodyProportionScale end)
		if okProportion then assignScale("BodyProportionScale", proportion) end
	end

	local head = character:FindFirstChild("Head")
	local wantedFace
	if description then
		local faceId = description.Face
		if type(faceId) == "number" and faceId > 0 then
			wantedFace = "rbxassetid://" .. tostring(faceId)
		elseif type(faceId) == "string" and faceId ~= "" then
			wantedFace = faceId:match("^%d+$") and ("rbxassetid://" .. faceId) or faceId
		end
	end
	if not wantedFace and template and head then
		local srcHead = template:FindFirstChild("Head")
		local srcFace = srcHead and (srcHead:FindFirstChild("face") or srcHead:FindFirstChildOfClass("Decal"))
		if srcFace and type(srcFace.Texture) == "string" and srcFace.Texture ~= "" then
			wantedFace = srcFace.Texture
		end
	end
	if head and wantedFace then
		local face = head:FindFirstChild("face") or head:FindFirstChildOfClass("Decal")
		if face and face:IsA("Decal") then
			savedAssign(face, "Texture", wantedFace)
			copied += 1
		else
			local decal = Instance.new("Decal")
			decal.Name = "face"
			decal.Texture = wantedFace
			decal.Parent = head
			Avatar.added[decal] = true
			copied += 1
		end
	end

	if template then
		for _, accessory in ipairs(character:GetChildren()) do
			if accessory:IsA("Accessory") and not Avatar.added[accessory] and not Avatar.hiddenAccessories[accessory] then
				local handle = accessory:FindFirstChild("Handle")
				if handle and handle:IsA("BasePart") then
					Avatar.hiddenAccessories[accessory] = {
						Transparency = handle.Transparency,
						LocalTransparencyModifier = handle.LocalTransparencyModifier,
					}
					pcall(function()
						handle.Transparency = 1
						handle.LocalTransparencyModifier = 1
					end)
				end
			end
		end
		for _, scaleName in ipairs({ "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale", "BodyTypeScale", "BodyProportionScale" }) do
			local source = template:FindFirstChild(scaleName)
			if source and source:IsA("NumberValue") then assignScale(scaleName, source.Value) end
		end
		local function copyWearable(className, property, assetId)
			local source = template:FindFirstChildOfClass(className)
			local existing = character:FindFirstChildOfClass(className)
			local wanted
			if source and source[property] then wanted = source[property]
			elseif type(assetId) == "number" and assetId > 0 then wanted = "rbxassetid://" .. tostring(assetId) end
			if not wanted or wanted == "" then return end
			if existing then
				savedAssign(existing, property, wanted)
				copied += 1
			else
				local instance = Instance.new(className)
				instance.Name = className
				pcall(function() instance[property] = wanted end)
				instance.Parent = character
				Avatar.added[instance] = true
				copied += 1
			end
		end
		if description then
			copyWearable("Shirt", "ShirtTemplate", description.Shirt)
			copyWearable("Pants", "PantsTemplate", description.Pants)
			copyWearable("ShirtGraphic", "Graphic", description.GraphicTShirt)
		else
			copyWearable("Shirt", "ShirtTemplate")
			copyWearable("Pants", "PantsTemplate")
			copyWearable("ShirtGraphic", "Graphic")
		end
		for _, partName in ipairs({
			"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg",
			"LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg", "UpperTorso", "LowerTorso",
		}) do
			local source = template:FindFirstChild(partName)
			local target = character:FindFirstChild(partName)
			if source and target and source:IsA("BasePart") and target:IsA("BasePart") then
				if not description then savedAssign(target, "Color", source.Color) end
				local sourceMesh = source:FindFirstChildOfClass("SpecialMesh")
				local targetMesh = target:FindFirstChildOfClass("SpecialMesh")
				if sourceMesh and targetMesh then
					if sourceMesh.MeshId ~= "" then savedAssign(targetMesh, "MeshId", sourceMesh.MeshId) end
					if sourceMesh.TextureId ~= "" then savedAssign(targetMesh, "TextureId", sourceMesh.TextureId) end
					savedAssign(targetMesh, "Scale", sourceMesh.Scale)
				end
			end
		end
		local function anchorForAccessory(accessory)
			local fallback = head or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
			local okType, accessoryType = pcall(function() return accessory.AccessoryType end)
			if okType and accessoryType then
				local name = tostring(accessoryType)
				if name == "Enum.AccessoryType.Back" or name == "Enum.AccessoryType.Front"
					or name == "Enum.AccessoryType.Waist" or name == "Enum.AccessoryType.Shoulder"
					or name == "Enum.AccessoryType.Neck" or name == "Enum.AccessoryType.Jacket"
					or name == "Enum.AccessoryType.Sweater" then
					return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or fallback
				elseif name == "Enum.AccessoryType.LeftShoe" then
					return character:FindFirstChild("LeftFoot") or character:FindFirstChild("LeftLeg") or fallback
				elseif name == "Enum.AccessoryType.RightShoe" then
					return character:FindFirstChild("RightFoot") or character:FindFirstChild("RightLeg") or fallback
				end
			end
			return fallback
		end
		for _, object in ipairs(template:GetChildren()) do
			if object:IsA("Accessory") and not Avatar.addedAccessories[object] then
				local okClone, clone = pcall(function() return object:Clone() end)
				if okClone and clone then
					for _, descendant in ipairs(clone:GetDescendants()) do
						if descendant:IsA("LuaSourceContainer") then descendant:Destroy() end
					end
					local handle = clone:FindFirstChild("Handle")
					if handle and handle:IsA("BasePart") then
						handle.Anchored = false
						handle.CanCollide = false
						handle.Massless = true
						local anchor = anchorForAccessory(object)
						local attachment = handle:FindFirstChildOfClass("Attachment")
						if anchor and attachment then
							pcall(function() handle.CFrame = anchor.CFrame * attachment.CFrame end)
						end
						clone.Parent = character
						if anchor then
							local weld = Instance.new("WeldConstraint")
							weld.Part0, weld.Part1, weld.Parent = handle, anchor, handle
						end
						Avatar.addedAccessories[object] = clone
						Avatar.added[clone] = true
						copied += 1
					end
				end
			end
		end
	end
	Avatar.found = copied > 0
end
Aurorat.restoreAvatar = restoreAvatar
Aurorat.applyAvatar = applyAvatar

-----------------------------------------------------------------------------------------------
-- Ragebot + background maintenance
-----------------------------------------------------------------------------------------------

local nextTargetScan = 0
local function refreshCombatTargets(force)
	local now = os.clock()
	if not force and now < nextTargetScan then return end
	nextTargetScan = now + 0.05

	if State.silentEnabled then
		R.silentEntity, R.silentPart = findFovTarget(function(entity)
			return silentCandidate(entity)
		end, tonumber(State.silentFov) or 150, State.silentTeamCheck, State.silentVisible, tonumber(State.silentMaxDistance) or 500)
	else
		R.silentEntity, R.silentPart = nil, nil
	end

	if not State.ragebotEnabled then
		R.rageEntity, R.ragePart = nil, nil
	end
end

local function rageStep()
	if not Aurorat.running then return end
	if not State.ragebotEnabled then
		R.rageEntity, R.ragePart = nil, nil
		return
	end
	local now = os.clock()
	if now >= (R.nextRageScan or 0) or not R.rageEntity or not isAlive(R.rageEntity) then
		R.nextRageScan = now + 0.05
		R.rageEntity, R.ragePart = findRageTarget()
	end
	local entity = R.rageEntity
	if not entity or not isAlive(entity) then
		R.rageEntity = nil
		return
	end
	local part = pickPart(entity, State.ragebotHitpart)
	if part then
		R.ragePart = part
		R.aimPart, R.aimModel = part, part.Parent
	end
	local weaponState = R.state
	local fireSystem = R.fireSystem
	if not weaponState or not fireSystem or not weaponState.equipped then return end
	local previousShootHeld = weaponState.shootHeld
	weaponState.shootHeld = true
	local ok, err = pcall(fireSystem.tryFire, weaponState, function() end, function() end)
	weaponState.shootHeld = previousShootHeld
	if not ok then R.lastRageError = tostring(err) end
end

local nextMaintenance = 0
local nextSkinApply = 0
local nextSpoof = 0
local nextGCSweep = 0
local nextHooksRetry = 0
local function maintenance()
	if not Aurorat.running then return end
	local now = os.clock()
	if now < nextMaintenance then return end
	nextMaintenance = now + 0.2

	if now >= nextHooksRetry and (not R.shotSpreadHooked or not R.pelletSpreadHooked or not R.spreadSystemHooked or not R.viewmodelHooked) then
		nextHooksRetry = now + 2
		pcall(installSpreadHooks)
		pcall(installViewmodelHook)
	end

	local needsScan = not R.state or R.state.equipped ~= true or not R.fireSystem or not R.controller or not R.audio
	if needsScan and now >= nextGCSweep then
		nextGCSweep = now + 2
		local ok = pcall(function()
			local weaponState, fireSystem, controller, audio = scanGunfight()
			if weaponState and (not R.state or R.state.equipped ~= true and weaponState.equipped == true) then
				R.state = weaponState
			elseif weaponState and not R.state then
				R.state = weaponState
			end
			if fireSystem then R.fireSystem = fireSystem end
			if controller then installController(controller) end
			if audio then installAudio(audio) end
		end)
		if not ok then end
	end

	local definitions = R.defs
	if not definitions or not definitions.FireWeapon or definitions.FireWeapon.send ~= R.sendWrapper then
		definitions = getDefinitions()
	end
	if definitions then
		if definitions.FireWeapon and definitions.FireWeapon.send ~= R.sendWrapper then
			installSendHook(definitions)
		end
		if R.damageListenerDefinition ~= definitions then
			installDamageListener(definitions)
		end
	end

	if now >= nextSkinApply then
		nextSkinApply = now + 0.15
		pcall(applySkins)
	end
	if now >= nextSpoof then
		nextSpoof = now + 0.25
		pcall(refreshNameSpoofers)
		if State.avatarSpooferEnabled then
			pcall(applyAvatar)
		elseif Avatar.lastCharacter then
			pcall(restoreAvatar)
		end
	end
	local suppressed = State.noRecoil == true or State.ragebotEnabled == true
	if suppressed and not R.recoilSuppressed then
		-- Cancel only queued (not-yet-applied) recoil. Already applied camera recoil is
		-- left for the game's own recovery so the camera never desyncs.
		local state = R.findLocalRecoilState and R.findLocalRecoilState()
		if state then
			if rawget(state, "_recoilPendingX") ~= nil then state._recoilPendingX = 0 end
			if rawget(state, "_recoilPendingY") ~= nil then state._recoilPendingY = 0 end
		end
	end
	R.recoilSuppressed = suppressed
end

local function onRender(delta)
	if not Aurorat.running then return end
	refreshCombatTargets(false)
	pcall(rageStep)
end

RunService:BindToRenderStep("AuroratGunfightRender", Enum.RenderPriority.Camera.Value + 2, onRender)
connect(RunService.Heartbeat, function()
	maintenance()
end)
connect(RunService.RenderStepped, function(delta)
	pcall(applySkins)
end)

-- Initial discovery so hooks are installed immediately.
do
	local weaponState, fireSystem, controller, audio = scanGunfight()
	R.state = weaponState
	R.fireSystem = fireSystem
	if controller then installController(controller) end
	if audio then installAudio(audio) end
	local definitions = getDefinitions()
	if definitions then
		installSendHook(definitions)
		installDamageListener(definitions)
	end
	pcall(installSpreadHooks)
	pcall(installViewmodelHook)
end

-----------------------------------------------------------------------------------------------
-- Teardown
-----------------------------------------------------------------------------------------------

function Aurorat.destroy()
	if not Aurorat.running then return end
	Aurorat.running = false
	shared.Aurorat = nil
	if typeof(getgenv) == "function" and getgenv().AuroratGunfight == Aurorat then
		getgenv().AuroratGunfight = nil
	end
	for _, connection in ipairs(Aurorat.connections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(Aurorat.connections)
	for _, cleanup in ipairs(Aurorat.cleanups) do
		pcall(cleanup)
	end
	table.clear(Aurorat.cleanups)
	pcall(function() RunService:UnbindFromRenderStep("AuroratGunfightRender") end)
	if R.controller then
		if R.cameraWrapper and R.controller.GetGameplayCameraCFrame == R.cameraWrapper and R.originalGetCamera then
			pcall(function() R.controller.GetGameplayCameraCFrame = R.originalGetCamera end)
		end
		if R.recoilWrapper and R.controller.ApplyRecoil == R.recoilWrapper and R.originalApplyRecoil then
			pcall(function() R.controller.ApplyRecoil = R.originalApplyRecoil end)
		end
		if R.fireKickWrapper and R.controller.ApplyFireKick == R.fireKickWrapper and R.originalApplyFireKick then
			pcall(function() R.controller.ApplyFireKick = R.originalApplyFireKick end)
		end
	end
	if R.audio and R.audioWrapper and R.audio.play == R.audioWrapper and R.originalAudioPlay then
		pcall(function() R.audio.play = R.originalAudioPlay end)
	end
	if R.sendDefinition and R.sendWrapper and R.sendDefinition.FireWeapon and R.sendDefinition.FireWeapon.send == R.sendWrapper and R.originalSend then
		pcall(function() R.sendDefinition.FireWeapon.send = R.originalSend end)
	end
	if Skin.painter and Skin.wrapper and Skin.painter.Paint == Skin.wrapper and Skin.originalPaint then
		pcall(function() Skin.painter.Paint = Skin.originalPaint end)
	end
	if R.viewmodelModule and R.viewmodelWrapper and R.viewmodelModule.OnShotFired == R.viewmodelWrapper and R.originalViewmodelOnShotFired then
		pcall(function() R.viewmodelModule.OnShotFired = R.originalViewmodelOnShotFired end)
	end
	if R.shotSpread and R.shotEncodeWrapper and R.shotSpread.encode == R.shotEncodeWrapper and R.originalShotEncode then
		pcall(function() R.shotSpread.encode = R.originalShotEncode end)
	end
	if R.shotSpread and R.shotResolveWrapper and R.shotSpread.resolve == R.shotResolveWrapper and R.originalShotResolve then
		pcall(function() R.shotSpread.resolve = R.originalShotResolve end)
	end
	if R.pelletSpread then
		for _, key in ipairs({ "compute", "computePellet" }) do
			local wrapper = R["pellet" .. key .. "Wrapper"]
			local original = R["originalPellet" .. key]
			if wrapper and original and R.pelletSpread[key] == wrapper then
				pcall(function() R.pelletSpread[key] = original end)
			end
		end
	end
	if R.spreadSystem and R.spreadUpdateWrapper and R.spreadSystem.update == R.spreadUpdateWrapper and R.originalSpreadUpdate then
		pcall(function() R.spreadSystem.update = R.originalSpreadUpdate end)
	end
	pcall(restoreAvatar)
	pcall(restoreSavedLabels)
	if Aurorat.world and Aurorat.world.Destroy then pcall(Aurorat.world.Destroy, Aurorat.world) end
	if Aurorat.weather and Aurorat.weather.Destroy then pcall(Aurorat.weather.Destroy, Aurorat.weather) end
	if Aurorat.esp and Aurorat.esp.Destroy then pcall(Aurorat.esp.Destroy, Aurorat.esp) end
	if Aurorat.window and Aurorat.window.Destroy then pcall(Aurorat.window.Destroy, Aurorat.window) end
end


-----------------------------------------------------------------------------------------------
-- ESP
-----------------------------------------------------------------------------------------------

local Esp = {
	alive = true,
	entries = {},
	pool = {},
	colorVersion = 0,
	colorSignature = "",
	gui = nil,
	container = nil,
}
Aurorat.esp = Esp

local function ensureEspGui()
	if Esp.gui and Esp.gui.Parent and Esp.container and Esp.container.Parent == Esp.gui then return end
	if Esp.gui then pcall(function() Esp.gui:Destroy() end) end
	for entity, entry in pairs(Esp.entries) do
		if entry.root then pcall(function() entry.root:Destroy() end) end
		Esp.entries[entity] = nil
	end
	for _, entry in ipairs(Esp.pool) do
		if entry.root then pcall(function() entry.root:Destroy() end) end
	end
	table.clear(Esp.pool)
	Esp.gui = nil
	Esp.container = nil
	local gui = Instance.new("ScreenGui")
	gui.Name = "AuroratGunfightESP"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.Enabled = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not parent then
		local ok, core = pcall(function() return game:GetService("CoreGui") end)
		if ok then parent = core end
	end
	if not parent and type(gethui) == "function" then
		local ok, result = pcall(gethui)
		if ok and result then parent = result end
	end
	gui.Parent = parent
	Esp.gui = gui
	local container = Instance.new("Frame")
	container.Name = "Container"
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Size = UDim2.fromScale(1, 1)
	container.Parent = gui
	Esp.container = container
end

local function buildEspTemplate()
	local root = Instance.new("Frame")
	root.Name = "Entry"
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Position = UDim2.fromOffset(0, 0)
	root.Size = UDim2.fromOffset(0, 0)
	root.Visible = false

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.BorderSizePixel = 0
	fill.ZIndex = 2
	fill.Visible = false
	fill.Parent = root
	local fillGradient = Instance.new("UIGradient")
	fillGradient.Name = "FillGradient"
	fillGradient.Parent = fill

	for _, side in ipairs({ "Top", "Bottom", "Left", "Right" }) do
		local outline = Instance.new("Frame")
		outline.Name = "Outline_" .. side
		outline.BackgroundColor3 = Color3.new(0, 0, 0)
		outline.BackgroundTransparency = 0
		outline.BorderSizePixel = 0
		outline.ZIndex = 3
		outline.Visible = false
		outline.Parent = root
		local edge = Instance.new("Frame")
		edge.Name = "Edge_" .. side
		edge.BackgroundColor3 = Color3.new(1, 1, 1)
		edge.BackgroundTransparency = 0
		edge.BorderSizePixel = 0
		edge.ZIndex = 4
		edge.Visible = false
		edge.Parent = root
		local gradient = Instance.new("UIGradient")
		gradient.Name = "EdgeGradient_" .. side
		gradient.Parent = edge
	end

	local function makeText(labelName, textSize)
		local label = Instance.new("TextLabel")
		label.Name = labelName
		label.BackgroundTransparency = 1
		label.BorderSizePixel = 0
		label.Font = Enum.Font.GothamBold
		label.TextSize = textSize or 13
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0
		label.TextStrokeColor3 = Color3.new(0, 0, 0)
		label.ZIndex = 6
		label.Visible = false
		label.Parent = root
		local gradient = Instance.new("UIGradient")
		gradient.Name = labelName .. "Gradient"
		gradient.Parent = label
	end
	makeText("NameLabel", 13)
	makeText("DistanceLabel", 12)
	makeText("ToolLabel", 12)

	for _, barName in ipairs({ "HealthOutline", "HealthBack", "HealthFill", "ArmorOutline", "ArmorBack", "ArmorFill" }) do
		local bar = Instance.new("Frame")
		bar.Name = barName
		bar.BorderSizePixel = 0
		bar.ZIndex = (barName:find("Fill") and 6 or 5)
		bar.Visible = false
		if barName == "HealthOutline" or barName == "ArmorOutline" then
			bar.BackgroundColor3 = Color3.new(0, 0, 0)
			bar.BackgroundTransparency = 0
		elseif barName == "HealthBack" or barName == "ArmorBack" then
			bar.BackgroundColor3 = Color3.new(0, 0, 0)
			bar.BackgroundTransparency = 0.55
		else
			bar.BackgroundColor3 = Color3.new(1, 1, 1)
			bar.BackgroundTransparency = 0
			local gradient = Instance.new("UIGradient")
			gradient.Name = barName .. "Gradient"
			gradient.Rotation = 90
			gradient.Parent = bar
		end
		bar.Parent = root
	end
	return root
end

local espTemplate = buildEspTemplate()

local function wrapEspEntry(root)
	local entry = { root = root, outlines = {}, edges = {}, gradients = {} }
	entry.fill = root:FindFirstChild("Fill")
	entry.fillGradient = entry.fill:FindFirstChild("FillGradient")

	for _, side in ipairs({ "Top", "Bottom", "Left", "Right" }) do
		local outline = root:FindFirstChild("Outline_" .. side)
		local edge = root:FindFirstChild("Edge_" .. side)
		entry.outlines[side] = outline
		entry.edges[side] = edge
		entry.gradients[side] = edge:FindFirstChild("EdgeGradient_" .. side)
	end

	entry.nameLabel = root:FindFirstChild("NameLabel")
	entry.nameGradient = entry.nameLabel:FindFirstChild("NameLabelGradient")
	entry.distanceLabel = root:FindFirstChild("DistanceLabel")
	entry.distanceGradient = entry.distanceLabel:FindFirstChild("DistanceLabelGradient")
	entry.toolLabel = root:FindFirstChild("ToolLabel")
	entry.toolGradient = entry.toolLabel:FindFirstChild("ToolLabelGradient")

	entry.healthOutline = root:FindFirstChild("HealthOutline")
	entry.healthBack = root:FindFirstChild("HealthBack")
	entry.healthFill = root:FindFirstChild("HealthFill")
	entry.healthGradient = entry.healthFill:FindFirstChild("HealthFillGradient")
	entry.armorOutline = root:FindFirstChild("ArmorOutline")
	entry.armorBack = root:FindFirstChild("ArmorBack")
	entry.armorFill = root:FindFirstChild("ArmorFill")
	entry.armorGradient = entry.armorFill:FindFirstChild("ArmorFillGradient")

	return entry
end

local function createEspEntry()
	local pooled = table.remove(Esp.pool)
	if pooled then return pooled end
	local root = espTemplate:Clone()
	root.Parent = Esp.container
	return wrapEspEntry(root)
end

local function releaseEspEntry(entry)
	if not entry then return end
	if entry.root then
		entry.root.Visible = false
		entry.root.Position = UDim2.fromOffset(0, 0)
		entry.root.Size = UDim2.fromOffset(0, 0)
		entry.LastPaletteVersion = nil
	end
	Esp.pool[#Esp.pool + 1] = entry
end

local function destroyEspEntry(entry)
	if entry.root then entry.root:Destroy() end
end

local function hideEspEntry(entry)
	if entry.root then entry.root.Visible = false end
end

local WEAPON_NAMES = {}
local function weaponLabelFor(entity)
	if isBotEntity(entity) then return "NPC" end
	local held = entity.GetAttribute and entity:GetAttribute("GearHeld")
	if type(held) == "string" and held ~= "" then
		local name = held:match("^([^|]+)")
		if name then
			if WEAPON_NAMES[name] then return WEAPON_NAMES[name] end
			return name
		end
	end
	local character = characterOf(entity)
	if character then
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") then return child.Name end
		end
	end
	return ""
end

local function armorRatio(entity)
	local character = characterOf(entity)
	if not character then return 0 end
	local body = character:FindFirstChild("BodyEffects")
	local armor = body and body:FindFirstChild("Armor")
	if armor and armor:IsA("ValueBase") then
		local value = tonumber(armor.Value) or 0
		local maxArmor = tonumber(armor:GetAttribute("MaxArmor")) or tonumber(character:GetAttribute("MaxArmor")) or 200
		return math.clamp(value / math.max(1, maxArmor), 0, 1)
	end
	local charAttr = character:GetAttribute("Armor")
	if type(charAttr) == "number" then return math.clamp(charAttr / 100, 0, 1) end
	if entity.GetAttribute then
		local playerArmor = entity:GetAttribute("Armor")
		if type(playerArmor) == "number" then return math.clamp(playerArmor / 100, 0, 1) end
	end
	return 0
end

local function characterBounds(character, camera)
	local minX, minY = math.huge, math.huge
	local maxX, maxY = -math.huge, -math.huge
	local any = false
	local viewport = camera.ViewportSize
	local leftLimit, rightLimit = -120, viewport.X + 120
	local topLimit, bottomLimit = -120, viewport.Y + 120
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 0.98 then
			local half = part.Size * 0.5
			local cf = part.CFrame
			for _, sx in ipairs({ -1, 1 }) do
				for _, sy in ipairs({ -1, 1 }) do
					for _, sz in ipairs({ -1, 1 }) do
						local worldPos = cf:PointToWorldSpace(Vector3.new(sx * half.X, sy * half.Y, sz * half.Z))
						local screen = camera:WorldToViewportPoint(worldPos)
						if screen.Z > 0 then
							local sxPos = math.clamp(screen.X, leftLimit, rightLimit)
							local syPos = math.clamp(screen.Y, topLimit, bottomLimit)
							any = true
							if sxPos < minX then minX = sxPos end
							if syPos < minY then minY = syPos end
							if sxPos > maxX then maxX = sxPos end
							if syPos > maxY then maxY = syPos end
						end
					end
				end
			end
		end
	end
	if not any then return nil end
	return minX, minY, maxX, maxY
end

local function colorSequence3(c1, c2, c3)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(0.5, c2),
		ColorSequenceKeypoint.new(1, c3),
	})
end

local function colorSequence4(c1, c2, c3, c4)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(0.33, c2),
		ColorSequenceKeypoint.new(0.66, c3),
		ColorSequenceKeypoint.new(1, c4),
	})
end

local function makeEspPalette()
	return {
		box = colorSequence3(State.espBoxColor1, State.espBoxColor2, State.espBoxColor3),
		fill = colorSequence4(State.espBoxFillColor1, State.espBoxFillColor2, State.espBoxFillColor3, State.espBoxFillColor4),
		nameSeq = colorSequence3(State.espNameColor1, State.espNameColor2, State.espNameColor3),
		distance = colorSequence3(State.espDistanceColor1, State.espDistanceColor2, State.espDistanceColor3),
		tool = colorSequence3(State.espToolColor1, State.espToolColor2, State.espToolColor3),
		health = colorSequence3(State.espHealthColor1, State.espHealthColor2, State.espHealthColor3),
		armor = colorSequence3(State.espArmorColor1, State.espArmorColor2, State.espArmorColor3),
	}
end

local function paletteSignature()
	return table.concat({
		tostring(State.espBoxColor1), tostring(State.espBoxColor2), tostring(State.espBoxColor3),
		tostring(State.espBoxFillColor1), tostring(State.espBoxFillColor2), tostring(State.espBoxFillColor3), tostring(State.espBoxFillColor4),
		tostring(State.espNameColor1), tostring(State.espNameColor2), tostring(State.espNameColor3),
		tostring(State.espDistanceColor1), tostring(State.espDistanceColor2), tostring(State.espDistanceColor3),
		tostring(State.espToolColor1), tostring(State.espToolColor2), tostring(State.espToolColor3),
		tostring(State.espHealthColor1), tostring(State.espHealthColor2), tostring(State.espHealthColor3),
		tostring(State.espArmorColor1), tostring(State.espArmorColor2), tostring(State.espArmorColor3),
	}, "|")
end

local espPalette = makeEspPalette()

local function updateEspEntry(entry, entity, character, distance, camera)
	local minX, minY, maxX, maxY
	if State.espBoxSize == "fixed" then
		local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
		if not root then hideEspEntry(entry) return end
		local screen, onScreen = camera:WorldToViewportPoint(root.Position)
		if not onScreen or screen.Z <= 0 then hideEspEntry(entry) return end
		local height = math.clamp(1200 / math.max(distance, 1), 22, 260)
		local width = height * 0.55
		minX, minY = screen.X - width * 0.5, screen.Y - height * 0.5
		maxX, maxY = screen.X + width * 0.5, screen.Y + height * 0.5
	else
		minX, minY, maxX, maxY = characterBounds(character, camera)
		local viewport = camera.ViewportSize
		if minX and maxX - minX > viewport.X * 1.05 or (minX and maxY - minY > viewport.Y * 1.05) then
			minX = nil
		end
		if not minX then
			local rootPart = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
			if rootPart then
				local screen, onScreen = camera:WorldToViewportPoint(rootPart.Position)
				if onScreen and screen.Z > 0 then
					local height = math.clamp(1200 / math.max(distance, 1), 22, 260)
					local width = height * 0.55
					minX, minY = screen.X - width * 0.5, screen.Y - height * 0.5
					maxX, maxY = screen.X + width * 0.5, screen.Y + height * 0.5
				else
					hideEspEntry(entry)
					return
				end
			else
				hideEspEntry(entry)
				return
			end
		end
		if maxX - minX < 4 then
			local center = (minX + maxX) * 0.5
			minX, maxX = center - 2, center + 2
		end
		if maxY - minY < 8 then maxY = minY + 8 end
	end
	entry.root.Visible = true
	local width = maxX - minX
	local height = maxY - minY
	local useBoxes = State.espBoxes == true
	for name, bar in pairs(entry.edges) do bar.Visible = useBoxes end
	for name, bar in pairs(entry.outlines) do bar.Visible = useBoxes and State.espOutline == true end
	entry.fill.Visible = useBoxes and State.espBoxFill == true
	if entry.LastPaletteVersion ~= Esp.colorVersion then
		entry.LastPaletteVersion = Esp.colorVersion
		for _, gradient in pairs(entry.gradients) do gradient.Color = espPalette.box end
		entry.fillGradient.Color = espPalette.fill
		entry.nameGradient.Color = espPalette.nameSeq
		entry.distanceGradient.Color = espPalette.distance
		entry.toolGradient.Color = espPalette.tool
		entry.healthGradient.Color = espPalette.health
		entry.armorGradient.Color = espPalette.armor
	end
	if useBoxes then
		local thickness = 1
		local outlineThickness = State.espOutline and 1 or 0
		local x, y = minX, minY
		local function placeBar(bar, bx, by, bw, bh)
			bar.Position = UDim2.fromOffset(math.floor(bx + 0.5), math.floor(by + 0.5))
			bar.Size = UDim2.fromOffset(math.max(1, math.floor(bw + 0.5)), math.max(1, math.floor(bh + 0.5)))
		end
		if State.espOutline then
			local ox, oy = x - outlineThickness, y - outlineThickness
			placeBar(entry.outlines.Top, ox, oy, width + outlineThickness * 2, outlineThickness)
			placeBar(entry.outlines.Bottom, ox, y + height, width + outlineThickness * 2, outlineThickness)
			placeBar(entry.outlines.Left, ox, oy, outlineThickness, height + outlineThickness * 2)
			placeBar(entry.outlines.Right, x + width, oy, outlineThickness, height + outlineThickness * 2)
			for _, bar in pairs(entry.outlines) do bar.BackgroundColor3 = State.espOutlineColor end
		end
		entry.edges.Top.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
		entry.edges.Top.Size = UDim2.fromOffset(math.max(1, math.floor(width + 0.5)), thickness)
		entry.edges.Bottom.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + height - thickness + 0.5))
		entry.edges.Bottom.Size = UDim2.fromOffset(math.max(1, math.floor(width + 0.5)), thickness)
		entry.edges.Left.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
		entry.edges.Left.Size = UDim2.fromOffset(thickness, math.max(1, math.floor(height + 0.5)))
		entry.edges.Right.Position = UDim2.fromOffset(math.floor(x + width - thickness + 0.5), math.floor(y + 0.5))
		entry.edges.Right.Size = UDim2.fromOffset(thickness, math.max(1, math.floor(height + 0.5)))
		if State.espBoxFill then
			entry.fill.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
			entry.fill.Size = UDim2.fromOffset(math.max(1, math.floor(width + 0.5)), math.max(1, math.floor(height + 0.5)))
			entry.fill.BackgroundTransparency = math.clamp((tonumber(State.espBoxFillTransparency) or 85) / 100, 0, 1)
		end
	end

	local currentY = minY
	if State.espNames then
		local text
		if State.espNameType == "username" then
			text = entity.Name
		else
			text = entity.DisplayName or entity.Name
		end
		entry.nameLabel.Text = tostring(text)
		entry.nameLabel.TextStrokeTransparency = State.espNameOutline and 0 or 1
		entry.nameLabel.TextStrokeColor3 = State.espNameOutlineColor
		entry.nameLabel.Visible = true
		entry.nameLabel.Size = UDim2.fromOffset(math.max(100, math.floor(width) + 60), 16)
		entry.nameLabel.Position = UDim2.fromOffset(math.floor((minX + maxX) * 0.5 - math.max(100, width + 60) * 0.5), math.floor(currentY - 17))
		currentY = currentY + 0
	end
	if State.espDistance then
		local format = tostring(State.espDistanceFormat or "{distance}m")
		local text = format:gsub("{distance}", tostring(math.floor(distance + 0.5)))
		entry.distanceLabel.Text = text
		entry.distanceLabel.TextStrokeTransparency = State.espDistanceOutline and 0 or 1
		entry.distanceLabel.TextStrokeColor3 = State.espDistanceOutlineColor
		entry.distanceLabel.Visible = true
		entry.distanceLabel.Size = UDim2.fromOffset(math.max(100, math.floor(width) + 60), 15)
		entry.distanceLabel.Position = UDim2.fromOffset(math.floor((minX + maxX) * 0.5 - math.max(100, width + 60) * 0.5), math.floor(maxY + 2))
	else
		entry.distanceLabel.Visible = false
	end
	if State.espTool then
		local text = weaponLabelFor(entity)
		entry.toolLabel.Text = text
		entry.toolLabel.TextStrokeTransparency = State.espToolOutline and 0 or 1
		entry.toolLabel.TextStrokeColor3 = State.espToolOutlineColor
		entry.toolLabel.Visible = text ~= ""
		entry.toolLabel.Size = UDim2.fromOffset(math.max(100, math.floor(width) + 60), 15)
		entry.toolLabel.Position = UDim2.fromOffset(math.floor((minX + maxX) * 0.5 - math.max(100, width + 60) * 0.5), math.floor(maxY + (State.espDistance and 16 or 2)))
	else
		entry.toolLabel.Visible = false
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local healthRatio = 0
	if humanoid then
		healthRatio = math.clamp(humanoid.Health / math.max(1, humanoid.MaxHealth), 0, 1)
	end
	local showHealth = State.espHealth == true and healthRatio > 0.001
	local barX = math.floor(minX - 6)
	local barHeight = math.max(8, math.floor(height))
	for _, obj in ipairs({ entry.healthOutline, entry.healthBack, entry.healthFill }) do obj.Visible = showHealth end
	if showHealth then
		local bx = barX
		entry.healthOutline.Visible = State.espHealthOutline == true
		if State.espHealthOutline then
			entry.healthOutline.BackgroundColor3 = State.espHealthOutlineColor
			entry.healthOutline.Position = UDim2.fromOffset(bx - 1, math.floor(minY) - 1)
			entry.healthOutline.Size = UDim2.fromOffset(5, barHeight + 2)
		end
		entry.healthBack.Position = UDim2.fromOffset(bx, math.floor(minY))
		entry.healthBack.Size = UDim2.fromOffset(3, barHeight)
		local fillHeight = math.max(1, math.floor(barHeight * healthRatio + 0.5))
		entry.healthFill.Position = UDim2.fromOffset(bx, math.floor(minY + barHeight - fillHeight))
		entry.healthFill.Size = UDim2.fromOffset(3, fillHeight)
	end

	local armorRatioValue = State.espArmor and armorRatio(entity) or 0
	local showArmor = State.espArmor == true and armorRatioValue > 0.001
	for _, obj in ipairs({ entry.armorOutline, entry.armorBack, entry.armorFill }) do obj.Visible = showArmor end
	if showArmor then
		local ax = math.floor(maxX + 3)
		entry.armorOutline.Visible = State.espArmorOutline == true
		if State.espArmorOutline then
			entry.armorOutline.BackgroundColor3 = State.espArmorOutlineColor
			entry.armorOutline.Position = UDim2.fromOffset(ax - 1, math.floor(minY) - 1)
			entry.armorOutline.Size = UDim2.fromOffset(5, barHeight + 2)
		end
		entry.armorBack.Position = UDim2.fromOffset(ax, math.floor(minY))
		entry.armorBack.Size = UDim2.fromOffset(3, barHeight)
		local fillHeight = math.max(1, math.floor(barHeight * armorRatioValue + 0.5))
		entry.armorFill.Position = UDim2.fromOffset(ax, math.floor(minY + barHeight - fillHeight))
		entry.armorFill.Size = UDim2.fromOffset(3, fillHeight)
	end
end

local function espStep()
	if not Esp.alive then return end
	if not State.espEnabled then
		for _, entry in pairs(Esp.entries) do pcall(hideEspEntry, entry) end
		return
	end
	if not Esp.gui or not Esp.gui.Parent or not Esp.container then return end
	local camera = workspace.CurrentCamera
	if not camera then return end
	local signature = paletteSignature()
	if signature ~= Esp.colorSignature then
		Esp.colorSignature = signature
		Esp.colorVersion += 1
		espPalette = makeEspPalette()
	end
	local maxDistance = tonumber(State.espMaxDistance) or 500
	local active = {}
	local origin = camera.CFrame.Position
	for _, entity in ipairs(collectEntities()) do
		local isBot = isBotEntity(entity)
		local allowedType = (isBot and State.espBots) or (not isBot and State.espPlayers)
		if allowedType and isAlive(entity) and not (State.espTeamCheck and isAlly(entity)) then
			local character = characterOf(entity)
			local root = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
			if root then
				local distance = (root.Position - origin).Magnitude
				if distance <= maxDistance then
					local entry = Esp.entries[entity]
					if entry and (not entry.root or not entry.root.Parent) then
						Esp.entries[entity] = nil
						entry = nil
					end
					if not entry then
						local okCreate, created = xpcall(createEspEntry, function(err)
							return tostring(err) .. "\n" .. debug.traceback()
						end)
						if okCreate and created then
							entry = created
							Esp.entries[entity] = entry
						else
							Esp.lastError = tostring(created)
							entry = nil
						end
					end
					if entry then
						active[entity] = true
						local ok, err = pcall(updateEspEntry, entry, entity, character, distance, camera)
						if not ok then
							Esp.lastError = tostring(err) .. "\n" .. debug.traceback()
							pcall(hideEspEntry, entry)
						end
					end
				end
			end
		end
	end
	for entity, entry in pairs(Esp.entries) do
		if not active[entity] then
			Esp.entries[entity] = nil
			releaseEspEntry(entry)
		end
	end
end

ensureEspGui()
do
	local poolSize = 96
	for _ = 1, poolSize do
		local ok, entry = pcall(function()
			local root = espTemplate:Clone()
			root.Parent = Esp.container
			return wrapEspEntry(root)
		end)
		if ok and entry then
			Esp.pool[#Esp.pool + 1] = entry
		else
			break
		end
	end
	Esp.poolSize = #Esp.pool
end
connect(RunService.RenderStepped, espStep)

function Esp.Destroy(self)
	if not self.alive then return end
	self.alive = false
	for _, entry in pairs(self.entries) do destroyEspEntry(entry) end
	table.clear(self.entries)
	for _, entry in ipairs(self.pool) do destroyEspEntry(entry) end
	table.clear(self.pool)
	if self.gui then pcall(function() self.gui:Destroy() end) self.gui = nil end
	if espTemplate then pcall(function() espTemplate:Destroy() end) end
end

-----------------------------------------------------------------------------------------------
-- World visuals
-----------------------------------------------------------------------------------------------

local SKY_PRESETS = {
	["pastel clouds"] = { Bk = 152275925, Dn = 152275968, Ft = 152275925, Lf = 152275776, Rt = 152275776, Up = 152275939 },
	["pastel sunset"] = { Bk = 159067838, Dn = 159067646, Ft = 159067838, Lf = 159067744, Rt = 159067744, Up = 159067921 },
	["golden dusk"] = { Bk = 323494035, Dn = 323494368, Ft = 323494130, Lf = 323494252, Rt = 323494067, Up = 323493360 },
	["warm sunset"] = { Bk = 402559900, Dn = 402559927, Ft = 402559953, Lf = 402559983, Rt = 402560019, Up = 402560052 },
	["eternal night"] = { Bk = 189191885, Dn = 189190074, Ft = 189190976, Lf = 189193358, Rt = 189192995, Up = 189340300 },
	["deep nebula"] = { Bk = 190536936, Dn = 190537104, Ft = 190537651, Lf = 190537966, Rt = 190537330, Up = 190537813 },
	["pink mountains"] = { Bk = 71607054149497, Dn = 78865378050055, Ft = 104560113223878, Lf = 80395333901607, Rt = 87570388049514, Up = 79190209626172 },
	rainy = { Bk = 1666456837, Dn = 1666455881, Ft = 1666457447, Lf = 1666455318, Rt = 1666456385, Up = 1666458034 },
	["space v2"] = { Bk = 76948125119932, Dn = 117865148129754, Ft = 77181996912050, Lf = 130317898320211, Rt = 105669495538162, Up = 128363212769327 },
	dahood = { Bk = 600830446, Dn = 600831635, Ft = 600832720, Lf = 600886090, Rt = 600833862, Up = 600835177 },
	cosmo = { Bk = 15753305495, Dn = 15753362674, Ft = 15753305823, Lf = 15753310707, Rt = 15753304774, Up = 15753304473 },
	neon = { Bk = 271042516, Dn = 271077243, Ft = 271042556, Lf = 271042310, Rt = 271042467, Up = 271077958 },
	minecraft = { Bk = 1876545003, Dn = 1876544331, Ft = 1876542941, Lf = 1876543392, Rt = 1876543764, Up = 1876544642 },
	["old skybox"] = { Bk = 15436783, Dn = 15436796, Ft = 15436831, Lf = 15437157, Rt = 15437166, Up = 15437184 },
	nightless = { Bk = 48020371, Dn = 48020144, Ft = 48020234, Lf = 48020211, Rt = 48020254, Up = 48020383 },
	red = { Bk = 108929045660200, Dn = 78646480540009, Ft = 90546017435179, Lf = 109838453114563, Rt = 94190734796082, Up = 126944775797063 },
}
Aurorat.skyPresets = SKY_PRESETS

local function createWorld()
	local world = { Alive = true, Errors = {}, Skyboxes = SKY_PRESETS, Active = false }
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	local records = {}
	local activeSet = {}
	local ambienceSounds = {
		Rain = 9112854440, ["Rain 2"] = 9112858162, Melody = 9046863579, City = 238385471,
		["Windy Day"] = 159798309, Thunder = 9064263922, ["Forest Rain Night"] = 5356133579, ["Light Rain Thunder"] = 9120018695,
	}
	local own = {}
	local ambienceSound

	local function ownInstance(className, parent)
		local instance = own[className]
		if not instance or not instance.Parent and className ~= "Sky" and className ~= "Atmosphere" and className ~= "Clouds" then
			if instance then pcall(function() instance:Destroy() end) end
			instance = Instance.new(className)
			instance.Name = "aurorat world " .. className:lower()
			own[className] = instance
		end
		if parent and instance.Parent ~= parent then instance.Parent = parent end
		return instance
	end

	local function restoreRecord(object, property, record)
		if record.Connection then
			record.Connection:Disconnect()
			record.Connection = nil
		end
		pcall(function()
			if object[property] == record.Applied then object[property] = record.Original end
		end)
	end

	local function setProp(object, property, value)
		if not object then return end
		local ok, current = pcall(function() return object[property] end)
		if not ok then
			world.Errors[property] = tostring(current)
			return
		end
		local properties = records[object]
		if not properties then
			properties = {}
			records[object] = properties
		end
		local record = properties[property]
		if not record then
			record = { Original = current }
			properties[property] = record
		elseif not record.Writing and current ~= record.Applied then
			record.Original = current
		end
		activeSet[object] = activeSet[object] or {}
		activeSet[object][property] = true
		record.Requested = value
		local function apply()
			record.Writing = true
			local success, message = pcall(function()
				if object[property] ~= record.Requested then object[property] = record.Requested end
				record.Applied = object[property]
			end)
			record.Writing = false
			if not success then
				world.Errors[property] = tostring(message)
			else
				world.Errors[property] = nil
			end
		end
		apply()
		if not record.Connection then
			local connected, connection = pcall(function()
				return object:GetPropertyChangedSignal(property):Connect(function()
					if record.Writing or not world.Alive or properties[property] ~= record then return end
					if not (activeSet[object] and activeSet[object][property]) then return end
					local read, value = pcall(function() return object[property] end)
					if read and value ~= record.Applied then
						record.Original = value
						apply()
					end
				end)
			end)
			if connected then record.Connection = connection end
		end
	end

	local function childrenOfClass(className, parent)
		local list = {}
		for _, child in ipairs(parent:GetChildren()) do
			if child:IsA(className) and child ~= own[className] then
				list[#list + 1] = child
			end
		end
		return list
	end

	-- Capture original sky.
	local existingSky = Lighting:FindFirstChildOfClass("Sky")
	local tempSky = existingSky or Instance.new("Sky")
	local originalSky = {}
	for _, property in ipairs({ "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp", "SunTextureId", "MoonTextureId" }) do
		originalSky[property] = tempSky[property]
	end
	if not existingSky then tempSky:Destroy() end

	local aspectCamera, aspectOriginalCF, aspectAppliedCF
	local function restoreAspect()
		if aspectCamera and aspectOriginalCF and aspectCamera.CFrame == aspectAppliedCF then
			pcall(function() aspectCamera.CFrame = aspectOriginalCF end)
		end
		aspectCamera, aspectOriginalCF, aspectAppliedCF = nil, nil, nil
	end
	local viewStretchSupported = false
	local tempCamera = Instance.new("Camera")
	viewStretchSupported = pcall(function()
		tempCamera.ViewStretch = 1.25
		assert(math.abs(tempCamera.ViewStretch - 1.25) < 0.001)
	end)
	tempCamera:Destroy()

	local function aspectRatio(camera)
		local a, b = tostring(State.Aspect):match("^(%d+):(%d+)$")
		local viewport = camera.ViewportSize
		local stretch = 1
		if State.Aspect == "custom" then
			local custom = tonumber(State.ViewStretch)
			if custom then stretch = custom end
		end
		local aNumber, bNumber = tonumber(a or ""), tonumber(b or "")
		if aNumber and bNumber and aNumber > 0 and bNumber > 0 and viewport.X > 0 and viewport.Y > 0 then
			stretch = (viewport.X / viewport.Y) / (aNumber / bNumber)
		end
		return math.clamp(stretch, 0.5, 2)
	end

	local function applyAspectCFrame()
		if not world.Alive or not State.AspectEnabled or viewStretchSupported then
			restoreAspect()
			return
		end
		local camera = workspace.CurrentCamera
		if not camera then return end
		if aspectCamera and aspectCamera ~= camera then restoreAspect() end
		local cf = camera.CFrame
		if aspectCamera == camera and cf == aspectAppliedCF then cf = aspectOriginalCF end
		local ratio = aspectRatio(camera)
		camera.CFrame = cf * CFrame.new(0, 0, 0, ratio, 0, 0, 0, 1, 0, 0, 0, 1)
		aspectCamera, aspectOriginalCF, aspectAppliedCF = camera, cf, camera.CFrame
	end

	local function applyAmbience()
		if State.AmbienceEnabled then
			local id = ambienceSounds[State.AmbienceType or "Rain"]
			if id then
				if not ambienceSound or not ambienceSound.Parent then
					ambienceSound = Instance.new("Sound")
					ambienceSound.Name = "\000"
					ambienceSound.Looped = true
					ambienceSound.Parent = SoundService
				end
				local soundId = "rbxassetid://" .. tostring(id)
				if ambienceSound.SoundId ~= soundId then
					ambienceSound.TimePosition = 0
					ambienceSound.SoundId = soundId
				end
				ambienceSound.Volume = math.clamp((tonumber(State.AmbienceVolume) or 50) / 100, 0, 3)
				ambienceSound.Playing = true
			end
		elseif ambienceSound then
			ambienceSound.Playing = false
		end
	end

	local WORLD_TOGGLES = {
		"LightingEnabled", "AmbientEnabled", "ShadowsEnabled", "ShadowSoftEnabled", "AtmosphereEnabled", "FogEnabled",
		"SkyEnabled", "FovEnabled", "AspectEnabled", "ZoomEnabled", "CameraOffsetEnabled", "ColorEnabled", "BloomEnabled",
		"SunRaysEnabled", "BlurEnabled", "DepthEnabled", "EnvEnabled", "AmbienceEnabled", "WaterEnabled", "CloudsEnabled", "WindEnabled",
	}

	function world:Refresh()
		if not self.Alive then return end
		activeSet = {}
		local any = false
		for _, key in ipairs(WORLD_TOGGLES) do
			if State[key] == true then any = true break end
		end
		self.Active = any

		if State.LightingEnabled then
			setProp(Lighting, "ClockTime", State.Time % 24)
			setProp(Lighting, "Brightness", State.Brightness)
			setProp(Lighting, "ExposureCompensation", State.Exposure)
			setProp(Lighting, "GeographicLatitude", State.Latitude)
		end
		if State.EnvEnabled then
			setProp(Lighting, "EnvironmentDiffuseScale", State.EnvDiffuse)
			setProp(Lighting, "EnvironmentSpecularScale", State.EnvSpecular)
		end
		if State.AmbientEnabled then
			setProp(Lighting, "Ambient", State.Ambient)
			setProp(Lighting, "OutdoorAmbient", State.OutdoorAmbient)
			setProp(Lighting, "ColorShift_Top", State.ColorTop)
			setProp(Lighting, "ColorShift_Bottom", State.ColorBottom)
		end
		if State.ShadowsEnabled then
			setProp(Lighting, "GlobalShadows", State.Shadows == true)
		end
		if State.ShadowSoftEnabled then
			setProp(Lighting, "ShadowSoftness", math.clamp((tonumber(State.ShadowSoftPercent) or 20) / 100, 0, 1))
		end

		-- Atmosphere / Fog.
		if State.AtmosphereEnabled or State.FogEnabled then
			for _, existing in ipairs(childrenOfClass("Atmosphere", Lighting)) do
				setProp(existing, "Parent", nil)
			end
		end
		if State.AtmosphereEnabled then
			local atmosphere = ownInstance("Atmosphere", Lighting)
			atmosphere.Color = State.AtmosphereColor
			atmosphere.Decay = State.AtmosphereDecay
			atmosphere.Density = State.Density
			atmosphere.Offset = State.AtmosphereOffset
			atmosphere.Haze = State.Haze
			atmosphere.Glare = State.Glare
			atmosphere.Parent = Lighting
		elseif own.Atmosphere then
			own.Atmosphere.Parent = nil
		end
		if State.FogEnabled and not State.AtmosphereEnabled then
			setProp(Lighting, "FogColor", State.FogColor)
			setProp(Lighting, "FogStart", State.FogStart)
			setProp(Lighting, "FogEnd", math.max((tonumber(State.FogStart) or 0) + 1, tonumber(State.FogEnd) or 500))
		end

		-- Skybox.
		if State.SkyEnabled then
			for _, existing in ipairs(childrenOfClass("Sky", Lighting)) do
				setProp(existing, "Parent", nil)
			end
			local sky = ownInstance("Sky", Lighting)
			local preset = SKY_PRESETS[State.SkyPreset]
			for _, face in ipairs({ "Bk", "Dn", "Ft", "Lf", "Rt", "Up" }) do
				sky["Skybox" .. face] = preset and ("rbxassetid://" .. preset[face]) or originalSky["Skybox" .. face]
			end
			sky.SunTextureId = originalSky.SunTextureId
			sky.MoonTextureId = originalSky.MoonTextureId
			sky.CelestialBodiesShown = State.Celestial == true
			sky.StarCount = State.Stars
			sky.SunAngularSize = State.SunSize
			sky.MoonAngularSize = State.MoonSize
			sky.SkyboxOrientation = Vector3.new(0, State.SkyYaw or 0, 0)
			sky.Parent = Lighting
		elseif own.Sky then
			own.Sky.Parent = nil
		end

		-- Camera.
		local camera = workspace.CurrentCamera
		if camera then
			if State.FovEnabled then
				setProp(camera, "FieldOfView", State.Fov)
			end
			if State.AspectEnabled and viewStretchSupported then
				local ratio = aspectRatio(camera)
				local mode = ratio >= 1 and Enum.FieldOfViewMode.Vertical or Enum.FieldOfViewMode.MaxAxis
				setProp(camera, "FieldOfViewMode", mode)
				setProp(camera, "ViewStretch", math.clamp(ratio >= 1 and ratio or 1 / ratio, 1, 2))
			end
		end
		if State.ZoomEnabled then
			setProp(LocalPlayer, "CameraMinZoomDistance", State.ZoomMin)
			setProp(LocalPlayer, "CameraMaxZoomDistance", math.max(tonumber(State.ZoomMin) or 0.5, tonumber(State.ZoomMax) or 128))
		end
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if State.CameraOffsetEnabled and humanoid then
			setProp(humanoid, "CameraOffset", Vector3.new(State.CameraX, State.CameraY, State.CameraZ))
		end

		-- Post-processing effects.
		local effectConfigs = {
			ColorCorrectionEffect = {
				Enabled = State.ColorEnabled,
				Properties = { TintColor = State.Tint, Contrast = State.Contrast, Saturation = State.Saturation, Brightness = State.ColorBrightness, Enabled = true },
			},
			BloomEffect = {
				Enabled = State.BloomEnabled,
				Properties = { Intensity = State.BloomIntensity, Size = State.BloomSize, Threshold = State.BloomThreshold, Enabled = true },
			},
			SunRaysEffect = {
				Enabled = State.SunRaysEnabled,
				Properties = { Intensity = State.SunIntensity, Spread = State.SunSpread, Enabled = true },
			},
			BlurEffect = {
				Enabled = State.BlurEnabled,
				Properties = { Size = State.BlurSize, Enabled = true },
			},
			DepthOfFieldEffect = {
				Enabled = State.DepthEnabled,
				Properties = { FarIntensity = State.FarIntensity, NearIntensity = State.NearIntensity, FocusDistance = State.FocusDistance, InFocusRadius = State.FocusRadius, Enabled = true },
			},
		}
		for className, config in pairs(effectConfigs) do
			if config.Enabled then
				for _, existing in ipairs(childrenOfClass(className, Lighting)) do
					setProp(existing, "Enabled", false)
				end
				local effect = ownInstance(className, Lighting)
				for property, value in pairs(config.Properties) do
					pcall(function() effect[property] = value end)
				end
				effect.Parent = Lighting
			elseif own[className] then
				pcall(function() own[className].Enabled = false end)
			end
		end

		-- Terrain water, clouds and wind.
		if terrain then
			if State.WaterEnabled then
				setProp(terrain, "WaterColor", State.WaterColor)
				setProp(terrain, "WaterTransparency", State.WaterTransparency)
				setProp(terrain, "WaterReflectance", State.WaterReflectance)
				setProp(terrain, "WaterWaveSize", State.WaveSize)
				setProp(terrain, "WaterWaveSpeed", State.WaveSpeed)
			end
			if State.CloudsEnabled then
				for _, existing in ipairs(childrenOfClass("Clouds", terrain)) do
					setProp(existing, "Parent", nil)
				end
				local ok, clouds = pcall(function() return ownInstance("Clouds", terrain) end)
				if ok and clouds then
					clouds.Enabled = true
					clouds.Color = State.CloudColor
					clouds.Cover = State.CloudCover
					clouds.Density = State.CloudDensity
					clouds.Parent = terrain
				end
			elseif own.Clouds then
				own.Clouds.Parent = nil
			end
		end
		if State.WindEnabled then
			local angle = math.rad(tonumber(State.WindDirection) or 0)
			setProp(workspace, "GlobalWind", Vector3.new(math.cos(angle), 0, math.sin(angle)) * (tonumber(State.WindSpeed) or 10))
		end

		-- Restore properties that are no longer requested.
		for object, properties in pairs(records) do
			for property, record in pairs(properties) do
				if not (activeSet[object] and activeSet[object][property]) then
					restoreRecord(object, property, record)
					properties[property] = nil
				end
			end
			if next(properties) == nil then records[object] = nil end
		end

		applyAmbience()
	end

	local heartbeatAccumulator = 0
	local heartbeatConnection = RunService.Heartbeat:Connect(function(delta)
		if not world.Alive then return end
		if world.Active then
			heartbeatAccumulator += delta
			if heartbeatAccumulator >= 0.2 then
				heartbeatAccumulator = 0
				world:Refresh()
			end
		end
	end)
	onCleanup(function() heartbeatConnection:Disconnect() end)

	local aspectConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if world.Alive then world:Refresh() end
	end)
	onCleanup(function() aspectConnection:Disconnect() end)

	local characterConnection = LocalPlayer.CharacterAdded:Connect(function()
		task.defer(function()
			if world.Alive then world:Refresh() end
		end)
	end)
	onCleanup(function() characterConnection:Disconnect() end)

	RunService:BindToRenderStep("AuroratGunfightWorldAspectRestore", Enum.RenderPriority.Camera.Value - 1, restoreAspect)
	RunService:BindToRenderStep("AuroratGunfightWorldAspect", Enum.RenderPriority.Camera.Value + 1, applyAspectCFrame)

	function world:Destroy()
		if not self.Alive then return end
		self.Alive = false
		pcall(function() RunService:UnbindFromRenderStep("AuroratGunfightWorldAspectRestore") end)
		pcall(function() RunService:UnbindFromRenderStep("AuroratGunfightWorldAspect") end)
		restoreAspect()
		if ambienceSound then
			pcall(function() ambienceSound.Playing = false; ambienceSound:Destroy() end)
			ambienceSound = nil
		end
		for object, properties in pairs(records) do
			for property, record in pairs(properties) do
				restoreRecord(object, property, record)
			end
		end
		table.clear(records)
		for className, instance in pairs(own) do
			pcall(function() instance:Destroy() end)
			own[className] = nil
		end
	end

	world:Refresh()
	return world
end

Aurorat.world = createWorld()

-----------------------------------------------------------------------------------------------
-- Weather
-----------------------------------------------------------------------------------------------

local function createWeather()
	local weather = { Alive = true, Root = nil, Emitter = nil, Type = nil }
	local assets = {
		Droplet = "rbxassetid://135953828575052",
		Snowflake = "rbxassetid://119888390708774",
		Dot = "rbxassetid://119455261341623",
		Rain = "rbxassetid://1822883048",
		HeavyRain = "rbxassetid://113640658844067",
		Smoke = "rbxasset://textures/particles/smoke_main.dds",
		Sparkles = "rbxasset://textures/particles/sparkles_main.dds",
		StylizedSnow = "rbxassetid://99851851",
		Petal = "rbxassetid://241650934",
	}
	local aliases = {
		["rain stylized"] = "Rain Stylized", ["rain (stylized)"] = "Rain Stylized",
		["snow stylized"] = "Snow Stylized", ["snow (stylized)"] = "Snow Stylized",
		["rain"] = "Rain", ["heavy rain"] = "Heavy Rain", ["snow"] = "Snow", ["blizzard"] = "Blizzard",
		["fog"] = "Fog", ["mist"] = "Mist", ["ash"] = "Ash", ["cherry blossom"] = "Cherry Blossom",
	}
	local defs = {
		["Rain"] = {
			tint = Color3.fromRGB(225, 235, 255), texture = assets.Dot, base = 0.45,
			speed = { 85, 105 }, spread = 0, rate = 260, life = { 0.55, 0.75 },
			accel = Vector3.new(0, -196.2, 0), orientation = Enum.ParticleOrientation.VelocityParallel,
			alpha = 0.55, light = 0.25, light_influence = 0.55,
		},
		["Heavy Rain"] = {
			tint = Color3.new(1, 1, 1), texture = assets.Rain, base = 10,
			speed = { 50, 50 }, spread = 0, rate = 300, life = { 0.8, 0.8 },
			accel = Vector3.new(0, 0, 0), orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
			alpha = 0.35, light = 0, light_influence = 0,
		},
		["Snow"] = {
			tint = Color3.new(1, 1, 1), texture = assets.Snowflake, base = 0.42,
			speed = { 2.5, 6 }, spread = 22, rate = 110, life = { 6, 11 },
			rot = 360, rot_speed = 22, drag = 3.4, accel = Vector3.new(0.6, -3.2, 0.25),
			alpha = 0.85, light = 0.3, light_influence = 0,
		},
		["Blizzard"] = {
			tint = Color3.fromRGB(235, 243, 255), texture = assets.Snowflake, base = 0.5,
			speed = { 14, 26 }, spread = 32, rate = 240, life = { 2.5, 4.5 },
			rot = 360, rot_speed = 65, drag = 1.6, accel = Vector3.new(11, -14, 4),
			alpha = 0.85, light = 0.35, light_influence = 0,
		},
		["Fog"] = {
			tint = Color3.fromRGB(200, 200, 210), texture = assets.Smoke, base = 3.5,
			speed = { 0.4, 1.2 }, spread = 40, rate = 60, life = { 8, 14 },
			rot = 360, rot_speed = 5, drag = 5, accel = Vector3.new(0.2, -0.15, 0.1),
			alpha = 0.75, light = 0.02, light_influence = 0,
		},
		["Mist"] = {
			tint = Color3.fromRGB(225, 230, 240), texture = assets.Smoke, base = 2.2,
			speed = { 0.3, 0.9 }, spread = 45, rate = 45, life = { 9, 15 },
			rot = 360, rot_speed = 4, drag = 5.5, accel = Vector3.new(0.15, -0.1, 0.1),
			alpha = 0.65, light = 0.08, light_influence = 0,
		},
		["Snow Stylized"] = {
			tint = Color3.new(1, 1, 1), texture = assets.StylizedSnow, base = 0.18,
			speed = { 0.35, 1.4 }, spread = 12, rate = 95, life = { 5, 9 },
			rot = 360, rot_speed = 35, drag = 3.2, accel = Vector3.new(0.35, -2.1, 0.15),
			alpha = 0.9, light = 0.85, light_influence = 0,
		},
		["Ash"] = {
			tint = Color3.fromRGB(140, 140, 145), texture = assets.Smoke, base = 0.22,
			speed = { 0.2, 0.9 }, spread = 25, rate = 70, life = { 5, 10 },
			rot = 360, rot_speed = 18, drag = 2.8, accel = Vector3.new(0.2, -1.1, -0.1),
			alpha = 0.8, light = 0.08, light_influence = 0,
		},
		["Cherry Blossom"] = {
			tint = Color3.fromRGB(255, 160, 200), texture = assets.Petal, base = 0.28,
			speed = { 0.4, 1.6 }, spread = 25, rate = 55, life = { 4.5, 8 },
			rot = 360, rot_speed = 90, drag = 2.6, accel = Vector3.new(0.55, -1.4, 0.25),
			alpha = 0.9, light = 0.35, light_influence = 0,
		},
		["Rain Stylized"] = {
			tint = Color3.fromRGB(180, 205, 255), texture = assets.Sparkles, base = 0.08,
			speed = { 16, 28 }, spread = 2, rate = 180, life = { 0.55, 1.1 },
			accel = Vector3.new(0, -42, 0), alpha = 0.75, light = 0.6, light_influence = 0,
		},
	}
	local function resolveType(value)
		return aliases[string.lower(tostring(value or ""))] or "Snow"
	end

	local function clear()
		if weather.Root then
			pcall(function() weather.Root:Destroy() end)
		end
		weather.Root, weather.Emitter, weather.Type = nil, nil, nil
	end

	local function multiply(tint, color)
		color = color or Color3.new(1, 1, 1)
		return Color3.new(tint.R * color.R, tint.G * color.G, tint.B * color.B)
	end

	local function applyEmitter()
		local emitter, def = weather.Emitter, defs[weather.Type]
		if not emitter or not def then return end
		local density = math.clamp((tonumber(State.WeatherDensity) or 100) / 100, 0.1, 2)
		local sizeMult = math.clamp((tonumber(State.WeatherSize) or 100) / 100, 0.2, 4)
		local speedMult = math.clamp((tonumber(State.WeatherSpeed) or 100) / 100, 0.1, 4)
		local opacity = math.clamp((tonumber(State.WeatherOpacity) or 85) / 100, 0.1, 1)
		local lifetime = math.clamp((tonumber(State.WeatherLifetime) or 100) / 100, 0.25, 3)
		local timescale = math.clamp(tonumber(State.WeatherTimeScale) or 1, 0.05, 1)
		local intensity = math.clamp(tonumber(State.WeatherIntensity) or 1, 0.25, 2)
		local tint = def.tint or Color3.new(1, 1, 1)
		emitter.Texture = def.texture or ""
		if def.orientation then emitter.Orientation = def.orientation end
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, multiply(tint, State.WeatherStartColor)),
			ColorSequenceKeypoint.new(0.5, multiply(tint, State.WeatherMidColor)),
			ColorSequenceKeypoint.new(1, multiply(tint, State.WeatherEndColor)),
		})
		emitter.LightEmission = def.light or 0
		emitter.LightInfluence = def.light_influence or 0
		local size = (def.base or 1) * sizeMult
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, size * 0.85),
			NumberSequenceKeypoint.new(0.55, size),
			NumberSequenceKeypoint.new(1, size * 0.55),
		})
		local alpha = math.clamp(def.alpha or 0.6, 0.05, 1)
		local peak = 1 - (1 - alpha) * opacity
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, 1 - peak),
			NumberSequenceKeypoint.new(0.75, 1 - peak),
			NumberSequenceKeypoint.new(1, 1),
		})
		local speed = def.speed or { 1, 1 }
		emitter.Speed = NumberRange.new(speed[1] * speedMult, speed[2] * speedMult)
		emitter.SpreadAngle = Vector2.new(def.spread or 0, def.spread or 0)
		emitter.Rate = math.clamp((def.rate or 1) * density * intensity, 5, 420)
		local life = def.life or { 1, 1 }
		emitter.Lifetime = NumberRange.new(life[1] * lifetime, life[2] * lifetime)
		emitter.Rotation = NumberRange.new(0, def.rot or 0)
		emitter.RotSpeed = NumberRange.new(-(def.rot_speed or 0), def.rot_speed or 0)
		emitter.Drag = def.drag or 0
		local accel = def.accel or Vector3.new(0, 0, 0)
		emitter.Acceleration = Vector3.new(accel.X, accel.Y * speedMult, accel.Z)
		pcall(function() emitter.TimeScale = timescale end)
		emitter.Shape = Enum.ParticleEmitterShape.Box
		emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	end

	local function build()
		clear()
		local typeName = resolveType(State.WeatherType)
		local def = defs[typeName]
		if not def then return end
		local root = Instance.new("Part")
		root.Name = "Atmosphere"
		root.Size = Vector3.new(50, 1.2, 50)
		root.Anchored = true
		root.CanCollide = false
		root.CanTouch = false
		root.CanQuery = false
		root.CastShadow = false
		root.Transparency = 1
		root.TopSurface = Enum.SurfaceType.Smooth
		root.BottomSurface = Enum.SurfaceType.Smooth
		root.Parent = workspace
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "Main"
		emitter.Parent = root
		weather.Root, weather.Emitter, weather.Type = root, emitter, typeName
		applyEmitter()
		local radius = math.clamp(tonumber(State.WeatherRadius) or 50, 20, 120)
		local height = math.clamp(tonumber(State.WeatherHeight) or 22, 8, 60)
		root.Size = Vector3.new(radius, height, radius)
	end

	local function updateFollower()
		if not weather.Root or not weather.Root.Parent then return end
		local radius = math.clamp(tonumber(State.WeatherRadius) or 50, 20, 120)
		local height = math.clamp(tonumber(State.WeatherHeight) or 22, 8, 60)
		weather.Root.Size = Vector3.new(radius, height, radius)
		local camera = workspace.CurrentCamera
		if camera then
			weather.Root.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, height * 0.4, 0))
		end
	end

	local followAccumulator = 0
	local heartbeat = RunService.Heartbeat:Connect(function(delta)
		if not weather.Alive or not State.WeatherEnabled then return end
		followAccumulator += delta
		if followAccumulator >= 0.08 then
			followAccumulator = 0
			updateFollower()
		end
	end)
	onCleanup(function() heartbeat:Disconnect() end)

	function weather:Refresh()
		if not self.Alive or not State.WeatherEnabled then
			clear()
			return
		end
		local typeName = resolveType(State.WeatherType)
		if not self.Root or not self.Root.Parent or self.Type ~= typeName then
			build()
		else
			applyEmitter()
		end
		updateFollower()
	end

	function weather:Destroy()
		if not self.Alive then return end
		self.Alive = false
		clear()
	end

	return weather
end

Aurorat.weather = createWeather()


-----------------------------------------------------------------------------------------------
-- Interface
-----------------------------------------------------------------------------------------------

local UserInputService = game:GetService("UserInputService")

pcall(Aurorat.initSkinChanger)

local function buildInterface()
	local window = Blossom.new({
		Title = "Aurorat",
		Script = "aurorat recode",
		Build = "release",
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

	-- Config extras: hitparts are stored as a multi dropdown, weapon skins as a map.
	window.SerializeExtra = function()
		local hitparts = {}
		for _, name in ipairs(PART_OPTIONS) do
			if State.silentHitparts[name] then hitparts[#hitparts + 1] = name end
		end
		local weaponSkins = {}
		for weaponName, skinName in pairs(State.skinWeapons or {}) do
			if type(weaponName) == "string" and type(skinName) == "string" then
				weaponSkins[weaponName] = skinName
			end
		end
		return { hitparts = hitparts, weaponSkins = weaponSkins }
	end
	window.DeserializeExtra = function(extra)
		if type(extra) ~= "table" then return end
		if type(extra.weaponSkins) == "table" then
			State.skinWeapons = {}
			for weaponName, skinName in pairs(extra.weaponSkins) do
				if type(weaponName) == "string" and type(skinName) == "string" then
					State.skinWeapons[weaponName] = skinName
				end
			end
		end
		if type(extra.hitparts) == "table" and #extra.hitparts > 0 then
			local selected = {}
			for _, name in ipairs(extra.hitparts) do
				if type(name) == "string" then selected[name] = true end
			end
			if next(selected) then State.silentHitparts = selected end
		end
	end

	-- Logo on the sidebar and watermark.
	local logoAsset = nil
	pcall(function()
		if typeof(isfile) == "function" then
			if isfile("aurorat recode/assets/logo.png") then
				logoAsset = getcustomasset("aurorat recode/assets/logo.png")
			elseif isfile("logo.png") then
				logoAsset = getcustomasset("logo.png")
			end
		end
	end)
	local function applyLogo(header)
		if not header or not logoAsset then return end
		local mark = header:FindFirstChild("Icon") or header:FindFirstChild("Icon", true)
		if mark then mark.Visible = false end
		if header:FindFirstChild("AuroratLogo") then return end
		local image = Instance.new("ImageLabel")
		image.Name = "AuroratLogo"
		image.BackgroundTransparency = 1
		image.Image = logoAsset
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
	if window.Watermark then applyLogo(window.Watermark) end

	local tweenService = game:GetService("TweenService")
	local function addTooltip(object, hint)
		local root = (object and object.Item and object.Item.Frame) or (object and object.Instance)
		if not root or not window.Screen then return end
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
			if show then tip.Visible = true end
			tweenService:Create(tip, info, { BackgroundTransparency = show and 0 or 1 }):Play()
			tweenService:Create(text, info, { TextTransparency = show and 0 or 1 }):Play()
			tweenService:Create(stroke, info, { Transparency = show and 0 or 1 }):Play()
			if not show then
				task.delay(0.12, function()
					if depth == 0 then tip.Visible = false end
				end)
			end
		end
		local targets = { root }
		for _, child in ipairs(root:GetDescendants()) do
			if child:IsA("GuiObject") then targets[#targets + 1] = child end
		end
		for _, target in ipairs(targets) do
			target.MouseEnter:Connect(function()
				depth += 1
				local mouse = UserInputService:GetMouseLocation()
				local camera = workspace.CurrentCamera
				local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
				tip.Position = UDim2.fromOffset(math.min(mouse.X + 14, viewport.X - 280), mouse.Y + 12)
				fade(true)
			end)
			target.MouseLeave:Connect(function()
				depth = math.max(depth - 1, 0)
				if depth == 0 then fade(false) end
			end)
		end
		if window.Holder then
			window.Holder:GetPropertyChangedSignal("Visible"):Connect(function()
				if not window.Holder.Visible then
					depth = 0
					tip.Visible = false
				end
			end)
		end
	end

	local function parseHitparts(value)
		local selected = {}
		if type(value) == "table" then
			for _, name in ipairs(PART_OPTIONS) do
				if value[name] then selected[name] = true end
			end
		end
		if next(selected) == nil then selected.Head = true end
		return selected
	end

	local defaultHitparts = {}
	for _, name in ipairs(PART_OPTIONS) do
		if State.silentHitparts[name] then defaultHitparts[#defaultHitparts + 1] = name end
	end
	if #defaultHitparts == 0 then defaultHitparts = { "Head" } end

	local exploitControls = {}
	local function syncExploitControls()
		local c = exploitControls
		if c.noSpread then c.noSpread:Set(State.noSpread, true) end
		if c.noRecoil then c.noRecoil:Set(State.noRecoil, true) end
		if c.magicBullet then c.magicBullet:Set(State.magicBullet, true) end
	end
	local function enableRageExploits()
		if not R.rageSaved then
			R.rageSaved = {
				noSpread = State.noSpread,
				noRecoil = State.noRecoil,
				magicBullet = State.magicBullet,
			}
		end
		State.noSpread = true
		State.noRecoil = true
		State.magicBullet = true
		syncExploitControls()
	end
	local function restoreRageExploits()
		local saved = R.rageSaved
		if saved then
			State.noSpread = saved.noSpread
			State.noRecoil = saved.noRecoil
			State.magicBullet = saved.magicBullet
			R.rageSaved = nil
			syncExploitControls()
		end
	end

	local SILENT_PARTS = PART_OPTIONS
	local RAGE_PARTS = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "Closest" }
	local FOV_SPIN_DIRECTIONS = { "Clockwise", "CounterClockwise" }
	local FOV_OUTLINE_TYPES = { "Outside", "Inside", "Both" }
	local RAGE_FONTS = { "SciFi", "GothamBold", "GothamBlack", "Code", "Arcade", "RobotoMono", "SourceSansBold", "FredokaOne" }
	local ESP_BOX_TYPES = { "Dynamic", "Fixed" }
	local ESP_NAME_TYPES = { "Display Name", "Username" }

	-----------------------------------------------------------------------------------------------
	-- Combat: Silent Aim
	-----------------------------------------------------------------------------------------------
	window:Category("Combat", "swords")

	local silentTab = window:Tab({ Name = "Silent Aim", Icon = "crosshair" })
	local silentMain = silentTab:Section({ Name = "Silent Aim", Icon = "crosshair", Side = 1 })
	local silentHitSection = silentTab:Section({ Name = "Hitpart Hitchance", Icon = "target", Side = 1 })
	local silentFovSection = silentTab:Section({ Name = "FOV", Icon = "eye", Side = 2 })

	silentMain:Toggle({ Name = "Enabled", Default = State.silentEnabled, Callback = function(value) State.silentEnabled = value end })
	local silentHitpartsDropdown = silentMain:Dropdown({
		Name = "Hitparts",
		Options = SILENT_PARTS,
		Default = defaultHitparts,
		Multi = true,
		Callback = function(value)
			State.silentHitparts = parseHitparts(value)
		end,
	})
	addTooltip(silentHitpartsDropdown, "Pick one or more hitparts. Each enabled hitpart has its own hitchance.")
	silentMain:Slider({ Name = "Max Distance", Min = 50, Max = 1000, Default = State.silentMaxDistance, Callback = function(value) State.silentMaxDistance = value end })
	silentMain:Toggle({ Name = "Team Check", Default = State.silentTeamCheck, Callback = function(value) State.silentTeamCheck = value end })
	silentMain:Toggle({ Name = "Visible Only", Default = State.silentVisible, Callback = function(value) State.silentVisible = value end })

	for _, partName in ipairs(SILENT_PARTS) do
		silentHitSection:Slider({
			Name = partName .. " Hitchance",
			Min = 0,
			Max = 100,
			Default = State.silentChances[partName] or 100,
			Suffix = "%",
			Callback = function(value)
				State.silentChances[partName] = value
			end,
		})
	end

	silentFovSection:Slider({ Name = "FOV Size", Min = 10, Max = 600, Default = State.silentFov, Callback = function(value) State.silentFov = value end })
	silentFovSection:Toggle({ Name = "Fill", Default = State.silentFovFill, Callback = function(value) State.silentFovFill = value end })
	silentFovSection:Colorpicker({ Name = "Fill Color", Default = State.silentFovColor, Callback = function(value) State.silentFovColor = value end })
	silentFovSection:Toggle({ Name = "Gradient Fill", Default = State.silentFovGradient, Callback = function(value) State.silentFovGradient = value end })
	silentFovSection:Colorpicker({ Name = "Gradient Start", Default = State.silentFovGradientStart, Callback = function(value) State.silentFovGradientStart = value end })
	silentFovSection:Colorpicker({ Name = "Gradient End", Default = State.silentFovGradientEnd, Callback = function(value) State.silentFovGradientEnd = value end })
	silentFovSection:Slider({ Name = "Fill Transparency", Min = 0, Max = 1, Default = State.silentFovFillTransparency, Decimals = 2, Callback = function(value) State.silentFovFillTransparency = value end })
	silentFovSection:Toggle({ Name = "Spin Fill", Default = State.silentFovSpin, Callback = function(value) State.silentFovSpin = value end })
	silentFovSection:Slider({ Name = "Spin Speed", Min = 10, Max = 360, Default = State.silentFovSpinSpeed, Callback = function(value) State.silentFovSpinSpeed = value end })
	silentFovSection:Dropdown({ Name = "Spin Direction", Options = FOV_SPIN_DIRECTIONS, Default = State.silentFovSpinDirection, Callback = function(value) State.silentFovSpinDirection = value end })
	silentFovSection:Divider()
	silentFovSection:Toggle({ Name = "FOV Outline", Default = State.silentFovOutline, Callback = function(value) State.silentFovOutline = value end })
	silentFovSection:Dropdown({ Name = "Outline Type", Options = FOV_OUTLINE_TYPES, Default = State.silentFovOutlineType, Callback = function(value) State.silentFovOutlineType = value end })
	silentFovSection:Slider({ Name = "Outline Width", Min = 1, Max = 8, Default = State.silentFovOutlineWidth, Callback = function(value) State.silentFovOutlineWidth = value end })
	silentFovSection:Colorpicker({ Name = "Outline Color", Default = State.silentFovOutlineColor, Callback = function(value) State.silentFovOutlineColor = value end })

	-----------------------------------------------------------------------------------------------
	-- Combat: Ragebot
	-----------------------------------------------------------------------------------------------
	local ragebotTab = window:Tab({ Name = "Ragebot", Icon = "skull" })
	local ragebotSection = ragebotTab:Section({ Name = "Ragebot", Icon = "skull", Side = 1 })
	local ragebotInfoSection = ragebotTab:Section({ Name = "Status", Icon = "activity", Side = 2 })

	ragebotSection:Toggle({
		Name = "Enabled",
		Default = State.ragebotEnabled,
		Callback = function(value)
			State.ragebotEnabled = value
			if value then
				enableRageExploits()
			else
				restoreRageExploits()
			end
		end,
	})
	ragebotSection:Dropdown({ Name = "Hitpart", Options = RAGE_PARTS, Default = State.ragebotHitpart, Callback = function(value) State.ragebotHitpart = value end })
	ragebotSection:Slider({ Name = "Range", Min = 50, Max = 2000, Default = State.ragebotRange, Callback = function(value) State.ragebotRange = value end })
	ragebotSection:Toggle({ Name = "Team Check", Default = State.ragebotTeamCheck, Callback = function(value) State.ragebotTeamCheck = value end })
	ragebotSection:Label({ Name = "Ragebot automatically enables No Spread, Magic Bullet and No Recoil." })

	ragebotInfoSection:Toggle({ Name = "Status Indicator", Default = State.rageStatusEnabled, Callback = function(value) State.rageStatusEnabled = value end })
	local statusFontDropdown = ragebotInfoSection:Dropdown({
		Name = "Status Font",
		Options = RAGE_FONTS,
		Default = State.rageStatusFont,
		MaxRows = 10,
		Callback = function(value) State.rageStatusFont = value end,
	})
	addTooltip(statusFontDropdown, "Font used for the centered ragebot status label.")

	-----------------------------------------------------------------------------------------------
	-- Exploits
	-----------------------------------------------------------------------------------------------
	local exploitsTab = window:Tab({ Name = "Exploits", Icon = "wrench" })
	local exploitsSection = exploitsTab:Section({ Name = "Weapon", Icon = "wrench", Side = 1 })

	local function exploitToggle(nameText, key)
		return exploitsSection:Toggle({
			Name = nameText,
			Default = State[key],
			Callback = function(value)
				State[key] = value
				if State.ragebotEnabled and R.rageSaved then
					R.rageSaved[key] = value
				end
			end,
		})
	end
	exploitControls.noSpread = exploitToggle("No Spread", "noSpread")
	exploitControls.magicBullet = exploitToggle("Magic Bullet", "magicBullet")
	exploitControls.noRecoil = exploitToggle("No Recoil", "noRecoil")
	exploitsSection:Slider({
		Name = "Recoil Control",
		Min = 0,
		Max = 100,
		Default = State.recoilControl,
		Suffix = "%",
		Callback = function(value) State.recoilControl = value end,
	})
	exploitsSection:Label({ Name = "Recoil Control scales recoil down instead of removing it fully." })

	-----------------------------------------------------------------------------------------------
	-- Visuals: ESP
	-----------------------------------------------------------------------------------------------
	window:Category("Visuals", "eye")

	local espTab = window:Tab({ Name = "ESP", Icon = "scan" })
	local espMain = espTab:Section({ Name = "ESP", Icon = "scan", Side = 1 })
	local espBars = espTab:Section({ Name = "Bars", Icon = "activity", Side = 1 })
	local espText = espTab:Section({ Name = "Text", Icon = "type", Side = 2 })

	espMain:Toggle({ Name = "ESP Enabled", Default = State.espEnabled, Callback = function(value) State.espEnabled = value end })
	espMain:Toggle({ Name = "Players", Default = State.espPlayers, Callback = function(value) State.espPlayers = value end })
	espMain:Toggle({ Name = "Training Bots / NPCs", Default = State.espBots, Callback = function(value) State.espBots = value end })
	espMain:Toggle({ Name = "Team Check", Default = State.espTeamCheck, Callback = function(value) State.espTeamCheck = value end })
	espMain:Slider({ Name = "Max Distance", Min = 50, Max = 2000, Default = State.espMaxDistance, Callback = function(value) State.espMaxDistance = value end })
	espMain:Divider()
	espMain:Toggle({ Name = "Box", Default = State.espBoxes, Callback = function(value) State.espBoxes = value end })
	espMain:Dropdown({ Name = "Box Type", Options = ESP_BOX_TYPES, Default = "Dynamic", Callback = function(value) State.espBoxSize = string.lower(value) end })
	espMain:Colorpicker({ Name = "Box Color 1", Default = State.espBoxColor1, Callback = function(value) State.espBoxColor1 = value end })
	espMain:Colorpicker({ Name = "Box Color 2", Default = State.espBoxColor2, Callback = function(value) State.espBoxColor2 = value end })
	espMain:Colorpicker({ Name = "Box Color 3", Default = State.espBoxColor3, Callback = function(value) State.espBoxColor3 = value end })
	espMain:Toggle({ Name = "Box Outline", Default = State.espOutline, Callback = function(value) State.espOutline = value end })
	espMain:Colorpicker({ Name = "Box Outline Color", Default = State.espOutlineColor, Callback = function(value) State.espOutlineColor = value end })
	espMain:Toggle({ Name = "Box Fill", Default = State.espBoxFill, Callback = function(value) State.espBoxFill = value end })
	espMain:Slider({ Name = "Box Fill Transparency", Min = 0, Max = 100, Default = State.espBoxFillTransparency, Callback = function(value) State.espBoxFillTransparency = value end })
	espMain:Colorpicker({ Name = "Box Fill Color 1", Default = State.espBoxFillColor1, Callback = function(value) State.espBoxFillColor1 = value end })
	espMain:Colorpicker({ Name = "Box Fill Color 2", Default = State.espBoxFillColor2, Callback = function(value) State.espBoxFillColor2 = value end })
	espMain:Colorpicker({ Name = "Box Fill Color 3", Default = State.espBoxFillColor3, Callback = function(value) State.espBoxFillColor3 = value end })
	espMain:Colorpicker({ Name = "Box Fill Color 4", Default = State.espBoxFillColor4, Callback = function(value) State.espBoxFillColor4 = value end })

	espBars:Toggle({ Name = "Health Bar", Default = State.espHealth, Callback = function(value) State.espHealth = value end })
	espBars:Toggle({ Name = "Health Outline", Default = State.espHealthOutline, Callback = function(value) State.espHealthOutline = value end })
	espBars:Colorpicker({ Name = "Health Outline Color", Default = State.espHealthOutlineColor, Callback = function(value) State.espHealthOutlineColor = value end })
	espBars:Colorpicker({ Name = "Health Color 1", Default = State.espHealthColor1, Callback = function(value) State.espHealthColor1 = value end })
	espBars:Colorpicker({ Name = "Health Color 2", Default = State.espHealthColor2, Callback = function(value) State.espHealthColor2 = value end })
	espBars:Colorpicker({ Name = "Health Color 3", Default = State.espHealthColor3, Callback = function(value) State.espHealthColor3 = value end })
	espBars:Divider()
	espBars:Toggle({ Name = "Armor Bar", Default = State.espArmor, Callback = function(value) State.espArmor = value end })
	espBars:Toggle({ Name = "Armor Outline", Default = State.espArmorOutline, Callback = function(value) State.espArmorOutline = value end })
	espBars:Colorpicker({ Name = "Armor Outline Color", Default = State.espArmorOutlineColor, Callback = function(value) State.espArmorOutlineColor = value end })
	espBars:Colorpicker({ Name = "Armor Color 1", Default = State.espArmorColor1, Callback = function(value) State.espArmorColor1 = value end })
	espBars:Colorpicker({ Name = "Armor Color 2", Default = State.espArmorColor2, Callback = function(value) State.espArmorColor2 = value end })
	espBars:Colorpicker({ Name = "Armor Color 3", Default = State.espArmorColor3, Callback = function(value) State.espArmorColor3 = value end })

	espText:Toggle({ Name = "Names", Default = State.espNames, Callback = function(value) State.espNames = value end })
	espText:Dropdown({ Name = "Name Type", Options = ESP_NAME_TYPES, Default = "Display Name", Callback = function(value) State.espNameType = value == "Username" and "username" or "displayname" end })
	espText:Colorpicker({ Name = "Name Color 1", Default = State.espNameColor1, Callback = function(value) State.espNameColor1 = value end })
	espText:Colorpicker({ Name = "Name Color 2", Default = State.espNameColor2, Callback = function(value) State.espNameColor2 = value end })
	espText:Colorpicker({ Name = "Name Color 3", Default = State.espNameColor3, Callback = function(value) State.espNameColor3 = value end })
	espText:Toggle({ Name = "Name Outline", Default = State.espNameOutline, Callback = function(value) State.espNameOutline = value end })
	espText:Colorpicker({ Name = "Name Outline Color", Default = State.espNameOutlineColor, Callback = function(value) State.espNameOutlineColor = value end })
	espText:Divider()
	espText:Toggle({ Name = "Distance", Default = State.espDistance, Callback = function(value) State.espDistance = value end })
	espText:Textbox({ Name = "Distance Format", Placeholder = "{distance}m", Default = State.espDistanceFormat, Callback = function(value) State.espDistanceFormat = tostring(value or "{distance}m") end })
	espText:Colorpicker({ Name = "Distance Color 1", Default = State.espDistanceColor1, Callback = function(value) State.espDistanceColor1 = value end })
	espText:Colorpicker({ Name = "Distance Color 2", Default = State.espDistanceColor2, Callback = function(value) State.espDistanceColor2 = value end })
	espText:Colorpicker({ Name = "Distance Color 3", Default = State.espDistanceColor3, Callback = function(value) State.espDistanceColor3 = value end })
	espText:Toggle({ Name = "Distance Outline", Default = State.espDistanceOutline, Callback = function(value) State.espDistanceOutline = value end })
	espText:Colorpicker({ Name = "Distance Outline Color", Default = State.espDistanceOutlineColor, Callback = function(value) State.espDistanceOutlineColor = value end })
	espText:Divider()
	espText:Toggle({ Name = "Tool", Default = State.espTool, Callback = function(value) State.espTool = value end })
	espText:Colorpicker({ Name = "Tool Color 1", Default = State.espToolColor1, Callback = function(value) State.espToolColor1 = value end })
	espText:Colorpicker({ Name = "Tool Color 2", Default = State.espToolColor2, Callback = function(value) State.espToolColor2 = value end })
	espText:Colorpicker({ Name = "Tool Color 3", Default = State.espToolColor3, Callback = function(value) State.espToolColor3 = value end })
	espText:Toggle({ Name = "Tool Outline", Default = State.espToolOutline, Callback = function(value) State.espToolOutline = value end })
	espText:Colorpicker({ Name = "Tool Outline Color", Default = State.espToolOutlineColor, Callback = function(value) State.espToolOutlineColor = value end })

	-----------------------------------------------------------------------------------------------
	-- Visuals: Misc (Shoot Sounds, Hit Sounds, Skin Changer)
	-----------------------------------------------------------------------------------------------
	local miscTab = window:Tab({ Name = "Misc", Icon = "box" })
	local shootSection = miscTab:Section({ Name = "Shoot Sound", Icon = "volume", Side = 1 })

	local shootOptions = {}
	for name in pairs(Aurorat.shootAssets) do
		if name ~= "custom" then shootOptions[#shootOptions + 1] = name end
	end
	table.sort(shootOptions)
	shootOptions[#shootOptions + 1] = "custom"

	shootSection:Toggle({ Name = "Enabled", Default = State.shootSoundEnabled, Callback = function(value) State.shootSoundEnabled = value end })
	local shootSelect = shootSection:Dropdown({
		Name = "Sound",
		Options = shootOptions,
		Default = State.shootSoundAsset,
		MaxRows = 10,
		Callback = function(value) State.shootSoundAsset = value end,
	})
	addTooltip(shootSelect, "Replaces the local gunshot sound from GUNFIGHT's AudioSystem.")
	shootSection:Textbox({
		Name = "Custom Asset",
		Placeholder = "rbxassetid://123456 or file path",
		Default = State.shootSoundCustomAsset,
		Callback = function(value) State.shootSoundCustomAsset = tostring(value or "") end,
	})
	shootSection:Slider({ Name = "Volume", Min = 0, Max = 200, Default = State.shootSoundVolume, Suffix = "%", Callback = function(value) State.shootSoundVolume = value end })
	shootSection:Slider({ Name = "Speed", Min = 25, Max = 200, Default = State.shootSoundSpeed, Suffix = "%", Callback = function(value) State.shootSoundSpeed = value end })
	shootSection:Slider({ Name = "Start Time", Min = 0, Max = 100, Default = State.shootSoundStart, Suffix = "%", Callback = function(value) State.shootSoundStart = value end })
	shootSection:Button({ Name = "Test Shoot Sound", Callback = function()
		playShootSound(true)
		window:Notify({ Text = "Playing shoot sound preview.", Icon = "volume" })
	end })

	-----------------------------------------------------------------------------------------------
	-- Visuals: Hit Sounds
	-----------------------------------------------------------------------------------------------
	local hitSection = miscTab:Section({ Name = "Hit Sound", Icon = "activity", Side = 1 })
	local hitOptions = {}
	for name in pairs(Aurorat.hitSounds) do hitOptions[#hitOptions + 1] = name end
	table.sort(hitOptions)

	hitSection:Toggle({ Name = "Enabled", Default = State.hitSoundEnabled, Callback = function(value) State.hitSoundEnabled = value end })
	local hitSelect = hitSection:Dropdown({
		Name = "Sound",
		Options = hitOptions,
		Default = State.hitSound,
		MaxRows = 12,
		Callback = function(value) State.hitSound = value end,
	})
	addTooltip(hitSelect, "Plays only when your own shots damage a target.")
	hitSection:Slider({ Name = "Volume", Min = 0, Max = 100, Default = State.hitSoundVolume, Suffix = "%", Callback = function(value) State.hitSoundVolume = value end })
	hitSection:Slider({ Name = "Pitch", Min = 0.5, Max = 2, Default = State.hitSoundPitch, Decimals = 2, Callback = function(value) State.hitSoundPitch = value end })
	hitSection:Button({ Name = "Test Hit Sound", Callback = function()
		playHitSound(true)
		window:Notify({ Text = "Playing hit sound preview.", Icon = "activity" })
	end })

	-----------------------------------------------------------------------------------------------
	-- Visuals: Skin Changer
	-----------------------------------------------------------------------------------------------
	local skinSection = miscTab:Section({ Name = "Weapon Skins", Icon = "palette", Side = 2 })

	local skinData = Aurorat.skin
	local weaponNames = {}
	for _, name in ipairs(skinData.weaponNames or {}) do weaponNames[#weaponNames + 1] = name end
	if #weaponNames == 0 then weaponNames = { "AKM" } end
	local skinNames = {}
	local hasDefaultSkin = false
	for _, name in ipairs(skinData.skinNames or {}) do
		skinNames[#skinNames + 1] = name
		if name == "DEFAULT_SKIN" then hasDefaultSkin = true end
	end
	if #skinNames == 0 then skinNames = { "DEFAULT_SKIN" } end
	if not hasDefaultSkin then
		skinNames[#skinNames + 1] = "DEFAULT_SKIN"
		table.sort(skinNames)
	end

	local validWeapon = false
	for _, name in ipairs(weaponNames) do
		if name == State.skinWeapon then validWeapon = true break end
	end
	if not validWeapon then State.skinWeapon = weaponNames[1] end

	skinSection:Toggle({
		Name = "Enabled",
		Default = State.skinEnabled,
		Callback = function(value)
			State.skinEnabled = value
			Aurorat.applySkins(true)
		end,
	})
	local skinDropdown
	local weaponDropdown = skinSection:Dropdown({
		Name = "Weapon",
		Options = weaponNames,
		Default = State.skinWeapon,
		MaxRows = 12,
		Callback = function(value)
			State.skinWeapon = value
			if skinDropdown then
				skinDropdown:Set(State.skinWeapons[value] or "DEFAULT_SKIN", true)
			end
			Aurorat.applySkins(true)
		end,
	})
	addTooltip(weaponDropdown, "Each weapon keeps its own skin selection.")
	skinDropdown = skinSection:Dropdown({
		Name = "Skin",
		Options = skinNames,
		Default = State.skinWeapons[State.skinWeapon] or "DEFAULT_SKIN",
		MaxRows = 12,
		Callback = function(value)
			local weaponName = State.skinWeapon
			if type(weaponName) == "string" then
				if value == "DEFAULT_SKIN" then
					State.skinWeapons[weaponName] = nil
				else
					State.skinWeapons[weaponName] = value
				end
				Aurorat.applySkins(true)
			end
		end,
	})
	addTooltip(skinDropdown, "Applies only to the weapon selected above.")

	-----------------------------------------------------------------------------------------------
	-- World visuals
	-----------------------------------------------------------------------------------------------
	local function worldRefresh()
		if Aurorat.world then Aurorat.world:Refresh() end
	end
	local function weatherRefresh()
		if Aurorat.weather then Aurorat.weather:Refresh() end
	end
	local function wToggle(section, name, key)
		return section:Toggle({ Name = name, Default = State[key], Callback = function(value) State[key] = value; worldRefresh() end })
	end
	local function wSlider(section, name, key, min, max, decimals, suffix)
		return section:Slider({ Name = name, Min = min, Max = max, Default = State[key], Decimals = decimals or 0, Suffix = suffix, Callback = function(value) State[key] = value; worldRefresh() end })
	end
	local function wColor(section, name, key)
		return section:Colorpicker({ Name = name, Default = State[key], Callback = function(value) State[key] = value; worldRefresh() end })
	end
	local function wDropdown(section, name, key, options)
		return section:Dropdown({ Name = name, Options = options, Default = State[key], Callback = function(value) State[key] = value; worldRefresh() end })
	end

	-----------------------------------------------------------------------------------------------
	-- Visuals: World
	-----------------------------------------------------------------------------------------------
	local worldTab = window:Tab({ Name = "World", Icon = "globe" })
	local timeSection = worldTab:Section({ Name = "Time & Lighting", Icon = "sun", Side = 1 })
	local ambientSection = worldTab:Section({ Name = "Ambient & Environment", Icon = "eye", Side = 1 })
	local ambienceSection = worldTab:Section({ Name = "Ambience", Icon = "volume", Side = 2 })

	wToggle(timeSection, "Lighting", "LightingEnabled")
	wSlider(timeSection, "Time", "Time", 0, 24, 2, "h")
	wSlider(timeSection, "Brightness", "Brightness", 0, 10, 1)
	wSlider(timeSection, "Exposure", "Exposure", -5, 5, 2)
	wSlider(timeSection, "Latitude", "Latitude", -90, 90, 1)
	timeSection:Divider()
	wToggle(timeSection, "Shadows", "ShadowsEnabled")
	timeSection:Toggle({ Name = "Global Shadows", Default = State.Shadows, Callback = function(value) State.Shadows = value; worldRefresh() end })
	wToggle(timeSection, "Shadow Softness", "ShadowSoftEnabled")
	wSlider(timeSection, "Shadow Soft Percent", "ShadowSoftPercent", 0, 100, 0, "%")

	wToggle(ambientSection, "Ambient", "AmbientEnabled")
	wColor(ambientSection, "Ambient Color", "Ambient")
	wColor(ambientSection, "Outdoor Ambient", "OutdoorAmbient")
	wColor(ambientSection, "Color Top", "ColorTop")
	wColor(ambientSection, "Color Bottom", "ColorBottom")
	ambientSection:Divider()
	wToggle(ambientSection, "Environment Scale", "EnvEnabled")
	wSlider(ambientSection, "Diffuse Scale", "EnvDiffuse", 0, 2, 2)
	wSlider(ambientSection, "Specular Scale", "EnvSpecular", 0, 2, 2)

	wToggle(ambienceSection, "Ambience", "AmbienceEnabled")
	wDropdown(ambienceSection, "Ambience Type", "AmbienceType", { "Rain", "Rain 2", "Melody", "City", "Windy Day", "Thunder", "Forest Rain Night", "Light Rain Thunder" })
	wSlider(ambienceSection, "Ambience Volume", "AmbienceVolume", 0, 200, 0, "%")

	local atmosphereSection = worldTab:Section({ Name = "Atmosphere", Icon = "cloud", Side = 1 })
	local fogSection = worldTab:Section({ Name = "Fog", Icon = "cloud-rain", Side = 2 })
	local skySection = worldTab:Section({ Name = "Skybox", Icon = "sun", Side = 2 })

	local atmosphereToggleObj
	local fogToggleObj
	atmosphereToggleObj = atmosphereSection:Toggle({
		Name = "Atmosphere",
		Default = State.AtmosphereEnabled,
		Callback = function(value)
			State.AtmosphereEnabled = value
			if value and fogToggleObj then
				State.FogEnabled = false
				fogToggleObj:Set(false, true)
			end
			worldRefresh()
		end,
	})
	wColor(atmosphereSection, "Atmosphere Color", "AtmosphereColor")
	wColor(atmosphereSection, "Decay", "AtmosphereDecay")
	wSlider(atmosphereSection, "Density", "Density", 0, 1, 2)
	wSlider(atmosphereSection, "Offset", "AtmosphereOffset", -1, 1, 2)
	wSlider(atmosphereSection, "Haze", "Haze", 0, 10, 2)
	wSlider(atmosphereSection, "Glare", "Glare", 0, 10, 2)

	fogToggleObj = fogSection:Toggle({
		Name = "Fog",
		Default = State.FogEnabled,
		Callback = function(value)
			State.FogEnabled = value
			if value and atmosphereToggleObj then
				State.AtmosphereEnabled = false
				atmosphereToggleObj:Set(false, true)
			end
			worldRefresh()
		end,
	})
	wColor(fogSection, "Fog Color", "FogColor")
	wSlider(fogSection, "Fog Start", "FogStart", 0, 10000, 0)
	wSlider(fogSection, "Fog End", "FogEnd", 1, 10000, 0)

	local skyPresetOptions = { "default" }
	for name in pairs(Aurorat.skyPresets or {}) do skyPresetOptions[#skyPresetOptions + 1] = name end
	table.sort(skyPresetOptions)
	wToggle(skySection, "Skybox", "SkyEnabled")
	local skyPresetDropdown = wDropdown(skySection, "Sky Preset", "SkyPreset", skyPresetOptions)
	addTooltip(skyPresetDropdown, "Changes the skybox faces while keeping your custom sky settings restored on disable.")
	skySection:Toggle({ Name = "Celestial Bodies", Default = State.Celestial, Callback = function(value) State.Celestial = value; worldRefresh() end })
	wSlider(skySection, "Stars", "Stars", 0, 5000, 0)
	wSlider(skySection, "Sun Size", "SunSize", 0, 60, 1)
	wSlider(skySection, "Moon Size", "MoonSize", 0, 60, 1)
	wSlider(skySection, "Sky Yaw", "SkyYaw", -180, 180, 0)

	local cameraSection = worldTab:Section({ Name = "Camera", Icon = "camera", Side = 1 })
	local offsetSection = worldTab:Section({ Name = "Camera Offset", Icon = "globe", Side = 2 })

	wToggle(cameraSection, "Field of View", "FovEnabled")
	wSlider(cameraSection, "FOV", "Fov", 30, 120, 0)
	cameraSection:Divider()
	wToggle(cameraSection, "Aspect Ratio", "AspectEnabled")
	wDropdown(cameraSection, "Aspect", "Aspect", { "native", "4:3", "5:4", "16:9", "16:10", "21:9", "custom" })
	wSlider(cameraSection, "View Stretch", "ViewStretch", 0.5, 2, 2)
	cameraSection:Divider()
	wToggle(cameraSection, "Zoom", "ZoomEnabled")
	wSlider(cameraSection, "Min Zoom", "ZoomMin", 0.5, 50, 1)
	wSlider(cameraSection, "Max Zoom", "ZoomMax", 1, 1000, 0)

	wToggle(offsetSection, "Camera Offset", "CameraOffsetEnabled")
	wSlider(offsetSection, "Offset X", "CameraX", -10, 10, 1)
	wSlider(offsetSection, "Offset Y", "CameraY", -10, 10, 1)
	wSlider(offsetSection, "Offset Z", "CameraZ", -10, 10, 1)

	local colorSection = worldTab:Section({ Name = "Color Correction", Icon = "palette", Side = 1 })
	local bloomSection = worldTab:Section({ Name = "Bloom & Rays", Icon = "sun", Side = 1 })
	local lensSection = worldTab:Section({ Name = "Blur & Depth", Icon = "eye", Side = 2 })

	wToggle(colorSection, "Color Correction", "ColorEnabled")
	wColor(colorSection, "Tint", "Tint")
	wSlider(colorSection, "Contrast", "Contrast", -1, 1, 2)
	wSlider(colorSection, "Saturation", "Saturation", -1, 1, 2)
	wSlider(colorSection, "Brightness", "ColorBrightness", -1, 1, 2)

	wToggle(bloomSection, "Bloom", "BloomEnabled")
	wSlider(bloomSection, "Bloom Intensity", "BloomIntensity", 0, 5, 2)
	wSlider(bloomSection, "Bloom Size", "BloomSize", 0, 56, 2)
	wSlider(bloomSection, "Bloom Threshold", "BloomThreshold", 0, 5, 2)
	bloomSection:Divider()
	wToggle(bloomSection, "Sun Rays", "SunRaysEnabled")
	wSlider(bloomSection, "Sun Intensity", "SunIntensity", 0, 1, 2)
	wSlider(bloomSection, "Sun Spread", "SunSpread", 0, 1, 2)

	wToggle(lensSection, "Blur", "BlurEnabled")
	wSlider(lensSection, "Blur Size", "BlurSize", 0, 56, 2)
	lensSection:Divider()
	wToggle(lensSection, "Depth of Field", "DepthEnabled")
	wSlider(lensSection, "Focus Distance", "FocusDistance", 0, 200, 1)
	wSlider(lensSection, "Focus Radius", "FocusRadius", 0, 200, 1)
	wSlider(lensSection, "Near Intensity", "NearIntensity", 0, 1, 2)
	wSlider(lensSection, "Far Intensity", "FarIntensity", 0, 1, 2)

	local waterSection = worldTab:Section({ Name = "Water", Icon = "globe", Side = 1 })
	local cloudsSection = worldTab:Section({ Name = "Clouds", Icon = "cloud", Side = 2 })
	local windSection = worldTab:Section({ Name = "Wind", Icon = "activity", Side = 2 })

	wToggle(waterSection, "Water", "WaterEnabled")
	wColor(waterSection, "Water Color", "WaterColor")
	wSlider(waterSection, "Transparency", "WaterTransparency", 0, 1, 2)
	wSlider(waterSection, "Reflectance", "WaterReflectance", 0, 1, 2)
	wSlider(waterSection, "Wave Size", "WaveSize", 0, 1, 2)
	wSlider(waterSection, "Wave Speed", "WaveSpeed", 0, 100, 1)

	wToggle(cloudsSection, "Clouds", "CloudsEnabled")
	wColor(cloudsSection, "Cloud Color", "CloudColor")
	wSlider(cloudsSection, "Cover", "CloudCover", 0, 1, 2)
	wSlider(cloudsSection, "Density", "CloudDensity", 0, 1, 2)
	wToggle(windSection, "Wind", "WindEnabled")
	wSlider(windSection, "Wind Speed", "WindSpeed", 0, 100, 1)
	wSlider(windSection, "Wind Direction", "WindDirection", 0, 360, 0)

	local weatherSection = worldTab:Section({ Name = "Weather", Icon = "cloud-rain", Side = 1 })
	local weatherColorSection = worldTab:Section({ Name = "Weather Colors", Icon = "palette", Side = 2 })
	local WEATHER_TYPES = { "Rain", "Heavy Rain", "Rain Stylized", "Snow", "Snow Stylized", "Blizzard", "Ash", "Cherry Blossom", "Fog", "Mist" }

	local function wthToggle(section, name, key)
		return section:Toggle({ Name = name, Default = State[key], Callback = function(value) State[key] = value; weatherRefresh() end })
	end
	local function wthSlider(section, name, key, min, max, decimals, suffix)
		return section:Slider({ Name = name, Min = min, Max = max, Default = State[key], Decimals = decimals or 0, Suffix = suffix, Callback = function(value) State[key] = value; weatherRefresh() end })
	end
	local function wthColor(section, name, key)
		return section:Colorpicker({ Name = name, Default = State[key], Callback = function(value) State[key] = value; weatherRefresh() end })
	end
	wthToggle(weatherSection, "Weather", "WeatherEnabled")
	weatherSection:Dropdown({ Name = "Type", Options = WEATHER_TYPES, Default = "Snow", Callback = function(value) State.WeatherType = value; weatherRefresh() end })
	wthSlider(weatherSection, "Density", "WeatherDensity", 10, 200, 0, "%")
	wthSlider(weatherSection, "Size", "WeatherSize", 20, 400, 0, "%")
	wthSlider(weatherSection, "Speed", "WeatherSpeed", 10, 400, 0, "%")
	wthSlider(weatherSection, "Lifetime", "WeatherLifetime", 25, 300, 0, "%")
	wthSlider(weatherSection, "Opacity", "WeatherOpacity", 10, 100, 0, "%")
	wthSlider(weatherSection, "Time Scale", "WeatherTimeScale", 0.05, 1, 2)
	wthSlider(weatherSection, "Intensity", "WeatherIntensity", 0.25, 2, 2)
	wthSlider(weatherSection, "Radius", "WeatherRadius", 20, 120, 0)
	wthSlider(weatherSection, "Height", "WeatherHeight", 8, 60, 0)
	wthColor(weatherColorSection, "Start Color", "WeatherStartColor")
	wthColor(weatherColorSection, "Mid Color", "WeatherMidColor")
	wthColor(weatherColorSection, "End Color", "WeatherEndColor")

	-----------------------------------------------------------------------------------------------
	-- Spoofer
	-----------------------------------------------------------------------------------------------
	window:Category("Spoofer", "user")
	local spoofTab = window:Tab({ Name = "Spoofers", Icon = "user" })
	local usernameSection = spoofTab:Section({ Name = "Username Spoofer", Icon = "user", Side = 1 })
	local displaySection = spoofTab:Section({ Name = "Display Name Spoofer", Icon = "type", Side = 1 })
	local avatarSection = spoofTab:Section({ Name = "Avatar Spoofer", Icon = "shirt", Side = 2 })

	usernameSection:Toggle({
		Name = "Enabled",
		Default = State.usernameSpooferEnabled,
		Callback = function(value)
			State.usernameSpooferEnabled = value
			Aurorat.refreshNameSpoofers()
		end,
	})
	usernameSection:Textbox({
		Name = "Username",
		Placeholder = "Spoofed username",
		Default = State.usernameSpooferName,
		Callback = function(value)
			State.usernameSpooferName = tostring(value or "")
			Aurorat.refreshNameSpoofers()
		end,
	})

	displaySection:Toggle({
		Name = "Enabled",
		Default = State.displayNameSpooferEnabled,
		Callback = function(value)
			State.displayNameSpooferEnabled = value
			Aurorat.refreshNameSpoofers()
		end,
	})
	displaySection:Textbox({
		Name = "Display Name",
		Placeholder = "Spoofed display name",
		Default = State.displayNameSpooferName,
		Callback = function(value)
			State.displayNameSpooferName = tostring(value or "")
			Aurorat.refreshNameSpoofers()
		end,
	})

	avatarSection:Toggle({
		Name = "Enabled",
		Default = State.avatarSpooferEnabled,
		Callback = function(value)
			State.avatarSpooferEnabled = value
			if value then
				Aurorat.applyAvatar()
			else
				Aurorat.restoreAvatar()
			end
		end,
	})
	avatarSection:Textbox({
		Name = "Roblox User ID",
		Placeholder = "e.g. 141141856",
		Default = State.avatarSpooferUserId,
		Callback = function(value)
			State.avatarSpooferUserId = tostring(value or "")
			if State.avatarSpooferEnabled then Aurorat.applyAvatar() end
		end,
	})
	avatarSection:Label({ Name = "Clones a Roblox user's avatar locally. Toggle off to restore your original avatar." })

	-----------------------------------------------------------------------------------------------
	-- Settings
	-----------------------------------------------------------------------------------------------
	window:Category("Settings", "settings")
	local settingsTab = window:Tab({ Name = "Settings", Icon = "settings" })
	window:BuildSettings(settingsTab)
	local unloadSection = settingsTab:Section({ Name = "Script", Icon = "power", Side = 2 })
	unloadSection:Button({ Name = "Unload Script", Callback = function() Aurorat.destroy() end })

	-----------------------------------------------------------------------------------------------
	-- FOV circle + ragebot status HUD
	-----------------------------------------------------------------------------------------------
	local function makeHudGui(name, order)
		local gui = Instance.new("ScreenGui")
		gui.Name = name
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = order
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		local parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not parent then
			local ok, core = pcall(function() return game:GetService("CoreGui") end)
			if ok then parent = core end
		end
		if not parent and type(gethui) == "function" then
			local ok, result = pcall(gethui)
			if ok and result then parent = result end
		end
		gui.Parent = parent
		return gui
	end

	local hudGui = makeHudGui("AuroratGunfightHUD", 30)
	local fovFill = Instance.new("Frame")
	fovFill.Name = "FOVFill"
	fovFill.BackgroundColor3 = Color3.new(1, 1, 1)
	fovFill.BackgroundTransparency = 0.85
	fovFill.BorderSizePixel = 0
	fovFill.Visible = false
	fovFill.ZIndex = 1
	fovFill.Parent = hudGui
	local fovFillCorner = Instance.new("UICorner")
	fovFillCorner.CornerRadius = UDim.new(1, 0)
	fovFillCorner.Parent = fovFill
	local fovGradient = Instance.new("UIGradient")
	fovGradient.Parent = fovFill

	local function makeFovOutline(name, z)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Visible = false
		frame.ZIndex = z
		frame.Parent = hudGui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Thickness = 2
		stroke.Color = Color3.new(0, 0, 0)
		stroke.Parent = frame
		return frame, stroke
	end
	local fovInside, fovInsideStroke = makeFovOutline("FOVOutlineInside", 2)
	local fovOutside, fovOutsideStroke = makeFovOutline("FOVOutlineOutside", 2)

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "RagebotStatus"
	statusLabel.Size = UDim2.fromOffset(600, 40)
	statusLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	statusLabel.Position = UDim2.fromScale(0.5, 0.5)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Font = Enum.Font.SciFi
	statusLabel.TextSize = 18
	statusLabel.TextColor3 = Color3.new(1, 1, 1)
	statusLabel.TextStrokeTransparency = 0
	statusLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	statusLabel.Text = "Ragebot: Idle"
	statusLabel.Visible = false
	statusLabel.Parent = hudGui

	local spinAngle = 0

	local function updateHud(delta)
		if State.ragebotEnabled then
			if exploitControls.noSpread and not exploitControls.noSpread.Value then
				State.noSpread = true
				exploitControls.noSpread:Set(true, true)
			end
			if exploitControls.magicBullet and not exploitControls.magicBullet.Value then
				State.magicBullet = true
				exploitControls.magicBullet:Set(true, true)
			end
			if exploitControls.noRecoil and not exploitControls.noRecoil.Value then
				State.noRecoil = true
				exploitControls.noRecoil:Set(true, true)
			end
		end
		local camera = workspace.CurrentCamera
		local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
		local center = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
		local radius = tonumber(State.silentFov) or 0
		local enabled = State.silentEnabled and radius > 0

		local showFill = enabled and State.silentFovFill
		fovFill.Visible = showFill
		if showFill then
			fovFill.Position = UDim2.fromOffset(center.X - radius, center.Y - radius)
			fovFill.Size = UDim2.fromOffset(radius * 2, radius * 2)
			fovFill.BackgroundTransparency = math.clamp(tonumber(State.silentFovFillTransparency) or 0.85, 0, 1)
			if State.silentFovGradient then
				fovFill.BackgroundColor3 = Color3.new(1, 1, 1)
				fovGradient.Enabled = true
				fovGradient.Color = ColorSequence.new(State.silentFovGradientStart, State.silentFovGradientEnd)
				if State.silentFovSpin then
					local direction = State.silentFovSpinDirection == "CounterClockwise" and -1 or 1
					spinAngle = (spinAngle + delta * (tonumber(State.silentFovSpinSpeed) or 90) * direction) % 360
					fovGradient.Rotation = spinAngle
				end
			else
				fovFill.BackgroundColor3 = State.silentFovColor
				fovGradient.Enabled = false
			end
		else
			fovGradient.Enabled = false
		end

		local showOutline = enabled and State.silentFovOutline
		local outlineType = State.silentFovOutlineType or "Outside"
		local width = math.clamp(tonumber(State.silentFovOutlineWidth) or 2, 1, 8)
		local showInside = showOutline and (outlineType == "Inside" or outlineType == "Both")
		local showOutside = showOutline and (outlineType == "Outside" or outlineType == "Both")
		fovInside.Visible = showInside
		fovOutside.Visible = showOutside
		if showInside then
			local innerRadius = math.max(1, radius - width * 0.5)
			fovInside.Position = UDim2.fromOffset(center.X - innerRadius, center.Y - innerRadius)
			fovInside.Size = UDim2.fromOffset(innerRadius * 2, innerRadius * 2)
			fovInsideStroke.Thickness = width
			fovInsideStroke.Color = State.silentFovOutlineColor
		end
		if showOutside then
			local outerRadius = radius + width * 0.5
			fovOutside.Position = UDim2.fromOffset(center.X - outerRadius, center.Y - outerRadius)
			fovOutside.Size = UDim2.fromOffset(outerRadius * 2, outerRadius * 2)
			fovOutsideStroke.Thickness = width
			fovOutsideStroke.Color = State.silentFovOutlineColor
		end

		local showStatus = State.ragebotEnabled and State.rageStatusEnabled
		statusLabel.Visible = showStatus
		if showStatus then
			local fontName = State.rageStatusFont
			if type(fontName) == "string" then
				local ok, resolved = pcall(function() return Enum.Font[fontName] end)
				if ok and resolved then statusLabel.Font = resolved end
			end
			local entity = R.rageEntity
			if entity and isAlive(entity) then
				statusLabel.Text = "Ragebot: targeting " .. tostring(entity.DisplayName or entity.Name)
			else
				statusLabel.Text = "Ragebot: idle"
			end
		end
	end

	onCleanup(function()
		pcall(function() hudGui:Destroy() end)
	end)
	connect(RunService.RenderStepped, function(delta)
		if Aurorat.running then pcall(updateHud, delta) end
	end)
end

local function onInitializeError(errorMessage)
	warn("Aurorat GUNFIGHT failed to initialize.")
	warn(errorMessage)
	warn(debug.traceback())
end

xpcall(buildInterface, onInitializeError)

if typeof(getgenv) == "function" then
	getgenv().AuroratGunfight = Aurorat
end

return Aurorat
