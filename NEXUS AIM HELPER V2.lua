
--[[
Dappeeee
   
]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local Workspace         = game:GetService("Workspace")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

if not Drawing or type(Drawing.new) ~= "function" then
    error("Your executor does not support the Drawing library!", 0)
end

print("[Nexus Aim Helper v2] Loading...")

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
    Err        = Color3.fromRGB(255, 85, 102),
    Ok         = Color3.fromRGB(74, 222, 128),
}
local Font       = Enum.Font.Gotham
local FontMedium = Enum.Font.GothamMedium
local FontBold   = Enum.Font.GothamBold

-- SETTINGS
local Settings = {
    Aimbot           = false,
    AimSmoothness    = 65,
    ShowFOV          = true,
    FOVRadius        = 150,

    SilentAim        = false,
    SilentTargetPart = "Head",

    TriggerBot       = false,
    TriggerDelay     = 0.05,
    TriggerRange     = 5000,

    ESPEnabled       = true,
    ESPBoxes         = true,
    ESPNames         = true,
    ESPDistance      = true,
    ESPHealthBar     = true,
    ESPSkeleton      = true,
    ESPRainbow       = true,
    MaxDistance      = 5000,
    EnemyColor       = Color3.fromRGB(255, 60, 60),

    TargetPlayers    = true,
    TargetNPCs       = false,
}

local PlayerEntries    = {}
local Running          = true
local lastTriggerTime  = 0
local toggleRefs       = {}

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
        return character:FindFirstChild("HumanoidRootPart")
            or character:FindFirstChild("Torso")
            or character:FindFirstChild("UpperTorso")
            or getAnchor(character)
    end
end

local function isCharAlive(char)
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function isNPC(model)
    if not model or not model:IsA("Model") then return false end
    if not model:FindFirstChildOfClass("Humanoid") then return false end
    return Players:GetPlayerFromCharacter(model) == nil
end

local function rainbowColor()
    return Color3.fromHSV((tick() * 0.35) % 1, 1, 1)
end

local function getCandidates()
    local list = {}
    if Settings.TargetPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                table.insert(list, { char = p.Character, name = p.Name })
            end
        end
    end
    if Settings.TargetNPCs then
        for _, o in ipairs(Workspace:GetChildren()) do
            if isNPC(o) then
                table.insert(list, { char = o, name = o.Name })
            end
        end
    end
    return list
end

-- FOV CIRCLE
local FOVCircle = Drawing.new("Circle")
FOVCircle.Filled       = false
FOVCircle.NumSides     = 96
FOVCircle.Visible      = false
FOVCircle.Thickness    = 1.5
FOVCircle.Transparency = 0.8
FOVCircle.Color        = Theme.Accent

-- UI CREATION
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "NexusAimHelper"
ScreenGui.ResetOnSpawn   = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder   = 2147483647
pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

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
    Size = UDim2.new(0, 480, 0, 540),
    Position = UDim2.new(0.5, -240, 0.5, -270),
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

mk("TextLabel", { Size = UDim2.new(0,200,0,20), Position = UDim2.new(0,56,0.5,-10), BackgroundTransparency = 1, Text = "NEXUS AIM HELPER", TextColor3 = Theme.Text, Font = FontBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, TitleBar)
mk("TextLabel", { Size = UDim2.new(0,220,0,12), Position = UDim2.new(0,56,0.5,4), BackgroundTransparency = 1, Text = "NPC SUPPORT + PANIC", TextColor3 = Theme.TextMuted, Font = FontMedium, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, TitleBar)

local CloseBtn = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-36,0.5,-13), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Text = "X", TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 12, AutoButtonColor = false }, TitleBar)
corner(CloseBtn, 8)
local MinBtn = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-66,0.5,-13), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Text = "-", TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 14, AutoButtonColor = false }, TitleBar)
corner(MinBtn, 8)

-- UNLOAD
local function unload()
    Running = false
    pcall(function() FOVCircle:Remove() end)
    for _, v in pairs(PlayerEntries) do
        pcall(function()
            v.Box:Remove() v.Name:Remove() v.Dist:Remove()
            v.HpBg:Remove() v.HpFill:Remove()
            for _, ln in ipairs(v.SkeletonLines) do ln:Remove() end
        end)
    end
    pcall(function() ScreenGui:Destroy() end)
    print("[Nexus Aim Helper v2] Unloaded.")
end

local function onClick(inst, callback)
    inst.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local ok, err = pcall(callback)
            if not ok then warn("[Nexus] click err: " .. tostring(err)) end
        end
    end)
end

onClick(CloseBtn, function() unload() end)
CloseBtn.MouseEnter:Connect(function() TweenService:Create(CloseBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Err, TextColor3 = Color3.new(1,1,1) }):Play() end)
CloseBtn.MouseLeave:Connect(function() TweenService:Create(CloseBtn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Surface, TextColor3 = Theme.TextMuted }):Play() end)

-- MINIMIZE
local isMinimized = false
onClick(MinBtn, function()
    isMinimized = not isMinimized
    if isMinimized then
        Sidebar.Visible = false
        ContentArea.Visible = false
        TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(0, 480, 0, 48) }):Play()
    else
        Sidebar.Visible = true
        ContentArea.Visible = true
        TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(0, 480, 0, 540) }):Play()
    end
end)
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
local Sidebar = mk("Frame", { Size = UDim2.new(0,128,1,-64), Position = UDim2.new(0,12,0,58), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0 }, MainFrame)
corner(Sidebar, 10)
stroke(Sidebar, Theme.Border, 1, 0.3)
mk("UIListLayout", { Padding = UDim.new(0,4), SortOrder = Enum.SortOrder.LayoutOrder }, Sidebar)
mk("UIPadding", { PaddingTop = UDim.new(0,8), PaddingBottom = UDim.new(0,8), PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8) }, Sidebar)

local ContentArea = mk("Frame", { Size = UDim2.new(0,318,1,-64), Position = UDim2.new(0,150,0,58), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0 }, MainFrame)
corner(ContentArea, 10)
stroke(ContentArea, Theme.Border, 1, 0.3)

-- TABS
local Tabs = {}
local function UI_Tab(label, name)
    local btn = mk("TextButton", { Size = UDim2.new(1,-16,0,36), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, Sidebar)
    corner(btn, 8)
    local textLbl = mk("TextLabel", { Size = UDim2.new(1,-16,1,0), Position = UDim2.new(0,14,0,0), BackgroundTransparency = 1, Text = label, TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, btn)
    local indicator = mk("Frame", { Size = UDim2.new(0,3,0,0), Position = UDim2.new(0,0,0.5,0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Active = false }, btn)
    corner(indicator, 2)
    local content = mk("ScrollingFrame", { Size = UDim2.new(1,-16,1,-16), Position = UDim2.new(0,8,0,8), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Border, ScrollBarImageTransparency = 0.4, Visible = false, ClipsDescendants = true }, ContentArea)
    local layout = mk("UIListLayout", { Padding = UDim.new(0,6), SortOrder = Enum.SortOrder.LayoutOrder }, content)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() content.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8) end)

    local tab = { Button = btn, Content = content, Text = textLbl, Indicator = indicator, Active = false }
    btn.MouseEnter:Connect(function() if not tab.Active then TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.SurfaceHov }):Play() TweenService:Create(textLbl, TweenInfo.new(0.12), { TextColor3 = Theme.TextSub }):Play() end end)
    btn.MouseLeave:Connect(function() if not tab.Active then TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = Theme.Surface }):Play() TweenService:Create(textLbl, TweenInfo.new(0.12), { TextColor3 = Theme.TextMuted }):Play() end end)
    onClick(btn, function()
        for _, t in pairs(Tabs) do
            t.Active = false t.Content.Visible = false
            TweenService:Create(t.Button, TweenInfo.new(0.18), { BackgroundColor3 = Theme.Surface }):Play()
            TweenService:Create(t.Text, TweenInfo.new(0.18), { TextColor3 = Theme.TextMuted }):Play()
            TweenService:Create(t.Indicator, TweenInfo.new(0.18), { Size = UDim2.new(0,3,0,0) }):Play()
        end
        tab.Active = true tab.Content.Visible = true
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
    row.MouseEnter:Connect(function() TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceHov }):Play() TweenService:Create(rowStroke, TweenInfo.new(0.15), { Color = Theme.BorderHov }):Play() end)
    row.MouseLeave:Connect(function() TweenService:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceAlt }):Play() TweenService:Create(rowStroke, TweenInfo.new(0.15), { Color = Theme.Border }):Play() end)
    onClick(row, function()
        Settings[key] = not Settings[key]
        upd(Settings[key], true)
        if onChange then pcall(onChange, Settings[key]) end
    end)
    return {
        Row = row,
        Update = function(state)
            Settings[key] = state
            upd(state, true)
        end
    }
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
    corner(fill, 2) grad(fill, Theme.Accent, Theme.Accent2, 0)
    local knob = mk("Frame", { Size = UDim2.new(0,14,0,14), Position = UDim2.new(0,-7,0.5,-7), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 3, Active = false }, trackBg)
    corner(knob, 7) stroke(knob, Theme.Accent, 2, 0)
    local hitArea = mk("TextButton", { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0.5, -12), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 5 }, trackBg)
    local function apply(newVal)
        Settings[key] = newVal
        local pct = (newVal - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(pct, 0, 1, 0) knob.Position = UDim2.new(pct, -7, 0.5, -7)
        valueLbl.Text = tostring(newVal) .. (suffix or "")
        if onChange then pcall(onChange, newVal) end
    end
    apply(Settings[key])
    local draggingSlider = false
    local function setFromAbsX(absX)
        local relX = absX - hitArea.AbsolutePosition.X
        local pct = math.clamp(relX / hitArea.AbsoluteSize.X, 0, 1)
        local raw = minVal + pct * (maxVal - minVal)
        local newVal = math.floor(raw / step + 0.5) * step
        newVal = math.clamp(newVal, minVal, maxVal) apply(newVal)
    end
    hitArea.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingSlider = true setFromAbsX(input.Position.X) end end)
    UserInputService.InputChanged:Connect(function(input) if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then setFromAbsX(input.Position.X) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingSlider = false end end)
end

-- BUILD TABS
local combatTab = UI_Tab("Combat", "Combat")
local visualTab = UI_Tab("Visual", "Visual")
local miscTab   = UI_Tab("Misc",   "Misc")

-- COMBAT
UI_Section(combatTab.Content, "Aimbot Settings")
toggleRefs.Aimbot = UI_Toggle(combatTab.Content, "Enable Aimbot (Hold RMB)", "Aimbot")
UI_Slider(combatTab.Content, "Aim Smoothness", "AimSmoothness", 1, 100, 1, "")
UI_Toggle(combatTab.Content, "Show FOV Circle", "ShowFOV")
UI_Slider(combatTab.Content, "FOV Radius", "FOVRadius", 50, 600, 10, "px")

UI_Section(combatTab.Content, "Silent Aim")
toggleRefs.SilentAim = UI_Toggle(combatTab.Content, "Enable Silent Aim", "SilentAim")

local modeHolder = mk("Frame", { Size = UDim2.new(1,-8,0,36), BackgroundTransparency = 1 }, combatTab.Content)
local headBtn = mk("TextButton", { Size = UDim2.new(0.48,0,1,0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Text = "Head", TextColor3 = Color3.new(1,1,1), Font = FontBold, TextSize = 11, AutoButtonColor = false }, modeHolder)
corner(headBtn, 8)
local bodyBtn = mk("TextButton", { Size = UDim2.new(0.48,0,1,0), Position = UDim2.new(0.52,0,0,0), BackgroundColor3 = Theme.SurfaceAlt, BorderSizePixel = 0, Text = "Body", TextColor3 = Theme.TextMuted, Font = FontBold, TextSize = 11, AutoButtonColor = false }, modeHolder)
corner(bodyBtn, 8)
headBtn.MouseButton1Click:Connect(function() Settings.SilentTargetPart = "Head" headBtn.BackgroundColor3 = Theme.Accent headBtn.TextColor3 = Color3.new(1,1,1) bodyBtn.BackgroundColor3 = Theme.SurfaceAlt bodyBtn.TextColor3 = Theme.TextMuted end)
bodyBtn.MouseButton1Click:Connect(function() Settings.SilentTargetPart = "Body" bodyBtn.BackgroundColor3 = Theme.Accent bodyBtn.TextColor3 = Color3.new(1,1,1) headBtn.BackgroundColor3 = Theme.SurfaceAlt headBtn.TextColor3 = Theme.TextMuted end)

UI_Section(combatTab.Content, "Trigger Bot")
toggleRefs.TriggerBot = UI_Toggle(combatTab.Content, "Enable FOV Trigger Bot", "TriggerBot")
UI_Slider(combatTab.Content, "Fire Delay", "TriggerDelay", 0.01, 0.5, 0.01, "s")

-- VISUAL
UI_Section(visualTab.Content, "Player ESP")
toggleRefs.ESPEnabled = UI_Toggle(visualTab.Content, "Enable ESP", "ESPEnabled")
UI_Toggle(visualTab.Content, "Boxes", "ESPBoxes")
UI_Toggle(visualTab.Content, "Names", "ESPNames")
UI_Toggle(visualTab.Content, "Distance", "ESPDistance")
UI_Toggle(visualTab.Content, "Health Bar", "ESPHealthBar")
UI_Toggle(visualTab.Content, "Skeleton", "ESPSkeleton")
UI_Toggle(visualTab.Content, "Rainbow Box", "ESPRainbow")
UI_Slider(visualTab.Content, "Max Distance", "MaxDistance", 200, 5000, 100, "m")

-- MISC
UI_Section(miscTab.Content, "Targeting")
UI_Toggle(miscTab.Content, "Target Players", "TargetPlayers")
UI_Toggle(miscTab.Content, "Target NPCs (Workspace scan)", "TargetNPCs")
mk("TextLabel", { Size = UDim2.new(1,-16,0,30), BackgroundTransparency = 1, Text = "NPC scan iterates Workspace children each frame. Turn off if laggy.", TextColor3 = Theme.TextMuted, Font = FontMedium, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, miscTab.Content)

UI_Section(miscTab.Content, "Panic")
local panicKeyRow = mk("Frame", { Size = UDim2.new(1,-8,0,38), BackgroundColor3 = Theme.SurfaceAlt, BorderSizePixel = 0 }, miscTab.Content)
corner(panicKeyRow, 8)
stroke(panicKeyRow, Theme.Border, 1, 0.5)
mk("TextLabel", { Size = UDim2.new(1,-100,1,0), Position = UDim2.new(0,14,0,0), BackgroundTransparency = 1, Text = "Panic Key", TextColor3 = Theme.Text, Font = FontMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, panicKeyRow)
local panicKeyBadge = mk("TextLabel", { Size = UDim2.new(0,70,0,22), Position = UDim2.new(1,-78,0.5,-11), BackgroundColor3 = Theme.Bg, Text = "X", TextColor3 = Theme.Accent, Font = FontBold, TextSize = 12, Active = false }, panicKeyRow)
corner(panicKeyBadge, 6)

local panicBtn = mk("TextButton", { Size = UDim2.new(1,-8,0,44), BackgroundColor3 = Theme.Err, BorderSizePixel = 0, Text = "PANIC — DISABLE ALL", TextColor3 = Color3.new(1,1,1), Font = FontBold, TextSize = 13, AutoButtonColor = false }, miscTab.Content)
corner(panicBtn, 8)

mk("TextLabel", { Size = UDim2.new(1,-16,0,44), BackgroundTransparency = 1, Text = "Disables Aimbot, Silent Aim, Trigger Bot, and ESP master toggle. Individual ESP sub-options stay saved.", TextColor3 = Theme.TextMuted, Font = FontMedium, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Active = false }, miscTab.Content)

-- Open first tab
combatTab.Active = true
combatTab.Content.Visible = true
TweenService:Create(combatTab.Button, TweenInfo.new(0), { BackgroundColor3 = Color3.fromRGB(30, 26, 48) }):Play()
TweenService:Create(combatTab.Text, TweenInfo.new(0), { TextColor3 = Theme.Text }):Play()
TweenService:Create(combatTab.Indicator, TweenInfo.new(0), { Size = UDim2.new(0,3,0,20) }):Play()

-- PANIC (X only)
local PANIC_KEY = Enum.KeyCode.P -- NEXUS v25

local function panic()
    if toggleRefs.Aimbot      then toggleRefs.Aimbot.Update(false) end
    if toggleRefs.SilentAim   then toggleRefs.SilentAim.Update(false) end
    if toggleRefs.TriggerBot  then toggleRefs.TriggerBot.Update(false) end
    if toggleRefs.ESPEnabled  then toggleRefs.ESPEnabled.Update(false) end
    print("[Nexus] PANIC — features disabled.")
end

onClick(panicBtn, panic)
panicBtn.MouseEnter:Connect(function() TweenService:Create(panicBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(255, 120, 135) }):Play() end)
panicBtn.MouseLeave:Connect(function() TweenService:Create(panicBtn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Err }):Play() end)

-- LOGIC
local function getClosestTargetInFov()
    local mousePos = UserInputService:GetMouseLocation()
    local bestTarget, bestDist = nil, math.huge
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

    for _, c in ipairs(getCandidates()) do
        local char = c.char
        if not isCharAlive(char) then continue end
        local targetPart = getTargetPart(char, Settings.SilentTargetPart)
        if not targetPart then continue end

        if myRoot then
            local tr = char:FindFirstChild("HumanoidRootPart")
            if tr and (myRoot.Position - tr.Position).Magnitude > Settings.TriggerRange then continue end
        end

        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
        if not onScreen then continue end

        local dist2d = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
        if dist2d < Settings.FOVRadius and dist2d < bestDist then
            bestDist = dist2d
            bestTarget = { char = char, part = targetPart, name = c.name }
        end
    end
    return bestTarget
end

-- TRIGGER BOT (with wall check)
local function checkTriggerBot()
    if not Settings.TriggerBot then return end

    local now = tick()
    if now - lastTriggerTime < Settings.TriggerDelay then return end

    local target = getClosestTargetInFov()
    if not target or not target.part then return end
    local targetPart = target.part

    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin

    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = { LocalPlayer.Character, Camera }

    local result = Workspace:Raycast(origin, direction, raycastParams)

    if result then
        local hitChar = result.Instance:FindFirstAncestorOfClass("Model")
        if hitChar == target.char then
            lastTriggerTime = now
            if mouse1click then
                mouse1click()
            elseif mouse1down and mouse1up then
                mouse1down()
                task.wait(0.01)
                mouse1up()
            else
                local VU = game:GetService("VirtualUser")
                VU:CaptureController()
                VU:ClickButton1(Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2))
            end
        end
    end
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end

    -- Panic key (X only)
    if input.KeyCode == PANIC_KEY then
        panic()
        return
    end

    if input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    elseif input.KeyCode == Enum.KeyCode.RightControl then
        unload()
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 and Settings.SilentAim then
        local target = getClosestTargetInFov()
        if target and target.part then
            local saved = Camera.CFrame
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.part.Position)
            task.delay(0.015, function()
                if Camera then Camera.CFrame = saved end
            end)
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if not Running then return end

    -- FOV Circle
    if Settings.ShowFOV or Settings.TriggerBot or Settings.Aimbot or Settings.SilentAim then
        FOVCircle.Visible = true
        FOVCircle.Radius = Settings.FOVRadius
        FOVCircle.Position = UserInputService:GetMouseLocation()
    else
        FOVCircle.Visible = false
    end

    -- Aimbot
    if Settings.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosestTargetInFov()
        if target and target.part then
            local screenPos, onScreen = Camera:WorldToViewportPoint(target.part.Position)
            if onScreen then
                local current = UserInputService:GetMouseLocation()
                local goal = Vector2.new(screenPos.X, screenPos.Y)
                local delta = (goal - current) / math.max(1, (Settings.AimSmoothness / 10))
                mousemoverel(delta.X, delta.Y)
            end
        end
    end

    -- Trigger Bot
    if Settings.TriggerBot then
        pcall(checkTriggerBot)
    end
end)

-- ESP LOGIC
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
    v.HpBg.Filled = true  v.HpFill.Filled = true

    for i = 1, BoneCount do
        local ln = Drawing.new("Line")
        ln.Thickness = 1 ln.Transparency = 1 ln.Visible = false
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

local function hideVisual(v)
    if not v then return end
    v.Box.Visible    = false
    v.Name.Visible   = false
    v.Dist.Visible   = false
    v.HpBg.Visible   = false
    v.HpFill.Visible = false
    for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end
end

RunService.RenderStepped:Connect(function()
    if not Running then return end
    pcall(function()
        local charSet = {}
        local charList = {}

        if Settings.TargetPlayers then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    charSet[p.Character] = true
                    table.insert(charList, { char = p.Character, name = p.Name })
                end
            end
        end
        if Settings.TargetNPCs then
            for _, o in ipairs(Workspace:GetChildren()) do
                if isNPC(o) then
                    charSet[o] = true
                    table.insert(charList, { char = o, name = o.Name })
                end
            end
        end

        -- Cleanup removed characters entirely (respawn, despawn, leave)
        for char, v in pairs(PlayerEntries) do
            if not charSet[char] then
                removeVisual(v)
                PlayerEntries[char] = nil
            end
        end

        for _, e in ipairs(charList) do
            local char = e.char
            local hum = char:FindFirstChildOfClass("Humanoid")

            -- BUG FIX: dead/removed characters → hide stale drawings instead of leaving them frozen
            if not hum or hum.Health <= 0 then
                local v = PlayerEntries[char]
                if v then hideVisual(v) end
                continue
            end

            if not PlayerEntries[char] then PlayerEntries[char] = createVisual() end
            local v = PlayerEntries[char]

            if Settings.ESPEnabled then
                local root = getAnchor(char)
                if root then
                    local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
                    local dist = (root.Position - Camera.CFrame.Position).Magnitude

                    if onScreen and pos.Z > 0.5 and dist <= Settings.MaxDistance then
                        local color = Settings.ESPRainbow and rainbowColor() or Settings.EnemyColor
                        local z = math.max(pos.Z, 1)
                        local sx = math.clamp(1800 / z, 10, 400)
                        local sy = math.clamp(2800 / z, 14, 620)
                        local topX, topY = pos.X - sx/2, pos.Y - sy/2

                        v.Box.Size = Vector2.new(sx, sy) v.Box.Position = Vector2.new(topX, topY)
                        v.Box.Color = color v.Box.Thickness = 1 v.Box.Visible = Settings.ESPBoxes
                        v.Name.Text = e.name v.Name.Position = Vector2.new(pos.X, topY - 26) v.Name.Color = color v.Name.Visible = Settings.ESPNames
                        v.Dist.Text = "[" .. math.floor(dist) .. "m]" v.Dist.Position = Vector2.new(pos.X, topY - 12) v.Dist.Color = color v.Dist.Visible = Settings.ESPDistance

                        if Settings.ESPHealthBar then
                            local maxHp = math.max(1, hum.MaxHealth)
                            local hpPct = math.clamp(hum.Health / maxHp, 0, 1)
                            local barW, barX, barY, barH = 3, topX - 7, topY, sy
                            local hpColor = hpPct > 0.5 and Color3.fromRGB(74, 222, 128) or (hpPct > 0.25 and Color3.fromRGB(255, 200, 87) or Color3.fromRGB(255, 85, 102))
                            v.HpBg.Size = Vector2.new(barW + 2, barH + 2) v.HpBg.Position = Vector2.new(barX - 1, barY - 1) v.HpBg.Color = Color3.new(0,0,0) v.HpBg.Visible = true
                            local fillH = barH * hpPct
                            v.HpFill.Size = Vector2.new(barW, math.max(0, fillH)) v.HpFill.Position = Vector2.new(barX, barY + (barH - fillH)) v.HpFill.Color = hpColor v.HpFill.Visible = true
                        else v.HpBg.Visible = false v.HpFill.Visible = false end

                        if Settings.ESPSkeleton then
                            for i, pair in ipairs(BonePairs) do
                                local ln = v.SkeletonLines[i]
                                local partA, partB = char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2])
                                if partA and partB then
                                    local a2, aOn = Camera:WorldToViewportPoint(partA.Position)
                                    local b2, bOn = Camera:WorldToViewportPoint(partB.Position)
                                    if aOn and bOn and a2.Z > 0.5 and b2.Z > 0.5 then
                                        ln.From = Vector2.new(a2.X, a2.Y) ln.To = Vector2.new(b2.X, b2.Y) ln.Color = color ln.Visible = true
                                    else ln.Visible = false end
                                else ln.Visible = false end
                            end
                        else for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end end
                    else
                        hideVisual(v)
                    end
                else
                    hideVisual(v)
                end
            else
                hideVisual(v)
            end
        end
    end)
end)

Players.PlayerRemoving:Connect(function(p)
    if p.Character and PlayerEntries[p.Character] then
        removeVisual(PlayerEntries[p.Character])
        PlayerEntries[p.Character] = nil
    end
    -- fallback: any orphaned entries for this player's old characters
    for char, v in pairs(PlayerEntries) do
        if Players:GetPlayerFromCharacter(char) == p then
            removeVisual(v)
            PlayerEntries[char] = nil
        end
    end
end)

print("[Nexus Aim Helper v2] Loaded! (Insert/RightShift = UI, RightCtrl = unload, X = PANIC)")
