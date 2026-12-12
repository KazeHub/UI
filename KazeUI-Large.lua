local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer

local function Rnd(len)
	local s = ""
	for _ = 1, (len or 10) do
		s = s .. string.char(math.random(97, 122))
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

local KazeLarge = {}
KazeLarge.__index = KazeLarge
KazeLarge.Accent = Color3.fromRGB(59, 130, 246)
KazeLarge.Flags = {}

local function RegFlag(flag, getter, setter)
	if flag then
		KazeLarge.Flags[flag] = {Get = getter, Set = setter}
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

function KazeLarge:CreateWindow(cfg)
	cfg = cfg or {}
	local titleStr = tostring(cfg.Title or "KAZE•UI LARGE")
	local verStr = tostring(cfg.Version or "v4.0.0")
	local subStr = tostring(cfg.Subtitle or "Expanded Edition")
	local accent = typeof(cfg.Glow) == "Color3" and cfg.Glow or self.Accent
	self.Accent = accent

	local winSize = cfg.Size or UDim2.fromOffset(740, 440)
	local accentCallbacks = {}
	local function setAccent(col)
		if typeof(col) ~= "Color3" then return end
		self.Accent = col
		for _, fn in ipairs(accentCallbacks) do
			pcall(fn, col)
		end
	end

	local outer = Instance.new("Frame")
	outer.Name = "KazeLargeFrame"
	outer.AnchorPoint = Vector2.new(0.5, 0.5)
	outer.Position = UDim2.fromScale(0.5, 0.5)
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

	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, 0, 0, 44)
	topBar.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	topBar.BorderSizePixel = 0
	topBar.Parent = outer
	MakeDrag(topBar, outer)

	local brand = Instance.new("TextLabel")
	brand.Size = UDim2.new(0, 175, 1, 0)
	brand.Position = UDim2.fromOffset(16, 0)
	brand.BackgroundTransparency = 1
	brand.Font = Enum.Font.GothamBlack
	brand.TextSize = 17
	brand.TextXAlignment = Enum.TextXAlignment.Left
	brand.TextColor3 = Color3.new(1, 1, 1)
	brand.Text = string.upper(titleStr)
	brand.Parent = topBar

	local ver = Instance.new("TextLabel")
	ver.Size = UDim2.new(0, 260, 1, 0)
	ver.Position = UDim2.fromOffset(192, 0)
	ver.BackgroundTransparency = 1
	ver.Font = Enum.Font.GothamMedium
	ver.TextSize = 12
	ver.TextXAlignment = Enum.TextXAlignment.Left
	ver.TextColor3 = Color3.fromRGB(145, 148, 165)
	ver.Text = verStr .. (subStr ~= "" and (" • " .. subStr) or "")
	ver.Parent = topBar

	local topDivider = Instance.new("Frame")
	topDivider.Size = UDim2.new(1, 0, 0, 1)
	topDivider.Position = UDim2.new(0, 0, 1, -1)
	topDivider.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
	topDivider.BorderSizePixel = 0
	topDivider.Parent = topBar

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

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, 0, 1, -44)
	body.Position = UDim2.fromOffset(0, 44)
	body.BackgroundTransparency = 1
	body.ClipsDescendants = true
	body.Parent = outer

	local sidebarWidth = tonumber(cfg.SidebarWidth) or 184
	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, sidebarWidth, 1, 0)
	sidebar.BackgroundColor3 = Color3.fromRGB(16, 16, 21)
	sidebar.BorderSizePixel = 0
	sidebar.Parent = body

	local sideDivider = Instance.new("Frame")
	sideDivider.Size = UDim2.new(0, 1, 1, 0)
	sideDivider.Position = UDim2.new(1, -1, 0, 0)
	sideDivider.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
	sideDivider.BorderSizePixel = 0
	sideDivider.Parent = sidebar

	local profileCard = Instance.new("Frame")
	profileCard.Name = "Profile"
	profileCard.Size = UDim2.new(1, -20, 0, 52)
	profileCard.Position = UDim2.fromOffset(10, 10)
	profileCard.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
	profileCard.BorderSizePixel = 0
	profileCard.Parent = sidebar
	Instance.new("UICorner", profileCard).CornerRadius = UDim.new(0, 10)
	local pStroke = Instance.new("UIStroke", profileCard)
	pStroke.Thickness = 1
	pStroke.Color = Color3.fromRGB(36, 36, 46)

	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.fromOffset(32, 32)
	avatar.Position = UDim2.new(0, 10, 0.5, -16)
	avatar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
	avatar.BorderSizePixel = 0
	avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
	avatar.Parent = profileCard
	Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)

	local pName = Instance.new("TextLabel")
	pName.Size = UDim2.new(1, -52, 0, 18)
	pName.Position = UDim2.fromOffset(48, 8)
	pName.BackgroundTransparency = 1
	pName.Font = Enum.Font.GothamBold
	pName.TextSize = 12
	pName.TextXAlignment = Enum.TextXAlignment.Left
	pName.TextTruncate = Enum.TextTruncate.AtEnd
	pName.TextColor3 = Color3.new(1, 1, 1)
	pName.Text = tostring(cfg.UserTitle or LP.DisplayName or LP.Name)
	pName.Parent = profileCard

	local pSub = Instance.new("TextLabel")
	pSub.Size = UDim2.new(1, -52, 0, 16)
	pSub.Position = UDim2.fromOffset(48, 26)
	pSub.BackgroundTransparency = 1
	pSub.Font = Enum.Font.GothamMedium
	pSub.TextSize = 11
	pSub.TextXAlignment = Enum.TextXAlignment.Left
	pSub.TextTruncate = Enum.TextTruncate.AtEnd
	pSub.TextColor3 = Color3.fromRGB(135, 138, 156)
	pSub.Text = tostring(cfg.UserSubtitle or ("@" .. LP.Name))
	pSub.Parent = profileCard

	local tabList = Instance.new("ScrollingFrame")
	tabList.Name = "Tabs"
	tabList.Size = UDim2.new(1, -20, 1, -104)
	tabList.Position = UDim2.fromOffset(10, 70)
	tabList.BackgroundTransparency = 1
	tabList.BorderSizePixel = 0
	tabList.ScrollBarThickness = 2
	tabList.ScrollBarImageColor3 = Color3.fromRGB(55, 55, 68)
	tabList.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabList.Parent = sidebar

	local tabLayout = Instance.new("UIListLayout", tabList)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UDim.new(0, 5)

	local footer = Instance.new("Frame")
	footer.Name = "Footer"
	footer.Size = UDim2.new(1, -20, 0, 26)
	footer.Position = UDim2.new(0, 10, 1, -32)
	footer.BackgroundTransparency = 1
	footer.Parent = sidebar

	local statusDot = Instance.new("Frame")
	statusDot.Size = UDim2.fromOffset(7, 7)
	statusDot.Position = UDim2.new(0, 4, 0.5, -3)
	statusDot.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
	statusDot.BorderSizePixel = 0
	statusDot.Parent = footer
	Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.new(1, -18, 1, 0)
	statusLbl.Position = UDim2.fromOffset(16, 0)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Font = Enum.Font.GothamMedium
	statusLbl.TextSize = 11
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
	statusLbl.TextColor3 = Color3.fromRGB(145, 148, 165)
	statusLbl.Text = tostring(cfg.Status or "Status: Active • Connected")
	statusLbl.Parent = footer

	local contentArea = Instance.new("Frame")
	contentArea.Name = "Content"
	contentArea.Size = UDim2.new(1, -sidebarWidth, 1, 0)
	contentArea.Position = UDim2.fromOffset(sidebarWidth, 0)
	contentArea.BackgroundTransparency = 1
	contentArea.Parent = body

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
			TweenService:Create(outer, T_FAST, {Size = UDim2.fromOffset(880, 520)}):Play()
		else
			TweenService:Create(outer, T_FAST, {Size = normalSize}):Play()
		end
	end)

	bRed.MouseButton1Click:Connect(function()
		ScreenGui:Destroy()
	end)

	local tabs = {}
	local activeTab = nil

	local function selectTab(tabObj)
		if activeTab == tabObj then return end
		activeTab = tabObj
		for _, t in ipairs(tabs) do
			local isSel = (t == tabObj)
			t.Page.Visible = isSel
			t.Btn.BackgroundColor3 = isSel and Color3.fromRGB(25, 28, 38) or Color3.fromRGB(16, 16, 21)
			t.Stroke.Color = isSel and self.Accent or Color3.fromRGB(28, 28, 36)
			t.Label.TextColor3 = isSel and Color3.new(1, 1, 1) or Color3.fromRGB(155, 158, 175)
			t.Icon.TextColor3 = isSel and self.Accent or Color3.fromRGB(140, 144, 162)
		end
	end

	table.insert(accentCallbacks, function(col)
		if activeTab and typeof(col) == "Color3" then
			activeTab.Stroke.Color = col
			activeTab.Icon.TextColor3 = col
		end
	end)

	local winApi = {
		ScreenGui = ScreenGui,
		Frame = outer,
		ToggleVisible = function()
			outer.Visible = not outer.Visible
		end,
		SetStatus = function(_, txt)
			statusLbl.Text = tostring(txt or "")
		end,
		Destroy = function()
			ScreenGui:Destroy()
		end
	}

	function winApi:Tab(tCfg)
		if type(tCfg) == "string" then
			tCfg = {Title = tCfg}
		end
		tCfg = tCfg or {}
		local tTitle = tostring(tCfg.Title or "Tab")
		local tIcon = tostring(tCfg.Icon or "•")

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 34)
		btn.BackgroundColor3 = Color3.fromRGB(16, 16, 21)
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.LayoutOrder = #tabs + 1
		btn.Parent = tabList
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

		local bSt = Instance.new("UIStroke", btn)
		bSt.Thickness = 1
		bSt.Color = Color3.fromRGB(28, 28, 36)

		local ic = Instance.new("TextLabel")
		ic.Size = UDim2.fromOffset(22, 22)
		ic.Position = UDim2.new(0, 8, 0.5, -11)
		ic.BackgroundTransparency = 1
		ic.Font = Enum.Font.GothamBold
		ic.TextSize = 13
		ic.TextColor3 = Color3.fromRGB(140, 144, 162)
		ic.Text = tIcon
		ic.Parent = btn

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -36, 1, 0)
		lbl.Position = UDim2.fromOffset(32, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.TextColor3 = Color3.fromRGB(155, 158, 175)
		lbl.Text = tTitle
		lbl.Parent = btn

		local page = Instance.new("Frame")
		page.Name = tTitle .. "_Page"
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.Visible = false
		page.Parent = contentArea

		local cols = Instance.new("Frame")
		cols.Size = UDim2.new(1, -20, 1, -20)
		cols.Position = UDim2.fromOffset(10, 10)
		cols.BackgroundTransparency = 1
		cols.Parent = page

		local colLayout = Instance.new("UIListLayout", cols)
		colLayout.FillDirection = Enum.FillDirection.Horizontal
		colLayout.SortOrder = Enum.SortOrder.LayoutOrder
		colLayout.Padding = UDim.new(0, 10)

		local tabObj = {
			Btn = btn,
			Stroke = bSt,
			Icon = ic,
			Label = lbl,
			Page = page,
			Columns = {}
		}
		table.insert(tabs, tabObj)

		local function makeColumn(colTitle)
			local colFrame = Instance.new("Frame")
			colFrame.Size = UDim2.new(0.5, -5, 1, 0)
			colFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 23)
			colFrame.BorderSizePixel = 0
			colFrame.LayoutOrder = #tabObj.Columns + 1
			colFrame.Parent = cols
			Instance.new("UICorner", colFrame).CornerRadius = UDim.new(0, 12)
			local cSt = Instance.new("UIStroke", colFrame)
			cSt.Thickness = 1
			cSt.Color = Color3.fromRGB(30, 30, 40)

			local header = Instance.new("TextLabel")
			header.Size = UDim2.new(1, -20, 0, 30)
			header.Position = UDim2.fromOffset(10, 4)
			header.BackgroundTransparency = 1
			header.Font = Enum.Font.GothamBold
			header.TextSize = 11
			header.TextXAlignment = Enum.TextXAlignment.Left
			header.TextColor3 = Color3.fromRGB(175, 178, 196)
			header.Text = string.upper(tostring(colTitle or ("COLUMN " .. tostring(#tabObj.Columns + 1))))
			header.Parent = colFrame

			local scroller = Instance.new("ScrollingFrame")
			scroller.Size = UDim2.new(1, 0, 1, -34)
			scroller.Position = UDim2.fromOffset(0, 34)
			scroller.BackgroundTransparency = 1
			scroller.BorderSizePixel = 0
			scroller.ScrollBarThickness = 2
			scroller.ScrollBarImageColor3 = Color3.fromRGB(58, 58, 72)
			scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
			scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scroller.Parent = colFrame

			local pad = Instance.new("UIPadding", scroller)
			pad.PaddingTop = UDim.new(0, 2)
			pad.PaddingBottom = UDim.new(0, 10)
			pad.PaddingLeft = UDim.new(0, 10)
			pad.PaddingRight = UDim.new(0, 10)

			local list = Instance.new("UIListLayout", scroller)
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.Padding = UDim.new(0, 6)

			local function makeRow(h)
				local f = Instance.new("Frame")
				f.Size = UDim2.new(1, 0, 0, h)
				f.BackgroundColor3 = Color3.fromRGB(23, 23, 29)
				f.BorderSizePixel = 0
				f.Parent = scroller
				Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
				local st = Instance.new("UIStroke", f)
				st.Thickness = 1
				st.Color = Color3.fromRGB(36, 36, 46)
				return f, st
			end

			local colApi = {}

			function colApi:Section(text)
				local sec = Instance.new("TextLabel")
				sec.Size = UDim2.new(1, 0, 0, 18)
				sec.BackgroundTransparency = 1
				sec.Font = Enum.Font.GothamBold
				sec.TextSize = 10
				sec.TextXAlignment = Enum.TextXAlignment.Left
				sec.TextColor3 = Color3.fromRGB(125, 129, 148)
				sec.Text = string.upper(tostring(text or "SECTION"))
				sec.Parent = scroller
				return {
					SetText = function(_, t) sec.Text = string.upper(tostring(t or "")) end,
					Destroy = function() sec:Destroy() end
				}
			end

			function colApi:Button(bCfg)
				bCfg = bCfg or {}
				local cb = bCfg.Callback
				local row = makeRow(36)
				local b = Instance.new("TextButton")
				b.Size = UDim2.fromScale(1, 1)
				b.BackgroundTransparency = 1
				b.Font = Enum.Font.GothamBold
				b.TextSize = 12
				b.TextColor3 = Color3.new(1, 1, 1)
				b.Text = tostring(bCfg.Title or "Button")
				b.AutoButtonColor = false
				b.Parent = row
				b.MouseButton1Click:Connect(function()
					TweenService:Create(row, T_FAST, {BackgroundColor3 = Color3.fromRGB(32, 32, 40)}):Play()
					task.delay(0.1, function()
						if row.Parent then
							TweenService:Create(row, T_FAST, {BackgroundColor3 = Color3.fromRGB(23, 23, 29)}):Play()
						end
					end)
					if typeof(cb) == "function" then task.spawn(cb) end
				end)
				return {
					SetText = function(_, t) b.Text = tostring(t) end,
					Destroy = function() row:Destroy() end
				}
			end

			function colApi:Toggle(t2Cfg)
				t2Cfg = t2Cfg or {}
				local state = t2Cfg.Default == true
				local cb = t2Cfg.Callback
				local row = makeRow(36)

				local lbl2 = Instance.new("TextLabel")
				lbl2.Size = UDim2.new(1, -62, 1, 0)
				lbl2.Position = UDim2.fromOffset(12, 0)
				lbl2.BackgroundTransparency = 1
				lbl2.Font = Enum.Font.GothamMedium
				lbl2.TextSize = 12
				lbl2.TextXAlignment = Enum.TextXAlignment.Left
				lbl2.TextTruncate = Enum.TextTruncate.AtEnd
				lbl2.TextColor3 = Color3.new(1, 1, 1)
				lbl2.Text = tostring(t2Cfg.Title or "Toggle")
				lbl2.Parent = row

				local pill = Instance.new("Frame")
				pill.AnchorPoint = Vector2.new(1, 0.5)
				pill.Position = UDim2.new(1, -12, 0.5, 0)
				pill.Size = UDim2.fromOffset(38, 20)
				pill.BorderSizePixel = 0
				pill.Parent = row
				Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

				local knob = Instance.new("Frame")
				knob.AnchorPoint = Vector2.new(0, 0.5)
				knob.Size = UDim2.fromOffset(16, 16)
				knob.BackgroundColor3 = Color3.new(1, 1, 1)
				knob.BorderSizePixel = 0
				knob.Parent = pill
				Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

				local function applyState(v, instant)
					state = v and true or false
					local pos = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
					local col = state and self.Accent or Color3.fromRGB(78, 82, 98)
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
					if state and typeof(c) == "Color3" then
						pill.BackgroundColor3 = c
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
				RegFlag(t2Cfg.Flag, api.GetValue, function(v) api:SetValue(v) end)
				return api
			end

			function colApi:Slider(sCfg)
				sCfg = sCfg or {}
				local minV = tonumber(sCfg.Min) or 0
				local maxV = tonumber(sCfg.Max) or 100
				local step = tonumber(sCfg.Increment) or 1
				if step <= 0 then step = 1 end
				local suffix = tostring(sCfg.Suffix or "")
				local cb = sCfg.Callback

				local function snap(v)
					v = math.clamp(tonumber(v) or minV, minV, maxV)
					v = minV + math.floor((v - minV) / step + 0.5) * step
					return math.clamp(v, minV, maxV)
				end

				local val = snap(sCfg.Default ~= nil and sCfg.Default or minV)
				local row = makeRow(36)

				local lbl2 = Instance.new("TextLabel")
				lbl2.Size = UDim2.new(0, 96, 1, 0)
				lbl2.Position = UDim2.fromOffset(12, 0)
				lbl2.BackgroundTransparency = 1
				lbl2.Font = Enum.Font.GothamMedium
				lbl2.TextSize = 12
				lbl2.TextXAlignment = Enum.TextXAlignment.Left
				lbl2.TextTruncate = Enum.TextTruncate.AtEnd
				lbl2.TextColor3 = Color3.new(1, 1, 1)
				lbl2.Text = tostring(sCfg.Title or "Slider")
				lbl2.Parent = row

				local valLbl = Instance.new("TextLabel")
				valLbl.Size = UDim2.new(0, 42, 1, 0)
				valLbl.Position = UDim2.new(1, -52, 0, 0)
				valLbl.BackgroundTransparency = 1
				valLbl.Font = Enum.Font.GothamBold
				valLbl.TextSize = 11
				valLbl.TextXAlignment = Enum.TextXAlignment.Right
				valLbl.TextColor3 = self.Accent
				valLbl.Text = tostring(val) .. suffix
				valLbl.Parent = row

				table.insert(accentCallbacks, function(c)
					if typeof(c) == "Color3" then valLbl.TextColor3 = c end
				end)

				local track = Instance.new("Frame")
				track.AnchorPoint = Vector2.new(0, 0.5)
				track.Position = UDim2.new(0, 112, 0.5, 0)
				track.Size = UDim2.new(1, -170, 0, 4)
				track.BackgroundColor3 = Color3.fromRGB(45, 46, 56)
				track.BorderSizePixel = 0
				track.Parent = row
				Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

				local fill = Instance.new("Frame")
				fill.Size = UDim2.new(0, 0, 1, 0)
				fill.BackgroundColor3 = self.Accent
				fill.BorderSizePixel = 0
				fill.Parent = track
				Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

				table.insert(accentCallbacks, function(c)
					if typeof(c) == "Color3" then fill.BackgroundColor3 = c end
				end)

				local knob = Instance.new("Frame")
				knob.AnchorPoint = Vector2.new(0.5, 0.5)
				knob.Position = UDim2.new(0, 0, 0.5, 0)
				knob.Size = UDim2.fromOffset(12, 12)
				knob.BackgroundColor3 = Color3.new(1, 1, 1)
				knob.BorderSizePixel = 0
				knob.Parent = track
				Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

				local function setVal(v, fire)
					val = snap(v)
					valLbl.Text = tostring(val) .. suffix
					local pct = (maxV > minV) and ((val - minV) / (maxV - minV)) or 0
					fill.Size = UDim2.new(pct, 0, 1, 0)
					knob.Position = UDim2.new(pct, 0, 0.5, 0)
					if fire and typeof(cb) == "function" then task.spawn(cb, val) end
				end

				setVal(val, false)

				local hit = Instance.new("TextButton")
				hit.Size = UDim2.new(1, 0, 1, 14)
				hit.Position = UDim2.new(0, 0, 0, -7)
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
				RegFlag(sCfg.Flag, api.GetValue, function(v) api:SetValue(v) end)
				return api
			end

			function colApi:Dropdown(dCfg)
				dCfg = dCfg or {}
				local opts = type(dCfg.Options) == "table" and dCfg.Options or {}
				local selected = tostring(dCfg.Default or opts[1] or "")
				local cb = dCfg.Callback
				local open = false

				local wrap = Instance.new("Frame")
				wrap.Size = UDim2.new(1, 0, 0, 0)
				wrap.AutomaticSize = Enum.AutomaticSize.Y
				wrap.BackgroundTransparency = 1
				wrap.Parent = scroller

				local lay = Instance.new("UIListLayout", wrap)
				lay.SortOrder = Enum.SortOrder.LayoutOrder
				lay.Padding = UDim.new(0, 4)

				local headerRow = Instance.new("Frame")
				headerRow.Size = UDim2.new(1, 0, 0, 36)
				headerRow.BackgroundColor3 = Color3.fromRGB(23, 23, 29)
				headerRow.BorderSizePixel = 0
				headerRow.LayoutOrder = 1
				headerRow.Parent = wrap
				Instance.new("UICorner", headerRow).CornerRadius = UDim.new(0, 10)
				local hSt = Instance.new("UIStroke", headerRow)
				hSt.Thickness = 1
				hSt.Color = Color3.fromRGB(36, 36, 46)

				local lbl2 = Instance.new("TextLabel")
				lbl2.Size = UDim2.new(0.45, -12, 1, 0)
				lbl2.Position = UDim2.fromOffset(12, 0)
				lbl2.BackgroundTransparency = 1
				lbl2.Font = Enum.Font.GothamMedium
				lbl2.TextSize = 12
				lbl2.TextXAlignment = Enum.TextXAlignment.Left
				lbl2.TextTruncate = Enum.TextTruncate.AtEnd
				lbl2.TextColor3 = Color3.new(1, 1, 1)
				lbl2.Text = tostring(dCfg.Title or "Dropdown")
				lbl2.Parent = headerRow

				local valLbl = Instance.new("TextLabel")
				valLbl.Size = UDim2.new(0.55, -28, 1, 0)
				valLbl.Position = UDim2.new(0.45, 0, 0, 0)
				valLbl.BackgroundTransparency = 1
				valLbl.Font = Enum.Font.GothamMedium
				valLbl.TextSize = 11
				valLbl.TextXAlignment = Enum.TextXAlignment.Right
				valLbl.TextTruncate = Enum.TextTruncate.AtEnd
				valLbl.TextColor3 = Color3.fromRGB(155, 158, 175)
				valLbl.Text = selected
				valLbl.Parent = headerRow

				local chev = Instance.new("TextLabel")
				chev.Size = UDim2.fromOffset(16, 16)
				chev.AnchorPoint = Vector2.new(1, 0.5)
				chev.Position = UDim2.new(1, -10, 0.5, 0)
				chev.BackgroundTransparency = 1
				chev.Font = Enum.Font.GothamBold
				chev.TextSize = 11
				chev.TextColor3 = Color3.fromRGB(155, 158, 175)
				chev.Text = "v"
				chev.Parent = headerRow

				local menu = Instance.new("Frame")
				menu.Size = UDim2.new(1, 0, 0, 0)
				menu.AutomaticSize = Enum.AutomaticSize.Y
				menu.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
				menu.BorderSizePixel = 0
				menu.Visible = false
				menu.LayoutOrder = 2
				menu.Parent = wrap
				Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 10)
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
						item.Size = UDim2.new(1, 0, 0, 26)
						item.BackgroundColor3 = (s == selected) and Color3.fromRGB(36, 36, 46) or Color3.fromRGB(26, 26, 33)
						item.BorderSizePixel = 0
						item.Font = Enum.Font.GothamMedium
						item.TextSize = 11
						item.TextXAlignment = Enum.TextXAlignment.Left
						item.TextColor3 = (s == selected) and Color3.new(1, 1, 1) or Color3.fromRGB(175, 178, 195)
						item.Text = "  " .. s
						item.LayoutOrder = i
						item.AutoButtonColor = false
						item.Parent = menu
						Instance.new("UICorner", item).CornerRadius = UDim.new(0, 7)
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
				click.Parent = headerRow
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
				RegFlag(dCfg.Flag, api.GetValue, function(v) api:SetValue(v) end)
				return api
			end

			function colApi:Keybind(kCfg)
				kCfg = kCfg or {}
				local key = kCfg.Default or Enum.KeyCode.Unknown
				local cb = kCfg.Callback
				local toggleUi = kCfg.ToggleUI == true
				local binding = false
				local row = makeRow(36)

				local lbl2 = Instance.new("TextLabel")
				lbl2.Size = UDim2.new(1, -86, 1, 0)
				lbl2.Position = UDim2.fromOffset(12, 0)
				lbl2.BackgroundTransparency = 1
				lbl2.Font = Enum.Font.GothamMedium
				lbl2.TextSize = 12
				lbl2.TextXAlignment = Enum.TextXAlignment.Left
				lbl2.TextTruncate = Enum.TextTruncate.AtEnd
				lbl2.TextColor3 = Color3.new(1, 1, 1)
				lbl2.Text = tostring(kCfg.Title or "Keybind")
				lbl2.Parent = row

				local box = Instance.new("TextButton")
				box.AnchorPoint = Vector2.new(1, 0.5)
				box.Position = UDim2.new(1, -12, 0.5, 0)
				box.Size = UDim2.fromOffset(60, 22)
				box.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
				box.BorderSizePixel = 0
				box.Font = Enum.Font.GothamBold
				box.TextSize = 10
				box.TextColor3 = Color3.new(1, 1, 1)
				box.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
				box.AutoButtonColor = false
				box.Parent = row
				Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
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
				RegFlag(kCfg.Flag, function() return key.Name end, function(v) api:SetValue(v) end)
				return api
			end

			function colApi:ColorPicker(cCfg)
				cCfg = cCfg or {}
				local col = typeof(cCfg.Default) == "Color3" and cCfg.Default or self.Accent
				local h, s, v = Color3.toHSV(col)
				local cb = cCfg.Callback
				local open = false

				local wrap = Instance.new("Frame")
				wrap.Size = UDim2.new(1, 0, 0, 0)
				wrap.AutomaticSize = Enum.AutomaticSize.Y
				wrap.BackgroundTransparency = 1
				wrap.Parent = scroller

				local lay = Instance.new("UIListLayout", wrap)
				lay.SortOrder = Enum.SortOrder.LayoutOrder
				lay.Padding = UDim.new(0, 4)

				local headerRow = Instance.new("Frame")
				headerRow.Size = UDim2.new(1, 0, 0, 36)
				headerRow.BackgroundColor3 = Color3.fromRGB(23, 23, 29)
				headerRow.BorderSizePixel = 0
				headerRow.LayoutOrder = 1
				headerRow.Parent = wrap
				Instance.new("UICorner", headerRow).CornerRadius = UDim.new(0, 10)
				local hSt = Instance.new("UIStroke", headerRow)
				hSt.Thickness = 1
				hSt.Color = Color3.fromRGB(36, 36, 46)

				local lbl2 = Instance.new("TextLabel")
				lbl2.Size = UDim2.new(1, -54, 1, 0)
				lbl2.Position = UDim2.fromOffset(12, 0)
				lbl2.BackgroundTransparency = 1
				lbl2.Font = Enum.Font.GothamMedium
				lbl2.TextSize = 12
				lbl2.TextXAlignment = Enum.TextXAlignment.Left
				lbl2.TextColor3 = Color3.new(1, 1, 1)
				lbl2.Text = tostring(cCfg.Title or "Accent")
				lbl2.Parent = headerRow

				local swatch = Instance.new("TextButton")
				swatch.AnchorPoint = Vector2.new(1, 0.5)
				swatch.Position = UDim2.new(1, -12, 0.5, 0)
				swatch.Size = UDim2.fromOffset(20, 20)
				swatch.BackgroundColor3 = col
				swatch.BorderSizePixel = 0
				swatch.Text = ""
				swatch.AutoButtonColor = false
				swatch.Parent = headerRow
				Instance.new("UICorner", swatch).CornerRadius = UDim.new(0, 5)

				local panel = Instance.new("Frame")
				panel.Size = UDim2.new(1, 0, 0, 106)
				panel.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
				panel.BorderSizePixel = 0
				panel.Visible = false
				panel.LayoutOrder = 2
				panel.Parent = wrap
				Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

				local sv = Instance.new("TextButton")
				sv.Size = UDim2.new(1, -16, 0, 68)
				sv.Position = UDim2.fromOffset(8, 8)
				sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				sv.BorderSizePixel = 0
				sv.Text = ""
				sv.AutoButtonColor = false
				sv.Parent = panel
				Instance.new("UICorner", sv).CornerRadius = UDim.new(0, 7)

				local wOv = Instance.new("Frame", sv)
				wOv.Size = UDim2.fromScale(1, 1)
				wOv.BackgroundColor3 = Color3.new(1, 1, 1)
				wOv.BorderSizePixel = 0
				local wGr = Instance.new("UIGradient", wOv)
				wGr.Transparency = NumberSequence.new(0, 1)
				Instance.new("UICorner", wOv).CornerRadius = UDim.new(0, 7)

				local bOv = Instance.new("Frame", sv)
				bOv.Size = UDim2.fromScale(1, 1)
				bOv.BackgroundColor3 = Color3.new(0, 0, 0)
				bOv.BorderSizePixel = 0
				local bGr = Instance.new("UIGradient", bOv)
				bGr.Rotation = 90
				bGr.Transparency = NumberSequence.new(1, 0)
				Instance.new("UICorner", bOv).CornerRadius = UDim.new(0, 7)

				local hue = Instance.new("TextButton")
				hue.Size = UDim2.new(1, -16, 0, 12)
				hue.Position = UDim2.fromOffset(8, 84)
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
				RegFlag(cCfg.Flag, function() return col:ToHex() end, function(hex)
					local ok, c = pcall(Color3.fromHex, tostring(hex))
					if ok and c then api:SetValue(c) end
				end)
				return api
			end

			table.insert(tabObj.Columns, colApi)
			local total = #tabObj.Columns
			for _, cObj in ipairs(tabObj.Columns) do
				-- handled via container sizing below
			end
			for _, child in ipairs(cols:GetChildren()) do
				if child:IsA("Frame") then
					child.Size = UDim2.new(1 / total, -((total - 1) * 10) / total, 1, 0)
				end
			end

			return colApi
		end

		local leftCol = makeColumn(tCfg.LeftTitle or (tTitle .. " • Primary"))
		local rightCol = makeColumn(tCfg.RightTitle or (tTitle .. " • Advanced"))

		btn.MouseButton1Click:Connect(function()
			selectTab(tabObj)
		end)

		if #tabs == 1 then
			selectTab(tabObj)
		end

		return {
			Left = leftCol,
			Right = rightCol,
			AddColumn = function(_, colTitle)
				return makeColumn(colTitle)
			end,
			Select = function()
				selectTab(tabObj)
			end
		}
	end

	return winApi
end

return KazeLarge
