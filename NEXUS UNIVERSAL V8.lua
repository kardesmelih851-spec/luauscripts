
--[[
    Nexus Universal v8 (WalkSpeed Default 20, Fixed Aimbot, Silent Aim with Head/Body, ESP & Rivals SkinChanger)
]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local Workspace         = game:GetService("Workspace")
local UserInputService  = game:GetService("UserInputService")
local CoreGui           = game:GetService("CoreGui")
local Lighting          = game:GetService("Lighting")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

if not Drawing or type(Drawing.new) ~= "function" then
    error("Your executor does not support the Drawing library!", 0)
end

print("[Nexus] v8 loading...")

-- THEME
local Theme = {
    Bg         = Color3.fromRGB(11, 13, 18),
    Surface    = Color3.fromRGB(19, 22, 30),
    SurfaceHov = Color3.fromRGB(28, 33, 45),
    SurfaceAlt = Color3.fromRGB(24, 28, 38),
    Border     = Color3.fromRGB(36, 42, 58),
    BorderHov  = Color3.fromRGB(56, 66, 92),
    Text       = Color3.fromRGB(240, 242, 247),
    TextSub    = Color3.fromRGB(155, 163, 183),
    TextMuted  = Color3.fromRGB(96, 104, 126),
    Accent     = Color3.fromRGB(124, 92, 255),
    Accent2    = Color3.fromRGB(92, 217, 255),
    Ok         = Color3.fromRGB(74, 222, 128),
    Err        = Color3.fromRGB(255, 85, 102),
}
local Font       = Enum.Font.Gotham
local FontMedium = Enum.Font.GothamMedium
local FontBold   = Enum.Font.GothamBold

-- SETTINGS
local Settings = {
    Aimbot        = false,
    AimSmoothness = 65,
    ShowFOV       = true,
    FOVRadius     = 150,

    SilentAim     = false,
    SilentTargetPart = "Head",

    ESPEnabled    = true,
    ESPBoxes      = true,
    ESPNames      = true,
    ESPDistance   = true,
    ESPHealthBar  = true,
    ESPSkeleton   = true,
    ESPRainbow    = true,
    Fullbright    = false,
    MaxDistance   = 5000,
    EnemyColor    = Color3.fromRGB(255, 60, 60),

    WalkSpeed     = 20,
    Fly           = false,
    FlySpeed      = 60,
    SpinBot       = false,
    SpinSpeed     = 35,
    Noclip        = false,
    InfJump       = false,
    AntiAFK       = true,
}

local PlayerEntries = {}
local FlyState      = { bg = nil, bv = nil }
local Running       = true
local IsScoped      = false
local DanceTrack    = nil
local CustomAnimObject = nil

-- HELPERS
local function getAnchor(character)
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart") 
        or character:FindFirstChild("Torso") 
        or character:FindFirstChild("UpperTorso") 
        or character:FindFirstChild("Head") 
        or character:FindFirstChildWhichIsA("BasePart")
end

local function getTargetPart(character, partName)
    if not character then return nil end
    if partName == "Head" then
        return character:FindFirstChild("Head") or getAnchor(character)
    else
        return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso") or getAnchor(character)
    end
end

local function isAlive(player)
    local char = player.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function getHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getHRP()
    local char = LocalPlayer.Character
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
end

local function rainbowColor()
    return Color3.fromHSV((tick() * 0.35) % 1, 1, 1)
end

-- SPIDER-MAN HANGING ANIMATION
local function manageDance(state)
    local char = LocalPlayer.Character
    if not char then return end
    local hum = getHumanoid()
    if not hum then return end

    if state then
        pcall(function()
            if not DanceTrack then
                local anim = Instance.new("Animation")
                anim.AnimationId = "rbxassetid://123955307291627"
                CustomAnimObject = anim
                
                local animator = hum:FindFirstChildOfClass("Animator")
                if not animator then
                    animator = Instance.new("Animator")
                    animator.Parent = hum
                end
                
                DanceTrack = animator:LoadAnimation(anim)
                DanceTrack.Looped = true
                DanceTrack.Priority = Enum.AnimationPriority.Action4
            end
            if DanceTrack and not DanceTrack.IsPlaying then
                DanceTrack:Play()
            end
        end)
    else
        if DanceTrack then
            pcall(function() DanceTrack:Stop() end)
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function(newChar)
    DanceTrack = nil
    task.wait(1)
    if Settings.SpinBot then
        manageDance(true)
    end
end)

-- FOV (Drawing)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Filled       = false
FOVCircle.NumSides     = 96
FOVCircle.Visible      = false
FOVCircle.Thickness    = 1.5
FOVCircle.Transparency = 0.8
FOVCircle.Color        = Color3.fromRGB(255, 80, 80)

-- UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "NexusUniversal"
ScreenGui.ResetOnSpawn   = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder   = 2147483647
ScreenGui.Enabled        = true
ScreenGui.Parent         = CoreGui

local function mk(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do pcall(function() inst[k] = v end) end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(inst, r) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, inst) end
local function stroke(inst, c, t, tr) return mk("UIStroke", { Color = c, Thickness = t or 1, Transparency = tr or 0 }, inst) end
local function grad(inst, c1, c2, rot) return mk("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rot or 0 }, inst) end

local MainFrame = mk("Frame", {
    Size = UDim2.new(0, 520, 0, 640),
    Position = UDim2.new(0.5, -260, 0.5, -320),
    BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, Active = true,
}, ScreenGui)
corner(MainFrame, 14)
stroke(MainFrame, Theme.Border, 1.2, 0.1)

local TopGlow = mk("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 5 }, MainFrame)
corner(TopGlow, 14)
grad(TopGlow, Theme.Accent, Theme.Accent2, 0)

local TitleBar = mk("Frame", { Size = UDim2.new(1, 0, 0, 48), Position = UDim2.new(0, 0, 0, 2), BackgroundColor3 = Theme.Bg, BorderSizePixel = 0 }, MainFrame)

local LogoBox = mk("Frame", { Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(0, 16, 0.5, -15), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0 }, TitleBar)
corner(LogoBox, 9)
grad(LogoBox, Theme.Accent, Theme.Accent2, 45)
mk("TextLabel", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = "N", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 16, Active = false }, LogoBox)

mk("TextLabel", { Size = UDim2.new(0,200,0,20), Position = UDim2.new(0,56,0.5,-10), BackgroundTransparency = 1, Text = "NEXUS", TextColor3 = Theme.Text, Font = FontBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, TitleBar)
mk("TextLabel", { Size = UDim2.new(0,200,0,12), Position = UDim2.new(0,56,0.5,4), BackgroundTransparency = 1, Text = "UNIVERSAL v8", TextColor3 = Theme.TextMuted, Font = FontMedium, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, TitleBar)

local CloseBtn = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-36,0.5,-13), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Text = "X", TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 12, AutoButtonColor = false }, TitleBar)
corner(CloseBtn, 8)
local MinBtn = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-66,0.5,-13), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Text = "-", TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 14, AutoButtonColor = false }, TitleBar)
corner(MinBtn, 8)

-- UNLOAD
local function unload()
    Running = false
    manageDance(false)
    pcall(function() FOVCircle:Remove() end)
    for _, v in pairs(PlayerEntries) do
        pcall(function()
            v.Box:Remove() v.Name:Remove() v.Dist:Remove()
            v.HpBg:Remove() v.HpFill:Remove()
            for _, ln in ipairs(v.SkeletonLines) do ln:Remove() end
        end)
    end
    if FlyState.bg then pcall(function() FlyState.bg:Destroy() end) end
    if FlyState.bv then pcall(function() FlyState.bv:Destroy() end) end
    pcall(function()
        Lighting.Brightness     = 1
        Lighting.GlobalShadows  = true
        Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
    end)
    pcall(function() ScreenGui:Destroy() end)
    print("[Nexus] Unloaded.")
end

local function onClick(inst, callback)
    inst.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            local ok, err = pcall(callback)
            if not ok then warn("[Nexus] click err: " .. tostring(err)) end
        end
    end)
end

onClick(CloseBtn, function() unload() end)

-- MINIMIZE
local isMinimized = false
onClick(MinBtn, function()
    isMinimized = not isMinimized
    if isMinimized then
        Sidebar.Visible = false
        ContentArea.Visible = false
        StatusBar.Visible = false
        TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Size = UDim2.new(0, 520, 0, 48) }):Play()
    else
        Sidebar.Visible = true
        ContentArea.Visible = true
        StatusBar.Visible = true
        TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            { Size = UDim2.new(0, 520, 0, 640) }):Play()
    end
end)

CloseBtn.MouseEnter:Connect(function() TweenService:Create(CloseBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Err, TextColor3 = Color3.new(1,1,1) }):Play() end)
CloseBtn.MouseLeave:Connect(function() TweenService:Create(CloseBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Surface, TextColor3 = Theme.TextMuted }):Play() end)
MinBtn.MouseEnter:Connect(function() TweenService:Create(MinBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.SurfaceHov, TextColor3 = Theme.Text }):Play() end)
MinBtn.MouseLeave:Connect(function() TweenService:Create(MinBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Surface, TextColor3 = Theme.TextMuted }):Play() end)

-- Dragging
local dragging, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging, dragStart, startPos = true, input.Position, MainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local d = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- LAYOUT
local Sidebar = mk("Frame", { Size = UDim2.new(0,128,1,-96), Position = UDim2.new(0,12,0,58), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0 }, MainFrame)
corner(Sidebar, 10)
stroke(Sidebar, Theme.Border, 1, 0.3)
mk("UIListLayout", { Padding = UDim.new(0,4), SortOrder = Enum.SortOrder.LayoutOrder }, Sidebar)
mk("UIPadding", { PaddingTop = UDim.new(0,8), PaddingBottom = UDim.new(0,8), PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8) }, Sidebar)

local ContentArea = mk("Frame", { Size = UDim2.new(0,358,1,-96), Position = UDim2.new(0,150,0,58), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0 }, MainFrame)
corner(ContentArea, 10)
stroke(ContentArea, Theme.Border, 1, 0.3)

local StatusBar = mk("Frame", { Size = UDim2.new(1,-24,0,24), Position = UDim2.new(0,12,1,-30), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0 }, MainFrame)
corner(StatusBar, 8)
mk("TextLabel", { Size = UDim2.new(1,-16,1,0), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "R.SHIFT / INSERT - Toggle Menu    |    RIGHT CTRL - Unload", TextColor3 = Theme.TextMuted, Font = FontMedium, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, StatusBar)

-- TABS
local Tabs = {}

local function UI_Tab(label, name)
    local btn = mk("TextButton", { Size = UDim2.new(1,-16,0,36), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, Sidebar)
    corner(btn, 8)

    local textLbl = mk("TextLabel", {
        Size = UDim2.new(1,-16,1,0), Position = UDim2.new(0,14,0,0),
        BackgroundTransparency = 1, Text = label,
        TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, Active = false,
    }, btn)

    local indicator = mk("Frame", { Size = UDim2.new(0,3,0,0), Position = UDim2.new(0,0,0.5,0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Active = false }, btn)
    corner(indicator, 2)

    local content = mk("ScrollingFrame", {
        Size = UDim2.new(1,-16,1,-16), Position = UDim2.new(0,8,0,8),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Border, ScrollBarImageTransparency = 0.4,
        Visible = false, ClipsDescendants = true,
    }, ContentArea)
    local layout = mk("UIListLayout", { Padding = UDim.new(0,6), SortOrder = Enum.SortOrder.LayoutOrder }, content)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        content.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
    end)

    local tab = { Button = btn, Content = content, Text = textLbl, Indicator = indicator, Active = false }

    btn.MouseEnter:Connect(function()
        if not tab.Active then
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.SurfaceHov }):Play()
            TweenService:Create(textLbl, TweenInfo.new(0.12), { TextColor3 = Theme.TextSub }):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if not tab.Active then
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Surface }):Play()
            TweenService:Create(textLbl, TweenInfo.new(0.12), { TextColor3 = Theme.TextMuted }):Play()
        end
    end)

    onClick(btn, function()
        for _, t in pairs(Tabs) do
            t.Active = false
            t.Content.Visible = false
            TweenService:Create(t.Button, TweenInfo.new(0.18), { BackgroundColor3 = Theme.Surface }):Play()
            TweenService:Create(t.Text, TweenInfo.new(0.18), { TextColor3 = Theme.TextMuted }):Play()
            TweenService:Create(t.Indicator, TweenInfo.new(0.18), { Size = UDim2.new(0,3,0,0) }):Play()
        end
        tab.Active = true
        tab.Content.Visible = true
        TweenService:Create(btn, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(30, 26, 48) }):Play()
        TweenService:Create(textLbl, TweenInfo.new(0.18), { TextColor3 = Theme.Text }):Play()
        TweenService:Create(indicator, TweenInfo.new(0.18), { Size = UDim2.new(0,3,0,20) }):Play()
    end)

    Tabs[name] = tab
    return tab
end

local function UI_Section(parent, title)
    local holder = mk("Frame", { Size = UDim2.new(1,0,0,26), BackgroundTransparency = 1 }, parent)
    mk("TextLabel", { Size = UDim2.new(1,0,0,16), Position = UDim2.new(0,4,0,4), BackgroundTransparency = 1, Text = string.upper(title), TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, holder)
    mk("Frame", { Size = UDim2.new(1,-8,0,1), Position = UDim2.new(0,4,0,22), BackgroundColor3 = Theme.Border, BorderSizePixel = 0, Active = false }, holder)
end

local function UI_Toggle(parent, label, key, onChange)
    local row = mk("TextButton", { Size = UDim2.new(1,-8,0,38), BackgroundColor3 = Theme.SurfaceAlt, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, parent)
    corner(row, 8)
    local rowStroke = stroke(row, Theme.Border, 1, 0.5)

    mk("TextLabel", { Size = UDim2.new(1,-70,1,0), Position = UDim2.new(0,14,0,0), BackgroundTransparency = 1, Text = label, TextColor3 = Theme.Text, Font = FontMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, row)

    local track = mk("Frame", { Size = UDim2.new(0,36,0,20), Position = UDim2.new(1,-48,0.5,-10), BackgroundColor3 = Settings[key] and Theme.Accent or Color3.fromRGB(50,56,72), BorderSizePixel = 0, Active = false }, row)
    corner(track, 10)
    local knob = mk("Frame", { Size = UDim2.new(0,14,0,14), Position = Settings[key] and UDim2.new(0,19,0,3) or UDim2.new(0,3,0,3), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, Active = false }, track)
    corner(knob, 7)

    local function upd(state, animate)
        local pos = state and UDim2.new(0,19,0,3) or UDim2.new(0,3,0,3)
        local col = state and Theme.Accent or Color3.fromRGB(50,56,72)
        local info = TweenInfo.new(animate and 0.22 or 0, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        TweenService:Create(knob, info, { Position = pos }):Play()
        TweenService:Create(track, info, { BackgroundColor3 = col }):Play()
    end

    row.MouseEnter:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceHov }):Play()
        TweenService:Create(rowStroke, TweenInfo.new(0.15), { Color = Theme.BorderHov }):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceAlt }):Play()
        TweenService:Create(rowStroke, TweenInfo.new(0.15), { Color = Theme.Border }):Play()
    end)

    onClick(row, function()
        Settings[key] = not Settings[key]
        upd(Settings[key], true)
        if onChange then
            pcall(onChange, Settings[key])
        end
    end)
end

local function UI_Button(parent, label, onClickCb)
    local row = mk("TextButton", { Size = UDim2.new(1,-8,0,38), BackgroundColor3 = Theme.SurfaceAlt, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, parent)
    corner(row, 8)
    local rowStroke = stroke(row, Theme.Border, 1, 0.5)

    mk("TextLabel", { Size = UDim2.new(1,-20,1,0), Position = UDim2.new(0,14,0,0), BackgroundTransparency = 1, Text = label, TextColor3 = Theme.Text, Font = FontMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, row)

    row.MouseEnter:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceHov }):Play()
        TweenService:Create(rowStroke, TweenInfo.new(0.15), { Color = Theme.BorderHov }):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceAlt }):Play()
        TweenService:Create(rowStroke, TweenInfo.new(0.15), { Color = Theme.Border }):Play()
    end)

    onClick(row, function()
        pcall(onClickCb)
    end)
end

local function UI_Slider(parent, label, key, minVal, maxVal, step, suffix, onChange)
    local row = mk("Frame", { Size = UDim2.new(1,-8,0,52), BackgroundColor3 = Theme.SurfaceAlt, BorderSizePixel = 0 }, parent)
    corner(row, 8)
    local rowStroke = stroke(row, Theme.Border, 1, 0.5)

    mk("TextLabel", { Size = UDim2.new(1,-70,0,20), Position = UDim2.new(0,14,0,6), BackgroundTransparency = 1, Text = label, TextColor3 = Theme.Text, Font = FontMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, row)
    local valueLbl = mk("TextLabel", { Size = UDim2.new(0,60,0,20), Position = UDim2.new(1,-74,0,6), BackgroundTransparency = 1, Text = tostring(Settings[key]) .. (suffix or ""), TextColor3 = Theme.Accent, Font = FontBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Active = false }, row)

    local trackBg = mk("Frame", { Size = UDim2.new(1,-28,0,4), Position = UDim2.new(0,14,0,40), BackgroundColor3 = Color3.fromRGB(44,50,68), BorderSizePixel = 0, Active = false }, row)
    corner(trackBg, 2)
    local fill = mk("Frame", { Size = UDim2.new(0,0,1,0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Active = false }, trackBg)
    corner(fill, 2)
    grad(fill, Theme.Accent, Theme.Accent2, 0)
    local knob = mk("Frame", { Size = UDim2.new(0,14,0,14), Position = UDim2.new(0,-7,0.5,-7), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 3, Active = false }, trackBg)
    corner(knob, 7)
    stroke(knob, Theme.Accent, 2, 0)

    local hitArea = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0.5, -12),
        BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 5,
    }, trackBg)

    local function apply(newVal)
        Settings[key] = newVal
        local pct = (newVal - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
        valueLbl.Text = tostring(newVal) .. (suffix or "")
        if onChange then
            pcall(onChange, newVal)
        end
    end
    apply(Settings[key])

    local draggingSlider = false
    local function setFromAbsX(absX)
        local relX = absX - hitArea.AbsolutePosition.X
        local pct = math.clamp(relX / hitArea.AbsoluteSize.X, 0, 1)
        local raw = minVal + pct * (maxVal - minVal)
        local newVal = math.floor(raw / step + 0.5) * step
        newVal = math.clamp(newVal, minVal, maxVal)
        apply(newVal)
    end

    hitArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            setFromAbsX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not draggingSlider then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            setFromAbsX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)

    hitArea.MouseEnter:Connect(function() TweenService:Create(rowStroke, TweenInfo.new(0.15), { Color = Theme.BorderHov }):Play() end)
    hitArea.MouseLeave:Connect(function()
        if not draggingSlider then TweenService:Create(rowStroke, TweenInfo.new(0.15), { Color = Theme.Border }):Play() end
    end)
end

-- DEVICE SPOOF FUNCTION
local function spoofDevice(mode)
    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        if not remotes then return end
        local rep = remotes:FindFirstChild("Replication")
        if not rep then return end
        local fighter = rep:FindFirstChild("Fighter")
        if not fighter then return end
        local ctrl = fighter:FindFirstChild("SetControls")
        if not ctrl then return end
        ctrl:FireServer(mode)
        print("[Nexus] Device spoofed to: " + tostring(mode))
    end)
end

-- SKIN CHANGER FUNCTION (RIVALS)
local function applySkinChanger()
    task.spawn(function()
        local ok, err = pcall(function()
            local player = Players.LocalPlayer
            local ViewModels = player:WaitForChild("PlayerScripts", 8)
                :WaitForChild("Assets", 8)
                :WaitForChild("ViewModels", 8)
            local Weapons = ViewModels:FindFirstChild("Weapons")
            if not Weapons then
                warn("[Nexus SkinChanger] Weapons folder not found!")
                return
            end

            local function FindSkin(skinName)
                local direct = ViewModels:FindFirstChild(skinName, true)
                if direct then return direct end
                local wanted = string.lower(skinName)
                for _, obj in ipairs(ViewModels:GetDescendants()) do
                    local objName = string.lower(obj.Name)
                    if string.find(objName, wanted, 1, true) or string.find(wanted, objName, 1, true) then
                        return obj
                    end
                end
                return nil
            end

            local function ApplySkin(weaponName, skinName)
                local weapon = Weapons:FindFirstChild(weaponName)
                if not weapon then return false end
                local skin = FindSkin(skinName)
                if not skin then return false end
                for _, child in ipairs(weapon:GetChildren()) do
                    child:Destroy()
                end
                local copied = 0
                for _, child in ipairs(skin:GetChildren()) do
                    local clone = child:Clone()
                    clone.Parent = weapon
                    copied = copied + 1
                end
                return copied > 0
            end

            local skins = {
               
                {"Permafrost", "Ice Permafrost"},
                {"Grappler", "Genie Lamp"},
                {"Freeze Ray", "Temporal Ray"},
                {"Slingshot", "Boneshot"},
                {"Exogun", "Repulsor"},
                {"Flare Gun", "Firework Gun"},
                {"Warper", "Frost Warper"},
                {"Trowel", "Paintbrush"},
                {"Scythe", "Crystal Scythe"},
                {"Shorty", "Demon Shorty"},
			{"Bow", "Bat Bow"},
			{"Crossbow", "Frostbite Crossbow"},
			{"Wildcat", "Plasma Wildcat"},
			{"Daggers", "Aces"},
			{"Spray", "Spray Bottle"},
			{"Katana", "Crystal Katana"},
			{"Spear", "Thunderpike"},
			{"Minigun", "Fighter Jet"},
			{"Burst Rifle", "Keyst Rifle"},
			{"Gunblade", "Boneblade"},
			{"RPG", "Nuke Launcher"},
			{"Shotgun", "Broomstick"},
			{"Maul", "Ban Hammer"},
			{"Warpstone", "Warpeye"},
			{"Smoke Grenade", "Hourglass"},
			{"Jump Pad", "Spider Web"},
			{"Grenade", "Soul Grenade"},
			{"Molotov", "Torch"},
			{"Riot Shield", "Energy Shield"},
			{"Medkit", "Laptop"},
			{"Paintball Gun", "Boba Gun"},
			{"Energy Pistols", "Void Pistols"},
			{"Energy Rifle", "Hacker Rifle"},
			{"Distortion", "Magma Distortion"},
			{"Knife", "Caladbolg"},
			{"Assault Rifle", "AKEY-47"},
			{"Sniper", "Event Horizon"},
			{"Handgun", "Pixel Handgun"},
			{"Uzi", "Keyzi"},
			{"Fists", "Brass Knuckles"},
			{"War Horn", "Megaphone"},
			{"Battle Axe", "Ban Axe"},
			{"Flamethrower", "Pixel Flamethrower"},
			{"Flashbang", "Camera"},
			{"Grenade Launcher", "Swashbuckler"},
			{"Subspace Tripmine", "Don't Press"},

            }

            for _, pair in ipairs(skins) do
                pcall(ApplySkin, pair[1], pair[2])
            end
            print("[Nexus] Skin Changer applied!")
        end)
        if not ok then
            warn("[Nexus SkinChanger] Error: " + tostring(err))
        end
    end)
end

-- BUILD TABS
local combatTab   = UI_Tab("Combat",   "Combat")
local visualTab   = UI_Tab("Visual",   "Visual")
local movementTab = UI_Tab("Movement", "Movement")
local miscTab     = UI_Tab("Misc",     "Misc")

-- COMBAT
UI_Section(combatTab.Content, "Aimbot")
UI_Toggle(combatTab.Content, "Enable Aimbot", "Aimbot")
UI_Slider(combatTab.Content, "Aim Smoothness", "AimSmoothness", 1, 100, 1, "")
UI_Toggle(combatTab.Content, "Show FOV Circle", "ShowFOV")
UI_Slider(combatTab.Content, "FOV Radius", "FOVRadius", 50, 400, 10, "px")

UI_Section(combatTab.Content, "Silent Aim")
UI_Toggle(combatTab.Content, "Silent Aim", "SilentAim")

local modeHolder = mk("Frame", { Size = UDim2.new(1,-8,0,36), BackgroundTransparency = 1 }, combatTab.Content)
local headBtn = mk("TextButton", { Size = UDim2.new(0.48,0,1,0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Text = "Head", TextColor3 = Color3.new(1,1,1), Font = FontBold, TextSize = 11, AutoButtonColor = false }, modeHolder)
corner(headBtn, 8)
local bodyBtn = mk("TextButton", { Size = UDim2.new(0.48,0,1,0), Position = UDim2.new(0.52,0,0,0), BackgroundColor3 = Theme.SurfaceAlt, BorderSizePixel = 0, Text = "Body", TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 11, AutoButtonColor = false }, modeHolder)
corner(bodyBtn, 8)

headBtn.MouseButton1Click:Connect(function()
    Settings.SilentTargetPart = "Head"
    headBtn.BackgroundColor3 = Theme.Accent
    headBtn.TextColor3 = Color3.new(1,1,1)
    bodyBtn.BackgroundColor3 = Theme.SurfaceAlt
    bodyBtn.TextColor3 = Theme.TextMuted
end)

bodyBtn.MouseButton1Click:Connect(function()
    Settings.SilentTargetPart = "Body"
    bodyBtn.BackgroundColor3 = Theme.Accent
    bodyBtn.TextColor3 = Color3.new(1,1,1)
    headBtn.BackgroundColor3 = Theme.SurfaceAlt
    headBtn.TextColor3 = Theme.TextMuted
end)

-- VISUAL
UI_Section(visualTab.Content, "Player ESP")
UI_Toggle(visualTab.Content, "Enable ESP", "ESPEnabled")
UI_Toggle(visualTab.Content, "Boxes", "ESPBoxes")
UI_Toggle(visualTab.Content, "Names", "ESPNames")
UI_Toggle(visualTab.Content, "Distance", "ESPDistance")
UI_Toggle(visualTab.Content, "Health Bar", "ESPHealthBar")
UI_Toggle(visualTab.Content, "Skeleton", "ESPSkeleton")
UI_Toggle(visualTab.Content, "Rainbow Box", "ESPRainbow")
UI_Slider(visualTab.Content, "Max Distance", "MaxDistance", 200, 5000, 100, "m")

UI_Section(visualTab.Content, "Environment")
UI_Toggle(visualTab.Content, "Fullbright", "Fullbright", function(on)
    if on then
        Lighting.Brightness     = 2
        Lighting.ClockTime      = 14
        Lighting.GlobalShadows  = false
        Lighting.FogEnd         = 1e9
        Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180)
    else
        Lighting.Brightness     = 1
        Lighting.GlobalShadows  = true
        Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
    end
end)

-- MOVEMENT
UI_Section(movementTab.Content, "Speed")
UI_Slider(movementTab.Content, "WalkSpeed", "WalkSpeed", 16, 500, 2, "")

UI_Section(movementTab.Content, "Flight")
UI_Toggle(movementTab.Content, "Fly (WASD)", "Fly")
UI_Slider(movementTab.Content, "Fly Speed", "FlySpeed", 20, 300, 5, "")

UI_Section(movementTab.Content, "SpinBot")
UI_Toggle(movementTab.Content, "SpinBot (+ SpiderHanging)", "SpinBot", function(on)
    manageDance(on)
end)
UI_Slider(movementTab.Content, "Spin Speed", "SpinSpeed", 10, 100, 5, "")

UI_Section(movementTab.Content, "Misc")
UI_Toggle(movementTab.Content, "Infinite Jump", "InfJump")
UI_Toggle(movementTab.Content, "Noclip", "Noclip")

-- MISC & RIVALS SCRIPTS (SPOOF + SKINCHANGER)
UI_Section(miscTab.Content, "Anti-AFK")
UI_Toggle(miscTab.Content, "Enable Anti-AFK", "AntiAFK")

UI_Section(miscTab.Content, "Rivals Scripts")
UI_Button(miscTab.Content, "Skin Changer (Rivals)", function() applySkinChanger() end)
UI_Button(miscTab.Content, "Spoof as Phone (Touch)", function() spoofDevice("Touch") end)
UI_Button(miscTab.Content, "Spoof as PC (MouseKeyboard)", function() spoofDevice("MouseKeyboard") end)
UI_Button(miscTab.Content, "Spoof as Gamepad", function() spoofDevice("Gamepad") end)
UI_Button(miscTab.Content, "Spoof as VR", function() spoofDevice("VR") end)

-- Open first tab
combatTab.Active = true
combatTab.Content.Visible = true
TweenService:Create(combatTab.Button, TweenInfo.new(0), { BackgroundColor3 = Color3.fromRGB(30, 26, 48) }):Play()
TweenService:Create(combatTab.Text, TweenInfo.new(0), { TextColor3 = Theme.Text }):Play()
TweenService:Create(combatTab.Indicator, TweenInfo.new(0), { Size = UDim2.new(0,3,0,20) }):Play()

local function getClosestTargetInFov()
    local mousePos = UserInputService:GetMouseLocation()
    local bestPlayer, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local char = plr.Character
        if not char then continue end
        local targetPart = getTargetPart(char, Settings.SilentTargetPart)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not targetPart or not hum or hum.Health <= 0 then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
        if not onScreen then continue end

        local dist2d = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
        if dist2d < Settings.FOVRadius and dist2d < bestDist then
            bestDist = dist2d
            bestPlayer = plr
        end
    end
    return bestPlayer
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
        return
    end
    if input.KeyCode == Enum.KeyCode.RightControl then
        unload()
        return
    end
    if input.KeyCode == Enum.KeyCode.Space and Settings.InfJump then
        local h = getHumanoid()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
    
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        IsScoped = true
    end
    
    if input.UserInputType == Enum.UserInputType.MouseButton1 and Settings.SilentAim then
        local target = getClosestTargetInFov()
        if target then
            local targetPart = getTargetPart(target.Character, Settings.SilentTargetPart)
            if targetPart then
                local saved = Camera.CFrame
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
                task.delay(0.015, function()
                    if Camera then Camera.CFrame = saved end
                end)
            end
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        IsScoped = false
    end
end)

RunService.RenderStepped:Connect(function()
    if not Running then return end

    local hrp = getHRP()
    local hum = getHumanoid()
    if hrp and hum and Settings.WalkSpeed > 20 and not Settings.Fly then
        local moveDir = hum.MoveDirection
        if moveDir.Magnitude > 0 then
            hrp.CFrame = hrp.CFrame + (moveDir * ((Settings.WalkSpeed - 20) * 0.016))
        end
    end

    if Settings.ShowFOV and (Settings.Aimbot or Settings.SilentAim) then
        FOVCircle.Visible = true
        FOVCircle.Radius = Settings.FOVRadius
        FOVCircle.Position = UserInputService:GetMouseLocation()
    else
        FOVCircle.Visible = false
    end

    if Settings.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosestTargetInFov()
        if target then
            local targetPart = getTargetPart(target.Character, Settings.SilentTargetPart)
            if targetPart then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local current = UserInputService:GetMouseLocation()
                    local goal = Vector2.new(screenPos.X, screenPos.Y)
                    local delta = (goal - current) / math.max(1, (Settings.AimSmoothness / 10))
                    mousemoverel(delta.X, delta.Y)
                end
            end
        end
    end

    if Settings.SpinBot and hrp then
        hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(Settings.SpinSpeed), 0)
    end

    if Settings.Fly and hrp and hum then
        hum.PlatformStand = true
        if not FlyState.bv then
            FlyState.bv = Instance.new("BodyVelocity")
            FlyState.bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            FlyState.bv.Velocity = Vector3.new(0, 0, 0)
            FlyState.bv.Parent = hrp
        end
        if not FlyState.bg then
            FlyState.bg = Instance.new("BodyGyro")
            FlyState.bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            FlyState.bg.CFrame = Camera.CFrame
            FlyState.bg.Parent = hrp
        end
        
        local moveDir = Vector3.new()
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + Camera.CFrame.RightVector end
        
        FlyState.bv.Velocity = moveDir * Settings.FlySpeed
        FlyState.bg.CFrame = Camera.CFrame
    else
        if hum and not Settings.SpinBot then hum.PlatformStand = false end
        if FlyState.bv then FlyState.bv:Destroy() FlyState.bv = nil end
        if FlyState.bg then FlyState.bg:Destroy() FlyState.bg = nil end
    end

    if Settings.Noclip then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

local BonePairs = {
    { "Head", "Torso" }, { "Head", "UpperTorso" },
    { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
    { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local BoneCount = #BonePairs

local function createVisual()
    local v = {
        Box       = Drawing.new("Square"),
        Name      = Drawing.new("Text"),
        Dist      = Drawing.new("Text"),
        HpBg      = Drawing.new("Square"),
        HpFill    = Drawing.new("Square"),
        SkeletonLines = {},
    }
    v.Name.Center = true  v.Name.Size = 13  v.Name.Font = 2
    v.Name.Outline = true v.Name.OutlineColor = Color3.new(0,0,0)
    v.Dist.Center = true  v.Dist.Size = 11  v.Dist.Font = 2
    v.Dist.Outline = true v.Dist.OutlineColor = Color3.new(0,0,0)
    v.HpBg.Filled = true
    v.HpFill.Filled = true

    for i = 1, BoneCount do
        local ln = Drawing.new("Line")
        ln.Thickness = 1
        ln.Transparency = 1
        ln.Visible = false
        v.SkeletonLines[i] = ln
    end
    return v
end

local function removeVisual(v)
    pcall(function()
        v.Box:Remove() v.Name:Remove() v.Dist:Remove()
        v.HpBg:Remove() v.HpFill:Remove()
        for _, ln in ipairs(v.SkeletonLines) do ln:Remove() end
    end)
end

RunService.RenderStepped:Connect(function()
    if not Running then return end
    pcall(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                if not PlayerEntries[p] then PlayerEntries[p] = createVisual() end
                local v = PlayerEntries[p]

                if Settings.ESPEnabled and isAlive(p) and p.Character then
                    local char = p.Character
                    local root = getAnchor(char)
                    local hum = char:FindFirstChildOfClass("Humanoid")

                    if root and hum then
                        local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
                        local dist = (root.Position - Camera.CFrame.Position).Magnitude

                        if onScreen and pos.Z > 0.5 and dist <= Settings.MaxDistance then
                            local color = Settings.ESPRainbow and rainbowColor() or Settings.EnemyColor

                            local z = math.max(pos.Z, 1)
                            local sx = math.clamp(1800 / z, 10, 400)
                            local sy = math.clamp(2800 / z, 14, 620)

                            local topX, topY = pos.X - sx/2, pos.Y - sy/2

                            v.Box.Size = Vector2.new(sx, sy)
                            v.Box.Position = Vector2.new(topX, topY)
                            v.Box.Color = color
                            v.Box.Thickness = 1
                            v.Box.Visible = Settings.ESPBoxes

                            v.Name.Text = p.Name
                            v.Name.Position = Vector2.new(pos.X, topY - 26)
                            v.Name.Color = color
                            v.Name.Visible = Settings.ESPNames

                            v.Dist.Text = "[" .. math.floor(dist) .. "m]"
                            v.Dist.Position = Vector2.new(pos.X, topY - 12)
                            v.Dist.Color = color
                            v.Dist.Visible = Settings.ESPDistance

                            if Settings.ESPHealthBar then
                                local maxHp = math.max(1, hum.MaxHealth)
                                local hpPct = math.clamp(hum.Health / maxHp, 0, 1)
                                local barW = 3
                                local barX = topX - 7
                                local barY = topY
                                local barH = sy

                                local hpColor
                                if hpPct > 0.5 then
                                    hpColor = Color3.fromRGB(74, 222, 128)
                                elseif hpPct > 0.25 then
                                    hpColor = Color3.fromRGB(255, 200, 87)
                                else
                                    hpColor = Color3.fromRGB(255, 85, 102)
                                end

                                v.HpBg.Size = Vector2.new(barW + 2, barH + 2)
                                v.HpBg.Position = Vector2.new(barX - 1, barY - 1)
                                v.HpBg.Color = Color3.fromRGB(0, 0, 0)
                                v.HpBg.Visible = true

                                local fillH = barH * hpPct
                                v.HpFill.Size = Vector2.new(barW, math.max(0, fillH))
                                v.HpFill.Position = Vector2.new(barX, barY + (barH - fillH))
                                v.HpFill.Color = hpColor
                                v.HpFill.Visible = true
                            else
                                v.HpBg.Visible = false
                                v.HpFill.Visible = false
                            end

                            if Settings.ESPSkeleton then
                                for i, pair in ipairs(BonePairs) do
                                    local ln = v.SkeletonLines[i]
                                    local partA = char:FindFirstChild(pair[1])
                                    local partB = char:FindFirstChild(pair[2])
                                    if partA and partB then
                                        local a2, aOn = Camera:WorldToViewportPoint(partA.Position)
                                        local b2, bOn = Camera:WorldToViewportPoint(partB.Position)
                                        if aOn and bOn and a2.Z > 0.5 and b2.Z > 0.5 then
                                            ln.From = Vector2.new(a2.X, a2.Y)
                                            ln.To   = Vector2.new(b2.X, b2.Y)
                                            ln.Color = color
                                            ln.Visible = true
                                        else
                                            ln.Visible = false
                                        end
                                    else
                                        ln.Visible = false
                                    end
                                end
                            else
                                for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end
                            end
                        else
                            v.Box.Visible = false v.Name.Visible = false v.Dist.Visible = false
                            v.HpBg.Visible = false v.HpFill.Visible = false
                            for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end
                        end
                    else
                        v.Box.Visible = false v.Name.Visible = false v.Dist.Visible = false
                        v.HpBg.Visible = false v.HpFill.Visible = false
                        for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end
                    end
                else
                    v.Box.Visible = false v.Name.Visible = false v.Dist.Visible = false
                    v.HpBg.Visible = false v.HpFill.Visible = false
                    for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end
                end
            end
        end
    end)
end)

Players.PlayerRemoving:Connect(function(p)
    if PlayerEntries[p] then removeVisual(PlayerEntries[p]) PlayerEntries[p] = nil end
end)

print("[Nexus] v8 Fully Updated with SkinChanger and Rivals Section.")
