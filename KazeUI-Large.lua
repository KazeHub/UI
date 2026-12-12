local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")

local LP = Players.LocalPlayer

-- ============================================================
-- UTILITIES
-- ============================================================
local function Rnd(len)
	local s = ""
	for _ = 1, (len or 10) do s = s .. string.char(math.random(97, 122)) end
	return s
end

local TWEEN_FAST = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_SPRING = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_SMOOTH = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local KazeUI = {}
KazeUI.__index = KazeUI
KazeUI.Flags = {}
KazeUI.Theme = {
    Background = Color3.fromRGB(18, 18, 24),
    TopBar = Color3.fromRGB(24, 24, 32),
    Element = Color3.fromRGB(30, 30, 40),
    ElementHover = Color3.fromRGB(38, 38, 50),
    Text = Color3.fromRGB(240, 240, 245),
    MutedText = Color3.fromRGB(160, 160, 175),
    Accent = Color3.fromRGB(59, 130, 246),
    Border = Color3.fromRGB(45, 45, 60)
}

-- Icon System (Fetch from GitHub like testproject)
local IconsMap = {}
pcall(function()
    if game and game.HttpGet then
        local raw = game:HttpGet("https://raw.githubusercontent.com/KazeHub/UI/refs/heads/main/Icons.lua.txt")
        if raw then
            local s, res = pcall(function() return HttpService:JSONDecode(raw) end)
            if not s then s, res = pcall(function() return loadstring(raw)() end) end
            if type(res) == "table" then
                for k, v in pairs(res) do IconsMap[string.lower(tostring(k))] = tostring(v) end
            end
        end
    end
end)

local function GetIcon(id)
    if not id or id == "" then return "" end
    id = tostring(id)
    local lower = string.lower(id)
    if IconsMap[lower] then
        local mapped = IconsMap[lower]
        if not string.find(mapped, "rbxassetid://") then
            local clean = string.gsub(mapped, "%D", "")
            if clean ~= "" then return "rbxassetid://" .. clean end
        else return mapped end
    end
    if string.find(id, "rbxassetid://") then return id end
    local clean = string.gsub(id, "%D", "")
    if clean ~= "" then return "rbxassetid://" .. clean end
    return ""
end

-- Parent Setup
local success, parent = pcall(function() return gethui and gethui() or game:GetService("CoreGui") end)
if not success then parent = LP:WaitForChild("PlayerGui", 15) end

-- Clean up old instances
for _, name in ipairs({"KazeUIMain", "KazeUINotif", "KazeUIOpen"}) do
    for _, child in ipairs(parent:GetChildren()) do
        if child.Name == name then child:Destroy() end
    end
end

local MainGui = Instance.new("ScreenGui")
MainGui.Name = "KazeUIMain"
MainGui.ResetOnSpawn = false
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MainGui.DisplayOrder = 10
MainGui.IgnoreGuiInset = true
MainGui.Parent = parent

local NotifGui = Instance.new("ScreenGui")
NotifGui.Name = "KazeUINotif"
NotifGui.ResetOnSpawn = false
NotifGui.DisplayOrder = 100
NotifGui.IgnoreGuiInset = true
NotifGui.Parent = parent

local OpenGui = Instance.new("ScreenGui")
OpenGui.Name = "KazeUIOpen"
OpenGui.ResetOnSpawn = false
OpenGui.DisplayOrder = 20
OpenGui.IgnoreGuiInset = true
OpenGui.Parent = parent

-- Fixed Scale (No blurriness)
local Scale = Instance.new("UIScale")
Scale.Scale = 1 -- Fixed scale for crisp text
Scale.Parent = MainGui

local NotifScale = Instance.new("UIScale")
NotifScale.Scale = 1
NotifScale.Parent = NotifGui

local OpenScale = Instance.new("UIScale")
OpenScale.Scale = 1
OpenScale.Parent = OpenGui

-- ============================================================
-- NOTIFICATION SYSTEM (From testproject)
-- ============================================================
local NotifContainer = Instance.new("Frame")
NotifContainer.Size = UDim2.new(0, 320, 1, 0)
NotifContainer.Position = UDim2.new(1, -340, 0, 0)
NotifContainer.BackgroundTransparency = 1
NotifContainer.Parent = NotifGui

local NotifLayout = Instance.new("UIListLayout", NotifContainer)
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.Padding = UDim.new(0, 10)

local NotifPadding = Instance.new("UIPadding", NotifContainer)
NotifPadding.PaddingBottom = UDim.new(0, 20)

function KazeUI:Notify(config)
    config = config or {}
    local title = tostring(config.Title or "Notification")
    local content = tostring(config.Content or "")
    local duration = tonumber(config.Duration) or 3
    local icon = config.Icon and GetIcon(config.Icon) or ""
    
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 0)
    holder.BackgroundTransparency = 1
    holder.ClipsDescendants = true
    holder.Parent = NotifContainer
    
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -10, 0, 60) -- Base height
    card.Position = UDim2.new(1.2, 0, 0, 0)
    card.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    card.BorderSizePixel = 0
    card.Parent = holder
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    
    local stroke = Instance.new("UIStroke", card)
    stroke.Color = Color3.fromRGB(40, 40, 55)
    stroke.Thickness = 1
    
    -- Icon
    if icon ~= "" then
        local img = Instance.new("ImageLabel")
        img.Size = UDim2.fromOffset(24, 24)
        img.Position = UDim2.fromOffset(12, 12)
        img.BackgroundTransparency = 1
        img.Image = icon
        img.ImageColor3 = KazeUI.Theme.Accent
        img.Parent = card
    end
    
    local textOffset = icon ~= "" and 44 or 12
    
    -- Title
    local tLabel = Instance.new("TextLabel")
    tLabel.Size = UDim2.new(1, -textOffset - 10, 0, 18)
    tLabel.Position = UDim2.fromOffset(textOffset, 8)
    tLabel.BackgroundTransparency = 1
    tLabel.Text = title
    tLabel.Font = Enum.Font.GothamBold
    tLabel.TextSize = 13
    tLabel.TextColor3 = KazeUI.Theme.Text
    tLabel.TextXAlignment = Enum.TextXAlignment.Left
    tLabel.Parent = card
    
    -- Content
    local cLabel = Instance.new("TextLabel")
    cLabel.Size = UDim2.new(1, -textOffset - 10, 0, 30)
    cLabel.Position = UDim2.fromOffset(textOffset, 26)
    cLabel.BackgroundTransparency = 1
    cLabel.Text = content
    cLabel.Font = Enum.Font.Gotham
    cLabel.TextSize = 12
    cLabel.TextColor3 = KazeUI.Theme.MutedText
    cLabel.TextXAlignment = Enum.TextXAlignment.Left
    cLabel.TextWrapped = true
    cLabel.Parent = card
    
    -- Progress Bar
    local pTrack = Instance.new("Frame")
    pTrack.Size = UDim2.new(1, -20, 0, 2)
    pTrack.Position = UDim2.new(0, 10, 1, -6)
    pTrack.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    pTrack.BorderSizePixel = 0
    pTrack.Parent = card
    Instance.new("UICorner", pTrack).CornerRadius = UDim.new(1, 0)
    
    local pBar = Instance.new("Frame")
    pBar.Size = UDim2.new(1, 0, 1, 0)
    pBar.BackgroundColor3 = KazeUI.Theme.Accent
    pBar.BorderSizePixel = 0
    pBar.Parent = pTrack
    Instance.new("UICorner", pBar).CornerRadius = UDim.new(1, 0)
    
    -- Animation In
    local targetHeight = math.max(60, 34 + cLabel.TextBounds.Y + 10)
    card.Size = UDim2.new(1, -10, 0, targetHeight)
    holder.Size = UDim2.new(1, 0, 0, targetHeight + 10)
    
    TweenService:Create(holder, TWEEN_SPRING, {Size = UDim2.new(1, 0, 0, targetHeight + 10)}):Play()
    TweenService:Create(card, TWEEN_SPRING, {Position = UDim2.new(0, 5, 0, 0)}):Play()
    TweenService:Create(pBar, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)}):Play()
    
    local dismissed = false
    local function dismiss()
        if dismissed then return end
        dismissed = true
        TweenService:Create(card, TWEEN_FAST, {Position = UDim2.new(1.2, 0, 0, 0)}):Play()
        task.delay(0.2, function()
            TweenService:Create(holder, TWEEN_FAST, {Size = UDim2.new(1, 0, 0, 0)}):Play()
            task.delay(0.2, function() holder:Destroy() end)
        end)
    end
    
    task.delay(duration, dismiss)
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromScale(1, 1)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = card
    btn.MouseButton1Click:Connect(dismiss)
end

-- ============================================================
-- MAIN LIBRARY
-- ============================================================

function KazeUI:CreateWindow(config)
    config = config or {}
    local title = config.Title or "Kaze UI"
    local author = config.Author or "User"
    local version = config.Version or "1.0"
    local size = config.Size or UDim2.fromOffset(700, 450)
    local icon = GetIcon(config.Icon or "home")
    local hidableTab = config.HidableTab or false
    
    -- Window Frame
    local window = Instance.new("Frame")
    window.Name = "Window"
    window.Size = size
    window.Position = UDim2.fromScale(0.5, 0.5)
    window.AnchorPoint = Vector2.new(0.5, 0.5)
    window.BackgroundColor3 = KazeUI.Theme.Background
    window.BorderSizePixel = 0
    window.Parent = MainGui
    window.Visible = false -- Hidden for intro
    Instance.new("UICorner", window).CornerRadius = UDim.new(0, 12)
    
    local wStroke = Instance.new("UIStroke", window)
    wStroke.Color = KazeUI.Theme.Border
    wStroke.Thickness = 1
    
    -- TopBar
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 44)
    topBar.BackgroundColor3 = KazeUI.Theme.TopBar
    topBar.BorderSizePixel = 0
    topBar.Parent = window
    -- TopBar corners handled by clip or just top corners? Simplification: Parent clips.
    window.ClipsDescendants = true
    
    -- Drag Logic
    local dragging, dragStart, startPos
    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = window.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    -- Title / Logo
    if icon ~= "" then
        local logo = Instance.new("ImageLabel")
        logo.Size = UDim2.fromOffset(24, 24)
        logo.Position = UDim2.fromOffset(12, 10)
        logo.BackgroundTransparency = 1
        logo.Image = icon
        logo.ImageColor3 = KazeUI.Theme.Accent
        logo.Parent = topBar
    end
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(0, 200, 1, 0)
    titleLabel.Position = UDim2.fromOffset(icon ~= "" and 44 or 12, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 14
    titleLabel.TextColor3 = KazeUI.Theme.Text
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = topBar
    
    -- Dots
    local function makeDot(color, offset, callback)
        local d = Instance.new("TextButton")
        d.Size = UDim2.fromOffset(12, 12)
        d.Position = UDim2.new(1, offset, 0.5, -6)
        d.BackgroundColor3 = color
        d.Text = ""
        d.Parent = topBar
        Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
        d.MouseButton1Click:Connect(callback)
        return d
    end
    
    local isMinimized = false
    local normalSize = size
    
    makeDot(Color3.fromRGB(255, 95, 86), -20, function() -- Close
        TweenService:Create(window, TWEEN_FAST, {Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 0)}):Play()
        task.delay(0.2, function() window.Visible = false; openBtn.Visible = true end)
    end)
    
    makeDot(Color3.fromRGB(255, 189, 46), -40, function() -- Minimize
        if isMinimized then
            isMinimized = false
            TweenService:Create(window, TWEEN_SPRING, {Size = normalSize}):Play()
        else
            isMinimized = true
            normalSize = window.Size
            TweenService:Create(window, TWEEN_SPRING, {Size = UDim2.new(normalSize.X.Scale, normalSize.X.Offset, 0, 44)}):Play()
        end
    end)
    
    makeDot(Color3.fromRGB(39, 201, 63), -60, function() -- Maximize (Toggle Fullscreen-ish)
        if window.Size == UDim2.fromScale(0.95, 0.95) then
            TweenService:Create(window, TWEEN_SMOOTH, {Size = normalSize, Position = UDim2.fromScale(0.5, 0.5)}):Play()
        else
            normalSize = window.Size
            TweenService:Create(window, TWEEN_SMOOTH, {Size = UDim2.fromScale(0.95, 0.95), Position = UDim2.fromScale(0.5, 0.5)}):Play()
        end
    end)
    
    -- Body Layout
    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 1, -44)
    body.Position = UDim2.fromOffset(0, 44)
    body.BackgroundTransparency = 1
    body.Parent = window
    
    -- Sidebar
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 160, 1, 0)
    sidebar.BackgroundColor3 = KazeUI.Theme.Background -- Same as bg usually, or slightly diff
    sidebar.BorderSizePixel = 0
    sidebar.Parent = body
    
    local tabList = Instance.new("ScrollingFrame")
    tabList.Size = UDim2.new(1, -10, 1, -10)
    tabList.Position = UDim2.fromOffset(5, 5)
    tabList.BackgroundTransparency = 1
    tabList.ScrollBarThickness = 0
    tabList.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabList.Parent = sidebar
    
    local tabLayout = Instance.new("UIListLayout", tabList)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 4)
    
    -- Content Area
    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -160, 1, 0)
    contentArea.Position = UDim2.fromOffset(160, 0)
    contentArea.BackgroundTransparency = 1
    contentArea.Parent = body
    
    -- Open Button
    local openBtn = Instance.new("TextButton")
    openBtn.Size = (config.OpenButton and config.OpenButton.Size) or UDim2.fromOffset(50, 50)
    openBtn.Position = UDim2.fromOffset(20, 80)
    openBtn.BackgroundColor3 = KazeUI.Theme.TopBar
    openBtn.Text = ""
    openBtn.Visible = false
    openBtn.Parent = OpenGui
    local obCorner = Instance.new("UICorner", openBtn)
    if config.OpenButton and config.OpenButton.Shape == "square" then
        obCorner.CornerRadius = UDim.new(0, 12)
    else
        obCorner.CornerRadius = UDim.new(1, 0)
    end
    
    local obStroke = Instance.new("UIStroke", openBtn)
    obStroke.Color = KazeUI.Theme.Accent
    obStroke.Thickness = 2
    
    local obIcon = Instance.new("ImageLabel")
    obIcon.Size = UDim2.fromScale(0.6, 0.6)
    obIcon.Position = UDim2.fromScale(0.2, 0.2)
    obIcon.BackgroundTransparency = 1
    obIcon.Image = (config.OpenButton and GetIcon(config.OpenButton.Icon)) or icon
    obIcon.ImageColor3 = KazeUI.Theme.Text
    obIcon.Parent = openBtn
    
    openBtn.MouseButton1Click:Connect(function()
        window.Visible = true
        window.Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 0)
        TweenService:Create(window, TWEEN_SPRING, {Size = size}):Play()
        if config.OpenButton and config.OpenButton.Hidable == false then
            -- Keep visible
        else
            openBtn.Visible = false
        end
    end)
    
    -- Intro Animation
    task.spawn(function()
        task.wait(0.5)
        window.Visible = true
        window.Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 0)
        TweenService:Create(window, TWEEN_SPRING, {Size = size}):Play()
        
        -- Welcome Popup logic could go here
        if config.PopupTitle then
            task.wait(0.5)
            KazeUI:Notify({Title = config.PopupTitle, Content = config.PopupContent or "Welcome!", Duration = 4})
        end
    end)

    -- Window API
    local WindowAPI = {}
    
    function WindowAPI:Notify(cfg) KazeUI:Notify(cfg) end
    function WindowAPI:Minimize() 
        isMinimized = true; normalSize = window.Size
        TweenService:Create(window, TWEEN_SPRING, {Size = UDim2.new(normalSize.X.Scale, normalSize.X.Offset, 0, 44)}):Play()
    end
    function WindowAPI:Show() 
        isMinimized = false
        TweenService:Create(window, TWEEN_SPRING, {Size = normalSize}):Play()
    end
    function WindowAPI:Toggle()
        if window.Visible then window.Visible = false; openBtn.Visible = true
        else window.Visible = true; openBtn.Visible = false end
    end
    function WindowAPI:Maximize()
         if window.Size == UDim2.fromScale(0.95, 0.95) then
            TweenService:Create(window, TWEEN_SMOOTH, {Size = normalSize, Position = UDim2.fromScale(0.5, 0.5)}):Play()
        else
            normalSize = window.Size
            TweenService:Create(window, TWEEN_SMOOTH, {Size = UDim2.fromScale(0.95, 0.95), Position = UDim2.fromScale(0.5, 0.5)}):Play()
        end
    end
    
    -- Card System (Simplified implementation based on request)
    function WindowAPI:Card(cfg)
        cfg = cfg or {}
        local cardGui = Instance.new("ScreenGui")
        cardGui.Parent = parent
        cardGui.DisplayOrder = 200
        
        local dim = Instance.new("Frame")
        dim.Size = UDim2.fromScale(1, 1)
        dim.BackgroundColor3 = Color3.new(0, 0, 0)
        dim.BackgroundTransparency = 0.4
        dim.Parent = cardGui
        
        local frame = Instance.new("Frame")
        frame.Size = UDim2.fromOffset(360, 200)
        frame.Position = UDim2.fromScale(0.5, 0.5)
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.BackgroundColor3 = KazeUI.Theme.TopBar
        frame.Parent = dim
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)
        local fStroke = Instance.new("UIStroke", frame)
        fStroke.Color = KazeUI.Theme.Accent
        
        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -20, 0, 40)
        title.Position = UDim2.fromOffset(10, 10)
        title.BackgroundTransparency = 1
        title.Text = cfg.Title or "Card"
        title.Font = Enum.Font.GothamBold
        title.TextSize = 16
        title.TextColor3 = KazeUI.Theme.Text
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = frame
        
        local content = Instance.new("TextLabel")
        content.Size = UDim2.new(1, -20, 0, 60)
        content.Position = UDim2.fromOffset(10, 50)
        content.BackgroundTransparency = 1
        content.Text = cfg.Content or ""
        content.Font = Enum.Font.Gotham
        content.TextSize = 13
        content.TextColor3 = KazeUI.Theme.MutedText
        content.TextWrapped = true
        content.TextXAlignment = Enum.TextXAlignment.Left
        content.Parent = frame
        
        -- Items List (Simplified)
        if cfg.Items then
            local list = Instance.new("Frame")
            list.Size = UDim2.new(1, -20, 1, -120)
            list.Position = UDim2.fromOffset(10, 110)
            list.BackgroundTransparency = 1
            list.Parent = frame
            local lLayout = Instance.new("UIListLayout", list)
            lLayout.Padding = UDim.new(0, 5)
            
            for _, item in ipairs(cfg.Items) do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 30)
                row.BackgroundColor3 = KazeUI.Theme.Element
                row.Parent = list
                Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
                
                local iLabel = Instance.new("TextLabel")
                iLabel.Size = UDim2.new(1, -10, 1, 0)
                iLabel.Position = UDim2.fromOffset(10, 0)
                iLabel.BackgroundTransparency = 1
                iLabel.Text = item.Title .. " - " .. (item.Subtitle or "")
                iLabel.Font = Enum.Font.GothamMedium
                iLabel.TextSize = 12
                iLabel.TextColor3 = KazeUI.Theme.Text
                iLabel.TextXAlignment = Enum.TextXAlignment.Left
                iLabel.Parent = row
            end
        end
        
        -- Actions
        if cfg.Actions then
            local actFrame = Instance.new("Frame")
            actFrame.Size = UDim2.new(1, -20, 0, 30)
            actFrame.Position = UDim2.new(0, 10, 1, -40)
            actFrame.BackgroundTransparency = 1
            actFrame.Parent = frame
            local aLayout = Instance.new("UIListLayout", actFrame)
            aLayout.FillDirection = Enum.FillDirection.Horizontal
            aLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
            aLayout.Padding = UDim.new(0, 10)
            
            for _, act in ipairs(cfg.Actions) do
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(0, 80, 1, 0)
                btn.BackgroundColor3 = act.Color or KazeUI.Theme.Element
                btn.Text = act.Name
                btn.Font = Enum.Font.GothamBold
                btn.TextSize = 12
                btn.TextColor3 = Color3.new(1, 1, 1)
                btn.Parent = actFrame
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
                
                btn.MouseButton1Click:Connect(function()
                    if act.Callback then act.Callback() end
                    cardGui:Destroy()
                end)
            end
        else
             local closeBtn = Instance.new("TextButton")
             closeBtn.Size = UDim2.new(0, 80, 0, 30)
             closeBtn.Position = UDim2.new(1, -90, 1, -40)
             closeBtn.BackgroundColor3 = KazeUI.Theme.Element
             closeBtn.Text = "Close"
             closeBtn.Font = Enum.Font.GothamBold
             closeBtn.TextSize = 12
             closeBtn.TextColor3 = KazeUI.Theme.Text
             closeBtn.Parent = frame
             Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
             closeBtn.MouseButton1Click:Connect(function() cardGui:Destroy() end)
        end
        
        dim.MouseButton1Click:Connect(function() cardGui:Destroy() end)
    end

    -- Tab System
    local tabs = {}
    local selectedTab = nil
    
    function WindowAPI:CreateTab(tabConfig)
        if type(tabConfig) == "string" then tabConfig = {Title = tabConfig} end
        tabConfig = tabConfig or {}
        local tName = tabConfig.Title or "Tab"
        local tIcon = GetIcon(tabConfig.Icon or "circle")
        
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 36)
        btn.BackgroundColor3 = Color3.new(0, 0, 0) -- Transparent initially
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.Parent = tabList
        
        local bCorner = Instance.new("UICorner", btn)
        bCorner.CornerRadius = UDim.new(0, 8)
        
        if tIcon ~= "" then
            local img = Instance.new("ImageLabel")
            img.Size = UDim2.fromOffset(18, 18)
            img.Position = UDim2.fromOffset(10, 9)
            img.BackgroundTransparency = 1
            img.Image = tIcon
            img.ImageColor3 = KazeUI.Theme.MutedText
            img.Parent = btn
        end
        
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -40, 1, 0)
        lbl.Position = UDim2.fromOffset(tIcon ~= "" and 34 or 10, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = tName
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 13
        lbl.TextColor3 = KazeUI.Theme.MutedText
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = btn
        
        -- Page Container
        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.new(1, -20, 1, -20)
        page.Position = UDim2.fromOffset(10, 10)
        page.BackgroundTransparency = 1
        page.ScrollBarThickness = 4
        page.ScrollBarImageColor3 = KazeUI.Theme.Element
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = contentArea
        
        local pageLayout = Instance.new("UIListLayout", page)
        pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
        pageLayout.Padding = UDim.new(0, 8)
        
        -- SubTab Container (Hidden by default)
        local subTabBar = Instance.new("Frame")
        subTabBar.Size = UDim2.new(1, 0, 0, 40)
        subTabBar.BackgroundTransparency = 1
        subTabBar.Visible = false
        subTabBar.LayoutOrder = -1
        subTabBar.Parent = page
        
        local subScroll = Instance.new("ScrollingFrame")
        subScroll.Size = UDim2.new(1, 0, 1, 0)
        subScroll.BackgroundTransparency = 1
        subScroll.ScrollBarThickness = 0
        subScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        subScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
        subScroll.Parent = subTabBar
        
        local subLayout = Instance.new("UIListLayout", subScroll)
        subLayout.FillDirection = Enum.FillDirection.Horizontal
        subLayout.Padding = UDim.new(0, 5)
        subLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        
        -- SubTab Indicator
        local subIndicator = Instance.new("Frame")
        subIndicator.Size = UDim2.fromOffset(0, 24)
        subIndicator.BackgroundColor3 = KazeUI.Theme.Element
        subIndicator.BorderSizePixel = 0
        subIndicator.Visible = false
        subIndicator.ZIndex = 0
        subIndicator.Parent = subScroll
        Instance.new("UICorner", subIndicator).CornerRadius = UDim.new(0, 6)
        
        local tabObj = {
            Button = btn,
            Page = page,
            Label = lbl,
            Icon = tIcon ~= "" and btn:FindFirstChildOfClass("ImageLabel") or nil,
            SubTabBar = subTabBar,
            SubTabs = {},
            Elements = {} -- For direct tab elements
        }
        table.insert(tabs, tabObj)
        
        local function selectTab()
            if selectedTab == tabObj then return end
            if selectedTab then
                selectedTab.Page.Visible = false
                selectedTab.Button.BackgroundTransparency = 1
                selectedTab.Label.TextColor3 = KazeUI.Theme.MutedText
                if selectedTab.Icon then selectedTab.Icon.ImageColor3 = KazeUI.Theme.MutedText end
            end
            selectedTab = tabObj
            page.Visible = true
            btn.BackgroundTransparency = 0
            btn.BackgroundColor3 = KazeUI.Theme.Element
            lbl.TextColor3 = KazeUI.Theme.Text
            if tabObj.Icon then tabObj.Icon.ImageColor3 = KazeUI.Theme.Accent end
        end
        
        btn.MouseButton1Click:Connect(selectTab)
        if #tabs == 1 then selectTab() end
        
        -- Tab API
        local TabAPI = {}
        
        -- Helper to add elements to a container (Page or SubTab Page)
        local function AddElement(container, elementType, elementConfig)
            elementConfig = elementConfig or {}
            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, 0, 0, 38)
            holder.BackgroundTransparency = 1
            holder.Parent = container
            
            local layoutOrder = #container:GetChildren()
            holder.LayoutOrder = layoutOrder
            
            if elementType == "Section" then
                holder.Size = UDim2.new(1, 0, 0, 24)
                local secLbl = Instance.new("TextLabel")
                secLbl.Size = UDim2.new(1, 0, 1, 0)
                secLbl.BackgroundTransparency = 1
                secLbl.Text = elementConfig.Title or elementConfig[1] or "Section"
                secLbl.Font = Enum.Font.GothamBold
                secLbl.TextSize = 12
                secLbl.TextColor3 = KazeUI.Theme.MutedText
                secLbl.TextXAlignment = Enum.TextXAlignment.Left
                secLbl.Parent = holder
                return
            end
            
            local box = Instance.new("Frame")
            box.Size = UDim2.new(1, 0, 1, 0)
            box.BackgroundColor3 = KazeUI.Theme.Element
            box.Parent = holder
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            
            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(0.5, -10, 1, 0)
            titleLbl.Position = UDim2.fromOffset(10, 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Text = elementConfig.Title or elementType
            titleLbl.Font = Enum.Font.GothamMedium
            titleLbl.TextSize = 13
            titleLbl.TextColor3 = KazeUI.Theme.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.Parent = box
            
            if elementConfig.Description then
                titleLbl.Size = UDim2.new(0.5, -10, 0.5, 0)
                local descLbl = Instance.new("TextLabel")
                descLbl.Size = UDim2.new(0.5, -10, 0.5, 0)
                descLbl.Position = UDim2.new(0, 10, 0.5, 0)
                descLbl.BackgroundTransparency = 1
                descLbl.Text = elementConfig.Description
                descLbl.Font = Enum.Font.Gotham
                descLbl.TextSize = 11
                descLbl.TextColor3 = KazeUI.Theme.MutedText
                descLbl.TextXAlignment = Enum.TextXAlignment.Left
                descLbl.Parent = box
            end
            
            -- Element Logic
            if elementType == "Button" then
                local btnEl = Instance.new("TextButton")
                btnEl.Size = UDim2.new(0, 60, 0, 24)
                btnEl.Position = UDim2.new(1, -70, 0.5, -12)
                btnEl.BackgroundColor3 = KazeUI.Theme.Accent
                btnEl.Text = "Fire"
                btnEl.Font = Enum.Font.GothamBold
                btnEl.TextSize = 11
                btnEl.TextColor3 = Color3.new(1, 1, 1)
                btnEl.Parent = box
                Instance.new("UICorner", btnEl).CornerRadius = UDim.new(0, 4)
                btnEl.MouseButton1Click:Connect(function()
                    if elementConfig.Callback then elementConfig.Callback() end
                end)
                
            elseif elementType == "Toggle" then
                local state = elementConfig.Default or false
                local tog = Instance.new("Frame")
                tog.Size = UDim2.fromOffset(36, 20)
                tog.Position = UDim2.new(1, -46, 0.5, -10)
                tog.BackgroundColor3 = state and KazeUI.Theme.Accent or Color3.fromRGB(60, 60, 70)
                tog.Parent = box
                Instance.new("UICorner", tog).CornerRadius = UDim.new(1, 0)
                
                local knob = Instance.new("Frame")
                knob.Size = UDim2.fromOffset(16, 16)
                knob.Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
                knob.BackgroundColor3 = Color3.new(1, 1, 1)
                knob.Parent = tog
                Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
                
                local function update(v)
                    state = v
                    TweenService:Create(tog, TWEEN_FAST, {BackgroundColor3 = state and KazeUI.Theme.Accent or Color3.fromRGB(60, 60, 70)}):Play()
                    TweenService:Create(knob, TWEEN_FAST, {Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)}):Play()
                    if elementConfig.Callback then elementConfig.Callback(state) end
                end
                
                local click = Instance.new("TextButton")
                click.Size = UDim2.fromScale(1, 1)
                click.BackgroundTransparency = 1
                click.Text = ""
                click.Parent = box
                click.MouseButton1Click:Connect(function() update(not state) end)
                
                if elementConfig.Flag then KazeUI.Flags[elementConfig.Flag] = {Get = function() return state end, Set = update} end

            elseif elementType == "Slider" then
                local min = elementConfig.Min or 0
                local max = elementConfig.Max or 100
                local default = elementConfig.Default or min
                local val = default
                
                local track = Instance.new("Frame")
                track.Size = UDim2.new(0.4, 0, 0, 4)
                track.Position = UDim2.new(0.5, 0, 0.5, -2)
                track.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
                track.Parent = box
                Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
                
                local fill = Instance.new("Frame")
                fill.Size = UDim2.new((val-min)/(max-min), 0, 1, 0)
                fill.BackgroundColor3 = KazeUI.Theme.Accent
                fill.Parent = track
                Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
                
                local knob = Instance.new("Frame")
                knob.Size = UDim2.fromOffset(12, 12)
                knob.Position = UDim2.new((val-min)/(max-min), -6, 0.5, -6)
                knob.BackgroundColor3 = Color3.new(1, 1, 1)
                knob.Parent = track
                Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
                
                local valLbl = Instance.new("TextLabel")
                valLbl.Size = UDim2.new(0, 40, 1, 0)
                valLbl.Position = UDim2.new(1, -50, 0, 0)
                valLbl.BackgroundTransparency = 1
                valLbl.Text = tostring(val)
                valLbl.Font = Enum.Font.GothamBold
                valLbl.TextSize = 12
                valLbl.TextColor3 = KazeUI.Theme.Accent
                valLbl.TextXAlignment = Enum.TextXAlignment.Right
                valLbl.Parent = box
                
                local dragging = false
                track.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end end)
                UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
                UIS.InputChanged:Connect(function(i)
                    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
                        local pct = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                        val = math.floor(min + (max - min) * pct)
                        fill.Size = UDim2.new(pct, 0, 1, 0)
                        knob.Position = UDim2.new(pct, -6, 0.5, -6)
                        valLbl.Text = tostring(val)
                        if elementConfig.Callback then elementConfig.Callback(val) end
                    end
                end)
                
            elseif elementType == "Dropdown" then
                local opts = elementConfig.Options or {}
                local selected = elementConfig.Default or (opts[1] or "...")
                local open = false
                
                local mainBtn = Instance.new("TextButton")
                mainBtn.Size = UDim2.new(0.4, 0, 0, 24)
                mainBtn.Position = UDim2.new(0.55, 0, 0.5, -12)
                mainBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
                mainBtn.Text = tostring(selected)
                mainBtn.Font = Enum.Font.Gotham
                mainBtn.TextSize = 12
                mainBtn.TextColor3 = KazeUI.Theme.Text
                mainBtn.Parent = box
                Instance.new("UICorner", mainBtn).CornerRadius = UDim.new(0, 4)
                
                local listFrame = Instance.new("Frame")
                listFrame.Size = UDim2.new(0.4, 0, 0, 0)
                listFrame.Position = UDim2.new(0.55, 0, 1, 2)
                listFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
                listFrame.ClipsDescendants = true
                listFrame.Visible = false
                listFrame.ZIndex = 10
                listFrame.Parent = box -- Parent to box so it overlays
                
                local lLayout = Instance.new("UIListLayout", listFrame)
                lLayout.Padding = UDim.new(0, 2)
                
                for _, opt in ipairs(opts) do
                    local optBtn = Instance.new("TextButton")
                    optBtn.Size = UDim2.new(1, 0, 0, 24)
                    optBtn.BackgroundColor3 = Color3.new(0, 0, 0)
                    optBtn.BackgroundTransparency = 1
                    optBtn.Text = "  " .. tostring(opt)
                    optBtn.Font = Enum.Font.Gotham
                    optBtn.TextSize = 12
                    optBtn.TextColor3 = KazeUI.Theme.MutedText
                    optBtn.TextXAlignment = Enum.TextXAlignment.Left
                    optBtn.Parent = listFrame
                    optBtn.MouseButton1Click:Connect(function()
                        selected = opt
                        mainBtn.Text = tostring(opt)
                        open = false
                        listFrame.Visible = false
                        listFrame.Size = UDim2.new(0.4, 0, 0, 0)
                        if elementConfig.Callback then elementConfig.Callback(opt) end
                    end)
                end
                
                mainBtn.MouseButton1Click:Connect(function()
                    open = not open
                    listFrame.Visible = open
                    if open then
                        listFrame.Size = UDim2.new(0.4, 0, 0, #opts * 26)
                    else
                        listFrame.Size = UDim2.new(0.4, 0, 0, 0)
                    end
                end)

            elseif elementType == "ColorPicker" then
                 local color = elementConfig.Default or Color3.new(1, 1, 1)
                 local preview = Instance.new("Frame")
                 preview.Size = UDim2.fromOffset(24, 24)
                 preview.Position = UDim2.new(1, -34, 0.5, -12)
                 preview.BackgroundColor3 = color
                 preview.Parent = box
                 Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 4)
                 
                 local btn = Instance.new("TextButton")
                 btn.Size = UDim2.fromScale(1, 1)
                 btn.BackgroundTransparency = 1
                 btn.Text = ""
                 btn.Parent = preview
                 btn.MouseButton1Click:Connect(function()
                     -- Simple random color for demo purposes if full picker isn't implemented
                     -- In a real scenario, this would open a full picker GUI
                     local r, g, b = math.random(), math.random(), math.random()
                     local newCol = Color3.new(r, g, b)
                     preview.BackgroundColor3 = newCol
                     if elementConfig.Callback then elementConfig.Callback(newCol) end
                 end)
                 
            elseif elementType == "TextBox" then
                 local tb = Instance.new("TextBox")
                 tb.Size = UDim2.new(0.4, 0, 0, 24)
                 tb.Position = UDim2.new(0.55, 0, 0.5, -12)
                 tb.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
                 tb.Text = elementConfig.Default or ""
                 tb.PlaceholderText = elementConfig.Placeholder or "Type..."
                 tb.Font = Enum.Font.Gotham
                 tb.TextSize = 12
                 tb.TextColor3 = KazeUI.Theme.Text
                 tb.Parent = box
                 Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 4)
                 tb.FocusLost:Connect(function()
                     if elementConfig.Callback then elementConfig.Callback(tb.Text) end
                 end)
            end
        end
        
        -- Attach methods to TabAPI
        function TabAPI:Section(t) AddElement(page, "Section", {Title = t}) end
        function TabAPI:Toggle(c) AddElement(page, "Toggle", c) end
        function TabAPI:Slider(c) AddElement(page, "Slider", c) end
        function TabAPI:Button(c) AddElement(page, "Button", c) end
        function TabAPI:Dropdown(c) AddElement(page, "Dropdown", c) end
        function TabAPI:ColorPicker(c) AddElement(page, "ColorPicker", c) end
        function TabAPI:TextBox(c) AddElement(page, "TextBox", c) end
        
        -- SubTab System
        function TabAPI:CreateSubTab(subConfig)
            subConfig = subConfig or {}
            local sName = subConfig.Title or "Sub"
            local sIcon = GetIcon(subConfig.Icon or "")
            
            subTabBar.Visible = true
            
            local sBtn = Instance.new("TextButton")
            sBtn.Size = UDim2.new(0, 100, 0, 30)
            sBtn.BackgroundColor3 = Color3.new(0, 0, 0)
            sBtn.BackgroundTransparency = 1
            sBtn.Text = ""
            sBtn.ZIndex = 2
            sBtn.Parent = subScroll
            
            if sIcon ~= "" then
                local img = Instance.new("ImageLabel")
                img.Size = UDim2.fromOffset(14, 14)
                img.Position = UDim2.fromOffset(8, 8)
                img.BackgroundTransparency = 1
                img.Image = sIcon
                img.ImageColor3 = KazeUI.Theme.MutedText
                img.Parent = sBtn
            end
            
            local sLbl = Instance.new("TextLabel")
            sLbl.Size = UDim2.new(1, -30, 1, 0)
            sLbl.Position = UDim2.fromOffset(sIcon ~= "" and 26 or 10, 0)
            sLbl.BackgroundTransparency = 1
            sLbl.Text = sName
            sLbl.Font = Enum.Font.GothamMedium
            sLbl.TextSize = 12
            sLbl.TextColor3 = KazeUI.Theme.MutedText
            sLbl.Parent = sBtn
            
            -- Sub Page
            local sPage = Instance.new("Frame")
            sPage.Size = UDim2.new(1, 0, 0, 0)
            sPage.AutomaticSize = Enum.AutomaticSize.Y
            sPage.BackgroundTransparency = 1
            sPage.Visible = false
            sPage.Parent = page
            
            local sLayout = Instance.new("UIListLayout", sPage)
            sLayout.Padding = UDim.new(0, 8)
            
            local subObj = { Button = sBtn, Page = sPage, Label = sLbl }
            table.insert(tabObj.SubTabs, subObj)
            
            local function selectSub()
                -- Move Indicator
                subIndicator.Visible = true
                subIndicator.Size = UDim2.fromOffset(sBtn.AbsoluteSize.X, 24)
                subIndicator.Position = UDim2.fromOffset(sBtn.AbsolutePosition.X - subScroll.AbsolutePosition.X, 3)
                
                for _, st in ipairs(tabObj.SubTabs) do
                    st.Page.Visible = false
                    st.Label.TextColor3 = KazeUI.Theme.MutedText
                    st.Button.BackgroundTransparency = 1
                end
                sPage.Visible = true
                sLbl.TextColor3 = KazeUI.Theme.Text
                -- sBtn.BackgroundTransparency = 0 -- Optional highlight
            end
            
            sBtn.MouseButton1Click:Connect(selectSub)
            if subConfig.Default or #tabObj.SubTabs == 1 then 
                task.defer(selectSub) -- Defer to ensure sizes are calculated
            end
            
            -- SubTab API
            local SubAPI = {}
            function SubAPI:Section(t) AddElement(sPage, "Section", {Title = t}) end
            function SubAPI:Toggle(c) AddElement(sPage, "Toggle", c) end
            function SubAPI:Slider(c) AddElement(sPage, "Slider", c) end
            function SubAPI:Button(c) AddElement(sPage, "Button", c) end
            function SubAPI:Dropdown(c) AddElement(sPage, "Dropdown", c) end
            function SubAPI:ColorPicker(c) AddElement(sPage, "ColorPicker", c) end
            function SubAPI:TextBox(c) AddElement(sPage, "TextBox", c) end
            
            return SubAPI
        end
        
        return TabAPI
    end
    
    return WindowAPI
end

return KazeUI
