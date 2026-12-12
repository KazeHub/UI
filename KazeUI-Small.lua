--[[
    Kaze UI Small
    A compact, self-contained Roblox UI library. Not a trimmed copy of the
    big KazeUI library -- this is its own small implementation: one window,
    no tabs, just a vertical list of elements. Supports Button, Toggle,
    Slider, Dropdown, Keybind, ColorPicker, and Notify.

    Usage:
        local KazeUI = loadstring(game:HttpGet("..."))()
        local Window = KazeUI:CreateWindow({ Title = "KAZE UI" })
        Window:Button({ Title = "Trigger", Callback = function() end })
]]

local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local KazeUI = {}
KazeUI.__index = KazeUI
KazeUI.Accent = Color3.fromRGB(59, 130, 246)

local FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SPRING = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

--------------------------------------------------
-- small shared helpers
--------------------------------------------------

local function New(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then inst[k] = v end
    end
    for _, c in ipairs(children or {}) do c.Parent = inst end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end

local function Corner(radius, parent)
    return New("UICorner", { CornerRadius = UDim.new(0, radius), Parent = parent })
end

local function Stroke(parent, thickness, color, transparency)
    return New("UIStroke", {
        Thickness = thickness or 1,
        Color = color or Color3.fromRGB(255, 255, 255),
        Transparency = transparency or 0.8,
        Parent = parent,
    })
end

local function MakeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function Row(parent, order)
    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Color3.fromRGB(21, 21, 29),
        BorderSizePixel = 0,
        LayoutOrder = order,
        Parent = parent,
    })
    Corner(9, row)
    Stroke(row, 1, Color3.fromRGB(35, 35, 47), 0)
    return row
end

local function Label(parent, text, size, color)
    return New("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        Font = Enum.Font.GothamMedium,
        TextSize = size or 12,
        TextColor3 = color or Color3.fromRGB(232, 232, 238),
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        Parent = parent,
    })
end

--------------------------------------------------
-- CreateWindow
--------------------------------------------------

function KazeUI:CreateWindow(config)
    config = config or {}
    local self = setmetatable({}, KazeUI)

    local parent = (gethui and gethui()) or (game:GetService("CoreGui"))
    local ok = pcall(function() return parent.Name end)
    if not ok then parent = LP:WaitForChild("PlayerGui") end

    local ScreenGui = New("ScreenGui", {
        Name = "KazeUISmall",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = parent,
    })

    local Window = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(300, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.fromRGB(13, 13, 19),
        BorderSizePixel = 0,
        Parent = ScreenGui,
    })
    Corner(14, Window)
    local border = Stroke(Window, 1.5, Color3.new(1, 1, 1), 0)
    New("UIGradient", {
        Rotation = 135,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(59, 130, 246)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(139, 92, 246)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(236, 72, 153)),
        }),
        Parent = border,
    })

    -- top bar
    local Top = New("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1,
        Parent = Window,
    })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Color3.fromRGB(32, 32, 44), BorderSizePixel = 0, Parent = Top })
    New("TextLabel", {
        Text = "KAZE",
        Font = Enum.Font.GothamBlack,
        TextSize = 14,
        TextColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.fromOffset(60, 38),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Top,
    })
    New("TextLabel", {
        Text = tostring(config.Title or "UI"),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(107, 107, 122),
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(62, 0),
        Size = UDim2.fromOffset(150, 38),
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Top,
    })

    local dotColors = { Color3.fromRGB(46, 204, 113), Color3.fromRGB(241, 196, 15), Color3.fromRGB(231, 76, 60) }
    local Dots = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(44, 8),
        BackgroundTransparency = 1,
        Parent = Top,
    })
    local dotLayout = New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), Parent = Dots })
    local closeDot
    for i, c in ipairs(dotColors) do
        local dot = New("Frame", { Size = UDim2.fromOffset(8, 8), BackgroundColor3 = c, Parent = Dots })
        Corner(4, dot)
        if i == 3 then closeDot = dot end
    end

    MakeDraggable(Top, Window)

    local closeBtn = New("TextButton", { Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Text = "", Parent = closeDot })
    closeBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

    -- body
    local Body = New("Frame", {
        Position = UDim2.fromOffset(0, 38),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = Window,
    })
    local bodyList = New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = Body })
    New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = Body })

    self._ScreenGui = ScreenGui
    self._Window = Window
    self._Body = Body
    self._Order = 0

    -- notifications, stacked bottom-right
    self._NotifHolder = New("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.fromOffset(260, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = ScreenGui,
    })
    New("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), Parent = self._NotifHolder })

    return self
end

local function nextOrder(self)
    self._Order = self._Order + 1
    return self._Order
end

--------------------------------------------------
-- Section (plain label divider)
--------------------------------------------------

function KazeUI:Section(text)
    New("TextLabel", {
        Text = string.upper(tostring(text)),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(107, 107, 122),
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
        LayoutOrder = nextOrder(self),
        Parent = self._Body,
    })
end

--------------------------------------------------
-- Button
--------------------------------------------------

function KazeUI:Button(config)
    config = config or {}
    local btn = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = self.Accent,
        BorderSizePixel = 0,
        Text = tostring(config.Title or "Button"),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1),
        AutoButtonColor = false,
        LayoutOrder = nextOrder(self),
        Parent = self._Body,
    })
    Corner(9, btn)
    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, FAST, { Size = UDim2.new(1, -6, 0, 35) }):Play()
        task.delay(0.1, function()
            TweenService:Create(btn, FAST, { Size = UDim2.new(1, 0, 0, 38) }):Play()
        end)
        if typeof(config.Callback) == "function" then task.spawn(config.Callback) end
    end)
    return btn
end

--------------------------------------------------
-- Toggle
--------------------------------------------------

function KazeUI:Toggle(config)
    config = config or {}
    local state = config.Default == true
    local row = Row(self._Body, nextOrder(self))
    Label(row, tostring(config.Title or "Toggle"))

    local sw = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(36, 20),
        BackgroundColor3 = state and self.Accent or Color3.fromRGB(35, 35, 47),
        Parent = row,
    })
    Corner(10, sw)
    local knob = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = sw,
    })
    Corner(8, knob)

    local function setState(newState, fire)
        state = newState and true or false
        TweenService:Create(sw, FAST, { BackgroundColor3 = state and self.Accent or Color3.fromRGB(35, 35, 47) }):Play()
        TweenService:Create(knob, SPRING, { Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) }):Play()
        if fire and typeof(config.Callback) == "function" then task.spawn(config.Callback, state) end
    end

    local btn = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row })
    btn.MouseButton1Click:Connect(function() setState(not state, true) end)
    return { SetValue = function(_, v) setState(v, true) end }
end

--------------------------------------------------
-- Slider
--------------------------------------------------

function KazeUI:Slider(config)
    config = config or {}
    local min, max = tonumber(config.Min) or 0, tonumber(config.Max) or 100
    local value = math.clamp(tonumber(config.Default) or min, min, max)

    local row = Row(self._Body, nextOrder(self))
    row.Size = UDim2.new(1, 0, 0, 50)
    Label(row, tostring(config.Title or "Slider"))
    local valLabel = New("TextLabel", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 4),
        Size = UDim2.fromOffset(40, 16),
        BackgroundTransparency = 1,
        Text = tostring(value),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = self.Accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = row,
    })

    local track = New("Frame", {
        Position = UDim2.fromOffset(10, 32),
        Size = UDim2.new(1, -20, 0, 4),
        BackgroundColor3 = Color3.fromRGB(35, 35, 47),
        BorderSizePixel = 0,
        Parent = row,
    })
    Corner(2, track)
    local pct = (value - min) / math.max(1e-6, (max - min))
    local fill = New("Frame", { Size = UDim2.new(pct, 0, 1, 0), BackgroundColor3 = self.Accent, BorderSizePixel = 0, Parent = track })
    Corner(2, fill)
    local knob = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(pct, 0, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = track,
    })
    Corner(6, knob)

    local dragging = false
    local function setFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        value = math.floor(min + rel * (max - min) + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        valLabel.Text = tostring(value)
        if typeof(config.Callback) == "function" then task.spawn(config.Callback, value) end
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return { SetValue = function(_, v) setFromX(track.AbsolutePosition.X + (v - min) / (max - min) * track.AbsoluteSize.X) end }
end

--------------------------------------------------
-- Dropdown
--------------------------------------------------

function KazeUI:Dropdown(config)
    config = config or {}
    local options = config.Options or {}
    local selected = config.Default or options[1] or ""
    local open = false

    -- `container` is what actually sits in the Body's list and what
    -- AutomaticSize measures. `header` is the fixed 40px row look; `panel`
    -- is a normal second child (not an absolutely-positioned overlay), so
    -- opening it grows `container`'s height for real -- which pushes every
    -- row below it down and lets the window's AutomaticSize see it too.
    local container = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = nextOrder(self),
        Parent = self._Body,
    })
    local containerList = New("UIListLayout", { Parent = container, Padding = UDim.new(0, 4) })

    local header = New("Frame", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Color3.fromRGB(21, 21, 29),
        BorderSizePixel = 0,
        LayoutOrder = 1,
        Parent = container,
    })
    Corner(9, header)
    Stroke(header, 1, Color3.fromRGB(35, 35, 47), 0)
    Label(header, tostring(config.Title or "Dropdown"))

    local valLabel = New("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -28, 0.5, 0),
        Size = UDim2.fromOffset(100, 20),
        BackgroundTransparency = 1,
        Text = tostring(selected),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(150, 150, 160),
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = header,
    })
    local arrow = New("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        BackgroundTransparency = 1,
        Text = "v",
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(150, 150, 160),
        Parent = header,
    })

    local panel = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(21, 21, 29),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = 2,
        Parent = container,
    })
    Corner(8, panel)
    Stroke(panel, 1, Color3.fromRGB(35, 35, 47), 0)
    New("UIListLayout", { Parent = panel, Padding = UDim.new(0, 2) })
    New("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), Parent = panel })

    for _, opt in ipairs(options) do
        local optBtn = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            Text = tostring(opt),
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextColor3 = Color3.fromRGB(200, 200, 210),
            Parent = panel,
        })
        optBtn.MouseButton1Click:Connect(function()
            selected = opt
            valLabel.Text = tostring(opt)
            open = false
            TweenService:Create(panel, FAST, { Size = UDim2.new(1, 0, 0, 0) }):Play()
            TweenService:Create(arrow, FAST, { Rotation = 0 }):Play()
            if typeof(config.Callback) == "function" then task.spawn(config.Callback, opt) end
        end)
    end

    local toggleBtn = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 1, Parent = header })
    toggleBtn.MouseButton1Click:Connect(function()
        open = not open
        local h = open and (#options * 28 + 6) or 0
        TweenService:Create(panel, FAST, { Size = UDim2.new(1, 0, 0, h) }):Play()
        TweenService:Create(arrow, FAST, { Rotation = open and 180 or 0 }):Play()
    end)

    return { SetValue = function(_, v) selected = v; valLabel.Text = tostring(v) end }
end

--------------------------------------------------
-- Keybind
--------------------------------------------------

function KazeUI:Keybind(config)
    config = config or {}
    local key = config.Default or Enum.KeyCode.RightControl
    local listening = false

    local row = Row(self._Body, nextOrder(self))
    Label(row, tostring(config.Title or "Keybind"))
    local keyBtn = New("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(60, 22),
        BackgroundColor3 = Color3.fromRGB(15, 15, 22),
        BorderSizePixel = 0,
        Text = key.Name,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Color3.fromRGB(200, 200, 210),
        Parent = row,
    })
    Corner(6, keyBtn)
    Stroke(keyBtn, 1, Color3.fromRGB(35, 35, 47), 0)

    keyBtn.MouseButton1Click:Connect(function()
        listening = true
        keyBtn.Text = "..."
        keyBtn.TextColor3 = Color3.fromRGB(241, 196, 15)
    end)

    UIS.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if listening and input.UserInputType == Enum.UserInputType.Keyboard then
            listening = false
            key = input.KeyCode
            keyBtn.Text = key.Name
            keyBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
        elseif not listening and input.KeyCode == key then
            if typeof(config.Callback) == "function" then task.spawn(config.Callback) end
            if config.ToggleUI then
                self._Window.Visible = not self._Window.Visible
            end
        end
    end)
    return { SetValue = function(_, k) key = k; keyBtn.Text = k.Name end }
end

--------------------------------------------------
-- Color Picker
--------------------------------------------------

function KazeUI:ColorPicker(config)
    config = config or {}
    local color = config.Default or Color3.fromRGB(59, 130, 246)
    local h, s, v = Color3.toHSV(color)
    local open = false

    -- Same fix as Dropdown: `container` holds `header` + `panel` as normal
    -- stacked children (via AutomaticSize), so opening the picker actually
    -- grows the space it takes up instead of floating over whatever is next.
    local container = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = nextOrder(self),
        Parent = self._Body,
    })
    New("UIListLayout", { Parent = container, Padding = UDim.new(0, 4) })

    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Color3.fromRGB(21, 21, 29),
        BorderSizePixel = 0,
        LayoutOrder = 1,
        Parent = container,
    })
    Corner(9, row)
    Stroke(row, 1, Color3.fromRGB(35, 35, 47), 0)
    Label(row, tostring(config.Title or "Color"))
    local swatch = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = color,
        Parent = row,
    })
    Corner(6, swatch)
    Stroke(swatch, 1.5, Color3.new(1, 1, 1), 0.7)

    local panel = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(21, 21, 29),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = 2,
        Parent = container,
    })
    Corner(10, panel)
    Stroke(panel, 1, Color3.fromRGB(35, 35, 47), 0)

    local sv = New("TextButton", {
        Position = UDim2.fromOffset(8, 8),
        Size = UDim2.new(1, -16, 0, 80),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
        AutoButtonColor = false,
        Text = "",
        Parent = panel,
    })
    Corner(6, sv)
    local whiteG = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv })
    New("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = whiteG })
    Corner(6, whiteG)
    local blackG = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv })
    New("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90, Parent = blackG })
    Corner(6, blackG)
    local svKnob = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(s, 0, 1 - v, 0),
        Size = UDim2.fromOffset(8, 8),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = sv,
    })
    Corner(4, svKnob)
    Stroke(svKnob, 1.5, Color3.new(0, 0, 0), 0)

    local hue = New("TextButton", {
        Position = UDim2.fromOffset(8, 96),
        Size = UDim2.new(1, -16, 0, 14),
        AutoButtonColor = false,
        Text = "",
        Parent = panel,
    })
    Corner(7, hue)
    New("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
        }),
        Parent = hue,
    })
    local hueKnob = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(h, 0, 0.5, 0),
        Size = UDim2.fromOffset(4, 18),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = hue,
    })
    Corner(2, hueKnob)

    local function apply()
        color = Color3.fromHSV(h, s, v)
        swatch.BackgroundColor3 = color
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        if typeof(config.Callback) == "function" then task.spawn(config.Callback, color) end
    end

    local draggingSV, draggingHue = false, false
    sv.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then draggingSV = true end
    end)
    hue.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then draggingHue = true end
    end)
    UIS.InputChanged:Connect(function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
        if draggingSV then
            local rx = math.clamp((i.Position.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
            local ry = math.clamp((i.Position.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
            s, v = rx, 1 - ry
            svKnob.Position = UDim2.new(s, 0, 1 - v, 0)
            apply()
        elseif draggingHue then
            h = math.clamp((i.Position.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
            hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
            apply()
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            draggingSV, draggingHue = false, false
        end
    end)

    local toggleBtn = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 1, Parent = row })
    toggleBtn.MouseButton1Click:Connect(function()
        open = not open
        TweenService:Create(panel, FAST, { Size = UDim2.new(1, 0, 0, open and 118 or 0) }):Play()
    end)

    return { SetValue = function(_, c) color = c; h, s, v = Color3.toHSV(c); apply() end }
end

--------------------------------------------------
-- Notify
--------------------------------------------------

function KazeUI:Notify(config)
    config = config or {}
    local card = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.fromRGB(16, 16, 23),
        BorderSizePixel = 0,
        Parent = self._NotifHolder,
    })
    Corner(10, card)
    Stroke(card, 1, self.Accent, 0.4)
    New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = card })
    local list = New("UIListLayout", { Parent = card, Padding = UDim.new(0, 2) })

    New("TextLabel", {
        Text = tostring(config.Title or "Notification"),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Color3.new(1, 1, 1),
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = card,
    })
    New("TextLabel", {
        Text = tostring(config.Content or ""),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextColor3 = Color3.fromRGB(170, 170, 180),
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = card,
    })

    card.BackgroundTransparency = 1
    for _, d in ipairs(card:GetDescendants()) do
        if d:IsA("TextLabel") then d.TextTransparency = 1 end
    end
    card.Position = UDim2.fromOffset(40, 0)
    TweenService:Create(card, SPRING, { Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 0 }):Play()
    for _, d in ipairs(card:GetDescendants()) do
        if d:IsA("TextLabel") then TweenService:Create(d, FAST, { TextTransparency = 0 }):Play() end
    end

    task.delay(tonumber(config.Duration) or 3, function()
        if not card.Parent then return end
        TweenService:Create(card, FAST, { Position = UDim2.fromOffset(40, 0), BackgroundTransparency = 1 }):Play()
        for _, d in ipairs(card:GetDescendants()) do
            if d:IsA("TextLabel") then TweenService:Create(d, FAST, { TextTransparency = 1 }):Play() end
        end
        task.wait(0.2)
        card:Destroy()
    end)
end

return KazeUI
