--==============================================================================
-- KAZE•UI LARGE  v6.23.0  "SECTIONUI LAYOUT LOCK"
--  • FIXED the giant empty gap inside group cards after a SectionUI collapses:
--    the accent rail used to feed its own height back into the auto-sized
--    wrapper, latching a stale height. The section now uses an explicit
--    stack → box height chain, and the rail is a scale-height child of a
--    fixed-height box (no layout, no feedback loop).
--  • FIXED badge count drifting (6 → 9 → 6): count is computed once from the
--    registered element rows and never re-counted on expand/collapse.
--  • FIXED player tiles rendering as blank circles: Player instances are now
--    resolved to avatars BEFORE any tool lookup, and tool lookup refuses Players.
--  • Keeps: free drag, EnumType keybinds, raw-size open button, measured exit
--    dialog, GetFlag false fix, no truncation, camera lock, resize, configs.
--==============================================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local StatsService = game:GetService("Stats")
local ContentProvider = game:GetService("ContentProvider")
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

--============================ CAMERA LOCK =====================================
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

--============================ ICONS ===========================================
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

--==================== INTEGER PIXEL METRICS ===================================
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

--============================ PALETTE =========================================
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

--============================ AVATAR ENGINE ===================================
local AvatarCache, AvatarPending = {}, {}
local function PaintAvatarPlaceholder(iconImg)
	iconImg.Image = ResolveIcon("user")
	iconImg.ImageColor3 = C.Dim
	iconImg.ScaleType = Enum.ScaleType.Fit
	iconImg:SetAttribute("KazeFullColor", nil)
end
local function LoadAvatar(iconImg, userId)
	userId = tonumber(userId)
	if not userId or userId <= 0 then
		PaintAvatarPlaceholder(iconImg)
		return
	end
	iconImg.ScaleType = Enum.ScaleType.Crop
	local cached = AvatarCache[userId]
	if cached then
		iconImg.Image = cached
		iconImg.ImageColor3 = Color3.new(1, 1, 1)
		iconImg:SetAttribute("KazeFullColor", true)
		return
	end
	iconImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150"
	iconImg.ImageColor3 = Color3.new(1, 1, 1)
	iconImg:SetAttribute("KazeFullColor", true)

	task.delay(1.4, function()
		if not iconImg.Parent then return end
		if AvatarCache[userId] then return end
		local loaded = false
		pcall(function() loaded = iconImg.IsLoaded end)
		if not loaded then PaintAvatarPlaceholder(iconImg) end
	end)

	if AvatarPending[userId] then
		table.insert(AvatarPending[userId], iconImg)
		return
	end
	AvatarPending[userId] = { iconImg }
	task.spawn(function()
		local content
		for attempt = 1, 3 do
			local ok, res = pcall(function()
				return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			if ok and type(res) == "string" and res ~= "" then
				content = res
				break
			end
			task.wait(0.3 * attempt)
		end
		local waiters = AvatarPending[userId] or {}
		AvatarPending[userId] = nil
		if not content then return end
		AvatarCache[userId] = content
		for _, img in ipairs(waiters) do
			if img.Parent then
				img.Image = content
				img.ImageColor3 = Color3.new(1, 1, 1)
				img.ScaleType = Enum.ScaleType.Crop
				img:SetAttribute("KazeFullColor", true)
			end
		end
	end)
end

--============================ HELPERS =========================================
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
	row.BackgroundTransparency = (row:GetAttribute("KazePanel") == true) and 0.25 or 1
	if clickBtn then
		clickBtn.MouseEnter:Connect(function()
			local panel = row:GetAttribute("KazePanel") == true
			TweenService:Create(row, T_FAST, { BackgroundTransparency = panel and 0.1 or 0.45 }):Play()
		end)
		clickBtn.MouseLeave:Connect(function()
			local panel = row:GetAttribute("KazePanel") == true
			TweenService:Create(row, T_FAST, { BackgroundTransparency = panel and 0.25 or 1 }):Play()
		end)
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
	if entry and entry.Get then
		local ok, v = pcall(entry.Get)
		if ok then return v end
	end
	return nil
end
function KazeLarge:SetFlag(flag, val)
	local entry = self.Flags[tostring(flag or "")]
	if entry and entry.Set then return pcall(entry.Set, val) end
	return false
end

--============================ NOTIFICATIONS ===================================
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
	local shadow = Instance.new("Frame", card)
	shadow.Size = UDim2.new(1, N(6), 1, N(6))
	shadow.Position = U2(0, -3, 0, -3)
	shadow.BackgroundTransparency = 1
	shadow.ZIndex = -1
	Instance.new("UICorner", shadow).CornerRadius = UD(0, 22)
	local shSt = Instance.new("UIStroke", shadow)
	shSt.Thickness = TH(3)
	shSt.Color = Color3.new(0, 0, 0)
	shSt.Transparency = 0.8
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
	tl.TextTruncate = Enum.TextTruncate.None
	tl.TextColor3 = (typeof(cfg.TitleColor) == "Color3") and cfg.TitleColor or KazeLarge.Accent
	local cl = Instance.new("TextLabel", card)
	cl.Size = UDim2.new(0, maxW, 0, cH)
	cl.Position = UDim2.fromOffset(padX, N(12) + tH + N(4))
	cl.BackgroundTransparency = 1
	cl.Text = content
	cl.Font = Enum.Font.GothamMedium
	cl.TextSize = TS(12)
	cl.TextWrapped = true
	cl.TextTruncate = Enum.TextTruncate.None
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

--============================ CONFIGS =========================================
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

--============================ WINDOW ==========================================
function KazeLarge:CreateWindow(cfg)
	cfg = cfg or {}
	local titleStr = tostring(cfg.Title or "KAZE•UI")
	local verStr = tostring(cfg.Version or "v4.0.0")
	local subStr = tostring(cfg.Subtitle or "Large")
	local exitTitle = tostring(cfg.ExitTitle or "Exit Kaze Hub?")
	local showExitButton = cfg.ShowExitButton ~= false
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
	local KEEP_VISIBLE = 80
	local function clampPosition(x, y, w, h, vp)
		local minX, maxX = KEEP_VISIBLE - w, vp.X - KEEP_VISIBLE
		local minY, maxY = KEEP_VISIBLE - h, vp.Y - KEEP_VISIBLE
		if minX > maxX then minX, maxX = maxX, minX end
		if minY > maxY then minY, maxY = maxY, minY end
		return math.clamp(x, minX, maxX), math.clamp(y, minY, maxY)
	end
	local function computeGeometry()
		local vp = Viewport()
		local maxW = math.max(200, vp.X - MARGIN * 2)
		local maxH = math.max(160, vp.Y - MARGIN * 2)
		if maximized then return maxW, math.max(160, vp.Y - TOP_SAFE - MARGIN), MARGIN, TOP_SAFE end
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

	--========================= TOP BAR ========================================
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
	table.insert(accentCallbacks, function(c) if typeof(c) == "Color3" then brand.Text = buildBrand(c) end end)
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
	bRed.Visible = showExitButton
	local topDiv = Instance.new("Frame")
	topDiv.Size = UDim2.new(1, 0, 0, TH(1))
	topDiv.Position = UDim2.new(0, 0, 1, -TH(1))
	topDiv.BackgroundColor3 = C.LineSoft
	topDiv.BorderSizePixel = 0
	topDiv.Parent = topBar

	--========================= BODY / SIDEBAR =================================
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
	searchBox.PlaceholderText = "Find controls and options..."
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

	--========================= OPEN BUTTON ====================================
	local obCfg = type(cfg.OpenButton) == "table" and cfg.OpenButton or {}
	local requestedOpenSize = obCfg.Size
	local openW, openH = 60, 60
	if typeof(requestedOpenSize) == "UDim2" then
		if requestedOpenSize.X.Offset > 0 then openW = requestedOpenSize.X.Offset end
		if requestedOpenSize.Y.Offset > 0 then openH = requestedOpenSize.Y.Offset end
	elseif type(requestedOpenSize) == "number" then
		openW, openH = requestedOpenSize, requestedOpenSize
	end
	local miniW = math.clamp(openW, 28, 160)
	local miniH = math.clamp(openH, 28, 160)
	local openButtonHidable = obCfg.Hidable == true
	local openButtonShape = tostring(obCfg.Shape or "Circle"):lower()

	local miniBtn = Instance.new("TextButton")
	miniBtn.Name = "KazeOpenButton"
	miniBtn.Size = UDim2.fromOffset(miniW, miniH)
	miniBtn.Position = UDim2.fromOffset(24, TOP_SAFE + 12)
	miniBtn.BackgroundTransparency = 1
	miniBtn.Text = ""
	miniBtn.AutoButtonColor = false
	miniBtn.Visible = not openButtonHidable
	miniBtn.ZIndex = 999
	miniBtn.Parent = OpenButtonGui

	local miniIcon = Instance.new("ImageLabel")
	miniIcon.Size = UDim2.fromScale(1, 1)
	miniIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	miniIcon.Position = UDim2.fromScale(0.5, 0.5)
	miniIcon.BackgroundColor3 = C.Card
	miniIcon.BackgroundTransparency = 0.08
	miniIcon.BorderSizePixel = 0
	miniIcon.ScaleType = Enum.ScaleType.Fit
	miniIcon.Image = ResolveIcon(obCfg.Icon or cfg.Icon or "house")
	miniIcon.ImageColor3 = C.Text
	miniIcon.ZIndex = 1000
	miniIcon.Parent = miniBtn

	local miniIconCorner = Instance.new("UICorner", miniIcon)
	local miniStroke = Instance.new("UIStroke", miniIcon)
	miniStroke.Thickness = 2
	miniStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	miniStroke.Color = accent
	table.insert(accentCallbacks, function(c) if typeof(c) == "Color3" then miniStroke.Color = c end end)

	local function applyOpenButtonShape()
		if openButtonShape == "square" then
			local side = math.min(miniW, miniH)
			miniIconCorner.CornerRadius = UDim.new(0, math.max(8, math.floor(side * 0.22)))
		else
			miniIconCorner.CornerRadius = UDim.new(1, 0)
		end
	end
	applyOpenButtonShape()

	local function setOpenButtonSize(size)
		local w, h
		if typeof(size) == "UDim2" then
			w, h = size.X.Offset, size.Y.Offset
		elseif type(size) == "number" then
			w, h = size, size
		else
			return false
		end
		if w <= 0 or h <= 0 then return false end
		miniW = math.clamp(w, 28, 160)
		miniH = math.clamp(h, 28, 160)
		miniBtn.Size = UDim2.fromOffset(miniW, miniH)
		applyOpenButtonShape()
		return true
	end

	--========================= STATE MACHINE ==================================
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
		if openButtonHidable then miniBtn.Visible = true end
		hideDelayThread = task.delay(T_GEO.Time + 0.02, function()
			hideDelayThread = nil
			if minimized then outer.Visible = false end
		end)
	end
	local function restoreWindow(animate)
		if animate == nil then animate = true end
		if not minimized then return end
		minimized = false
		cancelHideThread()
		outer.Visible = true
		if openButtonHidable then miniBtn.Visible = false end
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
			if openButtonHidable then miniBtn.Visible = false end
		end
		applyGeometry(true)
		RefreshVisuals()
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

	--========================= EXIT CONFIRM ===================================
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
		if confirmOpen then return end
		confirmOpen = true
		bGreen.Active = false bYellow.Active = false bRed.Active = false
		InteractionBlocker.Visible = true
		TweenService:Create(InteractionBlocker, T_FAST, { BackgroundTransparency = 0.65 }):Play()

		local dlgW = N(340)
		local sidePad = N(28)
		local textW = dlgW - sidePad * 2
		local padTop = N(20)
		local iconS = N(26)
		local gap1 = N(12)
		local titleH = N(22)
		local gap2 = N(8)
		local bodyMsg = "This closes the interface and unloads every element."
		local bSize = MeasureText(bodyMsg, TS(12), Enum.Font.GothamMedium, textW)
		local bodyH = math.max(TS(14), math.ceil(bSize.Y))
		local gap3 = N(18)
		local btnH = N(36)
		local padBot = N(20)
		local dlgH = padTop + iconS + gap1 + titleH + gap2 + bodyH + gap3 + btnH + padBot

		local dlg = Instance.new("Frame")
		dlg.AnchorPoint = Vector2.new(0.5, 0.5)
		dlg.Position = UDim2.fromScale(0.5, 0.45)
		dlg.Size = UDim2.fromOffset(dlgW, dlgH)
		dlg.BackgroundColor3 = C.Card
		dlg.BorderSizePixel = 0
		dlg.ZIndex = 101
		dlg.Active = true
		dlg.Parent = outer
		Instance.new("UICorner", dlg).CornerRadius = UD(0, 16)
		local dSt = Instance.new("UIStroke", dlg)
		dSt.Thickness = TH(1.5)
		dSt.Color = C.Red

		local dIcon = Instance.new("ImageLabel", dlg)
		dIcon.AnchorPoint = Vector2.new(0.5, 0)
		dIcon.Position = UDim2.new(0.5, 0, 0, padTop)
		dIcon.Size = UDim2.fromOffset(iconS, iconS)
		dIcon.BackgroundTransparency = 1
		dIcon.Image = ResolveIcon("alert-triangle")
		dIcon.ImageColor3 = C.Red
		dIcon.ScaleType = Enum.ScaleType.Fit
		dIcon.ZIndex = 102

		local dTitle = Instance.new("TextLabel", dlg)
		dTitle.AnchorPoint = Vector2.new(0.5, 0)
		dTitle.Position = UDim2.new(0.5, 0, 0, padTop + iconS + gap1)
		dTitle.Size = UDim2.new(1, -sidePad * 2, 0, titleH)
		dTitle.BackgroundTransparency = 1
		dTitle.Text = exitTitle
		dTitle.Font = Enum.Font.GothamBold
		dTitle.TextSize = TS(15)
		dTitle.TextColor3 = C.Red
		dTitle.TextXAlignment = Enum.TextXAlignment.Center
		dTitle.TextYAlignment = Enum.TextYAlignment.Center
		dTitle.TextWrapped = true
		dTitle.TextTruncate = Enum.TextTruncate.None
		dTitle.ZIndex = 102

		local dBody = Instance.new("TextLabel", dlg)
		dBody.AnchorPoint = Vector2.new(0.5, 0)
		dBody.Position = UDim2.new(0.5, 0, 0, padTop + iconS + gap1 + titleH + gap2)
		dBody.Size = UDim2.new(1, -sidePad * 2, 0, bodyH)
		dBody.BackgroundTransparency = 1
		dBody.Text = bodyMsg
		dBody.Font = Enum.Font.GothamMedium
		dBody.TextSize = TS(12)
		dBody.TextColor3 = C.Muted
		dBody.TextXAlignment = Enum.TextXAlignment.Center
		dBody.TextYAlignment = Enum.TextYAlignment.Center
		dBody.TextWrapped = true
		dBody.TextTruncate = Enum.TextTruncate.None
		dBody.ZIndex = 102

		local btnRow = Instance.new("Frame", dlg)
		btnRow.AnchorPoint = Vector2.new(0.5, 0)
		btnRow.Position = UDim2.new(0.5, 0, 0, padTop + iconS + gap1 + titleH + gap2 + bodyH + gap3)
		btnRow.Size = UDim2.new(1, -sidePad * 2, 0, btnH)
		btnRow.BackgroundTransparency = 1
		btnRow.ZIndex = 102
		local brl = Instance.new("UIListLayout", btnRow)
		brl.FillDirection = Enum.FillDirection.Horizontal
		brl.HorizontalAlignment = Enum.HorizontalAlignment.Center
		brl.VerticalAlignment = Enum.VerticalAlignment.Center
		brl.SortOrder = Enum.SortOrder.LayoutOrder
		brl.Padding = UD(0, 12)

		local cancelBtn = Instance.new("TextButton", btnRow)
		cancelBtn.Size = U2(0, 100, 0, btnH)
		cancelBtn.BackgroundColor3 = C.CardHi
		cancelBtn.BackgroundTransparency = 0.5
		cancelBtn.BorderSizePixel = 0
		cancelBtn.Text = ""
		cancelBtn.AutoButtonColor = false
		cancelBtn.LayoutOrder = 1
		cancelBtn.ZIndex = 103
		Instance.new("UICorner", cancelBtn).CornerRadius = UD(0, 10)
		local cSt2 = Instance.new("UIStroke", cancelBtn)
		cSt2.Thickness = TH(1)
		cSt2.Color = C.Line
		cSt2.Transparency = 0.3
		local cancelLabel = Instance.new("TextLabel", cancelBtn)
		cancelLabel.Size = UDim2.fromScale(1, 1)
		cancelLabel.BackgroundTransparency = 1
		cancelLabel.Font = Enum.Font.GothamBold
		cancelLabel.TextSize = TS(12)
		cancelLabel.TextColor3 = C.Text
		cancelLabel.Text = "Cancel"
		cancelLabel.ZIndex = 104

		local confirmBtn = Instance.new("TextButton", btnRow)
		confirmBtn.Size = U2(0, 100, 0, btnH)
		confirmBtn.BackgroundColor3 = C.Red
		confirmBtn.BorderSizePixel = 0
		confirmBtn.Text = ""
		confirmBtn.AutoButtonColor = false
		confirmBtn.LayoutOrder = 2
		confirmBtn.ZIndex = 103
		Instance.new("UICorner", confirmBtn).CornerRadius = UD(0, 10)
		local confirmLabel = Instance.new("TextLabel", confirmBtn)
		confirmLabel.Size = UDim2.fromScale(1, 1)
		confirmLabel.BackgroundTransparency = 1
		confirmLabel.Font = Enum.Font.GothamBold
		confirmLabel.TextSize = TS(12)
		confirmLabel.TextColor3 = Color3.new(1, 1, 1)
		confirmLabel.Text = "Exit"
		confirmLabel.ZIndex = 104

		local cancelScale = Instance.new("UIScale", cancelBtn)
		cancelScale.Scale = 1
		local confirmScale = Instance.new("UIScale", confirmBtn)
		confirmScale.Scale = 1

		cancelBtn.MouseEnter:Connect(function()
			TweenService:Create(cancelBtn, T_FAST, { BackgroundTransparency = 0.2 }):Play()
			TweenService:Create(cSt2, T_FAST, { Transparency = 0, Color = C.Muted }):Play()
		end)
		cancelBtn.MouseLeave:Connect(function()
			TweenService:Create(cancelBtn, T_FAST, { BackgroundTransparency = 0.5 }):Play()
			TweenService:Create(cSt2, T_FAST, { Transparency = 0.3, Color = C.Line }):Play()
		end)
		cancelBtn.MouseButton1Down:Connect(function() TweenService:Create(cancelScale, T_FAST, { Scale = 0.95 }):Play() end)
		cancelBtn.MouseButton1Up:Connect(function() TweenService:Create(cancelScale, T_SPRING, { Scale = 1 }):Play() end)
		confirmBtn.MouseEnter:Connect(function()
			TweenService:Create(confirmBtn, T_FAST, { BackgroundColor3 = Color3.fromRGB(252, 105, 105) }):Play()
		end)
		confirmBtn.MouseLeave:Connect(function() TweenService:Create(confirmBtn, T_FAST, { BackgroundColor3 = C.Red }):Play() end)
		confirmBtn.MouseButton1Down:Connect(function() TweenService:Create(confirmScale, T_FAST, { Scale = 0.95 }):Play() end)
		confirmBtn.MouseButton1Up:Connect(function() TweenService:Create(confirmScale, T_SPRING, { Scale = 1 }):Play() end)

		TweenService:Create(dlg, T_SPRING, { Position = UDim2.fromScale(0.5, 0.5) }):Play()

		local closing = false
		local function closeDialog()
			if closing then return end
			closing = true
			TweenService:Create(InteractionBlocker, T_FAST, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(dlg, T_FAST, { Position = UDim2.fromScale(0.5, 0.45) }):Play()
			task.delay(0.12, function()
				if dlg.Parent then dlg:Destroy() end
				InteractionBlocker.Visible = false
				confirmOpen = false
				bGreen.Active = true bYellow.Active = true bRed.Active = true
			end)
		end
		cancelBtn.MouseButton1Click:Connect(closeDialog)
		confirmBtn.MouseButton1Click:Connect(destroyAll)
	end
	if showExitButton then bRed.MouseButton1Click:Connect(ShowCloseConfirm) end

	-- window drag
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

	-- orb drag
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
							local nx = math.clamp(math.floor(startPos.X.Offset + d.X + 0.5), 8, math.max(8, vp.X - miniW - 8))
							local ny = math.clamp(math.floor(startPos.Y.Offset + d.Y + 0.5), 8, math.max(8, vp.Y - miniH - 8))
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

	-- resize handle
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
		if maximized then return end
		TweenService:Create(resizeHandle, T_FAST, { ImageColor3 = KazeLarge.Accent }):Play()
	end)
	resizeHandle.MouseLeave:Connect(function()
		TweenService:Create(resizeHandle, T_FAST, { ImageColor3 = C.Dim }):Play()
	end)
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
						local maxH = math.max(minRH, vp.Y - MARGIN * 2)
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

	-- tabs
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
	table.insert(accentCallbacks, function()
		for _, t in ipairs(tabs) do paintTab(t, t == activeTab) end
	end)
	table.insert(visualRefreshFns, function()
		for _, t in ipairs(tabs) do paintTab(t, t == activeTab) end
	end)

	local winApi = {
		ScreenGui = ScreenGui,
		OpenButtonGui = OpenButtonGui,
		OpenButton = miniBtn,
		SetOpenButtonSize = function(_, size) return setOpenButtonSize(size) end,
		Frame = outer,
		Minimize = function() minimizeWindow() end,
		Show = function() restoreWindow(true) end,
		ToggleVisible = function() if minimized then restoreWindow(true) else minimizeWindow() end end,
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
		lbl.TextTruncate = Enum.TextTruncate.None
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
				local sectionSkin = contentFrame:GetAttribute("KazeSectionSkin") == true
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
					lb.TextTruncate = Enum.TextTruncate.None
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
					table.insert(accentCallbacks, function(c) if state and typeof(c) == "Color3" then pill.BackgroundColor3 = c end end)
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
					local function countDec(n)
						local s = string.format("%.6f", n)
						s = string.gsub(s, "0+$", "")
						local f = string.match(s, "%.(%d*)$")
						return f and #f or 0
					end
					local autoDec = math.max(countDec(minV), countDec(maxV), countDec(tonumber(sCfg.Default) or minV))
					local step = tonumber(sCfg.Increment) or sCfg.Step
					if not step or step <= 0 then step = (autoDec > 0) and (10 ^ -autoDec) or 1 end
					local dec = math.clamp(math.floor(tonumber(sCfg.Decimals) or math.max(autoDec, countDec(step))), 0, 6)
					local function snap(v)
						v = math.clamp(tonumber(v) or minV, minV, maxV)
						v = minV + math.floor((v - minV) / step + 0.5) * step
						v = math.clamp(v, minV, maxV)
						return tonumber(string.format("%." .. dec .. "f", v))
					end
					local function fmt(v)
						if dec > 0 then return string.format("%." .. dec .. "f", v) end
						return tostring(v)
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
					valLbl.TextYAlignment = Enum.TextYAlignment.Center
					valLbl.TextColor3 = KazeLarge.Accent
					valLbl.Text = fmt(val) .. suffix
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
					table.insert(accentCallbacks, function(c)
						if typeof(c) == "Color3" then valLbl.TextColor3 = c fill.BackgroundColor3 = c end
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
					task.defer(layoutSlider)
					local function setVal(v, fire)
						val = snap(v)
						valLbl.Text = fmt(val) .. suffix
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
						setVal(minV + (maxV - minV) * math.clamp((px - track.AbsolutePosition.X) / w, 0, 1), true)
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
					valLbl.TextXAlignment = Enum.TextXAlignment.Center
					valLbl.TextYAlignment = Enum.TextYAlignment.Center
					valLbl.TextColor3 = KazeLarge.Accent
					valLbl.Text = tostring(val) .. suffix
					valLbl.Parent = row
					table.insert(accentCallbacks, function(c) if typeof(c) == "Color3" then valLbl.TextColor3 = c end end)
					local function makeBtn(off, glyph)
						local b = Instance.new("TextButton")
						b.AnchorPoint = Vector2.new(1, 0.5)
						b.Position = U2(1, off, 0.5, 0)
						b.Size = U2(0, 26, 0, 26)
						b.BackgroundColor3 = C.CardHi
						b.BorderSizePixel = 0
						b.Text = glyph
						b.Font = Enum.Font.GothamBold
						b.TextSize = TS(14)
						b.TextColor3 = C.Text
						b.AutoButtonColor = false
						b.Parent = row
						Instance.new("UICorner", b).CornerRadius = UD(0, 8)
						local bs = Instance.new("UIStroke", b)
						bs.Thickness = TH(1)
						bs.Color = C.Line
						b.MouseEnter:Connect(function() TweenService:Create(b, T_FAST, { BackgroundColor3 = C.Line }):Play() end)
						b.MouseLeave:Connect(function() TweenService:Create(b, T_FAST, { BackgroundColor3 = C.CardHi }):Play() end)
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
					press.BackgroundTransparency = sectionSkin and 1 or 0.35
					press.BorderSizePixel = 0
					press.Parent = row
					Instance.new("UICorner", press).CornerRadius = UD(0, 10)
					local pSt = Instance.new("UIStroke", press)
					pSt.Thickness = TH(1)
					pSt.Color = C.Line
					pSt.Transparency = 0.25
					pSt.Enabled = not sectionSkin
					local pressScale = Instance.new("UIScale", press)
					pressScale.Scale = 1
					local LEFT = N(16)
					local titleLab = Instance.new("TextLabel")
					titleLab.BackgroundTransparency = 1
					titleLab.Font = Enum.Font.GothamBold
					titleLab.TextSize = TS(13)
					titleLab.TextXAlignment = Enum.TextXAlignment.Left
					titleLab.TextYAlignment = Enum.TextYAlignment.Top
					titleLab.TextWrapped = true
					titleLab.TextTruncate = Enum.TextTruncate.None
					titleLab.TextColor3 = C.Text
					titleLab.Text = title
					titleLab.ZIndex = 2
					titleLab.Parent = press
					local descLab
					if desc ~= "" then
						descLab = Instance.new("TextLabel")
						descLab.BackgroundTransparency = 1
						descLab.Font = Enum.Font.GothamMedium
						descLab.TextSize = TS(12)
						descLab.TextXAlignment = Enum.TextXAlignment.Left
						descLab.TextYAlignment = Enum.TextYAlignment.Top
						descLab.TextWrapped = true
						descLab.TextTruncate = Enum.TextTruncate.None
						descLab.TextColor3 = C.Muted
						descLab.Text = desc
						descLab.ZIndex = 2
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
					arrow.ZIndex = 3
					arrow.Parent = press
					local click = Instance.new("TextButton")
					click.Size = UDim2.fromScale(1, 1)
					click.BackgroundTransparency = 1
					click.Text = ""
					click.AutoButtonColor = false
					click.ZIndex = 4
					click.Parent = press
					local function layout()
						local W = row.AbsoluteSize.X
						if W <= 0 then W = N(320) end
						local pressW = math.max(80, W - N(12))
						local textW = math.max(50, pressW - LEFT - N(36))
						local tSz = MeasureText(titleLab.Text, TS(13), Enum.Font.GothamBold, textW)
						local tH = math.max(N(18), math.ceil(tSz.Y))
						local dH = 0
						if descLab and descLab.Text ~= "" then
							local sz = MeasureText(descLab.Text, TS(12), Enum.Font.GothamMedium, textW)
							dH = math.max(N(14), math.ceil(sz.Y))
						end
						local blockH = tH + ((dH > 0) and (N(3) + dH) or 0)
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
					task.defer(layout)
					local hovering = false
					local function paintHover(on)
						if sectionSkin then
							TweenService:Create(row, T_FAST, { BackgroundTransparency = on and 0.1 or 0.25 }):Play()
						else
							TweenService:Create(press, T_FAST, { BackgroundTransparency = on and 0.08 or 0.35 }):Play()
							TweenService:Create(pSt, T_FAST, { Color = on and KazeLarge.Accent or C.Line, Transparency = on and 0 or 0.25 }):Play()
						end
						TweenService:Create(arrow, T_FAST, { ImageColor3 = on and C.Text or C.Muted, Position = on and U2(1, -9, 0.5, 0) or U2(1, -12, 0.5, 0) }):Play()
					end
					click.MouseEnter:Connect(function()
						if isLocked then return end
						hovering = true
						paintHover(true)
					end)
					click.MouseLeave:Connect(function()
						hovering = false
						paintHover(false)
						TweenService:Create(pressScale, T_SPRING, { Scale = 1 }):Play()
					end)
					click.MouseButton1Down:Connect(function()
						if isLocked then return end
						TweenService:Create(pressScale, T_FAST, { Scale = 0.97 }):Play()
					end)
					click.MouseButton1Up:Connect(function() TweenService:Create(pressScale, T_SPRING, { Scale = 1 }):Play() end)
					click.MouseButton1Click:Connect(function()
						if isLocked then return end
						if typeof(cb) == "function" then task.spawn(cb) end
					end)
					click.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.Touch then
							TweenService:Create(pressScale, T_SPRING, { Scale = 1 }):Play()
							if hovering then hovering = false paintHover(false) end
						end
					end)
					table.insert(accentCallbacks, function(c)
						if typeof(c) == "Color3" and hovering and not sectionSkin then pSt.Color = c end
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
							if isLocked then hovering = false paintHover(false) end
						end,
						Fire = function()
							if not isLocked and typeof(cb) == "function" then task.spawn(cb) end
						end,
					}
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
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
					row.ClipsDescendants = true
					row.LayoutOrder = nextOrder()
					row.Parent = contentFrame
					local rp = Instance.new("UIPadding", row)
					rp.PaddingTop = UD(0, 10)
					rp.PaddingBottom = UD(0, 12)
					rp.PaddingLeft = UD(0, 16)
					rp.PaddingRight = UD(0, 16)
					local rl2 = Instance.new("UIListLayout", row)
					rl2.SortOrder = Enum.SortOrder.LayoutOrder
					rl2.Padding = UD(0, 4)
					local tl = Instance.new("TextLabel")
					tl.Size = UDim2.new(1, 0, 0, 0)
					tl.AutomaticSize = Enum.AutomaticSize.Y
					tl.BackgroundTransparency = 1
					tl.Font = Enum.Font.GothamBold
					tl.TextSize = TS(13)
					tl.TextXAlignment = Enum.TextXAlignment.Left
					tl.TextWrapped = true
					tl.TextTruncate = Enum.TextTruncate.None
					tl.TextColor3 = C.Text
					tl.Text = tostring(pCfg.Title or "")
					tl.LayoutOrder = 1
					tl.Parent = row
					local bl = Instance.new("TextLabel")
					bl.Size = UDim2.new(1, 0, 0, 0)
					bl.AutomaticSize = Enum.AutomaticSize.Y
					bl.BackgroundTransparency = 1
					bl.Font = Enum.Font.GothamMedium
					bl.TextSize = TS(12)
					bl.TextXAlignment = Enum.TextXAlignment.Left
					bl.TextYAlignment = Enum.TextYAlignment.Top
					bl.TextWrapped = true
					bl.TextTruncate = Enum.TextTruncate.None
					bl.TextColor3 = C.Muted
					bl.Text = tostring(pCfg.Content or "")
					bl.LayoutOrder = 2
					bl.Parent = row
					register(row, pCfg.Title)
					local a = { Frame = row, GetValue = function() return bl.Text end, SetValue = function(_, t, b)
						if t ~= nil then tl.Text = tostring(t) end
						if b ~= nil then bl.Text = tostring(b) end
					end }
					return FinishElement(a, nil, row)
				end
				function api:Label(txt)
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0)
					row.AutomaticSize = Enum.AutomaticSize.Y
					row.BackgroundTransparency = 1
					row.ClipsDescendants = true
					row.LayoutOrder = nextOrder()
					row.Parent = contentFrame
					local rp = Instance.new("UIPadding", row)
					rp.PaddingTop = UD(0, 9)
					rp.PaddingBottom = UD(0, 9)
					rp.PaddingLeft = UD(0, 16)
					rp.PaddingRight = UD(0, 16)
					local lb = Instance.new("TextLabel")
					lb.Size = UDim2.new(1, 0, 0, 0)
					lb.AutomaticSize = Enum.AutomaticSize.Y
					lb.BackgroundTransparency = 1
					lb.Font = Enum.Font.GothamMedium
					lb.TextSize = TS(12)
					lb.TextXAlignment = Enum.TextXAlignment.Left
					lb.TextYAlignment = Enum.TextYAlignment.Top
					lb.TextWrapped = true
					lb.TextTruncate = Enum.TextTruncate.None
					lb.TextColor3 = C.Dim
					lb.Text = tostring(txt or "")
					lb.Parent = row
					register(row, txt)
					return FinishElement({ Frame = row, SetText = function(_, t) lb.Text = tostring(t or "") end }, nil, row)
				end
				function api:Separator()
					local row = Instance.new("Frame")
					row.Size = U2(1, 0, 0, 6)
					row.BackgroundTransparency = 1
					row.LayoutOrder = nextOrder()
					row.Parent = contentFrame
					register(row, "")
					return FinishElement({ Frame = row }, nil, row)
				end
				function api:TextBox(tbCfg)
					tbCfg = tbCfg or {}
					local cb = tbCfg.Callback
					local row = newRow(46)
					rowLabel(row, tbCfg.Icon or "type", tbCfg.Title, 180)
					local field = Instance.new("Frame")
					field.AnchorPoint = Vector2.new(1, 0.5)
					field.Position = U2(1, -14, 0.5, 0)
					field.Size = U2(0, 150, 0, 28)
					field.BackgroundColor3 = C.Window
					field.BorderSizePixel = 0
					field.Parent = row
					Instance.new("UICorner", field).CornerRadius = UD(0, 7)
					local fSt = Instance.new("UIStroke", field)
					fSt.Thickness = TH(1)
					fSt.Color = C.Line
					local box = Instance.new("TextBox")
					box.Size = U2(1, -14, 1, 0)
					box.Position = U2(0, 7, 0, 0)
					box.BackgroundTransparency = 1
					box.Font = Enum.Font.GothamMedium
					box.TextSize = TS(12)
					box.TextColor3 = C.Text
					box.PlaceholderColor3 = C.Dim
					box.PlaceholderText = tostring(tbCfg.Placeholder or "Type here...")
					box.Text = tostring(tbCfg.Default or "")
					box.ClearTextOnFocus = false
					box.TextXAlignment = Enum.TextXAlignment.Left
					box.Parent = field
					box.FocusLost:Connect(function(enter)
						if typeof(cb) == "function" then task.spawn(cb, box.Text, enter) end
					end)
					register(row, tbCfg.Title)
					local a = { Frame = row, GetValue = function() return box.Text end, SetValue = function(_, v) box.Text = tostring(v or "") end }
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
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
					if isMulti then
						if type(dCfg.Default) == "table" then
							for _, v in ipairs(dCfg.Default) do selectedMulti[tostring(v)] = true end
						elseif dCfg.Default then
							selectedMulti[tostring(dCfg.Default)] = true
						end
					end
					local row = newRow(46)
					rowLabel(row, dCfg.Icon or "chevron-down", dCfg.Title, 170)
					local valLbl = Instance.new("TextLabel")
					valLbl.AnchorPoint = Vector2.new(1, 0.5)
					valLbl.Size = U2(0, 110, 1, 0)
					valLbl.Position = U2(1, -34, 0.5, 0)
					valLbl.BackgroundTransparency = 1
					valLbl.Font = Enum.Font.GothamMedium
					valLbl.TextSize = TS(12)
					valLbl.TextXAlignment = Enum.TextXAlignment.Right
					valLbl.TextYAlignment = Enum.TextYAlignment.Center
					valLbl.TextWrapped = true
					valLbl.TextTruncate = Enum.TextTruncate.None
					valLbl.TextColor3 = C.Muted
					valLbl.Parent = row
					local chev = Instance.new("ImageLabel")
					chev.Size = U2(0, 14, 0, 14)
					chev.AnchorPoint = Vector2.new(1, 0.5)
					chev.Position = U2(1, -14, 0.5, 0)
					chev.BackgroundTransparency = 1
					chev.ScaleType = Enum.ScaleType.Fit
					chev.Image = CHEVRON_ICON
					chev.ImageColor3 = C.Dim
					chev.Parent = row
					local menu = Instance.new("Frame")
					menu.Size = UDim2.new(1, 0, 0, 0)
					menu.AutomaticSize = Enum.AutomaticSize.Y
					menu.BackgroundColor3 = C.Window
					menu.BorderSizePixel = 0
					menu.Visible = false
					menu.LayoutOrder = nextOrder()
					menu.Parent = menuParent
					menu:SetAttribute("KazeOpen", false)
					Instance.new("UICorner", menu).CornerRadius = UD(0, 9)
					local mPad = Instance.new("UIPadding", menu)
					mPad.PaddingTop = UD(0, 4)
					mPad.PaddingBottom = UD(0, 4)
					mPad.PaddingLeft = UD(0, 10)
					mPad.PaddingRight = UD(0, 10)
					local mLay = Instance.new("UIListLayout", menu)
					mLay.SortOrder = Enum.SortOrder.LayoutOrder
					mLay.Padding = UD(0, 3)
					local function CountSel()
						local n = 0
						for _, v in pairs(selectedMulti) do if v then n = n + 1 end end
						return n
					end
					local function Collect()
						local out = {}
						for _, o in ipairs(opts) do
							local s = tostring(o)
							if selectedMulti[s] then out[#out + 1] = s end
						end
						return out
					end
					local function HeaderText()
						if isMulti then
							local n = CountSel()
							if n == 0 then return "None" end
							if n == 1 then return Collect()[1] or "None" end
							return n .. " Selected"
						end
						return selectedSingle
					end
					local items = {}
					local function paintItem(rec)
						local active = isMulti and (selectedMulti[rec.Text] == true) or (selectedSingle == rec.Text)
						rec.Btn.BackgroundColor3 = active and C.CardHi or C.Window
						rec.Btn.TextColor3 = active and C.Text or C.Muted
						if rec.Ind then
							rec.Ind.BackgroundColor3 = active and KazeLarge.Accent or C.Window
							rec.Tick.Visible = active
						end
					end
					local function rebuild()
						for _, rec in ipairs(items) do rec.Btn:Destroy() end
						items = {}
						for i, o in ipairs(opts) do
							local s = tostring(o)
							local item = Instance.new("TextButton")
							item.Size = U2(1, 0, 0, 26)
							item.BackgroundColor3 = C.Window
							item.BorderSizePixel = 0
							item.Font = Enum.Font.GothamMedium
							item.TextSize = TS(12)
							item.TextXAlignment = Enum.TextXAlignment.Left
							item.TextColor3 = C.Muted
							item.Text = "  " .. s
							item.LayoutOrder = i
							item.AutoButtonColor = false
							item.Parent = menu
							Instance.new("UICorner", item).CornerRadius = UD(0, 6)
							local rec = { Btn = item, Text = s }
							if isMulti then
								local ind = Instance.new("Frame")
								ind.AnchorPoint = Vector2.new(1, 0.5)
								ind.Position = U2(1, -8, 0.5, 0)
								ind.Size = U2(0, 12, 0, 12)
								ind.BackgroundColor3 = C.Window
								ind.BorderSizePixel = 0
								ind.Parent = item
								Instance.new("UICorner", ind).CornerRadius = UD(0, 4)
								local indSt = Instance.new("UIStroke", ind)
								indSt.Thickness = TH(1)
								indSt.Color = C.Line
								local tick = Instance.new("Frame")
								tick.Size = UDim2.fromScale(1, 1)
								tick.BackgroundTransparency = 1
								tick.Visible = false
								tick.Parent = ind
								local function arm(w, xs, ys, rot)
									local a = Instance.new("Frame")
									a.Size = U2(0, w, 0, 2)
									a.AnchorPoint = Vector2.new(0.5, 0.5)
									a.Position = UDim2.new(xs, 0, ys, 0)
									a.Rotation = rot
									a.BackgroundColor3 = Color3.new(1, 1, 1)
									a.BorderSizePixel = 0
									a.Parent = tick
									Instance.new("UICorner", a).CornerRadius = UDim.new(1, 0)
								end
								arm(4, 0.36, 0.62, 45)
								arm(7, 0.62, 0.42, -45)
								rec.Ind = ind
								rec.Tick = tick
							end
							paintItem(rec)
							item.MouseButton1Click:Connect(function()
								if isMulti then
									selectedMulti[s] = not selectedMulti[s]
									paintItem(rec)
									valLbl.Text = HeaderText()
									if typeof(cb) == "function" then task.spawn(cb, Collect()) end
								else
									selectedSingle = s
									valLbl.Text = HeaderText()
									for _, r2 in ipairs(items) do paintItem(r2) end
									open = false
									menu.Visible = false
									menu:SetAttribute("KazeOpen", false)
									TweenService:Create(chev, T_SPRING, { Rotation = 0 }):Play()
									if typeof(cb) == "function" then task.spawn(cb, selectedSingle) end
								end
							end)
							items[#items + 1] = rec
						end
					end
					rebuild()
					valLbl.Text = HeaderText()
					table.insert(accentCallbacks, function(c)
						if typeof(c) ~= "Color3" then return end
						for _, rec in ipairs(items) do paintItem(rec) end
					end)
					local click = Instance.new("TextButton")
					click.Size = UDim2.fromScale(1, 1)
					click.BackgroundTransparency = 1
					click.Text = ""
					click.Parent = row
					HoverRow(row, click)
					click.MouseButton1Click:Connect(function()
						open = not open
						menu.Visible = open
						menu:SetAttribute("KazeOpen", open)
						TweenService:Create(chev, T_SPRING, { Rotation = open and 180 or 0 }):Play()
					end)
					register(row, dCfg.Title, { menu })
					local a = {
						Frame = row,
						GetValue = function() return isMulti and Collect() or selectedSingle end,
						SetValue = function(_, v)
							if isMulti then
								selectedMulti = {}
								if type(v) == "table" then
									for _, x in ipairs(v) do selectedMulti[tostring(x)] = true end
								end
							else
								selectedSingle = tostring(v or "")
							end
							valLbl.Text = HeaderText()
							for _, rec in ipairs(items) do paintItem(rec) end
							if typeof(cb) == "function" then task.spawn(cb, isMulti and Collect() or selectedSingle) end
						end,
						Refresh = function(_, newOpts)
							opts = type(newOpts) == "table" and newOpts or {}
							rebuild()
							valLbl.Text = HeaderText()
						end,
					}
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					RegFlag(dCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, dCfg.Flag, row)
				end

				--==========================================================
				-- BOX DROPDOWN — players resolve to avatars FIRST
				--==========================================================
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
						if type(opt) == "table" then
							if opt.Text ~= nil or opt.Name ~= nil then return tostring(opt.Text or opt.Name) end
							if typeof(opt.Tool) == "Instance" then return tostring(opt.Tool.Name) end
							if type(opt.Tool) == "string" then return opt.Tool end
							return ""
						end
						return tostring(opt)
					end
					local function OptionIcon(opt)
						if typeof(opt) == "Instance" then return opt end
						if type(opt) == "table" then
							if opt.Icon ~= nil then return opt.Icon end
							if opt.Tool ~= nil then
								return { Tool = opt.Tool, Container = opt.Container, Fallback = opt.Fallback }
							end
							if opt.Player ~= nil or opt.Avatar ~= nil or opt.UserId ~= nil then
								return { Avatar = opt.Player or opt.Avatar, UserId = opt.UserId }
							end
						end
						return nil
					end
					local function IsAvatarSpec(spec)
						if typeof(spec) == "Instance" then return spec:IsA("Player") end
						if type(spec) == "table" then
							return (spec.Avatar ~= nil or spec.Player ~= nil or spec.UserId ~= nil)
						end
						return false
					end
					local function SortAZ(list)
						local copy = {}
						for i, o in ipairs(list) do copy[i] = o end
						table.sort(copy, function(a, b) return OptionText(a):lower() < OptionText(b):lower() end)
						return copy
					end
					local function BuildPlayerOptions()
						local list = {}
						local filter = typeof(bCfg.PlayerFilter) == "function" and bCfg.PlayerFilter or nil
						for _, p in ipairs(Players:GetPlayers()) do
							if (bCfg.IncludeSelf == true or p ~= LP) and p.Parent == Players then
								local pass = true
								if filter then
									local ok, res = pcall(filter, p)
									pass = ok and (res == true)
								end
								if pass then list[#list + 1] = p end
							end
						end
						table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
						if #list == 0 then list = { { Text = emptyText, Icon = "user-x" } } end
						return list
					end
					local function CurrentOptions()
						if playerList then return BuildPlayerOptions() end
						if bCfg.Sort == true then return SortAZ(rawOptions) end
						return rawOptions
					end
					local opts = CurrentOptions()
					local selectedSingle = ""
					local selectedMulti = {}
					if isMulti then
						if type(bCfg.Default) == "table" then
							for _, v in ipairs(bCfg.Default) do selectedMulti[tostring(v)] = true end
						elseif bCfg.Default then
							selectedMulti[tostring(bCfg.Default)] = true
						end
					else
						selectedSingle = tostring(bCfg.Default or OptionText(opts[1] or ""))
					end

					local row = newRow(46)
					rowLabel(row, bCfg.Icon or "layout-grid", bCfg.Title, 170)
					local valLbl = Instance.new("TextLabel")
					valLbl.AnchorPoint = Vector2.new(1, 0.5)
					valLbl.Size = U2(0, 110, 1, 0)
					valLbl.Position = U2(1, -34, 0.5, 0)
					valLbl.BackgroundTransparency = 1
					valLbl.Font = Enum.Font.GothamMedium
					valLbl.TextSize = TS(12)
					valLbl.TextXAlignment = Enum.TextXAlignment.Right
					valLbl.TextYAlignment = Enum.TextYAlignment.Center
					valLbl.TextWrapped = true
					valLbl.TextTruncate = Enum.TextTruncate.None
					valLbl.TextColor3 = C.Muted
					valLbl.Parent = row
					local chev = Instance.new("ImageLabel")
					chev.Size = U2(0, 14, 0, 14)
					chev.AnchorPoint = Vector2.new(1, 0.5)
					chev.Position = U2(1, -14, 0.5, 0)
					chev.BackgroundTransparency = 1
					chev.ScaleType = Enum.ScaleType.Fit
					chev.Image = CHEVRON_ICON
					chev.ImageColor3 = C.Dim
					chev.Parent = row

					local menu = Instance.new("Frame")
					menu.Size = UDim2.new(1, 0, 0, 0)
					menu.AutomaticSize = Enum.AutomaticSize.Y
					menu.BackgroundColor3 = C.Window
					menu.BorderSizePixel = 0
					menu.Visible = false
					menu.LayoutOrder = nextOrder()
					menu.Parent = menuParent
					menu:SetAttribute("KazeOpen", false)
					Instance.new("UICorner", menu).CornerRadius = UD(0, 9)
					local mPad = Instance.new("UIPadding", menu)
					mPad.PaddingTop = UD(0, 6)
					mPad.PaddingBottom = UD(0, 6)
					mPad.PaddingLeft = UD(0, 10)
					mPad.PaddingRight = UD(0, 10)
					local mLay = Instance.new("UIListLayout", menu)
					mLay.SortOrder = Enum.SortOrder.LayoutOrder
					mLay.Padding = UD(0, 6)

					local searchWrap, searchInput
					if searchBar then
						searchWrap = Instance.new("Frame")
						searchWrap.Size = U2(1, 0, 0, 28)
						searchWrap.BackgroundColor3 = C.Card
						searchWrap.BorderSizePixel = 0
						searchWrap.LayoutOrder = 1
						searchWrap.Visible = false
						searchWrap.Parent = menu
						Instance.new("UICorner", searchWrap).CornerRadius = UD(0, 7)
						local swSt = Instance.new("UIStroke", searchWrap)
						swSt.Thickness = TH(1)
						swSt.Color = C.Line
						local swIcon = Instance.new("ImageLabel")
						swIcon.AnchorPoint = Vector2.new(0, 0.5)
						swIcon.Position = U2(0, 8, 0.5, 0)
						swIcon.Size = U2(0, 13, 0, 13)
						swIcon.BackgroundTransparency = 1
						swIcon.Image = ResolveIcon("search")
						swIcon.ImageColor3 = C.Dim
						swIcon.ScaleType = Enum.ScaleType.Fit
						swIcon.Parent = searchWrap
						searchInput = Instance.new("TextBox")
						searchInput.Size = U2(1, -32, 1, 0)
						searchInput.Position = U2(0, 26, 0, 0)
						searchInput.BackgroundTransparency = 1
						searchInput.Font = Enum.Font.GothamMedium
						searchInput.TextSize = TS(12)
						searchInput.TextColor3 = C.Text
						searchInput.PlaceholderColor3 = C.Dim
						searchInput.PlaceholderText = "Search..."
						searchInput.Text = ""
						searchInput.ClearTextOnFocus = false
						searchInput.TextXAlignment = Enum.TextXAlignment.Left
						searchInput.Parent = searchWrap
					end

					local GRID_COLS = math.clamp(tonumber(bCfg.Columns) or 2, 1, 4)
					local GRID_GAP = N(4)
					local MAX_VISIBLE_HEIGHT = N(240)
					local gridScroll = Instance.new("ScrollingFrame")
					gridScroll.Size = UDim2.new(1, 0, 0, 0)
					gridScroll.BackgroundTransparency = 1
					gridScroll.BorderSizePixel = 0
					gridScroll.ScrollBarThickness = TH(3)
					gridScroll.ScrollBarImageColor3 = C.Line
					gridScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
					gridScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
					gridScroll.LayoutOrder = 2
					gridScroll.Parent = menu
					local gridFrame = Instance.new("Frame")
					gridFrame.Size = UDim2.new(1, -4, 0, 0)
					gridFrame.BackgroundTransparency = 1
					gridFrame.Parent = gridScroll
					local gridLayout = Instance.new("UIGridLayout", gridFrame)
					gridLayout.CellPadding = UDim2.fromOffset(GRID_GAP, GRID_GAP)
					gridLayout.FillDirection = Enum.FillDirection.Horizontal
					gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
					gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
					gridLayout.FillDirectionMaxCells = GRID_COLS

					local boxes = {}
					local cellHeight = N(32)
					local visibleCount = 0
					local appliedHeight = 0
					local function ApplyGrid()
						if cellHeight ~= appliedHeight then
							appliedHeight = cellHeight
							gridLayout.CellSize = UDim2.new(1 / GRID_COLS, -(math.ceil(GRID_GAP * (GRID_COLS - 1) / GRID_COLS) + 1), 0, cellHeight)
						end
						local rowsN = math.max(1, math.ceil(visibleCount / GRID_COLS))
						local fullH = rowsN * cellHeight + (rowsN - 1) * GRID_GAP
						local target = UDim2.new(1, 0, 0, math.min(fullH, MAX_VISIBLE_HEIGHT))
						if gridScroll.Size ~= target then gridScroll.Size = target end
						gridScroll.CanvasSize = UDim2.new(0, 0, 0, fullH)
						gridFrame.Size = UDim2.new(1, -4, 0, fullH)
					end
					local function ApplyFilter()
						local q = string.lower(searchInput and searchInput.Text or "")
						local n = 0
						for _, b in ipairs(boxes) do
							local show = q == "" or string.find(b.Lower, q, 1, true) ~= nil
							b.Btn.Visible = show
							if show then
								n = n + 1
								b.Btn.LayoutOrder = n
							end
						end
						visibleCount = n
						ApplyGrid()
					end
					local function CountSelected()
						local c = 0
						for _, v in pairs(selectedMulti) do if v then c = c + 1 end end
						return c
					end
					local function Collect()
						local out = {}
						for _, o in ipairs(opts) do
							local t = OptionText(o)
							if selectedMulti[t] then out[#out + 1] = t end
						end
						return out
					end
					local function UpdateHeader()
						if isMulti then
							local c = CountSelected()
							valLbl.Text = c == 0 and "None" or (c == 1 and (Collect()[1] or "") or (c .. " Selected"))
						else
							valLbl.Text = selectedSingle
						end
					end

					local function FindToolForIcon(iconSpec)
						if type(iconSpec) ~= "table" and typeof(iconSpec) ~= "Instance" then return nil end
						local t = iconSpec
						if type(iconSpec) == "table" then t = iconSpec.Tool end
						if typeof(t) == "Instance" then
							if t:IsA("Player") then return nil end
							if t:IsA("Tool") then return t end
							local ok, found = pcall(function() return t:FindFirstChildWhichIsA("Tool", true) end)
							return ok and found or nil
						end
						if type(t) ~= "string" or t == "" then return nil end
						local roots = {}
						if LP then
							roots[#roots + 1] = LP:FindFirstChildOfClass("Backpack")
							roots[#roots + 1] = LP.Character
							roots[#roots + 1] = LP:FindFirstChild("StarterGear")
						end
						if type(iconSpec) == "table" and typeof(iconSpec.Container) == "Instance" then
							roots[#roots + 1] = iconSpec.Container
						end
						roots[#roots + 1] = game:GetService("ReplicatedStorage")
						for _, root in ipairs(roots) do
							if root then
								local ok, found = pcall(function() return root:FindFirstChild(t, true) end)
								if ok and found and found:IsA("Tool") then return found end
							end
						end
						return nil
					end

					local function BuildToolViewport(iconImg, tool)
						local source = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)
						if not source then return false end
						local model = Instance.new("Model")
						local ok = pcall(function()
							local root = tool:FindFirstChild("Handle") and tool or source
							local cloned = root:Clone()
							for _, d in ipairs(cloned:GetDescendants()) do
								if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ForceField")
									or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
									or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
									d:Destroy()
								end
							end
							if cloned:IsA("Tool") then
								for _, c in ipairs(cloned:GetChildren()) do c.Parent = model end
								cloned:Destroy()
							else
								cloned.Parent = model
							end
							local total, visible = 0, 0
							for _, d in ipairs(model:GetDescendants()) do
								if d:IsA("BasePart") then
									total = total + 1
									d.Anchored = true
									d.CanCollide = false
									d.CanQuery = false
									d.CanTouch = false
									d.CastShadow = false
									if d.Transparency < 0.99 then visible = visible + 1 end
								end
							end
							if total == 0 then error("no parts") end
							if visible == 0 then
								for _, d in ipairs(model:GetDescendants()) do
									if d:IsA("BasePart") then d.Transparency = 0 end
								end
							end
						end)
						if not ok then model:Destroy() return false end
						local okBox, cf, size = pcall(function() return model:GetBoundingBox() end)
						if not okBox or size.Magnitude <= 0.001 then model:Destroy() return false end
						local vp = Instance.new("ViewportFrame")
						vp.BackgroundTransparency = 1
						vp.Size = UDim2.fromScale(1, 1)
						vp.Ambient = Color3.fromRGB(200, 200, 200)
						vp.LightColor = Color3.fromRGB(255, 255, 255)
						vp.LightDirection = Vector3.new(-0.4, -1, -0.6)
						model.Parent = vp
						local cam = Instance.new("Camera")
						local dist = math.max(size.X, size.Y, size.Z) * 1.65 + 0.4
						cam.CFrame = CFrame.lookAt(
							cf.Position + cf.RightVector * dist + cf.UpVector * (size.Y * 0.18) + cf.LookVector * (dist * 0.25),
							cf.Position
						)
						vp.CurrentCamera = cam
						cam.Parent = vp
						vp.Parent = iconImg
						iconImg.Image = ""
						task.spawn(function() pcall(function() ContentProvider:PreloadAsync({ model }) end) end)
						return true
					end

					local function ResolveIconImage(iconImg, iconSpec)
						if typeof(iconSpec) == "Instance" and iconSpec:IsA("Player") then
							LoadAvatar(iconImg, iconSpec.UserId)
							return
						end
						if type(iconSpec) == "table" and (iconSpec.Avatar ~= nil or iconSpec.Player ~= nil or iconSpec.UserId ~= nil) then
							local avatarSpec = iconSpec.Avatar or iconSpec.Player or iconSpec.UserId
							local userId
							if typeof(avatarSpec) == "Instance" and avatarSpec:IsA("Player") then
								userId = avatarSpec.UserId
							elseif type(avatarSpec) == "number" then
								userId = avatarSpec
							elseif type(avatarSpec) == "string" then
								local p = Players:FindFirstChild(avatarSpec)
								if p then userId = p.UserId else userId = tonumber(avatarSpec) end
							end
							if userId then LoadAvatar(iconImg, userId) else PaintAvatarPlaceholder(iconImg) end
							return
						end
						local isToolSpec = (typeof(iconSpec) == "Instance" and iconSpec:IsA("Tool"))
							or (type(iconSpec) == "table" and iconSpec.Tool ~= nil)
						local tool = FindToolForIcon(iconSpec)
						if tool or isToolSpec then
							iconImg:SetAttribute("KazeFullColor", true)
							iconImg.ImageColor3 = Color3.new(1, 1, 1)
							iconImg.ScaleType = Enum.ScaleType.Fit
							local tex = tool and tool.TextureId or ""
							if tex and tex ~= "" then
								iconImg.Image = tex
								return
							end
							if tool and BuildToolViewport(iconImg, tool) then return end
							iconImg.Image = ResolveIcon((type(iconSpec) == "table" and iconSpec.Fallback) or "package")
							iconImg:SetAttribute("KazeFullColor", nil)
							return
						end
						iconImg:SetAttribute("KazeFullColor", nil)
						iconImg.Image = ResolveIcon(iconSpec)
						iconImg.ScaleType = Enum.ScaleType.Fit
					end

					local function Rebuild()
						for _, b in ipairs(boxes) do b.Btn:Destroy() end
						boxes = {}
						local anyIcons = false
						for _, o in ipairs(opts) do
							if OptionIcon(o) then anyIcons = true break end
						end
						cellHeight = anyIcons and N(70) or N(32)
						appliedHeight = 0
						for i, opt in ipairs(opts) do
							local optStr = OptionText(opt)
							local optIcon = OptionIcon(opt)
							local box = Instance.new("TextButton")
							box.LayoutOrder = i
							box.BorderSizePixel = 0
							box.Text = ""
							box.AutoButtonColor = false
							box.BackgroundColor3 = C.Card
							box.ClipsDescendants = true
							box.Parent = gridFrame
							Instance.new("UICorner", box).CornerRadius = UD(0, 10)
							local boxStroke = Instance.new("UIStroke", box)
							boxStroke.Thickness = TH(1)
							boxStroke.Color = C.Line
							local iconImg, label
							if anyIcons then
								local stack = Instance.new("Frame")
								stack.AnchorPoint = Vector2.new(0.5, 0.5)
								stack.Position = UDim2.fromScale(0.5, 0.5)
								stack.Size = UDim2.new(1, -10, 0, 0)
								stack.AutomaticSize = Enum.AutomaticSize.Y
								stack.BackgroundTransparency = 1
								stack.Parent = box
								local stackLayout = Instance.new("UIListLayout", stack)
								stackLayout.SortOrder = Enum.SortOrder.LayoutOrder
								stackLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
								stackLayout.Padding = UD(0, 4)
								if optIcon then
									iconImg = Instance.new("ImageLabel")
									iconImg.Size = U2(0, 28, 0, 28)
									iconImg.BackgroundColor3 = C.CardHi
									iconImg.BackgroundTransparency = IsAvatarSpec(optIcon) and 1 or 0.45
									iconImg.ScaleType = Enum.ScaleType.Fit
									iconImg.LayoutOrder = 1
									iconImg.Parent = stack
									Instance.new("UICorner", iconImg).CornerRadius =
										IsAvatarSpec(optIcon) and UDim.new(1, 0) or UD(0, 8)
									ResolveIconImage(iconImg, optIcon)
								end
								label = Instance.new("TextLabel")
								label.Size = UDim2.new(1, 0, 0, 0)
								label.AutomaticSize = Enum.AutomaticSize.Y
								label.BackgroundTransparency = 1
								label.Font = Enum.Font.GothamMedium
								label.TextSize = TS(10)
								label.TextWrapped = true
								label.TextTruncate = Enum.TextTruncate.None
								label.TextXAlignment = Enum.TextXAlignment.Center
								label.TextYAlignment = Enum.TextYAlignment.Top
								label.TextColor3 = C.Muted
								label.Text = optStr
								label.LayoutOrder = 2
								label.ZIndex = 2
								label.Parent = stack
							else
								label = Instance.new("TextLabel")
								label.Size = UDim2.new(1, -8, 1, -4)
								label.Position = UDim2.new(0, 4, 0, 2)
								label.BackgroundTransparency = 1
								label.Font = Enum.Font.GothamMedium
								label.TextSize = TS(11)
								label.TextWrapped = true
								label.TextTruncate = Enum.TextTruncate.None
								label.TextXAlignment = Enum.TextXAlignment.Center
								label.TextYAlignment = Enum.TextYAlignment.Center
								label.TextColor3 = C.Muted
								label.Text = optStr
								label.ZIndex = 2
								label.Parent = box
							end
							local rec = { Btn = box, Text = optStr, Lower = string.lower(optStr), Stroke = boxStroke, Label = label, Icon = iconImg }
							local function Paint()
								local active = isMulti and (selectedMulti[optStr] == true) or (selectedSingle == optStr)
								box.BackgroundColor3 = active and C.CardHi or C.Card
								boxStroke.Color = active and KazeLarge.Accent or C.Line
								label.TextColor3 = active and C.Text or C.Muted
								if iconImg and not iconImg:GetAttribute("KazeFullColor") then
									iconImg.ImageColor3 = active and C.Text or C.Muted
								end
							end
							rec.Paint = Paint
							Paint()
							box.MouseEnter:Connect(function()
								if isLocked then return end
								TweenService:Create(box, T_FAST, { BackgroundColor3 = C.Line }):Play()
							end)
							box.MouseLeave:Connect(function() Paint() end)
							box.MouseButton1Click:Connect(function()
								if isLocked then return end
								if isMulti then
									selectedMulti[optStr] = not selectedMulti[optStr]
								else
									selectedSingle = optStr
								end
								UpdateHeader()
								for _, b2 in ipairs(boxes) do b2.Paint() end
								if typeof(cb) == "function" then task.spawn(cb, isMulti and Collect() or selectedSingle) end
							end)
							boxes[#boxes + 1] = rec
						end
						ApplyFilter()
					end

					table.insert(accentCallbacks, function(c)
						if typeof(c) ~= "Color3" then return end
						for _, b in ipairs(boxes) do b.Paint() end
					end)
					if searchInput then
						searchInput:GetPropertyChangedSignal("Text"):Connect(function()
							if open then ApplyFilter() end
						end)
					end
					gridScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
						if open then ApplyGrid() end
					end)
					Rebuild()
					UpdateHeader()

					local click = Instance.new("TextButton")
					click.Size = UDim2.fromScale(1, 1)
					click.BackgroundTransparency = 1
					click.Text = ""
					click.Parent = row
					HoverRow(row, click)
					click.MouseButton1Click:Connect(function()
						if isLocked then return end
						open = not open
						menu.Visible = open
						menu:SetAttribute("KazeOpen", open)
						if searchWrap then searchWrap.Visible = open end
						if open then ApplyFilter() end
						TweenService:Create(chev, T_SPRING, { Rotation = open and 180 or 0 }):Play()
					end)
					register(row, bCfg.Title, { menu })

					local liveConns = {}
					if playerList then
						local function SyncPlayers()
							opts = CurrentOptions()
							if isMulti then
								local present = {}
								for _, o in ipairs(opts) do present[OptionText(o)] = true end
								for k in pairs(selectedMulti) do
									if not present[k] and k ~= emptyText then selectedMulti[k] = nil end
								end
							else
								local present = false
								for _, o in ipairs(opts) do
									if OptionText(o) == selectedSingle then present = true break end
								end
								if not present then selectedSingle = OptionText(opts[1] or "") end
							end
							UpdateHeader()
							Rebuild()
						end
						liveConns[#liveConns + 1] = Players.PlayerAdded:Connect(function() task.defer(SyncPlayers) end)
						liveConns[#liveConns + 1] = Players.PlayerRemoving:Connect(function() task.defer(SyncPlayers) end)
						if type(bCfg.Watch) == "table" then
							local function watchPlr(p)
								for _, attr in ipairs(bCfg.Watch) do
									liveConns[#liveConns + 1] = p:GetAttributeChangedSignal(attr):Connect(function() task.defer(SyncPlayers) end)
								end
							end
							for _, p in ipairs(Players:GetPlayers()) do watchPlr(p) end
							liveConns[#liveConns + 1] = Players.PlayerAdded:Connect(watchPlr)
						end
					end

					local a = {
						Frame = row,
						GetValue = function() return isMulti and Collect() or selectedSingle end,
						SetValue = function(_, v)
							if isMulti then
								selectedMulti = {}
								if type(v) == "table" then
									for _, x in ipairs(v) do selectedMulti[tostring(x)] = true end
								end
							else
								selectedSingle = tostring(v or "")
							end
							UpdateHeader()
							for _, b in ipairs(boxes) do b.Paint() end
							if typeof(cb) == "function" then task.spawn(cb, isMulti and Collect() or selectedSingle) end
						end,
						Refresh = function(_, newOpts)
							if playerList then
								opts = CurrentOptions()
							else
								rawOptions = type(newOpts) == "table" and newOpts or {}
								opts = rawOptions
							end
							Rebuild()
							UpdateHeader()
						end,
						SetLocked = function(_, s) isLocked = s ~= false end,
					}
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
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
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0)
					row.AutomaticSize = Enum.AutomaticSize.Y
					row.BackgroundTransparency = 1
					row.ClipsDescendants = true
					row.LayoutOrder = nextOrder()
					row.Parent = contentFrame
					local rp = Instance.new("UIPadding", row)
					rp.PaddingTop = UD(0, 10)
					rp.PaddingBottom = UD(0, 12)
					rp.PaddingLeft = UD(0, 16)
					rp.PaddingRight = UD(0, 16)
					local rl2 = Instance.new("UIListLayout", row)
					rl2.SortOrder = Enum.SortOrder.LayoutOrder
					rl2.Padding = UD(0, 8)
					local tl = Instance.new("TextLabel")
					tl.Size = UDim2.new(1, 0, 0, 18)
					tl.BackgroundTransparency = 1
					tl.Font = Enum.Font.GothamMedium
					tl.TextSize = TS(13)
					tl.TextXAlignment = Enum.TextXAlignment.Left
					tl.TextYAlignment = Enum.TextYAlignment.Center
					tl.TextWrapped = true
					tl.TextTruncate = Enum.TextTruncate.None
					tl.TextColor3 = C.Text
					tl.Text = tostring(mCfg.Title or "Select")
					tl.LayoutOrder = 1
					tl.Parent = row
					local chipRow = Instance.new("Frame")
					chipRow.Size = UDim2.new(1, 0, 0, 0)
					chipRow.AutomaticSize = Enum.AutomaticSize.Y
					chipRow.BackgroundTransparency = 1
					chipRow.LayoutOrder = 2
					chipRow.Parent = row
					local cl = Instance.new("UIListLayout", chipRow)
					cl.FillDirection = Enum.FillDirection.Horizontal
					cl.SortOrder = Enum.SortOrder.LayoutOrder
					cl.Padding = UD(0, 6)
					pcall(function() cl.Wraps = true end)
					local chips = {}
					local function collect()
						local out = {}
						for _, o in ipairs(opts) do
							local name = tostring(o)
							if states[name] then out[#out + 1] = name end
						end
						return out
					end
					local function paint(chip, on)
						chip.BackgroundColor3 = on and KazeLarge.Accent or C.CardHi
						local t = chip:FindFirstChildOfClass("TextLabel")
						if t then t.TextColor3 = on and Color3.new(1, 1, 1) or C.Muted end
						local st = chip:FindFirstChildOfClass("UIStroke")
						if st then st.Color = on and KazeLarge.Accent or C.Line end
					end
					for i, o in ipairs(opts) do
						local name = tostring(o)
						states[name] = false
						local chip = Instance.new("TextButton")
						chip.Size = U2(0, 0, 0, 26)
						chip.AutomaticSize = Enum.AutomaticSize.X
						chip.BackgroundColor3 = C.CardHi
						chip.BorderSizePixel = 0
						chip.Text = ""
						chip.AutoButtonColor = false
						chip.LayoutOrder = i
						chip.Parent = chipRow
						Instance.new("UICorner", chip).CornerRadius = UD(0, 8)
						local cst = Instance.new("UIStroke", chip)
						cst.Thickness = TH(1)
						cst.Color = C.Line
						local cp = Instance.new("UIPadding", chip)
						cp.PaddingLeft = UD(0, 10)
						cp.PaddingRight = UD(0, 10)
						local ct = Instance.new("TextLabel")
						ct.Size = U2(0, 0, 1, 0)
						ct.AutomaticSize = Enum.AutomaticSize.X
						ct.BackgroundTransparency = 1
						ct.Font = Enum.Font.GothamBold
						ct.TextSize = TS(11)
						ct.TextColor3 = C.Muted
						ct.Text = name
						ct.Parent = chip
						chips[name] = chip
						if type(mCfg.Default) == "table" then
							for _, d in ipairs(mCfg.Default) do
								if tostring(d) == name then states[name] = true end
							end
						end
						paint(chip, states[name])
						chip.MouseButton1Click:Connect(function()
							states[name] = not states[name]
							paint(chip, states[name])
							if typeof(cb) == "function" then task.spawn(cb, collect(), states) end
						end)
					end
					table.insert(accentCallbacks, function(c)
						if typeof(c) ~= "Color3" then return end
						for name, chip in pairs(chips) do
							if states[name] then paint(chip, true) end
						end
					end)
					register(row, mCfg.Title)
					local a = {
						Frame = row,
						GetValue = function() return collect() end,
						SetValue = function(_, list)
							local set = {}
							if type(list) == "table" then
								for _, v in ipairs(list) do set[tostring(v)] = true end
							end
							for name, chip in pairs(chips) do
								states[name] = set[name] == true
								paint(chip, states[name])
							end
							if typeof(cb) == "function" then task.spawn(cb, collect(), states) end
						end,
					}
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					RegFlag(mCfg.Flag, a.GetValue, function(v) a:SetValue(v) end)
					return FinishElement(a, mCfg.Flag, row)
				end
				function api:Keybind(kCfg)
					kCfg = kCfg or {}
					local key = kCfg.Default or Enum.KeyCode.Unknown
					local cb = kCfg.Callback
					local toggleUi = kCfg.ToggleUI == true
					local binding = false
					local row = newRow(46)
					rowLabel(row, kCfg.Icon or "keyboard", kCfg.Title, 130)
					local box = Instance.new("TextButton")
					box.AnchorPoint = Vector2.new(1, 0.5)
					box.Position = U2(1, -14, 0.5, 0)
					box.Size = U2(0, 84, 0, 26)
					box.BackgroundColor3 = C.Window
					box.BorderSizePixel = 0
					box.Font = Enum.Font.GothamBold
					box.TextSize = TS(11)
					box.TextColor3 = C.Text
					box.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
					box.AutoButtonColor = false
					box.Parent = row
					Instance.new("UICorner", box).CornerRadius = UD(0, 6)
					local bSt = Instance.new("UIStroke", box)
					bSt.Thickness = TH(1)
					bSt.Color = C.Line
					local function KeyName(k)
						if k == nil or k == Enum.KeyCode.Unknown then return "None" end
						return k.Name
					end
					local captureConn = nil
					box.MouseButton1Click:Connect(function()
						if binding then return end
						binding = true
						box.Text = "..."
						if captureConn then captureConn:Disconnect() captureConn = nil end
						captureConn = UIS.InputBegan:Connect(function(input)
							local isKey = input.UserInputType == Enum.UserInputType.Keyboard
							local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
								or input.UserInputType == Enum.UserInputType.MouseButton2
								or input.UserInputType == Enum.UserInputType.MouseButton3
							if isKey or isMouse then
								if isKey then
									local kc = input.KeyCode
									if kc == Enum.KeyCode.Escape then
									elseif kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then
										key = Enum.KeyCode.Unknown
									else
										key = kc
									end
								else
									key = input.UserInputType
								end
								box.Text = KeyName(key)
								if captureConn then captureConn:Disconnect() captureConn = nil end
								task.delay(0.1, function() binding = false end)
							end
						end)
					end)
					local bindConn = UIS.InputBegan:Connect(function(input, gp)
						if gp or binding or key == Enum.KeyCode.Unknown then return end
						local hit = false
						if typeof(key) == "EnumItem" then
							if key.EnumType == Enum.KeyCode then
								hit = input.KeyCode == key
							elseif key.EnumType == Enum.UserInputType then
								hit = input.UserInputType == key
							end
						end
						if hit then
							if toggleUi then winApi.ToggleVisible() end
							if typeof(cb) == "function" then task.spawn(cb, key) end
						end
					end)
					register(row, kCfg.Title)
					local a = {
						Frame = row,
						GetValue = function() return key end,
						SetValue = function(_, k)
							if type(k) == "string" then
								local okK, kc = pcall(function() return Enum.KeyCode[k] end)
								if okK and kc then
									k = kc
								else
									local okU, ut = pcall(function() return Enum.UserInputType[k] end)
									k = (okU and ut) or Enum.KeyCode.Unknown
								end
							end
							key = (typeof(k) == "EnumItem") and k or Enum.KeyCode.Unknown
							box.Text = KeyName(key)
						end,
					}
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					RegFlag(kCfg.Flag, function() return KeyName(key) end, function(v) a:SetValue(v) end)
					return FinishElement(a, kCfg.Flag, row, function()
						if captureConn then captureConn:Disconnect() end
						if bindConn then bindConn:Disconnect() end
					end)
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
					local swatch = Instance.new("Frame")
					swatch.AnchorPoint = Vector2.new(1, 0.5)
					swatch.Position = U2(1, -34, 0.5, 0)
					swatch.Size = U2(0, 22, 0, 22)
					swatch.BackgroundColor3 = col
					swatch.BorderSizePixel = 0
					swatch.Parent = row
					Instance.new("UICorner", swatch).CornerRadius = UD(0, 6)
					local swSt = Instance.new("UIStroke", swatch)
					swSt.Thickness = TH(1)
					swSt.Color = C.Line
					local chev = Instance.new("ImageLabel")
					chev.Size = U2(0, 14, 0, 14)
					chev.AnchorPoint = Vector2.new(1, 0.5)
					chev.Position = U2(1, -14, 0.5, 0)
					chev.BackgroundTransparency = 1
					chev.ScaleType = Enum.ScaleType.Fit
					chev.Image = CHEVRON_ICON
					chev.ImageColor3 = C.Dim
					chev.Parent = row
					local panel = Instance.new("Frame")
					panel.Size = U2(1, -20, 0, 168)
					panel.BackgroundColor3 = C.Window
					panel.BorderSizePixel = 0
					panel.Visible = false
					panel.LayoutOrder = nextOrder()
					panel.Parent = menuParent
					panel:SetAttribute("KazeOpen", false)
					Instance.new("UICorner", panel).CornerRadius = UD(0, 10)
					local sv = Instance.new("TextButton")
					sv.Size = U2(1, -16, 0, 74)
					sv.Position = U2(0, 8, 0, 8)
					sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
					sv.BorderSizePixel = 0
					sv.Text = ""
					sv.AutoButtonColor = false
					sv.Parent = panel
					Instance.new("UICorner", sv).CornerRadius = UD(0, 8)
					local wOv = Instance.new("Frame", sv)
					wOv.Size = UDim2.fromScale(1, 1)
					wOv.BackgroundColor3 = Color3.new(1, 1, 1)
					wOv.BorderSizePixel = 0
					local wGr = Instance.new("UIGradient", wOv)
					wGr.Transparency = NumberSequence.new(0, 1)
					Instance.new("UICorner", wOv).CornerRadius = UD(0, 8)
					local bOv = Instance.new("Frame", sv)
					bOv.Size = UDim2.fromScale(1, 1)
					bOv.BackgroundColor3 = Color3.new(0, 0, 0)
					bOv.BorderSizePixel = 0
					local bGr = Instance.new("UIGradient", bOv)
					bGr.Rotation = 90
					bGr.Transparency = NumberSequence.new(1, 0)
					Instance.new("UICorner", bOv).CornerRadius = UD(0, 8)
					local svCursor = Instance.new("Frame")
					svCursor.Size = U2(0, 12, 0, 12)
					svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
					svCursor.BackgroundTransparency = 1
					svCursor.ZIndex = 5
					svCursor.Parent = sv
					Instance.new("UICorner", svCursor).CornerRadius = UDim.new(1, 0)
					local curSt = Instance.new("UIStroke", svCursor)
					curSt.Thickness = TH(2)
					curSt.Color = Color3.new(1, 1, 1)
					local hue = Instance.new("TextButton")
					hue.Size = U2(1, -16, 0, 12)
					hue.Position = U2(0, 8, 0, 88)
					hue.BackgroundColor3 = Color3.new(1, 1, 1)
					hue.BorderSizePixel = 0
					hue.Text = ""
					hue.AutoButtonColor = false
					hue.Parent = panel
					Instance.new("UICorner", hue).CornerRadius = UDim.new(1, 0)
					local hGr = Instance.new("UIGradient", hue)
					hGr.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
						ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
						ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
						ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
						ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
					})
					local hueKnob = Instance.new("Frame")
					hueKnob.Size = U2(0, 14, 0, 14)
					hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
					hueKnob.BackgroundColor3 = Color3.new(1, 1, 1)
					hueKnob.ZIndex = 5
					hueKnob.Parent = hue
					Instance.new("UICorner", hueKnob).CornerRadius = UDim.new(1, 0)
					local hexFrame = Instance.new("Frame")
					hexFrame.Size = U2(1, -16, 0, 26)
					hexFrame.Position = U2(0, 8, 0, 106)
					hexFrame.BackgroundColor3 = C.Card
					hexFrame.BorderSizePixel = 0
					hexFrame.Parent = panel
					Instance.new("UICorner", hexFrame).CornerRadius = UD(0, 7)
					local hexSt = Instance.new("UIStroke", hexFrame)
					hexSt.Thickness = TH(1)
					hexSt.Color = C.Line
					local hexBox = Instance.new("TextBox")
					hexBox.Size = U2(1, -34, 1, 0)
					hexBox.Position = U2(0, 4, 0, 0)
					hexBox.BackgroundTransparency = 1
					hexBox.Font = Enum.Font.GothamBold
					hexBox.TextSize = TS(11)
					hexBox.TextColor3 = C.Text
					hexBox.TextXAlignment = Enum.TextXAlignment.Center
					hexBox.ClearTextOnFocus = false
					hexBox.Text = "#" .. col:ToHex()
					hexBox.Parent = hexFrame
					local prev = Instance.new("Frame")
					prev.AnchorPoint = Vector2.new(1, 0.5)
					prev.Position = U2(1, -3, 0.5, 0)
					prev.Size = U2(0, 20, 0, 20)
					prev.BackgroundColor3 = col
					prev.BorderSizePixel = 0
					prev.Parent = hexFrame
					Instance.new("UICorner", prev).CornerRadius = UD(0, 5)
					local presetRow = Instance.new("Frame")
					presetRow.Size = U2(1, -16, 0, 22)
					presetRow.Position = U2(0, 8, 0, 138)
					presetRow.BackgroundTransparency = 1
					presetRow.Parent = panel
					local pLay = Instance.new("UIListLayout", presetRow)
					pLay.FillDirection = Enum.FillDirection.Horizontal
					pLay.SortOrder = Enum.SortOrder.LayoutOrder
					pLay.Padding = UD(0, 8)
					local PRESETS = {
						Color3.fromRGB(244, 63, 94), Color3.fromRGB(59, 130, 246),
						Color3.fromRGB(34, 197, 94), Color3.fromRGB(245, 158, 11),
						Color3.fromRGB(139, 92, 246),
					}
					local function syncColor(fire)
						col = Color3.fromHSV(h, s, v)
						swatch.BackgroundColor3 = col
						prev.BackgroundColor3 = col
						sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
						svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
						hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
						if not hexBox:IsFocused() then hexBox.Text = "#" .. col:ToHex() end
						if linksAccent then setAccent(col) end
						if fire and typeof(cb) == "function" then task.spawn(cb, col) end
					end
					syncColor(false)
					for i, pc in ipairs(PRESETS) do
						local pb = Instance.new("TextButton")
						pb.Size = U2(0, 22, 0, 22)
						pb.BackgroundColor3 = pc
						pb.BorderSizePixel = 0
						pb.Text = ""
						pb.AutoButtonColor = false
						pb.LayoutOrder = i
						pb.Parent = presetRow
						Instance.new("UICorner", pb).CornerRadius = UD(0, 6)
						pb.MouseButton1Click:Connect(function()
							h, s, v = Color3.toHSV(pc)
							syncColor(true)
						end)
					end
					local dragMode, moveConn, endConn = nil
					local function stopDrag()
						dragMode = nil
						SetScrolling(panel, true)
						if moveConn then moveConn:Disconnect() moveConn = nil end
						if endConn then endConn:Disconnect() endConn = nil end
						UnlockCamera()
					end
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
							stopDrag()
							dragMode = mode
							applyDrag(input.Position)
							SetScrolling(panel, false)
							LockCamera()
							moveConn = UIS.InputChanged:Connect(function(ch)
								if dragMode and (ch.UserInputType == Enum.UserInputType.MouseMovement or ch.UserInputType == Enum.UserInputType.Touch) then
									applyDrag(ch.Position)
								end
							end)
							endConn = input.Changed:Connect(function()
								if input.UserInputState == Enum.UserInputState.End then stopDrag() end
							end)
						end
					end
					sv.InputBegan:Connect(function(i) startDrag("sv", i) end)
					hue.InputBegan:Connect(function(i) startDrag("hue", i) end)
					panel.Destroying:Connect(stopDrag)
					hexBox.FocusLost:Connect(function()
						local clean = string.gsub(string.gsub(hexBox.Text, "#", ""), "%s", "")
						if #clean == 6 then
							local ok, parsed = pcall(Color3.fromHex, clean)
							if ok and parsed then
								h, s, v = Color3.toHSV(parsed)
								syncColor(true)
								return
							end
						end
						hexBox.Text = "#" .. col:ToHex()
					end)
					local click2 = Instance.new("TextButton")
					click2.Size = UDim2.fromScale(1, 1)
					click2.BackgroundTransparency = 1
					click2.Text = ""
					click2.Parent = row
					HoverRow(row, click2)
					click2.MouseButton1Click:Connect(function()
						open = not open
						panel.Visible = open
						panel:SetAttribute("KazeOpen", open)
						TweenService:Create(chev, T_SPRING, { Rotation = open and 180 or 0 }):Play()
					end)
					register(row, cCfg.Title, { panel })
					local a = {
						Frame = row,
						GetValue = function() return col end,
						SetValue = function(_, c)
							if typeof(c) == "Color3" then
								h, s, v = Color3.toHSV(c)
								syncColor(true)
							end
						end,
					}
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					RegFlag(cCfg.Flag, function() return col:ToHex() end, function(hex)
						local ok, c = pcall(Color3.fromHex, tostring(hex))
						if ok and c then a:SetValue(c) end
					end)
					return FinishElement(a, cCfg.Flag, row)
				end
				function api:CheckboxRow(cCfg)
					cCfg = cCfg or {}
					local opts = type(cCfg.Options) == "table" and cCfg.Options or {}
					local cb = cCfg.Callback
					local states, appliers = {}, {}
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0)
					row.AutomaticSize = Enum.AutomaticSize.Y
					row.BackgroundTransparency = 1
					row.ClipsDescendants = true
					row.LayoutOrder = nextOrder()
					row.Parent = contentFrame
					local rp = Instance.new("UIPadding", row)
					rp.PaddingTop = UD(0, 10)
					rp.PaddingBottom = UD(0, 10)
					rp.PaddingLeft = UD(0, 16)
					rp.PaddingRight = UD(0, 16)
					local rowList = Instance.new("UIListLayout", row)
					rowList.SortOrder = Enum.SortOrder.LayoutOrder
					rowList.Padding = UD(0, 6)
					if cCfg.Title and tostring(cCfg.Title) ~= "" then
						local hdr = Instance.new("TextLabel")
						hdr.Size = UDim2.new(1, 0, 0, 16)
						hdr.BackgroundTransparency = 1
						hdr.Font = Enum.Font.GothamMedium
						hdr.TextSize = TS(12)
						hdr.TextXAlignment = Enum.TextXAlignment.Left
						hdr.TextYAlignment = Enum.TextYAlignment.Center
						hdr.TextWrapped = true
						hdr.TextTruncate = Enum.TextTruncate.None
						hdr.TextColor3 = C.Muted
						hdr.Text = tostring(cCfg.Title)
						hdr.LayoutOrder = 1
						hdr.Parent = row
					end
					local wrap = Instance.new("Frame")
					wrap.Size = UDim2.new(1, 0, 0, 0)
					wrap.AutomaticSize = Enum.AutomaticSize.Y
					wrap.BackgroundTransparency = 1
					wrap.LayoutOrder = 2
					wrap.Parent = row
					local lay = Instance.new("UIListLayout", wrap)
					lay.FillDirection = Enum.FillDirection.Horizontal
					lay.SortOrder = Enum.SortOrder.LayoutOrder
					lay.Padding = UD(0, 12)
					lay.VerticalAlignment = Enum.VerticalAlignment.Center
					pcall(function() lay.Wraps = true end)
					for i, o in ipairs(opts) do
						local name = tostring(o)
						states[name] = false
						local item = Instance.new("TextButton")
						item.Name = name
						item.BackgroundTransparency = 1
						item.Text = ""
						item.AutoButtonColor = false
						item.Size = U2(0, 0, 0, 22)
						item.AutomaticSize = Enum.AutomaticSize.X
						item.LayoutOrder = i
						item.Parent = wrap
						local box = Instance.new("Frame")
						box.AnchorPoint = Vector2.new(0, 0.5)
						box.Size = U2(0, 14, 0, 14)
						box.Position = U2(0, 0, 0.5, 0)
						box.BackgroundColor3 = C.Off
						box.BorderSizePixel = 0
						box.Parent = item
						Instance.new("UICorner", box).CornerRadius = UD(0, 4)
						local bSt2 = Instance.new("UIStroke", box)
						bSt2.Thickness = TH(1)
						bSt2.Color = C.Line
						local tick = Instance.new("Frame")
						tick.Size = UDim2.fromScale(1, 1)
						tick.BackgroundTransparency = 1
						tick.Visible = false
						tick.Parent = box
						local function makeTickArm(w, xs, ys, rot)
							local arm = Instance.new("Frame")
							arm.Size = U2(0, w, 0, 2)
							arm.AnchorPoint = Vector2.new(0.5, 0.5)
							arm.Position = UDim2.new(xs, 0, ys, 0)
							arm.Rotation = rot
							arm.BackgroundColor3 = Color3.new(1, 1, 1)
							arm.BorderSizePixel = 0
							arm.Parent = tick
							Instance.new("UICorner", arm).CornerRadius = UDim.new(1, 0)
						end
						makeTickArm(5, 0.36, 0.62, 45)
						makeTickArm(8, 0.62, 0.42, -45)
						local ilbl = Instance.new("TextLabel")
						ilbl.Position = U2(0, 20, 0, 0)
						ilbl.Size = U2(0, 0, 1, 0)
						ilbl.AutomaticSize = Enum.AutomaticSize.X
						ilbl.BackgroundTransparency = 1
						ilbl.Font = Enum.Font.GothamMedium
						ilbl.TextSize = TS(12)
						ilbl.TextXAlignment = Enum.TextXAlignment.Left
						ilbl.TextYAlignment = Enum.TextYAlignment.Center
						ilbl.TextColor3 = C.Muted
						ilbl.Text = name
						ilbl.Parent = item
						local function apply(vv)
							states[name] = vv and true or false
							box.BackgroundColor3 = states[name] and KazeLarge.Accent or C.Off
							bSt2.Color = states[name] and KazeLarge.Accent or C.Line
							tick.Visible = states[name]
						end
						appliers[name] = apply
						table.insert(accentCallbacks, function(c)
							if states[name] and typeof(c) == "Color3" then
								box.BackgroundColor3 = c
								bSt2.Color = c
							end
						end)
						if type(cCfg.Defaults) == "table" and cCfg.Defaults[name] then apply(true) end
						item.MouseButton1Click:Connect(function()
							apply(not states[name])
							if typeof(cb) == "function" then task.spawn(cb, name, states[name], table.clone(states)) end
						end)
					end
					register(row, cCfg.Title or table.concat(opts, " "))
					local a = {
						Frame = row,
						GetValues = function() return table.clone(states) end,
						SetValue = function(_, name, vv)
							if appliers[tostring(name)] then appliers[tostring(name)](vv) end
						end,
					}
					a.OnChanged = function(_, fn) cb = ChainCallback(cb, fn) end
					return FinishElement(a, nil, row)
				end
				return api
			end

			local function makeGroup(gCfg)
				gCfg = gCfg or {}
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, 0, 0, 0)
				card.AutomaticSize = Enum.AutomaticSize.Y
				card.BackgroundColor3 = C.Card
				card.BorderSizePixel = 0
				card.ClipsDescendants = true
				card.Parent = scroller
				Instance.new("UICorner", card).CornerRadius = UD(0, 14)
				local cSt = Instance.new("UIStroke", card)
				cSt.Thickness = TH(1)
				cSt.Color = C.LineSoft
				local cStTween = nil
				local cardList = Instance.new("UIListLayout", card)
				cardList.SortOrder = Enum.SortOrder.LayoutOrder
				cardList.Padding = UD(0, 0)
				local header = Instance.new("Frame")
				header.Size = U2(1, 0, 0, 44)
				header.BackgroundTransparency = 1
				header.LayoutOrder = 1
				header.Parent = card
				local hIcon = Instance.new("ImageLabel")
				hIcon.Size = U2(0, 17, 0, 17)
				hIcon.Position = U2(0, 16, 0.5, -8)
				hIcon.BackgroundTransparency = 1
				hIcon.ScaleType = Enum.ScaleType.Fit
				hIcon.Image = ResolveIcon(gCfg.Icon or "layers")
				hIcon.ImageColor3 = KazeLarge.Accent
				hIcon.Parent = header
				table.insert(accentCallbacks, function(c) if typeof(c) == "Color3" then hIcon.ImageColor3 = c end end)
				local hTxt = Instance.new("TextLabel")
				hTxt.Size = U2(1, -70, 1, 0)
				hTxt.Position = U2(0, 42, 0, 0)
				hTxt.BackgroundTransparency = 1
				hTxt.Font = Enum.Font.GothamBold
				hTxt.TextSize = TS(13)
				hTxt.TextXAlignment = Enum.TextXAlignment.Left
				hTxt.TextYAlignment = Enum.TextYAlignment.Center
				hTxt.TextWrapped = true
				hTxt.TextTruncate = Enum.TextTruncate.None
				hTxt.TextColor3 = C.Muted
				hTxt.Text = string.upper(tostring(gCfg.Title or "GROUP"))
				hTxt.Parent = header
				local hDiv = Instance.new("Frame")
				hDiv.Size = UDim2.new(1, 0, 0, TH(1))
				hDiv.Position = UDim2.new(0, 0, 1, -TH(1))
				hDiv.BackgroundColor3 = C.LineSoft
				hDiv.BorderSizePixel = 0
				hDiv.Parent = header
				local chev = Instance.new("ImageLabel")
				chev.Size = U2(0, 14, 0, 14)
				chev.AnchorPoint = Vector2.new(1, 0.5)
				chev.Position = U2(1, -14, 0.5, 0)
				chev.BackgroundTransparency = 1
				chev.ScaleType = Enum.ScaleType.Fit
				chev.Image = CHEVRON_ICON
				chev.ImageColor3 = C.Text
				chev.Rotation = 180
				chev.Parent = header
				local clipper = Instance.new("Frame")
				clipper.Size = UDim2.new(1, 0, 0, 0)
				clipper.AutomaticSize = Enum.AutomaticSize.Y
				clipper.BackgroundTransparency = 1
				clipper.ClipsDescendants = true
				clipper.LayoutOrder = 2
				clipper.Parent = card
				local content = Instance.new("Frame")
				content.Size = UDim2.new(1, 0, 0, 0)
				content.AutomaticSize = Enum.AutomaticSize.Y
				content.BackgroundTransparency = 1
				content.Parent = clipper
				local cList = Instance.new("UIListLayout", content)
				cList.SortOrder = Enum.SortOrder.LayoutOrder
				cList.Padding = UD(0, 0)
				local cPad = Instance.new("UIPadding", content)
				cPad.PaddingBottom = UD(0, 6)
				local isOpen = true
				local openTween = nil
				local function setClipperOpen(open, instant)
					if openTween then openTween:Cancel() openTween = nil end
					if open then
						local target = content.AbsoluteSize.Y
						if instant or target <= 0 then
							clipper.AutomaticSize = Enum.AutomaticSize.Y
							clipper.Size = UDim2.new(1, 0, 0, 0)
						else
							clipper.AutomaticSize = Enum.AutomaticSize.None
							clipper.Size = UDim2.new(1, 0, 0, 0)
							openTween = TweenService:Create(clipper, T_GEO, { Size = UDim2.new(1, 0, 0, target) })
							local tw = openTween
							tw.Completed:Connect(function()
								if isOpen and clipper.Parent then clipper.AutomaticSize = Enum.AutomaticSize.Y end
							end)
							tw:Play()
						end
					else
						clipper.AutomaticSize = Enum.AutomaticSize.None
						clipper.Size = UDim2.new(1, 0, 0, clipper.AbsoluteSize.Y)
						if instant then
							clipper.Size = UDim2.new(1, 0, 0, 0)
						else
							openTween = TweenService:Create(clipper, T_GEO, { Size = UDim2.new(1, 0, 0, 0) })
							openTween:Play()
						end
					end
				end
				local function paintHeader()
					if cStTween then cStTween:Cancel() cStTween = nil end
					cSt.Color = isOpen and KazeLarge.Accent or C.LineSoft
					chev.ImageColor3 = isOpen and C.Text or C.Dim
				end
				local function setOpen(v, instant)
					v = v ~= false
					if isOpen == v then return end
					isOpen = v
					setClipperOpen(isOpen, instant == true)
					chev.Rotation = isOpen and 180 or 0
					paintHeader()
				end
				local function toggleGroup() setOpen(not isOpen, false) end
				paintHeader()
				table.insert(accentCallbacks, function(c)
					if typeof(c) == "Color3" and isOpen then
						if cStTween then cStTween:Cancel() cStTween = nil end
						cSt.Color = c
					end
				end)
				table.insert(visualRefreshFns, paintHeader)
				local headerClick = Instance.new("TextButton")
				headerClick.Size = UDim2.fromScale(1, 1)
				headerClick.BackgroundTransparency = 1
				headerClick.Text = ""
				headerClick.AutoButtonColor = false
				headerClick.Parent = header
				headerClick.MouseButton1Click:Connect(toggleGroup)
				headerClick.MouseEnter:Connect(function()
					if isOpen then return end
					if cStTween then cStTween:Cancel() end
					cStTween = TweenService:Create(cSt, T_FAST, { Color = C.Line })
					cStTween:Play()
				end)
				headerClick.MouseLeave:Connect(function()
					if isOpen then return end
					if cStTween then cStTween:Cancel() end
					cStTween = TweenService:Create(cSt, T_FAST, { Color = C.LineSoft })
					cStTween:Play()
				end)
				local order = 0
				local entries = {}
				local function nextOrder()
					order = order + 1
					return order
				end
				local function register(row, title, extras)
					local e = { Row = row, Title = string.lower(tostring(title or "")), Extras = extras or {} }
					table.insert(entries, e)
					return e
				end
				local groupRec = {
					Card = card,
					Entries = entries,
					IsOpen = function() return isOpen end,
					SetOpen = function(v, instant) setOpen(v, instant) end,
				}
				table.insert(tabObj.Groups, groupRec)
				local groupApi = BuildElements({ content = content, menuParent = content, register = register, nextOrder = nextOrder })
				groupApi.Frame = card
				groupApi.Entries = entries

				--==========================================================
				-- SECTIONUI — deterministic height chain (no feedback loop)
				--   stack (Auto Y)  ->  sectionBox (explicit height)
				--   rail is a scale-height child of the fixed-height box
				--==========================================================
				function groupApi:SectionUI(sCfg)
					sCfg = sCfg or {}
					local sTitle = tostring(sCfg.Title or "Section")
					local sDesc = sCfg.Description and tostring(sCfg.Description) or nil
					local sIcon = sCfg.Icon or "layers"

					local sectionWrapper = Instance.new("Frame")
					sectionWrapper.Name = "SectionWrapper"
					sectionWrapper.Size = UDim2.new(1, 0, 0, 0)
					sectionWrapper.AutomaticSize = Enum.AutomaticSize.Y
					sectionWrapper.BackgroundTransparency = 1
					sectionWrapper.LayoutOrder = nextOrder()
					sectionWrapper.Parent = content

					local sectionBox = Instance.new("Frame")
					sectionBox.Name = "SectionBox"
					sectionBox.Size = UDim2.new(1, -N(12), 0, 0)
					sectionBox.AutomaticSize = Enum.AutomaticSize.None
					sectionBox.AnchorPoint = Vector2.new(0.5, 0)
					sectionBox.Position = UDim2.new(0.5, 0, 0, 0)
					sectionBox.BackgroundColor3 = C.CardHi
					sectionBox.BackgroundTransparency = 0.55
					sectionBox.BorderSizePixel = 0
					sectionBox.ClipsDescendants = true
					sectionBox.Parent = sectionWrapper
					Instance.new("UICorner", sectionBox).CornerRadius = UD(0, 16)

					-- rail: safe because sectionBox has an explicit height and NO layout
					local rail = Instance.new("Frame")
					rail.Name = "AccentRail"
					rail.BorderSizePixel = 0
					rail.Position = UDim2.new(0, 0, 0, 0)
					rail.Size = UDim2.new(0, TH(3), 1, 0)
					rail.BackgroundColor3 = KazeLarge.Accent
					rail.BackgroundTransparency = 1
					rail.ZIndex = 3
					rail.Parent = sectionBox
					Instance.new("UICorner", rail).CornerRadius = UDim.new(1, 0)
					table.insert(accentCallbacks, function(c)
						if typeof(c) == "Color3" then rail.BackgroundColor3 = c end
					end)

					-- stack drives the height
					local stack = Instance.new("Frame")
					stack.Name = "Stack"
					stack.Size = UDim2.new(1, 0, 0, 0)
					stack.AutomaticSize = Enum.AutomaticSize.Y
					stack.BackgroundTransparency = 1
					stack.Parent = sectionBox
					local stackList = Instance.new("UIListLayout", stack)
					stackList.SortOrder = Enum.SortOrder.LayoutOrder
					stackList.Padding = UD(0, 0)

					local boxSyncing = false
					local function syncBox()
						if boxSyncing or not stack.Parent then return end
						boxSyncing = true
						local h = math.max(0, math.floor(stack.AbsoluteSize.Y + 0.5))
						sectionBox.Size = UDim2.new(1, -N(12), 0, h)
						boxSyncing = false
					end
					stack:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncBox)
					task.defer(syncBox)

					local sHeader = Instance.new("Frame")
					sHeader.Name = "Header"
					sHeader.Size = U2(1, 0, 0, sDesc and 52 or 48)
					sHeader.BackgroundTransparency = 1
					sHeader.LayoutOrder = 1
					sHeader.Parent = stack

					local sIconImg = Instance.new("ImageLabel")
					sIconImg.AnchorPoint = Vector2.new(0, 0.5)
					sIconImg.Position = U2(0, 16, 0.5, 0)
					sIconImg.Size = U2(0, 16, 0, 16)
					sIconImg.BackgroundTransparency = 1
					sIconImg.Image = ResolveIcon(sIcon)
					sIconImg.ImageColor3 = C.Muted
					sIconImg.ScaleType = Enum.ScaleType.Fit
					sIconImg.Parent = sHeader

					local sTitleLab = Instance.new("TextLabel")
					sTitleLab.AnchorPoint = Vector2.new(0, 0.5)
					sTitleLab.Size = U2(1, -112, 0, 20)
					sTitleLab.Position = U2(0, 42, 0.5, sDesc and -9 or 0)
					sTitleLab.BackgroundTransparency = 1
					sTitleLab.Text = sTitle
					sTitleLab.Font = Enum.Font.GothamBold
					sTitleLab.TextSize = TS(15)
					sTitleLab.TextXAlignment = Enum.TextXAlignment.Left
					sTitleLab.TextYAlignment = Enum.TextYAlignment.Center
					sTitleLab.TextWrapped = true
					sTitleLab.TextTruncate = Enum.TextTruncate.None
					sTitleLab.TextColor3 = C.Text
					sTitleLab.Parent = sHeader

					if sDesc then
						local dLab = Instance.new("TextLabel")
						dLab.AnchorPoint = Vector2.new(0, 0.5)
						dLab.Size = U2(1, -112, 0, 14)
						dLab.Position = U2(0, 42, 0.5, 10)
						dLab.BackgroundTransparency = 1
						dLab.Text = sDesc
						dLab.Font = Enum.Font.GothamMedium
						dLab.TextSize = TS(11)
						dLab.TextXAlignment = Enum.TextXAlignment.Left
						dLab.TextYAlignment = Enum.TextYAlignment.Center
						dLab.TextWrapped = true
						dLab.TextTruncate = Enum.TextTruncate.None
						dLab.TextColor3 = C.Muted
						dLab.Parent = sHeader
					end

					local sBadge = Instance.new("Frame")
					sBadge.AnchorPoint = Vector2.new(1, 0.5)
					sBadge.Position = U2(1, -40, 0.5, 0)
					sBadge.Size = U2(0, 0, 0, 20)
					sBadge.AutomaticSize = Enum.AutomaticSize.X
					sBadge.BackgroundColor3 = C.Line
					sBadge.BackgroundTransparency = 0.35
					sBadge.BorderSizePixel = 0
					sBadge.Parent = sHeader
					Instance.new("UICorner", sBadge).CornerRadius = UDim.new(1, 0)
					local sBadgePad = Instance.new("UIPadding", sBadge)
					sBadgePad.PaddingLeft = UD(0, 9)
					sBadgePad.PaddingRight = UD(0, 9)
					local sBadgeLabel = Instance.new("TextLabel")
					sBadgeLabel.Size = U2(0, 0, 1, 0)
					sBadgeLabel.AutomaticSize = Enum.AutomaticSize.X
					sBadgeLabel.BackgroundTransparency = 1
					sBadgeLabel.Text = "0"
					sBadgeLabel.Font = Enum.Font.GothamMedium
					sBadgeLabel.TextSize = TS(11)
					sBadgeLabel.TextColor3 = C.Muted
					sBadgeLabel.TextXAlignment = Enum.TextXAlignment.Center
					sBadgeLabel.Parent = sBadge

					local sChev = Instance.new("ImageLabel")
					sChev.AnchorPoint = Vector2.new(1, 0.5)
					sChev.Position = U2(1, -16, 0.5, 0)
					sChev.Size = U2(0, 15, 0, 15)
					sChev.BackgroundTransparency = 1
					sChev.ScaleType = Enum.ScaleType.Fit
					sChev.Image = CHEVRON_ICON
					sChev.Rotation = 0
					sChev.ImageColor3 = C.Dim
					sChev.Parent = sHeader

					local sClip = Instance.new("Frame")
					sClip.Name = "Clip"
					sClip.Size = UDim2.new(1, 0, 0, 0)
					sClip.AutomaticSize = Enum.AutomaticSize.None
					sClip.BackgroundTransparency = 1
					sClip.ClipsDescendants = true
					sClip.LayoutOrder = 2
					sClip.Parent = stack

					local sContent = Instance.new("Frame")
					sContent.Size = UDim2.new(1, 0, 0, 0)
					sContent.AutomaticSize = Enum.AutomaticSize.Y
					sContent.BackgroundTransparency = 1
					sContent:SetAttribute("KazeSectionSkin", true)
					sContent.Parent = sClip
					local sList = Instance.new("UIListLayout", sContent)
					sList.SortOrder = Enum.SortOrder.LayoutOrder
					sList.Padding = UD(0, 8)
					local sPad = Instance.new("UIPadding", sContent)
					sPad.PaddingTop = UD(0, 2)
					sPad.PaddingBottom = UD(0, 14)
					sPad.PaddingLeft = UD(0, 14)
					sPad.PaddingRight = UD(0, 14)

					local sOpen = false
					local sTween, railTween = nil, nil
					local function sSetClip(open, instant)
						if sTween then sTween:Cancel() sTween = nil end
						if open then
							local target = sContent.AbsoluteSize.Y
							if instant or target <= 0 then
								sClip.AutomaticSize = Enum.AutomaticSize.Y
								sClip.Size = UDim2.new(1, 0, 0, 0)
							else
								sClip.AutomaticSize = Enum.AutomaticSize.None
								sClip.Size = UDim2.new(1, 0, 0, 0)
								sTween = TweenService:Create(sClip, T_GEO, { Size = UDim2.new(1, 0, 0, target) })
								local tw = sTween
								tw.Completed:Connect(function()
									if sOpen and sClip.Parent then
										sClip.AutomaticSize = Enum.AutomaticSize.Y
										sClip.Size = UDim2.new(1, 0, 0, 0)
									end
									task.defer(syncBox)
								end)
								tw:Play()
							end
						else
							sClip.AutomaticSize = Enum.AutomaticSize.None
							sClip.Size = UDim2.new(1, 0, 0, sClip.AbsoluteSize.Y)
							if instant then
								sClip.Size = UDim2.new(1, 0, 0, 0)
								task.defer(syncBox)
							else
								sTween = TweenService:Create(sClip, T_GEO, { Size = UDim2.new(1, 0, 0, 0) })
								local tw = sTween
								tw.Completed:Connect(function() task.defer(syncBox) end)
								tw:Play()
							end
						end
						task.defer(syncBox)
					end
					local function sPaint(instant)
						if railTween then railTween:Cancel() railTween = nil end
						local target = sOpen and 0 or 1
						if instant then
							rail.BackgroundTransparency = target
						else
							railTween = TweenService:Create(rail, T_FAST, { BackgroundTransparency = target })
							railTween:Play()
						end
						sChev.ImageColor3 = sOpen and C.Text or C.Dim
					end
					local function sSetOpen(v, instant)
						v = v ~= false
						if sOpen == v then return end
						sOpen = v
						sSetClip(sOpen, instant == true)
						sChev.Rotation = sOpen and 180 or 0
						sPaint(instant == true)
					end
					sPaint(true)
					table.insert(visualRefreshFns, function() sPaint(true) syncBox() end)

					local sClick = Instance.new("TextButton")
					sClick.Size = UDim2.fromScale(1, 1)
					sClick.BackgroundTransparency = 1
					sClick.Text = ""
					sClick.AutoButtonColor = false
					sClick.Parent = sHeader
					sClick.MouseButton1Click:Connect(function() sSetOpen(not sOpen, false) end)

					local sOrder = 0
					local sEntries = {}
					local badgeLocked = sCfg.Badge ~= nil
					local function sNext()
						sOrder = sOrder + 1
						return sOrder
					end
					local function refreshBadge()
						if badgeLocked then return end
						sBadgeLabel.Text = tostring(#sEntries)
					end
					if badgeLocked then sBadgeLabel.Text = tostring(sCfg.Badge) end

					local function sRegister(row, title, extras)
						row:SetAttribute("KazePanel", true)
						row.BackgroundColor3 = C.CardHi
						row.BackgroundTransparency = 0.25
						if not row:FindFirstChildOfClass("UICorner") then
							Instance.new("UICorner", row).CornerRadius = UD(0, 12)
						end
						local e = register(row, title, extras)
						table.insert(sEntries, e)
						refreshBadge()
						task.defer(syncBox)
						return e
					end
					refreshBadge()

					local sectionRec = {
						Card = sectionWrapper,
						Entries = sEntries,
						IsOpen = function() return sOpen end,
						SetOpen = function(v, instant) sSetOpen(v, instant) end,
					}
					table.insert(tabObj.Groups, sectionRec)

					local secApi = BuildElements({ content = sContent, menuParent = sContent, register = sRegister, nextOrder = sNext })
					secApi.Frame = sectionWrapper
					secApi.SetOpen = function(_, v, instant) sSetOpen(v, instant) end
					secApi.ToggleOpen = function(_) sSetOpen(not sOpen, false) end
					secApi.IsOpen = function(_) return sOpen end
					secApi.SetBadge = function(_, v)
						badgeLocked = true
						sBadgeLabel.Text = tostring(v)
					end
					secApi.SetVisible = ElementSetVisible
					secApi.Destroy = ElementDestroy
					return secApi
				end

				groupApi.SetVisible = ElementSetVisible
				groupApi.Destroy = ElementDestroy
				groupApi.SetOpen = function(_, v, instant) setOpen(v, instant) end
				groupApi.ToggleOpen = function(_) toggleGroup() end
				groupApi.IsOpen = function(_) return isOpen end
				return groupApi
			end

			function colApi:Group(gCfg)
				currentGroup = makeGroup(gCfg)
				return currentGroup
			end
			colApi.Section = colApi.Group
			local function autoGroup()
				if not currentGroup then
					currentGroup = makeGroup({ Title = colTitle or "Settings", Icon = "settings" })
				end
				return currentGroup
			end
			function colApi:Toggle(c) return autoGroup():Toggle(c) end
			function colApi:Slider(c) return autoGroup():Slider(c) end
			function colApi:Stepper(c) return autoGroup():Stepper(c) end
			function colApi:Button(c) return autoGroup():Button(c) end
			function colApi:Paragraph(c) return autoGroup():Paragraph(c) end
			function colApi:Label(c) return autoGroup():Label(c) end
			function colApi:Separator() return autoGroup():Separator() end
			function colApi:TextBox(c) return autoGroup():TextBox(c) end
			function colApi:Dropdown(c) return autoGroup():Dropdown(c) end
			function colApi:BoxDropdown(c) return autoGroup():BoxDropdown(c) end
			function colApi:MultiSelect(c) return autoGroup():MultiSelect(c) end
			function colApi:Keybind(c) return autoGroup():Keybind(c) end
			function colApi:ColorPicker(c) return autoGroup():ColorPicker(c) end
			function colApi:CheckboxRow(c) return autoGroup():CheckboxRow(c) end
			function colApi:SectionUI(c) return autoGroup():SectionUI(c) end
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
			AddColumn = function(_, cTitle)
				local c = makeColumn(cTitle)
				layoutColumns()
				return c
			end,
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
