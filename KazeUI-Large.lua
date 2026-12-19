local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local StatsService = game:GetService("Stats")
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
		return id > 0 and ("rbxassetid://" .. tostring(math.floor(id))) or ""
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
	sg.Name = name .. "_" .. Rnd(6)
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
	cameraLockDepth = cameraLockDepth + 1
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
	if type(id) == "number" then
		return id > 0 and ("rbxassetid://" .. tostring(math.floor(id))) or ""
	end
	id = tostring(id):gsub("^%s+", ""):gsub("%s+$", "")
	if id == "" or id == "0" then return "" end
	local cached = FormatCache[id]
	if cached ~= nil then return cached end
	local out = ""
	local mapped = IconsMap[string.lower(id)]
	if mapped then
		out = ToAssetId(mapped)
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
	Card = Color3.fromRGB(14, 17, 27),
	CardHi = Color3.fromRGB(20, 24, 38),
	Line = Color3.fromRGB(36, 42, 60),
	LineSoft = Color3.fromRGB(25, 30, 44),
	Text = Color3.fromRGB(238, 242, 250),
	Muted = Color3.fromRGB(152, 160, 182),
	Dim = Color3.fromRGB(104, 112, 134),
	Blue = Color3.fromRGB(59, 130, 246),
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
local T_GEO = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local T_NOTIF_HOLDER_IN = TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local T_NOTIF_IN = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_NOTIF_OUT = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In)
local T_NOTIF_SHRINK = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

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
local function MakePill(parentFrame, mini, registerAccent)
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
	local currentState = false
	if registerAccent then
		registerAccent(function(c)
			if currentState and typeof(c) == "Color3" then pill.BackgroundColor3 = c end
		end)
	end
	local function apply(v, instant)
		currentState = v and true or false
		local pos = currentState and U2(1, mini and -14 or -20, 0.5, 0) or U2(0, 2, 0.5, 0)
		local col = currentState and KazeLarge.Accent or C.Off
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

local MAX_NOTIFS, ActiveNotifs = 12, {}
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
	close.Position = UDim2.new(1, -12, 0, 12)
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
	local ef = TweenService:Create(card, T_NOTIF_IN, { Position = UDim2.new(0, 12, 0, 10) })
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
		if entry and pcall(entry.Set, val) then applied = applied + 1 end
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

local function ParseOpenButtonSize(obCfg)
	local s = obCfg.Size
	if typeof(s) == "UDim2" then
		return math.max(36, s.X.Offset), math.max(36, s.Y.Offset)
	elseif typeof(s) == "Vector2" then
		return math.max(36, math.floor(s.X + 0.5)), math.max(36, math.floor(s.Y + 0.5))
	elseif type(s) == "table" then
		local w = tonumber(s[1] or s.W or s.Width or s.X) or 44
		local h = tonumber(s[2] or s.H or s.Height or s.Y) or w
		return math.max(36, math.floor(w + 0.5)), math.max(36, math.floor(h + 0.5))
	elseif type(s) == "number" then
		return math.max(36, math.floor(s + 0.5)), math.max(36, math.floor(s + 0.5))
	end
	return 44, 44
end

function KazeLarge:CreateWindow(cfg)
	cfg = cfg or {}
	local titleStr = tostring(cfg.Title or "KAZE•UI")
	local verStr = tostring(cfg.Version or "v4.0.0")
	local subStr = tostring(cfg.Subtitle or "Large")
	local exitTitle = tostring(cfg.ExitTitle or "Exit Kaze Hub?")
	local showExit = cfg.ExitButton == true
	local accent = typeof(cfg.Glow) == "Color3" and cfg.Glow or self.Accent
	self.Accent = accent

	local MARGIN = N(12)
	local TOP_SAFE = N(66)
	local TOP_H = N(52)
	local SIDEBAR = N(204)
	local PAD = N(16)
	local SEARCH_H = N(42)
	local DOT = N(14)
	local COL_GAP = N(14)

	local normalW, normalH = N(DESIGN_W), N(DESIGN_H)
	local posX, posY = 0, 0
	local currentW, currentH = normalW, normalH
	local maximized, minimized = false, false
	local geoTween = nil
	local relayoutFns = {}
	local visualRefreshFns = {}
	local accentCallbacks = {}

	local function registerAccent(fn) table.insert(accentCallbacks, fn) end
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
	stroke.Thickness = TH(1.6)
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
		local minX = math.min(MARGIN, vp.X - w - MARGIN)
		local maxX = math.max(MARGIN, vp.X - w - MARGIN)
		local minY = math.min(TOP_SAFE, vp.Y - h - MARGIN)
		local maxY = math.max(TOP_SAFE, vp.Y - h - MARGIN)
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
	leftCluster.Size = U2(0, 0, 1, 0)
	leftCluster.AutomaticSize = Enum.AutomaticSize.X
	leftCluster.BackgroundTransparency = 1
	leftCluster.Parent = topBar
	local ll = Instance.new("UIListLayout", leftCluster)
	ll.FillDirection = Enum.FillDirection.Horizontal
	ll.VerticalAlignment = Enum.VerticalAlignment.Center
	ll.SortOrder = Enum.SortOrder.LayoutOrder
	ll.Padding = UD(0, 8)
	local brand = Instance.new("TextLabel")
	brand.Size = U2(0, 0, 1, 0)
	brand.AutomaticSize = Enum.AutomaticSize.X
	brand.BackgroundTransparency = 1
	brand.Font = Enum.Font.GothamBlack
	brand.TextSize = TS(16)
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
	registerAccent(function(c) if typeof(c) == "Color3" then brand.Text = buildBrand(c) end end)
	local ver = Instance.new("TextLabel")
	ver.Size = U2(0, 0, 1, 0)
	ver.AutomaticSize = Enum.AutomaticSize.X
	ver.BackgroundTransparency = 1
	ver.Font = Enum.Font.GothamMedium
	ver.TextSize = TS(12)
	ver.TextXAlignment = Enum.TextXAlignment.Left
	ver.TextYAlignment = Enum.TextYAlignment.Center
	ver.TextColor3 = C.Dim
	ver.Text = subStr .. " · " .. verStr
	ver.LayoutOrder = 2
	ver.Parent = leftCluster

	local rightCluster = Instance.new("Frame")
	rightCluster.AnchorPoint = Vector2.new(1, 0.5)
	rightCluster.Position = U2(1, -16, 0.5, 0)
	rightCluster.Size = U2(0, 0, 1, 0)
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
		l.TextSize = TS(12)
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
		b.MouseEnter:Connect(function() TweenService:Create(b, T_FAST, { BackgroundColor3 = hoverColor }):Play() end)
		b.MouseLeave:Connect(function() TweenService:Create(b, T_FAST, { BackgroundColor3 = color }):Play() end)
		return b
	end
	local bGreen = trafficDot(3, C.Green, Color3.fromRGB(134, 239, 172))
	local bYellow = trafficDot(4, C.Amber, Color3.fromRGB(250, 204, 21))
	local bRed = trafficDot(5, C.Red, Color3.fromRGB(252, 105, 105))
	bRed.Visible = showExit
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
	searchBox.Size = U2(1, -46, 1, 0)
	searchBox.Position = U2(0, 40, 0, 0)
	searchBox.BackgroundTransparency = 1
	searchBox.Font = Enum.Font.GothamMedium
	searchBox.TextSize = TS(13)
	searchBox.TextColor3 = C.Text
	searchBox.PlaceholderColor3 = C.Dim
	searchBox.PlaceholderText = "Search features, toggles, or options..."
	searchBox.Text = ""
	searchBox.ClearTextOnFocus = false
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.Parent = search
	local pagesTop = N(14) + SEARCH_H + N(12)
	local pagesHolder = Instance.new("Frame")
	pagesHolder.Size = UDim2.new(1, 0, 1, -(pagesTop + N(14)))
	pagesHolder.Position = UDim2.fromOffset(0, pagesTop)
	pagesHolder.BackgroundTransparency = 1
	pagesHolder.ClipsDescendants = true
	pagesHolder.Parent = content

	-- KazeUI-Small style floating OpenButton (Circle / Square icon + fallback initial)
	local obCfg = type(cfg.OpenButton) == "table" and cfg.OpenButton or {}
	local obScale = tonumber(obCfg.Scale) or 1
	local openBtnHidable = (obCfg.Hidable == true)
	local openBtnShape = tostring(obCfg.Shape or "Circle"):lower()
	local openBtnFill = (obCfg.FullBleed ~= false)
	local openBtnText = tostring(obCfg.Text or string.upper(string.sub(titleStr, 1, 1)))
	local baseW, baseH = ParseOpenButtonSize(obCfg)
	local miniW, miniH = N(baseW * obScale), N(baseH * obScale)

	local openBtn = Instance.new("TextButton")
	openBtn.Name = "OpenButton"
	openBtn.Size = UDim2.fromOffset(miniW, miniH)
	openBtn.Position = obCfg.Position or U2(0, 24, 0, 86)
	openBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	openBtn.BorderSizePixel = 0
	openBtn.Text = ""
	openBtn.AutoButtonColor = false
	openBtn.ClipsDescendants = true
	openBtn.ZIndex = 999
	openBtn.Visible = not openBtnHidable
	openBtn.Parent = OpenButtonGui

	local openCorner = Instance.new("UICorner", openBtn)
	openCorner.CornerRadius = (openBtnShape == "square") and UD(0, 10) or UDim.new(1, 0)

	local openStroke = Instance.new("UIStroke", openBtn)
	openStroke.Thickness = TH(1.5)
	openStroke.Color = accent
	openStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	registerAccent(function(c) if typeof(c) == "Color3" then openStroke.Color = c end end)

	local openImg = Instance.new("ImageLabel")
	openImg.Name = "OpenIcon"
	openImg.AnchorPoint = Vector2.new(0.5, 0.5)
	openImg.Position = UDim2.fromScale(0.5, 0.5)
	openImg.Size = openBtnFill and UDim2.fromScale(1, 1) or UDim2.new(0.68, 0, 0.68, 0)
	openImg.BackgroundTransparency = 1
	openImg.ScaleType = openBtnFill and Enum.ScaleType.Crop or Enum.ScaleType.Fit
	openImg.ImageColor3 = Color3.new(1, 1, 1)
	openImg.Visible = false
	openImg.Parent = openBtn
	Instance.new("UICorner", openImg).CornerRadius = openCorner.CornerRadius

	local openLbl = Instance.new("TextLabel")
	openLbl.Name = "OpenLabel"
	openLbl.Size = UDim2.fromScale(1, 1)
	openLbl.BackgroundTransparency = 1
	openLbl.Font = Enum.Font.GothamBlack
	openLbl.TextSize = TS(14)
	openLbl.TextColor3 = Color3.new(1, 1, 1)
	openLbl.Text = openBtnText
	openLbl.Visible = true
	openLbl.Parent = openBtn

	local function applyOpenIcon(asset)
		local resolved = FormatImage(asset)
		if resolved ~= "" then
			openImg.Image = resolved
			openImg.Visible = true
			openLbl.Visible = false
			pcall(function() ContentProvider:PreloadAsync({ openImg }) end)
		else
			openImg.Image = ""
			openImg.Visible = false
			openLbl.Visible = true
		end
	end
	if obCfg.Icon ~= nil then applyOpenIcon(obCfg.Icon) end

	local function setOpenButtonSize(w, h)
		baseW = math.max(36, tonumber(w) or baseW)
		baseH = math.max(36, (h ~= nil and tonumber(h)) or baseH)
		miniW = math.clamp(N(baseW * obScale), N(36), N(96))
		miniH = math.clamp(N(baseH * obScale), N(36), N(96))
		openBtn.Size = UDim2.fromOffset(miniW, miniH)
		openCorner.CornerRadius = (openBtnShape == "square") and UD(0, 10) or UDim.new(1, 0)
		local vp = Viewport()
		local nx = math.clamp(openBtn.Position.X.Offset, MARGIN, math.max(MARGIN, vp.X - miniW - MARGIN))
		local ny = math.clamp(openBtn.Position.Y.Offset, TOP_SAFE, math.max(TOP_SAFE, vp.Y - miniH - MARGIN))
		openBtn.Position = UDim2.fromOffset(nx, ny)
	end
	setOpenButtonSize(baseW, baseH)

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
		if openBtnHidable then
			openBtn.Visible = true
			openBtn.Size = UDim2.fromOffset(0, 0)
			TweenService:Create(openBtn, T_SPRING, { Size = UDim2.fromOffset(miniW, miniH) }):Play()
		end
	end
	local function restoreWindow(animate)
		if animate == nil then animate = true end
		if not minimized and outer.Visible then return end
		minimized = false
		cancelHideThread()
		outer.Visible = true
		if openBtnHidable then openBtn.Visible = false end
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
		if minimized then
			minimized = false
			cancelHideThread()
			outer.Visible = true
		end
		applyGeometry(true)
		RefreshVisuals()
	end)

	local viewportConn, cameraConn = nil, nil
	local destroyedFlag = false
	local function destroyAll()
		if destroyedFlag then return end
		destroyedFlag = true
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
	local confirmOpen = false
	local function ShowCloseConfirm()
		if not showExit or confirmOpen then return end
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
		dTitle.Position = U2(0, 20, 0, 26)
		dTitle.BackgroundTransparency = 1
		dTitle.Text = exitTitle
		dTitle.Font = Enum.Font.GothamBold
		dTitle.TextSize = TS(15)
		dTitle.TextColor3 = C.Red
		dTitle.ZIndex = 102
		local dBody = Instance.new("TextLabel", dlg)
		dBody.Size = UDim2.new(1, -40, 0, 34)
		dBody.Position = U2(0, 20, 0, 56)
		dBody.BackgroundTransparency = 1
		dBody.Text = "This closes the interface and unloads every element."
		dBody.Font = Enum.Font.GothamMedium
		dBody.TextSize = TS(12)
		dBody.TextColor3 = C.Muted
		dBody.TextWrapped = true
		dBody.ZIndex = 102
		local btnRow = Instance.new("Frame", dlg)
		btnRow.Size = UDim2.new(1, -40, 0, 34)
		btnRow.Position = U2(0, 20, 1, -48)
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
		cancelBtn.MouseButton1Click:Connect(function()
			dlg:Destroy()
			InteractionBlocker.Visible = false
			confirmOpen = false
		end)
		confirmBtn.MouseButton1Click:Connect(destroyAll)
	end
	if showExit then bRed.MouseButton1Click:Connect(ShowCloseConfirm) end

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
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then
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
		openBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				stop()
				dragInput = input
				dragStart = input.Position
				startPos = openBtn.Position
				moved = false
				moveConn = UIS.InputChanged:Connect(function(ch)
					if dragInput and ch == dragInput then
						local d = ch.Position - dragStart
						if moved or d.Magnitude > 8 then
							moved = true
							local vp = Viewport()
							local nx = math.clamp(math.floor(startPos.X.Offset + d.X + 0.5), MARGIN, math.max(MARGIN, vp.X - miniW - MARGIN))
							local ny = math.clamp(math.floor(startPos.Y.Offset + d.Y + 0.5), TOP_SAFE, math.max(TOP_SAFE, vp.Y - miniH - MARGIN))
							openBtn.Position = UDim2.fromOffset(nx, ny)
						end
					end
				end)
				endConn = input.InputEnded:Connect(function(ended)
					if dragInput and ended == dragInput then
						local wasMoved = moved
						stop()
						dragInput = nil
						if not wasMoved then
							if minimized or not outer.Visible then
								restoreWindow(true)
							elseif not openBtnHidable then
								minimizeWindow()
							end
						end
						task.delay(0.08, function() moved = false end)
					end
				end)
			end
		end)
		openBtn.Destroying:Connect(stop)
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
	local minRW = math.max(N(320), tonumber(cfg.MinWidth) or 0)
	local minRH = math.max(N(240), tonumber(cfg.MinHeight) or 0)
	do
		local rInput, rStart, rSize = nil, nil, nil
		local rMove, rEnd = nil, nil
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
		t.Btn.BackgroundColor3 = on and Color3.fromRGB(20, 27, 46) or C.Window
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
	registerAccent(function() for _, t in ipairs(tabs) do paintTab(t, t == activeTab) end end)
	table.insert(visualRefreshFns, function() for _, t in ipairs(tabs) do paintTab(t, t == activeTab) end end)

	local winApi = {
		ScreenGui = ScreenGui,
		OpenButtonGui = OpenButtonGui,
		OpenButton = openBtn,
		Frame = outer,
		Minimize = function() minimizeWindow() end,
		Show = function() restoreWindow(true) end,
		ToggleVisible = function() if minimized or not outer.Visible then restoreWindow(true) else minimizeWindow() end end,
		SetVisible = function(_, vis) if vis then restoreWindow(true) else minimizeWindow() end end,
		SetStatus = function() end,
		SetAccent = function(_, col) setAccent(col) end,
		SetOpenButtonSize = function(_, w, h) setOpenButtonSize(w, h) end,
		SetOpenButtonScale = function(_, mult)
			obScale = tonumber(mult) or 1
			setOpenButtonSize(baseW, baseH)
		end,
		SetOpenButtonIcon = function(_, id) applyOpenIcon(id) end,
		SetIcon = function(_, id) applyOpenIcon(id) end,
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
			local q = string.lower(searchBox.Text)
			for _, g in ipairs(tabObj.Groups) do
				local any = false
				for _, e in ipairs(g.Entries) do
					local match = q == "" or string.find(e.Title, q, 1, true) ~= nil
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

		local function makeColumn()
			local colFrame = Instance.new("Frame")
			colFrame.Size = UDim2.new(0, 100, 1, 0)
			colFrame.BackgroundTransparency = 1
			colFrame.ClipsDescendants = true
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
					lb.TextTruncate = Enum.TextTruncate.AtEnd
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
					rowLabel(row, t2.Icon or "toggle-left", t2.Title, 96)
					local _, _, applyPill = MakePill(row, t2.Mini, registerAccent)
					local function applyState(v, instant)
						state = v and true or false
						applyPill(state, instant)
					end
					applyState(state, true)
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
					return FinishElement(a, t2.Flag, row)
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
					local function snap(v)
						v = math.clamp(tonumber(v) or minV, minV, maxV)
						return minV + math.floor((v - minV) / step + 0.5) * step
					end
					local val = snap(sCfg.Default ~= nil and sCfg.Default or minV)
					local row = newRow(46)
					rowLabel(row, sCfg.Icon or "sliders-horizontal", sCfg.Title, 250)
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
					registerAccent(function(c)
						if typeof(c) == "Color3" then
							valLbl.TextColor3 = c
							fill.BackgroundColor3 = c
						end
					end)
					local knob = Instance.new("Frame")
					knob.AnchorPoint = Vector2.new(0.5, 0.5)
					knob.Size = U2(0, 14, 0, 14)
					knob.BackgroundColor3 = Color3.new(1, 1, 1)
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
					register(row, sCfg.Title)
					local a = { Frame = row, GetValue = function() return val end, SetValue = function(_, v) setVal(v, true) end }
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					RegFlag(sCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, sCfg.Flag, row)
				end

				function api:Stepper(sCfg)
					sCfg = sCfg or {}
					local minV = tonumber(sCfg.Min) or 0
					local maxV = tonumber(sCfg.Max) or 10
					local step = tonumber(sCfg.Step) or 1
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
					registerAccent(function(c) if typeof(c) == "Color3" then valLbl.TextColor3 = c end end)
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
					return FinishElement(a, sCfg.Flag, row)
				end

				function api:Button(bCfg)
					bCfg = bCfg or {}
					local cb = bCfg.Callback
					local isLocked = bCfg.Locked == true
					local row = newRow(48)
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
					local titleLab = Instance.new("TextLabel")
					titleLab.Size = UDim2.new(1, -N(52), 1, 0)
					titleLab.Position = U2(0, 14, 0, 0)
					titleLab.BackgroundTransparency = 1
					titleLab.Font = Enum.Font.GothamBold
					titleLab.TextSize = TS(13)
					titleLab.TextXAlignment = Enum.TextXAlignment.Left
					titleLab.TextYAlignment = Enum.TextYAlignment.Center
					titleLab.TextColor3 = C.Text
					titleLab.Text = tostring(bCfg.Title or "Button")
					titleLab.Parent = press
					local arrow = Instance.new("ImageLabel")
					arrow.AnchorPoint = Vector2.new(1, 0.5)
					arrow.Position = U2(1, -12, 0.5, 0)
					arrow.Size = U2(0, 16, 0, 16)
					arrow.BackgroundTransparency = 1
					arrow.Image = isLocked and LOCK_ICON or ARROW_ICON
					arrow.ImageColor3 = C.Muted
					arrow.Parent = press
					local click = Instance.new("TextButton")
					click.Size = UDim2.fromScale(1, 1)
					click.BackgroundTransparency = 1
					click.Text = ""
					click.Parent = press
					click.MouseButton1Click:Connect(function()
						if not isLocked and typeof(cb) == "function" then task.spawn(cb) end
					end)
					register(row, bCfg.Title)
					return FinishElement({ Frame = row, SetLocked = function(_, s) isLocked = s ~= false end }, nil, row)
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
					rp.PaddingTop = UD(0, 8) rp.PaddingBottom = UD(0, 10) rp.PaddingLeft = UD(0, 16) rp.PaddingRight = UD(0, 16)
					local rl2 = Instance.new("UIListLayout", row)
					rl2.Padding = UD(0, 4)
					local tl = Instance.new("TextLabel")
					tl.Size = UDim2.new(1, 0, 0, 0) tl.AutomaticSize = Enum.AutomaticSize.Y
					tl.BackgroundTransparency = 1 Font = Enum.Font.GothamBold TextSize = TS(13)
					tl.TextXAlignment = Enum.TextXAlignment.Left TextWrapped = true TextColor3 = C.Text
					tl.Text = tostring(pCfg.Title or "") tl.Parent = row
					local bl = Instance.new("TextLabel")
					bl.Size = UDim2.new(1, 0, 0, 0) bl.AutomaticSize = Enum.AutomaticSize.Y
					bl.BackgroundTransparency = 1 Font = Enum.Font.GothamMedium TextSize = TS(12)
					bl.TextXAlignment = Enum.TextXAlignment.Left TextWrapped = true TextColor3 = C.Muted
					bl.Text = tostring(pCfg.Content or "") bl.Parent = row
					register(row, pCfg.Title)
					return FinishElement({ Frame = row }, nil, row)
				end

				function api:Label(txt)
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0) row.AutomaticSize = Enum.AutomaticSize.Y
					row.BackgroundTransparency = 1 row.LayoutOrder = nextOrder() row.Parent = contentFrame
					local lb = Instance.new("TextLabel")
					lb.Size = UDim2.new(1, -N(32), 0, 0) lb.Position = U2(0, 16, 0, 8)
					lb.AutomaticSize = Enum.AutomaticSize.Y BackgroundTransparency = 1
					lb.Font = Enum.Font.GothamMedium TextSize = TS(12) TextXAlignment = Enum.TextXAlignment.Left
					lb.TextColor3 = C.Dim lb.Text = tostring(txt or "") lb.Parent = row
					register(row, txt)
					return FinishElement({ Frame = row }, nil, row)
				end

				function api:Separator()
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 6) row.BackgroundTransparency = 1 row.LayoutOrder = nextOrder() row.Parent = contentFrame
					register(row, "")
					return FinishElement({ Frame = row }, nil, row)
				end

				function api:TextBox(tbCfg)
					tbCfg = tbCfg or {}
					local cb = tbCfg.Callback
					local row = newRow(46)
					rowLabel(row, tbCfg.Icon or "type", tbCfg.Title, 180)
					local field = Instance.new("Frame")
					field.AnchorPoint = Vector2.new(1, 0.5) field.Position = U2(1, -14, 0.5, 0)
					field.Size = U2(0, 150, 0, 28) field.BackgroundColor3 = C.Window field.Parent = row
					Instance.new("UICorner", field).CornerRadius = UD(0, 7)
					local box = Instance.new("TextBox")
					box.Size = U2(1, -14, 1, 0) box.Position = U2(0, 7, 0, 0)
					box.BackgroundTransparency = 1 Font = Enum.Font.GothamMedium TextSize = TS(12)
					box.TextColor3 = C.Text box.PlaceholderText = tostring(tbCfg.Placeholder or "Type here...")
					box.Text = tostring(tbCfg.Default or "") box.ClearTextOnFocus = false box.Parent = field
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
					valLbl.BackgroundTransparency = 1 Font = Enum.Font.GothamMedium TextSize = TS(12)
					valLbl.TextXAlignment = Enum.TextXAlignment.Right TextColor3 = C.Muted Text = selectedSingle valLbl.Parent = row
					local chev = Instance.new("ImageLabel")
					chev.Size = U2(0, 14, 0, 14) chev.AnchorPoint = Vector2.new(1, 0.5) chev.Position = U2(1, -14, 0.5, 0)
					chev.BackgroundTransparency = 1 Image = CHEVRON_ICON ImageColor3 = C.Dim chev.Parent = row
					local menu = Instance.new("Frame")
					menu.Size = UDim2.new(1, 0, 0, 0) menu.AutomaticSize = Enum.AutomaticSize.Y
					menu.BackgroundColor3 = C.Window menu.Visible = false menu.LayoutOrder = nextOrder() menu.Parent = menuParent
					menu:SetAttribute("KazeOpen", false)
					Instance.new("UICorner", menu).CornerRadius = UD(0, 9)
					local mLay = Instance.new("UIListLayout", menu) mLay.Padding = UD(0, 3)
					for i, o in ipairs(opts) do
						local s = tostring(o)
						local item = Instance.new("TextButton")
						item.Size = U2(1, 0, 0, 26) item.BackgroundColor3 = C.Window
						item.Font = Enum.Font.GothamMedium TextSize = TS(12) TextXAlignment = Enum.TextXAlignment.Left
						item.TextColor3 = C.Muted item.Text = "  " .. s item.LayoutOrder = i item.Parent = menu
						item.MouseButton1Click:Connect(function()
							if isMulti then
								selectedMulti[s] = not selectedMulti[s]
								local n = 0 for _, v in pairs(selectedMulti) do if v then n = n + 1 end end
								valLbl.Text = n == 0 and "None" or (n .. " Selected")
								if typeof(cb) == "function" then task.spawn(cb, selectedMulti) end
							else
								selectedSingle = s valLbl.Text = s open = false menu.Visible = false menu:SetAttribute("KazeOpen", false)
								if typeof(cb) == "function" then task.spawn(cb, s) end
							end
						end)
					end
					local click = Instance.new("TextButton")
					click.Size = UDim2.fromScale(1, 1) click.BackgroundTransparency = 1 click.Text = "" click.Parent = row
					HoverRow(row, click)
					click.MouseButton1Click:Connect(function()
						open = not open menu.Visible = open menu:SetAttribute("KazeOpen", open)
						TweenService:Create(chev, T_SPRING, { Rotation = open and 180 or 0 }):Play()
					end)
					register(row, dCfg.Title, { menu })
					return FinishElement({ Frame = row }, dCfg.Flag, row)
				end

				function api:BoxDropdown(bCfg) return api:Dropdown(bCfg) end
				function api:MultiSelect(mCfg) return api:Dropdown(mCfg) end
				function api:CheckboxRow(cCfg) return api:Dropdown(cCfg) end
				function api:Keybind(kCfg) return api:Button(kCfg) end
				function api:ColorPicker(cCfg) return api:Button(cCfg) end

				return api
			end

			local function makeGroup(gCfg)
				gCfg = gCfg or {}
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, 0, 0, 0) card.AutomaticSize = Enum.AutomaticSize.Y
				card.BackgroundColor3 = C.Card card.ClipsDescendants = false card.Parent = scroller
				Instance.new("UICorner", card).CornerRadius = UD(0, 14)
				local cSt = Instance.new("UIStroke", card) cSt.Thickness = TH(1) cSt.Color = C.LineSoft
				local cardList = Instance.new("UIListLayout", card) cardList.SortOrder = Enum.SortOrder.LayoutOrder
				local header = Instance.new("Frame") header.Size = U2(1, 0, 0, 44) header.BackgroundTransparency = 1 header.LayoutOrder = 1 header.Parent = card
				local hIcon = Instance.new("ImageLabel") hIcon.Size = U2(0, 17, 0, 17) hIcon.Position = U2(0, 16, 0.5, -8)
				hIcon.BackgroundTransparency = 1 hIcon.Image = ResolveIcon(gCfg.Icon or "layers") hIcon.ImageColor3 = KazeLarge.Accent hIcon.Parent = header
				registerAccent(function(c) if typeof(c) == "Color3" then hIcon.ImageColor3 = c end end)
				local hTxt = Instance.new("TextLabel") hTxt.Size = U2(1, -70, 1, 0) hTxt.Position = U2(0, 42, 0, 0)
				hTxt.BackgroundTransparency = 1 Font = Enum.Font.GothamBold TextSize = TS(13) TextXAlignment = Enum.TextXAlignment.Left
				hTxt.TextColor3 = C.Muted hTxt.Text = string.upper(tostring(gCfg.Title or "GROUP")) hTxt.Parent = header
				local content = Instance.new("Frame") content.Size = UDim2.new(1, 0, 0, 0) content.AutomaticSize = Enum.AutomaticSize.Y
				content.BackgroundTransparency = 1 content.LayoutOrder = 2 content.Parent = card
				local cList = Instance.new("UIListLayout", content) cList.SortOrder = Enum.SortOrder.LayoutOrder
				local order, entries = 0, {}
				local function nextOrder() order = order + 1 return order end
				local function register(row, title, extras)
					local e = { Row = row, Title = string.lower(tostring(title or "")), Extras = extras or {} }
					table.insert(entries, e)
					return e
				end
				table.insert(tabObj.Groups, { Card = card, Entries = entries, IsOpen = function() return true end, SetOpen = function() end })
				local groupApi = BuildElements({ content = content, menuParent = content, register = register, nextOrder = nextOrder })
				function groupApi:SectionUI(sCfg) return makeGroup(sCfg) end
				return groupApi
			end

			function colApi:Group(gCfg) currentGroup = makeGroup(gCfg) return currentGroup end
			colApi.Section = colApi.Group
			return colApi
		end

		local leftCol = makeColumn()
		local rightCol = makeColumn()
		btn.MouseButton1Click:Connect(function() selectTab(tabObj) end)
		table.insert(tabs, tabObj)
		if #tabs == 1 then selectTab(tabObj) end
		layoutColumns()
		return { Left = leftCol, Right = rightCol, Button = btn, Page = page, Select = function() selectTab(tabObj) end }
	end

	local pingItem = nil
	task.spawn(function()
		while not destroyedFlag and outer.Parent and ScreenGui.Parent do
			if outer.Visible then
				local okF, fps = pcall(workspace.GetRealPhysicsFPS, workspace)
				if okF and type(fps) == "number" then
					fps = math.clamp(math.floor(fps + 0.5), 0, 999)
					fpsStat.Text = buildStat("FPS", tostring(fps), fps >= 50 and C.Green or (fps >= 30 and C.Amber or C.Red))
				end
				if not pingItem then pcall(function() pingItem = StatsService.Network.ServerStatsItem["Data Ping"] end) end
				if pingItem then
					local okP, ping = pcall(pingItem.GetValue, pingItem)
					if okP and type(ping) == "number" then
						ping = math.max(0, math.floor(ping + 0.5))
						pingStat.Text = buildStat("Ping", ping .. "ms", ping <= 80 and C.Green or (ping <= 160 and C.Amber or C.Red))
					end
				end
			end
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
