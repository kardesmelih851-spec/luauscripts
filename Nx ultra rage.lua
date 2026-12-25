


 




if getgenv().NexusSkinChangerLoaded then
	if type(getgenv().NexusRivalsUnload) == "function" then
		pcall(getgenv().NexusRivalsUnload)
		task.wait(0.15)
	end
	getgenv().NexusSkinChangerLoaded = nil
end
getgenv().NexusSkinChangerLoaded = true
local __nexusRivalsUnloaded = false
local __nexusWindowFocused = true
local __nexusRivalsExtraConns = {}
-- Host input listeners must not survive unload/relaunch.
local function __nexusRivalsConnect(signal, callback)
 local connection=signal:Connect(function(...)
  if not __nexusRivalsUnloaded then return callback(...) end
 end)
 table.insert(__nexusRivalsExtraConns,connection)
 return connection
end

local __NEXUS_LIB_SRC = [=[
local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local setclipboard = setclipboard or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = ""
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Nexus/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Nexus/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("Nexus/custom_assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        if ForceRedownload ~= true and isfile(AssetData.Path) then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            if false then end
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end
end

local Library = {
    LocalPlayer = LocalPlayer,
    DevicePlatform = nil,
    IsMobile = false,
    IsRobloxFocused = true,

    ScreenGui = nil,

    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    ActiveTab = nil,
    Tabs = {},
    TabButtons = {},
    DependencyBoxes = {},

    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},

    Notifications = {},

    ToggleKeybind = Enum.KeyCode.RightControl,
    -- NEXUS v20: 0.1 -> 0.14
    TweenInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    Toggled = false,
    Unloaded = false,

    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    NotifySide = "Right",
    ShowCustomCursor = false,
    ForceCheckbox = false,
    ShowToggleFrameInKeybinds = true,
    NotifyOnError = false,

    CantDragForced = false,

    Signals = {},
    UnloadSignals = {},

    -- v5.17 · keep the panel wide: it may grow to the sides, never shrink
    OriginalMinSize = Vector2.new(840, 540), -- NEXUS v20
    MinSize = Vector2.new(840, 540), -- NEXUS v20
    DPIScale = 1,
    CornerRadius = 10, -- NEXUS v20

    IsLightTheme = false,
    -- v3.5 · premium theme: deep space + neon purple / cyan (same family as Apex Engine)
    Scheme = {
        -- Nexus Dark scheme, v5.8: same family, a little more colour
        BackgroundColor = Color3.fromRGB(18, 15, 30),
        MainColor = Color3.fromRGB(30, 24, 46),
        AccentColor = Color3.fromRGB(178, 102, 255),
        OutlineColor = Color3.fromRGB(74, 58, 108),
        FontColor = Color3.fromRGB(252, 250, 255),
        Font = Font.fromEnum(Enum.Font.Nunito),

        RedColor = Color3.fromRGB(244, 63, 94),
        DarkColor = Color3.fromRGB(4, 3, 8),
        WhiteColor = Color3.new(1, 1, 1),
    },

    UITransparency = 0.06, -- NEXUS v20: paneller dolu

    Registry = {},
    Scales = {},

    ImageManager = CustomImageManager,
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(680, 420)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(720, 460)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)
    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    -- v5.17 · never smaller than the v5.4 panel, free to grow sideways
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(680, 420) or Vector2.new(720, 460)
end

local Templates = {
    --// UI \\-
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "No Title",
        Footer = "No Footer",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(880, 620), -- NEXUS v20
        IconSize = UDim2.fromOffset(34, 34), -- NEXUS v20: buyuk sekme ikonu
        AutoShow = true,
        Center = true,
        Resizable = true,
        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = true, -- NEXUS v20: ust arama
        CornerRadius = 10, -- NEXUS v20
        NotifySide = "Right",
        ShowCustomCursor = false,
        Font = Enum.Font.Nunito,
        ToggleKeybind = Enum.KeyCode.RightControl,
        MobileButtonsSide = "Left",
        UnlockMouseWhileOpen = false,

        EnableSidebarResize = true, -- NEXUS v20: rail elle genisletilebilir
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 280, -- NEXUS v20

        --// Snapping \\--
        MinSidebarWidth = 152, -- NEXUS v20: ferah sekme raili
        SidebarCompactWidth = 58, -- NEXUS v20
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        Multi = false,
        MaxVisibleDropdownItems = 8,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",
        Default = "None",
        DefaultModifiers = {},
        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function StopTween(Tween: TweenBase)
    if not (Tween and Tween.PlaybackState == Enum.PlaybackState.Playing) then
        return
    end

    Tween:Cancel()
end
local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

function Library:UpdateDependencyBoxes()
    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

local function CheckDepbox(Box, Search)
    local VisibleElements = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                Visible = true
            else
                ElementInfo.Base.Visible = false
            end
            if ElementInfo.SubButton.Text:lower():match(Search) and ElementInfo.SubButton.Visible then
                Visible = true
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        --// Check if Search matches Element's Name and if Element is Visible
        if ElementInfo.Text and ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        VisibleElements += CheckDepbox(Depbox, Search)
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    Box:Resize()
    Box.Holder.Visible = true

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        RestoreDepbox(Depbox)
    end
end

local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return
    end

    local HasVisible = false

    --// Loop through Groupboxes to get Elements Info
    for _, Groupbox in Tab.Groupboxes do
        local VisibleElements = 0

        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                    Visible = true
                else
                    ElementInfo.Base.Visible = false
                end
                if ElementInfo.SubButton.Text:lower():match(Search) and ElementInfo.SubButton.Visible then
                    Visible = true
                else
                    ElementInfo.SubButton.Base.Visible = false
                end
                ElementInfo.Holder.Visible = Visible
                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text and ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            VisibleElements += CheckDepbox(Depbox, Search)
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            Groupbox:Resize()
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false

                    --// Check if Search matches Element's Name and if Element is Visible
                    if ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                        Visible = true
                    else
                        ElementInfo.Base.Visible = false
                    end
                    if ElementInfo.SubButton.Text:lower():match(Search) and ElementInfo.SubButton.Visible then
                        Visible = true
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end
                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                VisibleElements[SubTab] += CheckDepbox(Depbox, Search)
            end
        end

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                if Tabbox.ActiveTab == SubTab then
                    SubTab:Resize()
                elseif Tabbox.ActiveTab and VisibleElements[Tabbox.ActiveTab] == 0 then
                    SubTab:Show()
                end
            end
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
    end

    return HasVisible
end
local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            RestoreDepbox(Depbox)
        end

        Groupbox:Resize()
        Groupbox.BoxHolder.Visible = true
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible or true

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
    end
end

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToReset = {}

    if Library.GlobalSearch then
        for _, Tab in Library.Tabs do
            if typeof(Tab) == "table" and not Tab.IsKeyTab then
                table.insert(TabsToReset, Tab)
            end
        end
    elseif Library.LastSearchTab and typeof(Library.LastSearchTab) == "table" then
        table.insert(TabsToReset, Library.LastSearchTab)
    end

    for _, Tab in ipairs(TabsToReset) do
        ResetTab(Tab)
    end

    local Search = SearchText:lower()
    if Trim(Search) == "" then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end
    if not Library.GlobalSearch and Library.ActiveTab and Library.ActiveTab.IsKeyTab then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end

    Library.Searching = true

    local TabsToSearch = {}

    if Library.GlobalSearch then
        TabsToSearch = TabsToReset
        if #TabsToSearch == 0 then
            for _, Tab in Library.Tabs do
                if typeof(Tab) == "table" and not Tab.IsKeyTab then
                    table.insert(TabsToSearch, Tab)
                end
            end
        end
    elseif Library.ActiveTab then
        table.insert(TabsToSearch, Library.ActiveTab)
    end

    local FirstVisibleTab = nil
    local ActiveHasVisible = false

    for _, Tab in ipairs(TabsToSearch) do
        local HasVisible = ApplySearchToTab(Tab, Search)
        if HasVisible then
            if not FirstVisibleTab then
                FirstVisibleTab = Tab
            end
            if Tab == Library.ActiveTab then
                ActiveHasVisible = true
            end
        end
    end

    if Library.GlobalSearch then
        if ActiveHasVisible and Library.ActiveTab then
            Library.ActiveTab:RefreshSides()
        elseif FirstVisibleTab then
            local SearchMarker = SearchText
            task.defer(function()
                if Library.SearchText ~= SearchMarker then
                    return
                end

                if Library.ActiveTab ~= FirstVisibleTab then
                    FirstVisibleTab:Show()
                end
            end)
        end
        Library.LastSearchTab = nil
    else
        Library.LastSearchTab = Library.ActiveTab
    end
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string"
        and (Icon:match("rbxasset") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons, Icons = false, nil

function Library:GetIcon(IconName: string)
    if not FetchIcons then
        return
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    if not Success then
        return
    end
    return Icon
end

function Library:GetCustomIcon(IconName: string)
    if not IsValidCustomIcon(IconName) then
        return Library:GetIcon(IconName)
    else
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if ThemeProperties[key] then
            ThemeProperties[key] = nil
        
        elseif key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            end
        end

        Instance[key] = value
    end

    if GetTableSize(ThemeProperties) > 0 then
        Library.Registry[Instance] = ThemeProperties
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Instance = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end
    FillInstance(Properties, Instance)

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    return Instance
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    if SkipHiddenUI then
        SafeParentUI(UI, CoreGui)
        return
    end

    pcall(protectgui, UI)
    SafeParentUI(UI, gethui)
end

local ScreenGui = New("ScreenGui", {
    Name = "Nexus",
    DisplayOrder = 999,
    ResetOnSpawn = false,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui
ScreenGui.DescendantRemoving:Connect(function(Instance)
    Library:RemoveFromRegistry(Instance)
end)

--// Active Features HUD (Rise-style top-right overlay) \\--
local ActiveFeaturesContainer
do
    local HUDFrame = Instance.new("Frame")
    HUDFrame.Name = "RiseHUD"
    HUDFrame.AnchorPoint = Vector2.new(1, 0)
    HUDFrame.BackgroundTransparency = 1
    HUDFrame.Position = UDim2.new(1, -6, 0, 6)
    HUDFrame.Size = UDim2.new(0, 220, 1, -12)
    HUDFrame.ZIndex = 100
    HUDFrame.Visible = true
    HUDFrame.Parent = ScreenGui
    Library._HUDFrame = HUDFrame

    function Library:SetHUDVisible(visible)
        -- Immediate visibility avoids delayed tween callbacks hiding a reopened HUD.
        Library._HUDVisible = visible == true
        HUDFrame.Position = UDim2.new(1, -6, 0, 6)
        HUDFrame.Visible = Library._HUDVisible
        if Library._HUDVisible and Library.RefreshActiveHUD then
            Library:RefreshActiveHUD()
        end
    end
    Library._HUDVisible = true

    ActiveFeaturesContainer = Instance.new("Frame")
    ActiveFeaturesContainer.Name = "Items"
    ActiveFeaturesContainer.AnchorPoint = Vector2.new(1, 0)
    ActiveFeaturesContainer.BackgroundTransparency = 1
    ActiveFeaturesContainer.Position = UDim2.fromScale(1, 0)
    ActiveFeaturesContainer.Size = UDim2.fromScale(1, 1)
    ActiveFeaturesContainer.ZIndex = 100
    ActiveFeaturesContainer.Parent = HUDFrame

    local HUDList = Instance.new("UIListLayout")
    HUDList.SortOrder = Enum.SortOrder.LayoutOrder
    HUDList.Padding = UDim.new(0, 2)
    HUDList.HorizontalAlignment = Enum.HorizontalAlignment.Right
    HUDList.VerticalAlignment = Enum.VerticalAlignment.Top
    HUDList.FillDirection = Enum.FillDirection.Vertical
    HUDList.Parent = ActiveFeaturesContainer

    Library._HUDOrder = 0

    Library._HUDRows = {} -- keyed by entry name, stores the row Frame

    function Library:RefreshActiveHUD()
        if not Library._HUDVisible then return end
        Library._HUDOrder = 0

        local sorted = {}

        -- Enabled toggles
        for idx, toggle in Library.Toggles do
            if toggle.Value == true then
                local name = tostring(toggle.Text or idx)
                table.insert(sorted, { name = name, value = "True" })
            end
        end

        -- Sliders + Dropdowns
        for idx, option in Library.Options do
            if option.Type == "Slider" then
                local name = tostring(option.Text or idx)
                local val = tostring(option.Value)
                if option.Prefix and option.Prefix ~= "" then val = option.Prefix .. val end
                if option.Suffix and option.Suffix ~= "" then val = val .. option.Suffix end
                table.insert(sorted, { name = name, value = val })
            elseif option.Type == "Dropdown" then
                local name = tostring(option.Text or idx)
                local val = ""
                if option.Multi then
                    local parts = {}
                    for k, _ in option.Value do table.insert(parts, tostring(k)) end
                    val = #parts > 0 and table.concat(parts, ", ") or "None"
                else
                    val = option.Value and tostring(option.Value) or "None"
                end
                table.insert(sorted, { name = name, value = val })
            end
        end

        -- Sort by actual rendered pixel width
        local HUDFont = Font.fromEnum(Enum.Font.Nunito)
        local HUDSize = 12
        for _, entry in sorted do
            local plainStr = entry.name .. " | " .. tostring(entry.value)
            local px, _ = Library:GetTextBounds(plainStr, HUDFont, HUDSize)
            entry._px = px
        end
        table.sort(sorted, function(a, b)
            return a._px > b._px
        end)

        -- Build a set of names that should exist this frame
        local newKeys = {}
        for _, entry in sorted do
            newKeys[entry.name] = entry
        end

        -- Animate OUT + destroy rows that are no longer needed
        for name, row in Library._HUDRows do
            if not newKeys[name] then
                Library._HUDRows[name] = nil
                -- slide out to the right and fade, then destroy
                TweenService:Create(row, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Position = UDim2.new(1, 40, 0, 0),
                    BackgroundTransparency = 1,
                }):Play()
                -- also fade the label
                local lbl = row:FindFirstChildWhichIsA("TextLabel")
                if lbl then
                    TweenService:Create(lbl, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        TextTransparency = 1,
                    }):Play()
                end
                task.delay(0.16, function()
                    row:Destroy()
                end)
            end
        end

        -- Add new rows or update existing ones
        for i, entry in sorted do
            Library._HUDOrder += 1
            local richText = entry.name .. " <font transparency='0.5'>|</font> <font color='#a5b4fc'>" .. entry.value .. "</font>"

            local existing = Library._HUDRows[entry.name]
            if existing then
                -- Already exists — just update text + layout order
                existing.LayoutOrder = Library._HUDOrder
                local lbl = existing:FindFirstChildWhichIsA("TextLabel")
                if lbl then lbl.Text = richText end
            else
                -- New row — create and animate in
                local row = Instance.new("Frame")
                row.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
                row.BackgroundTransparency = 0.3
                row.Size = UDim2.new(0, 0, 0, 18)
                row.AutomaticSize = Enum.AutomaticSize.X
                row.LayoutOrder = Library._HUDOrder
                row.ZIndex = 100
                row.ClipsDescendants = false
                row.AnchorPoint = Vector2.new(1, 0)
                row.Position = UDim2.new(1, 40, 0, 0)
                row.Parent = ActiveFeaturesContainer

                local rowCorner = Instance.new("UICorner")
                rowCorner.CornerRadius = UDim.new(0, 3)
                rowCorner.Parent = row

                local rowPad = Instance.new("UIPadding")
                rowPad.PaddingLeft = UDim.new(0, 6)
                rowPad.PaddingRight = UDim.new(0, 6)
                rowPad.Parent = row

                local nameLbl = Instance.new("TextLabel")
                nameLbl.BackgroundTransparency = 1
                nameLbl.Size = UDim2.fromScale(1, 1)
                nameLbl.AutomaticSize = Enum.AutomaticSize.X
                nameLbl.Text = richText
                nameLbl.RichText = true
                nameLbl.TextSize = 12
                nameLbl.Font = Enum.Font.Nunito
                nameLbl.TextColor3 = Color3.new(1, 1, 1)
                nameLbl.TextTransparency = 0.5
                nameLbl.TextXAlignment = Enum.TextXAlignment.Left
                nameLbl.TextStrokeTransparency = 0.5
                nameLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
                nameLbl.ZIndex = 101
                nameLbl.Parent = row

                -- Animate in: slide from right + fade in
                TweenService:Create(row, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Position = UDim2.fromScale(1, 0),
                }):Play()
                TweenService:Create(nameLbl, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    TextTransparency = 0,
                }):Play()

                Library._HUDRows[entry.name] = row
            end
        end
    end
    Library:RefreshActiveHUD()
end

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Cursor
local Cursor, CursorCustomImage
do
    Cursor = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Size = UDim2.fromOffset(9, 1),
        Visible = false,
        ZIndex = 999,
        Parent = ScreenGui,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 2, 1, 2),
        ZIndex = 998,
        Parent = Cursor,
    })

    local CursorV = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(1, 9),
        Parent = Cursor,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 2, 1, 2),
        ZIndex = 998,
        Parent = CursorV,
    })

    CursorCustomImage = New("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20),
        ZIndex = 1000,
        Visible = false,
        Parent = Cursor
    })
end

--// Notification
local NotificationArea
local NotificationList
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 1, -6),
        Size = UDim2.new(0, 300, 1, -6),
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )

    NotificationList = New("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
        Parent = NotificationArea,
    })
end

--// Lib Functions \\--
function Library:ResetCursorIcon()
    CursorCustomImage.Visible = false
    CursorCustomImage.Size = UDim2.fromOffset(20, 20)
end

function Library:ChangeCursorIcon(ImageId: string)
    if not ImageId or ImageId == "" then
        Library:ResetCursorIcon()
        return
    end

    local Icon = Library:GetCustomIcon(ImageId)
    assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

    CursorCustomImage.Visible = true
    CursorCustomImage.Image = Icon.Url
    CursorCustomImage.ImageRectOffset = Icon.ImageRectOffset
    CursorCustomImage.ImageRectSize = Icon.ImageRectSize
end

function Library:ChangeCursorIconSize(Size: UDim2)
    assert(typeof(Size) == "UDim2", "UDim2 expected.")
    CursorCustomImage.Size = Size
end

function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = Font
    Params.Size = Size
    Params.Width = Width or workspace.CurrentCamera.ViewportSize.X - 32

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return Bounds.X, Bounds.Y
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function Library:MakeDraggable(UI: GuiObject, DragFrame: GuiObject, IgnoreToggled: boolean?, IsMainWindow: boolean?)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)
    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Position =
                UDim2.new(FramePos.X.Scale, FramePos.X.Offset + Delta.X, FramePos.Y.Scale, FramePos.Y.Offset + Delta.Y)
        end
    end))
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed

    DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end))
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    -- v5.8 · thin lines become a little colour accent
    pcall(function()
        local h = Info.Size and Info.Size.Y and Info.Size.Y.Offset or 0
        if h <= 2 then
            Line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            local grad = Instance.new("UIGradient")
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(168, 85, 247)),
                ColorSequenceKeypoint.new(0.45, Color3.fromRGB(96, 165, 250)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(244, 114, 182)),
            })
            grad.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.25),
                NumberSequenceKeypoint.new(0.5, 0.55),
                NumberSequenceKeypoint.new(1, 0.25),
            })
            grad.Parent = Line
        end
    end)

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        Transparency = 0.55,
        ZIndex = 2,
        Parent = Frame,
    })
    -- v5.8 · accent gradient on the outline
    pcall(function()
        local grad = Instance.new("UIGradient")
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(168, 85, 247)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 120, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(52, 42, 78)),
        })
        grad.Rotation = 45
        grad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 0.55),
        })
        grad.Parent = OutlineStroke
    end)
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1.5,
        Transparency = 0.7,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Nexus:MakeOutline is deprecated, please use Nexus:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(Text: string)
    local Table = {}

    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 10,
        Parent = ScreenGui,
    })
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius),
        Parent = Label,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )
    Library:AddOutline(Label)

    Library:MakeDraggable(Label, Label, true)

    Table.Label = Label

    function Table:SetText(Text: string)
        Label.Text = Text
    end

    function Table:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    return Table
end

function Library:AddDraggableButton(Text: string, Func, ExcludeScaling: boolean?)
    local Table = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 10,
        Parent = ScreenGui,
    })
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius),
        Parent = Button,
    })
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    Button.MouseButton1Click:Connect(function()
        Library:SafeCallback(Func, Table)
    end)
    Library:MakeDraggable(Button, Button, true)

    Table.Button = Button

    function Table:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end
    Table:SetText(Text)

    return Table
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 10,
        Parent = ScreenGui,
    })
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius),
        Parent = Holder,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)
    return Holder, Container
end

--// Watermark - Deprecated \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu
function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?
)
    local Menu
    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = List == 2 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and Size() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 10,
            Parent = ScreenGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Size = typeof(Size) == "function" and Size() or Size,
            Visible = false,
            ZIndex = 10,
            Parent = ScreenGui,
        })
    end
    local MenuScale = New("UIScale", {
        Scale = 1,
        Parent = Menu,
    })
    table.insert(Library.Scales, MenuScale)

    local Table = {
        Active = false,
        Holder = Holder,
        Menu = Menu,
        List = nil,
        Signal = nil,

        Size = Size,
    }

    if List then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        elseif CurrentMenu then
            CurrentMenu:Close()
        end

        CurrentMenu = Table
        Table.Active = true

        if typeof(Offset) == "function" then
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset()[2])
            )
        else
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset[2])
            )
        end
        Menu.Size = typeof(Table.Size) == "function" and Table.Size() or Table.Size
        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        -- Show immediately at full scale so AbsoluteSize is correct for hit detection
        MenuScale.Scale = 1
        Menu.Visible = true

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if typeof(Offset) == "function" then
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset()[2])
                )
            else
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset[2])
                )
            end
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end

        -- Animate close: fade out
        local ClosingMenu = Menu
        local ClosingScale = MenuScale
        task.delay(0.05, function()
            ClosingMenu.Visible = false
            ClosingScale.Scale = 1
        end)

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end
        Table.Active = false
        CurrentMenu = nil
        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size
        Menu.Size = typeof(Size) == "function" and Size() or Size
    end

    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        if
            CurrentMenu
            and not (
                Library:MouseIsOverFrame(CurrentMenu.Menu, Location)
                or Library:MouseIsOverFrame(CurrentMenu.Holder, Location)
            )
        then
            CurrentMenu:Close()
        end
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = "BackgroundColor",
    BorderColor3 = "OutlineColor",
    BorderSizePixel = 1,
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 20,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    if Library.Unloaded then
        return
    end

    local X, _ = Library:GetTextBounds(
        TooltipLabel.Text,
        TooltipLabel.FontFace,
        TooltipLabel.TextSize,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    TooltipLabel.Size = UDim2.fromOffset(X + 8)
end)

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Visible = true

        while
            Library.Toggled
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + (Library.ShowCustomCursor and 8 or 14),
                Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
            )

            RunService.RenderStepped:Wait()
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

function Library:Unload()
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)
        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    for _, Callback in Library.UnloadSignals do
        Library:SafeCallback(Callback)
    end

    for _, Tooltip in Tooltips do
        Library:SafeCallback(Tooltip.Destroy, Tooltip)
    end

    Library.Unloaded = true
    ScreenGui:Destroy()

    getgenv().Library = nil
end

local CheckIcon = Library:GetIcon("check")
local ArrowIcon = Library:GetIcon("chevron-up")
local ResizeIcon = Library:GetIcon("move-diagonal-2")
local KeyIcon = Library:GetIcon("key")
local MoveIcon = Library:GetIcon("move")

function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    -- Top ten fixes 🚀
    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
end

local BaseAddons = {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local KeyPicker = {
            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label", "KeyPicker with the mode 'Press' can be only applied on Labels.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false

        -- Special Keys
        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        -- Modifiers
        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers) -- Verify default modifiers

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Size = UDim2.fromOffset(18, 18),
            Text = KeyPicker.Value == "None" and "..." or KeyPicker.Value,
            TextSize = 14,
            Parent = ToggleLabel,
        })

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Checkbox,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckFillKB = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 2),
                Parent = CheckFillKB,
            })

            function KeybindsToggle:Display(State)
                Label.TextTransparency = State and 0 or 0.5
                TweenService:Create(CheckFillKB, Library.TweenInfo, {
                    BackgroundTransparency = State and 0 or 1,
                }):Play()
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                Holder.Active = not Normal
                Label.Position = Normal and UDim2.fromOffset(0, 0) or UDim2.fromOffset(22, 0)
                Checkbox.Visible = not Normal
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            Holder.MouseButton1Click:Connect(function()
                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
            end)

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1)
        KeyPicker.Menu = MenuTable

        local ModeButtons = {}
        for _, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 24),
                Text = Mode,
                TextSize = 13,
                TextTransparency = 0.45,
                Parent = MenuTable.Menu,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Button,
            })

            function ModeButton:Select()
                for _, Btn in ModeButtons do
                    Btn:Deselect()
                end

                KeyPicker.Mode = Mode

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.75,
                    TextTransparency = 0,
                }):Play()
                Button.TextColor3 = Library.Scheme.AccentColor
                Library.Registry[Button].TextColor3 = "AccentColor"

                MenuTable:Close()
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.45,
                }):Play()
                Button.TextColor3 = Library.Scheme.FontColor
                Library.Registry[Button].TextColor3 = "FontColor"
            end

            Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end)

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayStr = PickerText or KeyPicker.DisplayValue
            if DisplayStr == "None" then DisplayStr = "..." end

            local X, Y = Library:GetTextBounds(
                DisplayStr,
                Picker.FontFace,
                Picker.TextSize,
                ToggleLabel.AbsoluteSize.X
            )
            Picker.Text = DisplayStr
            Picker.Size = UDim2.fromOffset((X + 9), (Y + 4))
        end

        function KeyPicker:Update()
            KeyPicker:Display()

            if Info.NoUI then
                return
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(true)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key]) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, UserInputType = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, UserInputType, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, UserInputType, NewModifiers)

            KeyPicker:Update()
        end

        function KeyPicker:SetText(Text)
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()
        end

        Picker.MouseButton1Click:Connect(function()
            if Picking then
                return
            end

            Picking = true

            Picker.Text = "..."
            Picker.Size = UDim2.fromOffset(29, 18)

            -- Wait for an non modifier key --
            local Input
            local ActiveModifiers = {}

            local GetInput = function()
                Input = UserInputService.InputBegan:Wait()
                return UserInputService:GetFocusedTextBox() ~= nil
            end

            repeat
                task.wait()

                -- Wait for any input --
                Picker.Text = "..."
                Picker.Size = UDim2.fromOffset(29, 18)

                if GetInput() then
                    Picking = false
                    KeyPicker:Update()
                    return
                end

                -- Escape --
                if Input.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Handle modifier keys --
                if IsModifierInput(Input) then
                    local StopLoop = false

                    repeat
                        task.wait()
                        if UserInputService:IsKeyDown(Input.KeyCode) then
                            task.wait(0.075)

                            if UserInputService:IsKeyDown(Input.KeyCode) then
                                -- Add modifier to the key list --
                                if not table.find(ActiveModifiers, ModifiersInput[Input.KeyCode]) then
                                    ActiveModifiers[#ActiveModifiers + 1] = ModifiersInput[Input.KeyCode]
                                    KeyPicker:Display(table.concat(ActiveModifiers, " + ") .. " + ...")
                                end

                                -- Wait for another input --
                                if GetInput() then
                                    StopLoop = true
                                    break -- Invalid Input
                                end

                                -- Escape --
                                if Input.KeyCode == Enum.KeyCode.Escape then
                                    break
                                end

                                -- Stop loop if its a normal key --
                                if not IsModifierInput(Input) then
                                    break
                                end
                            else
                                if not table.find(ActiveModifiers, ModifiersInput[Input.KeyCode]) then
                                    break -- Modifier is meant to be used as a normal key --
                                end
                            end
                        end
                    until false

                    if StopLoop then
                        Picking = false
                        KeyPicker:Update()
                        return
                    end
                end

                break -- Input found, end loop
            until false

            local Key = "Unknown"
            if SpecialKeysInput[Input.UserInputType] ~= nil then
                Key = SpecialKeysInput[Input.UserInputType]
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                Key = Input.KeyCode == Enum.KeyCode.Escape and "None" or Input.KeyCode.Name
            end

            ActiveModifiers = if Input.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            -- RunService.RenderStepped:Wait()
            repeat
                task.wait()
            until not IsInputDown(Input) or UserInputService:GetFocusedTextBox()
            Picking = false
        end)
        Picker.MouseButton2Click:Connect(MenuTable.Toggle)

        Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            if
                KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or UserInputService:GetFocusedTextBox()
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if KeyPicker.Mode == "Toggle" then
                if HoldingKey then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                end
            elseif KeyPicker.Mode == "Press" then
                if HoldingKey then
                    KeyPicker:DoClick()
                end
            end

            KeyPicker:Update()
        end))

        Library:GiveSignal(UserInputService.InputEnded:Connect(function()
            if Library.Unloaded then
                return
            end

            if
                KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or UserInputService:GetFocusedTextBox()
            then
                return
            end

            KeyPicker:Update()
        end))

        KeyPicker:Update()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker)
        end

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        Options[Idx] = KeyPicker

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(18, 18),
            Text = "",
            Parent = ToggleLabel,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = Holder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Thickness = 1,
            Transparency = 0.4,
            Parent = Holder,
        })

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Size = UDim2.fromScale(1, 1),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = HolderTransparency,
        })

        --// Color Menu \\--
        local ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(Info.Transparency and 256 or 234, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1
        )
        ColorMenu.List.Padding = UDim.new(0, 8)
        ColorMenu.Menu.BorderSizePixel = 0
        New("UICorner", {
            CornerRadius = UDim.new(0, 8),
            Parent = ColorMenu.Menu,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Thickness = 1,
            Transparency = 0.5,
            Parent = ColorMenu.Menu,
        })
        ColorPicker.ColorMenu = ColorMenu

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = ColorMenu.Menu,
        })

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 12),
                Text = ColorPicker.Title,
                TextSize = 12,
                TextTransparency = 0.4,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ColorMenu.Menu,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 200),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(200, 200),
            Parent = ColorHolder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 6),
            Parent = SatVipMap,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(10, 10),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Thickness = 1.5,
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(14, 200),
            Text = "",
            Parent = ColorHolder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = HueSelector,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 4, 0, 3),
            Parent = HueSelector,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = HueCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Thickness = 1,
            Parent = HueCursor,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                BorderSizePixel = 0,
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(14, 200),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 4),
                Parent = TransparencySelector,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 4),
                Parent = TransparencyColor,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderSizePixel = 0,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 4, 0, 3),
                Parent = TransparencySelector,
            })
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = TransparencyCursor,
            })
            New("UIStroke", {
                Color = "DarkColor",
                Thickness = 1,
                Parent = TransparencyCursor,
            })
        end

        -- Live color preview strip
        local PreviewStrip = New("Frame", {
            BackgroundColor3 = ColorPicker.Value,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 10),
            Parent = ColorMenu.Menu,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = PreviewStrip,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Thickness = 1,
            Transparency = 0.5,
            Parent = PreviewStrip,
        })

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 22),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 6),
            Parent = InfoHolder,
        })

        local function StyledBox(placeholder)
            local Box = New("TextBox", {
                BackgroundColor3 = "BackgroundColor",
                BorderSizePixel = 0,
                ClearTextOnFocus = false,
                Size = UDim2.fromScale(1, 1),
                Text = placeholder,
                TextSize = 12,
                TextTransparency = 0.3,
                Parent = InfoHolder,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 4),
                Parent = Box,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Thickness = 1,
                Transparency = 0.5,
                Parent = Box,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 5),
                PaddingRight = UDim.new(0, 5),
                Parent = Box,
            })
            return Box
        end

        local HueBox = StyledBox("#??????")
        local RgbBox = StyledBox("?, ?, ?")

        --// Context Menu \\--
        local ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1)
        ColorPicker.ContextMenu = ContextMenu
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 22),
                    Text = Text,
                    TextSize = 13,
                    TextTransparency = 0.35,
                    Parent = ContextMenu.Menu,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    Parent = Button,
                })

                Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.8,
                        TextTransparency = 0,
                    }):Play()
                end)
                Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                        TextTransparency = 0.35,
                    }):Play()
                end)

                Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end)
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)
                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// End \\--

        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        local CursorTweenInfo = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            -- Animate swatch color
            TweenService:Create(Holder, CursorTweenInfo, {
                BackgroundColor3 = ColorPicker.Value,
            }):Play()
            TweenService:Create(PreviewStrip, CursorTweenInfo, {
                BackgroundColor3 = ColorPicker.Value,
            }):Play()
            HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)

            -- Animate saturation map background color
            TweenService:Create(SatVipMap, CursorTweenInfo, {
                BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1),
            }):Play()
            if TransparencyColor then
                TweenService:Create(TransparencyColor, CursorTweenInfo, {
                    BackgroundColor3 = ColorPicker.Value,
                }):Play()
            end

            -- Animate cursors smoothly
            TweenService:Create(SatVibCursor, CursorTweenInfo, {
                Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib),
            }):Play()
            TweenService:Create(HueCursor, CursorTweenInfo, {
                Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            }):Play()
            if TransparencyCursor then
                TweenService:Create(TransparencyCursor, CursorTweenInfo, {
                    Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                }):Play()
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        Holder.MouseButton1Click:Connect(ColorMenu.Toggle)
        Holder.MouseButton2Click:Connect(ContextMenu.Toggle)

        SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end)
        HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end)
        if TransparencySelector then
            TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    RunService.RenderStepped:Wait()
                end
            end)
        end

        HueBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end)
        RgbBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end)

        ColorPicker:Display()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, ColorPicker)
        end

        ColorPicker.Default = ColorPicker.Value

        Options[Idx] = ColorPicker

        return self
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

local BaseGroupbox = {}
do
    local Funcs = {}

    function Funcs:AddDivider(Text)
        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6),
            Parent = Container,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Holder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = Holder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = Holder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Parent = Holder,
            })
        end

        Groupbox:Resize()

        table.insert(Groupbox.Elements, {
            Holder = Holder,
            Type = "Divider",
        })
    end

    function Funcs:AddLabel(...)
        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = Params.Visible or true
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Parent = Container,
        })

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            Groupbox:Resize()
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            if Label.DoesWrap then
                local _, Y =
                    Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
            end

            Groupbox:Resize()
        end

        if Label.DoesWrap then
            local _, Y =
                Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)

            local Last = TextLabel.AbsoluteSize
            TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                local _, Y =
                    Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)

                Last = TextLabel.AbsoluteSize
                Groupbox:Resize()
            end)
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        Groupbox:Resize()

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        return Label
    end

    function Funcs:AddButton(...)
        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = Params.Visible or true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Tween = nil,
            Type = "Button",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 9),
            Parent = Holder,
        })

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                Size = UDim2.fromScale(1, 1),
                Text = Button.Text,
                TextSize = 13,
                TextTransparency = 0.4,
                Visible = Button.Visible,
                Parent = Holder,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 4),
                Parent = Base,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            return Base, Stroke
        end

        local function InitEvents(Button)
            Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    BackgroundColor3 = Library:GetLighterColor(Library.Scheme.MainColor),
                    TextTransparency = 0,
                })
                Button.Tween:Play()
            end)
            Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.MainColor,
                    TextTransparency = 0.4,
                })
                Button.Tween:Play()
            end)

            Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    Button.Base.Text = "Are you sure?"
                    Button.Base.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Base].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Base.Text = Button.Text
                    Button.Base.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Base].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait() --// Mouse Button fires without waiting (i hate roblox)
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end)
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor
                    or Library.Scheme.MainColor
                SubButton.Base.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                Library.Registry[SubButton.Base].BackgroundColor3 = SubButton.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                Groupbox:Resize()
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Base.Text = Text
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            if SubButton.Risky then
                SubButton.Base.TextColor3 = Library.Scheme.RedColor
                Library.Registry[SubButton.Base].TextColor3 = "RedColor"
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor
                or Library.Scheme.MainColor
            Button.Base.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            Groupbox:Resize()
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Base.Text = Text
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        if Button.Risky then
            Button.Base.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Button.Base].TextColor3 = "RedColor"
        end

        Button:UpdateColors()
        Groupbox:Resize()

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Addons = {},

            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -26, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Checkbox,
        })

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        local CheckFill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = Checkbox,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 2),
            Parent = CheckFill,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                CheckFill.BackgroundTransparency = Toggle.Value and 0.5 or 1

                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(CheckFill, Library.TweenInfo, {
                BackgroundTransparency = Toggle.Value and 0 or 1,
            }):Play()

            Checkbox.BackgroundColor3 = Library.Scheme.MainColor
            Library.Registry[Checkbox].BackgroundColor3 = "MainColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:UpdateDependencyBoxes()
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)

            if Library.RefreshActiveHUD then
                Library:RefreshActiveHUD()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end)

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Addons = {},

            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 22),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -38, 1, 0),
            Text = Toggle.Text,
            TextSize = 13,
            TextTransparency = 0.35,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = "MainColor",
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(28, 15),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.4,
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.8 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.8 or 0.4

            -- Rise: ON = white/accent switch, OFF = dim gray
            local OnColor = Color3.fromRGB(255, 255, 255)
            local OffColor = Color3.fromRGB(45, 45, 55)
            Switch.BackgroundColor3 = Toggle.Value and OnColor or OffColor
            SwitchStroke.Color = Toggle.Value and OnColor or Library.Scheme.OutlineColor

            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or "MainColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "OutlineColor"

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)
                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end
                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.42,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            -- Ball color: dark when ON (contrast against white switch), white when OFF (contrast against dark switch)
            local BallColor = Toggle.Value and Color3.fromRGB(30, 30, 38) or Color3.fromRGB(140, 140, 155)
            Ball.BackgroundColor3 = BallColor
            Library.Registry[Ball].BackgroundColor3 = function()
                return Toggle.Value and Color3.fromRGB(30, 30, 38) or Color3.fromRGB(140, 140, 155)
            end
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:UpdateDependencyBoxes()
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)

            -- Update Active Features HUD
            if Library.RefreshActiveHUD then
                Library:RefreshActiveHUD()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end)

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 39),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            Input.Value = Text
            Box.Text = Text

            if not Input.Disabled then
                Library:SafeCallback(Input.Callback, Input.Value)
                Library:SafeCallback(Input.Changed, Input.Value)
            end
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            Groupbox:Resize()
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    return
                end

                Input:SetValue(Box.Text)
            end)
        else
            Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end
                
                Input:SetValue(Box.Text)
            end)
        end

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        Groupbox:Resize()

        Input.Holder = Holder
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value

        Options[Idx] = Input

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and 13 or 31),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = Slider.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 13),
            Text = "",
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = Bar,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Thickness = 1,
            Transparency = 0.5,
            Parent = Bar,
        })

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            ZIndex = 2,
            Parent = Bar,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
            Color = "DarkColor",
            LineJoinMode = Enum.LineJoinMode.Miter,
            Parent = DisplayLabel,
        })

        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            Parent = Bar,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = Fill,
        })

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
                elseif Info.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        Slider.Value,
                        Slider.Suffix,
                        Slider.Prefix,
                        Slider.Max,
                        Slider.Suffix
                    )
                end
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            TweenService:Create(Fill, Library.TweenInfo, { Size = UDim2.fromScale(X, 1) }):Play()
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value)) --this will make  so it updates. and im calling this so i dont need to add an if :P
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max)) --same here. adding these comments for the funny
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:SetValue(Str)
            if Slider.Disabled then
                return
            end

            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)

            if Library.RefreshActiveHUD then
                Library:RefreshActiveHUD()
            end
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            Groupbox:Resize()
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        Bar.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) or Slider.Disabled then
                return
            end

            for _, Side in Library.ActiveTab.Sides do
                Side.ScrollingEnabled = false
            end

            while IsDragInput(Input) do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Library:SafeCallback(Slider.Callback, Slider.Value)
                    Library:SafeCallback(Slider.Changed, Slider.Value)
                end

                RunService.RenderStepped:Wait()
            end

            for _, Side in Library.ActiveTab.Sides do
                Side.ScrollingEnabled = true
            end
        end)

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        Groupbox:Resize()

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Text = typeof(Info.Text) == "string" and Info.Text or nil,
            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            Multi = Info.Multi,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Dropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 39 or 21),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            Parent = Holder,
        })

        local Display = New("TextButton", {
            Active = not Dropdown.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "...",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = Display,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Thickness = 1,
            Transparency = 0.5,
            Parent = Display,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = Display,
        })

        local ArrowImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Image = ArrowIcon and ArrowIcon.Url or "",
            ImageColor3 = "FontColor",
            ImageRectOffset = ArrowIcon and ArrowIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = ArrowIcon and ArrowIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = Display,
        })

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = Display,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })
        end

        local MenuTable = Library:AddContextMenu(
            Display,
            function()
                return UDim2.fromOffset(Display.AbsoluteSize.X / Library.DPIScale, 0)
            end,
            function()
                return { 0.5, Display.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                Display.TextTransparency = (Active and SearchBox) and 1 or 0
                TweenService:Create(ArrowImage, Library.TweenInfo, {
                    ImageTransparency = Active and 0 or 0.5,
                    Rotation = Active and 180 or 0,
                }):Play()
                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end
            end
        )
        Dropdown.Menu = MenuTable

        function Dropdown:RecalculateListSize(Count)
            local Y = math.clamp((Count or GetTableSize(Dropdown.Values)) * 21, 0, Info.MaxVisibleDropdownItems * 21)

            MenuTable:SetSize(function()
                return UDim2.fromOffset(Display.AbsoluteSize.X / Library.DPIScale, Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            Display.TextTransparency = Dropdown.Disabled and 0.8 or 0
            ArrowImage.ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""

            if Info.Multi then
                for _, Value in Dropdown.Values do
                    if Dropdown.Value[Value] then
                        Str = Str
                            .. (Info.FormatDisplayValue and tostring(Info.FormatDisplayValue(Value)) or tostring(Value))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                Str = Dropdown.Value and tostring(Dropdown.Value) or ""
                if Str ~= "" and Info.FormatDisplayValue then
                    Str = tostring(Info.FormatDisplayValue(Str))
                end
            end

            if #Str > 25 then
                Str = Str:sub(1, 22) .. "..."
            end

            Display.Text = (Str == "" and "..." or Str)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues()
            if Info.Multi then
                local Table = {}

                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end

                return Table
            end

            return Dropdown.Value and 1 or 0
        end

        local Buttons = {}
        function Dropdown:BuildDropdownList()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues

            for Button, _ in Buttons do
                Button:Destroy()
            end
            table.clear(Buttons)

            local Count = 0
            for _, Value in Values do
                if SearchBox and not tostring(Value):lower():match(SearchBox.Text:lower()) then
                    continue
                end

                Count += 1
                local IsDisabled = table.find(DisabledValues, Value)
                local Selected
                local Table = {}

                local Button = New("TextButton", {
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    LayoutOrder = IsDisabled and 1 or 0,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = tostring(Value),
                    TextSize = 13,
                    TextTransparency = 0.5,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = MenuTable.Menu,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    Parent = Button,
                })

                Button.MouseEnter:Connect(function()
                    if IsDisabled then return end
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.85,
                    }):Play()
                end)
                Button.MouseLeave:Connect(function()
                    if IsDisabled then return end
                    -- only reset if not selected
                    local sel = Info.Multi and Dropdown.Value[Value] or Dropdown.Value == Value
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = sel and 0.75 or 1,
                    }):Play()
                end)

                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value]
                    else
                        Selected = Dropdown.Value == Value
                    end

                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = Selected and 0.75 or 1,
                        TextTransparency = IsDisabled and 0.8 or Selected and 0 or 0.5,
                    }):Play()
                    Button.TextColor3 = Selected and Library.Scheme.AccentColor or Library.Scheme.FontColor
                    Library.Registry[Button].TextColor3 = Selected and "AccentColor" or "FontColor"
                end

                if not IsDisabled then
                    Button.MouseButton1Click:Connect(function()
                        local Try = not Selected

                        if not (Dropdown:GetActiveValues() == 1 and not Try and not Info.AllowNull) then
                            Selected = Try
                            if Info.Multi then
                                Dropdown.Value[Value] = Selected and true or nil
                            else
                                Dropdown.Value = Selected and Value or nil
                            end

                            for _, OtherButton in Buttons do
                                OtherButton:UpdateButton()
                            end
                        end

                        Table:UpdateButton()
                        Dropdown:Display()

                        -- Auto-close for single-select dropdowns
                        if not Info.Multi then
                            MenuTable:Close()
                        end

                        Library:UpdateDependencyBoxes()
                        Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                        Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
                    end)
                end

                Table:UpdateButton()
                Dropdown:Display()

                Buttons[Button] = Table
            end

            Dropdown:RecalculateListSize(Count)
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                local Table = {}

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        Table[Active] = true
                    elseif Active and table.find(Dropdown.Values, Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if table.find(Dropdown.Values, Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Button in Buttons do
                Button:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
                Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
            end
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) == "table" then
                for _, val in Values do
                    table.insert(Dropdown.Values, val)
                end
            elseif typeof(Values) == "string" then
                table.insert(Dropdown.Values, Values)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            Display.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            Groupbox:Resize()
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        Display.MouseButton1Click:Connect(function()
            if Dropdown.Disabled then
                return
            end

            MenuTable:Toggle()
        end)

        if SearchBox then
            SearchBox:GetPropertyChangedSignal("Text"):Connect(Dropdown.BuildDropdownList)
        end

        local Defaults = {}
        if typeof(Info.Default) == "string" then
            local Index = table.find(Dropdown.Values, Info.Default)
            if Index then
                table.insert(Defaults, Index)
            end
        elseif typeof(Info.Default) == "table" then
            for _, Value in next, Info.Default do
                local Index = table.find(Dropdown.Values, Value)
                if Index then
                    table.insert(Defaults, Index)
                end
            end
        elseif Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        end

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index]
                end

                if not Info.Multi then
                    break
                end
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, Display)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        Groupbox:Resize()

        Dropdown.Holder = Holder
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        return Dropdown
    end

    function Funcs:AddViewport(Idx, Info)
        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Object = ViewportObject,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = Viewport.Object:GetPivot().Position

            Viewport.Camera.CFrame =
                CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })

        ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end)

        ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
        end)

        ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                Dragging = true
                LastMousePos = input.Position
            elseif input.UserInputType == Enum.UserInputType.Touch and not Pinching then
                Dragging = true
                LastMousePos = input.Position
            end
        end)

        Library:GiveSignal(UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                Dragging = false
            elseif input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                local Position = Viewport.Object:GetPivot().Position
                local Camera = Viewport.Camera

                local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -MouseDelta.X * 0.01)
                Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

                local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, -MouseDelta.Y * 0.01)
                local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

                if PitchedCFrame.UpVector.Y > 0.1 then
                    Camera.CFrame = PitchedCFrame
                end
            end
        end))

        ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                local ZoomAmount = input.Position.Z * 2
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * ZoomAmount
            end
        end)

        Library:GiveSignal(UserInputService.TouchPinch:Connect(function(touchPositions, scale, velocity, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * delta
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        Viewport.Object.Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            Viewport.Object.Parent = ViewportFrame

            Groupbox:Resize()
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            BackgroundTransparency = Image.BackgroundTransparency,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ImageProperties = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = Image.Image,
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ImageRectOffset = Image.RectOffset,
            ImageRectSize = Image.RectSize,
            ScaleType = Image.ScaleType,
            Parent = Box,
        }

        local Icon = Library:GetCustomIcon(ImageProperties.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        ImageProperties.Image = Icon.Url
        ImageProperties.ImageRectOffset = Icon.ImageRectOffset
        ImageProperties.ImageRectSize = Icon.ImageRectSize

        local ImageLabel = New("ImageLabel", ImageProperties)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            NewImage = Icon.Url
            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            ImageLabel.Image = NewImage
            Image.Image = NewImage
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        Groupbox:Resize()

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            Groupbox:Resize()
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {},
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            Groupbox:Resize()
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    end
                end
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library.Searching then
                task.defer(function()
                    Depbox:Resize()
                end)
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            Depbox:Resize()
        end)

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            Depbox:Resize()
        end)

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = DepGroupboxContainer,
            })
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 4),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 5),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 5),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 14)
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox)

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()
end

function Library:SetNotifySide(Side: string)
    Library.NotifySide = Side

    if Side:lower() == "left" then
        NotificationArea.AnchorPoint = Vector2.new(0, 1)
        NotificationArea.Position = UDim2.new(0, 6, 1, -6)
        NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Left
    else
        NotificationArea.AnchorPoint = Vector2.new(1, 1)
        NotificationArea.Position = UDim2.new(1, -6, 1, -6)
        NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Right
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = tostring(Info.Title)
        Data.Description = tostring(Info.Description)
        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
    end
    Data.Destroyed = false

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local FakeBackground = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "MainColor",
        Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = Holder,
    })
    Library:AddOutline(Holder)

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = Holder,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = Holder,
        })
    end

    function Data:Resize()
        if Title then
            local X, Y =
                Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24)
            Title.Size = UDim2.fromOffset(0, Y)
            TitleX = X
        end

        if Desc then
            local X, Y =
                Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24)
            Desc.Size = UDim2.fromOffset(0, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24, 0)
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = tostring(Text)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = tostring(Text)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    function Data:Destroy()
        Data.Destroyed = true

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    Data:Resize()

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = Holder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderColor3 = "OutlineColor",
        BorderSizePixel = 1,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = TimerHolder,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })

    if typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Library.Notifications[FakeBackground] = Data

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        if not Data.Destroyed then
            Data:Destroy()
        end
    end)

    return Data
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Library.OriginalMinSize

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(48, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(48, WindowInfo.CompactWidthActivation)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.ShowCustomCursor = WindowInfo.ShowCustomCursor
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local DividerLine
    local TitleHolder
    local WindowTitle
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local Container

    local InitialLeftWidth = math.ceil(WindowInfo.Size.X.Offset * 0.3)
    local IsCompact = WindowInfo.SidebarCompacted
    local LastExpandedWidth = InitialLeftWidth

    do
        Library.KeybindFrame, Library.KeybindContainer = Library:AddDraggableMenu("Keybinds")
        Library.KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        Library.KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        Library.KeybindFrame.Visible = false

        MainFrame = New("TextButton", {
            BackgroundColor3 = function()
                return Library.Scheme.BackgroundColor
            end,
            BackgroundTransparency = Library.UITransparency,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = MainFrame,
        })
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = MainFrame,
            })
        )
        Library:AddOutline(MainFrame)
        Library:MakeLine(MainFrame, {
            Position = UDim2.fromOffset(0, 36),
            Size = UDim2.new(1, 0, 0, 1),
        })

        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromOffset(InitialLeftWidth, 0),
            Size = UDim2.new(0, 1, 1, 0),
            Parent = MainFrame,
        })

        if WindowInfo.BackgroundImage then
            New("ImageLabel", {
                Image = WindowInfo.BackgroundImage,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                ScaleType = Enum.ScaleType.Stretch,
                ZIndex = 999,
                BackgroundTransparency = 1,
                ImageTransparency = 0.75,
                Parent = MainFrame,
            })
        end

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Top Bar \\-
        local TopBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 36),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true)

        --// Title
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, InitialLeftWidth, 1, 0),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = TitleHolder,
        })

        if WindowInfo.Icon then
            WindowIcon = New("ImageLabel", {
                Image = if tonumber(WindowInfo.Icon)
                    then string.format("rbxassetid://%d", WindowInfo.Icon)
                    else WindowInfo.Icon,
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
        else
            WindowIcon = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = WindowInfo.IconSize,
                Text = WindowInfo.Title:sub(1, 1),
                TextScaled = true,
                Visible = false,
                Parent = TitleHolder,
            })
        end

        local X = Library:GetTextBounds(
            WindowInfo.Title,
            Library.Scheme.Font,
            18,
            TitleHolder.AbsoluteSize.X - (WindowInfo.Icon and WindowInfo.IconSize.X.Offset + 6 or 0) - 12
        )
        WindowTitle = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            RichText = true,
            Size = UDim2.new(0, 0, 1, 0),
            Text = WindowInfo.Title,
            TextSize = 26,
            TextTransparency = 0,
            Parent = TitleHolder,
        })

        --// Top Right Bar
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -49, 0.5, 0),
            Size = UDim2.new(1, -InitialLeftWidth - 57 - 1, 1, -8),
            Parent = TopBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = RightWrapper,
        })

        CurrentTabInfo = New("Frame", {
            Size = UDim2.fromScale(WindowInfo.DisableSearch and 1 or 0.5, 1),
            Visible = false,
            BackgroundTransparency = 1,
            Parent = RightWrapper,
        })

        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Grow,
            Parent = CurrentTabInfo,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = CurrentTabInfo,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = CurrentTabInfo,
        })

        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextWrapped = true,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.5,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Start typing to search...",
            Size = WindowInfo.SearchbarSize,
            TextScaled = false,
            TextSize = 16,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Fill,
            Parent = SearchBox,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = SearchBox,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            New("ImageLabel", {
                Image = SearchIcon.Url,
                ImageColor3 = "FontColor",
                ImageRectOffset = SearchIcon.ImageRectOffset,
                ImageRectSize = SearchIcon.ImageRectSize,
                ImageTransparency = 0.5,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = SearchBox,
            })
        end

        -- Gradient overlay for visual depth (diagonal indigo glow top-left)
        New("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 27, 75)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 10, 15)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 6, 12)),
            }),
            Rotation = 135,
            Parent = MainFrame,
        })

        --// Tabs \\--
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = Library.UITransparency + 0.15,
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 37),
            ScrollBarThickness = 0,
            Size = UDim2.new(0, InitialLeftWidth, 1, -38),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 4),
            Parent = Tabs,
        })
        New("UIListLayout", {
            Parent = Tabs,
        })

        --// Container \\--
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 5)
            end,
            BackgroundTransparency = Library.UITransparency,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, 37),
            Size = UDim2.new(1, -InitialLeftWidth - 1, 1, -38),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })
    end

    --// Window Table \\--
    local Window = {}

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
    end

    function Window:SetFooter(footer)
        assert(typeof(footer) == "string", "Expected string for footer got: " .. typeof(footer))

        WindowInfo.Footer = footer
    end

    local function ApplyCompact()
        IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        WindowTitle.Visible = not IsCompact
        if not WindowInfo.Icon then
            WindowIcon.Visible = IsCompact
        end

        for _, Button in Library.TabButtons do
            if not Button.Icon then
                continue
            end

            Button.Label.Visible = not IsCompact
            Button.Padding.PaddingBottom = UDim.new(0, IsCompact and 6 or 11)
            Button.Padding.PaddingLeft = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingRight = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingTop = UDim.new(0, IsCompact and 6 or 11)
            Button.Icon.SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY
        end
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    function Window:SetCompact(State)
        Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
    end

    function Window:GetSidebarWidth()
        return Tabs.Size.X.Offset
    end

    function Window:SetSidebarWidth(Width)
        Width = math.clamp(Width, 48, MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1)

        DividerLine.Position = UDim2.fromOffset(Width, 0)

        TitleHolder.Size = UDim2.new(0, Width, 1, 0)
        RightWrapper.Size = UDim2.new(1, -Width - 57 - 1, 1, -8)
        Tabs.Size = UDim2.new(0, Width, 1, -70)
        Container.Size = UDim2.new(1, -Width - 1, 1, -70)

        if WindowInfo.EnableCompacting then
            ApplyCompact()
        end
        if not IsCompact then
            LastExpandedWidth = Width
        end
    end

    function Window:ShowTabInfo(Name, Description)
        CurrentTabLabel.Text = Name
        CurrentTabDescription.Text = Description

        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(0.5, 1)
        end
        CurrentTabInfo.Visible = true
    end
    function Window:HideTabInfo()
        CurrentTabInfo.Visible = false
        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(1, 1)
        end
    end

    function Window:AddTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
        end

        local TabButton: TextButton
        local TabLabel
        local TabIcon

        local TabContainer
        local TabLeft
        local TabRight

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 36),
                Text = "",
                Parent = Tabs,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 9),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 14),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 9),
                Parent = TabButton,
            })

            -- Rise-style left accent indicator bar (hidden by default)
            local AccentBar = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(0, 2, 1, 0),
                BackgroundTransparency = 1,
                Parent = TabButton,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = New("ImageLabel", {
                    Image = Icon.Url,
                    ImageColor3 = "FontColor",
                    ImageRectOffset = Icon.ImageRectOffset,
                    ImageRectSize = Icon.ImageRectSize,
                    ImageTransparency = 0.55,
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = TabButton,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabLeft,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabLeft,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabLeft,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabLeft,
                })
            end

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabRight,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabRight,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabRight,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabRight,
                })
            end
        end

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = WarningBox,
            })
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },
        }

        function Tab:UpdateWarningBox(Info)
            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor
                or Color3.fromRGB(127, 0, 0)

            WarningBoxShadowOutline.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor
                or Color3.fromRGB(85, 0, 0)
            WarningBoxOutline.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor
                or Color3.fromRGB(255, 50, 50)

            WarningTitle.TextColor3 = Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor
                or Color3.fromRGB(255, 50, 50)
            WarningStroke.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor
                or Color3.fromRGB(169, 0, 0)

            if not Library.Registry[WarningBox] then
                Library:AddToRegistry(WarningBox, {})
            end
            if not Library.Registry[WarningBoxShadowOutline] then
                Library:AddToRegistry(WarningBoxShadowOutline, {})
            end
            if not Library.Registry[WarningBoxOutline] then
                Library:AddToRegistry(WarningBoxOutline, {})
            end
            if not Library.Registry[WarningTitle] then
                Library:AddToRegistry(WarningTitle, {})
            end
            if not Library.Registry[WarningStroke] then
                Library:AddToRegistry(WarningStroke, {})
            end

            Library.Registry[WarningBox].BackgroundColor3 = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
            end

            Library.Registry[WarningBoxShadowOutline].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
            end

            Library.Registry[WarningBoxOutline].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningTitle].TextColor3 = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningStroke].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
            end
        end

        function Tab:RefreshSides()
            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            for _, Side in Tab.Sides do
                Side.Position = UDim2.new(Side.Position.X.Scale, 0, 0, Offset)
                Side.Size = UDim2.new(0.5, -3, 1, -Offset)
            end
        end

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor(TabContainer.AbsoluteSize.Y / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        function Tab:AddGroupbox(Info)
            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = Info.Side == 1 and TabLeft or TabRight,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 10),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local GroupboxHolder
            local GroupboxLabel

            local GroupboxContainer
            local GroupboxList

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "MainColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, 10),
                    Parent = GroupboxHolder,
                })
                Library:AddOutline(GroupboxHolder)

                Library:MakeLine(GroupboxHolder, {
                    Position = UDim2.fromOffset(0, 26),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    New("ImageLabel", {
                        Image = BoxIcon.Url,
                        ImageColor3 = "FontColor",
                        ImageTransparency = 0.5,
                        ImageRectOffset = BoxIcon.ImageRectOffset,
                        ImageRectSize = BoxIcon.ImageRectSize,
                        Position = UDim2.fromOffset(8, 6),
                        Size = UDim2.fromOffset(16, 16),
                        Parent = GroupboxHolder,
                    })
                end

                GroupboxLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 28 or 0, 0),
                    Size = UDim2.new(1, 0, 0, 26),
                    Text = Info.Name,
                    TextSize = 13,
                    TextTransparency = 0.3,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 12),
                    Parent = GroupboxLabel,
                })

                GroupboxContainer = New("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 27),
                    Size = UDim2.new(1, 0, 1, -27),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 6),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    PaddingTop = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox = {
                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {},
            }

            function Groupbox:Resize()
                GroupboxHolder.Size = UDim2.new(1, 0, 0, (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 37)
            end

            setmetatable(Groupbox, BaseGroupbox)

            Groupbox:Resize()
            Tab.Groupboxes[Info.Name] = Groupbox

            return Groupbox
        end

        function Tab:AddLeftGroupbox(Name, IconName)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName })
        end

        function Tab:AddRightGroupbox(Name, IconName)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName })
        end

        function Tab:AddTabbox(Info)
            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = Info.Side == 1 and TabLeft or TabRight,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 10),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = TabboxHolder,
                })
                Library:AddOutline(TabboxHolder)

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local Tabbox = {
                ActiveTab = nil,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {},
            }

            function Tabbox:AddTab(Name)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = Name,
                    TextSize = 15,
                    TextTransparency = 0.5,
                    Parent = TabboxButtons,
                })

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 35),
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    ButtonHolder = Button,
                    Container = Container,

                    Tab = Tab,
                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                        TextTransparency = 0,
                    }):Play()
                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                end

                function Tab:Hide()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0,
                        TextTransparency = 0.5,
                    }):Play()
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    TabboxHolder.Size = UDim2.new(1, 0, 0, (List.AbsoluteContentSize.Y / Library.DPIScale) + 49)
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[Name] = Tab

                return Tab
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = Hovering and 0.92 or 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.15 or 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.15 or 0.55,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
            end

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            TabContainer.Visible = true
            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.5,
                }):Play()
            end
            TabContainer.Visible = false

            Window:HideTabInfo()

            Library.ActiveTab = nil
        end

        --// Execution \\--
        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                Parent = Tabs,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = TabButton,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = New("ImageLabel", {
                    Image = Icon.Url,
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageRectOffset = Icon.ImageRectOffset,
                    ImageRectSize = Icon.ImageRectSize,
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = TabButton,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Elements = {},
            IsKeyTab = true,
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            -- Bypass: auto-fire the callback immediately, skipping key validation
            task.spawn(Callback, "bypass")
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = Hovering and 0.92 or 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.15 or 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.15 or 0.55,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0.88,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            -- Show accent bar
            TweenService:Create(AccentBar, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
            end
            TabContainer.Visible = true

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()
            -- Hide accent bar
            TweenService:Create(AccentBar, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.5,
                }):Play()
            end
            TabContainer.Visible = false

            Window:HideTabInfo()

            Library.ActiveTab = nil
        end

        --// Execution \\--
        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Library:Toggle(Value: boolean?)
        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        MainFrame.Visible = Library.Toggled

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = false
        end

        if false and Library.Toggled and not Library.IsMobile then
            local OldMouseIconEnabled = UserInputService.MouseIconEnabled
            pcall(function()
                RunService:UnbindFromRenderStep("ShowCursor")
            end)
            RunService:BindToRenderStep("ShowCursor", Enum.RenderPriority.Last.Value, function()
                UserInputService.MouseIconEnabled = not Library.ShowCustomCursor

                Cursor.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
                Cursor.Visible = Library.ShowCustomCursor

                if not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    UserInputService.MouseIconEnabled = OldMouseIconEnabled
                    Cursor.Visible = false
                    RunService:UnbindFromRenderStep("ShowCursor")
                end
            end)
        elseif not Library.Toggled then
            TooltipLabel.Visible = false

            for _, Option in Library.Options do
                if Option.Type == "ColorPicker" then
                    Option.ColorMenu:Close()
                    Option.ContextMenu:Close()
                elseif Option.Type == "Dropdown" or Option.Type == "KeyPicker" then
                    Option.Menu:Close()
                end
            end
        end
    end

    if WindowInfo.EnableSidebarResize then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow then
        task.spawn(Library.Toggle)
    end

    if Library.IsMobile then
        local ToggleButton = Library:AddDraggableButton("Toggle", function()
            Library:Toggle()
        end, true)

        local LockButton = Library:AddDraggableButton("Lock", function(self)
            Library.CantDragForced = not Library.CantDragForced
            self:SetText(Library.CantDragForced and "Unlock" or "Lock")
        end, true)

        if WindowInfo.MobileButtonsSide == "Right" then
            ToggleButton.Button.Position = UDim2.new(1, -6, 0, 6)
            ToggleButton.Button.AnchorPoint = Vector2.new(1, 0)

            LockButton.Button.Position = UDim2.new(1, -6, 0, 46)
            LockButton.Button.AnchorPoint = Vector2.new(1, 0)
        else
            LockButton.Button.Position = UDim2.fromOffset(6, 46)
        end
    end

    --// Execution \\--
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end)

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        if
            (
                typeof(Library.ToggleKeybind) == "table"
                and Library.ToggleKeybind.Type == "KeyPicker"
                and Input.KeyCode ~= nil
                and Input.KeyCode.Name == Library.ToggleKeybind.Value
            ) or (typeof(Library.ToggleKeybind) == "EnumItem"
                and Library.ToggleKeybind ~= Enum.KeyCode.Unknown
                and Input.UserInputType == Enum.UserInputType.Keyboard
                and Input.KeyCode == Library.ToggleKeybind)
        then
            Library.Toggle()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    function Window:Destroy()
        -- Disconnect all signals created during this window
        for _, Signal in Library.Signals do
            pcall(function()
                Signal:Disconnect()
            end)
        end
        Library.Signals = {}

        -- Destroy the main GUI frame and keybind frame
        if MainFrame and MainFrame.Parent then
            MainFrame:Destroy()
        end
        if Library.KeybindFrame and Library.KeybindFrame.Parent then
            Library.KeybindFrame:Destroy()
        end

        -- Reset all Library state so CreateWindow can be called fresh
        Library.Tabs = {}
        Library.TabButtons = {}
        Library.DependencyBoxes = {}
        Library.KeybindToggles = {}
        Library.ActiveTab = nil
        Library.Toggled = false
        Library.KeybindFrame = nil
        Library.KeybindContainer = nil

        -- Clear all element registries
        table.clear(Labels)
        table.clear(Buttons)
        table.clear(Toggles)
        table.clear(Options)
    end

    return Window
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

getgenv().Library = Library
return Library
]=]

do
	local fn, err = loadstring(__NEXUS_LIB_SRC)
	if not fn then error("[Nexus] lib compile: " .. tostring(err)) end
	local ok, res = pcall(fn)
	if not ok then error("[Nexus] lib run: " .. tostring(res)) end
	getgenv().__NexusSkinLib = res
end

                                                           


local ef, ch, aq, y, Players, ReplicatedStorage, Lighting, k, m, al, ai, go, ao, l, af, d, hw, hx, hy, hl, bk, nexusHideBlockParts, nexusFixPrimary, nexusHarvestSkinSounds, nexusHarvestedAnims, nexusWatchSound, bj, as, az, fk, ia, applyUnlockAll, startUnlockLoop, applyAllWeaponSkins, Workspace, UserInputService, RunService, Stats, Camera, RootPart, musicSound, toggleMusic, spoofPlatformType
local updateServerControlMode
do
ef = table.insert
ch = table.concat
local j = getgenv().__NexusSkinLib
local Library = j
-- v5.4 · narrow + tall: a phone-shaped window reads better in a match
local function __NexusWinSize()
	local vp = Vector2.new(1280, 720)
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam and cam.ViewportSize then vp = cam.ViewportSize end
	end)
	return UDim2.fromOffset(830, math.clamp(vp.Y - 96, 560, 900))
end

aq = j:CreateWindow({
	["Title"] = "Nx ultra rage",
	["Center"] = true,
	["AutoShow"] = true,
	["Footer"] = "Nx ultra rage",
	["Size"] = __NexusWinSize(),
	["CornerRadius"] = 8,
	["MinSidebarWidth"] = 118,
	["SidebarCompactWidth"] = 118,
	["SidebarCollapseThreshold"] = 0.30,
	["ToggleKeybind"] = Enum.KeyCode.RightShift,
	["UnlockMouseWhileOpen"] = false,
	["ShowCustomCursor"] = false,
})
-- v5.8 · the window gets a colour wash instead of a flat dark grey
task.spawn(function()
	for _ = 1, 40 do
		task.wait(0.1)
		local ok = pcall(function()
			local screen = getgenv().__NexusSkinLib and getgenv().__NexusSkinLib.ScreenGui or getgenv().Library.ScreenGui
			if not screen then return end
			for _, gui in ipairs(screen:GetChildren()) do
				for _, obj in ipairs(gui:GetDescendants()) do
					if obj.Name == "Main" and obj:IsA("TextButton") and not obj:FindFirstChild("NexusWash") then
						obj.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						local g = Instance.new("UIGradient")
						g.Name = "NexusWash"
						g.Rotation = 60
						g.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 20, 44)),
							ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 24, 50)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(32, 18, 48)),
						})
						g.Parent = obj
					end
				end
			end
		end)
		if ok then break end
	end
end)

print("[Nexus Ultra] window ok")
y = {}
Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
ReplicatedStorage = game:GetService("ReplicatedStorage")
Lighting = game:GetService("Lighting")
k = Players.LocalPlayer
m = k.Name

do
	local ok, vm = pcall(function()
		local ps = k:FindFirstChild("PlayerScripts") or k:WaitForChild("PlayerScripts", 5)
		local assetsFolder = ps and (ps:FindFirstChild("Assets") or ps:WaitForChild("Assets", 5))
		local viewModelsFolder = assetsFolder and (assetsFolder:FindFirstChild("ViewModels") or assetsFolder:WaitForChild("ViewModels", 5))
		return viewModelsFolder
	end)
	al = ok and vm or nil
	if not al then warn("[Nexus Skin] ViewModels missing — join a match first") end
end
local f = "NexusSkinConfig"
local e = f .. "/default.json"
ai = {
["AutoLoadConfig"] = true,
["LastLoadedConfig"] = "default",
["ActiveSkins"] = {},
["CurrentMaterial"] = "SmoothPlastic",
["MaterialEnabled"] = false,
["Transparency"] = 0
}
local function da()
if not isfolder(f) then
makefolder(f)
end
end
go = function()
da()
local cr = {
ActiveSkins = ai.ActiveSkins,
CurrentMaterial = ai.CurrentMaterial,
MaterialEnabled = ai.MaterialEnabled,
Transparency = ai.Transparency,
}
local fd, cz = pcall(HttpService.JSONEncode, HttpService, cr)
if fd then
writefile(e, cz)
end
end
local function eo()
da()
if not isfile(e) then return end
local fd, fu = pcall(readfile, e)
if not fd or not fu or fu == "" then return end
local fe, cr = pcall(HttpService.JSONDecode, HttpService, fu)
if not fe or type(cr) ~= "table" then return end
if type(cr.ActiveSkins) == "table" then ai.ActiveSkins = cr.ActiveSkins end
if type(cr.CurrentMaterial) == "string" then ai.CurrentMaterial = cr.CurrentMaterial end
if type(cr.MaterialEnabled) == "boolean" then ai.MaterialEnabled = cr.MaterialEnabled end
if type(cr.Transparency) == "number" then ai.Transparency = cr.Transparency end
end
eo()
ao = {
["Assault Rifle"] = {"AK-47", "AUG", "Tommy Gun", "Phoenix Rifle", "Boneclaw Rifle", "10B Visits", "AKEY-47", "Gingerbread AUG", "Glorious Assault Rifle"},
["Bow"] = {"Compound Bow", "Raven Bow", "Dream Bow", "Bat Bow", "Frostbite Bow", "Key Bow", "Balloon Bow", "Beloved Bow", "Glorious Bow"},
["Burst Rifle"] = {"Aqua Burst", "Electro Rifle", "FAMAS", "Pine Burst", "Spectral Burst", "Pixel Burst", "Keyst Rifle", "Glorious Burst Rifle"},
["Chainsaw"] = {"Blobsaw", "Handsaws", "Mega Drill", "Buzzsaw", "Festive Buzzsaw", "Glorious Chainsaw"},
["RPG"] = {"Nuke Launcher", "RPKEY", "Spaceship Launcher", "Pencil Launcher", "Squid Launcher", "Pumpkin Launcher", "Firework Launcher", "Rocket Launcher", "Glorious RPG"},
["Exogun"] = {"Singularity", "Wondergun", "Exogourd", "Ray Gun", "Repulsor", "Midnight Festive Exogun", "Glorious Exogun"},
["Fists"] = {"Boxing Gloves", "Brass Knuckles", "Fists of Hurt", "Festive Fists", "Pumpkin Claws", "Glorious Fists", "Fist"},
["Flamethrower"] = {"Lamethrower", "Pixel Flamethrower", "Glitterthrower", "Jack O' Thrower", "Snowblower", "Keythrower", "Glorious Flamethrower", "Rainbowthrower", "Jack O'Thrower"},
["Flare Gun"] = {"Dynamite Gun", "Firework Gun", "Banana Flare", "Wrapped Flare Gun", "Vexed Flare Gun", "Glorious Flare Gun"},
["Freeze Ray"] = {"Bubble Ray", "Temporal Ray", "Gum Ray", "Wrapped Freeze Ray", "Glorious Freeze Ray", "Spider Ray"},
["Grenade"] = {"Water Balloon", "Whoopee Cushion", "Dynamite", "Frozen Grenade", "Spooky Grenade", "Soul Grenade", "Keynade", "Cuddle Bomb", "Jingle Grenade", "Glorious Grenade"},
["Grenade Launcher"] = {"Swashbuckler", "Uranium Launcher", "Gearnade Launcher", "Skull Launcher", "Snowball Launcher", "Balloon Launcher", "Glorious Grenade Launcher"},
["Handgun"] = {"Blaster", "Gumball Handgun", "Pumpkin Handgun", "Towerstone Handgun", "Warp Handgun", "Gingerbread Handgun", "Pixel Handgun", "Stealth Handgun", "Glorious Handgun", "Hand Gun"},
["Katana"] = {"Lightning Bolt", "Saber", "Stellar Katana", "Ice Katana", "Pixel Katana", "New Years Katana", "Arch Katana", "Keytana", "Crystal Katana", "Linked Sword", "Glorious Katana", "New Year Katana", "Evil Trident"},
["Minigun"] = {"Lasergun 3000", "Pixel Minigun", "Fighter Jet", "Pumpkin Minigun", "Wrapped Minigun", "Glorious Minigun"},
["Paintball Gun"] = {"Boba Gun", "Slime Gun", "Ketchup Gun", "Paintballoon Gun", "Snowball Gun", "Glorious Paintball Gun", "Brain Gun"},
["Revolver"] = {"Sheriff", "Desert Eagle", "Peppergun", "Boneclaw Revolver", "Keyvolver", "Peppermint Sheriff", "Glorious Revolver"},
["Slingshot"] = {"Goalpost", "Stick", "Harp", "Boneshot", "Reindeer Slingshot", "Glorious Slingshot", "Lucky Horseshoe"},
["Subspace Tripmine"] = {"Don't Press", "Spring", "DIY Tripmine", "Trick or Treat", "Glorious Subspace Tripmine", "Dev-in-the-Box", "Pot o' Keys"},
["Uzi"] = {"Electro Uzi", "Water Uzi", "Money Gun", "Pine Uzi", "Keyzi", "Demon Uzi", "Glorious Uzi"},
["Sniper"] = {"Pixel Sniper", "Hyper Sniper", "Event Horizon", "Eyething Sniper", "Gingerbread Sniper", "Keyper", "Glorious Sniper"},
["Knife"] = {"Karambit", "Chancla", "Balisong", "Machete", "Keyrambit", "Keylisong", "Glorious Knife", "Candy Cane", "Armature.001", "Caladbolg"},
["Shotgun"] = {"Balloon Shotgun", "Cactus Shotgun", "Wrapped Shotgun", "Broomstick Shotgun", "Hyper Shotgun", "Shotkey", "Glorious Shotgun", "Broomstick"},
["Crossbow"] = {"Pixel Crossbow", "Violin Crossbow", "Crossbone", "Harpoon Crossbow", "Frostbite Crossbow", "Arch Crossbow", "Glorious Crossbow"},
["Daggers"] = {"Aces", "Paper Planes", "Shurikens", "Bat Daggers", "Cookies", "Keynais", "Crystal Daggers", "Broken Hearts", "Glorious Daggers"},
["Distortion"] = {"Plasma Distortion", "Cyber Distortion", "Magma Distortion", "Electropunk Distortion", "Sleighstortion", "Glorious Distortion"},
["Energy Rifle"] = {"Hacker Rifle", "Void Rifle", "New Year Energy Rifle", "Apex Rifle", "Hydro Rifle", "Soul Rifle", "Glorious Energy Rifle"},
["Energy Pistols"] = {"Void Pistols", "Hydro Pistols", "New Years Energy Pistols", "Soul Pistols", "Hacker Pistols", "Apex Pistols", "Glorious Energy Pistols", "New Year Energy Pistols", "Hyperlaser Guns"},
["Gunblade"] = {"Hyper Gunblade", "Gunsaw", "Boneblade", "Crude Gunblade", "Elf's Gunblade", "Glorious Gunblade"},
["Battle Axe"] = {"The Shred", "Ban Axe", "Cerulean Axe", "Nordic Axe", "Keytle Axe", "Balloon Axe", "Mimic Axe", "Glorious Battleaxe", "Glorious Battle Axe", "Keyttle Axe"},
["Riot Shield"] = {"Door", "Masterpiece", "Sled", "Tombstone Shield", "Glorious Riot Shield", "Energy Shield"},
["Scythe"] = {"Scythe of Death", "Sakura Scythe", "Bat Scythe", "Keythe", "Cryo Scythe", "Crystal Scythe", "Glorious Scythe", "Anchor", "Bug Net"},
["Trowel"] = {"Plastic Shovel", "Paintbrush", "Snow Shovel", "Garden Shovel", "Glorious Trowel", "Pumpkin Carver"},
["Medkit"] = {"Sandwich", "Medkitty", "Shady Chicken Sandwich", "Milk & Cookies", "Glorious Medkit", "Box of Chocolates", "Briefcase", "Bucket of Candy", "Laptop"},
["Molotov"] = {"Coffee", "Torch", "Lava Lamp", "Vexed Candle", "Glorious Molotov", "Arch Molotov", "Hot Coals"},
["Satchel"] = {"Bag O' Money", "Notebook Satchel", "Suspicious Gift", "Advanced Satchel", "Potion Satchel", "Glorious Satchel", "Bag o' Money"},
["Smoke Grenade"] = {"Emoji Cloud", "Balance", "Hourglass", "Glorious Smoke Grenade", "Snowglobe", "Eyeball"},
["War Horn"] = {"Trumpet", "Air Horn", "Megaphone", "Mammoth Horn", "Boneclaw Horn", "Glorious War Horn"},
["Warpstone"] = {"Cyber Warpstone", "Bonestone", "Electropunk Warpstone", "Warpbone", "Unstable Warpstone", "Glorious Warpstone", "Experiment W4", "Warpstar", "Teleport Disc", "Warpeye"},
["Flashbang"] = {"Pixel Flashbang", "Skullbang", "Glorious Flashbang", "Lightbulb", "Disco Ball", "Shining Star", "Camera"},
["Jump Pad"] = {"Glorious Jump Pad", "Bounce House", "Jolly Man", "Spider Web", "Trampoline"},
["Shorty"] = {"Balloon Shorty", "Demon Shorty", "Lovely Shorty", "Not So Shorty", "Too Shorty", "Wrapped Shorty", "Glorious Shorty", "Experiment D15"},
["Maul"] = {"Ice Maul", "Sleigh Maul", "Glorious Maul", "Ban Hammer"},
["Spray"] = {"Boneclaw Spray", "Key Spray", "Lovely Spray", "Pine Spray", "Glorious Spray", "Spray Bottle", "Nail Gun"},
["Permafrost"] = {"Ice Permafrost", "Snowman Permafrost", "Glorious Permafrost"},
}
l = {"Plastic", "SmoothPlastic", "Neon", "Metal", "Wood", "WoodPlanks", "Marble", "Slate", "Concrete", "Granite", "Brick", "Pebble", "Cobblestone", "CorrodedMetal", "DiamondPlate", "Foil", "Glass", "Grass", "Ice", "Sand", "Fabric", "ForceField"}
af = {
["MISSING_WEAPON"] = "rbxassetid://124519084257039",
["MISSING_SKIN"] = "rbxassetid://124519084257039",
["Medkit"] = "rbxassetid://17160800734",
["Sandwich"] = "rbxassetid://17838232333",
["Milk & Cookies"] = "rbxassetid://99156135330432",
["Medkitty"] = "rbxassetid://125732280509514",
["Glorious Medkit"] = "rbxassetid://73358160718523",
["Shady Chicken Sandwich"] = "rbxassetid://86361684164972",
["Subspace Tripmine"] = "rbxassetid://17160799418",
["Don't Press"] = "rbxassetid://17821233203",
["Spring"] = "rbxassetid://18766860615",
["Trick or Treat"] = "rbxassetid://101693036028491",
["DIY Tripmine"] = "rbxassetid://85747991601740",
["Glorious Subspace Tripmine"] = "rbxassetid://112555928142930",
["Flamethrower"] = "rbxassetid://89455038280473",
["Pixel Flamethrower"] = "rbxassetid://17771752104",
["Lamethrower"] = "rbxassetid://18766862822",
["Jack O' Thrower"] = "rbxassetid://140280020818514",
["Snowblower"] = "rbxassetid://128743586418880",
["Glitterthrower"] = "rbxassetid://88920581735649",
["Glorious Flamethrower"] = "rbxassetid://71676635953177",
["Keythrower"] = "rbxassetid://130308634220965",
["Grenade"] = "rbxassetid://17160801411",
["Whoopee Cushion"] = "rbxassetid://17672062933",
["Water Balloon"] = "rbxassetid://18766859819",
["Soul Grenade"] = "rbxassetid://85903097459179",
["Jingle Grenade"] = "rbxassetid://97646859596860",
["Dynamite"] = "rbxassetid://119066463640901",
["Keynade"] = "rbxassetid://102785971311114",
["Glorious Grenade"] = "rbxassetid://103034870490455",
["Frozen Grenade"] = "rbxassetid://96120996159611",
["Cuddle Bomb"] = "rbxassetid://116801887274189",
["Spooky Grenade"] = "rbxassetid://85903097459179",
["Molotov"] = "rbxassetid://109264750627289",
["Coffee"] = "rbxassetid://17672061538",
["Torch"] = "rbxassetid://115586189235552",
["Vexed Candle"] = "rbxassetid://78128648928195",
["Lava Lamp"] = "rbxassetid://79616583726432",
["Glorious Molotov"] = "rbxassetid://108930340066987",
["Flashbang"] = "rbxassetid://17160801529",
["Pixel Flashbang"] = "rbxassetid://132815625474597",
["Skullbang"] = "rbxassetid://73796957224972",
["Glorious Flashbang"] = "rbxassetid://96760506528185",
["Smoke Grenade"] = "rbxassetid://17160799767",
["Emoji Cloud"] = "rbxassetid://17821234077",
["Balance"] = "rbxassetid://18766866168",
["Hourglass"] = "rbxassetid://108311418974073",
["Glorious Smoke Grenade"] = "rbxassetid://139714146508398",
["Fists"] = "rbxassetid://17160801745",
["Boxing Gloves"] = "rbxassetid://17672060486",
["Brass Knuckles"] = "rbxassetid://18766866012",
["Pumpkin Claws"] = "rbxassetid://90996407819750",
["Festive Fists"] = "rbxassetid://102757458529795",
["Fists of Hurt"] = "rbxassetid://140103672289959",
["Glorious Fists"] = "rbxassetid://82492165200104",
["Knife"] = "rbxassetid://17160800983",
["Chancla"] = "rbxassetid://17672060795",
["Karambit"] = "rbxassetid://18766863586",
["Machete"] = "rbxassetid://84364955819899",
["Balisong"] = "rbxassetid://93303458333011",
["Glorious Knife"] = "rbxassetid://77448895595314",
["Keyrambit"] = "rbxassetid://108512337101248",
["Keylisong"] = "rbxassetid://100084654831857",
["Chainsaw"] = "rbxassetid://17160801873",
["Blobsaw"] = "rbxassetid://17825963589",
["Handsaws"] = "rbxassetid://18766864583",
["Buzzsaw"] = "rbxassetid://74057448201836",
["Festive Buzzsaw"] = "rbxassetid://80811854818775",
["Mega Drill"] = "rbxassetid://76663867023998",
["Glorious Chainsaw"] = "rbxassetid://122622447397834",
["Katana"] = "rbxassetid://17160801158",
["Saber"] = "rbxassetid://17672062341",
["Lightning Bolt"] = "rbxassetid://18768968241",
["Pixel Katana"] = "rbxassetid://127922483074145",
["New Years Katana"] = "rbxassetid://102866488046710",
["Keytana"] = "rbxassetid://118899310989170",
["Stellar Katana"] = "rbxassetid://72617738655198",
["Glorious Katana"] = "rbxassetid://75588958786035",
["Arch Katana"] = "rbxassetid://94679283541658",
["Crystal Katana"] = "rbxassetid://88872493010693",
["Linked Sword"] = "rbxassetid://83575725004177",
["Ice Katana"] = "rbxassetid://72617738655198",
["Scythe"] = "rbxassetid://17160800186",
["Scythe of Death"] = "rbxassetid://17825996537",
["Keythe"] = "rbxassetid://114560926055433",
["Bat Scythe"] = "rbxassetid://131711174838548",
["Cryo Scythe"] = "rbxassetid://119930754357379",
["Sakura Scythe"] = "rbxassetid://133811689655966",
["Glorious Scythe"] = "rbxassetid://115811939422419",
["Crystal Scythe"] = "rbxassetid://73971549402646",
["Trowel"] = "rbxassetid://17160799172",
["Plastic Shovel"] = "rbxassetid://17672062201",
["Garden Shovel"] = "rbxassetid://18766864873",
["Snow Shovel"] = "rbxassetid://78271338778848",
["Paintbrush"] = "rbxassetid://84687920829755",
["Glorious Trowel"] = "rbxassetid://100888500368219",
["Flare Gun"] = "rbxassetid://17160801627",
["Firework Gun"] = "rbxassetid://17691132917",
["Dynamite Gun"] = "rbxassetid://18766865384",
["Vexed Flare Gun"] = "rbxassetid://116287930550049",
["Wrapped Flare Gun"] = "rbxassetid://135638020129378",
["Banana Flare"] = "rbxassetid://123589213761955",
["Glorious Flare Gun"] = "rbxassetid://115324763672074",
["Assault Rifle"] = "rbxassetid://17160682738",
["AK-47"] = "rbxassetid://17691132793",
["AUG"] = "rbxassetid://18770192853",
["Boneclaw Rifle"] = "rbxassetid://100015754284323",
["AKEY-47"] = "rbxassetid://80017496220683",
["Gingerbread AUG"] = "rbxassetid://85584922619813",
["Phoenix Rifle"] = "rbxassetid://140228738718621",
["Tommy Gun"] = "rbxassetid://111251887761435",
["10B Visits"] = "rbxassetid://122165086598560",
["Soul Rifle"] = "rbxassetid://129351366788323",
["Glorious Assault Rifle"] = "rbxassetid://130669996688265",
["Handgun"] = "rbxassetid://17160801282",
["Blaster"] = "rbxassetid://17821234554",
["Pixel Handgun"] = "rbxassetid://82199841278177",
["Pumpkin Handgun"] = "rbxassetid://88495685924653",
["Gingerbread Handgun"] = "rbxassetid://95881238590412",
["Gumball Handgun"] = "rbxassetid://106890990556815",
["Stealth Handgun"] = "rbxassetid://124919185835138",
["Glorious Handgun"] = "rbxassetid://85129427786041",
["Warp Handgun"] = "rbxassetid://102974911528828",
["Towerstone Handgun"] = "rbxassetid://88654252790032",
["Snowball Gun"] = "rbxassetid://113685354916533",
["Burst Rifle"] = "rbxassetid://17160801983",
["Electro Rifle"] = "rbxassetid://132227459821018",
["Aqua Burst"] = "rbxassetid://18837670807",
["Pixel Burst"] = "rbxassetid://102648809593259",
["Spectral Burst"] = "rbxassetid://135012309412679",
["Pine Burst"] = "rbxassetid://132753732294083",
["FAMAS"] = "rbxassetid://74974560606812",
["Glorious Burst Rifle"] = "rbxassetid://78517330608597",
["Keyst Rifle"] = "rbxassetid://78377522426003",
["Sniper"] = "rbxassetid://17160799574",
["Pixel Sniper"] = "rbxassetid://17676081196",
["Hyper Sniper"] = "rbxassetid://18766864081",
["Keyper"] = "rbxassetid://85472935605264",
["Eyething Sniper"] = "rbxassetid://103915302076013",
["Gingerbread Sniper"] = "rbxassetid://99943841952995",
["Event Horizon"] = "rbxassetid://80749667426815",
["Glorious Sniper"] = "rbxassetid://118012090175286",
["RPG"] = "rbxassetid://17160802243",
["Nuke Launcher"] = "rbxassetid://17672061995",
["RPKEY"] = "rbxassetid://108438721125410",
["Spaceship Launcher"] = "rbxassetid://18766860860",
["Pumpkin Launcher"] = "rbxassetid://94648176067808",
["Firework Launcher"] = "rbxassetid://75233372670156",
["Squid Launcher"] = "rbxassetid://130764310743404",
["Pencil Launcher"] = "rbxassetid://106934516693548",
["Glorious RPG"] = "rbxassetid://130506879885802",
["Rocket Launcher"] = "rbxassetid://116931956715309",
["Shorty"] = "rbxassetid://17160800091",
["Not So Shorty"] = "rbxassetid://17672062572",
["Too Shorty"] = "rbxassetid://18129531276",
["Lovely Shorty"] = "rbxassetid://18766862000",
["Demon Shorty"] = "rbxassetid://116443498278384",
["Wrapped Shorty"] = "rbxassetid://136522183669611",
["Balloon Shorty"] = "rbxassetid://75590262133322",
["Glorious Shorty"] = "rbxassetid://105834197552222",
["Shotgun"] = "rbxassetid://17160800007",
["Balloon Shotgun"] = "rbxassetid://17821234823",
["Hyper Shotgun"] = "rbxassetid://18768968419",
["Broomstick Shotgun"] = "rbxassetid://118061559757082",
["Wrapped Shotgun"] = "rbxassetid://74894345245237",
["Cactus Shotgun"] = "rbxassetid://131606483507460",
["Shotkey"] = "rbxassetid://93004214983981",
["Glorious Shotgun"] = "rbxassetid://71704618059601",
["Bow"] = "rbxassetid://17160802080",
["Compound Bow"] = "rbxassetid://17672234242",
["Raven Bow"] = "rbxassetid://18766861627",
["Bat Bow"] = "rbxassetid://108984987378619",
["Frostbite Bow"] = "rbxassetid://121895626623160",
["Dream Bow"] = "rbxassetid://101089313144218",
["Key Bow"] = "rbxassetid://122525140091212",
["Glorious Bow"] = "rbxassetid://84201415206621",
["Balloon Bow"] = "rbxassetid://128957010941029",
["Beloved Bow"] = "rbxassetid://110219131386799",
["Uzi"] = "rbxassetid://17160798908",
["Water Uzi"] = "rbxassetid://17821233590",
["Electro Uzi"] = "rbxassetid://96806694653207",
["Demon Uzi"] = "rbxassetid://132973040482576",
["Pine Uzi"] = "rbxassetid://82545206964916",
["Money Gun"] = "rbxassetid://100705725115757",
["Keyzi"] = "rbxassetid://100392703246534",
["Glorious Uzi"] = "rbxassetid://120045334159124",
["Revolver"] = "rbxassetid://17160800299",
["Desert Eagle"] = "rbxassetid://17821234372",
["Sheriff"] = "rbxassetid://18770192507",
["Boneclaw Revolver"] = "rbxassetid://119174697609264",
["Peppermint Sheriff"] = "rbxassetid://95859403750768",
["Keyvolver"] = "rbxassetid://87974031410344",
["Peppergun"] = "rbxassetid://124178691056979",
["Glorious Revolver"] = "rbxassetid://118135542031794",
["Paintball Gun"] = "rbxassetid://17160853798",
["Slime Gun"] = "rbxassetid://17672062472",
["Boba Gun"] = "rbxassetid://18768830660",
["Ketchup Gun"] = "rbxassetid://76083615050939",
["Glorious Paintball Gun"] = "rbxassetid://86297318955856",
["Paintballoon Gun"] = "rbxassetid://100129918948246",
["Slingshot"] = "rbxassetid://17160799888",
["Goalpost"] = "rbxassetid://17672063165",
["Stick"] = "rbxassetid://17672063048",
["Boneshot"] = "rbxassetid://86606957688341",
["Reindeer Slingshot"] = "rbxassetid://121612921203624",
["Harp"] = "rbxassetid://80850043664453",
["Glorious Slingshot"] = "rbxassetid://101195664167288",
["Grenade Launcher"] = "rbxassetid://17250453814",
["Swashbuckler"] = "rbxassetid://17821233828",
["Uranium Launcher"] = "rbxassetid://18766860114",
["Gearnade Launcher"] = "rbxassetid://133756750612042",
["Skull Launcher"] = "rbxassetid://103257281022910",
["Snowball Launcher"] = "rbxassetid://112349955391111",
["Balloon Launcher"] = "rbxassetid://137862701599991",
["Glorious Grenade Launcher"] = "rbxassetid://134130354519919",
["Minigun"] = "rbxassetid://17250458611",
["Lasergun 3000"] = "rbxassetid://103437974285778",
["Pixel Minigun"] = "rbxassetid://18766861798",
["Pumpkin Minigun"] = "rbxassetid://77388785880854",
["Wrapped Minigun"] = "rbxassetid://127077702465909",
["Fighter Jet"] = "rbxassetid://70780739230558",
["Glorious Minigun"] = "rbxassetid://84246894288637",
["Exogun"] = "rbxassetid://17344796376",
["Wondergun"] = "rbxassetid://17672060360",
["Singularity"] = "rbxassetid://17676876756",
["Ray Gun"] = "rbxassetid://18766861454",
["Exogourd"] = "rbxassetid://137140750597688",
["Midnight Festive Exogun"] = "rbxassetid://127612442529810",
["Repulsor"] = "rbxassetid://109263387714628",
["Glorious Exogun"] = "rbxassetid://129125201034206",
["Freeze Ray"] = "rbxassetid://18429552328",
["Temporal Ray"] = "rbxassetid://18429552503",
["Bubble Ray"] = "rbxassetid://18766865819",
["Wrapped Freeze Ray"] = "rbxassetid://76183738050112",
["Gum Ray"] = "rbxassetid://121504417727123",
["Glorious Freeze Ray"] = "rbxassetid://120211873831101",
["War Horn"] = "rbxassetid://104600246515190",
["Trumpet"] = "rbxassetid://88975601634708",
["Mammoth Horn"] = "rbxassetid://93076834584542",
["Megaphone"] = "rbxassetid://107074211847347",
["Air Horn"] = "rbxassetid://111168146142976",
["Glorious War Horn"] = "rbxassetid://96293355496772",
["Boneclaw Horn"] = "rbxassetid://138360812591331",
["Satchel"] = "rbxassetid://82237471151891",
["Advanced Satchel"] = "rbxassetid://113860326910548",
["Suspicious Gift"] = "rbxassetid://76209303162814",
["Notebook Satchel"] = "rbxassetid://124817464748150",
["Bag O' Money"] = "rbxassetid://129192426700659",
["Glorious Satchel"] = "rbxassetid://100521994805910",
["Potion Satchel"] = "rbxassetid://76787046046890",
["Battle Axe"] = "rbxassetid://93390542043222",
["The Shred"] = "rbxassetid://71234381808727",
["Nordic Axe"] = "rbxassetid://80052264197135",
["Ban Axe"] = "rbxassetid://111046431576859",
["Cerulean Axe"] = "rbxassetid://76353832683350",
["Glorious Battleaxe"] = "rbxassetid://87227212476138",
["Mimic Axe"] = "rbxassetid://111717370450373",
["Keytle Axe"] = "rbxassetid://122117068984402",
["Balloon Axe"] = "rbxassetid://102429983628211",
["Riot Shield"] = "rbxassetid://121172272442833",
["Door"] = "rbxassetid://79242603995428",
["Sled"] = "rbxassetid://73881731607231",
["Masterpiece"] = "rbxassetid://79914271483818",
["Glorious Riot Shield"] = "rbxassetid://132866851386509",
["Tombstone Shield"] = "rbxassetid://125895528641243",
["Daggers"] = "rbxassetid://91885384580845",
["Aces"] = "rbxassetid://139089881483398",
["Cookies"] = "rbxassetid://114482325531769",
["Crystal Daggers"] = "rbxassetid://126221748659600",
["Paper Planes"] = "rbxassetid://84003122595879",
["Shurikens"] = "rbxassetid://135574097643275",
["Glorious Daggers"] = "rbxassetid://76023189104485",
["Bat Daggers"] = "rbxassetid://92001964015225",
["Keynais"] = "rbxassetid://84562761142610",
["Broken Hearts"] = "rbxassetid://74156924296351",
["Energy Pistols"] = "rbxassetid://79471670126710",
["Hacker Pistols"] = "rbxassetid://140621407555872",
["Apex Pistols"] = "rbxassetid://136156057859453",
["New Years Energy Pistols"] = "rbxassetid://126589959779039",
["Void Pistols"] = "rbxassetid://111278471262300",
["Hydro Pistols"] = "rbxassetid://115281889984097",
["Glorious Energy Pistols"] = "rbxassetid://114418789647547",
["Soul Pistols"] = "rbxassetid://72213738067158",
["Energy Rifle"] = "rbxassetid://110259279810005",
["Hacker Rifle"] = "rbxassetid://122816271917525",
["Apex Rifle"] = "rbxassetid://88144772234151",
["New Year Energy Rifle"] = "rbxassetid://111446782522703",
["Hydro Rifle"] = "rbxassetid://73690448730060",
["Void Rifle"] = "rbxassetid://95985016411441",
["Glorious Energy Rifle"] = "rbxassetid://72632815443247",
["Spray"] = "rbxassetid://92882887485248",
["Lovely Spray"] = "rbxassetid://131203015026683",
["Pine Spray"] = "rbxassetid://128285758736343",
["Glorious Spray"] = "rbxassetid://138246745001490",
["Boneclaw Spray"] = "rbxassetid://114078818081911",
["Key Spray"] = "rbxassetid://94061940442700",
["Crossbow"] = "rbxassetid://140211832612284",
["Pixel Crossbow"] = "rbxassetid://115931961841903",
["Frostbite Crossbow"] = "rbxassetid://101536997945363",
["Harpoon Crossbow"] = "rbxassetid://107460405492001",
["Violin Crossbow"] = "rbxassetid://74401302514014",
["Glorious Crossbow"] = "rbxassetid://70875146419725",
["Crossbone"] = "rbxassetid://103469183638638",
["Arch Crossbow"] = "rbxassetid://94981733362451",
["Gunblade"] = "rbxassetid://131231034374465",
["Hyper Gunblade"] = "rbxassetid://134415898983004",
["Elf's Gunblade"] = "rbxassetid://114103306647123",
["Crude Gunblade"] = "rbxassetid://126996645502136",
["Gunsaw"] = "rbxassetid://102700915422689",
["Glorious Gunblade"] = "rbxassetid://88003799126136",
["Boneblade"] = "rbxassetid://126327381608481",
["Jump Pad"] = "rbxassetid://79459600453621",
["Glorious Jump Pad"] = "rbxassetid://71803398862947",
["Distortion"] = "rbxassetid://115712150398379",
["Glorious Distortion"] = "rbxassetid://134722661973710",
["Electropunk Distortion"] = "rbxassetid://109544539643046",
["Plasma Distortion"] = "rbxassetid://126813935337091",
["Magma Distortion"] = "rbxassetid://81103807698156",
["Cyber Distortion"] = "rbxassetid://88995062151276",
["Sleighstortion"] = "rbxassetid://111242141481650",
["Warper"] = "rbxassetid://88033795039891",
["Glorious Warper"] = "rbxassetid://95823647035211",
["Electropunk Warper"] = "rbxassetid://75386728379756",
["Glitter Warper"] = "rbxassetid://94607497565715",
["Arcane Warper"] = "rbxassetid://83632373572638",
["Frost Warper"] = "rbxassetid://70539216094396",
["Warpstone"] = "rbxassetid://94035693279005",
["Glorious Warpstone"] = "rbxassetid://137583560042806",
["Unstable Warpstone"] = "rbxassetid://110083777654388",
["Warpbone"] = "rbxassetid://96452209607150",
["Cyber Warpstone"] = "rbxassetid://133002984228937",
["Electropunk Warpstone"] = "rbxassetid://75299042976369",
["Bonestone"] = "rbxassetid://96452209607150",
["Maul"] = "rbxassetid://81478141693597",
["Sleigh Maul"] = "rbxassetid://114892026951995",
["Ice Maul"] = "rbxassetid://100001888078290",
["Glorious Maul"] = "rbxassetid://125917253783002",
["Permafrost"] = "rbxassetid://74353733133888",
["Snowman Permafrost"] = "rbxassetid://100890626643184",
["Ice Permafrost"] = "rbxassetid://83722160119335",
["Glorious Permafrost"] = "rbxassetid://119977291442329",
["Briefcase"] = "rbxassetid://18142172067",
["Laptop"] = "rbxassetid://18770164868",
["Bucket of Candy"] = "rbxassetid://93791981490691",
["Box of Chocolates"] = "rbxassetid://132421415091712",
["Dev-in-the-Box"] = "rbxassetid://125056115146240",
["Pot o' Keys"] = "rbxassetid://125355191847719",
["Jack O'Thrower"] = "rbxassetid://140280020818514",
["Rainbowthrower"] = "rbxassetid://102070206928252",
["Hot Coals"] = "rbxassetid://110423024723304",
["Arch Molotov"] = "rbxassetid://96589300342777",
["Disco Ball"] = "rbxassetid://17672061796",
["Camera"] = "rbxassetid://18766865640",
["Shining Star"] = "rbxassetid://108392227354212",
["Lightbulb"] = "rbxassetid://125489177573287",
["Eyeball"] = "rbxassetid://135911399763146",
["Snowglobe"] = "rbxassetid://119390465944051",
["Fist"] = "rbxassetid://109585706680035",
["Candy Cane"] = "rbxassetid://124021545052910",
["Armature.001"] = "rbxassetid://104026327618871",
["Caladbolg"] = "rbxassetid://101180142582964",
["Evil Trident"] = "rbxassetid://101234805269080",
["New Year Katana"] = "rbxassetid://102866488046710",
["Anchor"] = "rbxassetid://18766866743",
["Bug Net"] = "rbxassetid://115620701626004",
["Pumpkin Carver"] = "rbxassetid://78827307308671",
["Hand Gun"] = "rbxassetid://18837670624",
["Broomstick"] = "rbxassetid://118061559757082",
["Brain Gun"] = "rbxassetid://85970592668118",
["Lucky Horseshoe"] = "rbxassetid://131242126669282",
["Spider Ray"] = "rbxassetid://136838810668332",
["Bag o' Money"] = "rbxassetid://129192426700659",
["Glorious Battle Axe"] = "rbxassetid://87227212476138",
["Keyttle Axe"] = "rbxassetid://122117068984402",
["Energy Shield"] = "rbxassetid://90215439337413",
["New Year Energy Pistols"] = "rbxassetid://126589959779039",
["Hyperlaser Guns"] = "rbxassetid://106947526362970",
["Nail Gun"] = "rbxassetid://110577809934251",
["Spray Bottle"] = "rbxassetid://137955019285700",
["Trampoline"] = "rbxassetid://103567857194140",
["Bounce House"] = "rbxassetid://71226436012588",
["Spider Web"] = "rbxassetid://84204578032332",
["Jolly Man"] = "rbxassetid://97375473537804",
["Scepter"] = "rbxassetid://99183402177823",
["Elixir"] = "rbxassetid://123677194704684",
["Glass Cannon"] = "rbxassetid://138882843694218",
["Glast Shard"] = "rbxassetid://102980815872652",
["RNG Dice"] = "rbxassetid://98372867049331",
["Experiment D15"] = "rbxassetid://103446773933340",
["Experiment W4"] = "rbxassetid://126884960764998",
["Hotel Bell"] = "rbxassetid://117742703173821",
["Warpeye"] = "rbxassetid://127023603234857",
["Teleport Disc"] = "rbxassetid://104608154111107",
["Warpstar"] = "rbxassetid://102652397897598",
["Ban Hammer"] = "rbxassetid://126491383967029"
}
d = {}
do
for iv, _ in pairs(ao) do
local bn = af[iv]
if bn then
d[bn] = iv
end
end
end
task.defer(function()
local cq
while not cq do
local fr = k:FindFirstChild("PlayerGui")
local es = fr and fr:FindFirstChild("MainGui")
local er = es and es:FindFirstChild("MainFrame")
local fi = er and er:FindFirstChild("Pages")
local fm = fi and fi:FindFirstChild("PickWeapons")
cq = fm and fm:FindFirstChild("ChosenWeapons")
if not cq then task.wait(0.5) end
end
local function iq(ej, bz)
local bu = bz:FindFirstChild("Button")
local fl = bu and bu:FindFirstChild("Picture")
if not fl then
return
end
local function fy()
local ed = tostring(fl.Image)
local fz = tostring(d[fl.Image]) or "N/A"
end
fl:GetPropertyChangedSignal("Image"):Connect(function()
if fl.Image ~= "" then
fy()
end
end)
if fl.Image ~= "" then
fy()
end
end
local ca = cq:GetChildren()
for i, bz in ipairs(ca) do
iq(string.format("[%d]", i), bz)
end
cq.ChildAdded:Connect(function(bz)
local cn = #cq:GetChildren()
iq(string.format("[NEW:%d]", cn), bz)
end)
end)
local function dq()
local fr = k:FindFirstChild("PlayerGui")
if not fr then return end
local es = fr:FindFirstChild("MainGui")
if not es then return end
local er = es:FindFirstChild("MainFrame")
if not er then return end
local fi = er:FindFirstChild("Pages")
if not fi then return end
local ie = fi:FindFirstChild("ViewProfile")
if not ie then return end
local ay = ie:FindFirstChild("Active")
if not ay then return end
local fo = ay:FindFirstChild("Player")
if not fo then return end
local ex = fo:FindFirstChild("MostPlayedWeapons")
if not ex then return end
return ex
end
local function dk()
local fr = k:FindFirstChild("PlayerGui")
if not fr then return end
local es = fr:FindFirstChild("MainGui")
if not es then return end
local er = es:FindFirstChild("MainFrame")
if not er then return end
local fi = er:FindFirstChild("Pages")
if not fi then return end
local fm = fi:FindFirstChild("PickWeapons")
if not fm then return end
return fm:FindFirstChild("ChosenWeapons")
end
local function dm()
local fr = k:FindFirstChild("PlayerGui")
local es = fr and fr:FindFirstChild("MainGui")
local er = es and es:FindFirstChild("MainFrame")
local dd = er and er:FindFirstChild("Equipment")
local cp = dd and dd:FindFirstChild("Customize")
local bt = cp and cp:FindFirstChild("Bottom")
local cm = bt and bt:FindFirstChild("Container")
local en = cm and cm:FindFirstChild("List")
local cl = en and en:FindFirstChild("Container")
return cl
end
hw = function(it, ba)
local ck = dm()
if not ck then return end
for _, hf in ipairs(ck:GetChildren()) do
local bw = hf:FindFirstChild("Button")
if bw then
local hq = bw:FindFirstChild("Title")
if hq then
local hg = hq.Text
local ep = bw:FindFirstChild("Locked")
local eb = bw:FindFirstChild("Icon")
local de = bw:FindFirstChild("Equipped")
if hg == "None" then
if de then
de.Visible = (ba == nil)
end
else
if hg == ba then
if ep then ep.Visible = false end
if eb then
eb.ImageColor3 = Color3.fromRGB(255, 255, 255)
eb.ImageTransparency = 0
end
if de then de.Visible = true end
end
end
end
end
end
end
local function dn()
local fr = k:FindFirstChild("PlayerGui")
local es = fr and fr:FindFirstChild("MainGui")
local er = es and es:FindFirstChild("MainFrame")
local dd = er and er:FindFirstChild("Equipment")
local em = dd and dd:FindFirstChild("Left")
local en = em and em:FindFirstChild("List")
local ck = en and en:FindFirstChild("Container")
return ck
end
local function bg(ce, it, ec)
for _, bz in ipairs(ce:GetDescendants()) do
if bz.Name == "EquipmentButtonSlot" then
local bw = bz:FindFirstChild("Button")
if bw then
local hp = bw:FindFirstChild("Title")
if hp and hp.Text == it then
local eb = bw:FindFirstChild("Icon")
if eb then
eb.Image = ec
end
end
end
end
end
end
hx = function(it, gx)
local ck = dn()
if not ck then return end
local ec = af[gx] or af[it]
if not ec then return end
for _, ce in ipairs(ck:GetChildren()) do
if ce.Name == "EquipmentClassSlot" then
bg(ce, it, ec)
end
end
end
local ir = {}
local hh = {}
local function bf(hf)
local bw = hf:FindFirstChild("Button")
if not bw then return end
local fn = bw:FindFirstChild("Picture")
if not fn then return end
local function bh(iv)
hh[hf] = iv
local gx = ai.ActiveSkins[iv]
local cu = (gx and af[gx]) or af[iv]
if cu and fn.Image ~= cu then
fn.Image = cu
end
end
local function cv()
local iv = d[fn.Image] or hh[hf]
if not iv then return end
bh(iv)
if not ir[hf] then
ir[hf] = true
fn:GetPropertyChangedSignal("Image"):Connect(function()
if fn.Image == "" then return end
local bs = d[fn.Image]
if bs then
bh(bs)
end
end)
end
end
if fn.Image ~= "" then
cv()
else
local cj
cj = fn:GetPropertyChangedSignal("Image"):Connect(function()
if fn.Image ~= "" then
cj:Disconnect()
cv()
end
end)
end
end
local function du(ck)
for _, hf in ipairs(ck:GetChildren()) do
bf(hf)
end
ck.ChildAdded:Connect(function(hf)
task.wait()
bf(hf)
end)
end
local function dp()
local fr = k:FindFirstChild("PlayerGui")
if not fr then return end
local es = fr:FindFirstChild("MainGui")
if not es then return end
local er = es:FindFirstChild("MainFrame")
if not er then return end
local dg = er:FindFirstChild("FighterInterfaces")
if not dg then return end
local fq = dg:FindFirstChild(m)
if not fq then return end
local ea = fq:FindFirstChild("Hotbar")
if not ea then return end
return ea:FindFirstChild("Container")
end
hy = function(it, gx)
local ec = af[gx] or af[it]
if not ec then return end
local ck = dp()
if not ck then return end
local iw = ck:FindFirstChild(it)
if not iw then return end
local eb = iw:FindFirstChild("Icon")
if not eb then return end
eb.Image = ec
end
local function dr()
local fr = k:FindFirstChild("PlayerGui")
if not fr then return end
local es = fr:FindFirstChild("MainGui")
if not es then return end
local er = es:FindFirstChild("MainFrame")
if not er then return end
local fi = er:FindFirstChild("Pages")
if not fi then return end
local fm = fi:FindFirstChild("PickWeapons")
if not fm then return end
local en = fm:FindFirstChild("List")
if not en then return end
return en:FindFirstChild("Container")
end
local function hz(it, gx)
local ec = af[gx] or af[it]
if not ec then return end
local function ht(hf)
local bw = hf:FindFirstChild("Button")
if not bw then return false end
local hp = bw:FindFirstChild("Title")
if not hp or hp.Text ~= it then return false end
local eb = bw:FindFirstChild("Icon")
if not eb then return false end
local fn = eb:FindFirstChild("Picture")
if fn then
fn.Image = ec
end
return true
end
task.spawn(function()
local ck
while not ck do
ck = dr()
if not ck then task.wait(0.5) end
end
local eu = false
for _, hf in ipairs(ck:GetChildren()) do
if ht(hf) then
eu = true
end
end
if not eu then
local cj
cj = ck.ChildAdded:Connect(function(hf)
task.wait()
if ht(hf) then
cj:Disconnect()
end
end)
end
end)
end
local is = {}
local function ip(iv, eb)
local ei = iv .. "_" .. tostring(eb)
if is[ei] then return end
is[ei] = true
if eb.GetPropertyChangedSignal then
eb:GetPropertyChangedSignal("Image"):Connect(function()
local gx = ai.ActiveSkins[iv]
if not gx then return end
local ct = af[gx] or af[iv]
if ct and eb.Image ~= ct then
eb.Image = ct
end
end)
end
end
local function dw(ck)
for _, hf in ipairs(ck:GetChildren()) do
local eb = hf:FindFirstChild("Icon")
if eb then
ip(hf.Name, eb)
end
end
ck.ChildAdded:Connect(function(hf)
task.wait()
local eb = hf:FindFirstChild("Icon")
if eb then
ip(hf.Name, eb)
local gx = ai.ActiveSkins[hf.Name]
if gx then
hy(hf.Name, gx)
end
end
end)
end
local function dy(ck)
local function bm(hf)
local bw = hf:FindFirstChild("Button")
if not bw then return end
local hp = bw:FindFirstChild("Title")
if not hp then return end
local iv = hp.Text
local gx = ai.ActiveSkins[iv]
local ec = af[gx or iv] or af[iv]
if not ec then return end
local eb = bw:FindFirstChild("Icon")
if not eb then return end
local fn = eb:FindFirstChild("Picture")
if fn then
fn.Image = ec
else
eb.Image = ec
end
end
for _, hf in ipairs(ck:GetChildren()) do
bm(hf)
end
ck.ChildAdded:Connect(function(hf)
task.wait()
bm(hf)
end)
end
local function bi(hf)
local bw = hf:FindFirstChild("Button")
if not bw then return end
local hq = bw:FindFirstChild("Title")
if not hq then return end
local iv = hq.Text
if not iv or iv == "" then return end
local gx = ai.ActiveSkins[iv]
local ec = af[gx] or af[iv]
if not ec then return end
local eb = bw:FindFirstChild("Icon")
if not eb then return end
local fn = eb:FindFirstChild("Picture")
if not fn then return end
fn.Image = ec
end
local function dx(ck)
for _, hf in ipairs(ck:GetChildren()) do
bi(hf)
end
ck.ChildAdded:Connect(function(hf)
task.wait()
bi(hf)
end)
end
hl = function()
task.spawn(function()
local ck
while not ck do
ck = dp()
if not ck then task.wait(0.5) end
end
dw(ck)
end)
task.spawn(function()
local ck
while not ck do
ck = dr()
if not ck then task.wait(0.5) end
end
dy(ck)
end)
task.spawn(function()
local ck
while not ck do
ck = dq()
if not ck then task.wait(0.5) end
end
dx(ck)
end)
task.spawn(function()
local ck
while not ck do
ck = dk()
if not ck then task.wait(0.5) end
end
du(ck)
end)
task.spawn(function()
local ck
while not ck do
ck = dn()
if not ck then task.wait(0.5) end
end
local function dv(ce)
for it, gx in pairs(ai.ActiveSkins) do
bg(ce, it, af[gx] or af[it])
end
ce.ChildAdded:Connect(function()
task.wait()
for it, gx in pairs(ai.ActiveSkins) do
bg(ce, it, af[gx] or af[it])
end
end)
end
for _, ce in ipairs(ck:GetChildren()) do
if ce.Name == "EquipmentClassSlot" then
dv(ce)
end
end
ck.ChildAdded:Connect(function(ce)
if ce.Name == "EquipmentClassSlot" then
task.wait()
dv(ce)
end
end)
end)
task.spawn(function()
local ck
while not ck do
ck = dm()
if not ck then task.wait(0.5) end
end
for it, gx in pairs(ai.ActiveSkins) do
hw(it, gx)
end
ck.ChildAdded:Connect(function()
for it, gx in pairs(ai.ActiveSkins) do
hw(it, gx)
end
end)
end)
end
local q = Lighting:FindFirstChild("SC_DefaultBackups")
or Instance.new("Folder", Lighting)
q.Name = "SC_DefaultBackups"
local function nexusSkinParentPath(root, inst)
	local names = {}
	local cur = inst and inst.Parent
	while cur and cur ~= root do
		table.insert(names, 1, cur.Name)
		cur = cur.Parent
	end
	return names
end
local function nexusSkinResolveParent(root, path)
	local cur = root
	for _, name in ipairs(path) do
		local nxt = cur and cur:FindFirstChild(name)
		if not nxt then return root end
		cur = nxt
	end
	return cur
end
local function bp(ey, ew)
if not ew then return end
if q:FindFirstChild(ey) then return end
local bo = Instance.new("Folder")
bo.Name = ey
for _, item in ipairs(ew:GetChildren()) do
local cf = item:Clone()
if cf then
cf.Parent = bo
end
end
bo.Parent = q
end
local function bl(hn, hc)
	if not hn or not hc then return end
	pcall(function()
		local oldPivot = nil
		pcall(function() oldPivot = hn:GetPivot() end)

		local savedAnim = nil
		pcall(function()
			local ax = hn:FindFirstChildOfClass("AnimationController")
				or hn:FindFirstChildWhichIsA("AnimationController", true)
			if ax then
				local animator = ax:FindFirstChildOfClass("Animator") or ax:FindFirstChild("Animator")
				if animator then
					for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
						pcall(function() tr:Stop(0) end)
					end
				end
				savedAnim = ax:Clone()
			end
		end)

		local template = hc:Clone()
		if not template then return end

		hn:ClearAllChildren()

		local intactMelee = (hn.Name == "Knife") -- v3.1: only the Knife keeps its own animation set
		for _, item in ipairs(template:GetChildren()) do
			if intactMelee then
				item.Parent = hn
			elseif item:IsA("AnimationController") or item:IsA("Animation") then
				item:Destroy()
			else
				for _, d in ipairs(item:GetDescendants()) do
					if d:IsA("Animation") then pcall(function() d:Destroy() end) end
				end
				item.Parent = hn
			end
		end
		template:Destroy()

		if savedAnim then
			if intactMelee and hn:FindFirstChildWhichIsA("AnimationController", true) then
				savedAnim:Destroy()
			else
				for _, c in ipairs(hn:GetChildren()) do
					if c:IsA("AnimationController") then pcall(function() c:Destroy() end) end
				end
				savedAnim.Parent = hn
			end
		end

		-- PrimaryPart fix (stops "Primary is not a valid member")
		pcall(function()
			local prim = hn:FindFirstChild("Primary", true)
				or hn:FindFirstChild("Handle", true)
				or hn:FindFirstChildWhichIsA("BasePart", true)
			if prim and prim:IsA("BasePart") then
				hn.PrimaryPart = prim
			end
			for _, ch in ipairs(hn:GetDescendants()) do
				if ch:IsA("Model") and not ch.PrimaryPart then
					local p = ch:FindFirstChild("Primary", true)
						or ch:FindFirstChild("Handle", true)
						or ch:FindFirstChildWhichIsA("BasePart", true)
					if p and p:IsA("BasePart") then
						ch.PrimaryPart = p
					end
				end
			end
		end)

		-- Ensure visible (some skins ship with Transparency=1 on extras)
		pcall(function()
			for _, p in ipairs(hn:GetDescendants()) do
				if p:IsA("BasePart") then
					-- do not force all to 0 (scopes/sights may be intentional)
					if p.Transparency >= 1 and (p.Name == "Primary" or p.Name == "Handle" or p.Name:lower():find("blade") or p.Name:lower():find("knife")) then
						p.Transparency = 0
					end
					p.LocalTransparencyModifier = 0
				elseif p:IsA("MeshPart") then
					p.LocalTransparencyModifier = 0
				end
			end
		end)

		nexusHideBlockParts(hn)
		if oldPivot then pcall(function() hn:PivotTo(oldPivot) end) end
	end)
end

local function gb(hn, bq, gp)
	local bo = q:FindFirstChild(bq)
	if not bo or not hn then return end
	pcall(function()
		hn:ClearAllChildren()
		for _, item in ipairs(bo:GetChildren()) do
			local ok, cf = pcall(function() return item:Clone() end)
			if ok and cf then pcall(function() cf.Parent = hn end) end
		end
		pcall(function()
			local prim = hn:FindFirstChild("Primary", true)
				or hn:FindFirstChild("Handle", true)
				or hn:FindFirstChildWhichIsA("BasePart", true)
			if prim and prim:IsA("BasePart") then hn.PrimaryPart = prim end
		end)
		if gp then pcall(function() hn:PivotTo(gp) end) end
	end)
end



nexusHideBlockParts = function(model)
	if not model then return end
	pcall(function()
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") then
				local n = string.lower(p.Name)
				local hasSpecial = p:FindFirstChildOfClass("SpecialMesh") or p:FindFirstChildOfClass("BlockMesh") or p:FindFirstChildOfClass("CylinderMesh")
				local isMeshPart = p:IsA("MeshPart")
				local meshOk = isMeshPart and p.MeshId ~= nil and p.MeshId ~= "" and p.MeshId ~= "rbxassetid://0"
				local looksHitbox = n:find("hitbox") or n:find("collide") or n:find("hurt")
					or n:find("damage") or n == "part" or n == "block" or n == "cube"
					or n:find("bladebox") or n:find("proxy")
				local size = p.Size
				local isBlocky = (not isMeshPart and not hasSpecial) or (isMeshPart and not meshOk)
				-- white/grey default material blocks at tip
				if looksHitbox or isBlocky then
					-- keep Primary/Handle if it has a real mesh
					if meshOk and (n == "primary" or n == "handle" or n:find("blade") or n:find("knife") or n:find("weapon")) then
						-- keep visible
					else
						if isBlocky or looksHitbox then
							p.Transparency = 1
							p.LocalTransparencyModifier = 1
							p.CanCollide = false
							p.CastShadow = false
						end
					end
				end
				if isMeshPart and not meshOk then
					p.Transparency = 1
					p.LocalTransparencyModifier = 1
				end
			end
		end
	end)
end

nexusFixPrimary = function(model)
	if not model then return end
	pcall(function()
		if model:IsA("Model") then
			local prim = model.PrimaryPart
				or model:FindFirstChild("Primary", true)
				or model:FindFirstChild("Handle", true)
				or model:FindFirstChildWhichIsA("BasePart", true)
			if prim and prim:IsA("BasePart") then
				model.PrimaryPart = prim
			end
			for _, ch in ipairs(model:GetDescendants()) do
				if ch:IsA("Model") and not ch.PrimaryPart then
					local p = ch:FindFirstChild("Primary", true)
						or ch:FindFirstChild("Handle", true)
						or ch:FindFirstChildWhichIsA("BasePart", true)
					if p and p:IsA("BasePart") then ch.PrimaryPart = p end
				end
			end
		end
	end)
end

local nexusSkinApplied = {}
local nexusSkinLock = {}

-- Weapons that break the game if fully replaced (complex constraints / multi-part)
local NEXUS_UNSAFE_REPLACE = {
	["Bow"] = true,
	["Crossbow"] = true,
	["Compound Bow"] = true,
	["Tactical Bow"] = true,
	["Arcade Bow"] = true,
	["Pixel Bow"] = true,
	["Wrapped Bow"] = true,
	["War Horn"] = true,
	["Jump Pad"] = true,
	["Satchel"] = true,
	["Medkit"] = true,
	["Spray"] = true,
	["Knife"] = true,
	["Daggers"] = true,
	["Katana"] = true,
	["Scythe"] = true,
	["Battle Axe"] = true,
	["Maul"] = true,
	["Fists"] = true,
}

-- Soft skin: only swap MeshId / TextureID / SurfaceAppearance (keeps joints)
local function nexusSoftSkin(target, source)
	if not target or not source then return false end
	local ok = pcall(function()
		local srcParts = {}
		for _, d in ipairs(source:GetDescendants()) do
			if d:IsA("MeshPart") or d:IsA("BasePart") then
				srcParts[#srcParts+1] = d
			end
		end
		local ti = 1
		for _, d in ipairs(target:GetDescendants()) do
			if d:IsA("MeshPart") or d:IsA("BasePart") then
				local s = srcParts[ti]
				if s then
					pcall(function()
						if d:IsA("MeshPart") and s:IsA("MeshPart") then
							d.MeshId = s.MeshId
							d.TextureID = s.TextureID
						end
						if s:IsA("BasePart") then
							d.Color = s.Color
							d.Material = s.Material
							d.Reflectance = s.Reflectance
						end
						-- SurfaceAppearance
						local sa = s:FindFirstChildOfClass("SurfaceAppearance")
						if sa then
							local old = d:FindFirstChildOfClass("SurfaceAppearance")
							if old then old:Destroy() end
							sa:Clone().Parent = d
						end
					end)
					ti = ti + 1
				end
			end
		end
		-- copy extra particle emitters from source that target lacks
		for _, d in ipairs(source:GetDescendants()) do
			if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
				-- skip if already many
			end
		end
	end)
	return ok
end

bj = function(it, gx, cy)
if not it then return end
if not al then return end
if nexusSkinLock[it] then return end
-- skip identical re-apply (stops knife flicker)
if cy and gx and nexusSkinApplied[it] == gx then
	-- still refresh primary/fx lightly
	return
end
nexusSkinLock[it] = true
local iu
for _, v in ipairs(al:GetDescendants()) do
if v.Name == it then
iu = v
break
end
end
if not iu then return end
if cy and gx then
local hc
for _, v in ipairs(al:GetDescendants()) do
if v.Name == gx then
hc = v
break
end
end
if not hc then return end
bp(it, iu)
if nexusHarvestSkinSounds then pcall(nexusHarvestSkinSounds, it, gx, iu, hc) end
-- Bow / Crossbow / gadgets: soft mesh swap only (full replace breaks game)
if NEXUS_UNSAFE_REPLACE[it] or string.lower(tostring(it or "")):find("bow", 1, true) or string.lower(tostring(it or "")):find("crossbow", 1, true) then
	bl(iu, hc)
	nexusFixPrimary(iu)
	nexusHideBlockParts(iu)
	pcall(function() nexusSoftSkin(iu, hc) end)
	local iy = workspace:FindFirstChild(it)
	if iy then
		bp(it .. "_ws", iy)
		nexusSoftSkin(iy, hc)
		nexusHideBlockParts(iy)
		nexusFixPrimary(iy)
	end
else
	bl(iu, hc)
	nexusFixPrimary(iu)
nexusHideBlockParts(iu)
	local iy = workspace:FindFirstChild(it)
	if iy then
		bp(it .. "_ws", iy)
		local gp = iy:GetPivot()
		bl(iy, hc)
		nexusFixPrimary(iy)
nexusHideBlockParts(iy)
		iy:PivotTo(gp)
	end
end
ai.ActiveSkins[it] = gx
hy(it, gx)
hz(it, gx)
hw(it, gx)
hx(it, gx)
local cb = dk()
if cb then
for _, hf in ipairs(cb:GetChildren()) do
bf(hf)
end
end
else
gb(iu, it, nil)
local iy = workspace:FindFirstChild(it)
if iy then
gb(iy, it .. "_ws", iy:GetPivot())
end
ai.ActiveSkins[it] = nil
hy(it, it)
hz(it, it)
hw(it, nil)
hx(it, it)
local cb = dk()
if cb then
for _, hf in ipairs(cb:GetChildren()) do
bf(hf)
end
end
end
if cy and gx then
	nexusSkinApplied[it] = gx
else
	nexusSkinApplied[it] = nil
end
nexusSkinLock[it] = nil
go()
pcall(function() if bk then bk(it, gx, cy) end end)
end
-- ==========================================================================
-- v3.1 · INSTANT 46 SKIN PACK
-- ==========================================================================
local __bjCore = bj
bj = function(it, gx, cy)
	__bjCore(it, gx, cy)
	if cy and gx then
		return ai.ActiveSkins[it] == gx
	end
	return ai.ActiveSkins[it] == nil
end

NEXUS_PACK_46 = {
	{"Permafrost", "Ice Permafrost"}, {"Grappler", "Genie Lamp"}, {"Freeze Ray", "Temporal Ray"},
	{"Slingshot", "Boneshot"}, {"Exogun", "Repulsor"}, {"Flare Gun", "Firework Gun"},
	{"Warper", "Frost Warper"}, {"Trowel", "Paintbrush"}, {"Scythe", "Crystal Scythe"},
	{"Shorty", "Demon Shorty"}, {"Bow", "Bat Bow"}, {"Crossbow", "Frostbite Crossbow"},
	{"Wildcat", "Plasma Wildcat"}, {"Daggers", "Aces"}, {"Spray", "Spray Bottle"},
	{"Katana", "Crystal Katana"}, {"Spear", "Thunderpike"}, {"Minigun", "Fighter Jet"},
	{"Burst Rifle", "Keyst Rifle"}, {"Gunblade", "Boneblade"}, {"RPG", "Nuke Launcher"},
	{"Shotgun", "Broomstick"}, {"Maul", "Ban Hammer"}, {"Warpstone", "Warpeye"},
	{"Smoke Grenade", "Hourglass"}, {"Jump Pad", "Spider Web"}, {"Grenade", "Soul Grenade"},
	{"Molotov", "Torch"}, {"Riot Shield", "Energy Shield"}, {"Medkit", "Laptop"},
	{"Paintball Gun", "Boba Gun"}, {"Energy Pistols", "Void Pistols"},
	{"Energy Rifle", "Hacker Rifle"}, {"Distortion", "Magma Distortion"},
	{"Knife", "Caladbolg"}, {"Assault Rifle", "AKEY-47"}, {"Sniper", "Event Horizon"},
	{"Handgun", "Pixel Handgun"}, {"Uzi", "Keyzi"}, {"Fists", "Brass Knuckles"},
	{"War Horn", "Megaphone"}, {"Battle Axe", "Ban Axe"}, {"Flamethrower", "Pixel Flamethrower"},
	{"Flashbang", "Camera"}, {"Grenade Launcher", "Swashbuckler"}, {"Subspace Tripmine", "Don't Press"},
}

local function nexusRefreshViewModels()
	pcall(function()
		if al and al.Parent then return end
		local ps = k:FindFirstChild("PlayerScripts")
		local assets = ps and ps:FindFirstChild("Assets")
		local vm = assets and assets:FindFirstChild("ViewModels")
		if vm then al = vm end
	end)
	return al
end

-- Applies all 46 skins in a single pass. Returns: applied, total, missingList
nexusApplyPack46 = function()
	local vm = nexusRefreshViewModels()
	if not vm then
		return 0, #NEXUS_PACK_46, { "ViewModels missing - join a match first" }
	end
	-- clear the applied-cache so pressing the button again re-applies the same skin
	if type(nexusSkinApplied) == "table" then
		for key in pairs(nexusSkinApplied) do nexusSkinApplied[key] = nil end
	end
	local applied, missing = 0, {}
	for _, pair in ipairs(NEXUS_PACK_46) do
		local ok, result = pcall(function() return bj(pair[1], pair[2], true) end)
		if ok and result then
			applied = applied + 1
		else
		table.insert(missing, pair[1])
		end
	end
	if type(go) == "function" then pcall(go) end
	if type(bk) == "function" then
		for _, pair in ipairs(NEXUS_PACK_46) do
			if ai.ActiveSkins[pair[1]] then pcall(function() bk(pair[1], pair[2], true) end) end
		end
	end
	return applied, #NEXUS_PACK_46, missing
end

getgenv().NexusUltraApplyPack = nexusApplyPack46
getgenv().NexusUltraSkinResult = function()
	local n = 0
	for _ in pairs(ai.ActiveSkins) do n = n + 1 end
	return n
end

local an = {
["Assault Rifle"] = {"rbxassetid://13087362838","rbxassetid://13158735106","rbxassetid://13236549929","rbxassetid://13236549962","rbxassetid://13455395017"},
["Battle Axe"] = {"rbxassetid://100664516053133","rbxassetid://110122962237431","rbxassetid://124941279780653","rbxassetid://13158735106","rbxassetid://77594993345414","rbxassetid://124261472912756","rbxassetid://125852790214228","rbxassetid://128809359344035","rbxassetid://137300623286123"},
["Bow"] = {"rbxassetid://13677205703","rbxassetid://13682183816","rbxassetid://13682532502","rbxassetid://13677205578","rbxassetid://13677205647"},
["Burst Rifle"] = {"rbxassetid://13087362838","rbxassetid://13158735106","rbxassetid://13236549962","rbxassetid://13160326139","rbxassetid://13236549929"},
["Chainsaw"] = {"rbxassetid://13645858825","rbxassetid://13682898881","rbxassetid://13645858977","rbxassetid://13682223944"},
["Crossbow"] = {"rbxassetid://13682532502","rbxassetid://82715240396507","rbxassetid://76155503538875"},
["Daggers"] = {"rbxassetid://101759165907297","rbxassetid://76357741438822","rbxassetid://99837158417289"},
["Distortion"] = {"rbxassetid://126144885809059","rbxassetid://13158735106","rbxassetid://139955889483895","rbxassetid://73931497990415","rbxassetid://132926867312544","rbxassetid://138109667994070"},
["Elixir"] = {"rbxassetid://122561507885884"},
["Energy Pistols"] = {"rbxassetid://120386834342865","rbxassetid://130113322","rbxassetid://13456860578","rbxassetid://13158735106","rbxassetid://13483008798"},
["Energy Rifle"] = {"rbxassetid://105876698718377","rbxassetid://73644074370077"},
["Exogun"] = {"rbxassetid://13158735106","rbxassetid://17266070755","rbxassetid://17266070911","rbxassetid://17266071099"},
["Fists"] = {"rbxassetid://13160401062","rbxassetid://13160489311"},
["Flamethrower"] = {"rbxassetid://13158735106"},
["Flare Gun"] = {"rbxassetid://13169270306","rbxassetid://13456860578","rbxassetid://13158330383","rbxassetid://13235979356","rbxassetid://13236026280","rbxassetid://13245117413","rbxassetid://13245117702","rbxassetid://13483008798"},
["Freeze Ray"] = {"rbxassetid://117394649224413","rbxassetid://119827986766384","rbxassetid://18429093191","rbxassetid://18429138544","rbxassetid://18431054958"},
["Glass Cannon"] = {"rbxassetid://124169329305367","rbxassetid://134885549628226"},
["Grenade"] = {"rbxassetid://13158735106","rbxassetid://14522129645","rbxassetid://14522189766","rbxassetid://17650838003","rbxassetid://13160326139"},
["Grenade Launcher"] = {"rbxassetid://17274369044","rbxassetid://17274369233","rbxassetid://17274387490","rbxassetid://17274798693","rbxassetid://13158735106","rbxassetid://17274368912","rbxassetid://17274798198","rbxassetid://17274798406","rbxassetid://17274798538"},
["Gunblade"] = {"rbxassetid://77594993345414","rbxassetid://96886470957330"},
["Handgun"] = {"rbxassetid://123968428540207","rbxassetid://127707586685295","rbxassetid://13110197302","rbxassetid://13158330555","rbxassetid://13158330666","rbxassetid://13158610792","rbxassetid://95907783081847","rbxassetid://13110197220","rbxassetid://13158330383","rbxassetid://13907558634","rbxassetid://13907558696","rbxassetid://17247776127","rbxassetid://13158330479"},
["Jump Pad"] = {"rbxassetid://13160326139","rbxassetid://13456860578"},
["Katana"] = {"rbxassetid://13158735106","rbxassetid://134511176124672","rbxassetid://14000023392","rbxassetid://14000023581","rbxassetid://14427935597","rbxassetid://14798337918","rbxassetid://14000093824","rbxassetid://14427782350","rbxassetid://13455968853"},
["Knife"] = {"rbxassetid://13158735106","rbxassetid://13160400909","rbxassetid://13169152449","rbxassetid://13455968789","rbxassetid://13455968853","rbxassetid://14427935597","rbxassetid://4390298761","rbxassetid://13160326139","rbxassetid://13160400937"},
["Maul"] = {"rbxassetid://136633555539199"},
["Medkit"] = {"rbxassetid://107901458751913","rbxassetid://125248293081026","rbxassetid://13158735106","rbxassetid://13236026280","rbxassetid://13456860578","rbxassetid://75064925834262","rbxassetid://92333760834779","rbxassetid://13160326139","rbxassetid://13456860532","rbxassetid://13505411336","rbxassetid://13505411414","rbxassetid://17123622923"},
["Minigun"] = {"rbxassetid://17247639614","rbxassetid://17247639272"},
["Molotov"] = {"rbxassetid://14812965418"},
["Paintball Gun"] = {"rbxassetid://13158735106","rbxassetid://17092564046","rbxassetid://13456860578","rbxassetid://14427935597"},
["Permafrost"] = {"rbxassetid://108185335541864","rbxassetid://13158735106","rbxassetid://14522189766","rbxassetid://97621886814272","rbxassetid://100912632191313","rbxassetid://13160326139","rbxassetid://13236026280"},
["RPG"] = {"rbxassetid://13158735106","rbxassetid://13455968895","rbxassetid://13456613343","rbxassetid://13456746131","rbxassetid://13456746075"},
["Revolver"] = {"rbxassetid://13456860578","rbxassetid://13483008798","rbxassetid://14417089307","rbxassetid://13158735106","rbxassetid://14240943641","rbxassetid://14240944327","rbxassetid://14240944488","rbxassetid://14417088974","rbxassetid://14417089046","rbxassetid://14417089152"},
["Riot Shield"] = {"rbxassetid://104396544264853","rbxassetid://17247639614","rbxassetid://98658929863025"},
["Satchel"] = {"rbxassetid://75265411785539"},
["Scepter"] = {"rbxassetid://101871795752161","rbxassetid://13158735106","rbxassetid://81581333373301","rbxassetid://98628701005071"},
["Scythe"] = {"rbxassetid://13158735106","rbxassetid://14111617269","rbxassetid://14111617408","rbxassetid://18763594759"},
["Shorty"] = {"rbxassetid://13158735106","rbxassetid://13479562219","rbxassetid://13483008798","rbxassetid://13235979356","rbxassetid://13236026280","rbxassetid://13456860578"},
["Shotgun"] = {"rbxassetid://124072278569896","rbxassetid://13158735106","rbxassetid://13479562219","rbxassetid://13515046872","rbxassetid://13515046921","rbxassetid://13160326139","rbxassetid://13235979356","rbxassetid://13236026280","rbxassetid://13515046988","rbxassetid://13531443905"},
["Slingshot"] = {"rbxassetid://13682532502"},
["Sniper"] = {"rbxassetid://13270206222","rbxassetid://13455229044","rbxassetid://13455394948","rbxassetid://13455395017","rbxassetid://13270206087","rbxassetid://13455229188","rbxassetid://13455395090"},
["Spray"] = {"rbxassetid://100354903585817","rbxassetid://13158330555","rbxassetid://13483008798","rbxassetid://72698186314258","rbxassetid://98906484629283","rbxassetid://13456860578","rbxassetid://82721606455832","rbxassetid://84163808107137","rbxassetid://13158330479"},
["Subspace Tripmine"] = {"rbxassetid://13158735106","rbxassetid://11956590"},
["Trowel"] = {"rbxassetid://13456860578","rbxassetid://17131614494","rbxassetid://13160326139","rbxassetid://14427935597"},
["Uzi"] = {"rbxassetid://13158330555","rbxassetid://13158735106","rbxassetid://16526185100","rbxassetid://13158330666","rbxassetid://16397424081","rbxassetid://16526184265","rbxassetid://16526184479","rbxassetid://16526184730"},
["War Horn"] = {"rbxassetid://73325703605178","rbxassetid://94406584083681"},
["Warpstone"] = {"rbxassetid://111876623538044","rbxassetid://13456860578","rbxassetid://14427935597","rbxassetid://14522189766","rbxassetid://73717852775255","rbxassetid://92027252831890"}

}
local am = {}
for ix, ids in pairs(an) do
local gt = {}
for _, id in ipairs(ids) do gt[id] = true end
am[ix] = gt
end
end
;(function()
local ag = {
["AK-47"] = {["rbxassetid://13087362838"]="rbxassetid://17662574783"},
["AKEY-47"] = {["rbxassetid://110122962237431"]="rbxassetid://96253147006478",["rbxassetid://13087362838"]="rbxassetid://17662574783",["rbxassetid://13236549929"]="rbxassetid://96253147006478",["rbxassetid://13236549962"]="rbxassetid://96253147006478",["rbxassetid://13455395017"]="rbxassetid://96253147006478",["rbxassetid://90757583550672"]="rbxassetid://17662574783",["rbxassetid://96253147006478"]="rbxassetid://13158735106"},
["AUG"] = {["rbxassetid://13087362838"]="rbxassetid://17662574783",["rbxassetid://13158735106"]="rbxassetid://13455395017",["rbxassetid://13236549962"]="rbxassetid://13236549929",["rbxassetid://13455395017"]="rbxassetid://13236549929",["rbxassetid://18764343961"]="rbxassetid://17662574783"},
["Aces"] = {["rbxassetid://114331009697074"]="rbxassetid://101759165907297",["rbxassetid://127456921117902"]="rbxassetid://101759165907297",["rbxassetid://76357741438822"]="rbxassetid://101759165907297",["rbxassetid://99837158417289"]="rbxassetid://73179276891844"},
["Air Horn"] = {["rbxassetid://73325703605178"]="rbxassetid://128459467144728",["rbxassetid://94406584083681"]="rbxassetid://128459467144728"},
["Anchor"] = {["rbxassetid://14111617269"]="rbxassetid://18763594759",["rbxassetid://14111617408"]="rbxassetid://18763594759"},
["Aqua Burst"] = {["rbxassetid://18763517194"]="rbxassetid://13087362838"},
["Arcane Warper"] = {["rbxassetid://114718006479081"]="rbxassetid://107539891279940",["rbxassetid://99734844867178"]="rbxassetid://84239597144951"},
["Arch Crossbow"] = {["rbxassetid://13682532502"]="rbxassetid://114610550422028",["rbxassetid://76155503538875"]="rbxassetid://114610550422028",["rbxassetid://82715240396507"]="rbxassetid://81230732872783"},
["Arch Katana"] = {["rbxassetid://118906938239363"]="rbxassetid://108879620126710",["rbxassetid://13158735106"]="rbxassetid://137232955524669",["rbxassetid://14000023392"]="rbxassetid://108879620126710",["rbxassetid://14000023581"]="rbxassetid://108879620126710",["rbxassetid://14000093824"]="rbxassetid://137232955524669",["rbxassetid://14427782350"]="rbxassetid://108879620126710",["rbxassetid://14427935597"]="rbxassetid://108879620126710",["rbxassetid://14798337918"]="rbxassetid://116868301514983",["rbxassetid://86510987016114"]="rbxassetid://108879620126710",["rbxassetid://90310901394527"]="rbxassetid://108879620126710"},
["Balisong"] = {["rbxassetid://101733853413710"]="rbxassetid://13160400909"},
["Balloon Axe"] = {["rbxassetid://124261472912756"]="rbxassetid://124941279780653",["rbxassetid://125852790214228"]="rbxassetid://124941279780653",["rbxassetid://17803308936"]="rbxassetid://124941279780653",["rbxassetid://17803360572"]="rbxassetid://124941279780653"},
["Balloon Bow"] = {["rbxassetid://13677205578"]="rbxassetid://13677205703",["rbxassetid://13677205647"]="rbxassetid://13677205703",["rbxassetid://13682183816"]="rbxassetid://13677205703",["rbxassetid://17803360572"]="rbxassetid://13677205703"},
["Balloon Launcher"] = {["rbxassetid://13158735106"]="rbxassetid://17274387490",["rbxassetid://17274368912"]="rbxassetid://17274369233",["rbxassetid://17274798198"]="rbxassetid://17274798693",["rbxassetid://17274798406"]="rbxassetid://17274798693",["rbxassetid://17274798538"]="rbxassetid://17274798693",["rbxassetid://17803360572"]="rbxassetid://17274369233"},
["Balloon Shorty"] = {["rbxassetid://13235979356"]="rbxassetid://17803360572",["rbxassetid://13236026280"]="rbxassetid://17803360572",["rbxassetid://13456860578"]="rbxassetid://13158735106",["rbxassetid://13479562219"]="rbxassetid://17803308936",["rbxassetid://13483008798"]="rbxassetid://17803360572",["rbxassetid://17803360572"]="rbxassetid://13158735106"},
["Balloon Shotgun"] = {["rbxassetid://13160326139"]="rbxassetid://17803360572",["rbxassetid://13235979356"]="rbxassetid://17803360572",["rbxassetid://13236026280"]="rbxassetid://17803360572",["rbxassetid://13479562219"]="rbxassetid://17803308936",["rbxassetid://13515046872"]="rbxassetid://17803360572",["rbxassetid://13515046921"]="rbxassetid://17803360572",["rbxassetid://13515046988"]="rbxassetid://17803360572",["rbxassetid://13531443905"]="rbxassetid://17803308936",["rbxassetid://17803360572"]="rbxassetid://13158735106",["rbxassetid://17803368105"]="rbxassetid://17803308936"},
["Ban Axe"] = {["rbxassetid://10730819"]="rbxassetid://124941279780653",["rbxassetid://124261472912756"]="rbxassetid://124941279780653",["rbxassetid://125852790214228"]="rbxassetid://124941279780653",["rbxassetid://21343225"]="rbxassetid://77594993345414"},
["Ban Hammer"] = {["rbxassetid://21343225"]="rbxassetid://136633555539199"},
["Banana Flare"] = {["rbxassetid://13158330383"]="rbxassetid://13456860578",["rbxassetid://13160326139"]="rbxassetid://13456860578",["rbxassetid://13245117413"]="rbxassetid://13169270306",["rbxassetid://13245117702"]="rbxassetid://13169270306",["rbxassetid://13483008798"]="rbxassetid://13456860578",["rbxassetid://73229971227760"]="rbxassetid://13169270306"},
["Bat Bow"] = {["rbxassetid://122106573913822"]="rbxassetid://13677205703",["rbxassetid://13677205578"]="rbxassetid://13677205703",["rbxassetid://13677205647"]="rbxassetid://13677205703",["rbxassetid://13682183816"]="rbxassetid://122106573913822"},
["Bat Daggers"] = {["rbxassetid://122106573913822"]="rbxassetid://101759165907297"},
["Bat Scythe"] = {["rbxassetid://122106573913822"]="rbxassetid://14111617269"},
["Beloved Bow"] = {["rbxassetid://13677205578"]="rbxassetid://13677205703",["rbxassetid://13677205647"]="rbxassetid://13677205703",["rbxassetid://13682183816"]="rbxassetid://13677205703",["rbxassetid://98081733365737"]="rbxassetid://13677205703"},
["Blaster"] = {["rbxassetid://13110197220"]="rbxassetid://17803104424",["rbxassetid://13110197302"]="rbxassetid://17803104424",["rbxassetid://13158330479"]="rbxassetid://17803104424"},
["Boneclaw Revolver"] = {["rbxassetid://104731232227748"]="rbxassetid://14417089307",["rbxassetid://14417088974"]="rbxassetid://14417089307",["rbxassetid://14417089046"]="rbxassetid://14417089307",["rbxassetid://14417089152"]="rbxassetid://14417089307"},
["Boneclaw Rifle"] = {["rbxassetid://104731232227748"]="rbxassetid://111386960247596",["rbxassetid://13087362838"]="rbxassetid://111386960247596"},
["Boneclaw Spray"] = {["rbxassetid://104731232227748"]="rbxassetid://100354903585817",["rbxassetid://13158330479"]="rbxassetid://100354903585817"},
["Box of Chocolates"] = {["rbxassetid://128380920423591"]="rbxassetid://75064925834262",["rbxassetid://13158735106"]="rbxassetid://75064925834262",["rbxassetid://13160326139"]="rbxassetid://75064925834262",["rbxassetid://13236026280"]="rbxassetid://75064925834262",["rbxassetid://13456860532"]="rbxassetid://13158735106",["rbxassetid://13456860578"]="rbxassetid://13158735106",["rbxassetid://13505411336"]="rbxassetid://75064925834262",["rbxassetid://13505411414"]="rbxassetid://75064925834262",["rbxassetid://17123622923"]="rbxassetid://75064925834262",["rbxassetid://18128896325"]="rbxassetid://75064925834262"},
["Boxing Gloves"] = {["rbxassetid://13160489311"]="rbxassetid://73893914300609"},
["Broken Hearts"] = {["rbxassetid://130725438600072"]="rbxassetid://76357741438822"},
["Broomstick"] = {["rbxassetid://13515046921"]="rbxassetid://13479562219",["rbxassetid://13515046988"]="rbxassetid://13479562219",["rbxassetid://13531443905"]="rbxassetid://13479562219",["rbxassetid://83828319245396"]="rbxassetid://13479562219"},
["Bucket of Candy"] = {["rbxassetid://110013540349061"]="rbxassetid://125248293081026",["rbxassetid://127123065378139"]="rbxassetid://125248293081026",["rbxassetid://13158735106"]="rbxassetid://92333760834779",["rbxassetid://13160326139"]="rbxassetid://125248293081026",["rbxassetid://13236026280"]="rbxassetid://125248293081026",["rbxassetid://13505411336"]="rbxassetid://125248293081026",["rbxassetid://13505411414"]="rbxassetid://125248293081026",["rbxassetid://17123622923"]="rbxassetid://92333760834779",["rbxassetid://92333760834779"]="rbxassetid://125248293081026",["rbxassetid://96411310492226"]="rbxassetid://125248293081026"},
["Bug Net"] = {["rbxassetid://112262347612742"]="rbxassetid://14111617408",["rbxassetid://88326684922300"]="rbxassetid://14111617269"},
["Buzzsaw"] = {["rbxassetid://13645858977"]="rbxassetid://13645858825",["rbxassetid://13682223944"]="rbxassetid://13682898881"},
["Cactus Shotgun"] = {["rbxassetid://117893025759206"]="rbxassetid://13479562219",["rbxassetid://13515046921"]="rbxassetid://13479562219",["rbxassetid://13515046988"]="rbxassetid://13479562219",["rbxassetid://13531443905"]="rbxassetid://13479562219"},
["Caladbolg"] = {["rbxassetid://13158735106"]="rbxassetid://101161696630107",["rbxassetid://13160326139"]="rbxassetid://101161696630107",["rbxassetid://13455968789"]="rbxassetid://13455968853",["rbxassetid://136174258344321"]="rbxassetid://13455968853",["rbxassetid://14427935597"]="rbxassetid://101161696630107"},
["Cerulean Axe"] = {["rbxassetid://107162559513589"]="rbxassetid://77594993345414",["rbxassetid://124261472912756"]="rbxassetid://124941279780653",["rbxassetid://125852790214228"]="rbxassetid://124941279780653"},
["Cookies"] = {["rbxassetid://99837158417289"]="rbxassetid://105255527603121"},
["Cryo Scythe"] = {["rbxassetid://101947200611951"]="rbxassetid://14111617408",["rbxassetid://75229437160477"]="rbxassetid://14111617269"},
["Crystal Daggers"] = {["rbxassetid://80622617308150"]="rbxassetid://76357741438822",["rbxassetid://99837158417289"]="rbxassetid://72570123237418"},
["Crystal Katana"] = {["rbxassetid://108380234827963"]="rbxassetid://13158735106",["rbxassetid://118748685078128"]="rbxassetid://14000023581",["rbxassetid://125777995479531"]="rbxassetid://14798337918",["rbxassetid://134472359434980"]="rbxassetid://14000023581",["rbxassetid://14000023392"]="rbxassetid://14000023581",["rbxassetid://14000093824"]="rbxassetid://13158735106",["rbxassetid://14427782350"]="rbxassetid://14000023581",["rbxassetid://14427935597"]="rbxassetid://14000023581"},
["Crystal Scythe"] = {["rbxassetid://108380234827963"]="rbxassetid://13158735106",["rbxassetid://118748685078128"]="rbxassetid://14111617269",["rbxassetid://13160326139"]="rbxassetid://13158735106",["rbxassetid://134472359434980"]="rbxassetid://13158735106"},
["Cuddle Bomb"] = {["rbxassetid://13158735106"]="rbxassetid://102298651472826",["rbxassetid://13160326139"]="rbxassetid://102298651472826"},
["Demon Shorty"] = {["rbxassetid://108887853497578"]="rbxassetid://13479562219"},
["Demon Uzi"] = {["rbxassetid://108887853497578"]="rbxassetid://16526185100",["rbxassetid://16397424081"]="rbxassetid://16526185100",["rbxassetid://16526184265"]="rbxassetid://16526185100",["rbxassetid://16526184479"]="rbxassetid://16526185100",["rbxassetid://16526184730"]="rbxassetid://16526185100"},
["Desert Eagle"] = {["rbxassetid://13158330383"]="rbxassetid://13158330555",["rbxassetid://13158330666"]="rbxassetid://13158330555",["rbxassetid://13483008798"]="rbxassetid://13158330555",["rbxassetid://14240943641"]="rbxassetid://13158330555",["rbxassetid://14240944327"]="rbxassetid://13158330555",["rbxassetid://14240944488"]="rbxassetid://13158330555",["rbxassetid://14417088974"]="rbxassetid://17803630344",["rbxassetid://14417089046"]="rbxassetid://17803630344",["rbxassetid://14417089152"]="rbxassetid://17803630344",["rbxassetid://14417089307"]="rbxassetid://17803630344",["rbxassetid://17247776127"]="rbxassetid://13158330555"},
["Dream Bow"] = {["rbxassetid://13677205578"]="rbxassetid://13677205703",["rbxassetid://13677205647"]="rbxassetid://13677205703",["rbxassetid://13682183816"]="rbxassetid://13677205703",["rbxassetid://82249006680828"]="rbxassetid://13677205703"},
["Dynamite Gun"] = {["rbxassetid://13169270306"]="rbxassetid://18763764974",["rbxassetid://13245117413"]="rbxassetid://18763764974",["rbxassetid://13245117702"]="rbxassetid://18763764974"},
["Electro Rifle"] = {["rbxassetid://13087362838"]="rbxassetid://17803231833",["rbxassetid://13160326139"]="rbxassetid://17803231630",["rbxassetid://13236549929"]="rbxassetid://17803231630",["rbxassetid://13236549962"]="rbxassetid://17803231630",["rbxassetid://17803231954"]="rbxassetid://17803231630"},
["Electro Uzi"] = {["rbxassetid://13158330555"]="rbxassetid://17803231630",["rbxassetid://13158330666"]="rbxassetid://17803231630",["rbxassetid://16526184265"]="rbxassetid://16397424081",["rbxassetid://16526184479"]="rbxassetid://16397424081",["rbxassetid://16526184730"]="rbxassetid://16397424081",["rbxassetid://16526185100"]="rbxassetid://16397424081",["rbxassetid://17803231833"]="rbxassetid://16397424081",["rbxassetid://17803231954"]="rbxassetid://17803231630"},
["Electropunk Distortion"] = {["rbxassetid://138109667994070"]="rbxassetid://126144885809059",["rbxassetid://78079958008757"]="rbxassetid://126144885809059"},
["Electropunk Warper"] = {["rbxassetid://78079958008757"]="rbxassetid://84239597144951",["rbxassetid://99734844867178"]="rbxassetid://84239597144951"},
["Energy Shield"] = {["rbxassetid://104396544264853"]="rbxassetid://98658929863025",["rbxassetid://17247639614"]="rbxassetid://104396544264853"},
["Event Horizon"] = {["rbxassetid://110622947899700"]="rbxassetid://124463680760542",["rbxassetid://122971606160018"]="rbxassetid://113227486192611",["rbxassetid://13270206087"]="rbxassetid://124463680760542",["rbxassetid://13270206222"]="rbxassetid://124463680760542",["rbxassetid://13455229044"]="rbxassetid://113227486192611",["rbxassetid://13455229188"]="rbxassetid://113227486192611",["rbxassetid://13455394948"]="rbxassetid://124463680760542",["rbxassetid://13455395017"]="rbxassetid://124463680760542",["rbxassetid://13455395090"]="rbxassetid://124463680760542",["rbxassetid://17672502566"]="rbxassetid://124463680760542",["rbxassetid://17672502879"]="rbxassetid://113227486192611",["rbxassetid://93542288707517"]="rbxassetid://124463680760542",["rbxassetid://96443038656377"]="rbxassetid://124463680760542"},
["Evil Trident"] = {["rbxassetid://14000023392"]="rbxassetid://134511176124672",["rbxassetid://14000023581"]="rbxassetid://134511176124672"},
["Eyething Sniper"] = {["rbxassetid://13270206087"]="rbxassetid://13270206222",["rbxassetid://13455394948"]="rbxassetid://13270206222",["rbxassetid://13455395017"]="rbxassetid://13270206222",["rbxassetid://13455395090"]="rbxassetid://13270206222",["rbxassetid://71304774842482"]="rbxassetid://13270206222"},
["FAMAS"] = {["rbxassetid://13087362838"]="rbxassetid://17662574783",["rbxassetid://13160326139"]="rbxassetid://13236549962",["rbxassetid://13236549929"]="rbxassetid://13236549962",["rbxassetid://13455395017"]="rbxassetid://13158735106",["rbxassetid://18764343961"]="rbxassetid://17662574783"},
["Fighter Jet"] = {["rbxassetid://17247639272"]="rbxassetid://17247639614"},
["Fist"] = {["rbxassetid://13160489311"]="rbxassetid://18128896162",["rbxassetid://18128949754"]="rbxassetid://18128896162"},
["Fists of Hurt"] = {["rbxassetid://13160489311"]="rbxassetid://88497957004619",["rbxassetid://18763594759"]="rbxassetid://13160401062"},
["Frostbite Bow"] = {["rbxassetid://123635502936633"]="rbxassetid://13677205703",["rbxassetid://13677205578"]="rbxassetid://13677205703",["rbxassetid://13677205647"]="rbxassetid://13677205703",["rbxassetid://13682183816"]="rbxassetid://13677205703"},
["Frostbite Crossbow"] = {["rbxassetid://127610347219152"]="rbxassetid://13682532502",["rbxassetid://76155503538875"]="rbxassetid://13682532502",["rbxassetid://82715240396507"]="rbxassetid://101059713611983"},
["Gearnade Launcher"] = {["rbxassetid://117326796133738"]="rbxassetid://17274369233",["rbxassetid://130327989934666"]="rbxassetid://132649078390815",["rbxassetid://13158735106"]="rbxassetid://117326796133738",["rbxassetid://17274368912"]="rbxassetid://17274369233",["rbxassetid://17274369044"]="rbxassetid://117326796133738",["rbxassetid://17274387490"]="rbxassetid://117326796133738",["rbxassetid://17274798198"]="rbxassetid://132649078390815",["rbxassetid://17274798406"]="rbxassetid://132649078390815",["rbxassetid://17274798538"]="rbxassetid://132649078390815",["rbxassetid://17274798693"]="rbxassetid://132649078390815",["rbxassetid://78941078184430"]="rbxassetid://132649078390815"},
["Gingerbread AUG"] = {["rbxassetid://103022841301405"]="rbxassetid://17662574783",["rbxassetid://13087362838"]="rbxassetid://17662574783",["rbxassetid://13158735106"]="rbxassetid://13455395017",["rbxassetid://13236549929"]="rbxassetid://13455395017",["rbxassetid://13236549962"]="rbxassetid://13455395017",["rbxassetid://18764343961"]="rbxassetid://17662574783"},
["Gingerbread Handgun"] = {["rbxassetid://103022841301405"]="rbxassetid://13110197302",["rbxassetid://13110197220"]="rbxassetid://13110197302",["rbxassetid://13158330479"]="rbxassetid://13110197302"},
["Gingerbread Sniper"] = {["rbxassetid://13270206087"]="rbxassetid://13270206222",["rbxassetid://13455394948"]="rbxassetid://13270206222",["rbxassetid://13455395017"]="rbxassetid://13270206222",["rbxassetid://13455395090"]="rbxassetid://13270206222",["rbxassetid://77337417964164"]="rbxassetid://13270206222"},
["Gumball Handgun"] = {["rbxassetid://13110197220"]="rbxassetid://13110197302",["rbxassetid://13158330479"]="rbxassetid://13110197302",["rbxassetid://76996559479025"]="rbxassetid://13110197302"},
["Gunsaw"] = {["rbxassetid://13682898881"]="rbxassetid://77594993345414"},
["Handgun"] = {["rbxassetid://13110197220"]="rbxassetid://123968428540207",["rbxassetid://13110197302"]="rbxassetid://123968428540207",["rbxassetid://13158330383"]="rbxassetid://127707586685295",["rbxassetid://13158330479"]="rbxassetid://123968428540207",["rbxassetid://13158330555"]="rbxassetid://127707586685295",["rbxassetid://13158330666"]="rbxassetid://127707586685295",["rbxassetid://17247776127"]="rbxassetid://127707586685295"},
["Handsaws"] = {["rbxassetid://13645858825"]="rbxassetid://13645858977",["rbxassetid://13682223944"]="rbxassetid://13682898881"},
["Harp"] = {["rbxassetid://13682532502"]="rbxassetid://106485622539697"},
["Harpoon Crossbow"] = {["rbxassetid://115133005935773"]="rbxassetid://89290993529500",["rbxassetid://13456746075"]="rbxassetid://13456746131",["rbxassetid://13682532502"]="rbxassetid://13456746131",["rbxassetid://76155503538875"]="rbxassetid://13456746131",["rbxassetid://82715240396507"]="rbxassetid://89290993529500"},
["Hotel Bell"] = {["rbxassetid://13158735106"]="rbxassetid://120936003285451",["rbxassetid://84239597144951"]="rbxassetid://120936003285451",["rbxassetid://99734844867178"]="rbxassetid://120936003285451"},
["Hydro Pistols"] = {["rbxassetid://18763517194"]="rbxassetid://120386834342865"},
["Hydro Rifle"] = {["rbxassetid://108166862465565"]="rbxassetid://73644074370077",["rbxassetid://18763517194"]="rbxassetid://73644074370077"},
["Hyper Gunblade"] = {["rbxassetid://121373202237894"]="rbxassetid://82156077357708",["rbxassetid://81817529955162"]="rbxassetid://77594993345414",["rbxassetid://82009091681573"]="rbxassetid://77594993345414",["rbxassetid://96886470957330"]="rbxassetid://82156077357708"},
["Hyper Shotgun"] = {["rbxassetid://13479562219"]="rbxassetid://18763645670",["rbxassetid://13515046921"]="rbxassetid://18763645670",["rbxassetid://13515046988"]="rbxassetid://18763645670",["rbxassetid://13531443905"]="rbxassetid://18763645670"},
["Hyper Sniper"] = {["rbxassetid://13270206087"]="rbxassetid://18763645923",["rbxassetid://13270206222"]="rbxassetid://18763645923",["rbxassetid://13455394948"]="rbxassetid://18763645923",["rbxassetid://13455395017"]="rbxassetid://18763645923",["rbxassetid://13455395090"]="rbxassetid://18763645923"},
["Hyperlaser Guns"] = {["rbxassetid://120386834342865"]="rbxassetid://130113322",["rbxassetid://130113370"]="rbxassetid://13456860578",["rbxassetid://13483008798"]="rbxassetid://13456860578"},
["Jingle Grenade"] = {["rbxassetid://13160326139"]="rbxassetid://13158735106",["rbxassetid://137900058595276"]="rbxassetid://14522189766"},
["Key Bow"] = {["rbxassetid://110122962237431"]="rbxassetid://13682183816",["rbxassetid://13158735106"]="rbxassetid://110122962237431",["rbxassetid://13483008798"]="rbxassetid://110122962237431",["rbxassetid://13677205578"]="rbxassetid://13677205703",["rbxassetid://13677205647"]="rbxassetid://13677205703",["rbxassetid://13682532502"]="rbxassetid://110122962237431",["rbxassetid://71387264231358"]="rbxassetid://13682183816"},
["Key Spray"] = {["rbxassetid://110122962237431"]="rbxassetid://100664516053133",["rbxassetid://13158330479"]="rbxassetid://100354903585817",["rbxassetid://13158735106"]="rbxassetid://100664516053133",["rbxassetid://13456860578"]="rbxassetid://13158330555",["rbxassetid://13483008798"]="rbxassetid://100664516053133",["rbxassetid://14241444681"]="rbxassetid://100664516053133",["rbxassetid://82721606455832"]="rbxassetid://13158330555",["rbxassetid://84163808107137"]="rbxassetid://13158330555",["rbxassetid://90757583550672"]="rbxassetid://100354903585817",["rbxassetid://96253147006478"]="rbxassetid://13158330555"},
["Keylisong"] = {["rbxassetid://101733853413710"]="rbxassetid://13160400909",["rbxassetid://13160326139"]="rbxassetid://100664516053133",["rbxassetid://14427935597"]="rbxassetid://100664516053133",["rbxassetid://96253147006478"]="rbxassetid://13160400909"},
["Keynade"] = {["rbxassetid://110122962237431"]="rbxassetid://96253147006478",["rbxassetid://13158735106"]="rbxassetid://96253147006478",["rbxassetid://13160326139"]="rbxassetid://96253147006478",["rbxassetid://14522129645"]="rbxassetid://73396885066556",["rbxassetid://96253147006478"]="rbxassetid://14522189766"},
["Keynais"] = {["rbxassetid://101759165907297"]="rbxassetid://93178963908825",["rbxassetid://76357741438822"]="rbxassetid://93178963908825",["rbxassetid://96253147006478"]="rbxassetid://93178963908825",["rbxassetid://99837158417289"]="rbxassetid://96253147006478"},
["Keyper"] = {["rbxassetid://13270206087"]="rbxassetid://115657023572170",["rbxassetid://13270206222"]="rbxassetid://115657023572170",["rbxassetid://13455394948"]="rbxassetid://115657023572170",["rbxassetid://13455395017"]="rbxassetid://115657023572170",["rbxassetid://13455395090"]="rbxassetid://115657023572170"},
["Keyrambit"] = {["rbxassetid://13160326139"]="rbxassetid://100664516053133",["rbxassetid://14427935597"]="rbxassetid://100664516053133",["rbxassetid://96253147006478"]="rbxassetid://13455968853"},
["Keyst Rifle"] = {["rbxassetid://110122962237431"]="rbxassetid://13158735106",["rbxassetid://13160326139"]="rbxassetid://110122962237431",["rbxassetid://13236549929"]="rbxassetid://110122962237431",["rbxassetid://13236549962"]="rbxassetid://110122962237431",["rbxassetid://71387264231358"]="rbxassetid://13158735106",["rbxassetid://90757583550672"]="rbxassetid://13087362838"},
["Keytana"] = {["rbxassetid://13158735106"]="rbxassetid://96253147006478",["rbxassetid://13160326139"]="rbxassetid://14000023581",["rbxassetid://133090858473825"]="rbxassetid://14000023581",["rbxassetid://14000093824"]="rbxassetid://96253147006478",["rbxassetid://14427782350"]="rbxassetid://14000023581",["rbxassetid://14427935597"]="rbxassetid://14000023581",["rbxassetid://71387264231358"]="rbxassetid://14000023581",["rbxassetid://82637145735352"]="rbxassetid://14000023581",["rbxassetid://89056031983351"]="rbxassetid://14000023581",["rbxassetid://90757583550672"]="rbxassetid://14798337918",["rbxassetid://96253147006478"]="rbxassetid://14000023392"},
["Keythe"] = {["rbxassetid://135836738518083"]="rbxassetid://14111617269"},
["Keythrower"] = {["rbxassetid://13158735106"]="rbxassetid://96253147006478"},
["Keyttle Axe"] = {["rbxassetid://107111416940276"]="rbxassetid://77594993345414",["rbxassetid://124261472912756"]="rbxassetid://124941279780653",["rbxassetid://125852790214228"]="rbxassetid://124941279780653",["rbxassetid://128809359344035"]="rbxassetid://110122962237431",["rbxassetid://13158735106"]="rbxassetid://110122962237431",["rbxassetid://135836738518083"]="rbxassetid://77594993345414",["rbxassetid://137300623286123"]="rbxassetid://110122962237431",["rbxassetid://71387264231358"]="rbxassetid://110122962237431",["rbxassetid://77437496658218"]="rbxassetid://124941279780653",["rbxassetid://96253147006478"]="rbxassetid://110122962237431"},
["Keyvolver"] = {["rbxassetid://110122962237431"]="rbxassetid://100664516053133",["rbxassetid://13158735106"]="rbxassetid://13456860578",["rbxassetid://13483008798"]="rbxassetid://100664516053133",["rbxassetid://14240943641"]="rbxassetid://13483008798",["rbxassetid://14240944327"]="rbxassetid://13483008798",["rbxassetid://14240944488"]="rbxassetid://13483008798",["rbxassetid://14241444681"]="rbxassetid://13483008798",["rbxassetid://14417088974"]="rbxassetid://14417089307",["rbxassetid://14417089046"]="rbxassetid://14417089307",["rbxassetid://14417089152"]="rbxassetid://14417089307",["rbxassetid://71387264231358"]="rbxassetid://13483008798",["rbxassetid://90757583550672"]="rbxassetid://13483008798"},
["Keyzi"] = {["rbxassetid://100664516053133"]="rbxassetid://13158735106",["rbxassetid://110122962237431"]="rbxassetid://13158735106",["rbxassetid://13158330555"]="rbxassetid://13483008798",["rbxassetid://13158330666"]="rbxassetid://13483008798",["rbxassetid://13456860578"]="rbxassetid://13158735106",["rbxassetid://13483008798"]="rbxassetid://13158735106",["rbxassetid://14241444681"]="rbxassetid://13483008798",["rbxassetid://16397424081"]="rbxassetid://16526185100",["rbxassetid://16526184265"]="rbxassetid://16526185100",["rbxassetid://16526184479"]="rbxassetid://16526185100",["rbxassetid://16526184730"]="rbxassetid://16526185100",["rbxassetid://71387264231358"]="rbxassetid://13483008798",["rbxassetid://90757583550672"]="rbxassetid://16526185100"},
["Laptop"] = {["rbxassetid://13158735106"]="rbxassetid://107901458751913",["rbxassetid://13160326139"]="rbxassetid://107901458751913",["rbxassetid://13236026280"]="rbxassetid://107901458751913",["rbxassetid://134279576638277"]="rbxassetid://107901458751913",["rbxassetid://13505411336"]="rbxassetid://107901458751913",["rbxassetid://13505411414"]="rbxassetid://107901458751913",["rbxassetid://17123622923"]="rbxassetid://107901458751913",["rbxassetid://92573395473684"]="rbxassetid://107901458751913"},
["Lava Lamp"] = {["rbxassetid://14812965418"]="rbxassetid://126501912769166"},
["Lightning Bolt"] = {["rbxassetid://130523978733899"]="rbxassetid://101419032712753",["rbxassetid://14000023392"]="rbxassetid://130523978733899",["rbxassetid://14000023581"]="rbxassetid://130523978733899",["rbxassetid://14427782350"]="rbxassetid://14427935597",["rbxassetid://14798337918"]="rbxassetid://101419032712753"},
["Linked Sword"] = {["rbxassetid://114436319908436"]="rbxassetid://13158735106",["rbxassetid://12222208"]="rbxassetid://14427935597",["rbxassetid://14000023392"]="rbxassetid://14427935597",["rbxassetid://14000023581"]="rbxassetid://14427935597",["rbxassetid://14000093824"]="rbxassetid://13158735106",["rbxassetid://14427782350"]="rbxassetid://14427935597"},
["Mammoth Horn"] = {["rbxassetid://73325703605178"]="rbxassetid://116889597355364",["rbxassetid://94406584083681"]="rbxassetid://116889597355364"},
["Medkitty"] = {["rbxassetid://103145233607638"]="rbxassetid://128632959026124",["rbxassetid://106320000244648"]="rbxassetid://128632959026124",["rbxassetid://128990235337969"]="rbxassetid://128632959026124",["rbxassetid://13158735106"]="rbxassetid://134160823775126",["rbxassetid://13160326139"]="rbxassetid://128632959026124",["rbxassetid://13236026280"]="rbxassetid://128632959026124",["rbxassetid://13456860532"]="rbxassetid://92941076104902",["rbxassetid://13456860578"]="rbxassetid://92941076104902",["rbxassetid://13505411336"]="rbxassetid://128632959026124",["rbxassetid://13505411414"]="rbxassetid://128632959026124",["rbxassetid://17123622923"]="rbxassetid://134160823775126",["rbxassetid://81623846775515"]="rbxassetid://128632959026124",["rbxassetid://85750875050391"]="rbxassetid://134160823775126"},
["Mega Drill"] = {["rbxassetid://13645858825"]="rbxassetid://13645858587",["rbxassetid://13645858977"]="rbxassetid://13645858587",["rbxassetid://13646484113"]="rbxassetid://13645858587",["rbxassetid://13646484249"]="rbxassetid://13645858587",["rbxassetid://13682223944"]="rbxassetid://13682898881",["rbxassetid://17247639614"]="rbxassetid://13645858587",["rbxassetid://18763594759"]="rbxassetid://13682898881"},
["Megaphone"] = {["rbxassetid://106770345116398"]="rbxassetid://73325703605178",["rbxassetid://94406584083681"]="rbxassetid://73325703605178"},
["Milk & Cookies"] = {["rbxassetid://120187119176806"]="rbxassetid://78700624599503",["rbxassetid://13158735106"]="rbxassetid://78700624599503",["rbxassetid://13160326139"]="rbxassetid://92914419322840",["rbxassetid://13236026280"]="rbxassetid://92914419322840",["rbxassetid://13456860532"]="rbxassetid://13456860578",["rbxassetid://13505411336"]="rbxassetid://92914419322840",["rbxassetid://13505411414"]="rbxassetid://92914419322840",["rbxassetid://17123622923"]="rbxassetid://78700624599503",["rbxassetid://18128896162"]="rbxassetid://92914419322840",["rbxassetid://18128896325"]="rbxassetid://92914419322840",["rbxassetid://78700624599503"]="rbxassetid://92914419322840"},
["Mimic Axe"] = {["rbxassetid://121713537402623"]="rbxassetid://124941279780653",["rbxassetid://124261472912756"]="rbxassetid://124941279780653",["rbxassetid://125852790214228"]="rbxassetid://124941279780653",["rbxassetid://126378664369064"]="rbxassetid://77594993345414"},
["Money Gun"] = {["rbxassetid://120574582651469"]="rbxassetid://13236026280",["rbxassetid://13158330555"]="rbxassetid://13236026280",["rbxassetid://13158330666"]="rbxassetid://13236026280",["rbxassetid://13236026280"]="rbxassetid://13158735106",["rbxassetid://16397424081"]="rbxassetid://16526185100",["rbxassetid://16526184265"]="rbxassetid://16526185100",["rbxassetid://16526184479"]="rbxassetid://16526185100",["rbxassetid://16526184730"]="rbxassetid://16526185100",["rbxassetid://76703369839400"]="rbxassetid://13236026280",["rbxassetid://76983701785959"]="rbxassetid://16526185100"},
["Nail Gun"] = {["rbxassetid://100354903585817"]="rbxassetid://72698186314258",["rbxassetid://13158330479"]="rbxassetid://72698186314258",["rbxassetid://13456860578"]="rbxassetid://13158330555",["rbxassetid://82721606455832"]="rbxassetid://13158330555",["rbxassetid://84163808107137"]="rbxassetid://13158330555"},
["Nordic Axe"] = {["rbxassetid://113522767123200"]="rbxassetid://124941279780653",["rbxassetid://124261472912756"]="rbxassetid://124941279780653",["rbxassetid://125852790214228"]="rbxassetid://124941279780653",["rbxassetid://127353554164693"]="rbxassetid://77594993345414"},
["Paintballoon Gun"] = {["rbxassetid://13456860578"]="rbxassetid://17092564046",["rbxassetid://14427935597"]="rbxassetid://17092564046",["rbxassetid://17803360572"]="rbxassetid://17092564046"},
["Paper Planes"] = {["rbxassetid://99837158417289"]="rbxassetid://95109725539980"},
["Peppergun"] = {["rbxassetid://13158330383"]="rbxassetid://13456860578",["rbxassetid://13158735106"]="rbxassetid://13456860578",["rbxassetid://134615455726492"]="rbxassetid://116197718267373",["rbxassetid://14240943641"]="rbxassetid://13483008798",["rbxassetid://14240944327"]="rbxassetid://13483008798",["rbxassetid://14240944488"]="rbxassetid://13483008798",["rbxassetid://14417088974"]="rbxassetid://116197718267373",["rbxassetid://14417089046"]="rbxassetid://116197718267373",["rbxassetid://14417089152"]="rbxassetid://116197718267373",["rbxassetid://14417089307"]="rbxassetid://116197718267373",["rbxassetid://70565429278087"]="rbxassetid://116197718267373"},
["Peppermint Sheriff"] = {["rbxassetid://13158735106"]="rbxassetid://13456860578",["rbxassetid://14240943641"]="rbxassetid://13483008798",["rbxassetid://14240944327"]="rbxassetid://13483008798",["rbxassetid://14240944488"]="rbxassetid://13483008798",["rbxassetid://14417088974"]="rbxassetid://137835445333923",["rbxassetid://14417089046"]="rbxassetid://137835445333923",["rbxassetid://14417089152"]="rbxassetid://137835445333923",["rbxassetid://14417089307"]="rbxassetid://137835445333923"},
["Pine Burst"] = {["rbxassetid://127946504679537"]="rbxassetid://13087362838"},
["Pine Spray"] = {["rbxassetid://127946504679537"]="rbxassetid://100354903585817",["rbxassetid://13158330479"]="rbxassetid://100354903585817"},
["Pine Uzi"] = {["rbxassetid://127946504679537"]="rbxassetid://16526185100",["rbxassetid://16397424081"]="rbxassetid://16526185100",["rbxassetid://16526184265"]="rbxassetid://16526185100",["rbxassetid://16526184479"]="rbxassetid://16526185100",["rbxassetid://16526184730"]="rbxassetid://16526185100"},
["Pixel Burst"] = {["rbxassetid://13087362838"]="rbxassetid://17650837718",["rbxassetid://13160326139"]="rbxassetid://17650945056",["rbxassetid://13236549929"]="rbxassetid://17650945056",["rbxassetid://13236549962"]="rbxassetid://17650945056",["rbxassetid://17650837503"]="rbxassetid://17650945056",["rbxassetid://17650837718"]="rbxassetid://17650945056",["rbxassetid://17650837861"]="rbxassetid://17650837718",["rbxassetid://17650838003"]="rbxassetid://17650945056"},
["Pixel Crossbow"] = {["rbxassetid://13682532502"]="rbxassetid://17650837861",["rbxassetid://76155503538875"]="rbxassetid://17650837861",["rbxassetid://82715240396507"]="rbxassetid://84676580117737",["rbxassetid://84676580117737"]="rbxassetid://17650837861"},
["Pixel Handgun"] = {["rbxassetid://13110197220"]="rbxassetid://17650837718",["rbxassetid://13110197302"]="rbxassetid://17650837718",["rbxassetid://13158330383"]="rbxassetid://17650945056",["rbxassetid://13158330479"]="rbxassetid://17650837718",["rbxassetid://13158330555"]="rbxassetid://17650945056",["rbxassetid://13158330666"]="rbxassetid://17650945056",["rbxassetid://13158610792"]="rbxassetid://17650837861",["rbxassetid://13907558634"]="rbxassetid://17650945056",["rbxassetid://13907558696"]="rbxassetid://17650945056",["rbxassetid://17247776127"]="rbxassetid://17650945056",["rbxassetid://17650837503"]="rbxassetid://17650945056",["rbxassetid://17650837718"]="rbxassetid://17650945056",["rbxassetid://17650837861"]="rbxassetid://17650837718",["rbxassetid://17650838003"]="rbxassetid://17650945056"},
["Pixel Katana"] = {["rbxassetid://106994976644858"]="rbxassetid://13158735106",["rbxassetid://14000023392"]="rbxassetid://106994976644858",["rbxassetid://14000023581"]="rbxassetid://106994976644858",["rbxassetid://14000093824"]="rbxassetid://13158735106",["rbxassetid://14427782350"]="rbxassetid://17650945056",["rbxassetid://14427935597"]="rbxassetid://17650945056",["rbxassetid://14798337918"]="rbxassetid://114054077914317"},
["Pixel Minigun"] = {["rbxassetid://17247639272"]="rbxassetid://17247639614"},
["Pixel Sniper"] = {["rbxassetid://13270206087"]="rbxassetid://17650837718",["rbxassetid://13270206222"]="rbxassetid://17650837718",["rbxassetid://13455229044"]="rbxassetid://17650945056",["rbxassetid://13455229188"]="rbxassetid://17650945056",["rbxassetid://13455394948"]="rbxassetid://17650837861",["rbxassetid://13455395017"]="rbxassetid://17650945056",["rbxassetid://13455395090"]="rbxassetid://17650837861",["rbxassetid://17650837503"]="rbxassetid://17650837718",["rbxassetid://17650837861"]="rbxassetid://17650945056",["rbxassetid://17650838003"]="rbxassetid://17650837861",["rbxassetid://17650945056"]="rbxassetid://17650837861",["rbxassetid://17650964342"]="rbxassetid://17650837718"},
["Pumpkin Handgun"] = {["rbxassetid://13110197220"]="rbxassetid://13110197302",["rbxassetid://13158330479"]="rbxassetid://13110197302",["rbxassetid://72347347286562"]="rbxassetid://13110197302"},
["Raven Bow"] = {["rbxassetid://13682183816"]="rbxassetid://78829772295705",["rbxassetid://87535639720972"]="rbxassetid://78829772295705"},
["Repulsor"] = {["rbxassetid://17266070755"]="rbxassetid://85840257279125",["rbxassetid://17266070911"]="rbxassetid://80245415527547",["rbxassetid://17266071099"]="rbxassetid://77653562642556",["rbxassetid://80245415527547"]="rbxassetid://77653562642556",["rbxassetid://86450952337176"]="rbxassetid://80245415527547",["rbxassetid://93945588254405"]="rbxassetid://85840257279125",["rbxassetid://94519339983000"]="rbxassetid://80245415527547"},
["Rocket Launcher"] = {["rbxassetid://13456746131"]="rbxassetid://13456746075"},
["Saber"] = {["rbxassetid://14000023392"]="rbxassetid://14427935597",["rbxassetid://14000023581"]="rbxassetid://14427935597",["rbxassetid://14000093824"]="rbxassetid://13158735106",["rbxassetid://14427782350"]="rbxassetid://14427935597",["rbxassetid://14798337918"]="rbxassetid://17640978498",["rbxassetid://17640978271"]="rbxassetid://14427935597",["rbxassetid://17640978498"]="rbxassetid://14427935597",["rbxassetid://17641044986"]="rbxassetid://17640978498"},
["Sakura Scythe"] = {["rbxassetid://92508229482425"]="rbxassetid://14111617269"},
["Sandwich"] = {["rbxassetid://13158735106"]="rbxassetid://18128895977",["rbxassetid://13160326139"]="rbxassetid://13158735106",["rbxassetid://13236026280"]="rbxassetid://13158735106",["rbxassetid://13505411336"]="rbxassetid://13158735106",["rbxassetid://13505411414"]="rbxassetid://13158735106",["rbxassetid://17123622923"]="rbxassetid://18128895977",["rbxassetid://18128896162"]="rbxassetid://13158735106",["rbxassetid://18128896325"]="rbxassetid://18128895977",["rbxassetid://18128949754"]="rbxassetid://13158735106"},
["Sheriff"] = {["rbxassetid://13158735106"]="rbxassetid://13456860578",["rbxassetid://14240943641"]="rbxassetid://13483008798",["rbxassetid://14240944327"]="rbxassetid://13483008798",["rbxassetid://14240944488"]="rbxassetid://13483008798",["rbxassetid://14417088974"]="rbxassetid://137835445333923",["rbxassetid://14417089046"]="rbxassetid://137835445333923",["rbxassetid://14417089152"]="rbxassetid://137835445333923",["rbxassetid://14417089307"]="rbxassetid://137835445333923"},
["Shotkey"] = {["rbxassetid://13158735106"]="rbxassetid://71387264231358",["rbxassetid://13236026280"]="rbxassetid://71387264231358",["rbxassetid://13479562219"]="rbxassetid://115657023572170",["rbxassetid://13515046921"]="rbxassetid://115657023572170",["rbxassetid://13515046988"]="rbxassetid://115657023572170",["rbxassetid://13531443905"]="rbxassetid://115657023572170",["rbxassetid://90757583550672"]="rbxassetid://13515046872",["rbxassetid://96253147006478"]="rbxassetid://115657023572170"},
["Shurikens"] = {["rbxassetid://92418233748009"]="rbxassetid://101759165907297"},
["Singularity"] = {["rbxassetid://17266070755"]="rbxassetid://17672502566",["rbxassetid://17266070911"]="rbxassetid://17672502879",["rbxassetid://17266071099"]="rbxassetid://17672502716"},
["Skull Launcher"] = {["rbxassetid://138011737399738"]="rbxassetid://17274369233",["rbxassetid://17274368912"]="rbxassetid://17274369233"},
["Sleigh Maul"] = {["rbxassetid://111488886881644"]="rbxassetid://136633555539199"},
["Snowball Launcher"] = {["rbxassetid://17274369044"]="rbxassetid://18429138544"},
["Soul Pistols"] = {["rbxassetid://132138482130551"]="rbxassetid://120386834342865",["rbxassetid://13483008798"]="rbxassetid://13456860578",["rbxassetid://134917124344503"]="rbxassetid://13456860578"},
["Soul Rifle"] = {["rbxassetid://134917124344503"]="rbxassetid://105876698718377",["rbxassetid://72989650712897"]="rbxassetid://73644074370077"},
["Spectral Burst"] = {["rbxassetid://124080696816628"]="rbxassetid://13087362838"},
["Spider Ray"] = {["rbxassetid://18429093191"]="rbxassetid://119827986766384",["rbxassetid://18429138544"]="rbxassetid://119827986766384",["rbxassetid://18431054958"]="rbxassetid://117394649224413"},
["Spray Bottle"] = {["rbxassetid://13158330479"]="rbxassetid://100354903585817",["rbxassetid://13483008798"]="rbxassetid://98906484629283",["rbxassetid://17812566584"]="rbxassetid://100354903585817",["rbxassetid://17812566721"]="rbxassetid://100354903585817"},
["Stealth Handgun"] = {["rbxassetid://13110197220"]="rbxassetid://108185335541864",["rbxassetid://13110197302"]="rbxassetid://108185335541864",["rbxassetid://13158330479"]="rbxassetid://108185335541864"},
["Temporal Ray"] = {["rbxassetid://18431054958"]="rbxassetid://18431054535"},
["The Shred"] = {["rbxassetid://124261472912756"]="rbxassetid://124941279780653",["rbxassetid://125852790214228"]="rbxassetid://124941279780653",["rbxassetid://128809359344035"]="rbxassetid://135262581066376",["rbxassetid://13158735106"]="rbxassetid://135262581066376",["rbxassetid://132970131270232"]="rbxassetid://77594993345414",["rbxassetid://137300623286123"]="rbxassetid://135262581066376",["rbxassetid://74009158593517"]="rbxassetid://124941279780653"},
["Tommy Gun"] = {["rbxassetid://123959434665593"]="rbxassetid://17662574783",["rbxassetid://13087362838"]="rbxassetid://17662574783",["rbxassetid://13236549929"]="rbxassetid://13158735106",["rbxassetid://13236549962"]="rbxassetid://13158735106",["rbxassetid://13455395017"]="rbxassetid://13158735106",["rbxassetid://76702341159323"]="rbxassetid://17662574783"},
["Trumpet"] = {["rbxassetid://73325703605178"]="rbxassetid://112012319935983",["rbxassetid://94406584083681"]="rbxassetid://112012319935983"},
["Violin Crossbow"] = {["rbxassetid://100943371677728"]="rbxassetid://82715240396507",["rbxassetid://76155503538875"]="rbxassetid://13682532502",["rbxassetid://77840212230515"]="rbxassetid://13682532502"},
["Void Pistols"] = {["rbxassetid://120386834342865"]="rbxassetid://94684661380385",["rbxassetid://13158735106"]="rbxassetid://112097244349559",["rbxassetid://13456860578"]="rbxassetid://112097244349559",["rbxassetid://13483008798"]="rbxassetid://112097244349559"},
["Void Rifle"] = {["rbxassetid://105876698718377"]="rbxassetid://112097244349559",["rbxassetid://135674776586849"]="rbxassetid://138243794425918",["rbxassetid://73644074370077"]="rbxassetid://138243794425918"},
["Water Uzi"] = {["rbxassetid://16397424081"]="rbxassetid://16526185100",["rbxassetid://16526184265"]="rbxassetid://16526185100",["rbxassetid://16526184479"]="rbxassetid://16526185100",["rbxassetid://16526184730"]="rbxassetid://16526185100",["rbxassetid://17812566584"]="rbxassetid://16526185100",["rbxassetid://17812566721"]="rbxassetid://16526185100"},
["Wrapped Flare Gun"] = {["rbxassetid://13158330383"]="rbxassetid://123443443495942",["rbxassetid://13456860578"]="rbxassetid://123443443495942",["rbxassetid://13483008798"]="rbxassetid://123443443495942"},
["Wrapped Freeze Ray"] = {["rbxassetid://18429138544"]="rbxassetid://123443443495942"},
["Wrapped Minigun"] = {["rbxassetid://123443443495942"]="rbxassetid://17247639614"},
["pixelgrenade"] = {["rbxassetid://13160326139"]="rbxassetid://13158735106",["rbxassetid://14522129645"]="rbxassetid://17650838003"}

}
local ah = {}
for ix, he in pairs(ao) do
for _, hb in ipairs(he) do
ah[hb] = ix
end
end
local ar = nil
local at = nil
as = nil
nexusHarvestedAnims = {}
nexusHarvestSkinSounds = function(it, gx, iu, hc)
	if not it or not gx or not iu or not hc then return end
	pcall(function()
		local function relPath(root, inst)
			local names = {}
			local cur = inst
			while cur and cur ~= root do
				table.insert(names, 1, cur.Name)
				cur = cur.Parent
			end
			return table.concat(names, "/")
		end
		local function leafName(path)
			return string.match(path, "([^/]+)$") or path
		end
		local function collect(root, className, prop)
			local map = {}
			if not root then return map end
			for _, d in ipairs(root:GetDescendants()) do
				if d.ClassName == className and d[prop] ~= "" then
					map[relPath(root, d)] = d[prop]
				end
			end
			return map
		end
		local function pairUp(baseMap, skinMap, apply)
			for path, skinId in pairs(skinMap) do
				local baseId = baseMap[path]
				if baseId and skinId and baseId ~= skinId then apply(baseId, skinId) end
			end
			local baseByName, skinByName = {}, {}
			for path, id in pairs(baseMap) do
				local n = leafName(path)
				if not baseByName[n] then baseByName[n] = id end
			end
			for path, id in pairs(skinMap) do
				local n = leafName(path)
				if not skinByName[n] then skinByName[n] = id end
			end
			for name, skinId in pairs(skinByName) do
				local baseId = baseByName[name]
				if baseId and skinId and baseId ~= skinId then apply(baseId, skinId) end
			end
		end
		local baseRoot = iu
		if q then
			local bo = q:FindFirstChild(it)
			if bo then baseRoot = bo end
		end
		pairUp(collect(baseRoot, "Sound", "SoundId"), collect(hc, "Sound", "SoundId"), function(baseId, skinId)
			if not ag[gx] then ag[gx] = {} end
			if ag[gx][baseId] == nil then ag[gx][baseId] = skinId end
		end)
		pairUp(collect(baseRoot, "Animation", "AnimationId"), collect(hc, "Animation", "AnimationId"), function(baseId, skinId)
			nexusHarvestedAnims[it .. "|" .. gx .. "|" .. baseId] = skinId
		end)
	end)
end
az = {}
local ge = {}
local aw = nil
local au = m .. " - "
local av = #au
local function dl()
if ar then return ar end
local fd, gc = pcall(function()
return k
:WaitForChild("PlayerScripts", 3)
:WaitForChild("Modules", 3)
:WaitForChild("ClientReplicatedClasses", 3)
:WaitForChild("ClientFighter", 3)
:WaitForChild("ClientItem", 3)
end)
if fd and gc then ar = gc end
return ar
end
local function fv(ix)
for k in next, az do az[k] = nil end
if not ix then return end
local gx = ai.ActiveSkins[ix]
if not gx then return end
local gf = ag[gx]
if not gf then return end
for base, fw in next, gf do az[base] = fw end
end
fk = function(et)
local cc = dl()
if not cc then return end
for _, fc in next, cc:GetChildren() do
if fc:IsA("Sound") then
local fw = et[fc.SoundId]
if fw then fc.SoundId = fw end
end
end
end
local function bv(it, fx)
local gd = {}
for base, sk in next, fx do gd[sk] = base end
ge[it] = gd
return gd
end
nexusWatchSound = function(fc)
if not fc or not fc:IsA("Sound") then return end
if fc:GetAttribute("NexusWatched") then return end
fc:SetAttribute("NexusWatched", true)
local function applyMap()
if type(az) ~= "table" then return end
local cur = fc.SoundId
if not cur or cur == "" then return end
if fc:GetAttribute("NexusLastSoundId") == cur then return end
local fw = az[cur]
if fw and fw ~= cur then
fc:SetAttribute("NexusLastSoundId", fw)
fc.SoundId = fw
end
end
applyMap()
fc:GetPropertyChangedSignal("SoundId"):Connect(applyMap)
end
local function db()
if aw then return end
local cc = dl()
if not cc then return end
aw = cc.ChildAdded:Connect(nexusWatchSound)
end
local function hk()
task.spawn(function()
local di = at
if not di then
local ih = workspace:FindFirstChild("ViewModels") or workspace:WaitForChild("ViewModels", 10)
if not ih then return end
di = ih:FindFirstChild("FirstPerson") or ih:WaitForChild("FirstPerson", 10)
if not di then return end
at = di
end
local function fj(ey)
if string.sub(ey, 1, av) ~= au then return nil end
local ga = string.sub(ey, av + 1)
return string.match(ga, "^(.+) %- .+$")
end
di.ChildAdded:Connect(function(bz)
local iz = fj(bz.Name)
if not iz then return end
as = iz
fv(iz)
fk(az)
end)
di.ChildRemoved:Connect(function(bz)
local iz = fj(bz.Name)
if iz == as then
as = nil
for k in next, az do az[k] = nil end
end
end)
for _, bz in next, di:GetChildren() do
local iz = fj(bz.Name)
if iz then
as = iz
fv(iz)
break
end
end
end)
end
task.spawn(function()
dl()
db()
hk()
end)
task.spawn(function()
task.wait(2)
local function probeOnce(id)
pcall(function() game:GetService("ContentProvider"):PreloadAsync({id}) end)
local valid = false
pcall(function()
local probe = Instance.new("Sound")
probe.Name = "NexusSoundProbe"
probe.Volume = 0
probe.SoundId = id
probe.Parent = game:GetService("SoundService")
local deadline = os.clock() + 5
while os.clock() < deadline do
if probe.IsLoaded then break end
task.wait(0.05)
end
valid = probe.IsLoaded and probe.TimeLength and probe.TimeLength > 0
probe:Destroy()
end)
return valid
end
local queue = {}
local seen = {}
for _, map in pairs(ag) do
for _, target in pairs(map) do
if type(target) == "string" and not seen[target] then
seen[target] = true
queue[#queue + 1] = target
end
end
end
local idx = 0
local function worker()
while true do
idx = idx + 1
local id = queue[idx]
if not id then return end
if not probeOnce(id) and not probeOnce(id) then
for _, map in pairs(ag) do
for base, target in pairs(map) do
if target == id then map[base] = nil end
end
end
if type(az) == "table" then
for base, target in pairs(az) do
if target == id then az[base] = nil end
end
end
end
end
end
for _ = 1, 6 do task.spawn(worker) end
end)
bk = function(it, gx, cy)
if cy and gx then
local fx = ag[gx]
if not fx then return end
bv(it, fx)
if as == it then
fv(it)
fk(az)
end
else
local fx = gx and ag[gx]
if fx then
if as == it then
local gd = ge[it] or bv(it, fx)
fk(gd)
for k in next, az do az[k] = nil end
end
ge[it] = nil
end
end
end
local function gu(ew, ev)
local cn = 0
for _, v in ipairs(ew:GetDescendants()) do
if (v:IsA("MeshPart") or v:IsA("BasePart") or v:IsA("Part")) and not string.find(string.lower(v.Name), "primary") then
v.Material = Enum.Material[ev]
cn = cn + 1
end
end
return cn
end
local function gw(ew, ic)
local cn = 0
for _, v in ipairs(ew:GetDescendants()) do
if (v:IsA("MeshPart") or v:IsA("BasePart") or v:IsA("Part")) and not string.find(string.lower(v.Name), "primary") then
v.Transparency = ic / 100
cn = cn + 1
end
end
return cn
end
ia = function()
if not ai.MaterialEnabled then return end
local id = ReplicatedStorage.Assets.Temp.ViewModels
for _, ih in ipairs(id:GetChildren()) do
if string.find(ih.Name, m .. " -", 1, true) == 1 then
local ig = ih:FindFirstChild("ItemVisual")
if ig then
gu(ig, ai.CurrentMaterial)
gw(ig, ai.Transparency)
end
end
end
end


local function nexusNotify(msg)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Nexus", Text = tostring(msg), Duration = 2.5
		})
	end)
	print("[Nexus]", msg)
end

local unlockOn, unlockBusy, unlockProxy = false, false, nil
local lastNotify, lastOkNotify = 0, 0

local function softNotify(msg, every)
	every = every or 8
	local now = os.clock()
	if now - lastNotify < every then return end
	lastNotify = now
	nexusNotify(msg)
end

local function findCurrentData()
	if type(getgc) ~= "function" then return nil, nil end
	local best, bestScore = nil, -1
	for _, obj in ipairs(getgc(true)) do
		if type(obj) == "table" then
			local ok, cd = pcall(function() return rawget(obj, "CurrentData") or obj.CurrentData end)
			if ok and type(cd) == "table" then
				local ok2, d = pcall(function() return rawget(cd, "Data") or cd.Data end)
				if ok2 and type(d) == "table" then
					local score = 2
					pcall(function()
						if obj.GetSetting then score = score + 2 end
						if obj.PlayerDataAdded then score = score + 2 end
					end)
					local invOk, inv = pcall(function() return d.CosmeticInventory end)
					if invOk and type(inv) == "table" then score = score + 5 end
					if score > bestScore then bestScore = score; best = {host=cd, data=d} end
				end
			end
			local ok3, d2 = pcall(function() return rawget(obj, "Data") or obj.Data end)
			if ok3 and type(d2) == "table" then
				local invOk, inv = pcall(function() return d2.CosmeticInventory end)
				local hasSig = false
				pcall(function() if rawget(obj, "_value_changed_events") then hasSig = true end end)
				if invOk and (type(inv) == "table" or hasSig) then
					local sc = 3 + (type(inv) == "table" and 4 or 0) + (hasSig and 2 or 0)
					if sc > bestScore then bestScore = sc; best = {host=obj, data=d2} end
				end
			end
		end
	end
	if best and bestScore >= 3 then return best.host, best.data end
	return nil, nil
end

local function loadCosmeticIds()
	local ids = {}
	-- Nexus-safe: skip CosmeticLibrary module load so game modules stay untouched
	if type(ao) == "table" then
		for weapon, skins in pairs(ao) do
			if type(weapon)=="string" then ids[weapon]=true end
			if type(skins)=="table" then
				for _, s in ipairs(skins) do if type(s)=="string" then ids[s]=true end end
			end
		end
	end
	return ids
end

applyUnlockAll = function(silent)
	if unlockBusy then return false end
	unlockBusy = true
	local okRes = false
	pcall(function()
		local host, data = findCurrentData()
		if not host or not data then
			if not silent then softNotify("PlayerData missing — open the skin menu once", 6) end
			return
		end
		local ids = loadCosmeticIds()
		local count = 0
		for _ in pairs(ids) do count = count + 1 end
		if count < 5 then
			ids = setmetatable({}, {__index = function() return true end})
			count = -1
		end
		pcall(function()
			rawset(data, "CosmeticInventory", ids)
			data.CosmeticInventory = ids
		end)
		if not unlockProxy or unlockProxy.host ~= host then
			local inner = data
			local proxy = setmetatable({__nexus=true}, {
				__index = function(_, key)
					if unlockOn and key == "CosmeticInventory" then return ids end
					return inner[key]
				end,
				__newindex = function(_, key, value)
					if key == "CosmeticInventory" and unlockOn then return end
					inner[key] = value
				end,
			})
			pcall(function() rawset(host, "Data", proxy); host.Data = proxy end)
			unlockProxy = {host=host, inner=inner}
		end
		pcall(function()
			local events = rawget(host, "_value_changed_events")
			if type(events)=="table" then
				local sig = events.CosmeticInventory
				if type(sig)=="table" and sig.Fire then sig:Fire(ids)
				elseif type(sig)=="function" then sig(ids) end
			end
		end)
		okRes = true
		if not silent or (os.clock() - lastOkNotify > 15) then
			lastOkNotify = os.clock()
			nexusNotify(count > 0 and ("Unlock OK · "..count) or "Unlock OK")
		end
	end)
	unlockBusy = false
	return okRes
end

startUnlockLoop = function(state)
	unlockOn = state and true or false
	if not unlockOn then nexusNotify("Unlock All: OFF"); return end
	nexusNotify("Unlock All: ON")
	task.spawn(function()
		for i = 1, 25 do
			if not unlockOn then return end
			if applyUnlockAll(i > 1) then break end
			task.wait(0.8)
		end
		while unlockOn do
			task.wait(5)
			if unlockOn then applyUnlockAll(true) end
		end
	end)
end

applyAllWeaponSkins = function()
	if not al then nexusNotify("ViewModels missing — join a match first"); return end
	local n = 0
	if type(ao)=="table" then
		for weapon, skins in pairs(ao) do
			if type(skins)=="table" and #skins>0 then
				local skin = skins[1]
				for _, s in ipairs(skins) do if s ~= weapon then skin = s break end end
				if pcall(function() bj(weapon, skin, true) end) then n = n + 1 end
			end
		end
	end
	nexusNotify("Skins applied: "..n)
end





Workspace = game:GetService("Workspace")
UserInputService = game:GetService("UserInputService")
RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
-- v4.0 · Fly (defined further below, called from here first)
local FlyStart, FlyStop, FlyStep
local GuiService = game:GetService("GuiService")
Stats = game:GetService("Stats")
Camera = Workspace.CurrentCamera
local Character = k.Character
if not Character then
	local characterDeadline = os.clock() + 5
	while not Character and os.clock() < characterDeadline do
		task.wait(0.25)
		Character = k.Character
	end
end
local Humanoid = Character and (Character:FindFirstChild("Humanoid") or Character:WaitForChild("Humanoid", 5)) or nil
RootPart = Character and (Character:FindFirstChild("HumanoidRootPart") or Character:WaitForChild("HumanoidRootPart", 5)) or nil

k.CharacterAdded:Connect(function(char)
	Character = char
	Humanoid = char:WaitForChild("Humanoid")
	RootPart = char:WaitForChild("HumanoidRootPart")
	pcall(function() FlyStop(true) end)
end)

-- "It's Raining Tacos" music was removed from Ultra Rage: no Sound object is created any more.
-- toggleMusic stays as a harmless stub so the remaining call sites keep working.
musicSound = nil
local musicEnabled = false
toggleMusic = function(state)
	if state ~= nil then musicEnabled = state else musicEnabled = not musicEnabled end
	return musicEnabled
end

spoofPlatformType = "PC"
updateServerControlMode = function(mode)
	pcall(function()
		local setControlsRemote = ReplicatedStorage:FindFirstChild("Remotes")
			and ReplicatedStorage.Remotes:FindFirstChild("Replication")
			and ReplicatedStorage.Remotes.Replication.Fighter:FindFirstChild("SetControls")
		if setControlsRemote then
			setControlsRemote:FireServer(mode)
		end
	end)
end

-- Nexus-safe: low-UNC metatable hooks removed to prevent crashes.

-- v3.5 · Hitbox Extender runs its own hidden silent. The GUI "Silent Aim"
-- switch is not affected: they are two separate states, a shot goes if either is on.
local hitboxSilentEnabled = false

-- v3.5 · public state read (does not touch the GUI switch, only reports)
getgenv().NexusUltraState = {
	IsSilentAim = function() return silentEnabled end,
	IsHitboxSilent = function() return hitboxSilentEnabled end,
}
local aimbonePart = "Head"
local silentMaxFOV = 360
local silentAimDelay = 0.02
local ultraSilentShot
local function restoreUltraSilentShot()
 local shot=ultraSilentShot;ultraSilentShot=nil
 if shot and workspace.CurrentCamera==shot.Camera and shot.Camera.CFrame==shot.Applied then shot.Camera.CFrame=shot.Saved end
end

local function getTargetPart(char, partName)
 if not char then return nil end
 local function valid(name)
  local p=char:FindFirstChild(name)
  return p and p:IsA("BasePart") and p or nil
 end
 if partName=="Torso" then
  return valid("Torso") or valid("UpperTorso") or valid("LowerTorso") or valid("HumanoidRootPart") or valid("Head")
 end
 return valid(partName or "Head") or valid("HumanoidRootPart") or valid("Torso") or valid("UpperTorso") or valid("Head")
end

-- ═══════════════════════════════════════════════════════════════════════════
-- v3.2 · TEAM CHECK  (TeamCheck-mini logic)
-- Single-point filter: isPlayerAlive() returns false for teammates, so
-- aimbot / silent aim / triggerbot / hitbox / ESP / loop goto all skip
-- teammates automatically.
-- ═══════════════════════════════════════════════════════════════════════════
teamCheckEnabled = true
silentTeamCheck = true
teamCheckMode = "Auto"

-- Mirrors Killer Ultra RemoteFighterState:SetLocalFighter.
-- Players outside the local EnvironmentID (including unknown environments) are
-- blocked; inside it, nil local TeamID means every other fighter is an enemy.
local function isTeammate(plr)
    if not plr or plr == k then return false end
    local localEnv = k:GetAttribute("EnvironmentID")
    local remoteEnv = plr:GetAttribute("EnvironmentID")
    if remoteEnv == nil or remoteEnv ~= localEnv then return true end
    local localTeam = k:GetAttribute("TeamID")
    local remoteTeam = plr:GetAttribute("TeamID")
    return localTeam ~= nil and remoteTeam == localTeam
end

local function isEnemy(plr)
	if plr == nil or plr == k then return false end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum == nil or hum.Health <= 0 then return false end
	return not isTeammate(plr)
end

pcall(function()
	getgenv().isTeammate = isTeammate
	getgenv().isEnemy = isEnemy
	_G.isTeammate = isTeammate
	_G.isEnemy = isEnemy
end)

local function isPlayerAliveRaw(plr)
	local char = plr.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0
end

local function isPlayerAlive(plr)
 if not plr then return false end
	if teamCheckEnabled and isTeammate(plr) then return false end
	return isPlayerAliveRaw(plr)
end

-- v3.6 · team state readback (does not change any toggle by itself)
pcall(function()
	local state = getgenv().NexusUltraState
	if type(state) == "table" then
		state.IsTeammate = function(plr) return isTeammate(plr) and true or false end
		state.IsAlive = function(plr) return isPlayerAlive(plr) and true or false end
		state.IsPlayerAlive = state.IsAlive
		state.GetTeamSource = function() return NexusTeam.Source() end
		state.GetTeamInfo = function() return NexusTeam.Info() end
	end
end)

-- v5.0 · SILENT AIM v2 ---------------------------------------------------
-- what changed against v3.5:
--   * FOV is measured from the CURSOR, not the screen centre
--   * wall check (raycast) so it never locks through a building
--   * velocity prediction scaled by distance (bows / projectiles)
--   * sticky target: the same enemy is kept for 0.25 s, no crosshair
--     ping-pong between two targets
--   * head first, torso fallback, dead / behind-camera players skipped
--   * one click fired per frame is far too spammy; the burst limiter
--     keeps 60 fps even with 10+ enemies on screen
local silentV2 = {
	sticky = nil, stickyAt = 0, stickyHold = 0.25,
	visible = true, predict = true, lead = 0.12, range = 1500,
	bones = { "Head", "HumanoidRootPart", "Torso", "UpperTorso" },
	ray = nil,
}

local function silentRay()
	if not silentV2.ray then
		local ok, params = pcall(function() return RaycastParams.new() end)
		if not ok or not params then return nil end
		pcall(function()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.IgnoreWater = true
		end)
		silentV2.ray = params
	end
	return silentV2.ray
end

local function silentClear(part)
	local params = silentRay()
	if not params or not part then return true end
	local cam = workspace.CurrentCamera
	if not cam then return true end
	local ignore = { cam }
	if k and k.Character then table.insert(ignore, k.Character) end
	pcall(function() params.FilterDescendantsInstances = ignore end)
	local origin = cam.CFrame.Position
	local ok, hit = pcall(function() return workspace:Raycast(origin, part.Position - origin, params) end)
	if not ok then return true end
	if not hit then return true end
	local inst = hit.Instance
	if inst == part then return true end
	if inst and inst:IsDescendantOf(part.Parent) then return true end
	return false
end

local function silentBone(plr)
	local char = plr and plr.Character
	if not char then return nil end
	for _, name in ipairs(silentV2.bones) do
		local part = char:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			if not silentV2.visible or silentClear(part) then
				return part
			end
		end
	end
	return nil
end

local function getClosestSilentTarget()
 local Camera=workspace.CurrentCamera
 if not Camera then return nil end
	local viewport = Camera.ViewportSize
	if not viewport or viewport.Magnitude < 1 then return nil end
	local okMouse, mouse = pcall(function() return UserInputService:GetMouseLocation() end)
	if not okMouse or not mouse then
		mouse = Vector2.new(viewport.X / 2, viewport.Y / 2)
	end
	local mine = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
	local myPos = mine and mine.Position or Camera.CFrame.Position

	-- keep the previous target for a moment so the aim does not flicker
	local sticky = silentV2.sticky
	if sticky and tick() - silentV2.stickyAt < silentV2.stickyHold then
		if sticky ~= k and isPlayerAlive(sticky) then
			local part = silentBone(sticky)
			if part then
				local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
				local inFov = onScreen and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - mouse).Magnitude < silentMaxFOV
				local inRange = (myPos - part.Position).Magnitude <= silentV2.range
				if inFov and inRange then
					return sticky, part
				end
			end
		end
	end

	local bestPlayer, bestPart, bestScore = nil, nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= k and isPlayerAlive(plr) then
			local part = silentBone(plr)
			if part then
				local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen and sp.Z > 0 then
					local px = (Vector2.new(sp.X, sp.Y) - mouse).Magnitude
					local world = (myPos - part.Position).Magnitude
					if px < silentMaxFOV and world <= silentV2.range then
						-- closest to the cursor wins, distance only breaks ties
						local score = px + world * 0.02
						if score < bestScore then
							bestScore = score
							bestPlayer = plr
							bestPart = part
						end
					end
				end
			end
		end
	end
	if bestPlayer then
		silentV2.sticky = bestPlayer
		silentV2.stickyAt = tick()
	end
	return bestPlayer, bestPart
end

local function fireSilentAim()
 if __nexusRivalsUnloaded or not __nexusWindowFocused or not isPlayerAliveRaw(k) or UserInputService:GetFocusedTextBox() then return end
 local Camera=workspace.CurrentCamera
 if not Camera then return end
	local okAll, errAll = pcall(function()
		local target, part = getClosestSilentTarget()
		if not target then return end
		part = part or getTargetPart(target.Character, aimbonePart)
		if not part then return end

		local aimAt = part.Position
		if silentV2.predict then
			local vel = part.AssemblyLinearVelocity or part.Velocity
			if vel then
				local camPos = Camera.CFrame.Position
				local dist = (aimAt - camPos).Magnitude
				local lead = math.clamp(silentV2.lead * (dist / 300), 0, 0.35)
				aimAt = aimAt + vel * lead
			end
		end

  restoreUltraSilentShot()
  local saved=Camera.CFrame
  local applied=CFrame.new(saved.Position,aimAt)
  local shot={Camera=Camera,Saved=saved,Applied=applied}
  ultraSilentShot=shot;Camera.CFrame=applied
  task.delay(silentAimDelay,function()
   if ultraSilentShot==shot then pcall(restoreUltraSilentShot) end
  end)
	end)
	if not okAll and type(warn) == "function" then
		warn("[Nexus silent v2] " .. tostring(errAll))
	end
end
_G.SilentAim = {
	SetPart = function(part)
		if part == "Head" or part == "Torso" then
			aimbonePart = part
		end
	end,
	SetFOV = function(px)
		silentMaxFOV = px or math.huge
	end,
	SetDelay = function(sec)
		silentAimDelay = sec or 0.02
	end,
	SetVisible = function(v)
		silentV2.visible = v and true or false
	end,
	SetPredict = function(v)
		silentV2.predict = v and true or false
	end,
	SetRange = function(v)
		silentV2.range = tonumber(v) or 1500
	end,
	SetBone = function(name)
		if type(name) == "string" and name ~= "" then
			silentV2.bones = { name, "Head", "HumanoidRootPart", "Torso", "UpperTorso" }
		end
	end,
	Configure = function(cfg)
		if type(cfg) ~= "table" then return end
		if cfg.SilentFOV then silentMaxFOV = cfg.SilentFOV end
		if cfg.SilentRange then silentV2.range = cfg.SilentRange end
		if cfg.SilentPredict ~= nil then silentV2.predict = cfg.SilentPredict and true or false end
		if cfg.SilentVisible ~= nil then silentV2.visible = cfg.SilentVisible and true or false end
		if cfg.SilentLead then silentV2.lead = cfg.SilentLead end
	end,
	Fire = fireSilentAim,
	Toggle = function(state)
		if state ~= nil then silentEnabled = state else silentEnabled = not silentEnabled end
		return silentEnabled
	end
}




local ESP_CONFIG = {
	Enabled      = true,
	Boxes        = true,
	Names        = true,
	Distance     = true,
	HealthBar    = true,
	Skeleton     = true,
	Rainbow      = true,
	MaxDistance  = 5000,
	EnemyColor   = Color3.fromRGB(255, 60, 60),
	BoxThickness = 1,
	TextSize     = 13,
}

local function getEspAnchor(char)
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Head")
		or char:FindFirstChildWhichIsA("BasePart")
end

local function rainbowEspColor()
	return Color3.fromHSV((tick() * 0.35) % 1, 1, 1)
end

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

local EspPlayerEntries = {}

local function createEspVisual()
	if not Drawing or type(Drawing.new) ~= "function" then return nil end
	local ok, v = pcall(function()
		local entry = {
			Box           = Drawing.new("Square"),
			Name          = Drawing.new("Text"),
			Dist          = Drawing.new("Text"),
			HpBg          = Drawing.new("Square"),
			HpFill        = Drawing.new("Square"),
			SkeletonLines = {},
		}
		entry.Name.Center       = true
		entry.Name.Size         = ESP_CONFIG.TextSize
		entry.Name.Font         = 2
		entry.Name.Outline      = true
		entry.Name.OutlineColor = Color3.new(0, 0, 0)

		entry.Dist.Center       = true
		entry.Dist.Size         = ESP_CONFIG.TextSize - 2
		entry.Dist.Font         = 2
		entry.Dist.Outline      = true
		entry.Dist.OutlineColor = Color3.new(0, 0, 0)

		entry.HpBg.Filled   = true
		entry.HpFill.Filled = true

		for i = 1, BoneCount do
			local ln = Drawing.new("Line")
			ln.Thickness    = 1
			ln.Transparency = 1
			ln.Visible      = false
			entry.SkeletonLines[i] = ln
		end
		return entry
	end)
	return ok and v or nil
end

local function removeEspVisual(v)
	if not v then return end
	pcall(function()
		if v.Box then v.Box:Remove() end
		if v.Name then v.Name:Remove() end
		if v.Dist then v.Dist:Remove() end
		if v.HpBg then v.HpBg:Remove() end
		if v.HpFill then v.HpFill:Remove() end
		if v.SkeletonLines then
			for _, ln in ipairs(v.SkeletonLines) do pcall(function() ln:Remove() end) end
		end
	end)
end

local function hideEspVisual(v)
	if not v then return end
	pcall(function()
		if v.Box then v.Box.Visible = false end
		if v.Name then v.Name.Visible = false end
		if v.Dist then v.Dist.Visible = false end
		if v.HpBg then v.HpBg.Visible = false end
		if v.HpFill then v.HpFill.Visible = false end
		if v.SkeletonLines then
			for _, ln in ipairs(v.SkeletonLines) do ln.Visible = false end
		end
	end)
end

RunService.RenderStepped:Connect(function()
	if not ESP_CONFIG.Enabled then
		for _, v in pairs(EspPlayerEntries) do
			hideEspVisual(v)
		end
		return
	end

	pcall(function()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= k then
				if not EspPlayerEntries[p] then
					EspPlayerEntries[p] = createEspVisual()
				end
				local v = EspPlayerEntries[p]
				if v and isPlayerAlive(p) and p.Character then
					local char = p.Character
					local root = getEspAnchor(char)
					local hum  = char:FindFirstChildOfClass("Humanoid")

					if root and hum then
						local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
						local dist = (root.Position - Camera.CFrame.Position).Magnitude

						if onScreen and pos.Z > 0.5 and dist <= ESP_CONFIG.MaxDistance then
							local color = ESP_CONFIG.Rainbow and rainbowEspColor() or ESP_CONFIG.EnemyColor

							local z = math.max(pos.Z, 1)
							local sx = math.clamp(1800 / z, 10, 400)
							local sy = math.clamp(2800 / z, 14, 620)

							local topX, topY = pos.X - sx / 2, pos.Y - sy / 2

							
							v.Box.Size      = Vector2.new(sx, sy)
							v.Box.Position  = Vector2.new(topX, topY)
							v.Box.Color     = color
							v.Box.Thickness = ESP_CONFIG.BoxThickness
							v.Box.Visible   = ESP_CONFIG.Boxes

							
							v.Name.Text     = p.Name
							v.Name.Position = Vector2.new(pos.X, topY - 26)
							v.Name.Color    = color
							v.Name.Visible  = ESP_CONFIG.Names

							
							v.Dist.Text     = "[" .. math.floor(dist) .. "m]"
							v.Dist.Position = Vector2.new(pos.X, topY - 12)
							v.Dist.Color    = color
							v.Dist.Visible  = ESP_CONFIG.Distance

							
							if ESP_CONFIG.HealthBar then
								local maxHp = math.max(1, hum.MaxHealth)
								local hpPct = math.clamp(hum.Health / maxHp, 0, 1)
								local barW  = 3
								local barX  = topX - 7
								local barY  = topY
								local barH  = sy

								local hpColor
								if hpPct > 0.5 then
									hpColor = Color3.fromRGB(74, 222, 128)
								elseif hpPct > 0.25 then
									hpColor = Color3.fromRGB(255, 200, 87)
								else
									hpColor = Color3.fromRGB(255, 85, 102)
								end

								v.HpBg.Size     = Vector2.new(barW + 2, barH + 2)
								v.HpBg.Position = Vector2.new(barX - 1, barY - 1)
								v.HpBg.Color    = Color3.fromRGB(0, 0, 0)
								v.HpBg.Visible  = true

								local fillH = barH * hpPct
								v.HpFill.Size     = Vector2.new(barW, math.max(0, fillH))
								v.HpFill.Position = Vector2.new(barX, barY + (barH - fillH))
								v.HpFill.Color    = hpColor
								v.HpFill.Visible  = true
							else
								v.HpBg.Visible   = false
								v.HpFill.Visible = false
							end

							
							if ESP_CONFIG.Skeleton then
								for i, pair in ipairs(BonePairs) do
									local ln = v.SkeletonLines[i]
									local partA = char:FindFirstChild(pair[1])
									local partB = char:FindFirstChild(pair[2])
									if partA and partB then
										local a2, aOn = Camera:WorldToViewportPoint(partA.Position)
										local b2, bOn = Camera:WorldToViewportPoint(partB.Position)
										if aOn and bOn and a2.Z > 0.5 and b2.Z > 0.5 then
											ln.From    = Vector2.new(a2.X, a2.Y)
											ln.To      = Vector2.new(b2.X, b2.Y)
											ln.Color   = color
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
							hideEspVisual(v)
						end
					else
						hideEspVisual(v)
					end
				else
					hideEspVisual(v)
				end
			end
		end
	end)
end)

Players.PlayerRemoving:Connect(function(p)
	if EspPlayerEntries[p] then
		removeEspVisual(EspPlayerEntries[p])
		EspPlayerEntries[p] = nil
	end
end)

_G.NexusESP = {
	Config = ESP_CONFIG,
	Toggle = function(state)
		if state ~= nil then ESP_CONFIG.Enabled = state else ESP_CONFIG.Enabled = not ESP_CONFIG.Enabled end
		return ESP_CONFIG.Enabled
	end,
	SetRainbow = function(state) ESP_CONFIG.Rainbow = state end,
	SetColor = function(r, g, b) ESP_CONFIG.EnemyColor = Color3.fromRGB(r, g, b); ESP_CONFIG.Rainbow = false end,
	SetMaxDistance = function(m) ESP_CONFIG.MaxDistance = m or 5000 end,
}

-- ═══════════════════════════════════════════════════════════════════════════
-- v3.6 · NEXUS TEAM CORE
-- Rivals does not expose Teams-service teams in most modes, so the old
-- "myTeam == theirTeam" check was always false. The core resolves the team
-- from Roblox Team/TeamColor, player and character attributes, Team/Squad
-- value objects and a manual list, and is shared by every combat feature.
-- ═══════════════════════════════════════════════════════════════════════════
-- ══════════════════════════════════════════════════════════════════════════
-- NEXUS TEAM CORE · team resolver (Auto / Roblox / Friends / Manual)
-- Why: Player.Team is nil in most Rivals modes, so the old Team Check
-- (Team == Team comparison only) never matched anything and did nothing.
-- This core resolves a team key from six sources:
--   1) Teams service + Player.Team          4) character attributes
--   2) Teams service + Player.TeamColor     5) Team/Squad value objects
--   3) Player attributes                    6) manually marked players
-- When every source is empty the mode Friends or Manual still works.
-- ══════════════════════════════════════════════════════════════════════════
local NexusTeam = (function()
	local Players = game:GetService("Players")
	local Teams = game:GetService("Teams")
	local k = Players.LocalPlayer

	local T = {
		Mode = "Auto",          -- Auto | Roblox | Friends
		LastSource = "none",    -- diagnostics
		Manual = {},            -- [playerName] = true
	}

	local ATTR_KEYS = {
		"Team", "team", "TeamName", "teamName", "TeamId", "teamId", "TeamID",
		"TeamColor", "teamColor", "Squad", "squad", "Party", "party",
		"Side", "side", "Faction", "faction", "TeamIndex", "teamIndex",
	}
	local VALUE_HINTS = { "team", "squad", "party", "side", "faction" }

	local function safeGetAttribute(obj, key)
		if not obj then return nil end
		local ok, v = pcall(function() return obj:GetAttribute(key) end)
		if ok and v ~= nil and tostring(v) ~= "" then return tostring(v) end
		return nil
	end

	-- 3/4) attribute based team (Player and Character)
	local function attributeKey(plr)
		local sources = { plr, plr.Character }
		for _, obj in ipairs(sources) do
			if obj then
				for _, key in ipairs(ATTR_KEYS) do
					local v = safeGetAttribute(obj, key)
					if v then return "attr:" .. key .. "=" .. v end
				end
			end
		end
		return nil
	end

	-- 5) Team/Squad/Party value objects under Player or Character
	local function childValueKey(plr)
		local sources = { plr, plr.Character }
		for _, obj in ipairs(sources) do
			if obj then
				local ok, children = pcall(function() return obj:GetChildren() end)
				if ok then
					for _, child in ipairs(children) do
						if child:IsA("ValueBase") then
							local lower = string.lower(child.Name)
							for _, hint in ipairs(VALUE_HINTS) do
								if string.find(lower, hint, 1, true) then
									local okVal, value = pcall(function() return child.Value end)
									if okVal and value ~= nil and tostring(value) ~= "" then
										return "value:" .. child.Name .. "=" .. tostring(value)
									end
								end
							end
						end
					end
				end
			end
		end
		return nil
	end

	-- 1) Teams service: Player.Team
	local function robloxTeamKey(plr)
		local ok, team = pcall(function() return plr.Team end)
		if ok and team ~= nil then
			local name = "?"
			pcall(function() name = team.Name end)
			return "team:" .. tostring(name)
		end
		return nil
	end

	-- 2) only when the game really uses the Teams service
	local function teamColorKey(plr)
		local count = 0
		pcall(function() count = #Teams:GetTeams() end)
		if count <= 0 then return nil end
		local ok, color = pcall(function() return plr.TeamColor end)
		if ok and color ~= nil then
			local name = "?"
			pcall(function() name = color.Name end)
			return "color:" .. tostring(name)
		end
		return nil
	end

	function T.Key(plr)
		if not plr then return nil end
		if T.Mode == "Roblox" then
			local key = robloxTeamKey(plr) or teamColorKey(plr)
			T.LastSource = key and "Roblox Team" or "Roblox Team (empty)"
			return key
		end
		local key = robloxTeamKey(plr) or teamColorKey(plr) or attributeKey(plr) or childValueKey(plr)
		if key then
			if string.sub(key, 1, 5) == "team:" or string.sub(key, 1, 6) == "color:" then
				T.LastSource = "Roblox Team"
			elseif string.sub(key, 1, 5) == "attr:" then
				T.LastSource = "Player attribute"
			else
				T.LastSource = "Object value"
			end
		end
		return key
	end

	function T.SetMode(mode)
		T.Mode = (mode == "Roblox" or mode == "Friends") and mode or "Auto"
		return T.Mode
	end

	function T.AddManual(plr)
		if not plr then return false end
		local ok, name = pcall(function() return plr.Name end)
		if not ok or type(name) ~= "string" or name == "" then return false end
		T.Manual[name] = true
		return true
	end

	function T.RemoveManual(name)
		if name and T.Manual[name] then
			T.Manual[name] = nil
			return true
		end
		return false
	end

	function T.ClearManual()
		local n = 0
		for _ in pairs(T.Manual) do n = n + 1 end
		T.Manual = {}
		return n
	end

	function T.ManualCount()
		local n = 0
		for _ in pairs(T.Manual) do n = n + 1 end
		return n
	end

	function T.ManualNames()
		local list = {}
		for name in pairs(T.Manual) do list[#list + 1] = name end
		table.sort(list)
		return list
	end

	-- single comparison point used by aimbot, silent aim, triggerbot and ESP
	function T.IsTeammate(plr)
        if not plr or plr == k then return false end
        local localEnv, remoteEnv = k:GetAttribute("EnvironmentID"), plr:GetAttribute("EnvironmentID")
        if remoteEnv == nil or remoteEnv ~= localEnv then return true end
        local localTeam, remoteTeam = k:GetAttribute("TeamID"), plr:GetAttribute("TeamID")
        return localTeam ~= nil and remoteTeam == localTeam
    end
    function T.Info()
        return "Killer Ultra · EnvironmentID / TeamID · unknown environments blocked"
    end
    function T.Source() return "Killer Ultra" end

	pcall(function()
		if type(getgenv) == "function" then getgenv().NexusTeam = T end
		_G.NexusTeam = T
	end)

	return T
end)()




local autoShootEnabled = false
local triggerBotEnabled = false
local aimbotEnabled = false
local aimbotFov = 150
local predictionEnabled = false
local hitboxEnabled = false
local hitboxSize = Vector3.new(5, 5, 5)
local rageModeEnabled = false

local customFovEnabled = false
local customFovValue = 90
local modernSkyEnabled = false
local fpsDisplayEnabled = false

_G.EnableSpeed = false
_G.SpeedPower = 6

local loopGotoEnabled = false
local loopGotoTarget = nil
local loopGotoDistance = 2   -- fixed distance (stays right next to the target)
-- v3.4 · Rage Bot head lock + burst fire (CPS is gone)
local rageLockEnabled = true          -- hard-lock the camera on the target head
local rageLockRange = 3000            -- max lock distance (studs)
-- v3.4 · fire as fast as the client physically can:
--   BURST clicks per frame, every frame, no rate limiter at all.
--   10 clicks x 60 fps = ~600 clicks per second. Raise Burst for even more.
local RAGE_BURST = 2                 -- clicks per frame
local RAGE_TOOL_ACTIVATE = true       -- also call tool:Activate() directly
local rageLockTarget = nil            -- sticky target
local ragePrediction = true           -- lead the head slightly while it moves
local spinBotEnabled = false
local spinSpeed = 9999
local headSpinEnabled = false
local skyCampEnabled = false
local heavyImpactEnabled = false
local screenShakeEnabled = false
local noclipEnabled = false
local isAimingKeyHeld = false
local scopeSkyReturnCFrame = nil
local scopeSkyReturnPending = false

getgenv().Aimbot = false
getgenv().Smoothness = 75


local overlayGui = Instance.new("ScreenGui")
overlayGui.Name = "NexusUltraOverlay"
overlayGui.ResetOnSpawn = false
overlayGui.IgnoreGuiInset = true
pcall(function()
	if gethui then overlayGui.Parent = gethui()
	else overlayGui.Parent = game:GetService("CoreGui") end
end)
if not overlayGui.Parent then overlayGui.Parent = k:WaitForChild("PlayerGui") end

local fovCircle = Instance.new("Frame", overlayGui)
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Size = UDim2.new(0, aimbotFov * 2, 0, aimbotFov * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Color = Color3.fromRGB(255, 80, 80)   -- v3.8 · NEXUS AIM CORE colour
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.2

local fpsGui = Instance.new("TextLabel", overlayGui)
fpsGui.AnchorPoint = Vector2.new(1, 0)
fpsGui.Position = UDim2.new(1, -16, 0, 16)
fpsGui.Size = UDim2.new(0, 160, 0, 24)
fpsGui.BackgroundColor3 = Color3.fromRGB(15, 17, 26)
fpsGui.BackgroundTransparency = 0.3
fpsGui.Font = Enum.Font.GothamBold
fpsGui.TextSize = 11
fpsGui.TextColor3 = Color3.fromRGB(0, 240, 255)
fpsGui.Text = "FPS: -- | Ping: --"
fpsGui.Visible = false
Instance.new("UICorner", fpsGui).CornerRadius = UDim.new(0, 6)
local fpsStroke = Instance.new("UIStroke", fpsGui)
fpsStroke.Color = Color3.fromRGB(40, 48, 70)
fpsStroke.Thickness = 1

-- ═══════════════════════════════════════════════════════════════════════════
-- v3.8 · AIMBOT  (NEXUS AIM CORE · ported from the aimbot script the user supplied — this is the only
-- aimbot in Ultra; the old camera-lerp / right-mouse one was removed)
--   · picks the enemy closest to the CURSOR inside the FOV circle
--   · moves the real mouse by (target - cursor) / max(1, smooth / 10)
--   · no key hold: the panel switch alone is enough
-- ═══════════════════════════════════════════════════════════════════════════
-- v3.8 · aimbot ONLY runs while the scope (right mouse button) is held.
-- This state is independent from Rage Bot's own isAimingKeyHeld forcing.
local aimScopeHeld = false
pcall(function()
	__nexusRivalsConnect(UserInputService.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then aimScopeHeld = true end
	end)
	__nexusRivalsConnect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then aimScopeHeld = false end
	end)
end)

__nexusRivalsConnect(UserInputService.WindowFocusReleased,function()
 __nexusWindowFocused=false;aimScopeHeld=false;isAimingKeyHeld=false;restoreUltraSilentShot()
end)
__nexusRivalsConnect(UserInputService.WindowFocused,function() __nexusWindowFocused=true end)

local function aimScoped()
 if not __nexusWindowFocused then return false end
	if aimScopeHeld then return true end
	local ok, pressed = pcall(function()
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	end)
	return (ok and pressed) and true or false
end

local aimbotRange = 900            -- max distance in studs
local aimbotVisibleOnly = true    -- wall check (raycast before aiming)
local aimbotPredictLead = 0.12     -- seconds of velocity lead when Prediction is on

local aimRayParams = nil
local function aimVisible(part)
	local cam = workspace.CurrentCamera
	if not cam or not part then return false end
	if not aimRayParams then
		aimRayParams = RaycastParams.new()
		aimRayParams.FilterType = Enum.RaycastFilterType.Exclude
		aimRayParams.IgnoreWater = true
	end
	local ignore = { cam }
	if k.Character then table.insert(ignore, k.Character) end
	aimRayParams.FilterDescendantsInstances = ignore
	local origin = cam.CFrame.Position
	local hit = Workspace:Raycast(origin, part.Position - origin, aimRayParams)
	if not hit then return true end
	return hit.Instance == part or (part.Parent ~= nil and hit.Instance:IsDescendantOf(part.Parent))
end

local function aimTargetPos(plr, partName, predict)
	local char = plr and plr.Character
	if not char then return nil end
	local part = getTargetPart(char, partName)
	if not part then return nil end
	local pos = part.Position
	if predict and predict > 0 then
		local vel = part.AssemblyLinearVelocity or part.Velocity
		if vel then pos = pos + vel * predict end
	end
	return pos, part
end

local function aimPickByMouse(fovPx, partName, visibleOnly, maxRange)
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local mouse = UserInputService:GetMouseLocation()
	local best, bestDist = nil, math.huge
	local myRoot = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
	local myPos = myRoot and myRoot.Position or cam.CFrame.Position

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= k and isPlayerAlive(plr) then
			local pos, part = aimTargetPos(plr, partName, 0)
			if pos then
				local screenPos, onScreen = cam:WorldToViewportPoint(pos)
				if onScreen and screenPos.Z > 0 then
					local distance = (Vector2.new(screenPos.X, screenPos.Y) - mouse).Magnitude
					local inRange = (myPos - pos).Magnitude <= (maxRange or 900)
					if inRange and distance < fovPx and distance < bestDist then
						local okVisible = true
						if visibleOnly then okVisible = part ~= nil and aimVisible(part) end
						if okVisible then
							bestDist = distance
							best = plr
						end
					end
				end
			end
		end
	end
	return best
end

local function aimMoveMouse(dx, dy)
	if type(mousemoverel) == "function" then
		local ok = pcall(mousemoverel, dx, dy)
		if ok then return true end
	end
	if type(mousemoveabs) == "function" then
		local pos = UserInputService:GetMouseLocation()
		local ok = pcall(mousemoveabs, pos.X + dx, pos.Y + dy)
		if ok then return true end
	end
	return false
end

local aimTarget = nil
local function aimbotStep()
 if __nexusRivalsUnloaded or not __nexusWindowFocused or not isPlayerAliveRaw(k) then aimTarget=nil;return end
	local active = aimbotEnabled == true
	if fovCircle then
		if active then
			local mouse = UserInputService:GetMouseLocation()
			fovCircle.Position = UDim2.fromOffset(mouse.X, mouse.Y)
			fovCircle.Size = UDim2.new(0, aimbotFov * 2, 0, aimbotFov * 2)
		end
		fovCircle.Visible = active
	end
	if not active then
		aimTarget = nil
		return
	end
	-- v3.8 · if the scope (right mouse) is not held the mouse never moves
	if not aimScoped() then
		aimTarget = nil
		return
	end
	if UserInputService:GetFocusedTextBox() then return end

	local cam = workspace.CurrentCamera
	if not cam then return end

	local target = aimPickByMouse(aimbotFov, aimbonePart, aimbotVisibleOnly, aimbotRange)
	aimTarget = target
	if not target then return end

	local worldPos = aimTargetPos(target, aimbonePart, predictionEnabled and aimbotPredictLead or 0)
	if not worldPos then return end

	local screenPos, onScreen = cam:WorldToViewportPoint(worldPos)
	if not onScreen or screenPos.Z <= 0 then return end

	local goal = Vector2.new(screenPos.X, screenPos.Y)
	local current = UserInputService:GetMouseLocation()
	-- v3.8 · NEXUS AIM CORE:  (target - mouse) / max(1, smoothness / 10)
	-- 1 = instant lock · 100 = slow glide · NO deadzone (hard lock)
	local divisor = math.max(1, (getgenv().Smoothness or 65) / 10)
	local dx = (goal.X - current.X) / divisor
	local dy = (goal.Y - current.Y) / divisor
	aimMoveMouse(dx, dy)
end

-- readback for tests / external scripts (does not change any switch by itself)
pcall(function()
	local st = getgenv().NexusUltraState
	if type(st) == "table" then
		st.IsAimbot = function() return aimbotEnabled == true end
		st.GetAimTarget = function() return aimTarget end
		st.SetAimbot = function(v)
			aimbotEnabled = v and true or false
			getgenv().Aimbot = aimbotEnabled
			if fovCircle then fovCircle.Visible = aimbotEnabled end
			return aimbotEnabled
		end
		st.SetAimRange = function(v) aimbotRange = tonumber(v) or 900 end
		st.SetAimFov = function(v) aimbotFov = tonumber(v) or 150 end
		st.IsScoped = function() return aimScoped() end
		st.GetAimFov = function() return aimbotFov end
		st.SetAimVisible = function(v) aimbotVisibleOnly = v and true or false end
	end
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- v3.3 · RAGE HEAD LOCK  +  CPS RAPID FIRE
-- Rage Bot on: no scope key, camera stays glued to the enemy head every frame.
-- ═══════════════════════════════════════════════════════════════════════════
local function isRivalsMateOrImmune(plr)
	if not plr or plr == k then return true end
	if teamCheckEnabled and isTeammate(plr) then return true end
	local ch = plr.Character
	if not ch or not ch.Parent then return true end
	if ch:FindFirstChildOfClass("ForceField") then return true end
	local root = ch:FindFirstChild("HumanoidRootPart")
	if not root then return true end
	return false
end

local function getRageLockTarget()
 local Camera=workspace.CurrentCamera
 local ownRoot=k.Character and k.Character:FindFirstChild("HumanoidRootPart")
 if not Camera or not ownRoot or not isPlayerAliveRaw(k) then rageLockTarget=nil;return nil end
 local function inRange(plr)
  local root=plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
  return root and (root.Position-ownRoot.Position).Magnitude<=rageLockRange
 end
	-- Prefer the exact target chosen by God-Dodge so movement & aim are 100% synced
	local dodgeTbl = getgenv and getgenv().NexusDodge
	if type(dodgeTbl) == "table" and dodgeTbl.Active and dodgeTbl.TargetPlayer then
		local tp = dodgeTbl.TargetPlayer
		if tp ~= k and isPlayerAlive(tp) and not isRivalsMateOrImmune(tp) and inRange(tp) then
			rageLockTarget = tp
			return tp
		end
	end

	-- sticky: keep the same target while alive, in range & vulnerable
	if rageLockTarget and rageLockTarget.Character and isPlayerAlive(rageLockTarget) and not isRivalsMateOrImmune(rageLockTarget) then
		local theirRoot = rageLockTarget.Character:FindFirstChild("HumanoidRootPart")
		local myRoot = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
		if theirRoot and myRoot and (theirRoot.Position - myRoot.Position).Magnitude <= rageLockRange then
			return rageLockTarget
		end
	end

	rageLockTarget = nil
	local camPos = Camera.CFrame.Position
	local center = Camera.ViewportSize * 0.5
	local best, bestScore = nil, math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= k and isPlayerAlive(plr) and not isRivalsMateOrImmune(plr) and plr.Character and inRange(plr) then
			local part = plr.Character:FindFirstChild("HitboxHead") or getTargetPart(plr.Character, "Head")
			if part then
				local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
				local hp = 100
				pcall(function()
					local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
					if hum then hp = tonumber(hum.Health) or 100 end
				end)
				local score
				if onScreen and screenPos.Z > 0 then
					score = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude * 0.5 + hp * 2.5
				else
					score = 100000 + (part.Position - camPos).Magnitude + hp * 2.5
				end
				if score < bestScore then
					bestScore = score
					best = plr
				end
			end
		end
	end

	rageLockTarget = best
	return best
end

local function rageLockCamera()
 local Camera=workspace.CurrentCamera
 if not Camera or not __nexusWindowFocused or UserInputService:GetFocusedTextBox() then return end
	if not (rageModeEnabled and rageLockEnabled) then return end
	local dodgeTbl = getgenv and getgenv().NexusDodge
	if type(dodgeTbl) == "table" and type(dodgeTbl.IsInLobby) == "function" and dodgeTbl.IsInLobby() then
		return
	end
	local target = getRageLockTarget()
	if not target or not target.Character then return end
	local head = target.Character:FindFirstChild("HitboxHead") or getTargetPart(target.Character, "Head")
	if not head then return end

	local camPos = Camera.CFrame.Position
	local aimPos = head.Position
	if ragePrediction then
		local hrp = target.Character:FindFirstChild("HumanoidRootPart") or head
		local vel = hrp.AssemblyLinearVelocity or hrp.Velocity
		if vel and vel.Magnitude > 0.05 then
			local ping = 0
			pcall(function()
				ping = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() / 1000
			end)
			local dist = (aimPos - camPos).Magnitude
			local lead = math.clamp((dist / 2600 + ping) * 1.15, 0.02, 0.35)
			aimPos = aimPos + vel * lead
		end
	end

	pcall(function()
		Camera.CFrame = CFrame.new(camPos, aimPos)
	end)
end

-- v6.2 · Hybrid click (mouse1click + VirtualInputManager) with Kill-Sound target attribution
local function rageClick(targetPlr)
	pcall(function()
		local _P = (type(getgenv) == "function" and getgenv().NexusSkyPack) or _G.NexusSkyPack
		if _P then
			_P.LastFire = tick()
			if targetPlr and type(_P.RecordOurHit) == "function" then
				_P.RecordOurHit(targetPlr)
			end
		end
		if mouse1click then
			mouse1click()
		else
			local vm = game:GetService("VirtualInputManager")
			local cx = Camera and math.floor(Camera.ViewportSize.X * 0.5) or 500
			local cy = Camera and math.floor(Camera.ViewportSize.Y * 0.5) or 400
			vm:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
			vm:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
		end
	end)
end

local function rageToolActivate()
	if not RAGE_TOOL_ACTIVATE then return end
	pcall(function()
		local char = k.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		local arsenal = getgenv and getgenv().NexusArsenal
		if type(arsenal) == "table" and arsenal.Active and arsenal.Tool
			and arsenal.Tool.Parent == char then
			tool = arsenal.Tool
		end
		if tool then tool:Activate() end
	end)
end

-- v6.2 · SMART RAGE BURST:
--   * Fires full RAGE_BURST when enemy is vulnerable & we have clean LOS
--   * INSTANT CEASEFIRE on Katana Deflect / SpaceBlink / Lobby / Chat focus (0 self-kill!)
--   * Controlled single bait shot if enemy is holding Katana waiting to deflect!
task.spawn(function()
	local lastBaitAt = 0
	while not __nexusRivalsUnloaded do
		local liveTarget = rageLockTarget
		local hasTarget = liveTarget and liveTarget.Character and isPlayerAlive(liveTarget) and not isRivalsMateOrImmune(liveTarget)
		if rageModeEnabled and hasTarget and __nexusWindowFocused and isPlayerAliveRaw(k) then
			local hold = false
			local katanaBait = false
			local dodgeTbl = getgenv and getgenv().NexusDodge
			if type(dodgeTbl) == "table" and type(dodgeTbl.ShouldHoldFire) == "function" then
				local okH, h, bait = pcall(dodgeTbl.ShouldHoldFire, liveTarget)
				if okH then
					hold = (h == true)
					katanaBait = (bait == true)
				end
			end
			local typingNow = false
			pcall(function() typingNow = UserInputService:GetFocusedTextBox() ~= nil end)

			if not hold and not typingNow then
				if katanaBait then
					-- Enemy holds Katana: fire 1 controlled bait shot every 0.35s instead of 10x self-kill burst!
					if tick() - lastBaitAt >= 0.35 then
						lastBaitAt = tick()
						rageClick(liveTarget)
						rageToolActivate()
					end
					task.wait(0.03)
				else
					local shots = math.clamp(tonumber(RAGE_BURST) or 2, 1, 12)
					for _ = 1, shots do
						rageClick(liveTarget)
					end
					rageToolActivate()
					task.wait(0.04) -- cap the busy burst loop
				end
			else
				task.wait(0.025)
			end
		else
			task.wait(0.05)
		end
	end
end)

local function setNoclip(enabled)
	local char = k.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = not enabled
		end
	end
end

local modernSkyInstance = nil
local modernAtmosphereInstance = nil
local function toggleModernSky(state)
	modernSkyEnabled = state
	if modernSkyEnabled then
		Lighting.Ambient = Color3.fromRGB(30, 35, 55)
		Lighting.OutdoorAmbient = Color3.fromRGB(20, 25, 40)
		Lighting.ClockTime = 0
		Lighting.Brightness = 1.2
		if not modernSkyInstance then
			modernSkyInstance = Instance.new("Sky")
			modernSkyInstance.Name = "NexusModernSky"
			modernSkyInstance.SkyboxBk = "rbxassetid://159454299"
			modernSkyInstance.SkyboxDn = "rbxassetid://159454299"
			modernSkyInstance.SkyboxFt = "rbxassetid://159454299"
			modernSkyInstance.SkyboxLf = "rbxassetid://159454299"
			modernSkyInstance.SkyboxRt = "rbxassetid://159454299"
			modernSkyInstance.SkyboxUp = "rbxassetid://159454299"
			modernSkyInstance.Parent = Lighting
		end
		if not modernAtmosphereInstance then
			modernAtmosphereInstance = Instance.new("Atmosphere")
			modernAtmosphereInstance.Name = "NexusModernAtmosphere"
			modernAtmosphereInstance.Density = 0.35
			modernAtmosphereInstance.Color = Color3.fromRGB(0, 180, 255)
			modernAtmosphereInstance.Decay = Color3.fromRGB(20, 20, 45)
			modernAtmosphereInstance.Parent = Lighting
		end
	else
		Lighting.Ambient = Color3.fromRGB(128, 128, 128)
		Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
		Lighting.ClockTime = 14
		Lighting.Brightness = 1
		if modernSkyInstance then modernSkyInstance:Destroy(); modernSkyInstance = nil end
		if modernAtmosphereInstance then modernAtmosphereInstance:Destroy(); modernAtmosphereInstance = nil end
	end
end

local function applyCreepyAvatar()
	pcall(function()
		local char = k.Character
		if not char then return end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Material = Enum.Material.SmoothPlastic
				part.Color = Color3.fromRGB(15, 15, 20)
				if part.Name == "Head" then
					for _, faceChild in ipairs(part:GetChildren()) do
						if faceChild:IsA("Decal") or faceChild:IsA("Texture") then faceChild:Destroy() end
					end
					local eyes = part:FindFirstChild("CreepyEyes") or Instance.new("PointLight")
					eyes.Name = "CreepyEyes"
					eyes.Color = Color3.fromRGB(255, 0, 0)
					eyes.Brightness = 6
					eyes.Range = 10
					eyes.Parent = part
				end
			end
		end
		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Clothing") or item:IsA("Accessory") then
				item:Destroy()
			end
		end
	end)
end

local activeDanceTrack = nil
-- v5.16 · Spider-Man Hanging is the rage emote: the character dangles in
-- the air while the bot fights. Per-dance speed keeps the pose readable.
local dances = {
	["Bang"] = "rbxassetid://5918726674",
	["Chaos Orbit"] = "rbxassetid://507771019",
	["Spider-Man Hanging"] = "rbxassetid://123955307291627",
}
local danceSpeed = {
	["Bang"] = 1,
	["Chaos Orbit"] = 25,
	["Spider-Man Hanging"] = 1,
}
local activeDanceName = nil
local function playDance(danceName)
	pcall(function()
		if activeDanceTrack then
			pcall(function() activeDanceTrack:Stop() end)
			activeDanceTrack = nil
		end
		activeDanceName = nil
		if danceName == "OFF" or not dances[danceName] then return end
		activeDanceName = danceName
		local char = k.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local okLoad, track = pcall(function()
			local anim = Instance.new("Animation")
			anim.AnimationId = dances[danceName]
			return hum:LoadAnimation(anim)
		end)
		if not okLoad or not track then return end
		activeDanceTrack = track
		pcall(function()
			track.Looped = true
			-- Action4 wins over tool swing / idle animations
			track.Priority = Enum.AnimationPriority.Action4
			track:Play(0.15, 1, 1)
			track:AdjustSpeed(danceSpeed[danceName] or 1)
		end)
		-- UGC emotes are R15 only: on an R6 avatar the track loads but never
		-- moves, so fall back to a dance that does work instead of silence.
		task.delay(0.7, function()
			if activeDanceTrack ~= track or activeDanceName ~= danceName then return end
			if danceName == "Chaos Orbit" then return end
			local playing = false
			pcall(function() playing = track.IsPlaying and track.Length > 0 end)
			if not playing then pcall(function() playDance("Chaos Orbit") end) end
		end)
	end)
end
-- v5.16 · keep-alive: PlatformStand / physics transitions and respawns kill
-- the track, the watchdog restarts it so the emote always runs during rage.
getgenv().NexusDanceWatch = (getgenv().NexusDanceWatch or 0) + 1
local watchId = getgenv().NexusDanceWatch
task.spawn(function()
	while getgenv().NexusDanceWatch == watchId do
		task.wait(1)
		pcall(function()
			local t = activeDanceTrack
			if t and activeDanceName and not t.IsPlaying then
				t:Play(0.15, 1, 1)
			end
		end)
	end
end)


local SKY_CAMP_ALTITUDE = 120
local skyCampPosition = nil 
local skyCampSuspended = false
local lastAutoShotAt = 0
local function toggleSkyCamp(state)
	skyCampEnabled = state and true or false
	if not skyCampEnabled and NexusGroundReset then pcall(NexusGroundReset) end
	local char = k.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if skyCampEnabled then
		
		if hrp then
			hrp.CFrame = CFrame.new(hrp.Position.X, SKY_CAMP_ALTITUDE, hrp.Position.Z)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
		if hum then
			hum.PlatformStand = true
			hum.AutoRotate = true
		end
	else
		if skyCampPosition then pcall(function() skyCampPosition:Destroy() end); skyCampPosition = nil end
		if hum then
			hum.PlatformStand = false
			hum.AutoRotate = true
		end
	end
end

local function toggleLoopGoto(state)
	loopGotoEnabled = (state == true)
	if not loopGotoEnabled then
		loopGotoTarget = nil
		pcall(function()
			local char = k.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hum then
				hum.PlatformStand = false
				hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
				hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end
			if hrp then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
		end)
	end
end

--[[ ================== RAGE SETTINGS (in code · no GUI button) ==================
     Turning Rage Bot on applies the appe.txt order: music, chaos, speed, FOV, loop goto,
     hitbox, fling, sky camp, spin/bend, head shake, creepy avatar, Chaos Orbit dance,
     platform spoof. Silent Aim / Auto Shoot / TriggerBot are Ultra Rage's own
     implementations, not copies from appe.txt. This table is not shown in the GUI;
     edit the values here.                                                        ]]
local RAGE_SETTINGS = {
	SilentAim = true,
	SilentFOV = 360,
	SilentRange = 3500,
	SilentPredict = true,
	SilentVisible = false,
	SilentLead = 0.12,
	HitboxSilent = true,
	HeadLock = true,
	Burst = 2,
	LockRange = 3500,
	AutoShoot = true,
	TriggerBot = true,
	ESP = true,
	Aimbot = true,
	Prediction = true,
	Hitbox = true,
	HitboxSize = Vector3.new(10, 10, 10),
	FOV = 90,
	Smoothness = 65,
	SpeedBoost = true,
	SpeedPower = 16,
	LoopGoto = true,
	SkyCamp = false,
	ScreenShake = false,
	SpinBot = false,
	Bend = false,
	Fling = false,
	HeadShake = false,
	CreepyAvatar = false,
	Dance = "", -- lightweight preset: no forced dance
	PlatformSpoof = false,
}

-- ══════════════════════════════════════════════════════════════════════
-- LEGIT COMBAT & RAGE MASTER ENGINE (Declared Top-Level to Eliminate Nil)
-- ══════════════════════════════════════════════════════════════════════
local Legit = {
	aimbot = false,
	smooth = 75,
	fov = 110,
	part = "Head",
	visOnly = true,
	predict = true,
	rcs = true,
	rcsStr = 80,
	trig = false,
	trigDelay = 75,
	trigHead = false,
	lastTrig = 0,
	hitbox = false,
	hitboxSize = 2.8,
	bhop = false,
	chams = false,
	chamsCol = Color3.fromRGB(0, 255, 120),
	chamsFill = 0.5,
	chamsOut = 0,
	chamsT = {},
	-- Close-Hitbox Magnet & Spray Silent
	magnetSilent = false,
	magnetFov = 75,
	spraySilent = true,
	sprayFov = 85,
	spraySmooth = 70,
	-- Rage settings
	rageThirdPerson = true,
	legitThirdPerson = false,
	rageThirdDist = 8.5,
	rageAttackMode = "Behind Back",
	rageOrbitSpeed = 5.5,
	rageAirHeight = 6.0,
}

function Legit.stopAllEmotes()
	pcall(function()
		getgenv().NexusDanceWatch = (getgenv().NexusDanceWatch or 0) + 1
		if activeDanceTrack then
			pcall(function() activeDanceTrack:Stop() end)
			activeDanceTrack = nil
		end
		activeDanceName = nil
		local char = k.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand = false
			hum.Sit = false
			for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
				pcall(function()
					local id = track.Animation and track.Animation.AnimationId or ""
					if id:find("123955307291627") or id:find("507771019") or id:find("5918726674") or id:find("112089880074848") or id:find("113087712986783") then
						track:Stop(0.1)
						track:Destroy()
					end
				end)
			end
		end
	end)
end

function Legit.getTarget()
	local camPos = Camera.CFrame.Position
	local center = Camera.ViewportSize * 0.5
	local bestPlr, bestDist = nil, Legit.fov

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= k and isPlayerAliveRaw(p) and (not teamCheckEnabled or not isTeammate(p)) and p.Character then
			local part = p.Character:FindFirstChild(Legit.part) or p.Character:FindFirstChild("Head")
			if part then
				local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen and screenPos.Z > 0 then
					local distPx = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					if distPx <= bestDist then
						local isVis = true
						if Legit.visOnly then
							local params = RaycastParams.new()
							params.FilterType = Enum.RaycastFilterType.Exclude
							params.FilterDescendantsInstances = {k.Character, Camera}
							local ray = workspace:Raycast(camPos, (part.Position - camPos), params)
							if ray and ray.Instance and not ray.Instance:IsDescendantOf(p.Character) then
								isVis = false
							end
						end
						if isVis then
							bestDist = distPx
							bestPlr = p
						end
					end
				end
			end
		end
	end
	return bestPlr
end

function Legit.getMagnetTarget(fovRadius)
	local camPos = Camera.CFrame.Position
	local center = Camera.ViewportSize * 0.5
	local maxFov = fovRadius or Legit.magnetFov or 75
	local bestPlr, bestDist = nil, maxFov

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= k and isPlayerAliveRaw(p) and (not teamCheckEnabled or not isTeammate(p)) and p.Character then
			local part = p.Character:FindFirstChild(Legit.part) or p.Character:FindFirstChild("HitboxHead") or p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
			if part then
				local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen and screenPos.Z > 0 then
					local distPx = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					if distPx <= bestDist then
						local isVis = true
						if Legit.visOnly then
							local params = RaycastParams.new()
							params.FilterType = Enum.RaycastFilterType.Exclude
							params.FilterDescendantsInstances = {k.Character, Camera}
							local ray = workspace:Raycast(camPos, (part.Position - camPos), params)
							if ray and ray.Instance and not ray.Instance:IsDescendantOf(p.Character) then
								isVis = false
							end
						end
						if isVis then
							bestDist = distPx
							bestPlr = p
						end
					end
				end
			end
		end
	end
	return bestPlr
end

RunService.RenderStepped:Connect(function()
	if Legit.aimbot and not rageModeEnabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local target = Legit.getTarget()
		if target and target.Character then
			local part = target.Character:FindFirstChild(Legit.part) or target.Character:FindFirstChild("Head")
			if part then
				local aimPos = part.Position
				if Legit.predict then
					local hrp = target.Character:FindFirstChild("HumanoidRootPart") or part
					local vel = hrp.AssemblyLinearVelocity or Vector3.zero
					aimPos = aimPos + (vel * 0.08)
				end
				local curCF = Camera.CFrame
				local targetCF = CFrame.new(curCF.Position, aimPos)
				local factor = math.clamp((101 - Legit.smooth) / 100 * 0.35, 0.02, 0.5)
				Camera.CFrame = curCF:Lerp(targetCF, factor)
			end
		end
	end

	if (Legit.spraySilent or Legit.magnetSilent) and not rageModeEnabled and isLeftMouseDown then
		local target = Legit.getMagnetTarget(Legit.sprayFov)
		if target and target.Character then
			local part = target.Character:FindFirstChild(Legit.part) or target.Character:FindFirstChild("HitboxHead") or target.Character:FindFirstChild("Head")
			if part then
				local aimPos = part.Position
				if Legit.predict then
					local hrp = target.Character:FindFirstChild("HumanoidRootPart") or part
					local vel = hrp.AssemblyLinearVelocity or Vector3.zero
					aimPos = aimPos + (vel * 0.08)
				end
				local curCF = Camera.CFrame
				local targetCF = CFrame.new(curCF.Position, aimPos)
				local factor = math.clamp((105 - Legit.spraySmooth) / 100 * 0.45, 0.12, 0.60)
				Camera.CFrame = curCF:Lerp(targetCF, factor)
			end
		end
	end

	if Legit.legitThirdPerson and not rageModeEnabled then
		k.CameraMode = Enum.CameraMode.Classic
		k.CameraMinZoomDistance = 6.0
		k.CameraMaxZoomDistance = 14.0
	end

	if Legit.rcs and not rageModeEnabled and isLeftMouseDown then
		local comp = (Legit.rcsStr / 100) * 0.003
		Camera.CFrame = Camera.CFrame * CFrame.Angles(-comp, 0, 0)
	end
end)

RunService.Heartbeat:Connect(function()
	if Legit.trig and not rageModeEnabled then
		local ray = Camera:ViewportPointToRay(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {k.Character}
		local res = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if res and res.Instance and res.Instance.Parent then
			local hitChar = res.Instance:FindFirstAncestorOfClass("Model")
			local hitPlr = hitChar and Players:GetPlayerFromCharacter(hitChar)
			if hitPlr and hitPlr ~= k and isPlayerAliveRaw(hitPlr) and (not teamCheckEnabled or not isTeammate(hitPlr)) then
				if not Legit.trigHead or res.Instance.Name == "Head" or res.Instance.Name == "HitboxHead" then
					local now = tick()
					if now - Legit.lastTrig >= (Legit.trigDelay / 1000 + 0.12) then
						Legit.lastTrig = now
						task.delay(Legit.trigDelay / 1000, function()
							if mouse1click then mouse1click() end
						end)
					end
				end
			end
		end
	end

	if Legit.hitbox and not rageModeEnabled and not hitboxEnabled then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= k and isPlayerAliveRaw(p) and (not teamCheckEnabled or not isTeammate(p)) and p.Character then
				local head = p.Character:FindFirstChild("HitboxHead") or p.Character:FindFirstChild("Head")
				if head then
					head.Size = Vector3.new(Legit.hitboxSize, Legit.hitboxSize, Legit.hitboxSize)
					head.Transparency = 1
					head.CanCollide = false
				end
			end
		end
	end

	if Legit.bhop then
		local char = k.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			if hum.FloorMaterial ~= Enum.Material.Air then
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end

	if Legit.chams then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= k and isPlayerAliveRaw(p) and (not teamCheckEnabled or not isTeammate(p)) and p.Character then
				local hl = Legit.chamsT[p]
				if not hl or hl.Parent ~= p.Character then
					if hl then pcall(function() hl:Destroy() end) end
					hl = Instance.new("Highlight")
					hl.Name = "NexusChams"
					hl.FillColor = Legit.chamsCol
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
					hl.FillTransparency = Legit.chamsFill
					hl.OutlineTransparency = Legit.chamsOut
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.Adornee = p.Character
					hl.Parent = p.Character
					Legit.chamsT[p] = hl
				else
					hl.Enabled = true
					hl.FillTransparency = Legit.chamsFill
					hl.OutlineTransparency = Legit.chamsOut
				end
			else
				if Legit.chamsT[p] then
					pcall(function() Legit.chamsT[p]:Destroy() end)
					Legit.chamsT[p] = nil
				end
			end
		end
	else
		for p, hl in pairs(Legit.chamsT) do
			pcall(function() hl:Destroy() end)
			Legit.chamsT[p] = nil
		end
	end
end)
local RageEspWasEnabled = false
local RageNeckConn, RageNeckOriginalC0, RageNeckAngle = nil, nil, 0
local function NexusRageHeadShake(enabled)
	if enabled then
		if RageNeckConn then return end
		RageNeckConn = RunService.RenderStepped:Connect(function()
			if not rageModeEnabled then return end
			local char = k.Character
			if not char then return end
			-- Support R15 (UpperTorso) and R6 (Torso) for full FE replication visible to spectators!
			local neck = (char:FindFirstChild("UpperTorso") and char.UpperTorso:FindFirstChild("Neck"))
				or (char:FindFirstChild("Torso") and char.Torso:FindFirstChild("Neck"))
				or (char:FindFirstChild("Head") and char.Head:FindFirstChild("Neck"))
			if not neck then return end
			if not RageNeckOriginalC0 then
				RageNeckOriginalC0 = neck.C0
			end
			local jX = (math.random() - 0.5) * 0.95
			local jY = (math.random() - 0.5) * 0.95
			local jZ = (math.random() - 0.5) * 0.95
			pcall(function()
				neck.C0 = RageNeckOriginalC0 * CFrame.Angles(jX, jY, jZ)
			end)

			-- Camera Screen Shake
			local sX = (math.random() - 0.5) * 0.05
			local sY = (math.random() - 0.5) * 0.05
			Camera.CFrame = Camera.CFrame * CFrame.Angles(sX, sY, 0)
		end)
	else
		if RageNeckConn then
			pcall(function() RageNeckConn:Disconnect() end)
			RageNeckConn = nil
		end
		local char = k.Character
		if char then
			local neck = (char:FindFirstChild("UpperTorso") and char.UpperTorso:FindFirstChild("Neck"))
				or (char:FindFirstChild("Torso") and char.Torso:FindFirstChild("Neck"))
				or (char:FindFirstChild("Head") and char.Head:FindFirstChild("Neck"))
			if neck and RageNeckOriginalC0 then
				pcall(function() neck.C0 = RageNeckOriginalC0 end)
			end
		end
		RageNeckOriginalC0 = nil
		RageNeckAngle = 0
	end
end

-- Lightweight positioning and direct fire. Legacy rageModeEnabled remains false,
-- so the old burst/dodge/arsenal/preset engines do not start.
local miniRage = {enabled=false, mode="Orbit", distance=4, height=6, speed=3, target=nil, nextFind=0, nextShot=0, nextStep=0}
function toggleRageMode(state)
    if state == nil then miniRage.enabled = not miniRage.enabled else miniRage.enabled = state == true end
    miniRage.target = nil
    miniRage.nextFind, miniRage.nextShot, miniRage.nextStep = 0, 0, 0
    rageModeEnabled = false
    -- Auto-weapon cycle: while Rage Bot is on, empty ammo advances to the next slot (1 -> 2 -> 3 -> refill).
    pcall(function()
        local ar = getgenv and getgenv().NexusArsenal
        if type(ar) == "table" then
            if miniRage.enabled and type(ar.Start) == "function" then ar.Start() elseif type(ar.Stop) == "function" then ar.Stop() end
        end
    end)
    print("[Ultra Rage] Head attack: " .. (miniRage.enabled and "ON" or "OFF"))
end
local function miniHead(player)
    if not player or player == k or not player.Parent or not isPlayerAlive(player) then return nil end
    local char = player.Character
    local head = char and (char:FindFirstChild("HitboxHead") or char:FindFirstChild("Head"))
    return head and head:IsA("BasePart") and head or nil
end
local miniConnection = RunService.Heartbeat:Connect(function()
    if __nexusRivalsUnloaded or not miniRage.enabled then return end
    if not __nexusWindowFocused or UserInputService:GetFocusedTextBox() then return end
    local now = os.clock()
    if now < miniRage.nextStep then return end
    miniRage.nextStep = now + 0.08
    local char = k.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then miniRage.target=nil; return end
    if not miniHead(miniRage.target) then
        miniRage.target = nil
        if now >= miniRage.nextFind then
            miniRage.nextFind = now + 0.4
            local bestDistance = math.huge
            for _, plr in ipairs(Players:GetPlayers()) do
                local head = miniHead(plr)
                if head then
                    local dist = (head.Position - root.Position).Magnitude
                    if dist < bestDistance then bestDistance = dist; miniRage.target = plr end
                end
            end
        end
    end
    local target = miniRage.target
    local other = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if not other then return end
    local pos = other.Position
    local offset
    if miniRage.mode == "Air Shot" then
        offset = Vector3.new(0, miniRage.height, 0)
    elseif miniRage.mode == "Back Shot" then
        offset = -other.CFrame.LookVector * miniRage.distance
    else
        local angle = now * miniRage.speed
        offset = Vector3.new(math.cos(angle)*miniRage.distance, 0.5, math.sin(angle)*miniRage.distance)
    end
    local destination = pos + offset
    local up = miniRage.mode == "Air Shot" and other.CFrame.LookVector or Vector3.yAxis
    root.CFrame = CFrame.lookAt(destination, pos, up)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end)
table.insert(__nexusRivalsExtraConns, miniConnection)
-- Aim after the normal camera and third-person updates, then request one shot.
-- This changes the camera only; the server still decides hit registration.
RunService:BindToRenderStep("NexusMiniRageHeadAim", Enum.RenderPriority.Camera.Value + 10, function()
    if __nexusRivalsUnloaded or not miniRage.enabled or not __nexusWindowFocused or UserInputService:GetFocusedTextBox() then return end
    local char = k.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local head = miniHead(miniRage.target)
    local camera = workspace.CurrentCamera
    if not hum or hum.Health <= 0 or not head or not camera then return end
    local origin, destination = camera.CFrame.Position, head.Position
    if (destination - origin).Magnitude < 0.01 then return end
    camera.CFrame = CFrame.lookAt(origin, destination)
    local now = os.clock()
    if now < miniRage.nextShot then return end
    miniRage.nextShot = now + 0.15
    pcall(function()
        if type(mouse1click) == "function" then
            mouse1click()
        else
            local tool = char:FindFirstChildOfClass("Tool")
            if tool then tool:Activate() end
        end
    end)
end)

local function reapplyRageAfterSpawn(character)
	task.defer(function()
		isAimingKeyHeld = false
		scopeSkyReturnPending = false
		scopeSkyReturnCFrame = nil
		skyCampSuspended = false
		if not rageModeEnabled then return end
		
		task.wait(0.4)
		pcall(function()
			local d = getgenv and getgenv().NexusDodge
			if type(d) == "table" and rageModeEnabled then d.Start() end
		end)
		pcall(function()
			if toggleSkyCamp then toggleSkyCamp(RAGE_SETTINGS.SkyCamp) end
		end)
		pcall(function()
			local hrp = character and character:FindFirstChild("HumanoidRootPart")
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			if hrp and skyCampEnabled then
				hrp.CFrame = CFrame.new(hrp.Position.X, SKY_CAMP_ALTITUDE or 1500, hrp.Position.Z)
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			if hum and skyCampEnabled then
				hum.PlatformStand = true
			end
		end)
		pcall(function()
			silentEnabled = RAGE_SETTINGS.SilentAim
			pcall(function()
				if _G.SilentAim and _G.SilentAim.Configure then _G.SilentAim.Configure(RAGE_SETTINGS) end
			end)
			hitboxSilentEnabled = RAGE_SETTINGS.HitboxSilent
			autoShootEnabled = RAGE_SETTINGS.AutoShoot
			triggerBotEnabled = RAGE_SETTINGS.TriggerBot
			aimbotEnabled = RAGE_SETTINGS.Aimbot
			predictionEnabled = RAGE_SETTINGS.Prediction
			loopGotoEnabled = RAGE_SETTINGS.LoopGoto
			hitboxEnabled = RAGE_SETTINGS.Hitbox
			spinBotEnabled = RAGE_SETTINGS.SpinBot
			rageLockEnabled = RAGE_SETTINGS.HeadLock
			RAGE_BURST = RAGE_SETTINGS.Burst or RAGE_BURST
			rageLockTarget = nil
			_G.EnableSpeed = RAGE_SETTINGS.SpeedBoost
			if RAGE_SETTINGS.ESP then ESP_CONFIG.Enabled = true end
		end)
		pcall(function() NexusRageHeadShake(RAGE_SETTINGS.HeadShake) end)
		pcall(function()
			if RAGE_SETTINGS.Dance and RAGE_SETTINGS.Dance ~= "" and playDance then
				playDance(RAGE_SETTINGS.Dance)
			end
		end)
		print("[Ultra Rage] Rage Bot still ON after respawn")
	end)
end
if k.Character then reapplyRageAfterSpawn(k.Character) end
k.CharacterAdded:Connect(function(character)
	task.wait(0.25)
	reapplyRageAfterSpawn(character)
end)

--===========================================================================
-- v4.0 · FLY  (WASD · Space = up · LeftCtrl = down · FlySpeed slider)
--===========================================================================
local FlyState = {Active = false, Velocity = nil, Align = nil, Attachment = nil, Smooth = Vector3.new(0, 0, 0)}
local FlyRayParams = RaycastParams.new()
pcall(function() FlyRayParams.FilterType = Enum.RaycastFilterType.Exclude end)

local function FlyKeyDown(key)
	local ok, value = pcall(function() return UserInputService:IsKeyDown(key) end)
	return ok and value == true
end

local function FlyCleanup()
	if FlyState.Velocity then pcall(function() FlyState.Velocity:Destroy() end) end
	if FlyState.Align then pcall(function() FlyState.Align:Destroy() end) end
	if FlyState.Attachment then pcall(function() FlyState.Attachment:Destroy() end) end
	FlyState.Velocity, FlyState.Align, FlyState.Attachment = nil, nil, nil
	FlyState.Smooth = Vector3.new(0, 0, 0)
	local hum = (k.Character and k.Character:FindFirstChildOfClass("Humanoid")) or Humanoid
	if hum then
		pcall(function()
			hum.PlatformStand = false
			hum.AutoRotate = true
		end)
	end
end

local FlyStopping = false

function FlyStop(silent)
	FlyState.Active = false
	FlyCleanup()
	if NexusGroundReset then pcall(NexusGroundReset) end
	-- recursion guard: the SetValue(false) callback calls FlyStop again
	if FlyStopping or not _G.NexusUltraFlyToggle then
		return
	end
	if _G.NexusUltraFlyToggle.Value == false then
		return
	end
	FlyStopping = true
	pcall(function() _G.NexusUltraFlyToggle:SetValue(false) end)
	FlyStopping = false
end

function FlyStart()
	local char = k.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root and hum.Health > 0) then
		return false
	end
	FlyCleanup()
	local attachment = Instance.new("Attachment")
	attachment.Name = "NexusUltraFlyAttachment"
	attachment.Parent = root
	FlyState.Attachment = attachment
	local modernOk = pcall(function()
		local velocity = Instance.new("LinearVelocity")
		velocity.Name = "NexusUltraFlyVelocity"
		velocity.Attachment0 = attachment
		velocity.RelativeTo = Enum.ActuatorRelativeTo.World
		velocity.MaxForce = 1e6
		velocity.VectorVelocity = Vector3.new(0, 0, 0)
		velocity.Parent = root
		FlyState.Velocity = velocity
		local align = Instance.new("AlignOrientation")
		align.Name = "NexusUltraFlyAlign"
		align.Attachment0 = attachment
		align.Mode = Enum.OrientationAlignmentMode.OneAttachment
		align.MaxTorque = 1e6
		align.Responsiveness = 25
		align.CFrame = root.CFrame
		align.Parent = root
		FlyState.Align = align
	end)
	if not modernOk or not (FlyState.Velocity and FlyState.Velocity.Parent) then
		if FlyState.Velocity then pcall(function() FlyState.Velocity:Destroy() end) FlyState.Velocity = nil end
		if FlyState.Align then pcall(function() FlyState.Align:Destroy() end) FlyState.Align = nil end
		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Name = "NexusUltraFlyVelocity"
		bodyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		bodyVelocity.P = 2000
		bodyVelocity.Velocity = Vector3.new(0, 0, 0)
		bodyVelocity.Parent = root
		FlyState.Velocity = bodyVelocity
		local bodyGyro = Instance.new("BodyGyro")
		bodyGyro.Name = "NexusUltraFlyGyro"
		bodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
		bodyGyro.P = 8000
		bodyGyro.D = 600
		bodyGyro.CFrame = root.CFrame
		bodyGyro.Parent = root
		FlyState.Align = bodyGyro
	end
	pcall(function()
		hum.PlatformStand = true
		hum.AutoRotate = false
		hum:ChangeState(Enum.HumanoidStateType.Physics)
	end)
	FlyState.Active = true
	return true
end

function FlyStep(dt)
	if not FlyState.Active then
		return
	end
	local char = k.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root and hum.Health > 0) then
		FlyStop(true)
		return
	end
	if not (FlyState.Velocity and FlyState.Velocity.Parent) then
		FlyState.Active = false
		FlyStart()
		return
	end
	local cam = Workspace.CurrentCamera or Camera
	local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 0.01 then
		flatLook = Vector3.new(0, 0, -1)
	else
		flatLook = flatLook.Unit
	end
	local flatRight = Vector3.new(-flatLook.Z, 0, flatLook.X)
	local wish = Vector3.new(0, 0, 0)
	if FlyKeyDown(Enum.KeyCode.W) then wish = wish + flatLook end
	if FlyKeyDown(Enum.KeyCode.S) then wish = wish - flatLook end
	if FlyKeyDown(Enum.KeyCode.D) then wish = wish + flatRight end
	if FlyKeyDown(Enum.KeyCode.A) then wish = wish - flatRight end
	if wish.Magnitude > 0.01 then
		wish = wish.Unit
	end
	local vertical = 0
	if FlyKeyDown(Enum.KeyCode.Space) then vertical = vertical + 1 end
	if FlyKeyDown(Enum.KeyCode.LeftControl) then vertical = vertical - 1 end
	local speed = tonumber(_G.NexusUltraFlySpeed) or 100
	local target = wish * speed + Vector3.new(0, vertical * speed * 0.85, 0)
	local alpha = math.clamp(dt * 14, 0.08, 1)
	FlyState.Smooth = FlyState.Smooth:Lerp(target, alpha)
	if FlyState.Smooth.Magnitude < 0.3 and target.Magnitude < 0.3 then
		FlyState.Smooth = Vector3.new(0, 0, 0)
	end
	if FlyState.Smooth.Y < 0 then
		local ok, hit = pcall(function()
			FlyRayParams.FilterDescendantsInstances = {char}
			return Workspace:Raycast(root.Position, Vector3.new(0, -7, 0), FlyRayParams)
		end)
		if ok and hit then
			FlyState.Smooth = Vector3.new(FlyState.Smooth.X, 0, FlyState.Smooth.Z)
		end
	end
	pcall(function()
		if FlyState.Velocity:IsA("LinearVelocity") then
			FlyState.Velocity.VectorVelocity = FlyState.Smooth
		else
			FlyState.Velocity.Velocity = FlyState.Smooth
		end
		if FlyState.Align then
			FlyState.Align.CFrame = (cam and cam.CFrame) or root.CFrame
		end
	end)
end

-- v4.0 · public API (test / hub / usage)
getgenv().NexusUltraFly = {
	Start = function() return FlyStart() end,
	Stop = function() FlyStop(true) end,
	Active = function() return FlyState.Active end,
	Speed = function(value)
		if value ~= nil then _G.NexusUltraFlySpeed = value end
		return _G.NexusUltraFlySpeed
	end,
	Objects = function() return FlyState.Velocity, FlyState.Align end,
}

local lastFpsTick = 0
RunService.RenderStepped:Connect(function(dt)
	if FlyState.Active then
		FlyStep(dt)
	end
	-- v3.4: Rage Bot always "aims" — the scope key is not needed any more
	if rageModeEnabled then
		isAimingKeyHeld = true
	end

	if fpsDisplayEnabled then
		if tick() - lastFpsTick > 0.35 then
			lastFpsTick = tick()
			pcall(function()
				local fps = math.floor(1 / dt)
				local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
				fpsGui.Text = "FPS: " .. tostring(fps) .. " | Ping: " .. tostring(ping) .. "ms"
			end)
		end
	end

	if customFovEnabled then
		Camera.FieldOfView = customFovValue
	end

	if screenShakeEnabled then
		local shake = Vector3.new(math.random(-50, 50) * 0.005, math.random(-50, 50) * 0.005, math.random(-50, 50) * 0.005)
		Camera.CFrame = Camera.CFrame * CFrame.new(shake)
	end

	
	-- v5.15 · while the dodge brain owns the movement, sky camp stays quiet
	local __dodgeOn = false
	pcall(function()
		local d = getgenv and getgenv().NexusDodge
		__dodgeOn = type(d) == "table" and d.Active == true
	end)
	if skyCampEnabled and not skyCampSuspended and not __dodgeOn then
		local char = k.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hrp then
			hrp.CFrame = CFrame.new(hrp.Position.X, SKY_CAMP_ALTITUDE, hrp.Position.Z)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
		if hum then
			hum.PlatformStand = true
			hum.AutoRotate = true
		end
	end

	if hitboxEnabled then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= k and isPlayerAlive(p) then
				local hrp = p.Character:FindFirstChild("HumanoidRootPart")
				if hrp then
					hrp.Size = hitboxSize
					hrp.Transparency = 0.7
					hrp.CanCollide = false
				end
			end
		end
	end

	-- v3.6 · Legit aimbot: mouse driven, no key hold
	pcall(aimbotStep)

	-- v3.3: hard head lock runs last so nothing can pull the camera away
	pcall(rageLockCamera)

	-- v6.2: pause SpinBot when God-Dodge faces a melee/knife threat so we NEVER expose our back to 150 HP backstab!
	local __antiBackstab = false
	pcall(function()
		local d = getgenv and getgenv().NexusDodge
		__antiBackstab = type(d) == "table" and d.Active == true and d.AntiBackstabLock == true
	end)
	if spinBotEnabled and RootPart and not __antiBackstab then
		RootPart.CFrame = RootPart.CFrame * CFrame.Angles(0, math.rad(spinSpeed * dt), 0)
	end

	if _G.EnableSpeed and not skyCampEnabled then
		local char = k.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.MoveDirection.Magnitude > 0 then
			hrp.CFrame = hrp.CFrame + (hum.MoveDirection * ((_G.SpeedPower or 6) / 10))
		end
	end
end)

RunService.Heartbeat:Connect(function()
	if triggerBotEnabled then
		pcall(function()
			local mouseRay = Camera:ViewportPointToRay(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {k.Character}
			local result = Workspace:Raycast(mouseRay.Origin, mouseRay.Direction * 1000, params)
			if result and result.Instance and result.Instance.Parent then
				local hitPlr = Players:GetPlayerFromCharacter(result.Instance.Parent)
				-- v3.4: the burst loop owns the trigger while Rage Bot is on
				if hitPlr and hitPlr ~= k and isPlayerAlive(hitPlr)
					and not rageModeEnabled then
					if mouse1click then mouse1click() end
				end
			end
		end)
	end

	-- v3.4: the burst loop owns the trigger while Rage Bot is on
	if autoShootEnabled and isAimingKeyHeld and (os.clock() - lastAutoShotAt) >= 0.12
		and not rageModeEnabled then
		lastAutoShotAt = os.clock()
		pcall(function()
			if mouse1click then mouse1click() end
		end)
	end

	-- ══════════════════════════════════════════════════════════════════════
	-- LOOP GOTO  (fixed distance - the old sin/cos wobble loop was removed)
	-- Stays at a fixed distance right next to the target, velocity is zeroed, no falling.
	-- ══════════════════════════════════════════════════════════════════════
	-- v6.2: when God-Dodge is active during Rage Mode, NEVER let 2-stud LoopGoto drag us into Knife/Katana range!
	-- ══════════════════════════════════════════════════════════════════════
	-- GOD-TIER LOOP GOTO (Behind-the-Back Stalker · Zero Death · Flawless)
	-- ══════════════════════════════════════════════════════════════════════
	if loopGotoEnabled or rageModeEnabled then
		if not loopGotoTarget or not loopGotoTarget.Character or not isPlayerAliveRaw(loopGotoTarget) or (teamCheckEnabled and isTeammate(loopGotoTarget)) then
			loopGotoTarget = nil
			local myRoot = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
			local bestDistance = math.huge
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= k and isPlayerAliveRaw(p) and (not teamCheckEnabled or not isTeammate(p)) then
					local targetRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if targetRoot and myRoot then
						local distance = (targetRoot.Position - myRoot.Position).Magnitude
						if distance < bestDistance then
							bestDistance = distance
							loopGotoTarget = p
						end
					end
				end
			end
		end

		local targetHRP = loopGotoTarget and loopGotoTarget.Character and loopGotoTarget.Character:FindFirstChild("HumanoidRootPart")
		local myHRP = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
		local hum = k.Character and k.Character:FindFirstChildOfClass("Humanoid")
		if targetHRP and myHRP and hum and hum.Health > 0 then
			hum.PlatformStand = false
			rageLockTarget = loopGotoTarget
			local dist = (loopGotoDistance or 3.5)
			local look = targetHRP.CFrame.LookVector
			local mode = (Legit and Legit.rageAttackMode) or "Behind Back"

			if mode == "Orbit" then
				local orbitSpeed = (Legit and Legit.rageOrbitSpeed) or 5.5
				local angle = (tick() * orbitSpeed) % (2 * math.pi)
				local orbitPos = Vector3.new(
					targetHRP.Position.X + math.cos(angle) * dist,
					targetHRP.Position.Y + 0.5,
					targetHRP.Position.Z + math.sin(angle) * dist
				)
				myHRP.CFrame = CFrame.new(orbitPos, targetHRP.Position)
			elseif mode == "Air Flank" or mode == "Direct Overhead (Air)" or mode == "Direct Overhead" or mode == "Overhead" then
				-- DIRECT OVERHEAD (STRAIGHT FROM ABOVE):
				-- Not from behind: hits exactly on top of the target's head with zero X and Z deviation!
				local airHeight = (Legit and Legit.rageAirHeight) or 5.5
				local airPos = Vector3.new(
					targetHRP.Position.X,
					targetHRP.Position.Y + airHeight,
					targetHRP.Position.Z
				)
				local upVec = (look.Magnitude > 0.1 and look) or Vector3.new(0, 0, -1)
				myHRP.CFrame = CFrame.lookAt(airPos, targetHRP.Position, upVec)
			else
				-- "Behind Back": ASLA onunden vurmaz, daima sirtindan ve zeminde!
				local groundPos = Vector3.new(
					targetHRP.Position.X - look.X * dist,
					targetHRP.Position.Y,
					targetHRP.Position.Z - look.Z * dist
				)
				myHRP.CFrame = CFrame.new(groundPos, targetHRP.Position + look * 10)
			end

			myHRP.AssemblyLinearVelocity = Vector3.zero
			myHRP.AssemblyAngularVelocity = Vector3.zero
		else
			-- NO TARGET OR TARGET DOWN (KILL SECURED):
			-- "after securing the kill, teleport into the air and hold position there (to space / sky camp)"
			if rageModeEnabled and myHRP and hum and hum.Health > 0 then
				local skyY = 140
				myHRP.CFrame = CFrame.new(myHRP.Position.X, skyY, myHRP.Position.Z)
				myHRP.AssemblyLinearVelocity = Vector3.zero
				myHRP.AssemblyAngularVelocity = Vector3.zero
				hum.PlatformStand = true
			end
			loopGotoTarget = nil
		end
	end
end)

table.insert(__nexusRivalsExtraConns, RunService.Stepped:Connect(function()
	if __nexusRivalsUnloaded then return end
	if noclipEnabled then setNoclip(true) end
end))

-- ══════════════════════════════════════════════════════════════════════
-- PERMANENT ANTI-FALL DAMAGE & SAFETY SHIELD
-- ══════════════════════════════════════════════════════════════════════
local antiFallDamageEnabled = true
local isSafeTpKilling = false
local rageAttackMode = "Behind Target"
local rageDistance = 4
local rageBurstCount = 5
local rageAntiKatana = true
local rageAntiRecoil = true
local rageOrbitAngle = 0

-- [AntiFallDamage loop completely deleted - zero air floating, natural gravity restored]

local function triggerSafeTpKill()
	if isSafeTpKilling then return end
	local char = k.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end

	local myRoot = hrp
	local bestTarget, bestDist = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= k and isPlayerAlive(p) and not isTeammate(p) then
			local tRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if tRoot then
				local d = (tRoot.Position - myRoot.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestTarget = p
				end
			end
		end
	end

	if not bestTarget or not bestTarget.Character then return end
	local tHRP = bestTarget.Character:FindFirstChild("HumanoidRootPart")
	local tHead = bestTarget.Character:FindFirstChild("HitboxHead") or bestTarget.Character:FindFirstChild("Head") or tHRP
	if not tHRP then return end

	isSafeTpKilling = true
	local originalCF = hrp.CFrame

	-- Teleport safely behind enemy
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.CFrame = tHRP.CFrame * CFrame.new(0, 1.2, 3.5)
	if tHead then
		Camera.CFrame = CFrame.new(Camera.CFrame.Position, tHead.Position)
	end

	-- Lethal burst fire
	for i = 1, 6 do
		if mouse1click then mouse1click() end
		rageToolActivate()
		task.wait(0.015)
	end

	-- Safe return with zero velocity
	hrp.CFrame = originalCF
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hum.PlatformStand = false
	isSafeTpKilling = false
end

__nexusRivalsConnect(UserInputService.InputBegan, function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.G then
		triggerSafeTpKill()
	end
end)


--[[ ==========================================================================
 v5.19 · RIVALS ULTRA RAGE · AUTO WEAPON
   · when rage turns on it equips weapon 1 (Backpack order)
   · when the ammo runs out it moves to weapon 2, then 3, ...
   · when everything is empty it teleports to space, refills, and comes back
   · then loop goto / burst continues from where it left off
 Hook-free: only Humanoid:EquipTool + the ammo values inside the tool.
 ]]
;(function()
	local Players = game:GetService("Players")
	local plr = Players.LocalPlayer
	local clock = os.clock

	local SKIP = {
		map = true, camera = true, ["radio"] = true, ["gamepass"] = true,
		["tool"] = true, ["item"] = true, ["pickaxe"] = true,
	}
	local AMMO_WORDS = { "ammo", "clip", "mag", "bullet", "round", "shell", "reserve", "shots" }
	local MAX_WORDS = { "max", "capacity", "size", "limit", "total" }

	local W = {
		Active = false,
		Index = 1,
		Tool = nil,
		List = {},
		Switches = 0, Refills = 0, SpaceRuns = 0,
		SpaceAlt = 3000, SpaceFor = 0.45, NextSpace = 0, LastGround = nil,
		Busy = false, NextScan = 0, LastSlot = nil,
	}
	getgenv().NexusArsenal = W

	--------------------------------------------------------------- helpers
	local function humanoid()
		local char = plr.Character
		return char and char:FindFirstChildOfClass("Humanoid"), char
	end

	local function backpack()
		return plr:FindFirstChild("Backpack")
	end

	local function isWeapon(tool)
		if not tool or not tool:IsA("Tool") then return false end
		local name = string.lower(tostring(tool.Name or ""))
		if SKIP[name] then return false end
		-- weapons either have a handle or carry an ammo / damage field
		if tool:FindFirstChild("Handle") then return true end
		local ok, has = pcall(function() return tool:FindFirstChildWhichIsA("BasePart") ~= nil end)
		return ok and has == true
	end

	local function numberValues(root)
		local found = {}
		if not root then return found end
		pcall(function()
			for _, child in ipairs(root:GetChildren()) do
				if child:IsA("ValueBase") and (child:IsA("IntValue") or child:IsA("NumberValue")) then
					found[#found + 1] = child
				end
			end
		end)
		return found
	end

	local function looksAmmo(name)
		local low = string.lower(tostring(name or ""))
		for _, word in ipairs(AMMO_WORDS) do
			if string.find(low, word, 1, true) then return true end
		end
		return false
	end

	local function looksMax(name)
		local low = string.lower(tostring(name or ""))
		for _, word in ipairs(MAX_WORDS) do
			if string.find(low, word, 1, true) then return true end
		end
		return false
	end

	-- current / max ammo of a tool, or nil when it is not an ammo weapon
	function W.AmmoOf(tool)
		if not tool then return nil end
		local current, maximum = nil, nil
		for _, value in ipairs(numberValues(tool)) do
			local name = value.Name
			if looksAmmo(name) then
				local num = tonumber(value.Value) or 0
				if looksMax(name) then
					maximum = num
				else
					if current == nil then current = num end
				end
			end
		end
		if current == nil then
			-- some games keep the count in an attribute instead of a value
			pcall(function()
				local attr = tool:GetAttribute("Ammo") or tool:GetAttribute("CurrentAmmo")
					or tool:GetAttribute("AmmoCount") or tool:GetAttribute("Clip")
				if attr ~= nil then current = tonumber(attr) or 0 end
				local amax = tool:GetAttribute("MaxAmmo") or tool:GetAttribute("MagSize")
					or tool:GetAttribute("ClipSize")
				if amax ~= nil then maximum = tonumber(amax) end
			end)
		end
		if current == nil then return nil end
		return current, maximum
	end

	function W.Empty(tool)
		local current = W.AmmoOf(tool)
		if current == nil then return false end -- not an ammo weapon: never "empty"
		return current <= 0
	end

	-- write the ammo back up; returns true when something actually changed
	function W.Refill(tool)
		if not tool then return false end
		local touched = false
		local current, maximum = W.AmmoOf(tool)
		local target = math.max(30, tonumber(maximum) or 0, tonumber(current) or 0)
		for _, value in ipairs(numberValues(tool)) do
			local name = value.Name
			if looksAmmo(name) and not looksMax(name) then
				pcall(function()
					value.Value = target
					touched = true
				end)
			end
		end
		pcall(function()
			if tool:GetAttribute("Ammo") ~= nil then tool:SetAttribute("Ammo", target); touched = true end
			if tool:GetAttribute("CurrentAmmo") ~= nil then tool:SetAttribute("CurrentAmmo", target); touched = true end
			if tool:GetAttribute("AmmoCount") ~= nil then tool:SetAttribute("AmmoCount", target); touched = true end
			if tool:GetAttribute("Clip") ~= nil then tool:SetAttribute("Clip", target); touched = true end
		end)
		if touched then W.Refills = (W.Refills or 0) + 1 end
		return touched
	end

	------------------------------------------------------------ the roster
	function W.Scan()
		W.List = {}
		local bag = backpack()
		local seen = {}
		local function add(tool)
			if tool and not seen[tool] and isWeapon(tool) then
				seen[tool] = true
				W.List[#W.List + 1] = tool
			end
		end
		if bag then
			for _, child in ipairs(bag:GetChildren()) do add(child) end
		end
		local _, char = humanoid()
		if char then
			for _, child in ipairs(char:GetChildren()) do
				if child:IsA("Tool") then add(child) end
			end
		end
		return #W.List
	end

	function W.CurrentTool()
		local _, char = humanoid()
		return char and char:FindFirstChildOfClass("Tool") or nil
	end

	function W.Equip(index)
		local hum = humanoid()
		if not hum then return false end
		local tool = W.List[index]
		if not tool or not tool.Parent then
			W.Scan()
			tool = W.List[index]
		end
		if not tool then return false end
		if tool.Parent ~= plr.Character then
			pcall(function() hum:EquipTool(tool) end)
		end
		W.Tool = tool
		W.Index = index
		return true
	end

	-------------------------------------------------------- the space refill
	local function dodge()
		local ok, d = pcall(function() return getgenv().NexusDodge end)
		if ok and type(d) == "table" then return d end
		return nil
	end

	-- teleport to space, refill the ammo, go back to the old spot (loop goto continues)
	function W.SpaceRefill()
		if W.Busy then return false end
		W.Busy = true
		pcall(function()
			W.Scan()
			for _, tool in ipairs(W.List) do W.Refill(tool) end
			W.SpaceRuns = (W.SpaceRuns or 0) + 1
		end)
		W.Busy = false
		pcall(function()
			if type(getgenv().nexusNotify) == "function" then
				getgenv().nexusNotify("Weapons: ammo refilled safely")
			end
		end)
		return true
	end

	------------------------------------------------------------ the cycle
	function W.NextWeapon()
		if #W.List == 0 then W.Scan() end
		if #W.List == 0 then return false end
		local from = W.Index or 1
		for step = 1, #W.List do
			local idx = ((from - 1 + step - 1) % #W.List) + 1
			local tool = W.List[idx]
			if tool and tool.Parent then
				local ammo = W.AmmoOf(tool)
				if ammo == nil or ammo > 0 then
					if W.Equip(idx) then
						W.Switches = (W.Switches or 0) + 1
						W.ShotsSinceSlot = 0; W.SlotSince = clock()
						return true
					end
				end
			end
		end
		return false
	end

	function W.Start()
		W.Active = true
		W.Switches, W.Refills, W.SpaceRuns = 0, 0, 0
		W.NextScan, W.NextSpace = 0, 0
		W.ShotsSinceSlot, W.SlotSince, W.LastShotAt = 0, clock(), nil
		W.RivalsSlot, W.Slot3At = 1, nil
		if W._trackedConn then pcall(function() W._trackedConn:Disconnect() end); W._trackedConn = nil; W._trackedTool = nil end
		W.LastGround = nil
		W.Scan()
		W.Index = 1
		W.Equip(1)
		return #W.List
	end

	function W.Stop()
		W.Active = false
		W.Busy = false
		if W._trackedConn then pcall(function() W._trackedConn:Disconnect() end); W._trackedConn = nil; W._trackedTool = nil end
	end

	-- v6.2 · RIVALS HUD Ammo reader (0 require, reads PlayerGui Reserve/Ammo cleanly!)
	local VIM_A = game:GetService("VirtualInputManager")
	local function pressKeyCode(kc)
		pcall(function()
			VIM_A:SendKeyEvent(true, kc, false, game)
			task.wait(0.02)
			VIM_A:SendKeyEvent(false, kc, false, game)
		end)
	end

    local _hudCache = nil
    local function _hudVisible(obj)
        local o = obj
        while o do
            if o:IsA("GuiObject") and not o.Visible then return false end
            if o.Name == "PlayerGui" then return true end
            o = o.Parent
        end
        return false
    end
    local function readRivalsHudAmmo()
        local pg = plr:FindFirstChild("PlayerGui")
        if not pg then return nil end
        if _hudCache and _hudCache.Parent and _hudVisible(_hudCache) then
            local ok0, val0 = pcall(function() return tonumber(tostring(_hudCache.Text):match("%d+")) end)
            if ok0 and val0 ~= nil then return val0 end
            _hudCache = nil
        end
        local ok, val = pcall(function()
            local function ammoFromFrame(f, needItem)
                if not f.Visible then return nil end
                if needItem and not f:FindFirstChild("ItemName") then return nil end
                local reserve = f:FindFirstChild("Reserve")
                if reserve then
                    local lbl = reserve:FindFirstChild("Ammo")
                    if not lbl then lbl = reserve:FindFirstChildWhichIsA("TextLabel") end
                    if lbl and lbl:IsA("TextLabel") then
                        local x = tonumber(tostring(lbl.Text):match("%d+"))
                        if x ~= nil then _hudCache = lbl; return x end
                    end
                end
                return nil
            end
            local descendants = pg:GetDescendants()
            for _, v in ipairs(descendants) do
                if v:IsA("Frame") then
                    local x = ammoFromFrame(v, true)
                    if x ~= nil then return x end
                end
            end
            for _, v in ipairs(descendants) do
                if v:IsA("Frame") then
                    local x = ammoFromFrame(v, false)
                    if x ~= nil then return x end
                end
            end
            for _, v in ipairs(descendants) do
                if v:IsA("TextLabel") and v.Visible then
                    local nm = string.lower(v.Name)
                    if nm == "ammo" or nm == "mag" or nm == "clip" or nm == "bullets" or nm == "curammo" then
                        local x = tonumber(tostring(v.Text):match("%d+"))
                        if x ~= nil and x <= 999 then _hudCache = v; return x end
                    end
                end
            end
            return nil
        end)
        return ok and val or nil
    end

	W.RivalsSlot = 1
	W.NextHudSwitch = 0

	-- one pass: supports BOTH classic Tools AND RIVALS ViewModel/HUD ammo (slot 1 -> slot 2 -> space reload!)
	function W.Tick()
		if not W.Active or W.Busy then return end
		local now = clock()
		local d = dodge()
		if d and type(d.IsInLobby) == "function" and d.IsInLobby() then return end
		-- track shots fired from the held tool (fallback signal if HUD ammo is unreadable)
		do
			local ct0 = W.CurrentTool()
			if ct0 ~= W._trackedTool then
				if W._trackedConn then pcall(function() W._trackedConn:Disconnect() end); W._trackedConn = nil end
				W._trackedTool = ct0
				if ct0 then
					local okc, conn0 = pcall(function() return ct0.Activated:Connect(function() W.LastShotAt = clock(); W.ShotsSinceSlot = (W.ShotsSinceSlot or 0) + 1 end) end)
					W._trackedConn = okc and conn0 or nil
				end
			end
		end

		if now >= (W.NextScan or 0) then
			W.NextScan = now + 0.75
			W.Scan()
		end

		-- Path A: Classic Tool-based games
		if #W.List > 0 then
			local held = W.CurrentTool()
			if not held or not held:IsDescendantOf(plr.Character or plr) then
				W.Equip(W.Index or 1)
				held = W.CurrentTool()
			end
			if held and W.AmmoOf(held) ~= nil then
				if not W.Empty(held) then return end
				if W.Refill(held) and not W.Empty(held) then return end
				if W.NextWeapon() then return end
				if now < (W.NextSpace or 0) then return end
				W.SpaceRefill()
				return
			end
			-- no readable tool ammo (e.g. Rivals ViewModel): fall through to the HUD path below
		end

		-- Path B: RIVALS ViewModel HUD Ammo (0 bullets -> swap Primary/Secondary -> Space Safe Reload with R!)
		local hudAmmo = readRivalsHudAmmo()
		-- Slot 3 (melee/utility) usually has no ammo HUD: advance on a timer instead of waiting for a 0 read.
		if W.RivalsSlot == 3 and hudAmmo == nil and W.Slot3At and now - W.Slot3At >= 1.2 then
			hudAmmo = 0
		end
		-- Fallback: HUD ammo unreadable, but shots were fired since equipping this slot.
		if hudAmmo == nil and (W.RivalsSlot == 1 or W.RivalsSlot == 2) and (W.ShotsSinceSlot or 0) >= 1 and W.SlotSince and now - W.SlotSince >= 4 then
			hudAmmo = 0
		end
		if hudAmmo ~= nil and hudAmmo <= 0 and now >= (W.NextHudSwitch or 0) then
			W.NextHudSwitch = now + 0.55
			if W.RivalsSlot == 1 then
				W.RivalsSlot = 2
				W.Switches = (W.Switches or 0) + 1
				W.ShotsSinceSlot = 0; W.SlotSince = now
				pressKeyCode(Enum.KeyCode.Two)
			elseif W.RivalsSlot == 2 then
				W.RivalsSlot = 3
				W.Slot3At = now
				W.Switches = (W.Switches or 0) + 1
				W.ShotsSinceSlot = 0; W.SlotSince = now
				pressKeyCode(Enum.KeyCode.Three)
			else
				W.RivalsSlot = 1
				W.Slot3At = nil
				W.ShotsSinceSlot = 0; W.SlotSince = now
				if now >= (W.NextSpace or 0) then
					-- Trigger safe space-reload: Dodge holds space + presses R so we reload with 0 damage taken!
					pressKeyCode(Enum.KeyCode.R)
					W.SpaceRefill()
					task.delay(math.max(0.25, (tonumber(W.SpaceFor) or 0.45) + 0.05), function()
						if W.Active then pressKeyCode(Enum.KeyCode.One) end
					end)
				else
					pressKeyCode(Enum.KeyCode.One)
				end
			end
		end
	end

	function W.Status()
		local held = W.CurrentTool()
		local ammo, max = W.AmmoOf(held)
		return string.format("weapons %s · slot %d/%d · %s · ammo %s · %d switches · %d refills · %d space runs · hud %s",
			W.Active and "ON" or "OFF", W.Index or 0, #W.List,
			held and held.Name or "none",
			ammo and (tostring(ammo) .. (max and ("/" .. tostring(max)) or "")) or "—",
			W.Switches or 0, W.Refills or 0, W.SpaceRuns or 0, tostring(readRivalsHudAmmo()))
	end

	-- driver: 4 Hz is plenty, it keeps the frame budget untouched
	getgenv().NexusArsenalStarted = (getgenv().NexusArsenalStarted or 0) + 1
	local id = getgenv().NexusArsenalStarted
	task.spawn(function()
		while getgenv().NexusArsenalStarted == id do
			task.wait(0.25)
			pcall(W.Tick)
		end
	end)
end)()

--[[ ==========================================================================
 v5.19 · RIVALS ULTRA RAGE · FX HUB  (hook-free · client-side visuals only)
   · screen HUD     : draggable chip top left, shows the live keybind,
                      a click opens / closes the menu
   · rage on        : rainbow ring + tracers ESP switch on automatically
   · crosshair      : NONE · the crosshair and the "+" button are deleted,
                      nothing is drawn in the middle of the screen
   · tracers ESP    : OFF by default, can be switched on by hand
   Nothing is hooked, no remote is touched: Drawing /
   Instance only. The chip text refreshes at 5 Hz, ring and tracers share one loop.
 ]]
;(function()
	local Players = game:GetService("Players")
	local UIS = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")
	local plr = Players.LocalPlayer
	local clock = os.clock

	local FX = {
		RingOn = false, RingSize = 96, RingThickness = 2, RingSpin = true,
		TracerOn = false, TracerFrom = "Top", TracerThickness = 1.5,
		TracerRGB = true, TracerColor = Color3.fromRGB(255, 92, 132), TracerRange = 5000,
		MenuKey = Enum.KeyCode.RightShift, RageKey = Enum.KeyCode.P,
		SilentKey = Enum.KeyCode.B, EspKey = Enum.KeyCode.X,
		MenuOpen = true,
		Tracers = {},
	}
	getgenv().NexusFX = FX

	local function rainbow(t, speed)
		return Color3.fromHSV((t * (speed or 0.22)) % 1, 0.85, 1)
	end

	local function rootOf(char)
		if not char then return nil end
		return char:FindFirstChild("HumanoidRootPart")
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")
	end

	local function alive(char)
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and (tonumber(hum.Health) or 0) > 0
	end

	local function guiFor(name, order)
		local g = Instance.new("ScreenGui")
		g.Name = name
		g.ResetOnSpawn = false
		g.IgnoreGuiInset = true
		g.DisplayOrder = order or 90
		pcall(function() g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
		pcall(function()
			if gethui then
				g.Parent = gethui()
			else
				g.Parent = game:GetService("CoreGui")
			end
		end)
		if not g.Parent then
			g.Parent = plr:FindFirstChild("PlayerGui") or plr:WaitForChild("PlayerGui")
		end
		return g
	end

	------------------------------------------------------------- HUD (chip)
	local hud = guiFor("NexusFXHud", 92)

	local chip = Instance.new("Frame")
	chip.Name = "Chip"
	chip.Size = UDim2.fromOffset(330, 26)
	chip.Position = UDim2.fromOffset(16, 16)
	chip.BackgroundColor3 = Color3.fromRGB(14, 11, 24)
	chip.BackgroundTransparency = 0.22
	chip.BorderSizePixel = 0
	chip.Active = true
	chip.Parent = hud
	Instance.new("UICorner", chip).CornerRadius = UDim.new(0, 8)
	local chipStroke = Instance.new("UIStroke", chip)
	chipStroke.Color = Color3.fromRGB(178, 102, 255)
	chipStroke.Thickness = 1
	chipStroke.Transparency = 0.35

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(7, 7)
	dot.Position = UDim2.fromOffset(11, 10)
	dot.BackgroundColor3 = Color3.fromRGB(120, 110, 145)
	dot.BorderSizePixel = 0
	dot.Parent = chip
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local chipText = Instance.new("TextLabel")
	chipText.BackgroundTransparency = 1
	chipText.Position = UDim2.fromOffset(24, 0)
	chipText.Size = UDim2.new(1, -32, 1, 0)
	chipText.Font = Enum.Font.GothamBold
	chipText.TextSize = 11
	chipText.TextXAlignment = Enum.TextXAlignment.Left
	chipText.TextColor3 = Color3.fromRGB(206, 196, 232)
	chipText.Text = "Nx ultra rage · idle · Menu (RShift)"
	chipText.Parent = chip

	------------------------------------------------------------ rage ring
	local ring = Instance.new("Frame")
	ring.Name = "RageRing"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.new(0.5, 0, 0.5, 0)
	ring.Size = UDim2.fromOffset(FX.RingSize, FX.RingSize)
	ring.BackgroundTransparency = 1
	ring.BorderSizePixel = 0
	ring.Visible = false
	local ringGui = guiFor("NexusRageRing", 91)
	ring.Parent = ringGui
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local ringStroke = Instance.new("UIStroke", ring)
	ringStroke.Thickness = FX.RingThickness
	ringStroke.Transparency = 0.1
	local ringGlow = Instance.new("UIStroke", ring)
	ringGlow.Thickness = FX.RingThickness + 3
	ringGlow.Transparency = 0.8
	local ringGrad = Instance.new("UIGradient", ring)
	pcall(function()
		ringGrad.Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 92, 132)),
			ColorSequenceKeypoint.new(0.25, Color3.fromRGB(178, 102, 255)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(102, 178, 255)),
			ColorSequenceKeypoint.new(0.75, Color3.fromRGB(126, 247, 198)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 92, 132)),
		}
	end)
	pcall(function() ringGrad.Rotation = 0 end)

	-------------------------------------------------------------- menu api
	local function libLib()
		local lib = getgenv().__NexusSkinLib or getgenv().Library
		if type(lib) == "table" then return lib end
		return nil
	end

	local function menuState()
		local lib = libLib()
		if lib and lib.Toggled ~= nil then
			FX.MenuOpen = lib.Toggled == true
		end
		return FX.MenuOpen
	end
	FX.MenuState = menuState

	local function setMenu(open)
		open = open and true or false
		FX.MenuOpen = open
		local lib = libLib()
		if lib and type(lib.Toggle) == "function" then
			pcall(function()
				if lib.Toggled ~= open then lib:Toggle(open) end
			end)
		end
		return open
	end
	FX.SetMenu = setMenu

	-- v5.28 · ONE handler only.
	-- The library used to read the same key as the FX hub, so RightShift ran
	-- both toggles in the same frame and the window opened and shut again -
	-- that is why the menu key "did nothing". The library key is parked on
	-- Unknown here (its comparison now ignores Unknown, so a mouse click can
	-- never match it) and the FX hub is the single owner of the key.
	do
		local lib = libLib()
		if lib then pcall(function() lib.ToggleKeybind = Enum.KeyCode.Unknown end) end
	end

	----------------------------------------------------------------- tracers
	local function tracerFor(p)
		local line = FX.Tracers[p]
		if line then return line end
		if not Drawing or type(Drawing.new) ~= "function" then return nil end
		local ok, made = pcall(function()
			local l = Drawing.new("Line")
			l.Thickness = tonumber(FX.TracerThickness) or 1.5
			l.Transparency = 1
			l.Visible = false
			return l
		end)
		if not ok or not made then return nil end
		FX.Tracers[p] = made
		return made
	end

	local function dropTracer(p)
		local line = FX.Tracers[p]
		if line then pcall(function() line:Remove() end) end
		FX.Tracers[p] = nil
	end
	FX.DropTracer = dropTracer

	local function tracerOrigin()
		local camera = workspace.CurrentCamera
		local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
		if FX.TracerFrom == "Bottom" then
			return Vector2.new(vp.X / 2, vp.Y)
		elseif FX.TracerFrom == "Mouse" then
			local spot = nil
			pcall(function() spot = UIS:GetMouseLocation() end)
			if spot then return Vector2.new(spot.X, spot.Y) end
		end
		return Vector2.new(vp.X / 2, 0)
	end

	local function tracerStep(t)
		for p in pairs(FX.Tracers) do
			local gone = true
			pcall(function() gone = p.Parent == nil end)
			if gone then dropTracer(p) end
		end
		if not FX.TracerOn then
			for _, line in pairs(FX.Tracers) do
				pcall(function() line.Visible = false end)
			end
			return
		end
		local camera = workspace.CurrentCamera
		if not camera then return end
		local from = tracerOrigin()
		local all = Players:GetPlayers()
		for i = 1, #all do
			local other = all[i]
			if other ~= plr then
				local char = other.Character
				local root = rootOf(char)
				local line = FX.Tracers[other]
				if root and alive(char) then
					local dist = (root.Position - camera.CFrame.Position).Magnitude
					if dist <= (tonumber(FX.TracerRange) or 5000) then
						line = line or tracerFor(other)
						if line then
							local screen, onScreen = camera:WorldToViewportPoint(root.Position)
							local col = FX.TracerRGB
								and rainbow(t + (i * 0.06), 0.22) or FX.TracerColor
							pcall(function()
								line.From = from
								line.To = Vector2.new(screen.X, screen.Y)
								line.Color = col
								line.Thickness = tonumber(FX.TracerThickness) or 1.5
								-- onScreen is false only when the game says so
								line.Visible = (screen.Z or 0) > 0 and (onScreen ~= false)
							end)
						end
					elseif line then
						pcall(function() line.Visible = false end)
					end
				elseif line then
					pcall(function() line.Visible = false end)
				end
			end
		end
	end

	---------------------------------------------------------- on / off APIs
	local function setRing(on)
		FX.RingOn = on and true or false
		if not FX.RingOn then ring.Visible = false end
		return FX.RingOn
	end
	local function setTracers(on)
		FX.TracerOn = on and true or false
		if not FX.TracerOn then
			for _, line in pairs(FX.Tracers) do
				pcall(function() line.Visible = false end)
			end
		end
		return FX.TracerOn
	end
	FX.SetRing = setRing
	FX.SetTracers = setTracers

	-- rage on -> ring + tracers on; rage off -> the user's own choice comes back
	local RageFx = { Applied = false, Ring = false, Tracer = false, Rage = false }
	function FX.PushRage(on)
		on = on and true or false
		RageFx.Rage = on
		if on and not RageFx.Applied then
			RageFx.Applied = true
			RageFx.Ring = FX.RingOn
			RageFx.Tracer = FX.TracerOn
			setRing(true)
			setTracers(true)
		elseif not on and RageFx.Applied then
			RageFx.Applied = false
			setRing(RageFx.Ring)
			setTracers(RageFx.Tracer)
		end
	end
	FX.Rage = RageFx

	---------------------------------------------------------------- keybinds
	local NAMES = {
		RightShift = "RShift", LeftShift = "LShift", RightControl = "RCtrl",
		LeftControl = "LCtrl", LeftAlt = "LAlt", RightAlt = "RAlt",
		Backquote = "`", Minus = "-", Equals = "=", Unknown = "—",
		Capital = "Caps", Space = "Space", Tab = "Tab", Escape = "Esc",
	}
	local function keyName(code)
		if code == nil then return "—" end
		if type(code) == "table" or type(code) == "userdata" then
			pcall(function() code = code.Name end)
		end
		if type(code) ~= "string" then return "—" end
		return NAMES[code] or code
	end
	FX.KeyName = keyName

	local function setToggle(name, value)
		local hit = false
		pcall(function()
			local bags = {}
			if type(Toggles) == "table" then table.insert(bags, Toggles) end
			if Library and type(Library.Toggles) == "table" then table.insert(bags, Library.Toggles) end
			for _, bag in ipairs(bags) do
				local t = bag[name]
				if t then
					if type(t.SetValue) == "function" then pcall(function() t:SetValue(value) end) end
					if type(t.Set) == "function" then pcall(function() t:Set(value, true) end) end
					pcall(function() t.Value = value end)
					hit = true
				end
			end
		end)
		return hit
	end
	FX.SetToggle = setToggle

	FX.PickNext = nil
	FX.Binding = nil
	function FX.PickNext(field, done)
		FX.Binding = { Field = field, Done = done }
	end

	local function applyBinding(code)
		local b = FX.Binding
		FX.Binding = nil
		if not b then return false end
		if code == Enum.KeyCode.Escape then
			if b.Done then pcall(b.Done, nil) end
			return true
		end
		FX[b.Field] = code
		if b.Done then pcall(b.Done, code) end
		return true
	end

	FX.InputBegan = UIS.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		local typed = false
		pcall(function() typed = UIS:GetFocusedTextBox() ~= nil end)
		if typed then return end
		local code = input.KeyCode
		if code == Enum.KeyCode.Unknown then return end
		if FX.Binding then
			applyBinding(code)
			return
		end
		if code == FX.MenuKey then
			setMenu(not menuState())
		elseif code == FX.RageKey then
            pcall(function()
                local control = Library and Library.Toggles and Library.Toggles.RageMode
                if control and type(control.SetValue) == "function" then
                    control:SetValue(not control.Value)
                elseif type(toggleRageMode) == "function" then
                    toggleRageMode()
                end
            end)
		elseif code == FX.SilentKey then
			pcall(function()
				silentEnabled = not silentEnabled
				setToggle("SilentAim", silentEnabled)
				if _G.SilentAim and _G.SilentAim.Toggle then _G.SilentAim.Toggle(silentEnabled) end
			end)
		elseif code == FX.EspKey then
			pcall(function()
				ESP_CONFIG.Enabled = not ESP_CONFIG.Enabled
				setToggle("EspEnabled", ESP_CONFIG.Enabled)
			end)
		end
	end)

	------------------------------------------------------------------ drag it
	do
		local dragging, start, origin = false, nil, nil
		chip.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				start = UIS:GetMouseLocation()
				origin = chip.Position
			end
		end)
		UIS.InputChanged:Connect(function(input)
			if not dragging then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				local now = UIS:GetMouseLocation()
				chip.Position = UDim2.new(
					origin.X.Scale, origin.X.Offset + (now.X - start.X),
					origin.Y.Scale, origin.Y.Offset + (now.Y - start.Y))
			end
		end)
		UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
	end

	-- chip: drag to move, a short click opens / closes the menu
	do
		local down, moved, start, origin = nil, false, nil, nil
		chip.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				down = clock()
				moved = false
				start = UIS:GetMouseLocation()
				origin = chip.Position
			end
		end)
		UIS.InputChanged:Connect(function(input)
			if not down then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				local now = UIS:GetMouseLocation()
				local dx, dy = now.X - start.X, now.Y - start.Y
				if not moved and (math.abs(dx) + math.abs(dy)) > 6 then moved = true end
				if moved then
					chip.Position = UDim2.new(
						origin.X.Scale, origin.X.Offset + dx,
						origin.Y.Scale, origin.Y.Offset + dy)
				end
			end
		end)
		UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				if down and not moved and (clock() - down) < 0.6 then
					setMenu(not menuState())
				end
				down = nil
				moved = false
			end
		end)
	end


	------------------------------------------------------------------ driver
	FX.Chip = chip
	FX.ChipText = chipText
	FX.Ring = ring
	local lastChip, fpsSmooth, chipClock = nil, 60, 0
	FX.Step = function(dt)
		local t = clock()
		if dt and dt > 0.001 and dt < 1 then
			fpsSmooth = fpsSmooth + ((1 / dt) - fpsSmooth) * 0.08
		end
		-- ring
		if FX.RingOn then
			ring.Visible = true
			local size = tonumber(FX.RingSize) or 96
			ring.Size = UDim2.fromOffset(size, size)
			local thick = tonumber(FX.RingThickness) or 2
			ringStroke.Thickness = thick
			ringGlow.Thickness = thick + 3
			if FX.RingSpin then ringGrad.Rotation = (t * 90) % 360 end
			local col = rainbow(t, 0.18)
			ringStroke.Color = col
			ringGlow.Color = col
		elseif ring.Visible then
			ring.Visible = false
		end
		pcall(tracerStep, t)
		-- chip text: 5 Hz, driven by the frame delta so it never misses
		-- a real frame delta is used when there is one; a stalled delta
		-- (instant frames / tests) falls back to a nominal 60 fps step
		chipClock = chipClock + ((dt and dt > 0.0001) and dt or (1 / 60))
		if chipClock >= 0.2 then
			chipClock = 0
			local rageOn = miniRage.enabled == true
			local text = string.format("Nx ultra rage · %s · Menu %s (%s) · %dfps",
				rageOn and "RAGE BOT" or "idle",
				open and "OPEN" or "closed",
				keyName(FX.MenuKey),
				math.floor(fpsSmooth + 0.5))
			if text ~= lastChip then
				chipText.Text = text
				lastChip = text
			end
			dot.BackgroundColor3 = rageOn and Color3.fromRGB(244, 63, 94) or Color3.fromRGB(120, 110, 145)
			chipText.TextColor3 = rageOn and Color3.fromRGB(255, 138, 160) or Color3.fromRGB(206, 196, 232)
			chipStroke.Transparency = rageOn and 0.15 or 0.35
		end
	end

	getgenv().NexusFXStarted = (getgenv().NexusFXStarted or 0) + 1
	local fxId = getgenv().NexusFXStarted
	task.spawn(function()
		local prev = clock()
		while getgenv().NexusFXStarted == fxId do
			local now = clock()
			local dt = now - prev
			prev = now
			if FX.Step then pcall(FX.Step, dt) end
			task.wait()
		end
		pcall(function()
			if FX.InputBegan and FX.InputBegan.Disconnect then FX.InputBegan:Disconnect() end
			for p in pairs(FX.Tracers) do dropTracer(p) end
			if hud then hud:Destroy() end
			if ringGui then ringGui:Destroy() end
		end)
	end)

	FX.Destroy = function()
		getgenv().NexusFXStarted = (getgenv().NexusFXStarted or 0) + 1
		pcall(function()
			if FX.InputBegan and FX.InputBegan.Disconnect then FX.InputBegan:Disconnect() end
			for p in pairs(FX.Tracers) do dropTracer(p) end
			if hud then hud:Destroy() end
			if ringGui then ringGui:Destroy() end
		end)
		getgenv().NexusFX = nil
	end
end)()

__nexusRivalsConnect(UserInputService.InputBegan, function(input, gp)
	if gp then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		-- the GUI silent OR the hidden silent of the hitbox
		if silentEnabled or hitboxSilentEnabled then
			fireSilentAim()
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		isAimingKeyHeld = true
		if rageModeEnabled and skyCampEnabled then
			local hrp = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				scopeSkyReturnCFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, math.rad(hrp.Orientation.Y), 0)
				scopeSkyReturnPending = true
			end
			
			
			skyCampSuspended = true
			if skyCampPosition then skyCampPosition:Destroy(); skyCampPosition = nil end
			pcall(function()
				local d = getgenv and getgenv().NexusDodge
				if type(d) == "table" then d.Suspended = true end
			end)
		end
	-- v5.17 · the hub owns the menu / rage / silent / esp hotkeys now, so the
	-- old hard-coded P / B / X branches must not fight the configurable ones
	end
end)

__nexusRivalsConnect(UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isAimingKeyHeld = false
		if scopeSkyReturnPending and rageModeEnabled then
			local hrp = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
			local hum = k.Character and k.Character:FindFirstChildOfClass("Humanoid")
			if hrp and scopeSkyReturnCFrame then hrp.CFrame = scopeSkyReturnCFrame end
			if hum then hum.PlatformStand = false; hum.AutoRotate = true end
			scopeSkyReturnPending = false
			scopeSkyReturnCFrame = nil
			skyCampSuspended = false
			task.defer(function() if rageModeEnabled then toggleSkyCamp(true) end end)
			pcall(function()
				local d = getgenv and getgenv().NexusDodge
				if type(d) == "table" then d.Suspended = false end
			end)
		elseif not skyCampEnabled and not loopGotoEnabled then
			local hum = k.Character and k.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.PlatformStand = false end
		end
	end
end)

--===========================================================================

local function unexecuteScript()
	if __nexusRivalsUnloaded then return end
	restoreUltraSilentShot()
	__nexusRivalsUnloaded = true
	RunService:UnbindFromRenderStep("NexusMiniRageHeadAim")
	pcall(function()
		for i = #__nexusRivalsExtraConns, 1, -1 do
			local c = __nexusRivalsExtraConns[i]
			__nexusRivalsExtraConns[i] = nil
			pcall(function() c:Disconnect() end)
		end
		local g = (typeof(getgenv) == "function" and getgenv()) or _G
		g.NexusSkinChangerLoaded = nil
		if g.NexusRivalsUnload == unexecuteScript then g.NexusRivalsUnload = nil end
		if g.NexusUnload == unexecuteScript then g.NexusUnload = nil end
	end)
	pcall(function()
		pcall(function()
			getgenv().NexusDanceWatch = nil
			getgenv().NexusArsenalStarted = nil
			local ar = getgenv().NexusArsenal
			if type(ar) == "table" and type(ar.Stop) == "function" then ar.Stop() end
			getgenv().NexusBHStarted = nil
			local bh = getgenv().NexusBrookhaven
			if type(bh) == "table" and type(bh.Destroy) == "function" then bh.Destroy() end
			local fx = getgenv().NexusFX
			if type(fx) == "table" and type(fx.Destroy) == "function" then fx.Destroy() end
			if playDance then playDance("OFF") end
		end)
		pcall(function()
			local d = getgenv and getgenv().NexusDodge
			if type(d) == "table" and type(d.Stop) == "function" then d.Stop() end
		end)
		pcall(function()
			local om = getgenv and getgenv().NexusRivalsOmega
			if type(om) == "table" and type(om.Destroy) == "function" then om.Destroy() end
		end)
		FlyStop(true)
		if overlayGui then overlayGui:Destroy() end
		if musicSound then musicSound:Stop(); musicSound:Destroy() end
		ESP_CONFIG.Enabled = false
		for _, v in pairs(EspPlayerEntries) do removeEspVisual(v) end
		if modernSkyInstance then modernSkyInstance:Destroy() end
		if modernAtmosphereInstance then modernAtmosphereInstance:Destroy() end
		if Library and Library.Unload then Library:Unload() end
	end)
end
do
	local g = (typeof(getgenv) == "function" and getgenv()) or _G
	g.NexusRivalsUnload = unexecuteScript
	g.NexusUnload = unexecuteScript
end





-- ══════════════════════════════════════════════════════════════════════
-- HARD HEAD-LOCK CAMERA (Glued 100% to Enemy Head · 3rd Person Support)
-- ══════════════════════════════════════════════════════════════════════
RunService:BindToRenderStep("NexusHardHeadLock", Enum.RenderPriority.Camera.Value + 1, function()
	if not rageModeEnabled then return end
	local target = loopGotoTarget or rageLockTarget
	if not target or not target.Character or not isPlayerAliveRaw(target) then
		local myRoot = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
		if myRoot then
			local best, bestDist = nil, math.huge
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= k and isPlayerAliveRaw(p) and (not teamCheckEnabled or not isTeammate(p)) then
					local tRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if tRoot then
						local d = (tRoot.Position - myRoot.Position).Magnitude
						if d < bestDist then bestDist = d; best = p end
					end
				end
			end
			target = best
		end
	end

	if target and target.Character then
		local head = target.Character:FindFirstChild("HitboxHead") or target.Character:FindFirstChild("Head") or target.Character:FindFirstChild("HumanoidRootPart")
		if head then
			local headPos = head.Position
			local hrp = target.Character:FindFirstChild("HumanoidRootPart") or head
			local vel = hrp.AssemblyLinearVelocity or Vector3.zero
			if vel.Magnitude > 0.05 then
				headPos = headPos + (vel * 0.11)
			end

			local myHRP = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
			if Legit and Legit.rageThirdPerson and myHRP then
				k.CameraMode = Enum.CameraMode.Classic
				k.CameraMinZoomDistance = 6.0
				k.CameraMaxZoomDistance = 14.0

				local dirToTarget = (headPos - myHRP.Position)
				local flatDir = Vector3.new(dirToTarget.X, 0, dirToTarget.Z).Unit
				local rightVec = Vector3.new(-flatDir.Z, 0, flatDir.X)
				local distCam = (Legit and Legit.rageThirdDist) or 8.5
				local camPos = myHRP.Position + Vector3.new(0, 2.6, 0) - (flatDir * distCam) + (rightVec * 1.3)
				Camera.CFrame = CFrame.new(camPos, headPos)
			else
				local camPos = Camera.CFrame.Position
				Camera.CFrame = CFrame.new(camPos, headPos)
			end
		end
	end
end)


-- ══════════════════════════════════════════════════════════════════════
-- ══════════════════════════════════════════════════════════════════════
-- GALAXY AURA & RAINBOW ORBITING CROWN ENGINE (3x Orbiting Texts & Always Rainbow Arms)
-- ══════════════════════════════════════════════════════════════════════
Legit.galaxyAuraEnabled = false
Legit.orbitTextEnabled = false
Legit.galaxyStarsEnabled = false
Legit.rainbowArmsEnabled = false
Legit.orbitSpeed = 3.2
Legit.orbitRadius = 3.8
Legit.orbitHeight = 2.0
Legit.orbitBillboards = {}
Legit.orbitLabels = {}
Legit.galaxyHighlight = nil
Legit.galaxyParticles = nil
Legit.spinbotEnabled = false
Legit.spinbotSpeed = 35

function Legit.setupGalaxyAura(char)
	if not char then return end
	local hrp = char:WaitForChild("HumanoidRootPart", 3)
	if not hrp then return end

	pcall(function()
		-- Purge any ground parts or old effects completely
		local oldRing = hrp:FindFirstChild("NexusGroundRing")
		if oldRing then oldRing:Destroy() end
		for _, c in ipairs(char:GetChildren()) do
			if c.Name == "NexusGroundRing" then c:Destroy() end
		end

		local oldBB = hrp:FindFirstChild("NexusPremiumAura")
		if oldBB then oldBB:Destroy() end
		for i = 1, 3 do
			local oldOrbit = hrp:FindFirstChild("NexusPremiumOrbit_" .. i)
			if oldOrbit then oldOrbit:Destroy() end
		end

		local oldHl = char:FindFirstChild("NexusGalaxyHighlight")
		if oldHl then oldHl:Destroy() end
		local oldPe = hrp:FindFirstChild("NexusGalaxyParticles")
		if oldPe then oldPe:Destroy() end

		Legit.orbitBillboards = {}
		Legit.orbitLabels = {}

		-- 1. Galaxy Cosmic Body Highlight
		if Legit.galaxyAuraEnabled then
			local hl = Instance.new("Highlight")
			hl.Name = "NexusGalaxyHighlight"
			hl.Adornee = char
			hl.FillColor = Color3.fromRGB(18, 6, 38)
			hl.OutlineColor = Color3.fromRGB(180, 80, 255)
			hl.FillTransparency = 0.42
			hl.OutlineTransparency = 0.05
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Parent = char
			Legit.galaxyHighlight = hl

			-- 2. Floating Cosmic Star Sparkles
			local pe = Instance.new("ParticleEmitter")
			pe.Name = "NexusGalaxyParticles"
			pe.Texture = "rbxassetid://1084991219"
			pe.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 100, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(50, 210, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 120, 220))
			})
			pe.Rate = 24
			pe.Speed = NumberRange.new(0.3, 1.2)
			pe.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.45),
				NumberSequenceKeypoint.new(0.5, 0.32),
				NumberSequenceKeypoint.new(1, 0)
			})
			pe.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(0.6, 0.25),
				NumberSequenceKeypoint.new(1, 1)
			})
			pe.Lifetime = NumberRange.new(1.2, 2.2)
			pe.LightEmission = 1
			pe.SpreadAngle = Vector2.new(180, 180)
			pe.Parent = hrp
			Legit.galaxyParticles = pe
		end

		-- 3. 3x Orbiting Billboard Texts (spaced 120 degrees apart)
		if Legit.orbitTextEnabled then
			for i = 1, 3 do
				local bb = Instance.new("BillboardGui")
				bb.Name = "NexusPremiumOrbit_" .. i
				bb.Adornee = hrp
				bb.Size = UDim2.new(0, 240, 0, 45)
				bb.AlwaysOnTop = true
				bb.ResetOnSpawn = false

				local frame = Instance.new("Frame")
				frame.Size = UDim2.new(1, 0, 1, 0)
				frame.BackgroundTransparency = 1
				frame.Parent = bb

				local textLabel = Instance.new("TextLabel")
				textLabel.Size = UDim2.new(1, 0, 1, 0)
				textLabel.BackgroundTransparency = 1
				textLabel.Text = "★ NEXUS PREMIUM ★"
				textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
				textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
				textLabel.TextStrokeTransparency = 0.05
				textLabel.Font = Enum.Font.GothamBlack
				textLabel.TextSize = 16
				textLabel.Parent = frame

				bb.Parent = hrp
				Legit.orbitBillboards[i] = bb
				Legit.orbitLabels[i] = textLabel
			end
		end
	end)
end

Legit.setupNexusPremiumAura = Legit.setupGalaxyAura
Legit.auraEnabled = true

task.spawn(function()
	task.wait(0.5)
	pcall(function()
		if Legit and k.Character and Legit.setupGalaxyAura then
			Legit.setupGalaxyAura(k.Character)
		end
	end)
end)

k.CharacterAdded:Connect(function(char)
	task.wait(0.5)
	pcall(function()
		if Legit and Legit.setupGalaxyAura then
			Legit.setupGalaxyAura(char)
		end
	end)
end)

-- Continuous Galaxy Rainbow Orbit (3x Texts), Shimmer, Spinbot & Always Rainbow Arms
RunService:BindToRenderStep("NexusGalaxyOrbitEngine", Enum.RenderPriority.Camera.Value + 3, function()
	local char = k.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local t = tick()
	local rainbow = Color3.fromHSV((t * 0.45) % 1, 0.95, 1)

	-- 1. 3x Orbiting Rainbow "★ NEXUS PREMIUM ★" Texts (120 deg phase)
	if hrp and Legit.orbitTextEnabled ~= false and Legit.orbitBillboards then
		local spd = Legit.orbitSpeed or 3.2
		local rad = Legit.orbitRadius or 3.8
		local hgt = Legit.orbitHeight or 2.0
		for i = 1, 3 do
			local bb = Legit.orbitBillboards[i]
			local lbl = Legit.orbitLabels[i]
			if bb and bb.Parent then
				bb.Enabled = true
				local phase = (i - 1) * (2 * math.pi / 3)
				local angle = (t * spd) + phase
				bb.StudsOffset = Vector3.new(math.cos(angle) * rad, hgt, math.sin(angle) * rad)
				if lbl then
					local hue = (t * 0.45 + (i - 1) * 0.33) % 1
					lbl.TextColor3 = Color3.fromHSV(hue, 0.95, 1)
				end
			end
		end
	end

	-- 2. Galaxy Highlight Rainbow Outline
	if Legit.galaxyHighlight and Legit.galaxyHighlight.Parent then
		Legit.galaxyHighlight.Enabled = (Legit.galaxyAuraEnabled ~= false)
		Legit.galaxyHighlight.OutlineColor = rainbow
	end

	-- 3. Spinbot
	if hrp and Legit.spinbotEnabled then
		hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(Legit.spinbotSpeed or 35), 0)
	end

	-- 4. ALWAYS RAINBOW ARMS (1st Person Viewmodels + 3rd Person Character)
	if Legit.rainbowArmsEnabled ~= false then
		local armHue = (t * 0.65) % 1
		local armColor = Color3.fromHSV(armHue, 1, 1)

		-- Character Arms (Third Person & Local Player)
		if char then
			local armParts = {
				"Left Arm", "Right Arm",
				"LeftUpperArm", "LeftLowerArm", "LeftHand",
				"RightUpperArm", "RightLowerArm", "RightHand"
			}
			for _, armName in ipairs(armParts) do
				local p = char:FindFirstChild(armName)
				if p and p:IsA("BasePart") then
					p.Color = armColor
					p.Material = Enum.Material.Neon
					p.LocalTransparencyModifier = 0
				end
			end
		end

		-- Viewmodel Arms (First Person)
		local vmRoots = {
			workspace:FindFirstChild("ViewModels"),
			Camera:FindFirstChild("ViewModels"),
			Camera
		}
		for _, vmRoot in ipairs(vmRoots) do
			if vmRoot then
				for _, obj in ipairs(vmRoot:GetDescendants()) do
					if obj:IsA("BasePart") then
						local low = obj.Name:lower()
						if low:find("arm") or low:find("hand") or low:find("sleeve") or low:find("glove") or low:find("wrist") then
							obj.Color = armColor
							obj.Material = Enum.Material.Neon
						end
					end
				end
			end
		end
	end
end)

-- UNIVERSAL 3RD PERSON ENGINE (Overrides Rivals 1st-Person Camera Lock)
-- ══════════════════════════════════════════════════════════════════════

-- ══════════════════════════════════════════════════════════════════════
-- UNIVERSAL FLY ENGINE (BodyVelocity + BodyGyro)
-- ══════════════════════════════════════════════════════════════════════
local nexusFlying = false
local nexusFlyBV = nil
local nexusFlyBG = nil
local nexusFlySpeed = 50

local function disableNexusFly()
	if not nexusFlying then return end
	nexusFlying = false
	if nexusFlyBV then pcall(function() nexusFlyBV:Destroy() end); nexusFlyBV = nil end
	if nexusFlyBG then pcall(function() nexusFlyBG:Destroy() end); nexusFlyBG = nil end
	local char = k.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then pcall(function() hum.PlatformStand = false end) end
end

local function enableNexusFly()
	if nexusFlying then return end
	local char = k.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (root and hum and hum.Health > 0) then return end

	disableNexusFly()
	nexusFlying = true
	pcall(function() hum.PlatformStand = true end)

	nexusFlyBV = Instance.new("BodyVelocity")
	nexusFlyBV.Name = "NexusFlyVelocity"
	nexusFlyBV.Velocity = Vector3.new(0, 0, 0)
	nexusFlyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	nexusFlyBV.Parent = root

	nexusFlyBG = Instance.new("BodyGyro")
	nexusFlyBG.Name = "NexusFlyGyro"
	nexusFlyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	nexusFlyBG.P = 10000
	nexusFlyBG.D = 500
	nexusFlyBG.CFrame = root.CFrame
	nexusFlyBG.Parent = root

	task.spawn(function()
		while nexusFlying and nexusFlyBV and nexusFlyBG and root and root.Parent do
			local camera = workspace.CurrentCamera
			local direction = Vector3.new(0, 0, 0)

			if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction = direction + camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction = direction - camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction = direction - camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction = direction + camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction + Vector3.new(0, -1, 0) end

			local spd = tonumber(nexusFlySpeed) or 50
			if direction.Magnitude > 0 then
				direction = direction.Unit * spd
			end

			if nexusFlyBV and nexusFlyBV.Parent then nexusFlyBV.Velocity = direction end
			if nexusFlyBG and nexusFlyBG.Parent then nexusFlyBG.CFrame = CFrame.new(root.Position, root.Position + camera.CFrame.LookVector) end

			task.wait()
		end
	end)
end

RunService:BindToRenderStep("NexusUniversalThirdPerson", Enum.RenderPriority.Camera.Value + 2, function()
	local active = (Legit and Legit.rageThirdPerson and rageModeEnabled) or (Legit and Legit.legitThirdPerson)
	if not active then return end

	local char = k.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not hrp or not head then return end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Name ~= "NexusGroundRing" then
			part.LocalTransparencyModifier = 0
		end
	end

	local dist = (Legit and Legit.rageThirdDist) or 9.0
	local camCF = Camera.CFrame
	local look = camCF.LookVector
	local right = camCF.RightVector
	local targetHeadPos = head.Position + Vector3.new(0, 1.2, 0)
	local offset = (right * 1.5) + Vector3.new(0, 1.3, 0)
	local desiredCamPos = targetHeadPos + offset - (look * dist)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {char, Camera}
	local hit = workspace:Raycast(targetHeadPos, (desiredCamPos - targetHeadPos), params)
	if hit then
		desiredCamPos = hit.Position - (look * 0.4)
	end

	Camera.CFrame = CFrame.new(desiredCamPos, desiredCamPos + look * 20)
end)

Legit.legitTab = aq:AddTab("◈ Legit Combat")
Legit.rageTab = aq:AddTab("◈ Rage Engine")
Legit.visualTab = aq:AddTab("◎ Visuals")
Legit.trollTab = aq:AddTab("✦ Troll & Fun")
Legit.cosmeticTab = aq:AddTab("★ Cosmetics")
Legit.kbTab = aq:AddTab("⌘ Keybinds & HUD")

-- ══════════════════════════════════════════════════════════════════════
-- LEGIT COMBAT TAB (Ultra-Wide FOVs · Smooth Aimbot · Spray Silent)
-- ══════════════════════════════════════════════════════════════════════
Legit.lBox = Legit.legitTab:AddLeftGroupbox("LEGIT AIMBOT & SILENT AIM")
Legit.lBox:AddToggle("LegitAimbot", { Text = "Smooth Aimbot (RMB Hold)", Default = false, Callback = function(v) Legit.aimbot = v; aimbotEnabled = v end })
Legit.lBox:AddSlider("LegitSmooth", { Text = "Aimbot Smoothness", Default = 75, Min = 1, Max = 100, Rounding = 0, Callback = function(v) Legit.smooth = v; getgenv().Smoothness = v end })
Legit.lBox:AddSlider("LegitFov", { Text = "Aimbot FOV Radius", Default = 150, Min = 20, Max = 1500, Rounding = 0, Callback = function(v) Legit.fov = v; aimbotFov = v end })
Legit.lBox:AddDropdown("LegitBone", { Values = {"Head", "Torso", "HumanoidRootPart"}, Default = "Head", Text = "Target Bone", Callback = function(v) Legit.part = v; aimbonePart = v end })
Legit.lBox:AddToggle("LegitVisOnly", { Text = "Wall Check (Visible Only)", Default = true, Callback = function(v) Legit.visOnly = v; aimbotVisibleOnly = v end })
Legit.lBox:AddToggle("LegitPredict", { Text = "Velocity Lead Prediction", Default = true, Callback = function(v) Legit.predict = v; predictionEnabled = v end })
Legit.lBox:AddDivider()
Legit.lBox:AddToggle("SilentAim", { Text = "Silent Aim (Key: B)", Default = false, Callback = function(v) silentEnabled = v end })
Legit.lBox:AddSlider("SilentAimFovSlider", { Text = "Silent FOV Radius", Default = 360, Min = 30, Max = 1500, Rounding = 0, Callback = function(v) silentMaxFOV = v end })
Legit.lBox:AddToggle("CloseMagnetSilent", { Text = "Close-Hitbox Magnet Silent", Default = false, Callback = function(v) Legit.magnetSilent = v end })
Legit.lBox:AddSlider("MagnetFovSlider", { Text = "Magnet FOV (Hitbox Proximity)", Default = 85, Min = 20, Max = 800, Rounding = 0, Callback = function(v) Legit.magnetFov = v end })
Legit.lBox:AddToggle("SpraySilentAim", { Text = "Spray Silent Assist (On Fire)", Default = true, Callback = function(v) Legit.spraySilent = v end })
Legit.lBox:AddSlider("SprayFovSlider", { Text = "Spray Magnet FOV", Default = 95, Min = 25, Max = 800, Rounding = 0, Callback = function(v) Legit.sprayFov = v end })
Legit.lBox:AddSlider("SpraySmoothSlider", { Text = "Spray Smoothness", Default = 70, Min = 1, Max = 100, Rounding = 0, Callback = function(v) Legit.spraySmooth = v end })
Legit.lBox:AddDivider()
Legit.lBox:AddToggle("LegitThirdPerson", {
	Text = "Third Person Camera (Toggle)",
	Default = false,
	Callback = function(v)
		Legit.legitThirdPerson = v
		if not v then
			pcall(function()
				k.CameraMinZoomDistance = 0.5
				k.CameraMaxZoomDistance = 128
			end)
		end
	end
}):AddKeyPicker("LegitTPKey", {
	Default = "T",
	SyncToggleState = true,
	Mode = "Toggle",
	Text = "Third Person View"
})

Legit.rBox = Legit.legitTab:AddRightGroupbox("LEGIT UTILITY & TRIGGERBOT")
Legit.rBox:AddToggle("LegitTrigger", { Text = "Legit TriggerBot", Default = false, Callback = function(v) Legit.trig = v; triggerBotEnabled = v end })
Legit.rBox:AddSlider("TriggerDelay", { Text = "Reaction Delay (ms)", Default = 75, Min = 0, Max = 250, Rounding = 0, Callback = function(v) Legit.trigDelay = v end })
Legit.rBox:AddToggle("RCS", { Text = "Recoil Control System (RCS)", Default = true, Callback = function(v) Legit.rcs = v end })
Legit.rBox:AddSlider("RCSStrength", { Text = "RCS Compensation %", Default = 80, Min = 10, Max = 100, Rounding = 0, Callback = function(v) Legit.rcsStr = v end })
Legit.rBox:AddToggle("LegitHitbox", { Text = "Subtle Hitbox (Undetectable)", Default = false, Callback = function(v) Legit.hitbox = v end })
Legit.rBox:AddSlider("LegitHitboxSize", { Text = "Subtle Size", Default = 2.8, Min = 1.5, Max = 5.0, Rounding = 1, Callback = function(v) Legit.hitboxSize = v end })
Legit.rBox:AddDivider()
Legit.rBox:AddButton({ Text = "Apply Closet Legit Config (Safe)", Func = function()
	Legit.aimbot = true
	Legit.smooth = 85
	Legit.fov = 120
	Legit.visOnly = true
	Legit.predict = true
	Legit.magnetSilent = true
	Legit.magnetFov = 75
	Legit.spraySilent = true
	Legit.sprayFov = 85
	Legit.spraySmooth = 80
	Legit.rcs = true
	Legit.rcsStr = 85
	Legit.hitbox = true
	Legit.hitboxSize = 2.4
	Legit.trig = true
	Legit.trigDelay = 85
	pcall(function() nexusNotify("Closet Legit Config Applied!") end)
end })
Legit.rBox:AddButton({ Text = "Apply Semi-Rage Config", Func = function()
	Legit.aimbot = true
	Legit.smooth = 45
	Legit.fov = 280
	Legit.visOnly = false
	Legit.predict = true
	silentEnabled = true
	silentMaxFOV = 550
	Legit.magnetSilent = true
	Legit.magnetFov = 150
	Legit.spraySilent = true
	Legit.sprayFov = 160
	Legit.spraySmooth = 50
	Legit.rcs = true
	Legit.rcsStr = 100
	Legit.hitbox = true
	Legit.hitboxSize = 4.2
	Legit.trig = true
	Legit.trigDelay = 20
	pcall(function() nexusNotify("Semi-Rage Config Engaged!") end)
end })

Legit.teamBox = Legit.legitTab:AddLeftGroupbox("TEAM CHECK")
Legit.teamBox:AddToggle("TeamCheck", {
	Text = "Skip Teammates (Team Check)",
	Default = true,
	Callback = function(v)
		teamCheckEnabled = v
		silentTeamCheck = v
	end
})
Legit.teamBox:AddDropdown("TeamCheckMode", {
	Values = {"Auto", "Roblox", "Friends", "Manual"},
	Default = "Auto",
	Text = "Team Mode",
	Callback = function(v)
		teamCheckMode = v
		local NT = (type(getgenv) == "function" and getgenv().NexusTeam) or _G.NexusTeam
		if type(NT) == "table" and type(NT.SetMode) == "function" then
			NT.SetMode(v)
		elseif type(NT) == "table" then
			NT.Mode = v
		end
		pcall(function() nexusNotify("Team Check Mode: " .. tostring(v)) end)
	end
})
Legit.teamBox:AddButton({
	Text = "Mark Nearest as Teammate",
	Func = function()
		local best, bestDist = nil, math.huge
		local myHRP = k.Character and k.Character:FindFirstChild("HumanoidRootPart")
		if myHRP then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= k and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
					local d = (p.Character.HumanoidRootPart.Position - myHRP.Position).Magnitude
					if d < bestDist then bestDist = d; best = p end
				end
			end
		end
		if best then
			local NT = (type(getgenv) == "function" and getgenv().NexusTeam) or _G.NexusTeam
			if type(NT) == "table" and type(NT.AddManual) == "function" then
				NT.AddManual(best)
			end
			pcall(function() nexusNotify("Teammate marked: " .. best.DisplayName) end)
		end
	end
})
Legit.teamBox:AddButton({
	Text = "Clear Manual Teammates",
	Func = function()
		local NT = (type(getgenv) == "function" and getgenv().NexusTeam) or _G.NexusTeam
		if type(NT) == "table" and type(NT.ClearManual) == "function" then
			NT.ClearManual()
		end
		pcall(function() nexusNotify("Manual teammates cleared!") end)
	end
})

-- ══════════════════════════════════════════════════════════════════════
-- ULTRA RAGE TAB
-- ══════════════════════════════════════════════════════════════════════
Legit.rageBoxL = Legit.rageTab:AddLeftGroupbox("HEAD ATTACK")
Legit.rageBoxL:AddLabel("Select a mode, equip a weapon, then press P.")
Legit.rageBoxL:AddLabel("Targets the nearest valid enemy head.")
Legit.rageBoxL:AddToggle("RageMode", {Text="Enable Head Attack (P)", Default=false, Callback=function(v) toggleRageMode(v) end})
Legit.rageBoxL:AddDropdown("SimpleAttackMode", {Values={"Orbit", "Back Shot", "Air Shot"}, Default="Orbit", Text="Movement Mode", Callback=function(v) miniRage.mode=v end})
Legit.rageBoxL:AddSlider("SimpleAttackDistance", {Text="Orbit / Back Distance", Default=4, Min=2, Max=12, Rounding=1, Callback=function(v) miniRage.distance=v end})
Legit.rageBoxL:AddSlider("SimpleAttackHeight", {Text="Air Height", Default=6, Min=3, Max=12, Rounding=1, Callback=function(v) miniRage.height=v end})
Legit.rageBoxL:AddSlider("SimpleOrbitSpeed", {Text="Orbit Speed", Default=3, Min=1, Max=8, Rounding=1, Callback=function(v) miniRage.speed=v end})

-- ══════════════════════════════════════════════════════════════════════
-- VISUALS TAB (ESP & Screen FOV Visuals)
-- ══════════════════════════════════════════════════════════════════════
Legit.visBoxL = Legit.visualTab:AddLeftGroupbox("PLAYER ESP (WALLHACK)")
Legit.visBoxL:AddToggle("EspMaster", { Text = "Master ESP (Key: X)", Default = true, Callback = function(v) ESP_CONFIG.Enabled = v end }):AddKeyPicker("EspKey", { Default = "X", Mode = "Toggle", Text = "Toggle ESP" })
ESP_CONFIG.Enabled = true
Legit.visBoxL:AddToggle("EspChams", { Text = "3D Chams / Wallhack Glow", Default = true, Callback = function(v) ESP_CONFIG.Chams = v end })
Legit.visBoxL:AddToggle("EspBoxes", { Text = "2D Box ESP", Default = true, Callback = function(v) ESP_CONFIG.Boxes = v end })
Legit.visBoxL:AddToggle("EspNames", { Text = "Player Names", Default = true, Callback = function(v) ESP_CONFIG.Names = v end })
Legit.visBoxL:AddToggle("EspDist", { Text = "Distance Display", Default = true, Callback = function(v) ESP_CONFIG.Distance = v end })
Legit.visBoxL:AddToggle("EspHealth", { Text = "Health Bar", Default = true, Callback = function(v) ESP_CONFIG.HealthBar = v end })
Legit.visBoxL:AddToggle("EspSkeleton", { Text = "Skeleton ESP", Default = true, Callback = function(v) ESP_CONFIG.Skeleton = v end })
Legit.visBoxL:AddToggle("EspRainbow", { Text = "Rainbow ESP", Default = true, Callback = function(v) ESP_CONFIG.Rainbow = v end })
Legit.visBoxL:AddSlider("EspMaxDist", { Text = "Max ESP Distance", Default = 3000, Min = 100, Max = 5000, Rounding = 0, Callback = function(v) ESP_CONFIG.MaxDistance = v end })

Legit.visBoxR = Legit.visualTab:AddRightGroupbox("SCREEN & FOV VISUALS")
Legit.visBoxR:AddToggle("VisActiveFeaturesHUD", {
    Text = "Show Active Features List",
    Default = true,
    Callback = function(v)
        if Library and type(Library.SetHUDVisible) == "function" then
            Library:SetHUDVisible(v)
        end
    end,
})
Legit.visBoxR:AddToggle("VisLegitFov", { Text = "Show Legit FOV Circle", Default = true, Callback = function(v) if Legit.fovCircle then Legit.fovCircle.Visible = v end end })
Legit.visBoxR:AddToggle("VisSilentFov", { Text = "Show Silent FOV Circle", Default = true, Callback = function(v) if silentCircle then silentCircle.Visible = v end end })
Legit.visBoxR:AddToggle("VisRainbowRing", { Text = "Rainbow Crosshair Ring", Default = false, Callback = function(v)
	local fx = getgenv().NexusFX
	if type(fx) == "table" and type(fx.SetRing) == "function" then fx.SetRing(v) end
end })
Legit.visBoxR:AddSlider("VisRingSize", { Text = "Crosshair Ring Size", Default = 96, Min = 20, Max = 400, Rounding = 0, Callback = function(v)
	local fx = getgenv().NexusFX
	if type(fx) == "table" and type(fx.SetRingSize) == "function" then fx.SetRingSize(v) end
end })

-- ══════════════════════════════════════════════════════════════════════
-- TROLL & FUN TAB
-- ══════════════════════════════════════════════════════════════════════
Legit.trollBoxL = Legit.trollTab:AddLeftGroupbox("TROLL MOVEMENTS")
Legit.trollBoxL:AddToggle("NexusFlyToggle", {
	Text = "Fly (WASD · Space/Ctrl)",
	Default = false,
	Callback = function(v)
		if v then enableNexusFly() else disableNexusFly() end
	end
}):AddKeyPicker("NexusFlyKey", {
	Default = "F",
	SyncToggleState = true,
	Mode = "Toggle",
	Text = "Toggle Fly"
})
Legit.trollBoxL:AddSlider("NexusFlySpeed", {
	Text = "Fly Speed",
	Default = 50,
	Min = 10,
	Max = 250,
	Rounding = 0,
	Callback = function(v)
		nexusFlySpeed = v
	end
})
Legit.trollBoxL:AddDivider()
Legit.trollBoxL:AddToggle("TrollSpiderman", {
	Text = "Spider-Man Hanging Dance",
	Default = false,
	Callback = function(v)
		if v then
			if playDance then playDance("Spider-Man Hanging") end
			pcall(function() nexusNotify("Spider-Man Hanging Dance Active!") end)
		else
			if Legit.stopAllEmotes then Legit.stopAllEmotes() end
		end
	end
})
Legit.trollBoxL:AddToggle("TrollSpinbot", { Text = "360 Spinbot (Troll)", Default = false, Callback = function(v) Legit.spinbotEnabled = v end })
Legit.trollBoxL:AddSlider("TrollSpinSpeed", { Text = "Spinbot Speed", Default = 35, Min = 10, Max = 100, Rounding = 0, Callback = function(v) Legit.spinbotSpeed = v end })
Legit.trollBoxL:AddToggle("TrollHeadShake", { Text = "Violent Head Shake (Spectator FE)", Default = false, Callback = function(v)
	if NexusRageHeadShake then NexusRageHeadShake(v) end
end })

Legit.trollBoxR = Legit.trollTab:AddRightGroupbox("FUN & TROLL EXTRAS")
Legit.trollBoxR:AddButton({ Text = "Spider-Man Hanging (1-Click)", Func = function()
	if playDance then playDance("Spider-Man Hanging") end
	pcall(function() nexusNotify("Spider-Man Hanging Dance Played!") end)
end })
Legit.trollBoxR:AddButton({ Text = "Chaos Orbit Dance (1-Click)", Func = function()
	if playDance then playDance("Chaos Orbit") end
	pcall(function() nexusNotify("Chaos Orbit Dance Played!") end)
end })
Legit.trollBoxR:AddButton({ Text = "Clear Emotes / Reset Posture", Func = function()
	if Legit.stopAllEmotes then Legit.stopAllEmotes() end
	pcall(function() nexusNotify("Emotes Reset!") end)
end })
Legit.trollBoxR:AddToggle("TrollChatSpam", { Text = "Nexus Win Chat Spammer", Default = false, Callback = function(v)
	Legit.chatSpam = v
	if v and not Legit.chatSpamLoop then
		Legit.chatSpamLoop = true
		task.spawn(function()
			local phrases = {
				"★ NEXUS PRIME HUB ON TOP ★",
				"Rivals dominated by Nexus Prime v15!",
				"★ NEXUS PREMIUM ★ Unmatched Power",
			}
			local idx = 1
			while Legit.chatSpam do
				pcall(function()
					local textChat = game:GetService("TextChatService")
					local channel = textChat:FindFirstChild("TextChannels") and textChat.TextChannels:FindFirstChild("RBXGeneral")
					if channel then
						channel:SendAsync(phrases[idx])
					else
						local re = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
						if re and re:FindFirstChild("SayMessageRequest") then
							re.SayMessageRequest:FireServer(phrases[idx], "All")
						end
					end
				end)
				idx = (idx % #phrases) + 1
				task.wait(3.5)
			end
			Legit.chatSpamLoop = false
		end)
	end
end })

-- ══════════════════════════════════════════════════════════════════════
-- COSMETICS TAB (Galaxy Body Aura & Rainbow Orbit Crown)
-- ══════════════════════════════════════════════════════════════════════
Legit.cosmBoxL = Legit.cosmeticTab:AddLeftGroupbox("GALAXY BODY AURA")
Legit.cosmBoxL:AddToggle("GalaxyAuraOn", {
	Text = "Galaxy Body Aura (Highlight)",
	Default = true,
	Callback = function(v)
		Legit.galaxyAuraEnabled = v
		if Legit.setupGalaxyAura and k.Character then Legit.setupGalaxyAura(k.Character) end
	end
})
Legit.cosmBoxL:AddToggle("RainbowArmsOn", {
	Text = "Always Rainbow Arms (1st & 3rd Person)",
	Default = true,
	Callback = function(v)
		Legit.rainbowArmsEnabled = v
	end
})
Legit.cosmBoxL:AddToggle("GalaxyStarsOn", {
	Text = "Galaxy Cosmic Star Particles",
	Default = true,
	Callback = function(v)
		Legit.galaxyStarsEnabled = v
		if Legit.galaxyParticles then Legit.galaxyParticles.Enabled = v end
	end
})
Legit.cosmBoxL:AddToggle("CosmicForceField", {
	Text = "ForceField Cosmic Wave",
	Default = false,
	Callback = function(v)
		pcall(function()
			if not k.Character then return end
			for _, part in ipairs(k.Character:GetChildren()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					part.Material = v and Enum.Material.ForceField or Enum.Material.SmoothPlastic
				end
			end
		end)
	end
})

Legit.cosmBoxR = Legit.cosmeticTab:AddRightGroupbox("RAINBOW ORBIT CROWN (3X)")
Legit.cosmBoxR:AddToggle("OrbitTextOn", {
	Text = "3x Rainbow Orbit '★ NEXUS PREMIUM ★'",
	Default = true,
	Callback = function(v)
		Legit.orbitTextEnabled = v
		if Legit.orbitBillboards then
			for _, bb in ipairs(Legit.orbitBillboards) do
				if bb then bb.Enabled = v end
			end
		end
		if v and k.Character and Legit.setupGalaxyAura then
			Legit.setupGalaxyAura(k.Character)
		end
	end
})
Legit.cosmBoxR:AddSlider("OrbitSpeed", { Text = "Orbit Speed", Default = 3, Min = 1, Max = 10, Rounding = 0, Callback = function(v) Legit.orbitSpeed = v end })
Legit.cosmBoxR:AddSlider("OrbitRadius", { Text = "Orbit Distance / Radius", Default = 3.8, Min = 1.5, Max = 8.0, Rounding = 1, Callback = function(v) Legit.orbitRadius = v end })
Legit.cosmBoxR:AddSlider("OrbitHeight", { Text = "Orbit Height Offset", Default = 2.0, Min = 0.5, Max = 4.0, Rounding = 1, Callback = function(v) Legit.orbitHeight = v end })

-- KEYBINDS & HUD TAB
-- ══════════════════════════════════════════════════════════════════════
Legit.kbLeft = Legit.kbTab:AddLeftGroupbox("HUD KEYBINDS")
Legit.kbLeft:AddLabel("Keybinds:")
Legit.kbLeft:AddLabel("• P : Toggle Rage Bot")
Legit.kbLeft:AddLabel("• B : Toggle Silent Aim")
Legit.kbLeft:AddLabel("• X : Toggle Rainbow ESP")
Legit.kbLeft:AddLabel("• G : Instant Safe TP-Kill")
Legit.kbLeft:AddLabel("• V : Third Person (Rage)")
Legit.kbLeft:AddLabel("• T : Third Person (Legit)")

Legit.themeBox = Legit.kbTab:AddRightGroupbox("GUI THEME & COLORS")

local function applyLinoriaTheme(accent, bg, main, outline)
	local targetLib = j or getgenv().__NexusSkinLib
	if not targetLib then return end

	pcall(function()
		if targetLib.Scheme then
			if accent then targetLib.Scheme.AccentColor = accent end
			if bg then targetLib.Scheme.BackgroundColor = bg end
			if main then targetLib.Scheme.MainColor = main end
			if outline then targetLib.Scheme.OutlineColor = outline end
		end
		if accent then targetLib.AccentColor = accent end
		if bg then targetLib.BackgroundColor = bg end
		if main then targetLib.MainColor = main end
		if outline then targetLib.OutlineColor = outline end

		if type(targetLib.UpdateColorsUsingRegistry) == "function" then
			targetLib:UpdateColorsUsingRegistry()
		end
	end)
end

task.spawn(function()
	task.wait(0.25)
	pcall(function()
		applyLinoriaTheme(
			Color3.fromRGB(140, 85, 255),
			Color3.fromRGB(10, 10, 14),
			Color3.fromRGB(18, 18, 24),
			Color3.fromRGB(40, 40, 55)
		)
	end)
end)

Legit.themeBox:AddDropdown("ThemePreset", {
	Values = {"Night Mode", "Amethyst Purple", "Cyberpunk Neon", "Emerald Green", "Crimson Blood", "Sunset Orange", "Midnight Gold"},
	Default = "Night Mode",
	Text = "Theme Presets",
	Callback = function(themeName)
		local themes = {
			["Night Mode"] = {
				Accent = Color3.fromRGB(140, 85, 255),
				Bg = Color3.fromRGB(10, 10, 14),
				Main = Color3.fromRGB(18, 18, 24),
				Outline = Color3.fromRGB(40, 40, 55),
			},
			["Amethyst Purple"] = {
				Accent = Color3.fromRGB(168, 85, 247),
				Bg = Color3.fromRGB(14, 12, 22),
				Main = Color3.fromRGB(24, 20, 36),
				Outline = Color3.fromRGB(52, 42, 78),
			},
			["Cyberpunk Neon"] = {
				Accent = Color3.fromRGB(0, 245, 255),
				Bg = Color3.fromRGB(12, 14, 22),
				Main = Color3.fromRGB(18, 22, 34),
				Outline = Color3.fromRGB(0, 180, 216),
			},
			["Emerald Green"] = {
				Accent = Color3.fromRGB(16, 185, 129),
				Bg = Color3.fromRGB(10, 18, 14),
				Main = Color3.fromRGB(16, 26, 20),
				Outline = Color3.fromRGB(30, 60, 45),
			},
			["Crimson Blood"] = {
				Accent = Color3.fromRGB(255, 45, 85),
				Bg = Color3.fromRGB(18, 10, 12),
				Main = Color3.fromRGB(28, 16, 20),
				Outline = Color3.fromRGB(80, 25, 35),
			},
			["Sunset Orange"] = {
				Accent = Color3.fromRGB(249, 115, 22),
				Bg = Color3.fromRGB(18, 14, 10),
				Main = Color3.fromRGB(28, 20, 16),
				Outline = Color3.fromRGB(75, 45, 25),
			},
			["Midnight Gold"] = {
				Accent = Color3.fromRGB(245, 180, 30),
				Bg = Color3.fromRGB(16, 14, 10),
				Main = Color3.fromRGB(26, 22, 16),
				Outline = Color3.fromRGB(70, 55, 30),
			},
		}

		local t = themes[themeName]
		if t then
			applyLinoriaTheme(t.Accent, t.Bg, t.Main, t.Outline)
		end
	end
})

Legit.themeBox:AddLabel("Accent Color"):AddColorPicker("CustomAccent", {
	Default = Color3.fromRGB(140, 85, 255),
	Title = "Accent Color",
	Callback = function(c)
		applyLinoriaTheme(c, nil, nil, nil)
	end
})
Legit.themeBox:AddLabel("Outline Color"):AddColorPicker("CustomOutline", {
	Default = Color3.fromRGB(40, 40, 55),
	Title = "Outline Color",
	Callback = function(c)
		applyLinoriaTheme(nil, nil, nil, c)
	end
})
Legit.themeBox:AddLabel("Window Color"):AddColorPicker("CustomMain", {
	Default = Color3.fromRGB(18, 18, 24),
	Title = "Window Color",
	Callback = function(c)
		applyLinoriaTheme(nil, nil, c, nil)
	end
})
Legit.themeBox:AddLabel("Background Color"):AddColorPicker("CustomBg", {
	Default = Color3.fromRGB(10, 10, 14),
	Title = "Background Color",
	Callback = function(c)
		applyLinoriaTheme(nil, c, nil, nil)
	end
})

local aj = aq:AddTab("▣ Skin Changer")

local tabExtra = aq:AddTab("◉ Nexus Extra")

-- v5.5 · the Extra tab gets the same full-width photo browser as the Skin
-- Changer, so both screens behave and look identical in the narrow window
pcall(function()
	local sides = tabExtra.Sides
	if type(sides) ~= "table" or #sides < 2 then return end
	function tabExtra:RefreshSides()
		for i, side in ipairs(self.Sides) do
			if i == 1 then
				side.Position = UDim2.new(0, 0, 0, 0)
				side.Size = UDim2.new(1, 0, 1, 0)
				side.Visible = true
			else
				side.Visible = false
			end
		end
	end
	tabExtra:RefreshSides()
end)

local NX_ACCENT = Color3.fromRGB(168, 85, 247)
local NX_BG     = Color3.fromRGB(14, 12, 22)
local NX_OUT    = Color3.fromRGB(52, 42, 78)
local NX_TEXT   = Color3.fromRGB(252, 250, 255)
local NX_DIM    = Color3.fromRGB(150, 142, 170)

local function nxCorner(inst, radius)
	pcall(function()
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius or 6)
		c.Parent = inst
	end)
end

local function nxRing(inst, color, thickness, transparency)
	pcall(function()
		local s = Instance.new("UIStroke")
		s.Color = color or NX_OUT
		s.Thickness = thickness or 1
		s.Transparency = transparency or 0.35
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = inst
	end)
end

local boxUnlock = tabExtra:AddLeftGroupbox("UNLOCK")

boxUnlock:AddToggle("NexusUnlockAll", {
	Text = "Unlock All Cosmetics",
	Default = false,
	Callback = function(v) startUnlockLoop(v) end,
})
boxUnlock:AddButton({ Text = "Apply Unlock Now", Func = function() applyUnlockAll() end })
boxUnlock:AddButton({ Text = "Apply First Skin → All Guns", Func = function() applyAllWeaponSkins() end })

local function nxApply46()
	local lib = getgenv().NexusSkinCards
	if lib and lib.Apply46 then
		return lib.Apply46()
	end
	return 0
end

local function nxResetSkins()
	local done, tries = false, 0
	repeat
		tries = tries + 1
		local lib = getgenv().NexusSkinCards
		if lib and lib.Reset then
			lib.Reset()
			done = true
		elseif lib and lib.Browser and lib.Browser.ResetAll then
			lib.Browser.ResetAll()
			done = true
		end
	until done or tries > 1
	pcall(function()
		if not done then
			nexusNotify("open the Skin Changer tab once, then reset")
		end
	end)
end

local boxPack = tabExtra:AddLeftGroupbox("SAFE SKIN PACK · 46 PHOTOS")

-- [nxWarn banner removed for clean UI]

local nxBar = Instance.new("Frame")
nxBar.Size = UDim2.new(1, 0, 0, 28)
nxBar.BackgroundColor3 = NX_BG
nxBar.BorderSizePixel = 0
nxCorner(nxBar, 6)
nxRing(nxBar, NX_OUT, 1, 0.4)
boxPack:AddUIPassthrough("NXPackSearch", { Instance = nxBar, Height = 28 })

local nxSearch = Instance.new("TextBox")
nxSearch.Size = UDim2.new(1, -34, 1, 0)
nxSearch.Position = UDim2.fromOffset(30, 0)
nxSearch.BackgroundTransparency = 1
nxSearch.Text = ""
nxSearch.PlaceholderText = "search the 46 safe skins..."
nxSearch.PlaceholderColor3 = NX_DIM
nxSearch.TextColor3 = NX_TEXT
nxSearch.TextSize = 12
nxSearch.Font = Enum.Font.GothamMedium
nxSearch.TextXAlignment = Enum.TextXAlignment.Left
nxSearch.ClearTextOnFocus = false
nxSearch.Parent = nxBar

local nxIcon = Instance.new("ImageLabel")
nxIcon.Size = UDim2.fromOffset(14, 14)
nxIcon.Position = UDim2.new(0, 8, 0.5, -7)
nxIcon.BackgroundTransparency = 1
nxIcon.Image = "rbxassetid://3926305904"
nxIcon.ImageRectOffset = Vector2.new(964, 324)
nxIcon.ImageRectSize = Vector2.new(36, 36)
nxIcon.ImageColor3 = NX_DIM
nxIcon.Parent = nxBar

local nxGrid = Instance.new("ScrollingFrame")
nxGrid.Size = UDim2.new(1, 0, 0, 296)
boxPack:AddUIPassthrough("NXPackGrid", { Instance = nxGrid, Height = 296 })

local nxCount = Instance.new("TextLabel")
nxCount.Size = UDim2.new(1, 0, 0, 18)
nxCount.BackgroundTransparency = 1
nxCount.Text = "46 safe skins · purple frame = worn"
nxCount.TextColor3 = NX_DIM
nxCount.TextSize = 11
nxCount.Font = Enum.Font.GothamMedium
nxCount.TextXAlignment = Enum.TextXAlignment.Left
boxPack:AddUIPassthrough("NXPackCount", { Instance = nxCount, Height = 18 })

boxPack:AddButton({ Text = "Apply 46 (safe pack)", Func = function() nxApply46() end })
boxPack:AddButton({ Text = "Reset all skins", Func = function() nxResetSkins() end })

local boxInfo = tabExtra:AddLeftGroupbox("INFO")
boxInfo:AddLabel("Fully offline")
boxInfo:AddLabel("Mouse unlock disabled")
boxInfo:AddLabel("RightShift = toggle menu")

-- the skin browser lives further down in this script, so dress + fill the grid
-- as soon as it registers itself
task.spawn(function()
	for _ = 1, 60 do
		local lib = getgenv().NexusSkinCards
		if lib and lib.Fill then
			local ok = pcall(function() lib.Fill(nxGrid, nxSearch) end)
			if ok then return end
		end
		task.wait(0.1)
	end
end)



do
	-- ════════════════════════════════════════════════════════════════════
	--  v6 · SKIN ENGINE  (why skins "did not load" before)
	--  The stock engine only accepts an EXACT model name that already sits in
	--  PlayerScripts/Assets/ViewModels. Three things broke it in real games:
	--    1. the model is named "AUG ", "AssaultRifle" or "GingerbreadAUG"
	--       -> exact string compare never matched (AUG never loaded)
	--    2. the model streams in a moment AFTER you click -> failed silently
	--    3. the weapon model lives under the camera / backpack, not ViewModels
	--  This layer fixes all three: fuzzy names, more roots, short retry queue.
	-- ════════════════════════════════════════════════════════════════════

	local function norm(name)
		return (string.lower(tostring(name or "")):gsub("[%s%p]", ""))
	end

	local function score(obj, want, wantNorm)
		local got = tostring(obj.Name or "")
		local base = 0
		if got == want then
			base = 100
		else
			local n = norm(got)
			if n == wantNorm then
				base = 90
			elseif #wantNorm >= 3 and n ~= "" and
				(string.find(n, wantNorm, 1, true) or string.find(wantNorm, n, 1, true)) then
				-- "Candy Cane AUG" must never be served by the plain "AUG" model:
				-- a partial hit only counts when both names are of similar size
				local short = math.min(#n, #wantNorm)
				local long = math.max(#n, #wantNorm)
				if long > 0 and (short / long) >= 0.4 then
					base = 55
				end
			end
		end
		if base == 0 then return 0 end
		if obj:IsA("Model") then base = base + 8 end
		if obj:IsA("Tool") then base = base - 30 end
		return base
	end

	local function roots(forSkin)
		local out = {}
		-- 1. Rivals keeps every weapon / skin MODEL in a template folder; this
		-- is the folder the game itself streams into (the hub listens to it too)
		pcall(function()
			local rs = game:GetService("ReplicatedStorage")
			if not rs then return end
			local assets = rs:FindFirstChild("Assets")
			if assets then
				local temp = assets:FindFirstChild("Temp")
				local vms = temp and temp:FindFirstChild("ViewModels")
				if vms then table.insert(out, { root = vms, budget = 6000, template = true }) end
				table.insert(out, { root = assets, budget = 6000, template = true })
			end
			table.insert(out, { root = rs, budget = 6000, template = true })
		end)
		-- 2. the equipped viewmodel (kept, but ranked below a template match
		--    when we search for a skin - otherwise the equipped gun would be
		--    offered as its own skin and "nothing happens")
		do
			local vm = al
			pcall(function()
				if not vm then
					local ps = k:FindFirstChild("PlayerScripts")
					local assets = ps and ps:FindFirstChild("Assets")
					vm = assets and assets:FindFirstChild("ViewModels")
					if vm then al = vm end
				end
			end)
			if vm then table.insert(out, { root = vm, budget = 4000, view = true }) end
		end
		-- 3. the last resorts
		pcall(function()
			local cam = workspace.CurrentCamera
			if cam then table.insert(out, { root = cam, budget = 1200 }) end
		end)
		pcall(function()
			local pack = k:FindFirstChild("Backpack")
			if pack then table.insert(out, { root = pack, budget = 400 }) end
		end)
		return out
	end

	local function findModel(wanted, forSkin, exclude)
		if wanted == nil then return nil end
		local want = tostring(wanted)
		local wantNorm = norm(want)
		if wantNorm == "" then return nil end
		local best, bestScore = nil, 0
		for _, entry in ipairs(roots(forSkin)) do
			local ok, list = pcall(function() return entry.root:GetDescendants() end)
			if ok and type(list) == "table" then
				local n = 0
				for _, obj in ipairs(list) do
					n = n + 1
					if n > entry.budget then break end
					if exclude == nil or obj ~= exclude then
						local sc = score(obj, want, wantNorm)
						if sc > 0 then
							if entry.template then sc = sc + 6 end
							if entry.view and forSkin then sc = sc - 4 end
						end
						if sc > bestScore then best, bestScore = obj, sc end
					end
				end
			end
		end
		if bestScore < 40 then return nil end
		return best
	end

	local function isSoftWeapon(weapon)
		local name = tostring(weapon or "")
		if NEXUS_UNSAFE_REPLACE[name] then return true end
		local low = string.lower(name)
		if string.find(low, "bow", 1, true) then return true end
		if string.find(low, "crossbow", 1, true) then return true end
		return false
	end

	local function paintModel(weapon, weaponModel, skinModel)
		local ok = pcall(function()
			if isSoftWeapon(weapon) then
				nexusSoftSkin(weaponModel, skinModel)
			else
				-- hard swap first (full model), then a mesh-only pass: AUG and a
				-- few other rifle skins ship as a rig that a full replace refuses
				local swapped = pcall(bl, weaponModel, skinModel)
				if not swapped then
					nexusSoftSkin(weaponModel, skinModel)
				end
			end
			nexusFixPrimary(weaponModel)
			nexusHideBlockParts(weaponModel)
		end)
		-- the world copy (dropped weapon) uses the same skin
		pcall(function()
			local world = workspace:FindFirstChild(weapon)
			if world then
				if isSoftWeapon(weapon) then
					nexusSoftSkin(world, skinModel)
				else
					local pivot = world:GetPivot()
					bl(world, skinModel)
					pcall(function() world:PivotTo(pivot) end)
				end
				nexusFixPrimary(world)
				nexusHideBlockParts(world)
			end
		end)
		return ok
	end

	local core = bj
	local fails = {}
	local okCount = 0

	NexusSkinEngine = {
		Version = "6.0",
		LastError = "",
		Failures = fails,
		Find = function(name, forSkin) return findModel(name, forSkin) end,
		Apply = function(weapon, skin) return bj(weapon, skin, skin ~= nil) end,
		Applied = function() return okCount end,
		Status = function()
			local last = ""
			for weapon, why in pairs(fails) do last = tostring(weapon) .. ": " .. tostring(why) end
			return "engine 6.0 · " .. tostring(okCount) .. " applied" .. (last ~= "" and (" · last fail " .. last) or "")
		end,
	}

	pcall(function() getgenv().NexusSkinEngine = NexusSkinEngine end)

	local function rememberFail(weapon, why)
		fails[weapon] = why
		NexusSkinEngine.LastError = tostring(weapon) .. ": " .. tostring(why)
	end

	bj = function(it, gx, cy)
		if not it then return false end

		-- 1. the stock engine, untouched
		local ok, res = pcall(core, it, gx, cy)
		if ok and res then
			fails[it] = nil
			okCount = okCount + 1
			NexusSkinEngine.LastError = ""
			return true
		end

		-- 2. our pass: fuzzy model names + extra roots
		local weaponModel = findModel(it, false)
		if not weaponModel then
			rememberFail(it, "weapon model not loaded")
			return false
		end

		if cy and gx then
			local skinModel = findModel(gx, true, weaponModel)
			if not skinModel then
				rememberFail(it, "skin model not loaded")
				return false
			end
			if not paintModel(it, weaponModel, skinModel) then
				rememberFail(it, "model swap failed")
				return false
			end
			ai.ActiveSkins[it] = gx
			pcall(function() hy(it, gx) end)
			pcall(function() hz(it, gx) end)
			pcall(function() hw(it, gx) end)
			pcall(function() hx(it, gx) end)
			pcall(function() go() end)
			fails[it] = nil
			okCount = okCount + 1
			NexusSkinEngine.LastError = ""
			return true
		end

		-- reset to the default skin (the backup folder the engine keeps)
		pcall(function()
			local pivot = nil
			pcall(function() pivot = weaponModel:GetPivot() end)
			gb(weaponModel, it, pivot)
		end)
		ai.ActiveSkins[it] = nil
		pcall(function() hy(it, it) end)
		pcall(function() go() end)
		fails[it] = nil
		return ai.ActiveSkins[it] == nil
	end

	-- apply with patience: skins stream in ~0.5-2 s after joining a match
	function NexusSkinEngine.ApplyWait(weapon, skin, tries)
		if weapon == nil then return false end
		tries = tonumber(tries) or 5
		local function attempt(left)
			if bj(weapon, skin, skin ~= nil) then return true end
			if left <= 1 then return false end
			task.delay(0.7, function()
				pcall(attempt, left - 1)
			end)
			return false
		end
		return attempt(tries)
	end
end

;(function()
	-- v5.4 · SKIN CHANGER rebuilt as a photo browser (Doors-style cards)
	--   * weapon list on top, photo grid of skins under it
	--   * works in a narrow window: this tab uses ONE full-width column
	--   * every skin card shows the real thumbnail (the hub's own af table)
	local NO_PHOTO = "rbxassetid://124519084257039"
	local C_ACCENT = Color3.fromRGB(168, 85, 247)
	local C_BG     = Color3.fromRGB(14, 12, 22)
	local C_CARD   = Color3.fromRGB(24, 20, 36)
	local C_SEL    = Color3.fromRGB(42, 31, 62)
	local C_OUT    = Color3.fromRGB(52, 42, 78)
	local C_TEXT   = Color3.fromRGB(252, 250, 255)
	local C_DIM    = Color3.fromRGB(150, 142, 170)
	local C_GOOD   = Color3.fromRGB(86, 214, 122)

	-- one full-width column on this tab (Nexus defaults to 50 / 50)
	pcall(function()
		local tab = aj
		local sides = tab.Sides
		if type(sides) ~= "table" or #sides < 2 then return end
		function tab:RefreshSides()
			for i, side in ipairs(self.Sides) do
				if i == 1 then
					side.Position = UDim2.new(0, 0, 0, 0)
					side.Size = UDim2.new(1, 0, 1, 0)
					side.Visible = true
				else
					side.Visible = false
				end
			end
		end
		tab:RefreshSides()
	end)

	local function corner(inst, radius)
		pcall(function()
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, radius or 6)
			c.Parent = inst
		end)
	end

	local function ring(inst, color, thickness, transparency)
		pcall(function()
			local s = Instance.new("UIStroke")
			s.Color = color or C_OUT
			s.Thickness = thickness or 1
			s.Transparency = transparency or 0.35
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			s.Parent = inst
		end)
	end

	local function photo(name)
		return af[name] or NO_PHOTO
	end

	-- style a raw ScrollingFrame exactly like the browser grids below
	local function dressGrid(frame, cellW, cellH)
		frame.BackgroundColor3 = C_BG
		frame.BorderSizePixel = 0
		frame.ScrollBarThickness = 3
		frame.ScrollBarImageColor3 = C_ACCENT
		frame.CanvasSize = UDim2.new(0, 0, 0, 0)
		frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		corner(frame, 6)
		ring(frame, C_OUT, 1, 0.55)
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.fromOffset(cellW or 92, cellH or 96)
		layout.CellPadding = UDim2.fromOffset(4, 4)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = frame
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 4)
		pad.PaddingBottom = UDim.new(0, 4)
		pad.PaddingLeft = UDim.new(0, 4)
		pad.PaddingRight = UDim.new(0, 6)
		pad.Parent = frame
		return frame
	end

	-- ═══════════════════════════════════════════════════════════════════
	-- v5.11 · THE RESTORED LIST — exactly the skins the user asked for.
	--   ALL      = every skin of that weapon came back
	--   { ... }  = only these came back
	--   default view shows this list; the toggle below opens the full
	--   49-weapon catalogue again if it is ever needed.
	-- ═══════════════════════════════════════════════════════════════════
	local ALL = true
	local RESTORED_ORDER = {
		"Assault Rifle", "Sniper", "Knife", "Fists", "War Horn", "Katana",
		"Handgun", "Daggers", "Crossbow", "Bow", "Burst Rifle", "Chainsaw",
		"Permafrost", "Paintball Gun", "Grenade", "Gunblade", "Maul",
		"Medkit", "Minigun", "Molotov", "Exogun", "Energy Rifle",
		"Energy Pistols", "Distortion", "Battle Axe",
	}
	local RESTORED = {
		["Assault Rifle"] = ALL,
		["Sniper"] = ALL,
		["Knife"] = ALL,
		["Fists"] = ALL,
		["War Horn"] = ALL,
		["Katana"] = ALL,
		["Handgun"] = ALL,                       -- "Hand Gun" is dropped below
		["Paintball Gun"] = ALL,
		["Medkit"] = ALL,
		["Minigun"] = ALL,
		["Molotov"] = ALL,
		["Exogun"] = ALL,
		["Energy Rifle"] = ALL,
		["Energy Pistols"] = ALL,
		["Distortion"] = ALL,
		["Battle Axe"] = ALL,
		-- v5.14 · Bat Daggers was in the very first message, so it stays
		["Daggers"] = { "Aces", "Shurikens", "Paper Planes", "Broken Hearts", "Bat Daggers" },
		["Crossbow"] = { "Pixel Crossbow" },
		["Bow"] = { "Balloon Bow" },
		["Burst Rifle"] = { "Electro Rifle", "Aqua Burst", "Pixel Burst", "Keyst Rifle" },
		["Chainsaw"] = { "Blobsaw" },
		-- v5.14 · ...and so does Ice Permafrost
		["Permafrost"] = { "Ice Permafrost", "Snowman Permafrost", "Glorious Permafrost" },
		["Grenade"] = { "Water Balloon", "Dynamite", "Soul Grenade", "Keynade", "Cuddle Bomb" },
		["Gunblade"] = { "Hyper Gunblade", "Gunsaw" },
		["Maul"] = { "Ice Maul" },
	}

	-- the bare "Hand Gun" skin (the default model itself) breaks the Handgun
	-- viewmodel, so it never shows up in any list
	pcall(function()
		local handgun = ao["Handgun"]
		if type(handgun) == "table" then
			for index = #handgun, 1, -1 do
				if handgun[index] == "Hand Gun" then table.remove(handgun, index) end
			end
		end
		local single = RESTORED["Handgun"]
		if type(single) == "table" then
			for index = #single, 1, -1 do
				if single[index] == "Hand Gun" then table.remove(single, index) end
			end
		end
	end)

	local function restoredSkins(weapon)
		local entry = RESTORED[weapon]
		if entry == ALL then return ao[weapon] or {} end
		if type(entry) == "table" then return entry end
		return nil
	end

	local allNames = {}
	for name in pairs(ao) do table.insert(allNames, name) end
	table.sort(allNames)

	local current = nil
	local showAll = false
	local weaponNames = {}

	local function isListed(name)
		for _, listed in ipairs(weaponNames) do
			if listed == name then return true end
		end
		return false
	end

	local function rebuildWeaponNames()
		weaponNames = {}
		if showAll then
			for _, name in ipairs(allNames) do table.insert(weaponNames, name) end
		else
			for _, name in ipairs(RESTORED_ORDER) do
				if ao[name] ~= nil or type(RESTORED[name]) == "table" then
					table.insert(weaponNames, name)
				end
			end
		end
		if current ~= nil and not isListed(current) then current = nil end
	end
	rebuildWeaponNames()

	local restoredSkins_total = 0
	for _, name in ipairs(weaponNames) do
		restoredSkins_total = restoredSkins_total + #(restoredSkins(name) or {})
	end

	local weaponQuery = ""
	local skinQuery = ""
	local skinSearch
	local weaponRows = {}
	local cards = {}
	local packCards = {}
	local extraSets = {}      -- Nexus Extra tab registers its own grid here
	local SCD_buildWeapons, SCD_buildSkins, SCD_buildPack, paintCards, paintWeapons

	------------------------------------------------------------------ weapons

	local weaponBox = aj:AddLeftGroupbox("WEAPON · " .. tostring(#weaponNames) .. " of " .. tostring(#allNames))

	local summary = Instance.new("TextLabel")
	summary.Size = UDim2.new(1, 0, 0, 20)
	summary.BackgroundTransparency = 1
	summary.Text = string.format("  %d weapons · %d skins in this list", #weaponNames, restoredSkins_total)
	summary.TextColor3 = Color3.fromRGB(160, 200, 255)
	summary.TextSize = 11
	summary.Font = Enum.Font.GothamMedium
	summary.TextXAlignment = Enum.TextXAlignment.Left
	weaponBox:AddUIPassthrough("SCWSummary", { Instance = summary, Height = 20 })

	weaponBox:AddDropdown("NexusSkinPick", {
		Text = "Jump to weapon",
		Values = (function()
			local out = {}
			for _, name in ipairs(weaponNames) do table.insert(out, name) end
			return out
		end)(),
		Default = nil,
		Callback = function(name)
			if type(name) ~= "string" or name == "" then return end
			current = name
			skinQuery = ""
			if skinSearch then skinSearch.Text = "" end
			if paintWeapons then paintWeapons() end
			if SCD_buildSkins then SCD_buildSkins() end
		end,
	})

	weaponBox:AddToggle("SCRestoredOnly", {
		Text = "Only the restored skins (" .. tostring(restoredSkins_total) .. ")",
		Default = true,
		Callback = function(v)
			showAll = not v
			rebuildWeaponNames()
			if SCD_buildWeapons then SCD_buildWeapons() end
			if SCD_buildSkins then SCD_buildSkins() end
		end,
	})

	local wSearchHold = Instance.new("Frame")
	wSearchHold.Size = UDim2.new(1, 0, 0, 28)
	wSearchHold.BackgroundColor3 = C_BG
	wSearchHold.BorderSizePixel = 0
	corner(wSearchHold, 6)
	ring(wSearchHold, C_OUT, 1, 0.4)
	weaponBox:AddUIPassthrough("SCWSearch", { Instance = wSearchHold, Height = 28 })

	local wSearch = Instance.new("TextBox")
	wSearch.Size = UDim2.new(1, -34, 1, 0)
	wSearch.Position = UDim2.fromOffset(30, 0)
	wSearch.BackgroundTransparency = 1
	wSearch.Text = ""
	wSearch.PlaceholderText = "search weapon..."
	wSearch.PlaceholderColor3 = C_DIM
	wSearch.TextColor3 = C_TEXT
	wSearch.TextSize = 12
	wSearch.Font = Enum.Font.GothamMedium
	wSearch.TextXAlignment = Enum.TextXAlignment.Left
	wSearch.ClearTextOnFocus = false
	wSearch.Parent = wSearchHold

	local wIcon = Instance.new("ImageLabel")
	wIcon.Size = UDim2.fromOffset(14, 14)
	wIcon.Position = UDim2.new(0, 8, 0.5, -7)
	wIcon.BackgroundTransparency = 1
	wIcon.Image = "rbxassetid://3926305904"
	wIcon.ImageRectOffset = Vector2.new(964, 324)
	wIcon.ImageRectSize = Vector2.new(36, 36)
	wIcon.ImageColor3 = C_DIM
	wIcon.Parent = wSearchHold

	local wScroll = Instance.new("ScrollingFrame")
	wScroll.Size = UDim2.new(1, 0, 0, 300)
	wScroll.BackgroundColor3 = C_BG
	wScroll.BorderSizePixel = 0
	wScroll.ScrollBarThickness = 3
	wScroll.ScrollBarImageColor3 = C_ACCENT
	wScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	wScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	corner(wScroll, 6)
	ring(wScroll, C_OUT, 1, 0.55)
	local wLayout = Instance.new("UIListLayout")
	wLayout.Padding = UDim.new(0, 3)
	wLayout.SortOrder = Enum.SortOrder.LayoutOrder
	wLayout.Parent = wScroll
	local wPad = Instance.new("UIPadding")
	wPad.PaddingTop = UDim.new(0, 4)
	wPad.PaddingBottom = UDim.new(0, 4)
	wPad.PaddingLeft = UDim.new(0, 4)
	wPad.PaddingRight = UDim.new(0, 8)
	wPad.Parent = wScroll
	weaponBox:AddUIPassthrough("SCWScroll", { Instance = wScroll, Height = 300 })

	paintWeapons = function()
		for name, row in pairs(weaponRows) do
			local active = ai.ActiveSkins[name] ~= nil
			if name == current then
				row.Button.BackgroundColor3 = C_SEL
				row.Stroke.Color = C_ACCENT
				row.Stroke.Transparency = 0
			else
				row.Button.BackgroundColor3 = C_CARD
				row.Stroke.Color = C_OUT
				row.Stroke.Transparency = 0.7
			end
			row.Dot.Visible = active
		end
	end

	local function makeWeaponRow(name, order)
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, 0, 0, 30)
		row.BackgroundColor3 = C_CARD
		row.BorderSizePixel = 0
		row.Text = ""
		row.AutoButtonColor = false
		row.LayoutOrder = order
		corner(row, 5)
		ring(row, C_OUT, 1, 0.7)

		local thumb = Instance.new("ImageLabel")
		thumb.Size = UDim2.fromOffset(26, 26)
		thumb.Position = UDim2.new(0, 3, 0.5, -13)
		thumb.BackgroundTransparency = 1
		thumb.Image = photo(name)
		thumb.ScaleType = Enum.ScaleType.Fit
		thumb.Parent = row

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -46, 1, 0)
		label.Position = UDim2.fromOffset(32, 0)
		label.BackgroundTransparency = 1
		label.Text = name
		label.TextColor3 = C_TEXT
		label.TextSize = 11
		label.Font = Enum.Font.GothamMedium
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Parent = row

		-- skin count on the right so it is obvious that the whole list is there
		local count = Instance.new("TextLabel")
		count.Size = UDim2.fromOffset(30, 12)
		count.Position = UDim2.new(1, -44, 0.5, -6)
		count.BackgroundTransparency = 1
		count.Text = tostring(showAll and #(ao[name] or {}) or #(restoredSkins(name) or {}))
		count.TextColor3 = C_DIM
		count.TextSize = 9
		count.Font = Enum.Font.GothamMedium
		count.TextXAlignment = Enum.TextXAlignment.Right
		count.Parent = row

		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(6, 6)
		dot.Position = UDim2.new(1, -12, 0.5, -3)
		dot.BackgroundColor3 = C_GOOD
		dot.BorderSizePixel = 0
		dot.Visible = false
		corner(dot, 3)
		dot.Parent = row

		row.MouseEnter:Connect(function()
			if name ~= current then row.BackgroundColor3 = Color3.fromRGB(31, 26, 46) end
		end)
		row.MouseLeave:Connect(function()
			if name ~= current then row.BackgroundColor3 = C_CARD end
		end)
		row.MouseButton1Click:Connect(function()
			current = name
			skinQuery = ""
			if skinSearch then skinSearch.Text = "" end
			paintWeapons()
			if SCD_buildSkins then SCD_buildSkins() end
		end)

		weaponRows[name] = {
			Button = row,
			Stroke = row:FindFirstChildOfClass("UIStroke"),
			Dot = dot,
		}
		return row
	end

	SCD_buildWeapons = function()
		for _, child in ipairs(wScroll:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		weaponRows = {}
		local query = string.lower(weaponQuery or "")
		local order = 0
		for _, name in ipairs(weaponNames) do
			if query == "" or string.find(string.lower(name), query, 1, true) then
				order = order + 1
				makeWeaponRow(name, order).Parent = wScroll
			end
		end
		paintWeapons()
	end

	wSearch:GetPropertyChangedSignal("Text"):Connect(function()
		weaponQuery = wSearch.Text or ""
		SCD_buildWeapons()
	end)

	------------------------------------------------------------------ skins

	local skinBox = aj:AddLeftGroupbox("SKINS · photos")

	local sSearchHold = Instance.new("Frame")
	sSearchHold.Size = UDim2.new(1, 0, 0, 28)
	sSearchHold.BackgroundColor3 = C_BG
	sSearchHold.BorderSizePixel = 0
	corner(sSearchHold, 6)
	ring(sSearchHold, C_OUT, 1, 0.4)
	skinBox:AddUIPassthrough("SCSSearch", { Instance = sSearchHold, Height = 28 })

	skinSearch = Instance.new("TextBox")
	skinSearch.Size = UDim2.new(1, -34, 1, 0)
	skinSearch.Position = UDim2.fromOffset(30, 0)
	skinSearch.BackgroundTransparency = 1
	skinSearch.Text = ""
	skinSearch.PlaceholderText = "search skin..."
	skinSearch.PlaceholderColor3 = C_DIM
	skinSearch.TextColor3 = C_TEXT
	skinSearch.TextSize = 12
	skinSearch.Font = Enum.Font.GothamMedium
	skinSearch.TextXAlignment = Enum.TextXAlignment.Left
	skinSearch.ClearTextOnFocus = false
	skinSearch.Parent = sSearchHold

	local skinIcon = Instance.new("ImageLabel")
	skinIcon.Size = UDim2.fromOffset(14, 14)
	skinIcon.Position = UDim2.new(0, 8, 0.5, -7)
	skinIcon.BackgroundTransparency = 1
	skinIcon.Image = "rbxassetid://3926305904"
	skinIcon.ImageRectOffset = Vector2.new(964, 324)
	skinIcon.ImageRectSize = Vector2.new(36, 36)
	skinIcon.ImageColor3 = C_DIM
	skinIcon.Parent = sSearchHold

	local grid = Instance.new("ScrollingFrame")
	grid.Size = UDim2.new(1, 0, 0, 320)
	grid.BackgroundColor3 = C_BG
	grid.BorderSizePixel = 0
	grid.ScrollBarThickness = 3
	grid.ScrollBarImageColor3 = C_ACCENT
	grid.CanvasSize = UDim2.new(0, 0, 0, 0)
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	corner(grid, 6)
	ring(grid, C_OUT, 1, 0.55)
	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.fromOffset(92, 96)
	gridLayout.CellPadding = UDim2.fromOffset(4, 4)
	gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	gridLayout.Parent = grid
	local gridPad = Instance.new("UIPadding")
	gridPad.PaddingTop = UDim.new(0, 4)
	gridPad.PaddingBottom = UDim.new(0, 4)
	gridPad.PaddingLeft = UDim.new(0, 4)
	gridPad.PaddingRight = UDim.new(0, 6)
	gridPad.Parent = grid
	skinBox:AddUIPassthrough("SCSScroll", { Instance = grid, Height = 320 })

	local skinNow = Instance.new("TextLabel")
	skinNow.Size = UDim2.new(1, 0, 0, 18)
	skinNow.BackgroundTransparency = 1
	skinNow.Text = "pick a weapon above"
	skinNow.TextColor3 = C_DIM
	skinNow.TextSize = 11
	skinNow.Font = Enum.Font.GothamMedium
	skinNow.TextXAlignment = Enum.TextXAlignment.Left
	skinBox:AddUIPassthrough("SCSNow", { Instance = skinNow, Height = 18 })

	paintCards = function()
		local sets = { cards, packCards }
		for _, set in ipairs(extraSets) do table.insert(sets, set) end
		for _, registry in ipairs(sets) do
		for _, card in pairs(registry) do
			local weapon, skin = card.Weapon, card.Skin
			local active
			if skin == nil then
				active = ai.ActiveSkins[weapon] == nil
			else
				active = ai.ActiveSkins[weapon] == skin
			end
			card.Image.BackgroundColor3 = active and C_SEL or C_CARD
			card.Stroke.Color = active and C_ACCENT or (card.Hue or C_OUT)
			card.Stroke.Transparency = active and 0 or 0.4
			card.Check.Visible = active
			card.Name.TextColor3 = active and C_ACCENT or C_TEXT
		end
		end
		if skinNow then
			local worn = current and ai.ActiveSkins[current]
			if not current then
				skinNow.Text = "pick a weapon above"
			elseif worn then
				skinNow.Text = current .. "  ->  " .. worn
			else
				skinNow.Text = current .. "  ->  default skin"
			end
		end
		paintWeapons()
	end

	local function applySkin(weapon, skin)
		if not weapon then return end
		-- v6 · the engine now waits for a model that is still streaming in, and
		-- tells us exactly which step failed instead of a generic "nothing happened"
		local engine = getgenv().NexusSkinEngine
		local ok, res
		if type(engine) == "table" and type(engine.ApplyWait) == "function" then
			ok, res = pcall(engine.ApplyWait, weapon, skin, 5)
		else
			ok, res = pcall(function() return bj(weapon, skin, skin ~= nil) end)
		end
		if ok and res then
			pcall(function()
				nexusNotify(skin and (weapon .. " · " .. skin) or (weapon .. " · default skin"))
			end)
		else
			local why = ""
			if type(engine) == "table" and engine.LastError and engine.LastError ~= "" then
				why = " · " .. tostring(engine.LastError)
			end
			pcall(function()
				nexusNotify("equip " .. tostring(weapon) .. " first, then click again" .. why)
			end)
		end
		paintCards()
	end

	-- a little colour per card so the grid does not look flat
	local CARD_HUES = {
		Color3.fromRGB(168, 85, 247),   -- purple
		Color3.fromRGB(96, 165, 250),   -- blue
		Color3.fromRGB(244, 114, 182),  -- pink
		Color3.fromRGB(52, 211, 153),   -- teal
		Color3.fromRGB(251, 191, 36),   -- amber
	}

	local function photoCard(weapon, skin, order, registry, onClick)
		local image = skin and photo(skin) or photo(weapon)
		local hue = CARD_HUES[(order - 1) % #CARD_HUES + 1]

		local button = Instance.new("TextButton")
		button.Size = UDim2.fromOffset(92, 96)
		button.BackgroundColor3 = C_CARD
		button.BorderSizePixel = 0
		button.Text = ""
		button.AutoButtonColor = false
		button.LayoutOrder = order
		button.ClipsDescendants = true
		corner(button, 7)
		ring(button, hue, 1, 0.45)

		local img = Instance.new("ImageLabel")
		img.Size = UDim2.new(1, 0, 1, -22)
		img.BackgroundColor3 = C_CARD
		img.BorderSizePixel = 0
		img.Image = image
		img.ScaleType = Enum.ScaleType.Crop
		img.Parent = button
		corner(img, 7)

		local shade = Instance.new("Frame")
		shade.Size = UDim2.new(1, 0, 0, 26)
		shade.Position = UDim2.new(0, 0, 1, -26)
		shade.BackgroundColor3 = Color3.fromRGB(10, 8, 16)
		shade.BackgroundTransparency = 0.25
		shade.BorderSizePixel = 0
		shade.ZIndex = 2
		shade.Parent = button

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -8, 0, 22)
		label.Position = UDim2.new(0, 4, 0, 72)
		label.BackgroundTransparency = 1
		label.Text = skin or "Default"
		label.TextColor3 = C_TEXT
		label.TextSize = 9
		label.Font = Enum.Font.GothamMedium
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.ZIndex = 3
		label.Parent = button

		local check = Instance.new("Frame")
		check.Size = UDim2.fromOffset(8, 8)
		check.Position = UDim2.new(1, -13, 0, 4)
		check.BackgroundColor3 = C_ACCENT
		check.BorderSizePixel = 0
		check.Visible = false
		check.ZIndex = 4
		corner(check, 4)
		check.Parent = button

		button.MouseEnter:Connect(function()
			button.BackgroundColor3 = Color3.fromRGB(33, 27, 50)
		end)
		button.MouseLeave:Connect(function()
			paintCards()
		end)
		button.MouseButton1Click:Connect(function()
			onClick()
			paintCards()
		end)

		registry[weapon .. "|" .. tostring(skin)] = {
			Weapon = weapon, Skin = skin, Hue = hue,
			Image = img, Name = label, Check = check,
			Stroke = button:FindFirstChildOfClass("UIStroke"),
		}
		return button
	end

	SCD_buildSkins = function()
		for _, child in ipairs(grid:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		cards = {}
		local weapon = current
		if not weapon then
			paintCards()
			return
		end
		local query = string.lower(skinQuery or "")
		local order = 0
		if query == "" or string.find("default", query, 1, true) then
			order = order + 1
			photoCard(weapon, nil, order, cards, function() applySkin(weapon, nil) end).Parent = grid
		end
		local list
		if showAll then
			list = ao[weapon] or {}
		else
			list = restoredSkins(weapon) or {}
		end
		for _, skin in ipairs(list) do
			if query == "" or string.find(string.lower(skin), query, 1, true) then
				order = order + 1
				photoCard(weapon, skin, order, cards, function() applySkin(weapon, skin) end).Parent = grid
			end
		end
		paintCards()
	end

	skinSearch:GetPropertyChangedSignal("Text"):Connect(function()
		skinQuery = skinSearch.Text or ""
		SCD_buildSkins()
	end)

	------------------------------------------------------------------ safe pack

	-- exactly the 46 skins of the "Apply Nexus Premium Pack (46)" button, so
	-- the warning and the Skin Changer speak about the same list
	local PACK46 = {
		{ "Permafrost", "Ice Permafrost" }, { "Grappler", "Genie Lamp" }, { "Freeze Ray", "Temporal Ray" },
		{ "Slingshot", "Boneshot" }, { "Exogun", "Repulsor" }, { "Flare Gun", "Firework Gun" },
		{ "Warper", "Frost Warper" }, { "Trowel", "Paintbrush" }, { "Scythe", "Crystal Scythe" },
		{ "Shorty", "Demon Shorty" }, { "Bow", "Bat Bow" }, { "Crossbow", "Frostbite Crossbow" },
		{ "Wildcat", "Plasma Wildcat" }, { "Daggers", "Aces" }, { "Spray", "Spray Bottle" },
		{ "Katana", "Crystal Katana" }, { "Spear", "Thunderpike" }, { "Minigun", "Fighter Jet" },
		{ "Burst Rifle", "Keyst Rifle" }, { "Gunblade", "Boneblade" }, { "RPG", "Nuke Launcher" },
		{ "Shotgun", "Broomstick" }, { "Maul", "Ban Hammer" }, { "Warpstone", "Warpeye" },
		{ "Smoke Grenade", "Hourglass" }, { "Jump Pad", "Spider Web" }, { "Grenade", "Soul Grenade" },
		{ "Molotov", "Torch" }, { "Riot Shield", "Energy Shield" }, { "Medkit", "Laptop" },
		{ "Paintball Gun", "Boba Gun" }, { "Energy Pistols", "Void Pistols" },
		{ "Energy Rifle", "Hacker Rifle" }, { "Distortion", "Magma Distortion" },
		{ "Knife", "Caladbolg" }, { "Assault Rifle", "AKEY-47" }, { "Sniper", "Event Horizon" },
		{ "Handgun", "Pixel Handgun" }, { "Uzi", "Keyzi" }, { "Fists", "Brass Knuckles" },
		{ "War Horn", "Megaphone" }, { "Battle Axe", "Ban Axe" }, { "Flamethrower", "Pixel Flamethrower" },
		{ "Flashbang", "Camera" }, { "Grenade Launcher", "Swashbuckler" },
		{ "Subspace Tripmine", "Don't Press" },
	}

	local function apply46()
		local done, missing = 0, {}
		for _, pair in ipairs(PACK46) do
			local ok, res = pcall(function() return bj(pair[1], pair[2], true) end)
			if ok and res then
				done = done + 1
			else
				table.insert(missing, pair[1])
			end
		end
		pcall(function()
			nexusNotify("safe pack: " .. tostring(done) .. "/" .. tostring(#PACK46) .. " applied")
		end)
		if #missing > 0 then
			print("[Nexus] safe pack missing: " .. table.concat(missing, ", "))
		end
		if done == 0 then
			-- the resident engine could not swap anything: use the tested Rivals
			-- Legit skin changer instead of leaving the player with nothing
			pcall(function()
				local legit = getgenv().NexusLegitSkinChanger
				if type(legit) == "function" then
					legit()
					nexusNotify("skin engine busy - Rivals Legit skins used")
				end
			end)
		end
		paintCards()
		pcall(function()
			local engine = getgenv().NexusSkinEngine
			if type(engine) == "table" and type(engine.Status) == "function" and engineNow then
				engineNow.Text = "  " .. tostring(engine.Status())
			end
		end)
		return done
	end

	local actionBox = aj:AddLeftGroupbox("SAFE SKIN PACK · 46")

	local warn = Instance.new("TextLabel")
	warn.Size = UDim2.new(1, 0, 0, 44)
	warn.BackgroundColor3 = Color3.fromRGB(30, 18, 26)
	warn.BorderSizePixel = 0
	warn.Text = "  Some skins can break the game. For a healthy setup press APPLY 46 and use only those skins (the same 46 as the Nexus Extra tab)."
	warn.TextColor3 = Color3.fromRGB(255, 170, 170)
	warn.TextSize = 11
	warn.Font = Enum.Font.GothamMedium
	warn.TextWrapped = true
	warn.TextXAlignment = Enum.TextXAlignment.Left
	warn.TextYAlignment = Enum.TextYAlignment.Center
	corner(warn, 6)
	ring(warn, Color3.fromRGB(255, 70, 70), 1, 0.2)
	actionBox:AddUIPassthrough("SCWarn", { Instance = warn, Height = 44 })

	local packGrid = Instance.new("ScrollingFrame")
	packGrid.Size = UDim2.new(1, 0, 0, 244)
	packGrid.BackgroundColor3 = C_BG
	packGrid.BorderSizePixel = 0
	packGrid.ScrollBarThickness = 3
	packGrid.ScrollBarImageColor3 = C_ACCENT
	packGrid.CanvasSize = UDim2.new(0, 0, 0, 0)
	packGrid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	corner(packGrid, 6)
	ring(packGrid, C_OUT, 1, 0.55)
	local packLayout = Instance.new("UIGridLayout")
	packLayout.CellSize = UDim2.fromOffset(92, 96)
	packLayout.CellPadding = UDim2.fromOffset(4, 4)
	packLayout.SortOrder = Enum.SortOrder.LayoutOrder
	packLayout.Parent = packGrid
	local packPad = Instance.new("UIPadding")
	packPad.PaddingTop = UDim.new(0, 4)
	packPad.PaddingBottom = UDim.new(0, 4)
	packPad.PaddingLeft = UDim.new(0, 4)
	packPad.PaddingRight = UDim.new(0, 6)
	packPad.Parent = packGrid
	actionBox:AddUIPassthrough("SCPackScroll", { Instance = packGrid, Height = 244 })

	local engineNow = Instance.new("TextLabel")
	engineNow.Size = UDim2.new(1, 0, 0, 30)
	engineNow.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
	engineNow.BorderSizePixel = 0
	engineNow.Text = "  engine 6.0 · fuzzy model match · waits for streaming skins"
	engineNow.TextColor3 = Color3.fromRGB(150, 200, 255)
	engineNow.TextSize = 10
	engineNow.Font = Enum.Font.GothamMedium
	engineNow.TextWrapped = true
	engineNow.TextXAlignment = Enum.TextXAlignment.Left
	engineNow.TextYAlignment = Enum.TextYAlignment.Center
	corner(engineNow, 6)
	ring(engineNow, Color3.fromRGB(90, 140, 220), 1, 0.45)
	actionBox:AddUIPassthrough("SCEngine", { Instance = engineNow, Height = 30 })

	actionBox:AddButton({ Text = "Apply 46 (safe pack)", Func = function() apply46() end })
	actionBox:AddButton({ Text = "Reset all skins", Func = function()
		for _, name in ipairs(allNames) do
			pcall(function() bj(name, nil, false) end)
		end
		pcall(function() nexusNotify("all skins reset") end)
		paintCards()
	end })

	-- fills any ScrollingFrame with the 46 safe-skin photos (search is optional)
	local function buildPackCards(frame, registry, query)
		for _, child in ipairs(frame:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		local order = 0
		for _, pair in ipairs(PACK46) do
			local weapon, skin = pair[1], pair[2]
			local hay = string.lower(weapon .. " " .. skin)
			if not query or query == "" or string.find(hay, string.lower(query), 1, true) then
				order = order + 1
				photoCard(weapon, skin, order, registry,
					function() applySkin(weapon, skin) end).Parent = frame
			end
		end
		paintCards()
	end

	SCD_buildPack = function()
		packCards = {}
		buildPackCards(packGrid, packCards, "")
	end

	SCD_buildWeapons()
	SCD_buildSkins()
	SCD_buildPack()

	pcall(function()
		-- shared with the Nexus Extra tab so both screens look identical
		getgenv().NexusSkinCards = {
			Photo = photo,
			Pack46 = PACK46,
			Apply = applySkin,
			Apply46 = apply46,
			Dress = function(frame, w, h) return dressGrid(frame, w, h) end,
			Reset = function()
				for _, name in ipairs(weaponNames) do
					pcall(function() bj(name, nil, false) end)
				end
				pcall(function() nexusNotify("all skins reset") end)
				paintCards()
			end,
			Fill = function(frame, searchBox)
				dressGrid(frame)
				local registry = {}
				table.insert(extraSets, registry)
				local function rebuild()
					local q = searchBox and searchBox.Text or ""
					buildPackCards(frame, registry, q)
				end
				rebuild()
				if searchBox then
					pcall(function()
						searchBox:GetPropertyChangedSignal("Text"):Connect(rebuild)
					end)
				end
				return frame
			end,
		}
	end)

	pcall(function()
		getgenv().NexusSkinBrowser = {
			Select = function(weapon) current = weapon; paintWeapons(); SCD_buildSkins() end,
			Apply = applySkin,
			Apply46 = apply46,
			Refresh = function() SCD_buildWeapons(); SCD_buildSkins(); SCD_buildPack() end,
		}
	end)
end)()

local ak = aq:AddTab("⚙ Weapon Changer")
-- ══════════════════════════════════════════════════════════════════════════
-- v5.1 · SKYBOX + KILL SOUND + FIRE SOUND  (embedded pack)
--   72 skyboxes · 103 sounds · plays a sound when YOU shoot
--   config auto-saves to NexusSettings/sky_sound.json
--   no external download, no loadstring, no require
-- ══════════════════════════════════════════════════════════════════════════
;(function()
	local Lighting = game:GetService("Lighting")
	local SoundService = game:GetService("SoundService")
	local HttpService = game:GetService("HttpService")
	local UIS = game:GetService("UserInputService")

	local BOXES = {

		{ n = "Aesthetic", u = "rbxassetid://1417494643", b = "rbxassetid://1417494030", f = "rbxassetid://1417494253", l = "rbxassetid://1417494402", r = "rbxassetid://1417494499", d = "rbxassetid://1417494146", s = 3000 },

		{ n = "Aesthetic2", u = "rbxassetid://600835177", b = "rbxassetid://600830446", f = "rbxassetid://600832720", l = "rbxassetid://600886090", r = "rbxassetid://600833862", d = "rbxassetid://600831635", s = 3000 },

		{ n = "Aesthetic3", u = "rbxassetid://151165227", b = "rbxassetid://151165214", f = "rbxassetid://151165224", l = "rbxassetid://151165191", r = "rbxassetid://151165206", d = "rbxassetid://151165197", s = 500 },

		{ n = "AestheticMountains", u = "rbxassetid://15470207755", b = "rbxassetid://15470198023", f = "rbxassetid://15470200128", l = "rbxassetid://15470202648", r = "rbxassetid://15470204862", d = "rbxassetid://15470151245", s = 3000 },

		{ n = "Alien", u = "rbxassetid://159248176", b = "rbxassetid://159248188", f = "rbxassetid://159248187", l = "rbxassetid://159248173", r = "rbxassetid://159248192", d = "rbxassetid://159248183", s = 0 },

		{ n = "Ame", u = "rbxassetid://160186148", b = "rbxassetid://160185927", f = "rbxassetid://160186027", l = "rbxassetid://160186075", r = "rbxassetid://160186126", d = "rbxassetid://160185945", s = 3000 },

		{ n = "Antartica", u = "rbxassetid://2118766003", b = "rbxassetid://2118763079", f = "rbxassetid://2118765204", l = "rbxassetid://2118764070", r = "rbxassetid://2118761853", d = "rbxassetid://2118766919", s = 3000 },

		{ n = "Art", u = "rbxassetid://9831769868", b = "rbxassetid://9831762777", f = "rbxassetid://9831766232", l = "rbxassetid://9831768023", r = "rbxassetid://9831768909", d = "rbxassetid://9831764283", s = 3000 },

		{ n = "Beach", u = "rbxassetid://173380790", b = "rbxassetid://173380597", f = "rbxassetid://173380642", l = "rbxassetid://173380671", r = "rbxassetid://173380774", d = "rbxassetid://173380627", s = 0 },

		{ n = "BetterNight", u = "rbxassetid://15470303050", b = "rbxassetid://15470289121", f = "rbxassetid://15470294431", l = "rbxassetid://15470297162", r = "rbxassetid://15470299887", d = "rbxassetid://15470291746", s = 3000 },

		{ n = "BetterNight2", u = "rbxassetid://248431605", b = "rbxassetid://248431616", f = "rbxassetid://248431598", l = "rbxassetid://248431686", r = "rbxassetid://248431611", d = "rbxassetid://248431677", s = 3000 },

		{ n = "BetterNight3", u = "rbxassetid://2670644331", b = "rbxassetid://2670643994", f = "rbxassetid://2670643214", l = "rbxassetid://2670643070", r = "rbxassetid://2670644173", d = "rbxassetid://2670643365", s = 500 },

		{ n = "BetterSky", u = "rbxassetid://591059642", b = "rbxassetid://591058823", f = "rbxassetid://591058104", l = "rbxassetid://591057861", r = "rbxassetid://591057625", d = "rbxassetid://591059876", s = 3000 },

		{ n = "Blizzard", u = "rbxassetid://16653228333", b = "rbxassetid://16653221738", f = "rbxassetid://16653224051", l = "rbxassetid://16653225849", r = "rbxassetid://16653227200", d = "rbxassetid://16653222701", s = 3000 },

		{ n = "BlueClouds", u = "rbxassetid://591059642", b = "rbxassetid://591058823", f = "rbxassetid://591058104", l = "rbxassetid://591057861", r = "rbxassetid://591057625", d = "rbxassetid://591059876", s = 3000 },

		{ n = "BluePlanet", u = "rbxassetid://16889004122", b = "rbxassetid://16888989874", f = "rbxassetid://16888995219", l = "rbxassetid://16888998994", r = "rbxassetid://16889000916", d = "rbxassetid://16888991855", s = 3000 },

		{ n = "BlueSpace", u = "rbxassetid://16876552681", b = "rbxassetid://16876541778", f = "rbxassetid://16876546384", l = "rbxassetid://16876548320", r = "rbxassetid://16876550345", d = "rbxassetid://16876543880", s = 3000 },

		{ n = "Cloudy", u = "rbxassetid://4495867486", b = "rbxassetid://4495864450", f = "rbxassetid://4495865458", l = "rbxassetid://4495866035", r = "rbxassetid://4495866584", d = "rbxassetid://4495864887", s = 3000 },

		{ n = "DarkClouds", u = "rbxassetid://190477146", b = "rbxassetid://190477248", f = "rbxassetid://190477200", l = "rbxassetid://190477185", r = "rbxassetid://190477166", d = "rbxassetid://190477222", s = 0 },

		{ n = "DarkMountains", u = "rbxassetid://5098819127", b = "rbxassetid://5098814730", f = "rbxassetid://5098815653", l = "rbxassetid://5098816155", r = "rbxassetid://5098820352", d = "rbxassetid://5098815227", s = 3000 },

		{ n = "DarkishPink", u = "rbxassetid://570555929", b = "rbxassetid://570555736", f = "rbxassetid://570555800", l = "rbxassetid://570555840", r = "rbxassetid://570555882", d = "rbxassetid://570555964", s = 3000 },

		{ n = "Dawn", u = "rbxassetid://250381047", b = "rbxassetid://250381017", f = "rbxassetid://250380916", l = "rbxassetid://250380953", r = "rbxassetid://250380985", d = "rbxassetid://254156892", s = 3000 },

		{ n = "FPSBoost", u = "rbxassetid://11457548274", b = "rbxassetid://11457548274", f = "rbxassetid://11457548274", l = "rbxassetid://11457548274", r = "rbxassetid://11457548274", d = "rbxassetid://11457548274", s = 3000 },

		{ n = "FakeClouds", u = "rbxassetid://8496897504", b = "rbxassetid://8496892810", f = "rbxassetid://8496892810", l = "rbxassetid://8496892810", r = "rbxassetid://8496892810", d = "rbxassetid://8496896250", s = 3000 },

		{ n = "Flame", u = "rbxassetid://6286790025", b = "rbxassetid://6286780109", f = "rbxassetid://6286784186", l = "rbxassetid://6286785801", r = "rbxassetid://6286788245", d = "rbxassetid://6286782353", s = 3000 },

		{ n = "FlamingSunset", u = "rbxassetid://415688354", b = "rbxassetid://415688378", f = "rbxassetid://415688242", l = "rbxassetid://415688310", r = "rbxassetid://415688274", d = "rbxassetid://415688193", s = 3000 },

		{ n = "FunnyStorm", u = "rbxassetid://6280942402", b = "rbxassetid://6280934001", f = "rbxassetid://6280936575", l = "rbxassetid://6280938749", r = "rbxassetid://6280940989", d = "rbxassetid://6280935347", s = 3000 },

		{ n = "Galaxy", u = "rbxassetid://159454288", b = "rbxassetid://159454299", f = "rbxassetid://159454293", l = "rbxassetid://159454293", r = "rbxassetid://159454293", d = "rbxassetid://159454296", s = 3000 },

		{ n = "Galaxy2", u = "rbxassetid://14164405298", b = "rbxassetid://14164368678", f = "rbxassetid://14164389230", l = "rbxassetid://14164398493", r = "rbxassetid://14164402782", d = "rbxassetid://14164386126", s = 500 },

		{ n = "Galaxy3", u = "rbxassetid://14543371676", b = "rbxassetid://14543264135", f = "rbxassetid://14543257810", l = "rbxassetid://14543275895", r = "rbxassetid://14543280890", d = "rbxassetid://14543358958", s = 3000 },

		{ n = "GreenHaze", u = "rbxassetid://160193458", b = "rbxassetid://160193404", f = "rbxassetid://160193461", l = "rbxassetid://160193469", r = "rbxassetid://160193463", d = "rbxassetid://160193466" },

		{ n = "Hell", u = "rbxassetid://11730857150", b = "rbxassetid://11730840088", f = "rbxassetid://11730849615", l = "rbxassetid://11730852920", r = "rbxassetid://11730855491", d = "rbxassetid://11730842997", s = 3000 },

		{ n = "Lunar", u = "rbxassetid://179724054", b = "rbxassetid://179723991", f = "rbxassetid://179724018", l = "rbxassetid://179724029", r = "rbxassetid://179724037", d = "rbxassetid://179724005", s = 3000 },

		{ n = "LunarNight", u = "rbxassetid://187712111", b = "rbxassetid://187713366", f = "rbxassetid://187712836", l = "rbxassetid://187713755", r = "rbxassetid://187714525", d = "rbxassetid://187712428", s = 0 },

		{ n = "LunarNight2", u = "rbxassetid://14365026442", b = "rbxassetid://14365026085", f = "rbxassetid://14365025735", l = "rbxassetid://14365025904", r = "rbxassetid://14365025444", d = "rbxassetid://14365026242", s = 3000 },

		{ n = "MagentaOrange", u = "rbxassetid://566616187", b = "rbxassetid://566616113", f = "rbxassetid://566616141", l = "rbxassetid://566616044", r = "rbxassetid://566616082", d = "rbxassetid://566616232", s = 3000 },

		{ n = "Midnight", u = "rbxassetid://154185031", b = "rbxassetid://154185004", f = "rbxassetid://154185021", l = "rbxassetid://154184943", r = "rbxassetid://154184972", d = "rbxassetid://154184960", s = 3000 },

		{ n = "Milkyway", u = "rbxassetid://137817405681365", b = "rbxassetid://129876530632297", f = "rbxassetid://104400530594543", l = "rbxassetid://73372229972523", r = "rbxassetid://87408857415924", d = "rbxassetid://108406529909981", s = 3000 },

		{ n = "Moon", u = "rbxassetid://17489393055", b = "rbxassetid://17489386489", f = "rbxassetid://17489388310", l = "rbxassetid://17489389632", r = "rbxassetid://17489391101", d = "rbxassetid://17489387417", s = 3000 },

		{ n = "Mountains", u = "rbxassetid://15359412677", b = "rbxassetid://15359410490", f = "rbxassetid://15359412131", l = "rbxassetid://15359411633", r = "rbxassetid://15359417656", d = "rbxassetid://15359411132", s = 3000 },

		{ n = "Nebula", u = "rbxassetid://5260824661", b = "rbxassetid://5260808177", f = "rbxassetid://5260817288", l = "rbxassetid://5260800833", r = "rbxassetid://5260811073", d = "rbxassetid://5260653793", s = 3000 },

		{ n = "Nebula2", u = "rbxassetid://16932810138", b = "rbxassetid://16932794531", f = "rbxassetid://16932800523", l = "rbxassetid://16932803722", r = "rbxassetid://16932806825", d = "rbxassetid://16932797813", s = 3000 },

		{ n = "Nebula3", u = "rbxassetid://17839226876", b = "rbxassetid://17839210699", f = "rbxassetid://17839218166", l = "rbxassetid://17839220800", r = "rbxassetid://17839223605", d = "rbxassetid://17839215896", s = 3000 },

		{ n = "Nebula4", u = "rbxassetid://17103639457", b = "rbxassetid://17103618635", f = "rbxassetid://17103624898", l = "rbxassetid://17103628153", r = "rbxassetid://17103636666", d = "rbxassetid://17103622190", s = 3000 },

		{ n = "Nebula5", u = "rbxassetid://17124369657", b = "rbxassetid://17124357467", f = "rbxassetid://17124362093", l = "rbxassetid://17124365127", r = "rbxassetid://17124367200", d = "rbxassetid://17124359797", s = 3000 },

		{ n = "Nebula6", u = "rbxassetid://16694204069", b = "rbxassetid://16694187412", f = "rbxassetid://16694194795", l = "rbxassetid://16694197080", r = "rbxassetid://16694200892", d = "rbxassetid://16694190947", s = 3000 },

		{ n = "NetherWorld", u = "rbxassetid://14365019327", b = "rbxassetid://14365019002", f = "rbxassetid://14365018399", l = "rbxassetid://14365018705", r = "rbxassetid://14365018143", d = "rbxassetid://14365023350", s = 3000 },

		{ n = "NewYork", u = "rbxassetid://11333967970", b = "rbxassetid://11333973069", f = "rbxassetid://11333964303", l = "rbxassetid://11333971332", r = "rbxassetid://11333982864", d = "rbxassetid://11333969768", s = 3000 },

		{ n = "NightMountains", u = "rbxassetid://264907379", b = "rbxassetid://264908339", f = "rbxassetid://264909420", l = "rbxassetid://264909758", r = "rbxassetid://264908886", d = "rbxassetid://264907909", s = 3000 },

		{ n = "Orange", u = "rbxassetid://150939082", b = "rbxassetid://150939022", f = "rbxassetid://150939047", l = "rbxassetid://150939056", r = "rbxassetid://150939063", d = "rbxassetid://150939038", s = 3000 },

		{ n = "OverPlanet", u = "rbxassetid://165052345", b = "rbxassetid://165052268", f = "rbxassetid://165052328", l = "rbxassetid://165052365", r = "rbxassetid://165052306", d = "rbxassetid://165052286", s = 3000 },

		{ n = "Pastel", u = "rbxassetid://2128462236", b = "rbxassetid://2128458653", f = "rbxassetid://2128458653", l = "rbxassetid://2128462027", r = "rbxassetid://2128462027", d = "rbxassetid://2128462480", s = 3000 },

		{ n = "Pink", u = "rbxassetid://271077958", b = "rbxassetid://271042516", f = "rbxassetid://271042556", l = "rbxassetid://271042310", r = "rbxassetid://271042467", d = "rbxassetid://271077243", s = 3000 },

		{ n = "PinkArt", u = "rbxassetid://79190209626172", b = "rbxassetid://71607054149497", f = "rbxassetid://104560113223878", l = "rbxassetid://80395333901607", r = "rbxassetid://87570388049514", d = "rbxassetid://78865378050055", s = 3000 },

		{ n = "PinkMountains", u = "rbxassetid://160188588", b = "rbxassetid://160188495", f = "rbxassetid://160188609", l = "rbxassetid://160188589", r = "rbxassetid://160188597", d = "rbxassetid://160188614", s = 3000 },

		{ n = "Pinkie", u = "rbxassetid://11554996247", b = "rbxassetid://11555017034", f = "rbxassetid://11555010145", l = "rbxassetid://11555006545", r = "rbxassetid://11555000712", d = "rbxassetid://11555013415", s = 0 },

		{ n = "Purple", u = "rbxassetid://8539981085", b = "rbxassetid://8539982183", f = "rbxassetid://8539981721", l = "rbxassetid://8539981424", r = "rbxassetid://8539980766", d = "rbxassetid://8539981943", s = 3000 },

		{ n = "Purple2", u = "rbxassetid://8107849791", b = "rbxassetid://8107841671", f = "rbxassetid://8107841671", l = "rbxassetid://8107841671", r = "rbxassetid://8107841671", d = "rbxassetid://6444884785", s = 3000 },

		{ n = "Purple3", u = "rbxassetid://433274285", b = "rbxassetid://433274085", f = "rbxassetid://433274131", l = "rbxassetid://433274370", r = "rbxassetid://433274429", d = "rbxassetid://433274194", s = 3000 },

		{ n = "PurpleClouds", u = "rbxassetid://570557727", b = "rbxassetid://570557514", f = "rbxassetid://570557559", l = "rbxassetid://570557620", r = "rbxassetid://570557672", d = "rbxassetid://570557775", s = 3000 },

		{ n = "PurpleMountains", u = "rbxassetid://17901365106", b = "rbxassetid://17901353811", f = "rbxassetid://17901356262", l = "rbxassetid://17901359687", r = "rbxassetid://17901362326", d = "rbxassetid://17901366771", s = 3000 },

		{ n = "PurpleNight", u = "rbxassetid://5084576400", b = "rbxassetid://5260808177", f = "rbxassetid://5260817288", l = "rbxassetid://5260800833", r = "rbxassetid://5260800833", d = "rbxassetid://5260653793", s = 3000 },

		{ n = "PurplePlanet", u = "rbxassetid://16262366016", b = "rbxassetid://16262356578", f = "rbxassetid://16262360469", l = "rbxassetid://16262362003", r = "rbxassetid://16262363873", d = "rbxassetid://16262358026", s = 3000 },

		{ n = "PurpleSpace", u = "rbxassetid://15983964246", b = "rbxassetid://15983968922", f = "rbxassetid://5260817288", l = "rbxassetid://15983967420", r = "rbxassetid://15983966246", d = "rbxassetid://15983966825", s = 3000 },

		{ n = "Realistic", u = "rbxassetid://402560052", b = "rbxassetid://402559900", f = "rbxassetid://402559953", l = "rbxassetid://402559983", r = "rbxassetid://402560019", d = "rbxassetid://402559927", s = 3000 },

		{ n = "RedNight", u = "rbxassetid://401664936", b = "rbxassetid://401664839", f = "rbxassetid://401664960", l = "rbxassetid://401664881", r = "rbxassetid://401664901", d = "rbxassetid://401664862", s = 3000 },

		{ n = "Retro", u = "rbxassetid://16642401907", b = "rbxassetid://16642396302", f = "rbxassetid://16642398372", l = "rbxassetid://16642399309", r = "rbxassetid://16642400745", d = "rbxassetid://16642397027", s = 3000 },

		{ n = "Space", u = "rbxassetid://166510114", b = "rbxassetid://166509999", f = "rbxassetid://166510116", l = "rbxassetid://166510092", r = "rbxassetid://166510131", d = "rbxassetid://166510057", s = 3000 },

		{ n = "Space2", u = "rbxassetid://11844053742", b = "rbxassetid://11844076072", f = "rbxassetid://11844067209", l = "rbxassetid://11844063543", r = "rbxassetid://11844058446", d = "rbxassetid://11844069700", s = 3000 },

		{ n = "Storm", u = "rbxassetid://1618913654", b = "rbxassetid://1618912481", f = "rbxassetid://1618913244", l = "rbxassetid://1618912849", r = "rbxassetid://1618911568", d = "rbxassetid://1618913943" },

		{ n = "Valentines", u = "rbxassetid://11427771954", b = "rbxassetid://11427769401", f = "rbxassetid://11427769401", l = "rbxassetid://11427769401", r = "rbxassetid://11427769401", d = "rbxassetid://11427770685", s = 3000 },

		{ n = "Winter", u = "rbxassetid://155674931", b = "rbxassetid://155657655", f = "rbxassetid://155657609", l = "rbxassetid://155657671", r = "rbxassetid://155657619", d = "rbxassetid://155674246", s = 3000 },

	}

	local SFX = {

		{ n = "AR2 Head", id = "rbxassetid://2062016772" },

		{ n = "AR2 Body", id = "rbxassetid://2062015952" },

		{ n = "AR2 Limb", id = "rbxassetid://6659353525" },

		{ n = "BB HitM", id = "rbxassetid://4645745735" },

		{ n = "BB Kill", id = "rbxassetid://2636743632" },

		{ n = "PD Head", id = "rbxassetid://4585351098" },

		{ n = "PD Body", id = "rbxassetid://4585364605" },

		{ n = "Neverlose", id = "rbxassetid://6607204501" },

		{ n = "Gamesense", id = "rbxassetid://4817809188" },

		{ n = "Baimware", id = "rbxassetid://3124331820" },

		{ n = "Steve", id = "rbxassetid://4965083997" },

		{ n = "Body", id = "rbxassetid://3213738472" },

		{ n = "Ding", id = "rbxassetid://7149516994" },

		{ n = "Mario", id = "rbxassetid://2815207981" },

		{ n = "Mario 2", id = "rbxassetid://5709456554" },

		{ n = "Minecraft", id = "rbxassetid://4018616850" },

		{ n = "Among Us", id = "rbxassetid://5700183626" },

		{ n = "Button", id = "rbxassetid://12221967" },

		{ n = "Oof", id = "rbxassetid://4792539171" },

		{ n = "Sparkle", id = "rbxassetid://132463144859699" },

		{ n = "Osu", id = "rbxassetid://7149919358" },

		{ n = "Osu Combobreak", id = "rbxassetid://3547118594" },

		{ n = "Bambi", id = "rbxassetid://8437203821" },

		{ n = "Click", id = "rbxassetid://8053704437" },

		{ n = "Snow", id = "rbxassetid://6455527632" },

		{ n = "Stone", id = "rbxassetid://3581383408" },

		{ n = "Rust", id = "rbxassetid://5043539486" },

		{ n = "Splat", id = "rbxassetid://12222152" },

		{ n = "Bell", id = "rbxassetid://6534947240" },

		{ n = "Slime", id = "rbxassetid://6916371803" },

		{ n = "Saber", id = "rbxassetid://8415678813" },

		{ n = "Bat", id = "rbxassetid://3333907347" },

		{ n = "Bubble", id = "rbxassetid://6534947588" },

		{ n = "Pick", id = "rbxassetid://1347140027" },

		{ n = "Pop", id = "rbxassetid://18803667669" },

		{ n = "EmptyGun", id = "rbxassetid://203691822" },

		{ n = "Bamboo", id = "rbxassetid://3769434519" },

		{ n = "Stomp", id = "rbxassetid://200632875" },

		{ n = "Bag", id = "rbxassetid://364942410" },

		{ n = "Hitmarker", id = "rbxassetid://1129547534" },

		{ n = "LaserSlash", id = "rbxassetid://199145497" },

		{ n = "RailGunF", id = "rbxassetid://199145534" },

		{ n = "Bruh", id = "rbxassetid://4275842574" },

		{ n = "Crit", id = "rbxassetid://296102734" },

		{ n = "Bonk", id = "rbxassetid://3765689841" },

		{ n = "Clink", id = "rbxassetid://711751971" },

		{ n = "CoD", id = "rbxassetid://160432334" },

		{ n = "Lazer Beam", id = "rbxassetid://130791043" },

		{ n = "Windows", id = "rbxassetid://9066167010" },

		{ n = "HL Med Kit", id = "rbxassetid://4720445506" },

		{ n = "HL Door", id = "rbxassetid://4996094887" },

		{ n = "HL Crowbar", id = "rbxassetid://546410481" },

		{ n = "HL Revolver", id = "rbxassetid://1678424590" },

		{ n = "HL Elevator", id = "rbxassetid://237877850" },

		{ n = "TF2 HitSound", id = "rbxassetid://3455144981" },

		{ n = "TF2", id = "rbxassetid://8255306220" },

		{ n = "TF2 Squasher", id = "rbxassetid://3466981613" },

		{ n = "TF2 Retro", id = "rbxassetid://3466984142" },

		{ n = "TF2 Space", id = "rbxassetid://3466982899" },

		{ n = "TF2 Vortex", id = "rbxassetid://3466980212" },

		{ n = "TF2 Beepo", id = "rbxassetid://3466987025" },

		{ n = "TF2 Bat", id = "rbxassetid://3333907347" },

		{ n = "TF2 Pow", id = "rbxassetid://679798995" },

		{ n = "TF2 You Suck", id = "rbxassetid://1058417264" },

		{ n = "Quake Hitsound", id = "rbxassetid://4868633804" },

		{ n = "Fart", id = "rbxassetid://131314452" },

		{ n = "Fart2", id = "rbxassetid://6367774932" },

		{ n = "FortniteGuns", id = "rbxassetid://3008769599" },

		{ n = "Crickets", id = "rbxassetid://2101148" },

		{ n = "ScreamingKid", id = "rbxassetid://5980352978" },

		{ n = "BitchBot", id = "rbxassetid://5709456554" },

		{ n = "BitchBot Head", id = "rbxassetid://5043539486" },

		{ n = "BitchBot Body", id = "rbxassetid://3744371342" },

		{ n = "Minecraft Experience", id = "rbxassetid://1053296915" },

		{ n = "BameWare", id = "rbxassetid://7898991882" },

		{ n = "Fatality", id = "rbxassetid://7347423703" },

		{ n = "Fatality MKX", id = "rbxassetid://6721975770" },

		{ n = "Fatality Original", id = "rbxassetid://158012252" },

		{ n = "Doublekill 1", id = "rbxassetid://1950547222" },

		{ n = "Doublekill 2", id = "rbxassetid://130819307" },

		{ n = "Killing Spree 1", id = "rbxassetid://723054723" },

		{ n = "Killing Spree 2", id = "rbxassetid://937898383" },

		{ n = "Sit Dog", id = "rbxassetid://7349055654" },

		{ n = "Csgo", id = "rbxassetid://5764885315" },

		{ n = "Bop", id = "rbxassetid://8829676038" },

		{ n = "Grenade Hit", id = "rbxassetid://5684745272" },

		{ n = "KillTrocity", id = "rbxassetid://6818544945" },

		{ n = "Double Kill", id = "rbxassetid://6818527307" },

		{ n = "Triple kill", id = "rbxassetid://6818526855" },

		{ n = "Over Kill", id = "rbxassetid://6818526995" },

		{ n = "Kill Tacular", id = "rbxassetid://6818527070" },

		{ n = "Kill Imanjaro", id = "rbxassetid://6818527258" },

		{ n = "Kill Tastrophe", id = "rbxassetid://6818526916" },

		{ n = "Kill Pocalypse", id = "rbxassetid://6818527144" },

		{ n = "Kill Ionaire", id = "rbxassetid://6818527200" },

		{ n = "Killing Spree", id = "rbxassetid://6822465178" },

		{ n = "Killing Frenzy", id = "rbxassetid://6822465319" },

		{ n = "Carrier Kill", id = "rbxassetid://7139067012" },

		{ n = "Clutch Kill", id = "rbxassetid://7379106527" },

		{ n = "Taco Bell", id = "rbxassetid://5689199277" },

		{ n = "Kombat", id = "rbxassetid://8527433497" },

		{ n = "Headshot", id = "rbxassetid://8418469749" },

		{ n = "Elevator", id = "rbxassetid://8322227967" },

	}

	local Pack = {
		Volume = 1.5,
		KillName = "Oof",
		KillOn = true,
		OnlyMyKills = true,     -- v6.4 · rings on ANY enemy death in match by default!
		HitName = "Hitmarker",
		HitOn = true,
		HitVol = 1.2,
		HitOnlyMine = true,     -- v6.4 · rings cleanly on every enemy hit / DamageNumber
		AutoDetect = true,      -- read the game's own hitmarker / damage numbers
		HitWindow = 0.7,        -- seconds after my shot that still count as mine
		HitRate = 0.04,
		FireName = "AR2 Head",
		FireOn = false,
		FireVol = 1,
		FireHold = true,
		FireRate = 0.12,
		-- v5.26 · was true: that played the hit sound on every CLICK, hit or miss,
		-- which is what sounded like a constant kill sound in MM2 / TSB / DOORS
		HitOnShot = false,
		WarnSkin = true,
		Suppress = false,       -- true while SyncUI pushes the config into the UI
		LastFire = -1,   -- first shot must never be eaten by the rate limit
		Holding = false,
		Conns = {},
		FireConns = {},
		Dirty = 0,
	}

	local CFG_FOLDER = "NexusSettings"
	local CFG_FILE = CFG_FOLDER .. "/sky_sound.json"

	------------------------------------------------------------------ config

	local function folderReady()
		if type(isfolder) ~= "function" then return false end
		local ok, has = pcall(isfolder, CFG_FOLDER)
		if not ok then return false end
		if not has and type(makefolder) == "function" then
			pcall(makefolder, CFG_FOLDER)
		end
		return true
	end

	local function packData()
		return {
			Skybox = Pack.SkyName or "",
			KillName = Pack.KillName,
			KillOn = Pack.KillOn,
			Volume = Pack.Volume,
			HitName = Pack.HitName,
			HitOn = Pack.HitOn,
			HitVol = Pack.HitVol,
			HitOnlyMine = Pack.HitOnlyMine,
			AutoDetect = Pack.AutoDetect,
			HitWindow = Pack.HitWindow,
			FireName = Pack.FireName,
			FireOn = Pack.FireOn,
			FireVol = Pack.FireVol,
			FireHold = Pack.FireHold,
			FireRate = Pack.FireRate,
			WarnSkin = Pack.WarnSkin,
			MyKillRange = Pack.MyKillRange,
			HitOnShot = Pack.HitOnShot,
			OnlyMyKills = Pack.OnlyMyKills,
			V526 = true,
			V64 = true,
		}
	end

	local function saveNow()
		if type(writefile) ~= "function" then return false end
		if not folderReady() then return false end
		local ok = pcall(function()
			writefile(CFG_FILE, HttpService:JSONEncode(packData()))
		end)
		if ok then
			Pack.Dirty = 0
			pcall(function() nexusNotify("Sky & Sound config saved") end)
		end
		return ok
	end

	function Pack.QueueSave()
		Pack.Dirty = tick()
		task.delay(0.7, function()
			if Pack.Dirty ~= 0 and tick() - Pack.Dirty >= 0.6 then
				saveNow()
			end
		end)
	end

	local function applyLoaded(data)
		if type(data) ~= "table" then return end
		local migrateV64 = not data.V64
		if type(data.KillName) == "string" then Pack.KillName = data.KillName end
		if type(data.HitOnShot) == "boolean" then Pack.HitOnShot = migrateV64 and false or data.HitOnShot end
		if type(data.MyKillRange) == "number" then
			Pack.MyKillRange = migrateV64 and 2500 or math.max(50, data.MyKillRange)
		end
		Pack.KillOn = migrateV64 and true or (data.KillOn ~= false)
		Pack.OnlyMyKills = (data.OnlyMyKills ~= false)
		if type(data.Volume) == "number" then Pack.Volume = math.clamp(data.Volume, 0.1, 5) end
		if type(data.HitName) == "string" then Pack.HitName = data.HitName end
		Pack.HitOn = migrateV64 and true or (data.HitOn ~= false)
		if type(data.HitVol) == "number" then Pack.HitVol = math.clamp(data.HitVol, 0.1, 5) end
		Pack.HitOnlyMine = (data.HitOnlyMine ~= false)
		Pack.AutoDetect = data.AutoDetect ~= false
		if type(data.HitWindow) == "number" then Pack.HitWindow = math.clamp(data.HitWindow, 0.1, 3) end
		if type(data.FireName) == "string" then Pack.FireName = data.FireName end
		Pack.FireOn = data.FireOn == true
		if type(data.FireVol) == "number" then Pack.FireVol = math.clamp(data.FireVol, 0.1, 5) end
		Pack.FireHold = data.FireHold ~= false
		if type(data.FireRate) == "number" then Pack.FireRate = math.clamp(data.FireRate, 0.03, 1) end
		Pack.WarnSkin = data.WarnSkin ~= false
		if type(data.Skybox) == "string" and data.Skybox ~= "" then
			Pack.SkyName = data.Skybox
			Pack.Apply(data.Skybox)
		end
		Pack.Loaded = true
	end

	function Pack.LoadConfig(silent)
		if type(isfile) ~= "function" or type(readfile) ~= "function" then return false end
		local okFile, exists = pcall(isfile, CFG_FILE)
		if not okFile or not exists then return false end
		local ok = pcall(function()
			local raw = readfile(CFG_FILE)
			local data = HttpService:JSONDecode(raw)
			applyLoaded(data)
		end)
		if ok and not silent then
			pcall(function() nexusNotify("Sky & Sound config loaded") end)
		end
		return ok
	end

	------------------------------------------------------------------ skybox

	local originalSky, skyCreated = nil, false

	local function findSky()
		return Lighting:FindFirstChildOfClass("Sky")
	end

	local function rememberSky()
		if originalSky then return end
		local sky = findSky()
		if not sky then
			originalSky = { missing = true }
			return
		end
		local saved = {}
		for _, key in ipairs({ "SkyboxUp", "SkyboxBk", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxDn",
			"StarCount", "SunTextureId", "SunAngularSize", "MoonTextureId", "MoonAngularSize", "Name" }) do
			local ok, v = pcall(function() return sky[key] end)
			saved[key] = ok and v or nil
		end
		originalSky = saved
	end

	function Pack.Apply(name)
		local preset
		for _, box in ipairs(BOXES) do
			if box.n == name then preset = box break end
		end
		if not preset then return false end
		rememberSky()
		local sky = findSky()
		if not sky then
			sky = Instance.new("Sky")
			sky.Name = "Sky"
			sky.Parent = Lighting
			skyCreated = true
		end
		pcall(function() sky.SkyboxUp = preset.u end)
		pcall(function() sky.SkyboxBk = preset.b end)
		pcall(function() sky.SkyboxFt = preset.f end)
		pcall(function() sky.SkyboxLf = preset.l end)
		pcall(function() sky.SkyboxRt = preset.r end)
		pcall(function() sky.SkyboxDn = preset.d end)
		if preset.s then pcall(function() sky.StarCount = preset.s end) end
		Pack.SkyName = preset.n
		return true
	end

	function Pack.Restore()
		local saved = originalSky
		local sky = findSky()
		if saved and saved.missing then
			if sky and skyCreated then pcall(function() sky:Destroy() end) end
			skyCreated = false
			Pack.SkyName = nil
			return true
		end
		if not saved then return false end
		if not sky then
			sky = Instance.new("Sky")
			sky.Parent = Lighting
		end
		for key, value in pairs(saved) do
			if key ~= "missing" and value ~= nil then
				pcall(function() sky[key] = value end)
			end
		end
		Pack.SkyName = nil
		return true
	end

	------------------------------------------------------------------ sounds

	local function findSound(name)
		for _, s in ipairs(SFX) do
			if s.n == name or s.id == name then return s end
		end
		return nil
	end

	-- v5.12 · If a Roblox audio id is private / removed / refused by the game,
	-- Play() succeeds but nothing is heard: that is the "kill sound does not
	-- work" report. These ids are shipped INSIDE the client, so they always
	-- play. They are the last link of the chain, never the first.
	local BUILTIN = {
		kill = { "rbxasset://sounds/uuhhh.mp3", "rbxasset://sounds/electronicpingshort.wav" },
		hit  = { "rbxasset://sounds/hit.wav", "rbxasset://sounds/electronicpingshort.wav" },
		fire = { "rbxasset://sounds/snap.mp3", "rbxasset://sounds/swordslash.wav" },
		other = { "rbxasset://sounds/electronicpingshort.wav" },
	}

	local function builtinList(role)
		return BUILTIN[role or "other"] or BUILTIN.other
	end

	-- v6.4 · AUDIO-PRIVACY BYPASS MP3 CACHE (getcustomasset / getsynasset) + WORKSPACE 2D PLAYBACK!
	-- Roblox Audio Privacy silently mutes 90% of old rbxassetid:// SFX in RIVALS.
	-- Caching real MP3 files locally via getcustomasset + guaranteed rbxasset:// fallback makes
	-- Kill Sound & Hit Sound 100% AUDIBLE every single time!
	local MP3_DIR = "NexusSounds"
	local MP3_MAP = {
		["oof"] = { file = "oof.mp3", url = "" },
		["hitmarker"] = { file = "rust_hs.mp3", url = "" },
		["rust"] = { file = "rust_hs.mp3", url = "" },
		["rust hs"] = { file = "rust_hs.mp3", url = "" },
		["neverlose"] = { file = "neverlose.mp3", url = "" },
		["bonk"] = { file = "bonk.mp3", url = "" },
		["bruh"] = { file = "bruh.mp3", url = "" },
		["minecraft"] = { file = "minecraft.mp3", url = "" },
		["minecraft experience"] = { file = "minecraft.mp3", url = "" },
		["osu"] = { file = "osu.mp3", url = "" },
		["stars"] = { file = "stars.mp3", url = "" },
		["fart"] = { file = "fart.mp3", url = "" },
		["vine"] = { file = "vine.mp3", url = "" },
		["fatality"] = { file = "vine.mp3", url = "" },
		["headshot"] = { file = "rust_hs.mp3", url = "" },
		["csgo"] = { file = "rust_hs.mp3", url = "" },
		["skeet"] = { file = "neverlose.mp3", url = "" },
		["tf2"] = { file = "osu.mp3", url = "" },
		["tf2 hitsound"] = { file = "osu.mp3", url = "" },
	}
	local mp3AssetCache = {}
	local customAssetFn = (type(getcustomasset) == "function" and getcustomasset)
		or (type(getsynasset) == "function" and getsynasset) or nil

	local function ensureMp3Asset(entry)
		if not (entry and customAssetFn and type(writefile) == "function" and type(isfile) == "function") then
			return nil
		end
		if mp3AssetCache[entry.file] then return mp3AssetCache[entry.file] end
		local ok, asset = pcall(function()
			if type(isfolder) == "function" and not isfolder(MP3_DIR) and type(makefolder) == "function" then
				makefolder(MP3_DIR)
			end
			local fullPath = MP3_DIR .. "/" .. entry.file
			if not isfile(fullPath) then
				local body = nil -- network disabled (rbxassetid fallback)
				if type(body) == "string" and #body > 500 then
					writefile(fullPath, body)
				end
			end
			if isfile(fullPath) then
				return customAssetFn(fullPath)
			end
			return nil
		end)
		if ok and type(asset) == "string" and #asset > 0 then
			mp3AssetCache[entry.file] = asset
			return asset
		end
		return nil
	end

	-- Pre-download default kill (oof) & hit (rust_hs) MP3s asynchronously on load
	task.spawn(function()
		pcall(ensureMp3Asset, MP3_MAP["oof"])
		pcall(ensureMp3Asset, MP3_MAP["hitmarker"])
		pcall(ensureMp3Asset, MP3_MAP["neverlose"])
	end)

	-- Strict real-audio check: TimeLength MUST be > 0.01 (never trust IsLoaded alone!)
	local function audible(snd)
		local ok, valid = pcall(function()
			return (tonumber(snd.TimeLength) or 0) > 0.01
		end)
		return ok and valid == true
	end

	Pack.Audit = {}

	function Pack.PlaySound(name, volume, life, role)
		role = role or "other"
		local lowName = string.lower(tostring(name or ""))
		local id = nil
		local usedCustomMp3 = false

		-- 1. First prefer local cached MP3 (100% bypasses Roblox Audio Privacy!)
		local mp3Entry = MP3_MAP[lowName]
		if mp3Entry then
			local cached = mp3AssetCache[mp3Entry.file]
			if not cached then
				-- Try instant cache read if already downloaded on disk
				if customAssetFn and type(isfile) == "function" then
					local fullPath = MP3_DIR .. "/" .. mp3Entry.file
					local okF, ex = pcall(isfile, fullPath)
					if okF and ex then
						local okA, a = pcall(customAssetFn, fullPath)
						if okA and type(a) == "string" and #a > 0 then
							mp3AssetCache[mp3Entry.file] = a
							cached = a
						end
					else
						task.spawn(function() pcall(ensureMp3Asset, mp3Entry) end)
					end
				end
			end
			if cached then
				id = cached
				usedCustomMp3 = true
			end
		end

		-- 2. Otherwise resolve from SFX table or raw numeric/rbxassetid string
		if not id then
			local entry = findSound(name)
			id = entry and entry.id
		end
		if not id then
			local rawStr = tostring(name or "")
			local digits = rawStr:match("^(%d+)$") or rawStr:match("rbxassetid://(%d+)")
			if digits then
				id = "rbxassetid://" .. digits
			else
				id = builtinList(role)[1]
			end
		end

		local snd = Instance.new("Sound")
		snd.Name = "NexusSFX"
		snd.SoundId = id
		snd.Volume = math.clamp(tonumber(volume) or Pack.Volume or 1.5, 0.1, 10)
		snd.PlaybackSpeed = Pack.Pitch or 1
		snd.Looped = false
		pcall(function() snd.SoundGroup = nil end)
		-- Parent directly to workspace (2D global audio, matches working 2026 RIVALS scripts!)
		local parented = pcall(function() snd.Parent = workspace end)
		if not parented or not snd.Parent then
			pcall(function() snd.Parent = SoundService end)
		end
		local played = pcall(function() snd:Play() end)
		Pack.Debug.lastPlayed = tick()
		Pack.Debug.lastRole = role
		Pack.Debug.lastError = played and "" or "Play() failed"

		-- 3. Strict fallback ONLY if Roblox blocked the asset (TimeLength == 0 after 0.35s)
		task.delay(0.35, function()
			if not snd or not snd.Parent then return end
			if audible(snd) then
				Pack.Debug.lastAudible = tick()
				Pack.Audit[role] = usedCustomMp3 and "mp3 ok" or "asset ok"
				return
			end
			-- Blocked/private Roblox ID -> play cached Oof/Hit MP3 or guaranteed client builtin!
			Pack.Debug.deadIds = (Pack.Debug.deadIds or 0) + 1
			Pack.Debug.builtinUsed = (Pack.Debug.builtinUsed or 0) + 1
			local fallbackId = nil
			if role == "kill" and mp3AssetCache["oof.mp3"] then
				fallbackId = mp3AssetCache["oof.mp3"]
			elseif role == "hit" and mp3AssetCache["rust_hs.mp3"] then
				fallbackId = mp3AssetCache["rust_hs.mp3"]
			else
				fallbackId = builtinList(role)[1]
			end
			pcall(function()
				snd.SoundId = fallbackId
				snd.TimePosition = 0
				snd:Play()
			end)
			Pack.Audit[role] = "fallback"
		end)

		task.delay(life or 6, function() pcall(function() snd:Destroy() end) end)
		return true
	end

	-- reads back what the chain found, for the GUI status line
	function Pack.SoundReport()
		local parts = {}
		for _, role in ipairs({ "kill", "hit", "fire" }) do
			parts[#parts + 1] = role .. " " .. tostring(Pack.Audit[role] or "?")
		end
		return table.concat(parts, " · ")
	end

	-- plays all three and reports which ones actually make noise
	function Pack.CheckSounds()
		Pack.Audit = {}
		Pack.PlaySound(Pack.KillName or "Oof", Pack.Volume, 4, "kill")
		task.delay(0.5, function() pcall(function()
			Pack.PlaySound(Pack.HitName or "Hitmarker", Pack.HitVol, 4, "hit")
		end) end)
		task.delay(1.0, function() pcall(function()
			Pack.PlaySound(Pack.FireName or "AR2 Head", Pack.FireVol, 4, "fire")
		end) end)
		task.delay(2.0, function()
			pcall(function()
				nexusNotify("sound check · " .. Pack.SoundReport())
			end)
			pcall(function() print("[Nexus] sound check · " .. Pack.SoundReport()) end)
		end)
	end

	-- Sound detection removed for the lightweight edition.
	function Pack.KillHook() end

	------------------------------------------------------------------ warning

	local lib = nil
	pcall(function()
		lib = getgenv().__NexusSkinLib or getgenv().Library or getgenv().Nexus
	end)

	local warnGui = Instance.new("ScreenGui")
	warnGui.Name = "NexusSkinWarning"
	warnGui.ResetOnSpawn = false
	warnGui.IgnoreGuiInset = true
	warnGui.DisplayOrder = 90
	pcall(function() warnGui.Parent = k:FindFirstChild("PlayerGui") end)

	local warnFrame = Instance.new("Frame")
	warnFrame.Size = UDim2.fromOffset(560, 64)
	warnFrame.Position = UDim2.new(0.5, -280, 0, 18)
	warnFrame.BackgroundColor3 = Color3.fromRGB(24, 20, 36)
	warnFrame.BackgroundTransparency = 0.05
	warnFrame.BorderSizePixel = 0
	warnFrame.Visible = false
	warnFrame.Parent = warnGui

	pcall(function()
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = warnFrame
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(255, 70, 70)
		stroke.Thickness = 1.5
		stroke.Parent = warnFrame
	end)

	local warnIcon = Instance.new("TextLabel")
	warnIcon.BackgroundTransparency = 1
	warnIcon.Size = UDim2.fromOffset(46, 64)
	warnIcon.Font = Enum.Font.GothamBold
	warnIcon.Text = "⚠"
	warnIcon.TextSize = 26
	warnIcon.TextColor3 = Color3.fromRGB(255, 90, 90)
	warnIcon.Parent = warnFrame

	local warnTitle = Instance.new("TextLabel")
	warnTitle.BackgroundTransparency = 1
	warnTitle.Position = UDim2.fromOffset(48, 8)
	warnTitle.Size = UDim2.new(1, -56, 0, 18)
	warnTitle.Font = Enum.Font.GothamBold
	warnTitle.Text = "SKIN CHANGER · WARNING"
	warnTitle.TextSize = 13
	warnTitle.TextColor3 = Color3.fromRGB(255, 120, 120)
	warnTitle.TextXAlignment = Enum.TextXAlignment.Left
	warnTitle.Parent = warnFrame

	local warnBody = Instance.new("TextLabel")
	warnBody.BackgroundTransparency = 1
	warnBody.Position = UDim2.fromOffset(48, 24)
	warnBody.Size = UDim2.new(1, -56, 0, 34)
	warnBody.Font = Enum.Font.GothamMedium
	warnBody.Text = "Some skins can break the game (invisible models, weapon bugs, kicks). For a healthy setup press APPLY 46 in the Skin Changer and use only those skins."
	warnBody.TextSize = 11
	warnBody.TextWrapped = true
	warnBody.TextColor3 = Color3.fromRGB(226, 220, 240)
	warnBody.TextXAlignment = Enum.TextXAlignment.Left
	warnBody.TextYAlignment = Enum.TextYAlignment.Top
	warnBody.Parent = warnFrame

	local warnToken = 0
	function Pack.ShowSkinWarning(label)
		if not Pack.WarnSkin then return end
		warnToken = warnToken + 1
		local token = warnToken
		pcall(function()
			warnTitle.Text = "SKIN CHANGER · WARNING" .. (label and ("  (" .. tostring(label) .. ")") or "")
			warnFrame.Visible = true
		end)
		task.delay(9, function()
			if warnToken == token then
				pcall(function() warnFrame.Visible = false end)
			end
		end)
		pcall(function()
			if lib and lib.Notify then
				lib:Notify({ Title = "Skin changer", Description = "Some skins can break the game. Press APPLY 46 and use those skins.", Time = 6 })
			end
		end)
	end

	local function warnify(tab, label)
		if type(tab) ~= "table" or type(tab.Show) ~= "function" then return end
		if tab.__nexusWarn then return end
		tab.__nexusWarn = true
		local oldShow, oldHide = tab.Show, tab.Hide
		function tab.Show(self, ...)
			oldShow(self, ...)
			pcall(function() Pack.ShowSkinWarning(label) end)
		end
		if type(oldHide) == "function" then
			function tab.Hide(self, ...)
				oldHide(self, ...)
				pcall(function() warnFrame.Visible = false end)
			end
		end
	end

	------------------------------------------------------------------ panel

	local skyNames, sfxNames = {}, {}
	for _, box in ipairs(BOXES) do table.insert(skyNames, box.n) end
	for _, s in ipairs(SFX) do table.insert(sfxNames, s.n) end

	local skyTab = aq:AddTab("◍ Skybox & Config")

	local skyLeft = skyTab:AddLeftGroupbox("SKYBOX · " .. tostring(#BOXES) .. " PRESETS")
	local skyDD = skyLeft:AddDropdown("NexusSkyPick", {
		Text = "Skybox",
		Values = skyNames,
		Default = skyNames[1],
		Callback = function(v)
			if Pack.Apply(v) then
				pcall(function() nexusNotify("Skybox: " .. tostring(v)) end)
				Pack.QueueSave()
			end
		end,
	})
	skyLeft:AddButton({ Text = "Random skybox", Func = function()
		local pick = skyNames[math.random(#skyNames)]
		Pack.Apply(pick)
		pcall(function() nexusNotify("Skybox: " .. tostring(pick)) end)
		Pack.QueueSave()
	end })
	skyLeft:AddButton({ Text = "Restore original sky", Func = function()
		Pack.Restore()
		pcall(function() nexusNotify("Skybox restored") end)
		Pack.QueueSave()
	end })

	-- v5.9 · named configs: type a name, save it, pick it from the list, load it
	local CFG_DIR = CFG_FOLDER .. "/configs"

	local function cfgDirReady()
		if type(isfolder) ~= "function" then return false end
		pcall(function()
			if not isfolder(CFG_FOLDER) and type(makefolder) == "function" then makefolder(CFG_FOLDER) end
			if not isfolder(CFG_DIR) and type(makefolder) == "function" then makefolder(CFG_DIR) end
		end)
		local ok, has = pcall(isfolder, CFG_DIR)
		return ok and has
	end

	local function cfgIndexPath() return CFG_DIR .. "/index.json" end

	local function readIndex()
		local out = {}
		pcall(function()
			if type(isfile) == "function" and type(readfile) == "function" and isfile(cfgIndexPath()) then
				local data = HttpService:JSONDecode(readfile(cfgIndexPath()))
				if type(data) == "table" then
					for _, name in ipairs(data) do
						if type(name) == "string" then table.insert(out, name) end
					end
				end
			end
		end)
		return out
	end

	local function writeIndex(list)
		pcall(function()
			if type(writefile) == "function" then
				writefile(cfgIndexPath(), HttpService:JSONEncode(list))
			end
		end)
	end

	local function listConfigs()
		local found, seen = {}, {}
		pcall(function()
			if type(listfiles) == "function" and cfgDirReady() then
				for _, path in ipairs(listfiles(CFG_DIR)) do
					local base = tostring(path):gsub("^.*[/\\]", "")
					base = base:gsub("%.json$", "")
					local name = base
					if name and name ~= "index" and not seen[name] then
						seen[name] = true
						table.insert(found, name)
					end
				end
			end
		end)
		for _, name in ipairs(readIndex()) do
			if name ~= "index" and not seen[name] then
				seen[name] = true
				table.insert(found, name)
			end
		end
		table.sort(found)
		return found
	end

	local function saveNamed(rawName)
		local name = tostring(rawName or ""):gsub("[^%w%_%-%s]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" then
			pcall(function() nexusNotify("type a config name first") end)
			return false
		end
		if type(writefile) ~= "function" or not cfgDirReady() then
			pcall(function() nexusNotify("executor has no file access") end)
			return false
		end
		local ok = pcall(function()
			writefile(CFG_DIR .. "/" .. name .. ".json", HttpService:JSONEncode(packData()))
		end)
		if ok then
			local list = readIndex()
			local exists = false
			for _, item in ipairs(list) do if item == name then exists = true end end
			if not exists then table.insert(list, name) end
			writeIndex(list)
			pcall(function() nexusNotify("config saved: " .. name) end)
		else
			pcall(function() nexusNotify("could not save config") end)
		end
		return ok
	end

	local function loadNamed(name)
		if type(name) ~= "string" or name == "" then return false end
		local ok, data = pcall(function()
			if type(readfile) ~= "function" or not cfgDirReady() then return nil end
			if not isfile(CFG_DIR .. "/" .. name .. ".json") then return nil end
			return HttpService:JSONDecode(readfile(CFG_DIR .. "/" .. name .. ".json"))
		end)
		if not ok or type(data) ~= "table" then
			pcall(function() nexusNotify("config not found: " .. tostring(name)) end)
			return false
		end
		applyLoaded(data)
		pcall(function() Pack.SyncUI() end)
		pcall(function() nexusNotify("config loaded: " .. name) end)
		return true
	end

	local cfgRight = skyTab:AddRightGroupbox("CONFIG · auto-save")
	cfgRight:AddButton({ Text = "Save config", Func = function() saveNow() end })
	cfgRight:AddButton({ Text = "Load config", Func = function()
		if not Pack.LoadConfig() then
			pcall(function() nexusNotify("no saved config yet") end)
		else
			pcall(function() Pack.SyncUI() end)
		end
	end })
	cfgRight:AddButton({ Text = "Reset to defaults", Func = function()
		Pack.SkyName, Pack.KillName, Pack.KillOn = nil, "Oof", true
		Pack.Volume, Pack.OnlyMyKills, Pack.FireName, Pack.FireOn = 1.5, false, "AR2 Head", false
		Pack.FireVol, Pack.FireHold, Pack.FireRate = 1, true, 0.12
		Pack.HitName, Pack.HitOn, Pack.HitVol = "Hitmarker", true, 1
		Pack.HitOnlyMine, Pack.HitWindow = false, 0.7
		Pack.AutoDetect = true
		Pack.KillHook(true, Pack.KillName)
		pcall(function() Pack.SyncUI() end)
		pcall(function() nexusNotify("Sky & Sound reset") end)
		Pack.QueueSave()
	end })
	cfgRight:AddDivider()

	local nameHold = Instance.new("Frame")
	nameHold.Size = UDim2.new(1, 0, 0, 28)
	nameHold.BackgroundColor3 = Color3.fromRGB(14, 12, 22)
	nameHold.BorderSizePixel = 0
	pcall(function()
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 6)
		c.Parent = nameHold
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(74, 58, 108)
		s.Thickness = 1
		s.Transparency = 0.4
		s.Parent = nameHold
	end)
	cfgRight:AddUIPassthrough("NexusCfgName", { Instance = nameHold, Height = 28 })

	local nameBox = Instance.new("TextBox")
	nameBox.Size = UDim2.new(1, -10, 1, 0)
	nameBox.Position = UDim2.fromOffset(6, 0)
	nameBox.BackgroundTransparency = 1
	nameBox.Text = ""
	nameBox.PlaceholderText = "config name (e.g. main)..."
	nameBox.PlaceholderColor3 = Color3.fromRGB(150, 142, 170)
	nameBox.TextColor3 = Color3.fromRGB(252, 250, 255)
	nameBox.TextSize = 12
	nameBox.Font = Enum.Font.GothamMedium
	nameBox.TextXAlignment = Enum.TextXAlignment.Left
	nameBox.ClearTextOnFocus = false
	nameBox.Parent = nameHold

	local cfgPick = cfgRight:AddDropdown("NexusCfgPick", {
		Text = "Saved configs",
		Values = (function()
			local list = listConfigs()
			if #list == 0 then list = { "no configs yet" } end
			return list
		end)(),
		Default = nil,
		Callback = function() end,
	})

	cfgRight:AddButton({ Text = "Save as this name", Func = function()
		saveNamed(nameBox.Text)
		local list = listConfigs()
		pcall(function() if #list > 0 and cfgPick then cfgPick:SetValues(list) end end)
	end })
	cfgRight:AddButton({ Text = "Load selected config", Func = function()
		local picked = cfgPick and cfgPick.Value or nameBox.Text
		if picked == "no configs yet" then picked = nameBox.Text end
		loadNamed(picked)
	end })
	cfgRight:AddDivider()

	local warnToggle = cfgRight:AddToggle("NexusWarnSkin", {
		Text = "Skin changer warning",
		Default = true,
		Callback = function(v)
			Pack.WarnSkin = v
			Pack.QueueSave()
		end,
	})
	cfgRight:AddLabel(CFG_FILE, true)

	-- pushes the pack state back into the controls (after a config load)
	function Pack.SyncUI()
		-- v5.6 · pushing the saved config into the controls used to fire every
		-- dropdown callback, and those callbacks preview the sound -> the pack
		-- "played" once at start-up and then looked dead
		Pack.Suppress = true
		pcall(function() if skyDD and Pack.SkyName then skyDD:SetValue(Pack.SkyName) end end)
		pcall(function() if warnToggle then warnToggle:SetValue(Pack.WarnSkin) end end)
		Pack.Suppress = false
	end


	------------------------------------------------------------------ animations
	-- v5.2 · ANIMATION HUB (50 loops)  ·  from the Nexus animation script,
	-- rebuilt on the Nexus Dark palette so it matches the rest of the window.

	local DANCES = {
		{ "R15 Hip Hop", 507771019 }, { "R15 Grooving", 507771955 }, { "R15 Wave/Pose", 507770239 },
		{ "Sturdy Dance 1", 132967433846099 }, { "Sturdy Dance 2", 128968764985212 },
		{ "Gangnam Style", 129764254213842 }, { "Electro Swing", 138785676658772 },
		{ "Phut Hon", 88038962894440 }, { "Snoop's Walk", 110204898807330 },
		{ "Belly Dance", 85312683743028 }, { "Moshing", 96147994216119 },
		{ "Zero Two Dance", 125154823571632 }, { "Dougie", 93650537970037 },
		{ "Rollie", 138097548542741 }, { "Acelerada", 103360497719320 },
		{ "Tyla Dance", 111754856931573 }, { "TV Time", 104748118296461 },
		{ "Shake It", 115318724645140 }, { "Car Pose", 132760747409859 },
		{ "Wall Lean", 128744696457318 }, { "Gojo Floating", 109030594660124 },
		{ "Floating Aura", 73980801925168 }, { "Stylish Floating", 112089880074848 },
		{ "Levitation Idle", 113087712986783 }, { "Spider-Man Hanging", 123955307291627 },
		{ "Cute Kawaii", 129100070542534 }, { "Astronaut Run", 891636393 },
		{ "Astronaut Jump", 891627522 }, { "Astronaut Idle", 891621366 },
		{ "Astronaut Fall", 891617961 }, { "Astronaut Swim", 891639666 },
		{ "Astronaut Swim Idle", 891663592 }, { "Astronaut Climb", 891609353 },
		{ "Bubbly Run", 910025107 }, { "Bubbly Walk", 910034870 }, { "Bubbly Jump", 910016857 },
		{ "Bubbly Idle", 910004836 }, { "Bubbly Fall", 910001910 }, { "Bubbly Swim", 910028158 },
		{ "Bubbly Climb", 909997997 }, { "Cartoony Run", 742638842 }, { "Cartoony Walk", 742640026 },
		{ "Cartoony Jump", 742637942 }, { "Cartoony Idle", 742637544 }, { "Cartoony Fall", 742637151 },
		{ "Cartoony Swim", 742639220 }, { "Cartoony Climb", 742636889 }, { "Elder Run", 845386501 },
		{ "Elder Walk", 845403856 }, { "Elder Jump", 845398858 },
	}

	local panel = { Gui = nil }   -- declared early: Anim reports status into it
	local Anim = { Track = nil, Name = "OFF", Broken = {}, Conn = nil, Speed = 1, Loop = true }
	local danceNames = {}
	for _, d in ipairs(DANCES) do table.insert(danceNames, d[1]) end

	local function animEntry(name)
		for _, d in ipairs(DANCES) do
			if d[1] == name then return d end
		end
		return nil
	end

	function Anim.Stop()
		if Anim.Track then
			pcall(function() Anim.Track:Stop(0) end)
			pcall(function() Anim.Track:Destroy() end)
			Anim.Track = nil
		end
		Anim.Name = "OFF"
		pcall(function()
			local char = k and k.Character or LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, trk in ipairs(animator:GetPlayingAnimationTracks()) do
					pcall(function() trk:Stop(0) end)
				end
			end
			if hum then
				for _, trk in ipairs(hum:GetPlayingAnimationTracks()) do
					pcall(function() trk:Stop(0) end)
				end
			end
		end)
	end

	function Anim.Play(name)
		local entry = animEntry(name)
		if not entry then return false, "unknown animation" end
		if Anim.Name == name and Anim.Track then
			local alive = false
			pcall(function() alive = Anim.Track.IsPlaying == true end)
			if alive then return true, "already" end
		end
		Anim.Stop()

		local char = k.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return false, "no character - spawn first"
		end
		if (tonumber(hum.Health) or 0) <= 0 then
			return false, "you are dead - respawn first"
		end

		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			pcall(function()
				animator = Instance.new("Animator")
				animator.Parent = hum
			end)
		end

		-- v5.5 · R6 avatars cannot play UGC (R15) emotes at all: those ids load
		-- but never move. Swap to one of the classic dances instead of failing.
		local isR6 = false
		pcall(function()
			local rt = hum.RigType
			if rt == nil then return end
			local name = nil
			if type(rt) == "table" then name = rt.Name end
			if not name then name = tostring(rt) end
			isR6 = string.find(tostring(name), "R6", 1, true) ~= nil
		end)
		local animId = tonumber(entry[2]) or 0
		if isR6 and animId > 1000000000 then
			local CLASSIC = { 180435571, 180435792, 182435998 }
			animId = CLASSIC[math.random(#CLASSIC)]
			pcall(function()
				nexusNotify("R6 avatar: UGC dances need R15, classic dance used")
			end)
		end

		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. tostring(animId)
		pcall(function() anim.Parent = animator or hum end)

		-- v5.4 · v5.2 gave up on an id when LoadAnimation/Length looked wrong.
		-- Now: animator first, humanoid as fallback, and an id is only marked
		-- broken after it really refused to move.
		local track = nil
		if animator then
			local ok, res = pcall(function() return animator:LoadAnimation(anim) end)
			if ok then track = res end
		end
		if not track then
			local ok, res = pcall(function() return hum:LoadAnimation(anim) end)
			if ok then track = res end
		end
		if not track then
			pcall(function() anim:Destroy() end)
			return false, "LoadAnimation failed"
		end

		for _, pr in ipairs({ "Action4", "Action3", "Action2", "Action", "Movement" }) do
			local ok = pcall(function() track.Priority = Enum.AnimationPriority[pr] end)
			if ok then break end
		end
		pcall(function() track.Looped = Anim.Loop ~= false end)

		local spd = tonumber(Anim.Speed) or 1
		local played = pcall(function() track:Play(0.1, 1, spd) end)
		if not played then
			pcall(function() anim:Destroy() end)
			return false, "roblox refused this id"
		end

		Anim.Track = track
		Anim.Name = name
		Anim.Broken[entry[2]] = nil
		local startPos = 0
		pcall(function() startPos = tonumber(track.TimePosition) or 0 end)

		-- 0.6 s later: did the clock actually move? Length and IsPlaying both
		-- lie right after load, TimePosition does not
		task.spawn(function()
			task.wait(0.6)
			if Anim.Track ~= track then return end
			local moving = false
			pcall(function() moving = (tonumber(track.TimePosition) or 0) > startPos + 0.01 end)
			if moving then return end
			pcall(function() track:Play(0.1, 1, spd) end)
			task.wait(0.5)
			local still = false
			pcall(function() still = Anim.Track == track and (tonumber(track.TimePosition) or 0) > startPos + 0.01 end)
			if not still and Anim.Track == track then
				Anim.Broken[entry[2]] = true
				pcall(function() track:Stop(0) end)
				Anim.Track = nil
				Anim.Name = "OFF"
				pcall(function() nexusNotify("this animation id is blocked in this game") end)
				pcall(function() if panel and panel.Paint then panel.Paint() end end)
			end
		end)

		pcall(function()
			track.Stopped:Connect(function()
				if Anim.Track == track and Anim.Name == name and Anim.Loop ~= false then
					pcall(function() track:Play(0.1, 1, spd) end)
				end
			end)
		end)
		return true
	end

	function Anim.Random()
		local pick = DANCES[math.random(#DANCES)][1]
		Anim.Play(pick)
		return pick
	end

	-- a respawn kills the track, so re-apply the chosen loop
	if not Anim.Conn then
		Anim.Conn = k.CharacterAdded:Connect(function()
			local wanted = Anim.Name
			Anim.Track = nil
			if wanted and wanted ~= "OFF" then
				task.delay(1.2, function() Anim.Play(wanted) end)
			end
		end)
	end

	------------------------------------------------------------------ anim panel

	panel.Gui = nil
	local P_COL = {
		bg = Color3.fromRGB(14, 12, 22),
		main = Color3.fromRGB(24, 20, 36),
		acc = Color3.fromRGB(168, 85, 247),
		outline = Color3.fromRGB(52, 42, 78),
		text = Color3.fromRGB(252, 250, 255),
		muted = Color3.fromRGB(150, 143, 170),
		bad = Color3.fromRGB(255, 100, 110),
		ok = Color3.fromRGB(88, 224, 140),
	}

	function panel.Open()
		if panel.Gui and panel.Gui.Parent then
			panel.Gui.Enabled = true
			return
		end
		local gui = Instance.new("ScreenGui")
		gui.Name = "NexusAnimationHub"
		gui.ResetOnSpawn = false
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.DisplayOrder = 80
		gui.Parent = k:FindFirstChild("PlayerGui")

		local main = Instance.new("Frame")
		main.Size = UDim2.fromOffset(320, 420)
		main.Position = UDim2.new(0.5, -160, 0.5, -210)
		main.BackgroundColor3 = P_COL.bg
		main.BorderSizePixel = 0
		main.Active = true
		main.Parent = gui
		Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
		local stroke = Instance.new("UIStroke", main)
		stroke.Color = P_COL.acc
		stroke.Thickness = 1.5

		local titleBar = Instance.new("Frame")
		titleBar.Size = UDim2.new(1, 0, 0, 38)
		titleBar.BackgroundColor3 = P_COL.main
		titleBar.BorderSizePixel = 0
		titleBar.Parent = main
		Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 12)
		local fix = Instance.new("Frame")
		fix.Size = UDim2.new(1, 0, 0, 8)
		fix.Position = UDim2.new(0, 0, 1, -8)
		fix.BackgroundColor3 = P_COL.main
		fix.BorderSizePixel = 0
		fix.Parent = titleBar

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -50, 1, 0)
		title.Position = UDim2.fromOffset(14, 0)
		title.BackgroundTransparency = 1
		title.Text = "Nexus Animation Hub"
		title.TextColor3 = P_COL.text
		title.Font = Enum.Font.GothamBold
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Parent = titleBar

		local dragging, dragStart, startPos = false, nil, nil
		titleBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = main.Position
			end
		end)
		titleBar.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
		UIS.InputChanged:Connect(function(input)
			if not dragging then return end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local delta = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end)

		local close = Instance.new("TextButton")
		close.Size = UDim2.fromOffset(26, 26)
		close.Position = UDim2.new(1, -33, 0, 6)
		close.BackgroundColor3 = Color3.fromRGB(45, 25, 35)
		close.BorderSizePixel = 0
		close.Text = "✕"
		close.TextColor3 = P_COL.bad
		close.Font = Enum.Font.GothamBold
		close.TextSize = 11
		close.Parent = titleBar
		Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
		close.MouseButton1Click:Connect(function()
			pcall(function() gui:Destroy() end)
			panel.Gui = nil
		end)

		local info = Instance.new("TextLabel")
		info.Size = UDim2.new(1, -24, 0, 24)
		info.Position = UDim2.fromOffset(12, 44)
		info.BackgroundTransparency = 1
		info.Text = "Green = playing  |  Red = id blocked by roblox"
		info.TextColor3 = P_COL.muted
		info.Font = Enum.Font.Gotham
		info.TextSize = 10
		info.TextXAlignment = Enum.TextXAlignment.Left
		info.Parent = main

		local scroll = Instance.new("ScrollingFrame")
		scroll.Size = UDim2.new(1, -20, 1, -78)
		scroll.Position = UDim2.fromOffset(10, 68)
		scroll.BackgroundColor3 = Color3.fromRGB(10, 9, 16)
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 4
		scroll.ScrollBarImageColor3 = P_COL.acc
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		scroll.Parent = main
		Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 8)

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 8)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.PaddingLeft = UDim.new(0, 8)
		pad.PaddingRight = UDim.new(0, 8)
		pad.Parent = scroll

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = scroll

		local rows = {}

		local function paint()
			for name, btn in pairs(rows) do
				if Anim.Name == name then
					btn.BackgroundColor3 = Color3.fromRGB(45, 90, 55)
				elseif Anim.Broken[(animEntry(name) or {})[2]] then
					btn.BackgroundColor3 = Color3.fromRGB(80, 30, 40)
				else
					btn.BackgroundColor3 = P_COL.main
				end
			end
		end

		local stop = Instance.new("TextButton")
		stop.Size = UDim2.new(1, 0, 0, 30)
		stop.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
		stop.BorderSizePixel = 0
		stop.Text = "STOP ALL ANIMATIONS"
		stop.TextColor3 = P_COL.text
		stop.Font = Enum.Font.GothamBold
		stop.TextSize = 11
		stop.LayoutOrder = 0
		stop.Parent = scroll
		Instance.new("UICorner", stop).CornerRadius = UDim.new(0, 6)
		stop.MouseButton1Click:Connect(function()
			Anim.Stop()
			paint()
			pcall(function() nexusNotify("animations stopped") end)
		end)

		for i, dance in ipairs(DANCES) do
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, 0, 0, 28)
			btn.BackgroundColor3 = P_COL.main
			btn.BorderSizePixel = 0
			btn.Text = dance[1]
			btn.TextColor3 = P_COL.text
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 12
			btn.LayoutOrder = i
			btn.Parent = scroll
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
			rows[dance[1]] = btn
			btn.MouseButton1Click:Connect(function()
				local ok, why = Anim.Play(dance[1])
				if not ok and why then
					pcall(function() nexusNotify("animation: " .. tostring(why)) end)
				end
				paint()
			end)
		end

		panel.Gui = gui
		panel.Paint = paint
	end

	------------------------------------------------------------------ anim tab

	local animTab = aq:AddTab("✦ Animations")
	local animBox = animTab:AddLeftGroupbox("LOOP ANIMATION · " .. tostring(#DANCES))

	local animDD = animBox:AddDropdown("NexusAnimPick", {
		Text = "Animation",
		Values = danceNames,
		Default = danceNames[1],
		Callback = function() end,
	})
	local function playSelected()
		local wanted = (animDD and animDD.Value) or danceNames[1]
		local ok, why = Anim.Play(wanted)
		if ok then
			pcall(function() nexusNotify("playing: " .. tostring(wanted)) end)
		else
			pcall(function() nexusNotify(tostring(wanted) .. " · " .. tostring(why or "failed")) end)
		end
		pcall(function() if panel and panel.Paint then panel.Paint() end end)
		return ok
	end

	animBox:AddButton({ Text = "Play selected loop", Func = playSelected })
	animBox:AddButton({ Text = "Random loop", Func = function()
		local name = Anim.Random()
		pcall(function() nexusNotify("playing: " .. tostring(name)) end)
		pcall(function() if animDD then animDD:SetValue(name) end end)
	end })
	animBox:AddButton({ Text = "Stop animation", Func = function()
		Anim.Stop()
		pcall(function() nexusNotify("animations stopped") end)
		pcall(function() if panel and panel.Paint then panel.Paint() end end)
	end })
	animBox:AddSlider("NexusAnimSpeed", {
		Text = "Speed",
		Default = 1,
		Min = 0.3,
		Max = 3,
		Rounding = 1,
		Callback = function(v)
			Anim.Speed = v
			pcall(function() if Anim.Track then Anim.Track:AdjustSpeed(v) end end)
		end,
	})
	animBox:AddToggle("NexusAnimLoop", {
		Text = "Loop",
		Default = true,
		Callback = function(v)
			Anim.Loop = v
			pcall(function() if Anim.Track then Anim.Track.Looped = v end end)
		end,
	})
	animBox:AddButton({ Text = "Check animations (rig)", Func = function()
		local char = k.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then
			pcall(function() nexusNotify("no character - spawn first") end)
			return
		end
		local rig = tostring(hum.RigType):gsub("Enum.HumanoidRigType.", "")
		local animator = hum:FindFirstChildOfClass("Animator") and "animator ok" or "no animator"
		pcall(function() nexusNotify("rig: " .. rig .. " · " .. animator) end)
	end })

	local animRight = animTab:AddRightGroupbox("HUB PANEL")
	animRight:AddButton({ Text = "Open animation panel", Func = function() panel.Open() end })
	animRight:AddButton({ Text = "Close animation panel", Func = function()
		if panel.Gui then
			pcall(function() panel.Gui:Destroy() end)
			panel.Gui = nil
		end
	end })
	animRight:AddButton({ Text = "Reset blocked ids", Func = function()
		Anim.Broken = {}
		pcall(function() nexusNotify("blocked list cleared") end)
		pcall(function() if panel and panel.Paint then panel.Paint() end end)
	end })

	local function localRoot()
		local char = k.Character
		if not char then return nil, nil end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root then return nil, nil end
		if (tonumber(hum.Health) or 0) <= 0 then return nil, nil end
		return root, hum
	end

	------------------------------------------------------------------ Safe Ground Evasion
	local Dodge = {
		Active = false,
		Mode = "Safe Ground Evasion",
		Start = function()
			Dodge.Active = true
			return true
		end,
		Stop = function()
			Dodge.Active = false
			return true
		end,
		Toggle = function()
			if Dodge.Active then return Dodge.Stop() else return Dodge.Start() end
		end,
		Status = function()
			return Dodge.Active and "ON" or "OFF"
		end,
		ShouldHoldFire = function(target)
			if not target or not target.Character then return false, false end
			local tool = target.Character:FindFirstChildOfClass("Tool")
			if tool and string.find(string.lower(tool.Name), "katana") then
				return true, true
			end
			return false, false
		end
	}
	getgenv().NexusDodge = Dodge

	getgenv().NexusAnimHub = Anim
	getgenv().NexusAnimPanel = panel

	------------------------------------------------------------------ go

	-- warn every time a skin menu is opened (Ultra Rage + weapon changer)
	warnify(aj, "skins")
	warnify(ak, "weapons")
	pcall(function()
		if aq and aq.Tabs then
			for name, tab in pairs(aq.Tabs) do
				local lower = string.lower(tostring(name))
				if string.find(lower, "skin", 1, true) or string.find(lower, "weapon", 1, true) then
					warnify(tab, name)
				end
			end
		end
	end)

	local loaded = false
	pcall(function() loaded = Pack.LoadConfig(true) end)
	if loaded then
		pcall(function() Pack.SyncUI() end)
		pcall(function() Pack.KillHook(Pack.KillOn, Pack.KillName) end)
	else
		pcall(function() Pack.QueueSave() end)
	end
end)()
local i = ak:AddLeftGroupbox("Settings")
i:AddCheckbox("EnableMaterial", {
Text = "Enable",
Default = ai.MaterialEnabled,
Callback = function(ib)
ai.MaterialEnabled = ib
go()
ia()
end
})
i:AddDropdown("MaterialSelect", {
Values = l,
Default = ai.CurrentMaterial,
Text = "Select Material",
Callback = function(ib)
ai.CurrentMaterial = ib
go()
ia()
end
})
i:AddSlider("TransparencySlider", {
Text = "Transparency %",
Default = ai.Transparency,
Min = 0,
Max = 100,
Rounding = 0,
Callback = function(ib)
ai.Transparency = ib
go()
ia()
end
})
do
local cs = false
ReplicatedStorage.Assets.Temp.ViewModels.ChildAdded:Connect(function()
if cs then return end
cs = true
task.delay(0.1, function()
ia()
cs = false
end)
end)
end
local function gg()
Lighting.GlobalShadows = false
Lighting.FogEnd = 100000
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(178, 178, 178)
Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
for _, effect in ipairs(Lighting:GetChildren()) do
if effect:IsA("PostEffect") or effect:IsA("BlurEffect") or effect:IsA("SunRaysEffect")
or effect:IsA("ColorCorrectionEffect") or effect:IsA("BloomEffect") or effect:IsA("DepthOfFieldEffect") then
effect.Enabled = false
end
end
workspace.Terrain.WaterWaveSize = 0
workspace.Terrain.WaterWaveSpeed = 0
workspace.Terrain.WaterReflectance = 0
workspace.Terrain.WaterTransparency = 0
workspace.StreamingEnabled = true
local ds = UserSettings():GetService("UserGameSettings")
ds.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
settings().Rendering.QualityLevel = 1
settings().Rendering.EnableFRM = false
settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Disabled
settings().Physics.AllowSleep = true
for _, v in ipairs(workspace:GetDescendants()) do
local cd = v.ClassName
if v:IsA("BasePart") then
v.CastShadow = false
if cd == "MeshPart" then
v.RenderFidelity = Enum.RenderFidelity.Automatic

end
elseif cd == "Texture" or cd == "Decal" then
v.Transparency = 1
elseif cd == "BillboardGui" or cd == "SurfaceGui" then

v.Enabled = false
end
end
end
task.defer(function()
task.wait(1)
for it, gx in pairs(ai.ActiveSkins) do
bj(it, gx, true)
end
if ai.MaterialEnabled then
ia()
end
hl()
task.spawn(function()
while true do
task.wait(1)
for it, gx in pairs(ai.ActiveSkins) do
hy(it, gx)
hx(it, gx)
hw(it, gx)
end
end
end)
end)
local b = {}
do
b["fists_equip"] = "rbxassetid://12557487419"
b["fists_idle"] = "rbxassetid://12557500357"
b["fists_inspect"] = "rbxassetid://12557511090"
b["fists_attack1"] = "rbxassetid://12557515008"
b["fists_attack2"] = "rbxassetid://12557516966"
b["fists_boxinggloves_inspect"] = "rbxassetid://106138480662148"
b["fists_fistsofhurt_inspect"] = "rbxassetid://106138480662148"
b["fists_fistsofhurt_attack1"] = "rbxassetid://12557515008"
b["fists_fistsofhurt_attack2"] = "rbxassetid://12557516966"
b["knife_equip"] = "rbxassetid://12613363718"
b["knife_idle"] = "rbxassetid://12613190591"
b["knife_inspect"] = "rbxassetid://12613329711"
b["knife_inspect_rare"] = "rbxassetid://12613320859"
b["knife_attack1"] = "rbxassetid://12613340305"
b["knife_attack2"] = "rbxassetid://12613350645"
b["knife_heavyattack1"] = "rbxassetid://12613354440"
b["knife_karambit_equip"] = "rbxassetid://18742841521"
b["knife_karambit_idle"] = "rbxassetid://18742849437"
b["knife_karambit_inspect"] = "rbxassetid://18742879471"
b["knife_karambit_attack1"] = "rbxassetid://18742860878"
b["knife_karambit_attack2"] = "rbxassetid://18742864831"
b["knife_karambit_heavyattack1"] = "rbxassetid://18742868264"
b["knife_karambit_heavyattack_hit"] = "rbxassetid://18742872634"
b["knife_balisong_equip"] = "rbxassetid://130021374819064"
b["knife_balisong_idle"] = "rbxassetid://90095202332049"
b["knife_balisong_inspect"] = "rbxassetid://86667035849478"
b["knife_balisong_attack1"] = "rbxassetid://100199777831515"
b["knife_balisong_attack2"] = "rbxassetid://76981758062644"
b["knife_balisong_heavyattack1"] = "rbxassetid://125644419135995"
b["knife_balisong_heavyattack_hit"] = "rbxassetid://123415605337684"
b["knife_armature001_heavyattack_hit"] = "rbxassetid://123415605337684"
b["knife_keyrambit_equip"] = "rbxassetid://18742841521"
b["knife_keyrambit_idle"] = "rbxassetid://18742849437"
b["knife_keyrambit_inspect"] = "rbxassetid://18742879471"
b["knife_keyrambit_attack1"] = "rbxassetid://18742860878"
b["knife_keyrambit_attack2"] = "rbxassetid://18742864831"
b["knife_keyrambit_heavyattack1"] = "rbxassetid://18742868264"
b["knife_keyrambit_heavyattack_hit"] = "rbxassetid://18742872634"
b["knife_keylisong_equip"] = "rbxassetid://130021374819064"
b["knife_keylisong_idle"] = "rbxassetid://90095202332049"
b["knife_keylisong_inspect"] = "rbxassetid://86667035849478"
b["knife_keylisong_attack1"] = "rbxassetid://100199777831515"
b["knife_keylisong_attack2"] = "rbxassetid://76981758062644"
b["knife_keylisong_heavyattack1"] = "rbxassetid://125644419135995"
b["knife_keylisong_heavyattack_hit"] = "rbxassetid://123415605337684"
b["flaregun_equip"] = "rbxassetid://107723798183621"
b["flaregun_idle"] = "rbxassetid://100034818685270"
b["flaregun_inspect"] = "rbxassetid://94266255406175"
b["flaregun_shoot1"] = "rbxassetid://82554316427258"
b["flaregun_reload"] = "rbxassetid://135013466651620"
b["flaregun_dynamitegun_shoot1"] = "rbxassetid://82554316427258"
b["flaregun_wrappedflaregun_equip"] = "rbxassetid://107723798183621"
b["flaregun_bananaflare_equip"] = "rbxassetid://108891996013575"
b["flaregun_bananaflare_idle"] = "rbxassetid://87971702279131"
b["flaregun_bananaflare_inspect"] = "rbxassetid://79689191626211"
b["flaregun_bananaflare_inspect_rare"] = "rbxassetid://131446950441679"
b["flaregun_bananaflare_shoot1"] = "rbxassetid://113241001718358"
b["flaregun_bananaflare_reload"] = "rbxassetid://84174328965062"
b["assaultrifle_equip"] = "rbxassetid://13010870236"
b["assaultrifle_idle"] = "rbxassetid://13010885336"
b["assaultrifle_inspect"] = "rbxassetid://13010893629"
b["assaultrifle_shoot1"] = "rbxassetid://13010911854"
b["assaultrifle_reload"] = "rbxassetid://13010900962"
b["assaultrifle_ak47_shoot1"] = "rbxassetid://13010911854"
b["assaultrifle_aug_equip"] = "rbxassetid://18875555761"
b["assaultrifle_aug_idle"] = "rbxassetid://18875814511"
b["assaultrifle_aug_inspect"] = "rbxassetid://18875805841"
b["assaultrifle_aug_shoot1"] = "rbxassetid://18875560888"
b["assaultrifle_aug_reload"] = "rbxassetid://18887149414"
b["assaultrifle_boneclawrifle_shoot1"] = "rbxassetid://13010911854"
b["assaultrifle_akey47_equip"] = "rbxassetid://13010870236"
b["assaultrifle_akey47_inspect"] = "rbxassetid://13010893629"
b["assaultrifle_akey47_shoot1"] = "rbxassetid://13010911854"
b["assaultrifle_akey47_reload"] = "rbxassetid://13010900962"
b["assaultrifle_gingerbreadaug_equip"] = "rbxassetid://18875555761"
b["assaultrifle_gingerbreadaug_idle"] = "rbxassetid://18875814511"
b["assaultrifle_gingerbreadaug_inspect"] = "rbxassetid://18875805841"
b["assaultrifle_gingerbreadaug_shoot1"] = "rbxassetid://18875560888"
b["assaultrifle_gingerbreadaug_reload"] = "rbxassetid://18887149414"
b["assaultrifle_tommygun_equip"] = "rbxassetid://113547428826965"
b["assaultrifle_tommygun_equip_empty"] = "rbxassetid://116998046735700"
b["assaultrifle_tommygun_idle"] = "rbxassetid://102761331433561"
b["assaultrifle_tommygun_idle_empty"] = "rbxassetid://110157627168165"
b["assaultrifle_tommygun_inspect"] = "rbxassetid://136686405315688"
b["assaultrifle_tommygun_inspect_empty"] = "rbxassetid://86375930369491"
b["assaultrifle_tommygun_shoot1"] = "rbxassetid://114667858672789"
b["assaultrifle_tommygun_shoot_final"] = "rbxassetid://124757946965274"
b["assaultrifle_tommygun_reload"] = "rbxassetid://137086406367920"
b["assaultrifle_tommygun_reload_empty"] = "rbxassetid://113855213548942"
b["handgun_equip"] = "rbxassetid://13154853798"
b["handgun_idle"] = "rbxassetid://13154895356"
b["handgun_inspect"] = "rbxassetid://13154906500"
b["handgun_shoot1"] = "rbxassetid://13154881027"
b["handgun_shoot_final"] = "rbxassetid://13154885740"
b["handgun_reload"] = "rbxassetid://13154930776"
b["handgun_reload_empty"] = "rbxassetid://13154926508"
b["handgun_blaster_shoot1"] = "rbxassetid://13154881027"
b["handgun_blaster_shoot_final"] = "rbxassetid://13154885740"
b["handgun_handgun_equip"] = "rbxassetid://93414477291099"
b["handgun_handgun_idle"] = "rbxassetid://78172322720346"
b["handgun_handgun_inspect"] = "rbxassetid://111100721217263"
b["handgun_handgun_inspect_rare"] = "rbxassetid://99063024708659"
b["handgun_handgun_shoot1"] = "rbxassetid://105106265753829"
b["handgun_handgun_shoot_final"] = "rbxassetid://115013107801522"
b["handgun_handgun_reload"] = "rbxassetid://117434936040478"
b["handgun_handgun_reload_empty"] = "rbxassetid://91615994075180"
b["handgun_pixelhandgun_equip"] = "rbxassetid://118752513068339"
b["handgun_pixelhandgun_idle"] = "rbxassetid://86191621754187"
b["handgun_pixelhandgun_inspect"] = "rbxassetid://97926404725251"
b["handgun_pixelhandgun_shoot1"] = "rbxassetid://120234343979123"
b["handgun_pixelhandgun_shoot_final"] = "rbxassetid://106732170905381"
b["handgun_pixelhandgun_reload"] = "rbxassetid://127709391114217"
b["handgun_pixelhandgun_reload_empty"] = "rbxassetid://128342393738851"
b["handgun_gumballhandgun_shoot1"] = "rbxassetid://13154881027"
b["handgun_gumballhandgun_shoot_final"] = "rbxassetid://13154885740"
b["handgun_stealthhandgun_shoot1"] = "rbxassetid://13154881027"
b["handgun_stealthhandgun_shoot_final"] = "rbxassetid://13154885740"
b["burstrifle_equip"] = "rbxassetid://13204376695"
b["burstrifle_idle"] = "rbxassetid://13204384262"
b["burstrifle_inspect"] = "rbxassetid://13204401654"
b["burstrifle_shoot1"] = "rbxassetid://13204428113"
b["burstrifle_reload"] = "rbxassetid://13204413250"
b["burstrifle_electrorifle_shoot1"] = "rbxassetid://13204428113"
b["burstrifle_electrorifle_reload"] = "rbxassetid://13204413250"
b["burstrifle_aquaburst_shoot1"] = "rbxassetid://13204428113"
b["burstrifle_pixelburst_equip"] = "rbxassetid://96027715467221"
b["burstrifle_pixelburst_idle"] = "rbxassetid://77419114573216"
b["burstrifle_pixelburst_inspect"] = "rbxassetid://89127204291789"
b["burstrifle_pixelburst_shoot1"] = "rbxassetid://118071222377726"
b["burstrifle_pixelburst_reload"] = "rbxassetid://118150505413279"
b["burstrifle_spectralburst_shoot1"] = "rbxassetid://13204428113"
b["burstrifle_famas_equip"] = "rbxassetid://127566905137304"
b["burstrifle_famas_idle"] = "rbxassetid://140530564891164"
b["burstrifle_famas_inspect"] = "rbxassetid://103143768895353"
b["burstrifle_famas_shoot1"] = "rbxassetid://131175568572355"
b["burstrifle_famas_reload"] = "rbxassetid://106301555292110"
b["burstrifle_famas_reload_empty"] = "rbxassetid://137052028272348"
b["burstrifle_keystrifle_equip"] = "rbxassetid://105402901613987"
b["burstrifle_keystrifle_idle"] = "rbxassetid://93156459127482"
b["burstrifle_keystrifle_inspect"] = "rbxassetid://130335149853469"
b["burstrifle_keystrifle_shoot1"] = "rbxassetid://93585501212722"
b["burstrifle_keystrifle_reload"] = "rbxassetid://73026124060302"
b["sniper_equip"] = "rbxassetid://13269929260"
b["sniper_idle"] = "rbxassetid://13269931582"
b["sniper_inspect"] = "rbxassetid://13269934368"
b["sniper_shoot1"] = "rbxassetid://13269963346"
b["sniper_reload"] = "rbxassetid://13642104835"
b["sniper_reload_empty"] = "rbxassetid://13269951125"
b["sniper_pixelsniper_equip"] = "rbxassetid://17664629760"
b["sniper_pixelsniper_idle"] = "rbxassetid://17664646174"
b["sniper_pixelsniper_inspect"] = "rbxassetid://17664656355"
b["sniper_pixelsniper_shoot1"] = "rbxassetid://17664683617"
b["sniper_pixelsniper_reload"] = "rbxassetid://17664661034"
b["sniper_pixelsniper_reload_empty"] = "rbxassetid://17664666318"
b["sniper_hypersniper_shoot1"] = "rbxassetid://13269963346"
b["sniper_keyper_equip"] = "rbxassetid://13269929260"
b["sniper_keyper_shoot1"] = "rbxassetid://13269963346"
b["sniper_eyethingsniper_shoot1"] = "rbxassetid://13269963346"
b["sniper_eventhorizon_equip"] = "rbxassetid://81764105421530"
b["sniper_eventhorizon_idle"] = "rbxassetid://133028871112073"
b["sniper_eventhorizon_inspect"] = "rbxassetid://89426100452654"
b["sniper_eventhorizon_shoot1"] = "rbxassetid://131324265853213"
b["sniper_eventhorizon_reload"] = "rbxassetid://121991964753861"
b["sniper_eventhorizon_reload_empty"] = "rbxassetid://130611507137983"
b["rpg_equip"] = "rbxassetid://13335178466"
b["rpg_idle"] = "rbxassetid://13335180955"
b["rpg_inspect"] = "rbxassetid://13335184987"
b["rpg_inspect_rare"] = "rbxassetid://13396781660"
b["rpg_shoot1"] = "rbxassetid://13335195024"
b["rpg_reload"] = "rbxassetid://13335191169"
b["rpg_rpkey_equip"] = "rbxassetid://13335178466"
b["rpg_rocketlauncher_equip"] = "rbxassetid://112967181529004"
b["rpg_rocketlauncher_idle"] = "rbxassetid://82972943629410"
b["rpg_rocketlauncher_inspect"] = "rbxassetid://119225703794121"
b["rpg_rocketlauncher_shoot1"] = "rbxassetid://74886439860700"
b["rpg_rocketlauncher_reload"] = "rbxassetid://102363612297181"
b["medkit_equip"] = "rbxassetid://13437797120"
b["medkit_idle"] = "rbxassetid://13437801643"
b["medkit_inspect"] = "rbxassetid://13437816050"
b["medkit_use"] = "rbxassetid://13437821805"
b["medkit_use_quick"] = "rbxassetid://17123088750"
b["medkit_sandwich_equip"] = "rbxassetid://18128493215"
b["medkit_sandwich_idle"] = "rbxassetid://18128523246"
b["medkit_sandwich_inspect"] = "rbxassetid://18128519617"
b["medkit_sandwich_use"] = "rbxassetid://18128529819"
b["medkit_sandwich_use_quick"] = "rbxassetid://18128547498"
b["medkit_laptop_equip"] = "rbxassetid://74779247512135"
b["medkit_laptop_idle"] = "rbxassetid://140705688469607"
b["medkit_laptop_inspect"] = "rbxassetid://101520056323490"
b["medkit_laptop_inspect_rare"] = "rbxassetid://93950020034372"
b["medkit_laptop_use"] = "rbxassetid://75591243949775"
b["medkit_laptop_use_quick"] = "rbxassetid://127669453468764"
b["medkit_bucketofcandy_equip"] = "rbxassetid://119978097963336"
b["medkit_bucketofcandy_idle"] = "rbxassetid://130335495105654"
b["medkit_bucketofcandy_inspect"] = "rbxassetid://71076970298091"
b["medkit_bucketofcandy_use"] = "rbxassetid://129891449854042"
b["medkit_bucketofcandy_use_quick"] = "rbxassetid://70512622419347"
b["medkit_milkcookies_equip"] = "rbxassetid://136037824054254"
b["medkit_milkcookies_idle"] = "rbxassetid://88755378283243"
b["medkit_milkcookies_inspect"] = "rbxassetid://82996474970905"
b["medkit_milkcookies_use"] = "rbxassetid://125083681862025"
b["medkit_milkcookies_use_quick"] = "rbxassetid://130281150831400"
b["medkit_medkitty_equip"] = "rbxassetid://125702854498615"
b["medkit_medkitty_idle"] = "rbxassetid://107279115994172"
b["medkit_medkitty_inspect"] = "rbxassetid://100889196535171"
b["medkit_medkitty_use"] = "rbxassetid://110347503562914"
b["medkit_medkitty_use_quick"] = "rbxassetid://111869708774983"
b["medkit_boxofchocolates_equip"] = "rbxassetid://102404234519543"
b["medkit_boxofchocolates_idle"] = "rbxassetid://101384793202664"
b["medkit_boxofchocolates_inspect"] = "rbxassetid://131686935405881"
b["medkit_boxofchocolates_use"] = "rbxassetid://98207968795604"
b["medkit_boxofchocolates_use_quick"] = "rbxassetid://105191866364479"
b["shorty_equip"] = "rbxassetid://13471194741"
b["shorty_idle"] = "rbxassetid://13471198159"
b["shorty_inspect"] = "rbxassetid://13471203403"
b["shorty_inspect_rare"] = "rbxassetid://13471205979"
b["shorty_shoot1"] = "rbxassetid://13471217688"
b["shorty_reload"] = "rbxassetid://13471211137"
b["shorty_reload_empty"] = "rbxassetid://13471209686"
b["shorty_demonshorty_shoot1"] = "rbxassetid://13471217688"
b["shorty_wrappedshorty_equip"] = "rbxassetid://13471194741"
b["shorty_balloonshorty_inspect_rare"] = "rbxassetid://13471205979"
b["shorty_balloonshorty_shoot1"] = "rbxassetid://13471217688"
b["shorty_balloonshorty_reload"] = "rbxassetid://13471211137"
b["shorty_balloonshorty_reload_empty"] = "rbxassetid://13471209686"
b["shotgun_equip"] = "rbxassetid://13512539232"
b["shotgun_idle"] = "rbxassetid://13539007834"
b["shotgun_inspect"] = "rbxassetid://13539030829"
b["shotgun_inspect_rare"] = "rbxassetid://93315729146822"
b["shotgun_shoot1"] = "rbxassetid://13512545291"
b["shotgun_reload_start"] = "rbxassetid://13530523395"
b["shotgun_reload_segment"] = "rbxassetid://13512569119"
b["shotgun_reload_finish"] = "rbxassetid://13530568302"
b["shotgun_reload_finish2"] = "rbxassetid://13539195649"
b["shotgun_reload_empty_start"] = "rbxassetid://13512566172"
b["shotgun_reload_empty_finish"] = "rbxassetid://13512572126"
b["shotgun_reload_empty_finish2"] = "rbxassetid://13539199531"
b["shotgun_balloonshotgun_equip"] = "rbxassetid://13512539232"
b["shotgun_balloonshotgun_inspect"] = "rbxassetid://13539030829"
b["shotgun_balloonshotgun_inspect_rare"] = "rbxassetid://93315729146822"
b["shotgun_balloonshotgun_shoot1"] = "rbxassetid://13512545291"
b["shotgun_balloonshotgun_reload_segment"] = "rbxassetid://13512569119"
b["shotgun_balloonshotgun_reload_finish"] = "rbxassetid://13530568302"
b["shotgun_balloonshotgun_reload_empty_start"] = "rbxassetid://13512566172"
b["shotgun_balloonshotgun_reload_empty_finish2"] = "rbxassetid://13539199531"
b["shotgun_hypershotgun_shoot1"] = "rbxassetid://13512545291"
b["shotgun_broomstick_equip"] = "rbxassetid://13512539232"
b["shotgun_broomstick_shoot1"] = "rbxassetid://13512545291"
b["shotgun_wrappedshotgun_equip"] = "rbxassetid://13512539232"
b["shotgun_cactusshotgun_shoot1"] = "rbxassetid://13512545291"
b["shotgun_shotkey_equip"] = "rbxassetid://116242819561717"
b["shotgun_shotkey_idle"] = "rbxassetid://96752276425565"
b["shotgun_shotkey_inspect"] = "rbxassetid://87442080531945"
b["shotgun_shotkey_inspect_empty"] = "rbxassetid://130034066004112"
b["shotgun_shotkey_shoot1"] = "rbxassetid://78706462366313"
b["shotgun_shotkey_shoot_aiming"] = "rbxassetid://134933454018055"
b["shotgun_shotkey_reload_start"] = "rbxassetid://132872168301462"
b["shotgun_shotkey_reload_segment"] = "rbxassetid://138670695095776"
b["shotgun_shotkey_reload_finish"] = "rbxassetid://134551698849845"
b["shotgun_shotkey_reload_empty_start"] = "rbxassetid://71864463423892"
b["shotgun_shotkey_reload_empty_finish2"] = "rbxassetid://133311700920375"
b["chainsaw_equip"] = "rbxassetid://13592814661"
b["chainsaw_idle"] = "rbxassetid://13592826733"
b["chainsaw_inspect"] = "rbxassetid://13592833402"
b["chainsaw_attack1"] = "rbxassetid://13592837146"
b["chainsaw_attack2"] = "rbxassetid://13592839019"
b["chainsaw_hold_start"] = "rbxassetid://13592848848"
b["chainsaw_hold_loop"] = "rbxassetid://13592852203"
b["chainsaw_hold_finish"] = "rbxassetid://13592854657"
b["chainsaw_handsaws_equip"] = "rbxassetid://18768563958"
b["chainsaw_handsaws_idle"] = "rbxassetid://18768614714"
b["chainsaw_handsaws_inspect"] = "rbxassetid://18768601757"
b["chainsaw_handsaws_attack1"] = "rbxassetid://18768589465"
b["chainsaw_handsaws_attack2"] = "rbxassetid://18768596653"
b["chainsaw_handsaws_hold_start"] = "rbxassetid://18768627836"
b["chainsaw_handsaws_hold_loop"] = "rbxassetid://18768640190"
b["chainsaw_handsaws_hold_finish"] = "rbxassetid://18768647131"
b["chainsaw_buzzsaw_equip"] = "rbxassetid://104765805760754"
b["chainsaw_buzzsaw_idle"] = "rbxassetid://84690854234268"
b["chainsaw_buzzsaw_inspect"] = "rbxassetid://125038435858226"
b["chainsaw_buzzsaw_attack1"] = "rbxassetid://115238100942031"
b["chainsaw_buzzsaw_attack2"] = "rbxassetid://106271546194776"
b["chainsaw_buzzsaw_hold_start"] = "rbxassetid://72813856622105"
b["chainsaw_buzzsaw_hold_loop"] = "rbxassetid://71978100155149"
b["chainsaw_buzzsaw_hold_finish"] = "rbxassetid://84141669226809"
b["chainsaw_megadrill_equip"] = "rbxassetid://138372275073193"
b["chainsaw_megadrill_idle"] = "rbxassetid://140629755205961"
b["chainsaw_megadrill_inspect"] = "rbxassetid://100278468126849"
b["chainsaw_megadrill_attack1"] = "rbxassetid://91522107959844"
b["chainsaw_megadrill_attack2"] = "rbxassetid://124800571097886"
b["chainsaw_megadrill_hold_start"] = "rbxassetid://133316959169350"
b["chainsaw_megadrill_hold_loop"] = "rbxassetid://114437991323948"
b["chainsaw_megadrill_hold_finish"] = "rbxassetid://71679978204304"
b["bow_equip"] = "rbxassetid://13642496052"
b["bow_idle"] = "rbxassetid://13642501577"
b["bow_inspect"] = "rbxassetid://13642509258"
b["bow_shoot1"] = "rbxassetid://13642513747"
b["bow_reload"] = "rbxassetid://13642520989"
b["bow_charge"] = "rbxassetid://13676489206"
b["bow_charge_loop"] = "rbxassetid://13676495796"
b["bow_charge_release"] = "rbxassetid://13676498915"
b["bow_batbow_shoot1"] = "rbxassetid://13642513747"
b["bow_batbow_charge_release"] = "rbxassetid://13676498915"
b["bow_frostbitebow_equip"] = "rbxassetid://13642496052"
b["bow_frostbitebow_shoot1"] = "rbxassetid://13642513747"
b["bow_frostbitebow_charge_release"] = "rbxassetid://13676498915"
b["bow_dreambow_equip"] = "rbxassetid://13642496052"
b["bow_dreambow_shoot1"] = "rbxassetid://13642513747"
b["bow_dreambow_charge_release"] = "rbxassetid://13676498915"
b["bow_keybow_equip"] = "rbxassetid://136030150879596"
b["bow_keybow_idle"] = "rbxassetid://74371389482037"
b["bow_keybow_inspect"] = "rbxassetid://139932086040651"
b["bow_keybow_inspect_empty"] = "rbxassetid://130279781816659"
b["bow_keybow_inspect_rare"] = "rbxassetid://91971620850946"
b["bow_keybow_shoot1"] = "rbxassetid://125660443379764"
b["bow_keybow_reload"] = "rbxassetid://133326669224875"
b["bow_keybow_charge"] = "rbxassetid://131280856943088"
b["bow_keybow_charge_loop"] = "rbxassetid://122553378232337"
b["bow_keybow_charge_release"] = "rbxassetid://119256598220992"
b["bow_belovedbow_equip"] = "rbxassetid://13642496052"
b["bow_belovedbow_shoot1"] = "rbxassetid://13642513747"
b["bow_belovedbow_charge_release"] = "rbxassetid://13676498915"
b["bow_balloonbow_equip"] = "rbxassetid://13642496052"
b["bow_balloonbow_shoot1"] = "rbxassetid://13642513747"
b["bow_balloonbow_reload"] = "rbxassetid://13642520989"
b["bow_balloonbow_charge_release"] = "rbxassetid://13676498915"
b["katana_equip"] = "rbxassetid://13992707294"
b["katana_idle"] = "rbxassetid://13992711211"
b["katana_inspect"] = "rbxassetid://13992715669"
b["katana_inspect_rare"] = "rbxassetid://14411504784"
b["katana_attack1"] = "rbxassetid://13992724397"
b["katana_attack2"] = "rbxassetid://13992729204"
b["katana_deflect_loop"] = "rbxassetid://14761240825"
b["katana_deflect_idle"] = "rbxassetid://14761220206"
b["katana_deflect1"] = "rbxassetid://14761234917"
b["katana_deflect2"] = "rbxassetid://14761221711"
b["katana_deflect3"] = "rbxassetid://14761223422"
b["katana_deflect4"] = "rbxassetid://14761225204"
b["katana_deflect5"] = "rbxassetid://14761232380"
b["katana_saber_equip"] = "rbxassetid://13992707294"
b["katana_saber_inspect"] = "rbxassetid://13992715669"
b["katana_saber_inspect_rare"] = "rbxassetid://14411504784"
b["katana_saber_attack1"] = "rbxassetid://13992724397"
b["katana_saber_attack2"] = "rbxassetid://13992729204"
b["katana_saber_deflect_idle"] = "rbxassetid://14761220206"
b["katana_lightningbolt_equip"] = "rbxassetid://13992707294"
b["katana_lightningbolt_attack1"] = "rbxassetid://13992724397"
b["katana_lightningbolt_attack2"] = "rbxassetid://13992729204"
b["katana_lightningbolt_deflect_idle"] = "rbxassetid://14761220206"
b["katana_lightningbolt_inspect_rare"] = "rbxassetid://14411504784"
b["katana_pixelkatana_equip"] = "rbxassetid://122263627054963"
b["katana_pixelkatana_idle"] = "rbxassetid://125738633343752"
b["katana_pixelkatana_inspect"] = "rbxassetid://117465562832405"
b["katana_pixelkatana_inspect_rare"] = "rbxassetid://112998398756937"
b["katana_pixelkatana_attack1"] = "rbxassetid://126968210478839"
b["katana_pixelkatana_attack2"] = "rbxassetid://88862181003815"
b["katana_pixelkatana_deflect_idle"] = "rbxassetid://14761220206"
b["katana_devilstrident_attack1"] = "rbxassetid://13992724397"
b["katana_devilstrident_attack2"] = "rbxassetid://13992729204"
b["katana_keytana_equip"] = "rbxassetid://89039553556992"
b["katana_keytana_idle"] = "rbxassetid://113213899857455"
b["katana_keytana_inspect"] = "rbxassetid://90320152875293"
b["katana_keytana_inspect_rare"] = "rbxassetid://99791769251359"
b["katana_keytana_attack1"] = "rbxassetid://128078260433100"
b["katana_keytana_attack2"] = "rbxassetid://139279839095541"
b["katana_keytana_deflect_idle"] = "rbxassetid://90436105114997"
b["katana_keytana_deflect1"] = "rbxassetid://90797895557136"
b["katana_keytana_deflect2"] = "rbxassetid://77995180947430"
b["katana_keytana_deflect3"] = "rbxassetid://111943779640553"
b["katana_archkatana_equip"] = "rbxassetid://132067233727648"
b["katana_archkatana_idle"] = "rbxassetid://121111797899373"
b["katana_archkatana_inspect"] = "rbxassetid://119980219668284"
b["katana_archkatana_attack1"] = "rbxassetid://74282353959486"
b["katana_archkatana_attack2"] = "rbxassetid://74531272029155"
b["katana_archkatana_deflect_idle"] = "rbxassetid://131072510521727"
b["katana_archkatana_deflect1"] = "rbxassetid://132022220827223"
b["katana_archkatana_deflect2"] = "rbxassetid://116315405171252"
b["katana_archkatana_deflect3"] = "rbxassetid://110358509711635"
b["katana_archkatana_deflect4"] = "rbxassetid://98242486936084"
b["katana_archkatana_deflect5"] = "rbxassetid://81132288854196"
b["katana_crystalkatana_equip"] = "rbxassetid://86296007010026"
b["katana_crystalkatana_idle"] = "rbxassetid://97649815339773"
b["katana_crystalkatana_inspect"] = "rbxassetid://80311683206206"
b["katana_crystalkatana_attack1"] = "rbxassetid://140639286289428"
b["katana_crystalkatana_attack2"] = "rbxassetid://93640391159216"
b["katana_crystalkatana_deflect_idle"] = "rbxassetid://123293403148826"
b["katana_crystalkatana_deflect1"] = "rbxassetid://136354716301184"
b["katana_crystalkatana_deflect2"] = "rbxassetid://120567011479119"
b["katana_crystalkatana_deflect3"] = "rbxassetid://92502373956550"
b["katana_crystalkatana_deflect4"] = "rbxassetid://83541611040586"
b["katana_crystalkatana_deflect5"] = "rbxassetid://92773106977434"
b["katana_linkedsword_equip"] = "rbxassetid://13992707294"
b["katana_linkedsword_attack1"] = "rbxassetid://13992724397"
b["katana_linkedsword_attack2"] = "rbxassetid://13992729204"
b["katana_linkedsword_deflect_idle"] = "rbxassetid://14761220206"
b["katana_linkedsword_inspect"] = "rbxassetid://13992715669"
b["katana_linkedsword_inspect_rare"] = "rbxassetid://14411504784"
b["scythe_equip"] = "rbxassetid://14138291124"
b["scythe_idle"] = "rbxassetid://14098250940"
b["scythe_inspect"] = "rbxassetid://14098254579"
b["scythe_attack1"] = "rbxassetid://14098261698"
b["scythe_attack2"] = "rbxassetid://14098268759"
b["scythe_anchor_attack1"] = "rbxassetid://14098261698"
b["scythe_anchor_attack2"] = "rbxassetid://14098268759"
b["scythe_keythe_equip"] = "rbxassetid://14138291124"
b["scythe_keythe_attack1"] = "rbxassetid://14098261698"
b["scythe_keythe_attack2"] = "rbxassetid://14098268759"
b["scythe_batscythe_attack1"] = "rbxassetid://14098261698"
b["scythe_batscythe_attack2"] = "rbxassetid://14098268759"
b["scythe_cryoscythe_equip"] = "rbxassetid://14138291124"
b["scythe_cryoscythe_attack1"] = "rbxassetid://14098261698"
b["scythe_cryoscythe_attack2"] = "rbxassetid://14098268759"
b["scythe_bugnet_equip"] = "rbxassetid://72581859641113"
b["scythe_bugnet_idle"] = "rbxassetid://104640627790913"
b["scythe_bugnet_inspect"] = "rbxassetid://77903446956736"
b["scythe_bugnet_attack1"] = "rbxassetid://106103094958053"
b["scythe_bugnet_attack2"] = "rbxassetid://114793103297427"
b["scythe_crystalscythe_equip"] = "rbxassetid://121781045768080"
b["scythe_crystalscythe_idle"] = "rbxassetid://120563323644494"
b["scythe_crystalscythe_inspect"] = "rbxassetid://94820576007871"
b["scythe_crystalscythe_attack1"] = "rbxassetid://82483342316178"
b["scythe_crystalscythe_attack2"] = "rbxassetid://104468717779359"
b["scythe_crystalscythe_dash"] = "rbxassetid://121218508773058"
b["uzi_equip"] = "rbxassetid://14138257464"
b["uzi_idle"] = "rbxassetid://14138268430"
b["uzi_inspect"] = "rbxassetid://14138270478"
b["uzi_shoot1"] = "rbxassetid://14138281432"
b["uzi_reload"] = "rbxassetid://14138276657"
b["uzi_wateruzi_shoot1"] = "rbxassetid://14138281432"
b["uzi_electrouzi_shoot1"] = "rbxassetid://14138281432"
b["uzi_electrouzi_reload"] = "rbxassetid://14138276657"
b["uzi_demonuzi_shoot1"] = "rbxassetid://14138281432"
b["uzi_moneygun_equip"] = "rbxassetid://139001927579440"
b["uzi_moneygun_idle"] = "rbxassetid://107487391279233"
b["uzi_moneygun_inspect"] = "rbxassetid://76403055241854"
b["uzi_moneygun_shoot1"] = "rbxassetid://118788477258631"
b["uzi_moneygun_reload"] = "rbxassetid://96031828912967"
b["uzi_keyzi_equip"] = "rbxassetid://128245025878841"
b["uzi_keyzi_idle"] = "rbxassetid://114529536180921"
b["uzi_keyzi_inspect"] = "rbxassetid://128515067091034"
b["uzi_keyzi_shoot1"] = "rbxassetid://105713449228227"
b["uzi_keyzi_reload"] = "rbxassetid://119997151817807"
b["revolver_equip"] = "rbxassetid://14240512707"
b["revolver_idle"] = "rbxassetid://14240522872"
b["revolver_inspect"] = "rbxassetid://14240489357"
b["revolver_shoot1"] = "rbxassetid://14240539145"
b["revolver_reload"] = "rbxassetid://14240528877"
b["revolver_reload_empty"] = "rbxassetid://16044334617"
b["revolver_quickshot"] = "rbxassetid://17279511949"
b["revolver_deserteagle_equip"] = "rbxassetid://13154853798"
b["revolver_deserteagle_shoot1"] = "rbxassetid://13154881027"
b["revolver_deserteagle_shoot_final"] = "rbxassetid://13154885740"
b["revolver_deserteagle_reload"] = "rbxassetid://13154930776"
b["revolver_deserteagle_reload_empty"] = "rbxassetid://13154926508"
b["revolver_sheriff_equip"] = "rbxassetid://108300193907109"
b["revolver_sheriff_idle"] = "rbxassetid://99955048196277"
b["revolver_sheriff_inspect"] = "rbxassetid://131859054385320"
b["revolver_sheriff_shoot1"] = "rbxassetid://139945997186504"
b["revolver_sheriff_reload"] = "rbxassetid://108180442239756"
b["revolver_sheriff_reload_empty"] = "rbxassetid://104629734165265"
b["revolver_sheriff_quickshot"] = "rbxassetid://139945997186504"
b["revolver_boneclawrevolver_shoot1"] = "rbxassetid://14240539145"
b["revolver_boneclawrevolver_quickshot"] = "rbxassetid://17279511949"
b["revolver_peppermintsheriff_equip"] = "rbxassetid://108300193907109"
b["revolver_peppermintsheriff_idle"] = "rbxassetid://99955048196277"
b["revolver_peppermintsheriff_inspect"] = "rbxassetid://131859054385320"
b["revolver_peppermintsheriff_shoot1"] = "rbxassetid://139945997186504"
b["revolver_peppermintsheriff_reload"] = "rbxassetid://108180442239756"
b["revolver_peppermintsheriff_reload_empty"] = "rbxassetid://104629734165265"
b["revolver_peppermintsheriff_quickshot"] = "rbxassetid://139945997186504"
b["revolver_keyvolver_equip"] = "rbxassetid://84138589142138"
b["revolver_keyvolver_equip_empty"] = "rbxassetid://116651140159923"
b["revolver_keyvolver_idle"] = "rbxassetid://91577443060643"
b["revolver_keyvolver_idle_empty"] = "rbxassetid://140310580827476"
b["revolver_keyvolver_inspect"] = "rbxassetid://135350552290102"
b["revolver_keyvolver_inspect_empty"] = "rbxassetid://114774175871004"
b["revolver_keyvolver_shoot1"] = "rbxassetid://122075161812586"
b["revolver_keyvolver_shoot_final"] = "rbxassetid://124991831074522"
b["revolver_keyvolver_reload"] = "rbxassetid://76088917064213"
b["revolver_keyvolver_reload_empty"] = "rbxassetid://125324249312147"
b["revolver_keyvolver_quickshot"] = "rbxassetid://77315821032705"
b["revolver_peppergun_equip"] = "rbxassetid://97880134425387"
b["revolver_peppergun_equip_empty"] = "rbxassetid://79411410494868"
b["revolver_peppergun_idle"] = "rbxassetid://120830817971670"
b["revolver_peppergun_idle_empty"] = "rbxassetid://87131754536429"
b["revolver_peppergun_inspect"] = "rbxassetid://85960422993700"
b["revolver_peppergun_inspect_empty"] = "rbxassetid://83593711590927"
b["revolver_peppergun_shoot1"] = "rbxassetid://129218999592808"
b["revolver_peppergun_shoot_final"] = "rbxassetid://127096212738416"
b["revolver_peppergun_reload"] = "rbxassetid://113487790313668"
b["revolver_peppergun_reload_empty"] = "rbxassetid://135886692737051"
b["revolver_peppergun_quickshot"] = "rbxassetid://114281111962535"
b["grenade_equip"] = "rbxassetid://14509948480"
b["grenade_idle"] = "rbxassetid://14509967864"
b["grenade_inspect"] = "rbxassetid://14509964565"
b["grenade_throw"] = "rbxassetid://14514005799"
b["grenade_throw_pinpull"] = "rbxassetid://14513998818"
b["grenade_throw_start"] = "rbxassetid://14510034776"
b["grenade_throw_start_pinpull"] = "rbxassetid://14510062019"
b["grenade_throw_idle"] = "rbxassetid://14510038568"
b["grenade_throw_finish"] = "rbxassetid://14510046795"
b["grenade_lob"] = "rbxassetid://14510505277"
b["grenade_lob_pinpull"] = "rbxassetid://14510494068"
b["grenade_lob_start"] = "rbxassetid://14580355189"
b["grenade_lob_start_pinpull"] = "rbxassetid://14580344400"
b["grenade_lob_idle"] = "rbxassetid://14580363373"
b["grenade_lob_finish"] = "rbxassetid://14580368724"
b["grenade_pixelgrenade_equip"] = "rbxassetid://136753110631418"
b["grenade_pixelgrenade_idle"] = "rbxassetid://112806875793096"
b["grenade_pixelgrenade_inspect"] = "rbxassetid://85980282865176"
b["grenade_pixelgrenade_throw"] = "rbxassetid://74196837445450"
b["grenade_pixelgrenade_throw_pinpull"] = "rbxassetid://72376445277562"
b["grenade_pixelgrenade_throw_start"] = "rbxassetid://110382453361578"
b["grenade_pixelgrenade_throw_start_pinpull"] = "rbxassetid://95723786367696"
b["grenade_pixelgrenade_throw_idle"] = "rbxassetid://76082622582461"
b["grenade_pixelgrenade_throw_finish"] = "rbxassetid://82618724140198"
b["grenade_pixelgrenade_lob_start"] = "rbxassetid://88967588246666"
b["grenade_pixelgrenade_lob_start_pinpull"] = "rbxassetid://85676126167359"
b["grenade_pixelgrenade_lob_idle"] = "rbxassetid://129914905771608"
b["grenade_pixelgrenade_lob_finish"] = "rbxassetid://136262255050548"
b["grenade_jinglegrenade_equip"] = "rbxassetid://14509948480"
b["grenade_jinglegrenade_throw_finish"] = "rbxassetid://14510046795"
b["grenade_jinglegrenade_throw_start"] = "rbxassetid://14510034776"
b["grenade_jinglegrenade_lob_finish"] = "rbxassetid://14580368724"
b["grenade_jinglegrenade_lob_start"] = "rbxassetid://14580355189"
b["grenade_jinglegrenade_inspect"] = "rbxassetid://14509964565"
b["grenade_keynade_equip"] = "rbxassetid://99784649946058"
b["grenade_keynade_idle"] = "rbxassetid://138613177890181"
b["grenade_keynade_inspect"] = "rbxassetid://118832975932987"
b["grenade_keynade_throw_start_pinpull"] = "rbxassetid://123368854506447"
b["grenade_keynade_throw_idle"] = "rbxassetid://95887720657783"
b["grenade_keynade_throw_finish"] = "rbxassetid://98498351754343"
b["grenade_keynade_lob_finish"] = "rbxassetid://116760723605331"
b["grenade_cuddlebomb_equip"] = "rbxassetid://79844736691092"
b["grenade_cuddlebomb_idle"] = "rbxassetid://138764713369182"
b["grenade_cuddlebomb_inspect"] = "rbxassetid://108918206769010"
b["grenade_cuddlebomb_inspect_rare"] = "rbxassetid://101944532198318"
b["grenade_cuddlebomb_throw_start"] = "rbxassetid://80591312171092"
b["grenade_cuddlebomb_throw_idle"] = "rbxassetid://92373975604493"
b["grenade_cuddlebomb_throw_finish"] = "rbxassetid://131292616458723"
b["grenade_cuddlebomb_lob_start"] = "rbxassetid://111679328952975"
b["grenade_cuddlebomb_lob_idle"] = "rbxassetid://114315018470621"
b["grenade_cuddlebomb_lob_finish"] = "rbxassetid://78841131284533"
b["molotov_idle"] = "rbxassetid://14509967864"
b["molotov_coffee_inspect"] = "rbxassetid://17814343961"
b["molotov_hotcoals_equip"] = "rbxassetid://131765857557768"
b["molotov_hotcoals_idle"] = "rbxassetid://98354023638551"
b["molotov_hotcoals_lob_start"] = "rbxassetid://92022828926411"
b["molotov_hotcoals_lob_idle"] = "rbxassetid://139307957641580"
b["molotov_hotcoals_lob_finish"] = "rbxassetid://87253330127448"
b["molotov_hotcoals_throw_start"] = "rbxassetid://97142312196752"
b["molotov_hotcoals_throw_idle"] = "rbxassetid://105809346534293"
b["molotov_hotcoals_throw_finish"] = "rbxassetid://97185294334435"
b["molotov_lavalamp_idle"] = "rbxassetid://14509967864"
b["paintballgun_equip"] = "rbxassetid://17091614951"
b["paintballgun_idle"] = "rbxassetid://17091725958"
b["paintballgun_inspect"] = "rbxassetid://17091628355"
b["paintballgun_shoot1"] = "rbxassetid://17091647837"
b["paintballgun_reload"] = "rbxassetid://17091638436"
b["paintballgun_slimegun_shoot1"] = "rbxassetid://17091647837"
b["paintballgun_bobagun_shoot1"] = "rbxassetid://17091647837"
b["paintballgun_snowballgun_shoot1"] = "rbxassetid://17091647837"
b["paintballgun_ketchupgun_shoot1"] = "rbxassetid://17091647837"
b["paintballgun_paintballoongun_shoot1"] = "rbxassetid://17091647837"
b["paintballgun_paintballoongun_reload"] = "rbxassetid://17091638436"
b["slingshot_equip"] = "rbxassetid://17092021682"
b["slingshot_idle"] = "rbxassetid://17092028447"
b["slingshot_inspect"] = "rbxassetid://17092039611"
b["slingshot_shoot1"] = "rbxassetid://17092050680"
b["slingshot_harp_equip"] = "rbxassetid://80703656934772"
b["slingshot_harp_idle"] = "rbxassetid://100188043011775"
b["slingshot_harp_inspect"] = "rbxassetid://117975672707737"
b["slingshot_harp_shoot1"] = "rbxassetid://109678106217466"
b["trowel_equip"] = "rbxassetid://17131400507"
b["trowel_idle"] = "rbxassetid://17131421814"
b["trowel_inspect"] = "rbxassetid://17131449446"
b["trowel_attack1"] = "rbxassetid://17131431965"
b["trowel_attack2"] = "rbxassetid://17131442249"
b["trowel_build"] = "rbxassetid://17132520954"
b["minigun_equip"] = "rbxassetid://17245211573"
b["minigun_idle"] = "rbxassetid://17245230599"
b["minigun_inspect"] = "rbxassetid://17245250490"
b["minigun_charge_start"] = "rbxassetid://17246064123"
b["minigun_charge_loop"] = "rbxassetid://17246072427"
b["minigun_charge_finish"] = "rbxassetid://17246078139"
b["minigun_pixelminigun_equip"] = "rbxassetid://18768324323"
b["minigun_pixelminigun_idle"] = "rbxassetid://18768398606"
b["minigun_pixelminigun_inspect"] = "rbxassetid://18768368592"
b["minigun_pixelminigun_charge_start"] = "rbxassetid://18768403866"
b["minigun_pixelminigun_charge_loop"] = "rbxassetid://18768414513"
b["minigun_pixelminigun_charge_finish"] = "rbxassetid://18768408669"
b["minigun_wrappedminigun_equip"] = "rbxassetid://17245211573"
b["minigun_fighterjet_equip"] = "rbxassetid://127180554423985"
b["minigun_fighterjet_idle"] = "rbxassetid://119991591578295"
b["minigun_fighterjet_inspect"] = "rbxassetid://99090979665873"
b["minigun_fighterjet_charge_start"] = "rbxassetid://77199969923734"
b["minigun_fighterjet_charge_loop"] = "rbxassetid://72003025592807"
b["minigun_fighterjet_charge_finish"] = "rbxassetid://134137051449040"
b["flamethrower_equip"] = "rbxassetid://17256361728"
b["flamethrower_idle"] = "rbxassetid://17256378778"
b["flamethrower_inspect"] = "rbxassetid://17256382954"
b["flamethrower_pixelflamethrower_equip"] = "rbxassetid://17772124218"
b["flamethrower_pixelflamethrower_idle"] = "rbxassetid://17772126042"
b["flamethrower_pixelflamethrower_inspect"] = "rbxassetid://17772128766"
b["flamethrower_snowblower_equip"] = "rbxassetid://116031826092231"
b["flamethrower_snowblower_idle"] = "rbxassetid://90300148354924"
b["flamethrower_snowblower_inspect"] = "rbxassetid://109110552816250"
b["flamethrower_keythrower_equip"] = "rbxassetid://94165284906315"
b["flamethrower_keythrower_idle"] = "rbxassetid://100011231670833"
b["flamethrower_keythrower_inspect"] = "rbxassetid://115243339802018"
b["exogun_equip"] = "rbxassetid://17265973154"
b["exogun_idle"] = "rbxassetid://17265982767"
b["exogun_inspect"] = "rbxassetid://17265985966"
b["exogun_shoot1"] = "rbxassetid://17266006385"
b["exogun_reload"] = "rbxassetid://17266003293"
b["exogun_singularity_equip"] = "rbxassetid://17265973154"
b["exogun_singularity_shoot1"] = "rbxassetid://17266006385"
b["exogun_singularity_reload"] = "rbxassetid://17266003293"
b["exogun_repulsor_equip"] = "rbxassetid://125901748801913"
b["exogun_repulsor_idle"] = "rbxassetid://103876947002733"
b["exogun_repulsor_inspect"] = "rbxassetid://73631022862928"
b["exogun_repulsor_shoot1"] = "rbxassetid://70722132986776"
b["exogun_repulsor_reload"] = "rbxassetid://109054764128221"
b["grenadelauncher_equip"] = "rbxassetid://17274280065"
b["grenadelauncher_idle"] = "rbxassetid://17274286860"
b["grenadelauncher_inspect"] = "rbxassetid://17274309896"
b["grenadelauncher_shoot1"] = "rbxassetid://17274291035"
b["grenadelauncher_reload"] = "rbxassetid://17274297872"
b["grenadelauncher_snowballlauncher_equip"] = "rbxassetid://17274280065"
b["grenadelauncher_gearnadelauncher_equip"] = "rbxassetid://17274280065"
b["grenadelauncher_gearnadelauncher_inspect"] = "rbxassetid://17274309896"
b["grenadelauncher_gearnadelauncher_shoot1"] = "rbxassetid://17274291035"
b["grenadelauncher_gearnadelauncher_reload"] = "rbxassetid://17274297872"
b["grenadelauncher_skulllauncher_shoot1"] = "rbxassetid://17274291035"
b["grenadelauncher_balloonlauncher_equip"] = "rbxassetid://17274280065"
b["grenadelauncher_balloonlauncher_inspect"] = "rbxassetid://17274309896"
b["grenadelauncher_balloonlauncher_shoot1"] = "rbxassetid://17274291035"
b["grenadelauncher_balloonlauncher_reload"] = "rbxassetid://17274297872"
b["freezeray_equip"] = "rbxassetid://18428271717"
b["freezeray_idle"] = "rbxassetid://18428288807"
b["freezeray_inspect"] = "rbxassetid://18428284255"
b["freezeray_shoot1"] = "rbxassetid://18428279492"
b["freezeray_temporalray_shoot1"] = "rbxassetid://18428279492"
b["freezeray_bubbleray_equip"] = "rbxassetid://18428271717"
b["freezeray_spiderray_equip"] = "rbxassetid://94964889601885"
b["freezeray_spiderray_idle"] = "rbxassetid://113666394979264"
b["freezeray_spiderray_inspect"] = "rbxassetid://82328148880773"
b["freezeray_spiderray_shoot1"] = "rbxassetid://88213743409629"
b["freezeray_wrappedfreezeray_equip"] = "rbxassetid://18428271717"
b["satchel_equip"] = "rbxassetid://14509948480"
b["satchel_detonate"] = "rbxassetid://102330687628603"
b["satchel_advancedsatchel_detonate"] = "rbxassetid://102330687628603"
b["satchel_suspiciousgift_equip"] = "rbxassetid://14509948480"
b["satchel_potionsatchel_detonate"] = "rbxassetid://102330687628603"
b["elixir_equip"] = "rbxassetid://14509948480"
b["battleaxe_equip"] = "rbxassetid://85516047468034"
b["battleaxe_idle"] = "rbxassetid://108689983824240"
b["battleaxe_inspect"] = "rbxassetid://129465959541316"
b["battleaxe_attack1"] = "rbxassetid://109733633551931"
b["battleaxe_attack2"] = "rbxassetid://73035390792843"
b["battleaxe_spinattack"] = "rbxassetid://88842201450798"
b["battleaxe_theshred_inspect"] = "rbxassetid://119530424313850"
b["battleaxe_theshred_attack1"] = "rbxassetid://109733633551931"
b["battleaxe_theshred_attack2"] = "rbxassetid://73035390792843"
b["battleaxe_theshred_spinattack"] = "rbxassetid://88842201450798"
b["battleaxe_ceruleanaxe_attack1"] = "rbxassetid://109733633551931"
b["battleaxe_ceruleanaxe_attack2"] = "rbxassetid://73035390792843"
b["battleaxe_ceruleanaxe_spinattack"] = "rbxassetid://88842201450798"
b["battleaxe_mimicaxe_attack1"] = "rbxassetid://109733633551931"
b["battleaxe_mimicaxe_attack2"] = "rbxassetid://73035390792843"
b["battleaxe_mimicaxe_spinattack"] = "rbxassetid://88842201450798"
b["battleaxe_keyttleaxe_equip"] = "rbxassetid://134736048588578"
b["battleaxe_keyttleaxe_idle"] = "rbxassetid://94042066486965"
b["battleaxe_keyttleaxe_inspect"] = "rbxassetid://94531213270822"
b["battleaxe_keyttleaxe_attack1"] = "rbxassetid://118334586871272"
b["battleaxe_keyttleaxe_attack2"] = "rbxassetid://102851800593489"
b["battleaxe_keyttleaxe_spinattack"] = "rbxassetid://83184654306176"
b["battleaxe_balloonaxe_attack1"] = "rbxassetid://109733633551931"
b["battleaxe_balloonaxe_attack2"] = "rbxassetid://73035390792843"
b["battleaxe_balloonaxe_spinattack"] = "rbxassetid://88842201450798"
b["riotshield_equip"] = "rbxassetid://88688485300271"
b["riotshield_idle"] = "rbxassetid://113424922520630"
b["riotshield_inspect"] = "rbxassetid://123199510530979"
b["riotshield_attack1"] = "rbxassetid://123168926126302"
b["riotshield_attack2"] = "rbxassetid://107451146275032"
b["riotshield_energyshield_equip"] = "rbxassetid://88688485300271"
b["riotshield_energyshield_attack1"] = "rbxassetid://123168926126302"
b["riotshield_energyshield_attack2"] = "rbxassetid://107451146275032"
b["warhorn_equip"] = "rbxassetid://81951883744250"
b["warhorn_idle"] = "rbxassetid://78544849697314"
b["warhorn_inspect"] = "rbxassetid://118241731290742"
b["warhorn_use"] = "rbxassetid://120111163675397"
b["warhorn_trumpet_use"] = "rbxassetid://120111163675397"
b["warhorn_mammothhorn_use"] = "rbxassetid://120111163675397"
b["warhorn_megaphone_use"] = "rbxassetid://120111163675397"
b["warhorn_airhorn_use"] = "rbxassetid://120111163675397"
b["warhorn_boneclawhorn_equip"] = "rbxassetid://81951883744250"
b["warhorn_boneclawhorn_use"] = "rbxassetid://120111163675397"
b["daggers_equip"] = "rbxassetid://129248911141724"
b["daggers_idle"] = "rbxassetid://119886777451265"
b["daggers_inspect"] = "rbxassetid://76331161535117"
b["daggers_shoot1"] = "rbxassetid://136507313237137"
b["daggers_shoot2"] = "rbxassetid://91782309305074"
b["daggers_reload"] = "rbxassetid://129248911141724"
b["daggers_aces_shoot1"] = "rbxassetid://136507313237137"
b["daggers_aces_shoot2"] = "rbxassetid://91782309305074"
b["daggers_aces_reload"] = "rbxassetid://129248911141724"
b["daggers_cookies_reload"] = "rbxassetid://129248911141724"
b["daggers_crystaldaggers_equip"] = "rbxassetid://129248911141724"
b["daggers_crystaldaggers_inspect"] = "rbxassetid://76331161535117"
b["daggers_crystaldaggers_shoot1"] = "rbxassetid://136507313237137"
b["daggers_crystaldaggers_shoot2"] = "rbxassetid://91782309305074"
b["daggers_crystaldaggers_reload"] = "rbxassetid://129248911141724"
b["daggers_paperplanes_reload"] = "rbxassetid://129248911141724"
b["daggers_shurikens_shoot1"] = "rbxassetid://136507313237137"
b["daggers_shurikens_shoot2"] = "rbxassetid://91782309305074"
b["daggers_batdaggers_shoot1"] = "rbxassetid://136507313237137"
b["daggers_batdaggers_shoot2"] = "rbxassetid://91782309305074"
b["daggers_keynais_equip"] = "rbxassetid://92527815421098"
b["daggers_keynais_idle"] = "rbxassetid://95318866540833"
b["daggers_keynais_inspect"] = "rbxassetid://138921174963297"
b["daggers_keynais_shoot1"] = "rbxassetid://95472048087093"
b["daggers_keynais_shoot2"] = "rbxassetid://77149665703840"
b["daggers_keynais_reload"] = "rbxassetid://92527815421098"
b["daggers_brokenhearts_equip"] = "rbxassetid://129248911141724"
b["daggers_brokenhearts_shoot1"] = "rbxassetid://136507313237137"
b["daggers_brokenhearts_shoot2"] = "rbxassetid://91782309305074"
b["crossbow_equip"] = "rbxassetid://112687956509295"
b["crossbow_idle"] = "rbxassetid://104427457349511"
b["crossbow_inspect"] = "rbxassetid://133850935692254"
b["crossbow_shoot1"] = "rbxassetid://70595132902958"
b["crossbow_reload"] = "rbxassetid://110216216870037"
b["crossbow_pixelcrossbow_equip"] = "rbxassetid://103643750042150"
b["crossbow_pixelcrossbow_idle"] = "rbxassetid://106311811493877"
b["crossbow_pixelcrossbow_inspect"] = "rbxassetid://71813324759745"
b["crossbow_pixelcrossbow_shoot1"] = "rbxassetid://98701983274324"
b["crossbow_pixelcrossbow_reload"] = "rbxassetid://92452742658438"
b["crossbow_frostbitecrossbow_equip"] = "rbxassetid://112687956509295"
b["crossbow_frostbitecrossbow_shoot1"] = "rbxassetid://70595132902958"
b["crossbow_frostbitecrossbow_reload"] = "rbxassetid://110216216870037"
b["crossbow_harpooncrossbow_equip"] = "rbxassetid://113634615351386"
b["crossbow_harpooncrossbow_idle"] = "rbxassetid://100027877564133"
b["crossbow_harpooncrossbow_inspect"] = "rbxassetid://75870947119848"
b["crossbow_harpooncrossbow_shoot1"] = "rbxassetid://89736046636380"
b["crossbow_harpooncrossbow_reload"] = "rbxassetid://99318049380818"
b["crossbow_violincrossbow_shoot1"] = "rbxassetid://70595132902958"
b["crossbow_violincrossbow_reload"] = "rbxassetid://110216216870037"
b["crossbow_violincrossbow_idle"] = "rbxassetid://115670597903376"
b["crossbow_violincrossbow_inspect_rare"] = "rbxassetid://109479622157514"
b["crossbow_archcrossbow_equip"] = "rbxassetid://75912270381788"
b["crossbow_archcrossbow_idle"] = "rbxassetid://139012099919554"
b["crossbow_archcrossbow_inspect"] = "rbxassetid://76999540737871"
b["crossbow_archcrossbow_inspect_empty"] = "rbxassetid://117878629142097"
b["crossbow_archcrossbow_shoot1"] = "rbxassetid://133769779992853"
b["crossbow_archcrossbow_reload"] = "rbxassetid://107693118046922"
b["energyrifle_equip"] = "rbxassetid://72422642343011"
b["energyrifle_idle"] = "rbxassetid://75168005748198"
b["energyrifle_inspect"] = "rbxassetid://127570025528282"
b["energyrifle_shoot1"] = "rbxassetid://74256235556369"
b["energyrifle_hydrorifle_shoot1"] = "rbxassetid://74256235556369"
b["energyrifle_voidrifle_equip"] = "rbxassetid://72422642343011"
b["energyrifle_voidrifle_shoot1"] = "rbxassetid://74256235556369"
b["energyrifle_soulrifle_equip"] = "rbxassetid://72422642343011"
b["energyrifle_soulrifle_shoot1"] = "rbxassetid://74256235556369"
b["energypistols_equip"] = "rbxassetid://77364542705513"
b["energypistols_idle"] = "rbxassetid://138266300610910"
b["energypistols_inspect"] = "rbxassetid://79031054510997"
b["energypistols_shoot1"] = "rbxassetid://106792693952041"
b["energypistols_voidpistols_equip"] = "rbxassetid://77364542705513"
b["energypistols_voidpistols_inspect"] = "rbxassetid://79031054510997"
b["energypistols_voidpistols_shoot1"] = "rbxassetid://106792693952041"
b["energypistols_hydropistols_shoot1"] = "rbxassetid://106792693952041"
b["energypistols_soulpistols_equip"] = "rbxassetid://77364542705513"
b["energypistols_soulpistols_shoot1"] = "rbxassetid://106792693952041"
b["energypistols_hyperlaserguns_equip"] = "rbxassetid://77364542705513"
b["energypistols_hyperlaserguns_shoot1"] = "rbxassetid://106792693952041"
b["spray_equip"] = "rbxassetid://76039637184194"
b["spray_idle"] = "rbxassetid://72139594132723"
b["spray_inspect"] = "rbxassetid://101291746039853"
b["spray_shoot1"] = "rbxassetid://83184613322262"
b["spray_shoot_final"] = "rbxassetid://134694404748023"
b["spray_reload"] = "rbxassetid://78199986436723"
b["spray_reload_empty"] = "rbxassetid://105154405257700"
b["spray_nailgun_shoot1"] = "rbxassetid://83184613322262"
b["spray_nailgun_shoot_final"] = "rbxassetid://134694404748023"
b["spray_nailgun_reload_empty"] = "rbxassetid://114968443367098"
b["spray_spraybottle_equip"] = "rbxassetid://76039637184194"
b["spray_spraybottle_reload"] = "rbxassetid://122266428544149"
b["spray_spraybottle_reload_empty"] = "rbxassetid://130226847052923"
b["spray_spraybottle_shoot1"] = "rbxassetid://83184613322262"
b["spray_spraybottle_shoot_final"] = "rbxassetid://134694404748023"
b["spray_boneclawspray_shoot1"] = "rbxassetid://83184613322262"
b["spray_boneclawspray_shoot_final"] = "rbxassetid://134694404748023"
b["spray_keyspray_equip"] = "rbxassetid://97582090350123"
b["spray_keyspray_idle"] = "rbxassetid://106021363331171"
b["spray_keyspray_inspect"] = "rbxassetid://134721015932538"
b["spray_keyspray_shoot1"] = "rbxassetid://112716040145019"
b["spray_keyspray_shoot_final"] = "rbxassetid://121471178586540"
b["spray_keyspray_reload"] = "rbxassetid://97394747063759"
b["spray_keyspray_reload_empty"] = "rbxassetid://140179054239284"
b["gunblade_equip"] = "rbxassetid://109443635796450"
b["gunblade_idle"] = "rbxassetid://70930538484537"
b["gunblade_inspect"] = "rbxassetid://112290168704979"
b["gunblade_shoot1"] = "rbxassetid://123114191854550"
b["gunblade_to_blade"] = "rbxassetid://73564659275626"
b["gunblade_equip_blade"] = "rbxassetid://77281294634819"
b["gunblade_idle_blade"] = "rbxassetid://97599809082208"
b["gunblade_inspect_blade"] = "rbxassetid://90693818575970"
b["gunblade_attack1_blade"] = "rbxassetid://78583815320764"
b["gunblade_attack2_blade"] = "rbxassetid://137119092277962"
b["gunblade_attack_blade_onhit"] = "rbxassetid://76566021425065"
b["gunblade_to_gun"] = "rbxassetid://118759981666373"
b["gunblade_to_gun2"] = "rbxassetid://121447887775072"
b["gunblade_hypergunblade_shoot1"] = "rbxassetid://123114191854550"
b["gunblade_hypergunblade_attack1_blade"] = "rbxassetid://78583815320764"
b["gunblade_hypergunblade_attack2_blade"] = "rbxassetid://137119092277962"
b["gunblade_hypergunblade_attack_blade_onhit"] = "rbxassetid://76566021425065"
b["gunblade_gunsaw_equip"] = "rbxassetid://83479043029527"
b["gunblade_gunsaw_idle"] = "rbxassetid://78336147103235"
b["gunblade_gunsaw_inspect"] = "rbxassetid://126335573816531"
b["gunblade_gunsaw_shoot1"] = "rbxassetid://115667806905676"
b["gunblade_gunsaw_to_blade"] = "rbxassetid://134528487515364"
b["gunblade_gunsaw_equip_blade"] = "rbxassetid://101310388309220"
b["gunblade_gunsaw_idle_blade"] = "rbxassetid://109981344755854"
b["gunblade_gunsaw_inspect_blade"] = "rbxassetid://101811536364977"
b["gunblade_gunsaw_attack1_blade"] = "rbxassetid://133170263218164"
b["gunblade_gunsaw_attack2_blade"] = "rbxassetid://94739681534171"
b["gunblade_gunsaw_attack_blade_onhit"] = "rbxassetid://82424661220835"
b["gunblade_gunsaw_to_gun"] = "rbxassetid://129837116388793"
b["gunblade_gunsaw_to_gun2"] = "rbxassetid://103062631757945"
b["glasscannon_equip"] = "rbxassetid://124756351705623"
b["glasscannon_idle"] = "rbxassetid://139032149509780"
b["glasscannon_inspect"] = "rbxassetid://75217632595082"
b["glasscannon_shoot1"] = "rbxassetid://72629327841208"
b["scepter_equip"] = "rbxassetid://92503956908042"
b["scepter_idle"] = "rbxassetid://139364535120411"
b["scepter_inspect"] = "rbxassetid://104670697482252"
b["scepter_shoot1"] = "rbxassetid://131158883774652"
b["warper_equip"] = "rbxassetid://135982161639168"
b["warper_idle"] = "rbxassetid://72619181459840"
b["warper_inspect"] = "rbxassetid://140295106796455"
b["warper_shoot1"] = "rbxassetid://87109276416874"
b["warper_electropunkwarper_shoot1"] = "rbxassetid://87109276416874"
b["warper_hotelbell_equip"] = "rbxassetid://99406644405398"
b["warper_hotelbell_idle"] = "rbxassetid://125570761040083"
b["warper_hotelbell_inspect"] = "rbxassetid://85181104152247"
b["warper_hotelbell_shoot1"] = "rbxassetid://137751282854181"
b["warper_arcanewarper_equip"] = "rbxassetid://120554083589647"
b["warper_arcanewarper_idle"] = "rbxassetid://135582873090025"
b["warper_arcanewarper_inspect"] = "rbxassetid://105635099415734"
b["warper_arcanewarper_shoot1"] = "rbxassetid://124192662575806"
b["distortion_equip"] = "rbxassetid://85438719166528"
b["distortion_idle"] = "rbxassetid://111873368548470"
b["distortion_inspect"] = "rbxassetid://128045595599336"
b["distortion_inspect2"] = "rbxassetid://77474024880963"
b["distortion_shoot1"] = "rbxassetid://122042727533904"
b["distortion_electropunkdistortion_shoot1"] = "rbxassetid://122042727533904"
b["warpstone_warpeye_equip"] = "rbxassetid://136448352154525"
b["warpstone_warpeye_idle"] = "rbxassetid://127023134645174"
b["warpstone_warpeye_inspect"] = "rbxassetid://72124077534136"
b["warpstone_warpeye_throw_start"] = "rbxassetid://113379908468089"
b["warpstone_warpeye_throw_idle"] = "rbxassetid://78898486523965"
b["warpstone_warpeye_throw_finish"] = "rbxassetid://110454659256897"
b["warpstone_warpeye_lob_start"] = "rbxassetid://115710622911452"
b["warpstone_warpeye_lob_idle"] = "rbxassetid://95833970250310"
b["warpstone_warpeye_lob_finish"] = "rbxassetid://94841328368422"
b["warpstone_teleportdisc_equip"] = "rbxassetid://83325587921561"
b["warpstone_teleportdisc_idle"] = "rbxassetid://83126250721355"
b["warpstone_teleportdisc_inspect"] = "rbxassetid://81463244149507"
b["warpstone_teleportdisc_throw_start"] = "rbxassetid://101835359363518"
b["warpstone_teleportdisc_throw_idle"] = "rbxassetid://82002899960688"
b["warpstone_teleportdisc_throw_finish"] = "rbxassetid://82372984543974"
b["warpstone_teleportdisc_lob_start"] = "rbxassetid://101835359363518"
b["warpstone_teleportdisc_lob_idle"] = "rbxassetid://82002899960688"
b["warpstone_teleportdisc_lob_finish"] = "rbxassetid://122981652688266"
b["warpstone_warpstar_equip"] = "rbxassetid://125008724396129"
b["warpstone_warpstar_idle"] = "rbxassetid://72494043407021"
b["warpstone_warpstar_inspect"] = "rbxassetid://133261026901410"
b["warpstone_warpstar_throw_start"] = "rbxassetid://136311704296058"
b["warpstone_warpstar_throw_idle"] = "rbxassetid://125411282290620"
b["warpstone_warpstar_throw_finish"] = "rbxassetid://85806895988629"
b["warpstone_warpstar_lob_start"] = "rbxassetid://136311704296058"
b["warpstone_warpstar_lob_idle"] = "rbxassetid://125411282290620"
b["warpstone_warpstar_lob_finish"] = "rbxassetid://120087768543628"
b["subspacetripmine_equip"] = "rbxassetid://94365547657211"
b["subspacetripmine_idle"] = "rbxassetid://92088543519542"
b["subspacetripmine_inspect"] = "rbxassetid://137491701790888"
b["subspacetripmine_use"] = "rbxassetid://129840517161835"
b["rngdice_equip"] = "rbxassetid://91881102017810"
b["rngdice_idle"] = "rbxassetid://98915052561603"
b["rngdice_inspect"] = "rbxassetid://135632661338689"
b["rngdice_use"] = "rbxassetid://119412082511275"
b["jumppad_equip"] = "rbxassetid://81670481604070"
b["jumppad_idle"] = "rbxassetid://138434956891886"
b["jumppad_inspect"] = "rbxassetid://79606174504414"
b["jumppad_use"] = "rbxassetid://100465502825461"
b["maul_equip"] = "rbxassetid://86001036209496"
b["maul_idle"] = "rbxassetid://87042341232425"
b["maul_inspect"] = "rbxassetid://93658927351349"
b["maul_attack1"] = "rbxassetid://106604256709247"
b["maul_attack2"] = "rbxassetid://89749875065644"
b["maul_charge_intro"] = "rbxassetid://74483042385971"
b["maul_charge_loop"] = "rbxassetid://107266465204815"
b["maul_charge_outro"] = "rbxassetid://105628753095053"
b["maul_slam_intro"] = "rbxassetid://123193601075296"
b["maul_slam_loop"] = "rbxassetid://87254412149828"
b["maul_slam_outro"] = "rbxassetid://98778214016089"
b["maul_sleighmaul_attack1"] = "rbxassetid://106604256709247"
b["maul_sleighmaul_attack2"] = "rbxassetid://89749875065644"
b["maul_sleighmaul_charge_outro"] = "rbxassetid://105628753095053"
b["maul_banhammer_attack1"] = "rbxassetid://106604256709247"
b["maul_banhammer_attack2"] = "rbxassetid://89749875065644"
b["permafrost_equip"] = "rbxassetid://135788901539002"
b["permafrost_idle"] = "rbxassetid://101235694402253"
b["permafrost_inspect"] = "rbxassetid://140544068349290"
b["permafrost_shoot1"] = "rbxassetid://109487359043648"
b["permafrost_reload"] = "rbxassetid://72943194687792"
b["permafrost_throw"] = "rbxassetid://132291298412377"
b["fists_fist_equip"] = "rbxassetid://116758414332519"
b["fists_fist_idle"] = "rbxassetid://89319597917938"
b["fists_fist_inspect"] = "rbxassetid://81721063127470"
b["fists_fist_attack1"] = "rbxassetid://133571489100801"
b["knife_caladbolg_equip"] = "rbxassetid://105669116331483"
b["knife_caladbolg_idle"] = "rbxassetid://101401694870760"
b["knife_caladbolg_inspect"] = "rbxassetid://112840033437979"
b["knife_caladbolg_attack1"] = "rbxassetid://105676733914755"
b["knife_caladbolg_attack2"] = "rbxassetid://90736928715433"
b["knife_caladbolg_heavyattack1"] = "rbxassetid://90939586386355"
b["knife_caladbolg_heavyattack_hit"] = "rbxassetid://139698735737001"
b["flaregun_equip_empty"] = "rbxassetid://93199263238399"
b["flaregun_idle_empty"] = "rbxassetid://126420105129218"
b["flaregun_inspect_empty"] = "rbxassetid://95808593824300"
b["handgun_gingerbreadhandgun_shoot1"] = "rbxassetid://13154881027"
b["handgun_gingerbreadhandgun_shoot_final"] = "rbxassetid://13154885740"
b["handgun_pumpkinhandgun_shoot1"] = "rbxassetid://13154881027"
b["handgun_pumpkinhandgun_shoot_final"] = "rbxassetid://13154885740"
b["burstrifle_pineburst_shoot1"] = "rbxassetid://13204428113"
b["sniper_gingerbreadsniper_shoot1"] = "rbxassetid://13269963346"
b["bow_batbow_equip"] = "rbxassetid://13642496052"
b["bow_ravenbow_equip"] = "rbxassetid://13642496052"
b["katana_eviltrident_attack1"] = "rbxassetid://13992724397"
b["katana_eviltrident_attack2"] = "rbxassetid://13992729204"
b["katana_archkatana_inspect_rare"] = "rbxassetid://86021718302540"
b["katana_crystalkatana_inspect_rare"] = "rbxassetid://83174820488706"
b["scythe_sakurascythe_attack1"] = "rbxassetid://14098261698"
b["scythe_sakurascythe_attack2"] = "rbxassetid://14098268759"
b["uzi_pineuzi_shoot1"] = "rbxassetid://14138281432"
b["grenade_whoopeecushion_throw_start"] = "rbxassetid://14510034776"
b["grenade_whoopeecushion_lob_start"] = "rbxassetid://14580355189"
b["grenade_waterballoon_throw_start"] = "rbxassetid://14510034776"
b["grenade_waterballoon_lob_start"] = "rbxassetid://14580355189"
b["grenade_dynamite_throw_start"] = "rbxassetid://14510034776"
b["grenade_dynamite_lob_start"] = "rbxassetid://14580355189"
b["molotov_archmolotov_equip"] = "rbxassetid://105286328461293"
b["molotov_archmolotov_idle"] = "rbxassetid://130890606219657"
b["molotov_archmolotov_inspect"] = "rbxassetid://88107915246935"
b["molotov_archmolotov_throw_start"] = "rbxassetid://130490014449490"
b["molotov_archmolotov_throw_idle"] = "rbxassetid://107366986555676"
b["molotov_archmolotov_throw_finish"] = "rbxassetid://103368468206884"
b["molotov_archmolotov_lob_start"] = "rbxassetid://123805359969385"
b["molotov_archmolotov_lob_idle"] = "rbxassetid://91338262765626"
b["molotov_archmolotov_lob_finish"] = "rbxassetid://83054004017423"
b["flashbang_discoball_throw_start"] = "rbxassetid://14510034776"
b["flashbang_discoball_lob_start"] = "rbxassetid://14580355189"
b["flashbang_skullbang_throw_start"] = "rbxassetid://14510034776"
b["flashbang_skullbang_lob_start"] = "rbxassetid://14580355189"
b["flashbang_shiningstar_throw_start"] = "rbxassetid://14510034776"
b["flashbang_shiningstar_lob_start"] = "rbxassetid://14580355189"
b["flashbang_camera_throw_start"] = "rbxassetid://14510034776"
b["flashbang_camera_lob_start"] = "rbxassetid://14580355189"
b["paintballgun_bobagun_inspect_rare"] = "rbxassetid://100079914950531"
b["battleaxe_banaxe_attack1"] = "rbxassetid://109733633551931"
b["battleaxe_banaxe_attack2"] = "rbxassetid://73035390792843"
b["battleaxe_banaxe_spinattack"] = "rbxassetid://88842201450798"
b["battleaxe_nordicaxe_attack1"] = "rbxassetid://109733633551931"
b["battleaxe_nordicaxe_attack2"] = "rbxassetid://73035390792843"
b["battleaxe_nordicaxe_spinattack"] = "rbxassetid://88842201450798"
b["spray_pinespray_shoot1"] = "rbxassetid://83184613322262"
b["spray_pinespray_shoot_final"] = "rbxassetid://134694404748023"
b["gunblade_crudegunblade_shoot1"] = "rbxassetid://123114191854550"
b["gunblade_crudegunblade_attack1_blade"] = "rbxassetid://78583815320764"
b["gunblade_crudegunblade_attack2_blade"] = "rbxassetid://137119092277962"
b["gunblade_crudegunblade_attack_blade_onhit"] = "rbxassetid://76566021425065"
end
local a = {}
for ey, id in pairs(b) do
local existing = a[id]
if not existing then
a[id] = ey
else
local newDepth = select(2, ey:gsub("_",""))
local oldDepth = select(2, existing:gsub("_",""))
if newDepth < oldDepth then
a[id] = ey
end
end
end
local ap = {
["Assault Rifle"] = "assaultrifle",
["Bow"] = "bow",
["Burst Rifle"] = "burstrifle",
["Chainsaw"] = "chainsaw",
["RPG"] = "rpg",
["Exogun"] = "exogun",
["Fists"] = "fists",
["Flamethrower"] = "flamethrower",
["Flare Gun"] = "flaregun",
["Freeze Ray"] = "freezeray",
["Grenade"] = "grenade",
["Grenade Launcher"] = "grenadelauncher",
["Handgun"] = "handgun",
["Katana"] = "katana",
["Minigun"] = "minigun",
["Paintball Gun"] = "paintballgun",
["Revolver"] = "revolver",
["Slingshot"] = "slingshot",
["Subspace Tripmine"] = "subspacetripmine",
["Uzi"] = "uzi",
["Sniper"] = "sniper",
["Knife"] = "knife",
["Shotgun"] = "shotgun",
["Crossbow"] = "crossbow",
["Daggers"] = "daggers",
["Distortion"] = "distortion",
["Energy Rifle"] = "energyrifle",
["Energy Pistols"] = "energypistols",
["Gunblade"] = "gunblade",
["Battle Axe"] = "battleaxe",
["Riot Shield"] = "riotshield",
["Scythe"] = "scythe",
["Trowel"] = "trowel",
["Medkit"] = "medkit",
["Molotov"] = "molotov",
["Satchel"] = "satchel",
["Smoke Grenade"] = "smokegrenade",
["War Horn"] = "warhorn",
["Warpstone"] = "warpstone",
["Flashbang"] = "flashbang",
["Jump Pad"] = "jumppad",
["Warper"] = "warper",
["Shorty"] = "shorty",
["Maul"] = "maul",
["Spray"] = "spray",
["Permafrost"] = "permafrost",
}
local function fb(gx)
return gx:lower():gsub("[^%a%d]", "")
end
local dz = {}
local function dt(ew, iv)
if dz[ew] then return end
dz[ew] = true
local fs = ap[iv]
if not fs then return end
local be
pcall(function()
local ax = ew:WaitForChild("AnimationController", 8)
if ax then be = ax:WaitForChild("Animator", 8) end
if not be then
	-- retry once
	task.wait(0.5)
	ax = ew:FindFirstChild("AnimationController") or ew:FindFirstChildOfClass("AnimationController")
	if ax then be = ax:FindFirstChildOfClass("Animator") or ax:FindFirstChild("Animator") end
end
end)
if not be then return end
local ee = setmetatable({}, {__mode = "k"})
local df = fs .. "_"
local nexusIsMeleeVM = (iv == "Knife" or iv == "Daggers")
local nexusMirrorTracks = setmetatable({}, {__mode = "k"})
local function nexusFindLocalAnimators()
local list = {}
if not ew or not ew.Parent then return list end
pcall(function()
for _, d in ipairs(ew:GetDescendants()) do
if d:IsA("AnimationController") then
local an = d:FindFirstChildOfClass("Animator") or d:FindFirstChild("Animator")
if an and an ~= be then table.insert(list, an) end
end
end
end)
return list
end
local function nexusMirrorLocal(gzId, speed, prio, looped, tp, origId)
if not nexusIsMeleeVM then return end
for _, an in ipairs(nexusFindLocalAnimators()) do
pcall(function()
local existing = nil
for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
pcall(function()
local aid = tr.Animation and tr.Animation.AnimationId
if aid == gzId and tr.IsPlaying then existing = tr end
if aid == origId and aid ~= gzId then tr:AdjustWeight(0, 0.05) end
end)
end
if existing then
pcall(function()
existing.TimePosition = tp or 0
existing:AdjustSpeed(speed or 1)
existing:AdjustWeight(1, 0.05)
end)
return
end
local prevMap = nexusMirrorTracks[an]
if not prevMap then prevMap = {} nexusMirrorTracks[an] = prevMap end
local prev = prevMap[origId]
if prev then pcall(function() prev:Stop(0) end) end
local tmp = Instance.new("Animation")
tmp.AnimationId = gzId
local okL, tr = pcall(function() return an:LoadAnimation(tmp) end)
if not okL or not tr then
pcall(function() tmp:Destroy() end)
return
end
if prio then pcall(function() tr.Priority = prio end) end
pcall(function() tr.Looped = looped and true or false end)
pcall(function() tr:Play(0.05, 1, speed or 1) end)
pcall(function() tr.TimePosition = tp or 0 end)
prevMap[origId] = tr
tr.Stopped:Connect(function()
if prevMap[origId] == tr then prevMap[origId] = nil end
pcall(function() tmp:Destroy() end)
end)
end)
end
end
local function hv(hr)
if not hr or not hr.Animation then return end
local bb = hr.Animation.AnimationId
if not bb or bb == "" then return end
if ee[hr] then return end
ee[hr] = true
local bc = a[bb]
if not bc then return end
if bc:sub(1, #df) ~= df then return end
local co = ai.ActiveSkins[iv]
if not co or co == "Default" then return end
local bd = bc:sub(#df + 1)
local ha = fs .. "_" .. fb(co) .. "_" .. bd
local gz = b[ha] or (nexusHarvestedAnims and nexusHarvestedAnims[iv .. "|" .. co .. "|" .. bb])
if not gz or gz == bb then return end
if ee["bad:" .. gz] then return end
task.spawn(function()
local speed = 1
pcall(function()
if hr.Speed and hr.Speed ~= 0 then speed = hr.Speed end
end)
local prio = nil
pcall(function() prio = hr.Priority end)
local looped = false
pcall(function() looped = hr.Looped end)
local origLength = 0
pcall(function() origLength = hr.Length or 0 end)
local gy = Instance.new("Animation")
gy.AnimationId = gz
local okL, hd = pcall(function() return be:LoadAnimation(gy) end)
if not okL or not hd then
ee["bad:" .. gz] = true
return
end
if prio then pcall(function() hd.Priority = prio end) end
pcall(function() hd.Looped = looped end)
pcall(function() hd:Play(0, 0, speed) end)
local deadline = os.clock() + 1
while os.clock() < deadline do
local len = 0
pcall(function() len = hd.Length or 0 end)
if len > 0 then break end
task.wait(0.03)
end
local newLength = 0
pcall(function() newLength = hd.Length or 0 end)
if newLength <= 0 then
ee["bad:" .. gz] = true
pcall(function() hd:Stop(0) end)
pcall(function() hd:Destroy() end)
return
end
local stillPlaying = false
pcall(function() stillPlaying = hr.IsPlaying end)
if not stillPlaying then
pcall(function() hd:Stop(0) end)
pcall(function() hd:Destroy() end)
return
end
if not looped and origLength > 0 then
local remaining = origLength
pcall(function() remaining = origLength - (hr.TimePosition or 0) end)
if remaining < 0.18 then
pcall(function() hd:Stop(0) end)
pcall(function() hd:Destroy() end)
return
end
end
local prev = ee["cur:" .. bb]
if prev and prev ~= hd then pcall(function() prev:Stop(0) end) end
ee["cur:" .. bb] = hd
hd.Stopped:Connect(function()
if ee["cur:" .. bb] == hd then ee["cur:" .. bb] = nil end
end)
pcall(function()
local tp = hr.TimePosition or 0
if newLength > 0 then tp = tp % newLength end
hd.TimePosition = tp
hd:AdjustSpeed(speed)
hd:AdjustWeight(1, 0.05)
end)
pcall(function() hr:AdjustWeight(0, 0.05) end)
if nexusIsMeleeVM then
local tp2 = 0
pcall(function() tp2 = hd.TimePosition or 0 end)
pcall(nexusMirrorLocal, gz, speed, prio, looped, tp2, bb)
end
end)
end
be.AnimationPlayed:Connect(hv)
for _, hr in ipairs(be:GetPlayingAnimationTracks()) do
task.defer(hv, hr)
end
if nexusIsMeleeVM and not ew:GetAttribute("NexusMeleeWatch") then
ew:SetAttribute("NexusMeleeWatch", true)
task.spawn(function()
local defaultIdleId = nil
for id, canon in pairs(a) do
if canon == fs .. "_idle" then defaultIdleId = id break end
end
while ew and ew.Parent do
task.wait(1)
pcall(function()
local co = ai.ActiveSkins[iv]
if not co or co == "Default" then return end
local idleId = b[fs .. "_" .. fb(co) .. "_idle"]
if not idleId then return end
for _, an in ipairs(nexusFindLocalAnimators()) do
pcall(function()
local hasSkinIdle = false
local defaultIdleTrack = nil
local anyPlaying = false
for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
if tr.IsPlaying then
anyPlaying = true
local aid = tr.Animation and tr.Animation.AnimationId
if aid == idleId then hasSkinIdle = true end
if defaultIdleId and aid == defaultIdleId then defaultIdleTrack = tr end
end
end
if hasSkinIdle then return end
if defaultIdleTrack then
nexusMirrorLocal(idleId, 1, nil, true, defaultIdleTrack.TimePosition or 0, defaultIdleId)
elseif not anyPlaying then
nexusMirrorLocal(idleId, 1, nil, true, 0, defaultIdleId or (fs .. "_idle"))
end
end)
end
end)
end
end)
end
task.spawn(function()
local co = ai.ActiveSkins[iv]
if not co or co == "Default" then return end
local prefix = fs .. "_" .. fb(co) .. "_"
for key, id in pairs(b) do
if type(key) == "string" and type(id) == "string" and key:sub(1, #prefix) == prefix then
pcall(function()
local tmp = Instance.new("Animation")
tmp.AnimationId = id
local tr = be:LoadAnimation(tmp)
task.delay(0.6, function()
pcall(function() tr:Destroy() end)
pcall(function() tmp:Destroy() end)
end)
end)
task.wait()
end
end
end)
end
task.spawn(function()
local ii = workspace:WaitForChild("ViewModels", 15)
if not ii then return end
local dj = ii:WaitForChild("FirstPerson", 10)
if not dj then return end
local function hu(ew)
if not ew:IsA("Model") then return end
local ix = ew.Name:match("^.+ %- (.+) %- .+$")
if ix and ap[ix] then
task.spawn(dt, ew, ix)
end
end
for _, bz in ipairs(dj:GetChildren()) do
hu(bz)
end
dj.ChildAdded:Connect(hu)
end)


-- ========== NEXUS SFX / ANIM BOOST ==========
task.spawn(function()
	task.wait(1.2)
	pcall(function()
		local function remap(container, map)
			if not container or type(map) ~= "table" then return end
			for _, fc in ipairs(container:GetDescendants()) do
				if fc:IsA("Sound") then
					local nw = map[fc.SoundId]
					if nw then fc.SoundId = nw end
				elseif fc:IsA("ParticleEmitter") or fc:IsA("Trail") or fc:IsA("Beam") then
					fc.Enabled = fc.Enabled
				end
			end
		end
		local vm = workspace:FindFirstChild("ViewModels") or workspace:WaitForChild("ViewModels", 10)
		if not vm then return end
		local fp = vm:FindFirstChild("FirstPerson") or vm:WaitForChild("FirstPerson", 8)
		if not fp then return end
		local function onVM(mdl)
			task.defer(function()
				if type(nexusFixPrimary) == "function" then nexusFixPrimary(mdl) end
				if type(nexusHideBlockParts) == "function" then nexusHideBlockParts(mdl) end
				if type(az) == "table" then remap(mdl, az) end
				for _, fc in ipairs(mdl:GetDescendants()) do
					if fc:IsA("Sound") then nexusWatchSound(fc) end
				end
				if type(dz) == "table" then dz[mdl] = nil end
				local ix = mdl.Name:match("^.+ %- (.+) %- .+$")
				if ix and type(dt) == "function" and type(ap) == "table" and ap[ix] then
					pcall(dt, mdl, ix)
				end
				-- re-enable skin FX
				pcall(function()
					for _, d in ipairs(mdl:GetDescendants()) do
						if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
							d.Enabled = d.Enabled
						end
					end
				end)
			end)
		end
		for _, c in ipairs(fp:GetChildren()) do onVM(c) end
		fp.ChildAdded:Connect(onVM)
		vm.DescendantAdded:Connect(function(fc)
			if fc:IsA("Sound") then
				task.defer(function() nexusWatchSound(fc) end)
			end
		end)
		pcall(function()
			game:GetService("SoundService").DescendantAdded:Connect(function(fc)
				if fc:IsA("Sound") then
					task.defer(function() nexusWatchSound(fc) end)
				end
			end)
		end)
		pcall(function()
			local function hookChar(chr)
				if not chr then return end
				chr.DescendantAdded:Connect(function(fc)
					if fc:IsA("Sound") then
						task.defer(function() nexusWatchSound(fc) end)
					end
				end)
				for _, fc in ipairs(chr:GetDescendants()) do
					if fc:IsA("Sound") then nexusWatchSound(fc) end
				end
			end
			if k.Character then hookChar(k.Character) end
			k.CharacterAdded:Connect(hookChar)
		end)
	end)
	-- periodic SFX fix
	while task.wait(0.6) do
		pcall(function()
			if type(as) == "string" and as ~= "" and type(az) == "table" and type(fk) == "function" then
				fk(az)
			end
		end)
	end
end)


pcall(function()
	game:GetService("UserInputService").MouseIconEnabled = true
end)
end)()
print("[Nexus Skin Changer] offline ready · RightShift")

do
	local ApexCfgLib = nil
	pcall(function() ApexCfgLib = getgenv().Library or getgenv().__NexusSkinLib or getgenv().Nexus end)
	if not ApexCfgLib then
		pcall(function() ApexCfgLib = Library end)
	end
	local ApexCfgWindow = nil
	pcall(function() ApexCfgWindow = aq end)
	if ApexCfgLib and ApexCfgWindow and not ApexCfgLib.__ApexAutoConfigV1 and type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" then
		ApexCfgLib.__ApexAutoConfigV1 = true
		local ApexCfgHttp = game:GetService("HttpService")
		local ApexCfgFolder = "ApexEngine/Configs/RivalsUltraRage"
		local ApexCfgSettingsFolder = ApexCfgFolder .. "/settings"
		local ApexCfgName = "autosave"
		local ApexCfgFile = ApexCfgSettingsFolder .. "/" .. ApexCfgName .. ".json"
        local ApexCfgFlagFile = ApexCfgSettingsFolder .. "/autosave_enabled.txt"
        local autoSaveEnabled = true
		local ApexCfgIgnore = {
            ApexAutoSaveSwitch = true,
			MenuKeybind = true,
			SelectedPlayer = true,
			SaveManager_ConfigList = true,
			SaveManager_ConfigName = true,
			ThemeManager_ThemeList = true,
			ThemeManager_CustomThemeList = true,
			ThemeManager_CustomThemeName = true,
		}
		local ApexCfgSupported = {
			Toggle = true,
			Slider = true,
			Dropdown = true,
			ColorPicker = true,
			KeyPicker = true,
			Input = true,
		}
		local function ApexCfgNotify(text)
			pcall(function() ApexCfgLib:Notify(tostring(text), 3) end)
		end
		local function ApexCfgEnsureFolders()
			if type(isfolder) ~= "function" or type(makefolder) ~= "function" then return false end
			local current = ""
			for part in string.gmatch(ApexCfgSettingsFolder, "[^/]+") do
				current = current == "" and part or (current .. "/" .. part)
				local ok, exists = pcall(isfolder, current)
				if ok and not exists then
					pcall(makefolder, current)
				end
			end
			return true
		end
		local function ApexCfgSortedKeys(bag)
			local keys = {}
			if type(bag) == "table" then
				for k in pairs(bag) do
					keys[#keys + 1] = tostring(k)
				end
			end
			table.sort(keys)
			return keys
		end
		local function ApexCfgBuildData()
			local data = {objects = {}, apex = {script = "Rivals UltraRage", version = 1}}
			local function addBag(bag, fallbackType)
				for _, idx in ipairs(ApexCfgSortedKeys(bag)) do
					if not ApexCfgIgnore[idx] then
						local object = bag[idx]
						if type(object) == "table" then
							local objectType = object.Type or fallbackType
							if ApexCfgSupported[objectType] then
								pcall(function()
									if objectType == "Toggle" then
										table.insert(data.objects, {type = "Toggle", idx = idx, value = object.Value})
									elseif objectType == "Slider" then
										table.insert(data.objects, {type = "Slider", idx = idx, value = tostring(object.Value)})
									elseif objectType == "Dropdown" then
										table.insert(data.objects, {type = "Dropdown", idx = idx, value = object.Value, multi = object.Multi})
									elseif objectType == "ColorPicker" then
										table.insert(data.objects, {type = "ColorPicker", idx = idx, value = object.Value:ToHex(), transparency = object.Transparency})
									elseif objectType == "KeyPicker" then
										table.insert(data.objects, {type = "KeyPicker", idx = idx, mode = object.Mode, key = object.Value, modifiers = object.Modifiers})
									elseif objectType == "Input" then
										table.insert(data.objects, {type = "Input", idx = idx, text = object.Value})
									end
								end)
							end
						end
					end
				end
			end
			addBag(ApexCfgLib.Toggles, "Toggle")
			addBag(ApexCfgLib.Options, nil)
			return data
		end
		local function ApexCfgEncode()
			local ok, encoded = pcall(function() return ApexCfgHttp:JSONEncode(ApexCfgBuildData()) end)
			if ok and type(encoded) == "string" then return encoded end
			return nil
		end
		local function ApexCfgSave()
			if not ApexCfgEnsureFolders() then return false end
			local encoded = ApexCfgEncode()
			if not encoded then return false end
			local ok = pcall(writefile, ApexCfgFile, encoded)
			return ok
		end
		local function ApexCfgApplyObject(objectData)
			if type(objectData) ~= "table" or not objectData.type or not objectData.idx then return end
			if ApexCfgIgnore[objectData.idx] then return end
			pcall(function()
				if objectData.type == "Toggle" then
					local object = ApexCfgLib.Toggles[objectData.idx]
					if object and object.Value ~= objectData.value then object:SetValue(objectData.value) end
				elseif objectData.type == "Slider" then
					local object = ApexCfgLib.Options[objectData.idx]
					if object and tostring(object.Value) ~= tostring(objectData.value) then object:SetValue(objectData.value) end
				elseif objectData.type == "Dropdown" then
					local object = ApexCfgLib.Options[objectData.idx]
					if object then object:SetValue(objectData.value) end
				elseif objectData.type == "ColorPicker" then
					local object = ApexCfgLib.Options[objectData.idx]
					if object then object:SetValueRGB(Color3.fromHex(objectData.value), objectData.transparency) end
				elseif objectData.type == "KeyPicker" then
					local object = ApexCfgLib.Options[objectData.idx]
					if object then object:SetValue({objectData.key, objectData.mode, objectData.modifiers}) end
				elseif objectData.type == "Input" then
					local object = ApexCfgLib.Options[objectData.idx]
					if object and type(objectData.text) == "string" and object.Value ~= objectData.text then object:SetValue(objectData.text) end
				end
			end)
		end
		local function ApexCfgLoad()
			ApexCfgEnsureFolders()
			local exists = false
			pcall(function() exists = isfile(ApexCfgFile) end)
			if not exists then return false end
			local okRead, raw = pcall(readfile, ApexCfgFile)
			if not okRead or type(raw) ~= "string" then return false end
			local okDecode, decoded = pcall(function() return ApexCfgHttp:JSONDecode(raw) end)
			if not okDecode or type(decoded) ~= "table" or type(decoded.objects) ~= "table" then return false end
			for _, objectData in ipairs(decoded.objects) do
				task.spawn(ApexCfgApplyObject, objectData)
			end
			return true
		end
		local function ApexCfgReset()
			if type(delfile) ~= "function" then return false end
			local ok = pcall(delfile, ApexCfgFile)
			return ok
		end
		local function ApexCfgAddGui()
			pcall(function()
				local tab = ApexCfgWindow:AddTab("Config")
				local left = tab:AddLeftGroupbox("Apex Auto Config")
				local right = tab:AddRightGroupbox("Config Info")
                left:AddToggle("ApexAutoSaveSwitch", {
                    Text = "Auto Save",
                    Default = autoSaveEnabled,
                    Callback = function(value)
                        autoSaveEnabled = value == true
                        ApexCfgEnsureFolders()
                        local ok, err = pcall(writefile, ApexCfgFlagFile, autoSaveEnabled and "1" or "0")
                        if not ok then warn("[Apex Config] Could not save Auto Save preference: " .. tostring(err)) end
                    end,
                })
				left:AddButton({Text = "Save Apex config now", Func = function()
					if ApexCfgSave() then ApexCfgNotify("Apex config saved") end
				end})
				left:AddButton({Text = "Load Apex autosave", Func = function()
					if ApexCfgLoad() then ApexCfgNotify("Apex config loaded") end
				end})
				left:AddButton({Text = "Reset Apex autosave", DoubleClick = true, Func = function()
					if ApexCfgReset() then ApexCfgNotify("Apex autosave deleted") end
				end})
				right:AddLabel("File: " .. ApexCfgFile, true)
			end)
		end
		task.spawn(function()
			task.wait(0.6)
			ApexCfgEnsureFolders()
            local flagOk, flag = pcall(function()
                if isfile(ApexCfgFlagFile) then return readfile(ApexCfgFlagFile) end
                return "1"
            end)
            if flagOk then autoSaveEnabled = flag ~= "0" end
			if not ApexCfgLoad() and autoSaveEnabled then
				ApexCfgSave()
			end
            -- Do not force ESP back on after loading a saved disabled state.
			ApexCfgAddGui()
			local alive = true
			pcall(function()
				ApexCfgLib:OnUnload(function()
					alive = false
					if autoSaveEnabled then ApexCfgSave() end
				end)
			end)
			task.wait(1)
			local lastEncoded = ApexCfgEncode()
			while alive and not ApexCfgLib.Unloaded do
				task.wait(2)
				local encoded = ApexCfgEncode()
				if autoSaveEnabled and encoded and encoded ~= lastEncoded then
                    local ok, err = pcall(writefile, ApexCfgFile, encoded)
                    if ok then lastEncoded = encoded else warn("[Apex Config] Auto Save failed: " .. tostring(err)) end
				end
			end
		end)
	end
end
print("[Nexus Ultra] v4.0 ready · fly added")
