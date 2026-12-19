local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local StatsService = game:GetService("Stats")

local LP = Players.LocalPlayer

local parent
do
	local ok, res = pcall(function()
		return (gethui and gethui()) or game:GetService("CoreGui")
	end)
	parent = (ok and res) or LP:WaitForChild("PlayerGui", 15)
end

for _, n in ipairs({ "KazeLargeMain", "KazeLargeOpen", "KazeLargeNotif" }) do
	local e = parent:FindFirstChild(n)
	if e then e:Destroy() end
end

local function makeGui(name, order, targetParent)
	local sg = Instance.new("ScreenGui")
	sg.Name = name
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.DisplayOrder = order
	sg.IgnoreGuiInset = true
	sg.Parent = targetParent
	return sg
end

local ScreenGui = makeGui("KazeLargeMain", 50, parent)
local OpenButtonGui = makeGui("KazeLargeOpen", 60, parent)
local NotifGui = makeGui("KazeLargeNotif", 300, parent)

local CameraLocker = Instance.new("TextButton")
CameraLocker.Name = "CameraLocker"
CameraLocker.Size = UDim2.fromOffset(0, 0)
CameraLocker.BackgroundTransparency = 1
CameraLocker.Text = ""
CameraLocker.Modal = false
CameraLocker.Visible = true
CameraLocker.Parent = ScreenGui

local cameraLockDepth = 0
local function LockCamera()
	cameraLockDepth += 1
	CameraLocker.Modal = true
end
local function UnlockCamera()
	cameraLockDepth = math.max(0, cameraLockDepth - 1)
	if cameraLockDepth == 0 then CameraLocker.Modal = false end
end
local function ForceUnlockCamera()
	cameraLockDepth = 0
	CameraLocker.Modal = false
end
local cameraLockWatchdogConn = UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if cameraLockDepth > 0 then task.delay(0.15, ForceUnlockCamera) end
	end
end)
local cameraLockFocusConn = UIS.WindowFocusReleased:Connect(ForceUnlockCamera)

local IconsMap = {}
pcall(function()
	if game and game.HttpGet then
		local raw = game:HttpGet("https://raw.githubusercontent.com/KazeHub/UI/refs/heads/main/Icons.lua.txt")
		if type(raw) == "string" and raw ~= "" then
			local okDecode, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
			if not okDecode or type(decoded) ~= "table" then
				local okLoad, fn = pcall(loadstring, raw)
				if okLoad and type(fn) == "function" then
					local okRun, res = pcall(fn)
					if okRun and type(res) == "table" then decoded = res end
				end
			end
			if type(decoded) == "table" then
				for k, v in pairs(decoded) do IconsMap[string.lower(tostring(k))] = tostring(v) end
			end
		end
	end
end)

local FALLBACK_ICON = "rbxassetid://101768155599700"
local CHEVRON_ICON = "rbxassetid://10723415693"
local CLOSE_ICON = "rbxassetid://10747384394"
local ARROW_ICON = "rbxassetid://107150227368485"
local LOCK_ICON = "rbxassetid://78672912777756"
local RESIZE_ICON = "rbxassetid://10747373117"

local FormatCache = {}
local function FormatImage(id)
	if id == nil or id == "" then return "" end
	id = tostring(id)
	local cached = FormatCache[id]
	if cached ~= nil then return cached end
	local out = ""
	local mapped = IconsMap[string.lower(id)]
	if mapped then
		if string.find(mapped, "rbxassetid://", 1, true) or string.find(mapped, "http", 1, true) then
			out = mapped
		else
			local digits = string.gsub(mapped, "%D", "")
			if digits ~= "" then out = "rbxassetid://" .. digits end
		end
	elseif string.find(id, "rbxassetid://", 1, true) or string.find(id, "rbxthumb://", 1, true) then
		out = id
	else
		local digits = string.gsub(id, "%D", "")
		if digits ~= "" then out = "rbxassetid://" .. digits end
	end
	FormatCache[id] = out
	return out
end
local function ResolveIcon(id)
	local r = FormatImage(id)
	return r ~= "" and r or FALLBACK_ICON
end
local function AvatarThumb(userId)
	return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=48&h=48"
end

local DESIGN_W, DESIGN_H = 960, 620
local SCALE = 1
local function Viewport()
	local cam = workspace.CurrentCamera
	return (cam and cam.ViewportSize.X > 0) and cam.ViewportSize or Vector2.new(1280, 720)
end
do
	local vp = Viewport()
	SCALE = math.clamp(math.min((vp.X - 24) / DESIGN_W, (vp.Y - 24) / DESIGN_H), 0.55, 1)
end
local function N(n) return math.floor((tonumber(n) or 0) * SCALE + 0.5) end
local function U2(xs, xo, ys, yo) return UDim2.new(xs, N(xo), ys, N(yo)) end
local function UD(xs, xo) return UDim.new(xs, N(xo)) end
local function TS(n) return math.clamp(N(n), 11, 40) end
local function TH(n) return math.max(1, N(n)) end
local function MeasureText(txt, size, font, maxW)
	local ok, sz = pcall(TextService.GetTextSize, TextService, tostring(txt or ""), size, font, Vector2.new(math.max(20, maxW), 2000))
	return ok and sz or Vector2.new(maxW, size)
end

local C = {
	Window = Color3.fromRGB(10, 12, 19),
	Card = Color3.fromRGB(13, 16, 25),
	CardHi = Color3.fromRGB(17, 21, 32),
	Line = Color3.fromRGB(32, 37, 52),
	LineSoft = Color3.fromRGB(24, 28, 40),
	Text = Color3.fromRGB(237, 240, 248),
	Muted = Color3.fromRGB(148, 155, 175),
	Dim = Color3.fromRGB(100, 107, 128),
	Blue = Color3.fromRGB(59, 130, 246),
	BlueHi = Color3.fromRGB(96, 165, 250),
	Purple = Color3.fromRGB(139, 92, 246),
	Magenta = Color3.fromRGB(217, 70, 239),
	Cyan = Color3.fromRGB(34, 211, 238),
	Green = Color3.fromRGB(74, 222, 128),
	Amber = Color3.fromRGB(234, 179, 8),
	Red = Color3.fromRGB(239, 68, 68),
	Off = Color3.fromRGB(52, 58, 74),
}

local T_FAST = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_GEO = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local T_NOTIF_HOLDER_IN = TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local T_NOTIF_IN = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_NOTIF_OUT = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In)
local T_NOTIF_SHRINK = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local LinearCache = {}
local function LinearInfo(d)
	local i = LinearCache[d]
	if not i then i = TweenInfo.new(d, Enum.EasingStyle.Linear) LinearCache[d] = i end
	return i
end

local KazeLarge = {}
KazeLarge.__index = KazeLarge
KazeLarge.Accent = C.Blue
KazeLarge.Flags = {}
KazeLarge._AccentSetters = {}
KazeLarge._Windows = {}

local function RegFlag(flag, get, set)
	if flag and flag ~= "" then KazeLarge.Flags[tostring(flag)] = { Get = get, Set = set } end
end
local function ChainCallback(prev, fn)
	if typeof(fn) ~= "function" then return prev end
	if typeof(prev) ~= "function" then return fn end
	return function(...) pcall(prev, ...) pcall(fn, ...) end
end
local function ElementSetVisible(self, v)
	local f = self.Frame or self.Wrapper
	if f then f.Visible = v ~= false end
end
local function ElementDestroy(self)
	if type(self._OnDestroy) == "function" then pcall(self._OnDestroy) end
	local flag, entry = self.FlagName, self.FlagEntry
	if flag and entry and KazeLarge.Flags[flag] == entry then KazeLarge.Flags[flag] = nil end
	local f = self.Frame or self.Wrapper
	if f then f:Destroy() end
end
local function FinishElement(api, flag, frame, onDestroy)
	api.Frame = api.Frame or frame
	api._OnDestroy = onDestroy
	api.SetVisible = ElementSetVisible
	api.Destroy = ElementDestroy
	if flag and flag ~= "" then
		api.FlagName = tostring(flag)
		api.FlagEntry = KazeLarge.Flags[tostring(flag)]
	end
	return api
end
local function SetScrolling(obj, enabled)
	local cur = obj
	while cur do
		if cur:IsA("ScrollingFrame") then cur.ScrollingEnabled = enabled end
		cur = cur.Parent
	end
end
local function HoverRow(row, clickBtn)
	row.BackgroundColor3 = C.CardHi
	row.BackgroundTransparency = 1
	if clickBtn then
		clickBtn.MouseEnter:Connect(function() TweenService:Create(row, T_FAST, { BackgroundTransparency = 0.45 }):Play() end)
		clickBtn.MouseLeave:Connect(function() TweenService:Create(row, T_FAST, { BackgroundTransparency = 1 }):Play() end)
	end
end
local function MakePill(parentFrame, mini)
	local pill = Instance.new("Frame")
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = U2(1, -14, 0.5, 0)
	pill.Size = mini and U2(0, 30, 0, 16) or U2(0, 40, 0, 22)
	pill.BorderSizePixel = 0
	pill.Parent = parentFrame
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Size = mini and U2(0, 12, 0, 12) or U2(0, 18, 0, 18)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	local function apply(v, instant)
		local pos = v and U2(1, mini and -14 or -20, 0.5, 0) or U2(0, 2, 0.5, 0)
		local col = v and KazeLarge.Accent or C.Off
		if instant then
			knob.Position = pos
			pill.BackgroundColor3 = col
		else
			TweenService:Create(knob, T_SPRING, { Position = pos }):Play()
			TweenService:Create(pill, T_FAST, { BackgroundColor3 = col }):Play()
		end
	end
	return pill, knob, apply
end

function KazeLarge:SetAccent(col)
	if typeof(col) ~= "Color3" then return end
	self.Accent = col
	for _, fn in ipairs(self._AccentSetters) do pcall(fn, col) end
end
function KazeLarge:GetAccent() return self.Accent end
function KazeLarge:GetFlag(flag)
	local entry = self.Flags[tostring(flag or "")]
	return entry and entry.Get and entry.Get() or nil
end
function KazeLarge:SetFlag(flag, val)
	local entry = self.Flags[tostring(flag or "")]
	if entry and entry.Set then return pcall(entry.Set, val) end
	return false
end

local NotifContainer = Instance.new("Frame")
NotifContainer.Name = "NotifContainer"
NotifContainer.Size = U2(0, 320, 1, 0)
NotifContainer.Position = U2(1, -340, 0, 0)
NotifContainer.BackgroundTransparency = 1
NotifContainer.Parent = NotifGui
local nLayout = Instance.new("UIListLayout", NotifContainer)
nLayout.SortOrder = Enum.SortOrder.LayoutOrder
nLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
nLayout.Padding = UD(0, 12)
local nPad = Instance.new("UIPadding", NotifContainer)
nPad.PaddingBottom = UD(0, 24)
nPad.PaddingRight = UD(0, 24)

local MAX_NOTIFS, ActiveNotifs = 10, {}
local lastKey, lastAt = "", 0
function KazeLarge:Notify(cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or "Notification")
	local content = tostring(cfg.Content or "")
	local duration = math.max(0.2, tonumber(cfg.Duration) or 3)
	local key = title .. "\1" .. content
	local now = os.clock()
	if key == lastKey and (now - lastAt) < 0.4 then return end
	lastKey, lastAt = key, now
	local iconId = cfg.Icon and ResolveIcon(cfg.Icon) or ""
	local hasIcon = iconId ~= ""
	local padX = N(hasIcon and 54 or 16)
	local maxW = math.max(40, N(320 - 24 - (hasIcon and 54 or 16) - 36))
	local tSize = MeasureText(title, TS(14), Enum.Font.GothamBold, maxW)
	local cSize = MeasureText(content, TS(12), Enum.Font.GothamMedium, maxW)
	local tH = math.max(TS(16), math.ceil(tSize.Y))
	local cH = math.max(TS(14), math.ceil(cSize.Y))
	local cardH = math.max(N(68), N(12) + tH + N(4) + cH + N(14))
	local holderH = cardH + N(20)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 0)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Parent = NotifContainer
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, N(-24), 0, cardH)
	card.Position = UDim2.new(1.3, 0, 0, N(10))
	card.BackgroundColor3 = C.Card
	card.BackgroundTransparency = 0.06
	card.BorderSizePixel = 0
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UD(0, 14)
	local st = Instance.new("UIStroke", card)
	st.Thickness = TH(1.2)
	st.Color = C.Line
	if hasIcon then
		local ic = Instance.new("ImageLabel", card)
		ic.Size = U2(0, 24, 0, 24)
		ic.Position = U2(0, 16, 0, 16)
		ic.BackgroundTransparency = 1
		ic.Image = iconId
		ic.ImageColor3 = cfg.IconColor or KazeLarge.Accent
		ic.ScaleType = Enum.ScaleType.Fit
	end
	local close = Instance.new("ImageButton")
	close.Size = U2(0, 18, 0, 18)
	close.Position = U2(1, -12, 0, 12)
	close.AnchorPoint = Vector2.new(1, 0)
	close.BackgroundTransparency = 1
	close.Image = CLOSE_ICON
	close.ImageColor3 = C.Muted
	close.ZIndex = 10
	close.Parent = card
	local tl = Instance.new("TextLabel", card)
	tl.Size = UDim2.new(0, maxW, 0, tH)
	tl.Position = UDim2.fromOffset(padX, N(12))
	tl.BackgroundTransparency = 1
	tl.Text = title
	tl.Font = Enum.Font.GothamBold
	tl.TextSize = TS(14)
	tl.TextXAlignment = Enum.TextXAlignment.Left
	tl.TextWrapped = true
	tl.TextColor3 = (typeof(cfg.TitleColor) == "Color3") and cfg.TitleColor or KazeLarge.Accent
	local cl = Instance.new("TextLabel", card)
	cl.Size = UDim2.new(0, maxW, 0, cH)
	cl.Position = UDim2.fromOffset(padX, N(12) + tH + N(4))
	cl.BackgroundTransparency = 1
	cl.Text = content
	cl.Font = Enum.Font.GothamMedium
	cl.TextSize = TS(12)
	cl.TextWrapped = true
	cl.TextXAlignment = Enum.TextXAlignment.Left
	cl.TextYAlignment = Enum.TextYAlignment.Top
	cl.TextColor3 = C.Muted
	local track = Instance.new("Frame", card)
	track.Size = UDim2.new(1, N(-32), 0, TH(3))
	track.Position = U2(0, 16, 1, -6)
	track.BackgroundColor3 = C.Line
	track.BorderSizePixel = 0
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local bar = Instance.new("Frame", track)
	bar.Size = UDim2.new(1, 0, 1, 0)
	bar.BackgroundColor3 = KazeLarge.Accent
	bar.BorderSizePixel = 0
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	local eh = TweenService:Create(holder, T_NOTIF_HOLDER_IN, { Size = UDim2.new(1, 0, 0, holderH) })
	local ef = TweenService:Create(card, T_NOTIF_IN, { Position = U2(0, 12, 0, 10) })
	eh:Play() ef:Play()
	local dismissing, destroyed = false, false
	local autoThread, pTween, oTween, sTween, oConn, sConn
	local entry = {}
	local function dismiss()
		if dismissing or destroyed then return end
		dismissing = true
		oTween = TweenService:Create(card, T_NOTIF_OUT, { Position = UDim2.new(1.3, 0, 0, N(10)) })
		oConn = oTween.Completed:Connect(function()
			if oConn then oConn:Disconnect() oConn = nil end
			if destroyed then return end
			sTween = TweenService:Create(holder, T_NOTIF_SHRINK, { Size = UDim2.new(1, 0, 0, 0) })
			sConn = sTween.Completed:Connect(function()
				if sConn then sConn:Disconnect() sConn = nil end
				if holder.Parent then holder:Destroy() end
			end)
			sTween:Play()
		end)
		oTween:Play()
	end
	entry.Dismiss = dismiss
	close.MouseButton1Click:Connect(dismiss)
	pTween = TweenService:Create(bar, LinearInfo(duration), { Size = UDim2.new(0, 0, 1, 0) })
	pTween:Play()
	autoThread = task.delay(duration, function() autoThread = nil if not dismissing then dismiss() end end)
	holder.Destroying:Connect(function()
		destroyed = true dismissing = true
		if autoThread then pcall(task.cancel, autoThread) autoThread = nil end
		if oConn then oConn:Disconnect() oConn = nil end
		if sConn then sConn:Disconnect() sConn = nil end
		eh:Cancel() ef:Cancel()
		if pTween then pTween:Cancel() pTween = nil end
		if oTween then oTween:Cancel() oTween = nil end
		if sTween then sTween:Cancel() sTween = nil end
		for i = #ActiveNotifs, 1, -1 do
			if ActiveNotifs[i] == entry then table.remove(ActiveNotifs, i) break end
		end
	end)
	table.insert(ActiveNotifs, entry)
	while #ActiveNotifs > MAX_NOTIFS do
		local old = table.remove(ActiveNotifs, 1)
		if old and old.Dismiss then old.Dismiss() end
	end
	return { Dismiss = dismiss }
end

local CFG_FOLDER = "KazeLargeConfigs"
local function CfgPath(n)
	local safe = string.gsub(tostring(n or ""), "[^%w%-%_ ]", "_")
	return CFG_FOLDER .. "/" .. safe .. ".json"
end
function KazeLarge:ListConfigs()
	local list = {}
	if type(listfiles) == "function" then
		local ok, files = pcall(listfiles, CFG_FOLDER)
		if ok and type(files) == "table" then
			for _, f in ipairs(files) do
				local fn = string.match(tostring(f), "([^/\\]+)$") or tostring(f)
				local nm = string.match(fn, "^(.+)%.json$")
				if nm then table.insert(list, nm) end
			end
		end
	end
	return list
end
function KazeLarge:SaveConfig(name)
	name = tostring(name or "")
	if name == "" then self:Notify({ Title = "Config System", Content = "Config name cannot be empty.", Duration = 3 }) return false end
	if type(writefile) ~= "function" or type(makefolder) ~= "function" then self:Notify({ Title = "Config Error", Content = "Executor doesn't support file writes.", Duration = 3 }) return false end
	local data = {}
	for flag, obj in pairs(self.Flags) do
		local ok, v = pcall(obj.Get)
		if ok then data[flag] = v end
	end
	local okEnc, enc = pcall(HttpService.JSONEncode, HttpService, data)
	if not okEnc then self:Notify({ Title = "Config Error", Content = "Failed to encode settings.", Duration = 3 }) return false end
	pcall(function() if type(isfolder) == "function" and not isfolder(CFG_FOLDER) then makefolder(CFG_FOLDER) end end)
	local okWrite = pcall(writefile, CfgPath(name), enc)
	if not okWrite then self:Notify({ Title = "Config Error", Content = "Failed to write config file.", Duration = 3 }) return false end
	self:Notify({ Title = "Config Saved", Content = "Successfully saved '" .. name .. "'.", Duration = 3, Icon = "check" })
	return true
end
function KazeLarge:LoadConfig(name)
	name = tostring(name or "")
	if name == "" then self:Notify({ Title = "Config System", Content = "Config name cannot be empty.", Duration = 3 }) return false end
	if type(readfile) ~= "function" or type(isfile) ~= "function" then self:Notify({ Title = "Config Error", Content = "Executor doesn't support file reads.", Duration = 3 }) return false end
	local path = CfgPath(name)
	if not isfile(path) then self:Notify({ Title = "Config System", Content = "Config '" .. name .. "' not found.", Duration = 3 }) return false end
	local okRead, content = pcall(readfile, path)
	if not okRead or type(content) ~= "string" then return false end
	local okDec, dec = pcall(HttpService.JSONDecode, HttpService, content)
	if not okDec or type(dec) ~= "table" then return false end
	local applied = 0
	for flag, val in pairs(dec) do
		local entry = self.Flags[flag]
		if entry and pcall(entry.Set, val) then applied += 1 end
	end
	self:Notify({ Title = "Config Loaded", Content = "Applied " .. applied .. " values from '" .. name .. "'.", Duration = 3, Icon = "check" })
	return true
end
function KazeLarge:DeleteConfig(name)
	name = tostring(name or "")
	if name == "" then return false end
	if type(delfile) ~= "function" or type(isfile) ~= "function" then self:Notify({ Title = "Config Error", Content = "Executor doesn't support file deletion.", Duration = 3 }) return false end
	local path = CfgPath(name)
	if isfile(path) then
		pcall(delfile, path)
		self:Notify({ Title = "Config System", Content = "Deleted '" .. name .. "'.", Duration = 3 })
		return true
	end
	return false
end

function KazeLarge:CreateWindow(cfg)
	cfg = cfg or {}
	local titleStr = tostring(cfg.Title or "KAZE•UI")
	local verStr = tostring(cfg.Version or "v4.0.0")
	local subStr = tostring(cfg.Subtitle or "Large")
	local exitTitle = cfg.ExitTitle and tostring(cfg.ExitTitle) or nil
	local accent = typeof(cfg.Glow) == "Color3" and cfg.Glow or self.Accent
	self.Accent = accent

	local MARGIN = N(12)
	local TOP_SAFE = N(66)
	local TOP_H = N(54)
	local SIDEBAR = N(200)
	local PAD = N(16)
	local SEARCH_H = N(44)
	local DOT = N(24)
	local COL_GAP = N(14)

	local normalW, normalH = N(DESIGN_W), N(DESIGN_H)
	local posX, posY = 0, 0
	local currentW, currentH = normalW, normalH
	local maximized, minimized = false, false
	local geoTween = nil
	local relayoutFns = {}
	local visualRefreshFns = {}
	local accentCallbacks = {}

	local function addAccentListener(fn)
		table.insert(accentCallbacks, fn)
		return fn
	end
	local function removeAccentListener(fn)
		for i = #accentCallbacks, 1, -1 do
			if accentCallbacks[i] == fn then table.remove(accentCallbacks, i) break end
		end
	end
	local function setAccent(col)
		if typeof(col) ~= "Color3" then return end
		KazeLarge.Accent = col
		for _, fn in ipairs(accentCallbacks) do pcall(fn, col) end
	end
	table.insert(KazeLarge._AccentSetters, setAccent)

	local function RefreshVisuals()
		for _, fn in ipairs(visualRefreshFns) do pcall(fn) end
	end

	local outer = Instance.new("Frame")
	outer.Name = "KazeLargeFrame"
	outer.AnchorPoint = Vector2.new(0, 0)
	outer.BackgroundColor3 = C.Window
	outer.BorderSizePixel = 0
	outer.ClipsDescendants = true
	outer.Parent = ScreenGui
	Instance.new("UICorner", outer).CornerRadius = UD(0, 18)
	local stroke = Instance.new("UIStroke", outer)
	stroke.Thickness = TH(2)
	stroke.Color = Color3.new(1, 1, 1)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	local grad = Instance.new("UIGradient", stroke)
	grad.Rotation = 35
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.Cyan),
		ColorSequenceKeypoint.new(0.45, C.Blue),
		ColorSequenceKeypoint.new(0.75, C.Purple),
		ColorSequenceKeypoint.new(1, C.Magenta),
	})

	local function relayoutAll()
		for _, fn in ipairs(relayoutFns) do pcall(fn) end
	end
	local function clampPosition(x, y, w, h, vp)
		local minX = math.min(0, vp.X - w)
		local maxX = math.max(0, vp.X - w)
		local minY = math.min(TOP_SAFE, vp.Y - h)
		local maxY = math.max(TOP_SAFE, vp.Y - h)
		return math.clamp(x, minX, maxX), math.clamp(y, minY, maxY)
	end
	local function computeGeometry()
		local vp = Viewport()
		local maxW = math.max(200, vp.X - MARGIN * 2)
		local maxH = math.max(160, vp.Y - TOP_SAFE - MARGIN)
		if maximized then return maxW, maxH, MARGIN, TOP_SAFE end
		local w = math.min(normalW, maxW)
		local h = math.min(normalH, maxH)
		local x, y = clampPosition(posX, posY, w, h, vp)
		return w, h, x, y
	end
	local function applyGeometry(animate)
		local w, h, x, y = computeGeometry()
		if not maximized then posX, posY = x, y end
		currentW, currentH = w, h
		if geoTween then geoTween:Cancel() geoTween = nil end
		if animate then
			geoTween = TweenService:Create(outer, T_GEO, { Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y) })
			geoTween:Play()
		else
			outer.Size = UDim2.fromOffset(w, h)
			outer.Position = UDim2.fromOffset(x, y)
		end
		relayoutAll()
	end
	do
		local vp = Viewport()
		local w = math.min(normalW, vp.X - MARGIN * 2)
		local h = math.min(normalH, vp.Y - TOP_SAFE - MARGIN)
		posX = math.floor((vp.X - w) / 2)
		posY = math.max(TOP_SAFE, math.floor((vp.Y - h) / 2))
	end
	applyGeometry(false)

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, TOP_H)
	topBar.BackgroundTransparency = 1
	topBar.Parent = outer
	local leftCluster = Instance.new("Frame")
	leftCluster.AnchorPoint = Vector2.new(0, 0.5)
	leftCluster.Position = U2(0, 18, 0.5, 0)
	leftCluster.Size = U2(0, 0, 1, -8)
	leftCluster.AutomaticSize = Enum.AutomaticSize.X
	leftCluster.BackgroundTransparency = 1
	leftCluster.Parent = topBar
	local ll = Instance.new("UIListLayout", leftCluster)
	ll.FillDirection = Enum.FillDirection.Horizontal
	ll.VerticalAlignment = Enum.VerticalAlignment.Center
	ll.SortOrder = Enum.SortOrder.LayoutOrder
	ll.Padding = UD(0, 10)
	local brand = Instance.new("TextLabel")
	brand.Size = U2(0, 0, 1, 0)
	brand.AutomaticSize = Enum.AutomaticSize.X
	brand.BackgroundTransparency = 1
	brand.Font = Enum.Font.GothamBlack
	brand.TextSize = TS(17)
	brand.RichText = true
	brand.TextXAlignment = Enum.TextXAlignment.Left
	brand.TextYAlignment = Enum.TextYAlignment.Center
	brand.TextColor3 = C.Text
	brand.LayoutOrder = 1
	brand.Parent = leftCluster
	local function buildBrand(col)
		local hex = "#" .. col:ToHex()
		local parts = string.split(titleStr, "•")
		if #parts >= 2 then
			return "<i>" .. parts[1] .. '</i><font color="' .. hex .. '">•</font><i>' .. table.concat(parts, "•", 2) .. "</i>"
		end
		return "<i>" .. titleStr .. "</i>"
	end
	brand.Text = buildBrand(accent)
	addAccentListener(function(c) if typeof(c) == "Color3" then brand.Text = buildBrand(c) end end)
	local ver = Instance.new("TextLabel")
	ver.Size = U2(0, 0, 1, 0)
	ver.AutomaticSize = Enum.AutomaticSize.X
	ver.BackgroundTransparency = 1
	ver.Font = Enum.Font.GothamMedium
	ver.TextSize = TS(13)
	ver.TextXAlignment = Enum.TextXAlignment.Left
	ver.TextYAlignment = Enum.TextYAlignment.Center
	ver.TextColor3 = C.Dim
	ver.Text = subStr .. " · " .. verStr
	ver.LayoutOrder = 2
	ver.Parent = leftCluster

	local rightCluster = Instance.new("Frame")
	rightCluster.AnchorPoint = Vector2.new(1, 0.5)
	rightCluster.Position = U2(1, -16, 0.5, 0)
	rightCluster.Size = U2(0, 0, 1, -8)
	rightCluster.AutomaticSize = Enum.AutomaticSize.X
	rightCluster.BackgroundTransparency = 1
	rightCluster.Parent = topBar
	local rl = Instance.new("UIListLayout", rightCluster)
	rl.FillDirection = Enum.FillDirection.Horizontal
	rl.VerticalAlignment = Enum.VerticalAlignment.Center
	rl.SortOrder = Enum.SortOrder.LayoutOrder
	rl.Padding = UD(0, 10)
	local DIM_HEX = "#" .. C.Dim:ToHex()
	local function buildStat(name, value, col)
		return '<font color="' .. DIM_HEX .. '">' .. name .. '</font> <font color="#' .. col:ToHex() .. '">' .. value .. "</font>"
	end
	local function makeStatLabel(order)
		local l = Instance.new("TextLabel")
		l.Size = U2(0, 0, 1, 0)
		l.AutomaticSize = Enum.AutomaticSize.X
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamMedium
		l.TextSize = TS(13)
		l.RichText = true
		l.TextXAlignment = Enum.TextXAlignment.Right
		l.TextYAlignment = Enum.TextYAlignment.Center
		l.LayoutOrder = order
		l.Parent = rightCluster
		return l
	end
	local fpsStat = makeStatLabel(1)
	local pingStat = makeStatLabel(2)
	fpsStat.Text = buildStat("FPS", "60", C.Green)
	pingStat.Text = buildStat("Ping", "32ms", C.Green)
	local function trafficDot(order, color, hoverColor)
		local b = Instance.new("TextButton")
		b.Size = U2(0, DOT, 0, DOT)
		b.BackgroundColor3 = color
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = false
		b.LayoutOrder = order
		b.Parent = rightCluster
		Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
		local inner = Instance.new("UIStroke", b)
		inner.Thickness = TH(1)
		inner.Color = Color3.fromRGB(20, 20, 22)
		b.MouseEnter:Connect(function() TweenService:Create(b, T_FAST, { BackgroundColor3 = hoverColor, Size = U2(0, DOT + 3, 0, DOT + 3) }):Play() end)
		b.MouseLeave:Connect(function() TweenService:Create(b, T_FAST, { BackgroundColor3 = color, Size = U2(0, DOT, 0, DOT) }):Play() end)
		return b
	end
	local bGreen = trafficDot(3, C.Green, Color3.fromRGB(134, 239, 172))
	local bYellow = trafficDot(4, C.Amber, Color3.fromRGB(250, 204, 21))
	local bRed = trafficDot(5, C.Red, Color3.fromRGB(252, 105, 105))
	local topDiv = Instance.new("Frame")
	topDiv.Size = UDim2.new(1, 0, 0, TH(1))
	topDiv.Position = UDim2.new(0, 0, 1, -TH(1))
	topDiv.BackgroundColor3 = C.LineSoft
	topDiv.BorderSizePixel = 0
	topDiv.Parent = topBar

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, 0, 1, -TOP_H)
	body.Position = UDim2.fromOffset(0, TOP_H)
	body.BackgroundTransparency = 1
	body.Parent = outer
	local sidebar = Instance.new("Frame")
	sidebar.Size = UDim2.new(0, SIDEBAR, 1, 0)
	sidebar.BackgroundTransparency = 1
	sidebar.Parent = body
	local sideDiv = Instance.new("Frame")
	sideDiv.Size = UDim2.new(0, TH(1), 1, 0)
	sideDiv.Position = UDim2.new(1, -TH(1), 0, 0)
	sideDiv.BackgroundColor3 = C.LineSoft
	sideDiv.BorderSizePixel = 0
	sideDiv.Parent = sidebar
	local tabList = Instance.new("ScrollingFrame")
	tabList.Size = U2(1, -16, 1, -20)
	tabList.Position = U2(0, 8, 0, 10)
	tabList.BackgroundTransparency = 1
	tabList.BorderSizePixel = 0
	tabList.ScrollBarThickness = TH(2)
	tabList.ScrollBarImageColor3 = C.Line
	tabList.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabList.Parent = sidebar
	local tabLayout = Instance.new("UIListLayout", tabList)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Padding = UD(0, 4)

	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, -SIDEBAR, 1, 0)
	content.Position = UDim2.fromOffset(SIDEBAR, 0)
	content.BackgroundTransparency = 1
	content.Parent = body

	local search = Instance.new("Frame")
	search.Size = U2(1, -PAD * 2, 0, SEARCH_H)
	search.Position = U2(0, PAD, 0, N(14))
	search.BackgroundColor3 = C.Card
	search.BorderSizePixel = 0
	search.Parent = content
	Instance.new("UICorner", search).CornerRadius = UD(0, 12)
	local seSt = Instance.new("UIStroke", search)
	seSt.Thickness = TH(1)
	seSt.Color = C.LineSoft
	local seIcon = Instance.new("ImageLabel")
	seIcon.Size = U2(0, 16, 0, 16)
	seIcon.Position = U2(0, 14, 0.5, -8)
	seIcon.BackgroundTransparency = 1
	seIcon.Image = ResolveIcon("search")
	seIcon.ImageColor3 = C.Dim
	seIcon.ScaleType = Enum.ScaleType.Fit
	seIcon.Parent = search
	local searchBox = Instance.new("TextBox")
	searchBox.Size = U2(1, -68, 1, 0)
	searchBox.Position = U2(0, 40, 0, 0)
	searchBox.BackgroundTransparency = 1
	searchBox.Font = Enum.Font.GothamMedium
	searchBox.TextSize = TS(13)
	searchBox.TextColor3 = C.Text
	searchBox.PlaceholderColor3 = C.Dim
	searchBox.PlaceholderText = "Filter modules..."
	searchBox.Text = ""
	searchBox.ClearTextOnFocus = false
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.Parent = search
	local clearSearchBtn = Instance.new("TextButton")
	clearSearchBtn.Size = U2(0, 24, 0, 24)
	clearSearchBtn.AnchorPoint = Vector2.new(1, 0.5)
	clearSearchBtn.Position = U2(1, -10, 0.5, 0)
	clearSearchBtn.BackgroundTransparency = 1
	clearSearchBtn.Text = "×"
	clearSearchBtn.Font = Enum.Font.GothamBold
	clearSearchBtn.TextSize = TS(16)
	clearSearchBtn.TextColor3 = C.Dim
	clearSearchBtn.Visible = false
	clearSearchBtn.Parent = search
	clearSearchBtn.MouseButton1Click:Connect(function()
		searchBox.Text = ""
		clearSearchBtn.Visible = false
	end)

	local pagesTop = N(14) + SEARCH_H + N(12)
	local pagesHolder = Instance.new("Frame")
	pagesHolder.Size = UDim2.new(1, 0, 1, -(pagesTop + N(14)))
	pagesHolder.Position = UDim2.fromOffset(0, pagesTop)
	pagesHolder.BackgroundTransparency = 1
	pagesHolder.ClipsDescendants = true
	pagesHolder.Parent = content

	-- Resizable Kaze Open Button
	local obCfg = type(cfg.OpenButton) == "table" and cfg.OpenButton or {}
	local miniSizePx = math.clamp(tonumber(obCfg.SizePx or obCfg.Size) or 44, 30, 96)
	local miniW = N(miniSizePx)
	local miniBtn = Instance.new("TextButton")
	miniBtn.Name = "KazeOpenButton"
	miniBtn.Size = UDim2.fromOffset(miniW, miniW)
	miniBtn.Position = obCfg.Position or U2(0, 16, 0, TOP_SAFE + 12)
	miniBtn.BackgroundColor3 = C.Card
	miniBtn.BackgroundTransparency = 0.08
	miniBtn.BorderSizePixel = 0
	miniBtn.Text = ""
	miniBtn.AutoButtonColor = false
	miniBtn.Visible = true
	miniBtn.ZIndex = 999
	miniBtn.Parent = OpenButtonGui
	local miniCorner = Instance.new("UICorner", miniBtn)
	local miniIcon = Instance.new("ImageLabel")
	miniIcon.Size = UDim2.new(0.56, 0, 0.56, 0)
	miniIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	miniIcon.Position = UDim2.fromScale(0.5, 0.5)
	miniIcon.BackgroundTransparency = 1
	miniIcon.ScaleType = Enum.ScaleType.Fit
	miniIcon.Image = ResolveIcon(obCfg.Icon or cfg.Icon or "sparkles")
	miniIcon.ImageColor3 = C.Text
	miniIcon.ZIndex = 1000
	miniIcon.Parent = miniBtn
	local miniStroke = Instance.new("UIStroke", miniBtn)
	miniStroke.Thickness = TH(2)
	miniStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	miniStroke.Color = accent
	addAccentListener(function(c) if typeof(c) == "Color3" then miniStroke.Color = c end end)
	local function applyOpenButtonShape()
		if tostring(obCfg.Shape or "Circle"):lower() == "square" then
			miniCorner.CornerRadius = UDim.new(0, math.max(N(8), math.floor(miniW * 0.22)))
		else
			miniCorner.CornerRadius = UDim.new(1, 0)
		end
	end
	local function setOpenButtonSize(px)
		miniSizePx = math.clamp(tonumber(px) or 44, 30, 96)
		miniW = N(miniSizePx)
		miniBtn.Size = UDim2.fromOffset(miniW, miniW)
		applyOpenButtonShape()
	end
	applyOpenButtonShape()

	local hideDelayThread = nil
	local function cancelHideThread()
		if hideDelayThread then pcall(task.cancel, hideDelayThread) hideDelayThread = nil end
	end
	local function minimizeWindow()
		if minimized then return end
		minimized = true
		cancelHideThread()
		local w, h, x, y = computeGeometry()
		if geoTween then geoTween:Cancel() geoTween = nil end
		geoTween = TweenService:Create(outer, T_GEO, {
			Size = UDim2.fromOffset(w, TOP_H),
			Position = UDim2.fromOffset(x, y + math.floor((h - TOP_H) / 2)),
		})
		geoTween:Play()
		hideDelayThread = task.delay(T_GEO.Time + 0.02, function()
			hideDelayThread = nil
			if minimized then outer.Visible = false end
		end)
	end
	local function restoreWindow(animate)
		if animate == nil then animate = true end
		minimized = false
		cancelHideThread()
		outer.Visible = true
		local w, h, x, y = computeGeometry()
		outer.Size = UDim2.fromOffset(w, TOP_H)
		outer.Position = UDim2.fromOffset(x, y + math.floor((h - TOP_H) / 2))
		applyGeometry(animate)
		RefreshVisuals()
	end
	bYellow.MouseButton1Click:Connect(function()
		if minimized then restoreWindow(true) else minimizeWindow() end
	end)
	bGreen.MouseButton1Click:Connect(function()
		maximized = not maximized
		restoreWindow(true)
	end)

	local viewportConn, cameraConn = nil, nil
	local function destroyAll()
		cancelHideThread()
		ForceUnlockCamera()
		if cameraLockWatchdogConn then cameraLockWatchdogConn:Disconnect() end
		if cameraLockFocusConn then cameraLockFocusConn:Disconnect() end
		if viewportConn then viewportConn:Disconnect() end
		if cameraConn then cameraConn:Disconnect() end
		for i = #KazeLarge._AccentSetters, 1, -1 do
			if KazeLarge._AccentSetters[i] == setAccent then table.remove(KazeLarge._AccentSetters, i) break end
		end
		for i = #KazeLarge._Windows, 1, -1 do
			if KazeLarge._Windows[i] and KazeLarge._Windows[i].Frame == outer then table.remove(KazeLarge._Windows, i) break end
		end
		ScreenGui:Destroy()
		OpenButtonGui:Destroy()
		NotifGui:Destroy()
	end

	local confirmOpen = false
	if exitTitle then
		local InteractionBlocker = Instance.new("TextButton")
		InteractionBlocker.Size = UDim2.fromScale(1, 1)
		InteractionBlocker.BackgroundColor3 = Color3.new(0, 0, 0)
		InteractionBlocker.BackgroundTransparency = 1
		InteractionBlocker.BorderSizePixel = 0
		InteractionBlocker.Text = ""
		InteractionBlocker.AutoButtonColor = false
		InteractionBlocker.Active = true
		InteractionBlocker.Visible = false
		InteractionBlocker.ZIndex = 100
		InteractionBlocker.Parent = outer
		Instance.new("UICorner", InteractionBlocker).CornerRadius = UD(0, 18)
		local function ShowCloseConfirm()
			if confirmOpen then return end
			confirmOpen = true
			InteractionBlocker.Visible = true
			TweenService:Create(InteractionBlocker, T_FAST, { BackgroundTransparency = 0.65 }):Play()
			local dlg = Instance.new("Frame")
			dlg.AnchorPoint = Vector2.new(0.5, 0.5)
			dlg.Position = UDim2.fromScale(0.5, 0.45)
			dlg.Size = U2(0, 340, 0, 158)
			dlg.BackgroundColor3 = C.Card
			dlg.BorderSizePixel = 0
			dlg.ZIndex = 101
			dlg.Active = true
			dlg.Parent = outer
			Instance.new("UICorner", dlg).CornerRadius = UD(0, 14)
			local dSt = Instance.new("UIStroke", dlg)
			dSt.Thickness = TH(1.5)
			dSt.Color = C.Red
			local dTitle = Instance.new("TextLabel", dlg)
			dTitle.Size = UDim2.new(1, -40, 0, 22)
			dTitle.Position = U2(0, 20, 0, 24)
			dTitle.BackgroundTransparency = 1
			dTitle.Text = exitTitle
			dTitle.Font = Enum.Font.GothamBold
			dTitle.TextSize = TS(15)
			dTitle.TextColor3 = C.Red
			dTitle.ZIndex = 102
			local dBody = Instance.new("TextLabel", dlg)
			dBody.Size = UDim2.new(1, -40, 0, 32)
			dBody.Position = U2(0, 20, 0, 54)
			dBody.BackgroundTransparency = 1
			dBody.Text = "This closes the interface and unloads every element."
			dBody.Font = Enum.Font.GothamMedium
			dBody.TextSize = TS(12)
			dBody.TextColor3 = C.Muted
			dBody.TextWrapped = true
			dBody.ZIndex = 102
			local btnRow = Instance.new("Frame", dlg)
			btnRow.Size = UDim2.new(1, -40, 0, 34)
			btnRow.Position = U2(0, 20, 1, -46)
			btnRow.BackgroundTransparency = 1
			btnRow.ZIndex = 102
			local brl = Instance.new("UIListLayout", btnRow)
			brl.FillDirection = Enum.FillDirection.Horizontal
			brl.HorizontalAlignment = Enum.HorizontalAlignment.Center
			brl.Padding = UD(0, 10)
			local cancelBtn = Instance.new("TextButton", btnRow)
			cancelBtn.Size = U2(0, 120, 0, 34)
			cancelBtn.BackgroundColor3 = C.CardHi
			cancelBtn.Text = "Cancel"
			cancelBtn.Font = Enum.Font.GothamBold
			cancelBtn.TextSize = TS(12)
			cancelBtn.TextColor3 = C.Text
			cancelBtn.ZIndex = 103
			Instance.new("UICorner", cancelBtn).CornerRadius = UD(0, 10)
			local confirmBtn = Instance.new("TextButton", btnRow)
			confirmBtn.Size = U2(0, 120, 0, 34)
			confirmBtn.BackgroundColor3 = C.Red
			confirmBtn.Text = "Exit"
			confirmBtn.Font = Enum.Font.GothamBold
			confirmBtn.TextSize = TS(12)
			confirmBtn.TextColor3 = Color3.new(1, 1, 1)
			confirmBtn.ZIndex = 103
			Instance.new("UICorner", confirmBtn).CornerRadius = UD(0, 10)
			TweenService:Create(dlg, T_SPRING, { Position = UDim2.fromScale(0.5, 0.5) }):Play()
			local closing = false
			local function closeDialog()
				if closing then return end
				closing = true
				TweenService:Create(InteractionBlocker, T_FAST, { BackgroundTransparency = 1 }):Play()
				task.delay(0.12, function()
					if dlg.Parent then dlg:Destroy() end
					InteractionBlocker.Visible = false
					confirmOpen = false
				end)
			end
			cancelBtn.MouseButton1Click:Connect(closeDialog)
			confirmBtn.MouseButton1Click:Connect(destroyAll)
		end
		bRed.MouseButton1Click:Connect(ShowCloseConfirm)
	else
		bRed.MouseButton1Click:Connect(minimizeWindow)
	end

	do
		local dragging, dragStart, startPos = false, nil, nil
		local moveConn, endConn
		local function stop()
			dragging = false
			if moveConn then moveConn:Disconnect() moveConn = nil end
			if endConn then endConn:Disconnect() endConn = nil end
			UnlockCamera()
		end
		topBar.Active = true
		topBar.InputBegan:Connect(function(input)
			if maximized or minimized or confirmOpen then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				stop()
				dragging = true
				dragStart = input.Position
				startPos = Vector2.new(posX, posY)
				LockCamera()
				moveConn = UIS.InputChanged:Connect(function(ch)
					if not dragging then return end
					if ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch then
						local d = ch.Position - dragStart
						local vp = Viewport()
						local w, h = outer.Size.X.Offset, outer.Size.Y.Offset
						posX, posY = clampPosition(math.floor(startPos.X + d.X + 0.5), math.floor(startPos.Y + d.Y + 0.5), w, h, vp)
						outer.Position = UDim2.fromOffset(posX, posY)
					end
				end)
				endConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then stop() end
				end)
			end
		end)
		topBar.Destroying:Connect(stop)
	end

	do
		local dragInput, dragStart, startPos, moved = nil, nil, nil, false
		local moveConn, endConn
		local function stop()
			if moveConn then moveConn:Disconnect() moveConn = nil end
			if endConn then endConn:Disconnect() endConn = nil end
		end
		miniBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				stop()
				dragInput = input
				dragStart = input.Position
				startPos = miniBtn.Position
				moved = false
				moveConn = UIS.InputChanged:Connect(function(ch)
					if dragInput and ch == dragInput then
						local d = ch.Position - dragStart
						if moved or d.Magnitude > 8 then
							moved = true
							local vp = Viewport()
							local nx = math.clamp(math.floor(startPos.X.Offset + d.X + 0.5), MARGIN, math.max(MARGIN, vp.X - miniW - MARGIN))
							local ny = math.clamp(math.floor(startPos.Y.Offset + d.Y + 0.5), TOP_SAFE, math.max(TOP_SAFE, vp.Y - miniW - MARGIN))
							miniBtn.Position = UDim2.fromOffset(nx, ny)
						end
					end
				end)
				endConn = UIS.InputEnded:Connect(function(ended)
					if dragInput and ended == dragInput then
						local wasMoved = moved
						stop()
						dragInput = nil
						if not wasMoved then
							if minimized then restoreWindow(true) else minimizeWindow() end
						end
						task.delay(0.08, function() moved = false end)
					end
				end)
			end
		end)
		miniBtn.Destroying:Connect(stop)
	end

	local resizeHandle = Instance.new("ImageLabel")
	resizeHandle.Size = U2(0, 22, 0, 22)
	resizeHandle.Position = U2(1, -20, 1, -20)
	resizeHandle.BackgroundTransparency = 1
	resizeHandle.Image = RESIZE_ICON
	resizeHandle.ImageColor3 = C.Dim
	resizeHandle.Active = true
	resizeHandle.ZIndex = 60
	resizeHandle.Parent = outer
	resizeHandle.MouseEnter:Connect(function()
		if not maximized then TweenService:Create(resizeHandle, T_FAST, { ImageColor3 = KazeLarge.Accent }):Play() end
	end)
	resizeHandle.MouseLeave:Connect(function()
		TweenService:Create(resizeHandle, T_FAST, { ImageColor3 = C.Dim }):Play()
	end)
	local minRW = math.max(N(320), tonumber(cfg.MinWidth) or 0)
	local minRH = math.max(N(240), tonumber(cfg.MinHeight) or 0)
	do
		local rInput, rStart, rSize, rMove, rEnd
		local function stopResize()
			rInput = nil
			if rMove then rMove:Disconnect() rMove = nil end
			if rEnd then rEnd:Disconnect() rEnd = nil end
			UnlockCamera()
		end
		resizeHandle.InputBegan:Connect(function(input)
			if maximized or minimized or confirmOpen then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				stopResize()
				rInput = input
				rStart = input.Position
				rSize = Vector2.new(normalW, normalH)
				LockCamera()
				rMove = UIS.InputChanged:Connect(function(ch)
					if rInput and ch == rInput and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
						local d = ch.Position - rStart
						local vp = Viewport()
						local maxW = math.max(minRW, vp.X - MARGIN * 2)
						local maxH = math.max(minRH, vp.Y - TOP_SAFE - MARGIN)
						if tonumber(cfg.MaxWidth) then maxW = math.min(maxW, tonumber(cfg.MaxWidth)) end
						if tonumber(cfg.MaxHeight) then maxH = math.min(maxH, tonumber(cfg.MaxHeight)) end
						normalW = math.clamp(math.floor(rSize.X + d.X + 0.5), minRW, maxW)
						normalH = math.clamp(math.floor(rSize.Y + d.Y + 0.5), minRH, maxH)
						applyGeometry(false)
					end
				end)
				rEnd = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then stopResize() end
				end)
			end
		end)
		resizeHandle.Destroying:Connect(stopResize)
	end

	local tabs = {}
	local activeTab = nil
	local function paintTab(t, on)
		t.Page.Visible = on
		t.Btn.BackgroundColor3 = on and Color3.fromRGB(19, 26, 43) or C.Window
		t.Btn.BackgroundTransparency = on and 0 or 1
		t.Indicator.Visible = on
		t.Indicator.BackgroundColor3 = KazeLarge.Accent
		t.Label.TextColor3 = on and C.Text or C.Muted
		t.Label.Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium
		t.Icon.ImageColor3 = on and KazeLarge.Accent or C.Dim
		if t.BadgeFrame then t.BadgeFrame.BackgroundColor3 = KazeLarge.Accent end
	end
	local function selectTab(tabObj)
		if activeTab == tabObj then return end
		activeTab = tabObj
		for _, t in ipairs(tabs) do paintTab(t, t == tabObj) end
	end
	addAccentListener(function()
		for _, t in ipairs(tabs) do paintTab(t, t == activeTab) end
	end)
	table.insert(visualRefreshFns, function()
		for _, t in ipairs(tabs) do paintTab(t, t == activeTab) end
	end)

	local winApi = {
		ScreenGui = ScreenGui,
		OpenButtonGui = OpenButtonGui,
		OpenButton = miniBtn,
		Frame = outer,
		Minimize = function() minimizeWindow() end,
		Show = function() restoreWindow(true) end,
		ToggleVisible = function() if minimized then restoreWindow(true) else minimizeWindow() end end,
		SetOpenButtonSize = function(_, px) setOpenButtonSize(px) end,
		SetStatus = function() end,
		SetAccent = function(_, col) setAccent(col) end,
		Notify = function(_, nCfg) return KazeLarge:Notify(nCfg) end,
		SaveConfig = function(_, n) return KazeLarge:SaveConfig(n) end,
		LoadConfig = function(_, n) return KazeLarge:LoadConfig(n) end,
		SetTelemetryVisible = function(_, v)
			local on = v ~= false
			fpsStat.Visible = on
			pingStat.Visible = on
		end,
		Destroy = destroyAll,
	}
	table.insert(KazeLarge._Windows, winApi)

	function winApi:Tab(tCfg)
		if type(tCfg) == "string" then tCfg = { Title = tCfg } end
		tCfg = tCfg or {}
		local tTitle = tostring(tCfg.Title or "Tab")
		local tIcon = tCfg.Icon or "circle"
		local btn = Instance.new("TextButton")
		btn.Size = U2(1, 0, 0, 42)
		btn.BackgroundColor3 = C.Window
		btn.BackgroundTransparency = 1
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.LayoutOrder = #tabs + 1
		btn.Parent = tabList
		Instance.new("UICorner", btn).CornerRadius = UD(0, 10)
		local indicator = Instance.new("Frame")
		indicator.AnchorPoint = Vector2.new(0, 0.5)
		indicator.Size = U2(0, 3, 0, 22)
		indicator.Position = U2(0, 0, 0.5, 0)
		indicator.BackgroundColor3 = KazeLarge.Accent
		indicator.BorderSizePixel = 0
		indicator.Visible = false
		indicator.Parent = btn
		Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)
		local ic = Instance.new("ImageLabel")
		ic.Size = U2(0, 18, 0, 18)
		ic.Position = U2(0, 14, 0.5, -9)
		ic.BackgroundTransparency = 1
		ic.ScaleType = Enum.ScaleType.Fit
		ic.Image = ResolveIcon(tIcon)
		ic.ImageColor3 = C.Dim
		ic.Parent = btn
		local lbl = Instance.new("TextLabel")
		lbl.Size = U2(1, -84, 1, 0)
		lbl.Position = U2(0, 42, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = TS(14)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextWrapped = true
		lbl.TextColor3 = C.Muted
		lbl.Text = tTitle
		lbl.Parent = btn
		local badge, badgeTxt
		local function ensureBadge()
			if badge then return end
			badge = Instance.new("Frame")
			badge.AnchorPoint = Vector2.new(1, 0.5)
			badge.Position = U2(1, -12, 0.5, 0)
			badge.Size = U2(0, 22, 0, 20)
			badge.BackgroundColor3 = KazeLarge.Accent
			badge.BorderSizePixel = 0
			badge.Parent = btn
			Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
			badgeTxt = Instance.new("TextLabel")
			badgeTxt.Size = UDim2.fromScale(1, 1)
			badgeTxt.BackgroundTransparency = 1
			badgeTxt.Font = Enum.Font.GothamBold
			badgeTxt.TextSize = TS(11)
			badgeTxt.TextColor3 = Color3.new(1, 1, 1)
			badgeTxt.Parent = badge
		end
		local page = Instance.new("Frame")
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.Visible = false
		page.Parent = pagesHolder
		local cols = Instance.new("Frame")
		cols.Size = U2(1, -PAD * 2, 1, 0)
		cols.Position = U2(0, PAD, 0, 0)
		cols.BackgroundTransparency = 1
		cols.Parent = page
		local tabObj = { Btn = btn, Indicator = indicator, Icon = ic, Label = lbl, Page = page, Cols = cols, ColFrames = {}, Groups = {}, BadgeFrame = nil }
		function tabObj:SetBadge(v)
			if v == nil or v == false or v == 0 then
				if badge then badge.Visible = false end
				return
			end
			ensureBadge()
			tabObj.BadgeFrame = badge
			badge.BackgroundColor3 = KazeLarge.Accent
			badgeTxt.Text = tostring(v)
			badge.Visible = true
		end
		if tCfg.Badge then tabObj:SetBadge(tCfg.Badge) end
		local function layoutColumns()
			local n = #tabObj.ColFrames
			if n == 0 then return end
			local colsW = math.max(120, currentW - SIDEBAR - PAD * 2)
			local colW = math.floor((colsW - COL_GAP * (n - 1)) / n)
			for i, f in ipairs(tabObj.ColFrames) do
				f.Size = UDim2.new(0, colW, 1, 0)
				f.Position = UDim2.fromOffset((colW + COL_GAP) * (i - 1), 0)
			end
		end
		table.insert(relayoutFns, layoutColumns)
		local function applySearch()
			local rawQ = searchBox.Text
			clearSearchBtn.Visible = rawQ ~= ""
			local q = string.lower(rawQ)
			for _, g in ipairs(tabObj.Groups) do
				local any = false
				for _, e in ipairs(g.Entries) do
					local match = q == "" or (e.Title ~= "" and string.find(e.Title, q, 1, true) ~= nil)
					e.Row.Visible = match
					for _, extra in ipairs(e.Extras or {}) do
						extra.Visible = match and (extra:GetAttribute("KazeOpen") == true)
					end
					if match then any = true end
				end
				g.Card.Visible = any
				if q ~= "" and any and g.IsOpen and (not g.IsOpen()) then g.SetOpen(true, true) end
			end
		end
		searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch)
		tabObj.ApplySearch = applySearch

		local function makeColumn(colTitle)
			local colFrame = Instance.new("Frame")
			colFrame.Size = UDim2.new(0, 100, 1, 0)
			colFrame.BackgroundTransparency = 1
			colFrame.Parent = cols
			table.insert(tabObj.ColFrames, colFrame)
			layoutColumns()
			local scroller = Instance.new("ScrollingFrame")
			scroller.Size = UDim2.fromScale(1, 1)
			scroller.BackgroundTransparency = 1
			scroller.BorderSizePixel = 0
			scroller.ScrollBarThickness = TH(3)
			scroller.ScrollBarImageColor3 = C.Line
			scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
			scroller.AutomaticCanvasSize = Enum.AutomaticSize.None
			scroller.ScrollingEnabled = true
			scroller.Active = true
			scroller.Parent = colFrame
			local pad = Instance.new("UIPadding", scroller)
			pad.PaddingTop = UD(0, 2)
			pad.PaddingBottom = UD(0, 12)
			pad.PaddingLeft = UD(0, 2)
			pad.PaddingRight = UD(0, 6)
			local list = Instance.new("UIListLayout", scroller)
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.Padding = UD(0, 14)
			local function updateCanvas()
				scroller.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + N(18))
			end
			list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
			task.defer(updateCanvas)

			local colApi = {}
			local currentGroup = nil

			local function BuildElements(ctx)
				local contentFrame = ctx.content
				local menuParent = ctx.menuParent
				local register = ctx.register
				local nextOrder = ctx.nextOrder
				local api = {}

				local function newRow(h)
					local row = Instance.new("Frame")
					row.Size = U2(1, 0, 0, h or 46)
					row.BackgroundTransparency = 1
					row.ClipsDescendants = true
					row.LayoutOrder = nextOrder()
					row.Parent = contentFrame
					return row
				end
				local function rowLabel(row, icon, title, reserve)
					local ic2 = Instance.new("ImageLabel")
					ic2.Size = U2(0, 15, 0, 15)
					ic2.Position = U2(0, 16, 0.5, -7)
					ic2.BackgroundTransparency = 1
					ic2.ScaleType = Enum.ScaleType.Fit
					ic2.Image = ResolveIcon(icon or "circle")
					ic2.ImageColor3 = C.Dim
					ic2.Parent = row
					local lb = Instance.new("TextLabel")
					lb.Size = U2(1, -(reserve or 60), 1, 0)
					lb.Position = U2(0, 40, 0, 0)
					lb.BackgroundTransparency = 1
					lb.Font = Enum.Font.GothamMedium
					lb.TextSize = TS(13)
					lb.TextXAlignment = Enum.TextXAlignment.Left
					lb.TextYAlignment = Enum.TextYAlignment.Center
					lb.TextWrapped = true
					lb.TextColor3 = C.Text
					lb.Text = tostring(title or "")
					lb.Parent = row
					return lb
				end

				function api:Toggle(t2)
					t2 = t2 or {}
					local state = t2.Default == true
					local cb = t2.Callback
					local row = newRow(46)
					rowLabel(row, t2.Icon or "toggle-left", t2.Title, 70)
					local pill, _, applyPill = MakePill(row, t2.Mini)
					local function applyState(v, instant)
						state = v and true or false
						applyPill(state, instant)
					end
					applyState(state, true)
					local accFn = addAccentListener(function(c) if state and typeof(c) == "Color3" then pill.BackgroundColor3 = c end end)
					local click = Instance.new("TextButton")
					click.Size = UDim2.fromScale(1, 1)
					click.BackgroundTransparency = 1
					click.Text = ""
					click.Parent = row
					HoverRow(row, click)
					click.MouseButton1Click:Connect(function()
						applyState(not state, false)
						if typeof(cb) == "function" then task.spawn(cb, state) end
					end)
					register(row, t2.Title)
					local a = { Frame = row, GetValue = function() return state end, SetValue = function(_, v)
						applyState(v, false)
						if typeof(cb) == "function" then task.spawn(cb, state) end
					end }
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					RegFlag(t2.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, t2.Flag, row, function() removeAccentListener(accFn) end)
				end

				function api:Slider(sCfg)
					sCfg = sCfg or {}
					local minV = tonumber(sCfg.Min) or 0
					local maxV = tonumber(sCfg.Max) or 100
					if maxV < minV then minV, maxV = maxV, minV end
					local suffix = tostring(sCfg.Suffix or "")
					local cb = sCfg.Callback
					local step = tonumber(sCfg.Increment) or sCfg.Step or 1
					if step <= 0 then step = 1 end
					local dec = math.clamp(math.floor(tonumber(sCfg.Decimals) or 0), 0, 6)
					local function snap(v)
						v = math.clamp(tonumber(v) or minV, minV, maxV)
						v = minV + math.floor((v - minV) / step + 0.5) * step
						v = math.clamp(v, minV, maxV)
						return dec > 0 and tonumber(string.format("%." .. dec .. "f", v)) or v
					end
					local val = snap(sCfg.Default ~= nil and sCfg.Default or minV)
					local row = newRow(46)
					local lbl = rowLabel(row, sCfg.Icon or "sliders-horizontal", sCfg.Title, 250)
					local valLbl = Instance.new("TextLabel")
					valLbl.AnchorPoint = Vector2.new(1, 0.5)
					valLbl.Size = U2(0, 56, 1, 0)
					valLbl.Position = U2(1, -14, 0.5, 0)
					valLbl.BackgroundTransparency = 1
					valLbl.Font = Enum.Font.GothamBold
					valLbl.TextSize = TS(13)
					valLbl.TextXAlignment = Enum.TextXAlignment.Right
					valLbl.TextColor3 = KazeLarge.Accent
					valLbl.Text = tostring(val) .. suffix
					valLbl.Parent = row
					local track = Instance.new("Frame")
					track.AnchorPoint = Vector2.new(0, 0.5)
					track.Position = U2(1, -200, 0.5, 0)
					track.Size = U2(0, 116, 0, 4)
					track.BackgroundColor3 = C.Off
					track.BorderSizePixel = 0
					track.Parent = row
					Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
					local fill = Instance.new("Frame")
					fill.Size = UDim2.new(0, 0, 1, 0)
					fill.BackgroundColor3 = KazeLarge.Accent
					fill.BorderSizePixel = 0
					fill.Parent = track
					Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
					local accFn = addAccentListener(function(c)
						if typeof(c) == "Color3" then
							valLbl.TextColor3 = c
							fill.BackgroundColor3 = c
						end
					end)
					local knob = Instance.new("Frame")
					knob.AnchorPoint = Vector2.new(0.5, 0.5)
					knob.Position = UDim2.new(0, 0, 0.5, 0)
					knob.Size = U2(0, 14, 0, 14)
					knob.BackgroundColor3 = Color3.new(1, 1, 1)
					knob.BorderSizePixel = 0
					knob.Parent = track
					Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
					local kSt = Instance.new("UIStroke", knob)
					kSt.Thickness = TH(2)
					kSt.Color = C.Window
					local function layoutSlider()
						local w = row.AbsoluteSize.X
						if w <= 0 then w = N(320) end
						local lblW = math.max(50, w - N(40) - N(210))
						lbl.Size = UDim2.new(0, lblW, 1, 0)
						local sz = MeasureText(lbl.Text, TS(13), Enum.Font.GothamMedium, lblW)
						row.Size = UDim2.new(1, 0, 0, math.max(N(46), math.ceil(sz.Y) + N(20)))
					end
					layoutSlider()
					table.insert(relayoutFns, layoutSlider)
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
					hit.Size = U2(1, 0, 1, 16)
					hit.Position = U2(0, 0, 0, -8)
					hit.BackgroundTransparency = 1
					hit.Text = ""
					hit.Parent = track
					local dragging, moveConn, endConn = false
					local function stopDrag()
						dragging = false
						SetScrolling(track, true)
						if moveConn then moveConn:Disconnect() moveConn = nil end
						if endConn then endConn:Disconnect() endConn = nil end
						UnlockCamera()
					end
					local function updateFromX(px)
						local w = track.AbsoluteSize.X
						if w <= 0 then return end
						local pct = math.clamp((px - track.AbsolutePosition.X) / w, 0, 1)
						setVal(minV + (maxV - minV) * pct, true)
					end
					hit.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							stopDrag()
							dragging = true
							updateFromX(input.Position.X)
							SetScrolling(track, false)
							LockCamera()
							moveConn = UIS.InputChanged:Connect(function(ch)
								if dragging and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
									updateFromX(ch.Position.X)
								end
							end)
							endConn = input.Changed:Connect(function()
								if input.UserInputState == Enum.UserInputState.End then stopDrag() end
							end)
						end
					end)
					hit.Destroying:Connect(stopDrag)
					register(row, sCfg.Title)
					local a = { Frame = row, GetValue = function() return val end, SetValue = function(_, v) setVal(v, true) end }
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					RegFlag(sCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, sCfg.Flag, row, function()
						removeAccentListener(accFn)
						for i, fn in ipairs(relayoutFns) do
							if fn == layoutSlider then table.remove(relayoutFns, i) break end
						end
					end)
				end

				function api:Stepper(sCfg)
					sCfg = sCfg or {}
					local minV = tonumber(sCfg.Min) or 0
					local maxV = tonumber(sCfg.Max) or 10
					if maxV < minV then minV, maxV = maxV, minV end
					local step = tonumber(sCfg.Step) or 1
					if step <= 0 then step = 1 end
					local suffix = tostring(sCfg.Suffix or "")
					local cb = sCfg.Callback
					local val = math.clamp(tonumber(sCfg.Default) or minV, minV, maxV)
					local row = newRow(46)
					rowLabel(row, sCfg.Icon or "plus-circle", sCfg.Title, 150)
					local valLbl = Instance.new("TextLabel")
					valLbl.AnchorPoint = Vector2.new(1, 0.5)
					valLbl.Size = U2(0, 44, 1, 0)
					valLbl.Position = U2(1, -46, 0.5, 0)
					valLbl.BackgroundTransparency = 1
					valLbl.Font = Enum.Font.GothamBold
					valLbl.TextSize = TS(13)
					valLbl.TextColor3 = KazeLarge.Accent
					valLbl.Text = tostring(val) .. suffix
					valLbl.Parent = row
					local accFn = addAccentListener(function(c) if typeof(c) == "Color3" then valLbl.TextColor3 = c end end)
					local function makeBtn(off, glyph)
						local b = Instance.new("TextButton")
						b.AnchorPoint = Vector2.new(1, 0.5)
						b.Position = U2(1, off, 0.5, 0)
						b.Size = U2(0, 26, 0, 26)
						b.BackgroundColor3 = C.CardHi
						b.Text = glyph
						b.Font = Enum.Font.GothamBold
						b.TextSize = TS(14)
						b.TextColor3 = C.Text
						b.AutoButtonColor = false
						b.Parent = row
						Instance.new("UICorner", b).CornerRadius = UD(0, 8)
						return b
					end
					local minus = makeBtn(-96, "-")
					local plus = makeBtn(-14, "+")
					local function setVal(v, fire)
						val = math.clamp(v, minV, maxV)
						valLbl.Text = tostring(val) .. suffix
						if fire and typeof(cb) == "function" then task.spawn(cb, val) end
					end
					minus.MouseButton1Click:Connect(function() setVal(val - step, true) end)
					plus.MouseButton1Click:Connect(function() setVal(val + step, true) end)
					register(row, sCfg.Title)
					local a = { Frame = row, GetValue = function() return val end, SetValue = function(_, v) setVal(tonumber(v) or minV, true) end }
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					RegFlag(sCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, sCfg.Flag, row, function() removeAccentListener(accFn) end)
				end

				function api:Button(bCfg)
					bCfg = bCfg or {}
					local cb = bCfg.Callback
					local isLocked = bCfg.Locked == true
					local title = tostring(bCfg.Title or "Button")
					local desc = tostring(bCfg.Description or bCfg.Content or "")
					local row = Instance.new("Frame")
					row.Size = U2(1, 0, 0, 48)
					row.BackgroundTransparency = 1
					row.ClipsDescendants = true
					row.LayoutOrder = nextOrder()
					row.Parent = contentFrame
					local press = Instance.new("Frame")
					press.AnchorPoint = Vector2.new(0.5, 0.5)
					press.Position = UDim2.fromScale(0.5, 0.5)
					press.Size = UDim2.new(1, -N(12), 1, -N(8))
					press.BackgroundColor3 = C.CardHi
					press.BackgroundTransparency = 0.35
					press.Parent = row
					Instance.new("UICorner", press).CornerRadius = UD(0, 10)
					local pSt = Instance.new("UIStroke", press)
					pSt.Thickness = TH(1)
					pSt.Color = C.Line
					pSt.Transparency = 0.25
					local LEFT = N(16)
					local titleLab = Instance.new("TextLabel")
					titleLab.BackgroundTransparency = 1
					titleLab.Font = Enum.Font.GothamBold
					titleLab.TextSize = TS(13)
					titleLab.TextXAlignment = Enum.TextXAlignment.Left
					titleLab.TextColor3 = C.Text
					titleLab.Text = title
					titleLab.Parent = press
					local descLab
					if desc ~= "" then
						descLab = Instance.new("TextLabel")
						descLab.BackgroundTransparency = 1
						descLab.Font = Enum.Font.GothamMedium
						descLab.TextSize = TS(12)
						descLab.TextXAlignment = Enum.TextXAlignment.Left
						descLab.TextWrapped = true
						descLab.TextColor3 = C.Muted
						descLab.Text = desc
						descLab.Parent = press
					end
					local arrow = Instance.new("ImageLabel")
					arrow.AnchorPoint = Vector2.new(1, 0.5)
					arrow.Position = U2(1, -12, 0.5, 0)
					arrow.Size = U2(0, 16, 0, 16)
					arrow.BackgroundTransparency = 1
					arrow.ScaleType = Enum.ScaleType.Fit
					arrow.Image = isLocked and LOCK_ICON or ARROW_ICON
					arrow.ImageColor3 = C.Muted
					arrow.Parent = press
					local click = Instance.new("TextButton")
					click.Size = UDim2.fromScale(1, 1)
					click.BackgroundTransparency = 1
					click.Text = ""
					click.AutoButtonColor = false
					click.Parent = press
					local function layout()
						local W = row.AbsoluteSize.X
						if W <= 0 then W = N(320) end
						local pressW = math.max(80, W - N(12))
						local textW = math.max(50, pressW - LEFT - N(36))
						local tH = math.max(N(18), math.ceil(MeasureText(titleLab.Text, TS(13), Enum.Font.GothamBold, textW).Y))
						local dH = descLab and math.max(N(14), math.ceil(MeasureText(descLab.Text, TS(12), Enum.Font.GothamMedium, textW).Y)) or 0
						local blockH = tH + (dH > 0 and (N(3) + dH) or 0)
						local pressH = math.max(N(38), blockH + N(16))
						row.Size = UDim2.new(1, 0, 0, pressH + N(8))
						local top = math.floor((pressH - blockH) / 2)
						titleLab.Size = UDim2.new(0, textW, 0, tH)
						titleLab.Position = UDim2.fromOffset(LEFT, top)
						if descLab then
							descLab.Size = UDim2.new(0, textW, 0, dH)
							descLab.Position = UDim2.fromOffset(LEFT, top + tH + N(3))
						end
					end
					layout()
					table.insert(relayoutFns, layout)
					click.MouseButton1Click:Connect(function()
						if not isLocked and typeof(cb) == "function" then task.spawn(cb) end
					end)
					register(row, title)
					local a = {
						Frame = row,
						SetText = function(_, t, d)
							if t ~= nil then titleLab.Text = tostring(t) end
							if d ~= nil and descLab then descLab.Text = tostring(d) end
							layout()
						end,
						SetLocked = function(_, s)
							isLocked = s ~= false
							arrow.Image = isLocked and LOCK_ICON or ARROW_ICON
						end,
						Fire = function() if not isLocked and typeof(cb) == "function" then task.spawn(cb) end end,
					}
					return FinishElement(a, nil, row, function()
						for i, fn in ipairs(relayoutFns) do
							if fn == layout then table.remove(relayoutFns, i) break end
						end
					end)
				end

				function api:Paragraph(pCfg)
					pCfg = pCfg or {}
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0)
					row.AutomaticSize = Enum.AutomaticSize.Y
					row.BackgroundTransparency = 1
					row.LayoutOrder = nextOrder()
					row.Parent = contentFrame
					local rp = Instance.new("UIPadding", row)
					rp.PaddingTop = UD(0, 10) rp.PaddingBottom = UD(0, 12) rp.PaddingLeft = UD(0, 16) rp.PaddingRight = UD(0, 16)
					local rl2 = Instance.new("UIListLayout", row) rl2.Padding = UD(0, 4)
					local tl = Instance.new("TextLabel")
					tl.Size = UDim2.new(1, 0, 0, 0) tl.AutomaticSize = Enum.AutomaticSize.Y tl.BackgroundTransparency = 1
					tl.Font = Enum.Font.GothamBold tl.TextSize = TS(13) tl.TextXAlignment = Enum.TextXAlignment.Left tl.TextWrapped = true
					tl.TextColor3 = C.Text tl.Text = tostring(pCfg.Title or "") tl.LayoutOrder = 1 tl.Parent = row
					local bl = Instance.new("TextLabel")
					bl.Size = UDim2.new(1, 0, 0, 0) bl.AutomaticSize = Enum.AutomaticSize.Y tl.BackgroundTransparency = 1
					bl.Font = Enum.Font.GothamMedium tl.TextSize = TS(12) tl.TextXAlignment = Enum.TextXAlignment.Left tl.TextWrapped = true
					bl.TextColor3 = C.Muted tl.Text = tostring(pCfg.Content or "") tl.LayoutOrder = 2 tl.Parent = row
					register(row, pCfg.Title)
					return FinishElement({ Frame = row, GetValue = function() return bl.Text end, SetValue = function(_, t, b)
						if t ~= nil then tl.Text = tostring(t) end
						if b ~= nil then bl.Text = tostring(b) end
					end }, nil, row)
				end

				function api:Label(txt)
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0) row.AutomaticSize = Enum.AutomaticSize.Y row.BackgroundTransparency = 1
					row.LayoutOrder = nextOrder() row.Parent = contentFrame
					local rp = Instance.new("UIPadding", row)
					rp.PaddingTop = UD(0, 9) rp.PaddingBottom = UD(0, 9) rp.PaddingLeft = UD(0, 16) rp.PaddingRight = UD(0, 16)
					local lb = Instance.new("TextLabel")
					lb.Size = UDim2.new(1, 0, 0, 0) lb.AutomaticSize = Enum.AutomaticSize.Y lb.BackgroundTransparency = 1
					lb.Font = Enum.Font.GothamMedium lb.TextSize = TS(12) lb.TextXAlignment = Enum.TextXAlignment.Left lb.TextWrapped = true
					lb.TextColor3 = C.Dim lb.Text = tostring(txt or "") lb.Parent = row
					register(row, txt)
					return FinishElement({ Frame = row, SetText = function(_, t) lb.Text = tostring(t or "") end }, nil, row)
				end

				function api:Separator()
					local row = Instance.new("Frame")
					row.Size = U2(1, 0, 0, 6) row.BackgroundTransparency = 1 row.LayoutOrder = nextOrder() row.Parent = contentFrame
					register(row, "")
					return FinishElement({ Frame = row }, nil, row)
				end

				function api:TextBox(tbCfg)
					tbCfg = tbCfg or {}
					local cb = tbCfg.Callback
					local row = newRow(46)
					rowLabel(row, tbCfg.Icon or "type", tbCfg.Title, 180)
					local field = Instance.new("Frame")
					field.AnchorPoint = Vector2.new(1, 0.5) field.Position = U2(1, -14, 0.5, 0) field.Size = U2(0, 150, 0, 28)
					field.BackgroundColor3 = C.Window field.Parent = row
					Instance.new("UICorner", field).CornerRadius = UD(0, 7)
					local box = Instance.new("TextBox")
					box.Size = U2(1, -14, 1, 0) box.Position = U2(0, 7, 0, 0) box.BackgroundTransparency = 1
					box.Font = Enum.Font.GothamMedium box.TextSize = TS(12) box.TextColor3 = C.Text box.PlaceholderColor3 = C.Dim
					box.PlaceholderText = tostring(tbCfg.Placeholder or "Type here...") box.Text = tostring(tbCfg.Default or "")
					box.ClearTextOnFocus = false box.TextXAlignment = Enum.TextXAlignment.Left box.Parent = field
					box.FocusLost:Connect(function(enter) if typeof(cb) == "function" then task.spawn(cb, box.Text, enter) end end)
					register(row, tbCfg.Title)
					local a = { Frame = row, GetValue = function() return box.Text end, SetValue = function(_, v) box.Text = tostring(v or "") end }
					RegFlag(tbCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, tbCfg.Flag, row)
				end

				function api:Dropdown(dCfg)
					dCfg = dCfg or {}
					local opts = type(dCfg.Options) == "table" and dCfg.Options or {}
					local isMulti = dCfg.Multi == true
					local cb = dCfg.Callback
					local open = false
					local selectedSingle = tostring(dCfg.Default or opts[1] or "")
					local selectedMulti = {}
					if isMulti and type(dCfg.Default) == "table" then
						for _, v in ipairs(dCfg.Default) do selectedMulti[tostring(v)] = true end
					end
					local row = newRow(46)
					rowLabel(row, dCfg.Icon or "chevron-down", dCfg.Title, 170)
					local valLbl = Instance.new("TextLabel")
					valLbl.AnchorPoint = Vector2.new(1, 0.5) valLbl.Size = U2(0, 110, 1, 0) valLbl.Position = U2(1, -34, 0.5, 0)
					valLbl.BackgroundTransparency = 1 valLbl.Font = Enum.Font.GothamMedium valLbl.TextSize = TS(12)
					valLbl.TextXAlignment = Enum.TextXAlignment.Right valLbl.TextColor3 = C.Muted valLbl.Parent = row
					local chev = Instance.new("ImageLabel")
					chev.Size = U2(0, 14, 0, 14) chev.AnchorPoint = Vector2.new(1, 0.5) chev.Position = U2(1, -14, 0.5, 0)
					chev.BackgroundTransparency = 1 chev.Image = CHEVRON_ICON chev.ImageColor3 = C.Dim chev.Parent = row
					local menu = Instance.new("Frame")
					menu.Size = UDim2.new(1, 0, 0, 0) menu.AutomaticSize = Enum.AutomaticSize.Y menu.BackgroundColor3 = C.Window
					menu.Visible = false menu.LayoutOrder = nextOrder() menu.Parent = menuParent menu:SetAttribute("KazeOpen", false)
					Instance.new("UICorner", menu).CornerRadius = UD(0, 9)
					local mPad = Instance.new("UIPadding", menu) mPad.PaddingTop = UD(0, 4) mPad.PaddingBottom = UD(0, 4) mPad.PaddingLeft = UD(0, 10) mPad.PaddingRight = UD(0, 10)
					local mLay = Instance.new("UIListLayout", menu) mLay.Padding = UD(0, 3)
					local function Collect()
						local out = {}
						for _, o in ipairs(opts) do local s = tostring(o) if selectedMulti[s] then out[#out + 1] = s end end
						return out
					end
					local function HeaderText()
						if isMulti then
							local c = Collect()
							return #c == 0 and "None" or (#c == 1 and c[1] or (#c .. " Selected"))
						end
						return selectedSingle
					end
					local items = {}
					local function rebuild()
						for _, rec in ipairs(items) do rec.Btn:Destroy() end
						items = {}
						for i, o in ipairs(opts) do
							local s = tostring(o)
							local item = Instance.new("TextButton")
							item.Size = U2(1, 0, 0, 26) item.BackgroundColor3 = C.Window item.Font = Enum.Font.GothamMedium
							item.TextSize = TS(12) item.TextXAlignment = Enum.TextXAlignment.Left item.TextColor3 = C.Muted
							item.Text = "  " .. s item.LayoutOrder = i item.AutoButtonColor = false item.Parent = menu
							Instance.new("UICorner", item).CornerRadius = UD(0, 6)
							local rec = { Btn = item, Text = s }
							item.MouseButton1Click:Connect(function()
								if isMulti then
									selectedMulti[s] = not selectedMulti[s]
									valLbl.Text = HeaderText()
									if typeof(cb) == "function" then task.spawn(cb, Collect()) end
								else
									selectedSingle = s
									valLbl.Text = HeaderText()
									open = false menu.Visible = false menu:SetAttribute("KazeOpen", false)
									chev.Rotation = 0
									if typeof(cb) == "function" then task.spawn(cb, selectedSingle) end
								end
							end)
							items[#items + 1] = rec
						end
					end
					rebuild()
					valLbl.Text = HeaderText()
					local click = Instance.new("TextButton") click.Size = UDim2.fromScale(1, 1) click.BackgroundTransparency = 1 click.Text = "" click.Parent = row
					HoverRow(row, click)
					click.MouseButton1Click:Connect(function()
						open = not open menu.Visible = open menu:SetAttribute("KazeOpen", open)
						chev.Rotation = open and 180 or 0
					end)
					register(row, dCfg.Title, { menu })
					local a = {
						Frame = row,
						GetValue = function() return isMulti and Collect() or selectedSingle end,
						SetValue = function(_, v)
							if isMulti then
								selectedMulti = {}
								if type(v) == "table" then for _, x in ipairs(v) do selectedMulti[tostring(x)] = true end end
							else
								selectedSingle = tostring(v or "")
							end
							valLbl.Text = HeaderText()
						end,
						Refresh = function(_, newOpts) opts = type(newOpts) == "table" and newOpts or {} rebuild() valLbl.Text = HeaderText() end,
					}
					RegFlag(dCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, dCfg.Flag, row)
				end

				function api:BoxDropdown(bCfg)
					bCfg = bCfg or {}
					local isMulti = bCfg.Multi == true
					local searchBar = bCfg.SearchBar ~= false
					local isLocked = bCfg.Locked == true
					local playerList = bCfg.PlayerList == true
					local emptyText = tostring(bCfg.EmptyText or "None")
					local cb = bCfg.Callback
					local rawOptions = type(bCfg.Options or bCfg.Values) == "table" and (bCfg.Options or bCfg.Values) or {}
					local open = false
					local function OptionText(opt)
						if typeof(opt) == "Instance" then return tostring(opt.Name) end
						if type(opt) == "table" then return tostring(opt.Text or opt.Name or "") end
						return tostring(opt)
					end
					local function BuildPlayerOptions()
						local list = {}
						for _, p in ipairs(Players:GetPlayers()) do
							if (bCfg.IncludeSelf == true or p ~= LP) and p.Parent == Players then list[#list + 1] = p end
						end
						table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
						if #list == 0 then list = { { Text = emptyText } } end
						return list
					end
					local opts = playerList and BuildPlayerOptions() or rawOptions
					local selectedSingle = tostring(bCfg.Default or OptionText(opts[1] or ""))
					local selectedMulti = {}
					if isMulti and type(bCfg.Default) == "table" then
						for _, v in ipairs(bCfg.Default) do selectedMulti[tostring(v)] = true end
					end
					local row = newRow(46)
					rowLabel(row, bCfg.Icon or "layout-grid", bCfg.Title, 170)
					local valLbl = Instance.new("TextLabel")
					valLbl.AnchorPoint = Vector2.new(1, 0.5) valLbl.Size = U2(0, 110, 1, 0) valLbl.Position = U2(1, -34, 0.5, 0)
					valLbl.BackgroundTransparency = 1 valLbl.Font = Enum.Font.GothamMedium valLbl.TextSize = TS(12)
					valLbl.TextXAlignment = Enum.TextXAlignment.Right valLbl.TextColor3 = C.Muted valLbl.Parent = row
					local chev = Instance.new("ImageLabel")
					chev.Size = U2(0, 14, 0, 14) chev.AnchorPoint = Vector2.new(1, 0.5) chev.Position = U2(1, -14, 0.5, 0)
					chev.BackgroundTransparency = 1 chev.Image = CHEVRON_ICON chev.ImageColor3 = C.Dim chev.Parent = row
					local menu = Instance.new("Frame")
					menu.Size = UDim2.new(1, 0, 0, 0) menu.AutomaticSize = Enum.AutomaticSize.Y menu.BackgroundColor3 = C.Window
					menu.Visible = false menu.LayoutOrder = nextOrder() menu.Parent = menuParent menu:SetAttribute("KazeOpen", false)
					Instance.new("UICorner", menu).CornerRadius = UD(0, 9)
					local mPad = Instance.new("UIPadding", menu) mPad.PaddingTop = UD(0, 6) mPad.PaddingBottom = UD(0, 6) mPad.PaddingLeft = UD(0, 10) mPad.PaddingRight = UD(0, 10)
					local mLay = Instance.new("UIListLayout", menu) mLay.Padding = UD(0, 6)
					local searchWrap, searchInput
					if searchBar then
						searchWrap = Instance.new("Frame") searchWrap.Size = U2(1, 0, 0, 28) searchWrap.BackgroundColor3 = C.Card
						searchWrap.LayoutOrder = 1 searchWrap.Visible = false searchWrap.Parent = menu
						Instance.new("UICorner", searchWrap).CornerRadius = UD(0, 7)
						searchInput = Instance.new("TextBox") searchInput.Size = U2(1, -32, 1, 0) searchInput.Position = U2(0, 26, 0, 0)
						searchInput.BackgroundTransparency = 1 searchInput.Font = Enum.Font.GothamMedium searchInput.TextSize = TS(12)
						searchInput.TextColor3 = C.Text searchInput.PlaceholderColor3 = C.Dim searchInput.PlaceholderText = "Search..."
						searchInput.Text = "" searchInput.ClearTextOnFocus = false searchInput.TextXAlignment = Enum.TextXAlignment.Left searchInput.Parent = searchWrap
					end
					local GRID_COLS = math.clamp(tonumber(bCfg.Columns) or 2, 1, 4)
					local GRID_GAP = N(4)
					local gridScroll = Instance.new("ScrollingFrame")
					gridScroll.Size = UDim2.new(1, 0, 0, N(96)) gridScroll.BackgroundTransparency = 1 gridScroll.ScrollBarThickness = TH(3)
					gridScroll.LayoutOrder = 2 gridScroll.Parent = menu
					local gridFrame = Instance.new("Frame") gridFrame.Size = UDim2.new(1, -4, 0, 0) gridFrame.BackgroundTransparency = 1 gridFrame.Parent = gridScroll
					local gridLayout = Instance.new("UIGridLayout", gridFrame)
					gridLayout.CellPadding = UDim2.fromOffset(GRID_GAP, GRID_GAP)
					gridLayout.FillDirectionMaxCells = GRID_COLS
					gridLayout.CellSize = UDim2.new(1 / GRID_COLS, -GRID_GAP, 0, N(32))
					local boxes = {}
					local function Collect()
						local out = {}
						for _, o in ipairs(opts) do local t = OptionText(o) if selectedMulti[t] then out[#out + 1] = t end end
						return out
					end
					local function UpdateHeader()
						if isMulti then
							local c = Collect()
							valLbl.Text = #c == 0 and "None" or (#c == 1 and c[1] or (#c .. " Selected"))
						else
							valLbl.Text = selectedSingle
						end
					end
					local function ApplyFilter()
						local q = string.lower(searchInput and searchInput.Text or "")
						local n = 0
						for _, b in ipairs(boxes) do
							local show = q == "" or string.find(b.Lower, q, 1, true) ~= nil
							b.Btn.Visible = show
							if show then n += 1 b.Btn.LayoutOrder = n end
						end
						local rowsN = math.max(1, math.ceil(n / GRID_COLS))
						local fullH = rowsN * N(32) + (rowsN - 1) * GRID_GAP
						gridScroll.Size = UDim2.new(1, 0, 0, math.min(fullH, N(220)))
						gridScroll.CanvasSize = UDim2.new(0, 0, 0, fullH)
						gridFrame.Size = UDim2.new(1, -4, 0, fullH)
					end
					local function Rebuild()
						for _, b in ipairs(boxes) do b.Btn:Destroy() end
						boxes = {}
						for i, opt in ipairs(opts) do
							local s = OptionText(opt)
							local box = Instance.new("TextButton")
							box.LayoutOrder = i box.BackgroundColor3 = C.Card box.Text = s box.Font = Enum.Font.GothamMedium
							box.TextSize = TS(11) box.TextColor3 = C.Muted box.AutoButtonColor = false box.Parent = gridFrame
							Instance.new("UICorner", box).CornerRadius = UD(0, 8)
							local rec = { Btn = box, Lower = string.lower(s) }
							box.MouseButton1Click:Connect(function()
								if isLocked then return end
								if isMulti then selectedMulti[s] = not selectedMulti[s] else selectedSingle = s end
								UpdateHeader()
								if typeof(cb) == "function" then task.spawn(cb, isMulti and Collect() or selectedSingle) end
							end)
							boxes[#boxes + 1] = rec
						end
						ApplyFilter()
					end
					if searchInput then searchInput:GetPropertyChangedSignal("Text"):Connect(function() if open then ApplyFilter() end end) end
					Rebuild()
					UpdateHeader()
					local click = Instance.new("TextButton") click.Size = UDim2.fromScale(1, 1) click.BackgroundTransparency = 1 click.Text = "" click.Parent = row
					HoverRow(row, click)
					click.MouseButton1Click:Connect(function()
						if isLocked then return end
						open = not open menu.Visible = open menu:SetAttribute("KazeOpen", open)
						if searchWrap then searchWrap.Visible = open end
						if open then ApplyFilter() end
						chev.Rotation = open and 180 or 0
					end)
					register(row, bCfg.Title, { menu })
					local liveConns = {}
					if playerList then
						local function SyncPlayers()
							opts = BuildPlayerOptions()
							Rebuild()
						end
						liveConns[#liveConns + 1] = Players.PlayerAdded:Connect(function() task.defer(SyncPlayers) end)
						liveConns[#liveConns + 1] = Players.PlayerRemoving:Connect(function() task.defer(SyncPlayers) end)
					end
					local a = {
						Frame = row,
						GetValue = function() return isMulti and Collect() or selectedSingle end,
						SetValue = function(_, v)
							if isMulti then
								selectedMulti = {}
								if type(v) == "table" then for _, x in ipairs(v) do selectedMulti[tostring(x)] = true end end
							else
								selectedSingle = tostring(v or "")
							end
							UpdateHeader()
						end,
						Refresh = function(_, newOpts)
							opts = playerList and BuildPlayerOptions() or (type(newOpts) == "table" and newOpts or {})
							Rebuild()
							UpdateHeader()
						end,
						SetLocked = function(_, s) isLocked = s ~= false end,
					}
					RegFlag(bCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, bCfg.Flag, row, function()
						for _, cn in ipairs(liveConns) do pcall(function() cn:Disconnect() end) end
					end)
				end

				function api:MultiSelect(mCfg)
					mCfg = mCfg or {}
					local opts = type(mCfg.Options) == "table" and mCfg.Options or {}
					local cb = mCfg.Callback
					local states = {}
					local row = Instance.new("Frame") row.Size = UDim2.new(1, 0, 0, 0) row.AutomaticSize = Enum.AutomaticSize.Y row.BackgroundTransparency = 1 row.LayoutOrder = nextOrder() row.Parent = contentFrame
					local rp = Instance.new("UIPadding", row) rp.PaddingTop = UD(0, 10) rp.PaddingBottom = UD(0, 12) rp.PaddingLeft = UD(0, 16) rp.PaddingRight = UD(0, 16)
					local rl2 = Instance.new("UIListLayout", row) rl2.Padding = UD(0, 8)
					local tl = Instance.new("TextLabel") tl.Size = UDim2.new(1, 0, 0, 18) tl.BackgroundTransparency = 1 tl.Font = Enum.Font.GothamMedium tl.TextSize = TS(13) tl.TextXAlignment = Enum.TextXAlignment.Left tl.TextColor3 = C.Text tl.Text = tostring(mCfg.Title or "Select") tl.Parent = row
					local chipRow = Instance.new("Frame") chipRow.Size = UDim2.new(1, 0, 0, 0) chipRow.AutomaticSize = Enum.AutomaticSize.Y chipRow.BackgroundTransparency = 1 chipRow.Parent = row
					local cl = Instance.new("UIListLayout", chipRow) cl.FillDirection = Enum.FillDirection.Horizontal cl.Padding = UD(0, 6) pcall(function() cl.Wraps = true end)
					local chips = {}
					local function collect()
						local out = {}
						for _, o in ipairs(opts) do local s = tostring(o) if states[s] then out[#out + 1] = s end end
						return out
					end
					local function paint(chip, on)
						chip.BackgroundColor3 = on and KazeLarge.Accent or C.CardHi
						chip.TextColor3 = on and Color3.new(1, 1, 1) or C.Muted
					end
					for i, o in ipairs(opts) do
						local s = tostring(o)
						states[s] = false
						local chip = Instance.new("TextButton") chip.Size = U2(0, 0, 0, 26) chip.AutomaticSize = Enum.AutomaticSize.X chip.Font = Enum.Font.GothamBold chip.TextSize = TS(11) chip.Text = s chip.AutoButtonColor = false chip.LayoutOrder = i chip.Parent = chipRow
						Instance.new("UICorner", chip).CornerRadius = UD(0, 8)
						local cp = Instance.new("UIPadding", chip) cp.PaddingLeft = UD(0, 10) cp.PaddingRight = UD(0, 10)
						if type(mCfg.Default) == "table" then for _, d in ipairs(mCfg.Default) do if tostring(d) == s then states[s] = true end end end
						paint(chip, states[s])
						chips[s] = chip
						chip.MouseButton1Click:Connect(function()
							states[s] = not states[s]
							paint(chip, states[s])
							if typeof(cb) == "function" then task.spawn(cb, collect(), states) end
						end)
					end
					local accFn = addAccentListener(function() for name, chip in pairs(chips) do paint(chip, states[name]) end end)
					register(row, mCfg.Title)
					local a = { Frame = row, GetValue = collect, SetValue = function(_, list)
						local set = {}
						if type(list) == "table" then for _, v in ipairs(list) do set[tostring(v)] = true end end
						for name, chip in pairs(chips) do states[name] = set[name] == true paint(chip, states[name]) end
					end }
					RegFlag(mCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, mCfg.Flag, row, function() removeAccentListener(accFn) end)
				end

				function api:Keybind(kCfg)
					kCfg = kCfg or {}
					local key = kCfg.Default or Enum.KeyCode.Unknown
					local cb = kCfg.Callback
					local toggleUi = kCfg.ToggleUI == true
					local binding = false
					local row = newRow(46)
					rowLabel(row, kCfg.Icon or "keyboard", kCfg.Title, 130)
					local box = Instance.new("TextButton") box.AnchorPoint = Vector2.new(1, 0.5) box.Position = U2(1, -14, 0.5, 0) box.Size = U2(0, 84, 0, 26) box.BackgroundColor3 = C.Window box.Font = Enum.Font.GothamBold box.TextSize = TS(11) box.TextColor3 = C.Text box.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name box.Parent = row
					Instance.new("UICorner", box).CornerRadius = UD(0, 6)
					local captureConn
					box.MouseButton1Click:Connect(function()
						if binding then return end
						binding = true box.Text = "..."
						if captureConn then captureConn:Disconnect() end
						captureConn = UIS.InputBegan:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.Keyboard then
								if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then key = Enum.KeyCode.Unknown
								elseif input.KeyCode ~= Enum.KeyCode.Escape then key = input.KeyCode end
								box.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
								captureConn:Disconnect() captureConn = nil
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
					register(row, kCfg.Title)
					local a = { Frame = row, GetValue = function() return key end, SetValue = function(_, k)
						if type(k) == "string" then local ok, kc = pcall(function() return Enum.KeyCode[k] end) k = ok and kc or Enum.KeyCode.Unknown end
						key = typeof(k) == "EnumItem" and k or Enum.KeyCode.Unknown
						box.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
					end }
					RegFlag(kCfg.Flag, function() return key.Name end, function(v) a:SetValue(v) end)
					return FinishElement(a, kCfg.Flag, row, function() if captureConn then captureConn:Disconnect() end if bindConn then bindConn:Disconnect() end end)
				end

				function api:ColorPicker(cCfg)
					cCfg = cCfg or {}
					local col = typeof(cCfg.Default) == "Color3" and cCfg.Default or Color3.new(1, 1, 1)
					local h, s, v = Color3.toHSV(col)
					local cb = cCfg.Callback
					local linksAccent = cCfg.SetAccent == true
					local open = false
					local row = newRow(46)
					rowLabel(row, cCfg.Icon or "palette", cCfg.Title, 80)
					local swatch = Instance.new("Frame") swatch.AnchorPoint = Vector2.new(1, 0.5) swatch.Position = U2(1, -34, 0.5, 0) swatch.Size = U2(0, 22, 0, 22) swatch.BackgroundColor3 = col swatch.Parent = row
					Instance.new("UICorner", swatch).CornerRadius = UD(0, 6)
					local chev = Instance.new("ImageLabel") chev.Size = U2(0, 14, 0, 14) chev.AnchorPoint = Vector2.new(1, 0.5) chev.Position = U2(1, -14, 0.5, 0) chev.BackgroundTransparency = 1 chev.Image = CHEVRON_ICON chev.ImageColor3 = C.Dim chev.Parent = row
					local panel = Instance.new("Frame") panel.Size = U2(1, -20, 0, 128) panel.BackgroundColor3 = C.Window panel.Visible = false panel.LayoutOrder = nextOrder() panel.Parent = menuParent panel:SetAttribute("KazeOpen", false)
					Instance.new("UICorner", panel).CornerRadius = UD(0, 10)
					local sv = Instance.new("TextButton") sv.Size = U2(1, -16, 0, 74) sv.Position = U2(0, 8, 0, 8) sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1) sv.Text = "" sv.AutoButtonColor = false sv.Parent = panel
					Instance.new("UICorner", sv).CornerRadius = UD(0, 8)
					local hue = Instance.new("TextButton") hue.Size = U2(1, -16, 0, 12) hue.Position = U2(0, 8, 0, 88) hue.BackgroundColor3 = Color3.new(1, 1, 1) hue.Text = "" hue.AutoButtonColor = false hue.Parent = panel
					Instance.new("UICorner", hue).CornerRadius = UDim.new(1, 0)
					Instance.new("UIGradient", hue).Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
						ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 255)),
						ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)),
					})
					local function syncColor(fire)
						col = Color3.fromHSV(h, s, v)
						swatch.BackgroundColor3 = col
						sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
						if linksAccent then setAccent(col) end
						if fire and typeof(cb) == "function" then task.spawn(cb, col) end
					end
					local dragMode, moveConn, endConn
					local function stopDrag() dragMode = nil SetScrolling(panel, true) if moveConn then moveConn:Disconnect() moveConn = nil end if endConn then endConn:Disconnect() endConn = nil end UnlockCamera() end
					local function applyDrag(pos)
						if dragMode == "sv" then
							s = math.clamp((pos.X - sv.AbsolutePosition.X) / math.max(1, sv.AbsoluteSize.X), 0, 1)
							v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / math.max(1, sv.AbsoluteSize.Y), 0, 1)
							syncColor(true)
						elseif dragMode == "hue" then
							h = math.clamp((pos.X - hue.AbsolutePosition.X) / math.max(1, hue.AbsoluteSize.X), 0, 1)
							syncColor(true)
						end
					end
					local function startDrag(mode, input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							stopDrag() dragMode = mode applyDrag(input.Position) SetScrolling(panel, false) LockCamera()
							moveConn = UIS.InputChanged:Connect(function(ch) if dragMode and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then applyDrag(ch.Position) end end)
							endConn = input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then stopDrag() end end)
						end
					end
					sv.InputBegan:Connect(function(i) startDrag("sv", i) end)
					hue.InputBegan:Connect(function(i) startDrag("hue", i) end)
					panel.Destroying:Connect(stopDrag)
					local click2 = Instance.new("TextButton") click2.Size = UDim2.fromScale(1, 1) click2.BackgroundTransparency = 1 click2.Text = "" click2.Parent = row
					HoverRow(row, click2)
					click2.MouseButton1Click:Connect(function() open = not open panel.Visible = open panel:SetAttribute("KazeOpen", open) chev.Rotation = open and 180 or 0 end)
					register(row, cCfg.Title, { panel })
					local a = { Frame = row, GetValue = function() return col end, SetValue = function(_, c) if typeof(c) == "Color3" then h, s, v = Color3.toHSV(c) syncColor(true) end end }
					RegFlag(cCfg.Flag, function() return col:ToHex() end, function(hex) local ok, c = pcall(Color3.fromHex, tostring(hex)) if ok and c then a:SetValue(c) end end)
					return FinishElement(a, cCfg.Flag, row)
				end

				function api:CheckboxRow(cCfg)
					cCfg = cCfg or {}
					local opts = type(cCfg.Options) == "table" and cCfg.Options or {}
					local cb = cCfg.Callback
					local states, appliers = {}, {}
					local row = Instance.new("Frame") row.Size = UDim2.new(1, 0, 0, 0) row.AutomaticSize = Enum.AutomaticSize.Y row.BackgroundTransparency = 1 row.LayoutOrder = nextOrder() row.Parent = contentFrame
					local rp = Instance.new("UIPadding", row) rp.PaddingTop = UD(0, 10) rp.PaddingBottom = UD(0, 10) rp.PaddingLeft = UD(0, 16) rp.PaddingRight = UD(0, 16)
					local rowList = Instance.new("UIListLayout", row) rowList.Padding = UD(0, 6)
					local hdr = Instance.new("TextLabel") hdr.Size = UDim2.new(1, 0, 0, 16) hdr.BackgroundTransparency = 1 hdr.Font = Enum.Font.GothamMedium hdr.TextSize = TS(12) hdr.TextXAlignment = Enum.TextXAlignment.Left hdr.TextColor3 = C.Muted hdr.Text = tostring(cCfg.Title or "") hdr.Parent = row
					local wrap = Instance.new("Frame") wrap.Size = UDim2.new(1, 0, 0, 0) wrap.AutomaticSize = Enum.AutomaticSize.Y wrap.BackgroundTransparency = 1 wrap.Parent = row
					local lay = Instance.new("UIListLayout", wrap) lay.FillDirection = Enum.FillDirection.Horizontal lay.Padding = UD(0, 12) pcall(function() lay.Wraps = true end)
					local accFns = {}
					for i, o in ipairs(opts) do
						local name = tostring(o)
						states[name] = false
						local item = Instance.new("TextButton") item.BackgroundTransparency = 1 item.Text = "" item.Size = U2(0, 0, 0, 22) item.AutomaticSize = Enum.AutomaticSize.X item.LayoutOrder = i item.Parent = wrap
						local box = Instance.new("Frame") box.AnchorPoint = Vector2.new(0, 0.5) box.Size = U2(0, 14, 0, 14) box.Position = U2(0, 0, 0.5, 0) box.BackgroundColor3 = C.Off box.Parent = item
						Instance.new("UICorner", box).CornerRadius = UD(0, 4)
						local ilbl = Instance.new("TextLabel") ilbl.Position = U2(0, 20, 0, 0) ilbl.Size = U2(0, 0, 1, 0) ilbl.AutomaticSize = Enum.AutomaticSize.X ilbl.BackgroundTransparency = 1 ilbl.Font = Enum.Font.GothamMedium ilbl.TextSize = TS(12) ilbl.TextColor3 = C.Muted ilbl.Text = name ilbl.Parent = item
						local function apply(vv) states[name] = vv and true or false box.BackgroundColor3 = states[name] and KazeLarge.Accent or C.Off end
						appliers[name] = apply
						accFns[#accFns + 1] = addAccentListener(function(c) if states[name] and typeof(c) == "Color3" then box.BackgroundColor3 = c end end)
						if type(cCfg.Defaults) == "table" and cCfg.Defaults[name] then apply(true) end
						item.MouseButton1Click:Connect(function() apply(not states[name]) if typeof(cb) == "function" then task.spawn(cb, name, states[name], table.clone(states)) end end)
					end
					register(row, cCfg.Title or table.concat(opts, " "))
					local a = { Frame = row, GetValues = function() return table.clone(states) end, SetValue = function(_, name, vv) if appliers[tostring(name)] then appliers[tostring(name)](vv) end end }
					return FinishElement(a, nil, row, function() for _, fn in ipairs(accFns) do removeAccentListener(fn) end end)
				end

				return api
			end

			local function makeGroup(gCfg)
				gCfg = gCfg or {}
				local card = Instance.new("Frame") card.Size = UDim2.new(1, 0, 0, 0) card.AutomaticSize = Enum.AutomaticSize.Y card.BackgroundColor3 = C.Card card.ClipsDescendants = true card.Parent = scroller
				Instance.new("UICorner", card).CornerRadius = UD(0, 14)
				local cSt = Instance.new("UIStroke", card) cSt.Thickness = TH(1) cSt.Color = C.LineSoft
				Instance.new("UIListLayout", card).SortOrder = Enum.SortOrder.LayoutOrder
				local header = Instance.new("Frame") header.Size = U2(1, 0, 0, 44) header.BackgroundTransparency = 1 header.LayoutOrder = 1 header.Parent = card
				local hIcon = Instance.new("ImageLabel") hIcon.Size = U2(0, 17, 0, 17) hIcon.Position = U2(0, 16, 0.5, -8) hIcon.BackgroundTransparency = 1 hIcon.Image = ResolveIcon(gCfg.Icon or "layers") hIcon.ImageColor3 = KazeLarge.Accent hIcon.Parent = header
				local accFn = addAccentListener(function(c) if typeof(c) == "Color3" then hIcon.ImageColor3 = c end end)
				local hTxt = Instance.new("TextLabel") hTxt.Size = U2(1, -70, 1, 0) hTxt.Position = U2(0, 42, 0, 0) hTxt.BackgroundTransparency = 1 hTxt.Font = Enum.Font.GothamBold hTxt.TextSize = TS(13) hTxt.TextXAlignment = Enum.TextXAlignment.Left hTxt.TextColor3 = C.Muted hTxt.Text = string.upper(tostring(gCfg.Title or "GROUP")) hTxt.Parent = header
				local chev = Instance.new("ImageLabel") chev.Size = U2(0, 14, 0, 14) chev.AnchorPoint = Vector2.new(1, 0.5) chev.Position = U2(1, -14, 0.5, 0) chev.BackgroundTransparency = 1 chev.Image = CHEVRON_ICON chev.ImageColor3 = C.Text chev.Rotation = 180 chev.Parent = header
				local clipper = Instance.new("Frame") clipper.Size = UDim2.new(1, 0, 0, 0) clipper.AutomaticSize = Enum.AutomaticSize.Y clipper.BackgroundTransparency = 1 clipper.ClipsDescendants = true clipper.LayoutOrder = 2 clipper.Parent = card
				local content = Instance.new("Frame") content.Size = UDim2.new(1, 0, 0, 0) content.AutomaticSize = Enum.AutomaticSize.Y content.BackgroundTransparency = 1 content.Parent = clipper
				Instance.new("UIListLayout", content).SortOrder = Enum.SortOrder.LayoutOrder
				local isOpen = true
				local function setOpen(v)
					v = v ~= false
					if isOpen == v then return end
					isOpen = v
					clipper.Visible = isOpen
					chev.Rotation = isOpen and 180 or 0
					cSt.Color = isOpen and KazeLarge.Accent or C.LineSoft
				end
				cSt.Color = KazeLarge.Accent
				local headerClick = Instance.new("TextButton") headerClick.Size = UDim2.fromScale(1, 1) headerClick.BackgroundTransparency = 1 headerClick.Text = "" headerClick.Parent = header
				headerClick.MouseButton1Click:Connect(function() setOpen(not isOpen) end)
				local order = 0
				local entries = {}
				local function nextOrder() order += 1 return order end
				local function register(row, title, extras)
					local e = { Row = row, Title = string.lower(tostring(title or "")), Extras = extras or {} }
					table.insert(entries, e)
					return e
				end
				table.insert(tabObj.Groups, { Card = card, Entries = entries, IsOpen = function() return isOpen end, SetOpen = function(v) setOpen(v) end })
				local groupApi = BuildElements({ content = content, menuParent = content, register = register, nextOrder = nextOrder })
				groupApi.Frame = card
				groupApi.Entries = entries
				groupApi.SetOpen = function(_, v) setOpen(v) end
				groupApi.ToggleOpen = function() setOpen(not isOpen) end
				groupApi.IsOpen = function() return isOpen end
				groupApi.Destroy = function() removeAccentListener(accFn) card:Destroy() end

				function groupApi:SectionUI(sCfg)
					sCfg = sCfg or {}
					local sectionWrapper = Instance.new("Frame") sectionWrapper.Size = UDim2.new(1, 0, 0, 0) sectionWrapper.AutomaticSize = Enum.AutomaticSize.Y sectionWrapper.BackgroundTransparency = 1 sectionWrapper.LayoutOrder = nextOrder() sectionWrapper.Parent = content
					local sectionBox = Instance.new("Frame") sectionBox.Size = UDim2.new(1, -N(12), 0, 0) sectionBox.AutomaticSize = Enum.AutomaticSize.Y sectionBox.AnchorPoint = Vector2.new(0.5, 0) sectionBox.Position = UDim2.new(0.5, 0, 0, 0) sectionBox.BackgroundTransparency = 1 sectionBox.Parent = sectionWrapper
					Instance.new("UIListLayout", sectionBox).SortOrder = Enum.SortOrder.LayoutOrder
					local sHeader = Instance.new("Frame") sHeader.Size = U2(1, 0, 0, sCfg.Description and 50 or 44) sHeader.BackgroundTransparency = 1 sHeader.LayoutOrder = 1 sHeader.Parent = sectionBox
					Instance.new("UICorner", sHeader).CornerRadius = UD(0, 12)
					local sTitleLab = Instance.new("TextLabel") sTitleLab.Size = U2(1, -100, 0, 18) sTitleLab.Position = U2(0, 16, 0.5, sCfg.Description and -8 or 0) sTitleLab.AnchorPoint = Vector2.new(0, 0.5) sTitleLab.BackgroundTransparency = 1 sTitleLab.Font = Enum.Font.GothamBold sTitleLab.TextSize = TS(14) sTitleLab.TextXAlignment = Enum.TextXAlignment.Left sTitleLab.TextColor3 = C.Text sTitleLab.Text = tostring(sCfg.Title or "Section") sTitleLab.Parent = sHeader
					local sChev = Instance.new("ImageLabel") sChev.Size = U2(0, 16, 0, 16) sChev.AnchorPoint = Vector2.new(1, 0.5) sChev.Position = U2(1, -16, 0.5, 0) sChev.BackgroundTransparency = 1 sChev.Image = CHEVRON_ICON sChev.ImageColor3 = C.Dim sChev.Parent = sHeader
					local sContent = Instance.new("Frame") sContent.Size = UDim2.new(1, 0, 0, 0) sContent.AutomaticSize = Enum.AutomaticSize.Y sContent.BackgroundTransparency = 1 sContent.Visible = false sContent.LayoutOrder = 2 sContent.Parent = sectionBox
					Instance.new("UIListLayout", sContent).SortOrder = Enum.SortOrder.LayoutOrder
					local sOpen = false
					local function sSetOpen(v) sOpen = v ~= false sContent.Visible = sOpen sChev.Rotation = sOpen and 180 or 0 end
					local sClick = Instance.new("TextButton") sClick.Size = UDim2.fromScale(1, 1) sClick.BackgroundTransparency = 1 sClick.Text = "" sClick.Parent = sHeader
					sClick.MouseButton1Click:Connect(function() sSetOpen(not sOpen) end)
					-- Register nested rows directly into parent group's entries so search doesn't double-scan
					local sOrder = 0
					local function sNext() sOrder += 1 return sOrder end
					local secApi = BuildElements({ content = sContent, menuParent = sContent, register = register, nextOrder = sNext })
					secApi.Frame = sectionWrapper
					secApi.SetOpen = function(_, v) sSetOpen(v) end
					secApi.ToggleOpen = function() sSetOpen(not sOpen) end
					secApi.IsOpen = function() return sOpen end
					return secApi
				end
				return groupApi
			end

			function colApi:Group(gCfg) currentGroup = makeGroup(gCfg) return currentGroup end
			colApi.Section = colApi.Group
			colApi.Frame = colFrame
			return colApi
		end

		local leftCol = makeColumn(tCfg.LeftTitle or (tTitle .. " · Left"))
		local rightCol = makeColumn(tCfg.RightTitle or (tTitle .. " · Right"))
		btn.MouseButton1Click:Connect(function() selectTab(tabObj) end)
		table.insert(tabs, tabObj)
		if #tabs == 1 then selectTab(tabObj) end
		layoutColumns()
		return {
			Left = leftCol,
			Right = rightCol,
			Button = btn,
			Page = page,
			SetBadge = function(_, v) tabObj:SetBadge(v) end,
			AddColumn = function(_, cTitle) local c = makeColumn(cTitle) layoutColumns() return c end,
			Select = function() selectTab(tabObj) end,
		}
	end

	task.spawn(function()
		while outer.Parent do
			pcall(function()
				if outer.Visible then
					local okF, fps = pcall(function() return math.floor(workspace:GetRealPhysicsFPS() + 0.5) end)
					if okF and fps then
						fps = math.clamp(fps, 0, 999)
						fpsStat.Text = buildStat("FPS", tostring(fps), fps >= 50 and C.Green or (fps >= 30 and C.Amber or C.Red))
					end
					local okP, ping = pcall(function() return math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
					if okP and ping then
						ping = math.max(0, ping)
						pingStat.Text = buildStat("Ping", ping .. "ms", ping <= 80 and C.Green or (ping <= 160 and C.Amber or C.Red))
					end
				end
			end)
			task.wait(1)
		end
	end)

	local function Rewire()
		if viewportConn then viewportConn:Disconnect() viewportConn = nil end
		local cam = workspace.CurrentCamera
		if cam then
			viewportConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if not minimized then applyGeometry(false) end
			end)
		end
		if not minimized then applyGeometry(false) end
	end
	Rewire()
	cameraConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(Rewire)

	return winApi
end

return KazeLarge
