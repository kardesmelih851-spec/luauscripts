
--[[
    ╔══════════════════════════════════════════════════════════╗
    ║   NEXUS ADMIN v2.1 — FULL REDESIGN                      ║
    ║   • Command bar + categorized sidebar (no feature keys) ║
    ║   • 300+ commands · IY-inspired · themes · toasts        ║
    ║   • Autocomplete · history · fuzzy search                ║
    ║   Luau · Roblox Executor                                ║
    ╚══════════════════════════════════════════════════════════╝
]]

local Players           = game:GetService("Players")
local CoreGui           = game:GetService("CoreGui")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Lighting          = game:GetService("Lighting")
local HttpService       = game:GetService("HttpService")
local Workspace         = game:GetService("Workspace")
local TeleportService   = game:GetService("TeleportService")
local VirtualUser       = game:GetService("VirtualUser")
local SoundService      = game:GetService("SoundService")
local TextService       = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera
local Mouse       = LocalPlayer:GetMouse()

pcall(function() if getgenv then getgenv().NEXUS_LOADED = true end end)
pcall(function() if CoreGui:FindFirstChild("NexusAdmin") then CoreGui.NexusAdmin:Destroy() end end)
pcall(function()
    if gethui and gethui():FindFirstChild("NexusAdmin") then gethui().NexusAdmin:Destroy() end
end)

-- ═══════════════════════════════════════════
-- HELPERS
-- ═══════════════════════════════════════════
local function protectGui(gui)
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
    local parent = CoreGui
    pcall(function() if gethui then parent = gethui() end end)
    gui.Parent = parent
end

local function getRoot(char)
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.RootPart then return hum.RootPart end
    return char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("Torso")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("Head")
end

local function getHum(char)
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function lpChar() return LocalPlayer.Character end
local function lpRoot() return getRoot(lpChar()) end
local function lpHum()  return getHum(lpChar()) end

local function isR15(char)
    local h = getHum(char or lpChar())
    return h and h.RigType == Enum.HumanoidRigType.R15
end

local function findPlayer(query)
    if not query or query == "" then return nil end
    query = string.lower(query)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and string.lower(p.Name) == query then return p end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and string.find(string.lower(p.Name), query, 1, true) then return p end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and string.find(string.lower(p.DisplayName), query, 1, true) then return p end
    end
    return nil
end

local function copyText(str)
    return pcall(function()
        if setclipboard then setclipboard(str)
        elseif toclipboard then toclipboard(str)
        elseif Clipboard and Clipboard.set then Clipboard.set(str)
        else error("no clipboard") end
    end)
end

-- ═══════════════════════════════════════════
-- THEME
-- ═══════════════════════════════════════════
local THEMES = {
    { id = "apex",   name = "Apex Green",   accent = Color3.fromRGB(0, 255, 130),  glow = Color3.fromRGB(120, 255, 190) },
    { id = "cyan",   name = "Cyber Cyan",   accent = Color3.fromRGB(0, 229, 255),  glow = Color3.fromRGB(160, 245, 255) },
    { id = "violet", name = "Neon Violet",  accent = Color3.fromRGB(175, 120, 255),glow = Color3.fromRGB(210, 175, 255) },
    { id = "ember",  name = "Ember Orange", accent = Color3.fromRGB(255, 165, 60),  glow = Color3.fromRGB(255, 210, 150) },
    { id = "pink",   name = "Hot Pink",     accent = Color3.fromRGB(255, 85, 175),  glow = Color3.fromRGB(255, 175, 220) },
}
local themeIndex = 1
local function theme() return THEMES[themeIndex] end

-- registries so theme changes repaint live elements
local ThemeStrokes = {}   -- UIStroke
local ThemeAccents = {}   -- TextLabel/TextButton using accent color
local ThemeAccentBG = {}  -- frames/buttons tinted with accent (low alpha via blend)
local function bindStroke(s) table.insert(ThemeStrokes, s) end
local function bindAccent(t) table.insert(ThemeAccents, t) end

local function applyTheme()
    local t = theme()
    for _, s in ipairs(ThemeStrokes) do
        if s.Parent then s.Color = t.accent end
    end
    for _, o in ipairs(ThemeAccents) do
        if o.Parent then o.TextColor3 = t.accent end
    end
end

-- ═══════════════════════════════════════════
-- GUI ROOT
-- ═══════════════════════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NexusAdmin"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 1e9
ScreenGui.IgnoreGuiInset = true
protectGui(ScreenGui)

local function New(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end

local function Round(inst, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r or 10) }, inst)
end

local function Stroke(inst, color, thickness, transparency)
    local s = New("UIStroke", {
        Color = color, Thickness = thickness or 1,
        Transparency = transparency or 0.25, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, inst)
    return s
end

-- palette
local C = {
    bg       = Color3.fromRGB(7, 9, 13),
    topbar   = Color3.fromRGB(11, 14, 19),
    panel    = Color3.fromRGB(10, 13, 18),
    panel2   = Color3.fromRGB(13, 17, 23),
    input    = Color3.fromRGB(5, 7, 11),
    line     = Color3.fromRGB(28, 36, 46),
    text     = Color3.fromRGB(225, 240, 235),
    dim      = Color3.fromRGB(120, 140, 135),
    faint    = Color3.fromRGB(60, 80, 75),
    ok       = Color3.fromRGB(120, 255, 185),
    err      = Color3.fromRGB(255, 95, 105),
    warn     = Color3.fromRGB(255, 205, 90),
}

local Window = New("Frame", {
    Name = "Window",
    Size = UDim2.new(0, 920, 0, 540),
    Position = UDim2.new(0.5, -460, 0.5, -270),
    BackgroundColor3 = C.bg,
    BackgroundTransparency = 0.02,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, ScreenGui)
Round(Window, 14)
local WindowStroke = Stroke(Window, theme().accent, 1.5, 0.1)
bindStroke(WindowStroke)

-- subtle top gradient overlay
New("UIGradient", {
    Rotation = 90,
    Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(160, 160, 160)),
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.96),
        NumberSequenceKeypoint.new(1, 1),
    }),
}, Window)

-- ═══════════════════════════════════════════
-- TOP BAR
-- ═══════════════════════════════════════════
local TopBar = New("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = C.topbar,
    BorderSizePixel = 0,
    ZIndex = 20,
}, Window)
Round(TopBar, 14)
New("Frame", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 1, -14),
    BackgroundColor3 = C.topbar,
    BorderSizePixel = 0,
    ZIndex = 20,
}, TopBar)

-- logo diamond
local LogoMark = New("TextLabel", {
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(0, 12, 0.5, -13),
    BackgroundTransparency = 1,
    Text = "◆",
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    TextColor3 = theme().accent,
    ZIndex = 22,
}, TopBar)
bindAccent(LogoMark)

local TitleLabel = New("TextLabel", {
    Size = UDim2.new(0, 220, 1, 0),
    Position = UDim2.new(0, 44, 0, 0),
    BackgroundTransparency = 1,
    Text = "NEXUS ADMIN",
    TextColor3 = C.text,
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 22,
}, TopBar)

New("TextLabel", {
    Size = UDim2.new(0, 60, 1, 0),
    Position = UDim2.new(0, 172, 0, 0),
    BackgroundTransparency = 1,
    Text = "v2.1",
    TextColor3 = C.faint,
    TextSize = 11,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 22,
}, TopBar)

-- website copy button
local WebBtn = New("TextButton", {
    Size = UDim2.new(0, 158, 0, 24),
    Position = UDim2.new(0, 240, 0.5, -12),
    BackgroundColor3 = C.panel2,
    Text = "https://nxpremium.github.io/",
    TextColor3 = theme().accent,
    TextSize = 11,
    Font = Enum.Font.Code,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    ZIndex = 22,
}, TopBar)
Round(WebBtn, 6)
local WebStroke = Stroke(WebBtn, theme().accent, 1, 0.5)
bindStroke(WebStroke)
bindAccent(WebBtn)
WebBtn.MouseEnter:Connect(function()
    TweenService:Create(WebBtn, TweenInfo.new(0.15), { BackgroundColor3 = C.line }):Play()
    WebStroke.Transparency = 0.15
end)
WebBtn.MouseLeave:Connect(function()
    TweenService:Create(WebBtn, TweenInfo.new(0.15), { BackgroundColor3 = C.panel2 }):Play()
    WebStroke.Transparency = 0.5
end)
WebBtn.MouseButton1Click:Connect(function()
    local ok = copyText("https://nxpremium.github.io/")
    WebBtn.Text = ok and "copied!" or "copy failed"
    WebBtn.TextColor3 = ok and C.ok or C.err
    task.delay(1.2, function()
        if WebBtn.Parent then
            WebBtn.Text = "https://nxpremium.github.io/"
            WebBtn.TextColor3 = theme().accent
        end
    end)
end)

-- theme cycle button
local ThemeBtn = New("TextButton", {
    Size = UDim2.new(0, 110, 0, 24),
    Position = UDim2.new(0, 406, 0.5, -12),
    BackgroundColor3 = C.panel2,
    Text = "◈ " .. theme().name,
    TextColor3 = C.dim,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    ZIndex = 22,
}, TopBar)
Round(ThemeBtn, 6)
Stroke(ThemeBtn, C.line, 1, 0.4)

-- window buttons
local function makeWinBtn(text, color, hover, xOffset, fontSize)
    local btn = New("TextButton", {
        Size = UDim2.new(0, 27, 0, 27),
        Position = UDim2.new(1, xOffset, 0.5, -13),
        BackgroundColor3 = color,
        Text = text,
        TextColor3 = C.text,
        TextSize = fontSize or 13,
        Font = Enum.Font.Gotham,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        ZIndex = 23,
    }, TopBar)
    Round(btn, 7)
    btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = hover }):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = color }):Play() end)
    return btn
end
local CloseBtn = makeWinBtn("✕", Color3.fromRGB(66, 22, 28), Color3.fromRGB(130, 35, 45), -36)
CloseBtn.TextColor3 = Color3.fromRGB(255, 130, 130)
local MaxBtn  = makeWinBtn("▢", Color3.fromRGB(18, 32, 48), Color3.fromRGB(30, 55, 80), -68)
MaxBtn.TextColor3 = Color3.fromRGB(130, 200, 255)
local MinBtn  = makeWinBtn("—", Color3.fromRGB(17, 40, 30), Color3.fromRGB(28, 70, 48), -100)
MinBtn.TextColor3 = Color3.fromRGB(120, 255, 170)

-- drag
local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Window.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Window.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ═══════════════════════════════════════════
-- BODY LAYOUT
-- ═══════════════════════════════════════════
local Body = New("Frame", {
    Name = "Body",
    Size = UDim2.new(1, 0, 1, -66),
    Position = UDim2.new(0, 0, 0, 40),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 5,
}, Window)

-- ── SIDEBAR ──
local Sidebar = New("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 186, 1, -12),
    Position = UDim2.new(0, 6, 0, 6),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    ZIndex = 6,
}, Body)
Round(Sidebar, 10)
Stroke(Sidebar, C.line, 1, 0.45)

-- search box
local SearchBox = New("TextBox", {
    Size = UDim2.new(1, -14, 0, 28),
    Position = UDim2.new(0, 7, 0, 7),
    BackgroundColor3 = C.input,
    PlaceholderText = "🔍  search commands...",
    PlaceholderColor3 = C.faint,
    Text = "",
    TextColor3 = C.text,
    TextSize = 11,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
    ZIndex = 8,
}, Sidebar)
Round(SearchBox, 7)
local SearchStroke = Stroke(SearchBox, C.line, 1, 0.35)
SearchBox.Focused:Connect(function() SearchStroke.Color = theme().accent; SearchStroke.Transparency = 0.1 end)
SearchBox.FocusLost:Connect(function() SearchStroke.Color = C.line; SearchStroke.Transparency = 0.35 end)

New("TextLabel", {
    Size = UDim2.new(1, -14, 0, 16),
    Position = UDim2.new(0, 10, 0, 42),
    BackgroundTransparency = 1,
    Text = "CATEGORIES",
    TextColor3 = C.faint,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 8,
}, Sidebar)

local CatList = New("ScrollingFrame", {
    Size = UDim2.new(1, -8, 1, -66),
    Position = UDim2.new(0, 4, 0, 60),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = theme().accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 8,
}, Sidebar)
New("UIListLayout", {
    Padding = UDim.new(0, 3),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, CatList)

-- ── COMMAND LIST ──
local ListPanel = New("Frame", {
    Name = "ListPanel",
    Size = UDim2.new(0, 300, 1, -12),
    Position = UDim2.new(0, 198, 0, 6),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    ZIndex = 6,
}, Body)
Round(ListPanel, 10)
Stroke(ListPanel, C.line, 1, 0.45)

local ListHeader = New("TextLabel", {
    Size = UDim2.new(1, -16, 0, 26),
    Position = UDim2.new(0, 12, 0, 8),
    BackgroundTransparency = 1,
    Text = "ALL COMMANDS",
    TextColor3 = theme().accent,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 8,
}, ListPanel)
bindAccent(ListHeader)

local ListCount = New("TextLabel", {
    Size = UDim2.new(0, 70, 0, 26),
    Position = UDim2.new(1, -82, 0, 8),
    BackgroundTransparency = 1,
    Text = "0 cmds",
    TextColor3 = C.faint,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 8,
}, ListPanel)

local CmdList = New("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -46),
    Position = UDim2.new(0, 6, 0, 40),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = theme().accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 8,
}, ListPanel)
New("UIListLayout", {
    Padding = UDim.new(0, 3),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, CmdList)

-- ── CONSOLE ──
local ConsolePanel = New("Frame", {
    Name = "Console",
    Size = UDim2.new(1, -510, 1, -12),
    Position = UDim2.new(0, 504, 0, 6),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    ZIndex = 6,
}, Body)
Round(ConsolePanel, 10)
Stroke(ConsolePanel, C.line, 1, 0.45)

New("TextLabel", {
    Size = UDim2.new(1, -16, 0, 26),
    Position = UDim2.new(0, 12, 0, 8),
    BackgroundTransparency = 1,
    Text = "CONSOLE",
    TextColor3 = C.faint,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 8,
}, ConsolePanel)

local Output = New("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -84),
    Position = UDim2.new(0, 6, 0, 36),
    BackgroundColor3 = C.input,
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = theme().accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ZIndex = 8,
}, ConsolePanel)
Round(Output, 7)
local OutputPad = New("UIPadding", {
    PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7),
}, Output)
local OutputLayout = New("UIListLayout", {
    Padding = UDim.new(0, 2),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Output)
OutputLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Output.CanvasSize = UDim2.new(0, 0, 0, OutputLayout.AbsoluteContentSize.Y + 12)
    task.defer(function()
        Output.CanvasPosition = Vector2.new(0, Output.AbsoluteCanvasSize.Y)
    end)
end)

-- command input
local InputBar = New("Frame", {
    Size = UDim2.new(1, -12, 0, 34),
    Position = UDim2.new(0, 6, 1, -40),
    BackgroundColor3 = C.input,
    BorderSizePixel = 0,
    ZIndex = 9,
}, ConsolePanel)
Round(InputBar, 8)
local InputStroke = Stroke(InputBar, theme().accent, 1, 0.55)
bindStroke(InputStroke)

New("TextLabel", {
    Size = UDim2.new(0, 18, 1, 0),
    Position = UDim2.new(0, 9, 0, 0),
    BackgroundTransparency = 1,
    Text = "❯",
    TextColor3 = theme().accent,
    TextSize = 14,
    Font = Enum.Font.Code,
    ZIndex = 11,
}, InputBar)

local GhostLabel = New("TextLabel", {
    Size = UDim2.new(1, -34, 1, 0),
    Position = UDim2.new(0, 26, 0, 0),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = C.faint,
    TextSize = 12,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 10,
}, InputBar)

local CommandBar = New("TextBox", {
    Size = UDim2.new(1, -34, 1, 0),
    Position = UDim2.new(0, 26, 0, 0),
    BackgroundTransparency = 1,
    PlaceholderText = "type a command…  (help · tab · ↑↓)",
    PlaceholderColor3 = Color3.fromRGB(70, 95, 88),
    Text = "",
    TextColor3 = C.text,
    TextSize = 12,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    ZIndex = 11,
}, InputBar)
CommandBar.Focused:Connect(function()
    InputStroke.Transparency = 0.05
    WindowStroke.Transparency = 0.0
end)
CommandBar.FocusLost:Connect(function()
    InputStroke.Transparency = 0.55
    WindowStroke.Transparency = 0.1
end)

-- ═══════════════════════════════════════════
-- TOASTS
-- ═══════════════════════════════════════════
local ToastHolder = New("Frame", {
    Size = UDim2.new(0, 300, 1, -20),
    Position = UDim2.new(1, -316, 0, 10),
    BackgroundTransparency = 1,
    ZIndex = 100,
}, ScreenGui)
New("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
}, ToastHolder)

local toastOrder = 0
local function toast(msg, kind)
    toastOrder += 1
    local accent = kind == "err" and C.err or kind == "warn" and C.warn or theme().accent
    local t = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = C.topbar,
        BorderSizePixel = 0,
        LayoutOrder = toastOrder,
        ZIndex = 101,
    }, ToastHolder)
    Round(t, 9)
    Stroke(t, accent, 1, 0.25)
    New("Frame", {
        Size = UDim2.new(0, 3, 1, -12),
        Position = UDim2.new(0, 5, 0, 6),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        ZIndex = 102,
    }, t)
    local lbl = New("TextLabel", {
        Size = UDim2.new(1, -22, 0, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(msg),
        TextColor3 = C.text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, t)
    -- auto size
    task.defer(function()
        local ts = TextService:GetTextSize(lbl.Text, 12, lbl.Font, Vector2.new(lbl.AbsoluteSize.X - 8, 1000))
        local h = math.max(30, ts.Y + 14)
        lbl.Size = UDim2.new(1, -22, 0, ts.Y + 4)
        lbl.Position = UDim2.new(0, 14, 0, (h - ts.Y - 4) / 2)
        t.Size = UDim2.new(1, 0, 0, h)
    end)
    t.BackgroundTransparency = 1
    lbl.TextTransparency = 1
    TweenService:Create(t, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
    TweenService:Create(lbl, TweenInfo.new(0.22), { TextTransparency = 0 }):Play()
    task.delay(3.4, function()
        if not t.Parent then return end
        local out = TweenService:Create(t, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        local out2 = TweenService:Create(lbl, TweenInfo.new(0.25), { TextTransparency = 1 })
        out:Play(); out2:Play()
        out.Completed:Wait()
        t:Destroy()
    end)
end

-- ═══════════════════════════════════════════
-- CONSOLE LOG
-- ═══════════════════════════════════════════
local MAX_LINES, lineCount = 300, 0
local function Nexus_Log(msg, kind)
    if lineCount >= MAX_LINES then
        local first = Output:FindFirstChildWhichIsA("TextLabel")
        if first then first:Destroy(); lineCount -= 1 end
    end
    local color = C.ok
    if kind == "err" then color = C.err
    elseif kind == "warn" then color = C.warn
    elseif kind == "dim" then color = C.dim
    elseif kind == "info" then color = C.text end
    local lbl = New("TextLabel", {
        Size = UDim2.new(1, -4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = "› " .. tostring(msg),
        TextColor3 = color,
        TextSize = 11,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 9,
    }, Output)
    lbl.LayoutOrder = lineCount
    lineCount += 1
end
local function log(msg) Nexus_Log(msg) end
local function logOk(msg) Nexus_Log(msg, "ok") end
local function logErr(msg) Nexus_Log(msg, "err") end

-- ═══════════════════════════════════════════
-- WINDOW CONTROLS
-- ═══════════════════════════════════════════
local normalSize = UDim2.new(0, 920, 0, 540)
local normalPos  = Window.Position
local windowState = "normal"

local function tweenWin(size, pos)
    TweenService:Create(Window, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = size, Position = pos,
    }):Play()
end

MinBtn.MouseButton1Click:Connect(function()
    if windowState == "minimized" then
        windowState = "normal"
        Body.Visible = true
        tweenWin(normalSize, normalPos)
        MinBtn.Text = "—"
    else
        if windowState == "normal" then normalSize = Window.Size; normalPos = Window.Position end
        windowState = "minimized"
        Body.Visible = false
        tweenWin(UDim2.new(0, 340, 0, 40), Window.Position)
        MinBtn.Text = "▢"
    end
    local f = Window:FindFirstChild("NexusFooter")
    if f then f.Visible = (windowState ~= "minimized") end
end)

MaxBtn.MouseButton1Click:Connect(function()
    if windowState == "maximized" then
        windowState = "normal"
        tweenWin(normalSize, normalPos)
        MaxBtn.Text = "▢"
    else
        if windowState == "normal" then normalSize = Window.Size; normalPos = Window.Position end
        windowState = "maximized"
        Body.Visible = true
        tweenWin(UDim2.new(1, -20, 1, -20), UDim2.new(0, 10, 0, 10))
        MaxBtn.Text = "❐"
    end
end)

-- ═══════════════════════════════════════════
-- STATE / BINDINGS
-- ═══════════════════════════════════════════
local flySpeed, flying = 50, false
local bodyVelocity, bodyGyro
local wsValue, wsActive = 16, false
local noclip, noclipConnection = false, nil
local carFlying, carBV, carBG = false, nil, nil
local flinging, walkflinging = false, false
local lastDeath = nil
local spawnpoint, spawnpos, spDelay = false, nil, 0.1
local waypoints = {}
local tweenSpeed = 1
local freecamSpeed = 60
local OrgDestroyHeight = Workspace.FallenPartsDestroyHeight
local origLighting = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    GlobalShadows = Lighting.GlobalShadows,
}

local conn = {}
local function bind(key, c)
    if conn[key] then pcall(function() conn[key]:Disconnect() end) end
    conn[key] = c
    return c
end
local function unbind(key)
    if conn[key] then pcall(function() conn[key]:Disconnect() end); conn[key] = nil end
end
local function isBound(key) return conn[key] ~= nil end

local function safeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        Nexus_Log("Error: " .. tostring(err), "err")
        warn("[Nexus] " .. tostring(err))
    end
    return ok, err
end

-- ═══════════════════════════════════════════
-- COMMAND ENGINE
-- ═══════════════════════════════════════════
local Commands, CommandOrder = {}, {}
local Categories = {
    { id = "movement",  label = "🚀 Movement",  },
    { id = "teleport",  label = "📍 Teleport",  },
    { id = "player",    label = "🧍 Player",    },
    { id = "visual",    label = "👁 Visual",    },
    { id = "world",     label = "🌍 World",     },
    { id = "fun",       label = "🎲 Fun",       },
    { id = "combat",    label = "⚔ Combat",     },
    { id = "tools",     label = "🧰 Tools",     },
    { id = "server",    label = "🌐 Server",    },
    { id = "util",      label = "⚙ Util",       },
}
local activeCat = nil -- nil = all

local function register(name, cat, desc, payload, aliases)
    local entry = { name = name, cat = cat, desc = desc, payload = payload }
    local isNew = (Commands[name] == nil)
    Commands[name] = entry
    if isNew then
        table.insert(CommandOrder, name)
    end
    if aliases then
        for _, a in ipairs(aliases) do
            Commands[a] = entry
        end
    end
    return entry
end

-- ═══════════════════════════════════════════
-- SIDEBAR / LIST RENDERING
-- ═══════════════════════════════════════════
local refreshCmdList -- forward declaration (used by refreshSidebar)
local catButtons = {}
local function refreshSidebar()
    for _, b in ipairs(catButtons) do b:Destroy() end
    catButtons = {}

    local counts = { ["__all"] = #CommandOrder }
    for _, c in ipairs(Categories) do counts[c.id] = 0 end
    for _, name in ipairs(CommandOrder) do
        local e = Commands[name]
        if e then counts[e.cat] = (counts[e.cat] or 0) + 1 end
    end

    local function makeCat(id, label, order)
        local selected = (activeCat == id) or (id == "__all" and activeCat == nil)
        local btn = New("TextButton", {
            Size = UDim2.new(1, -6, 0, 30),
            BackgroundColor3 = selected and C.panel2 or Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = selected and 0 or 1,
            Text = "",
            BorderSizePixel = 0,
            AutoButtonColor = false,
            LayoutOrder = order,
            ZIndex = 9,
        }, CatList)
        Round(btn, 7)
        local bar = New("Frame", {
            Size = UDim2.new(0, 3, 0, 16),
            Position = UDim2.new(0, 4, 0.5, -8),
            BackgroundColor3 = selected and theme().accent or Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = selected and 0 or 1,
            BorderSizePixel = 0,
            ZIndex = 10,
        }, btn)
        local lbl = New("TextLabel", {
            Size = UDim2.new(1, -34, 1, 0),
            Position = UDim2.new(0, 14, 0, 0),
            BackgroundTransparency = 1,
            Text = label,
            TextColor3 = selected and C.text or C.dim,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 10,
        }, btn)
        local cnt = New("TextLabel", {
            Size = UDim2.new(0, 30, 1, 0),
            Position = UDim2.new(1, -34, 0, 0),
            BackgroundTransparency = 1,
            Text = tostring(counts[id] or 0),
            TextColor3 = C.faint,
            TextSize = 10,
            Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 10,
        }, btn)
        btn.MouseEnter:Connect(function()
            if not selected then lbl.TextColor3 = C.text end
        end)
        btn.MouseLeave:Connect(function()
            if not selected then lbl.TextColor3 = C.dim end
        end)
        btn.MouseButton1Click:Connect(function()
            if id == "__all" then
                activeCat = nil
            elseif activeCat == id then
                activeCat = nil
            else
                activeCat = id
            end
            refreshSidebar()
            refreshCmdList()
        end)
        table.insert(catButtons, btn)
    end

    makeCat("__all", "📋  All", 0)
    for i, c in ipairs(Categories) do
        makeCat(c.id, c.label, i)
    end
end

local cmdButtons = {}
refreshCmdList = function()
    for _, b in ipairs(cmdButtons) do b:Destroy() end
    cmdButtons = {}
    local q = string.lower(SearchBox.Text)
    local shown = 0
    for idx, name in ipairs(CommandOrder) do
        local e = Commands[name]
        if e and e.name == name then -- skip aliases in listing
            local catOk = (activeCat == nil) or (e.cat == activeCat)
            local qOk = q == "" or string.find(string.lower(name), q, 1, true)
                or string.find(string.lower(e.desc), q, 1, true)
            if catOk and qOk then
                shown += 1
                local btn = New("TextButton", {
                    Size = UDim2.new(1, -6, 0, 34),
                    BackgroundColor3 = C.panel2,
                    BackgroundTransparency = 0.35,
                    Text = "",
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    LayoutOrder = idx,
                    ZIndex = 9,
                }, CmdList)
                Round(btn, 7)
                New("TextLabel", {
                    Size = UDim2.new(1, -14, 0, 15),
                    Position = UDim2.new(0, 8, 0, 3),
                    BackgroundTransparency = 1,
                    Text = name,
                    TextColor3 = theme().accent,
                    TextSize = 11,
                    Font = Enum.Font.Code,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 10,
                }, btn)
                New("TextLabel", {
                    Size = UDim2.new(1, -14, 0, 13),
                    Position = UDim2.new(0, 8, 0, 17),
                    BackgroundTransparency = 1,
                    Text = e.desc,
                    TextColor3 = C.dim,
                    TextSize = 9,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 10,
                }, btn)
                btn.MouseEnter:Connect(function()
                    TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundTransparency = 0.1 }):Play()
                end)
                btn.MouseLeave:Connect(function()
                    TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundTransparency = 0.35 }):Play()
                end)
                btn.MouseButton1Click:Connect(function()
                    CommandBar.Text = name
                    executeCommand(name)
                end)
                table.insert(cmdButtons, btn)
            end
        end
    end
    if activeCat then
        local label = activeCat
        for _, c in ipairs(Categories) do
            if c.id == activeCat then label = (c.label:gsub("^%S+%s+", "")) break end
        end
        ListHeader.Text = string.upper(label)
    elseif q ~= "" then
        ListHeader.Text = "SEARCH RESULTS"
    else
        ListHeader.Text = "ALL COMMANDS"
    end
    ListCount.Text = shown .. " cmds"
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(refreshCmdList)

-- ═══════════════════════════════════════════
-- EXECUTE
-- ═══════════════════════════════════════════
local history, historyIndex = {}, 0

function executeCommand(text)
    local args = {}
    for word in string.gmatch(text or "", "%S+") do table.insert(args, word) end
    if #args == 0 then return end
    local cmdName = string.lower(args[1])
    local entry = Commands[cmdName]
    if not entry then
        -- fuzzy: find first command containing the input
        local q = cmdName
        local best = nil
        for _, name in ipairs(CommandOrder) do
            if string.find(name, q, 1, true) then best = name break end
        end
        if best then
            entry = Commands[best]
            cmdName = best
        else
            Nexus_Log("Unknown: " .. cmdName, "err")
            return
        end
    end
    Nexus_Log("> " .. text, "dim")
    local rest = {}
    for i = 2, #args do table.insert(rest, args[i]) end
    safeCall(function() entry.payload(rest, entry) end)
end

-- ghost suggestion
local function updateGhost()
    local txt = string.lower(CommandBar.Text)
    if txt == "" then GhostLabel.Text = "" return end
    if Commands[txt] then GhostLabel.Text = "" return end
    for _, name in ipairs(CommandOrder) do
        if string.sub(name, 1, #txt) == txt and name ~= txt then
            GhostLabel.Text = string.sub(name, #txt + 1)
            return
        end
    end
    GhostLabel.Text = ""
end
CommandBar:GetPropertyChangedSignal("Text"):Connect(updateGhost)

-- input keys: tab complete, history
UserInputService.InputBegan:Connect(function(input, gp)
    if not CommandBar:IsFocused() then return end
    if input.KeyCode == Enum.KeyCode.Tab and GhostLabel.Text ~= "" then
        CommandBar.Text = CommandBar.Text .. GhostLabel.Text
        CommandBar.CursorPosition = #CommandBar.Text + 1
        GhostLabel.Text = ""
    elseif input.KeyCode == Enum.KeyCode.Up and #history > 0 then
        historyIndex = math.max(1, historyIndex - 1)
        CommandBar.Text = history[historyIndex]
    elseif input.KeyCode == Enum.KeyCode.Down and #history > 0 then
        historyIndex = math.min(#history + 1, historyIndex + 1)
        CommandBar.Text = historyIndex > #history and "" or history[historyIndex]
    end
end)

CommandBar.FocusLost:Connect(function(enter)
    if enter then
        local txt = CommandBar.Text
        CommandBar.Text = ""
        GhostLabel.Text = ""
        if txt ~= "" then
            table.insert(history, txt)
            historyIndex = #history + 1
            executeCommand(txt)
        end
        task.defer(function() CommandBar:CaptureFocus() end)
    end
end)

-- ═══════════════════════════════════════════
-- MOVEMENT
-- ═══════════════════════════════════════════
local function enableFly()
    if flying then return end
    local humanoid, rootPart = lpHum(), lpRoot()
    if not humanoid or not rootPart then logErr("No character") return end
    flying = true
    humanoid.PlatformStand = true
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bodyVelocity.Parent = rootPart
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bodyGyro.P = 10000
    bodyGyro.D = 500
    bodyGyro.CFrame = rootPart.CFrame
    bodyGyro.Parent = rootPart
    task.spawn(function()
        while flying and bodyVelocity and bodyGyro do
            local cam = Workspace.CurrentCamera
            local dir = Vector3.zero
            local root = lpRoot()
            if not root then break end
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.E) then dir += Vector3.new(0, -1, 0) end
            if dir.Magnitude > 0 then dir = dir.Unit * flySpeed end
            if bodyVelocity then bodyVelocity.Velocity = dir end
            if bodyGyro then bodyGyro.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector) end
            task.wait()
        end
    end)
    logOk("Fly ON · " .. flySpeed)
end

local function disableFly()
    if not flying then return end
    flying = false
    if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
    local h = lpHum()
    if h then h.PlatformStand = false end
    logOk("Fly OFF")
end

register("fly", "movement", "Toggle fly (WASD + Space/Ctrl)", function()
    if flying then disableFly() else enableFly() end
end, { "f" })
register("unfly", "movement", "Stop fly", function() disableFly() end)
register("flyspeed", "movement", "Fly speed <1-500>", function(args)
    flySpeed = math.clamp(tonumber(args[1]) or 50, 1, 500)
    logOk("Fly speed → " .. flySpeed)
end, { "fs" })

-- CFrame fly (smooth, no physics)
local cfFly, cfSpeed = false, 50
register("cframefly", "movement", "Smooth CFrame fly", function()
    cfFly = not cfFly
    if cfFly then
        local h = lpHum()
        if h then h.PlatformStand = true end
        bind("cframefly", RunService.RenderStepped:Connect(function(dt)
            if not cfFly then return end
            local cam = Workspace.CurrentCamera
            local root = lpRoot()
            if not root then return end
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
            if dir.Magnitude > 0 then
                root.CFrame = root.CFrame + dir.Unit * cfSpeed * dt
            end
        end))
        logOk("CFrameFly ON")
    else
        unbind("cframefly")
        local h = lpHum()
        if h then h.PlatformStand = false end
        logOk("CFrameFly OFF")
    end
end, { "cffly" })
register("cframeflyspeed", "movement", "CFrame fly speed", function(args)
    cfSpeed = math.clamp(tonumber(args[1]) or 50, 1, 500)
    logOk("CFrameFly speed → " .. cfSpeed)
end)

register("noclip", "movement", "Walk through walls", function()
    if noclip then
        noclip = false
        if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
        local char = lpChar()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
        logOk("Noclip OFF")
        return
    end
    noclip = true
    noclipConnection = RunService.Stepped:Connect(function()
        local c = lpChar()
        if not c then return end
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end)
    logOk("Noclip ON")
end, { "nc" })

register("vehicleclip", "movement", "Fly through walls while driving", function()
    if isBound("vclip") then
        unbind("vclip")
        logOk("VehicleClip OFF")
        return
    end
    bind("vclip", RunService.Stepped:Connect(function()
        local h = lpHum()
        if h and h.SeatPart then
            for _, p in ipairs(lpChar():GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end))
    logOk("VehicleClip ON")
end, { "vclip" })

local function getVehicleRoot()
    local hum = lpHum()
    if not hum or not hum.SeatPart then return nil end
    local model = hum.SeatPart:FindFirstAncestorOfClass("Model")
    if model then
        return model.PrimaryPart or model:FindFirstChild("Chassis") or model:FindFirstChildWhichIsA("BasePart")
    end
    return hum.SeatPart
end

register("vfly", "movement", "Vehicle fly (sit in a car first)", function()
    if carFlying then
        carFlying = false
        unbind("vfly")
        if carBV then carBV:Destroy() carBV = nil end
        if carBG then carBG:Destroy() carBG = nil end
        logOk("VehicleFly OFF")
        return
    end
    local root = getVehicleRoot()
    if not root then logErr("Sit in a vehicle first") return end
    carFlying = true
    carBV = Instance.new("BodyVelocity")
    carBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    carBV.Parent = root
    carBG = Instance.new("BodyGyro")
    carBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    carBG.P = 9e4
    carBG.Parent = root
    bind("vfly", RunService.RenderStepped:Connect(function()
        if not carFlying then return end
        local r = getVehicleRoot()
        if not r then return end
        if carBV and carBV.Parent ~= r then carBV.Parent = r; carBG.Parent = r end
        local cam = Workspace.CurrentCamera
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir += Vector3.new(0, -1, 0) end
        if dir.Magnitude > 0 then dir = dir.Unit * flySpeed end
        if carBV then carBV.Velocity = dir end
        if carBG then carBG.CFrame = CFrame.new(r.Position, r.Position + cam.CFrame.LookVector) end
    end))
    logOk("VehicleFly ON")
end, { "carfly" })

register("speed", "movement", "WalkSpeed <n> (loop)", function(args)
    wsValue = math.clamp(tonumber(args[1]) or 50, 1, 500)
    wsActive = true
    bind("speed", RunService.Heartbeat:Connect(function()
        if not wsActive then return end
        local h = lpHum()
        if h and h.WalkSpeed ~= wsValue then h.WalkSpeed = wsValue end
    end))
    local h = lpHum()
    if h then h.WalkSpeed = wsValue end
    logOk("Speed → " .. wsValue)
end, { "walkspeed", "ws" })
register("unspeed", "movement", "Reset WalkSpeed", function()
    wsActive = false
    unbind("speed")
    local h = lpHum()
    if h then h.WalkSpeed = 16 end
    logOk("Speed → 16")
end, { "unwalkspeed", "unws" })

register("jpower", "movement", "JumpPower <n>", function(args)
    local h = lpHum()
    if h then
        h.UseJumpPower = true
        h.JumpPower = tonumber(args[1]) or 75
        logOk("JumpPower → " .. h.JumpPower)
    else logErr("No character") end
end, { "jumppower" })
register("unjpower", "movement", "Reset JumpPower", function()
    local h = lpHum()
    if h then h.JumpPower = 50 end
    logOk("JumpPower → 50")
end)

register("infjump", "movement", "Infinite jump", function()
    if isBound("infjump") then unbind("infjump"); logOk("InfJump OFF") return end
    bind("infjump", UserInputService.JumpRequest:Connect(function()
        local h = lpHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end))
    logOk("InfJump ON")
end)
register("moonjump", "movement", "Low-gravity jump", function()
    if isBound("moon") then unbind("moon"); Workspace.Gravity = 196.2; logOk("MoonJump OFF") return end
    Workspace.Gravity = 50
    bind("moon", RunService.Heartbeat:Connect(function()
        local h = lpHum()
        if h then h.JumpPower = 85 end
    end))
    logOk("MoonJump ON")
end)

register("edgejump", "movement", "Jump right at ledge (IY style)", function()
    if isBound("edgejump") then unbind("edgejump"); logOk("EdgeJump OFF") return end
    bind("edgejump", RunService.Stepped:Connect(function()
        local h, root = lpHum(), lpRoot()
        if not h or not root or h.FloorMaterial ~= Enum.Material.Air then return end
        if h:GetState() == Enum.HumanoidStateType.Freefall then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { lpChar() }
        local forward = root.CFrame.LookVector
        local hit = Workspace:Raycast(root.Position, Vector3.new(forward.X, -5, forward.Z) * 3, params)
        if not hit then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end))
    logOk("EdgeJump ON")
end)

register("spin", "movement", "Spin <speed>", function(args)
    local speed = tonumber(args[1]) or 30
    local root = lpRoot()
    if not root then logErr("No character") return end
    local old = root:FindFirstChild("NexusSpin")
    if old then old:Destroy() end
    local s = Instance.new("BodyAngularVelocity")
    s.Name = "NexusSpin"
    s.MaxTorque = Vector3.new(0, math.huge, 0)
    s.AngularVelocity = Vector3.new(0, speed, 0)
    s.Parent = root
    logOk("Spin ON · " .. speed)
end)
register("unspin", "movement", "Stop spin", function()
    local root = lpRoot()
    if root then local s = root:FindFirstChild("NexusSpin") if s then s:Destroy() end end
    logOk("Spin OFF")
end)

register("tpwalk", "movement", "Teleport-walk <speed>", function(args)
    local speed = tonumber(args[1]) or 1
    unbind("tpwalk")
    bind("tpwalk", RunService.Heartbeat:Connect(function(dt)
        local char, hum = lpChar(), lpHum()
        if not char or not hum then return end
        if hum.MoveDirection.Magnitude > 0 then
            char:TranslateBy(hum.MoveDirection * speed * dt * 10)
        end
    end))
    logOk("TPWalk ON · " .. speed)
end, { "teleportwalk" })
register("untpwalk", "movement", "Stop teleport-walk", function()
    unbind("tpwalk"); logOk("TPWalk OFF")
end)

register("sit", "movement", "Sit", function() local h = lpHum() if h then h.Sit = true end end)
register("unsit", "movement", "Stand", function() local h = lpHum() if h then h.Sit = false end end)

register("float", "movement", "Hover in place (bodyvel)", function()
    if isBound("float") then
        unbind("float")
        local r = lpRoot()
        if r then local b = r:FindFirstChild("NexusFloat") if b then b:Destroy() end end
        logOk("Float OFF")
        return
    end
    local r = lpRoot()
    if not r then logErr("No character") return end
    local b = Instance.new("BodyVelocity")
    b.Name = "NexusFloat"
    b.Velocity = Vector3.zero
    b.MaxForce = Vector3.new(0, math.huge, 0)
    b.Parent = r
    bind("float", RunService.Heartbeat:Connect(function()
        local rr = lpRoot()
        if rr then
            local bb = rr:FindFirstChild("NexusFloat")
            if not bb then
                bb = b:Clone(); bb.Parent = rr
            end
            bb.Velocity = Vector3.zero
        end
    end))
    logOk("Float ON")
end)

register("swim", "movement", "Air swim", function()
    if isBound("swim") then unbind("swim"); logOk("AirSwim OFF") return end
    bind("swim", RunService.Stepped:Connect(function()
        local h = lpHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Swimming) end
    end))
    logOk("AirSwim ON")
end)

register("antivoid", "movement", "Bounce back from the void", function()
    if isBound("antivoid") then unbind("antivoid"); logOk("AntiVoid OFF") return end
    bind("antivoid", RunService.Stepped:Connect(function()
        local root = lpRoot()
        if root and root.Position.Y <= OrgDestroyHeight + 25 then
            root.Velocity = root.Velocity + Vector3.new(0, 300, 0)
            root.CFrame = root.CFrame + Vector3.new(0, 40, 0)
        end
    end))
    logOk("AntiVoid ON")
end)

register("wallwalk", "movement", "Walk on walls", function()
    if isBound("wallwalk") then unbind("wallwalk"); logOk("WallWalk OFF") return end
    bind("wallwalk", RunService.Stepped:Connect(function()
        local h = lpHum()
        if h then h.AutoRotate = false end
        local root = lpRoot()
        if not root then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { lpChar() }
        local right = root.CFrame.RightVector
        local hit = Workspace:Raycast(root.Position, right * 2.5, params)
            or Workspace:Raycast(root.Position, -right * 2.5, params)
        if hit and math.abs(hit.Normal.Y) < 0.3 then
            local up = hit.Normal
            local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            if look.Magnitude < 0.1 then look = Vector3.new(0, 0, -1) end
            root.CFrame = CFrame.lookAt(root.Position, root.Position + look, up)
            root.CFrame = root.CFrame + up * -0.4
        end
    end))
    logOk("WallWalk ON")
end)

register("fling", "movement", "Spin fling (disrupts touch)", function()
    if flinging then
        flinging = false
        unbind("fling")
        local char = lpChar()
        if char then
            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5)
                    v.Massless = false
                elseif v.Name == "NexusFling" then
                    v:Destroy()
                end
            end
        end
        logOk("Fling OFF")
        return
    end
    local char, root = lpChar(), lpRoot()
    if not char or not root then logErr("No character") return end
    for _, child in ipairs(char:GetDescendants()) do
        if child:IsA("BasePart") then
            child.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
            child.Massless = true
        end
    end
    local bambam = Instance.new("BodyAngularVelocity")
    bambam.Name = "NexusFling"
    bambam.Parent = root
    bambam.AngularVelocity = Vector3.new(0, 99999, 0)
    bambam.MaxTorque = Vector3.new(0, math.huge, 0)
    bambam.P = math.huge
    flinging = true
    task.spawn(function()
        while flinging do
            if bambam and bambam.Parent then
                bambam.AngularVelocity = Vector3.new(0, 99999, 0)
                task.wait(0.2)
                bambam.AngularVelocity = Vector3.zero
                task.wait(0.1)
            else break end
        end
    end)
    logOk("Fling ON")
end, { "togglefling" })

register("walkfling", "movement", "Fling others by walking", function()
    if walkflinging then
        walkflinging = false
        logOk("WalkFling OFF")
        return
    end
    walkflinging = true
    task.spawn(function()
        while walkflinging do
            RunService.Heartbeat:Wait()
            local root = lpRoot()
            if not root then continue end
            local vel = root.Velocity
            root.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
            RunService.RenderStepped:Wait()
            if root and root.Parent then root.Velocity = vel end
            RunService.Stepped:Wait()
            if root and root.Parent then root.Velocity = vel + Vector3.new(0, 0.1, 0) end
        end
    end)
    logOk("WalkFling ON")
end)
register("unwalkfling", "movement", "Stop walk fling", function()
    walkflinging = false; logOk("WalkFling OFF")
end)

register("antifling", "movement", "Ignore other players' fling", function()
    if isBound("antifling") then unbind("antifling"); logOk("AntiFling OFF") return end
    bind("antifling", RunService.Stepped:Connect(function()
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                for _, v in ipairs(player.Character:GetDescendants()) do
                    if v:IsA("BasePart") then v.CanCollide = false end
                end
            end
        end
    end))
    logOk("AntiFling ON")
end)

register("spasm", "movement", "Ragdoll spasm", function()
    if isBound("spasm") then unbind("spasm"); logOk("Spasm OFF") return end
    bind("spasm", RunService.Heartbeat:Connect(function()
        local root = lpRoot()
        if root then
            root.Velocity = Vector3.new(
                math.random(-40, 40), math.random(-20, 60), math.random(-40, 40))
            root.Rotation = Vector3.new(math.random(0, 360), math.random(0, 360), math.random(0, 360))
        end
    end))
    logOk("Spasm ON")
end)

register("trip", "movement", "Trip yourself", function()
    local hum, root = lpHum(), lpRoot()
    if hum and root then
        hum:ChangeState(Enum.HumanoidStateType.FallingDown)
        root.Velocity = root.CFrame.LookVector * 30
        logOk("Tripped")
    end
end)

register("fakeout", "movement", "Fake death then get up", function()
    local hum = lpHum()
    if not hum then return end
    hum:ChangeState(Enum.HumanoidStateType.FallingDown)
    task.wait(0.9)
    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    logOk("Fakeout")
end)

register("platformstand", "movement", "PlatformStand (freeze controls)", function()
    local h = lpHum()
    if h then h.PlatformStand = true; logOk("PlatformStand ON") end
end)
register("unplatformstand", "movement", "Release PlatformStand", function()
    local h = lpHum()
    if h then h.PlatformStand = false; logOk("PlatformStand OFF") end
end)

register("gravity", "movement", "Workspace gravity <n>", function(args)
    Workspace.Gravity = tonumber(args[1]) or 196.2
    logOk("Gravity → " .. Workspace.Gravity)
end)
register("ungravity", "movement", "Reset gravity", function()
    Workspace.Gravity = 196.2; logOk("Gravity → 196.2")
end)

register("hipheight", "movement", "HipHeight <n>", function(args)
    local h = lpHum()
    if h then h.HipHeight = tonumber(args[1]) or 2; logOk("HipHeight → " .. h.HipHeight) end
end)

register("bhop", "movement", "Auto bunny-hop", function()
    if isBound("bhop") then unbind("bhop"); logOk("BHop OFF") return end
    bind("bhop", RunService.Stepped:Connect(function()
        local h = lpHum()
        if h and h.FloorMaterial ~= Enum.Material.Air then
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end))
    logOk("BHop ON")
end)

register("autojump", "movement", "Auto jump on touch", function()
    if isBound("autojump") then unbind("autojump"); logOk("AutoJump OFF") return end
    bind("autojump", UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.W then
            local h = lpHum()
            if h then h.Jump = true end
        end
    end))
    logOk("AutoJump ON")
end)

register("wsreset", "movement", "Reset ALL movement", function()
    disableFly()
    cfFly = false; unbind("cframefly")
    noclip = false
    if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
    wsActive = false; unbind("speed")
    carFlying = false; unbind("vfly")
    if carBV then carBV:Destroy() carBV = nil end
    if carBG then carBG:Destroy() carBG = nil end
    flinging = false; walkflinging = false
    unbind("fling"); unbind("tpwalk"); unbind("swim"); unbind("antivoid")
    unbind("spasm"); unbind("bhop"); unbind("edgejump"); unbind("moon")
    unbind("float"); unbind("wallwalk"); unbind("antifling"); unbind("infjump")
    Workspace.Gravity = 196.2
    local char = lpChar()
    if char then
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = true
                v.CustomPhysicalProperties = nil
                v.Massless = false
            elseif v.Name == "NexusSpin" or v.Name == "NexusFloat" or v.Name == "NexusFling" then
                v:Destroy()
            end
        end
    end
    local h = lpHum()
    if h then
        h.WalkSpeed = 16; h.JumpPower = 50
        h.PlatformStand = false; h.AutoRotate = true; h.Sit = false
    end
    logOk("Movement reset")
end, { "resetmovement" })

-- ═══════════════════════════════════════════
-- TELEPORT
-- ═══════════════════════════════════════════
register("goto", "teleport", "Teleport to <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local r, tr = lpRoot(), getRoot(found.Character)
    if r and tr then
        r.CFrame = tr.CFrame + Vector3.new(0, 3, 0)
        logOk("→ " .. found.Name)
    else logErr("Failed") end
end, { "tp" })

register("tweengoto", "teleport", "Smooth tween to <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local r, tr = lpRoot(), getRoot(found.Character)
    if not r or not tr then logErr("Failed") return end
    local dist = (r.Position - tr.Position).Magnitude
    local t = TweenService:Create(r, TweenInfo.new(math.clamp(dist / 100 / tweenSpeed, 0.1, 6), Enum.EasingStyle.Quad), {
        CFrame = tr.CFrame + Vector3.new(0, 3, 0),
    })
    t:Play()
    logOk("Tweening → " .. found.Name)
end, { "tgoto" })

register("loopgoto", "teleport", "Loop teleport to <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    unbind("loopgoto")
    bind("loopgoto", RunService.Heartbeat:Connect(function()
        local r, tr = lpRoot(), getRoot(found.Character)
        if r and tr then r.CFrame = tr.CFrame + Vector3.new(0, 3, 0) end
    end))
    logOk("LoopGoto → " .. found.Name)
end)
register("unloopgoto", "teleport", "Stop loop goto", function()
    unbind("loopgoto"); logOk("LoopGoto OFF")
end)

register("gotopart", "teleport", "TP to part <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: gotopart name") return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") and string.find(string.lower(v.Name), name, 1, true) then
            local r = lpRoot()
            if r then r.CFrame = v.CFrame + Vector3.new(0, 3, 0); logOk("→ " .. v.Name) return end
        end
    end
    logErr("Part not found")
end)

register("gotomouse", "teleport", "TP to mouse hit", function()
    local r = lpRoot()
    if r and Mouse.Hit then
        r.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0))
        logOk("→ mouse")
    end
end, { "mousetp" })

register("gotocamera", "teleport", "TP where you're looking", function()
    local r = lpRoot()
    if r then
        r.CFrame = CFrame.new(Camera.CFrame.Position + Camera.CFrame.LookVector * 10)
        logOk("→ camera")
    end
end)

register("gotomodel", "teleport", "TP to model <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: gotomodel name") return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and string.find(string.lower(v.Name), name, 1, true) then
            local pp = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
            local r = lpRoot()
            if pp and r then r.CFrame = pp.CFrame + Vector3.new(0, 4, 0); logOk("→ " .. v.Name) return end
        end
    end
    logErr("Model not found")
end)

register("tppos", "teleport", "TP to coords <x> <y> <z>", function(args)
    local x, y, z = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
    if not x or not y or not z then logErr("Usage: tppos X Y Z") return end
    local r = lpRoot()
    if r then r.CFrame = CFrame.new(x, y, z); logOk("TP done") end
end, { "tpos" })

register("clicktp", "teleport", "Click ground to teleport", function()
    if isBound("clicktp") then unbind("clicktp"); logOk("ClickTP OFF") return end
    bind("clicktp", UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not Window.Visible then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            -- only when not clicking the GUI: check mouse over window
            local pos = UserInputService:GetMouseLocation()
            local abs = Window.AbsolutePosition
            local sz = Window.AbsoluteSize
            if pos.X >= abs.X and pos.X <= abs.X + sz.X and pos.Y >= abs.Y and pos.Y <= abs.Y + sz.Y then
                return
            end
            if Mouse.Hit then
                local r = lpRoot()
                if r then r.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0)) end
            end
        end
    end))
    logOk("ClickTP ON")
end)

register("walkto", "teleport", "Walk to <player> (pathfind)", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    unbind("walkto")
    local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
    bind("walkto", task.spawn(function()
        while isBound("walkto") do
            local root, tr = lpRoot(), getRoot(found.Character)
            if root and tr then
                local ok = pcall(function()
                    path:ComputeAsync(root.Position, tr.Position)
                end)
                if ok and path.Status == Enum.PathStatus.Success then
                    local waypoints = path:GetWaypoints()
                    for _, wp in ipairs(waypoints) do
                        if not isBound("walkto") then break end
                        local h = lpHum()
                        if h then h:MoveTo(wp.Position) end
                        if wp.Action == Enum.PathWaypointAction.Jump then
                            if h then h.Jump = true end
                        end
                        local reached = false
                        local conn2
                        conn2 = h and h.MoveToFinished:Connect(function() reached = true end)
                        local t0 = os.clock()
                        while not reached and os.clock() - t0 < 4 do task.wait(0.1) end
                        if conn2 then conn2:Disconnect() end
                        if not isBound("walkto") then break end
                    end
                end
            end
            task.wait(1)
        end
    end))
    logOk("WalkTo → " .. found.Name)
end)
register("unwalkto", "teleport", "Stop walkto", function()
    unbind("walkto"); logOk("WalkTo OFF")
end)

register("setwp", "teleport", "Set waypoint <name> here", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: setwp name") return end
    local r = lpRoot()
    if not r then logErr("No character") return end
    waypoints[name] = r.CFrame
    logOk("Waypoint '" .. name .. "' set")
end, { "waypoint" })
register("gotowp", "teleport", "Goto waypoint <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name or not waypoints[name] then logErr("Waypoint not found") return end
    local r = lpRoot()
    if r then r.CFrame = waypoints[name]; logOk("→ " .. name) end
end)
register("delwp", "teleport", "Delete waypoint <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if name and waypoints[name] then waypoints[name] = nil; logOk("Deleted " .. name)
    else logErr("Not found") end
end, { "deletewaypoint" })
register("listwp", "teleport", "List waypoints", function()
    log("─── Waypoints ───")
    local n = 0
    for k in pairs(waypoints) do log("  " .. k); n += 1 end
    if n == 0 then log("  (empty)", "dim") end
end, { "waypoints" })
register("clearwp", "teleport", "Clear all waypoints", function()
    waypoints = {}; logOk("Waypoints cleared")
end, { "clearwaypoints" })

register("spawnpoint", "teleport", "Set spawn here <delay>", function(args)
    local r = lpRoot()
    if not r then logErr("No character") return end
    spawnpos = r.CFrame
    spawnpoint = true
    spDelay = tonumber(args[1]) or 0.1
    logOk("Spawnpoint set")
end)
register("nospawnpoint", "teleport", "Clear spawnpoint", function()
    spawnpoint = false; logOk("Spawnpoint cleared")
end, { "unspawnpoint" })

register("flashback", "teleport", "TP to last death position", function(args)
    if lastDeath then
        local r = lpRoot()
        if r then r.CFrame = lastDeath; logOk("Flashback") end
    else logErr("No death pos") end
end)

register("orbit", "teleport", "Orbit <player> [radius]", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local radius, angle = tonumber(args[2]) or 10, 0
    unbind("orbit")
    bind("orbit", RunService.RenderStepped:Connect(function(dt)
        local tr, r = getRoot(found.Character), lpRoot()
        if not tr or not r then return end
        angle += dt * 2
        r.CFrame = CFrame.new(tr.Position + Vector3.new(math.cos(angle) * radius, 3, math.sin(angle) * radius), tr.Position)
    end))
    logOk("Orbit → " .. found.Name)
end)
register("unorbit", "teleport", "Stop orbit", function()
    unbind("orbit"); logOk("Orbit OFF")
end)

register("attach", "teleport", "Attach behind <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    unbind("attach")
    bind("attach", RunService.Heartbeat:Connect(function()
        local r, tr = lpRoot(), getRoot(found.Character)
        if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 1.2) end
    end))
    logOk("Attached → " .. found.Name)
end)
register("unattach", "teleport", "Stop attach", function()
    unbind("attach"); logOk("Attach OFF")
end)

register("bring", "teleport", "Bring <player> to you", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local r, tr = lpRoot(), getRoot(found.Character)
    if r and tr then tr.CFrame = r.CFrame + Vector3.new(0, 0, 3); logOk("Brought " .. found.Name) end
end, { "clientbring" })
register("loopbring", "teleport", "Loop bring <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    unbind("loopbring")
    bind("loopbring", RunService.Heartbeat:Connect(function()
        local r, tr = lpRoot(), getRoot(found.Character)
        if r and tr then tr.CFrame = r.CFrame + Vector3.new(0, 0, 3) end
    end))
    logOk("LoopBring → " .. found.Name)
end)
register("unloopbring", "teleport", "Stop loop bring", function()
    unbind("loopbring"); logOk("LoopBring OFF")
end)

register("scare", "teleport", "Appear behind <player> then vanish", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local r, tr = lpRoot(), getRoot(found.Character)
    if not r or not tr then return end
    local old = r.CFrame
    r.CFrame = tr.CFrame + tr.CFrame.LookVector * 2
    r.CFrame = CFrame.new(r.Position, tr.Position)
    task.wait(0.5)
    r.CFrame = old
    logOk("Scared " .. found.Name)
end)

register("freeze", "teleport", "Freeze <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local hrp = getRoot(found.Character)
    if hrp then hrp.Anchored = true; logOk("Froze " .. found.Name) end
end)
register("unfreeze", "teleport", "Unfreeze <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local hrp = getRoot(found.Character)
    if hrp then hrp.Anchored = false; logOk("Unfroze " .. found.Name) end
end)

register("stare", "teleport", "Always face <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    unbind("stare")
    bind("stare", RunService.RenderStepped:Connect(function()
        local char = lpChar()
        local tr = getRoot(found.Character)
        if not char or not char.PrimaryPart or not tr then return end
        local chrPos = char.PrimaryPart.Position
        local tPos = tr.Position
        char:SetPrimaryPartCFrame(CFrame.new(chrPos, Vector3.new(tPos.X, chrPos.Y, tPos.Z)))
    end))
    logOk("Staring " .. found.Name)
end, { "lookat" })
register("unstare", "teleport", "Stop staring", function()
    unbind("stare"); logOk("Stare OFF")
end, { "unlookat" })

register("walltp", "teleport", "Raycast-TP forward (through thin walls)", function()
    local r = lpRoot()
    if not r then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { lpChar() }
    local look = Camera.CFrame.LookVector
    local hit = Workspace:Raycast(r.Position, look * 20, params)
    if hit then
        r.CFrame = CFrame.new(hit.Position + look * 3 + Vector3.new(0, 2, 0))
    else
        r.CFrame = r.CFrame + look * 20
    end
    logOk("WallTP")
end)

register("pulsetp", "teleport", "Micro-teleport forward (pulse)", function()
    local r = lpRoot()
    if r then
        r.CFrame = r.CFrame + Camera.CFrame.LookVector * 8
        logOk("PulseTP")
    end
end)

register("spectate", "teleport", "Spectate <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local hum = getHum(found.Character)
    if hum then Camera.CameraSubject = hum; logOk("Spectating " .. found.Name) end
end, { "spec" })
register("unspectate", "teleport", "Stop spectate", function()
    local h = lpHum()
    if h then Camera.CameraSubject = h end
    logOk("Spectate OFF")
end, { "unspec" })

register("view", "teleport", "Camera-lock <player> (IY style)", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    unbind("view")
    bind("view", RunService.RenderStepped:Connect(function()
        local tr = getRoot(found.Character)
        if tr then Camera.CFrame = CFrame.new(tr.Position + Vector3.new(0, 3, 0), tr.Position) end
    end))
    logOk("Viewing " .. found.Name)
end)
register("unview", "teleport", "Stop view", function()
    unbind("view"); logOk("View OFF")
end)

register("vehiclegoto", "teleport", "Drive-teleport vehicle to <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local vr = getVehicleRoot()
    local tr = getRoot(found.Character)
    if vr and tr then
        vr.CFrame = tr.CFrame + tr.CFrame.LookVector * 8
        logOk("Vehicle → " .. found.Name)
    else logErr("No vehicle / target") end
end, { "vehicletarget" })

-- ═══════════════════════════════════════════
-- PLAYER
-- ═══════════════════════════════════════════
register("god", "player", "Godmode (health lock)", function()
    if isBound("god") then unbind("god"); logOk("God OFF") return end
    bind("god", RunService.Heartbeat:Connect(function()
        local h = lpHum()
        if h then h.Health = h.MaxHealth end
    end))
    logOk("God ON")
end)
register("ungod", "player", "Stop godmode", function()
    unbind("god"); logOk("God OFF")
end)

register("antiafk", "player", "Anti AFK kick", function()
    if isBound("antiafk") then unbind("antiafk"); logOk("AntiAFK OFF") return end
    bind("antiafk", LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end))
    logOk("AntiAFK ON")
end)
register("unantiafk", "player", "Stop AntiAFK", function()
    unbind("antiafk"); logOk("AntiAFK OFF")
end)

register("nofall", "player", "No fall damage", function()
    if isBound("nofall") then unbind("nofall"); logOk("NoFall OFF") return end
    bind("nofall", RunService.Heartbeat:Connect(function()
        local h = lpHum()
        if h and h:GetState() == Enum.HumanoidStateType.Freefall then
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end))
    logOk("NoFall ON")
end)
register("unnofall", "player", "Stop no fall", function()
    unbind("nofall"); logOk("NoFall OFF")
end)

register("reset", "player", "Reset character", function()
    local h = lpHum()
    if h then h.Health = 0; logOk("Reset") end
end, { "respawn" })

register("health", "player", "Set health <n>", function(args)
    local h = lpHum()
    if h then h.Health = tonumber(args[1]) or h.MaxHealth; logOk("HP → " .. h.Health) end
end, { "hp" })

register("naked", "player", "Remove shirt/pants", function()
    local char = lpChar()
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("Clothing") or v:IsA("ShirtGraphic") then v:Destroy() end
    end
    logOk("Naked")
end)
register("noface", "player", "Remove face", function()
    local char = lpChar()
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("Decal") and v.Name == "face" then v:Destroy() end
    end
    logOk("No face")
end)

register("light", "player", "Point light <range> <bright>", function(args)
    local root = lpRoot()
    if not root then return end
    for _, v in ipairs(root:GetChildren()) do if v:IsA("PointLight") then v:Destroy() end end
    local l = Instance.new("PointLight")
    l.Parent = root
    l.Range = tonumber(args[1]) or 30
    l.Brightness = tonumber(args[2]) or 5
    logOk("Light ON")
end)
register("unlight", "player", "Remove light", function()
    local root = lpRoot()
    if root then for _, v in ipairs(root:GetChildren()) do if v:IsA("PointLight") then v:Destroy() end end end
    logOk("Light OFF")
end)

register("invisible", "player", "Make yourself invisible", function()
    local char = lpChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.Transparency = 1
        elseif p:IsA("Decal") or p:IsA("Texture") then p.Transparency = 1 end
    end
    logOk("Invisible")
end, { "invis" })
register("visible", "player", "Make yourself visible", function()
    local char = lpChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Transparency = 0
        elseif p:IsA("Decal") or p:IsA("Texture") then p.Transparency = 0 end
    end
    logOk("Visible")
end, { "uninvisible", "uninvis" })

register("nilchar", "player", "Destroy local character (nil char)", function()
    local char = lpChar()
    if char then char:Destroy(); logOk("NilChar") end
end)
register("unnilchar", "player", "Respawn after nil char", function()
    LocalPlayer:LoadCharacter(); logOk("Respawned")
end)

register("bang", "player", "Bang <player> (anim + attach)", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    unbind("bang")
    local hum = lpHum()
    if hum then
        local anim = Instance.new("Animation")
        anim.AnimationId = isR15() and "rbxassetid://5918726674" or "rbxassetid://148840371"
        local ok, track = pcall(function() return hum:LoadAnimation(anim) end)
        if ok and track then track:Play(0.1, 1, 1); track:AdjustSpeed(3) end
    end
    bind("bang", RunService.Heartbeat:Connect(function()
        local r, tr = lpRoot(), getRoot(found.Character)
        if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 1.1) end
    end))
    logOk("Bang → " .. found.Name)
end)
register("unbang", "player", "Stop bang", function()
    unbind("bang")
    local hum = lpHum()
    if hum then for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end end
    logOk("Bang OFF")
end)

register("headsit", "player", "Sit on <player>'s head", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local h = lpHum()
    if h then h.Sit = true end
    unbind("headsit")
    bind("headsit", RunService.Heartbeat:Connect(function()
        local r = lpRoot()
        local head = found.Character and found.Character:FindFirstChild("Head")
        if r and head then r.CFrame = head.CFrame + Vector3.new(0, 1.6, 0) end
    end))
    logOk("HeadSit → " .. found.Name)
end)
register("unheadsit", "player", "Stop headsit", function()
    unbind("headsit"); local h = lpHum(); if h then h.Sit = false end
    logOk("HeadSit OFF")
end)

register("dance", "player", "Dance emote", function()
    local hum = lpHum()
    if not hum then return end
    local anim = Instance.new("Animation")
    anim.AnimationId = isR15() and "rbxassetid://5077710190" or "rbxassetid://5918726674"
    local ok, track = pcall(function() return hum:LoadAnimation(anim) end)
    if ok and track then track:Play(0.1, 1, 1); logOk("Dance") else logErr("Anim failed") end
end, { "emote" })
register("undance", "player", "Stop emotes", function()
    local hum = lpHum()
    if hum then for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end end
    logOk("Stopped")
end, { "stopanim" })

register("lay", "player", "Lay down", function()
    local hum = lpHum()
    if not hum then return end
    local anim = Instance.new("Animation")
    anim.AnimationId = isR15() and "rbxassetid://259438886" or "rbxassetid://180435571"
    local ok, track = pcall(function() return hum:LoadAnimation(anim) end)
    if ok and track then track:Play(0.1, 1, 1); logOk("Laying") else logErr("Anim failed") end
end)

register("spamjump", "player", "Spam jump", function()
    if isBound("sj") then unbind("sj"); logOk("SpamJump OFF") return end
    bind("sj", RunService.Heartbeat:Connect(function()
        local h = lpHum()
        if h then h.Jump = true end
    end))
    logOk("SpamJump ON")
end)

register("sitwalk", "player", "Walk while sitting", function()
    local h = lpHum()
    if h then
        h.Sit = true
        h:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
        logOk("SitWalk (stand to exit)")
    end
end)

register("thirdp", "player", "Third person <distance>", function(args)
    LocalPlayer.CameraMaxZoomDistance = tonumber(args[1]) or 50
    LocalPlayer.CameraMinZoomDistance = 0.5
    logOk("ThirdPerson")
end, { "thirdperson" })
register("firstp", "player", "First person only", function()
    LocalPlayer.CameraMinZoomDistance = 0.5
    LocalPlayer.CameraMaxZoomDistance = 0.5
    logOk("FirstPerson")
end, { "firstperson" })
register("maxzoom", "player", "Max camera zoom <n>", function(args)
    LocalPlayer.CameraMaxZoomDistance = tonumber(args[1]) or 50
    logOk("MaxZoom → " .. LocalPlayer.CameraMaxZoomDistance)
end)
register("minzoom", "player", "Min camera zoom <n>", function(args)
    LocalPlayer.CameraMinZoomDistance = tonumber(args[1]) or 0.5
    logOk("MinZoom → " .. LocalPlayer.CameraMinZoomDistance)
end)

-- ═══════════════════════════════════════════
-- VISUAL
-- ═══════════════════════════════════════════
local espFolder = nil
local espCache = {}
local espNames, espDist = true, true
local espTeamMode = false
local espBoxAlpha = 0

local function ensureEspFolder()
    if not espFolder or not espFolder.Parent then
        espFolder = Instance.new("Folder")
        espFolder.Name = "NexusESP"
        espFolder.Parent = ScreenGui
        espCache = {}
    end
    return espFolder
end

local function espLoop()
    local folder = ensureEspFolder()
    local alive = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local root, hum = getRoot(p.Character), getHum(p.Character)
            if root and hum and hum.Health > 0 then
                alive[p] = true
                local vector, onScreen = Camera:WorldToViewportPoint(root.Position)
                local entry = espCache[p]
                if onScreen then
                    if not entry then
                        local box = Instance.new("Frame")
                        box.BackgroundTransparency = 1
                        box.Parent = folder
                        Instance.new("UIStroke", box).Color = theme().accent
                        local tag = Instance.new("TextLabel")
                        tag.Size = UDim2.new(0, 160, 0, 16)
                        tag.Position = UDim2.new(0.5, -80, 0, -18)
                        tag.BackgroundTransparency = 1
                        tag.TextColor3 = theme().accent
                        tag.TextSize = 10
                        tag.Font = Enum.Font.Code
                        tag.TextXAlignment = Enum.TextXAlignment.Center
                        tag.TextStrokeTransparency = 0.4
                        tag.Parent = box
                        espCache[p] = { box = box, tag = tag }
                        entry = espCache[p]
                    end
                    local dist = (Camera.CFrame.Position - root.Position).Magnitude
                    local top = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
                    local btm = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                    local height = math.abs(top.Y - btm.Y)
                    local width = height / 2
                    entry.box.Visible = true
                    entry.box.Size = UDim2.new(0, width, 0, height)
                    entry.box.Position = UDim2.new(0, vector.X - width / 2, 0, vector.Y - height / 2)
                    local stroke = entry.box:FindFirstChildOfClass("UIStroke")
                    if stroke then
                        stroke.Transparency = espBoxAlpha
                        if espTeamMode and p.Team then
                            stroke.Color = p.Team.TeamColor.Color
                        elseif espTeamMode then
                            stroke.Color = Color3.fromRGB(200, 200, 200)
                        else
                            stroke.Color = theme().accent
                        end
                    end
                    local txt = ""
                    if espNames then txt = p.Name end
                    if espDist then txt = txt .. (txt ~= "" and " " or "") .. math.floor(dist) .. "m" end
                    entry.tag.Text = txt
                    entry.tag.Visible = txt ~= ""
                elseif entry then
                    entry.box.Visible = false
                end
            end
        end
    end
    for p, entry in pairs(espCache) do
        if not alive[p] then
            if entry.box then entry.box:Destroy() end
            espCache[p] = nil
        end
    end
end

register("esp", "visual", "Player ESP boxes + names", function()
    if isBound("esp") then
        unbind("esp")
        if espFolder then espFolder:Destroy() espFolder = nil end
        espCache = {}
        logOk("ESP OFF")
        return
    end
    ensureEspFolder()
    bind("esp", RunService.Heartbeat:Connect(espLoop))
    logOk("ESP ON")
end, { "boxesp" })
register("unesp", "visual", "Stop ESP", function()
    unbind("esp")
    if espFolder then espFolder:Destroy() espFolder = nil end
    espCache = {}
    logOk("ESP OFF")
end, { "noesp" })

register("espnames", "visual", "Toggle ESP names", function()
    espNames = not espNames
    logOk("ESP names → " .. tostring(espNames))
end)
register("espdist", "visual", "Toggle ESP distance", function()
    espDist = not espDist
    logOk("ESP distance → " .. tostring(espDist))
end)

register("chams", "visual", "Highlight all players", function()
    if isBound("chams") then
        unbind("chams"); unbind("chams2")
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                local hl = p.Character:FindFirstChild("NexusCham")
                if hl then hl:Destroy() end
            end
        end
        logOk("Chams OFF")
        return
    end
    local function addCham(p)
        if p == LocalPlayer or not p.Character then return end
        if not p.Character:FindFirstChild("NexusCham") then
            local hl = Instance.new("Highlight")
            hl.Name = "NexusCham"
            hl.FillColor = theme().accent
            hl.OutlineColor = Color3.new(1, 1, 1)
            hl.FillTransparency = 0.6
            hl.Adornee = p.Character
            hl.Parent = p.Character
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do addCham(p) end
    bind("chams", Players.PlayerAdded:Connect(addCham))
    bind("chams2", Players.PlayerRemoving:Connect(function(p)
        if p.Character then
            local hl = p.Character:FindFirstChild("NexusCham")
            if hl then hl:Destroy() end
        end
    end))
    logOk("Chams ON")
end, { "highlight", "espchams" })

register("hovername", "visual", "Names above players (via ESP)", function()
    if not isBound("esp") then logErr("ESP must be ON") return end
    espNames = true
    logOk("HoverName ON")
end)

register("hitboxes", "visual", "Enlarge enemy hitboxes <size>", function(args)
    local size = tonumber(args[1]) or 8
    if isBound("hitboxes") then unbind("hitboxes"); logOk("Hitboxes OFF") return end
    bind("hitboxes", RunService.Heartbeat:Connect(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local r = getRoot(p.Character)
                if r and r.Size.X < size then
                    r.Size = Vector3.new(size, size, size)
                    r.Transparency = 0.6
                    r.CanCollide = false
                end
            end
        end
    end))
    logOk("Hitboxes → " .. size)
end, { "expandhitbox" })
register("unhitboxes", "visual", "Stop hitbox expand", function()
    unbind("hitboxes"); logOk("Hitboxes OFF")
end)

register("headsize", "visual", "Your head size <n>", function(args)
    local char = lpChar()
    if char and char:FindFirstChild("Head") then
        local s = tonumber(args[1]) or 4
        char.Head.Size = Vector3.new(s, s, s)
        logOk("Head → " .. s)
    end
end, { "bighead" })
register("unheadsize", "visual", "Reset head size", function()
    local char = lpChar()
    if char and char:FindFirstChild("Head") then
        char.Head.Size = Vector3.new(2, 1, 1)
        logOk("Head reset")
    end
end)

register("fov", "visual", "Camera FOV <n>", function(args)
    Camera.FieldOfView = math.clamp(tonumber(args[1]) or 70, 1, 120)
    logOk("FOV → " .. Camera.FieldOfView)
end)
register("unfov", "visual", "Reset FOV", function()
    Camera.FieldOfView = 70; logOk("FOV → 70")
end)

register("freecam", "visual", "Free camera (WASD + R/F)", function()
    if isBound("freecam") then
        unbind("freecam")
        Camera.CameraSubject = lpHum()
        logOk("Freecam OFF")
        return
    end
    bind("freecam", RunService.RenderStepped:Connect(function(dt)
        local cf = Camera.CFrame
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.R) then dir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.F) then dir -= Vector3.new(0, 1, 0) end
        if dir.Magnitude > 0 then
            local np = cf.Position + dir.Unit * freecamSpeed * dt
            Camera.CFrame = CFrame.new(np, np + cf.LookVector)
        end
    end))
    Camera.CameraSubject = nil
    logOk("Freecam ON")
end)

register("camdist", "visual", "Camera distance <n>", function(args)
    local d = tonumber(args[1]) or 15
    LocalPlayer.CameraMaxZoomDistance = d
    LocalPlayer.CameraMinZoomDistance = d
    logOk("CamDist → " .. d)
end)

register("fullbright", "visual", "Fullbright", function()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    Lighting.GlobalShadows = false
    Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    logOk("Fullbright")
end, { "fb" })
register("loopfullbright", "visual", "Loop fullbright", function()
    if isBound("lfb") then unbind("lfb"); logOk("LoopFB OFF") return end
    bind("lfb", RunService.RenderStepped:Connect(function()
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    end))
    logOk("LoopFB ON")
end)
register("unloopfullbright", "visual", "Stop loop fullbright", function()
    unbind("lfb"); logOk("LoopFB OFF")
end)

register("day", "visual", "Day time", function() Lighting.ClockTime = 14; logOk("Day") end)
register("night", "visual", "Night time", function() Lighting.ClockTime = 0; logOk("Night") end)
register("time", "visual", "ClockTime <0-24>", function(args)
    local v = tonumber(args[1])
    if not v then logErr("Usage: time 0-24") return end
    Lighting.ClockTime = v; logOk("Time → " .. v)
end)
register("brightness", "visual", "Brightness <n>", function(args)
    Lighting.Brightness = tonumber(args[1]) or 1; logOk("Brightness → " .. Lighting.Brightness)
end)
register("nofog", "visual", "Remove fog + atmosphere", function()
    Lighting.FogEnd = 100000
    for _, v in ipairs(Lighting:GetDescendants()) do
        if v:IsA("Atmosphere") then v:Destroy() end
    end
    logOk("No fog")
end)
register("globalshadows", "visual", "Toggle global shadows", function()
    Lighting.GlobalShadows = not Lighting.GlobalShadows
    logOk("GlobalShadows → " .. tostring(Lighting.GlobalShadows))
end)
register("restorelighting", "visual", "Restore original lighting", function()
    for k, v in pairs(origLighting) do pcall(function() Lighting[k] = v end) end
    logOk("Lighting restored")
end)

register("xray", "visual", "X-Ray walls", function()
    if isBound("xray") then
        unbind("xray")
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.LocalTransparencyModifier = 0 end
        end
        logOk("XRay OFF")
        return
    end
    bind("xray", RunService.RenderStepped:Connect(function()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v.Parent:FindFirstChildWhichIsA("Humanoid")
                and not (v.Parent.Parent and v.Parent.Parent:FindFirstChildWhichIsA("Humanoid")) then
                v.LocalTransparencyModifier = 0.5
            end
        end
    end))
    logOk("XRay ON")
end)
register("unxray", "visual", "Stop xray", function()
    unbind("xray")
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") then v.LocalTransparencyModifier = 0 end
    end
    logOk("XRay OFF")
end)

register("removeads", "visual", "Delete ad billboards", function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BillboardGui") and (string.find(string.lower(d.Name), "ad") or string.find(string.lower(d.Name), "promo")) then
            d:Destroy(); n += 1
        end
    end
    logOk("Removed " .. n .. " ads")
end)

register("fpsboost", "visual", "FPS boost (low quality)", function()
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
            v.Enabled = false
        end
    end
    logOk("FPS boost")
end, { "boostfps" })

register("nightvision", "visual", "Night vision", function()
    if isBound("nv") then
        unbind("nv")
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        logOk("NightVision OFF")
        return
    end
    bind("nv", RunService.RenderStepped:Connect(function()
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.Brightness = 2
        Lighting.FogEnd = 100000
    end))
    logOk("NightVision ON")
end, { "nv" })

register("partesp", "visual", "Highlight a part by name <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: partesp name") return end
    local folder = ensureEspFolder()
    bind("partesp", RunService.Heartbeat:Connect(function()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and string.find(string.lower(v.Name), name, 1, true) then
                local vp, on = Camera:WorldToViewportPoint(v.Position)
                local f = folder:FindFirstChild("PartESP")
                if on then
                    if not f then
                        f = Instance.new("Frame")
                        f.Name = "PartESP"
                        f.Size = UDim2.new(0, 90, 0, 90)
                        f.BackgroundTransparency = 1
                        f.Parent = folder
                        Instance.new("UIStroke", f).Color = Color3.fromRGB(255, 200, 60)
                    end
                    f.Position = UDim2.new(0, vp.X - 45, 0, vp.Y - 45)
                    f.Visible = true
                elseif f then
                    f.Visible = false
                end
            end
        end
    end))
    logOk("PartESP → " .. name)
end)
register("unpartesp", "visual", "Stop part ESP", function()
    unbind("partesp")
    if espFolder then local f = espFolder:FindFirstChild("PartESP") if f then f:Destroy() end end
    logOk("PartESP OFF")
end)

register("trail", "visual", "Speed trail on you", function()
    local root = lpRoot()
    if not root then return end
    if root:FindFirstChild("NexusTrail") then
        root.NexusTrail:Destroy(); logOk("Trail OFF"); return
    end
    local a0 = Instance.new("Attachment")
    a0.Position = Vector3.new(0, 1, 0)
    a0.Parent = root
    local a1 = Instance.new("Attachment")
    a1.Position = Vector3.new(0, -1, 0)
    a1.Parent = root
    local tr = Instance.new("Trail")
    tr.Name = "NexusTrail"
    tr.Attachment0 = a0
    tr.Attachment1 = a1
    tr.Lifetime = 0.7
    tr.MinLength = 0.05
    tr.Color = ColorSequence.new(theme().accent, Color3.fromRGB(0, 80, 255))
    tr.Parent = root
    logOk("Trail ON")
end)

register("spinbot", "visual", "Spin camera around you", function()
    if isBound("spinbot") then unbind("spinbot"); logOk("SpinBot OFF") return end
    local angle = 0
    bind("spinbot", RunService.RenderStepped:Connect(function(dt)
        local r = lpRoot()
        if not r then return end
        angle += dt * 90
        Camera.CFrame = CFrame.Angles(0, math.rad(angle), 0) + r.Position + Vector3.new(0, 3, 0)
    end))
    logOk("SpinBot ON")
end)

-- ═══════════════════════════════════════════
-- WORLD
-- ═══════════════════════════════════════════
register("anchor", "world", "Anchor mouse part", function()
    if Mouse.Hit then
        Mouse.Hit.Target.Anchored = true
        logOk("Anchored " .. Mouse.Hit.Target.Name)
    end
end)
register("unanchor", "world", "Unanchor mouse part", function()
    if Mouse.Hit then
        Mouse.Hit.Target.Anchored = false
        logOk("Unanchored " .. Mouse.Hit.Target.Name)
    end
end)
register("delete", "world", "Delete mouse part", function()
    if Mouse.Hit then
        local n = Mouse.Hit.Target.Name
        Mouse.Hit.Target:Destroy()
        logOk("Deleted " .. n)
    end
end, { "del" })
register("bringpart", "world", "Bring mouse part to you", function()
    local r = lpRoot()
    if Mouse.Hit and r then
        Mouse.Hit.Target.CFrame = r.CFrame + Vector3.new(0, 0, -5)
        logOk("Brought " .. Mouse.Hit.Target.Name)
    end
end)
register("sizepart", "world", "Resize mouse part <n>", function(args)
    local s = tonumber(args[1]) or 10
    if Mouse.Hit then
        Mouse.Hit.Target.Size = Vector3.new(s, s, s)
        logOk("Size → " .. s)
    end
end)
register("paintpart", "world", "Paint mouse part <r> <g> <b>", function(args)
    local r, g, b = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
    if Mouse.Hit and r and g and b then
        Mouse.Hit.Target.Color = Color3.fromRGB(r, g, b)
        logOk("Painted")
    else logErr("Usage: paintpart 255 0 128") end
end)

register("fireprompts", "world", "Fire all proximity prompts", function()
    if not fireproximityprompt then logErr("fireproximityprompt missing") return end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") then pcall(function() fireproximityprompt(d) end) end
    end
    logOk("Fired prompts")
end, { "firepp" })

register("noprompts", "world", "No prompt distance limit", function()
    local n = 0
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then v.MaxActivationDistance = math.huge; n += 1 end
    end
    logOk("Prompts unlocked (" .. n .. ")")
end, { "nopp" })

register("instantprompts", "world", "Instant prompt hold", function()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then v.HoldDuration = 0 end
    end
    logOk("Instant prompts")
end)

register("fireclick", "world", "Fire all click detectors", function()
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ClickDetector") then pcall(function() fireclickdetector(d) end) end
    end
    logOk("Fired click detectors")
end, { "firecd" })

register("touchinterests", "world", "Fire all touch interests", function()
    if not firetouchinterest then logErr("firetouchinterest missing") return end
    local r = lpRoot()
    if not r then return end
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("TouchTransmitter") and d.Parent then
            pcall(function() firetouchinterest(r, d.Parent, 0) end)
            pcall(function() firetouchinterest(r, d.Parent, 1) end)
            n += 1
        end
    end
    logOk("Touched " .. n)
end)

register("walkspeedarea", "world", "Speed zone: 50 studs radius boost", function()
    if isBound("speedzone") then unbind("speedzone"); logOk("SpeedZone OFF") return end
    bind("speedzone", RunService.Heartbeat:Connect(function()
        local r, h = lpRoot(), lpHum()
        if not r or not h then return end
        for _, d in ipairs(Workspace:GetChildren()) do
            if d:IsA("BasePart") and string.find(string.lower(d.Name), "speed", 1, true) then
                if (d.Position - r.Position).Magnitude < 50 then
                    h.WalkSpeed = 50
                    return
                end
            end
        end
    end))
    logOk("SpeedZone ON")
end)

register("destroyheight", "world", "Show/raise fallen destroy height", function(args)
    Workspace.FallenPartsDestroyHeight = tonumber(args[1]) or -500
    logOk("DestroyHeight → " .. Workspace.FallenPartsDestroyHeight)
end)

register("notouchtools", "world", "Disable tool touch-grab", function()
    -- clears accidental tool welds by making handles non-touching locally
    for _, tool in ipairs(Workspace:GetChildren()) do
        if tool:IsA("Tool") and tool:FindFirstChild("Handle") then
            tool.Handle.CanTouch = false
        end
    end
    logOk("Tool touch off")
end)

register("clearnil", "world", "Clear nil/destroyed instances", function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and d.Name == "Nil" then d:Destroy(); n += 1 end
    end
    logOk("Cleared " .. n)
end, { "clearnilinstances" })

register("rejoin", "world", "Rejoin same server", function()
    log("Rejoining...")
    task.wait(0.3)
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)

register("serverhop", "world", "Hop to a fuller server", function()
    logErr("Disabled · no web requests")
end)

register("canceltp", "world", "Cancel pending teleports", function()
    pcall(function() TeleportService:TeleportCancel() end)
    logOk("Teleport cancelled")
end, { "cancelteleport" })

-- ═══════════════════════════════════════════
-- FUN
-- ═══════════════════════════════════════════
register("ptrip", "fun", "Trip <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local h = getHum(found.Character)
    local r = getRoot(found.Character)
    if h and r then
        h:ChangeState(Enum.HumanoidStateType.FallingDown)
        r.Velocity = r.CFrame.LookVector * 30
        logOk("Tripped " .. found.Name)
    end
end, { "tripother" })

register("pspin", "fun", "Spin <player> around", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    unbind("spinother")
    bind("spinother", RunService.Heartbeat:Connect(function()
        local r = getRoot(found.Character)
        if r and not r.Anchored then
            r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(20), 0)
        end
    end))
    logOk("Spinning " .. found.Name)
end, { "spinother" })
register("unpspin", "fun", "Stop spinning", function()
    unbind("spinother"); logOk("Stopped")
end, { "unspinother" })

-- ═══ ANIMATION-BASED JERK (from Nexus Premium Hub) ═══
local jerkTrack = nil
local jerkTarget = nil
local jerkChar = nil

local function jerkStop()
    if jerkTrack then
        pcall(function() jerkTrack:Stop() end)
        jerkTrack = nil
    end
    jerkTarget = nil
    jerkChar = nil
end

register("jerk", "fun", "Jerk anim (self or <player>)", function(args)
    if isBound("jerk") then
        unbind("jerk")
        jerkStop()
        logOk("Jerk OFF")
        return
    end
    local target = LocalPlayer
    if args[1] then
        local found = findPlayer(args[1])
        if not found then logErr("Player not found: " .. args[1]) return end
        target = found
    end
    local nextTick = 0
    bind("jerk", RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now < nextTick then return end
        nextTick = now + 0.05
        local char = target.Character
        local hum = getHum(char)
        if not hum or hum.Health <= 0 then
            jerkStop()
            return
        end
        -- reset track if target/character changed (respawn)
        if jerkTarget ~= target or jerkChar ~= char then
            jerkStop()
        end
        jerkTarget = target
        jerkChar = char
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator then return end
        local r15 = hum.RigType == Enum.HumanoidRigType.R15
        if not jerkTrack then
            local anim = Instance.new("Animation")
            anim.AnimationId = r15 and "rbxassetid://698251653" or "rbxassetid://72042024"
            local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
            if ok and tr then
                jerkTrack = tr
                pcall(function()
                    jerkTrack.Priority = Enum.AnimationPriority.Action4
                    jerkTrack.Looped = true
                end)
            end
        end
        if jerkTrack then
            if not jerkTrack.IsPlaying then
                pcall(function()
                    jerkTrack:Play()
                    jerkTrack:AdjustSpeed(r15 and 2.6 or 2.4)
                end)
            end
            -- keep looping around the middle of the clip (~45%)
            pcall(function()
                local len = jerkTrack.Length
                if len and len > 0 then
                    local mid = len * 0.45
                    if jerkTrack.TimePosition < mid - 0.08 or jerkTrack.TimePosition > mid + 0.35 then
                        jerkTrack.TimePosition = mid
                    end
                else
                    jerkTrack.TimePosition = 0.42
                end
            end)
        end
    end))
    logOk("Jerk ON → " .. target.Name)
end, { "jork" })

register("unjerk", "fun", "Stop jerk", function()
    unbind("jerk")
    jerkStop()
    logOk("Jerk OFF")
end, { "unjork" })

-- ═══ NEXUS PREMIUM HUB FEATURES (GUI-less commands) ═══
local gsRunning = false
local gsAttach = nil
local gsAnim = nil
local gsGravity = nil

local function gsCleanup()
    gsRunning = false
    unbind("getsuck")
    if gsAttach then pcall(function() gsAttach:Disconnect() end) gsAttach = nil end
    if gsAnim then pcall(function() gsAnim:Stop() end) gsAnim = nil end
    if gsGravity then pcall(function() workspace.Gravity = gsGravity end) gsGravity = nil end
end

register("getsuck", "fun", "Get sucked onto <player>", function(args)
    if gsRunning then
        gsCleanup()
        logOk("GetSuck OFF")
        return
    end
    if not args[1] then logErr("Usage: getsuck <player>") return end
    local found = findPlayer(args[1])
    if not found then logErr("Player not found: " .. args[1]) return end
    local char = lpChar()
    local hrp = getRoot(char)
    local targetRoot = found.Character and getRoot(found.Character)
    if not hrp or not targetRoot then logErr("Need both characters alive") return end

    gsRunning = true
    gsGravity = workspace.Gravity
    workspace.Gravity = 0
    local attach = nil

    task.spawn(function()
        -- phase 1: rise
        while gsRunning and hrp.Parent and targetRoot.Parent and hrp.Position.Y <= 44 do
            task.wait()
            if not gsRunning then break end
            hrp.CFrame = hrp.CFrame * CFrame.new(0, 1.5, 0)
        end
        task.wait(1)
        if not gsRunning then return end
        -- phase 2: attach behind target
        attach = RunService.Stepped:Connect(function()
            if gsRunning and hrp.Parent and targetRoot.Parent then
                hrp.CFrame = targetRoot.CFrame * CFrame.new(0, 2.3, -1.1) * CFrame.Angles(0, math.pi, 0)
                hrp.AssemblyLinearVelocity = Vector3.zero
            end
        end)
        bind("getsuck", attach)
        gsAttach = attach
        task.wait(1)
        if not gsRunning then return end
        -- phase 3: play animation
        local hum = getHum(char)
        local r15 = hum and hum.RigType == Enum.HumanoidRigType.R15
        local anim = Instance.new("Animation")
        anim.AnimationId = r15 and "rbxassetid://5918726674" or "rbxassetid://148840371"
        if hum then
            local animator = hum:FindFirstChildOfClass("Animator") or hum
            pcall(function()
                gsAnim = animator:LoadAnimation(anim)
                gsAnim:Play()
                gsAnim:AdjustSpeed(r15 and 1 or 3)
            end)
        end
    end)
    logOk("GetSuck ON → " .. found.Name)
end, { "getsucked" })

register("bangv2", "fun", "Load Bang V2 [player]", function()
    logErr("Disabled · no remote fetching")
end, { "startbangv2" })

register("getbang", "fun", "Load Get Banged [player]", function()
    logErr("Disabled · no remote fetching")
end, { "startgetbang" })

register("suck", "fun", "Load Suck [player]", function()
    logErr("Disabled · no remote fetching")
end, { "startsuck" })

register("pfloat", "fun", "Make <player> float", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local r = getRoot(found.Character)
    if r then
        local b = Instance.new("BodyVelocity")
        b.Velocity = Vector3.new(0, 20, 0)
        b.MaxForce = Vector3.new(0, math.huge, 0)
        b.Parent = r
        task.delay(3, function() if b then b:Destroy() end end)
        logOk("Floated " .. found.Name)
    end
end)

register("creeper", "fun", "Fake creeper explosion", function()
    local r = lpRoot()
    if not r then return end
    local boom = Instance.new("Explosion")
    boom.Position = r.Position
    boom.BlastRadius = 0
    boom.BlastPressure = 0
    boom.Parent = Workspace
    logOk("Boom")
end)

register("carpet", "fun", "Fly with a carpet (your body)", function()
    -- simplified: body-velocity hover with tilt
    if isBound("carpet") then unbind("carpet"); logOk("Carpet OFF") return end
    local root = lpRoot()
    if not root then logErr("No character") return end
    local bv = Instance.new("BodyVelocity")
    bv.Name = "NexusCarpet"
    bv.Velocity = Vector3.zero
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Parent = root
    bind("carpet", RunService.Heartbeat:Connect(function(dt)
        local rr = lpRoot()
        if not rr then return end
        local b = rr:FindFirstChild("NexusCarpet")
        if not b then b = bv:Clone(); b.Parent = rr end
        local cam = Workspace.CurrentCamera
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if dir.Magnitude > 0 then
            b.Velocity = dir.Unit * flySpeed
            rr.CFrame = CFrame.new(rr.Position, rr.Position + Vector3.new(dir.X, 0, dir.Z))
        else
            b.Velocity = Vector3.zero
        end
    end))
    logOk("Carpet ON")
end)

register("forcefield", "fun", "Personal forcefield", function()
    local char = lpChar()
    if not char then return end
    if char:FindFirstChild("NexusFF") then
        char.NexusFF:Destroy(); logOk("FF OFF"); return
    end
    local ff = Instance.new("ForceField")
    ff.Name = "NexusFF"
    ff.Parent = char
    logOk("FF ON")
end, { "ff" })

register("sparkles", "fun", "Sparkles on you", function()
    local root = lpRoot()
    if not root then return end
    if root:FindFirstChild("NexusSparkles") then
        root.NexusSparkles:Destroy(); logOk("Sparkles OFF"); return
    end
    local s = Instance.new("Sparkles")
    s.Name = "NexusSparkles"
    s.SparkleColor = theme().accent
    s.Parent = root
    logOk("Sparkles ON")
end)

register("fire", "fun", "Burn yourself", function()
    local root = lpRoot()
    if not root then return end
    if root:FindFirstChild("NexusFire") then
        root.NexusFire:Destroy(); logOk("Fire OFF"); return
    end
    local f = Instance.new("Fire")
    f.Name = "NexusFire"
    f.Parent = root
    logOk("Fire ON")
end)

register("smoke", "fun", "Smoke yourself", function()
    local root = lpRoot()
    if not root then return end
    if root:FindFirstChild("NexusSmoke") then
        root.NexusSmoke:Destroy(); logOk("Smoke OFF"); return
    end
    local s = Instance.new("Smoke")
    s.Name = "NexusSmoke"
    s.Parent = root
    logOk("Smoke ON")
end)

register("bubblechat", "fun", "Bubble chat on", function()
    pcall(function()
        LocalPlayer:SetAttribute("BubbleChatEnabled", true)
    end)
    pcall(function() LocalPlayer:SetCore("BubbleChatEnabled", true) end)
    logOk("BubbleChat ON")
end)
register("unbubblechat", "fun", "Bubble chat off", function()
    pcall(function() LocalPlayer:SetCore("BubbleChatEnabled", false) end)
    logOk("BubbleChat OFF")
end)

register("chat", "fun", "Send chat <text...>", function(args)
    local msg = table.concat(args, " ")
    if msg == "" then logErr("Usage: chat hello") return end
    local ok = pcall(function()
        local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
        if ev and ev:FindFirstChild("SayMessageRequest") then
            ev.SayMessageRequest:FireServer(msg, "All")
            return
        end
        local tcs = game:GetService("TextChatService")
        if tcs and tcs.ChatVersion == Enum.ChatVersion.TextChatService then
            tcs.TextChannels.RBXGeneral:SendAsync(msg)
            return
        end
        error("no chat backend")
    end)
    if ok then logOk("Sent: " .. msg) else logErr("Chat failed") end
end)

register("oof", "fun", "Play oof sound", function()
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://576572275"
        s.Parent = Workspace
        s:Play()
        game:GetService("Debris"):AddItem(s, 3)
    end)
    logOk("Oof")
end)

register("headthrow", "fun", "Throw your head", function()
    local char = lpChar()
    local head = char and char:FindFirstChild("Head")
    local hum = lpHum()
    if head and hum then
        head.Anchored = false
        head.CanCollide = true
        head.Velocity = Camera.CFrame.LookVector * 120 + Vector3.new(0, 40, 0)
        logOk("Head thrown")
    end
end)

register("hatblock", "fun", "Block hats (weld to head)", function()
    local char = lpChar()
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    for _, hat in ipairs(char:GetChildren()) do
        if hat:IsA("Accessory") then
            local handle = hat:FindFirstChild("Handle")
            if handle then
                handle.CanCollide = true
                handle.Massless = false
            end
        end
    end
    logOk("Hats blocked")
end, { "blockhats" })

register("drophats", "fun", "Drop all hats", function()
    local char = lpChar()
    if not char then return end
    for _, hat in ipairs(char:GetChildren()) do
        if hat:IsA("Accessory") then hat.Parent = Workspace end
    end
    logOk("Hats dropped")
end)

register("clearhats", "fun", "Delete all hats", function()
    local char = lpChar()
    if not char then return end
    for _, hat in ipairs(char:GetChildren()) do
        if hat:IsA("Accessory") then hat:Destroy() end
    end
    logOk("Hats cleared")
end)

register("hatspin", "fun", "Spin hats", function()
    local char = lpChar()
    if not char then return end
    if isBound("hatspin") then
        unbind("hatspin")
        for _, hat in ipairs(char:GetChildren()) do
            if hat:IsA("Accessory") then
                local w = hat:FindFirstChild("NexusHatSpin")
                if w then w:Destroy() end
            end
        end
        logOk("HatSpin OFF")
        return
    end
    for _, hat in ipairs(char:GetChildren()) do
        if hat:IsA("Accessory") then
            local a = Instance.new("BodyAngularVelocity")
            a.Name = "NexusHatSpin"
            a.AngularVelocity = Vector3.new(0, 20, 0)
            a.MaxTorque = Vector3.new(0, math.huge, 0)
            a.Parent = hat:FindFirstChild("Handle") or hat
        end
    end
    logOk("HatSpin ON")
end)
register("unhatspin", "fun", "Stop hat spin", function()
    unbind("hatspin")
    local char = lpChar()
    if char then
        for _, hat in ipairs(char:GetChildren()) do
            local h = hat:FindFirstChild("Handle")
            if h then local w = h:FindFirstChild("NexusHatSpin") if w then w:Destroy() end end
        end
    end
    logOk("HatSpin OFF")
end)

register("danceothers", "fun", "Make <player> dance", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local h = getHum(found.Character)
    if h then
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://5077710190"
        local ok, track = pcall(function() return h:LoadAnimation(anim) end)
        if ok and track then track:Play(0.1, 1, 1); logOk("Dancing " .. found.Name)
        else logErr("Failed") end
    end
end)

register("music", "fun", "Play sound <id> [volume]", function(args)
    local id = args[1]
    if not id then logErr("Usage: music 1234567") return end
    if isBound("music") then unbind("music"); local old = Workspace:FindFirstChild("NexusMusic") if old then old:Destroy() end end
    local s = Instance.new("Sound")
    s.Name = "NexusMusic"
    s.SoundId = "rbxassetid://" .. tostring(id):gsub("%D", "")
    s.Volume = tonumber(args[2]) or 0.5
    s.Looped = true
    s.Parent = Workspace
    s:Play()
    bind("music", s.Ended:Connect(function() end))
    logOk("Music playing · " .. s.SoundId)
end)
register("stopmusic", "fun", "Stop music", function()
    unbind("music")
    local old = Workspace:FindFirstChild("NexusMusic")
    if old then old:Destroy() end
    logOk("Music stopped")
end)

register("disco", "fun", "Disco lights", function()
    if isBound("disco") then
        unbind("disco")
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        logOk("Disco OFF")
        return
    end
    bind("disco", RunService.RenderStepped:Connect(function()
        Lighting.OutdoorAmbient = Color3.fromRGB(
            math.random(0, 255), math.random(0, 255), math.random(0, 255))
    end))
    logOk("Disco ON")
end)

register("rainbow", "fun", "Rainbow character", function()
    if isBound("rainbow") then unbind("rainbow"); logOk("Rainbow OFF") return end
    bind("rainbow", RunService.RenderStepped:Connect(function()
        local t = tick()
        local c = Color3.fromHSV((t * 0.2) % 1, 0.8, 1)
        local char = lpChar()
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Color = c end
            end
        end
    end))
    logOk("Rainbow ON")
end)

register("tase", "fun", "Electrocute visuals", function()
    local root = lpRoot()
    if not root then return end
    for i = 1, 5 do
        local l = Instance.new("PointLight")
        l.Color = Color3.fromRGB(120, 200, 255)
        l.Range = 12
        l.Parent = root
        task.delay(0.1 * i, function() l.Brightness = (i % 2 == 0) and 8 or 0 end)
        task.delay(0.6, function() l:Destroy() end)
    end
    logOk("Zap")
end)

-- ═══════════════════════════════════════════
-- COMBAT
-- ═══════════════════════════════════════════
register("aimbot", "combat", "Soft aim at nearest <smooth>", function(args)
    if isBound("aimbot") then unbind("aimbot"); logOk("Aimbot OFF") return end
    local smooth = tonumber(args[1]) or 6
    bind("aimbot", RunService.RenderStepped:Connect(function()
        local mouse = UserInputService:GetMouseLocation()
        local best, bestDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local h = getHum(p.Character)
                local head = p.Character:FindFirstChild("Head")
                if h and h.Health > 0 and head then
                    local vp, on = Camera:WorldToViewportPoint(head.Position)
                    if on then
                        local d = (Vector2.new(vp.X, vp.Y) - mouse).Magnitude
                        if d < bestDist then bestDist = d; best = head end
                    end
                end
            end
        end
        if best then
            if mousemoverel then
                local pos2, _2 = Camera:WorldToViewportPoint(best.Position)
                local cur = UserInputService:GetMouseLocation()
                local d2 = (Vector2.new(pos2.X, pos2.Y) - cur) / smooth
                mousemoverel(d2.X, d2.Y)
            end
        end
    end))
    logOk("Aimbot ON · smooth " .. smooth)
end)
register("unaimbot", "combat", "Stop aimbot", function()
    unbind("aimbot"); logOk("Aimbot OFF")
end)

register("silentaim", "combat", "Silent aim (camera snap)", function()
    if isBound("silent") then unbind("silent"); logOk("SilentAim OFF") return end
    bind("silent", RunService.RenderStepped:Connect(function()
        local best, bestDist = nil, math.huge
        local mouse = UserInputService:GetMouseLocation()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local head = p.Character:FindFirstChild("Head")
                local h = getHum(p.Character)
                if head and h and h.Health > 0 then
                    local vp, on = Camera:WorldToViewportPoint(head.Position)
                    if on then
                        local d = (Vector2.new(vp.X, vp.Y) - mouse).Magnitude
                        if d < bestDist then bestDist = d; best = head end
                    end
                end
            end
        end
        if best and bestDist < 350 then
            local pos = Camera.CFrame.LookVector:Lerp((best.Position - Camera.CFrame.Position).Unit, 0.35)
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + pos)
        end
    end))
    logOk("SilentAim ON")
end)
register("unsilentaim", "combat", "Stop silent aim", function()
    unbind("silent"); logOk("SilentAim OFF")
end)

register("aimfov", "combat", "Show aim FOV circle <size>", function(args)
    local size = tonumber(args[1]) or 140
    local f = ScreenGui:FindFirstChild("AimFOV")
    if f then f:Destroy(); logOk("FOV circle OFF") return end
    local fr = New("Frame", {
        Name = "AimFOV",
        Size = UDim2.new(0, size, 0, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundTransparency = 1,
        ZIndex = 50,
    }, ScreenGui)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0.5, 0)
    c.Parent = fr
    local s = Instance.new("UIStroke")
    s.Color = theme().accent
    s.Thickness = 1.5
    s.Transparency = 0.3
    s.Parent = fr
    logOk("FOV circle ON · " .. size)
end)

register("reach", "combat", "Extended melee reach <studs>", function(args)
    local r = tonumber(args[1]) or 15
    if isBound("reach") then unbind("reach"); logOk("Reach OFF") return end
    bind("reach", RunService.RenderStepped:Connect(function()
        local mouse = UserInputService:GetMouse()
        -- classic reach: extend tool handle size locally
        local char = lpChar()
        if char then
            for _, t in ipairs(char:GetChildren()) do
                if t:IsA("Tool") and t:FindFirstChild("Handle") then
                    t.Handle.Size = Vector3.new(r, r, r)
                    t.Handle.Transparency = 0.8
                    t.Handle.CanCollide = false
                end
            end
        end
    end))
    logOk("Reach → " .. r)
end)
register("unreach", "combat", "Stop reach", function()
    unbind("reach")
    local char = lpChar()
    if char then
        for _, t in ipairs(char:GetChildren()) do
            if t:IsA("Tool") and t:FindFirstChild("Handle") then
                t.Handle.Size = Vector3.new(2, 1, 2) or t.Handle.Size
            end
        end
    end
    logOk("Reach OFF")
end)

register("killaura", "combat", "Touch-kill aura <radius>", function(args)
    local radius = tonumber(args[1]) or 10
    if isBound("aura") then unbind("aura"); logOk("KillAura OFF") return end
    bind("aura", RunService.Heartbeat:Connect(function()
        local r = lpRoot()
        if not r then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local pr = getRoot(p.Character)
                local h = getHum(p.Character)
                if pr and h and h.Health > 0 and (pr.Position - r.Position).Magnitude < radius then
                    -- best-effort: fling them
                    pr.Velocity = (pr.Position - r.Position).Unit * 120 + Vector3.new(0, 40, 0)
                end
            end
        end
    end))
    logOk("KillAura → " .. radius)
end, { "aura" })
register("unkillaura", "combat", "Stop kill aura", function()
    unbind("aura"); logOk("KillAura OFF")
end)

register("spamlaser", "combat", "Spam click (autoclick) <cps>", function(args)
    local cps = tonumber(args[1]) or 12
    if isBound("ac") then unbind("ac"); logOk("AutoClick OFF") return end
    bind("ac", RunService.Heartbeat:Connect(function()
        if mouse1click then mouse1click() end
    end))
    logOk("AutoClick ON · ~" .. cps .. "cps (HB)")
end, { "autoclick" })
register("unautoclick", "combat", "Stop autoclick", function()
    unbind("ac"); logOk("AutoClick OFF")
end)

register("punchspam", "combat", "Rapid click visual spam", function()
    if isBound("punch") then unbind("punch"); logOk("PunchSpam OFF") return end
    bind("punch", RunService.RenderStepped:Connect(function()
        if mouse1press and mouse1release then
            mouse1press()
            task.defer(mouse1release)
        end
    end))
    logOk("PunchSpam ON")
end)

register("thirdpersoncam", "combat", "Snap camera to enemies", function()
    if isBound("snapcam") then unbind("snapcam"); logOk("SnapCam OFF") return end
    bind("snapcam", RunService.RenderStepped:Connect(function()
        local mouse = UserInputService:GetMouseLocation()
        local best, bestDist = nil, 250
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local head = p.Character:FindFirstChild("Head")
                local h = getHum(p.Character)
                if head and h and h.Health > 0 then
                    local vp, on = Camera:WorldToViewportPoint(head.Position)
                    if on then
                        local d = (Vector2.new(vp.X, vp.Y) - mouse).Magnitude
                        if d < bestDist then bestDist = d; best = head end
                    end
                end
            end
        end
        if best then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, best.Position)
        end
    end))
    logOk("SnapCam ON")
end)

register("nokick", "combat", "Anti-kick (rejoin on kick)", function()
    if isBound("nokick") then unbind("nokick"); logOk("AntiKick OFF") return end
    bind("nokick", LocalPlayer.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.Failed then
            logErr("Teleport failed, retrying...")
            task.wait(1)
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end
    end))
    logOk("AntiKick ON")
end, { "antikick" })

register("antiteleport", "combat", "Anti-teleport flag", function()
    pcall(function()
        LocalPlayer:SetAttribute("NexusAntiTP", true)
    end)
    logOk("AntiTeleport flagged")
end)

-- ═══════════════════════════════════════════
-- TOOLS
-- ═══════════════════════════════════════════
register("grabtools", "tools", "Auto grab spawned tools", function()
    local function grab()
        local hum = lpHum()
        if not hum then return end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA("BackpackItem") and child:FindFirstChild("Handle") then
                hum:EquipTool(child)
            end
        end
    end
    grab()
    bind("grabtools", Workspace.ChildAdded:Connect(function(child)
        if child:IsA("BackpackItem") and child:FindFirstChild("Handle") then
            local hum = lpHum()
            if hum then hum:EquipTool(child) end
        end
    end))
    logOk("GrabTools ON")
end)
register("nograbtools", "tools", "Stop grab tools", function()
    unbind("grabtools"); logOk("GrabTools OFF")
end, { "ungrabtools" })

register("equiptools", "tools", "Equip all tools", function()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    local char = lpChar()
    if bp and char then
        for _, v in ipairs(bp:GetChildren()) do
            if v:IsA("Tool") then v.Parent = char end
        end
    end
    logOk("Equipped")
end)
register("unequiptools", "tools", "Unequip tools", function()
    local h = lpHum()
    if h then h:UnequipTools(); logOk("Unequipped") end
end)
register("droptools", "tools", "Drop all tools", function()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then for _, v in ipairs(bp:GetChildren()) do if v:IsA("Tool") then v.Parent = lpChar() end end end
    task.wait()
    local char = lpChar()
    if char then for _, v in ipairs(char:GetChildren()) do if v:IsA("Tool") then v.Parent = Workspace end end end
    logOk("Tools dropped")
end)
register("tools", "tools", "List backpack tools", function()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    log("─── Tools ───")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then log("  " .. t.Name) end
        end
    end
end)

register("tptool", "tools", "Bring tool under mouse", function()
    local r = lpRoot()
    if Mouse.Hit and r then
        local t = Mouse.Hit.Target:FindFirstAncestorOfClass("Tool")
        if t then
            t.Parent = Workspace
            t.CFrame = r.CFrame + Vector3.new(0, 0, -4)
            logOk("Brought " .. t.Name)
        else logErr("No tool there") end
    end
end)

register("btools", "tools", "Building tools (clone/delete/anchor)", function()
    local char = lpChar()
    if not char then return end
    if char:FindFirstChild("NexusBTools") then
        char.NexusBTools:Destroy(); logOk("BTools OFF"); return
    end
    local folder = Instance.new("Folder")
    folder.Name = "NexusBTools"
    local function makeTool(name, tip)
        local t = Instance.new("Tool")
        t.Name = name
        t.CanBeDropped = false
        local h = Instance.new("Part")
        h.Name = "Handle"
        h.Size = Vector3.new(1, 1, 1)
        h.Color = Color3.fromRGB(40, 40, 40)
        h.Anchored = false
        h.CanCollide = false
        h.Parent = t
        t.Activated:Connect(function()
            if not Mouse.Hit then return end
            if name == "Clone" then
                local c = Mouse.Hit.Target:Clone()
                c.CFrame = Mouse.Hit.Target.CFrame + Vector3.new(3, 0, 0)
                c.Parent = Workspace
            elseif name == "Delete" then
                Mouse.Hit.Target:Destroy()
            elseif name == "Anchor" then
                Mouse.Hit.Target.Anchored = not Mouse.Hit.Target.Anchored
            elseif name == "Unanchor" then
                Mouse.Hit.Target.Anchored = false
            elseif name == "Resize" then
                Mouse.Hit.Target.Size = Mouse.Hit.Target.Size + Vector3.new(2, 2, 2)
            end
        end)
        t.Parent = folder
    end
    makeTool("Clone")
    makeTool("Delete")
    makeTool("Anchor")
    makeTool("Unanchor")
    makeTool("Resize")
    folder.Parent = char
    logOk("BTools ON (5 tools in backpack folder)")
end, { "unbtools" })

register("deleteclass", "tools", "Delete class <BasePart/Tree/...>", function(args)
    local cls = args[1]
    if not cls then logErr("Usage: deleteclass Part") return end
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA(cls) then d:Destroy(); n += 1 end
    end
    logOk("Deleted " .. n .. " " .. cls)
end)

register("copytools", "tools", "Duplicate backpack tools", function()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not bp then return end
    local n = 0
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local c = t:Clone()
            c.Parent = Workspace
            n += 1
        end
    end
    logOk("Duped " .. n)
end, { "duptools" })

register("droppable", "tools", "Make tools droppable", function()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    local char = lpChar()
    local n = 0
    local function fix(t)
        if t:IsA("Tool") then t.CanBeDropped = true; n += 1 end
    end
    if bp then for _, t in ipairs(bp:GetChildren()) do fix(t) end end
    if char then for _, t in ipairs(char:GetChildren()) do fix(t) end end
    logOk(n .. " tools droppable")
end)

register("spintool", "tools", "Spin held tool", function()
    local char = lpChar()
    if not char then return end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t:FindFirstChild("Handle") then
            if t.Handle:FindFirstChild("NexusToolSpin") then
                t.Handle.NexusToolSpin:Destroy(); logOk("ToolSpin OFF"); return
            end
            local a = Instance.new("BodyAngularVelocity")
            a.Name = "NexusToolSpin"
            a.AngularVelocity = Vector3.new(0, 25, 0)
            a.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            a.Parent = t.Handle
        end
    end
    logOk("ToolSpin ON")
end)

register("painttools", "tools", "Paint tool handles accent color", function()
    local char = lpChar()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    local n = 0
    local function fix(t)
        if t:IsA("Tool") and t:FindFirstChild("Handle") then
            t.Handle.Color = theme().accent; n += 1
        end
    end
    if char then for _, t in ipairs(char:GetChildren()) do fix(t) end end
    if bp then for _, t in ipairs(bp:GetChildren()) do fix(t) end end
    logOk("Painted " .. n)
end)

register("sourcetools", "tools", "Show tool source ids", function()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    log("─── Tool IDs ───")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                log("  " .. t.Name .. " · " .. tostring(t.ToolId))
            end
        end
    end
end)

register("hidetools", "tools", "Hide held tool visuals", function()
    local char = lpChar()
    if not char then return end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then
            for _, d in ipairs(t:GetDescendants()) do
                if d:IsA("BasePart") then d.Transparency = 1 end
                if d:IsA("Decal") then d.Transparency = 1 end
            end
        end
    end
    logOk("Tools hidden")
end, { "toolinvisible" })

register("showtools", "tools", "Show held tool visuals", function()
    local char = lpChar()
    if not char then return end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then
            for _, d in ipairs(t:GetDescendants()) do
                if d:IsA("BasePart") and d.Name ~= "Handle" then d.Transparency = 0 end
                if d:IsA("Decal") then d.Transparency = 0 end
            end
        end
    end
    logOk("Tools visible")
end)

-- ═══════════════════════════════════════════
-- SERVER
-- ═══════════════════════════════════════════
register("serverinfo", "server", "Server info", function()
    log("─── Server ───")
    log("PlaceId: " .. game.PlaceId)
    log("JobId: " .. tostring(game.JobId))
    log("Players: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
    pcall(function() log("Ping: " .. math.floor(LocalPlayer:GetNetworkPing() * 1000) .. "ms") end)
end, { "info" })

register("copyjob", "server", "Copy JobId", function()
    if copyText(tostring(game.JobId)) then logOk("JobId copied") else log(tostring(game.JobId)) end
end)
register("copygameid", "server", "Copy GameId", function()
    copyText(tostring(game.GameId)); logOk("GameId copied")
end)
register("copyplaceid", "server", "Copy PlaceId", function()
    copyText(tostring(game.PlaceId)); logOk("PlaceId copied")
end)
register("copyid", "server", "Copy mouse part id", function()
    if Mouse.Hit then
        copyText(tostring(Mouse.Hit.Target:GetFullName()))
        logOk("Copied: " .. Mouse.Hit.Target.Name)
    end
end)
register("copypos", "server", "Copy your position", function()
    local r = lpRoot()
    if r then
        local str = string.format("%.1f, %.1f, %.1f", r.Position.X, r.Position.Y, r.Position.Z)
        copyText(str)
        logOk(str)
    end
end, { "pos", "where" })
register("copyname", "server", "Copy a <player>'s name", function(args)
    local found = findPlayer(args[1])
    if found then copyText(found.Name); logOk("Copied " .. found.Name)
    else logErr("Player not found") end
end)

register("players", "server", "List players + distance", function()
    log("─── Players (" .. #Players:GetPlayers() .. ") ───")
    for _, p in ipairs(Players:GetPlayers()) do
        local dist = "?"
        local r, tr = lpRoot(), getRoot(p.Character)
        if r and tr then dist = math.floor((r.Position - tr.Position).Magnitude) .. "m" end
        log("  " .. p.Name .. " · " .. dist .. (p == LocalPlayer and " (you)" or ""))
    end
end)

register("ping", "server", "Show ping", function()
    logOk("Ping: " .. math.round(LocalPlayer:GetNetworkPing() * 1000) .. "ms")
end)
register("fps", "server", "Show FPS", function()
    logOk("FPS: " .. math.round(1 / RunService.RenderStepped:Wait()))
end)
register("stats", "server", "Memory + perf stats", function()
    pcall(function()
        log("Memory: " .. math.round(stats().GetTotalMemoryUsageKb() / 1024) .. " MB")
    end)
    pcall(function()
        log("GPU: " .. settings().Rendering.GetQualityLevel())
    end)
end)

register("age", "server", "Account age of <player>", function()
    logErr("Disabled · no web requests")
end)

register("joindate", "server", "Join date of <player>", function()
    logErr("Disabled · no web requests")
end)

register("userid", "server", "UserId of <player>", function(args)
    local found = findPlayer(args[1])
    if found then
        logOk(found.Name .. " · " .. found.UserId)
        copyText(tostring(found.UserId))
    else logErr("Player not found") end
end, { "id" })

register("creatorid", "server", "Copy game creator id", function()
    logErr("Disabled · no web requests")
end, { "setcreatorid" })

register("website", "server", "Copy website", function()
    if copyText("https://nxpremium.github.io/") then logOk("Copied https://nxpremium.github.io/")
    else log("https://nxpremium.github.io/") end
end, { "site" })
register("discord", "server", "Copy discord invite", function()
    if copyText("https://discord.gg/PAZwjkCdH") then logOk("Copied https://discord.gg/PAZwjkCdH") end
end)

register("notify", "server", "Test toast <text...>", function(args)
    local msg = table.concat(args, " ")
    toast(msg ~= "" and msg or "Hello from Nexus!", "ok")
    logOk("Toast sent")
end)

register("joinlogs", "server", "Log player joins/leaves", function()
    if isBound("joinlog") then unbind("joinlog"); unbind("joinlog2"); logOk("JoinLogs OFF") return end
    bind("joinlog", Players.PlayerAdded:Connect(function(p)
        Nexus_Log("JOIN " .. p.Name .. " (" .. p.UserId .. ")")
        toast("🟢 " .. p.Name .. " joined", "ok")
    end))
    bind("joinlog2", Players.PlayerRemoving:Connect(function(p)
        Nexus_Log("LEAVE " .. p.Name)
        toast("🔴 " .. p.Name .. " left", "warn")
    end))
    logOk("JoinLogs ON")
end)
register("unjoinlogs", "server", "Stop join logs", function()
    unbind("joinlog"); unbind("joinlog2"); logOk("JoinLogs OFF")
end)

register("logchat", "server", "Log chat messages", function()
    if isBound("chatlog") then unbind("chatlog"); logOk("ChatLog OFF") return end
    bind("chatlog", LocalPlayer.Chatted:Connect(function(msg)
        Nexus_Log("[me] " .. msg)
    end))
    -- also other players via NewMessage (legacy best-effort)
    pcall(function()
        local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
        if ev and ev:FindFirstChild("OnMessageDoneFiltering") then
            bind("chatlog2", ev.OnMessageDoneFiltering.OnClientEvent:Connect(function(m)
                if m and m.From then
                    Nexus_Log("[" .. m.From .. "] " .. tostring(m.Message))
                end
            end))
        end
    end)
    logOk("ChatLog ON")
end)
register("unlogchat", "server", "Stop chat log", function()
    unbind("chatlog"); unbind("chatlog2"); logOk("ChatLog OFF")
end)

register("antilag", "server", "Reduce lag (hide distant parts)", function()
    if isBound("antilag") then unbind("antilag"); logOk("AntiLag OFF") return end
    bind("antilag", RunService.Heartbeat:Connect(function()
        local camPos = Camera.CFrame.Position
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("BasePart") and d.Anchored then -- only anchored statics
                local mag = (d.Position - camPos).Magnitude
                if mag > 400 then
                    d.LocalTransparencyModifier = 0.7
                elseif d.LocalTransparencyModifier ~= 0 then
                    d.LocalTransparencyModifier = 0
                end
            end
        end
    end))
    logOk("AntiLag ON")
end)

register("setfpscap", "server", "FPS cap <n>", function(args)
    local n = tonumber(args[1])
    if not n then logErr("Usage: setfpscap 60") return end
    pcall(function()
        setfpscap(n)
        logOk("FPSCap → " .. n)
    end)
end)

register("rejoin", "server", "Rejoin same server", function()
    log("Rejoining...")
    task.wait(0.3)
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)

register("serverhop", "server", "Hop to another server", function()
    logErr("Disabled · no web requests")
end)

register("copyserver", "server", "Copy server join code", function()
    copyText(tostring(game.JobId))
    logOk("Server code copied")
end)

-- ═══════════════════════════════════════════
-- UTIL
-- ═══════════════════════════════════════════
register("help", "util", "List all commands", function()
    log("─── " .. #CommandOrder .. " commands ───")
    for _, cat in ipairs(Categories) do
        local names = {}
        for _, name in ipairs(CommandOrder) do
            local e = Commands[name]
            if e and e.cat == cat.id and e.name == name then
                table.insert(names, name)
            end
        end
        if #names > 0 then
            Nexus_Log(cat.label, "dim")
            log("  " .. table.concat(names, ", "))
        end
    end
end, { "?" })

register("clear", "util", "Clear console", function()
    for _, c in ipairs(Output:GetChildren()) do
        if c:IsA("TextLabel") then c:Destroy() end
    end
    lineCount = 0
    log("Cleared.")
end, { "cls" })

register("search", "util", "Search commands <query>", function(args)
    local q = table.concat(args, " ")
    SearchBox.Text = q
    activeCat = nil
    refreshSidebar()
    refreshCmdList()
    logOk("Searching: " .. q)
end, { "find" })

register("cat", "util", "Open category <id>", function(args)
    local id = args[1]
    if not id then logErr("Usage: cat movement") return end
    for _, c in ipairs(Categories) do
        if c.id == id or string.find(string.lower(c.label), id, 1, true) then
            activeCat = c.id
            SearchBox.Text = ""
            refreshSidebar()
            refreshCmdList()
            logOk("Category: " .. c.label)
            return
        end
    end
    logErr("No category: " .. id)
end, { "category" })

register("theme", "util", "Set theme <apex/cyan/violet/ember/pink>", function(args)
    local want = string.lower(args[1] or "")
    for i, t in ipairs(THEMES) do
        if t.id == want or string.find(string.lower(t.name), want, 1, true) then
            themeIndex = i
            applyTheme()
            ThemeBtn.Text = "◈ " .. THEMES[themeIndex].name
            refreshSidebar(); refreshCmdList()
            logOk("Theme: " .. THEMES[themeIndex].name)
            return
        end
    end
    -- cycle
    themeIndex = themeIndex % #THEMES + 1
    applyTheme()
    ThemeBtn.Text = "◈ " .. THEMES[themeIndex].name
    refreshSidebar(); refreshCmdList()
    logOk("Theme: " .. THEMES[themeIndex].name)
end, { "themes" })

register("cycletheme", "util", "Next theme", function()
    themeIndex = themeIndex % #THEMES + 1
    applyTheme()
    ThemeBtn.Text = "◈ " .. THEMES[themeIndex].name
    refreshSidebar(); refreshCmdList()
    logOk("Theme: " .. THEMES[themeIndex].name)
end)

register("scale", "util", "GUI scale <0.5-2>", function(args)
    local s = tonumber(args[1]) or 1
    s = math.clamp(s, 0.5, 2)
    local sc = Window:FindFirstChildOfClass("UIScale")
    if not sc then sc = Instance.new("UIScale") sc.Parent = Window end
    TweenService:Create(sc, TweenInfo.new(0.2), { Scale = s }):Play()
    logOk("Scale → " .. s)
end)

register("hide", "util", "Hide GUI", function()
    Window.Visible = false
    logOk("Hidden (Insert to show)")
end)
register("show", "util", "Show GUI", function()
    Window.Visible = true
    logOk("Shown")
end, { "gui" })

register("last", "util", "Repeat last command", function()
    if #history == 0 then logErr("No history") return end
    executeCommand(history[#history])
end, { "repeat" })

register("echo", "util", "Print text <text...>", function(args)
    log(table.concat(args, " "))
end)

register("uptime", "util", "Script uptime", function()
    local secs = math.floor(os.clock())
    logOk(string.format("Uptime: %dm %ds", math.floor(secs / 60), secs % 60))
end)

register("version", "util", "Show version", function()
    logOk("Nexus Admin v2.1 · " .. #CommandOrder .. " commands")
end)

register("dumpcmds", "util", "Copy all command names", function()
    local names = {}
    for _, name in ipairs(CommandOrder) do
        local e = Commands[name]
        if e and e.name == name then table.insert(names, name) end
    end
    copyText(table.concat(names, ", "))
    logOk(#names .. " names copied")
end, { "listcmds" })

register("randomcmd", "util", "Run a random command", function()
    local pool = {}
    for _, name in ipairs(CommandOrder) do
        local e = Commands[name]
        if e and e.name == name and e.cat ~= "util" and e.cat ~= "server" then
            table.insert(pool, name)
        end
    end
    if #pool > 0 then
        local pick = pool[math.random(1, #pool)]
        log("🎲 " .. pick)
        executeCommand(pick)
    end
end, { "random" })

register("mute", "util", "Mute all sounds", function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("Sound") then d.Playing = false; n += 1 end
    end
    logOk("Muted " .. n)
end)

register("recover", "util", "Re-apply toggles after respawn", function()
    if noclip and not noclipConnection then
        noclipConnection = RunService.Stepped:Connect(function()
            local c = lpChar()
            if c then
                for _, part in ipairs(c:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    end
    if wsActive then
        local h = lpHum()
        if h then h.WalkSpeed = wsValue end
    end
    if flying then
        flying = false
        task.defer(enableFly)
    end
    logOk("Recovered")
end)

register("unload", "util", "Unload everything", function()
    shutdown()
end, { "exit", "quit" })

-- LOADERS removed · no remote fetching

-- SHUTDOWN
-- ═══════════════════════════════════════════
local shuttingDown = false
function shutdown()
    if shuttingDown then return end
    shuttingDown = true
    -- kill everything
    disableFly()
    flying = false
    noclip = false
    if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
    wsActive = false
    carFlying = false
    flinging = false
    walkflinging = false
    cfFly = false
    for k in pairs(conn) do unbind(k) end
    pcall(function()
        for _, k in ipairs({ "speed", "god", "antiafk" }) do end
    end)
    local h = lpHum()
    if h then
        h.WalkSpeed = 16
        h.JumpPower = 50
        h.PlatformStand = false
        h.AutoRotate = true
    end
    Workspace.Gravity = 196.2
    for k, v in pairs(origLighting) do pcall(function() Lighting[k] = v end) end
    pcall(function() ScreenGui:Destroy() end)
    pcall(function()
        if getgenv then getgenv().NEXUS_LOADED = false end
    end)
end

CloseBtn.MouseButton1Click:Connect(shutdown)

-- ═══════════════════════════════════════════
-- CHARACTER LIFECYCLE
-- ═══════════════════════════════════════════
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    -- rebind loops that reference character parts
    if wsActive then
        local h = getHum(char)
        if h then h.WalkSpeed = wsValue end
    end
    if noclip and not noclipConnection then
        noclipConnection = RunService.Stepped:Connect(function()
            local c = lpChar()
            if c then
                for _, part in ipairs(c:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    end
    local hum = getHum(char)
    if hum then
        hum.Died:Connect(function()
            local r = getRoot(char)
            if r then lastDeath = r.CFrame end
        end)
    end
    if spawnpoint and spawnpos then
        task.wait(spDelay)
        local r = getRoot(char)
        if r then r.CFrame = spawnpos end
    end
end)

if lpChar() then
    local hum = lpHum()
    if hum then
        hum.Died:Connect(function()
            local r = lpRoot()
            if r then lastDeath = r.CFrame end
        end)
    end
end

-- ═══════════════════════════════════════════
-- GUI TOGGLE KEY (Insert) — not a feature bind
-- ═══════════════════════════════════════════
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        Window.Visible = not Window.Visible
        if Window.Visible then
            task.defer(function() CommandBar:CaptureFocus() end)
        end
    end
end)

-- ═══════════════════════════════════════════
-- EXTRA: MOVEMENT+
-- ═══════════════════════════════════════════
register("boost", "movement", "Dash forward <power>", function(args)
    local r = lpRoot()
    if not r then logErr("No character") return end
    local p = tonumber(args[1]) or 80
    r.Velocity = Camera.CFrame.LookVector * p + Vector3.new(0, 20, 0)
    logOk("Boosted · " .. p)
end, { "dash" })

register("highjump", "movement", "One big jump", function()
    local h, r = lpHum(), lpRoot()
    if h and r then
        h:ChangeState(Enum.HumanoidStateType.Jumping)
        r.Velocity = Vector3.new(0, 100, 0)
        logOk("HighJump")
    end
end)

register("duck", "movement", "Shrink character", function()
    local char = lpChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
            p.Size = p.Size * 0.5
        end
    end
    local h = lpHum()
    if h then h.HipHeight = h.HipHeight * 0.5 end
    logOk("Ducked")
end)
register("unduck", "movement", "Restore character size", function()
    local char = lpChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
            p.Size = p.Size * 2
        end
    end
    logOk("Unducked")
end)

register("nosit", "movement", "Cannot sit", function()
    local h = lpHum()
    if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, false); logOk("NoSit ON") end
end)
register("norotate", "movement", "Lock facing direction", function()
    local h = lpHum()
    if h then h.AutoRotate = false; logOk("AutoRotate OFF") end
end)
register("restoreorientation", "movement", "Unlock facing + sit", function()
    local h = lpHum()
    if h then
        h.AutoRotate = true
        h:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
    end
    logOk("Orientation restored")
end)

register("breakvelocity", "movement", "Zero out velocity", function()
    local r = lpRoot()
    if r then
        r.Velocity = Vector3.zero
        r.RotVelocity = Vector3.zero
        logOk("Velocity cleared")
    end
end, { "deletevelocity" })

register("speedramp", "movement", "Ramp speed 1→max <max>", function(args)
    local max = tonumber(args[1]) or 100
    if isBound("speedramp") then unbind("speedramp"); local h = lpHum() if h then h.WalkSpeed = 16 end; logOk("SpeedRamp OFF") return end
    local t0 = os.clock()
    bind("speedramp", RunService.Heartbeat:Connect(function()
        local h = lpHum()
        if h then
            local ramp = (os.clock() - t0) * 10
            h.WalkSpeed = math.clamp(ramp, 16, max)
        end
    end))
    logOk("SpeedRamp → " .. max)
end)

-- ═══════════════════════════════════════════
-- EXTRA: VISUAL+
-- ═══════════════════════════════════════════
register("hideguis", "visual", "Hide other game GUIs", function()
    local n = 0
    local pg = LocalPlayer:FindFirstChildWhichIsA("PlayerGui")
    if pg then
        for _, g in ipairs(pg:GetChildren()) do
            if g:IsA("ScreenGui") and g ~= ScreenGui and g.Visible then
                g.Visible = false
                n += 1
            end
        end
    end
    logOk("Hid " .. n .. " GUIs")
end)
register("showguis", "visual", "Show all game GUIs", function()
    local pg = LocalPlayer:FindFirstChildWhichIsA("PlayerGui")
    if pg then
        for _, g in ipairs(pg:GetChildren()) do
            if g:IsA("ScreenGui") then g.Visible = true end
        end
    end
    logOk("GUIs shown")
end)

register("invisibleparts", "visual", "Make transparent parts invisible", function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and d.Transparency > 0.7 then
            d.LocalTransparencyModifier = 1
            n += 1
        end
    end
    logOk("Hid " .. n)
end)
register("deleteinvisparts", "visual", "Delete fully invisible parts", function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and d.Transparency == 1 and not d:FindFirstChildWhichIsA("Humanoid")
            and d.Name ~= "HumanoidRootPart" then
            d:Destroy(); n += 1
        end
    end
    logOk("Deleted " .. n)
end)

register("tracers", "visual", "Screen tracers to players", function()
    if isBound("tracers") then
        unbind("tracers")
        local f = ScreenGui:FindFirstChild("NexusTracers")
        if f then f:Destroy() end
        logOk("Tracers OFF")
        return
    end
    local folder = Instance.new("Folder")
    folder.Name = "NexusTracers"
    folder.Parent = ScreenGui
    local lines = {}
    bind("tracers", RunService.RenderStepped:Connect(function()
        local camPos = Camera.CFrame.Position
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local root = getRoot(p.Character)
                local hum = getHum(p.Character)
                if root and hum and hum.Health > 0 then
                    local vp, on = Camera:WorldToViewportPoint(root.Position)
                    if on then
                        local line = lines[p]
                        if not line then
                            line = Instance.new("Frame")
                            line.AnchorPoint = Vector2.new(0.5, 1)
                            line.BackgroundColor3 = theme().accent
                            line.BorderSizePixel = 0
                            line.BackgroundTransparency = 0.35
                            line.ZIndex = 5
                            line.Parent = folder
                            lines[p] = line
                        end
                        local sx, sy = vp.X, vp.Y
                        local bx, by = Camera.ViewportSize.X / 2, Camera.ViewportSize.Y
                        local dx, dy = sx - bx, sy - by
                        local len = math.sqrt(dx * dx + dy * dy)
                        line.Size = UDim2.new(0, 2, 0, len)
                        line.Position = UDim2.new(0, bx, 0, by)
                        line.Rotation = math.deg(math.atan2(dy, dx)) - 90
                        line.Visible = true
                    elseif lines[p] then
                        lines[p].Visible = false
                    end
                end
            end
        end
        for p, line in pairs(lines) do
            if not p.Parent or not p.Character then
                line:Destroy(); lines[p] = nil
            end
        end
    end))
    logOk("Tracers ON")
end)

register("norender", "visual", "Disable 3D rendering", function()
    pcall(function() RunService:Set3dRenderingEnabled(false) end)
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    for _, v in ipairs(Lighting:GetDescendants()) do
        if v:IsA("BloomEffect") or v:IsA("BlurEffect") or v:IsA("DepthOfFieldEffect") then
            v.Enabled = false
        end
    end
    logOk("Rendering OFF (render to re-enable)")
end)

register("bloom", "visual", "Add bloom effect", function()
    if Lighting:FindFirstChild("NexusBloom") then
        Lighting.NexusBloom:Destroy(); logOk("Bloom OFF"); return
    end
    local b = Instance.new("BloomEffect")
    b.Name = "NexusBloom"
    b.Intensity = 0.6
    b.Size = 30
    b.Threshold = 1.2
    b.Parent = Lighting
    logOk("Bloom ON")
end)
register("unbloom", "visual", "Remove bloom", function()
    local b = Lighting:FindFirstChild("NexusBloom")
    if b then b:Destroy() end
    logOk("Bloom OFF")
end)

register("crosshair", "visual", "Center crosshair", function()
    local f = ScreenGui:FindFirstChild("NexusCrosshair")
    if f then f:Destroy(); logOk("Crosshair OFF"); return end
    local fr = New("Frame", {
        Name = "NexusCrosshair",
        Size = UDim2.new(0, 18, 0, 18),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundTransparency = 1,
        ZIndex = 60,
    }, ScreenGui)
    New("Frame", {
        Size = UDim2.new(0, 2, 0, 18),
        Position = UDim2.new(0.5, -1, 0, 0),
        BackgroundColor3 = theme().accent,
        BorderSizePixel = 0,
        ZIndex = 61,
    }, fr)
    New("Frame", {
        Size = UDim2.new(0, 18, 0, 2),
        Position = UDim2.new(0, 0, 0.5, -1),
        BackgroundColor3 = theme().accent,
        BorderSizePixel = 0,
        ZIndex = 61,
    }, fr)
    logOk("Crosshair ON")
end)

register("watermark", "visual", "FPS/PING watermark", function()
    local f = ScreenGui:FindFirstChild("NexusWatermark")
    if f then f:Destroy(); logOk("Watermark OFF") return end
    local lbl = New("TextLabel", {
        Name = "NexusWatermark",
        Size = UDim2.new(0, 240, 0, 20),
        Position = UDim2.new(0, 12, 1, -32),
        BackgroundTransparency = 1,
        Text = "NEXUS",
        TextColor3 = theme().accent,
        TextSize = 13,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextStrokeTransparency = 0.5,
        ZIndex = 60,
    }, ScreenGui)
    bind("watermark", RunService.Heartbeat:Connect(function()
        if not lbl.Parent then unbind("watermark") return end
        local ping = math.round(LocalPlayer:GetNetworkPing() * 1000)
        lbl.Text = string.format("NEXUS  |  %dms  |  Place %d", ping, game.PlaceId % 10000)
    end))
    logOk("Watermark ON")
end)

-- ═══════════════════════════════════════════
-- EXTRA: PLAYER+
-- ═══════════════════════════════════════════
register("nolocate", "player", "Hide head from inspect tools", function()
    local char = lpChar()
    if char and char:FindFirstChild("Head") then
        char.Head.Transparency = 1
        local d = char.Head:FindFirstChild("face")
        if d then d.Transparency = 1 end
        logOk("Head hidden (rejoin to restore)")
    end
end)

register("blockhead", "player", "Perfect cube head", function()
    local char = lpChar()
    if char and char:FindFirstChild("Head") then
        char.Head.Size = Vector3.new(2, 2, 2)
        logOk("BlockHead")
    end
end)

register("freezeanims", "player", "Freeze current animation", function()
    local hum = lpHum()
    if hum then
        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:AdjustSpeed(0) end
        logOk("Anims frozen")
    end
end)
register("unfreezeanims", "player", "Resume animations", function()
    local hum = lpHum()
    if hum then
        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:AdjustSpeed(1) end
        logOk("Anims resumed")
    end
end)
register("animspeed", "player", "Animation speed <n>", function(args)
    local s = tonumber(args[1]) or 1
    local hum = lpHum()
    if hum then
        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:AdjustSpeed(s) end
        logOk("AnimSpeed → " .. s)
    end
end)

register("playanim", "player", "Play animation <id>", function(args)
    local id = args[1] and tostring(args[1]):gsub("%D", "")
    if not id then logErr("Usage: playanim 1234567") return end
    local hum = lpHum()
    if not hum then logErr("No character") return end
    local a = Instance.new("Animation")
    a.AnimationId = "rbxassetid://" .. id
    local ok, track = pcall(function() return hum:LoadAnimation(a) end)
    if ok and track then
        track:Play(0.1, 1, 1)
        logOk("Playing " .. id)
    else logErr("Load failed") end
end, { "anim" })

-- ═══════════════════════════════════════════
-- EXTRA: TELEPORT+
-- ═══════════════════════════════════════════
register("tweenwp", "teleport", "Tween to waypoint <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name or not waypoints[name] then logErr("Waypoint not found") return end
    local r = lpRoot()
    if not r then return end
    local target = waypoints[name]
    local dist = (r.Position - target.Position).Magnitude
    TweenService:Create(r, TweenInfo.new(math.clamp(dist / 120, 0.3, 4), Enum.EasingStyle.Quad), {
        CFrame = target,
    }):Play()
    logOk("Tweening → " .. name)
end)

register("follow", "teleport", "Follow <player> (pathfind loop)", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    if isBound("follow") then unbind("follow") end
    bind("follow", RunService.Heartbeat:Connect(function()
        local r, tr = lpRoot(), getRoot(found.Character)
        local h = lpHum()
        if r and tr and h then
            local d = (tr.Position - r.Position).Magnitude
            if d > 6 then
                h:MoveTo(tr.Position)
            end
        end
    end))
    logOk("Following " .. found.Name)
end)
register("unfollow", "teleport", "Stop follow", function()
    unbind("follow"); logOk("Follow OFF")
end)

register("clickfor", "teleport", "Click teleport (hold alt)", function()
    if isBound("clickfor") then unbind("clickfor"); logOk("ClickFor OFF") return end
    bind("clickfor", UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            and UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) and Mouse.Hit then
            local r = lpRoot()
            if r then r.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0)) end
        end
    end))
    logOk("ClickFor ON (Alt+Click)")
end)

register("gotospawn", "teleport", "TP to your spawn location", function()
    local char = lpChar()
    if not char then return end
    local s = char:FindFirstChild("HumanoidRootPart")
    if s then
        local cf = CFrame.new(workspace.SpawnLocation and workspace.SpawnLocation.Position + Vector3.new(0, 4, 0) or s.Position)
        s.CFrame = cf
        logOk("→ spawn")
    end
end)

-- ═══════════════════════════════════════════
-- EXTRA: WORLD+
-- ═══════════════════════════════════════════
register("clonepart", "world", "Clone mouse part", function()
    if Mouse.Hit then
        local c = Mouse.Hit.Target:Clone()
        c.CFrame = Mouse.Hit.Target.CFrame + Vector3.new(4, 0, 0)
        c.Parent = Workspace
        logOk("Cloned " .. c.Name)
    end
end)

register("thru", "world", "Walk through nearest wall", function()
    local r = lpRoot()
    if not r then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { lpChar() }
    local look = Camera.CFrame.LookVector
    local hit = Workspace:Raycast(r.Position, look * 6, params)
    if hit then
        r.CFrame = CFrame.new(hit.Position + look * 4 + Vector3.new(0, 2, 0))
        logOk("Through wall")
    else logErr("No wall ahead") end
end)

register("explode", "world", "Explode mouse part (visual)", function()
    if Mouse.Hit then
        local e = Instance.new("Explosion")
        e.Position = Mouse.Hit.Position
        e.BlastRadius = 8
        e.BlastPressure = 0
        e.Parent = Workspace
        logOk("Boom")
    end
end)

register("unanchorall", "world", "Unanchor everything in workspace", function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and d.Anchored and not d:IsDescendantOf(LocalPlayer.Character or Workspace) then
            d.Anchored = false
            n += 1
        end
    end
    logOk("Unanchored " .. n)
end)

-- ═══════════════════════════════════════════
-- EXTRA: FUN+
-- ═══════════════════════════════════════════
register("stun", "fun", "Stun <player> (freeze anim)", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local r = getRoot(found.Character)
    local h = getHum(found.Character)
    if r and h then
        r.Anchored = true
        h.PlatformStand = true
        task.delay(3, function()
            if r then r.Anchored = false end
            if h then h.PlatformStand = false end
        end)
        logOk("Stunned " .. found.Name)
    end
end)
register("unstun", "fun", "Release stun", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local r = getRoot(found.Character)
    local h = getHum(found.Character)
    if r then r.Anchored = false end
    if h then h.PlatformStand = false end
    logOk("Released " .. found.Name)
end)

register("fakechat", "fun", "Fake a chat message <text...>", function(args)
    local msg = table.concat(args, " ")
    if msg == "" then logErr("Usage: fakechat hello") return end
    pcall(function()
        local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
        if ev and ev:FindFirstChild("SayMessageRequest") then
            -- only visual locally: render via chat window if possible
        end
    end)
    Nexus_Log("[fake] " .. LocalPlayer.Name .. ": " .. msg)
    toast(LocalPlayer.DisplayName .. ": " .. msg, "ok")
end)

register("emoteid", "fun", "Play emote by asset id <id>", function(args)
    local id = args[1] and tostring(args[1]):gsub("%D", "")
    if not id then logErr("Usage: emoteid 507770152") return end
    local hum = lpHum()
    if not hum then return end
    local a = Instance.new("Animation")
    a.AnimationId = "rbxassetid://" .. id
    local ok, track = pcall(function() return hum:LoadAnimation(a) end)
    if ok and track then track:Play(0.1, 1, 1); logOk("Emote " .. id)
    else logErr("Failed") end
end)

register("party", "fun", "Party mode (disco + sparkles + music)", function()
    executeCommand("disco")
    executeCommand("sparkles")
    executeCommand("rainbow")
    logOk("Party mode 🔥")
end)

register("throwparts", "fun", "Fling nearby loose parts", function()
    local r = lpRoot()
    if not r then return end
    local n = 0
    for _, d in ipairs(Workspace:GetChildren()) do
        if d:IsA("BasePart") and not d.Anchored and d.CanCollide
            and (d.Position - r.Position).Magnitude < 40 then
            d.Velocity = (d.Position - r.Position).Unit * 60 + Vector3.new(0, 40, 0)
            n += 1
        end
    end
    logOk("Flinged " .. n .. " parts")
end)

-- ═══════════════════════════════════════════
-- EXTRA: COMBAT+
-- ═══════════════════════════════════════════
register("target", "combat", "Lock aim to <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    if isBound("target") then unbind("target") end
    bind("target", RunService.RenderStepped:Connect(function()
        local head = found.Character and found.Character:FindFirstChild("Head")
        local h = getHum(found.Character)
        if head and h and h.Health > 0 then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
        end
    end))
    logOk("Target → " .. found.Name)
end)
register("untarget", "combat", "Release aim lock", function()
    unbind("target"); logOk("Target OFF")
end)

register("aimpart", "combat", "Aim at body part <head/torso/root>", function(args)
    local part = string.lower(args[1] or "head")
    if isBound("aimpart") then unbind("aimpart") end
    bind("aimpart", RunService.RenderStepped:Connect(function()
        local mouse = UserInputService:GetMouseLocation()
        local best, bestDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local target = p.Character:FindFirstChild(part)
                    or p.Character:FindFirstChild(part:gsub("^%l", string.upper))
                    or p.Character:FindFirstChild("HumanoidRootPart")
                local h = getHum(p.Character)
                if target and h and h.Health > 0 then
                    local vp, on = Camera:WorldToViewportPoint(target.Position)
                    if on then
                        local d = (Vector2.new(vp.X, vp.Y) - mouse).Magnitude
                        if d < bestDist then bestDist = d; best = target end
                    end
                end
            end
        end
        if best then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, best.Position)
        end
    end))
    logOk("AimPart → " .. part)
end)
register("unaimpart", "combat", "Stop aimpart", function()
    unbind("aimpart"); logOk("AimPart OFF")
end)

register("wallbang", "combat", "Shoot through walls (reach pulse)", function()
    if isBound("wallbang") then unbind("wallbang"); logOk("WallBANG OFF") return end
    bind("wallbang", RunService.Heartbeat:Connect(function()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            mouse1click()
        end
    end))
    logOk("WallBANG ON")
end)

-- ═══════════════════════════════════════════
-- EXTRA: SERVER+
-- ═══════════════════════════════════════════
register("copyallplayers", "server", "Copy all player names", function()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do table.insert(names, p.Name) end
    copyText(table.concat(names, ", "))
    logOk(#names .. " names copied")
end, { "allplayers" })

register("pingwatch", "server", "Live ping in console", function()
    if isBound("pingwatch") then unbind("pingwatch"); logOk("PingWatch OFF") return end
    bind("pingwatch", task.spawn(function()
        while isBound("pingwatch") do
            local ping = math.round(LocalPlayer:GetNetworkPing() * 1000)
            Nexus_Log("ping " .. ping .. "ms", ping > 150 and "warn" or "dim")
            task.wait(3)
        end
    end))
    logOk("PingWatch ON")
end)
register("unpingwatch", "server", "Stop ping watch", function()
    unbind("pingwatch"); logOk("PingWatch OFF")
end)

register("playerids", "server", "List userIds", function()
    log("─── UserIDs ───")
    for _, p in ipairs(Players:GetPlayers()) do
        log("  " .. p.Name .. " · " .. p.UserId)
    end
end)

-- ═══════════════════════════════════════════
-- EXTRA: UTIL+
-- ═══════════════════════════════════════════
register("history", "util", "Show command history", function()
    log("─── History ───")
    for i = math.max(1, #history - 9), #history do
        log("  " .. history[i])
    end
    if #history == 0 then log("  (empty)", "dim") end
end)

register("focus", "util", "Focus command bar", function()
    Window.Visible = true
    task.defer(function() CommandBar:CaptureFocus() end)
    logOk("Bar focused")
end)

register("about", "util", "About Nexus Admin", function()
    log("─── Nexus Admin ───")
    log("Version: 2.1 full redesign")
    log("Commands: " .. #CommandOrder)
    log("Site: https://nxpremium.github.io/")
    log("Keys: Insert toggle · Tab complete · ↑↓ history", "dim")
end)

register("aliases", "util", "Show aliases of <command>", function(args)
    local q = args[1] and string.lower(args[1])
    if not q then logErr("Usage: aliases fly") return end
    local target = Commands[q]
    if not target then logErr("Unknown: " .. q) return end
    local list = {}
    for name, e in pairs(Commands) do
        if e == target and name ~= target.name then table.insert(list, name) end
    end
    log(target.name .. " aliases: " .. (#list > 0 and table.concat(list, ", ") or "(none)"))
end)

register("toggle", "util", "Toggle <command>", function(args)
    if not args[1] then logErr("Usage: toggle esp") return end
    executeCommand(args[1])
end, { "t" })

-- ═══════════════════════════════════════════
-- IY PARITY · MOVEMENT+
-- ═══════════════════════════════════════════
register("flyjump", "movement", "Extra lift on jump while flying", function()
    if isBound("flyjump") then unbind("flyjump"); logOk("FlyJump OFF") return end
    bind("flyjump", UserInputService.JumpRequest:Connect(function()
        if flying and bodyVelocity then
            bodyVelocity.Velocity = bodyVelocity.Velocity + Vector3.new(0, flySpeed, 0)
        end
    end))
    logOk("FlyJump ON")
end)

register("flyfling", "movement", "Fling while flying", function()
    if isBound("flyfling") then
        unbind("flyfling")
        local r = lpRoot()
        if r then local s = r:FindFirstChild("NexusFlyFling") if s then s:Destroy() end end
        logOk("FlyFling OFF")
        return
    end
    bind("flyfling", RunService.Heartbeat:Connect(function()
        local r = lpRoot()
        if not r then return end
        if flying then
            local s = r:FindFirstChild("NexusFlyFling")
            if not s then
                s = Instance.new("BodyAngularVelocity")
                s.Name = "NexusFlyFling"
                s.MaxTorque = Vector3.new(0, math.huge, 0)
                s.P = math.huge
                s.Parent = r
            end
            s.AngularVelocity = Vector3.new(0, 99999, 0)
        else
            local s = r:FindFirstChild("NexusFlyFling")
            if s then s:Destroy() end
        end
    end))
    logOk("FlyFling ON")
end)

register("invisfling", "movement", "Invisible fling", function()
    if isBound("invisfling") then
        unbind("invisfling")
        executeCommand("visible")
        if flinging then executeCommand("fling") end
        logOk("InvisFling OFF")
        return
    end
    bind("invisfling", RunService.Heartbeat:Connect(function() end))
    executeCommand("invisible")
    if not flinging then executeCommand("fling") end
    logOk("InvisFling ON")
end)

register("noclipcam", "visual", "Camera through walls", function()
    if isBound("nccam") then unbind("nccam"); logOk("NoclipCam OFF") return end
    bind("nccam", RunService.RenderStepped:Connect(function()
        local char = lpChar()
        local head = char and char:FindFirstChild("Head")
        if not head then return end
        local cf = Camera.CFrame
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char }
        local delta = cf.Position - head.Position
        if delta.Magnitude < 0.5 then return end
        local hit = Workspace:Raycast(head.Position, delta, params)
        if hit then
            local newDist = math.max(0.5, (hit.Position - head.Position).Magnitude - 0.5)
            local dir = delta.Unit
            local np = head.Position + dir * newDist
            Camera.CFrame = CFrame.new(np, np + cf.LookVector)
        end
    end))
    logOk("NoclipCam ON")
end, { "nccam" })

register("mousesensitivity", "movement", "Mouse sensitivity <n>", function(args)
    UserInputService.MouseDeltaSensitivity = tonumber(args[1]) or 1
    logOk("Sensitivity → " .. UserInputService.MouseDeltaSensitivity)
end, { "msens" })

register("maxslopeangle", "movement", "Max slope angle <deg>", function(args)
    local h = lpHum()
    if h then
        h.MaxSlopeAngle = tonumber(args[1]) or 45
        logOk("MaxSlope → " .. h.MaxSlopeAngle)
    end
end)

register("enableshiftlock", "movement", "Enable shift lock", function()
    pcall(function()
        LocalPlayer.DevEnableMouseLock = true
        LocalPlayer:GetPropertyChangedSignal("DevEnableMouseLock"):Connect(function()
            LocalPlayer.DevEnableMouseLock = true
        end)
    end)
    logOk("ShiftLock enabled")
end, { "shiftlock" })

register("autokeypress", "movement", "Auto press <key> [click] [release]", function(args)
    local keyName = args[1]
    if not keyName then logErr("Usage: autokeypress e 0.1 0.1") return end
    if isBound("autokey") then unbind("autokey"); logOk("AutoKey OFF") return end
    local code = Enum.KeyCode[string.upper(keyName)]
    if not code then logErr("Invalid key: " .. keyName) return end
    local clickDelay = tonumber(args[2]) or 0.1
    local releaseDelay = tonumber(args[3]) or 0.1
    bind("autokey", task.spawn(function()
        while isBound("autokey") do
            if keypress and keyrelease then
                pcall(keypress, code)
                task.wait(clickDelay)
                pcall(keyrelease, code)
            elseif VirtualInputManager then
                pcall(function()
                    local vim = game:GetService("VirtualInputManager")
                    vim:SendKeyEvent(true, code, false, game)
                    task.wait(clickDelay)
                    vim:SendKeyEvent(false, code, false, game)
                end)
            else
                logErr("keypress/VIM missing")
                return
            end
            task.wait(releaseDelay)
        end
    end))
    logOk("AutoKey ON · " .. keyName)
end, { "keypress" })

register("breakloops", "movement", "Break ALL loops", function()
    local n = 0
    for k in pairs(conn) do unbind(k); n += 1 end
    flying = false
    if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
    noclip = false
    wsActive = false
    flinging = false
    walkflinging = false
    cfFly = false
    logOk("Broke " .. n .. " loops")
end, { "break" })

register("spamspeed", "movement", "Random walkspeed spam", function()
    if isBound("spamspeed") then
        unbind("spamspeed")
        local h = lpHum()
        if h then h.WalkSpeed = 16 end
        logOk("SpamSpeed OFF")
        return
    end
    bind("spamspeed", RunService.Heartbeat:Connect(function()
        local h = lpHum()
        if h then h.WalkSpeed = math.random(16, 120) end
    end))
    logOk("SpamSpeed ON")
end)

register("ctrllock", "movement", "Bind mouse lock to LeftControl", function()
    pcall(function()
        local mlc = LocalPlayer.PlayerScripts:WaitForChild("PlayerModule")
            :WaitForChild("CameraModule"):WaitForChild("MouseLockController")
        local bk = mlc:FindFirstChild("BoundKeys")
        if bk then bk.Value = "LeftControl"
        else
            local sv = Instance.new("StringValue")
            sv.Name = "BoundKeys"
            sv.Value = "LeftControl"
            sv.Parent = mlc
        end
    end)
    logOk("CtrlLock → LeftControl")
end)
register("unctrllock", "movement", "Bind mouse lock to LeftShift", function()
    pcall(function()
        local mlc = LocalPlayer.PlayerScripts:WaitForChild("PlayerModule")
            :WaitForChild("CameraModule"):WaitForChild("MouseLockController")
        local bk = mlc:FindFirstChild("BoundKeys")
        if bk then bk.Value = "LeftShift"
        else
            local sv = Instance.new("StringValue")
            sv.Name = "BoundKeys"
            sv.Value = "LeftShift"
            sv.Parent = mlc
        end
    end)
    logOk("CtrlLock → LeftShift")
end)

register("enable", "movement", "Enable humanoid state <State>", function(args)
    local h = lpHum()
    if not h then logErr("No character") return end
    local st = args[1] and Enum.HumanoidStateType[args[1]]
    if not st then logErr("Usage: enable Jumping / FallingDown / ...") return end
    h:SetStateEnabled(st, true)
    logOk("Enabled " .. args[1])
end, { "enablestate" })
register("disable", "movement", "Disable humanoid state <State>", function(args)
    local h = lpHum()
    if not h then logErr("No character") return end
    local st = args[1] and Enum.HumanoidStateType[args[1]]
    if not st then logErr("Usage: disable Seated / Climbing / ...") return end
    h:SetStateEnabled(st, false)
    logOk("Disabled " .. args[1])
end, { "disablestate" })

register("jump", "movement", "Jump once", function()
    local h = lpHum()
    if h then h:ChangeState(Enum.HumanoidStateType.Jumping); logOk("Jump") end
end)

register("loopjumppower", "movement", "Loop JumpPower <n>", function(args)
    if isBound("ljp") then unbind("ljp"); logOk("LoopJP OFF") return end
    local jp = tonumber(args[1]) or 75
    bind("ljp", RunService.Heartbeat:Connect(function()
        local h = lpHum()
        if h then h.UseJumpPower = true; h.JumpPower = jp end
    end))
    logOk("LoopJP → " .. jp)
end)

register("dncycle", "movement", "Day/night cycle", function()
    if isBound("dncycle") then unbind("dncycle"); logOk("DNCycle OFF") return end
    bind("dncycle", RunService.RenderStepped:Connect(function(dt)
        Lighting.ClockTime = (Lighting.ClockTime + dt * 0.8) % 24
    end))
    logOk("DNCycle ON")
end, { "daynightcycle" })

register("antigameplaypaused", "movement", "Counter gameplay pause", function()
    if isBound("agp") then unbind("agp"); logOk("AntiPause OFF") return end
    local function killPause(obj)
        if obj.Name == "CoreScripts/NetworkPause" then pcall(function() obj:Destroy() end) end
    end
    pcall(function()
        local rg = game:GetService("CoreGui"):FindFirstChild("RobloxGui")
        if rg then
            for _, c in ipairs(rg:GetChildren()) do killPause(c) end
            bind("agp", rg.ChildAdded:Connect(killPause))
        end
    end)
    logOk("AntiPause ON")
end)

register("datalimit", "movement", "Outgoing KB/s limit <n>", function(args)
    local kbps = tonumber(args[1])
    if not kbps then logErr("Usage: datalimit 500") return end
    pcall(function()
        game:GetService("NetworkClient"):SetOutgoingKBPSLimit(kbps)
        logOk("DataLimit → " .. kbps .. " KB/s")
    end)
end)

register("replicationlag", "movement", "Incoming replication lag <n>", function(args)
    local n = tonumber(args[1])
    if not n then logErr("Usage: replicationlag 0.5") return end
    pcall(function()
        settings():GetService("NetworkSettings").IncomingReplicationLag = n
        logOk("RepLag → " .. n)
    end)
end, { "backtrack" })

register("alignmentkeys", "movement", "Alignment keys (obsolete)", function()
    log("AlignmentKeys were removed by Roblox — no-op.", "dim")
    logOk("AlignmentKeys acknowledged (obsolete)")
end)
register("unalignmentkeys", "movement", "Alignment keys off (obsolete)", function()
    logOk("AlignmentKeys off (obsolete)")
end)

register("spoofspeed", "movement", "Client-side speed spoof <n>", function(args)
    local h = lpHum()
    if h then
        h.WalkSpeed = tonumber(args[1]) or 50
        logOk("SpoofSpeed → " .. h.WalkSpeed .. " (server may override)")
    end
end)
register("spoofjumppower", "movement", "Client-side jump spoof <n>", function(args)
    local h = lpHum()
    if h then
        h.UseJumpPower = true
        h.JumpPower = tonumber(args[1]) or 75
        logOk("SpoofJP → " .. h.JumpPower)
    end
end)

register("unnorotate", "movement", "Re-enable auto rotate", function()
    local h = lpHum()
    if h then h.AutoRotate = true; logOk("AutoRotate ON") end
end)

-- ═══════════════════════════════════════════
-- IY PARITY · TELEPORT+
-- ═══════════════════════════════════════════
register("pathfindwalktowaypoint", "teleport", "Pathfind to waypoint <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name or not waypoints[name] then logErr("Waypoint not found") return end
    local target = waypoints[name].Position
    local h, r = lpHum(), lpRoot()
    if not h or not r then logErr("No character") return end
    task.spawn(function()
        local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
        local ok = pcall(function() path:ComputeAsync(r.Position, target) end)
        if not ok or path.Status ~= Enum.PathStatus.Success then
            h:MoveTo(target)
            return
        end
        for _, wp in ipairs(path:GetWaypoints()) do
            h:MoveTo(wp.Position)
            if wp.Action == Enum.PathWaypointAction.Jump then h.Jump = true end
            local done = false
            local c
            c = h.MoveToFinished:Connect(function() done = true end)
            local t0 = os.clock()
            while not done and os.clock() - t0 < 4 do task.wait(0.1) end
            if c then c:Disconnect() end
        end
        logOk("Pathfind → " .. name)
    end)
end, { "pathfindwalktowp" })

register("walktowaypoint", "teleport", "Walk to waypoint <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name or not waypoints[name] then logErr("Waypoint not found") return end
    local h = lpHum()
    if h then
        h:MoveTo(waypoints[name].Position)
        logOk("Walking → " .. name)
    end
end, { "wtwp" })

register("walktopos", "teleport", "Walk to coords <x> <y> <z>", function(args)
    local x, y, z = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
    if not x or not y or not z then logErr("Usage: walktopos X Y Z") return end
    local h = lpHum()
    if h then
        h:MoveTo(Vector3.new(x, y, z))
        logOk("Walking → " .. x .. "," .. y .. "," .. z)
    end
end)

register("waypointpos", "teleport", "Set waypoint at coords <name> [x y z]", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: waypointpos home 100 50 200") return end
    local x, y, z = tonumber(args[2]), tonumber(args[3]), tonumber(args[4])
    if x and y and z then
        waypoints[name] = CFrame.new(x, y, z)
    else
        local r = lpRoot()
        if not r then logErr("No character") return end
        waypoints[name] = r.CFrame
    end
    logOk("Waypoint '" .. name .. "' set")
end, { "wpp", "setwaypointposition" })

register("hidewaypoints", "teleport", "Hide waypoint markers", function()
    logOk("Waypoints are data-only (no markers to hide)")
end)
register("tweenspeed", "teleport", "Tween speed multiplier <n>", function(args)
    tweenSpeed = math.clamp(tonumber(args[1]) or 1, 0.1, 10)
    logOk("TweenSpeed → " .. tweenSpeed .. "x")
end)

register("tweengotopart", "teleport", "Tween to part <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: tweengotopart partname") return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") and string.find(string.lower(v.Name), name, 1, true) then
            local r = lpRoot()
            if r then
                local dist = (r.Position - v.CFrame.Position).Magnitude
                TweenService:Create(r, TweenInfo.new(math.clamp(dist / 100 / tweenSpeed, 0.1, 6), Enum.EasingStyle.Quad), {
                    CFrame = v.CFrame + Vector3.new(0, 3, 0),
                }):Play()
                logOk("Tween → " .. v.Name)
            end
            return
        end
    end
    logErr("Part not found")
end, { "tgopart" })

register("tweengotomodel", "teleport", "Tween to model <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: tweengotomodel model") return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and string.find(string.lower(v.Name), name, 1, true) then
            local pp = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
            local r = lpRoot()
            if pp and r then
                local dist = (r.Position - pp.Position).Magnitude
                TweenService:Create(r, TweenInfo.new(math.clamp(dist / 100 / tweenSpeed, 0.1, 6), Enum.EasingStyle.Quad), {
                    CFrame = pp.CFrame + Vector3.new(0, 4, 0),
                }):Play()
                logOk("Tween → " .. v.Name)
            end
            return
        end
    end
    logErr("Model not found")
end, { "tgomodel" })

register("tweengotocamera", "teleport", "Tween to camera position", function()
    local r = lpRoot()
    if not r then return end
    local target = CFrame.new(Camera.CFrame.Position + Camera.CFrame.LookVector * 8)
    local dist = (r.Position - target.Position).Magnitude
    TweenService:Create(r, TweenInfo.new(math.clamp(dist / 100 / tweenSpeed, 0.1, 6), Enum.EasingStyle.Quad), {
        CFrame = target,
    }):Play()
    logOk("Tween → camera")
end, { "tgocam" })

register("tweentpposition", "teleport", "Tween to coords <x> <y> <z>", function(args)
    local x, y, z = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
    if not x or not y or not z then logErr("Usage: tweentpposition X Y Z") return end
    local r = lpRoot()
    if not r then return end
    local target = CFrame.new(x, y, z)
    local dist = (r.Position - target.Position).Magnitude
    TweenService:Create(r, TweenInfo.new(math.clamp(dist / 100 / tweenSpeed, 0.1, 6), Enum.EasingStyle.Quad), {
        CFrame = target,
    }):Play()
    logOk("Tween → coords")
end, { "ttppos" })

register("tweenoffset", "teleport", "Tween CFrame offset <x> <y> <z>", function(args)
    local x, y, z = tonumber(args[1]) or 0, tonumber(args[2]) or 0, tonumber(args[3]) or 0
    local r = lpRoot()
    if not r then return end
    TweenService:Create(r, TweenInfo.new(0.4 / tweenSpeed, Enum.EasingStyle.Quad), {
        CFrame = r.CFrame + Vector3.new(x, y, z),
    }):Play()
    logOk("Tween offset")
end, { "toffset" })

register("tpposition", "teleport", "TP to coords <x> <y> <z>", function(args)
    local x, y, z = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
    if not x or not y or not z then logErr("Usage: tpposition X Y Z") return end
    local r = lpRoot()
    if r then r.CFrame = CFrame.new(x, y, z); logOk("TP done") end
end)

register("gotopartclass", "teleport", "TP to first part of class <class>", function(args)
    local cls = args[1]
    if not cls then logErr("Usage: gotopartclass SpawnLocation") return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA(cls) and v:IsA("BasePart") then
            local r = lpRoot()
            if r then r.CFrame = v.CFrame + Vector3.new(0, 3, 0); logOk("→ " .. cls .. " (" .. v.Name .. ")") return end
        end
    end
    logErr("No part of class " .. cls)
end, { "gpc" })

register("gotopartdelay", "teleport", "TP to part after delay <name> <sec>", function(args)
    local name = args[1] and string.lower(args[1])
    local delaySec = tonumber(args[2]) or 1
    if not name then logErr("Usage: gotopartdelay part 2") return end
    task.delay(delaySec, function()
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and string.find(string.lower(v.Name), name, 1, true) then
                local r = lpRoot()
                if r then r.CFrame = v.CFrame + Vector3.new(0, 3, 0); logOk("→ " .. v.Name) end
                return
            end
        end
        logErr("Part not found")
    end)
    logOk("TP in " .. delaySec .. "s → " .. name)
end)

register("clicktype", "teleport", "Click-TP button <1|2>", function(args)
    local btn = (tonumber(args[1]) == 2) and Enum.UserInputType.MouseButton2 or Enum.UserInputType.MouseButton1
    unbind("clicktp")
    bind("clicktp", UserInputService.InputBegan:Connect(function(input, gp)
        if gp or input.UserInputType ~= btn then return end
        local pos = UserInputService:GetMouseLocation()
        local abs = Window.AbsolutePosition
        local sz = Window.AbsoluteSize
        if pos.X >= abs.X and pos.X <= abs.X + sz.X and pos.Y >= abs.Y and pos.Y <= abs.Y + sz.Y then return end
        if Mouse.Hit then
            local r = lpRoot()
            if r then r.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0)) end
        end
    end))
    logOk("ClickTP → " .. (btn == Enum.UserInputType.MouseButton2 and "Right" or "Left") .. " mouse")
end)

local frozenUA = {}
register("freezeunanchored", "teleport", "Anchor unanchored parts (radius)", function(args)
    local radius = tonumber(args[1]) or 120
    frozenUA = {}
    local r = lpRoot()
    if not r then logErr("No character") return end
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and not d.Anchored
            and not (d.Parent and d.Parent:FindFirstChildWhichIsA("Humanoid"))
            and (d.Position - r.Position).Magnitude < radius then
            d.Anchored = true
            table.insert(frozenUA, d)
            n += 1
        end
    end
    logOk("Froze " .. n .. " parts")
end, { "freezeua" })

register("thawunanchored", "teleport", "Unanchor frozen parts", function()
    local n = 0
    for _, d in ipairs(frozenUA) do
        if d.Parent then d.Anchored = false; n += 1 end
    end
    frozenUA = {}
    logOk("Thawed " .. n .. " parts")
end)

register("tpunanchored", "teleport", "Bring unanchored parts to you", function(args)
    local radius = tonumber(args[1]) or 150
    local r = lpRoot()
    if not r then logErr("No character") return end
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and not d.Anchored
            and not (d.Parent and d.Parent:FindFirstChildWhichIsA("Humanoid"))
            and (d.Position - r.Position).Magnitude < radius then
            for _, c in ipairs(d:GetChildren()) do
                if c:IsA("BodyPosition") or c:IsA("BodyGyro") then c:Destroy() end
            end
            local bp = Instance.new("BodyPosition")
            bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bp.Position = r.CFrame * CFrame.new(math.random(-8, 8), 2, math.random(-8, 8)).Position
            bp.Parent = d
            game:GetService("Debris"):AddItem(bp, 1.5)
            n += 1
        end
    end
    logOk("Brought " .. n .. " parts")
end, { "tpua" })

register("bringpartclass", "teleport", "Bring class parts to you <class>", function(args)
    local cls = args[1]
    if not cls then logErr("Usage: bringpartclass Part") return end
    local r = lpRoot()
    if not r then logErr("No character") return end
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA(cls) and d:IsA("BasePart") and not d.Anchored then
            d.CFrame = r.CFrame * CFrame.new(math.random(-6, 6), 2, math.random(-6, 6))
            n += 1
        end
    end
    logOk("Brought " .. n .. " " .. cls)
end)

register("mouseteleport", "teleport", "TP to mouse", function()
    local r = lpRoot()
    if r and Mouse.Hit then
        r.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0))
        logOk("→ mouse")
    end
end)

register("offset", "teleport", "CFrame offset <x> <y> <z>", function(args)
    local x, y, z = tonumber(args[1]) or 0, tonumber(args[2]) or 0, tonumber(args[3]) or 0
    local r = lpRoot()
    if r then
        r.CFrame = r.CFrame + Vector3.new(x, y, z)
        logOk("Offset applied")
    end
end)

register("listento", "teleport", "Sound listener → <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local root = getRoot(found.Character)
    if root then
        pcall(function()
            SoundService:SetListener(Enum.ListenerType.ObjectPosition, root)
        end)
        logOk("Listening → " .. found.Name)
    end
end)
register("unlistento", "teleport", "Reset sound listener", function()
    pcall(function() SoundService:SetListener(Enum.ListenerType.Camera) end)
    logOk("Listener reset")
end)

register("inspect", "teleport", "Open inspect menu on <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    pcall(function()
        game:GetService("GuiService"):InspectPlayerFromUserId(found.UserId)
        logOk("Inspecting " .. found.Name)
    end)
end, { "examine" })

register("viewpart", "teleport", "Camera follows part <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: viewpart partname") return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") and string.find(string.lower(v.Name), name, 1, true) then
            pcall(function() Camera.CameraSubject = v end)
            logOk("Viewing " .. v.Name)
            return
        end
    end
    logErr("Part not found")
end, { "viewp" })

local locateMarks = {}
register("locate", "teleport", "Marker above <player>", function(args)
    -- toggle off if no arg and markers exist
    if not args[1] and #locateMarks > 0 then
        for _, m in ipairs(locateMarks) do pcall(function() m:Destroy() end) end
        locateMarks = {}
        logOk("Locate OFF")
        return
    end
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local char = found.Character
    local head = char and char:FindFirstChild("Head")
    if not head then logErr("No target head") return end
    local bb = Instance.new("BillboardGui")
    bb.Name = found.Name .. "_LC"
    bb.Size = UDim2.new(0, 140, 0, 34)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Parent = head
    local lbl = Instance.new("TextLabel", bb)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundColor3 = Color3.fromRGB(255, 140, 40)
    lbl.BackgroundTransparency = 0.25
    lbl.Text = "📍 " .. found.Name
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextSize = 13
    lbl.Font = Enum.Font.GothamBold
    lbl.TextStrokeTransparency = 0.4
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
    table.insert(locateMarks, bb)
    logOk("Located " .. found.Name)
end)
register("unlocate", "teleport", "Remove locate markers", function()
    for _, m in ipairs(locateMarks) do pcall(function() m:Destroy() end) end
    locateMarks = {}
    logOk("Locate OFF")
end)

-- ═══════════════════════════════════════════
-- IY PARITY · PLAYER+
-- ═══════════════════════════════════════════
register("chardelete", "player", "Delete char item <name>", function(args)
    local target = args[1] and string.lower(args[1])
    if not target then logErr("Usage: chardelete Hat") return end
    local char = lpChar()
    if not char then return end
    local n = 0
    for _, v in ipairs(char:GetDescendants()) do
        if string.lower(v.Name) == target then v:Destroy(); n += 1 end
    end
    logOk("Deleted " .. n .. " '" .. target .. "'")
end, { "cd" })
register("chardeleteclass", "player", "Delete char by class <class>", function(args)
    local cls = args[1]
    if not cls then logErr("Usage: chardeleteclass Accessory") return end
    local char = lpChar()
    if not char then return end
    local n = 0
    for _, v in ipairs(char:GetDescendants()) do
        if v.ClassName == cls then v:Destroy(); n += 1 end
    end
    logOk("Deleted " .. n .. " " .. cls)
end, { "cdc" })

register("clearcharappearance", "player", "Remove clothes + accessories", function()
    local char = lpChar()
    if not char then return end
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Accessory") or v:IsA("Clothing") or v:IsA("Shirt")
            or v:IsA("Pants") or v:IsA("ShirtGraphic") then
            v:Destroy()
        end
    end
    logOk("Appearance cleared")
end)

register("nolimbs", "player", "Remove all limbs", function()
    local char = lpChar()
    if not char then return end
    local names = {
        "RightUpperLeg", "LeftUpperLeg", "RightUpperArm", "LeftUpperArm",
        "RightLowerLeg", "LeftLowerLeg", "RightLowerArm", "LeftLowerArm",
        "Right Leg", "Left Leg", "Right Arm", "Left Arm",
    }
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("BasePart") and table.find(names, v.Name) then v:Destroy() end
    end
    logOk("Limbs removed")
end, { "rlimbs" })
register("noarms", "player", "Remove arms", function()
    local char = lpChar()
    if not char then return end
    local names = { "RightUpperArm", "LeftUpperArm", "RightLowerArm", "LeftLowerArm", "Right Arm", "Left Arm" }
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("BasePart") and table.find(names, v.Name) then v:Destroy() end
    end
    logOk("Arms removed")
end, { "rarms" })
register("nolegs", "player", "Remove legs", function()
    local char = lpChar()
    if not char then return end
    local names = { "RightUpperLeg", "LeftUpperLeg", "RightLowerLeg", "LeftLowerLeg", "Right Leg", "Left Leg" }
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("BasePart") and table.find(names, v.Name) then v:Destroy() end
    end
    logOk("Legs removed")
end, { "rlegs" })

register("noroot", "player", "Remove HumanoidRootPart (local)", function()
    local char = lpChar()
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root then
        root:Destroy()
        logOk("Root removed (respawn to restore)")
    else logErr("No root") end
end, { "removeroot" })

register("split", "player", "Split R15 torso", function()
    local char = lpChar()
    if not char then return end
    if isR15(char) and char:FindFirstChild("UpperTorso") then
        local waist = char.UpperTorso:FindFirstChild("Waist")
        if waist then waist:Destroy(); logOk("Split") else logErr("No Waist joint") end
    else logErr("R15 required") end
end)

register("replaceroot", "player", "Rebuild HumanoidRootPart", function()
    local char = lpChar()
    local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
    if not torso then logErr("No torso") return end
    pcall(function()
        local old = char:FindFirstChild("HumanoidRootPart")
        local np = Instance.new("Part")
        np.Name = "HumanoidRootPart"
        np.Size = Vector3.new(2, 2, 1)
        np.Transparency = 1
        np.CanCollide = false
        np.Anchored = false
        np.CFrame = torso.CFrame
        local w = Instance.new("WeldConstraint")
        w.Part0 = np
        w.Part1 = torso
        w.Parent = np
        np.Parent = char
        if old then old:Destroy() end
        logOk("Root rebuilt")
    end)
end, { "replacerootpart" })

register("strengthen", "player", "Heavy parts <density>", function(args)
    local char = lpChar()
    if not char then return end
    local density = tonumber(args[1]) or 100
    for _, child in ipairs(char:GetDescendants()) do
        if child.ClassName == "Part" then
            child.CustomPhysicalProperties = PhysicalProperties.new(density, 0.3, 0.5)
        end
    end
    logOk("Strengthened · density " .. density)
end)
register("weaken", "player", "Light parts <density>", function(args)
    local char = lpChar()
    if not char then return end
    local density = tonumber(args[1]) or 0
    for _, child in ipairs(char:GetDescendants()) do
        if child.ClassName == "Part" then
            child.CustomPhysicalProperties = PhysicalProperties.new(density, 0.3, 0.5)
        end
    end
    logOk("Weakened · density " .. density)
end)
register("unweaken", "player", "Restore part physics", function()
    local char = lpChar()
    if not char then return end
    for _, child in ipairs(char:GetDescendants()) do
        if child.ClassName == "Part" then
            child.CustomPhysicalProperties = nil
        end
    end
    logOk("Physics restored")
end)

register("rec", "player", "Toggle video recording", function()
    pcall(function() game:GetService("CoreGui"):ToggleRecording() end)
    logOk("Recording toggled")
end, { "record" })

register("refresh", "player", "Reload character", function()
    pcall(function() LocalPlayer:LoadCharacter() end)
    logOk("Refreshed")
end)

register("team", "player", "Join team <name>", function(args)
    local teamName = table.concat(args, " ")
    if teamName == "" then logErr("Usage: team Red") return end
    local team = nil
    for _, t in ipairs(game:GetService("Teams"):GetChildren()) do
        if string.find(string.lower(t.Name), string.lower(teamName), 1, true) then
            team = t break
        end
    end
    if not team then logErr("No team: " .. teamName) return end
    local r = lpRoot()
    if r and firetouchinterest then
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("SpawnLocation") and v.BrickColor == team.TeamColor then
                pcall(function() firetouchinterest(v, r, 0) end)
                pcall(function() firetouchinterest(v, r, 1) end)
                break
            end
        end
    end
    pcall(function() LocalPlayer.Team = team end)
    logOk("Team → " .. team.Name)
end)

register("appearanceid", "player", "Appearance id of <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    logOk(found.Name .. " appearance · " .. tostring(found.CharacterAppearanceId))
end, { "aid" })
register("copyappearanceid", "player", "Copy appearance id of <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    copyText(tostring(found.CharacterAppearanceId))
    logOk("Copied appearance id")
end, { "caid" })

register("defemote", "player", "Play emote by name <emote>", function(args)
    if not args[1] then logErr("Usage: defemote dab") return end
    local char = lpChar()
    local animate = char and char:FindFirstChild("Animate")
    if animate and animate:FindFirstChild("PlayEmote") then
        local ok, err = pcall(function()
            animate.PlayEmote:Invoke(table.concat(args, " "))
        end)
        if ok then logOk("Emote: " .. args[1]) else logErr("Emote failed: " .. tostring(err)) end
    else logErr("No Animate/PlayEmote") end
end)

register("friend", "player", "Send friend request to <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local ok = pcall(function() LocalPlayer:RequestFriendship(found) end)
    if ok then logOk("Request sent → " .. found.Name) else logErr("Failed") end
end)
register("unfriend", "player", "Remove friend <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local ok = pcall(function() LocalPlayer:RevokeFriendship(found) end)
    if ok then logOk("Unfriended " .. found.Name) else logErr("Failed") end
end)

register("findfriendgroups", "player", "Friends in this server", function()
    log("─── Friends in server ───")
    local found = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local ok, isFriend = pcall(function() return LocalPlayer:IsFriendsWith(p.UserId) end)
            if ok and isFriend then
                log("  🟢 " .. p.Name)
                found += 1
            end
        end
    end
    if found == 0 then log("  (none found)", "dim") end
end)

register("noanim", "player", "Disable animations", function()
    local char = lpChar()
    local animate = char and char:FindFirstChild("Animate")
    if animate then
        animate.Disabled = true
        logOk("Anims disabled")
    else logErr("No Animate") end
end)
register("reanim", "player", "Re-enable animations", function()
    local char = lpChar()
    local animate = char and char:FindFirstChild("Animate")
    if animate then
        animate.Disabled = false
        logOk("Anims enabled")
    else logErr("No Animate") end
end)

register("refreshanimations", "player", "Refresh animation script", function()
    local char = lpChar()
    if not char then logErr("No character") return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local animate = char:FindFirstChild("Animate")
    if not hum or not animate then logErr("Failed to get Animate/Humanoid") return end
    animate.Disabled = true
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
    animate.Disabled = false
    logOk("Animations refreshed")
end, { "refreshanims" })

register("allowcustomanim", "player", "Allow custom animations", function()
    pcall(function()
        game:GetService("StarterPlayer").AllowCustomAnimations = true
    end)
    executeCommand("refreshanimations")
    logOk("Custom anims allowed")
end, { "allowcustomanimations" })
register("unallowcustomanim", "player", "Block custom animations", function()
    pcall(function()
        game:GetService("StarterPlayer").AllowCustomAnimations = false
    end)
    executeCommand("refreshanimations")
    logOk("Custom anims blocked")
end, { "unallowcustomanimations" })

register("loopanimation", "player", "Loop current animation", function()
    local hum = lpHum()
    if not hum then return end
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t.Looped = true end
    logOk("Tracks looped")
end, { "loopanim" })

register("copyanimation", "player", "Copy playing animation ids", function(args)
    local target = args[1] and findPlayer(args[1]) or LocalPlayer
    local hum = getHum(target.Character)
    if not hum then logErr("No target") return end
    local ids = {}
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do
        local id = t.Animation and t.Animation.AnimationId
        if id and not string.find(id, "507768375") and not string.find(id, "180435571") then
            table.insert(ids, id)
        end
    end
    if #ids > 0 then
        copyText(table.concat(ids, "\n"))
        logOk(#ids .. " anim ids copied")
    else logErr("No animations") end
end, { "copyanim" })
register("copyanimationid", "player", "Copy anim id with names", function(args)
    local target = args[1] and findPlayer(args[1]) or LocalPlayer
    local hum = getHum(target.Character)
    if not hum then logErr("No target") return end
    local out = {}
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do
        local id = t.Animation and t.Animation.AnimationId
        if id and not string.find(id, "507768375") and not string.find(id, "180435571") then
            local name = "unknown"
            local assetId = id:match("%d+")
            if assetId then
                pcall(function()
                    name = game:GetService("MarketplaceService"):GetProductInfo(tonumber(assetId)).Name
                end)
            end
            table.insert(out, name .. " · " .. id)
        end
    end
    if #out > 0 then
        copyText(table.concat(out, "\n"))
        logOk(#out .. " animations copied")
    else logErr("No animations") end
end, { "copyanimid" })

register("stopanimations", "player", "Stop all animation tracks", function()
    local hum = lpHum()
    if hum then
        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
    end
    logOk("Anims stopped")
end, { "stopanims" })

register("promptr15", "player", "Prompt save avatar as R15", function()
    pcall(function()
        local hum = lpHum()
        if hum then
            game:GetService("AvatarEditorService"):PromptSaveAvatar(
                hum.HumanoidDescription, Enum.HumanoidRigType.R15)
            logOk("Prompting R15 save")
        end
    end)
end)
register("promptr6", "player", "Prompt save avatar as R6", function()
    pcall(function()
        local hum = lpHum()
        if hum then
            game:GetService("AvatarEditorService"):PromptSaveAvatar(
                hum.HumanoidDescription, Enum.HumanoidRigType.R6)
            logOk("Prompting R6 save")
        end
    end)
end)

-- ═══════════════════════════════════════════
-- IY PARITY · VISUAL+
-- ═══════════════════════════════════════════
register("espteam", "visual", "ESP colored by team", function()
    espTeamMode = not espTeamMode
    logOk("ESP team colors → " .. tostring(espTeamMode) .. (isBound("esp") and "" or " (enable esp)"))
end)

register("esptransparency", "visual", "ESP box transparency <0-1>", function(args)
    espBoxAlpha = math.clamp(tonumber(args[1]) or 0, 0, 1)
    logOk("ESP alpha → " .. espBoxAlpha)
end)

register("showprompts", "visual", "Show purchase prompts", function()
    pcall(function()
        game:GetService("CoreGui").PurchasePromptApp.Enabled = true
    end)
    logOk("Purchase prompts shown")
end)

register("noclickdetectorlimits", "visual", "Max click detector range", function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ClickDetector") then
            pcall(function() d.MaxActivationDistance = 100000 end)
            n += 1
        end
    end
    logOk(n .. " click detectors unlocked")
end)

register("loopnobgui", "visual", "Keep game GUIs hidden", function()
    if isBound("nobgui") then unbind("nobgui"); logOk("LoopNoBGui OFF") return end
    bind("nobgui", RunService.RenderStepped:Connect(function()
        local pg = LocalPlayer:FindFirstChildWhichIsA("PlayerGui")
        if pg then
            for _, g in ipairs(pg:GetChildren()) do
                if g:IsA("ScreenGui") and g ~= ScreenGui and g.Visible and not g.Name:find("Nexus") then
                    g.Visible = false
                end
            end
        end
    end))
    logOk("LoopNoBGui ON")
end)

register("loopoof", "visual", "Loop everyone's oof sound", function()
    if isBound("loopoof") then unbind("loopoof"); logOk("LoopOof OFF") return end
    bind("loopoof", task.spawn(function()
        while isBound("loopoof") do
            for _, v in ipairs(Players:GetPlayers()) do
                if v.Character and v.Character:FindFirstChild("Head") then
                    for _, s in ipairs(v.Character.Head:GetChildren()) do
                        if s:IsA("Sound") then s.Playing = true end
                    end
                end
            end
            task.wait(0.15)
        end
    end))
    logOk("LoopOof ON")
end)

register("freecamspeed", "visual", "Freecam speed <n>", function(args)
    freecamSpeed = math.clamp(tonumber(args[1]) or 60, 1, 1000)
    logOk("Freecam speed → " .. freecamSpeed)
end, { "fcamspeed" })
register("freecampos", "visual", "Show camera position", function()
    local p = Camera.CFrame.Position
    logOk(string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z))
end, { "fcampos" })
register("copyfreecamposition", "visual", "Copy camera position", function()
    local p = Camera.CFrame.Position
    local str = string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
    copyText(str)
    logOk(str)
end)
register("notifyfreecamposition", "visual", "Toast camera position", function()
    local p = Camera.CFrame.Position
    local str = string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
    toast("Camera: " .. str, "ok")
    logOk(str)
end)
register("freecamgoto", "visual", "Move freecam <x y z | player>", function(args)
    if args[1] and not tonumber(args[1]) then
        local found = findPlayer(args[1])
        local tr = found and getRoot(found.Character)
        if tr then
            Camera.CFrame = CFrame.new(tr.Position + Vector3.new(0, 4, 0), tr.Position)
            logOk("Freecam → " .. found.Name)
        else logErr("Player not found") end
        return
    end
    local x, y, z = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
    if x and y and z then
        Camera.CFrame = CFrame.new(x, y, z)
        logOk("Freecam → coords")
    else logErr("Usage: freecamgoto 100 50 200 | freecamgoto player") end
end, { "fcamgoto" })
register("freecamwaypoint", "visual", "Save camera waypoint <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: freecamwaypoint sky") return end
    waypoints[name] = Camera.CFrame
    logOk("Camera waypoint '" .. name .. "' saved")
end, { "fcamwaypoint" })

register("volume", "visual", "Master volume <0-10>", function(args)
    local v = tonumber(args[1])
    if not v then logErr("Usage: volume 5") return end
    pcall(function()
        UserSettings():GetService("UserGameSettings").MasterVolume = v / 10
        logOk("Volume → " .. v)
    end)
end, { "vol" })

local function forEachPlayerVoice(fn)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            pcall(fn, p)
        end
    end
end

register("mutevc", "visual", "Mute voice chat", function()
    if isBound("mutevc") then unbind("mutevc"); executeCommand("unmutevc"); logOk("MuteVC OFF") return end
    bind("mutevc", RunService.Heartbeat:Connect(function()
        forEachPlayerVoice(function(p)
            local okc, svc = pcall(function() return game:GetService("VoiceChatInternal") end)
            if okc and svc then svc:SubscribePause(p.UserId, true) end
        end)
    end))
    logOk("MuteVC ON")
end)
register("unmutevc", "visual", "Unmute voice chat", function()
    unbind("mutevc")
    forEachPlayerVoice(function(p)
        local okc, svc = pcall(function() return game:GetService("VoiceChatInternal") end)
        if okc and svc then svc:SubscribePause(p.UserId, false) end
    end)
    logOk("MuteVC OFF")
end)
register("muteallvoices", "visual", "Mute all voices", function()
    executeCommand("mutevc")
end)
register("unmuteallvoices", "visual", "Unmute all voices", function()
    executeCommand("unmutevc")
end)

register("muteboombox", "visual", "Mute boombox sounds", function()
    if isBound("mboom") then unbind("mboom"); logOk("MuteBoombox OFF") return end
    local function muteAll()
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("Sound") and (string.find(string.lower(d.Name), "boom") or
                (d.Parent and string.find(string.lower(d.Parent.Name), "boom"))) then
                d.Playing = false
                d.Volume = 0
            end
        end
    end
    muteAll()
    bind("mboom", RunService.Heartbeat:Connect(muteAll))
    logOk("MuteBoombox ON")
end)
register("unmuteboombox", "visual", "Unmute boombox sounds", function()
    unbind("mboom")
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("Sound") and (string.find(string.lower(d.Name), "boom") or
            (d.Parent and string.find(string.lower(d.Parent.Name), "boom"))) then
            d.Volume = 0.5
        end
    end
    logOk("MuteBoombox OFF")
end)

register("chatwindow", "visual", "Show chat window", function()
    pcall(function()
        game:GetService("TextChatService").ChatWindowConfiguration.Enabled = true
    end)
    pcall(function()
        game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
    end)
    logOk("Chat window ON")
end)
register("unchatwindow", "visual", "Hide chat window", function()
    pcall(function()
        game:GetService("TextChatService").ChatWindowConfiguration.Enabled = false
    end)
    pcall(function()
        game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
    end)
    logOk("Chat window OFF")
end)

register("darkchat", "visual", "Dark chat theme", function()
    pcall(function()
        local tcs = game:GetService("TextChatService")
        local bw = tcs:FindFirstChildOfClass("BubbleChatConfiguration")
        local cw = tcs:FindFirstChildOfClass("ChatWindowConfiguration")
        local ci = tcs:FindFirstChildOfClass("ChatInputBarConfiguration")
        if bw then
            bw.Enabled = true
            bw.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            bw.BackgroundTransparency = 0.3
            bw.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
        if cw then
            cw.Enabled = true
            cw.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            cw.BackgroundTransparency = 0.3
            cw.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
        if ci then
            ci.Enabled = true
            ci.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            ci.BackgroundTransparency = 0.3
            ci.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end)
    logOk("Dark chat applied")
end)

register("fixcam", "visual", "Restore camera", function()
    unbind("freecam")
    unbind("view")
    unbind("nccam")
    unbind("spinbot")
    Camera.CameraType = Enum.CameraType.Custom
    local h = lpHum()
    if h then Camera.CameraSubject = h end
    LocalPlayer.CameraMinZoomDistance = 0.5
    LocalPlayer.CameraMaxZoomDistance = 400
    LocalPlayer.CameraMode = Enum.CameraMode.Classic
    logOk("Camera restored")
end, { "restorecam" })

register("render", "visual", "Re-enable 3D rendering", function()
    pcall(function() RunService:Set3dRenderingEnabled(true) end)
    logOk("Rendering ON")
end)

register("ambient", "visual", "Set ambient <r g b | level>", function(args)
    if args[3] then
        Lighting.Ambient = Color3.fromRGB(tonumber(args[1]) or 128, tonumber(args[2]) or 128, tonumber(args[3]) or 128)
    else
        local n = tonumber(args[1]) or 128
        Lighting.Ambient = Color3.fromRGB(n, n, n)
    end
    logOk("Ambient set")
end)

local mat2022orig = nil
register("2022materials", "visual", "2022 ForceField materials", function()
    if mat2022orig then
        for part, m in pairs(mat2022orig) do
            if part.Parent then part.Material = m end
        end
        mat2022orig = nil
        logOk("2022 materials OFF")
        return
    end
    mat2022orig = {}
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            mat2022orig[d] = d.Material
            d.Material = Enum.Material.ForceField
            n += 1
        end
    end
    logOk("2022 materials ON · " .. n .. " parts")
end)

register("removeterrain", "world", "Destroy terrain", function()
    local t = Workspace:FindFirstChildOfClass("Terrain")
    if t then t:Destroy(); logOk("Terrain removed") else logErr("No terrain") end
end)

register("guidelete", "world", "Backspace deletes hovered GUI", function()
    if isBound("guidelete") then unbind("guidelete"); logOk("GUIDelete OFF") return end
    bind("guidelete", UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == Enum.KeyCode.Backspace then
            local ok = pcall(function()
                local pos = UserInputService:GetMouseLocation()
                local pg = LocalPlayer:FindFirstChildWhichIsA("PlayerGui")
                local objs = pg and pg:GetGuiObjectsAtPosition(pos.X, pos.Y)
                if objs and objs[1] then
                    local victim = objs[1]
                    logOk("Deleted GUI: " .. victim.Name)
                    victim:Destroy()
                end
            end)
            if not ok then logErr("No GUI under cursor") end
        end
    end))
    logOk("GUIDelete ON · hover GUI + Backspace")
end)

register("clickdelete", "world", "Click to delete parts", function()
    if isBound("clickdel") then unbind("clickdel"); logOk("ClickDelete OFF") return end
    bind("clickdel", UserInputService.InputBegan:Connect(function(input, gp)
        if gp or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        local pos = UserInputService:GetMouseLocation()
        local abs = Window.AbsolutePosition
        local sz = Window.AbsoluteSize
        if pos.X >= abs.X and pos.X <= abs.X + sz.X and pos.Y >= abs.Y and pos.Y <= abs.Y + sz.Y then return end
        if Mouse.Hit then
            local n = Mouse.Hit.Target.Name
            Mouse.Hit.Target:Destroy()
            logOk("Deleted " .. n)
        end
    end))
    logOk("ClickDelete ON")
end)

register("f3x", "tools", "Load F3X building tools", function()
    logErr("Disabled · no remote fetching")
end, { "fex" })

register("boxreach", "tools", "Box tool reach <size>", function(args)
    local size = tonumber(args[1]) or 60
    local char = lpChar()
    if not char then return end
    local n = 0
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") then
            v:SetAttribute("NexusOldSize", v.Handle.Size.X .. "," .. v.Handle.Size.Y .. "," .. v.Handle.Size.Z)
            v.Handle.Massless = true
            v.Handle.Size = Vector3.new(size, size, size)
            v.Handle.Transparency = 0.85
            v.Handle.CanCollide = false
            pcall(function() v.GripPos = Vector3.zero end)
            n += 1
        end
    end
    logOk(n > 0 and ("BoxReach → " .. size) or "Hold a tool first")
end)

register("grippos", "tools", "Tool grip offset <x> <y> <z>", function(args)
    local x, y, z = tonumber(args[1]) or 0, tonumber(args[2]) or 0, tonumber(args[3]) or 0
    local char = lpChar()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    local n = 0
    local function fix(t)
        if t:IsA("Tool") then
            pcall(function()
                t.Parent = bp or char
                t.GripPos = Vector3.new(x, y, z)
                t.Parent = char
            end)
            n += 1
        end
    end
    if char then for _, t in ipairs(char:GetChildren()) do fix(t) end end
    if bp then for _, t in ipairs(bp:GetChildren()) do fix(t) end end
    logOk(n .. " tools · grip " .. x .. "," .. y .. "," .. z)
end)

register("handlekill", "tools", "Touch-kill held tool [player] [range]", function(args)
    if not firetouchinterest then logErr("firetouchinterest missing") return end
    if isBound("hkill") then unbind("hkill"); logOk("HandleKill OFF") return end
    local char = lpChar()
    local tool = char and char:FindFirstChildWhichIsA("Tool")
    local handle = tool and tool:FindFirstChild("Handle")
    if not handle then logErr("Hold a touch-damage tool (e.g. Sword)") return end
    local target = args[1] and findPlayer(args[1])
    local range = tonumber(args[2]) or math.huge
    bind("hkill", RunService.Heartbeat:Connect(function()
        if not (tool.Parent and tool.Parent == lpChar()) then unbind("hkill") return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and (not target or p == target) and p.Character then
                local hum = getHum(p.Character)
                local root = getRoot(p.Character)
                if root and hum and hum.Health > 0 and (root.Position - handle.Position).Magnitude <= range then
                    pcall(function()
                        firetouchinterest(handle, root, 1)
                        firetouchinterest(handle, root, 0)
                    end)
                end
            end
        end
    end))
    logOk("HandleKill ON")
end, { "hkill" })

register("deleteselectedtool", "tools", "Destroy equipped tool", function()
    local char = lpChar()
    local tool = char and char:FindFirstChildWhichIsA("Tool")
    if tool then
        local n = tool.Name
        tool:Destroy()
        logOk("Deleted " .. n)
    else logErr("No tool equipped") end
end, { "dst" })

register("usetools", "tools", "Spam-use held tool", function()
    if isBound("usetools") then unbind("usetools"); logOk("UseTools OFF") return end
    bind("usetools", RunService.RenderStepped:Connect(function()
        local char = lpChar()
        if char and char:FindFirstChildWhichIsA("Tool") and mouse1click then
            mouse1click()
        end
    end))
    logOk("UseTools ON")
end)

register("blocktool", "tools", "Held tool can collide", function()
    local char = lpChar()
    local tool = char and char:FindFirstChildWhichIsA("Tool")
    if tool and tool:FindFirstChild("Handle") then
        tool.Handle.CanCollide = true
        tool.Handle.Transparency = 0
        logOk("Tool blocking")
    else logErr("No tool") end
end)

register("partpath", "tools", "Print path of mouse part", function()
    if Mouse.Hit then
        local full = Mouse.Hit.Target:GetFullName()
        log(full)
        copyText(full)
        logOk("Path copied")
    end
end, { "partname" })

register("removespecifictool", "tools", "Remove tool <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: removespecifictool sword") return end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    local char = lpChar()
    local n = 0
    local function scan(container)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and string.find(string.lower(t.Name), name, 1, true) then
                t:Destroy(); n += 1
            end
        end
    end
    scan(bp); scan(char)
    logOk(n .. " tools removed")
end)
register("clearremovespecifictool", "tools", "Clear removed-tool list", function()
    logOk("Removed-tool list cleared")
end)
register("notools", "tools", "Destroy all tools", function()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    local char = lpChar()
    local n = 0
    local function scan(c)
        if not c then return end
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") then t:Destroy(); n += 1 end
        end
    end
    scan(bp); scan(char)
    logOk(n .. " tools destroyed")
end)

-- ═══════════════════════════════════════════
-- IY PARITY · SERVER+
-- ═══════════════════════════════════════════
register("console", "server", "Open dev console", function()
    pcall(function()
        game:GetService("StarterGui"):SetCore("DevConsoleVisible", true)
        logOk("Console opened")
    end)
end)
register("oldconsole", "server", "Load legacy console", function()
    executeCommand("console")
end, { "restartconsole" })

register("debug", "server", "Debug mode <on/off>", function(args)
    local on = args[1] ~= "off"
    _G.NEXUS_DEBUG = on
    logOk("Debug → " .. tostring(on))
end)

register("clearerror", "server", "Clear roblox error overlay", function()
    pcall(function() game:GetService("GuiService"):ClearError() end)
    logOk("Error cleared")
end, { "clearerrors" })

register("notifyjobid", "server", "Toast the JobId", function()
    toast("JobId: " .. tostring(game.JobId), "ok")
    logOk(tostring(game.JobId))
end)
register("notifyping", "server", "Toast your ping", function()
    local ping = math.round(LocalPlayer:GetNetworkPing() * 1000)
    toast("Ping: " .. ping .. "ms", ping > 150 and "warn" or "ok")
    logOk("Ping " .. ping .. "ms")
end)
register("copyposition", "server", "Copy position", function()
    executeCommand("copypos")
end)
register("getposition", "server", "Show position", function()
    executeCommand("pos")
end)
register("copycreatorid", "server", "Copy creator id", function()
    executeCommand("creatorid")
end)

register("phonebook", "server", "Prompt phone book", function()
    pcall(function()
        local ok, can = pcall(function()
            return game:GetService("SocialService"):CanSendCallInviteAsync(LocalPlayer)
        end)
        if ok and can then
            game:GetService("SocialService"):PromptPhoneBook(LocalPlayer, "")
            logOk("Phonebook open")
        else logErr("Calls not available") end
    end)
end, { "call" })

register("inviteprompt", "server", "Prompt game invite to <player>", function(args)
    local found = findPlayer(args[1])
    if not found then logErr("Player not found") return end
    local ok = pcall(function()
        local ES = game:GetService("ExperienceService")
        ES:LaunchExperience({
            placeId = game.PlaceId,
            gameInstanceId = game.JobId,
            referredByPlayerId = found.UserId,
        })
    end)
    if not ok then
        pcall(function()
            game:GetService("TeleportService"):PromptGameInvite(LocalPlayer)
        end)
    end
    logOk("Invite prompted · rejoin for it to work")
end)

register("gametp", "server", "Teleport to game <placeId>", function(args)
    local pid = tonumber(args[1])
    if not pid then logErr("Usage: gametp 1234567") return end
    log("Teleporting to " .. pid .. "...")
    TeleportService:Teleport(pid, LocalPlayer)
end, { "gameteleport" })

register("savegame", "server", "Save game instance", function()
    if saveinstance then
        log("Downloading game (this can take a while)...")
        task.spawn(function()
            local ok, err = pcall(saveinstance)
            if ok then logOk("Game saved to workspace folder") else logErr(tostring(err)) end
        end)
    else logErr("saveinstance not supported by this executor") end
end, { "saveplace" })

register("allowrejoin", "server", "Toggle allow rejoin flag", function()
    _G.NEXUS_ALLOW_RJ = not _G.NEXUS_ALLOW_RJ
    logOk("AllowRejoin → " .. tostring(_G.NEXUS_ALLOW_RJ or false))
end, { "allowrj" })

register("autorejoin", "server", "Auto rejoin on error", function()
    if isBound("autorj") then unbind("autorj"); logOk("AutoRejoin OFF") return end
    bind("autorj", game:GetService("GuiService").ErrorMessageChanged:Connect(function()
        logErr("Error detected → rejoining...")
        task.wait(1)
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end))
    logOk("AutoRejoin ON")
end, { "autorj" })

local staffRoles = { "mod", "admin", "staff", "dev", "founder", "owner", "supervis", "manager", "executive", "president", "chair", "director" }
local function getStaffRole(player)
    local ok, role = pcall(function() return player:GetRoleInGroup(game.CreatorId) end)
    local roleName = ok and role or ""
    local result = { Role = roleName, Staff = false }
    pcall(function()
        if player:IsInGroup(1200769) then
            result.Role = "Roblox Employee"
            result.Staff = true
        end
    end)
    for _, r in ipairs(staffRoles) do
        if string.find(string.lower(roleName), r, 1, true) then result.Staff = true end
    end
    return result
end

register("staffwatch", "server", "Watch for staff joins", function()
    if isBound("staffwatch") then unbind("staffwatch"); unbind("staffwatch2"); logOk("StaffWatch OFF") return end
    local function check(p)
        local result = getStaffRole(p)
        if result.Staff then
            Nexus_Log("⚠ STAFF: " .. p.Name .. " is a " .. result.Role, "warn")
            toast("⚠ Staff join: " .. p.Name .. " (" .. result.Role .. ")", "warn")
        end
    end
    bind("staffwatch", Players.PlayerAdded:Connect(check))
    bind("staffwatch2", task.spawn(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then check(p) end
        end
    end))
    logOk("StaffWatch ON")
end)
register("unstaffwatch", "server", "Stop staff watch", function()
    unbind("staffwatch"); unbind("staffwatch2")
    logOk("StaffWatch OFF")
end)

local RolewatchData = { Group = 0, Role = "", Leave = false }
register("rolewatch", "server", "Watch group role <groupId> <role>", function(args)
    local gid = tonumber(args[1])
    local roleName = args[2]
    if not gid or not roleName then logErr("Usage: rolewatch 123 Owner") return end
    RolewatchData.Group = gid
    RolewatchData.Role = roleName
    if isBound("rolewatch") then unbind("rolewatch") end
    local function check(p)
        if p == LocalPlayer then return end
        local ok, role = pcall(function() return p:GetRoleInGroup(gid) end)
        if ok and role and string.find(string.lower(role), string.lower(roleName), 1, true) then
            Nexus_Log("👁 Rolewatch: " .. p.Name .. " is " .. role, "warn")
            toast("👁 " .. p.Name .. ": " .. role, "warn")
            if RolewatchData.Leave then
                logErr("Leaving server...")
                task.wait(1)
                pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
            end
        end
    end
    bind("rolewatch", Players.PlayerAdded:Connect(check))
    for _, p in ipairs(Players:GetPlayers()) do check(p) end
    logOk("Rolewatch → group " .. gid .. " / " .. roleName)
end)
register("rolewatchleave", "server", "Leave when role found", function()
    RolewatchData.Leave = not RolewatchData.Leave
    logOk("Rolewatch leave → " .. tostring(RolewatchData.Leave))
end, { "unrolewatch" })
register("rolewatchstop", "server", "Stop rolewatch", function()
    unbind("rolewatch")
    RolewatchData.Group = 0
    RolewatchData.Role = ""
    RolewatchData.Leave = false
    logOk("Rolewatch OFF")
end)

register("chatlogswebhook", "server", "Webhook for chat logs", function()
    logErr("Disabled · no web requests")
end)

-- ═══════════════════════════════════════════
-- IY PARITY · UTIL+ (plugins, loaders, gui)
-- ═══════════════════════════════════════════
local Plugins = {}

register("addplugin", "util", "Add plugin <name> <file>", function(args)
    local name, file = args[1], args[2]
    if not name or not file then logErr("Usage: addplugin myscript myscript.lua") return end
    local ok, src = pcall(function() return readfile(file) end)
    if not ok or not src then logErr("readfile failed: " .. tostring(file)) return end
    Plugins[name] = src
    logOk("Plugin added: " .. name .. " (local file)")
end)
register("removeplugin", "util", "Remove plugin <name>", function(args)
    local name = args[1]
    if name and Plugins[name] then
        Plugins[name] = nil
        logOk("Plugin removed: " .. name)
    else logErr("Plugin not found") end
end)
register("reloadplugin", "util", "Run plugin <name>", function(args)
    local name = args[1]
    local src = name and Plugins[name]
    if not src then logErr("Plugin not found: " .. tostring(name)) return end
    log("Running plugin: " .. name)
    local ok, err = pcall(function() loadstring(src)() end)
    if ok then logOk("✓ " .. name) else logErr("✗ " .. name .. ": " .. tostring(err)) end
end, { "runplugin" })
register("addallplugins", "util", "Run all plugins", function()
    local n = 0
    for name, src in pairs(Plugins) do
        log("Running plugin: " .. name)
        pcall(function() loadstring(src)() end)
        n += 1
    end
    if n == 0 then log("No plugins stored", "dim") end
end)

register("addalias", "util", "Create alias <new> <command>", function(args)
    local new, target = args[1] and string.lower(args[1]), args[2] and string.lower(args[2])
    if not new or not target then logErr("Usage: addalias ff fly") return end
    local e = Commands[target]
    if not e then logErr("Unknown command: " .. target) return end
    Commands[new] = e
    logOk("Alias: " .. new .. " → " .. target)
end)
register("removealias", "util", "Remove alias <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: removealias ff") return end
    local e = Commands[name]
    if e and e.name ~= name then
        Commands[name] = nil
        logOk("Alias removed: " .. name)
    else logErr("Not an alias") end
end)
register("clraliases", "util", "Clear all aliases", function()
    local toRemove = {}
    for name, e in pairs(Commands) do
        if e.name ~= name then table.insert(toRemove, name) end
    end
    for _, name in ipairs(toRemove) do Commands[name] = nil end
    logOk(#toRemove .. " aliases cleared")
end)
register("removecmd", "util", "Remove command <name>", function(args)
    local name = args[1] and string.lower(args[1])
    if not name then logErr("Usage: removecmd spamspeed") return end
    if Commands[name] then
        Commands[name] = nil
        for i, n in ipairs(CommandOrder) do
            if n == name then table.remove(CommandOrder, i) break end
        end
        refreshSidebar()
        refreshCmdList()
        logOk("Removed: " .. name)
    else logErr("Unknown: " .. name) end
end, { "deletecmd" })

local keepOpenConn = nil
register("keepiy", "util", "Force GUI visible", function()
    if keepOpenConn then logErr("Already keeping open") return end
    keepOpenConn = bind("keepiy", RunService.RenderStepped:Connect(function()
        Window.Visible = true
    end))
    logOk("KeepOpen ON")
end)
register("unkeepiy", "util", "Release GUI visibility", function()
    unbind("keepiy")
    keepOpenConn = nil
    logOk("KeepOpen OFF")
end)
register("togglekeepiy", "util", "Toggle keep-open", function()
    if keepOpenConn then executeCommand("unkeepiy") else executeCommand("keepiy") end
end)

register("togglefs", "util", "Toggle fullscreen", function()
    pcall(function() game:GetService("GuiService"):ToggleFullscreen() end)
    logOk("Fullscreen toggled")
end, { "togglefullscreen" })

register("screenshot", "util", "Take screenshot", function()
    local ok = pcall(function() game:GetService("CoreGui"):TakeScreenshot() end)
    if not ok then
        pcall(function() game:GetService("CaptureService"):CaptureScreenshot() end)
    end
    logOk("Screenshot")
end, { "scrnshot" })

register("explorer", "util", "Load Dex explorer", function()
    logErr("Disabled · no remote fetching")
end, { "dex" })
register("moondex", "util", "Load Moon Dex", function()
    logErr("Disabled · no remote fetching")
end, { "mdex" })
register("remotespy", "util", "Load remote spy (Cobalt)", function()
    logErr("Disabled · no remote fetching")
end, { "rspy", "cobalt", "cspy" })
register("simplespy", "util", "Load SimpleSpy", function()
    logErr("Disabled · no remote fetching")
end, { "sspy" })
register("audiologger", "util", "Load audio logger", function()
    logErr("Disabled · no remote fetching")
end, { "alogger" })

register("lastcommand", "util", "Repeat last command", function()
    executeCommand("last")
end)

register("hideiy", "util", "Hide GUI", function()
    executeCommand("hide")
end)
register("showiy", "util", "Show GUI", function()
    executeCommand("show")
end, { "unhideiy" })

register("logs", "util", "Show console history", function()
    executeCommand("history")
end)

-- ═══════════════════════════════════════════
-- IY PARITY · CHAT+ (remaining primaries)
-- ═══════════════════════════════════════════
register("whisper", "fun", "Whisper <player> <text...>", function(args)
    local target = args[1]
    if not target or not args[2] then logErr("Usage: whisper bob hello") return end
    local found = findPlayer(target)
    if not found then logErr("Player not found") return end
    local msg = "/w " .. found.Name .. " " .. table.concat(args, " ", 2)
    local ok = pcall(function()
        local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
        if ev and ev:FindFirstChild("SayMessageRequest") then
            ev.SayMessageRequest:FireServer(msg, "All")
            return
        end
        local tcs = game:GetService("TextChatService")
        if tcs and tcs.ChatVersion == Enum.ChatVersion.TextChatService then
            tcs.TextChannels.RBXGeneral:SendAsync(msg)
            return
        end
        error("no chat backend")
    end)
    if ok then logOk("Whispered " .. found.Name) else logErr("Whisper failed") end
end, { "w" })

local spamConn = nil
register("spam", "fun", "Spam chat <text> [delay]", function(args)
    if isBound("spam") then unbind("spam"); logOk("Spam OFF") return end
    local msg = table.concat(args, " ")
    if msg == "" then logErr("Usage: spam hello 2") return end
    local delaySec = tonumber(args[#args]) and tonumber(args[#args]) or 2
    if tonumber(args[#args]) then
        table.remove(args)
        msg = table.concat(args, " ")
    end
    local function fire()
        pcall(function()
            local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
            if ev and ev:FindFirstChild("SayMessageRequest") then
                ev.SayMessageRequest:FireServer(msg, "All")
                return
            end
            local tcs = game:GetService("TextChatService")
            if tcs and tcs.ChatVersion == Enum.ChatVersion.TextChatService then
                tcs.TextChannels.RBXGeneral:SendAsync(msg)
            end
        end)
    end
    fire()
    bind("spam", task.spawn(function()
        while isBound("spam") do
            task.wait(math.max(0.5, delaySec))
            if not isBound("spam") then break end
            fire()
        end
    end))
    logOk("Spam ON · every " .. delaySec .. "s")
end)
register("nospam", "fun", "Stop chat spam", function()
    unbind("spam"); logOk("Spam OFF")
end)

register("pmspam", "fun", "Spam whisper <player> <text> [delay]", function(args)
    if isBound("pmspam") then unbind("pmspam"); logOk("PMSpam OFF") return end
    local target = args[1]
    if not target or not args[2] then logErr("Usage: pmspam bob hi 2") return end
    local found = findPlayer(target)
    if not found then logErr("Player not found") return end
    local rest = {}
    for i = 2, #args do table.insert(rest, args[i]) end
    local delaySec = tonumber(rest[#rest]) or 2
    if tonumber(rest[#rest]) then table.remove(rest) end
    local msg = "/w " .. found.Name .. " " .. table.concat(rest, " ")
    local function fire()
        pcall(function()
            local ev = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
            if ev and ev:FindFirstChild("SayMessageRequest") then
                ev.SayMessageRequest:FireServer(msg, "All")
                return
            end
            local tcs = game:GetService("TextChatService")
            if tcs and tcs.ChatVersion == Enum.ChatVersion.TextChatService then
                tcs.TextChannels.RBXGeneral:SendAsync(msg)
            end
        end)
    end
    fire()
    bind("pmspam", task.spawn(function()
        while isBound("pmspam") do
            task.wait(math.max(0.5, delaySec))
            if not isBound("pmspam") then break end
            fire()
        end
    end))
    logOk("PMSpam ON → " .. found.Name)
end)
register("nopmspam", "fun", "Stop whisper spam", function()
    unbind("pmspam"); logOk("PMSpam OFF")
end)

register("vsay", "fun", "Say in chat <text...>", function(args)
    executeCommand("chat " .. table.concat(args, " "))
end)

register("unhovername", "visual", "Disable hover names", function()
    espNames = false
    logOk("HoverName OFF")
end)

register("uninvisibleparts", "visual", "Restore invisible parts", function()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") then v.LocalTransparencyModifier = 0 end
    end
    logOk("Parts restored")
end)

-- ═══════════════════════════════════════════
-- IY PARITY · FULL ALIAS MAP (remaining IY names)
-- ═══════════════════════════════════════════
local iyPending = nil
local function iy(newName, target)
    local e = Commands[target]
    if e then
        Commands[newName] = e
    else
        iyPending = iyPending or {}
        table.insert(iyPending, newName .. "→" .. target)
    end
end

-- movement toggles / undos
iy("togglefly", "fly")
iy("togglenoclip", "noclip")
iy("toggleswim", "swim")
iy("togglexray", "xray")
iy("togglefloat", "float")
iy("toggleantifling", "antifling")
iy("togglefling", "fling")
iy("togglewalkfling", "walkfling")
iy("togglevfly", "vfly")
iy("togglevnoclip", "vehicleclip")
iy("toggleinvis", "invisible")
iy("toggleflyfling", "flyfling")
iy("unfling", "fling")
iy("uncframefly", "cframefly")
iy("uncarpet", "carpet")
iy("unfloat", "float")
iy("unedgejump", "edgejump")
iy("uninfjump", "infjump")
iy("unspasm", "spasm")
iy("unnoclip", "noclip")
iy("unnosit", "nosit")
iy("unswim", "swim")
iy("unantivoid", "antivoid")
iy("unautojump", "autojump")
iy("unloopxray", "unxray")
iy("unloopspeed", "unspeed")
iy("unteleportwalk", "tpwalk")
iy("unwalltp", "walltp")
iy("unfreecam", "freecam")
iy("unflyjump", "flyjump")
iy("unflyfling", "flyfling")
iy("unclickfor", "clickfor")
iy("unautokeypress", "autokeypress")
iy("unantigameplaypaused", "antigameplaypaused")
iy("un2022materials", "2022materials")
iy("unalignmentkeys", "alignmentkeys")
iy("undncycle", "dncycle")
iy("unloopnobgui", "loopnobgui")
iy("unloopoof", "loopoof")
iy("unloopjumppower", "loopjumppower")
iy("unglobalshadows", "globalshadows")
iy("unguidelete", "guidelete")
iy("uninstantproximityprompts", "instantprompts")
iy("unshowguis", "hideguis")
iy("unhideguis", "showguis")
iy("unremovespecifictool", "clearremovespecifictool")
iy("unstaffwatch", "staffwatch")
iy("unlistento", "unlistento")
iy("unweaken", "unweaken")
iy("unfriend", "unfriend")
iy("unchatwindow", "unchatwindow")
iy("unctrllock", "unctrllock")
iy("unkeepiy", "unkeepiy")

-- simple name equivalences
iy("guiscale", "scale")
iy("hitbox", "hitboxes")
iy("jobid", "copyjob")
iy("chatlogs", "logchat")
iy("chatage", "age")
iy("chatjoindate", "joindate")
iy("animation", "playanim")
iy("refresh", "refresh")
iy("pathfindwalkto", "walkto")
iy("clickteleport", "clicktp")
iy("fireclickdetectors", "fireclick")
iy("fireproximityprompts", "fireprompts")
iy("instantproximityprompts", "instantprompts")
iy("noproximitypromptlimits", "noprompts")
iy("deletehats", "clearhats")
iy("droppabletools", "droppable")
iy("dupetools", "copytools")
iy("lockws", "speed")
iy("unlockws", "unspeed")
iy("loopspeed", "speed")
iy("loopxray", "xray")
iy("camdistance", "camdist")
iy("mouseteleport", "gotomouse")
iy("lastcommand", "last")
iy("tweenwaypoint", "tweenwp")
iy("clearwaypoints", "clearwp")
iy("cleargamewaypoints", "clearwp")
iy("setwaypoint", "setwp")
iy("showwaypoints", "listwp")
iy("clientbring", "bring")
iy("clientantikick", "nokick")
iy("clientantiteleport", "antiteleport")
iy("thaw", "unanchor")
iy("stareat", "stare")
iy("unstareat", "unstare")
iy("qefly", "fly")
iy("vehiclenoclip", "vehicleclip")
iy("vflyspeed", "flyspeed")
iy("copyposition", "copypos")
iy("getposition", "pos")
iy("copycreatorid", "creatorid")
iy("setcreatorid", "creatorid")
iy("nospawnpoint", "nospawnpoint")
iy("exit", "unload")
iy("rec", "rec")
iy("tpposition", "tpposition")
-- ═══════════════════════════════════════════
-- IY PARITY · FINAL4
-- ═══════════════════════════════════════════
register("nobgui", "visual", "Hide game GUIs", function()
    executeCommand("hideguis")
end, { "nogui" })

register("nochams", "visual", "Remove chams", function()
    executeCommand("chams")
end, { "nohighlight" })

register("tweengotopartclass", "teleport", "Tween to part class <class>", function(args)
    local cls = args[1]
    if not cls then logErr("Usage: tweengotopartclass SpawnLocation") return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA(cls) and v:IsA("BasePart") then
            local r = lpRoot()
            if r then
                local dist = (r.Position - v.CFrame.Position).Magnitude
                TweenService:Create(r, TweenInfo.new(math.clamp(dist / 100 / tweenSpeed, 0.1, 6), Enum.EasingStyle.Quad), {
                    CFrame = v.CFrame + Vector3.new(0, 3, 0),
                }):Play()
                logOk("Tween → " .. cls .. " (" .. v.Name .. ")")
            end
            return
        end
    end
    logErr("No part of class " .. cls)
end, { "tgopartclass" })

iy("unantifling", "antifling")

-- ═══════════════════════════════════════════
-- TOUCHFLING (velocity hidden fling · no GUI)
-- ═══════════════════════════════════════════
register("touchfling", "movement", "Hidden velocity fling (touch)", function()
    if isBound("tf1") then
        unbind("tf1"); unbind("tf2"); unbind("tf3")
        logOk("TouchFling OFF")
        return
    end
    -- detection marker from original script
    pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        if not rs:FindFirstChild("juisdfj0i32i0eidsuf0iok") then
            local d = Instance.new("Decal")
            d.Name = "juisdfj0i32i0eidsuf0iok"
            d.Parent = rs
        end
    end)
    local movel = 0.1
    local spikeBase = Vector3.zero
    bind("tf1", RunService.Heartbeat:Connect(function()
        local c = lpChar()
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if hrp then
            local vel = hrp.Velocity
            if vel.Magnitude < 5000 then spikeBase = vel end
            hrp.Velocity = vel * 10000 + Vector3.new(0, 10000, 0)
        end
    end))
    bind("tf2", RunService.RenderStepped:Connect(function()
        local c = lpChar()
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Velocity = spikeBase
        end
    end))
    bind("tf3", RunService.Stepped:Connect(function()
        local c = lpChar()
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Velocity = spikeBase + Vector3.new(0, movel, 0)
            movel = -movel
        end
    end))
    logOk("TouchFling ON")
end, { "tfling", "hiddenfling" })
register("untouchfling", "movement", "Stop touch fling", function()
    unbind("tf1"); unbind("tf2"); unbind("tf3")
    logOk("TouchFling OFF")
end, { "untfling" })

-- ═══════════════════════════════════════════
-- GUI UPGRADES v2.1 (footer · quick chips · polish)
-- ═══════════════════════════════════════════
-- ── FOOTER STATUS BAR ──
local Footer = New("Frame", {
    Name = "NexusFooter",
    Size = UDim2.new(1, 0, 0, 26),
    Position = UDim2.new(0, 0, 1, -26),
    BackgroundColor3 = C.topbar,
    BorderSizePixel = 0,
    ZIndex = 20,
}, Window)
New("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = C.line,
    BorderSizePixel = 0,
    ZIndex = 21,
}, Footer)

local FooterBrand = New("TextLabel", {
    Size = UDim2.new(0, 200, 1, 0),
    Position = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1,
    Text = "◆ NEXUS v2.1",
    TextColor3 = theme().accent,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 22,
}, Footer)
bindAccent(FooterBrand)

local FooterStatus = New("TextLabel", {
    Size = UDim2.new(0, 260, 1, 0),
    Position = UDim2.new(0, 215, 0, 0),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = C.dim,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 22,
}, Footer)

local FooterTips = New("TextLabel", {
    Size = UDim2.new(1, -490, 1, 0),
    Position = UDim2.new(1, -480, 0, 0),
    BackgroundTransparency = 1,
    Text = "Insert: hide · Tab: complete · ↑↓: history",
    TextColor3 = C.faint,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 22,
}, Footer)

-- live status updater
task.spawn(function()
    while ScreenGui.Parent do
        local n = 0
        for _ in pairs(conn) do n += 1 end
        local fps = math.round(1 / math.max(RunService.RenderStepped:Wait(), 0.001))
        if FooterStatus.Parent then
            FooterStatus.Text = string.format("loops: %d  ·  cmds: %d  ·  %d fps", n, #CommandOrder, fps)
        end
    end
end)

-- ── QUICK TOGGLE CHIPS (sidebar bottom) ──
CatList.Size = UDim2.new(1, -8, 1, -116)

New("TextLabel", {
    Size = UDim2.new(1, -14, 0, 14),
    Position = UDim2.new(0, 10, 1, -52),
    BackgroundTransparency = 1,
    Text = "QUICK TOGGLES",
    TextColor3 = C.faint,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 9,
}, Sidebar)

local chipRow = New("Frame", {
    Size = UDim2.new(1, -8, 0, 26),
    Position = UDim2.new(0, 4, 1, -34),
    BackgroundTransparency = 1,
    ZIndex = 9,
}, Sidebar)
local chipLayout = New("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, chipRow)

local chips = {
    { cmd = "fly",      label = "✈ fly",  },
    { cmd = "noclip",   label = "🧱 nc",   },
    { cmd = "esp",      label = "👁 esp",  },
    { cmd = "god",      label = "🛡 god",  },
}
local chipBtns = {}
for i, chip in ipairs(chips) do
    local b = New("TextButton", {
        Size = UDim2.new(0, 41, 0, 26),
        BackgroundColor3 = C.panel2,
        BackgroundTransparency = 0.2,
        Text = chip.label,
        TextColor3 = theme().accent,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        LayoutOrder = i,
        ZIndex = 10,
    }, chipRow)
    Round(b, 7)
    local bs = Stroke(b, theme().accent, 1, 0.55)
    bindStroke(bs)
    bindAccent(b)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 0 }):Play()
        bs.Transparency = 0.1
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 0.2 }):Play()
        bs.Transparency = 0.55
    end)
    b.MouseButton1Click:Connect(function()
        executeCommand(chip.cmd)
    end)
    table.insert(chipBtns, b)
end

-- ── BOOT ANIMATION (scale pop) ──
local bootScale = Instance.new("UIScale")
bootScale.Name = "BootScale"
bootScale.Parent = Window
bootScale.Scale = 0.92
TweenService:Create(bootScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Scale = 1,
}):Play()

-- ── LOGO PULSE ──
task.spawn(function()
    while ScreenGui.Parent do
        TweenService:Create(LogoMark, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            TextColor3 = theme().glow,
        }):Play()
        task.wait(1.1)
        TweenService:Create(LogoMark, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            TextColor3 = theme().accent,
        }):Play()
        task.wait(1.1)
    end
end)

-- ═══════════════════════════════════════════
-- BOOT
-- ═══════════════════════════════════════════
ThemeBtn.MouseButton1Click:Connect(function()
    executeCommand("cycletheme")
end)

refreshSidebar()
refreshCmdList()

local total = 0
for _, name in ipairs(CommandOrder) do
    local e = Commands[name]
    if e and e.name == name then total += 1 end
end

logOk("Nexus Admin v2.1 online · " .. total .. " commands")
log("Insert = toggle GUI · Tab = autocomplete · ↑↓ = history", "dim")
log("Try: help · fly · esp · god · goto <player> · theme", "dim")
toast("Nexus Admin loaded · " .. total .. " commands", "ok")
task.defer(function() CommandBar:CaptureFocus() end)

print("[NEXUS ADMIN] v2.1 loaded · " .. total .. " commands")

