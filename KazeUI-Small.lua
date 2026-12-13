local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer

local parent
do
	local ok, res = pcall(function()
		return (gethui and gethui()) or game:GetService("CoreGui")
	end)
	parent = (ok and res) or LP:WaitForChild("PlayerGui", 15)
end

for _, n in ipairs({ "KazeSmallMain", "KazeSmallOpen" }) do
	local old = parent:FindFirstChild(n)
	if old then old:Destroy() end
end

local function makeGui(name, order)
	local sg = Instance.new("ScreenGui")
	sg.Name = name
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.DisplayOrder = order
	sg.IgnoreGuiInset = true
	sg.Parent = parent
	return sg
end

local MainGui = makeGui("KazeSmallMain", 50)
local OpenGui = makeGui("KazeSmallOpen", 65)

local C = {
	Bg = Color3.fromRGB(12, 15, 24),
	Card = Color3.fromRGB(18, 22, 34),
	Line = Color3.fromRGB(36, 42, 60),
	Text = Color3.fromRGB(238, 242, 250),
	Muted = Color3.fromRGB(148, 158, 180),
	Accent = Color3.fromRGB(59, 130, 246),
	Off = Color3.fromRGB(52, 58, 76),
}

local T_FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function resolveIcon(id)
	if id == nil or id == "" then return "rbxassetid://101768155599700" end
	local s = tostring(id)
	if string.find(s, "rbxassetid://", 1, true) or string.find(s, "rbxthumb://", 1, true) then
		return s
	end
	local digits = string.gsub(s, "%D", "")
	return digits ~= "" and ("rbxassetid://" .. digits) or "rbxassetid://101768155599700"
end

local KazeSmall = {}
KazeSmall.__index = KazeSmall
KazeSmall.Flags = {}

function KazeSmall:GetFlag(flag)
	local entry = self.Flags[tostring(flag or "")]
	return entry and entry.Get and entry.Get() or nil
end

function KazeSmall:SetFlag(flag, val)
	local entry = self.Flags[tostring(flag or "")]
	if entry and entry.Set then return pcall(entry.Set, val) end
	return false
end

function KazeSmall:CreateWindow(cfg)
	cfg = cfg or {}
	local titleStr = tostring(cfg.Title or "KAZE•UI")
	local accent = typeof(cfg.Accent) == "Color3" and cfg.Accent or C.Accent
	local obCfg = type(cfg.OpenButton) == "table" and cfg.OpenButton or {}
	local HIDABLE = false

	local winW = tonumber(cfg.Width) or 340
	local winH = tonumber(cfg.Height) or 260
	local isOpen = cfg.DefaultOpen ~= false

	local win = Instance.new("Frame")
	win.Name = "SmallWindow"
	win.Size = UDim2.fromOffset(winW, winH)
	win.Position = cfg.Position or UDim2.new(0.5, -math.floor(winW / 2), 0.5, -math.floor(winH / 2))
	win.BackgroundColor3 = C.Bg
	win.BorderSizePixel = 0
	win.Visible = isOpen
	win.ClipsDescendants = true
	win.Parent = MainGui
	Instance.new("UICorner", win).CornerRadius = UDim.new(0, 12)

	local winStroke = Instance.new("UIStroke", win)
	winStroke.Thickness = 1.5
	winStroke.Color = accent

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 38)
	topBar.BackgroundColor3 = C.Card
	topBar.BorderSizePixel = 0
	topBar.Parent = win

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -44, 1, 0)
	titleLbl.Position = UDim2.fromOffset(12, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 14
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = C.Text
	titleLbl.Text = titleStr
	titleLbl.Parent = topBar

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(26, 26)
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.Position = UDim2.new(1, -8, 0.5, 0)
	closeBtn.BackgroundColor3 = C.Bg
	closeBtn.BorderSizePixel = 0
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 13
	closeBtn.TextColor3 = C.Muted
	closeBtn.Text = "×"
	closeBtn.Parent = topBar
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)

	local body = Instance.new("ScrollingFrame")
	body.Size = UDim2.new(1, -16, 1, -46)
	body.Position = UDim2.fromOffset(8, 42)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ScrollBarThickness = 2
	body.CanvasSize = UDim2.new(0, 0, 0, 0)
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.Parent = win

	local list = Instance.new("UIListLayout", body)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)

	local openBtn = Instance.new("TextButton")
	openBtn.Name = "OpenButton"
	openBtn.Size = UDim2.fromOffset(48, 48)
	openBtn.Position = obCfg.Position or UDim2.fromOffset(16, 80)
	openBtn.BackgroundColor3 = C.Card
	openBtn.BorderSizePixel = 0
	openBtn.Text = ""
	openBtn.AutoButtonColor = false
	openBtn.Visible = true
	openBtn.Active = true
	openBtn.ZIndex = 100
	openBtn.Parent = OpenGui

	local corner = Instance.new("UICorner", openBtn)
	if tostring(obCfg.Shape or "Circle"):lower() == "square" then
		corner.CornerRadius = UDim.new(0, 10)
	else
		corner.CornerRadius = UDim.new(1, 0)
	end

	local openStroke = Instance.new("UIStroke", openBtn)
	openStroke.Thickness = 1.5
	openStroke.Color = accent

	local openIcon = Instance.new("ImageLabel")
	openIcon.Size = UDim2.fromOffset(22, 22)
	openIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	openIcon.Position = UDim2.fromScale(0.5, 0.5)
	openIcon.BackgroundTransparency = 1
	openIcon.ScaleType = Enum.ScaleType.Fit
	openIcon.Image = resolveIcon(obCfg.Icon or cfg.Icon or "house")
	openIcon.ImageColor3 = C.Text
	openIcon.Parent = openBtn

	openBtn:GetPropertyChangedSignal("Visible"):Connect(function()
		if not HIDABLE and not openBtn.Visible then
			openBtn.Visible = true
		end
	end)

	local function setOpen(v)
		isOpen = v and true or false
		win.Visible = isOpen
		if not HIDABLE then
			openBtn.Visible = true
		end
	end

	closeBtn.MouseButton1Click:Connect(function()
		setOpen(false)
	end)

	do
		local dragging, dragStart, startPos, moved = false, nil, nil, false
		openBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				moved = false
				dragStart = input.Position
				startPos = openBtn.Position
			end
		end)
		UIS.InputChanged:Connect(function(ch)
			if dragging and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
				local d = ch.Position - dragStart
				if d.Magnitude > 6 then moved = true end
				openBtn.Position = UDim2.fromOffset(startPos.X.Offset + math.floor(d.X + 0.5), startPos.Y.Offset + math.floor(d.Y + 0.5))
			end
		end)
		openBtn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if dragging then
					dragging = false
					if not moved then
						setOpen(not isOpen)
					end
				end
			end
		end)
	end

	do
		local dragging, dragStart, startPos = false, nil, nil
		topBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = win.Position
			end
		end)
		UIS.InputChanged:Connect(function(ch)
			if dragging and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
				local d = ch.Position - dragStart
				win.Position = UDim2.fromOffset(startPos.X.Offset + math.floor(d.X + 0.5), startPos.Y.Offset + math.floor(d.Y + 0.5))
			end
		end)
		topBar.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
	end

	local order = 0
	local function nextOrder()
		order = order + 1
		return order
	end

	local api = {
		Frame = win,
		OpenButton = openBtn,
		Hidable = HIDABLE,
		SetOpen = function(_, v) setOpen(v) end,
		Toggle = function() setOpen(not isOpen) end,
		SetOpenButtonVisible = function() openBtn.Visible = true end,
		SetAccent = function(_, col)
			if typeof(col) == "Color3" then
				accent = col
				winStroke.Color = col
				openStroke.Color = col
			end
		end,
		Destroy = function()
			MainGui:Destroy()
			OpenGui:Destroy()
		end,
	}

	function api:ToggleSwitch(tCfg)
		tCfg = tCfg or {}
		local state = tCfg.Default == true
		local cb = tCfg.Callback

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = C.Card
		row.BorderSizePixel = 0
		row.LayoutOrder = nextOrder()
		row.Parent = body
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -64, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = C.Text
		lbl.Text = tostring(tCfg.Title or "Toggle")
		lbl.Parent = row

		local pill = Instance.new("Frame")
		pill.Size = UDim2.fromOffset(38, 20)
		pill.AnchorPoint = Vector2.new(1, 0.5)
		pill.Position = UDim2.new(1, -10, 0.5, 0)
		pill.BackgroundColor3 = state and accent or C.Off
		pill.BorderSizePixel = 0
		pill.Parent = row
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(16, 16)
		knob.AnchorPoint = Vector2.new(0, 0.5)
		knob.Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.fromOffset(2, 2)
		knob.BackgroundColor3 = Color3.new(1, 1, 1)
		knob.BorderSizePixel = 0
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local function apply(v)
			state = v and true or false
			TweenService:Create(pill, T_FAST, { BackgroundColor3 = state and accent or C.Off }):Play()
			TweenService:Create(knob, T_FAST, { Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.fromOffset(2, 2) }):Play()
		end

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromScale(1, 1)
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.Parent = row
		btn.MouseButton1Click:Connect(function()
			apply(not state)
			if typeof(cb) == "function" then task.spawn(cb, state) end
		end)

		if tCfg.Flag and tostring(tCfg.Flag) ~= "" then
			KazeSmall.Flags[tostring(tCfg.Flag)] = {
				Get = function() return state end,
				Set = function(v)
					apply(v)
					if typeof(cb) == "function" then task.spawn(cb, state) end
				end,
			}
		end

		return {
			GetValue = function() return state end,
			SetValue = function(_, v)
				apply(v)
				if typeof(cb) == "function" then task.spawn(cb, state) end
			end,
		}
	end

	function api:Button(bCfg)
		bCfg = bCfg or {}
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 36)
		btn.BackgroundColor3 = C.Card
		btn.BorderSizePixel = 0
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.TextColor3 = C.Text
		btn.Text = tostring(bCfg.Title or "Button")
		btn.LayoutOrder = nextOrder()
		btn.Parent = body
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

		local st = Instance.new("UIStroke", btn)
		st.Thickness = 1
		st.Color = C.Line

		btn.MouseButton1Click:Connect(function()
			if typeof(bCfg.Callback) == "function" then task.spawn(bCfg.Callback) end
		end)
		return btn
	end

	function api:Label(txt)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 0)
		lbl.AutomaticSize = Enum.AutomaticSize.Y
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 12
		lbl.TextWrapped = true
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = C.Muted
		lbl.Text = tostring(txt or "")
		lbl.LayoutOrder = nextOrder()
		lbl.Parent = body
		return lbl
	end

	return api
end

return KazeSmall
