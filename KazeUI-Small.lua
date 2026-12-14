local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")

local LP = Players.LocalPlayer

local function Rnd(len)
	local s = ""
	for _ = 1, (len or 10) do
		s = s .. string.char(math.random(97, 122))
	end
	return s
end

local function ToAssetId(id)
	if id == nil then return "" end
	if typeof(id) == "number" then
		return id > 0 and ("rbxassetid://" .. tostring(id)) or ""
	end
	local s = tostring(id):gsub("^%s+", ""):gsub("%s+$", "")
	if s == "" or s == "0" then return "" end
	if s:match("^%d+$") then
		return "rbxassetid://" .. s
	end
	return s
end

local parent
do
	local ok, res = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
	parent = (ok and res) or LP:WaitForChild("PlayerGui", 15)
end

local guiName = Rnd()
local old = parent:FindFirstChild(guiName)
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = guiName
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 50
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = parent

local T_FAST = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local KazeSmall = {}
KazeSmall.__index = KazeSmall
KazeSmall.Accent = Color3.fromRGB(59, 130, 246)
KazeSmall.Flags = {}

local function RegFlag(flag, getter, setter)
	if flag then
		KazeSmall.Flags[flag] = {Get = getter, Set = setter}
	end
end

local function MakeDrag(handle, target)
	local dragging, dragStart, startPos, moveConn, endConn = false
	handle.Active = true
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			if moveConn then moveConn:Disconnect() end
			if endConn then endConn:Disconnect() end
			moveConn = UIS.InputChanged:Connect(function(ch)
				if dragging and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
					local d = ch.Position - dragStart
					target.Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + d.X,
						startPos.Y.Scale,
						startPos.Y.Offset + d.Y
					)
				end
			end)
			endConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if moveConn then moveConn:Disconnect(); moveConn = nil end
					if endConn then endConn:Disconnect(); endConn = nil end
				end
			end)
		end
	end)
end

function KazeSmall:CreateWindow(cfg)
	cfg = cfg or {}
	local titleStr = tostring(cfg.Title or "KAZE•UI")
	local verStr = tostring(cfg.Version or "v3.6.9")
	local accent = typeof(cfg.Glow) == "Color3" and cfg.Glow or self.Accent
	self.Accent = accent

	local winSize = cfg.Size or UDim2.fromOffset(330, 320)
	local openCfg = type(cfg.OpenButton) == "table" and cfg.OpenButton or {}
	local openButtonHidable = (openCfg.Hidable ~= nil) and (openCfg.Hidable and true or false) or false
	local openBtnSize = openCfg.Size or UDim2.fromOffset(44, 44)
	local openBtnShape = tostring(openCfg.Shape or "Circle"):lower()
	local openBtnText = openCfg.Text or string.upper(string.sub(titleStr, 1, 1))
	local openBtnIcon = ToAssetId(openCfg.Icon)
	local openBtnFill = (openCfg.FullBleed ~= false)

	local accentCallbacks = {}
	local function setAccent(col)
		if typeof(col) ~= "Color3" then return end
		self.Accent = col
		for _, fn in ipairs(accentCallbacks) do
			pcall(fn, col)
		end
	end

	local outer = Instance.new("Frame")
	outer.Name = "KazeSmallFrame"
	outer.AnchorPoint = Vector2.new(0.5, 0.5)
	outer.Position = UDim2.fromScale(0.72, 0.52)
	outer.Size = winSize
	outer.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	outer.BorderSizePixel = 0
	outer.ClipsDescendants = true
	outer.Parent = ScreenGui
	Instance.new("UICorner", outer).CornerRadius = UDim.new(0, 18)

	local stroke = Instance.new("UIStroke", outer)
	stroke.Thickness = 2
	stroke.Color = Color3.new(1, 1, 1)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local grad = Instance.new("UIGradient", stroke)
	grad.Rotation = 35
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 212, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(88, 101, 242)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(168, 85, 247)),
	})

	local openBtn = Instance.new("TextButton")
	openBtn.Name = "OpenButton"
	openBtn.Size = openBtnSize
	openBtn.Position = openCfg.Position or UDim2.fromOffset(24, 85)
	openBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	openBtn.BorderSizePixel = 0
	openBtn.Text = ""
	openBtn.AutoButtonColor = false
	openBtn.ClipsDescendants = true
	openBtn.ZIndex = 999
	openBtn.Visible = not openButtonHidable
	openBtn.Parent = ScreenGui

	local openCorner = Instance.new("UICorner", openBtn)
	if openBtnShape == "square" then
		openCorner.CornerRadius = UDim.new(0, 10)
	else
		openCorner.CornerRadius = UDim.new(1, 0)
	end

	local openStroke = Instance.new("UIStroke", openBtn)
	openStroke.Thickness = 1.5
	openStroke.Color = self.Accent
	openStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	table.insert(accentCallbacks, function(c)
		if typeof(c) == "Color3" then
			openStroke.Color = c
		end
	end)

	local img = Instance.new("ImageLabel")
	img.Name = "OpenIcon"
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.fromScale(0.5, 0.5)
	img.Size = openBtnFill and UDim2.fromScale(1, 1) or UDim2.new(0.68, 0, 0.68, 0)
	img.BackgroundTransparency = 1
	img.Image = openBtnIcon
	img.ScaleType = openBtnFill and Enum.ScaleType.Crop or Enum.ScaleType.Fit
	img.ImageColor3 = Color3.new(1, 1, 1)
	img.Visible = (openBtnIcon ~= "")
	img.Parent = openBtn
	Instance.new("UICorner", img).CornerRadius = openCorner.CornerRadius

	local lbl = Instance.new("TextLabel")
	lbl.Name = "OpenLabel"
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 14
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Text = tostring(openBtnText)
	lbl.Visible = (openBtnIcon == "")
	lbl.Parent = openBtn

	local function applyIconAsset(assetStr)
		assetStr = ToAssetId(assetStr)
		openBtnIcon = assetStr
		if assetStr ~= "" then
			img.Image = assetStr
			img.Visible = true
			lbl.Visible = false
			pcall(function()
				ContentProvider:PreloadAsync({img})
			end)
		else
			img.Image = ""
			img.Visible = false
			lbl.Visible = true
		end
	end

	if openBtnIcon ~= "" then
		applyIconAsset(openBtnIcon)
	end

	local function setWindowVisible(vis)
		vis = vis and true or false
		outer.Visible = vis
		if openButtonHidable then
			openBtn.Visible = not vis
			if not vis then
				openBtn.Size = UDim2.fromOffset(0, 0)
				TweenService:Create(openBtn, T_SPRING, {Size = openBtnSize}):Play()
			end
		else
			openBtn.Visible = true
		end
	end

	do
		local dragInput, dragStart, startPos, dragMoved = nil, nil, nil, false
		local moveConn, endConn
		openBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
				dragStart = input.Position
				startPos = openBtn.Position
				dragMoved = false
				if moveConn then moveConn:Disconnect() end
				if endConn then endConn:Disconnect() end
				moveConn = UIS.InputChanged:Connect(function(ch)
					if dragInput and ch == dragInput and dragStart then
						local delta = ch.Position - dragStart
						if dragMoved or delta.Magnitude > 8 then
							dragMoved = true
							openBtn.Position = UDim2.new(
								startPos.X.Scale,
								startPos.X.Offset + delta.X,
								startPos.Y.Scale,
								startPos.Y.Offset + delta.Y
							)
						end
					end
				end)
				endConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End and dragInput == input then
						if not dragMoved then
							if not outer.Visible then
								setWindowVisible(true)
							elseif not openButtonHidable then
								setWindowVisible(false)
							end
						end
						dragInput = nil
						dragStart = nil
						startPos = nil
						dragMoved = false
						if moveConn then moveConn:Disconnect(); moveConn = nil end
						if endConn then endConn:Disconnect(); endConn = nil end
					end
				end)
			end
		end)
	end

	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, 0, 0, 44)
	topBar.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	topBar.BorderSizePixel = 0
	topBar.Parent = outer
	Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 18)
	MakeDrag(topBar, outer)

	local brand = Instance.new("TextLabel")
	brand.Size = UDim2.new(0, 96, 1, 0)
	brand.Position = UDim2.fromOffset(16, 0)
	brand.BackgroundTransparency = 1
	brand.Font = Enum.Font.GothamBlack
	brand.TextSize = 18
	brand.TextXAlignment = Enum.TextXAlignment.Left
	brand.TextColor3 = Color3.new(1, 1, 1)
	brand.Text = string.upper(titleStr)
	brand.Parent = topBar

	local ver = Instance.new("TextLabel")
	ver.Size = UDim2.new(0, 72, 1, 0)
	ver.Position = UDim2.fromOffset(112, 0)
	ver.BackgroundTransparency = 1
	ver.Font = Enum.Font.GothamMedium
	ver.TextSize = 12
	ver.TextXAlignment = Enum.TextXAlignment.Left
	ver.TextColor3 = Color3.fromRGB(145, 148, 165)
	ver.Text = verStr
	ver.Parent = topBar

	local function dotBtn(offsetX, col)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(12, 12)
		b.Position = UDim2.new(1, offsetX, 0.5, -6)
		b.BackgroundColor3 = col
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = false
		b.Parent = topBar
		Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
		return b
	end

	local bGreen = dotBtn(-66, Color3.fromRGB(34, 197, 94))
	local bYellow = dotBtn(-44, Color3.fromRGB(234, 179, 8))
	local bRed = dotBtn(-22, Color3.fromRGB(239, 68, 68))

	local scroller = Instance.new("ScrollingFrame")
	scroller.Name = "List"
	scroller.Size = UDim2.new(1, 0, 1, -44)
	scroller.Position = UDim2.fromOffset(0, 44)
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.ScrollBarThickness = 3
	scroller.ScrollBarImageColor3 = Color3.fromRGB(60, 60, 72)
	scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroller.Parent = outer

	local pad = Instance.new("UIPadding", scroller)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = UDim.new(0, 14)

	local listLayout = Instance.new("UIListLayout", scroller)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 8)
	listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local minimized = false
	local normalSize = winSize
	bYellow.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			normalSize = outer.Size
			TweenService:Create(outer, T_SPRING, {Size = UDim2.new(normalSize.X.Scale, normalSize.X.Offset, 0, 44)}):Play()
		else
			TweenService:Create(outer, T_SPRING, {Size = normalSize}):Play()
		end
	end)

	local maxToggle = false
	bGreen.MouseButton1Click:Connect(function()
		if minimized then return end
		maxToggle = not maxToggle
		if maxToggle then
			normalSize = outer.Size
			TweenService:Create(outer, T_FAST, {Size = UDim2.fromOffset(390, 360)}):Play()
		else
			TweenService:Create(outer, T_FAST, {Size = normalSize}):Play()
		end
	end)

	bRed.MouseButton1Click:Connect(function()
		ScreenGui:Destroy()
	end)

	local function makeRow(h)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, h)
		f.BackgroundColor3 = Color3.fromRGB(22, 22, 27)
		f.BorderSizePixel = 0
		f.Parent = scroller
		Instance.new("UICorner", f).CornerRadius = UDim.new(0, 14)
		local st = Instance.new("UIStroke", f)
		st.Thickness = 1
		st.Color = Color3.fromRGB(38, 38, 46)
		return f, st
	end

	local winApi = {
		ScreenGui = ScreenGui,
		Frame = outer,
		OpenButton = openBtn,
		ToggleVisible = function()
			setWindowVisible(not outer.Visible)
		end,
		SetVisible = function(_, vis)
			setWindowVisible(vis)
		end,
		SetIcon = function(_, newIcon)
			applyIconAsset(newIcon)
		end,
		Destroy = function()
			ScreenGui:Destroy()
		end
	}

	function winApi:Section(text)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -2, 0, 20)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Color3.fromRGB(130, 134, 152)
		lbl.Text = string.upper(tostring(text or "SECTION"))
		lbl.Parent = scroller
		return {
			SetText = function(_, t) lbl.Text = string.upper(tostring(t or "")) end,
			Destroy = function() lbl:Destroy() end
		}
	end

	function winApi:Button(cfg)
		cfg = cfg or {}
		local cb = cfg.Callback
		local row = makeRow(44)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromScale(1, 1)
		btn.BackgroundTransparency = 1
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.Text = tostring(cfg.Title or "Button")
		btn.AutoButtonColor = false
		btn.Parent = row
		btn.MouseButton1Click:Connect(function()
			TweenService:Create(row, T_FAST, {BackgroundColor3 = Color3.fromRGB(32, 32, 40)}):Play()
			task.delay(0.1, function()
				if row.Parent then
					TweenService:Create(row, T_FAST, {BackgroundColor3 = Color3.fromRGB(22, 22, 27)}):Play()
				end
			end)
			if typeof(cb) == "function" then task.spawn(cb) end
		end)
		return {
			SetText = function(_, t) btn.Text = tostring(t) end,
			Destroy = function() row:Destroy() end
		}
	end

	function winApi:Toggle(cfg)
		cfg = cfg or {}
		local state = cfg.Default == true
		local cb = cfg.Callback
		local row = makeRow(44)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -72, 1, 0)
		lbl.Position = UDim2.fromOffset(14, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.Text = tostring(cfg.Title or "Toggle")
		lbl.Parent = row

		local pill = Instance.new("Frame")
		pill.AnchorPoint = Vector2.new(1, 0.5)
		pill.Position = UDim2.new(1, -14, 0.5, 0)
		pill.Size = UDim2.fromOffset(42, 22)
		pill.BorderSizePixel = 0
		pill.Parent = row
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.AnchorPoint = Vector2.new(0, 0.5)
		knob.Size = UDim2.fromOffset(18, 18)
		knob.BackgroundColor3 = Color3.new(1, 1, 1)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local function applyState(v, instant)
			state = v and true or false
			local pos = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			local col = state and self.Accent or Color3.fromRGB(82, 85, 102)
			if instant then
				knob.Position = pos
				pill.BackgroundColor3 = col
			else
				TweenService:Create(knob, T_SPRING, {Position = pos}):Play()
				TweenService:Create(pill, T_FAST, {BackgroundColor3 = col}):Play()
			end
		end

		applyState(state, true)
		table.insert(accentCallbacks, function(c)
			local safeCol = typeof(c) == "Color3" and c or self.Accent
			if state and typeof(safeCol) == "Color3" then
				pill.BackgroundColor3 = safeCol
			end
		end)

		local click = Instance.new("TextButton")
		click.Size = UDim2.fromScale(1, 1)
		click.BackgroundTransparency = 1
		click.Text = ""
		click.Parent = row
		click.MouseButton1Click:Connect(function()
			applyState(not state, false)
			if typeof(cb) == "function" then task.spawn(cb, state) end
		end)

		local api = {
			GetValue = function() return state end,
			SetValue = function(_, v)
				applyState(v, false)
				if typeof(cb) == "function" then task.spawn(cb, state) end
			end,
			Destroy = function() row:Destroy() end
		}
		RegFlag(cfg.Flag, api.GetValue, function(v) api:SetValue(v) end)
		return api
	end

	function winApi:Slider(cfg)
		cfg = cfg or {}
		local minV = tonumber(cfg.Min) or 0
		local maxV = tonumber(cfg.Max) or 100
		local step = tonumber(cfg.Increment) or 1
		if step <= 0 then step = 1 end
		local cb = cfg.Callback

		local function snap(v)
			v = math.clamp(tonumber(v) or minV, minV, maxV)
			v = minV + math.floor((v - minV) / step + 0.5) * step
			return math.clamp(v, minV, maxV)
		end

		local val = snap(cfg.Default ~= nil and cfg.Default or minV)
		local row = makeRow(44)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0, 92, 1, 0)
		lbl.Position = UDim2.fromOffset(14, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.Text = tostring(cfg.Title or "Slider")
		lbl.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(0, 34, 1, 0)
		valLbl.Position = UDim2.new(1, -46, 0, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextSize = 12
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.TextColor3 = typeof(self.Accent) == "Color3" and self.Accent or Color3.fromRGB(59, 130, 246)
		valLbl.Text = tostring(val)
		valLbl.Parent = row

		table.insert(accentCallbacks, function(c)
			if typeof(c) == "Color3" then
				valLbl.TextColor3 = c
			end
		end)

		local track = Instance.new("Frame")
		track.AnchorPoint = Vector2.new(0, 0.5)
		track.Position = UDim2.new(0, 110, 0.5, 0)
		track.Size = UDim2.new(1, -164, 0, 5)
		track.BackgroundColor3 = Color3.fromRGB(45, 46, 56)
		track.BorderSizePixel = 0
		track.Parent = row
		Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = typeof(self.Accent) == "Color3" and self.Accent or Color3.fromRGB(59, 130, 246)
		fill.BorderSizePixel = 0
		fill.Parent = track
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

		table.insert(accentCallbacks, function(c)
			if typeof(c) == "Color3" then
				fill.BackgroundColor3 = c
			end
		end)

		local knob = Instance.new("Frame")
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(0, 0, 0.5, 0)
		knob.Size = UDim2.fromOffset(13, 13)
		knob.BackgroundColor3 = Color3.new(1, 1, 1)
		knob.BorderSizePixel = 0
		knob.Parent = track
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local function setVal(v, fire)
			val = snap(v)
			valLbl.Text = tostring(val)
			local pct = (maxV > minV) and ((val - minV) / (maxV - minV)) or 0
			fill.Size = UDim2.new(pct, 0, 1, 0)
			knob.Position = UDim2.new(pct, 0, 0.5, 0)
			if fire and typeof(cb) == "function" then task.spawn(cb, val) end
		end

		setVal(val, false)

		local hit = Instance.new("TextButton")
		hit.Size = UDim2.new(1, 0, 1, 16)
		hit.Position = UDim2.new(0, 0, 0, -8)
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.Parent = track

		local dragging, moveConn, endConn = false
		local function updateFromX(px)
			local w = track.AbsoluteSize.X
			if w <= 0 then return end
			local pct = math.clamp((px - track.AbsolutePosition.X) / w, 0, 1)
			setVal(minV + (maxV - minV) * pct, true)
		end

		hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				updateFromX(input.Position.X)
				if moveConn then moveConn:Disconnect() end
				if endConn then endConn:Disconnect() end
				moveConn = UIS.InputChanged:Connect(function(ch)
					if dragging and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
						updateFromX(ch.Position.X)
					end
				end)
				endConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						if moveConn then moveConn:Disconnect(); moveConn = nil end
						if endConn then endConn:Disconnect(); endConn = nil end
					end
				end)
			end
		end)

		local api = {
			GetValue = function() return val end,
			SetValue = function(_, v) setVal(v, true) end,
			Destroy = function() row:Destroy() end
		}
		RegFlag(cfg.Flag, api.GetValue, function(v) api:SetValue(v) end)
		return api
	end

	function winApi:Dropdown(cfg)
		cfg = cfg or {}
		local opts = type(cfg.Options) == "table" and cfg.Options or {}
		local selected = tostring(cfg.Default or opts[1] or "")
		local cb = cfg.Callback
		local open = false

		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(1, 0, 0, 0)
		wrap.AutomaticSize = Enum.AutomaticSize.Y
		wrap.BackgroundTransparency = 1
		wrap.Parent = scroller

		local lay = Instance.new("UIListLayout", wrap)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 4)

		local header = Instance.new("Frame")
		header.Size = UDim2.new(1, 0, 0, 44)
		header.BackgroundColor3 = Color3.fromRGB(22, 22, 27)
		header.BorderSizePixel = 0
		header.LayoutOrder = 1
		header.Parent = wrap
		Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)
		local hStroke = Instance.new("UIStroke", header)
		hStroke.Thickness = 1
		hStroke.Color = Color3.fromRGB(38, 38, 46)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.45, -14, 1, 0)
		lbl.Position = UDim2.fromOffset(14, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.Text = tostring(cfg.Title or "Dropdown")
		lbl.Parent = header

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(0.55, -34, 1, 0)
		valLbl.Position = UDim2.new(0.45, 0, 0, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.Font = Enum.Font.GothamMedium
		valLbl.TextSize = 12
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.TextColor3 = Color3.fromRGB(155, 158, 175)
		valLbl.Text = selected
		valLbl.Parent = header

		local chev = Instance.new("TextLabel")
		chev.Size = UDim2.fromOffset(18, 18)
		chev.AnchorPoint = Vector2.new(1, 0.5)
		chev.Position = UDim2.new(1, -12, 0.5, 0)
		chev.BackgroundTransparency = 1
		chev.Font = Enum.Font.GothamBold
		chev.TextSize = 12
		chev.TextColor3 = Color3.fromRGB(155, 158, 175)
		chev.Text = "v"
		chev.Parent = header

		local menu = Instance.new("Frame")
		menu.Size = UDim2.new(1, 0, 0, 0)
		menu.AutomaticSize = Enum.AutomaticSize.Y
		menu.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
		menu.BorderSizePixel = 0
		menu.Visible = false
		menu.LayoutOrder = 2
		menu.Parent = wrap
		Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 12)
		local mPad = Instance.new("UIPadding", menu)
		mPad.PaddingTop = UDim.new(0, 4)
		mPad.PaddingBottom = UDim.new(0, 4)
		mPad.PaddingLeft = UDim.new(0, 6)
		mPad.PaddingRight = UDim.new(0, 6)
		local mLay = Instance.new("UIListLayout", menu)
		mLay.SortOrder = Enum.SortOrder.LayoutOrder
		mLay.Padding = UDim.new(0, 3)

		local function rebuild()
			for _, c in ipairs(menu:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			for i, o in ipairs(opts) do
				local s = tostring(o)
				local item = Instance.new("TextButton")
				item.Size = UDim2.new(1, 0, 0, 30)
				item.BackgroundColor3 = (s == selected) and Color3.fromRGB(36, 36, 46) or Color3.fromRGB(26, 26, 33)
				item.BorderSizePixel = 0
				item.Font = Enum.Font.GothamMedium
				item.TextSize = 12
				item.TextXAlignment = Enum.TextXAlignment.Left
				item.TextColor3 = (s == selected) and Color3.new(1, 1, 1) or Color3.fromRGB(175, 178, 195)
				item.Text = "   " .. s
				item.LayoutOrder = i
				item.AutoButtonColor = false
				item.Parent = menu
				Instance.new("UICorner", item).CornerRadius = UDim.new(0, 8)
				item.MouseButton1Click:Connect(function()
					selected = s
					valLbl.Text = selected
					open = false
					menu.Visible = false
					chev.Text = "v"
					if typeof(cb) == "function" then task.spawn(cb, selected) end
				end)
			end
		end

		rebuild()

		local click = Instance.new("TextButton")
		click.Size = UDim2.fromScale(1, 1)
		click.BackgroundTransparency = 1
		click.Text = ""
		click.Parent = header
		click.MouseButton1Click:Connect(function()
			open = not open
			if open then rebuild() end
			menu.Visible = open
			chev.Text = open and "^" or "v"
		end)

		local api = {
			GetValue = function() return selected end,
			SetValue = function(_, v)
				selected = tostring(v)
				valLbl.Text = selected
				if typeof(cb) == "function" then task.spawn(cb, selected) end
			end,
			Refresh = function(_, newOpts)
				opts = type(newOpts) == "table" and newOpts or {}
				rebuild()
			end,
			Destroy = function() wrap:Destroy() end
		}
		RegFlag(cfg.Flag, api.GetValue, function(v) api:SetValue(v) end)
		return api
	end

	function winApi:Keybind(cfg)
		cfg = cfg or {}
		local key = cfg.Default or Enum.KeyCode.Unknown
		local cb = cfg.Callback
		local toggleUi = cfg.ToggleUI == true
		local binding = false

		local row = makeRow(44)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -96, 1, 0)
		lbl.Position = UDim2.fromOffset(14, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.Text = tostring(cfg.Title or "Keybind")
		lbl.Parent = row

		local box = Instance.new("TextButton")
		box.AnchorPoint = Vector2.new(1, 0.5)
		box.Position = UDim2.new(1, -14, 0.5, 0)
		box.Size = UDim2.fromOffset(66, 24)
		box.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
		box.BorderSizePixel = 0
		box.Font = Enum.Font.GothamBold
		box.TextSize = 11
		box.TextColor3 = Color3.new(1, 1, 1)
		box.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
		box.AutoButtonColor = false
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
		local bStroke = Instance.new("UIStroke", box)
		bStroke.Thickness = 1
		bStroke.Color = Color3.fromRGB(48, 48, 60)

		box.MouseButton1Click:Connect(function()
			if binding then return end
			binding = true
			box.Text = "..."
			local conn
			conn = UIS.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Keyboard then
					if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
						key = Enum.KeyCode.Unknown
					elseif input.KeyCode ~= Enum.KeyCode.Escape then
						key = input.KeyCode
					end
					box.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
					conn:Disconnect()
					task.delay(0.1, function() binding = false end)
				end
			end)
		end)

		local bindConn = UIS.InputBegan:Connect(function(input, gp)
			if not gp and not binding and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
				if toggleUi then winApi.ToggleVisible() end
				if typeof(cb) == "function" then task.spawn(cb, key) end
			end
		end)

		local api = {
			GetValue = function() return key end,
			SetValue = function(_, k)
				if type(k) == "string" then
					local ok, kc = pcall(function() return Enum.KeyCode[k] end)
					k = ok and kc or Enum.KeyCode.Unknown
				end
				key = typeof(k) == "EnumItem" and k or Enum.KeyCode.Unknown
				box.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
			end,
			Destroy = function()
				if bindConn then bindConn:Disconnect() end
				row:Destroy()
			end
		}
		RegFlag(cfg.Flag, function() return key.Name end, function(v) api:SetValue(v) end)
		return api
	end

	function winApi:ColorPicker(cfg)
		cfg = cfg or {}
		local col = typeof(cfg.Default) == "Color3" and cfg.Default or self.Accent
		local h, s, v = Color3.toHSV(col)
		local cb = cfg.Callback
		local open = false

		local wrap = Instance.new("Frame")
		wrap.Size = UDim2.new(1, 0, 0, 0)
		wrap.AutomaticSize = Enum.AutomaticSize.Y
		wrap.BackgroundTransparency = 1
		wrap.Parent = scroller

		local lay = Instance.new("UIListLayout", wrap)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 4)

		local header = Instance.new("Frame")
		header.Size = UDim2.new(1, 0, 0, 44)
		header.BackgroundColor3 = Color3.fromRGB(22, 22, 27)
		header.BorderSizePixel = 0
		header.LayoutOrder = 1
		header.Parent = wrap
		Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)
		local hStroke = Instance.new("UIStroke", header)
		hStroke.Thickness = 1
		hStroke.Color = Color3.fromRGB(38, 38, 46)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -60, 1, 0)
		lbl.Position = UDim2.fromOffset(14, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.Text = tostring(cfg.Title or "Accent")
		lbl.Parent = header

		local swatch = Instance.new("TextButton")
		swatch.AnchorPoint = Vector2.new(1, 0.5)
		swatch.Position = UDim2.new(1, -14, 0.5, 0)
		swatch.Size = UDim2.fromOffset(22, 22)
		swatch.BackgroundColor3 = col
		swatch.BorderSizePixel = 0
		swatch.Text = ""
		swatch.AutoButtonColor = false
		swatch.Parent = header
		Instance.new("UICorner", swatch).CornerRadius = UDim.new(0, 6)

		local panel = Instance.new("Frame")
		panel.Size = UDim2.new(1, 0, 0, 114)
		panel.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
		panel.BorderSizePixel = 0
		panel.Visible = false
		panel.LayoutOrder = 2
		panel.Parent = wrap
		Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

		local sv = Instance.new("TextButton")
		sv.Size = UDim2.new(1, -16, 0, 74)
		sv.Position = UDim2.fromOffset(8, 8)
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		sv.BorderSizePixel = 0
		sv.Text = ""
		sv.AutoButtonColor = false
		sv.Parent = panel
		Instance.new("UICorner", sv).CornerRadius = UDim.new(0, 8)

		local wOv = Instance.new("Frame", sv)
		wOv.Size = UDim2.fromScale(1, 1)
		wOv.BackgroundColor3 = Color3.new(1, 1, 1)
		wOv.BorderSizePixel = 0
		local wGr = Instance.new("UIGradient", wOv)
		wGr.Transparency = NumberSequence.new(0, 1)
		Instance.new("UICorner", wOv).CornerRadius = UDim.new(0, 8)

		local bOv = Instance.new("Frame", sv)
		bOv.Size = UDim2.fromScale(1, 1)
		bOv.BackgroundColor3 = Color3.new(0, 0, 0)
		bOv.BorderSizePixel = 0
		local bGr = Instance.new("UIGradient", bOv)
		bGr.Rotation = 90
		bGr.Transparency = NumberSequence.new(1, 0)
		Instance.new("UICorner", bOv).CornerRadius = UDim.new(0, 8)

		local hue = Instance.new("TextButton")
		hue.Size = UDim2.new(1, -16, 0, 14)
		hue.Position = UDim2.fromOffset(8, 90)
		hue.BackgroundColor3 = Color3.new(1, 1, 1)
		hue.BorderSizePixel = 0
		hue.Text = ""
		hue.AutoButtonColor = false
		hue.Parent = panel
		Instance.new("UICorner", hue).CornerRadius = UDim.new(1, 0)
		local hGr = Instance.new("UIGradient", hue)
		hGr.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)),
		})

		local function syncColor(fire)
			col = Color3.fromHSV(h, s, v)
			swatch.BackgroundColor3 = col
			sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			setAccent(col)
			if fire and typeof(cb) == "function" then task.spawn(cb, col) end
		end

		local dragMode, moveConn, endConn = nil
		local function applyDrag(pos)
			if dragMode == "sv" then
				local w, ht = math.max(1, sv.AbsoluteSize.X), math.max(1, sv.AbsoluteSize.Y)
				s = math.clamp((pos.X - sv.AbsolutePosition.X) / w, 0, 1)
				v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / ht, 0, 1)
				syncColor(true)
			elseif dragMode == "hue" then
				local w = math.max(1, hue.AbsoluteSize.X)
				h = math.clamp((pos.X - hue.AbsolutePosition.X) / w, 0, 1)
				syncColor(true)
			end
		end

		local function startDrag(mode, input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragMode = mode
				applyDrag(input.Position)
				if moveConn then moveConn:Disconnect() end
				if endConn then endConn:Disconnect() end
				moveConn = UIS.InputChanged:Connect(function(ch)
					if dragMode and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
						applyDrag(ch.Position)
					end
				end)
				endConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragMode = nil
						if moveConn then moveConn:Disconnect(); moveConn = nil end
						if endConn then endConn:Disconnect(); endConn = nil end
					end
				end)
			end
		end

		sv.InputBegan:Connect(function(i) startDrag("sv", i) end)
		hue.InputBegan:Connect(function(i) startDrag("hue", i) end)

		swatch.MouseButton1Click:Connect(function()
			open = not open
			panel.Visible = open
		end)

		local api = {
			GetValue = function() return col end,
			SetValue = function(_, c)
				if typeof(c) == "Color3" then
					h, s, v = Color3.toHSV(c)
					syncColor(true)
				end
			end,
			Destroy = function() wrap:Destroy() end
		}
		RegFlag(cfg.Flag, function() return col:ToHex() end, function(hex)
			local ok, c = pcall(Color3.fromHex, tostring(hex))
			if ok and c then api:SetValue(c) end
		end)
		return api
	end

	return winApi
end

return KazeSmall
