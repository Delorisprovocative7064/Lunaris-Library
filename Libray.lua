local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService: GuiService = cloneref(game:GetService("GuiService"))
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

-- The example passes the fork's raw root. ModuleScripts use packaged Roblox IDs.
local root = ...
local BaseURL = if type(root) == "string" then root else ""
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Obsidian/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Obsidian/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "Obsidian/assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "Obsidian/assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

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
            Path = string.format("Obsidian/custom_assets/%s", AssetName),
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
            writefile(AssetData.Path, game:HttpGet(AssetData.URL))
        end)

        return success, errorMessage
    end

    if BaseURL ~= "" then
        for AssetName in CustomImageManagerAssets do
            CustomImageManager.DownloadAsset(AssetName)
        end
    end
end

local Style = {
    Grid = 4,
    Samples = 32,
    Readout = 24,
    Tick = 12,
    Travel = 8,
    Ambient = Color3.fromHex("929292"),
    LightColor = Color3.fromHex("F0F0F0"),
    LightDirection = Vector3.new(-1, -1, -0.6),
    Radius = 9,
    Stroke = 1,
    Small = 14,
    Caption = 15,
    Heading = 16,
    DialogTitle = 18,
    WindowTitle = 20,
    Body = Enum.Font.BuilderSans,
    Fast = 0.14,
    Normal = 0.20,
    Slow = 0.26,
Palette = {
    BackgroundColor = Color3.fromHex("0B0D1A"),
    SidebarColor    = Color3.fromHex("10132A"),
    MainColor       = Color3.fromHex("171B36"),
    HoverColor      = Color3.fromHex("242A52"),
    SelectedColor   = Color3.fromHex("2E3468"),
    OutlineColor    = Color3.fromHex("363D74"),
    AccentColor     = Color3.fromHex("7C6CFF"),
    FontColor       = Color3.fromHex("FFFFFF"),
    SecondaryColor  = Color3.fromHex("ABB1DA"),
    DisabledColor   = Color3.fromHex("5C628C"),
    OnAccentColor   = Color3.fromHex("FFFFFF"),
    GlassTransparency = 0.10,
    Mono = Font.fromEnum(Enum.Font.RobotoMono),
    Font = Font.fromEnum(Enum.Font.BuilderSans),
    BackgroundImage = "",
},
}
Style.Palette.DarkColor = Style.Palette.BackgroundColor
Style.Palette.WhiteColor = Style.Palette.FontColor
Style.Palette.RedColor = Style.Palette.AccentColor
Style.Palette.DestructiveColor = Style.Palette.SelectedColor

local Library = {
    Style = Style,
    LocalPlayer = LocalPlayer,
    IsRobloxFocused = true,

    FloatingButton = nil,
FloatingIcon = nil,
FloatingHint = nil,
Blur = nil,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Obsidian Windows \\--
    ScreenGui = nil,
    Floats = nil,
    Overlay = nil,

    Window = nil,
    WindowContainer = nil,

    --// Search \\--
    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    --// Tabs \\--
    ActiveTab = nil,
    PreviousTab = nil,
    Tabs = {},
    TabButtons = {},

    --// Dependency Boxes \\--
    DependencyBoxes = {},

    --// Keybinds Frame \\--
    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},
    KeybindMenu = nil,

    --// Notifications \\--
    Notifications = {},
    NotifySide = "Right",
    NotifyTweenInfo = TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    --// Dialogues \\--
    Dialogues = {},
    ActiveDialog = nil,

    --// Loading Window \\--
    ActiveLoading = nil,

    --// Context Menu \\--
    ContextMenus = {},

    --// Corners \\--
    Corners = {},
    SpecificCorners = {},

    --// Animations \\--
    TweenInfo = TweenInfo.new(Style.Fast, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    TabSwipeOffset = Style.Travel,
    TabSwipeFrom = "bottom",

    WindowAnimationInfo = TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    DropdownTransitionInfo = TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(Style.Normal, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    ColorPickerTransitionInfo = TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    Animations = {
        Enabled = true,
        ToggleWindow = true,
        TabSwitch = true,
        Groupbox = true,
        Dropdown = true,
        KeyPicker = true,
        ColorPicker = true,
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    --// Options \\--
    ToggleKeybind = Enum.KeyCode.RightControl,
    ShowToggleFrameInKeybinds = true,

    NotifyOnError = false,
    ShowCustomCursor = true,
    ForceCheckbox = false,

    CantDragForced = false,
    DraggableElements = {},

    --// Pop Out \\--
    PopOutSnapDistance = 80,
    PopOutDragThreshold = 8,
    PopOutHoldTime = 0.15,

    --// Signals \\--
    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = Style.Radius,

    --// Scheme \\--
    IsLightTheme = false,
    Scheme = table.clone(Style.Palette),

    --// Registry \\--
    Registry = {},
    Scales = {},
    ScalesOffset = {},

    --// Mouse \\--
    OriginalMouseIconEnabled = UserInputService.MouseIconEnabled,
    ShowCursorBinding = string.sub(tostring({}), 10),

    --// Floating / Extras \\--
    FloatingButton = nil,
    FloatingIcon = nil,
    FloatingHint = nil,
    Blur = nil,
    ViewTab = nil,
    KeybindTab = nil,

    --// Image Manager \\--
    ImageManager = CustomImageManager,

    --// Misc \\--
    Notify = nil, Toggle = nil -- we love luau lsp
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)

    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\--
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
        PlaceholderColor3 = "SecondaryColor",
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
        Title = "Basalt",
        CornerMarks = true,
        ShowLogo = false,
        ActiveMarker = true,
        Subtitle = "",
        Pattern = "None",
        Footer = "No Footer",

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(620, 460),
        IconSize = UDim2.fromOffset(30, 30),

        AutoShow = true,
        Center = true,
        Resizable = true,
        AlwaysOnTop = false,

        --// Window Snapping \\--
        Snapping = false,
        SnapDistance = 28,
        SnapMargin = 8,
        SnapAvoidCoreGui = true,

        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,

        CornerRadius = Style.Radius,
        NotifySide = "Right",
        ShowCustomCursor = true,

        Font = Style.Body,
        ToggleKeybind = Enum.KeyCode.RightControl,

        ShowMobileButtons = true,
        MobileButtonsSide = "Left",

        UnlockMouseWhileOpen = true,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 256,

        --// Snapping \\--
        MinSidebarWidth = 128,
        SidebarCompactWidth = 34,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 34,

        --// Background \\--
        BackgroundImage = "",

        Glass = true,                 -- ✅ aqui dentro
        ShowFloatingButton = true,    -- ✅ aqui dentro

        --// Animations \\--
        Animations = {
            Enabled = true,
            ToggleWindow = true,
            TabSwitch = true,
            Groupbox = true,
            Dropdown = true,
            KeyPicker = true,
            ColorPicker = true,
        },

        TabTransitionTime = Style.Slow,
        TabSwipeOffset = Style.Travel,
        TabSwipeFrom = "bottom",
        TabButtonsStyle = {
            Gap = 2,
            Padding = 0,
            CornerRadius = 4,
            Indicator = true,
            IndicatorWidth = 2,
            IndicatorHeight = 18,
        },
    },
    Groupbox = {
        Side = 1,
        Name = "Groupbox",
        IconName = nil,
        Description = nil,
        Visible = true,
        Collapsed = false,
        DisableCollapsing = false,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Tabbox = {
        Side = 1,
        Name = nil,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Settings = {
        Width = nil,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Loading = {
        Title = "Basalt",
        Icon = nil,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 0,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,
        AlwaysOnTop = true,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,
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
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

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

        AllowRightClickInput = true
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        DragSelect = false,
        MaxVisibleDropdownItems = 8,
        KeepDisabledValuePosition = false,
        AutoWidth = false,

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

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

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

        Resizable = true,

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
local SideIndex = {
    left = 1,
    right = 2,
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

local function GetTextStrokeColor(): Color3
    local Color = Library.Scheme.FontColor
    return (Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114) > 0.5 and Library.Scheme.DarkColor or Library.Scheme.WhiteColor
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
local function IsMouseClickInput(Input: InputObject)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or
        Input.UserInputType == Enum.UserInputType.MouseButton2 or
        Input.UserInputType == Enum.UserInputType.MouseButton3
end
local function IsMovementInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function IsSequentialArray(Table: { [any]: any })
    for Key in Table do
        if typeof(Key) ~= "number" or Key < 1 or Key % 1 ~= 0 then
            return false
        end
    end

    return true
end

local function IsDropdownDivider(Value: any): boolean
    return typeof(Value) == "table" and Value.DropdownDivider == true
end

function Library:DropdownDivider(Title: string?)
    return { DropdownDivider = true, Title = Title }
end

local function StopTween(Tween: TweenBase, Destroy: boolean?)
    if not Tween then
        return
    end

    if Tween.PlaybackState == Enum.PlaybackState.Playing then
        Tween:Cancel()
    end

    if Destroy == true then
        pcall(Tween.Destroy, Tween)
    end
end

-- Track ownership by instance and property. Independent effects can run together.
local Motion = { views = {}, timers = {} }
local owners = setmetatable({}, { __mode = "k" })
local instant = TweenInfo.new(0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

function Motion.enabled()
    return not Library.Unloaded and Library.Animations.Enabled ~= false
end

function Motion.create(target, info, goal)
    local slots = owners[target]
    if not slots then
        slots = {}
        owners[target] = slots
    end
    for key in goal do
        local old = slots[key]
        if old then
            slots[key] = nil
            StopTween(old)
        end
    end
    local tween = TweenService:Create(target, if Motion.enabled() then info else instant, goal)
    for key in goal do
        slots[key] = tween
    end
    tween.Completed:Once(function()
        for key in goal do
            if slots[key] == tween then
                slots[key] = nil
            end
        end
    end)
    return tween
end

-- Countdown indicators represent elapsed time, independent of transition duration.
function Motion.timer(bar, duration, reverse)
    if not Motion.enabled() or duration <= 0 then
        return
    end
    local elapsed = 0
    local connection
    local function finish()
        connection:Disconnect()
        Motion.timers[connection] = nil
    end
    connection = RunService.Heartbeat:Connect(function(dt)
        if not Motion.enabled() or not bar.Parent then
            finish()
            return
        end
        elapsed += dt
        local t = math.min(elapsed / duration, 1)
        bar.Size = UDim2.new(if reverse then 1 - t else t, 0, bar.Size.Y.Scale, bar.Size.Y.Offset)
        if t >= 1 then
            finish()
        end
    end)
    Motion.timers[connection] = true
    bar.Destroying:Once(finish)
end

local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function IsNumberPrefix(Text: string)
    return Text ~= "" and tonumber(Text .. "0") ~= nil
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end
local function ToUDim(Offset: number, ParentLength: number)
    local Whole = math.floor(Offset)
    if Offset == Whole or ParentLength <= 0 then
        return UDim.new(0, Whole)
    end

    return UDim.new((Offset - Whole) / ParentLength, Whole)
end

--// Fuzzy Search \\--
local function LowerText(Text: string): string
    return (Text:lower():gsub("[\195\206\208][\128-\191]", function(Char)
        local Code = utf8.codepoint(Char)
        if (Code >= 0xC0 and Code <= 0xDE and Code ~= 0xD7) or (Code >= 0x391 and Code <= 0x3AB) or (Code >= 0x410 and Code <= 0x42F) then
            return utf8.char(Code + 32)
        elseif Code >= 0x400 and Code <= 0x40F then
            return utf8.char(Code + 80)
        end

        return Char
    end))
end

local function FuzzyScore(Text: string, Search: string): (boolean, number)
    if Search == "" then
        return true, 0
    end
    if Text == "" then
        return false, 0
    end

    --// Fast path: literal substring match (also the best possible score) \\--
    local ExactIdx = Text:find(Search, 1, true)
    if ExactIdx then
        local PrevChar = ExactIdx > 1 and Text:sub(ExactIdx - 1, ExactIdx - 1) or ""
        local AtBoundary = ExactIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

        return true, 1e5 - ExactIdx + (AtBoundary and 500 or 0) + (Search:len() * 5)
    end

    --// Fallback: fuzzy, in-order, non-consecutive character matching \\--
    local TextChars, SearchChars = {}, {}
    for Char in Text:gmatch(utf8.charpattern) do table.insert(TextChars, Char) end
    for Char in Search:gmatch(utf8.charpattern) do table.insert(SearchChars, Char) end

    local TextLen, SearchLen = #TextChars, #SearchChars
    if SearchLen > TextLen then
        return false, 0
    end

    local SearchIdx = 1
    local Score = 0
    local RunLength = 0
    local LastMatchIdx = 0

    for TextIdx = 1, TextLen do
        if SearchIdx > SearchLen then
            break
        end

        if TextChars[TextIdx] == SearchChars[SearchIdx] then
            local PrevChar = TextIdx > 1 and TextChars[TextIdx - 1] or ""
            local AtBoundary = TextIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

            RunLength = (LastMatchIdx == TextIdx - 1) and (RunLength + 1) or 1
            Score += 1 + (AtBoundary and 6 or 0) + math.min(RunLength - 1, 5) * 3

            LastMatchIdx = TextIdx
            SearchIdx += 1
        end
    end

    if SearchIdx <= SearchLen then
        return false, 0 --// Not every Search character was found, in order
    end

    Score -= (LastMatchIdx - SearchLen) * 0.05 --// Slightly favour tighter matches
    return true, Score
end

local function NormalizeSearch(Search: string): string
    return (Search:gsub("%s+", ""))
end

local function TryFuzzyMatch(Text: any, Search: string): (boolean, number)
    if typeof(Text) ~= "string" or Text == "" then
        return false, 0
    end

    return FuzzyScore(LowerText(Text), Search)
end

local function FuzzyMatchScore(Text: any, Search: string): number
    if typeof(Text) ~= "string" or Text == "" then
        return 0
    end

    local Normalized = NormalizeSearch(LowerText(Text))
    local Matched, Score = FuzzyScore(Normalized, Search)
    if not Matched then
        return 0
    end

    if Normalized == Search then
        Score += 1000
    end

    return Score
end

local function MatchesSearch(ElementInfo, Search: string, ForceMatch: boolean?): boolean
    if not ElementInfo then
        return false
    end
    if ForceMatch then
        return true
    end

    if TryFuzzyMatch(ElementInfo.Text, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.Tooltip, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.DisabledTooltip, Search) then
        return true
    end

    --// Optional: search inside Dropdown value lists, so e.g. searching a specific option name reveals the Dropdown that contains it \\--
    if typeof(ElementInfo.Values) == "table" then
        local Checked = 0
        for Key, Value in ElementInfo.Values do
            Checked += 1
            if Checked > 200 then
                break
            end

            if IsDropdownDivider(Value) then
                continue
            end

            if TryFuzzyMatch(Value, Search) or (typeof(Value) ~= "string" and TryFuzzyMatch(tostring(Value), Search)) then
                return true
            end
            if typeof(Key) == "string" and TryFuzzyMatch(Key, Search) then
                return true
            end
        end
    end

    return false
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

--// Deferred Layout \\--
local QueuedResizes = {}
local ResizeFlushQueued = false
local SearchUpdateQueued = false
local DependencyUpdateQueued = false

local function IsTabShown(Tab): boolean
    if Tab.ParentTab then
        return Tab.ParentTab.ActiveSubTab == Tab and Library.ActiveTab == Tab.ParentTab
    end

    return Library.ActiveTab == Tab
end

local function FlushResizes()
    ResizeFlushQueued = false

    local Boxes = QueuedResizes
    QueuedResizes = {}

    if Library.Unloaded then
        return
    end

    for Box in Boxes do
        if not Box.Destroyed then
            Box:Resize()
        end
    end
end

local function QueueResize(Box)
    if not Box or Box.Destroyed or not Box.Resize then
        return
    end

    local Tab = Box.Tab
    if not Box.PoppedOut and typeof(Tab) == "table" and Tab.Groupboxes and not IsTabShown(Tab) then
        Tab.DirtyBoxes = Tab.DirtyBoxes or {}
        Tab.DirtyBoxes[Box] = true
        return
    end

    QueuedResizes[Box] = true
    if ResizeFlushQueued then
        return
    end

    ResizeFlushQueued = true
    task.defer(FlushResizes)
end

local function FlushTabLayout(Tab)
    if not Tab then
        return
    end

    local Boxes = Tab.DirtyBoxes
    if Boxes then
        Tab.DirtyBoxes = nil

        for Box in Boxes do
            if not Box.Destroyed then
                Box:Resize(true)
            end
        end
    end

    if Tab.ActiveSubTab then
        FlushTabLayout(Tab.ActiveSubTab)
    end
end

local function QueueSearchUpdate()
    if SearchUpdateQueued then
        return
    end

    SearchUpdateQueued = true
    task.defer(function()
        SearchUpdateQueued = false

        if Library.Searching and not Library.Unloaded then
            Library:UpdateSearch(Library.SearchText)
        end
    end)
end

function Library:UpdateDependencyBoxes(Immediate: boolean?)
    if not Immediate then
        if DependencyUpdateQueued then
            return
        end

        DependencyUpdateQueued = true
        task.defer(Library.UpdateDependencyBoxes, Library, true)
        return
    end

    DependencyUpdateQueued = false
    if Library.Unloaded then
        return
    end

    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

function Library:UpdateAddons(Parent)
    if not Parent or not Parent.Addons then
        return
    end

    for _, Addon in Parent.Addons do
        Addon:Update()
    end
end

local function CheckDepbox(Box, Search, ForceVisible: boolean?)
    local VisibleElements = 0
    local BestScore = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Base.Visible = false
            end
            if MatchesSearch(ElementInfo.SubButton, Search, ForceVisible) and ElementInfo.SubButton.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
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
        if ElementInfo.Text and MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
            BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        local DepVisible, DepScore = CheckDepbox(Depbox, Search, ForceVisible)
        VisibleElements += DepVisible
        if DepScore > BestScore then
            BestScore = DepScore
        end
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements, BestScore
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        RestoreDepbox(Depbox)
    end

    Box.Holder.Visible = Box.Visible
    if Box.Visible then
        Box:Resize()
    end
end

--// Pop Out
function SyncPopOutVisibility(Box: any)
    if not Box.PopOutFloat then
        return
    end

    Box.PopOutFloat.Visible = Box.BoxHolder.Visible ~= false and Box.Visible ~= false
end

local function RegisterPopOutClone(Source: Instance, Clone: Instance)
    local SourceProps = Library.Registry[Source]
    if SourceProps then
        local CloneProps = {}
        for Property, Index in SourceProps do
            if Property ~= "FontFace" then
                CloneProps[Property] = Index
            end
        end
        if next(CloneProps) then
            Library.Registry[Clone] = CloneProps
        end
    end

    local SourceChildren = Source:GetChildren()
    local CloneChildren = Clone:GetChildren()
    for Index = 1, math.min(#SourceChildren, #CloneChildren) do
        RegisterPopOutClone(SourceChildren[Index], CloneChildren[Index])
    end
end

local function DimPopOutClone(Root: GuiObject)
    for _, Descendant in Root:QueryDescendants("TextLabel, TextButton, TextBox") do
        Descendant.TextTransparency = math.max(Descendant.TextTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("ImageLabel, ImageButton") do
        Descendant.ImageTransparency = math.max(Descendant.ImageTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("GuiButton") do
        Descendant.Active = false
        Descendant.AutoButtonColor = false
    end
end

local function IsScreenPointOutsideMain(Point: Vector2): boolean
    local MainFrame = Library.Window and Library.Window.MainFrame
    if not MainFrame or not Library.Toggled or not MainFrame.Visible then
        return true
    end

    return not Library:MouseIsOverFrame(MainFrame, Point)
end

local function GetTopFloatAt(Point: Vector2): GuiObject?
    local Best: GuiObject? = nil
    local BestOrder = -math.huge
    local Floats = Library.Floats

    for _, Surface in Library.DraggableElements do
        if not Surface or not Surface.Parent or not Surface.Visible then
            continue
        end
        if Floats and Surface.Parent ~= Floats then
            continue
        end
        if not Library:MouseIsOverFrame(Surface, Point) then
            continue
        end

        local SiblingIndex = tonumber(select(2, pcall(function() return Surface:GetSiblingIndex() end))) or 0
        local Order = Surface.ZIndex * 100000 + SiblingIndex
        if Order >= BestOrder then
            BestOrder = Order
            Best = Surface
        end
    end

    return Best
end

local function GetPopOutBodyMaxHeight(Box: any, Reserved: number): number
    local Float = Box.PopOutFloat
    local ScreenGui = Library.ScreenGui
    if not Float or not ScreenGui then
        return math.huge
    end

    local Gap = 12 * Library.DPIScale
    local MaxBottom = ScreenGui.AbsolutePosition.Y + ScreenGui.AbsoluteSize.Y - Gap
    local Available = math.min(MaxBottom - Float.AbsolutePosition.Y, ScreenGui.AbsoluteSize.Y * 0.9)
    local ScreenMax = math.max(0, Available / Library.DPIScale - Reserved)

    local CustomMax = Box.PopOutMaxHeight
    if typeof(CustomMax) == "number" then
        return math.min(ScreenMax, math.max(0, CustomMax))
    end

    return ScreenMax
end

--// Search
local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return false, 0
    end

    local HasVisible = false
    local BestScore = 0

    --// If the Tab itself matches Search (by name/description), don't filter out its contents -- pull everything in the Tab along with it \\--
    local TabMatches = TryFuzzyMatch(Tab.Name, Search) or TryFuzzyMatch(Tab.Description, Search)
    BestScore = math.max(BestScore, FuzzyMatchScore(Tab.Name, Search), FuzzyMatchScore(Tab.Description, Search))

    for _, Groupbox in Tab.Groupboxes do
        if Groupbox.Visible == false then
            continue
        end

        --// Optional: matching the Groupbox's own name/description reveals every element inside it, without needing each one to match too
        local GroupboxMatches = TabMatches or (TryFuzzyMatch(Groupbox.Name, Search) or TryFuzzyMatch(Groupbox.Description, Search))
        BestScore = math.max(BestScore, FuzzyMatchScore(Groupbox.Name, Search), FuzzyMatchScore(Groupbox.Description, Search))

        local VisibleElements = 0
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false
                if MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
                else
                    ElementInfo.Base.Visible = false
                end

                if MatchesSearch(ElementInfo.SubButton, Search, GroupboxMatches) and ElementInfo.SubButton.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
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
            if ElementInfo.Text and MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            local DepVisible, DepScore = CheckDepbox(Depbox, Search, GroupboxMatches)
            VisibleElements += DepVisible
            if DepScore > BestScore then
                BestScore = DepScore
            end
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            QueueResize(Groupbox)
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}
        local SubTabScores = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            --// Optional: matching a Tabbox sub-tab's own name reveals every element inside it, without needing each one to match too
            local SubTabMatches = TabMatches or TryFuzzyMatch(SubTab.Name, Search)
            local SubScore = FuzzyMatchScore(SubTab.Name, Search)
            BestScore = math.max(BestScore, SubScore)

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false
                    if MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.Base.Visible = false
                    end

                    if MatchesSearch(ElementInfo.SubButton, Search, SubTabMatches) and ElementInfo.SubButton.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.SubButton.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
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
                if ElementInfo.Text and MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                    local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                    SubScore = math.max(SubScore, ElementScore)
                    BestScore = math.max(BestScore, ElementScore)
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                local DepVisible, DepScore = CheckDepbox(Depbox, Search, SubTabMatches)
                VisibleElements[SubTab] += DepVisible
                SubScore = math.max(SubScore, DepScore)
                BestScore = math.max(BestScore, DepScore)
            end

            SubTabScores[SubTab] = SubScore
        end

        local BestSubTab = nil
        local BestSubScore = -1

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                local SubScore = SubTabScores[SubTab] or 0
                if SubScore > BestSubScore then
                    BestSubScore = SubScore
                    BestSubTab = SubTab
                end
            end
        end

        local ActiveSubTab = Tabbox.ActiveTab
        local ActiveSubVisible = ActiveSubTab and (VisibleElements[ActiveSubTab] or 0) > 0
        local ActiveSubScore = ActiveSubTab and (SubTabScores[ActiveSubTab] or -1) or -1

        if ActiveSubVisible and ActiveSubScore >= BestSubScore then
            ActiveSubTab:Resize()
        elseif BestSubTab then
            BestSubTab:Show()
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
        SyncPopOutVisibility(Tabbox)
    end

    return HasVisible, BestScore
end

local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            RestoreDepbox(Depbox)
        end

        QueueResize(Groupbox)
        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
        SyncPopOutVisibility(Tabbox)
    end
end

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToSearch = {}
    for _, Tab in Library.Tabs do
        if typeof(Tab) == "table" and not Tab.IsKeyTab and not Tab.IsCustomTab and not Tab.HasSubTabs then
            table.insert(TabsToSearch, Tab)
        end
    end

    for _, Tab in TabsToSearch do
        ResetTab(Tab)
    end

    local Search = NormalizeSearch(LowerText(SearchText))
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

    local BestTab = nil
    local BestScore = -1
    local ActiveScore = -1
    local ActiveHasVisible = false
    local CurrentTab = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)

    for _, Tab in TabsToSearch do
        local HasVisible, Score = ApplySearchToTab(Tab, Search)
        if not HasVisible then
            continue
        end

        if Tab == CurrentTab then
            ActiveHasVisible = true
            ActiveScore = Score
        end
        if Score > BestScore then
            BestScore = Score
            BestTab = Tab
        end
    end

    if not Library.GlobalSearch then
        for _, Tab in TabsToSearch do
            if Tab ~= BestTab then
                ResetTab(Tab)
            end
        end
    end

    local StayOnActive = ActiveHasVisible and ActiveScore >= BestScore
    if StayOnActive and Library.ActiveTab then
        Library.ActiveTab:RefreshSides()
    elseif BestTab then
        local SearchMarker = SearchText
        task.defer(function()
            if Library.SearchText ~= SearchMarker then
                return
            end

            local Current = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)
            if Current ~= BestTab then
                BestTab:Show()
            elseif Library.ActiveTab then
                Library.ActiveTab:RefreshSides()
            end
        end)
    end

    Library.LastSearchTab = nil
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    local scheme = Library.Scheme
    local base = Style.Palette
    local neutral = scheme.BackgroundColor == base.BackgroundColor
        and scheme.MainColor == base.MainColor
        and scheme.FontColor == base.FontColor
        and scheme.AccentColor == base.AccentColor
    local function tone(key, from, to, weight)
        scheme[key] = if neutral then base[key] else from:Lerp(to, weight)
    end
    tone("SidebarColor", scheme.BackgroundColor, scheme.MainColor, 0.4)
    tone("HoverColor", scheme.MainColor, scheme.FontColor, 0.04)
    tone("SelectedColor", scheme.MainColor, scheme.FontColor, 0.08)
    tone("SecondaryColor", scheme.MainColor, scheme.FontColor, 0.72)
    tone("DisabledColor", scheme.MainColor, scheme.FontColor, 0.3)
    scheme.Mono = base.Mono
    local accent = scheme.AccentColor
    scheme.OnAccentColor = if accent.R * 0.299 + accent.G * 0.587 + accent.B * 0.114 > 0.5
        then base.DarkColor
        else base.WhiteColor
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
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
            Option:RefreshPool()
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
    return typeof(Icon) == "string" and (Icon:match("^rbxasset://textures/") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

local function IsCustomAssetIcon(Icon: string, IncludeAssetId: boolean)
    return typeof(Icon) == "string" and (Icon:match("^content://") or (Icon:match("^rbxasset://%x+/") or Icon:match("^rbxasset://[^/]+/")) or (IncludeAssetId == true and Icon:match("^rbxassetid://")))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
    FontFace: Font?,
    Text: string?,
    Custom: boolean?,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons = false
local Icons: IconModule | nil = nil

function Library:GetIcon(IconName: string): Icon?
    if not FetchIcons or not Icons then
        return nil
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    return if Success then Icon else nil
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    if IsCustomAssetIcon(IconName, true) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
        }
    elseif IsValidCustomIcon(IconName) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    return nil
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
        if key == "Parent" then
            continue
        end

        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        Instance[key] = value
    end

    if next(ThemeProperties) ~= nil then
        Library.Registry[Instance] = ThemeProperties
    end

    if Table.Parent ~= nil then
        Instance.Parent = Table.Parent
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Instance = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    FillInstance(Properties, Instance)
    return Instance
end

--// Icon Instances \\--
local IconTextProperties = { ImageColor3 = "TextColor3", ImageTransparency = "TextTransparency" }
local IconSharedProperties = { "Name", "AnchorPoint", "Position", "Size", "SizeConstraint", "LayoutOrder", "ZIndex", "Visible", "Rotation", "ImageColor3", "ImageTransparency" }

local function SetControlInk(label, disabled)
    local key = disabled and "DisabledColor" or "FontColor"
    label.TextColor3 = Library.Scheme[key]
    Library.Registry[label].TextColor3 = key
    label.TextTransparency = 0
end

local function IconProperties(ClassName: string, Properties: { [string]: any }): { [string]: any }
    if ClassName ~= "TextLabel" and ClassName ~= "TextButton" then
        return Properties
    end

    local Mapped: { [string]: any } = {}
    for Property, Value in Properties do
        Mapped[IconTextProperties[Property] or Property] = Value
    end

    return Mapped
end

local function IsFontIcon(Icon: Icon?): boolean
    return Icon ~= nil and Icon.FontFace ~= nil
end

local function ImageContent(Icon: Icon?): { [string]: any }
    return {
        Image = Icon and Icon.Url or "",
        ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
        ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
    }
end

local function SetIconProperties(Target: GuiObject, Properties: { [string]: any })
    FillInstance(IconProperties(Target.ClassName, Properties), Target)
end

local function TweenIcon(Target: GuiObject, Properties: { [string]: any }): Tween
    local Tween = Motion.create(Target, Library.TweenInfo, IconProperties(Target.ClassName, Properties))
    Tween:Play()

    return Tween
end

function Library:CreateIcon(Icon: Icon?, Properties: { [string]: any }?, IsButton: boolean?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local ClassName = (if IsFont then "Text" else "Image") .. (if IsButton then "Button" else "Label")

    local Merged: { [string]: any } = {
        BackgroundTransparency = 1,
        ImageColor3 = Color3.new(1, 1, 1),
    }

    if not IsFont then
        Merged.ScaleType = Enum.ScaleType.Fit
    end

    if Properties then
        for Property, Value in Properties do
            Merged[Property] = Value
        end
    end

    return Library:ApplyIcon(New(ClassName, IconProperties(ClassName, Merged)), Icon)
end

function Library:ApplyIcon(Target: GuiObject, Icon: Icon?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local IsText = Target:IsA("TextLabel") or Target:IsA("TextButton")

    if IsFont ~= IsText then
        local Theme = Library.Registry[Target] or {}
        local Properties: { [string]: any } = { Parent = Target.Parent }

        for _, Property in IconSharedProperties do
            local Source = if IsText then IconTextProperties[Property] or Property else Property
            Properties[Property] = if Theme[Source] ~= nil then Theme[Source] else (Target :: any)[Source]
        end

        local Replacement = Library:CreateIcon(Icon, Properties, Target:IsA("GuiButton"))
        Library:RemoveFromRegistry(Target)
        Target:Destroy()

        return Replacement
    end

    if IsFont and Icon then
        FillInstance({
            FontFace = Icon.FontFace,
            RichText = false,
            Text = Icon.Text,
            TextScaled = true,
        }, Target)

        if not Target:FindFirstChild("IconPadding") then
            New("UIPadding", {
                Name = "IconPadding",
                PaddingLeft = UDim.new(-0.5, -0.5),
                PaddingRight = UDim.new(-0.5, 0),
                Parent = Target,
            })
        end
    else
        FillInstance(ImageContent(Icon), Target)
    end

    return Target
end

--// DEPRECATED
function Library:ApplyLucideIcon(ImageGui: ImageLabel | ImageButton, Icon: Icon, Rotation: number?)
    warn("Obsidian:ApplyLucideIcon is deprecated, please use Obsidian:CreateIcon or Obsidian:ApplyIcon instead.")

    ImageGui.Rotation = Rotation or ImageGui.Rotation
    FillInstance(ImageContent(Icon), ImageGui)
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

local function SetAlwaysOnTop(Gui: ScreenGui, Enabled: boolean)
    if not Gui then
        return
    end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Gui, "OnTopOfCoreBlur", Enabled)
        elseif setscriptable then
            setscriptable(Gui, "OnTopOfCoreBlur", true)
            Gui.OnTopOfCoreBlur = Enabled
            setscriptable(Gui, "OnTopOfCoreBlur", false)
        end
    end)
end

local ScreenGui = New("ScreenGui", {
    Name = "Obsidian",
    DisplayOrder = 998,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

ScreenGui.DescendantRemoving:Connect(function(Instance)
    task.defer(function()
        if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
            return
        end

        Library:RemoveFromRegistry(Instance)
    end)
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Floats and Overlays
local Floats = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 10,
    Active = false,
    Parent = ScreenGui,
})

local Overlay = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 20,
    Active = false,
    Parent = ScreenGui,
})

Library.Floats = Floats
Library.Overlay = Overlay

--// Efeitos animados \\--
Library.FX = { items = {}, clock = 0 }

function Library.FX.add(object, update, always)
    Library.FX.items[object] = { update = update, always = always }
end

function Library.FX.spin(stroke, speed, always)
    local gradient = New("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.35, 0.8),
            NumberSequenceKeypoint.new(0.65, 0.8), NumberSequenceKeypoint.new(1, 0),
        }),
        Parent = stroke,
    })
    Library.FX.add(gradient, function(t) gradient.Rotation = (t * speed) % 360 end, always)
end

function Library.FX.slide(object, middle, speed)
    local function sequence()
        local color = if typeof(middle) == "function" then middle() else middle
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.5, color),
            ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
        })
    end
    local gradient = New("UIGradient", { Color = sequence(), Parent = object })
    Library:AddToRegistry(gradient, { Color = sequence })
    Library.FX.add(gradient, function(t) gradient.Offset = Vector2.new((t * speed) % 2 - 1, 0) end)
end

function Library.FX.pop(object, from)
    if Library.Unloaded or Library.Animations.Enabled == false then return end
    local scale = object:FindFirstChild("PopScale") or New("UIScale", { Name = "PopScale", Parent = object })
    scale.Scale = from or 0.6
    TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- notificacoes vivas: fundo suave em movimento, borda girando e titulo brilhando
function Library.FX.notify(card, stroke, title)
    local scheme = Library.Scheme
    local base, accent = scheme.MainColor, scheme.AccentColor
    local blue = Color3.fromRGB(45, 110, 190)

    Library:RemoveFromRegistry(card) -- o degrade passa a controlar a cor
    card.BackgroundColor3 = Color3.new(1, 1, 1)
    local back = New("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, base),
            ColorSequenceKeypoint.new(0.3, base:Lerp(accent, 0.3)),
            ColorSequenceKeypoint.new(0.55, base),
            ColorSequenceKeypoint.new(0.8, base:Lerp(blue, 0.35)),
            ColorSequenceKeypoint.new(1, base),
        }),
        Parent = card,
    })
    Library.FX.add(back, function(t)
        back.Offset = Vector2.new(math.sin(t * 0.9) * 0.45, 0)
        back.Rotation = 15 + math.sin(t * 0.5) * 20
    end, true)

    if stroke then
        Library:RemoveFromRegistry(stroke)
        stroke.Color = accent
        Library.FX.spin(stroke, 80, true)
    end

    if title then
        local shine = New("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(0.5, accent),
                ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
            }),
            Parent = title,
        })
        Library.FX.add(shine, function(t)
            shine.Offset = Vector2.new((t * 0.6) % 2 - 1, 0)
        end, true)
    end
end

function Library.FX.ripple(button)
    Library:GiveSignal(button.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        if Library.Unloaded or Library.Animations.Enabled == false then return end

        local clip = New("Frame", {
            BackgroundTransparency = 1, ClipsDescendants = true,
            Size = UDim2.fromScale(1, 1), ZIndex = button.ZIndex + 1, Parent = button,
        })
        local x = (input.Position.X - button.AbsolutePosition.X) / Library.DPIScale
        local y = (input.Position.Y - button.AbsolutePosition.Y) / Library.DPIScale
        local circle = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
            BackgroundColor3 = "AccentColor", BackgroundTransparency = 0.55,
            ZIndex = clip.ZIndex, Parent = clip,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = circle })
        local size = button.AbsoluteSize.X / Library.DPIScale * 2.2
        local tween = TweenService:Create(circle, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
            Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
        })
        tween.Completed:Once(function() clip:Destroy() end)
        tween:Play()
    end))
end

Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
    if Library.Unloaded or Library.Animations.Enabled == false or Library.LowMode then return end
    Library.FX.clock += dt
    Library.FX.wait = (Library.FX.wait or 0) + dt
    if Library.FX.wait < 1 / 31 then return end
    dt, Library.FX.wait = Library.FX.wait, 0
    for object, item in Library.FX.items do
        if not object.Parent then
            Library.FX.items[object] = nil
        elseif item.always or Library.Toggled then
            item.update(Library.FX.clock, dt)
        end
    end
end))

--// Cursor
local Cursor
local CursorCross
local InnerCross = {}
local CursorCustomImage
do
    Cursor = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(1, 1),
        Visible = false,
        ZIndex = 11000,
        Parent = ScreenGui,
    })

    CursorCross = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(11, 11),
        Parent = Cursor,
    })

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 0, 3),
        ZIndex = 1,
        Parent = CursorCross,
    })
    table.insert(InnerCross, New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -2, 0, 1),
        ZIndex = 2,
        Parent = CursorCross,
    }))

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 3, 1, 0),
        ZIndex = 1,
        Parent = CursorCross,
    })
    table.insert(InnerCross, New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 1, 1, -2),
        ZIndex = 2,
        Parent = CursorCross,
    }))

    CursorCustomImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20),
        ZIndex = 3,
        Visible = false,
        Parent = Cursor,
    })
end

local function RestoreMouseIcon()
    pcall(function()
        RunService:UnbindFromRenderStep(Library.ShowCursorBinding)
        RunService.RenderStepped:Wait()
    end)

    UserInputService.MouseIconEnabled = Library.OriginalMouseIconEnabled
    if Cursor then Cursor.Visible = false end
end

--// Notification \\--
local NotificationArea
local NotifyOrder = {}
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        ZIndex = 200,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Icons \\--
local CheckIcon, ArrowIcon, ResizeIcon, KeyIcon, MoveIcon, PopOutIcon, CloseIcon, SettingsIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
    PopOutIcon = Library:GetIcon("square-arrow-down-left")
    CloseIcon = Library:GetIcon("x")
    SettingsIcon = Library:GetIcon("settings")
end

local OnlineFetchIcons, OnlineIcons = pcall(function()
    return (loadstring(
        game:HttpGet("https://raw.githubusercontent.com/notpoiu/Molto/refs/heads/main/source.lua")
    ) :: () -> IconModule)()
end)
do
    if OnlineFetchIcons and OnlineIcons then
        OnlineIcons.SetProvider("lucide")
        Library:SetIconModule(OnlineIcons)
    else
        OnlineFetchIcons, OnlineIcons = pcall(function()
            return (loadstring(
                game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua")
            ) :: () -> IconModule)()
        end)

        if OnlineFetchIcons and OnlineIcons then
            Library:SetIconModule(OnlineIcons)
        end
    end
end

CheckIcon = CheckIcon or Library:GetCustomIcon(CustomImageManager.GetAsset("CheckIcon"))

--// Lib Functions \\--
Library.Cursor = {}

function Library.Cursor:ResetCross()
    for _, Inner in InnerCross do
        Library.Registry[Inner].BackgroundColor3 = "WhiteColor"
        Inner.BackgroundColor3 = Library.Scheme.WhiteColor
    end
end

function Library.Cursor:ResetIcon()
    CursorCross.Visible = true
    CursorCustomImage.Visible = false
    CursorCustomImage.Size = UDim2.fromOffset(20, 20)
    SetIconProperties(CursorCustomImage, { ImageColor3 = Color3.new(1, 1, 1) })
end

function Library.Cursor:ResetCursor()
    Library.Cursor:ResetCross()
    Library.Cursor:ResetIcon()
end

function Library.Cursor:ChangeCrossColor(Color: Color3)
    assert(typeof(Color) == "Color3", "Color3 expected.")
    for _, Inner in InnerCross do
        Inner.BackgroundColor3 = Color
        Library.Registry[Inner].BackgroundColor3 = nil
    end
end

function Library.Cursor:ChangeIcon(ImageId: string)
    if not ImageId or ImageId == "" then
        Library.Cursor:ResetIcon()
        return
    end

    local Icon = Library:GetCustomIcon(ImageId)
    assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

    CursorCross.Visible = false
    CursorCustomImage = Library:ApplyIcon(CursorCustomImage, Icon)
    CursorCustomImage.Visible = true
end

function Library.Cursor:ChangeIconColor(Color: Color3)
    assert(typeof(Color) == "Color3", "Color3 expected.")
    SetIconProperties(CursorCustomImage, { ImageColor3 = Color })
end

function Library.Cursor:ChangeIconSize(Size: UDim2)
    assert(typeof(Size) == "UDim2", "UDim2 expected.")
    CursorCustomImage.Size = Size
end

--// DEPRECATED
function Library:ChangeCursorCrossColor(Color: Color3)
    warn("Obsidian:ChangeCursorCrossColor is deprecated, please use Obsidian.Cursor:ChangeCrossColor instead.")
    Library.Cursor:ChangeCrossColor(Color)
end

--// DEPRECATED
function Library:ResetCursorCross()
    warn("Obsidian:ResetCursorCross is deprecated, please use Obsidian.Cursor:ResetCross instead.")
    Library.Cursor:ResetCross()
end

--// DEPRECATED
function Library:ChangeCursorIcon(ImageId: string)
    warn("Obsidian:ChangeCursorIcon is deprecated, please use Obsidian.Cursor:ChangeIcon instead.")
    Library.Cursor:ChangeIcon(ImageId)
end

--// DEPRECATED
function Library:ChangeCursorIconColor(Color: Color3)
    warn("Obsidian:ChangeCursorIconColor is deprecated, please use Obsidian.Cursor:ChangeIconColor instead.")
    Library.Cursor:ChangeIconColor(Color)
end

--// DEPRECATED
function Library:ChangeCursorIconSize(Size: UDim2)
    warn("Obsidian:ChangeCursorIconSize is deprecated, please use Obsidian.Cursor:ChangeIconSize instead.")
    Library.Cursor:ChangeIconSize(Size)
end

--// DEPRECATED
function Library:ResetCursorIcon()
    warn("Obsidian:ResetCursorIcon is deprecated, please use Obsidian.Cursor:ResetIcon instead.")
    Library.Cursor:ResetIcon()
end

--// Colors \\--
function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    if Color == Library.Scheme.MainColor then
        return Library.Scheme.HoverColor
    end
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
    local Scale = Library.DPIScale
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = Font
    Params.Size = Size * Scale
    if Width then
        Params.Width = Width * Scale
    else
        Params.Width = workspace.CurrentCamera.ViewportSize.X - 32
    end

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return math.ceil(Bounds.X / Scale), math.ceil(Bounds.Y / Scale)
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject, Frame: GuiObject)
    local GuiPos = Frame.AbsolutePosition
    local GuiSize = Frame.AbsoluteSize

    local FramePos = ParentFrame.AbsolutePosition
    local FrameSize = ParentFrame.AbsoluteSize

    return GuiPos.X >= FramePos.X
        and GuiPos.X + GuiSize.X <= FramePos.X + FrameSize.X
        and GuiPos.Y >= FramePos.Y
        and GuiPos.Y + GuiSize.Y <= FramePos.Y + FrameSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError and Library.Notify then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function GetOverlappingDraggable(UI: GuiObject, TargetPos: Vector2?)
    local Pos1 = TargetPos or UI.AbsolutePosition
    local Size1 = UI.AbsoluteSize

    for _, Other in ipairs(Library.DraggableElements) do
        if Other == UI or not Other.Visible or not Other.Parent then
            continue
        end

        local Pos2 = Other.AbsolutePosition
        local Size2 = Other.AbsoluteSize

        if Pos1.X < Pos2.X + Size2.X and
            Pos1.X + Size1.X > Pos2.X and
            Pos1.Y < Pos2.Y + Size2.Y and
            Pos1.Y + Size1.Y > Pos2.Y then
            return Other
        end
    end

    return nil
end

function GetNonOverlappingPosition(UI: GuiObject, StartPos: UDim2?)
    local ScreenSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)) - Vector2.new(100, 100)
    local Start = StartPos and Vector2.new(StartPos.X.Offset, StartPos.Y.Offset) or Vector2.new(6, 6)
    local Padding = 6

    local CurrentX = Start.X
    local CurrentY = Start.Y

    local Size = UI.AbsoluteSize
    if Size.X == 0 and Size.Y == 0 then
        RunService.RenderStepped:Wait()
        Size = UI.AbsoluteSize
    end

    if Size.X == 0 then Size = Vector2.new(150, 40) end

    local MaxXInColumn = Size.X

    while true do
        local Obstacle = GetOverlappingDraggable(UI, Vector2.new(CurrentX, CurrentY))
        if not Obstacle then
            break
        end

        if Obstacle.AbsoluteSize.X > MaxXInColumn then
            MaxXInColumn = Obstacle.AbsoluteSize.X
        end

        local NextY = Obstacle.AbsolutePosition.Y + Obstacle.AbsoluteSize.Y + Padding
        if NextY + Size.Y > ScreenSize.Y - Padding then
            local NextX = CurrentX + MaxXInColumn + Padding

            if NextX + Size.X > ScreenSize.X - Padding then
                break
            end

            CurrentY = Start.Y
            CurrentX = NextX
            MaxXInColumn = Size.X
        else
            CurrentY = NextY
        end
    end

    return UDim2.fromOffset(CurrentX, CurrentY)
end

function PositionDraggable(UI: GuiObject, StartPos: UDim2?)
    UI.Position = GetNonOverlappingPosition(UI, StartPos)
end

--// Window Snapping \\--
local function GetCoreGuiInset(): (Vector2, Vector2)
    local Success, TopLeft, BottomRight = pcall(function()
        return GuiService:GetGuiInset()
    end)

    if Success and TopLeft and BottomRight then
        return TopLeft, BottomRight
    end

    return Vector2.zero, Vector2.zero
end

local function GetSnapEdges(ElemSize: Vector2, ViewportSize: Vector2, Margin: number, AvoidCoreGui: boolean)
    local SafeMin, SafeMax = Vector2.zero, ViewportSize

    if AvoidCoreGui then
        local TopLeftInset, BottomRightInset = GetCoreGuiInset()
        SafeMin = TopLeftInset
        SafeMax = ViewportSize - BottomRightInset
    end

    local TargetsX = {
        LeftEdge = SafeMin.X + Margin,
        Center = SafeMin.X + (SafeMax.X - SafeMin.X - ElemSize.X) / 2,
        RightEdge = SafeMax.X - ElemSize.X - Margin,
    }
    local TargetsY = {
        TopEdge = SafeMin.Y + Margin,
        Center = SafeMin.Y + (SafeMax.Y - SafeMin.Y - ElemSize.Y) / 2,
        BottomEdge = SafeMax.Y - ElemSize.Y - Margin,
    }

    return TargetsX, TargetsY
end

local function GetClosestSnapTarget(Value: number, Targets: { [string]: number }, Distance: number): (number?, string?)
    local ClosestName, ClosestValue, ClosestDist = nil, nil, Distance

    for Name, Target in Targets do
        local Dist = math.abs(Value - Target)
        if Dist <= ClosestDist then
            ClosestDist = Dist
            ClosestName = Name
            ClosestValue = Target
        end
    end

    return ClosestValue, ClosestName
end

local function GetSnapGuideOffset(Name: string, SnappedValue: number, ElemDimension: number): number
    if Name == "RightEdge" or Name == "BottomEdge" then
        return SnappedValue + ElemDimension
    elseif Name == "Center" then
        return SnappedValue + ElemDimension / 2
    end

    return SnappedValue -- LeftEdge / TopEdge
end

function Library:MakeDraggable(
    UI: GuiObject,
    DragFrame: GuiObject,
    IgnoreToggled: boolean?,
    IsMainWindow: boolean?,
    SnapConfig: { Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean? }?
)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    local SnapGuideX, SnapGuideY
    local dragTween

    local function GetSnapGuides()
        if not SnapGuideX then
            SnapGuideX = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.new(0, 2, 1, 0),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        if not SnapGuideY then
            SnapGuideY = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        return SnapGuideX, SnapGuideY
    end

    local function HideSnapGuides()
        if SnapGuideX then SnapGuideX.Visible = false end
        if SnapGuideY then SnapGuideY.Visible = false end
    end

    local function StopDragTween()
        if dragTween then
            dragTween:Cancel()
            dragTween = nil
        end
    end

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StopDragTween()

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            HideSnapGuides()
            StopDragTween()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            HideSnapGuides()
            StopDragTween()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            local NewX = FramePos.X.Offset + Delta.X
            local NewY = FramePos.Y.Offset + Delta.Y

            if SnapConfig and SnapConfig.Enabled then
                local ViewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local Distance = SnapConfig.Distance or 28
                local Margin = SnapConfig.Margin or 8

                local AbsX = FramePos.X.Scale * ViewportSize.X + NewX
                local AbsY = FramePos.Y.Scale * ViewportSize.Y + NewY

                local ElemSize = UI.AbsoluteSize
                local TargetsX, TargetsY = GetSnapEdges(ElemSize, ViewportSize, Margin, SnapConfig.AvoidCoreGui ~= false)
                local SnappedX, SnappedXName = GetClosestSnapTarget(AbsX, TargetsX, Distance)
                local SnappedY, SnappedYName = GetClosestSnapTarget(AbsY, TargetsY, Distance)

                if SnappedX then
                    NewX = SnappedX - FramePos.X.Scale * ViewportSize.X
                end
                if SnappedY then
                    NewY = SnappedY - FramePos.Y.Scale * ViewportSize.Y
                end

                local GuideX, GuideY = GetSnapGuides()
                GuideX.Visible = SnappedX ~= nil
                if SnappedX then
                    GuideX.Position = UDim2.fromOffset(GetSnapGuideOffset(SnappedXName, SnappedX, ElemSize.X), 0)
                end

                GuideY.Visible = SnappedY ~= nil
                if SnappedY then
                    GuideY.Position = UDim2.fromOffset(0, GetSnapGuideOffset(SnappedYName, SnappedY, ElemSize.Y))
                end
            end

            -- Deslizamento suave (inércia)
            local targetPos = UDim2.new(FramePos.X.Scale, NewX, FramePos.Y.Scale, NewY)
            StopDragTween()
            dragTween = TweenService:Create(UI, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = targetPos,
            })
            dragTween:Play()
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        StopDragTween()

        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        if SnapGuideX then SnapGuideX:Destroy() end
        if SnapGuideY then SnapGuideY:Destroy() end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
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

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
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
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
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
        LayoutOrder = Info.LayoutOrder or 0,
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = Style.Stroke,
        Transparency = 1,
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

--// Animations \\--
local ActiveTabTweens = setmetatable({}, { __mode = "k" })

function Library:PlayTabAnimation(Tab, Showing: boolean, OnComplete: (() -> ())?, PreviousTab: any?)
    if type(Tab) ~= "table" or not Tab.Container then
        if OnComplete then
            OnComplete()
        end

        return
    end

    local TabContainer = Tab.Container :: Frame
    local Existing = ActiveTabTweens[TabContainer]
    if Existing then
        StopTween(Existing, true)
        ActiveTabTweens[TabContainer] = nil
    end

    local BaseZIndex = TabContainer.ZIndex
    if not (Motion.enabled() and Library.Animations.TabSwitch) then
        TabContainer.Visible = Showing
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end

        return
    end

    if Showing then
        local TweenInfo = Library.TabTransitionInfo
            or TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local Offset = Library.TabSwipeOffset or Style.Travel
        local SwipeFrom = string.lower(Library.TabSwipeFrom or "bottom")
        local StartPosition
        local StartingPositions = {
            Left = UDim2.fromOffset(-Offset, 0),
            Right = UDim2.fromOffset(Offset, 0),
            Top = UDim2.fromOffset(0, -Offset),
            Bottom = UDim2.fromOffset(0, Offset),
        }

        PreviousTab = PreviousTab or Library.PreviousTab
        if SwipeFrom == "auto" and PreviousTab then
            local CurrentOrder = Tab.Button.LayoutOrder
            local PreviousOrder = PreviousTab.Button.LayoutOrder
            if CurrentOrder and PreviousOrder and Tab.IsSubTab then
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Right or StartingPositions.Left
            elseif CurrentOrder and PreviousOrder then -- this may be unnecessary but oh well
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Top or StartingPositions.Bottom -- bigger order means its under the current button
            else
                StartPosition = StartingPositions.Bottom
            end
        elseif SwipeFrom == "left" then
            StartPosition = StartingPositions.Left
        elseif SwipeFrom == "top" then
            StartPosition = StartingPositions.Top
        elseif SwipeFrom == "right" then
            StartPosition = StartingPositions.Right
        else -- bottom (Default)
            StartPosition = StartingPositions.Bottom
        end

        TabContainer.Position = StartPosition
        TabContainer.Visible = true

        local Tween = Motion.create(TabContainer, TweenInfo, {
            Position = UDim2.fromScale(0, 0)
        })

        ActiveTabTweens[TabContainer] = Tween
        Tween:Play()

        local Connection; Connection = Tween.Completed:Connect(function(PlaybackState)
            if Connection then
                Connection:Disconnect()
            end

            if ActiveTabTweens[TabContainer] == Tween then
                ActiveTabTweens[TabContainer] = nil
            end

            if PlaybackState == Enum.PlaybackState.Cancelled then
                return
            end

            TabContainer.ZIndex = BaseZIndex
            if OnComplete then
                OnComplete()
            end
        end)
    else
        TabContainer.Visible = false
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
    end
end

--// Pop Out \\--
function Library:MakeBoxPopOut(Box: any, Options: {
    Enabled: boolean?,
    Header: GuiObject?,
    Children: (() -> { GuiObject })?,
    Before: (() -> ())?,
    After: (() -> ())?,
    MaxPopOutHeight: number?,
    PopOutWidth: number?,
})
    Box.PoppedOut = false
    Box.PopOutEnabled = Options.Enabled ~= false
    Box.PopOutFloat = nil
    Box.PopOutPlaceholder = nil
    Box.PopOutMaxHeight = if typeof(Options.MaxPopOutHeight) == "number" then Options.MaxPopOutHeight else nil
    Box.PopOutWidth = if typeof(Options.PopOutWidth) == "number" then Options.PopOutWidth else nil

    if not Box.PopOutEnabled then
        function Box:SetPoppedOut(_Value: boolean, _SetPoppedOut: UDim2) end
        function Box:TogglePoppedOut() end
        function Box:RefreshPopOutPlaceholder() end
        function Box:SetMaxPopOutHeight(_Height: number?) end
        function Box:SetPopOutWidth(_Width: number?) end
        return
    end

    local BoxHolder = Box.BoxHolder
    local Holder = Box.Holder
    local Header = Options.Header

    local Placeholder
    local PlaceholderHeader
    local Float
    local FloatScale

    local HandledChildren: { GuiObject } = {}
    local OriginalParents: { [GuiObject]: Instance? } = {}
    local OriginalLayoutOrders: { [GuiObject]: number } = {}

    local DragState: "Idle" | "Holding" | "Dragging" = "Idle"
    local DragInput: InputObject?
    local PressMouse: Vector2?

    local DragStartPos: UDim2?
    local DragChanged: RBXScriptConnection?
    local DragDidMove = false

    --// UI Handler
    local function GetPopOutWidth(): number
        if typeof(Box.PopOutWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutWidth + 0.5))
        end

        if typeof(Box.PopOutDockedWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutDockedWidth + 0.5))
        end

        local Width = Holder.AbsoluteSize.X / Library.DPIScale
        if Width < 50 then
            Width = 200
        end

        return math.max(50, math.floor(Width + 0.5))
    end

    local function ApplyPopOutWidth()
        if not (Box.PoppedOut and Float) then
            return
        end

        Float.Size = UDim2.fromOffset(GetPopOutWidth(), Float.Size.Y.Offset)
        if Box.Resize then
            Box:Resize()
        end
    end

    local function RaiseFloat()
        if not Float or not Floats then
            return
        end

        local MaxZ = Float.ZIndex
        for _, Child in Floats:GetChildren() do
            if Child:IsA("GuiObject") and Child ~= Float then
                MaxZ = math.max(MaxZ, Child.ZIndex)
            end
        end

        Float.ZIndex = MaxZ + 1
        if Float.Parent == Floats then
            Float.Parent = Overlay
        end
        Float.Parent = Floats
    end

    local function CreatePlaceholder()
        local Frame = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.12,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = BoxHolder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Frame,
            })
        )
        Library:AddOutline(Frame)

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Frame
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)

        if PopOutIcon then
            local PlaceholderDockIcon = Library:CreateIcon(PopOutIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "WhiteColor",
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                ZIndex = PlaceholderHeader.ZIndex + 1,
                Parent = Frame,
            }, true)
            PlaceholderDockIcon.MouseButton1Click:Connect(function()
                Box:SetPoppedOut(false)
            end)
        end

        return Frame
    end

    function Box:RefreshPopOutPlaceholder()
        if not Box.PoppedOut or not Placeholder or not Header then
            return
        end

        if PlaceholderHeader then
            PlaceholderHeader:Destroy()
            PlaceholderHeader = nil
        end

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Placeholder
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)
    end

    function Box:SetPoppedOut(Value: boolean, FloatPosition: UDim2?)
        if not Box.PopOutEnabled or Box.Destroyed then
            return
        end

        Value = Value == true
        if Box.PoppedOut == Value then
            if Value and FloatPosition and Float then
                Float.Position = FloatPosition
            end
            return
        end

        if Value then
            if Options.Before then
                Options.Before()
            end

            local BoxChildren = if Options.Children then Options.Children() else { Holder }
            HandledChildren = {}

            table.clear(OriginalParents)
            table.clear(OriginalLayoutOrders)

            for _, Child in BoxChildren do
                if not Child or not Child.Parent then
                    continue
                end

                table.insert(HandledChildren, Child)
                OriginalParents[Child] = Child.Parent
                OriginalLayoutOrders[Child] = Child.LayoutOrder
            end

            if #HandledChildren == 0 then
                return
            end

            local DockedWidth = Holder.AbsoluteSize.X / Library.DPIScale
            if DockedWidth < 50 then
                DockedWidth = 200
            end
            Box.PopOutDockedWidth = math.max(50, math.floor(DockedWidth + 0.5))

            local Width = GetPopOutWidth()

            local AbsolutePosition = Holder.AbsolutePosition
            Placeholder = CreatePlaceholder()
            Box.PopOutPlaceholder = Placeholder

            Float = New("Frame", {
                Active = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = FloatPosition or UDim2.fromOffset(
                    AbsolutePosition.X / Library.DPIScale,
                    AbsolutePosition.Y / Library.DPIScale
                ),
                Size = UDim2.fromOffset(Width, 0),
                ZIndex = 1,
                Parent = Floats,
            })
            FloatScale = New("UIScale", {
                Parent = Float,
            })
            table.insert(Library.Scales, FloatScale)
            FloatScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[FloatScale]) or 0)

            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = Float,
            })

            for _, Child in HandledChildren do
                Child.Parent = Float
            end

            if not table.find(Library.DraggableElements, Float) then
                table.insert(Library.DraggableElements, Float)
            end

            Box.PopOutFloat = Float
            Box.PoppedOut = true
            SyncPopOutVisibility(Box)
            RaiseFloat()

            Float:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                Box:Resize()
            end)

            if Options.After then
                Options.After()
            end

            return
        end

        if Float then
            local DraggableIndex = table.find(Library.DraggableElements, Float)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end
        end

        if FloatScale then
            local ScaleIndex = table.find(Library.Scales, FloatScale)
            if ScaleIndex then
                table.remove(Library.Scales, ScaleIndex)
            end

            FloatScale = nil
        end

        for _, Child in HandledChildren do
            if not Child or not Child.Parent then
                continue
            end

            Child.Parent = OriginalParents[Child] or BoxHolder
            Child.LayoutOrder = OriginalLayoutOrders[Child] or 0
        end

        if Placeholder then
            Placeholder:Destroy()
            Placeholder = nil
        end

        PlaceholderHeader = nil

        if Float then
            Float:Destroy()
            Float = nil
        end

        Box.PopOutFloat = nil
        Box.PopOutPlaceholder = nil
        Box.PopOutDockedWidth = nil
        Box.PoppedOut = false

        table.clear(HandledChildren)
        table.clear(OriginalParents)
        table.clear(OriginalLayoutOrders)

        if Options.After then
            Options.After()
        end
    end

    function Box:TogglePoppedOut()
        Box:SetPoppedOut(not Box.PoppedOut)
    end

    function Box:SetMaxPopOutHeight(Height: number?)
        if Height ~= nil then
            assert(typeof(Height) == "number", "Height must be a number or nil")
            assert(Height >= 0, "Height must be higher than 0")
        end

        Box.PopOutMaxHeight = Height
        if Box.PoppedOut and Box.Resize then
            Box:Resize()
        end
    end

    function Box:SetPopOutWidth(Width: number?)
        if Width ~= nil then
            assert(typeof(Width) == "number", "Width must be a number or nil")
            assert(Width >= 0, "Width must be higher than 0")
        end

        Box.PopOutWidth = Width
        ApplyPopOutWidth()
    end

    --// Drag Handler
    local function StopDrag()
        if DragState == "Idle" then
            return
        end

        local WasDragging = DragState == "Dragging"
        local DidMove = DragDidMove
        DragState = "Idle"
        DragInput = nil
        PressMouse = nil
        DragStartPos = nil
        DragDidMove = false

        if DragChanged and DragChanged.Connected then
            DragChanged:Disconnect()
            DragChanged = nil
        end

        if not WasDragging or not Box.PoppedOut or not Float then
            return
        end

        local FloatCenter = Float.AbsolutePosition + (Float.AbsoluteSize * 0.5)
        local NearPlaceholder = false
        if Library.Toggled and Placeholder and Placeholder.Parent then
            local PlaceholderCenter = Placeholder.AbsolutePosition + (Placeholder.AbsoluteSize * 0.5)
            NearPlaceholder = (FloatCenter - PlaceholderCenter).Magnitude <= Library.PopOutSnapDistance
        end

        if NearPlaceholder or (DidMove and not IsScreenPointOutsideMain(FloatCenter)) then
            Box:SetPoppedOut(false)
        end
    end

    local function BeginDrag(Input: InputObject)
        if DragState ~= "Idle" or Box.Destroyed or not (ScreenGui and ScreenGui.Parent) then
            return
        end

        local Point = Vector2.new(Input.Position.X, Input.Position.Y)
        local Top = GetTopFloatAt(Point)
        if Box.PoppedOut then
            if not Float or Top ~= Float then
                return
            end
        elseif Top ~= nil and not Header:IsDescendantOf(Top) then
            return
        end

        DragState = "Holding"
        DragInput = Input
        PressMouse = Vector2.new(Input.Position.X, Input.Position.Y)
        DragStartPos = nil
        DragDidMove = false

        if Box.PoppedOut and Float then
            RaiseFloat()
        end

        DragChanged = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                StopDrag()
            end
        end)

        task.delay(Library.PopOutHoldTime, function()
            if (DragState :: any) ~= "Holding" or DragInput ~= Input then
                return
            end

            DragState = "Dragging"
            if Box.PoppedOut and Float then
                RaiseFloat()
                DragStartPos = Float.Position
            end
        end)
    end

    local function UpdateDrag(Input: InputObject)
        if DragState ~= "Dragging" or not PressMouse then
            return
        end
        if not (ScreenGui and ScreenGui.Parent) then
            StopDrag()
            return
        end

        local MousePosition = Vector2.new(Input.Position.X, Input.Position.Y)
        local Delta = MousePosition - PressMouse

        if not Box.PoppedOut then
            if Delta.Magnitude < Library.PopOutDragThreshold then
                return
            end

            Box:SetPoppedOut(true)
            if not Float then
                return
            end

            RaiseFloat()
            DragStartPos = Float.Position
            DragDidMove = true
        elseif Delta.Magnitude >= Library.PopOutDragThreshold then
            DragDidMove = true
        end

        if Float and DragStartPos then
            Float.Position = UDim2.new(
                DragStartPos.X.Scale,
                DragStartPos.X.Offset + Delta.X,
                DragStartPos.Y.Scale,
                DragStartPos.Y.Offset + Delta.Y
            )
        end
    end

    local function BindDragSource(Gui: GuiObject)
        Library:GiveSignal(Gui.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                BeginDrag(Input)
            end
        end))
    end

    BindDragSource(Header)
    for _, Descendant in Header:QueryDescendants("GuiObject:not(ImageButton)") do
        BindDragSource(Descendant)
    end

    Library:GiveSignal(Header.DescendantAdded:Connect(function(Descendant)
        if Descendant:IsA("GuiObject") and not Descendant:IsA("ImageButton") then
            BindDragSource(Descendant)
        end
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if IsHoverInput(Input) then
            UpdateDrag(Input)
        end
    end))
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Obsidian:MakeOutline is deprecated, please use Obsidian:AddOutline instead.")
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

function Library:AddDraggableLabel(...)
    local Params = select(1, ...)
    local Text
    local Icon
    local IconPosition = "left"

    if typeof(Params) == "table" then
        Text = Params.Text
        Icon = Params.Icon
        IconPosition = Params.IconPosition or "left"
    elseif typeof(Params) == "string" then
        Text = Params
        Icon = select(2, ...)
        IconPosition = select(3, ...) or "left"
    end

    if typeof(IconPosition) ~= "string" then
        IconPosition = "left"
    end

    IconPosition = string.lower(IconPosition)
    assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

    local DraggableLabel = {
        Connections = {},
        Destroyed = false
    }

    local IconImage
    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = Style.Caption,
        ZIndex = 1,
        Parent = Floats,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )

    local Padding = New("UIPadding", {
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

    function DraggableLabel:SetText(Text: string)
        Label.Text = Text
    end

    function DraggableLabel:SetIcon(NewIcon: string)
        Icon = NewIcon

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        if IsNotEmpty then
            local CustomIcon = Library:GetCustomIcon(Icon)
            assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            IconImage = if IconImage then Library:ApplyIcon(IconImage, CustomIcon) else Library:CreateIcon(CustomIcon, {
                ImageColor3 = "FontColor",
                Size = UDim2.fromOffset(16, 16),
                ZIndex = 2,
                Parent = Label,
            })
        end

        if IconImage then IconImage.Visible = IsNotEmpty end
        DraggableLabel:SetIconPosition(IconPosition)
    end

    function DraggableLabel:SetIconPosition(NewPosition: string)
        IconPosition = string.lower(NewPosition)
        assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        Padding.PaddingLeft = UDim.new(0, (IsNotEmpty and IconPosition == "left") and 34 or 12)
        Padding.PaddingRight = UDim.new(0, (IsNotEmpty and IconPosition == "right") and 34 or 12)

        if IconImage then
            if IconPosition == "left" then
                IconImage.AnchorPoint = Vector2.new(0, 0.5)
                IconImage.Position = UDim2.new(0, -22, 0.5, 0)
            else
                IconImage.AnchorPoint = Vector2.new(1, 0.5)
                IconImage.Position = UDim2.new(1, 22, 0.5, 0)
            end
        end
    end

    function DraggableLabel:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    DraggableLabel:SetIcon(Icon)
    DraggableLabel.Label = Label

    if not table.find(Library.DraggableElements, Label) then
        table.insert(Library.DraggableElements, Label)
    end

    PositionDraggable(Label, Label.Position)

    function DraggableLabel:Destroy()
        DraggableLabel.Destroyed = true

        if DraggableLabel.Connections then
            for _, connection in DraggableLabel.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Label)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Label then
            Label:Destroy()
        end
    end

    return DraggableLabel
end

function Library:AddDraggableButton(...)
    local Params = select(1, ...)

    local Text
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Text = Params.Text
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" then
        Text = Params
        Func = select(2, ...)
        ExcludeScaling = select(3, ...)
        ExcludeDragging = select(4, ...)
    end

    local DraggableButton = {
        Connections = {},
        Destroyed = false
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = Style.Heading,
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableButton)
    end)

    function DraggableButton:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableButton:SetText(Text)
    DraggableButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    function DraggableButton:Destroy()
        DraggableButton.Destroyed = true

        if DraggableButton.Connections then
            for _, connection in DraggableButton.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Button)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    return DraggableButton
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local DividerLine = Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = Style.Caption,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    local LabelPadding = New("UIPadding", {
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
    FillDirection = Enum.FillDirection.Vertical,
    HorizontalAlignment = Enum.HorizontalAlignment.Left,
    SortOrder = Enum.SortOrder.LayoutOrder,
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

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    PositionDraggable(Holder, Holder.Position)

    return Holder, Container, Label, DividerLine, LabelPadding
end

function Library:AddDraggableImageButton(...)
    local Params = select(1, ...)

    local Icon
    local IconSize
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Icon = Params.Icon
        IconSize = Params.IconSize or 24
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" or typeof(Params) == "number" then
        Icon = Params
        IconSize = select(2, ...)
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end

    local DraggableImageButton = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(IconSize + 12, IconSize + 12),
        Text = "",
        ZIndex = 1,
        Parent = Floats,
    })

    local IconImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(IconSize, IconSize),
        ImageColor3 = "FontColor",
        ZIndex = 2,
        Parent = Button,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableImageButton)
    end)

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        IconImage = Library:ApplyIcon(IconImage, CustomIcon)
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    return DraggableImageButton
end

--// Watermark
do
    local label = Library:AddDraggableLabel("")
    local custom: string?
    local connection: RBXScriptConnection?
    FillInstance({ FontFace = "Mono", TextSize = Style.Small }, label.Label)
    label:SetVisible(false)

    local function stop()
        if connection then
            connection:Disconnect()
            connection = nil
        end
    end
    table.insert(Library.UnloadSignals, stop)

    function Library:SetWatermark(Text: string)
        stop()
        custom = Text
        label:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        stop()
        label:SetVisible(Visible)
        if not Visible or custom or Library.Unloaded then
            return
        end

        local frames, elapsed = 0, 0
        label:SetText("Basalt")
        connection = RunService.RenderStepped:Connect(function(dt)
            frames += 1
            elapsed += dt
            if elapsed < 1 then
                return
            end
            local ok, ping = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
            local latency = if ok then string.format("%.0f ms", ping * 1000) else "— ms"
            label:SetText(
                string.format("Basalt   /   %.0f FPS   /   %s   /   %s", frames / elapsed, latency, os.date("%H:%M:%S"))
            )
            frames, elapsed = 0, 0
        end)
    end
end

--// Context Menu \\--
local CurrentMenu

local function CloseMenus(Until: any?, ShouldClose: ((Menu: any) -> boolean)?)
    local Closed = {}

    while CurrentMenu and CurrentMenu ~= Until and not Closed[CurrentMenu] do
        local Menu = CurrentMenu
        if ShouldClose and not ShouldClose(Menu) then
            break
        end

        Closed[Menu] = true
        Menu:Close()
    end
end

function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "ColorPicker" | "none")?
)
    local Menu
    local HolderGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local ParentGui = Overlay
    if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
        ParentGui = HolderGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "MainColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    end
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Menu,
        })
    )

    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    local Corner;
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius),
                TopRightRadius = UDim.new(0, Library.CornerRadius),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "bottom" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius),
                BottomRightRadius = UDim.new(0, Library.CornerRadius),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius),
                BottomRightRadius = UDim.new(0, Library.CornerRadius),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        else
            Corner = New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Menu,
            }); table.insert(Library.Corners, Corner)
        end
    end

    local Table = {
        Connections = {},
        Destroyed = false,

        Active = false,
        ActiveCallback = ActiveCallback,

        Holder = Holder,
        Menu = Menu,
        Corner = Corner,

        List = nil,
        Signal = nil,
        SizeSignal = nil,

        Size = Size,
        Offset = Offset,
        AutoSizeY = List == 1,

        OpenCloseTween = nil,
        Animated = function()
            if not AnimationType or AnimationType == "none" then
                return false
            end

            if not (Motion.enabled() and Library.Animations[AnimationType] == true) then
                return false
            end

            return true, Library[string.format("%sTransitionInfo", AnimationType)] or TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end
    }

    if List == 1 then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    local function GetTargetSize()
        return typeof(Table.Size) == "function" and Table.Size() or Table.Size
    end

    local function SetPosition()
        local OffsetValue = typeof(Table.Offset) == "function" and Table.Offset() or Table.Offset

        Menu.Position = UDim2.fromOffset(
            math.floor(Holder.AbsolutePosition.X + OffsetValue[1]),
            math.floor(Holder.AbsolutePosition.Y + OffsetValue[2])
        )
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        end

        local NestedParent = nil
        local Check = CurrentMenu
        while Check do
            if Holder:IsDescendantOf(Check.Menu) then
                NestedParent = Check
                break
            end
            Check = Check.ParentMenu
        end

        CloseMenus(NestedParent)

        Table.ParentMenu = NestedParent
        CurrentMenu = Table
        Table.Active = true
        Menu.ZIndex = NestedParent and NestedParent.Menu.ZIndex + 1 or 1

        local resumeSize = if Menu.Visible then Menu.Size else nil
        local TargetParent = if ParentGui == Overlay then Overlay else ParentGui
        Menu.Parent = nil
        Menu.Parent = TargetParent

        SetPosition()
        local TargetSize = GetTargetSize()

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                local FullHeight = if resumeSize and Table.OpenHeight
                    then Table.OpenHeight
                    else Menu.AbsoluteSize.Y / Library.DPIScale
                Table.OpenHeight = FullHeight

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            Menu.Size = resumeSize or UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = Motion.create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function(state)
                if state == Enum.PlaybackState.Completed and Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Size = TargetSize
            Menu.Visible = true
        end

        Table.SizeSignal = Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if not Table.AutoSizeY and not Table.OpenCloseTween then
                Menu.Size = GetTargetSize()
            end
        end)

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            SetPosition()

            local HolderAllowed = Table.ParentMenu ~= nil or Library:IsInsideFrame(Library.WindowContainer, Holder)
            if not HolderAllowed then
                for _, Surface in Library.DraggableElements do
                    if not (Surface and Library:IsInsideFrame(Surface, Holder)) then
                        continue
                    end

                    HolderAllowed = true
                    break
                end
            end

            if not HolderAllowed and Table.Active then
                Table:Close()
            end
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        if Table.SizeSignal then
            Table.SizeSignal:Disconnect()
            Table.SizeSignal = nil
        end

        Table.Active = false
        CurrentMenu = Table.ParentMenu
        Table.ParentMenu = nil

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.None
            end

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = Motion.create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function(state)
                if state == Enum.PlaybackState.Completed and Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Visible = false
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

        if not Table.OpenCloseTween and (typeof(Size) ~= "function" or Table.Active) then
            Menu.Size = GetTargetSize()
        end
    end

    function Table:SetPosition(Offset)
        Table.Offset = Offset

        if Table.Active then
            SetPosition()
        end
    end

    function Table:Destroy()
        Table.Destroyed = true

        if Table.Connections then
            for _, Connection in Table.Connections do
                Connection:Disconnect()
            end
        end

        if Table.Active then
            CloseMenus(Table)
            Table:Close()
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local MenuIndex = table.find(Library.ContextMenus, Table)
        if MenuIndex then
            table.remove(Library.ContextMenus, MenuIndex)
        end

        if Menu then
            Menu:Destroy()
        end
    end

    table.insert(Library.ContextMenus, Table)
    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        CloseMenus(nil, function(Menu)
            return not (Library:MouseIsOverFrame(Menu.Menu, Location) or Library:MouseIsOverFrame(Menu.Holder, Location))
        end)
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    BackgroundColor3 = "MainColor",
    TextSize = Style.Small,
    TextWrapped = true,
    Visible = false,
    ZIndex = 30,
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
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius),
        Parent = TooltipLabel,
    })
)

local TooltipMeasureId = 0
local LastTooltipText = ""
local LastTooltipMaxWidth = 0

local function UpdateTooltipSize(Force: boolean?)
    if Library.Unloaded or not TooltipLabel.Visible then
        return
    end

    local MaxWidth = math.max(
        40,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    if
        not Force
        and TooltipLabel.Text == LastTooltipText
        and math.abs(MaxWidth - LastTooltipMaxWidth) < 1
        and TooltipLabel.Size.X.Offset > 0
    then
        return
    end

    TooltipMeasureId += 1
    local MeasureId = TooltipMeasureId
    local Text = TooltipLabel.Text

    local X, Y = Library:GetTextBounds(Text, TooltipLabel.FontFace, TooltipLabel.TextSize, MaxWidth)
    if MeasureId ~= TooltipMeasureId or TooltipLabel.Text ~= Text then
        return
    end

    LastTooltipText = Text
    LastTooltipMaxWidth = MaxWidth
    TooltipLabel.Size = UDim2.fromOffset(X + 8, Y + 4)
end

TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    UpdateTooltipSize(false)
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
            or Library.ActiveDialog
            or (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local HolderGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
            TooltipLabel.Parent = HolderGui
        else
            TooltipLabel.Parent = ScreenGui
        end

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Position = UDim2.fromOffset(
            Mouse.X + (Library.ShowCustomCursor and 8 or 14),
            Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
        )
        TooltipLabel.Visible = true
        UpdateTooltipSize(true)

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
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

local BaseAddons, BaseGroupbox = {}, {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        if ParentObj.Type == "Button" or ParentObj.Type == "SubButton" then
            assert(Info.Mode == "Press", "KeyPicker on Buttons can only be applied with the 'Press' mode.")

            ToggleLabel = ParentObj.Base
        end

        local KeyPicker = {
            Connections = {},

            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            NoUI = Info.NoUI == true,
            MenuVisible = Info.NoUI ~= true,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
            Idx = Idx,
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label" or ParentObj.Type == "Button" or ParentObj.Type == "SubButton", "KeyPicker with the mode 'Press' can be only applied on Labels and Buttons.")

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
        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"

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

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local SlideOverflow = true
        local LastDisplayText = nil
        local MaxPickerWidth = 85
        local SlidingLabel

        local slideTween, overflow
        local WipeTween
        local Hovering = false
        local KeyTransitioning = false
        local CancelSlidingTweens = function()
            if slideTween then
                StopTween(slideTween, true)
                slideTween = nil
            end
            overflow = nil
        end
        local function slide(active)
            if not overflow then
                return
            end
            slideTween = Motion.create(SlidingLabel, Library.KeyPickerTransitionInfo, {
                Position = UDim2.fromOffset(if active then -overflow else 4.5, 0),
            })
            slideTween:Play()
        end

        local Picker = New("TextButton", {
            FontFace = "Mono",
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(21, 21),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = Style.Small,
            TextTransparency = 0.4,
            Parent = ToggleLabel,
        })

        if IsForButton and SlideOverflow then
            Picker.ClipsDescendants = true

            SlidingLabel = New("TextLabel", {
                FontFace = "Mono",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = KeyPicker.Value,
                TextSize = Style.Small,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })
        end

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        local PickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius),
            TopRightRadius = UDim.new(0, Library.CornerRadius),
            BottomRightRadius = UDim.new(0, Library.CornerRadius),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius),
            Parent = Picker,
        }); table.insert(Library.SpecificCorners, PickerCorner)

        local PickerHoverTween = nil

        local function ApplyPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)
            PickerHoverTween = nil

            Picker.TextTransparency = Transparency
            if SlidingLabel then
                SlidingLabel.TextTransparency = Transparency
            end
        end

        local function TweenPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)

            PickerHoverTween = Motion.create(Picker, Library.TweenInfo, {
                TextTransparency = Transparency,
            })
            PickerHoverTween:Play()

            if SlidingLabel then
                Motion.create(SlidingLabel, Library.TweenInfo, {
                    TextTransparency = Transparency,
                }):Play()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseEnter:Connect(function()
            Hovering = true

            if ParentObj.Disabled or KeyTransitioning then
                return
            end

            slide(true)
            TweenPickerTextTransparency(0)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseLeave:Connect(function()
            Hovering = false
            slide(false)

            if ParentObj.Disabled or KeyTransitioning then
                return
            end

            TweenPickerTextTransparency(0.4)
        end))

        if IsForButton then
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Parent = ToggleLabel.Parent,
            })

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                Parent = Holder,
            })

            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.Fill,
                Parent = ToggleLabel,
            })

            ToggleLabel.Parent = Holder
            Picker.Parent = Holder

            Picker.Size = UDim2.new(0, 18, 1, 0)
        end

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = Holder,
                })
            )
            local ButtonStroke = New("UIStroke", {
                Color = "OutlineColor",
                Enabled = false,
                Parent = Holder,
            })
            local ButtonPadding = New("UIPadding", {
                Parent = Holder,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = Style.Small,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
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
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = Library:CreateIcon(CheckIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                    SetIconProperties(CheckImage, { ImageTransparency = 1 })
                    return
                end

                Label.TextTransparency = State and 0 or 0.5
                SetIconProperties(CheckImage, { ImageTransparency = State and 0 or 1 })
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                local IsPress = KeyPicker.Mode == "Press"
                Holder.Active = not Normal or IsPress
                Checkbox.Visible = not Normal
                ButtonStroke.Enabled = IsPress
                Holder.BackgroundTransparency = IsPress and 0 or 1
                Holder.AutomaticSize = IsPress and Enum.AutomaticSize.X or Enum.AutomaticSize.None
                Holder.Size = IsPress and UDim2.fromOffset(0, 20) or UDim2.new(1, 0, 0, 16)
                ButtonPadding.PaddingLeft = UDim.new(0, IsPress and 8 or 0)
                ButtonPadding.PaddingRight = UDim.new(0, IsPress and 8 or 0)

                Label.AutomaticSize = Enum.AutomaticSize.X
                Label.Size = UDim2.fromScale(0, 1)
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Position = (not IsPress and not Normal) and UDim2.fromOffset(22, 0) or UDim2.fromOffset(0, 0)
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            table.insert(KeyPicker.Connections, Holder.MouseButton1Click:Connect(function()
                if KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                    return
                end

                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
                KeyPicker:Update()
            end))
            table.insert(KeyPicker.Connections, Holder.MouseEnter:Connect(function()
                if KeyPicker.Mode == "Press" and not ParentObj.Disabled then
                    Label.TextTransparency = 0
                end
            end))
            table.insert(KeyPicker.Connections, Holder.MouseLeave:Connect(function()
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                end
            end))

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local ModeButtons = {}
        local ModeCorners = {}
        local TotalModeButtons = GetTableSize(Info.Modes) + 1
        local MenuCornersOnly = if TotalModeButtons == 1 then "no_left" else "no_top_left"

        local MenuTable
        MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius)
            local Zero = UDim.new(0, 0)

            PickerCorner.TopLeftRadius = Half
            PickerCorner.BottomLeftRadius = Half
            PickerCorner.TopRightRadius = Active and Zero or Half
            PickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = MenuTable and MenuTable.Corner
            if MenuCorner then
                if MenuCornersOnly == "no_left" then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.BottomLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                else
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end

            for _, Entry in ModeCorners do
                local Corner = Entry.Corner
                if Entry.Style == "single" then
                    Corner.TopLeftRadius = Zero
                    Corner.BottomLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomRightRadius = Half
                elseif Entry.Style == "first" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomLeftRadius = Zero
                    Corner.BottomRightRadius = Zero
                elseif Entry.Style == "last" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Zero
                    Corner.BottomLeftRadius = Half
                    Corner.BottomRightRadius = Half
                end
            end
        end, false, MenuCornersOnly, "KeyPicker")
        KeyPicker.Menu = MenuTable

        for Index, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or (TotalModeButtons == 1 and 18 or 19)),
                Text = Mode,
                TextSize = Style.Small,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            if Index == 1 and TotalModeButtons == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "single" })
            elseif Index == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, 0),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "first" })
            elseif Index == TotalModeButtons then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, Library.CornerRadius),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "last" })
            end

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
                if KeyPicker.Update then
                    KeyPicker:Update()
                end
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            table.insert(KeyPicker.Connections, Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end))

            table.insert(KeyPicker.Connections, Button.MouseEnter:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                Motion.create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, Button.MouseLeave:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                Motion.create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        do
            local RemoveButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                LayoutOrder = TotalModeButtons,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or 19),
                Text = "Remove",
                TextSize = Style.Small,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius),
                BottomRightRadius = UDim.new(0, Library.CornerRadius),
                Parent = RemoveButton,
            })
            table.insert(Library.SpecificCorners, Corner)
            table.insert(ModeCorners, { Corner = Corner, Style = "last" })

            table.insert(KeyPicker.Connections, RemoveButton.MouseButton1Click:Connect(function()
                MenuTable:Close()
                KeyPicker:SetValue({ "None", KeyPicker.Mode, {} })
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseEnter:Connect(function()
                Motion.create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseLeave:Connect(function()
                Motion.create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))
        end

        local SetPickingState = function(State, SkipUpdate: boolean?)
            Picking = State
            Library.IsPicking = State

            if ParentObj then
                ParentObj.AnyKeyPickerPicking = Picking
            end

            if IsForButton then
                ToggleLabel.Visible = not Picking
                LastDisplayText = nil
                RunService.RenderStepped:Wait()
            end

            if SkipUpdate ~= true then
                (KeyPicker :: any):Update()
            end
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayText = PickerText or KeyPicker.DisplayValue
            if IsForButton and SlideOverflow then
                local X, _Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    10000
                )

                local OffsetScale = X + 9
                local TextChanged = LastDisplayText ~= DisplayText
                local LabelWidth

                SlidingLabel.Text = DisplayText
                LastDisplayText = DisplayText

                if Picking then
                    Picker.Size = UDim2.new(1, 0, 1, 0)
                    RunService.RenderStepped:Wait()
                    LabelWidth = Picker.AbsoluteSize.X

                    if LabelWidth <= 0 then
                        LabelWidth = MaxPickerWidth
                    end
                else
                    LabelWidth = math.min(OffsetScale, MaxPickerWidth)
                    Picker.Size = UDim2.new(0, LabelWidth, 1, 0)
                end

                if OffsetScale > LabelWidth then
                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SlidingLabel.Size = UDim2.new(0, OffsetScale, 1, 0)

                    local OverflowDistance = OffsetScale - LabelWidth - 4.5
                    if OverflowDistance > 0 then
                        if TextChanged or overflow ~= OverflowDistance then
                            SlidingLabel.Position = UDim2.fromOffset(4.5, 0)
                            CancelSlidingTweens()

                            overflow = OverflowDistance
                            if Hovering then
                                slide(true)
                            end
                        end
                    else
                        CancelSlidingTweens()

                        SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                        SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                        SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                    end
                else
                    CancelSlidingTweens()

                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                    SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                    SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                local X, Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    ToggleLabel.AbsoluteSize.X / Library.DPIScale
                )
                local PickerSize = IsForButton and UDim2.new(0, X + 9, 1, 0) or UDim2.fromOffset(X + 9, 21)
                local IsAnimated = Motion.enabled()
                    and Library.Animations.KeyPicker == true
                    and Picker.Text ~= DisplayText

                if WipeTween then
                    StopTween(WipeTween, true)
                    WipeTween = nil

                    if not IsAnimated then
                        Picker.TextTransparency = ParentObj.Disabled and 0.8 or (Hovering and 0 or 0.4)
                        KeyTransitioning = false
                    end
                end

                if not IsAnimated then
                    Picker.Text = DisplayText
                    Picker.Size = PickerSize
                    return
                end

                StopTween(PickerHoverTween)
                PickerHoverTween = nil
                KeyTransitioning = true

                local WipeInfo = Library.KeyPickerTransitionInfo
                    or TweenInfo.new(Style.Normal, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                local WipeOut = Motion.create(Picker, WipeInfo, { TextTransparency = 1 })
                WipeTween = WipeOut

                WipeOut.Completed:Once(function()
                    if WipeTween ~= WipeOut then
                        return
                    end

                    Picker.Text = DisplayText
                    Picker.Size = PickerSize

                    local WipeIn = Motion.create(Picker, WipeInfo, {
                        TextTransparency = ParentObj.Disabled and 0.8 or (Hovering and 0 or 0.4),
                    })
                    WipeTween = WipeIn

                    WipeIn.Completed:Once(function()
                        if WipeTween == WipeIn then
                            WipeTween = nil
                            KeyTransitioning = false
                        end
                    end)

                    WipeIn:Play()
                end)

                WipeOut:Play()
            end
        end

        function KeyPicker:Update()
            local Disabled = ParentObj.Disabled == true

            if Disabled and Picking then
                SetPickingState(false, true)
            end

            KeyPicker:Display()

            Picker.Active = not Disabled
            ApplyPickerTextTransparency(Disabled and 0.8 or 0.4)

            if Disabled then
                if MenuTable.Active then
                    MenuTable:Close()
                end
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
                State = KeyPicker:GetState()
            end

            if Info.NoUI then
                return
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(KeyPicker.MenuVisible ~= false)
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

                if Picking then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    if Library.Toggled then
                        return false
                    end

                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key] :: any) and not UserInputService:GetFocusedTextBox()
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
            if Picking or ParentObj.Disabled then
                return
            end

            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if IsForButton then
                Library:SafeCallback(ParentObj.Func, KeyPicker.Toggled)
            end

            if Library.ToggleKeybind == KeyPicker and Library.Toggle then
                Library:Toggle()
            end

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:RunChanged(IsKeyValid, KeyCode)
            if ParentObj.Disabled then
                return
            end

            if IsKeyValid == nil or KeyCode == nil then
                IsKeyValid, KeyCode = pcall(function()
                    if KeyPicker.Value == "None" then
                        return nil
                    end

                    if SpecialKeys[KeyPicker.Value] == nil then
                        return Enum.KeyCode[KeyPicker.Value]
                    end

                    return SpecialKeys[KeyPicker.Value]
                end)
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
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

            KeyPicker:Update()
            KeyPicker:RunChanged(IsKeyValid, KeyCode)
        end

        function KeyPicker:SetText(Text)
            KeyPicker.Text = Text
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        function KeyPicker:SetMenuVisibility(Visible: boolean)
            assert(typeof(Visible) == "boolean", "Visible must be a boolean")

            KeyPicker.MenuVisible = Visible
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseButton1Click:Connect(function()
            if Picking or Library.IsPicking or ParentObj.Disabled then
                return
            end

            SetPickingState(true)

            KeyPicker:Display("...")

            -- Wait for any input --
            local ActiveModifiers = {}
            local CurrentInput = nil

            local IsValidInput = function(InputObj)
                if InputObj.KeyCode == Enum.KeyCode.Escape then
                    return true
                end

                local IsMod = IsModifierInput(InputObj)
                local KeyName
                if SpecialKeysInput[InputObj.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[InputObj.UserInputType]
                elseif InputObj.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[InputObj.KeyCode]
                    else
                        KeyName = InputObj.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return false
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return false
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return false
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return false
                        end
                    end
                end

                return true
            end

            -- Wait for the first valid InputBegan --
            while true do
                local InputObj = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                if IsValidInput(InputObj) then
                    CurrentInput = InputObj
                    break
                end
            end

            -- If it's a modifier key, we wait for either its release or another input --
            while IsModifierInput(CurrentInput) do
                if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Display the current state including the current modifier key --
                local ModName = ModifiersInput[CurrentInput.KeyCode]
                if ModName then
                    local text = if #ActiveModifiers > 0 then table.concat(ActiveModifiers, " + ") .. " + " .. ModName .. " + ..." else ModName .. " + ..."
                    KeyPicker:Display(text)
                end

                local NextInput = nil
                local Released = false

                local BeganConn
                local EndedConn

                BeganConn = UserInputService.InputBegan:Connect(function(InputObj)
                    if UserInputService:GetFocusedTextBox() ~= nil then
                        return
                    end
                    if IsValidInput(InputObj) then
                        NextInput = InputObj
                    end
                end)

                EndedConn = UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.KeyCode == CurrentInput.KeyCode then
                        Released = true
                    end
                end)

                repeat
                    task.wait()
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded then
                    SetPickingState(false)
                    return
                end

                if Released then
                    break -- Use modifier key as bind
                elseif NextInput then
                    -- Add another modifier or continue to normal key
                    local OldModName = ModifiersInput[CurrentInput.KeyCode]
                    if OldModName and not table.find(ActiveModifiers, OldModName) then
                        ActiveModifiers[#ActiveModifiers + 1] = OldModName
                    end

                    CurrentInput = NextInput
                    if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                        break
                    end
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[CurrentInput.UserInputType] ~= nil then
                Key = SpecialKeysInput[CurrentInput.UserInputType]
            elseif CurrentInput.UserInputType == Enum.UserInputType.Keyboard then
                Key = CurrentInput.KeyCode == Enum.KeyCode.Escape and "None" or CurrentInput.KeyCode.Name
            end

            ActiveModifiers = if CurrentInput.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = if ParentObj.Type == "Toggle" then ParentObj.Value else false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox()

            SetPickingState(false)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            MenuTable:Toggle()
        end))

        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                ParentObj.Disabled
                or KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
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

            if HoldingKey then
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    InputChanged = Input.Changed:Connect(function()
                        if KeyPicker:GetState() then
                            return
                        end

                        KeyPicker:Update()
                        if InputChanged and InputChanged.Connected then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end

                KeyPicker:Update()
            end
        end))

        KeyPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, KeyPicker)

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        function KeyPicker:Destroy()
            KeyPicker.Destroyed = true

            CancelSlidingTweens()

            if KeyPicker.Connections then
                for _, Connection in KeyPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if KeybindsToggle and KeybindsToggle.Loaded then
                if KeybindsToggle.Holder then
                    KeybindsToggle.Holder:Destroy()
                end
                local KTIdx = table.find(Library.KeybindToggles, KeybindsToggle)
                if KTIdx then
                    table.remove(Library.KeybindToggles, KTIdx)
                end
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Picker then
                Picker:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, KeyPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        Options[Idx] = KeyPicker

        local KeybindMenu = Library.KeybindMenu
        if KeybindMenu and KeybindMenu.SettingsOpen then
            KeybindMenu:RefreshSettings()
        end

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Connections = {},
            Destroyed = false,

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
            Size = UDim2.fromOffset(21, 21),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Parent = Holder,
        })

        local ColorPickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius),
            TopRightRadius = UDim.new(0, Library.CornerRadius),
            BottomRightRadius = UDim.new(0, Library.CornerRadius),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        }); table.insert(Library.SpecificCorners, ColorPickerCorner)

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = HolderTransparency,
            })
        )

        --// Color Menu \\--
        local MapSize = Library.IsMobile and 140 or 200
        local BarWidth = 16
        local MenuWidth = MapSize + BarWidth + 6 + 12
        if Info.Transparency then
            MenuWidth += BarWidth + 6
        end

        local ColorMenu
        local FooterCorner
        ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(MenuWidth, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1, function(Active: boolean)
                local Half = UDim.new(0, Library.CornerRadius)
                local Zero = UDim.new(0, 0)

                ColorPickerCorner.TopLeftRadius = Half
                ColorPickerCorner.TopRightRadius = Half
                ColorPickerCorner.BottomRightRadius = Active and Zero or Half
                ColorPickerCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = ColorMenu and ColorMenu.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end

                if FooterCorner then
                    FooterCorner.TopLeftRadius = Zero
                    FooterCorner.TopRightRadius = Zero
                    FooterCorner.BottomLeftRadius = Half
                    FooterCorner.BottomRightRadius = Half
                end
            end, false, "no_top_left", "ColorPicker")
        ColorMenu.List.Padding = UDim.new(0, 0)
        ColorPicker.ColorMenu = ColorMenu

        --// Content Holder \\--
        local ContentHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = ContentHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ContentHolder,
        })

        --// Footer \\--
        local FooterHeight = Library.IsMobile and 30 or 22

        local FooterBackground = New("Frame", {
            BackgroundColor3 = function()
                return Library.Scheme.SidebarColor
            end,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, FooterHeight),
            Parent = ColorMenu.Menu,
        })
        FooterCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius),
            BottomRightRadius = UDim.new(0, Library.CornerRadius),
            Parent = FooterBackground,
        })
        table.insert(Library.SpecificCorners, FooterCorner)
        Library:MakeLine(FooterBackground, {
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local FooterBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = FooterBackground,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, Info.Resizable and (FooterHeight + 4) or 6),
            Parent = FooterBar,
        })

        local FooterInfoLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = Style.Small,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterBar,
        })

        local function RefreshFooterInfo()
            FooterInfoLabel.Text = string.format(
                "#%s • %d, %d, %d",
                ColorPicker.Value:ToHex(),
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255)
            )
        end
        RefreshFooterInfo()

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = Style.Small,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ContentHolder,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, MapSize),
            Parent = ContentHolder,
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
            Size = UDim2.fromOffset(MapSize, MapSize),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(BarWidth, MapSize),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = Style.Stroke,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(BarWidth, MapSize),
                TileSize = UDim2.fromOffset(18, 18),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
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
                BorderColor3 = "DarkColor",
                BorderSizePixel = Style.Stroke,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        --// Resizing \\--
        local ResizeGrabber
        if Info.Resizable then
            local BaseMapSize = 200
            local BaseBarWidth = BarWidth
            local BasePadding = 6
            local MinMapSize = 140

            ColorPicker.MapWidth = MapSize
            ColorPicker.MapHeight = MapSize

            local function GetBarWidth(MapWidth)
                return math.clamp(math.floor((MapWidth / BaseMapSize) * BaseBarWidth + 0.5), 12, 24)
            end

            local function GetContentWidth(MapWidth)
                local CurrentBarWidth = GetBarWidth(MapWidth)
                local Width = MapWidth + CurrentBarWidth + BasePadding
                if Info.Transparency then
                    Width += (CurrentBarWidth + BasePadding)
                end

                return Width + 12
            end

            local FixedVerticalOverhead = 6 + 6 + 8 + 20 + 8 + 20 + FooterHeight
            if typeof(ColorPicker.Title) == "string" then
                FixedVerticalOverhead += 8 + 8
            end

            local function ClampToViewport(NewWidth, NewHeight)
                local Camera = workspace.CurrentCamera
                if not Camera then
                    return NewWidth, NewHeight
                end

                local ViewportSize = Camera.ViewportSize
                local ScreenMargin = 12

                local MaxWidth = (ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin) / Library.DPIScale
                local MaxHeight = (ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin) / Library.DPIScale - FixedVerticalOverhead

                while NewWidth > MinMapSize and GetContentWidth(NewWidth) > MaxWidth do
                    NewWidth -= 4
                end

                if NewHeight > MaxHeight then
                    NewHeight = math.max(MinMapSize, math.floor(MaxHeight))
                end

                return NewWidth, NewHeight
            end

            local function UpdateColorMenuSize(NewWidth, NewHeight)
                NewWidth = math.max(MinMapSize, math.floor(NewWidth + 0.5))
                NewHeight = math.max(MinMapSize, math.floor(NewHeight + 0.5))
                NewWidth, NewHeight = ClampToViewport(NewWidth, NewHeight)

                if NewWidth == ColorPicker.MapWidth and NewHeight == ColorPicker.MapHeight then
                    return
                end

                local CurrentBarWidth = GetBarWidth(NewWidth)
                local CursorSize = math.clamp(math.floor((math.min(NewWidth, NewHeight) / BaseMapSize) * 6 + 0.5), 4, 10)

                ColorHolder.Size = UDim2.new(1, 0, 0, NewHeight)
                SatVipMap.Size = UDim2.fromOffset(NewWidth, NewHeight)
                SatVibCursor.Size = UDim2.fromOffset(CursorSize, CursorSize)
                HueSelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)

                if TransparencySelector then
                    TransparencySelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)
                end

                ColorPicker.MapWidth = NewWidth
                ColorPicker.MapHeight = NewHeight
                ColorMenu:SetSize(UDim2.new(0, GetContentWidth(NewWidth), 0, 0))
            end

            ResizeGrabber = New("TextButton", {
                AnchorPoint = Vector2.new(1, 1),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 0.95, 0),
                Size = UDim2.fromScale(0.8, 0.8),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            Library:CreateIcon(ResizeIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeGrabber,
            })

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                if not IsDragInput(Input) then
                    return
                end

                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Delta = (Vector2.new(Mouse.X, Mouse.Y) - StartMouse) / Library.DPIScale
                    UpdateColorMenuSize(StartWidth + Delta.X, StartHeight + Delta.Y)

                    RunService.RenderStepped:Wait()
                end

                Library.CantDragForced = false
            end))
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            FontFace = "Mono",
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = Style.Small,
            Parent = InfoHolder,
        })

        local HueBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            FontFace = "Mono",
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = Style.Small,
            Parent = InfoHolder,
        })

        local RgbBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu
        ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius)
            local Zero = UDim.new(0, 0)

            ColorPickerCorner.TopLeftRadius = Half
            ColorPickerCorner.BottomLeftRadius = Half
            ColorPickerCorner.TopRightRadius = Active and Zero or Half
            ColorPickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = ContextMenu and ContextMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end
        end, false, "no_top_left")
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = Style.Small,
                    Parent = ContextMenu.Menu,
                })

                table.insert(ColorPicker.Connections, Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end))

                table.insert(ColorPicker.Connections, Button.MouseEnter:Connect(function()
                    Motion.create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.7,
                    }):Play()
                end))

                table.insert(ColorPicker.Connections, Button.MouseLeave:Connect(function()
                    Motion.create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end))
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                if not Library.CopiedColor then
                    return
                end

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

        --// Copy/Paste Buttons \\--
        local ActionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = ActionHolder,
        })

        local CopyColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Copy color",
            TextSize = Style.Small,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = CopyColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = CopyColorButton,
            })
        )

        local PasteColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Paste color",
            TextSize = Style.Small,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = PasteColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = PasteColorButton,
            })
        )

        local CopyColorOriginalText = CopyColorButton.Text
        local PasteColorOriginalText = PasteColorButton.Text
        local CopyColorResetId = 0
        local PasteColorResetId = 0

        table.insert(ColorPicker.Connections, CopyColorButton.MouseEnter:Connect(function()
            Motion.create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.SelectedColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseLeave:Connect(function()
            Motion.create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseEnter:Connect(function()
            Motion.create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.SelectedColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseLeave:Connect(function()
            Motion.create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseButton1Click:Connect(function()
            Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }

            CopyColorResetId += 1
            local ThisResetId = CopyColorResetId
            CopyColorButton.Text = "Copied color"

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= CopyColorResetId then
                    return
                end

                CopyColorButton.Text = CopyColorOriginalText
            end)
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseButton1Click:Connect(function()
            PasteColorResetId += 1
            local ThisResetId = PasteColorResetId

            if not Library.CopiedColor then
                PasteColorButton.Text = "Nothing to paste"
            else
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                PasteColorButton.Text = "Pasted color"
            end

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= PasteColorResetId then
                    return
                end

                PasteColorButton.Text = PasteColorOriginalText
            end)
        end))

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")

            RefreshFooterInfo()
        end

        local function ApplyHolderVisual(Disabled: boolean)
            Holder.Active = not Disabled
            HolderStroke.Transparency = Disabled and 0.5 or 0
            Holder.BackgroundTransparency = Disabled and 0.5 or 0

            if Disabled then
                Holder.BackgroundColor3 = ColorPicker.Value:Lerp(Library.Scheme.BackgroundColor, 0.5)
                HolderTransparency.ImageTransparency = math.clamp((1 - ColorPicker.Transparency) + 0.5, 0, 1)
            else
                Holder.BackgroundColor3 = ColorPicker.Value
                HolderStroke.Color = Library:GetDarkerColor(ColorPicker.Value)
                HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)
            end
        end

        function ColorPicker:RunChanged()
            if ParentObj.Disabled then
                return
            end

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            local Disabled = ParentObj.Disabled == true
            ApplyHolderVisual(Disabled)

            if Disabled then
                if ColorMenu.Active then
                    ColorMenu:Close()
                end

                if ContextMenu.Active then
                    ContextMenu:Close()
                end
            end

            ColorPicker:RunChanged()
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

        table.insert(ColorPicker.Connections, Holder.MouseButton1Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ColorMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, Holder.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ContextMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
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
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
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
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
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
            end))
        end

        table.insert(ColorPicker.Connections, HueBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end))

        table.insert(ColorPicker.Connections, RgbBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end))

        for _, BoxPair in {
            { HueBox, HueBoxStroke },
            { RgbBox, RgbBoxStroke }
        } do
            local TextBoxInstance, Stroke = BoxPair[1], BoxPair[2]

            table.insert(ColorPicker.Connections, TextBoxInstance.Focused:Connect(function()
                Library.Registry[Stroke].Color = "AccentColor"
                Motion.create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(ColorPicker.Connections, TextBoxInstance.FocusLost:Connect(function()
                Library.Registry[Stroke].Color = "OutlineColor"
                Motion.create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        ColorPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, ColorPicker)

        ColorPicker.Default = ColorPicker.Value

        function ColorPicker:Destroy()
            ColorPicker.Destroyed = true

            if ColorPicker.Connections then
                for _, Connection in ColorPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if ColorMenu then
                ColorMenu:Destroy()
            end

            if ResizeGrabber then
                ResizeGrabber:Destroy()
            end

            if ContextMenu then
                ContextMenu:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, ColorPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = ColorPicker

        return self
    end

    function Funcs:AddSettings(Info)
        if self.Destroyed then return nil end

        local ParentObj = self
        if ParentObj.Settings and not ParentObj.Settings.Destroyed then
            return ParentObj.Settings
        end

        Info = Library:Validate(Info, Templates.Settings)

        local Settings = {
            Connections = {},
            Destroyed = false,

            Elements = {},
            DependencyBoxes = {},

            Width = Info.Width,

            Type = "Settings",
            Parent = ParentObj,
        }

        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"
        local IsForContainer = ParentObj.Type == "Input" or ParentObj.Type == "Dropdown"
        local ParentContainer = IsForContainer and ParentObj.Container or nil

        local Gear = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = "",
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Gear,
        })

        local GearCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius),
            TopRightRadius = UDim.new(0, Library.CornerRadius),
            BottomRightRadius = UDim.new(0, Library.CornerRadius),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius),
            Parent = Gear,
        }); table.insert(Library.SpecificCorners, GearCorner)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 3),
            PaddingRight = UDim.new(0, 3),
            PaddingTop = UDim.new(0, 3),
            Parent = Gear,
        })

        local Icon = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Size = UDim2.fromScale(1, 1),
            Parent = Gear,
        })

        if IsForButton then
            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.None,
                Parent = Gear,
            })

            Gear.LayoutOrder = ParentObj.Base.LayoutOrder + 1
            Gear.Size = UDim2.new(0, 21, 1, 0)
            Gear.Parent = ParentObj.Base.Parent
        elseif IsForContainer then
            local Height = ParentContainer.Size.Y.Offset
            ParentContainer.Size = UDim2.new(1, -(Height + 6), 0, Height)

            Gear.AnchorPoint = Vector2.new(1, 1)
            Gear.Position = UDim2.fromScale(1, 1)
            Gear.Size = UDim2.fromOffset(Height, Height)
            Gear.Parent = ParentObj.Holder
        else
            Gear.Size = UDim2.fromOffset(21, 21)
            Gear.Parent = ParentObj.TextLabel
        end

        local function GetMenuSize()
            if typeof(Settings.Width) == "number" then
                return UDim2.fromOffset(Settings.Width, 0)
            end

            if not Library.WindowContainer then
                return UDim2.fromOffset(200, 0)
            end

            local Width = (Library.WindowContainer.AbsoluteSize.X / Library.DPIScale - 12) / 2 - 7
            return UDim2.fromOffset(math.floor(Width), 0)
        end

        local SettingsMenu; SettingsMenu = Library:AddContextMenu(Gear, GetMenuSize, function()
            return { 0.5, Gear.AbsoluteSize.Y + 1.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius)
            local Zero = UDim.new(0, 0)

            GearCorner.TopLeftRadius = Half
            GearCorner.TopRightRadius = Half
            GearCorner.BottomRightRadius = Active and Zero or Half
            GearCorner.BottomLeftRadius = Active and Zero or Half

            local MenuCorner = SettingsMenu and SettingsMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end

            if ParentObj.Disabled then
                return
            end

            SetIconProperties(Icon, { ImageTransparency = Active and 0 or 0.5 })
        end, false, "no_top_left")
        Settings.Menu = SettingsMenu

        local Container = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = SettingsMenu.Menu,
        })
        New("UIListLayout", {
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

        Settings.Holder = Container
        Settings.Container = Container
        Settings.Gear = Gear

        function Settings:Resize() end

        function Settings:SetWidth(Width: number?)
            if Width ~= nil then
                assert(typeof(Width) == "number", "Width must be a number or nil")
                assert(Width >= 0, "Width must be higher than 0")
            end

            Settings.Width = Width
            SettingsMenu:SetSize(GetMenuSize)
        end

        function Settings:Open()
            if ParentObj.Disabled then
                return
            end

            SettingsMenu:Open()
        end

        function Settings:Close()
            if not SettingsMenu.Active then
                return
            end

            CloseMenus(SettingsMenu)

            SettingsMenu:Close()
        end

        function Settings:Toggle()
            if SettingsMenu.Active then
                Settings:Close()
            else
                Settings:Open()
            end
        end

        function Settings:Update()
            local Disabled = ParentObj.Disabled == true

            Gear.Active = not Disabled
            Gear.BackgroundColor3 = Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Gear].BackgroundColor3 = Disabled and "BackgroundColor" or "MainColor"
            SetIconProperties(Icon, { ImageTransparency = Disabled and 0.8 or (SettingsMenu.Active and 0 or 0.5) })

            if Disabled then
                Settings:Close()
            end
        end

        table.insert(Settings.Connections, Gear.MouseButton1Click:Connect(function()
            Settings:Toggle()
        end))

        table.insert(Settings.Connections, Gear.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = 0 })
        end))

        table.insert(Settings.Connections, Gear.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = SettingsMenu.Active and 0 or 0.5 })
        end))

        setmetatable(Settings, BaseGroupbox)

        function Settings:Destroy()
            Settings.Destroyed = true

            for _, Connection in Settings.Connections do
                Connection:Disconnect()
            end

            for Index = #Settings.Elements, 1, -1 do
                local Element = Settings.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end

            for Index = #Settings.DependencyBoxes, 1, -1 do
                local SubDepbox = Settings.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            SettingsMenu:Destroy()

            if ParentContainer and ParentContainer.Parent then
                ParentContainer.Size = UDim2.new(1, 0, 0, ParentContainer.Size.Y.Offset)
            end

            if Gear then
                Gear:Destroy()
            end

            if ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, Settings)
                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            if ParentObj.Settings == Settings then
                ParentObj.Settings = nil
            end
        end

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, Settings)
        ParentObj.Settings = Settings

        Settings:Update()

        return Settings
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

do
    local Funcs = {}

    function Funcs:AddDivider(...)
        if self.Destroyed then return nil end

        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, (Text and Style.Grid * 5 or Style.Grid * 2) + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = Text,
                TextSize = Style.Small,
                TextColor3 = "SecondaryColor",
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X / Library.DPIScale)
            local SizeX = X // 2 + Style.Grid * 2

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "OutlineColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 0,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, Style.Stroke),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "OutlineColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 0,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, Style.Stroke),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "OutlineColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 0,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, Style.Stroke),
                Parent = InnerHolder,
            })
        end

        QueueResize(Groupbox)

        local Divider = {
            Connections = {},
            Destroyed = false,

            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",

            Parent = Groupbox,
        }

        function Divider:SetVisible(Value)
            Holder.Visible = Value == true
            QueueResize(Groupbox)
        end

        function Divider:Destroy()
            Divider.Destroyed = true

            if Divider.Connections then
                for _, Connection in Divider.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Divider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
        end

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddLabel(...)
        if self.Destroyed then return nil end

        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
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
            Connections = {},
            Destroyed = false,

            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",

            Parent = Groupbox,
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextColor3 = "FontColor",
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Visible = Label.Visible,
            Parent = Container,
        })

        function Label:Display()
            if not Label.DoesWrap then
                return
            end

            local Width = TextLabel.AbsoluteSize.X / Library.DPIScale
            if Width <= 0 then return end

            local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, Width)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            QueueResize(Groupbox)
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            Label:Display()
            QueueResize(Groupbox)
        end

        if Label.DoesWrap then
            Label:Display()

            local Last = TextLabel.AbsoluteSize
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                Label:Display()
                Last = TextLabel.AbsoluteSize

                QueueResize(Groupbox)
            end))
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        QueueResize(Groupbox)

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

        function Label:Destroy()
            Label.Destroyed = true

            if Label.Connections then
                for _, Connection in Label.Connections do
                    Connection:Disconnect()
                end
            end

            if Label.Addons then
                for Index = #Label.Addons, 1, -1 do
                    local Addon = table.remove(Label.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if TextLabel then
                TextLabel:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Label)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Data.Idx then
                Labels[Data.Idx] = nil
            else
                local LblIdx = table.find(Labels, Label)

                if LblIdx then
                    table.remove(Labels, LblIdx)
                end
            end
        end

        return Label
    end

    function Funcs:AddButton(...)
        if self.Destroyed then return nil end

        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick
                Info.Icon = Params.Icon or Params.IconName

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false
                Info.Icon = nil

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
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,
            Icon = Info.Icon,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Locked = false,

            Base = nil,
            Stroke = nil,
            Content = nil,
            Label = nil,
            IconImage = nil,

            Addons = {},

            Tween = nil,
            Type = "Button",

            Parent = Groupbox,
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 6),
            Parent = Holder,
        })

        local function ApplyButtonIcon(Button, IconName)
            local Content = Button.Content
            if not Content then
                return
            end

            local ParsedIcon = Library:GetCustomIcon(IconName)
            if ParsedIcon then
                Button.IconImage = if Button.IconImage then Library:ApplyIcon(Button.IconImage, ParsedIcon) else Library:CreateIcon(ParsedIcon, {
                    LayoutOrder = 0,
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Content,
                })

                Button.IconImage.Visible = true
                SetIconProperties(Button.IconImage, {
                    ImageColor3 = if Button.Risky then "RedColor" elseif ParsedIcon.Custom then "WhiteColor" else "FontColor",
                    ImageTransparency = Button.Disabled and 0.8 or 0.4,
                })
            elseif Button.IconImage then
                Button.IconImage.Visible = false
            end
        end

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                LayoutOrder = Button.Type == "SubButton" and 2 or 0,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = Base,
                })
            )

            local Content = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(0, 16),
                Parent = Base,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = Content,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Content,
            })

            Button.Content = Content
            Button.Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.fromOffset(0, 16),
                Text = Button.Text,
                TextSize = Style.Small,
                TextTransparency = Button.Disabled and 0.8 or 0.4,
                Visible = Button.Text ~= "",
                Parent = Content,
            })

            if Button.Risky then
                Button.Label.TextColor3 = Library.Scheme.RedColor
                Library.Registry[Button.Label].TextColor3 = "RedColor"
            end

            ApplyButtonIcon(Button, Button.Icon)
            Library.FX.ripple(Base)

            return Base, Stroke
        end

        local function InitEvents(Button)
            table.insert(Button.Connections, Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                Motion.create(Button.Base, Library.TweenInfo, { BackgroundColor3 = Library.Scheme.HoverColor }):Play()
                Button.Tween = Motion.create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0,
                })
                Button.Tween:Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0 })
                end
            end))
            table.insert(Button.Connections, Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                Motion.create(Button.Base, Library.TweenInfo, { BackgroundColor3 = Library.Scheme.MainColor }):Play()
                Button.Tween = Motion.create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0.4,
                })
                Button.Tween:Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0.4 })
                end
            end))

            table.insert(Button.Connections, Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    local IconWasVisible = false
                    if Button.IconImage then
                        IconWasVisible = Button.IconImage.Visible
                        Button.IconImage.Visible = false
                    end

                    Button.Label.Text = "Are you sure?"
                    Button.Label.Visible = true
                    Button.Label.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Label].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Label.Text = Button.Text
                    Button.Label.Visible = Button.Text ~= ""
                    Button.Label.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Label].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Button.IconImage then
                        Button.IconImage.Visible = IconWasVisible
                    end

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait()
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end))
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Connections = {},
                Destroyed = false,

                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,
                Icon = Info.Icon,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,
                Locked = false,

                Base = nil,
                Stroke = nil,
                Content = nil,
                Label = nil,
                IconImage = nil,

                Addons = {},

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

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
                SubButton.Label.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                if SubButton.IconImage and SubButton.IconImage.Visible then
                    SetIconProperties(SubButton.IconImage, { ImageTransparency = SubButton.Disabled and 0.8 or 0.4 })
                end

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
                Library:UpdateAddons(SubButton)
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                QueueResize(Groupbox)
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Label.Text = Text
                SubButton.Label.Visible = Text ~= ""
            end

            function SubButton:SetIcon(Icon: string?)
                SubButton.Icon = Icon
                ApplyButtonIcon(SubButton, Icon)
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            SubButton.AddKeyPicker = BaseAddons.__index.AddKeyPicker
            SubButton.AddSettings = BaseAddons.__index.AddSettings

            function SubButton:Destroy()
                SubButton.Destroyed = true

                if SubButton.Connections then
                    for _, Connection in SubButton.Connections do
                        Connection:Disconnect()
                    end
                end

                if SubButton.Addons then
                    for Index = #SubButton.Addons, 1, -1 do
                        local Addon = table.remove(SubButton.Addons, Index)
                        if Addon and Addon.Destroy then
                            Addon:Destroy()
                        end
                    end
                end

                if SubButton.TooltipTable then
                    SubButton.TooltipTable:Destroy()
                end

                if SubButton.Tween then
                    SubButton.Tween:Destroy()
                end

                if SubButton.Base then
                    SubButton.Base:Destroy()
                end

                if Info.Idx then
                    Buttons[Info.Idx] = nil
                else
                    local BIdx = table.find(Buttons, SubButton)

                    if BIdx then
                        table.remove(Buttons, BIdx)
                    end
                end
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Button.Label.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            if Button.IconImage and Button.IconImage.Visible then
                SetIconProperties(Button.IconImage, { ImageTransparency = Button.Disabled and 0.8 or 0.4 })
            end

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
            Library:UpdateAddons(Button)
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            QueueResize(Groupbox)
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Label.Text = Text
            Button.Label.Visible = Text ~= ""
        end

        function Button:SetIcon(Icon: string?)
            Button.Icon = Icon
            ApplyButtonIcon(Button, Icon)
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        Button:UpdateColors()
        QueueResize(Groupbox)

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        Button.AddKeyPicker = BaseAddons.__index.AddKeyPicker
        Button.AddSettings = BaseAddons.__index.AddSettings

        function Button:Destroy()
            Button.Destroyed = true

            if Button.Connections then
                for _, Connection in Button.Connections do
                    Connection:Disconnect()
                end
            end

            if Button.Addons then
                for Index = #Button.Addons, 1, -1 do
                    local Addon = table.remove(Button.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Button.TooltipTable then
                Button.TooltipTable:Destroy()
            end

            if Button.Tween then
                Button.Tween:Destroy()
            end

            if Button.SubButton then
                Button.SubButton:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Button)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Info.Idx then
                Buttons[Info.Idx] = nil
            else
                local BIdx = table.find(Buttons, Button)

                if BIdx then
                    table.remove(Buttons, BIdx)
                end
            end
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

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
            AnyKeyPickerPicking = false,

            Variant = "Checkbox",
            Type = "Toggle",

            Parent = Groupbox,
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
            TextSize = Style.Small,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Checkbox,
            })
        )

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        local CheckImage = Library:CreateIcon(CheckIcon, {
            ImageColor3 = "OnAccentColor",
            ImageTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = Checkbox,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            local ink = Toggle.Disabled and "DisabledColor" or (Toggle.Risky and "RedColor" or "FontColor")
            Label.TextColor3 = Library.Scheme[ink]
            Library.Registry[Label].TextColor3 = ink
            if Toggle.Disabled then
                Label.TextTransparency = 0
                SetIconProperties(
                    CheckImage,
                    { ImageColor3 = "DisabledColor", ImageTransparency = Toggle.Value and 0 or 1 }
                )

                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                return
            end

            Motion.create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            SetIconProperties(CheckImage, { ImageColor3 = "OnAccentColor" })
            TweenIcon(CheckImage, { ImageTransparency = Toggle.Value and 0 or 1 })

            Checkbox.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.MainColor
            Library.Registry[Checkbox].BackgroundColor3 = Toggle.Value and "AccentColor" or "MainColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()
            Library.FX.pop(Checkbox)

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if self.Destroyed then return nil end

        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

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
            AnyKeyPickerPicking = false,

            Variant = "Switch",
            Type = "Toggle",

            Parent = Groupbox,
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
            Size = UDim2.new(1, -38, 1, 0),
            Text = Toggle.Text,
            TextSize = Style.Small,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(32, 18),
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

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.MainColor
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.OutlineColor

            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or "MainColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "OutlineColor"

            local ink = Toggle.Disabled and "DisabledColor" or (Toggle.Risky and "RedColor" or "FontColor")
            Label.TextColor3 = Library.Scheme[ink]
            Library.Registry[Label].TextColor3 = ink
            if Toggle.Disabled then
                Label.TextTransparency = 0
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            Motion.create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            Motion.create(Ball, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            Ball.BackgroundColor3 = Toggle.Value and Library.Scheme.OnAccentColor or Library.Scheme.FontColor
            Library.Registry[Ball].BackgroundColor3 = Toggle.Value and "OnAccentColor" or "FontColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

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
            TextSize = Style.Small,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            FontFace = "Mono",
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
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

        local BoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Box,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            SetControlInk(Label, Input.Disabled)
            SetControlInk(Box, Input.Disabled)
            BoxStroke.Transparency = Input.Disabled and 0.5 or 0

            Box.BackgroundColor3 = Input.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Box].BackgroundColor3 = Input.Disabled and "BackgroundColor" or "MainColor"
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:RunChanged()
            if Input.Disabled then
                return
            end

            Library:SafeCallback(Input.Callback, Input.Value)
            Library:SafeCallback(Input.Changed, Input.Value)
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

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text

            Input:RunChanged()
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()

            Library:UpdateAddons(Input)
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            QueueResize(Groupbox)
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            table.insert(Input.Connections, Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    if Input.ClearTextOnBlur then
                        Box.Text = Input.Value
                    end

                    return
                end

                Input:SetValue(Box.Text)
            end))
        else
            table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end
                if Input.Numeric and not tonumber(Box.Text) and IsNumberPrefix(Box.Text) then return end

                Input:SetValue(Box.Text)
            end))
        end

        table.insert(Input.Connections, Box.Focused:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "AccentColor"
            Motion.create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            if Input.Disabled then
                return
            end

            if not Input.Finished and Box.Text ~= Input.Value then
                Box.Text = Input.Value
            end

            Library.Registry[BoxStroke].Color = "OutlineColor"
            Motion.create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        QueueResize(Groupbox)

        Input.Holder = Holder
        Input.Label = Label
        Input.Container = Box

        Input.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end

        Input:UpdateColors()
        Options[Idx] = Input

        function Input:Destroy()
            Input.Destroyed = true

            if Input.Connections then
                for _, Connection in Input.Connections do
                    Connection:Disconnect()
                end
            end

            if Input.Addons then
                for Index = #Input.Addons, 1, -1 do
                    local Addon = table.remove(Input.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Input.TooltipTable then
                Input.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Input)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = math.clamp(Round(Info.Default, Info.Rounding), Info.Min, Info.Max),

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            AllowRightClickInput = Info.AllowRightClickInput,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and Style.Grid * 5 or Style.Grid * 10),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = Slider.Text,
                TextSize = Style.Small,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, Style.Grid * 5),
            Text = "",
            Parent = Holder,
            ClipsDescendants = true,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Bar,
        })

        local DisplayLabel = New("TextLabel", {
            FontFace = "Mono",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = Style.Small,
            ZIndex = Bar.ZIndex + 2,
            Parent = Bar,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
            Color = GetTextStrokeColor,
            LineJoinMode = Enum.LineJoinMode.Miter,
            Parent = DisplayLabel,
        })

        local InputTextBox
        if Info.AllowRightClickInput then
            InputTextBox = New("TextBox", {
                FontFace = "Mono",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextSize = Style.Small,
                ZIndex = Bar.ZIndex + 3,
                Visible = false,
                ClearTextOnFocus = false,
                Parent = Bar,
            })
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = InputTextBox,
            })
        end

        local FillTrack = New("Frame", {
            Name = "SliderFillTrack",
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 4, 1, -3),
            Size = UDim2.new(1, -8, 0, 4),
            ClipsDescendants = true,
            ZIndex = Bar.ZIndex + 1,
            Parent = Bar,
        })

        local Fill = New("Frame", {
            Name = "SliderFill",
            BackgroundColor3 = "AccentColor",
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(0, 0, 1, 0),
            ZIndex = FillTrack.ZIndex + 1,
            Parent = FillTrack,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Bar,
            })
        )

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Fill,
            })
        )

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = FillTrack,
            })
        )
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = Fill,
            })
        )

        Library.FX.slide(Fill, Color3.fromRGB(150, 150, 150), 0.9)

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SetControlInk(SliderLabel, Slider.Disabled)
            end
            SetControlInk(DisplayLabel, Slider.Disabled)

            if Info.AllowRightClickInput then
                SetControlInk(InputTextBox, Slider.Disabled)
            end

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        local fillTween
        local draggingFill = false

        local function FormatSliderNumber(Value)
            if Slider.Rounding > 0 then
                return string.format("%." .. Slider.Rounding .. "f", Value)
            end

            return string.format("%.0f", Value)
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
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, FormatSliderNumber(Slider.Value), Slider.Suffix)
                elseif Info.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, FormatSliderNumber(Slider.Value), Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s     /     %s%s%s",
                        Slider.Prefix,
                        FormatSliderNumber(Slider.Value),
                        Slider.Suffix,
                        Slider.Prefix,
                        FormatSliderNumber(Slider.Max),
                        Slider.Suffix
                    )
                end
            end

            local Range = Slider.Max - Slider.Min
            local X = if Range > 0 then math.clamp((Slider.Value - Slider.Min) / Range, 0, 1) else 0
            local goal = UDim2.new(X, 0, 1, 0)
            if fillTween then
                StopTween(fillTween, true)
                fillTween = nil
            end
            if draggingFill then
                return
            end
            Fill.Size = goal
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(typeof(Value) == "number" and Value > Slider.Min, "Max value must be greater than the current min value.")
            Slider.Max = Value
            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Slider.Max))
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(typeof(Value) == "number" and Value < Slider.Max, "Min value must be less than the current max value.")
            Slider.Min = Value
            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Slider.Max))
            Slider:Display()
        end

        function Slider:RunChanged()
            if Slider.Disabled then
                return
            end

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetValue(Str)
            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Round(Num, Slider.Rounding), Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Slider:RunChanged()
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
            QueueResize(Groupbox)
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

        if Info.AllowRightClickInput then
            local LastValidText = ""
            table.insert(Slider.Connections, InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = InputTextBox.Text

                if #Text > 0 and not IsNumberPrefix(Text) then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local Decimals = Text:match("%.(%d*)")
                    if Decimals and Slider.Rounding > 0 then
                        if #Decimals > Slider.Rounding then
                            InputTextBox.Text = LastValidText
                            return
                        end
                    end

                    LastValidText = Text
                end
            end))

            table.insert(Slider.Connections, InputTextBox.FocusLost:Connect(function()
                InputTextBox.Visible = false
                DisplayLabel.Visible = true

                local Num = tonumber(InputTextBox.Text)
                if not Num then
                    return
                end

                Num = Round(Num, Slider.Rounding)
                Slider:SetValue(Num)
            end))
        end

        local LastTap = 0
        table.insert(Slider.Connections, Bar.InputBegan:Connect(function(Input: InputObject)
            local ValidInput = IsClickInput(Input) or Input.UserInputType == Enum.UserInputType.MouseButton2
            if not ValidInput or Slider.Disabled then
                return
            end

            if Info.AllowRightClickInput then
                local IsRightClick = Input.UserInputType == Enum.UserInputType.MouseButton2
                local IsDoubleTap = false

                if Library.IsMobile and Input.UserInputType == Enum.UserInputType.Touch then
                    if tick() - LastTap < 0.3 then
                        IsDoubleTap = true
                    end

                    LastTap = tick()
                end

                if IsRightClick or IsDoubleTap then
                    InputTextBox.Text = FormatSliderNumber(Slider.Value)
                    InputTextBox.Visible = true
                    DisplayLabel.Visible = false

                    task.spawn(InputTextBox.CaptureFocus, InputTextBox)
                    return
                end
            end

            if not IsClickInput(Input) then
                return
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            draggingFill = true
            if fillTween then
                StopTween(fillTween, true)
                fillTween = nil
            end
            local dt = 0
while IsDragInput(Input) and not Slider.Destroyed do
    local Location = if Input.UserInputType == Enum.UserInputType.Touch
        then Input.Position.X
        else UserInputService:GetMouseLocation().X
    local TrackStart = FillTrack.AbsolutePosition.X
    local TrackWidth = math.max(1, FillTrack.AbsoluteSize.X)
    local Scale = math.clamp((Location - TrackStart) / TrackWidth, 0, 1)

    local OldValue = Slider.Value
    local Range = Slider.Max - Slider.Min
    Slider.Value = if Range > 0
        then math.clamp(Round(Slider.Min + (Range * Scale), Slider.Rounding), Slider.Min, Slider.Max)
        else Slider.Min

    if Slider.Value ~= OldValue then
        Slider:Display()
        Slider:RunChanged()
    end

    local x = if Range > 0 then math.clamp((Slider.Value - Slider.Min) / Range, 0, 1) else 0
    local alpha = if Motion.enabled() then 1 - math.exp(-42 * dt) else 1
    local current = Fill.Size.X.Scale
    local displayX = current + (x - current) * alpha
    Fill.Size = UDim2.new(displayX, 0, 1, 0)
    dt = RunService.RenderStepped:Wait()
end

draggingFill = false
if not Slider.Destroyed and not Library.Unloaded then
    local Range = Slider.Max - Slider.Min
    local x = if Range > 0 then math.clamp((Slider.Value - Slider.Min) / Range, 0, 1) else 0
    fillTween = Motion.create(Fill, Library.TweenInfo, { Size = UDim2.new(x, 0, 1, 0) })
    fillTween:Play()
end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end
        end))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        QueueResize(Groupbox)

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        function Slider:Destroy()
            Slider.Destroyed = true
            if fillTween then
                StopTween(fillTween, true)
                fillTween = nil
            end

            if Slider.Connections then
                for _, Connection in Slider.Connections do
                    Connection:Disconnect()
                end
            end

            if Slider.TooltipTable then
                Slider.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Slider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        if self.Destroyed then return nil end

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
            Connections = {},
            Destroyed = false,

            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            ValueImages = Info.ValueImages,
            FormatValue = Info.FormatValue,
            FormatDisplayValue = Info.FormatDisplayValue,
            FormatListValue = Info.FormatListValue,

            Multi = Info.Multi,
            DragSelect = Info.Multi and not Library.IsMobile and Info.DragSelect == true,
            KeepDisabledValuePosition = Info.KeepDisabledValuePosition == true,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,
            EnablePlayerImages = Info.EnablePlayerImages,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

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
            TextSize = Style.Small,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = DisplayContainer,
        })

        local DropdownCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius),
            TopRightRadius = UDim.new(0, Library.CornerRadius),
            BottomRightRadius = UDim.new(0, Library.CornerRadius),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius),
            Parent = DisplayContainer,
        }); table.insert(Library.SpecificCorners, DropdownCorner)

        local DisplayImage = Library:CreateIcon(nil, {
            Position = UDim2.fromOffset(-4, 3),
            Size = UDim2.fromOffset(16, 16),
            ImageTransparency = 1,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            FontFace = "Mono",
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = Style.Small,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = Library:CreateIcon(ArrowIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = DisplayContainer,
        })

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, -12, 1, 0),
                TextSize = Style.Small,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })

            table.insert(Dropdown.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "AccentColor"
                Motion.create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Dropdown.Connections, SearchBox.FocusLost:Connect(function()
                Library.Registry[DisplayStroke].Color = "OutlineColor"
                Motion.create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        local GetValueImage = function(Value, RawValue)
            if not Value then
                return nil
            end

            local ValueImage = nil
            if Dropdown.SpecialType == "Player" and Dropdown.EnablePlayerImages == true then
                local PlayerValue = Value
                if typeof(PlayerValue) ~= "Instance" and RawValue ~= nil then
                    PlayerValue = RawValue
                end

                if typeof(PlayerValue) == "Instance" and PlayerValue:IsA("Player") then
                    ValueImage = { Url = string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=48&h=48", tostring(PlayerValue.UserId)) }
                end
            end

            if Dropdown.ValueImages then
                local IconRef = Dropdown.ValueImages[Value]
                if IconRef == nil and RawValue ~= nil then
                    IconRef = Dropdown.ValueImages[RawValue]
                end

                if IconRef then
                    ValueImage = Library:GetCustomIcon(IconRef)
                end
            end

            return ValueImage
        end

        local function GetAlignedWidth()
            local Left = math.floor(DisplayContainer.AbsolutePosition.X + 0.5)
            local Right = math.floor(DisplayContainer.AbsolutePosition.X + DisplayContainer.AbsoluteSize.X + 0.5)

            return (Right - Left) / Library.DPIScale
        end

        local MenuTable
        MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return UDim2.new(ToUDim(GetAlignedWidth(), MenuTable.Menu.Parent.AbsoluteSize.X), UDim.new())
            end,
            function()
                return { 0.5, DisplayContainer.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                SetIconProperties(ArrowImage, { ImageTransparency = Active and 0 or 0.5, Rotation = Active and 180 or 0 })

                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end

                local Half = UDim.new(0, Library.CornerRadius)
                local Zero = UDim.new(0, 0)

                DropdownCorner.TopLeftRadius = Half
                DropdownCorner.TopRightRadius = Half
                DropdownCorner.BottomRightRadius = Active and Zero or Half
                DropdownCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = MenuTable and MenuTable.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Zero
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end,
            false,
            "bottom",
            "Dropdown"
        )
        Dropdown.Menu = MenuTable

        local ItemHeight = Style.Grid * 6
        local emptyRow = New("TextLabel", {
            BackgroundTransparency = 1,
            TextColor3 = "SecondaryColor",
            TextSize = Style.Small,
            Text = "—",
            Size = UDim2.new(1, 0, 0, ItemHeight),
            Visible = false,
            Parent = MenuTable.Menu,
        })
        local PoolSize = math.max(1, Info.MaxVisibleDropdownItems + 2)
        local Pool = {}
        local FilteredEntries = {}
        local TextWidths = {}

        local function GetListWidth()
            local Width = GetAlignedWidth()
            if not Info.AutoWidth then
                return Width
            end

            for _, Entry in FilteredEntries do
                local TextWidth = TextWidths[Entry.FormattedValue]
                if not TextWidth then
                    TextWidth = Library:GetTextBounds(Entry.FormattedValue, Library.Scheme.Font, 14)
                    TextWidths[Entry.FormattedValue] = TextWidth
                end

                local Extra = 16
                if Entry.ValueImage then
                    Extra += 18
                end

                if Entry.IsDivider and Entry.Title then
                    Extra += 40
                end

                Width = math.max(Width, math.ceil(TextWidth + Extra))
            end

            return Width
        end

        function Dropdown:RecalculateListSize(Count)
            local ItemCount = Count or #FilteredEntries
            emptyRow.Visible = ItemCount == 0
            local Y = math.max(ItemHeight, math.min(ItemCount, Info.MaxVisibleDropdownItems) * ItemHeight)

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight)
            MenuTable.Menu.ScrollBarThickness = ItemCount * ItemHeight > Y and 2 or 0

            MenuTable:SetSize(function()
                return UDim2.new(ToUDim(GetListWidth(), MenuTable.Menu.Parent.AbsoluteSize.X), UDim.new(0, Y))
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            SetControlInk(Label, Dropdown.Disabled)
            SetControlInk(DisplayButton, Dropdown.Disabled)
            SetIconProperties(DisplayImage, { ImageTransparency = Dropdown.Disabled and 0.8 or 0 })
            SetIconProperties(ArrowImage, { ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5 })
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""
            local ValueImage = nil
            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local FormatDisplayValue = Dropdown.FormatDisplayValue or Dropdown.FormatValue

            if Info.Multi then
                for Key, RawValue in Dropdown.Values do
                    local Value = IsDictionary and Key or RawValue

                    if not IsDropdownDivider(RawValue) and Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value, RawValue)
                        end

                        Str = Str
                            .. (FormatDisplayValue and tostring(FormatDisplayValue(RawValue)) or tostring(RawValue))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                local DisplayValue = Dropdown.Value
                if IsDictionary and Dropdown.Value ~= nil then
                    DisplayValue = Dropdown.Values[Dropdown.Value]
                end

                ValueImage = GetValueImage(Dropdown.Value, DisplayValue)
                Str = DisplayValue and tostring(DisplayValue) or ""

                if Str ~= "" and FormatDisplayValue then
                    Str = tostring(FormatDisplayValue(Str))
                end
            end

            local PlainStr: string = Str:gsub("<[^>]*>", "")
            if utf8.len(PlainStr) and utf8.len(PlainStr) > 25 then
                Str = PlainStr:sub(1, utf8.offset(PlainStr, 23) - 1) .. "..."
            end

            DisplayButton.Text = if Str == "" then "—" else Str

            DisplayImage = Library:ApplyIcon(DisplayImage, ValueImage)
            SetIconProperties(DisplayImage, { ImageTransparency = if ValueImage then 0 else 1 })

            DisplayButton.Size = ValueImage and UDim2.new(1, -8, 0, 21) or UDim2.new(1, 0, 0, 21)
            DisplayButton.Position = ValueImage and UDim2.fromOffset(14, 0) or UDim2.fromOffset(0, 0)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues(ReturnCount)
            local Table = {}

            if Info.Multi then
                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end
            else
                if Dropdown.Value then
                    table.insert(Table, Dropdown.Value)
                end
            end

            return ReturnCount == true and GetTableSize(Table) or Table
        end

        local DragSelecting = false
        local DragStartIndex = nil
        local DragPrevMin = nil
        local DragPrevMax = nil
        local DragLastIndex = nil
        local DragInitialValues = {}
        local DragInputEndedConn = nil
        local DragInputChangedConn = nil

        local function RecomputeFilteredEntries()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues
            local IsDictionary = not IsSequentialArray(Values)
            local FormatListValue = Dropdown.FormatListValue or Dropdown.FormatValue

            --// Fuzzy-match dropdown values the same way the sidebar search
            --// does, so e.g. "clr" can find "Clear Inventory" in a list \\--
            local SearchQuery = SearchBox and NormalizeSearch(LowerText(SearchBox.Text)) or ""
            local IsSearching = SearchQuery ~= ""

            local Keys = {}
            for Key in Values do
                table.insert(Keys, Key)
            end

            if not IsDictionary then
                table.sort(Keys)
            end

            local Groups = { { Items = {} } }
            local Count = 0

            for _, Key in Keys do
                local RawValue = Values[Key]

                if IsDropdownDivider(RawValue) then
                    if not IsDictionary then
                        local Title = RawValue.Title and tostring(RawValue.Title) or nil

                        table.insert(Groups, {
                            Divider = {
                                IsDivider = true,
                                Title = Title,
                                FormattedValue = Title or "",
                            },
                            Items = {},
                        })
                    end

                    continue
                end

                local Value = IsDictionary and Key or RawValue
                local FormattedValue = tostring(FormatListValue and FormatListValue(RawValue) or RawValue)

                local MatchScore = 0
                if IsSearching then
                    local Matched, Score = FuzzyScore(LowerText((FormattedValue:gsub("<[^>]*>", ""))), SearchQuery)
                    if not Matched then
                        continue
                    end
                    MatchScore = Score
                end

                local IsDisabled = table.find(DisabledValues, Value) ~= nil
                    or (RawValue ~= nil and RawValue ~= Value and table.find(DisabledValues, RawValue) ~= nil)

                local Entry = {
                    Value = Value,
                    RawValue = RawValue,
                    FormattedValue = FormattedValue,
                    IsDisabled = IsDisabled,
                    ValueImage = GetValueImage(Value, RawValue),
                    MatchScore = MatchScore,
                    Order = Count + 1,
                }

                Count += 1
                table.insert(Groups[#Groups].Items, Entry)
            end

            table.clear(FilteredEntries)

            for _, Group in Groups do
                local Items = Group.Items
                if IsSearching then
                    if #Items == 0 then
                        continue
                    end

                    --// Best matches first; ties fall back to original order \\--
                    table.sort(Items, function(A, B)
                        if A.MatchScore ~= B.MatchScore then
                            return A.MatchScore > B.MatchScore
                        end
                        return A.Order < B.Order
                    end)
                end

                if Group.Divider then
                    table.insert(FilteredEntries, Group.Divider)
                end

                if Dropdown.KeepDisabledValuePosition then
                    for _, Entry in Items do
                        table.insert(FilteredEntries, Entry)
                    end

                    continue
                end

                for _, Entry in Items do
                    if not Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end

                for _, Entry in Items do
                    if Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end
            end
        end

        local function GetFirstVisibleIndex()
            local Total = #FilteredEntries
            if Total <= PoolSize then
                return 1
            end

            local MaxFirst = Total - PoolSize + 1
            local ScrollY = MenuTable.Menu.CanvasPosition.Y / Library.DPIScale
            local Index = math.floor(ScrollY / ItemHeight) + 1
            return math.clamp(Index, 1, MaxFirst)
        end

        function Dropdown:RefreshPool()
            local Total = #FilteredEntries
            local First = GetFirstVisibleIndex()

            for SlotIndex, Row in Pool do
                local DataIndex = First + SlotIndex - 1
                local Entry = FilteredEntries[DataIndex]

                Row.Entry = Entry
                Row.Index = Entry and DataIndex or nil

                if not Entry then
                    Row.Container.Visible = false
                    continue
                end

                Row.Container.Visible = true
                Row.Container.Position = UDim2.fromOffset(0, (DataIndex - 1) * ItemHeight)

                local IsLast = DataIndex == Total
                Row.Corner.BottomRightRadius = IsLast and UDim.new(0, Library.CornerRadius) or UDim.new(0, 0)
                Row.Corner.BottomLeftRadius = IsLast and UDim.new(0, Library.CornerRadius) or UDim.new(0, 0)

                Row.Button.Text = Entry.FormattedValue
                Row.Button.TextXAlignment = Entry.IsDivider and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                Row.LeftLine.Visible = Entry.IsDivider == true
                Row.RightLine.Visible = Entry.IsDivider == true and Entry.Title ~= nil

                if Entry.IsDivider then
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight - 1)
                    Row.Button.Position = UDim2.fromOffset(0, 0)

                    if Entry.Title then
                        local TitleWidth = Library:GetTextBounds(Entry.Title, Library.Scheme.Font, 14)
                        local HalfWidth = TitleWidth // 2 + 10

                        Row.LeftLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                        Row.RightLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                    else
                        Row.LeftLine.Size = UDim2.new(1, -14, 0, 2)
                    end

                    Row:UpdateButton()
                    continue
                end

                if Entry.ValueImage then
                    Row.Image = Library:ApplyIcon(Row.Image, Entry.ValueImage)
                    Row.Image.Visible = true
                    Row.Button.Size = UDim2.new(1, -18, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(18, 0)
                else
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(0, 0)
                end

                Row:UpdateButton()
            end
        end

        function Dropdown:RunChanged()
            if Dropdown.Disabled then
                return
            end

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        local function StopDragSelect()
            DragSelecting = false
            DragStartIndex = nil
            DragPrevMin = nil
            DragPrevMax = nil
            DragLastIndex = nil
            table.clear(DragInitialValues)

            if DragInputEndedConn then
                DragInputEndedConn:Disconnect()
                DragInputEndedConn = nil
            end

            if DragInputChangedConn then
                DragInputChangedConn:Disconnect()
                DragInputChangedConn = nil
            end
        end

        local DragActiveCount = 0

        local function ApplyDragIndex(Index, InRange)
            local Entry = FilteredEntries[Index]
            if not Entry or Entry.IsDisabled or Entry.IsDivider then
                return
            end

            local Try = DragInitialValues[Entry.Value]
            if InRange then
                Try = not Try
            end

            local WantActive = Try and true or false
            local IsActive = Dropdown.Value[Entry.Value] and true or false
            if WantActive == IsActive then
                return
            end

            if not WantActive and DragActiveCount == 1 and not Info.AllowNull then
                return
            end

            Dropdown.Value[Entry.Value] = WantActive and true or nil
            DragActiveCount += WantActive and 1 or -1
        end

        local function ApplyDragRange(From, To, InRange)
            for Index = From, To do
                ApplyDragIndex(Index, InRange)
            end
        end

        local function UpdateDrag(CurrentIndex)
            if CurrentIndex == nil or CurrentIndex == DragLastIndex then
                return
            end

            DragLastIndex = CurrentIndex

            local Min = math.min(DragStartIndex, CurrentIndex)
            local Max = math.max(DragStartIndex, CurrentIndex)
            DragActiveCount = Dropdown:GetActiveValues(true)

            if DragPrevMin == nil then
                ApplyDragRange(Min, Max, true)
            else
                if DragPrevMin < Min then
                    ApplyDragRange(DragPrevMin, Min - 1, false)
                end
                if DragPrevMax > Max then
                    ApplyDragRange(Max + 1, DragPrevMax, false)
                end
                if Min < DragPrevMin then
                    ApplyDragRange(Min, DragPrevMin - 1, true)
                end
                if Max > DragPrevMax then
                    ApplyDragRange(DragPrevMax + 1, Max, true)
                end
            end

            DragPrevMin = Min
            DragPrevMax = Max

            for _, OtherRow in Pool do
                OtherRow:UpdateButton()
            end
        end

        local function CreatePoolRow()
            local Row = {
                Entry = nil,
                Index = nil
            }

            local Container = New("Frame", {
                BackgroundColor3 = "SelectedColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Visible = false,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Container,
            }); table.insert(Library.SpecificCorners, Corner)

            local Image = Library:CreateIcon(nil, {
                ImageTransparency = 0.5,
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.fromOffset(4, 3),
                Visible = false,
                Parent = Container,
            })

            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                RichText = true,
                Text = "",
                TextSize = Style.Small,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                Parent = Button,
            })

            local LeftLine = New("Frame", {
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = Style.Stroke,
                Position = UDim2.fromOffset(7, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            local RightLine = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = Style.Stroke,
                Position = UDim2.new(1, -7, 0, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            Row.Container = Container
            Row.Corner = Corner
            Row.Image = Image
            Row.Button = Button
            Row.LeftLine = LeftLine
            Row.RightLine = RightLine

            function Row:UpdateButton()
                local Entry = Row.Entry
                if not Entry then
                    return
                end

                if Entry.IsDivider then
                    Row.Selected = false
                    Container.BackgroundTransparency = 1
                    Button.TextTransparency = 0
                    Button.TextColor3 = Library.Scheme.SecondaryColor
                    Library.Registry[Button].TextColor3 = "SecondaryColor"
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                Row.Selected = Selected and true or false

                Container.BackgroundTransparency = Selected and 0 or 1
                local ink = Entry.IsDisabled and "DisabledColor" or Selected and "FontColor" or "SecondaryColor"
                Button.TextColor3 = Library.Scheme[ink]
                Library.Registry[Button].TextColor3 = ink
                Button.TextTransparency = 0

                if Entry.ValueImage then
                    SetIconProperties(Row.Image, { ImageTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5 })
                end
            end

            table.insert(Dropdown.Connections, Button.MouseButton1Click:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider or DragSelecting then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                local Try = not Selected
                if not (Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull) then
                    Selected = Try
                    if Info.Multi then
                        Dropdown.Value[Entry.Value] = Selected and true or nil
                    else
                        Dropdown.Value = Selected and Entry.Value or nil
                    end

                    for _, OtherRow in Pool do
                        OtherRow:UpdateButton()
                    end
                end

                Row:UpdateButton()
                Dropdown:Display()

                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end))

            table.insert(Dropdown.Connections, Button.MouseEnter:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                Motion.create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 0.5,
                }):Play()
                Motion.create(Button, Library.TweenInfo, {
                    TextColor3 = Library.Scheme.FontColor,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.25 })
            end))

            table.insert(Dropdown.Connections, Button.MouseLeave:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                Motion.create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                Motion.create(Button, Library.TweenInfo, {
                    TextColor3 = Library.Scheme.SecondaryColor,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.5 })
            end))

            table.insert(Dropdown.Connections, Button.InputBegan:Connect(function(StartInput)
                if not (Info.Multi and Dropdown.DragSelect and not Library.IsMobile) then
                    return
                end

                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if not IsMouseInput(StartInput) then
                    return
                end

                DragSelecting = true
                DragStartIndex = Row.Index
                table.clear(DragInitialValues)

                for _, FilteredEntry in FilteredEntries do
                    if FilteredEntry.IsDivider then continue end
                    DragInitialValues[FilteredEntry.Value] = Dropdown.Value[FilteredEntry.Value]
                end

                UpdateDrag(Row.Index)

                if DragInputEndedConn then DragInputEndedConn:Disconnect() end
                if DragInputChangedConn then DragInputChangedConn:Disconnect() end

                DragInputChangedConn = Library:GiveSignal(UserInputService.InputChanged:Connect(function(ChangeInput)
                    if not IsMovementInput(ChangeInput) and ChangeInput ~= StartInput then
                        return
                    end

                    local Pos = ChangeInput.Position
                    for _, OtherRow in Pool do
                        if OtherRow.Entry and Library:MouseIsOverFrame(OtherRow.Button, Pos) then
                            UpdateDrag(OtherRow.Index)
                            break
                        end
                    end
                end))

                DragInputEndedConn = Library:GiveSignal(UserInputService.InputEnded:Connect(function(EndInput)
                    if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                        return
                    end

                    Dropdown:Display()
                    Library:UpdateDependencyBoxes()
                    Dropdown:RunChanged()

                    StopDragSelect()
                end))

                table.insert(Dropdown.Connections, DragInputEndedConn)
                table.insert(Dropdown.Connections, DragInputChangedConn)
            end))

            return Row
        end

        function Dropdown:BuildDropdownList()
            StopDragSelect()

            RecomputeFilteredEntries()

            if MenuTable.Menu.CanvasPosition ~= Vector2.zero then
                MenuTable.Menu.CanvasPosition = Vector2.zero
            end

            Dropdown:RefreshPool()
            Dropdown:RecalculateListSize(#FilteredEntries)
        end

        local EnsurePool = function()
            if #Pool > 0 then
                return
            end

            for _ = 1, PoolSize do
                table.insert(Pool, CreatePoolRow())
            end

            Dropdown:RefreshPool()
        end

        table.insert(Dropdown.Connections, MenuTable.Menu:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            Dropdown:RefreshPool()
        end))

        local function ValueExists(Val)
            if IsDropdownDivider(Val) then
                return false
            end

            if IsSequentialArray(Dropdown.Values) then
                for _, Existing in Dropdown.Values do
                    if Existing == Val then
                        return true
                    end
                end

                return false
            end

            return Dropdown.Values[Val] ~= nil
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                if typeof(Value) == "string" then
                    Value = if Value == "" then {} else { [Value] = true }
                end

                local Table = {}

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        Table[Active] = true
                    elseif Active and ValueExists(Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if ValueExists(Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Row in Pool do
                Row:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            Dropdown:RunChanged()
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values

            local Changed = false
            if Info.Multi then
                for Val in Dropdown.Value do
                    if not ValueExists(Val) then
                        Dropdown.Value[Val] = nil
                        Changed = true
                    end
                end

            elseif Dropdown.Value ~= nil and not ValueExists(Dropdown.Value) then
                Dropdown.Value = nil
                Changed = true
            end

            Dropdown:BuildDropdownList()
            Dropdown:Display()

            if Changed and not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if Changed then
                Dropdown:RunChanged()
            end
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) ~= "table" and typeof(Values) ~= "string" then
                return
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            if IsDictionary then
                if typeof(Values) == "string" then
                    Dropdown.Values[Values] = Values

                elseif IsSequentialArray(Values) then
                    for _, Val in Values do
                        Dropdown.Values[Val] = Val
                    end

                else
                    for Key, Val in Values do
                        Dropdown.Values[Key] = Val
                    end
                end
            else
                if typeof(Values) == "table" then
                    for _, Val in Values do
                        table.insert(Dropdown.Values, Val)
                    end
                else
                    table.insert(Dropdown.Values, Values)
                end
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

        function Dropdown:SetValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            Dropdown.ValueImages = ValueImages
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            for key, val in ValueImages do
                Dropdown.ValueImages[key] = val
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
            Library:UpdateAddons(Dropdown)

            Library:UpdateDependencyBoxes()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            QueueResize(Groupbox)
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        function Dropdown:SetDragSelect(Value: boolean)
            if not Info.Multi or Library.IsMobile then
                Value = false
            end

            Dropdown.DragSelect = Value == true
            Dropdown:BuildDropdownList()
        end

        local ToggleDropdown = function()
            if Dropdown.Disabled then
                return
            end

            EnsurePool()
            MenuTable:Toggle()
        end

        table.insert(Dropdown.Connections, DisplayContainer.MouseButton1Click:Connect(ToggleDropdown))
        table.insert(Dropdown.Connections, DisplayButton.MouseButton1Click:Connect(ToggleDropdown))

        if SearchBox then
            table.insert(Dropdown.Connections, SearchBox:GetPropertyChangedSignal("Text"):Connect(Dropdown.BuildDropdownList))
        end

        local Defaults = (function()
            local Resolved = {}
            local Default = Info.Default
            if Default == nil then
                return Resolved
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local function ResolveOne(Candidate)
                if IsDictionary then
                    return Dropdown.Values[Candidate] ~= nil and Candidate or nil
                end

                for _, Existing in Dropdown.Values do
                    if Existing == Candidate then
                        return Existing
                    end
                end

                return nil
            end

            local DefaultType = typeof(Default)
            if DefaultType == "string" then
                local Value = ResolveOne(Default)
                if Value ~= nil then
                    table.insert(Resolved, Value)
                end

            elseif DefaultType == "table" then
                for _, Candidate in Default do
                    local Value = ResolveOne(Candidate)
                    if Value ~= nil then
                        table.insert(Resolved, Value)
                    end
                end

            elseif Dropdown.Values[Default] ~= nil and not IsDropdownDivider(Dropdown.Values[Default]) then
                table.insert(Resolved, IsDictionary and Default or Dropdown.Values[Default])
            end

            return Resolved
        end)()

        for _, SelectValue in Defaults do
            if Info.Multi then
                Dropdown.Value[SelectValue] = true
            else
                Dropdown.Value = SelectValue
                break
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, DisplayContainer)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        QueueResize(Groupbox)

        Dropdown.Holder = Holder
        Dropdown.Label = Label
        Dropdown.Container = DisplayContainer

        Dropdown.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        function Dropdown:Destroy()
            Dropdown.Destroyed = true

            StopDragSelect()

            if Dropdown.Connections then
                for _, Connection in Dropdown.Connections do
                    Connection:Disconnect()
                end
            end

            if Dropdown.Addons then
                for Index = #Dropdown.Addons, 1, -1 do
                    local Addon = table.remove(Dropdown.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable:Destroy()
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Dropdown)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Dropdown
    end

    function Funcs:AddViewport(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local function prepare(object, clone)
            if not object then
                return nil
            end
            assert(
                typeof(object) == "Instance" and (object:IsA("BasePart") or object:IsA("Model")),
                "Object must be a BasePart, Model or nil."
            )
            if not clone then
                return object
            end
            local archivable = object.Archivable
            object.Archivable = true
            local ok, copy = pcall(object.Clone, object)
            object.Archivable = archivable
            assert(ok and copy, "Cannot clone viewport object")
            return copy
        end

        local Viewport = {
            Connections = {},
            Destroyed = false,
            Object = prepare(Info.Object, Info.Clone),
            Camera = Info.Camera or Instance.new("Camera"),
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            AutoRotate = Info.AutoRotate == true,
            RotationSpeed = Info.RotationSpeed or 18,
            Visible = Info.Visible,
            Type = "Viewport",
        }
        assert(typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"), "Expected a Camera")
        local ownedCamera = if not Info.Camera then Viewport.Camera else nil
        local function bind(signal, callback)
            table.insert(Viewport.Connections, signal:Connect(callback))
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
            BorderSizePixel = Style.Stroke,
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

        if Info.Grid ~= false then
            for i = 1, 11 do
                for _, vertical in { true, false } do
                    New("Frame", {
                        BackgroundColor3 = "OutlineColor",
                        BackgroundTransparency = if i == 6 then 0.15 else 0.55,
                        Size = if vertical then UDim2.new(0, Style.Stroke, 1, 0) else UDim2.new(1, 0, 0, Style.Stroke),
                        Position = if vertical then UDim2.fromScale(i / 12, 0) else UDim2.fromScale(0, i / 12),
                        Parent = Box,
                    })
                end
            end
        end
        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            Ambient = Info.Ambient or Style.Ambient,
            LightColor = Info.LightColor or Style.LightColor,
            LightDirection = Info.LightDirection or Style.LightDirection,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })
        Viewport.ViewportFrame = ViewportFrame
        local empty = New("TextLabel", {
            Text = Info.EmptyText or "No model",
            TextColor3 = "SecondaryColor",
            TextSize = Style.Small,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
        })
        local reset = New("TextButton", {
            Name = "Recenter",
            Text = "Recenter",
            TextSize = Style.Small,
            BackgroundColor3 = "SelectedColor",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -Style.Grid, 0, Style.Grid),
            Size = UDim2.fromOffset(Style.Grid * 19, Style.Grid * 6),
            ZIndex = Box.ZIndex + 2,
            Parent = Box,
        })
        New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = reset })

        local center, extent = Vector3.zero, Vector3.one
        local yaw, pitch, radius = 0, 0, 1
        local goalYaw, goalPitch, goalRadius = 0, 0, 1
        local minRadius, maxRadius = 0.1, 10
        local elevation = math.rad(16)
        local pitchLimit = math.rad(84)
        local mouse, touch, lastPoint
        local pinch = 0
        local resumeAt = 0
        local render
        local ready, onScreen, needsFit = false, false, false
        local clipped = {}
        local scrollLocks = {}

        local function releaseScroll()
            for side, previous in scrollLocks do
                if side.Parent then
                    side.ScrollingEnabled = previous
                end
            end
            table.clear(scrollLocks)
        end
        local function stop()
            if render then
                render:Disconnect()
                render = nil
            end
        end
        local function cancelInput()
            mouse, touch, lastPoint, pinch = nil, nil, nil, 0
            releaseScroll()
        end
        local function draw()
            local cp = math.cos(pitch)
            local dir = Vector3.new(math.sin(yaw) * cp, math.sin(pitch), math.cos(yaw) * cp)
            Viewport.Camera.CFrame = CFrame.lookAt(center + dir * radius, center)
        end
        local function syncAngles()
            local offset = Viewport.Camera.CFrame.Position - center
            radius = math.max(offset.Magnitude, 0.001)
            yaw = math.atan2(offset.X, offset.Z)
            pitch = math.asin(math.clamp(offset.Y / radius, -1, 1))
            goalYaw, goalPitch, goalRadius = yaw, pitch, radius
        end
        local function bounds()
            local object = Viewport.Object
            ready = object ~= nil and (object:IsA("BasePart") or object:FindFirstChildWhichIsA("BasePart", true) ~= nil)
            empty.Visible = not ready
            reset.Visible = ready and Info.ShowReset ~= false
            if not ready then
                stop()
                cancelInput()
                return
            end
            local cf, size
            if object:IsA("BasePart") then
                cf, size = object.CFrame, object.Size
            else
                cf, size = object:GetBoundingBox()
            end
            center = cf.Position
            -- Project the oriented box onto each world axis, even for offset pivots.
            extent = (cf.RightVector:Abs() * size.X + cf.UpVector:Abs() * size.Y + cf.LookVector:Abs() * size.Z) * 0.5
        end
        local preferredFov = Viewport.Camera.FieldOfView
        local function fit()
            if ownedCamera == Viewport.Camera and Viewport.AutoFocus then
                Viewport.Camera.FieldOfView = preferredFov
            end
            local size = ViewportFrame.AbsoluteSize
            local aspect = math.max(1, size.X) / math.max(1, size.Y)
            local tanY = math.tan(math.rad(Viewport.Camera.FieldOfView) * 0.5)
            local tanX = tanY * aspect
            local near = math.abs(Viewport.Camera.NearPlaneZ) + 0.02
            local r = math.max(extent.Magnitude, 0.001)
            local distance = 0
            local cp, sp = math.cos(elevation), math.sin(elevation)
            -- Solve the frustum inequalities at all eight corners. A rotating object
            -- uses a yaw-independent horizontal radius to avoid camera breathing.
            for _, sx in { -1, 1 } do
                for _, sy in { -1, 1 } do
                    for _, sz in { -1, 1 } do
                        local x, y, z = extent.X * sx, extent.Y * sy, extent.Z * sz
                        local depth = sp * y + cp * z
                        local height = math.abs(cp * y - sp * z)
                        distance = math.max(distance, depth + 1.14 * math.max(math.abs(x) / tanX, height / tanY))
                    end
                end
            end
            if Viewport.AutoRotate then
                local h = math.sqrt(extent.X ^ 2 + extent.Z ^ 2)
                distance = math.max(
                    distance,
                    sp * extent.Y + h * math.sqrt(cp ^ 2 + (1.14 / tanX) ^ 2),
                    math.abs(sp + 1.14 * cp / tanY) * extent.Y + math.abs(cp - 1.14 * sp / tanY) * h,
                    math.abs(sp - 1.14 * cp / tanY) * extent.Y + math.abs(cp + 1.14 * sp / tanY) * h
                )
            end
            if ownedCamera == Viewport.Camera and Viewport.AutoFocus then
                local minFit = near + r
                if distance < minFit then
                    Viewport.Camera.FieldOfView = math.max(
                        1,
                        math.deg(2 * math.atan(tanY * math.max(0.001, distance - r * 0.5) / (minFit - r * 0.5)))
                    )
                end
            end
            distance = math.max(distance, near + r)
            minRadius = math.max(near + r * 0.25, distance * 0.28)
            maxRadius = distance * 4
            return distance
        end

        local function paused()
            return mouse or touch or pinch > 0 or os.clock() < resumeAt
        end
        local function tickCamera(dt)
            if not onScreen or not ready or Library.Unloaded or Viewport.Destroyed then
                stop()
                return
            end
            local animate = Motion.enabled()
            local spinning = animate and Viewport.AutoRotate and Viewport.RotationSpeed ~= 0
            if spinning and not paused() then
                local step = math.rad(Viewport.RotationSpeed) * dt
                goalYaw += step
                yaw += step
            end
            local alpha = if animate then 1 - math.exp(-dt * 22) else 1
            yaw += (goalYaw - yaw) * alpha
            pitch += (goalPitch - pitch) * alpha
            radius += (goalRadius - radius) * alpha
            local settled = math.abs(goalYaw - yaw) + math.abs(goalPitch - pitch) < 0.0001
                and math.abs(goalRadius - radius) < maxRadius * 0.00001
            if settled then
                yaw, pitch, radius = goalYaw, goalPitch, goalRadius
                if not spinning then
                    stop()
                end
            end
            if not settled or not spinning or not paused() then
                draw()
            end
        end
        local function wake()
            if not ready or not onScreen or Viewport.Destroyed or Library.Unloaded then
                return
            end
            if
                goalYaw == yaw
                and goalPitch == pitch
                and goalRadius == radius
                and not (Motion.enabled() and Viewport.AutoRotate and Viewport.RotationSpeed ~= 0)
            then
                stop()
                return
            end
            if not Motion.enabled() then
                tickCamera(0)
            elseif not render then
                render = RunService.RenderStepped:Connect(tickCamera)
            end
        end
        local function focus(smooth)
            bounds()
            if not ready then
                return
            end
            goalRadius = fit()
            goalYaw = yaw - math.atan2(math.sin(yaw), math.cos(yaw))
            goalPitch = elevation
            needsFit = false
            if not smooth then
                yaw, pitch, radius = goalYaw, goalPitch, goalRadius
                draw()
            end
            wake()
        end
        local function visibility()
            if Viewport.Destroyed or Library.Unloaded then
                stop()
                return
            end
            local pos, size = ViewportFrame.AbsolutePosition, ViewportFrame.AbsoluteSize
            local visible = Viewport.Visible and size.X > 0 and size.Y > 0 and Holder:IsDescendantOf(game)
            local screen = workspace.CurrentCamera
            if screen then
                visible = visible
                    and pos.X < screen.ViewportSize.X
                    and pos.Y < screen.ViewportSize.Y
                    and pos.X + size.X > 0
                    and pos.Y + size.Y > 0
            end
            for _, ancestor in clipped do
                if ancestor:IsA("ScreenGui") then
                    visible = visible and ancestor.Enabled
                elseif not ancestor.Visible then
                    visible = false
                elseif ancestor.ClipsDescendants then
                    local p, s = ancestor.AbsolutePosition, ancestor.AbsoluteSize
                    visible = visible
                        and pos.X < p.X + s.X
                        and pos.Y < p.Y + s.Y
                        and pos.X + size.X > p.X
                        and pos.Y + size.Y > p.Y
                end
                if not visible then
                    break
                end
            end
            onScreen = visible
            if not visible then
                stop()
                cancelInput()
            elseif needsFit then
                focus(false)
            else
                wake()
            end
        end
        local watchers = {}
        local function clearWatchers()
            for _, connection in watchers do
                connection:Disconnect()
            end
            table.clear(watchers)
            table.clear(clipped)
        end
        local function watchParents()
            clearWatchers()
            if Viewport.Destroyed or Library.Unloaded or not Holder.Parent then
                onScreen = false
                cancelInput()
                stop()
                return
            end
            local node = ViewportFrame
            while node do
                if node:IsA("GuiObject") or node:IsA("ScreenGui") then
                    table.insert(clipped, node)
                    local property = if node:IsA("ScreenGui") then "Enabled" else "Visible"
                    table.insert(watchers, node:GetPropertyChangedSignal(property):Connect(visibility))
                    if node:IsA("GuiObject") and node.ClipsDescendants then
                        table.insert(watchers, node:GetPropertyChangedSignal("AbsoluteSize"):Connect(visibility))
                    end
                end
                node = node.Parent
            end
            visibility()
        end
        bind(ViewportFrame.AncestryChanged, watchParents)
        watchParents()
        bind(ViewportFrame:GetPropertyChangedSignal("AbsolutePosition"), visibility)
        bind(ViewportFrame:GetPropertyChangedSignal("AbsoluteSize"), function()
            needsFit = Viewport.AutoFocus
            visibility()
        end)
        Motion.views[Viewport] = visibility
        local function interact()
            resumeAt = os.clock() + 1.25
            wake()
        end
        local function lockScroll()
            if not ready or not onScreen or not Viewport.Interactive then
                return
            end
            for _, side in clipped do
                if side:IsA("ScrollingFrame") and scrollLocks[side] == nil then
                    scrollLocks[side] = side.ScrollingEnabled
                    side.ScrollingEnabled = false
                end
            end
        end
        local function zoomBy(factor)
            goalRadius = math.clamp(goalRadius * factor, minRadius, maxRadius)
            interact()
        end
        bind(reset.Activated, function()
            cancelInput()
            resumeAt = os.clock() + 1.25
            focus(true)
        end)
        bind(ViewportFrame.MouseEnter, lockScroll)
        bind(ViewportFrame.MouseLeave, releaseScroll)
        bind(ViewportFrame.InputBegan, function(input)
            if not (ready and onScreen and Viewport.Interactive) then
                return
            end
            local kind = input.UserInputType
            if kind == Enum.UserInputType.MouseButton2 or kind == Enum.UserInputType.MouseButton1 then
                mouse = kind
            elseif kind == Enum.UserInputType.Touch and not touch and pinch == 0 then
                touch = input
            else
                return
            end
            lastPoint = input.Position
            lockScroll()
            interact()
        end)
        bind(UserInputService.InputEnded, function(input)
            if input.UserInputType == mouse or input == touch then
                cancelInput()
                interact()
            end
        end)
        bind(UserInputService.WindowFocusReleased, cancelInput)
        bind(UserInputService.InputChanged, function(input)
            if not lastPoint or pinch > 0 then
                return
            end
            if input == touch or (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) then
                local delta = input.Position - lastPoint
                lastPoint = input.Position
                local factor = math.pi / math.max(1, ViewportFrame.AbsoluteSize.Y)
                goalYaw -= delta.X * factor
                goalPitch = math.clamp(goalPitch + delta.Y * factor, -pitchLimit, pitchLimit)
                interact()
            end
        end)
        bind(ViewportFrame.InputChanged, function(input)
            if ready and onScreen and Viewport.Interactive and input.UserInputType == Enum.UserInputType.MouseWheel then
                zoomBy(math.exp(-input.Position.Z * 0.14))
            end
        end)
        bind(UserInputService.TouchPinch, function(positions, _, _, state)
            if not (ready and onScreen and Viewport.Interactive) then
                return
            end
            if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                if pinch > 0 then
                    cancelInput()
                    interact()
                end
            elseif #positions >= 2 then
                local separation = math.max(1, (positions[1] - positions[2]).Magnitude)
                if state == Enum.UserInputState.Begin and Library:MouseIsOverFrame(ViewportFrame, positions[1]) then
                    touch, lastPoint, pinch = nil, nil, separation
                    lockScroll()
                    interact()
                elseif pinch > 0 then
                    zoomBy(pinch / separation)
                    pinch = separation
                end
            end
        end)

        local function mount()
            if Viewport.Object then
                Viewport.Object.Parent = ViewportFrame
            end
            bounds()
            if ready then
                if not Viewport.AutoFocus then
                    fit()
                end
                syncAngles()
            end
            needsFit = ready and Viewport.AutoFocus
            visibility()
        end
        mount()

        function Viewport:SetObject(Object: Instance?, Clone: boolean?)
            local nextObject = prepare(Object, Clone)
            cancelInput()
            stop()
            if Viewport.Object and Viewport.Object ~= nextObject then
                Viewport.Object:Destroy()
            end
            Viewport.Object = nextObject
            mount()
            QueueResize(Groupbox)
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Viewport:Focus()
            focus(false)
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(typeof(Camera) == "Instance" and Camera:IsA("Camera"), "Expected a Camera")
            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
            fit()
            syncAngles()
            needsFit = false
        end

        function Viewport:SetCameraCFrame(NewCFrame: CFrame)
            assert(typeof(NewCFrame) == "CFrame", "Expected a CFrame")
            Viewport.Camera.CFrame = NewCFrame
            syncAngles()
            needsFit = false
        end

        function Viewport:GetCameraCFrame(): CFrame
            return Viewport.Camera.CFrame
        end

        function Viewport:Rotate(Yaw: number, Pitch: number?)
            if ready then
                yaw += math.rad(Yaw or 0)
                pitch = math.clamp(pitch - math.rad(Pitch or 0), -pitchLimit, pitchLimit)
                goalYaw, goalPitch = yaw, pitch
                draw()
            end
        end

        function Viewport:Zoom(Amount: number)
            assert(typeof(Amount) == "number", "Amount must be a number.")
            if ready then
                Viewport:SetDistance(math.max(minRadius, radius - Amount))
            end
        end

        function Viewport:LookAt(Target: Vector3?)
            if Target or ready then
                Viewport.Camera.CFrame = CFrame.lookAt(Viewport.Camera.CFrame.Position, Target or center)
            end
        end

        function Viewport:SetDistance(Distance: number)
            assert(typeof(Distance) == "number" and Distance > 0, "Distance must be greater than 0.")
            if ready then
                radius = math.clamp(Distance, minRadius, maxRadius)
                goalRadius = radius
                draw()
            end
        end

        function Viewport:GetDistance(): number
            return if ready then (Viewport.Camera.CFrame.Position - center).Magnitude else 0
        end

        function Viewport:SetFieldOfView(FieldOfView: number)
            assert(typeof(FieldOfView) == "number", "FieldOfView must be a number.")
            Viewport.Camera.FieldOfView = math.clamp(FieldOfView, 1, 120)
            preferredFov = Viewport.Camera.FieldOfView
            if ready then
                fit()
            end
        end

        function Viewport.SetAutoRotate(view, enabled: boolean, speed: number?)
            local starting = enabled and not view.AutoRotate
            view.AutoRotate = enabled
            view.RotationSpeed = speed or view.RotationSpeed
            if ready and starting and view.AutoFocus then
                goalRadius = fit()
            end
            wake()
        end

        function Viewport.SetLighting(view, ambient: Color3?, color: Color3?, direction: Vector3?)
            if view.Destroyed then
                return
            end
            ViewportFrame.Ambient = ambient or ViewportFrame.Ambient
            ViewportFrame.LightColor = color or ViewportFrame.LightColor
            ViewportFrame.LightDirection = direction or ViewportFrame.LightDirection
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
            if not Interactive then
                cancelInput()
            end
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible
            Holder.Visible = Visible
            visibility()
            QueueResize(Groupbox)
        end

        local function cleanup()
            stop()
            cancelInput()
            clearWatchers()
            Motion.views[Viewport] = nil
            for _, connection in Viewport.Connections do
                connection:Disconnect()
            end
            table.clear(Viewport.Connections)
            if ownedCamera then
                ownedCamera:Destroy()
                ownedCamera = nil
            end
        end
        bind(Holder.Destroying, cleanup)

        QueueResize(Groupbox)

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            if Viewport.Destroyed then
                return
            end
            Viewport.Destroyed = true
            cleanup()

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Viewport)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Connections = {},
            Destroyed = false,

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
            BackgroundTransparency = Image.BackgroundTransparency,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Box,
            })
        )
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local Icon = Library:GetCustomIcon(Image.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local ImageLabel = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ScaleType = Image.ScaleType,
            Parent = Box,
        })
        FillInstance(ImageContent(Icon), ImageLabel)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            FillInstance(ImageContent(Icon), ImageLabel)
            Image.Image = Icon.Url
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
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Image)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Connections = {},
            Destroyed = false,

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
            BorderSizePixel = Style.Stroke,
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
            QueueResize(Groupbox)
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
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        function Video:Destroy()
            Video.Destroyed = true

            if Video.Connections then
                for _, Connection in Video.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Video)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Video
    end

    -- Charts share the passthrough layout and lifetime. No per-chart render loop.
    function Funcs:AddChart(Idx, Info)
        if self.Destroyed then
            return nil
        end
        Info = Info or {}
        local bars = Info.Mode == "Bars"
        local grid = Style.Grid
        local canvas = New("Frame", {
            Name = "Chart",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
        })
        local chart = self:AddUIPassthrough(Idx, {
            Instance = canvas,
            Height = Info.Height or grid * 34,
            Visible = Info.Visible ~= false,
        })
        local function caption(name, right, bottom, large)
            local y = if bottom then 1 else 0
            return New("TextLabel", {
                Name = name,
                BackgroundTransparency = 1,
                FontFace = "Mono",
                TextSize = if large then Style.Readout else Style.Tick,
                TextColor3 = if large then "FontColor" else "SecondaryColor",
                Text = "",
                RichText = false,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
                AnchorPoint = Vector2.new(0, y),
                Position = UDim2.new(if right then 0.55 else 0, if right then 0 else grid, y, 0),
                Size = UDim2.new(if right then 0.45 else 0.55, -grid, 0, if bottom then grid * 4 else grid * 8),
                Parent = canvas,
            })
        end
        local value = caption("Value", false, false, true)
        local stats = caption("Range", true, false, false)
        local first = caption("Start", false, true, false)
        local last = caption("End", true, true, false)
        first.Text = Info.StartLabel or ""
        last.Text = Info.EndLabel or ""
        local plot = New("Frame", {
            Name = "Plot",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(grid * 2, grid * 10),
            Size = UDim2.new(1, -grid * 4, 1, -grid * 16),
            Parent = canvas,
        })
        local capacity = math.clamp(math.floor(Info.Capacity or Style.Samples), 2, 64)
        local line, dot
        local columns = {}
        local points = table.create(capacity)
        local samples: { number } = table.create(capacity, 0)
        local count, head = 0, 0
        local format = "%." .. math.clamp(math.floor(Info.Decimals or 0), 0, 3) .. "f"
        for row = 0, 3 do
            New("Frame", {
                BackgroundColor3 = "OutlineColor",
                BackgroundTransparency = if row == 3 then 0 else 0.45,
                Position = UDim2.fromScale(0, row / 3),
                Size = UDim2.new(1, 0, 0, Style.Stroke),
                Parent = plot,
            })
        end
        if bars then
            for index = 1, capacity do
                columns[index] = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = UDim2.fromScale((index - 0.5) / capacity, 1),
                    BackgroundColor3 = if index == capacity then "FontColor" else "AccentColor",
                    BackgroundTransparency = if index == capacity then 0 else 0.18 + (1 - index / capacity) * 0.45,
                    Visible = false,
                    Parent = plot,
                })
            end
        else
            line = New("Path2D", {
                Name = "Trace",
                Color3 = "AccentColor",
                Thickness = Style.Stroke * 2,
                Visible = false,
                ZIndex = plot.ZIndex + 1,
                Parent = plot,
            })
            capacity = math.min(capacity, line:GetMaxControlPoints())
            dot = New("Frame", {
                BackgroundColor3 = "FontColor",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(grid + 2, grid + 2),
                ZIndex = plot.ZIndex + 2,
                Visible = false,
                Parent = plot,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
        end

        local suffix = if Info.Unit then " " .. Info.Unit else ""
        local step = 1 / (capacity - 1)
        local previousSizes = table.create(capacity)
        local visibleCount = 0
        local function sample(i: number): number
            return samples[(head - count + i - 1) % capacity + 1]
        end
        local function draw()
            if count == 0 then
                visibleCount = 0
                value.Text = "—"
                stats.Text = ""
                if line then
                    line.Visible = false
                    dot.Visible = false
                end
                for _, column in columns do
                    column.Visible = false
                end
                return
            end
            local low, high = samples[head], samples[head]
            for i = 1, count do
                local n = sample(i)
                low = math.min(low, n)
                high = math.max(high, n)
            end
            local margin = math.max((high - low) * 0.15, math.abs(high) * 0.025, 0.1)
            local lower = Info.Min or (if bars then math.min(low, 0) else low - margin)
            local upper = Info.Max or high + margin
            local span = math.max(upper - lower, 0.0001)
            value.Text = string.format(format, samples[head]) .. suffix
            stats.Text = string.format(format, low) .. " – " .. string.format(format, high)
            local start = capacity - count
            if bars and visibleCount ~= count then
                for i = 1, capacity do
                    columns[i].Visible = i > start
                end
                visibleCount = count
            end
            for i = 1, count do
                local n = sample(i)
                local height: number = math.clamp((n - lower) / span, 0, 1)
                local slot = start + i
                if bars then
                    local column = columns[slot]
                    if previousSizes[slot] ~= height then
                        previousSizes[slot] = height
                        column.Size = UDim2.fromScale(0.68 / capacity, height)
                    end
                else
                    local position = UDim2.fromScale((slot - 1) * step, 1 - height)
                    local slope = 0
                    if i > 1 and i < count then
                        local a, b = n - sample(i - 1), sample(i + 1) - n
                        if a * b > 0 then
                            slope = math.sign(a) * math.min(math.abs(a), math.abs(b)) / span
                        end
                    end
                    slope = math.clamp(slope, -3 * math.min(height, 1 - height), 3 * math.min(height, 1 - height))
                    points[i] = Path2DControlPoint.new(
                        position,
                        UDim2.fromScale(-step / 3, slope / 3),
                        UDim2.fromScale(step / 3, -slope / 3)
                    )
                    if i == count then
                        dot.Position = position
                        dot.Visible = true
                    end
                end
            end
            if line then
                if count > 1 then
                    line:SetControlPoints(points)
                end
                line.Visible = count > 1
            end
        end

        local function append(n: number): boolean
            if type(n) ~= "number" or not (math.abs(n) < math.huge) then
                return false
            end
            head = head % capacity + 1
            samples[head] = n
            count = math.min(count + 1, capacity)
            return true
        end
        function chart.Push(target, n)
            if not target.Destroyed and not Library.Unloaded and append(n) then
                draw()
            end
        end
        function chart.SetValues(target, values)
            if target.Destroyed or Library.Unloaded then
                return
            end
            head, count = 0, 0
            table.clear(points)
            for _, n in ipairs(values) do
                append(n)
            end
            draw()
        end
        chart:SetValues(Info.Values or {})
        return chart
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        if self.Destroyed then return nil end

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
            Connections = {},
            Destroyed = false,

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

        QueueResize(Groupbox)

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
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
            QueueResize(Groupbox)
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        function Passthrough:Destroy()
            Passthrough.Destroyed = true

            if Passthrough.Connections then
                for _, Connection in Passthrough.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Passthrough)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        if self.Destroyed then return nil end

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
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {}
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            QueueResize(Groupbox)
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                end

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
                QueueResize(Depbox)
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        table.insert(Depbox.Connections, DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            QueueResize(Depbox)
        end))

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        table.insert(Depbox.Connections, DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            QueueResize(Depbox)
        end))

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in Depbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepboxContainer then
                DepboxContainer:Destroy()
            end

            local ElemIdx = table.find(Groupbox.DependencyBoxes, Depbox)
            if ElemIdx then
                table.remove(Groupbox.DependencyBoxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, Depbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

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
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Connections = {},
            Destroyed = false,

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
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
            if Groupbox.RefreshBoxHolderLayout then
                Groupbox.RefreshBoxHolderLayout()
            end
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                end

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
                QueueSearchUpdate()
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
        table.insert(Library.DependencyBoxes, DepGroupbox :: any)

        function DepGroupbox:Destroy()
            DepGroupbox.Destroyed = true

            if DepGroupbox.Connections then
                for _, Connection in DepGroupbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in DepGroupbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in DepGroupbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepGroupboxContainer then
                DepGroupboxContainer:Destroy()
            end

            local ElemIdx = table.find(Tab.DependencyGroupboxes, DepGroupbox)
            if ElemIdx then
                table.remove(Tab.DependencyGroupboxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, DepGroupbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace :: any)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()

    for _, Label in Labels do
        if Label.DoesWrap then
            Label:Display()
            Label.Parent:Resize()
        end
    end

    if Library.Window and Library.Window.RefreshTitleSize then
        Library.Window:RefreshTitleSize()
    end
end

function Library:SetBackgroundImage(Image: string | number)
    assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number got " .. typeof(Image))

    Library.Scheme.BackgroundImage = Image
    if Library.Window then
        Library.Window:SetBackgroundImage(Image)
    end

    Library:UpdateColorsUsingRegistry()
end

local function GetNotifySide(): (boolean, boolean)
    local Side = tostring(Library.NotifySide):lower()
    return Side:find("left") ~= nil, Side:find("bottom") ~= nil
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft, IsBottom = GetNotifySide()
    local XScale, YScale, YSign = IsLeft and 0 or 1, IsBottom and 1 or 0, IsBottom and -1 or 1
    local RunningY = 0

    for _, FakeBackground in NotifyOrder do
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        local Target = UDim2.new(XScale, 0, YScale, RunningY * YSign)
        if Snap or not Data.PositionInitialized then
            FakeBackground.Position = Target
            Data.PositionInitialized = true

        elseif FakeBackground.Position ~= Target then
            Motion.create(FakeBackground, Library.NotifyTweenInfo, {
                Position = Target,
            }):Play()
        end

        RunningY = RunningY + FakeBackground.AbsoluteSize.Y / Library.DPIScale + 8
    end
end

function Library:SetNotifySide(Side: "Left" | "Right" | "TopLeft" | "TopRight" | "BottomLeft" | "BottomRight" | string)
    Library.NotifySide = Side

    local IsLeft, IsBottom = GetNotifySide()
    local Anchor = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0)
    NotificationArea.AnchorPoint = Anchor
    NotificationArea.Position = UDim2.new(Anchor.X, IsLeft and 6 or -6, Anchor.Y, IsBottom and -6 or 6)

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = Anchor
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Data: { [string]: any } = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        local marks = { Info = "[i]", Success = "[+]", Warning = "[!]", Error = "[x]" }
        local mark = marks[Info.Kind]
        Data.Title = if Info.Title then tostring(Info.Title) else nil
        if mark then
            Data.Title = mark .. "  " .. (Data.Title or Info.Kind)
        end
        Data.TitleColor = Info.TitleColor

        Data.Description = if Info.Description then tostring(Info.Description) else nil
        Data.DescriptionColor = Info.DescriptionColor

        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist

        Data.Callback = typeof(Info.Callback) == "function" and Info.Callback or nil
        Data.Closable = Info.Closable == true

        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        Data.IconColor = Info.IconColor

        Data.Volume = tonumber(Info.Volume) or 3
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
        Data.Volume = select(4, ...) or 3
    end
    -- icone conforme o tipo do aviso
    local kind = typeof(Info) == "table" and Info.Kind or nil
    local styles = {
        Info = { "info" }, Success = { "circle-check", Color3.fromRGB(90, 220, 130) },
        Warning = { "triangle-alert", Color3.fromRGB(255, 200, 80) }, Error = { "circle-x", Color3.fromRGB(255, 95, 95) },
    }
    if not Data.Icon and not Data.BigIcon then
        local style = kind and styles[kind] or { "bell" }
        if Library:GetCustomIcon(style[1]) then
            Data.Icon = style[1]
            Data.IconColor = Data.IconColor or style[2] or "AccentColor"
            if kind then
                Data.Title = tostring(Info.Title or kind)
            else
                Data.Title = Data.Title or "Lunaris"
            end
        end
    end

    -- Impede que o aviso de Line Lag seja duplicado enquanto ainda estiver ativo.
    local notificationText = (tostring(Data.Title or "") .. " " .. tostring(Data.Description or "")):lower():gsub("[^%w]", "")
    if notificationText:find("linelag", 1, true) then
        for _, existingData in pairs(Library.Notifications) do
            if existingData and not existingData.Destroyed then
                local existingText = (tostring(existingData.Title or "") .. " " .. tostring(existingData.Description or "")):lower():gsub("[^%w]", "")
                if existingText:find("linelag", 1, true) then
                    return existingData
                end
            end
        end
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

    local IsLeft, IsBottom = GetNotifySide()
    local FakeBackground = New("Frame", {
        AnchorPoint = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "MainColor",
        Position = IsLeft and UDim2.new(-1, -8, 0, 0) or UDim2.new(1, 8, 0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    local NotifyStroke = Library:AddOutline(Holder)

    local ContentHolder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = ContentHolder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = ContentHolder,
    })

        local CloseButton
    if Data.Closable then
        CloseButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.new(1, -8, 0, 8),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 6,
            BackgroundTransparency = 1,
            Parent = Holder,
        }, true)

        CloseButton.MouseEnter:Connect(function()
            TweenIcon(CloseButton, { ImageTransparency = 0 })
        end)
        CloseButton.MouseLeave:Connect(function()
            TweenIcon(CloseButton, { ImageTransparency = 0.5 })
        end)
        CloseButton.MouseButton1Click:Connect(function()
            Data:Destroy("user")
        end)
    end
    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentHolder,
    })

    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = Library:CreateIcon(ParsedIcon, {
                Size = UDim2.fromOffset(24, 24),
                ImageColor3 = Data.IconColor or "AccentColor",
                Parent = ContentContainer,
            })
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = TextContainer,
    })

    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = Library:CreateIcon(ParsedIcon, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                ImageColor3 = Data.IconColor or "FontColor",
                Parent = TitleContainer,
            })
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (IconLabel and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextColor3 = Data.TitleColor or "FontColor",
            TextSize = Style.Caption,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextColor3 = Data.DescriptionColor or "SecondaryColor",
            TextSize = Style.Small,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = TextContainer,
        })
    end

    Library.FX.notify(Holder, NotifyStroke, Title)

    function Data:Resize()
        local ExtraWidth = BigIconLabel and 32 or 0
        local IconWidth = IconLabel and 21 or 0
        local CloseWidth = Data.Closable and 20 or 0
        local MaxTextWidth = math.max(
            40,
            (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth - CloseWidth
        )

        if Title then
            local X, Y = Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, MaxTextWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y = Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, MaxTextWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24 + ExtraWidth + CloseWidth, 0)

        if Library.Notifications[FakeBackground] then
            task.defer(function()
                if Data.Destroyed or not FakeBackground.Parent then
                    return
                end

                if FakeBackground.AbsoluteSize.Y <= 0 then
                    task.defer(function()
                        if Data.Destroyed or not FakeBackground.Parent then
                            return
                        end

                        Library:UpdateNotificationPositions(true)
                    end)
                    return
                end

                Library:UpdateNotificationPositions(true)
            end)
        end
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

    function Data:Destroy(Reason)
        if Data.Destroyed then
            return
        end

        Reason = Reason or "script"
        Data.Destroyed = true

        if Data.Callback then
            pcall(Data.Callback, Reason)
        end

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        if FakeBackground then
            local Idx = table.find(NotifyOrder, FakeBackground)
            if Idx then
                table.remove(NotifyOrder, Idx)
            end
        end

        Library:UpdateNotificationPositions()

        Motion.create(Holder, Library.NotifyTweenInfo, {
                Position = GetNotifySide() and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(if Motion.enabled() then Library.NotifyTweenInfo.Time else 0, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, Style.Grid * 2),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = ContentHolder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, Style.Stroke * 2),
        Parent = TimerHolder,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })
    New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = TimerBar })
    New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = TimerFill })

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
            Volume = tonumber(Data.Volume) or 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Data.Holder = Holder

    -- Evita uma pilha infinita: mantém no máximo quatro notificações ativas.
    while #NotifyOrder >= 4 do
        local oldest = NotifyOrder[1]
        local oldestData = oldest and Library.Notifications[oldest]
        if oldestData then
            oldestData:Destroy("overflow")
        else
            table.remove(NotifyOrder, 1)
            if oldest then Library.Notifications[oldest] = nil end
        end
    end

    table.insert(NotifyOrder, FakeBackground)
    Library.Notifications[FakeBackground] = Data

    Data:Resize()

    FakeBackground.Visible = true
    Motion.create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.defer(function()
        if not Data.Destroyed then
            Library:UpdateNotificationPositions(true)
        end
    end)

    task.delay(if Motion.enabled() then Library.NotifyTweenInfo.Time else 0, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            if not Data.Destroyed and not Library.Unloaded then
                Motion.timer(TimerFill, Data.Time, true)
            end
            task.wait(Data.Time)
        end

        Data:Destroy("timer")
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
    Library.MinSize = Vector2.new(math.min(WindowInfo.MinContainerWidth, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)

    local TabButtonsStyle = WindowInfo.TabButtonsStyle

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64 + TabButtonsStyle.Padding * 2, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.CompactWidthActivation)
    WindowInfo.SnapDistance = math.max(0, WindowInfo.SnapDistance)
    WindowInfo.SnapMargin = math.max(0, WindowInfo.SnapMargin)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.ShowCustomCursor = WindowInfo.ShowCustomCursor
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    Library.Animations = WindowInfo.Animations
    Library.TabTransitionInfo = TweenInfo.new(
        math.clamp(WindowInfo.TabTransitionTime or Style.Slow, Style.Fast, Style.Slow),
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    Library.TabSwipeOffset = math.max(1, WindowInfo.TabSwipeOffset or Style.Travel)
    Library.TabSwipeFrom = WindowInfo.TabSwipeFrom or "right"

    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local DividerLine
    local TitleHolder
    local WindowTitle
    local subtitleLabel
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local Container
    local BackgroundImage
    local HasBackgroundImage = false
    local syncBackground
    local BottomBackground
    local BottomBackgroundCorner
    local FooterLabel
    local TopBar
    local WindowSnapConfig = {
        Enabled = WindowInfo.Snapping,
        Distance = WindowInfo.SnapDistance,
        Margin = WindowInfo.SnapMargin,
        AvoidCoreGui = WindowInfo.SnapAvoidCoreGui,
    }

    local InitialLeftWidth = math.ceil(WindowInfo.Size.X.Offset * 0.3)
    local IsCompact = WindowInfo.SidebarCompacted
    local SidebarWidth = 148
    local LastExpandedWidth = InitialLeftWidth
    local RefreshWindowTitleSize

    do
        local KeybindFrame, KeybindContainer, _, KeybindDivider, KeybindLabelPadding = Library:AddDraggableMenu("Keybinds")
        KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        KeybindFrame.Visible = false
        KeybindLabelPadding.PaddingRight = UDim.new(0, 34)

        local HeaderButtons = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(0, 22),
            ZIndex = 2,
            Parent = KeybindFrame,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = HeaderButtons,
        })

        local SettingsButton = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(18, 18),
            Visible = false,
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local CollapseButton = Library:CreateIcon(ArrowIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 2,
            Rotation = 180,
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local SettingsFrame, SettingsContainer, _, _, SettingsLabelPadding = Library:AddDraggableMenu("Visible Keybinds")
        SettingsFrame.Visible = false
        SettingsLabelPadding.PaddingRight = UDim.new(0, 34)

        local CloseSettingsButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = SettingsFrame,
        }, true)

        local KeybindMenu = {
            VisibilityControl = false,
            Collapsed = false,
            SettingsOpen = false,
            Frame = KeybindFrame,
            Container = KeybindContainer,
            SettingsFrame = SettingsFrame,
            SettingsContainer = SettingsContainer,
        }

        function KeybindMenu:RefreshSettings()
            for _, Child in SettingsContainer:GetChildren() do
                if Child:IsA("GuiObject") and not Child:IsA("UIListLayout") and not Child:IsA("UIPadding") then
                    Child:Destroy()
                end
            end

            for Idx, Option in Options do
                if Option.Type ~= "KeyPicker" or Option.NoUI == true then
                    continue
                end

                local Holder = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 16),
                    Text = "",
                    Parent = SettingsContainer,
                })

                local Visible = Option.MenuVisible ~= false
                New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(22, 0),
                    Size = UDim2.fromScale(0, 1),
                    Text = ("[%s] %s (%s)"):format(
                        Option.DisplayValue or Option.Value or "None",
                        Option.Text or tostring(Idx),
                        Option.Mode or "Toggle"
                    ),
                    TextSize = Style.Small,
                    TextTransparency = Visible and 0 or 0.5,
                    Parent = Holder,
                })

                local Checkbox = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Holder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = Checkbox,
                    })
                )
                New("UIStroke", {
                    Color = "OutlineColor",
                    Parent = Checkbox,
                })

                Library:CreateIcon(CheckIcon, {
                    ImageColor3 = "FontColor",
                    ImageTransparency = Visible and 0 or 1,
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    Parent = Checkbox,
                })

                Holder.MouseButton1Click:Connect(function()
                    local Picker = Options[Idx]
                    if not (Picker and Picker.Type == "KeyPicker" and Picker.SetMenuVisibility) then
                        return
                    end

                    Picker:SetMenuVisibility(Picker.MenuVisible == false)
                end)
            end
        end

        function KeybindMenu:SetCollapsed(Collapsed: boolean)
            Collapsed = Collapsed == true
            KeybindMenu.Collapsed = Collapsed

            KeybindContainer.Visible = not Collapsed
            KeybindDivider.Visible = not Collapsed

            if Collapsed then
                local Width = math.max(160, KeybindFrame.AbsoluteSize.X / Library.DPIScale)
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.None
                KeybindFrame.Size = UDim2.fromOffset(Width, 34)
                CollapseButton.Rotation = 0
            else
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.XY
                KeybindFrame.Size = UDim2.fromOffset(0, 0)
                CollapseButton.Rotation = 180
            end
        end

        function KeybindMenu:ToggleCollapsed()
            KeybindMenu:SetCollapsed(not KeybindMenu.Collapsed)
        end

        function KeybindMenu:SetSettingsOpen(Open: boolean)
            Open = Open == true
            if Open and not KeybindMenu.VisibilityControl then
                return
            end

            KeybindMenu.SettingsOpen = Open
            SettingsFrame.Visible = Open

            if Open then
                KeybindMenu:RefreshSettings()

                local Bounds = Floats.AbsoluteSize
                local Pos = KeybindFrame.AbsolutePosition - Floats.AbsolutePosition
                local Size = KeybindFrame.AbsoluteSize
                local SettingsSize = SettingsFrame.AbsoluteSize

                local X = Pos.X + Size.X + 8
                if X + SettingsSize.X > Bounds.X then
                    X = Pos.X - SettingsSize.X - 8
                end

                SettingsFrame.Position = UDim2.fromOffset(
                    math.clamp(X, 0, math.max(0, Bounds.X - SettingsSize.X)),
                    math.clamp(Pos.Y, 0, math.max(0, Bounds.Y - SettingsSize.Y))
                )
            end
        end

        function KeybindMenu:ToggleSettings()
            KeybindMenu:SetSettingsOpen(not KeybindMenu.SettingsOpen)
        end

        function KeybindMenu:SetVisibilityControl(Enabled: boolean)
            Enabled = Enabled == true
            KeybindMenu.VisibilityControl = Enabled
            SettingsButton.Visible = Enabled
            KeybindLabelPadding.PaddingRight = UDim.new(0, Enabled and 56 or 34)

            if not Enabled then
                KeybindMenu:SetSettingsOpen(false)
            end
        end

        function KeybindMenu:Destroy()
            local DraggableIndex = table.find(Library.DraggableElements, SettingsFrame)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end

            SettingsFrame:Destroy()
            KeybindMenu.SettingsFrame = nil
            KeybindMenu.SettingsContainer = nil
            KeybindMenu.SettingsOpen = false
            Library.KeybindMenu = nil
        end

        SettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleSettings()
        end)
        CollapseButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleCollapsed()
        end)
        CloseSettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:SetSettingsOpen(false)
        end)

        Library.KeybindFrame = KeybindFrame
        Library.KeybindContainer = KeybindContainer
        Library.KeybindMenu = KeybindMenu

        MainFrame = New("TextButton", {
            BackgroundColor3 = function()
                return Library.Scheme.BackgroundColor
            end,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = MainFrame,
            })
        )
        do
            local border = Library:AddOutline(MainFrame)
            border.Color = Library.Scheme.AccentColor
            border.Thickness = 1.8
            Library:AddToRegistry(border, { Color = "AccentColor" })
            Library.FX.spin(border, 70)
        end
        Library:MakeLine(MainFrame, {
            Position = UDim2.fromOffset(0, 48),
            Size = UDim2.new(1, 0, 0, 1),
        })

        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            Position = UDim2.fromOffset(SidebarWidth, 49),
            Size = UDim2.new(0, 1, 1, -70),
            Parent = MainFrame,
            ZIndex = 2
        })

        local BackgroundIcon = Library:GetCustomIcon(WindowInfo.BackgroundImage)
        HasBackgroundImage = BackgroundIcon ~= nil
        BackgroundImage = New("ImageLabel", {
            Active = false,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = Overlay.ZIndex + 1,
            BackgroundTransparency = 1,
            ImageTransparency = 0.75,
            Visible = false,
            Parent = ScreenGui,
        })
        FillInstance(ImageContent(BackgroundIcon), BackgroundImage)

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BackgroundImage,
            })
        )

        syncBackground = function()
            local show = HasBackgroundImage and MainFrame.Visible
            if BackgroundImage.Visible ~= show then
                BackgroundImage.Visible = show
            end
            if show then
                local pos, size = MainFrame.AbsolutePosition, MainFrame.AbsoluteSize
                BackgroundImage.Position = UDim2.fromOffset(pos.X, pos.Y)
                BackgroundImage.Size = UDim2.fromOffset(size.X, size.Y)
            end
        end
        for _, property in { "Visible", "AbsolutePosition", "AbsoluteSize" } do
            Library:GiveSignal(MainFrame:GetPropertyChangedSignal(property):Connect(syncBackground))
        end
        syncBackground()

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Top Bar \\-
        TopBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 48),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true, WindowSnapConfig)

        --// Title \\--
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
            WindowIcon = Library:CreateIcon(Library:GetCustomIcon(WindowInfo.Icon), {
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
        elseif WindowInfo.ShowLogo then
            WindowIcon = New("Frame", {
                BackgroundTransparency = 1,
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
            for column, height in { 3, 5, 4 } do
                New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = UDim2.new(0.5, (column - 2) * (Style.Grid + 2), 0.5, Style.Grid * 2),
                    Size = UDim2.fromOffset(Style.Grid, Style.Grid * height),
                    BackgroundColor3 = column == 1 and "SecondaryColor" or "AccentColor",
                    Parent = WindowIcon,
                })
            end
        end

        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Text = WindowInfo.Title,
            TextSize = Style.WindowTitle,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = WindowInfo.Subtitle ~= "" and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
            Parent = TitleHolder,
        })

        Library.FX.slide(WindowTitle, function() return Library.Scheme.AccentColor end, 0.6)

        RefreshWindowTitleSize = function()
            local IconWidth = 0
            if WindowIcon and WindowIcon.Visible then
                IconWidth = WindowIcon.Size.X.Offset + 6
            end

            local MaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - IconWidth - 12)
            local NaturalWidth = Library:GetTextBounds(WindowTitle.Text, Library.Scheme.Font, WindowTitle.TextSize)
            WindowTitle.Size = if subtitleLabel
                then UDim2.fromOffset(MaxWidth, Style.Grid * 9)
                else UDim2.new(0, math.min(NaturalWidth, MaxWidth), 1, 0)
        end
        RefreshWindowTitleSize()
        
        --// Top Right Bar \\--
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -49, 0.5, 0),
            Size = UDim2.new(1, -InitialLeftWidth - 57 - 1, 1, -16),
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
            TextSize = Style.Small,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextWrapped = true,
            TextSize = Style.Small,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.5,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Search",
            Size = WindowInfo.SearchbarSize,
            TextScaled = true,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Shrink,
            Parent = SearchBox,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        local SearchBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        Library:GiveSignal(SearchBox.Focused:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "AccentColor"
            Motion.create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        Library:GiveSignal(SearchBox.FocusLost:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "OutlineColor"
            Motion.create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            Library:CreateIcon(SearchIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = SearchBox,
            })
        end

        if MoveIcon then
            Library:CreateIcon(MoveIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "OutlineColor",
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = TopBar,
            })
        end

        --// Bottom Bar \\--
        local BottomClip = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 3,
            Parent = MainFrame,
        })

        BottomBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = function()
                return Library.Scheme.SidebarColor
            end,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, math.max(20, WindowInfo.CornerRadius * 2)),
            ZIndex = 3,
            Parent = BottomClip,
        })
        Library:MakeLine(MainFrame, {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, -20),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 3,
        })

        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 4,
            Parent = MainFrame,
        })
        BottomBackgroundCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
            BottomRightRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = BottomBackground,
        })

        --// Footer \\-
        FooterLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = WindowInfo.Footer,
            TextSize = Style.Small,
            TextColor3 = "SecondaryColor",
            FontFace = "Mono",
            Parent = BottomBar,
        })

        --// Resize Button \\--
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -WindowInfo.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    Tab:Resize(true)
                end
            end)
        end

        Library:CreateIcon(ResizeIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })

        --// Tabs (sidebar fixa na esquerda) \\--
        print("[Basalt] sidebar v2")
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "SidebarColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 49),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarImageTransparency = 0,
            ScrollBarThickness = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Size = UDim2.new(0, SidebarWidth, 1, -70),
            Parent = MainFrame,
        })
        Library.BasaltSidebar = Tabs
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Top,
            Padding = UDim.new(0, TabButtonsStyle.Gap),
            Parent = Tabs,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = Tabs,
        })

        --// Container \\--
Container = New("Frame", {
    AnchorPoint = Vector2.new(0, 0),
    BackgroundColor3 = function()
        return Library.Scheme.BackgroundColor
    end,
    ClipsDescendants = true,
    Name = "Container",
    Position = UDim2.fromOffset(SidebarWidth, 49),
    Size = UDim2.new(1, -SidebarWidth, 1, -70),
    Parent = MainFrame,
})
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })

        Library.WindowContainer = Container
        local pattern = WindowInfo.Pattern
        if pattern == "Grid" or pattern == "Dots" or pattern == "Hatch" then
            local layer = New("Frame", {
                Name = "Pattern",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                ClipsDescendants = true,
                Parent = Container,
            })
            local function draw(x, y, size, angle)
                New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(x, y),
                    Size = size,
                    Rotation = angle,
                    BackgroundColor3 = "OutlineColor",
                    BackgroundTransparency = 0.6,
                    Parent = layer,
                })
            end
            local unit = Style.Stroke
            if pattern == "Dots" then
                for x = 1, 15 do
                    for y = 1, 15 do
                        draw(x / 16, y / 16, UDim2.fromOffset(unit * 2, unit * 2), 0)
                    end
                end
            elseif pattern == "Grid" then
                for n = 1, 15 do
                    draw(n / 16, 0.5, UDim2.new(0, unit, 1, 0), 0)
                    draw(0.5, n / 16, UDim2.new(1, 0, 0, unit), 0)
                end
            else
                for n = -16, 32 do
                    draw(n / 16, 0.5, UDim2.new(0, unit, 2, 0), 30)
                end
            end
        end
    end

    --// Window Table \\--
    local Window = {}
    local FadeGroup

    local function SetUICorner(UICorner, Corner, HalfValue)
        local Current = UICorner[Corner]
        if Current.Offset == 0 and Current.Scale == 0 then
            return
        end

        UICorner[Corner] = HalfValue
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
        RefreshWindowTitleSize()
    end

    function Window:RefreshTitleSize()
        RefreshWindowTitleSize()
    end

    function Window:SetBackgroundImage(Image: string)
        local ValidIcon = false

        if typeof(Image) == "string" then
            local BackgroundIcon = Library:GetCustomIcon(Image)

            if BackgroundIcon then
                ValidIcon = true

                FillInstance(ImageContent(BackgroundIcon), BackgroundImage)
            elseif Image:match("http://") or Image:match("https://") then
                local RawFileName = Image:match("(.+)%..+$")
                local _, Domain = Image:match("^(https?://)([^/]+)");

                if RawFileName and Domain then
                    local Extention = string.sub(Image, #RawFileName + 1, #Image)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and Image:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = Domain .. FileName
                        if #AssetName > 255 then
                            local NewLength = 255 - #Domain - #Extention
                            if NewLength < 0 then
                                AssetName = Domain .. Extention
                            else
                                AssetName = Domain .. string.sub(FileName:sub(1, #FileName - #Extention), 1, NewLength) .. Extention
                            end
                        end

                        if CustomImageManagerAssets[FileName] == nil then
                            CustomImageManager.AddAsset(FileName, 0, Image)
                        else
                            CustomImageManager.DownloadAsset(FileName, true)
                        end

                        FillInstance(ImageContent({ Url = CustomImageManager.GetAsset(FileName) }), BackgroundImage)
                    end
                end
            end
        end

        if not ValidIcon then
            FillInstance(ImageContent(nil), BackgroundImage)
        end

        HasBackgroundImage = ValidIcon
        syncBackground()
        WindowInfo.BackgroundImage = Image
    end

    function Window:SetFooter(Footer: string)
        assert(typeof(Footer) == "string", "Expected string for footer got: " .. typeof(Footer))

        FooterLabel.Text = Footer
        WindowInfo.Footer = Footer
    end

    function Window:SetAlwaysOnTop(Enabled: boolean)
        WindowInfo.AlwaysOnTop = Enabled == true
        SetAlwaysOnTop(Library.ScreenGui, WindowInfo.AlwaysOnTop)
    end

    function Window:SetSnapping(Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean?)
        WindowInfo.Snapping = Enabled == true
        WindowSnapConfig.Enabled = WindowInfo.Snapping

        if Distance then
            WindowInfo.SnapDistance = math.max(0, Distance)
            WindowSnapConfig.Distance = WindowInfo.SnapDistance
        end

        if Margin then
            WindowInfo.SnapMargin = math.max(0, Margin)
            WindowSnapConfig.Margin = WindowInfo.SnapMargin
        end

        if AvoidCoreGui ~= nil then
            WindowInfo.SnapAvoidCoreGui = AvoidCoreGui == true
            WindowSnapConfig.AvoidCoreGui = WindowInfo.SnapAvoidCoreGui
        end
    end

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.min(Radius, 20)

        local RadiusUDim = UDim.new(0, Radius)
        for _, UICorner in Library.Corners do
            UICorner.CornerRadius = RadiusUDim
        end

        for _, UICorner in Library.SpecificCorners do
            SetUICorner(UICorner, "TopRightRadius", RadiusUDim)
            SetUICorner(UICorner, "TopLeftRadius", RadiusUDim)
            SetUICorner(UICorner, "BottomRightRadius", RadiusUDim)
            SetUICorner(UICorner, "BottomLeftRadius", RadiusUDim)
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        if ResizeButton then
            ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        end
        if BottomBackgroundCorner then
            BottomBackground.Size = UDim2.new(1, 0, 0, math.max(20, Radius * 2))
            BottomBackgroundCorner.BottomLeftRadius = RadiusUDim
            BottomBackgroundCorner.BottomRightRadius = RadiusUDim
        end

        for _, Menu in Library.ContextMenus do
            if Menu.Destroyed then
                continue
            end

            if typeof(Menu.ActiveCallback) ~= "function" then
                continue
            end

            if not Menu.Active then
                local HolderActive = false
                for _, Other in Library.ContextMenus do
                    if Other == Menu then
                        continue
                    end

                    if Other.Active and Other.Holder == Menu.Holder then
                        HolderActive = true
                        break
                    end
                end

                if HolderActive then
                    continue
                end

                Menu.ActiveCallback(false)
                continue
            end

            Menu.ActiveCallback(true)
        end

        for _, Option in Options do
            if Option.Type == "Dropdown" and Option.RefreshPool then
                Option:RefreshPool()
            end
        end

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    function Window:SetAnimations(Animations: { [string]: boolean }?, TabTransitionTime: number?, TabSwipeOffset: number?, TabSwipeFrom: ("left" | "right" | "top" | "bottom" | string)?)
        if typeof(Animations) == "table" then
            local settings = table.clone(Library.Animations)
            for key, flag in Animations do
                settings[key] = flag
            end
            WindowInfo.Animations = settings
            Library.Animations = settings
            for _, refresh in Motion.views do
                refresh()
            end
        end

        if typeof(TabTransitionTime) == "number" then
            local TweenInfo = TweenInfo.new(
                math.clamp(TabTransitionTime, Style.Fast, Style.Slow),
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )

            WindowInfo.TabTransitionInfo = TweenInfo
            Library.TabTransitionInfo = TweenInfo
        end

        if typeof(TabSwipeOffset) == "number" then
            TabSwipeOffset = math.max(1, TabSwipeOffset)

            WindowInfo.TabSwipeOffset = TabSwipeOffset
            Library.TabSwipeOffset = TabSwipeOffset
        end

        if typeof(TabSwipeFrom) == "string" then
            TabSwipeFrom = string.lower(TabSwipeFrom)

            WindowInfo.TabSwipeFrom = TabSwipeFrom
            Library.TabSwipeFrom = TabSwipeFrom
        end
    end

    local function ApplyCompact()
        IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        WindowTitle.Visible = not IsCompact
        if not WindowInfo.Icon and not WindowInfo.ShowLogo then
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

    function Window:GetSize()
        return MainFrame.Size
    end

    function Window:SetSize(Size)
        assert(typeof(Size) == "UDim2", "Size must be a UDim2")
        local Width = math.max(Library.MinSize.X, Size.X.Offset)
        local Height = math.max(Library.MinSize.Y, Size.Y.Offset)
        MainFrame.Size = UDim2.new(Size.X.Scale, Width, Size.Y.Scale, Height)
        for _, Tab in Library.Tabs do
            Tab:Resize(true)
        end
    end

    function Window:SetWidth(Width)
        assert(typeof(Width) == "number", "Width must be a number")
        Window:SetSize(UDim2.new(MainFrame.Size.X.Scale, Width, MainFrame.Size.Y.Scale, MainFrame.Size.Y.Offset))
    end

    function Window:SetHeight(Height)
        assert(typeof(Height) == "number", "Height must be a number")
        Window:SetSize(UDim2.new(MainFrame.Size.X.Scale, MainFrame.Size.X.Offset, MainFrame.Size.Y.Scale, Height))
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
        -- Compatibility shim: tabs are horizontal in this build, so sidebar width is no longer used.
        Width = math.max(48, tonumber(Width) or 48)
        LastExpandedWidth = Width
        return Width
    end

    function Window:ShowTabInfo(Name, Description)
        CurrentTabLabel.Text = if WindowInfo.ActiveMarker then "▏ " .. Name else Name
        CurrentTabDescription.Text = Description or ""
        CurrentTabDescription.Visible = typeof(Description) == "string" and Description ~= ""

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

    local function CreateTab(ParentTab, ...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil
        local HasSubTabs = false

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
            HasSubTabs = Info.SubTabs == true and ParentTab == nil
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = if ParentTab then ParentTab.SubTabCount + 1 else #Tabs:GetChildren()
        end

        local TabKey = if ParentTab then ParentTab.Name .. "/" .. Name else Name

        local TabButton: TextButton
        local TabIndicator
        local TabStroke
        local TabLabel
        local TabIcon

        local TabContainer
        local TabLeft
        local TabRight

        local SubTabBar
        local SubTabHolder

        Icon = Library:GetCustomIcon(Icon)
        if ParentTab then
            TabButton = New("TextButton", {
    BackgroundColor3 = "SelectedColor",
    BackgroundTransparency = 1,
    AutomaticSize = Enum.AutomaticSize.X,
    Size = UDim2.new(0, 0, 1, 0),
    Text = "",
    LayoutOrder = Order,
    Parent = ParentTab.SubTabBar,
})
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TabButton,
                })
            )

            TabStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = TabButton,
            })
            Library:AddToRegistry(TabStroke, {
                Color = function()
                    return if ParentTab.ActiveSubTab and ParentTab.ActiveSubTab.Button == TabButton then Library.Scheme.AccentColor else Library.Scheme.OutlineColor
                end,
            })

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = TabButton,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = TabButton,
                })
            end

            TabLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 16),
                Text = Name,
                TextSize = Style.Small,
                TextTransparency = 0.5,
                Parent = TabButton,
            })
        else
            TabButton = New("TextButton", {
                BackgroundColor3 = "SelectedColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })
            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = Style.Heading,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    AnchorPoint = Vector2.new(IsCompact and 0.5 or 0, 0.5),
                    Position = UDim2.fromScale(IsCompact and 0.5 or 0, 0.5),
                    Size = UDim2.fromOffset(20, 20),
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })
        end

        --// Tab Container \\--
        TabContainer = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            Parent = if ParentTab then ParentTab.SubTabHolder else Container,
        })

        if HasSubTabs then
            SubTabBar = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromOffset(2, 5),
                ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.X,
                Size = UDim2.new(1, -4, 0, 30),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = SubTabBar,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 3),
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                PaddingTop = UDim.new(0, 3),
                Parent = SubTabBar,
            })

            Library:MakeLine(TabContainer, {
                Position = UDim2.fromOffset(-6, 40),
                Size = UDim2.new(1, 12, 0, 1),
            })

            SubTabHolder = New("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(0, 41),
                Size = UDim2.new(1, 0, 1, -41),
                Parent = TabContainer,
            })
        else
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

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            ParentTab = ParentTab,
            IsSubTab = ParentTab ~= nil,

            Button = TabButton,
            Container = TabContainer,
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

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},

            --// Sub Tabs \\--
            HasSubTabs = HasSubTabs,
            SubTabBar = SubTabBar,
            SubTabHolder = SubTabHolder,

            SubTabs = {},
            SubTabCount = 0,
            ActiveSubTab = nil,
            PreviousSubTab = nil,
        }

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
                BackgroundColor3 = Library.Scheme.SelectedColor,
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            Library:AddToRegistry(WarningBox, {
                BackgroundColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Library.Scheme.SelectedColor
                end
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)
            Library:AddToRegistry(WarningBoxOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
                end
            })
            Library:AddToRegistry(WarningBoxShadowOutline, {
                Color = function()
                    return Library.Scheme.DarkColor
                end
            })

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
                TextColor3 = Library.Scheme.AccentColor,
                TextSize = Style.Small,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })
            Library:AddToRegistry(WarningTitle, {
                TextColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Library.Scheme.AccentColor
                end
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Library.Scheme.OutlineColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })
            Library:AddToRegistry(WarningStroke, {
                Color = function()
                    return Library.Scheme.OutlineColor
                end
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = Style.Small,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Handlers \\--
        function Tab:UpdateWarningBox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, update the warning box of a subtab instead", Name))
            end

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

            WarningBox.BackgroundColor3 = Library.Registry[WarningBox].BackgroundColor3()
            WarningBoxShadowOutline.Color = Library.Registry[WarningBoxShadowOutline].Color()
            WarningBoxOutline.Color = Library.Registry[WarningBoxOutline].Color()
            WarningTitle.TextColor3 = Library.Registry[WarningTitle].TextColor3()
            WarningStroke.Color = Library.Registry[WarningStroke].Color()
        end

        function Tab:RefreshSides()
            if HasSubTabs then
                if Tab.ActiveSubTab then
                    Tab.ActiveSubTab:RefreshSides()
                end

                return
            end

            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            local Width = TabContainer.AbsoluteSize.X / Library.DPIScale
            local LeftWidth = math.floor(Width / 2 - 3)

            TabLeft.Position = UDim2.fromOffset(0, Offset)
            TabLeft.Size = UDim2.new(0, LeftWidth, 1, -Offset)

            TabRight.Position = UDim2.new(1, 0, 0, Offset)
            TabRight.Size = UDim2.new(0, Width - LeftWidth - 6, 1, -Offset)
        end
        table.insert(Tab.Connections, TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Tab:RefreshSides() end))

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor((TabContainer.AbsoluteSize.Y / Library.DPIScale) / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X / Library.DPIScale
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

        local function AddTabbox(self, Info)
            Info = Library:Validate(Info, Templates.Tabbox)
            local ParentObj = self
            local IsNested = ParentObj.Type == "Groupbox" or ParentObj.Type == "SubTab"

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = if IsNested then ParentObj.Container else (Info.Side == 1 and TabLeft or TabRight),
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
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
                    BackgroundColor3 = "SidebarColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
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

            local TotalTabs = 0
            local FirstTab
            local LastTab

            local Tabbox: any = {
                Type = "Tabbox",

                Connections = {},
                Destroyed = false,

                Visible = true,
                ActiveTab = nil,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {},

                ParentBox = if IsNested then ParentObj else nil,
            }

            function Tabbox:UpdateCorners()
                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            function Tabbox:Resize()
                if Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Resize()
                end
            end

            function Tabbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Tabbox.MaxHeight = MaxHeight
                Tabbox:Resize()
            end

            function Tabbox:AddTab(Name, IconName, MaxHeight)
                TotalTabs = TotalTabs + 1
                local TabIndex = TotalTabs

                LastTab = TabIndex
                if not FirstTab then
                    FirstTab = TabIndex
                end

                local IsNameEmpty = Name == nil or Trim(tostring(Name)) == ""
                local TabStoringIndex = IsNameEmpty and tostring(TabIndex) or Name

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }); table.insert(Library.SpecificCorners, ButtonCorner)

                Library.FX.ripple(Button)

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = Library:CreateIcon(BoxIcon, {
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        ImageTransparency = 0.5,
                        Size = IsNameEmpty and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18),
                        Parent = ButtonContent,
                    })
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextSize = Style.Caption,
                        TextTransparency = 0.5,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    Position = UDim2.fromOffset(0, 35),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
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
                    Type = "SubTab",
                    Name = Name,
                    MaxHeight = MaxHeight,

                    Connections = {},
                    Destroyed = false,

                    ButtonHolder = Button,
                    Container = Container,
                    ButtonCorner = ButtonCorner,

                    Tab = Tab,
                    Tabbox = Tabbox,

                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0 })
                    end

                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                    Tabbox:RefreshPopOutPlaceholder()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.5
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0.5 })
                    end
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    local ContentSize = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
                    local FrameSize = ContentSize
                    local TabMaxHeight = Tab.MaxHeight or Tabbox.MaxHeight
                    if Tabbox.PoppedOut then
                        FrameSize = math.min(ContentSize, GetPopOutBodyMaxHeight(Tabbox, 35))
                    elseif typeof(TabMaxHeight) == "number" then
                        FrameSize = math.min(ContentSize, math.max(TabMaxHeight - 35, 0))
                    end

                    local NeedsScroll = ContentSize > FrameSize + 1
                    Container.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                    Container.ScrollingEnabled = NeedsScroll
                    TabboxHolder.Size = UDim2.new(1, 0, 0, FrameSize + 35)

                    if IsNested then
                        ParentObj:Resize()
                    end
                end

                function Tab:SetMaxHeight(NewMaxHeight: number?)
                    if NewMaxHeight ~= nil then
                        assert(typeof(NewMaxHeight) == "number", "MaxHeight must be a number or nil")
                        assert(NewMaxHeight > 0, "MaxHeight must be higher than 0")
                    end

                    Tab.MaxHeight = NewMaxHeight
                    Tab:Resize()
                end

                function Tab:UpdateCorners()
                    local Radius = WindowInfo.CornerRadius

                    ButtonCorner.TopLeftRadius = UDim.new(0, TabIndex == FirstTab and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, TabIndex == LastTab and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for _, Element in Tab.Elements do
                        if Element.Destroy then
                            Element:Destroy()
                        end
                    end

                    for _, SubDepbox in Tab.DependencyBoxes do
                        if SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end

                    if Container then
                        Container:Destroy()
                    end

                    if Button then
                        Button:Destroy()
                    end
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                Tab.AddTabbox = AddTabbox
                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[TabStoringIndex] = Tab
                Tabbox:UpdateCorners()

                return Tab, TabStoringIndex
            end

            Library:MakeBoxPopOut(Tabbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = TabboxButtons,
                Children = function()
                    return { TabboxHolder }
                end,

                After = function()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Resize()
                    end
                    if IsNested then
                        ParentObj:Resize()
                    end
                end,
            })

            function Tabbox:Destroy()
                if Tabbox.PoppedOut then
                    Tabbox:SetPoppedOut(false)
                end

                Tabbox.Destroyed = true

                if Tabbox.Connections then
                    for _, Connection in Tabbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Tab in Tabbox.Tabs do
                    if Tab.Destroy then
                        Tab:Destroy()
                    end
                end

                if TabboxHolder then
                    TabboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        Tab.AddTabbox = function(self, Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add tabboxes to a subtab instead", Name))
            end

            return AddTabbox(self, Info)
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddGroupbox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add groupboxes to a subtab instead", Name))
            end

            Info = Library:Validate(Info, Templates.Groupbox)

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = (Info.Side == 1) and TabLeft or TabRight,
            })
            local BoxHolderList = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local GroupboxHolder

            local GroupboxTop
            local GroupboxLabel
            local GroupboxDescription

            local GroupboxContainer
            local GroupboxList

            local GroupboxCollapseArrow
            local GroupboxLine

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "SidebarColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })
                local outline = Library:AddOutline(GroupboxHolder)
                local function light(key)
                    Library.Registry[outline].Color = key
                    Motion.create(outline, Library.TweenInfo, { Color = Library.Scheme[key] }):Play()
                end
                GroupboxHolder.MouseEnter:Connect(function() light("AccentColor") end)
                GroupboxHolder.MouseLeave:Connect(function() light("OutlineColor") end)

                GroupboxTop = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 6),
                    Parent = GroupboxTop,
                })

                if WindowInfo.CornerMarks then
                    for _, size in
                        {
                            UDim2.fromOffset(Style.Grid * 2, Style.Stroke),
                            UDim2.fromOffset(Style.Stroke, Style.Grid * 2),
                        }
                    do
                        New("Frame", {
                            BackgroundColor3 = "AccentColor",
                            Position = UDim2.fromOffset(-Style.Grid, -Style.Grid),
                            Size = size,
                            Parent = GroupboxTop,
                        })
                    end
                end
                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    Library:CreateIcon(BoxIcon, {
                        AnchorPoint = Vector2.new(0, 0.5),
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(22, 22),
                        Parent = GroupboxTop,
                    })
                end

                local RightInset = if Info.DisableCollapsing ~= true then 22 else 0
                local TextsFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 24 or 0, 0),
                    Size = UDim2.new(1, -RightInset - (BoxIcon and 24 or 0), 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 3),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 3),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextSize = Style.Caption,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    Parent = GroupboxLabel,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Description or "",
                    TextSize = Style.Small,
                    TextColor3 = "SecondaryColor",
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = (Info.Description ~= nil),
                    Parent = TextsFrame,
                })

                GroupboxCollapseArrow = Library:CreateIcon(ArrowIcon, {
                    Visible = Info.DisableCollapsing ~= true,
                    AnchorPoint = Vector2.new(1, 0.5),
                    ImageColor3 = "WhiteColor",
                    Position = UDim2.fromScale(1, 0.5),
                    Rotation = 180,
                    Size = UDim2.fromOffset(22, 22),
                    Parent = GroupboxTop,
                }, true)

                GroupboxLine = Library:MakeLine(GroupboxHolder, {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 1),
                })

                GroupboxContainer = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    LayoutOrder = 2,
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox: any = {
                Type = "Groupbox",

                Name = Info.Name,
                Description = Info.Description,

                Connections = {},
                Destroyed = false,

                Visible = true,
                Collapsed = false,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {}
            }

            local ResizeTween
            local CollapseArrowTween

            local function RefreshBoxHolderLayout()
                BoxHolder.AutomaticSize = Enum.AutomaticSize.None
                BoxHolder.Size = UDim2.new(1, 0, 0, BoxHolderList.AbsoluteContentSize.Y / Library.DPIScale + 8)
                BoxHolder.AutomaticSize = Enum.AutomaticSize.Y
            end
            Groupbox.RefreshBoxHolderLayout = RefreshBoxHolderLayout

            function Groupbox:Resize(Instant: boolean?)
                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                local CanAnimate = not Instant and Groupbox.LaidOut and (Groupbox.PoppedOut or IsTabShown(Tab))
                Groupbox.LaidOut = true

                local TopSize = (GroupboxTop.AbsoluteSize.Y / Library.DPIScale)
                local ContentSize = (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 14
                local ContainerSize = ContentSize
                if Groupbox.PoppedOut then
                    ContainerSize = math.min(ContainerSize, GetPopOutBodyMaxHeight(Groupbox, TopSize + 1))
                elseif typeof(Groupbox.MaxHeight) == "number" then
                    ContainerSize = math.min(ContainerSize, math.max(Groupbox.MaxHeight - TopSize - 1, 0))
                end

                local NeedsScroll = ContentSize > ContainerSize + 1
                GroupboxContainer.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                GroupboxContainer.ScrollingEnabled = NeedsScroll

                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContainerSize))
                GroupboxContainer.Size = UDim2.new(1, 0, 0, ContainerSize)
                GroupboxLine.Visible = not Groupbox.Collapsed

                if CanAnimate and Motion.enabled() and Library.Animations.Groupbox and GroupboxHolder.Size ~= TargetSize then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = Motion.create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    Tween.Completed:Once(function()
                        if ResizeTween == Tween then
                            StopTween(ResizeTween, true)
                            ResizeTween = nil
                        end

                        RefreshBoxHolderLayout()
                    end)

                    Tween:Play()
                else
                    GroupboxHolder.Size = TargetSize
                    RefreshBoxHolderLayout()
                end
            end

            table.insert(Groupbox.Connections, GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if Groupbox.Visible == false or Groupbox.Destroyed then
                    return
                end

                QueueResize(Groupbox)
            end))

            function Groupbox:SetDescription(Description: string | nil)
                Groupbox.Description = Description
                GroupboxDescription.Text = Description or ""
                GroupboxDescription.Visible = (Description ~= nil)

                QueueResize(Groupbox)
            end

            function Groupbox:SetCollapsed(Collapsed: boolean)
                if Info.DisableCollapsing == true then return end
                Groupbox.Collapsed = Collapsed

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                local TargetRotation = if Collapsed then 0 else 180

                GroupboxContainer.Visible = not Collapsed
                if Motion.enabled() and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo
                        or TweenInfo.new(Style.Slow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = Motion.create(GroupboxCollapseArrow, TweenInfo, { Rotation = TargetRotation })
                    CollapseArrowTween = Tween

                    Tween.Completed:Once(function()
                        if CollapseArrowTween == Tween then
                            StopTween(CollapseArrowTween, true)
                            CollapseArrowTween = nil
                        end
                    end)

                    Tween:Play()
                else
                    GroupboxCollapseArrow.Rotation = TargetRotation
                end

                QueueResize(Groupbox)
            end

            function Groupbox:ToggleCollapsed()
                if Info.DisableCollapsing == true then return end
                Groupbox:SetCollapsed(not Groupbox.Collapsed)
            end

            function Groupbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Groupbox.MaxHeight = MaxHeight
                QueueResize(Groupbox)
            end

            Library:MakeBoxPopOut(Groupbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = GroupboxTop,
                Children = function()
                    local Children = {}
                    for _, Child in BoxHolder:GetChildren() do
                        if Child:IsA("GuiObject") and Child ~= Groupbox.PopOutPlaceholder then
                            table.insert(Children, Child)
                        end
                    end
                    return Children
                end,

                Before = function()
                    GroupboxCollapseArrow.Visible = false
                end,
                After = function()
                    GroupboxCollapseArrow.Visible = Info.DisableCollapsing ~= true
                    QueueResize(Groupbox)
                end
            })

            function Groupbox:Destroy()
                if Groupbox.PoppedOut then
                    Groupbox:SetPoppedOut(false)
                end

                Groupbox.Destroyed = true

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                if Groupbox.Connections then
                    for _, Connection in Groupbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Element in Groupbox.Elements do
                    if Element.Destroy then
                        Element:Destroy()
                    end
                end
                table.clear(Groupbox.Elements)

                for _, SubDepbox in Groupbox.DependencyBoxes do
                    if SubDepbox.Destroy then
                        SubDepbox:Destroy()
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

                if GroupboxHolder then
                    GroupboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            function Groupbox:SetVisible(Visible: boolean)
                Groupbox.Visible = Visible
                BoxHolder.Visible = Visible
                SyncPopOutVisibility(Groupbox)

                if Visible == true and Library.Searching then
                    QueueSearchUpdate()
                end
            end

            function Groupbox:Show()
                Groupbox:SetVisible(true)
            end

            function Groupbox:Hide()
                Groupbox:SetVisible(false)
            end

            if Info.DisableCollapsing ~= true then
                GroupboxCollapseArrow.MouseButton1Click:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)
            end

            Groupbox.AddTabbox = AddTabbox
            setmetatable(Groupbox, BaseGroupbox)

            QueueResize(Groupbox)
            Tab.Groupboxes[Info.Name] = Groupbox

            if Info.Visible == false then
                Groupbox:Hide()
            end

            if Info.DisableCollapsing ~= true and Info.Collapsed == true then
                Groupbox:SetCollapsed(true)
            end

            return Groupbox
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        local function IsActive()
            if ParentTab then
                return ParentTab.ActiveSubTab == Tab
            end

            return Library.ActiveTab == Tab
        end

        function Tab:Hover(Hovering)
            if IsActive() then
                return
            end

            Motion.create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:UpdateTabInfo()
            local SubTab = Tab.ActiveSubTab
            if SubTab then
                local Title = string.format('<font transparency="0.5">%s /</font> <b>%s</b>', Name, SubTab.Name)
                Window:ShowTabInfo(Title, SubTab.Description or Description)
            elseif Description or WindowInfo.ActiveMarker then
                Window:ShowTabInfo(Name, Description)
            else
                Window:HideTabInfo()
            end
        end

        local function SetButtonActive(Active: boolean)
            if Active and TabIcon then
                Library.FX.pop(TabIcon, 0.3)
            end
            if TabStroke then
                local StrokeTween = Motion.create(TabStroke, Library.TweenInfo, {
                    Color = Active and Library.Scheme.AccentColor or Library.Scheme.OutlineColor,
                })

                local Connection; Connection = StrokeTween.Completed:Connect(function(PlaybackState)
                    Connection:Disconnect()
                    if PlaybackState ~= Enum.PlaybackState.Completed or not Library.Registry[TabStroke] then
                        return
                    end

                    TabStroke.Color = Library.Registry[TabStroke].Color()
                end)

                StrokeTween:Play()
            else
                Motion.create(TabButton, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            if TabIndicator then
                Motion.create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            Motion.create(TabLabel, Library.TweenInfo, {
                TextTransparency = Active and 0 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Active and 0 or 0.5 })
            end
        end

        function Tab:Show(KeepParent: boolean?)
            if ParentTab then
                if ParentTab.ActiveSubTab == Tab then
                    if not KeepParent and Library.ActiveTab ~= ParentTab then
                        ParentTab:Show()
                    end

                    return
                end

                local ParentActive = Library.ActiveTab == ParentTab
                if ParentTab.ActiveSubTab then
                    ParentTab.ActiveSubTab:Hide()
                end

                ParentTab.ActiveSubTab = Tab
                ParentTab.Sides = Tab.Sides
                SetButtonActive(true)

                if ParentActive then
                    FlushTabLayout(Tab)
                    Library:PlayTabAnimation(Tab, true, nil, ParentTab.PreviousSubTab)
                    Tab:RefreshSides()
                    ParentTab:UpdateTabInfo()

                    if Library.Searching then
                        Library:UpdateSearch(Library.SearchText)
                    end
                else
                    TabContainer.Position = UDim2.fromScale(0, 0)
                    TabContainer.Visible = true
                    Tab:RefreshSides()

                    if not KeepParent then
                        ParentTab:Show()
                    end
                end

                return
            end

            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            SetButtonActive(true)
            Tab:UpdateTabInfo()

            Library.ActiveTab = Tab
            FlushTabLayout(Tab)

            Library:PlayTabAnimation(Tab, true)
            Tab:RefreshSides()

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            SetButtonActive(false)

            if ParentTab then
                Library:PlayTabAnimation(Tab, false)

                ParentTab.PreviousSubTab = Tab
                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}
                end

                return
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if Visible or not IsActive() then
                return
            end

            Tab:Hide()

            if ParentTab then
                for _, SubTab in ParentTab.SubTabs do
                    if SubTab ~= Tab and SubTab.Button.Visible then
                        SubTab:Show()
                        break
                    end
                end
            end
        end

        function Tab:AddSubTab(...)
            if not HasSubTabs then
                error(string.format("Tab '%s' was not created with SubTabs = true", Name))
            end

            local SubTab = CreateTab(Tab, ...)
            Tab.SubTabCount += 1
            table.insert(Tab.SubTabs, SubTab)

            if not Tab.ActiveSubTab then
                SubTab:Show(true)
            end

            return SubTab
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            for _, Groupbox in Tab.Groupboxes do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in Tab.Tabboxes do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for _, DepGroupbox in Tab.DependencyGroupboxes do
                if DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
            end

            for Index = #Tab.SubTabs, 1, -1 do
                local SubTab = Tab.SubTabs[Index]
                if SubTab and not SubTab.Destroyed then
                    SubTab:Destroy()
                end
            end
            table.clear(Tab.SubTabs)

            if ParentTab then
                local SubIndex = table.find(ParentTab.SubTabs, Tab)
                if SubIndex then
                    table.remove(ParentTab.SubTabs, SubIndex)
                end

                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}

                    local NextSubTab = ParentTab.SubTabs[1]
                    if NextSubTab then
                        NextSubTab:Show(true)
                    end

                    if Library.ActiveTab == ParentTab then
                        ParentTab:UpdateTabInfo()
                    end
                end
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[TabKey] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not ParentTab and not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(function()
            Tab:Show()
        end)

        Library.Tabs[TabKey] = Tab

        return Tab
    end

    function Window:AddTab(...)
        return CreateTab(nil, ...)
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "SelectedColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = Style.Heading,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    AnchorPoint = Vector2.new(IsCompact and 0.5 or 0, 0.5),
                    Position = UDim2.fromScale(IsCompact and 0.5 or 0, 0.5),
                    Size = UDim2.fromOffset(20, 20),
                    Parent = ButtonHolder,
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
                Position = UDim2.fromScale(0, 0),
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
            Description = Description,
            IsKeyTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Elements = {},

            Window = Window,
            Button = TabButton,
            Container = TabContainer
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = Style.Small,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            local BoxStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = Box,
                })
            )

            Box.Focused:Connect(function()
                Library.Registry[BoxStroke].Color = "AccentColor"
                Motion.create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end)

            Box.FocusLost:Connect(function()
                Library.Registry[BoxStroke].Color = "OutlineColor"
                Motion.create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end)

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = Style.Small,
                TextTransparency = 0.4,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = Button,
                })
            )

            Button.MouseEnter:Connect(function()
                Motion.create(Button, Library.TweenInfo, {
                    TextTransparency = 0,
                }):Play()
            end)

            Button.MouseLeave:Connect(function()
                Motion.create(Button, Library.TweenInfo, {
                    TextTransparency = 0.4,
                }):Play()
            end)

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:Destroy()
            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            Motion.create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            Motion.create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                Motion.create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            Motion.create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description or WindowInfo.ActiveMarker then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            Motion.create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                Motion.create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            Motion.create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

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

    function Window:AddCustomTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "SelectedColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = Style.Heading,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    AnchorPoint = Vector2.new(IsCompact and 0.5 or 0, 0.5),
                    Position = UDim2.fromScale(IsCompact and 0.5 or 0, 0.5),
                    Size = UDim2.fromOffset(20, 20),
                    Parent = ButtonHolder,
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
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,
            IsCustomTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Sides = {},

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
        }

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            Motion.create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            Motion.create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                Motion.create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            Motion.create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description or WindowInfo.ActiveMarker then
                Window:ShowTabInfo(Name, Description)
            end

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            Motion.create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                Motion.create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            Motion.create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        table.insert(Tab.Connections, TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end))
        table.insert(Tab.Connections, TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end))
        table.insert(Tab.Connections, TabButton.MouseButton1Click:Connect(Tab.Show))

        Library.Tabs[Name] = Tab

        return TabContainer, Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        Motion.create(DialogOverlay, Library.TweenInfo, {
            BackgroundTransparency = 0.5,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 1,
            Parent = DialogOverlay,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 2,
            Parent = DialogFrame,
        })
        local DialogScale = New("UIScale", {
            Scale = 0.95,
            Parent = DialogFrame,
        })
        Motion.create(DialogScale, Library.TweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                Library:CreateIcon(ParsedIcon, {
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Info.TitleColor or "FontColor",
                    LayoutOrder = 1,
                    ZIndex = 2,
                    Parent = TitleRow,
                })
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = Style.DialogTitle,
            TextColor3 = Info.TitleColor or "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = TitleRow,
        })

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = Style.Small,
            TextTransparency = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Info.DescriptionColor or "SecondaryColor",
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = HeaderContainer,
        })

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })

        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 2,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            Container = DialogContainer,
            OutsideClickDismiss = Info.OutsideClickDismiss,
        }

        function Dialog:Resize()
            local MaxWidth = (MainFrame.AbsoluteSize.X / Library.DPIScale) * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            if Dialog.Destroyed then
                return
            end

            Dialog.Destroyed = true

            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            local CloseTween = Motion.create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            Motion.create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(if Motion.enabled() then Library.TweenInfo.Time else 0, function()
                DialogOverlay:Destroy()
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 2,
                Parent = ButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "AccentColor"
                BtnOutline = "AccentColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Variant == "Primary" and "OnAccentColor" or "FontColor"

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = Style.Small,
                ZIndex = 2,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = ProgressBar
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        Motion.create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        Motion.create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        Motion.create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        Motion.create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }


            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                Motion.create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme[BtnColor],
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                Motion.create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme[BtnColor]
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                Motion.timer(ProgressBar, WaitTime, false)

                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        Motion.create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    function Window:Toggle(Value: boolean?)
        if Value ~= nil and Library.Toggled == Value and MainFrame.Visible == Value then
            return
        end

        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        if Motion.enabled() and Library.Animations.ToggleWindow == true then
            if not FadeGroup then
                FadeGroup = New("CanvasGroup", {
                    BackgroundTransparency = 1,
                    GroupTransparency = if MainFrame.Visible then 0 else 1,
                    Name = "MainFade",
                    Size = UDim2.fromScale(1, 1),
                    ZIndex = MainFrame.ZIndex,
                    Parent = ScreenGui,
                })
                MainFrame.Parent = FadeGroup
            end
            MainFrame.Visible = true
            local tween = Motion.create(FadeGroup, Library.WindowAnimationInfo, {
                GroupTransparency = if Library.Toggled then 0 else 1,
            })
            tween.Completed:Once(function(state)
                if
                    state == Enum.PlaybackState.Completed
                    and not Library.Unloaded
                    and FadeGroup
                    and FadeGroup.GroupTransparency == (if Library.Toggled then 0 else 1)
                then
                    MainFrame.Visible = Library.Toggled
                    MainFrame.Parent = ScreenGui
                    FadeGroup:Destroy()
                    FadeGroup = nil
                end
            end)
            tween:Play()
        else
            if FadeGroup then
                MainFrame.Parent = ScreenGui
                FadeGroup:Destroy()
                FadeGroup = nil
            end
            MainFrame.Visible = Library.Toggled
        end

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = Library.Toggled
        end

        if Library.Toggled and not Library.IsMobile then
            local ShowCursorBinding = Library.ShowCursorBinding
            Library.OriginalMouseIconEnabled = UserInputService.MouseIconEnabled

            pcall(function() RunService:UnbindFromRenderStep(ShowCursorBinding) end)
            RunService:BindToRenderStep(ShowCursorBinding, Enum.RenderPriority.Last.Value, function()
                UserInputService.MouseIconEnabled = not Library.ShowCustomCursor

                Cursor.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
                Cursor.Visible = Library.ShowCustomCursor

                if Library.Unloaded == true or not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    RestoreMouseIcon()
                end
            end)
        elseif not Library.Toggled then
            RestoreMouseIcon()
            TooltipLabel.Visible = false

            CloseMenus()
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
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
            Motion.create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            Motion.create(DividerLine, Library.TweenInfo, {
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
                Motion.create(DividerLine, Library.TweenInfo, {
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

    Window:SetAlwaysOnTop(WindowInfo.AlwaysOnTop)
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow and not Library.ActiveLoading then
        task.spawn(function()
            Library:Toggle(true)
        end)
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
            ToggleButton.Button.AnchorPoint = Vector2.new(1, 0)
            ToggleButton.Button.Position = UDim2.new(1, -6, 0, 6)

            LockButton.Button.AnchorPoint = Vector2.new(1, 0)
            LockButton.Button.Position = UDim2.new(1, -(ToggleButton.Button.Size.X.Offset + 12), 0, 6)
        else
            ToggleButton.Button.AnchorPoint = Vector2.new(0, 0)
            ToggleButton.Button.Position = UDim2.fromOffset(6, 6)

            LockButton.Button.AnchorPoint = Vector2.new(0, 0)
            LockButton.Button.Position = UDim2.fromOffset(ToggleButton.Button.Size.X.Offset + 12, 6)
        end

        if WindowInfo.ShowMobileButtons == false then
            ToggleButton.Button.Visible = false
            LockButton.Button.Visible = false
        end
    end

    --// Execution \\--
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if Input.KeyCode == Enum.KeyCode.Escape then
            -- Releasing focus from a text input takes priority and never toggles the window --
            local FocusedBox = UserInputService:GetFocusedTextBox()
            if FocusedBox then
                FocusedBox:ReleaseFocus()
                return
            end

            -- Dismiss the topmost dialog before closing any open menu --
            if Library.ActiveDialog and Library.ActiveDialog.OutsideClickDismiss ~= false then
                Library.ActiveDialog:Dismiss()
                return
            end

            if CurrentMenu then
                CurrentMenu:Close()
                return
            end

            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        if Input.KeyCode == Library.ToggleKeybind then
            Library:Toggle()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    Window.MainFrame = MainFrame
    Library.Window = Window

    return Window
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        AlwaysOnTop = LoadingInfo.AlwaysOnTop,

        IsError = false,
        Destroyed = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui
    SetAlwaysOnTop(ScreenGui, LoadingInfo.AlwaysOnTop)

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        task.defer(function()
            if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
                return
            end

            Library:RemoveFromRegistry(Instance)
        end)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library.Scheme.BackgroundColor
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Loading.ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth, Loading.WindowHeight),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })
    Library:AddOutline(MainFrame)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = MainFrame }))

    local MainScale = New("UIScale", {
        Scale = Library.IsMobile and 0.8 or 1,
        Parent = MainFrame
    })
    table.insert(Library.Scales, MainScale)
    Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    local SideBar = New("Frame", {
        Name = "SideBar",
        BackgroundColor3 = "SidebarColor",
        Position = UDim2.fromOffset(Loading.ContentWidth, 0),
        Size = UDim2.new(0, Loading.ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
        ClipsDescendants = true,
        Visible = Loading.ShowSidebar,
        Parent = MainFrame,
    })
    local SidebarCorner = New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SideBar })
    table.insert(Library.Corners, SidebarCorner)

    Library:AddOutline(SideBar)

    local SidebarDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Visible = Loading.ShowSidebar,
        Parent = SideBar,
    })

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = TitleHolder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        Parent = TitleHolder,
    })

    if LoadingInfo.Icon then
        Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.Icon), {
            Size = LoadingInfo.IconSize,
            Parent = TitleHolder,
        })
    else
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = LoadingInfo.IconSize,
            Text = LoadingInfo.Title:sub(1, 1),
            TextScaled = true,
            Visible = false,
            Parent = TitleHolder,
        })
    end

    local LoadingIconWidth = LoadingInfo.Icon and (LoadingInfo.IconSize.X.Offset + 6) or 0
    local LoadingMaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - LoadingIconWidth - 12)
    local LoadingTitleWidth = math.min(
        Library:GetTextBounds(LoadingInfo.Title, Library.Scheme.Font, 20),
        LoadingMaxWidth
    )
    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, LoadingTitleWidth, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = Style.WindowTitle,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = TitleHolder,
    })

    Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })

    --// Loading Content Elements \\--
    local InnerContent = New("Frame", {
        Name = "InnerContent",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        Parent = Container,
    })

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 12),
        Parent = InnerContent,
    })

    local IconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Parent = InnerContent,
    })

    local LoadingIcon = Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.LoadingIcon), {
        Name = "LoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ImageColor3 = LoadingInfo.LoadingIconColor or ((LoadingInfo.LoadingIcon == Templates.Loading.LoadingIcon) and "AccentColor" or "WhiteColor"),
        Parent = IconHolder,
    })

    local spinConnection
    local function spin(seconds)
        if spinConnection then
            spinConnection:Disconnect()
            spinConnection = nil
        end
        LoadingIcon.Rotation = 0
        if seconds > 0 then
            spinConnection = RunService.RenderStepped:Connect(function(dt)
                if Motion.enabled() and LoadingIcon.Visible and LoadingIcon.Parent then
                    LoadingIcon.Rotation = (LoadingIcon.Rotation + dt * 360 / seconds) % 360
                end
            end)
        end
    end
    spin(LoadingInfo.LoadingIconTweenTime)

    local MessageLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = Style.DialogTitle,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = Style.Small,
        TextTransparency = 0.5,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    --// Progress Bar \\--
    local SliderBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Size = UDim2.new(0.7, 0, 0, 15),
        Parent = InnerContent,
    })
    Library:AddOutline(SliderBar)
    table.insert(
        Library.Corners,
        New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SliderBar })
    )

    local SliderFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        Parent = SliderBar,
    })
    table.insert(
        Library.Corners,
        New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SliderFill })
    )

    local ProgressLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = Style.Small,
        ZIndex = 2,
        Parent = SliderBar,
    })
    New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        Color = GetTextStrokeColor,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = ProgressLabel,
    })

    --// Sidebar Object \\--
    local SidebarScrolling = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "OutlineColor",
        Parent = SideBar,
    })
    local SidebarList = New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SidebarScrolling,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = SidebarScrolling,
    })

    local SidebarObject = {
        Elements = {},
        DependencyBoxes = {},
        Tabboxes = {},

        BoxHolder = SidebarScrolling,
        Container = SidebarScrolling,

        Resize = function(self)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y + 24)
        end,
        Tab = {
            Elements = {},
            DependencyBoxes = {},
            DependencyGroupboxes = {},
            Tabboxes = {},
        },
    }

    SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SidebarObject:Resize()
    end)

    setmetatable(SidebarObject, BaseGroupbox)
    Loading.Sidebar = SidebarObject

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = Style.DialogTitle,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = Style.Small,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
        end

        local ShowSidebar = Loading.ShowSidebar
        local FinalWidth = ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth
        local FinalHeight = Loading.IsError and Loading.WindowErrorHeight or Loading.WindowHeight

        if ShowSidebar then
            SideBar.Visible = true
            SidebarDivider.Visible = true
        end

        Motion.create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
        Motion.create(
            SideBar,
            Library.TweenInfo,
            {
                Position = UDim2.fromOffset(Loading.ContentWidth, 0),
                Size = UDim2.new(0, ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
            }
        ):Play()
        Motion.create(
            Container,
            Library.TweenInfo,
            { Size = UDim2.new(0, ShowSidebar and Loading.ContentWidth or Loading.WindowWidth, 1, 0) }
        ):Play()

        if not ShowSidebar then
            task.delay(if Motion.enabled() then Library.TweenInfo.Time else 0, function()
                if not Loading.ShowSidebar then
                    SideBar.Visible = false
                    SidebarDivider.Visible = false
                end
            end)
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
        if not Loading.AutoResizeHeight then
            return
        end

        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + InnerContent.UIListLayout.AbsoluteContentSize.Y

        Loading.WindowHeight = math.max(Loading.BaseWindowHeight, RequiredHeight)
    end

    function Loading:SetMessage(Text)
        MessageLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetDescription(Text)
        DescriptionLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetLoadingIcon(Icon)
        local IconData = Library:GetCustomIcon(Icon)
        assert(IconData, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local Replacement = Library:ApplyIcon(LoadingIcon, IconData)
        if Replacement ~= LoadingIcon then
            LoadingIcon = Replacement
            Loading:SetLoadingIconTweenTime(LoadingInfo.LoadingIconTweenTime)
        end
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
        LoadingInfo.LoadingIconTweenTime = TweenTime

        spin(TweenTime)
    end

    function Loading:SetLoadingIconColor(Color)
        SetIconProperties(LoadingIcon, { ImageColor3 = Color })
    end

    function Loading:SetCurrentStep(Step)
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)

        local Progress = Loading.CurrentStep / Loading.TotalSteps
        Motion.create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Loading.ShowSidebar then
            Loading:ShowSidebarPage(not Enabled)
        else
            Loading:UpdateLayout()
        end
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight -- math.max(Loading.WindowHeight, RequiredHeight)
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then
                button:Destroy()
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "AccentColor"
                BtnOutline = "AccentColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Variant == "Primary" and "OnAccentColor" or "FontColor"

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = Style.Small,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)


            TextBtn.MouseEnter:Connect(function()
                Motion.create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = Variant == "Primary" and Library.Scheme.FontColor or Library.Scheme.HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                Motion.create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme[BtnColor],
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if spinConnection then
            spinConnection:Disconnect()
        end

        ScreenGui:Destroy()
        Loading.Destroyed = true
        Library.ActiveLoading = nil

        if Library.Toggle and Library.Toggled == false and Library.Unloaded ~= true then
            Library:Toggle(true)
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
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

function Library:Unload()
    Library.Unloaded = true
    for timer in Motion.timers do
        timer:Disconnect()
    end
    table.clear(Motion.timers)
    for view in table.clone(Motion.views) do
        view:Destroy()
    end
    for _, slots in owners do
        for _, active in table.clone(slots) do
            StopTween(active)
        end
    end
    table.clear(owners)

    --// Disconnect connections
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)

        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    --// Run Unload Callbacks
    for _ = 1, #Library.UnloadSignals do
        local Callback = table.remove(Library.UnloadSignals, 1)

        if Callback then
            Library:SafeCallback(Callback)
        end
    end

    --// Destroy elements
    for Index = #Library.Tabs, 1, -1 do
        local Tab = table.remove(Library.Tabs, Index)

        if Tab and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
        end
    end

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if Library.KeybindMenu then
        Library.KeybindMenu:Destroy()
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end

    --// Clear tables
    table.clear(Library.Registry)

    table.clear(Options)
    table.clear(Toggles)
    table.clear(Buttons)
    table.clear(Labels)
    table.clear(Tooltips)

    table.clear(Library.Tabs)
    table.clear(Library.TabButtons)

    table.clear(Library.Scales)
    table.clear(Library.ScalesOffset)

    table.clear(Library.Corners)
    table.clear(Library.SpecificCorners)
    table.clear(Library.ContextMenus)

    table.clear(Library.Notifications)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)

    table.clear(ActiveTabTweens)

    Library.Toggle = function(...) end
    Library.ScreenGui = nil
    Library.Floats = nil
    Library.Overlay = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.KeybindMenu = nil

    getgenv().Library = nil
end

getgenv().Library = Library

-- ============================================================
-- PATCH FINAL v5: inicializacao apos CreateWindow, botao transparente, logo,
-- animacao de recolher/abrir e notificacoes empilhadas.

-- ============================================================
-- ICONES: troca os emojis dos textos por icones Lucide.
-- Se um icone nao carregar, o emoji original continua aparecendo.
Library.EmojiIcons = {
    ["🍪"] = { "cookie" }, ["⚽"] = { "volleyball", "circle-dot" }, ["⚙"] = { "settings" },
    ["⭐"] = { "star" }, ["★"] = { "star" }, ["♥"] = { "heart" }, ["💢"] = { "angry", "flame" },
    ["✦"] = { "sparkle", "sparkles" }, ["💦"] = { "droplets" }, ["♪"] = { "music" },
    ["👑"] = { "crown" }, ["🧢"] = { "graduation-cap" }, ["🎉"] = { "party-popper" },
    ["🥳"] = { "party-popper" }, ["🎆"] = { "sparkles" }, ["🌙"] = { "moon" },
    ["💬"] = { "message-circle" }, ["➤"] = { "send-horizontal", "send" }, ["👋"] = { "hand" },
    ["😂"] = { "laugh" }, ["💃"] = { "music" }, ["⬆"] = { "arrow-up" }, ["✋"] = { "anchor" },
    ["🚀"] = { "rocket" }, ["📋"] = { "menu" }, ["❔"] = { "circle-help", "circle-question-mark", "help-circle" },
    ["🎲"] = { "dices" }, ["↺"] = { "rotate-ccw" }, ["🚫"] = { "ban" }, ["🤖"] = { "bot" },
}

function Library._Iconify(object: any)
    if not (object:IsA("TextLabel") or object:IsA("TextButton")) or object:GetAttribute("Iconified") then
        return
    end
    object:SetAttribute("Iconified", true)

    local image, padding, clean = nil, nil, nil

    local function sync()
        if not image then return end
        local size = object.TextSize
        image.Size = UDim2.fromOffset(size, size)
        if image:IsA("TextLabel") then -- icone em fonte
            image.TextColor3 = object.TextColor3
            image.TextTransparency = object.TextTransparency
        else -- icone em imagem
            image.ImageColor3 = object.TextColor3
            image.ImageTransparency = object.TextTransparency
        end

        if object.Text == "" then -- so o icone, centralizado
            padding.PaddingLeft = UDim.new(0, 0)
            image.AnchorPoint = Vector2.new(0.5, 0.5)
            image.Position = UDim2.fromScale(0.5, 0.5)
        else -- icone logo antes do texto
            padding.PaddingLeft = UDim.new(0, size + 6)
            image.AnchorPoint = Vector2.new(1, 0.5)
            image.Position = if object.TextXAlignment == Enum.TextXAlignment.Left
                then UDim2.new(0, -5, 0.5, 0)
                else UDim2.new(0.5, -object.TextBounds.X / 2 - 5, 0.5, 0)
        end
    end

    local function update()
        local text = object.Text
        if text == clean then
            sync()
            return
        end

        local found, first = nil, math.huge
        for emoji in Library.EmojiIcons do
            local at = string.find(text, emoji, 1, true)
            if at and at < first then
                found, first = emoji, at
            end
        end

        local icon = nil
        if found then
            for _, name in Library.EmojiIcons[found] do
                icon = Library:GetIcon(name)
                if icon then break end
            end
        end

        if not icon then
            clean = nil
            if image then
                image.Visible = false
                padding.PaddingLeft = UDim.new(0, 0)
            end
            return
        end

        if not image then
            padding = Instance.new("UIPadding")
            padding.Parent = object
            image = Library:CreateIcon(icon, { Name = "EmojiIcon", ZIndex = object.ZIndex, Parent = object })
        else
            image = Library:ApplyIcon(image, icon)
        end
        image.Visible = true

        for emoji in Library.EmojiIcons do
            text = string.gsub(text, emoji, "")
        end
        text = string.gsub(text, "\u{FE0F}", "")
        clean = string.match((string.gsub(text, "  +", " ")), "^%s*(.-)%s*$")

        object:SetAttribute("Emoji", found)
        object.Text = clean
        sync()
    end

    for _, property in { "Text", "TextSize", "TextColor3", "TextTransparency", "TextBounds" } do
        object:GetPropertyChangedSignal(property):Connect(if property == "Text" then update else sync)
    end
    update()
end

function Library._WatchIcons(root: Instance)
    local warned = false
    local function safe(object)
        local ok, err = pcall(Library._Iconify, object)
        if not ok and not warned then
            warned = true
            warn("[Basalt icones] " .. tostring(err))
        end
	end
    Library:GiveSignal(root.DescendantAdded:Connect(safe))
    for _, object in root:GetDescendants() do
        safe(object)
    end
end

-- ============================================================
-- MASCOTE BASALT: luazinha viva + animacoes de abrir/fechar
function Library._InstallMascot(ScreenGui: ScreenGui, MainFrame: GuiObject)
    Library._WatchIcons(ScreenGui)
    local rng = Random.new()
    local WHITE = Color3.fromRGB(240, 244, 255)
    local SIZE = 56
    local GRAVITY = 650 -- menor = cai mais devagar; 0 = nunca cai

    local function make(class, props, parent)
        local object = Instance.new(class)
        for key, value in props do
            object[key] = value
        end
        object.Parent = parent
        return object
    end

    local function round(object, radius)
        make("UICorner", { CornerRadius = radius or UDim.new(1, 0) }, object)
        return object
    end

    local function shape(parent, x, y, w, h, color, z)
        return round(make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or WHITE,
            BorderSizePixel = 0, ZIndex = z or 803,
        }, parent))
    end

    local function glyph(parent, text, x, y, size, color, z)
        return make("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
            Text = text, TextSize = size, TextColor3 = color or WHITE,
            Font = Enum.Font.GothamBold, ZIndex = z or 806,
        }, parent)
    end

    local function lerp(a, b, t)
        return a + (b - a) * t
    end

    -- ---------- corpo e rosto ----------
    local Button = make("ImageButton", {
        Name = "FloatingToggle", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -48, 1, -48), Size = UDim2.fromOffset(SIZE, SIZE),
        BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false,
        Image = "", ZIndex = 800, Active = true, Selectable = false,
    }, ScreenGui)

    local Body = shape(Button, SIZE / 2, SIZE / 2, SIZE, SIZE, Color3.new(1, 1, 1), 801)
    Body.Name = "Body"
    local BodyScale = make("UIScale", {}, Body)
    local bodyGradient = make("UIGradient", { Rotation = 55 }, Body)
    local bodyStroke = make("UIStroke", { Thickness = 2.2, Color = Color3.fromRGB(122, 163, 255) }, Body)

    local eyes, brows, happy, crosses, hearts, blush = {}, {}, {}, {}, {}, {}
    for side = 1, 2 do
        local x = side == 1 and 19 or 37
        eyes[side] = shape(Body, x, 24, 8, 11)
        shape(eyes[side], 5, 3, 3, 3, Color3.fromRGB(122, 163, 255), 804)
        brows[side] = shape(Body, x, 14, 11, 3, WHITE, 804)
        happy[side] = {}
        for i = 1, 5 do
            local k = (i - 3) / 2
            happy[side][i] = shape(Body, x + k * 5, 22 + k * k * 5, 3.5, 3.5)
        end
        crosses[side] = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, 24),
            Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, ZIndex = 803,
        }, Body)
        shape(crosses[side], 6, 6, 12, 3).Rotation = 45
        shape(crosses[side], 6, 6, 12, 3).Rotation = -45
        hearts[side] = glyph(Body, "♥", x, 24, 17, Color3.fromRGB(255, 92, 138))
        blush[side] = shape(Body, side == 1 and 11 or 45, 34, 9, 5, Color3.fromRGB(255, 110, 150), 802)
        blush[side].BackgroundTransparency = 1
    end

    local mouth = {}
    for i = 1, 9 do
        mouth[i] = shape(Body, 28, 39, 3.2, 3.2)
    end
    local openMouth = shape(Body, 28, 40, 9, 10, Color3.fromRGB(255, 150, 175), 804)
    local angerMark = glyph(Body, "💢", 50, 6, 18)
    local moon = shape(Button, SIZE / 2, SIZE / 2, 9, 9, WHITE, 802)
    make("UIStroke", { Thickness = 2, Color = Color3.fromRGB(122, 163, 255) }, moon)

    Library.FloatingButton = Button
    Library.FloatingIcon = Body
    Library.FloatingHint = nil

    -- ---------- estado ----------
    local mood, moodUntil = "idle", 0
    local anger = 0
    local clock, lastActivity = 0, 0
    local nextBlink, nextParticle = 2, 0
    local position: Vector2? = nil
    local velocity = Vector2.zero
    local flying = false
    local spin, squash, squashSpeed, jump = 0, 0, 0, 0
    local pointer = Vector2.zero
    local press = nil
    local hovering = false
    local rubLastX, rubDirection, rubCount, rubTime = nil, 0, 0, 0
    local face = { curve = 0.5, open = 0, eye = 1, brow = 0, browAlpha = 1 }
    local colorNow = Color3.fromRGB(32, 55, 128)
    local colorMood, colorTime = "", 0

    local function burst(at: Vector2, text: string, color: Color3, count: number, reach: number?)
        if Library.MascoteEscondido or Library.LowMode then return end
        for _ = 1, count do
            local particle = glyph(ScreenGui, text, at.X, at.Y, rng:NextInteger(11, 19), color, 850)
            local angle = rng:NextNumber(0, math.pi * 2)
            local distance = rng:NextNumber(0.5, 1) * (reach or 55)
            local tween = TweenService:Create(particle, TweenInfo.new(rng:NextNumber(0.6, 1), Enum.EasingStyle.Quad), {
                Position = UDim2.fromOffset(at.X + math.cos(angle) * distance, at.Y + math.sin(angle) * distance - 18),
                TextTransparency = 1,
                Rotation = rng:NextInteger(-60, 60),
            })
            tween.Completed:Once(function() particle:Destroy() end)
            tween:Play()
        end
    end

    local function ring(at: Vector2, color: Color3, from: number, to: number, duration: number)
        local circle = shape(ScreenGui, at.X, at.Y, from, from, color, 799)
        circle.BackgroundTransparency = 1
        local stroke = make("UIStroke", { Thickness = 5, Color = color }, circle)
        local info = TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        local tween = TweenService:Create(circle, info, { Size = UDim2.fromOffset(to, to) })
        TweenService:Create(stroke, info, { Transparency = 1, Thickness = 0 }):Play()
        tween.Completed:Once(function() circle:Destroy() end)
        tween:Play()
    end

    local PRIORITY = { idle = 0, curious = 1, sad = 2, happy = 2, surprised = 2, love = 3, dizzy = 4, angry = 4 }

    local function feel(newMood: string, duration: number, force: boolean?)
        lastActivity = clock
        if not force and clock < moodUntil and (PRIORITY[newMood] or 0) < (PRIORITY[mood] or 0) then
            return
        end
        mood, moodUntil = newMood, clock + duration
    end

    local function pop(strength: number)
        squashSpeed += strength
    end

    local function center(): Vector2
        return position or (ScreenGui.AbsoluteSize - Vector2.new(48, 48))
    end

    local petReward: (() -> ())? = nil

    local function pet()
        if mood == "angry" then
            anger -= 1
            if anger > 0 then
                pop(2)
                return
            end
            anger = 0
        end
        feel("love", 2.2, true)
        if petReward then petReward() end
        burst(center() - Vector2.new(0, 22), "♥", Color3.fromRGB(255, 92, 138), 2, 40)
        jump = math.max(jump, 5)
    end

    local function rub(x: number)
        if rubLastX then
            local delta = x - rubLastX
            if math.abs(delta) >= 2 then
                local direction = math.sign(delta)
                if direction ~= rubDirection then
                    if clock - rubTime > 0.7 then rubCount = 0 end
                    rubCount += 1
                    rubDirection, rubTime = direction, clock
                    if rubCount >= 4 then
                        rubCount = 0
                        pet()
                    end
                end
                rubLastX = x
            end
        else
            rubLastX = x
        end
    end

    -- ---------- subir e entrar no hub ----------
    local perch: Vector2? = nil -- posicao relativa ao canto do hub
    local landedAt, riseTo = nil, nil
    local nextClimb = 8

    local function hubRect()
        if not Library.Toggled or not MainFrame.Visible or MainFrame.AbsoluteSize.X <= 0 then return nil end
        return MainFrame.AbsolutePosition - ScreenGui.AbsolutePosition, MainFrame.AbsoluteSize
    end

    local function tryEnterHub(): boolean
        local corner, size = hubRect()
        if not corner then return false end
        local offset = position - corner
        if offset.X < 0 or offset.X > size.X or offset.Y < -50 or offset.Y > size.Y then return false end
        if offset.Y < 35 then
            offset = Vector2.new(offset.X, -SIZE / 2 + 4) -- sentado em cima
        end
        perch = offset
        flying, velocity = false, Vector2.zero
        feel("happy", 1.5, true)
        pop(6)
        return true
    end

    -- ---------- ir ate um objetivo (biscoito, estrela) ----------
    local errand = nil

    -- ---------- tedio: brincadeiras ----------
    local activity = nil
    local nextActivity, lastInput, lastGame, yawned = 9, 0, "", false

    local function stopActivity()
        if activity and activity.name == "hide" and perch then
            perch = Vector2.new(perch.X, -SIZE / 2 + 4) -- sai do esconderijo
        end
        activity = nil
    end

    local function startActivity(name: string?)
        local corner, size = hubRect()
        local games = { "dance", "flip", "juggle" }
        if corner then
            table.insert(games, "hide")
            table.insert(games, "hide")
            table.insert(games, "walk")
        end
        if not name then
            repeat name = games[rng:NextInteger(1, #games)] until name ~= lastGame
        end
        lastGame = name

        local info = {
            dance = { 5, "happy" }, flip = { 1.2, "happy" }, juggle = { 5, "happy" },
            chase = { 6, "curious" }, hide = { 14, "curious" }, walk = { 9, "idle" },
        }
        activity = { name = name, start = clock, ends = clock + info[name][1], mood = info[name][2] }
        mood, moodUntil = activity.mood, activity.ends -- nao conta como interacao
        if name == "hide" then
            activity.side = rng:NextInteger(1, 3) -- esquerda, direita ou em cima
            activity.along = rng:NextNumber(0.25, 0.75)
        elseif name == "walk" then
            perch = Vector2.new(SIZE, -SIZE / 2 + 4)
        elseif name == "chase" then
            perch, riseTo = nil, nil
        end
    end

    local function found()
        stopActivity()
        feel("happy", 1.8, true)
        jump = 14
        burst(center(), "!", Color3.fromRGB(255, 225, 110), 3, 45)
    end

    -- ---------- fugir quando esta brava ----------
    local escape: Vector2? = nil
    local stamina, tiredUntil, dustTime = 4, 0, 0
    local feet = {}
    for side = 1, 2 do
        feet[side] = shape(Button, SIZE / 2, SIZE, 13, 8, Color3.fromRGB(122, 163, 255), 800)
        feet[side].Visible = false
    end

    local function flee(threat: Vector2): boolean
        if mood ~= "angry" or clock < tiredUntil then return false end
        if escape then return true end
        local screen = ScreenGui.AbsoluteSize
        local best, bestScore = nil, -math.huge
        for _ = 1, 12 do
            local spot = Vector2.new(rng:NextNumber(SIZE, screen.X - SIZE), rng:NextNumber(SIZE, screen.Y - SIZE))
            local score = (spot - threat).Magnitude - (spot - center()).Magnitude * 0.35
            if score > bestScore then best, bestScore = spot, score end
        end
        escape, flying, velocity = best, false, Vector2.zero
        perch, riseTo, landedAt = nil, nil, nil
        burst(center(), "💢", Color3.fromRGB(255, 90, 90), 1, 30)
        return true
    end

    -- ---------- mouse e toque ----------
    Library:GiveSignal(Button.MouseEnter:Connect(function()
        hovering = true
        if mood == "sleep" then
            feel("surprised", 0.8, true)
            pop(5)
        end
    end))
    Library:GiveSignal(Button.MouseLeave:Connect(function()
        hovering, rubLastX = false, nil
    end))

    Library:GiveSignal(Button.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        local at = Vector2.new(input.Position.X, input.Position.Y) - ScreenGui.AbsolutePosition
        pointer = at
        if mood == "angry" then escape = nil end -- novo toque, nova fuga
        if flee(at) then return end -- brava: nao deixa pegar
        lastInput = clock
        if activity and activity.name == "hide" then
            found()
            return
        end
        stopActivity()
        press = {
            input = input, start = at, offset = center() - at,
            grabbed = false, travel = 0, last = at,
            samples = { { time = os.clock(), at = at } },
        }
        rubLastX = nil
        flying, velocity = false, Vector2.zero
        lastActivity = clock
        pop(-3)
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
        local isTouch = input.UserInputType == Enum.UserInputType.Touch
        if not isTouch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if isTouch and press and input ~= press.input then return end
        pointer = Vector2.new(input.Position.X, input.Position.Y) - ScreenGui.AbsolutePosition
        lastInput = clock

        if not press then
            if activity and activity.name == "hide" and clock - activity.start > 2
                and (pointer - center()).Magnitude < 34 then
                local corner, size = hubRect()
                local offset = corner and pointer - corner
                if offset and (offset.X < 0 or offset.Y < 0 or offset.X > size.X or offset.Y > size.Y) then
                    found()
                    return
                end
            end
            if (pointer - center()).Magnitude < 95 and flee(pointer) then return end
            if hovering then rub(pointer.X) end
            return
        end

        press.travel += (pointer - press.last).Magnitude
        press.last = pointer
        table.insert(press.samples, { time = os.clock(), at = pointer })
        while #press.samples > 2 and os.clock() - press.samples[1].time > 0.1 do
            table.remove(press.samples, 1)
        end

        if not press.grabbed then
            if (pointer - press.start).Magnitude > 32 then
                press.grabbed = true
                perch, riseTo, landedAt = nil, nil, nil
                errand = nil
                feel("surprised", 0.6)
            else
                rub(pointer.X) -- no celular, esfregar o dedo faz carinho
            end
        end
    end))

    local function release(canClick: boolean)
        local current = press
        press = nil
        rubLastX = nil
        if not current then return end

        if current.grabbed then
            local first, last = current.samples[1], current.samples[#current.samples]
            local elapsed = math.max(os.clock() - first.time, 1 / 60)
            velocity = (last.at - first.at) / elapsed
            if velocity.Magnitude > 2800 then velocity = velocity.Unit * 2800 end
            flying = true
            if velocity.Magnitude < 500 and tryEnterHub() then return end
            if velocity.Magnitude > 700 then
                anger += 1
                feel("surprised", 1, true)
                burst(center(), "✦", WHITE, 5)
            end
        elseif canClick and current.travel < 24 and not current.consumed then
            anger = math.max(0, anger - 0.25)
            pop(6)
            Library:Toggle()
        end
    end

    Library:GiveSignal(UserInputService.InputEnded:Connect(function(input)
        if not press then return end
        if input == press.input or (press.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseButton1) then
            release(true)
        end
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        release(false)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function()
        lastInput = clock
    end))

    -- ---------- reage ao que acontece no hub ----------
    local OriginalNotify = Library.Notify
    if OriginalNotify then
        Library.Notify = function(...)
            feel("surprised", 1.2)
            pop(5)
            burst(center() - Vector2.new(0, 30), "!", WHITE, 1, 20)
            return OriginalNotify(...)
        end
    end

    local watched = {}
    local activeTab = Library.ActiveTab
    local watchTimer = 0
    local function watch()
        for _, list in { Library.Toggles, Library.Options } do
            for _, element in list do
                local value = element.Value
                local old = watched[element]
                if old ~= nil and old ~= value then
                    if value == true then
                        feel("happy", 1.4)
                        jump = 12
                        burst(center(), "✦", Color3.fromRGB(255, 225, 110), 4)
                    elseif value == false then
                        feel("sad", 1.1)
                    else
                        feel("curious", 0.8)
                        pop(2)
                    end
                end
                watched[element] = value
            end
        end
        if Library.ActiveTab ~= activeTab then
            activeTab = Library.ActiveTab
            feel("curious", 1)
            jump = 8
        end
    end

    -- ---------- desenho a cada frame ----------
    Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
        if Library.Unloaded or not Button.Parent then return end
        dt = math.min(dt, 1 / 30)
        clock += dt
        local screen = ScreenGui.AbsoluteSize
        if screen.X <= 0 then return end
        if not position then
            position = screen - Vector2.new(48, 48)
        end

        watchTimer += dt
        if watchTimer > 0.15 then
            watchTimer = 0
            watch()
        end

        -- fisica: segurado ou voando
        local half = SIZE / 2
        -- o hub fechou com ele dentro ou em cima: cai
        if perch and not hubRect() then
            perch = nil
            flying, velocity = true, Vector2.new(rng:NextNumber(-90, 90), -160)
            feel("surprised", 1.2, true)
        end
        -- sono e tedio
        local sleepAfter = Library.TempoDormir or 30
        local away = clock - lastInput
        if mood == "sleep" and clock - lastInput < 0.2 then
            feel("surprised", 1, true) -- acordou assustado
            jump = 12
        end
        if away < 1 then yawned = false end
        if not yawned and away > sleepAfter - 3 and away < sleepAfter then
            yawned = true
            stopActivity()
            mood, moodUntil = "surprised", clock + 1.5 -- bocejo
        end
        if activity and (clock > activity.ends or press or flying or escape or mood ~= activity.mood
            or ((activity.name == "hide" or activity.name == "walk") and not hubRect())) then
            stopActivity()
            nextActivity = clock + rng:NextNumber(5, 10)
        end
        if not activity and not errand and clock > nextActivity and mood == "idle" and not press and not flying
            and not landedAt and not riseTo
            and clock - lastActivity > 7 and away < sleepAfter - 4 then
            startActivity()
        end
        if activity and activity.name == "hide" then
            local corner, size = hubRect()
            if corner then
                -- some atras da janela e de vez em quando espia pela borda
                local t = clock - activity.start
                local peek = t > 2.5 and math.clamp(math.sin((t - 2.5) * 2) * 2, 0, 1) or 0
                local inside = SIZE / 2 + 6 - peek * (SIZE / 2 + 12)
                if activity.side == 1 then
                    perch = Vector2.new(inside, size.Y * activity.along)
                elseif activity.side == 2 then
                    perch = Vector2.new(size.X - inside, size.Y * activity.along)
                else
                    perch = Vector2.new(size.X * activity.along, inside)
                end
            end
        elseif activity and activity.name == "walk" and perch then
            local _, size = hubRect()
            if size then
                local x = SIZE / 2 + (size.X - SIZE) * (0.5 - 0.5 * math.cos((clock - activity.start) * 0.8))
                perch = Vector2.new(x, -SIZE / 2 + 4)
            end
        end

        local climbing = false
        if press and press.grabbed then
            local goal = pointer + press.offset
            local move = goal - position
            spin = lerp(spin, math.clamp(move.X * 2, -35, 35), math.min(1, dt * 12))
            position = goal
            lastActivity = clock
        elseif flying then
            velocity += Vector2.new(0, GRAVITY * dt)
            velocity *= math.exp(-0.45 * dt)
            position += velocity * dt
            spin += velocity.X * dt * 0.9
            local x, y, hit = position.X, position.Y, 0
            if x < half or x > screen.X - half then
                x = math.clamp(x, half, screen.X - half)
                hit = math.abs(velocity.X)
                velocity = Vector2.new(-velocity.X * 0.68, velocity.Y)
            end
            if y < half or y > screen.Y - half then
                y = math.clamp(y, half, screen.Y - half)
                hit = math.max(hit, math.abs(velocity.Y))
                velocity = Vector2.new(velocity.X * 0.85, -velocity.Y * 0.62)
            end
            position = Vector2.new(x, y)
            if hit > 260 then
                pop(-math.min(hit / 140, 9))
                burst(position, "✦", WHITE, math.min(math.floor(hit / 250), 6))
                if hit > 900 then feel("dizzy", 1.6, true) end
            end
            local onFloor = GRAVITY == 0 or y >= screen.Y - half - 1
            if onFloor and velocity.Magnitude < 70 then
                flying, velocity = false, Vector2.zero
                landedAt = clock
                spin = (spin + 180) % 360 - 180
                if anger >= 3 then
                    anger = 3
                    feel("angry", 9, true)
                elseif anger >= 1 then
                    feel("angry", 8, true)
                end
            end
        elseif escape and mood == "angry" then
            local move = escape - position
            stamina -= dt
            lastActivity = clock
            if move.Magnitude < 12 then
                escape = nil
            else
                position += move.Unit * math.min(move.Magnitude, 620 * dt)
                spin = math.clamp(move.X, -18, 18)
            end
            dustTime += dt
            if dustTime > 0.12 then
                dustTime = 0
                burst(position + Vector2.new(0, 28), "●", Color3.fromRGB(190, 190, 200), 1, 18)
            end
            if stamina <= 0 then -- cansou: agora da para pegar
                escape, stamina, tiredUntil = nil, 4, clock + 3
                burst(position, "💦", WHITE, 3, 40)
            end
        elseif errand then
            escape = nil
            local goal = errand.target()
            if not goal then
                errand = nil
            else
                local move = goal - position
                climbing = true
                if move.Magnitude < 30 then
                    local arrive = errand.arrive
                    errand = nil
                    arrive()
                else
                    position += move.Unit * math.min(move.Magnitude, 420 * dt)
                    spin = math.clamp(move.X * 0.2, -18, 18)
                end
            end
        elseif perch then
            escape = nil
            local corner = hubRect()
            local move = corner + perch - position
            climbing = move.Magnitude > 8
            position += move * math.min(1, dt * (climbing and 5 or 20))
            spin = lerp(spin, climbing and math.clamp(move.X * 0.2, -20, 20) or math.sin(clock * 1.6) * 5,
                math.min(1, dt * 7))
        else
            escape = nil
            if mood ~= "angry" then stamina = 4 end
            -- depois de um tempo no chao, volta a flutuar
            if landedAt and clock - landedAt > 4 and mood ~= "angry" then
                riseTo, landedAt = position.Y - 110, nil
            end
            if riseTo then
                position = Vector2.new(position.X, lerp(position.Y, riseTo, math.min(1, dt * 1.5)))
                if math.abs(position.Y - riseTo) < 3 then riseTo = nil end
            end
            spin = lerp(spin, math.sin(clock * 1.6) * 6, math.min(1, dt * 7))
        end
        position = Vector2.new(
            math.clamp(position.X, half, math.max(half, screen.X - half)),
            math.clamp(position.Y, half, math.max(half, screen.Y - half))
        )

        -- humor atual
        if clock > moodUntil then
            if mood == "dizzy" and anger >= 1 then
                feel("angry", 8, true)
            elseif clock - lastInput >= (Library.TempoDormir or 30) and not hovering then
                mood = "sleep"
            else
                if mood == "angry" then anger = 0 end
                mood = hovering and "curious" or "idle"
            end
        end

        local targets = {
            idle      = { 0.5, 0, 1, 0, 1, Color3.fromRGB(32, 55, 128) },
            curious   = { 0.35, 0.25, 1.2, -8, 0, Color3.fromRGB(45, 75, 165) },
            happy     = { 1, 0.35, 1, 0, 1, Color3.fromRGB(55, 90, 200) },
            love      = { 1, 0, 1, 0, 1, Color3.fromRGB(150, 60, 130) },
            sad       = { -0.7, 0, 0.75, -20, 0, Color3.fromRGB(30, 45, 90) },
            surprised = { 0, 1, 1.35, 0, 1, Color3.fromRGB(70, 80, 190) },
            dizzy     = { -0.2, 0.45, 1, 0, 1, Color3.fromRGB(65, 110, 100) },
            angry     = { -1, 0, 0.7, 25, 0, Color3.fromRGB(190, 40, 45) },
            sleep     = { 0.2, 0.2, 0.08, 0, 1, Color3.fromRGB(22, 34, 78) },
        }
        local target = targets[mood]
        local blend = math.min(1, dt * 11)
        face.curve = lerp(face.curve, target[1], blend)
        face.open = lerp(face.open, target[2], blend)
        face.eye = lerp(face.eye, target[3], blend)
        face.brow = lerp(face.brow, target[4], blend)
        face.browAlpha = lerp(face.browAlpha, target[5], blend)
        colorNow = colorNow:Lerp(target[6], blend * 0.6)
        if mood ~= colorMood then
            colorMood, colorTime = mood, 0.6
        end
        if colorTime > 0 then
            colorTime -= dt
            bodyGradient.Color = ColorSequence.new(colorNow, colorNow:Lerp(Color3.new(0, 0, 0), 0.6))
            bodyStroke.Color = colorNow:Lerp(Color3.new(1, 1, 1), 0.45)
        end

        local blink = 1
        if clock > nextBlink then
            blink = 0.12
            if clock > nextBlink + 0.13 then nextBlink = clock + rng:NextNumber(1.8, 4.5) end
        end
        local look = pointer - position
        if look.Magnitude > 0 then
            look = look.Unit * math.min(look.Magnitude / 50, 3)
        end

        for side = 1, 2 do
            local x = side == 1 and 19 or 37
            eyes[side].Visible = mood ~= "happy" and mood ~= "love" and mood ~= "dizzy"
            eyes[side].Position = UDim2.fromOffset(x + look.X, 24 + look.Y)
            eyes[side].Size = UDim2.fromOffset(8, math.max(2, 11 * face.eye * blink))
            eyes[side]:FindFirstChildWhichIsA("Frame").Visible = face.eye * blink > 0.5
            for _, dot in happy[side] do dot.Visible = mood == "happy" end
            crosses[side].Visible = mood == "dizzy"
            crosses[side].Rotation = clock * 360
            hearts[side].Visible = mood == "love"
            hearts[side].TextSize = 17 + math.sin(clock * 10) * 3
            brows[side].BackgroundTransparency = face.browAlpha
            brows[side].Rotation = side == 1 and face.brow or -face.brow
            blush[side].BackgroundTransparency = lerp(blush[side].BackgroundTransparency,
                (mood == "love" or mood == "happy") and 0.15 or 1, blend)
        end
        for i, dot in mouth do
            local k = (i - 5) / 4
            dot.Position = UDim2.fromOffset(28 + k * 9, 39 + (1 - k * k) * face.curve * 5 - face.curve * 2)
            dot.Visible = face.open < 0.6
        end
        openMouth.Visible = face.open > 0.15
        openMouth.Size = UDim2.fromOffset(10 * face.open, 11 * face.open)
        angerMark.Visible = mood == "angry"
        angerMark.TextSize = 17 + math.sin(clock * 14) * 4

        -- particulas do humor
        if clock > nextParticle then
            nextParticle = clock + 0.45
            if mood == "angry" then
                burst(position - Vector2.new(0, 26), "●", Color3.fromRGB(200, 200, 210), 2, 26)
            elseif mood == "love" then
                burst(position - Vector2.new(0, 24), "♥", Color3.fromRGB(255, 120, 160), 1, 36)
            elseif mood == "sleep" then
                nextParticle = clock + 1.3
                burst(position + Vector2.new(-14, -28), "z", WHITE, 1, 22)
            end
        end

        -- mola de esticar/achatar, pulinho e tremedeira
        squashSpeed += (-squash * 240 - squashSpeed * 14) * dt
        squash = math.clamp(squash + squashSpeed * dt, -0.35, 0.35)
        jump = math.max(0, jump - dt * 30)
        local hop = math.abs(math.sin(clock * 11)) * jump
        local shake = mood == "angry" and math.sin(clock * 55) * 2.5 or 0
        local float = (flying or press) and 0 or math.sin(clock * 2.2) * (perch and 2 or 9)
        BodyScale.Scale = 1 + squash * 0.5 + (hovering and 0.08 or 0) + math.sin(clock * 2.2) * 0.02
        Body.Size = UDim2.fromOffset(SIZE * (1 - squash * 0.4), SIZE * (1 + squash * 0.4))
        Body.Position = UDim2.fromOffset(half + shake, half + float - hop)
        local game = activity and activity.name
        local extra = 0
        if game == "dance" then
            extra = math.sin(clock * 9) * 22
            jump = math.max(jump, 7)
        elseif game == "flip" then
            extra = 360 * math.clamp((clock - activity.start) / 0.9, 0, 1)
            jump = math.max(jump, 16)
        elseif mood == "sleep" then
            extra = 22 -- deitadinho
        end
        if (game == "dance" or game == "juggle") and rng:NextNumber(0, 1) < dt * 2.5 then
            burst(position - Vector2.new(0, 30), game == "dance" and "♪" or "✦", WHITE, 1, 30)
        end
        Body.Rotation = spin + extra
        moon.Position = UDim2.fromOffset(half + math.cos(clock * 1.8) * 37, half + math.sin(clock * 1.8) * 15)
        moon.ZIndex = math.sin(clock * 1.8) > 0 and 807 or 800
        if game == "juggle" then
            moon.Position = UDim2.fromOffset(half + math.cos(clock * 6) * 30,
                half - 24 - math.abs(math.sin(clock * 6)) * 34)
        end
        -- escondido fica atras da janela
        Button.ZIndex = game == "hide" and MainFrame.ZIndex - 1 or 800
        for side = 1, 2 do
            local stride = math.sin(clock * 28 + side * math.pi)
            feet[side].Visible = escape ~= nil or climbing
            feet[side].Position = UDim2.fromOffset(half + (side == 1 and -13 or 13) + stride * 7,
                SIZE + 3 - math.max(0, stride) * 7)
        end
        Button.Position = UDim2.fromOffset(position.X, position.Y)
    end))

    -- ---------- abrir e fechar ----------
    local BaseToggle = Library.Toggle
    local busy = false

    local function baseVisibility(value: boolean)
        local animations = Library.Animations
        local previous = animations.ToggleWindow
        animations.ToggleWindow = false
        local ok, problem = pcall(BaseToggle, Library, value)
        animations.ToggleWindow = previous
        if not ok then warn(problem) end
    end

    local function easeOutBack(t)
        local u = t - 1
        return 1 + 2.4 * u * u * u + 1.4 * u * u
    end

    -- animacao em fatias: pecas criadas uma vez so; o hub apenas liga ou desliga
    if Library.AnimacaoAbrir == nil then Library.AnimacaoAbrir = true end
    local SLICES = 8
    local slices = {}
    for i = 1, SLICES do
        local slice = make("Frame", {
            Name = "MascotWarp", AnchorPoint = Vector2.new(0.5, 0.5), Visible = false,
            BorderSizePixel = 0, ZIndex = 700,
        }, ScreenGui)
        round(slice, UDim.new(0, 6))
        make("Frame", {
            Name = "Line", BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2), ZIndex = 701,
        }, slice)
        slices[i] = slice
    end

    local function tween(object, time, style, direction, delayTime, goal)
        TweenService:Create(object, TweenInfo.new(time, style, direction, 0, false, delayTime), goal):Play()
    end

    local function warp(opening: boolean)
        local size = MainFrame.AbsoluteSize
        if size.X <= 0 then
            baseVisibility(opening)
            return
        end
        busy = true
        local corner = MainFrame.AbsolutePosition - ScreenGui.AbsolutePosition
        local mascot = center()
        local height = size.Y / SLICES

        for i, slice in slices do
            local place = UDim2.fromOffset(corner.X + size.X / 2, corner.Y + height * (i - 0.5))
            local full = UDim2.fromOffset(size.X, height + 1)
            local line = slice:FindFirstChild("Line")
            slice.BackgroundColor3 = Library.Scheme.BackgroundColor
            line.BackgroundColor3 = Library.Scheme.AccentColor
            line.BackgroundTransparency = 0
            slice.BackgroundTransparency = 0
            slice.Visible = true
            if opening then
                slice.Position = UDim2.fromOffset(mascot.X, mascot.Y)
                slice.Size = UDim2.fromOffset(8, 8)
                slice.Rotation = (i % 2 == 0) and 120 or -120
                tween(slice, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, (SLICES - i) * 0.025,
                    { Position = place, Size = full, Rotation = 0 })
            else
                slice.Position, slice.Size, slice.Rotation = place, full, 0
                tween(slice, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.In, (i - 1) * 0.03,
                    { Position = UDim2.fromOffset(mascot.X, mascot.Y), Size = UDim2.fromOffset(8, 8),
                      Rotation = (i % 2 == 0) and 180 or -180 })
            end
        end

        ring(mascot, Library.Scheme.AccentColor, 20, 170, 0.45)
        feel(opening and "happy" or "surprised", 1.2)
        pop(opening and 8 or -5)

        local function done()
            for _, slice in slices do slice.Visible = false end
            busy = false
        end

        if not opening then
            baseVisibility(false)
            task.delay(0.56, function()
                if Library.Unloaded then return end
                done()
                feel("happy", 1.2, true)
                pop(11) -- "engoliu" o hub
                burst(center(), "✦", Color3.fromRGB(255, 225, 110), 5, 70)
            end)
            return
        end

        task.delay(0.49, function()
            if Library.Unloaded then return end
            baseVisibility(true)
            -- as fatias se abrem para os lados, revelando o hub
            for i, slice in slices do
                local side = (i % 2 == 0) and 1 or -1
                local y = corner.Y + height * (i - 0.5)
                tween(slice, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0,
                    { Position = UDim2.fromOffset(corner.X + size.X / 2 + side * size.X * 0.35, y),
                      Size = UDim2.fromOffset(size.X * 0.3, 2), BackgroundTransparency = 1 })
                tween(slice:FindFirstChild("Line"), 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0,
                    { BackgroundTransparency = 1 })
            end
            task.delay(0.23, done)
        end)
    end

    -- diagnostico: maior travada nos 30 frames depois de abrir/fechar (console F9)
    local measuring = false
    local function measure(opening: boolean)
        if measuring then return end
        measuring = true
        local frames, worst = 0, 0
        local connection
        connection = RunService.RenderStepped:Connect(function(dt)
            frames += 1
            worst = math.max(worst, dt)
            if frames >= 30 then
                connection:Disconnect()
                measuring = false
                print(string.format("[Mascote v4] %s: maior travada %d ms (animacao %s)",
                    opening and "abrir" or "fechar", math.floor(worst * 1000),
                    Library.AnimacaoAbrir and "ligada" or "desligada"))
            end
        end)
        Library:GiveSignal(connection)
    end

    Library.Toggle = function(self, value)
        local opening = if typeof(value) == "boolean" then value else not Library.Toggled
        if busy then return end
        if opening == Library.Toggled and MainFrame.Visible == opening then return end

        if Library.ActiveLoading or not MainFrame.Parent then
            return BaseToggle(self, value)
        end

        measure(opening)
        if Library.AnimacaoAbrir and Library.Animations.Enabled ~= false and not Library.MascoteEscondido then
            warp(opening)
        else
            baseVisibility(opening) -- instantaneo: nenhum efeito na tela
            feel(opening and "happy" or "surprised", 1)
            pop(opening and 7 or -5)
        end
    end

    Library._InstallExtras({
        make = make, glyph = glyph, burst = burst, feel = feel, pop = pop,
        screen = ScreenGui, body = Body, button = Button, center = center,
        mood = function() return mood end,
        press = function() return press end,
        jump = function(height) jump = height end,
        onPet = function(callback) petReward = callback end,
        go = function(target, arrive)
            stopActivity()
            perch, riseTo, landedAt, flying = nil, nil, nil, false
            errand = { target = target, arrive = arrive }
        end,
        stopGoing = function() errand = nil end,
    })

    Library._InstallVisual(MainFrame, ScreenGui)

    -- animacao de entrada quando o hub ja abre sozinho
    if Library.AnimacaoAbrir and Library.Toggled and Library.Animations.Enabled ~= false
        and not Library.MascoteEscondido then
        task.defer(function()
            if Library.Toggled and not busy and MainFrame.Parent then
                baseVisibility(false)
                warp(true)
            end
        end)
    end
end

-- ============================================================
-- EXTRAS DO MASCOTE: falas, comida, amizade, bola, estrela, jogo, amigos e fogos
function Library._InstallExtras(api)
    local rng = Random.new()
    local make, glyph, burst, feel = api.make, api.glyph, api.burst, api.feel
    local screenGui, body = api.screen, api.body
    local WHITE = Color3.fromRGB(240, 244, 255)
    local GOLD = Color3.fromRGB(255, 215, 90)

    -- ---------- salvar progresso ----------
    local points, record = 0, 0
    pcall(function()
        local a, b = readfile("BasaltMascote.txt"):match("(%d+);(%d+)")
        points, record = tonumber(a) or 0, tonumber(b) or 0
    end)
    local function save()
        pcall(function() writefile("BasaltMascote.txt", string.format("%d;%d", points, record)) end)
    end

    -- ---------- balao de fala ----------
    local bubble = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(170, 34), Visible = false,
        BackgroundColor3 = WHITE, BorderSizePixel = 0, Text = "", TextWrapped = true,
        TextColor3 = Color3.fromRGB(25, 30, 60), TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 860,
    }, screenGui)
    make("UICorner", { CornerRadius = UDim.new(0, 16) }, bubble)
    Library._Style(bubble, 0.2)
    bubble.TextColor3, bubble.Size = WHITE, UDim2.fromOffset(190, 40)
    local bubbleTime = 0
    local function say(text: string, duration: number?)
        if not Library.Falas or Library.MascoteEscondido then return end -- falas desligadas
        bubble.Text, bubble.Visible = text, true
        Library._Type(bubble)
        bubbleTime = duration or 2.2
        api.pop(2)
    end

    local phrases = {
        love = { "que gostoso! ♥", "mais carinho!" }, angry = { "me larga!", "nem chega perto!" },
        dizzy = { "tudo girando...", "ai ai ai" }, sleep = { "zzz...", "só 5 minutinhos..." },
        happy = { "eba!", "boa!" }, sad = { "ah não...", "poxa" }, surprised = { "eita!", "ué?!" },
    }

    -- ---------- amizade e acessorios ----------
    local function level(): number
        return math.min(4, math.floor(points / 20))
    end
    local function firework(at: Vector2)
        local colors = { GOLD, Color3.fromRGB(255, 90, 140), Color3.fromRGB(100, 220, 255), Color3.fromRGB(130, 255, 140) }
        burst(at, "✦", colors[rng:NextInteger(1, 4)], 14, 110)
    end
    local function reward(amount: number)
        local before = level()
        points += amount
        save()
        if level() > before then
            say("amizade nível " .. level() .. "! ♥", 3)
            firework(api.center() - Vector2.new(0, 70))
        end
    end

    local hat = glyph(body, "", 28, 1, 24, WHITE, 810)

    -- gorro desenhado: cone curvado, barra branca e pompom
    local gorro = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 810 }, body)
    local function piece(x, y, w, h, color, z)
        local frame = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z,
        }, gorro)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, frame)
    end
    local RED, DARK = Color3.fromRGB(220, 38, 52), Color3.fromRGB(165, 22, 40)
    for i = 0, 16 do -- cone que vai afinando e tombando para o lado
        local t = i / 16
        piece(27 + t * t * 17, 3 - t * 22, 36 - t * 26, 8, RED, 811)
    end
    for i = 1, 8 do -- ponta caida
        local t = i / 8
        piece(44 + t * 8, -19 + t * t * 14, 10 - t * 3, 10 - t * 3, if i > 5 then DARK else RED, 812)
    end
    piece(28, 6, 44, 10, WHITE, 813) -- barra
    piece(53, -3, 13, 13, WHITE, 814) -- pompom

    -- ---------- menu: comida e bola ----------
    local function roundButton(text: string)
        local button = make("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(36, 36), Visible = false,
            BackgroundColor3 = Color3.fromRGB(30, 40, 80), BorderSizePixel = 0, AutoButtonColor = true,
            Text = text, TextSize = 21, TextColor3 = WHITE, ZIndex = 870,
        }, screenGui)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, button)
        return button
    end
    local foodButton, ballButton = roundButton("🍪"), roundButton("⚽")
    local gearButton = roundButton("⚙️")
    Library._MascotGear = gearButton
    local menuTime = 0

    local cookie = glyph(screenGui, "🍪", 0, 0, 28, WHITE, 840)
    cookie.Visible = false
    local hunger = 0

    local ball = roundButton("⚽")
    ball.BackgroundTransparency, ball.TextSize = 1, 46
    ball.Size = UDim2.fromOffset(60, 60)
    local ballPosition, ballVelocity, kicks = nil, Vector2.zero, 0

    local star = roundButton("⭐")
    star.BackgroundTransparency = 1
    local starPosition, starVelocity = nil, Vector2.zero
    local nextStar = rng:NextNumber(45, 90)

    Library:GiveSignal(foodButton.Activated:Connect(function()
        menuTime = 0
        local screen = screenGui.AbsoluteSize
        local at = Vector2.new(rng:NextNumber(60, screen.X - 60), rng:NextNumber(80, screen.Y - 60))
        cookie.Position, cookie.Visible = UDim2.fromOffset(at.X, at.Y), true
        say("BISCOITO!!")
        api.go(function() return at end, function()
            cookie.Visible, hunger = false, 0
            burst(at, "●", Color3.fromRGB(205, 140, 80), 7, 35)
            feel("love", 2, true)
            say("nhac! delícia")
            reward(5)
        end)
    end))

    Library:GiveSignal(ballButton.Activated:Connect(function()
        menuTime = 0
        if ballPosition and kicks == 0 then -- apertar de novo guarda a bola
            ballPosition = nil
            return
        end
        local screen = screenGui.AbsoluteSize
        ballPosition = Vector2.new(math.clamp(api.center().X, 80, screen.X - 80), screen.Y * 0.45)
        ballVelocity, kicks = Vector2.zero, 0
        say("toca na bola pra começar! recorde: " .. record, 4)
    end))

    Library:GiveSignal(ball.Activated:Connect(function()
        if not ballPosition then return end
        kicks += 1
        ballVelocity = Vector2.new(rng:NextNumber(-150, 150), -460)
        burst(ballPosition, "✦", WHITE, 3, 35)
        burst(ballPosition - Vector2.new(0, 30), tostring(kicks), GOLD, 1, 20) -- contador
    end))

    Library:GiveSignal(star.Activated:Connect(function()
        if not starPosition then return end
        firework(starPosition)
        starPosition, star.Visible = nil, false
        api.stopGoing()
        say("você pegou a estrela!")
        reward(5)
    end))

    local function openMenu()
        menuTime = 5
    end
    Library:GiveSignal(api.button.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        task.delay(0.45, function() -- segurar o clique ou o dedo abre o menu
            local press = api.press() -- lido depois: a ordem dos eventos nao importa
            if press and press.input == input and not press.grabbed then
                press.consumed = true
                openMenu()
            end
        end)
    end))

    -- ---------- reacoes ao jogo ----------
    local player = Library.LocalPlayer
    local function watchCharacter(character)
        task.spawn(function()
            local humanoid = character:WaitForChild("Humanoid", 10)
            if humanoid then
                Library:GiveSignal(humanoid.Died:Connect(function()
                    feel("sad", 2.5, true)
                    say("NÃÃÃO! você morreu!", 2.5)
                end))
            end
        end)
    end
    if player.Character then watchCharacter(player.Character) end
    Library:GiveSignal(player.CharacterAdded:Connect(function(character)
        watchCharacter(character)
        feel("happy", 2, true)
        api.jump(14)
        say("voltou! 🎉")
    end))

    -- ---------- amigos no servidor ----------
    local friends = {}
    local function checkFriend(other, joined: boolean)
        if other == player then return end
        task.spawn(function()
            local ok, isFriend = pcall(player.IsFriendsWith, player, other.UserId)
            if not ok or not isFriend or Library.Unloaded then return end
            friends[other] = true
            feel("happy", 3, true)
            api.jump(18)
            say(other.DisplayName .. (joined and " chegou!! 🎉" or " tá aqui! 🎉"), 3.5)
            firework(api.center() - Vector2.new(0, 60))
        end)
    end
    Library:GiveSignal(Players.PlayerAdded:Connect(function(other) checkFriend(other, true) end))
    Library:GiveSignal(Players.PlayerRemoving:Connect(function(other)
        if friends[other] then
            friends[other] = nil
            feel("sad", 2, true)
            say(other.DisplayName .. " saiu...", 3)
        end
    end))
    for _, other in Players:GetPlayers() do
        checkFriend(other, false)
    end

    -- ---------- atualizacao ----------
    local lastMood, sayCooldown, slow, nextFirework, flungAt = "idle", 0, 1, 3, 0
    local greetedYear = false

    Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
        if Library.Unloaded then return end
        dt = math.min(dt, 1 / 30)
        local screen, at = screenGui.AbsoluteSize, api.center()
        if screen.X <= 0 then return end

        -- falas conforme o humor
        sayCooldown -= dt
        local mood = api.mood()
        if mood ~= lastMood then
            lastMood = mood
            local list = phrases[mood]
            if list and sayCooldown <= 0 and not bubble.Visible then
                say(list[rng:NextInteger(1, #list)], 1.8)
                sayCooldown = 6
            end
        end
        bubbleTime -= dt
        bubble.Visible = bubbleTime > 0
        bubble.Position = UDim2.fromOffset(math.clamp(at.X, 90, math.max(90, screen.X - 90)), math.max(38, at.Y - 56))

        menuTime -= dt
        if Library.MascoteEscondido then -- guarda tudo
            menuTime, ballPosition, starPosition = 0, nil, nil
            cookie.Visible, star.Visible, bubble.Visible = false, false, false
            api.stopGoing()
        end
        local open = menuTime > 0
        foodButton.Visible, ballButton.Visible, gearButton.Visible = open, open, open
        if open then bubble.Visible = false end
        -- os tres botoes em arco: em cima do bicho (ou embaixo, se ele estiver no topo)
        local side = if at.Y > 100 then -1 else 1
        foodButton.Position = UDim2.fromOffset(math.clamp(at.X - 46, 20, screen.X - 20), at.Y + side * 36)
        gearButton.Position = UDim2.fromOffset(math.clamp(at.X, 20, screen.X - 20), at.Y + side * 62)
        ballButton.Position = UDim2.fromOffset(math.clamp(at.X + 46, 20, screen.X - 20), at.Y + side * 36)

        hunger += dt
        if hunger > 240 then
            hunger = 150 -- reclama de novo daqui a 90s
            say("tô com fome... 🍪", 3)
        end

        -- embaixadinhas
        ball.Visible = ballPosition ~= nil
        if ballPosition then
            if kicks > 0 then -- so cai depois do primeiro toque
                ballVelocity += Vector2.new(0, 520 * dt)
            end
            ballPosition += ballVelocity * dt
            if ballPosition.X < 24 or ballPosition.X > screen.X - 24 then
                ballVelocity = Vector2.new(-ballVelocity.X, ballVelocity.Y)
                ballPosition = Vector2.new(math.clamp(ballPosition.X, 24, screen.X - 24), ballPosition.Y)
            end
            ball.Position = UDim2.fromOffset(ballPosition.X, ballPosition.Y)
            ball.Rotation += ballVelocity.X * dt
            if ballPosition.Y > screen.Y - 24 then
                ballPosition = nil
                if kicks > record then
                    record = kicks
                    save()
                    say("NOVO RECORDE: " .. record .. "!", 3)
                    firework(at - Vector2.new(0, 60))
                else
                    say("caiu! fez " .. kicks, 2.5)
                end
                reward(math.min(kicks, 20))
            end
        end

        -- estrela cadente
        nextStar -= dt
        if nextStar <= 0 and not starPosition and not ballPosition and not Library.MascoteEscondido then
            nextStar = rng:NextNumber(60, 120)
            starPosition = Vector2.new(-20, rng:NextNumber(60, screen.Y * 0.45))
            starVelocity = Vector2.new(190, 45)
            if not cookie.Visible and mood ~= "sleep" and mood ~= "angry" then
                say("uma estrela! ⭐")
                api.go(function() return starPosition end, function()
                    if not starPosition then return end
                    firework(starPosition)
                    starPosition = nil
                    feel("happy", 2, true)
                    say("peguei!! ⭐")
                    reward(5)
                end)
            end
        end
        star.Visible = starPosition ~= nil
        if starPosition then
            starPosition += starVelocity * dt
            star.Position = UDim2.fromOffset(starPosition.X, starPosition.Y)
            star.Rotation += 200 * dt
            if starPosition.X > screen.X + 30 then
                starPosition = nil
                api.stopGoing()
            end
        end

        -- arremessado no jogo
        slow += dt
        flungAt -= dt
        if slow > 0.2 then
            slow = 0
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root and flungAt <= 0 and root.AssemblyLinearVelocity.Magnitude > 180 then
                flungAt = 6
                feel("dizzy", 2, true)
                say("VOANDOOO!")
            end
        end

        -- horario e acessorios
        local now = os.date("*t")
        local night = now.hour >= 19 or now.hour < 6
        local wearing = level() < 3 and (night or Library.Gorro == true)
        gorro.Visible = wearing
        local hatText = if wearing then "" elseif level() >= 3 then "👑" elseif level() >= 1 then "🧢" else ""
        if hat:GetAttribute("Wanted") ~= hatText then
            hat:SetAttribute("Wanted", hatText)
            hat.Text = hatText
            hat.Visible = hatText ~= ""
        end

        -- Ano-Novo
        local party = Library.Fogos or (now.month == 12 and now.day == 31) or (now.month == 1 and now.day == 1)
        if party then
            nextFirework -= dt
            if nextFirework <= 0 then
                nextFirework = rng:NextNumber(12, 25)
                firework(Vector2.new(rng:NextNumber(100, screen.X - 100), rng:NextNumber(80, screen.Y * 0.4)))
            end
            if now.month == 1 and not greetedYear then
                greetedYear = true
                say("FELIZ ANO NOVO!! 🎆", 6)
                for i = 1, 6 do
                    task.delay(i * 0.35, function()
                        if not Library.Unloaded then firework(Vector2.new(screen.X * i / 7, screen.Y * 0.25)) end
                    end)
                end
            end
        end
    end))

    api.onPet(function() reward(2) end)
    task.delay(1, function()
        if not Library.Unloaded then say("oi! sou o Lunaris Bot 🌙", 3) end
    end)
end

-- ============================================================
-- VISUAL: vidro liquido ajustavel e abas que da pra reordenar
function Library._InstallVisual(MainFrame: GuiObject, ScreenGui: ScreenGui)
    local function make(class, props, parent)
        local object = Instance.new(class)
        for key, value in props do
            object[key] = value
        end
        object.Parent = parent
        return object
    end
    local function round(object, radius)
        make("UICorner", { CornerRadius = radius or UDim.new(1, 0) }, object)
    end
    local function isPointer(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
    end
    local function isMove(input)
        return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
    end

    -- ---------- vidro liquido ----------
    local glass = 0.35
    pcall(function() glass = math.clamp(tonumber(readfile("BasaltVidro.txt")) or glass, 0, 1) end)
    local originals = setmetatable({}, { __mode = "k" })

    local function isPanel(object): boolean
        if not object:IsA("GuiObject") then return false end
        local color, scheme = object.BackgroundColor3, Library.Scheme
        return color == scheme.BackgroundColor or color == scheme.MainColor
            or (scheme.SidebarColor ~= nil and color == scheme.SidebarColor)
    end

    local function paint(object)
        local base = originals[object]
        if base == nil then
            if not isPanel(object) or object.BackgroundTransparency >= 1 then return end
            base = object.BackgroundTransparency
            originals[object] = base
        end
        object.BackgroundTransparency = base + (1 - base) * glass * 0.85
    end

    -- reflexo que passa devagar pela janela
    local sheen = make("Frame", {
        Name = "GlassSheen", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(1, 1, 1), Active = false, ZIndex = 50,
    }, MainFrame)
    round(sheen, UDim.new(0, Library.CornerRadius))
    local gradient = make("UIGradient", { Rotation = 30, Offset = Vector2.new(-0.6, 0) }, sheen)
    TweenService:Create(gradient, TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Offset = Vector2.new(0.6, 0) }):Play()

    -- controle vertical: quanto mais pra cima, mais transparente
    local track = make("TextButton", {
        Name = "GlassSlider", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(1, 10, 0.5, 0), Size = UDim2.fromOffset(14, 160),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.75,
        BorderSizePixel = 0, ZIndex = 60,
    }, MainFrame)
    round(track)
    local knob = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 61,
    }, track)
    round(knob)

    function Library:SetGlass(value: number)
        glass = math.clamp(value, 0, 1)
        for _, object in MainFrame:GetDescendants() do
            if object ~= sheen and object ~= track and object ~= knob then paint(object) end
        end
        paint(MainFrame)
        gradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 1),
            NumberSequenceKeypoint.new(0.5, 1 - glass * 0.16),
            NumberSequenceKeypoint.new(0.65, 1), NumberSequenceKeypoint.new(1, 1),
        })
        knob.Position = UDim2.fromScale(0.5, 1 - glass)
    end

    Library:GiveSignal(MainFrame.DescendantAdded:Connect(function(object)
        task.defer(function()
            if object.Parent and object ~= sheen then paint(object) end
        end)
    end))

    local sliding = false
    local function slide(input)
        local height = track.AbsoluteSize.Y
        if height > 0 then
            Library:SetGlass(1 - (input.Position.Y - track.AbsolutePosition.Y) / height)
        end
    end
    Library:GiveSignal(track.InputBegan:Connect(function(input)
        if isPointer(input) then
            sliding = true
            slide(input)
        end
    end))

    -- ---------- reordenar abas ----------
    local sidebar = Library.BasaltSidebar
    local saved = {}
    pcall(function()
        local index = 0
        for name in readfile("BasaltAbas.txt"):gmatch("[^\n]+") do
            index += 1
            saved[name] = index
        end
    end)

    local function nameOf(button): string
        local label = button:FindFirstChildWhichIsA("TextLabel", true)
        return label and label.Text or button.Name
    end

    local function ordered()
        local list = {}
        for _, child in sidebar:GetChildren() do
            if child:IsA("GuiObject") then table.insert(list, child) end
        end
        table.sort(list, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
        return list
    end

    local hold = nil
    local landing = false

    local function animate(object, time, style, goal)
        local tween = TweenService:Create(object, TweenInfo.new(time, style, Enum.EasingDirection.Out), goal)
        tween:Play()
        return tween
    end

    local function toScreen(x: number, y: number)
        return UDim2.fromOffset(x - ScreenGui.AbsolutePosition.X, y - ScreenGui.AbsolutePosition.Y)
    end

    -- a aba "sai" da barra: vira uma copia que flutua; o lugar dela fica como um buraco
    local function lift(current)
        local button = current.button
        local size = button.AbsoluteSize
        current.ratio = math.max(size.Y / 40, 0.1)

        local copy = button:Clone()
        copy.AnchorPoint = Vector2.new(0.5, 0.5)
        copy.Size = UDim2.fromOffset(size.X / current.ratio, size.Y / current.ratio)
        copy.Position = toScreen(button.AbsolutePosition.X + size.X / 2, button.AbsolutePosition.Y + size.Y / 2)
        copy.BackgroundColor3 = Library.Scheme.SelectedColor
        copy.BackgroundTransparency = 0.05
        copy.ZIndex = 900
        copy.Parent = ScreenGui
        current.copy = copy
        current.scale = make("UIScale", { Scale = current.ratio }, copy)
        make("UIStroke", { Thickness = 2, Color = Library.Scheme.AccentColor }, copy)

        current.hidden = {}
        for _, child in button:GetChildren() do
            if child:IsA("GuiObject") and child.Visible then
                table.insert(current.hidden, child)
                child.Visible = false
            end
        end

        -- pulinho para cima
        animate(current.scale, 0.3, Enum.EasingStyle.Back, { Scale = current.ratio * 1.15 })
        animate(copy, 0.25, Enum.EasingStyle.Back, {
            Position = toScreen(button.AbsolutePosition.X + size.X / 2 + 14, button.AbsolutePosition.Y + size.Y / 2 - 18),
            Rotation = -5,
        })
    end

    -- a aba "entra" no lugar novo
    local function land(current)
        local button, copy = current.button, current.copy
        local size = button.AbsoluteSize
        landing = true
        animate(current.scale, 0.32, Enum.EasingStyle.Back, { Scale = current.ratio })
        local flight = animate(copy, 0.32, Enum.EasingStyle.Back, {
            Position = toScreen(button.AbsolutePosition.X + size.X / 2, button.AbsolutePosition.Y + size.Y / 2),
            Rotation = 0,
        })
        flight.Completed:Once(function()
            landing = false
            for _, child in current.hidden do child.Visible = true end
            copy:Destroy()
            -- quique e brilho ao encaixar
            local bounce = make("UIScale", { Scale = 0.85 }, button)
            local stroke = make("UIStroke", { Thickness = 4, Color = Library.Scheme.AccentColor }, button)
            animate(stroke, 0.45, Enum.EasingStyle.Quad, { Transparency = 1, Thickness = 0 })
            animate(bounce, 0.35, Enum.EasingStyle.Back, { Scale = 1 }).Completed:Once(function()
                bounce:Destroy()
                stroke:Destroy()
            end)
        end)
    end

    local function watchTab(button)
        if not button:IsA("TextButton") then return end
        task.defer(function()
            local index = saved[nameOf(button)]
            button.LayoutOrder = index or (100 + button.LayoutOrder)
        end)
        Library:GiveSignal(button.InputBegan:Connect(function(input)
            if not isPointer(input) or landing then return end
            local current = { button = button, input = input, start = input.Position, dragging = false }
            hold = current
            task.delay(0.35, function()
                if hold ~= current or Library.Unloaded then return end
                current.dragging = true
                sidebar.ScrollingEnabled = false
                lift(current)
            end)
        end))
    end

    local function moveTab(y: number)
        local list, target = ordered(), 1
        for _, child in list do
            if child ~= hold.button and y > child.AbsolutePosition.Y + child.AbsoluteSize.Y / 2 then
                target += 1
            end
        end
        local old = table.clone(list)
        table.remove(list, table.find(list, hold.button))
        table.insert(list, target, hold.button)
        for index, child in list do
            child.LayoutOrder = index
            local before = table.find(old, child)
            local label = child ~= hold.button and before ~= index and child:FindFirstChildWhichIsA("TextLabel", true)
            if label then -- as outras abas deslizam abrindo espaco
                local holder = label.Parent
                holder.Position = UDim2.fromOffset(0, (before - index) * (child.AbsoluteSize.Y / hold.ratio + 2))
                animate(holder, 0.22, Enum.EasingStyle.Quad, { Position = UDim2.fromOffset(0, 0) })
            end
        end
    end

    local function drop()
        local current = hold
        hold, sliding = nil, false
        if not current or not current.dragging then return end
        sidebar.ScrollingEnabled = true
        land(current)
        local names = {}
        for index, child in ordered() do
            if child:IsA("TextButton") then
                table.insert(names, nameOf(child))
                saved[nameOf(child)] = index
            end
        end
        pcall(function() writefile("BasaltAbas.txt", table.concat(names, "\n")) end)
    end

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
        if not isMove(input) then return end
        if sliding then
            slide(input)
        elseif hold then
            if hold.dragging then
                animate(hold.copy, 0.08, Enum.EasingStyle.Quad,
                    { Position = toScreen(input.Position.X + 14, input.Position.Y - 14) })
                moveTab(input.Position.Y)
            elseif (input.Position - hold.start).Magnitude > 10 then
                hold = nil -- era so uma rolagem
            end
        end
    end))
    Library:GiveSignal(UserInputService.InputEnded:Connect(function(input)
        if not isPointer(input) then return end
        if sliding then
            pcall(function() writefile("BasaltVidro.txt", tostring(glass)) end)
        end
        drop()
    end))

    if sidebar then
        for _, child in sidebar:GetChildren() do watchTab(child) end
        Library:GiveSignal(sidebar.ChildAdded:Connect(watchTab))
    end
    Library:SetGlass(glass)
end

local OriginalCreateWindow = Library.CreateWindow

local function InstallBasaltExtras(Window)
    local ScreenGui = Library.ScreenGui
    local MainFrame = Window and Window.MainFrame
    if not ScreenGui or not ScreenGui.Parent or not MainFrame then return end

    for _, child in ipairs(ScreenGui:GetChildren()) do
        if child.Name == "FloatingToggle" or child.Name == "FloatingHint" or child.Name == "MascotWarp"
            or child.Name == "BasaltToastHolder" then
            child:Destroy()
        end
    end

    -- Toast empilhado: UIListLayout controla o posicionamento vertical.
    local ToastHolder = Instance.new("Frame")
    ToastHolder.Name = "BasaltToastHolder"
    ToastHolder.AnchorPoint = Vector2.new(1, 0)
    ToastHolder.Position = UDim2.new(1, -14, 0, 14)
    ToastHolder.Size = UDim2.new(0, 280, 1, -28)
    ToastHolder.BackgroundTransparency = 1
    ToastHolder.BorderSizePixel = 0
    ToastHolder.ZIndex = 900
    ToastHolder.Parent = ScreenGui

    local Layout = Instance.new("UIListLayout")
    Layout.FillDirection = Enum.FillDirection.Vertical
    Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    Layout.VerticalAlignment = Enum.VerticalAlignment.Top
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Padding = UDim.new(0, 8)
    Layout.Parent = ToastHolder

    local toastOrder = 0
    local activeToasts = {}
    function Library:Toast(title, message)
        if not ToastHolder.Parent then return end
        for index = #activeToasts, 1, -1 do
            if not activeToasts[index] or not activeToasts[index].Parent then
                table.remove(activeToasts, index)
            end
        end
        local incomingToastText = (tostring(title or "") .. " " .. tostring(message or "")):lower():gsub("[^%w]", "")
        if incomingToastText:find("linelag", 1, true) then
            for _, existingToast in ipairs(activeToasts) do
                local existingToastText = existingToast and existingToast:GetAttribute("ToastText") or ""
                if existingToastText:find("linelag", 1, true) then
                    return existingToast
                end
            end
        end
        while #activeToasts >= 4 do
            local oldest = table.remove(activeToasts, 1)
            if oldest and oldest.Parent then oldest:Destroy() end
        end
        toastOrder += 1

        local card = Instance.new("Frame")
        card.Name = "Toast"
        card.Size = UDim2.fromOffset(270, 58)
        card.BackgroundColor3 = Library.Scheme.MainColor
        card.BackgroundTransparency = 1
        card.BorderSizePixel = 0
        card.LayoutOrder = toastOrder
        card.ZIndex = 901
        card.Parent = ToastHolder
        card:SetAttribute("ToastText", incomingToastText)
        table.insert(activeToasts, card)

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = Library.Scheme.AccentColor
        stroke.Transparency = 1
        stroke.Thickness = 1
        stroke.Parent = card

        local titleLabel = Instance.new("TextLabel")
        titleLabel.Position = UDim2.fromOffset(12, 7)
        titleLabel.Size = UDim2.new(1, -24, 0, 19)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Text = tostring(title or "Basalt")
        titleLabel.TextColor3 = Library.Scheme.FontColor
        titleLabel.TextSize = 14
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.TextTransparency = 1
        titleLabel.ZIndex = 902
        titleLabel.Parent = card

        local messageLabel = Instance.new("TextLabel")
        messageLabel.Position = UDim2.fromOffset(12, 29)
        messageLabel.Size = UDim2.new(1, -24, 0, 19)
        messageLabel.BackgroundTransparency = 1
        messageLabel.Text = tostring(message or "")
        messageLabel.TextColor3 = Library.Scheme.SecondaryColor
        messageLabel.TextSize = 12
        messageLabel.Font = Enum.Font.Gotham
        messageLabel.TextXAlignment = Enum.TextXAlignment.Left
        messageLabel.TextTruncate = Enum.TextTruncate.AtEnd
        messageLabel.TextTransparency = 1
        messageLabel.ZIndex = 902
        messageLabel.Parent = card
        Library.FX.notify(card, stroke, titleLabel)

        local fadeIn = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(card, fadeIn, {BackgroundTransparency = 0.08}):Play()
        TweenService:Create(stroke, fadeIn, {Transparency = 0.25}):Play()
        TweenService:Create(titleLabel, fadeIn, {TextTransparency = 0}):Play()
        TweenService:Create(messageLabel, fadeIn, {TextTransparency = 0}):Play()

        task.delay(3.5, function()
            if not card.Parent then return end
            local fadeOut = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            TweenService:Create(card, fadeOut, {BackgroundTransparency = 1}):Play()
            TweenService:Create(stroke, fadeOut, {Transparency = 1}):Play()
            TweenService:Create(titleLabel, fadeOut, {TextTransparency = 1}):Play()
            TweenService:Create(messageLabel, fadeOut, {TextTransparency = 1}):Play()
            task.wait(0.22)
            if card.Parent then card:Destroy() end
        end)
    end

    Library.BasaltToastHolder = ToastHolder

    Library._InstallMascot(ScreenGui, MainFrame)
end

Library.CreateWindow = function(self, WindowInfo)
    local Window = OriginalCreateWindow(self, WindowInfo)
    InstallBasaltExtras(Window)
    return Window
end

-- ============================================================
-- GUARDA-ROUPA DO MASCOTE
-- Cole este bloco no seu arquivo, logo ACIMA da ultima linha "return Library"
-- ============================================================
-- ESTILO: borda arco animada, fundo vivo e entrada com "pop"
function Library._Style(object, transparency, live)
    local rgb = Color3.fromRGB
    local function make(class, props, parent)
        local item = Instance.new(class)
        for key, value in props do item[key] = value end
        item.Parent = parent
        return item
    end
    local function colors(a, b, c)
        return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.5, b),
            ColorSequenceKeypoint.new(1, c) })
    end
    local old = object:FindFirstChildOfClass("UIStroke")
    if old then old:Destroy() end
    if not object:FindFirstChildOfClass("UICorner") then
        make("UICorner", { CornerRadius = UDim.new(0, 14) }, object)
    end
    object.BackgroundColor3 = if live then Color3.new(1, 1, 1) else rgb(14, 20, 40)
    object.BackgroundTransparency = transparency

    local stroke = make("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1),
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object)
    local border = make("UIGradient", { Color = colors(rgb(70, 220, 255), rgb(150, 100, 255), rgb(255, 110, 200)) }, stroke)
    Library.FX.add(border, function(t) border.Rotation = (t * 90) % 360 end, true)

    if live then -- so em janelas (em texto, o degrade escureceria as letras)
        local back = make("UIGradient", { Color = colors(rgb(15, 35, 70), rgb(45, 22, 80), rgb(10, 55, 75)) }, object)
        Library.FX.add(back, function(t)
            back.Rotation = (t * 25) % 360
            back.Offset = Vector2.new(math.sin(t * 0.7) * 0.3, 0)
        end, true)
        object.ClipsDescendants = true
        for i = 1, 12 do -- bolhinhas de luz subindo
            local size = 3 + i % 4
            local dot = make("Frame", { Size = UDim2.fromOffset(size, size), BorderSizePixel = 0,
                BackgroundColor3 = rgb(130, 220, 255), BackgroundTransparency = 0.55, ZIndex = object.ZIndex }, object)
            make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
            Library.FX.add(dot, function(t)
                local rise = (i * 0.137 + t * (0.04 + (i % 5) * 0.012)) % 1
                dot.Position = UDim2.fromScale((i * 0.381) % 1 + math.sin(t + i) * 0.02, 1 - rise)
            end, true)
        end
    end

    local scale = make("UIScale", {}, object)
    Library:GiveSignal(object:GetPropertyChangedSignal("Visible"):Connect(function()
        if object.Visible then
            scale.Scale = 0.7
            TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Scale = 1 }):Play()
        end
    end))
end

-- texto aparecendo letra por letra
function Library._Type(label)
    label.MaxVisibleGraphemes = 0
    TweenService:Create(label, TweenInfo.new(math.min(1.6, #label.Text * 0.025), Enum.EasingStyle.Linear),
        { MaxVisibleGraphemes = #label.Text }):Play()
end

-- comandos proprios: Library:AddHoloCommand("frase", "resposta", function() end)
Library.HoloCommands = {}
function Library:AddHoloCommand(trigger, reply, callback)
    table.insert(Library.HoloCommands, { trigger = string.lower(trigger), reply = reply, callback = callback })
end

-- ============================================================
-- HOLOGRAMA: uma pessoa que te segue voando, conversa e obedece (tecla F)
function Library._InstallHologram(ScreenGui, getColor)
    local rng = Random.new()
    local player = Library.LocalPlayer
    local rgb = Color3.fromRGB
    local WHITE = Color3.new(1, 1, 1)
    local V = Vector3.new

    local model, highlight, light = nil, nil, nil
    local parts, limbs = {}, {}
    local position, stayAt, override, zap = nil, nil, nil, nil
    local yaw, clock, waveUntil, danceUntil, sayUntil, spinUntil, hideUntil = 0, 0, 0, 0, 0, 0, 0

    local function make(class, props, parent)
        local object = Instance.new(class)
        for key, value in props do object[key] = value end
        object.Parent = parent
        return object
    end
    local function corner(object, radius)
        make("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, object)
        return object
    end

    -- ---------- balao, aviso e janela de conversa ----------
    local bubble = corner(make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(240, 54), Visible = false,
        BorderSizePixel = 0, TextColor3 = rgb(205, 245, 255), TextSize = 14, TextWrapped = true,
        Text = "", Font = Enum.Font.GothamBold, ZIndex = 865,
    }, ScreenGui), 16)
    Library._Style(bubble, 0.2)
    local prompt = corner(make("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(110, 32), Visible = false,
        BorderSizePixel = 0, TextColor3 = WHITE, TextSize = 14, Text = "💬 [F] Falar",
        Font = Enum.Font.GothamBold, ZIndex = 864,
    }, ScreenGui), 16)
    Library._Style(prompt, 0.2)
    local chat = corner(make("Frame", {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -90),
        Size = UDim2.fromOffset(340, 196), Visible = false, Active = true, BorderSizePixel = 0, ZIndex = 875,
    }, ScreenGui), 18)
    Library._Style(chat, 0.25, true)

    local function chatButton(text, x, y, w)
        local button = corner(make("TextButton", {
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 30), Text = text,
            BackgroundColor3 = rgb(70, 120, 190), BackgroundTransparency = 0.55, BorderSizePixel = 0,
            TextColor3 = WHITE, TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 876,
        }, chat), 15)
        local function fade(value)
            TweenService:Create(button, TweenInfo.new(0.15), { BackgroundTransparency = value }):Play()
        end
        Library:GiveSignal(button.MouseEnter:Connect(function() fade(0.15) end))
        Library:GiveSignal(button.MouseLeave:Connect(function() fade(0.55) end))
        return button
    end

    make("TextLabel", {
        Position = UDim2.fromOffset(16, 8), Size = UDim2.fromOffset(250, 24), BackgroundTransparency = 1,
        Text = "🌙 Lunaris Bot  •  online", TextColor3 = rgb(180, 235, 255), TextSize = 14,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 876,
    }, chat)
    local close = chatButton("X", 298, 6, 30)
    close.Modal = true -- libera o mouse enquanto a conversa esta aberta

    local box = corner(make("TextBox", {
        Position = UDim2.fromOffset(12, 148), Size = UDim2.fromOffset(270, 36), Text = "",
        PlaceholderText = "Manda um comando...", PlaceholderColor3 = rgb(140, 170, 210),
        ClearTextOnFocus = false, BackgroundColor3 = rgb(8, 14, 30), BackgroundTransparency = 0.25,
        BorderSizePixel = 0, TextColor3 = WHITE, TextSize = 14, Font = Enum.Font.Gotham, ZIndex = 876,
    }, chat), 18)
    local glow = make("UIStroke", { Thickness = 1, Color = rgb(90, 160, 220),
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, box)
    local function focus(thickness, color)
        TweenService:Create(glow, TweenInfo.new(0.2), { Thickness = thickness, Color = color }):Play()
    end
    Library:GiveSignal(box.Focused:Connect(function() focus(3, rgb(90, 240, 255)) end))
    local send = chatButton("➤", 290, 149, 38)

    local function say(text, duration)
        local lines = math.ceil((utf8.len(text) or #text) / 28)
        bubble.Size = UDim2.fromOffset(260, math.clamp(20 + lines * 16, 54, 200))
        bubble.Text = text
        Library._Type(bubble)
        sayUntil = clock + (duration or 4)
    end

    function Library.BotCelebrate(text)
        if model then
            say(text, 8)
            danceUntil = clock + 20
        end
    end

    -- ---------- comandos ----------
    local function body()
        local character = player.Character
        if not character then return nil, nil end
        return character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart")
    end
    local function setStay(stay)
        stayAt = if stay then position else nil
    end
    local jokes = {
        "Por que o livro de matemática ficou triste? Tinha muitos problemas.",
        "O que o zero disse pro oito? Belo cinto!",
        "Por que o computador foi ao médico? Pegou um vírus.",
    }
    local COLOR_NAMES = { vermelh = rgb(255, 60, 80), verde = rgb(60, 255, 130), azul = rgb(60, 150, 255),
        rosa = rgb(255, 90, 190), roxo = rgb(170, 90, 255), amarel = rgb(255, 220, 60), branc = WHITE }

    -- { {palavras}, resposta, acao(humanoid, root) }  o espaco antes evita pegar no meio da palavra
    local COMMANDS = {
        { { " nao me mat" }, "Ufa! Não vou fazer isso." },
        { { " me mat", " me reset", " resetar ", " reseta " }, "Pode deixar... resetando seu personagem!", function(humanoid)
            zap = clock + 1.2
            task.delay(1.2, function()
                if humanoid.Parent then
                    humanoid.Health = 0
                    humanoid:ChangeState(Enum.HumanoidStateType.Dead)
                end
            end)
        end },
        { { " pula", " pule" }, "Pulando!", function(humanoid) humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end },
        { { " senta", " sente " }, "Sentando.", function(humanoid) humanoid.Sit = true end },
        { { " levanta", " levante" }, "De pé!", function(humanoid)
            humanoid.Sit = false
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end },
        { { " anda", " ande " }, "Andando pra frente.", function(humanoid, root)
            humanoid:MoveTo(root.Position + root.CFrame.LookVector * 30)
        end },
        { { " para ", " pare " }, "Parei.", function(humanoid, root) humanoid:MoveTo(root.Position) end },
        { { " me gira", " me roda" }, "Uiii!", function(_, root)
            task.spawn(function()
                for _ = 1, 30 do
                    if not root.Parent then return end
                    root.CFrame *= CFrame.Angles(0, math.pi / 15, 0)
                    task.wait(0.02)
                end
            end)
        end },
        { { " gira", " roda" }, "Olha o giro!", function() spinUntil = clock + 2 end },
        { { " danc" }, "Olha esse passo!", function() danceUntil = clock + 5 end },
        { { " acena", " tchauzinho", " oi ", " ola ", " eae ", " salve " }, "Oi! Tudo certo?", function() waveUntil = clock + 3 end },
        { { " fica ", " fique ", " espera" }, "Te espero aqui.", function() setStay(true) end },
        { { " segue", " siga", " vem " }, "Tô indo!", function() setStay(false) end },
        { { " vai ali", " vai la", " vai pra la" }, "Indo pra onde você apontou.", function()
            stayAt = player:GetMouse().Hit.Position + V(0, 4, 0)
        end },
        { { " some ", " sumir", " esconde" }, "Sumindo por 5 segundos...", function() hideUntil = clock + 5 end },
        { { " seu nome", " quem e voce" }, "Eu sou o Lunaris Bot!" },
        { { " piada" }, function() return jokes[rng:NextInteger(1, #jokes)] end },
        { { " hora" }, function() return "Agora são " .. os.date("%H:%M") .. "." end },
        { { " menu", " hub" }, "Pronto!", function() Library:Toggle() end },
        { { " tchau", " ate mais" }, "Até mais!", function() chat.Visible = false end },
        { { " ajuda", " comandos" }, "me mata, pula, senta, levanta, anda, para, me gira, gira, dança, fica, segue, vai ali, some, fica verde, piada, horas, menu" },
    }

    -- ---------- IA (Groq, plano gratuito) ----------
    -- a chave NAO fica no codigo: digite no chat  chave gsk_...
    local HttpService = game:GetService("HttpService")
    local KEY_FILE, MODEL = "BasaltIA.txt", "openai/gpt-oss-20b"
    local apiKey, thinking, history = "", false, {}
    pcall(function() apiKey = string.match(readfile(KEY_FILE), "%S+") or "" end)

    local function askAI(message)
        local send = request or http_request or (syn and syn.request)
        if not send then return say("Seu executor não deixa fazer pedidos HTTP.", 5) end
        if apiKey == "" then
            return say("Falta a chave. Crie uma grátis em console.groq.com/keys e digite: chave SUA_CHAVE", 10)
        end
        if thinking then return say("Calma, ainda estou pensando...", 3) end
        thinking = true
        say("Pensando...", 30)

        local messages = { { role = "system", content = "Voce e o Lunaris Bot, um mascote simpatico dentro de um jogo. "
            .. "Responda no idioma do usuario, em no maximo 200 caracteres, sem emojis e sem markdown." } }
        for _, item in history do table.insert(messages, item) end
        local question = { role = "user", content = message }
        table.insert(messages, question)

        task.spawn(function()
            local ok, response = pcall(send, {
                Url = "https://api.groq.com/openai/v1/chat/completions",
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json", ["Authorization"] = "Bearer " .. apiKey },
                Body = HttpService:JSONEncode({ model = MODEL, messages = messages,
                    reasoning_effort = "low", max_completion_tokens = 600 }),
            })
            thinking = false
            if Library.Unloaded then return end
            if not ok or not response then return say("Não consegui conectar.", 4) end
            local status = response.StatusCode
            if status == 401 then return say("Chave inválida. Digite: chave SUA_CHAVE", 6) end
            if status == 429 then return say("Acabou o limite grátis por agora. Tente mais tarde.", 6) end

            local decoded, reply = pcall(function()
                return HttpService:JSONDecode(response.Body).choices[1].message.content
            end)
            if not decoded or type(reply) ~= "string" or reply == "" then
                return say("Deu erro na IA (código " .. tostring(status) .. ").", 5)
            end
            local cut = utf8.offset(reply, 301)
            if cut then reply = string.sub(reply, 1, cut - 1) .. "..." end

            table.insert(history, question)
            table.insert(history, { role = "assistant", content = reply })
            while #history > 8 do table.remove(history, 1) end
            say(reply, math.clamp(#reply / 12, 5, 20))
        end)
    end

    local function answer(message)
        local newKey = string.match(message, "^%s*[Cc]have%s+(%S+)%s*$")
        if newKey then
            apiKey = newKey
            pcall(writefile, KEY_FILE, newKey)
            return say("Chave salva! Pode perguntar.", 4)
        end

        local text = string.lower(message)
        for from, to in { ["á"] = "a", ["ã"] = "a", ["â"] = "a", ["Ã"] = "a", ["é"] = "e", ["ê"] = "e",
            ["í"] = "i", ["ó"] = "o", ["ô"] = "o", ["ú"] = "u", ["ç"] = "c", ["Ç"] = "c" } do
            text = string.gsub(text, from, to)
        end
        text = " " .. string.gsub(text, "[%p%s]+", " ") .. " "

        for _, custom in Library.HoloCommands do
            if string.find(string.lower(message), custom.trigger, 1, true) then
                say(custom.reply)
                Library:SafeCallback(custom.callback)
                return
            end
        end
        local _, words = string.gsub(message, "%S+", "")
        if words > 4 then return askAI(message) end

        for name, color in COLOR_NAMES do
            if string.find(text, " " .. name, 1, true) then
                override = color
                say("Mudei de cor!")
                return
            end
        end

        local replies, used = {}, {}
        for _, command in COMMANDS do
            for _, word in command[1] do
                local at = string.find(text, word, 1, true)
                if at then
                    local reply, action = command[2], command[3]
                    if type(reply) == "function" then reply = reply() end
                    table.insert(replies, reply)
                    if action then
                        local humanoid, root = body()
                        if humanoid and root then action(humanoid, root) end
                    end
                    -- tira o trecho ja entendido para nao repetir em outro comando
                    text = string.sub(text, 1, at - 1) .. " " .. string.sub(text, at + #word)
                    break
                end
            end
        end
        if #replies == 0 then return askAI(message) end
        say(table.concat(replies, " "), 5)
    end

    local function submit()
        if box.Text ~= "" then
            local message = box.Text
            box.Text = ""
            answer(message)
        end
    end
    Library:GiveSignal(send.Activated:Connect(submit))
    Library:GiveSignal(box.FocusLost:Connect(function(enter)
        focus(1, rgb(90, 160, 220))
        if enter then submit() end
    end))
    for i, item in { { "👋 Oi", "oi" }, { "😂 Piada", "piada" }, { "💃 Dança", "dança" }, { "⬆ Pula", "pula" },
        { "✋ Fica", "fica" }, { "🚀 Segue", "segue" }, { "📋 Menu", "menu" }, { "❔ Ajuda", "ajuda" } } do
        local column, row = (i - 1) % 3, (i - 1) // 3
        local button = chatButton(item[1], 12 + column * 108, 38 + row * 36, 100)
        Library:GiveSignal(button.Activated:Connect(function() answer(item[2]) end))
    end
    Library:GiveSignal(close.Activated:Connect(function() chat.Visible = false end))

    local function talk()
        chat.Visible = not chat.Visible
        if chat.Visible then
            waveUntil = clock + 2
            say("Oi, " .. player.DisplayName .. "! O que eu faço?")
        end
    end
    Library:GiveSignal(prompt.Activated:Connect(talk))
    Library:GiveSignal(UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode ~= (Library.TeclaHolograma or Enum.KeyCode.F) or UserInputService:GetFocusedTextBox() then return end
        if model and (prompt.Visible or chat.Visible) then talk() end
    end))

    -- ---------- corpo do Lunaris Bot ----------
    local SHELL, DARK = rgb(236, 240, 255), rgb(16, 18, 40)
    local tag = corner(make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(124, 24), Visible = false,
        BorderSizePixel = 0, Text = "🌙 Lunaris Bot", TextColor3 = WHITE, TextSize = 13,
        Font = Enum.Font.GothamBold, ZIndex = 863,
    }, ScreenGui), 12)
    Library._Style(tag, 0.25)

    local function part(name, size, color, transparency, neon)
        local object = make("Part", {
            Name = name, Size = size, Anchored = true, CanCollide = false, CanQuery = false,
            CanTouch = false, CastShadow = false, Color = color or SHELL,
            Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
            Transparency = transparency or 0,
        }, model)
        parts[name] = object
        return object
    end
    -- forma oval (bola que pode ser achatada)
    local function oval(name, x, y, z, color, transparency, neon)
        local object = part(name, V(x, y, z), color, transparency, neon)
        make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, object)
        return object
    end

    local function destroy()
        if model then model:Destroy() end
        model, highlight, light, position, stayAt, override, zap = nil, nil, nil, nil, nil, nil, nil
        parts = {}
        bubble.Visible, prompt.Visible, chat.Visible, tag.Visible = false, false, false, false
    end

    local function build()
        model = make("Model", { Name = "LunarisBot" }, workspace.CurrentCamera)
        oval("head", 2, 1.75, 1.7)
        oval("visor", 1.6, 1.05, 0.5, DARK)
        for _, side in { "L", "R" } do
            oval("eye" .. side, 0.27, 0.42, 0.1, nil, 0, true)
            oval("blush" .. side, 0.22, 0.11, 0.06, rgb(255, 120, 180), 0.2, true)
            oval("ear" .. side, 0.3, 0.7, 0.7, nil, 0, true)
            oval("hand" .. side, 0.46, 0.55, 0.46)
        end
        oval("mouth", 0.26, 0.08, 0.06, nil, 0, true)
        part("stick", V(0.07, 0.45, 0.07))
        oval("antenna", 0.32, 0.32, 0.32, nil, 0, true)
        oval("body", 1.25, 1.15, 1.05)
        oval("moon", 0.5, 0.5, 0.12, nil, 0, true)
        oval("moonCut", 0.42, 0.42, 0.13)
        oval("jet", 0.75, 0.18, 0.75, nil, 0.1, true)
        oval("jetGlow", 1.3, 0.05, 1.3, nil, 0.7, true)
        for i = 1, 10 do oval("star" .. i, 0.13, 0.13, 0.13, nil, 0, true) end
        part("beam", V(0.25, 0.25, 1), nil, 1, true)
        highlight = make("Highlight", { Adornee = model, FillTransparency = 0.93,
            DepthMode = Enum.HighlightDepthMode.Occluded }, model)
        light = make("PointLight", { Range = 11, Brightness = 1.2 }, parts.body)
        make("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 10,
            Lifetime = NumberRange.new(0.6, 1.3), Speed = NumberRange.new(0.3, 1),
            Size = NumberSequence.new(0.22, 0), LightEmission = 1 }, parts.jet)
        say("Oi! Eu sou o Lunaris Bot. Chega perto e aperta F.", 5)
    end

    -- ---------- voo e animacao ----------
    Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
        if not model or Library.Unloaded then return end
        if not model.Parent then
            destroy()
            build()
        end
        local _, root = body()
        if not root then return end
        clock += dt

        local goal = stayAt or (root.CFrame * CFrame.new(3.2, 1.9, 2.8)).Position
        if not position or (not stayAt and (goal - position).Magnitude > 120) then position = goal end
        local move = (goal - position) * (1 - math.exp(-dt * 3.5))
        position += move
        local speed = move.Magnitude / math.max(dt, 1 / 240)

        local look = if speed > 4 then move else root.Position - position
        if V(look.X, 0, look.Z).Magnitude > 0.01 then
            local target = math.atan2(-look.X, -look.Z)
            yaw += math.atan2(math.sin(target - yaw), math.cos(target - yaw)) * math.min(1, dt * 8)
        end

        local dancing, talking, waving = clock < danceUntil, clock < sayUntil, clock < waveUntil
        local bob = math.sin(clock * 2.4) * 0.25
        local base = CFrame.new(position + V(0, bob, 0))
            * CFrame.Angles(0, yaw + (if clock < spinUntil then clock * 12 elseif dancing then clock * 5 else 0), 0)
            * CFrame.Angles(-math.clamp(speed / 40, 0, 1) * 0.5, 0,
                if dancing then math.sin(clock * 9) * 0.3 else math.sin(clock * 1.3) * 0.05)

        local head = base * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, 0, math.sin(clock * 1.1) * 0.08)
        parts.head.CFrame = head
        parts.visor.CFrame = head * CFrame.new(0, -0.02, -0.66)

        -- carinha: pisca, sorri quando acena ou danca
        local blink = if clock % 3.4 < 0.13 then 0.12 else 1
        local happy = waving or dancing
        for index, side in { "L", "R" } do
            local x = if index == 1 then -0.34 else 0.34
            parts["eye" .. side].Size = V(if happy then 0.34 else 0.27, if happy then 0.13 else 0.42 * blink, 0.1)
            parts["eye" .. side].CFrame = head * CFrame.new(x, 0.08, -0.92)
                * CFrame.Angles(0, 0, if happy then (if index == 1 then 0.2 else -0.2) else 0)
            parts["blush" .. side].CFrame = head * CFrame.new(x * 1.65, -0.22, -0.86)
            parts["ear" .. side].CFrame = head * CFrame.new(x * 2.9, 0, 0)
        end
        parts.mouth.CFrame = head * CFrame.new(0, -0.26, -0.91)
        parts.mouth.Size = V(0.24, if talking then 0.07 + math.abs(math.sin(clock * 14)) * 0.15 else 0.06, 0.06)
        parts.stick.CFrame = head * CFrame.new(0, 1.05, 0)
        parts.antenna.CFrame = head * CFrame.new(0, 1.35, 0)
        local pulse = 0.3 + math.abs(math.sin(clock * 3)) * 0.1
        parts.antenna.Size = V(pulse, pulse, pulse)

        parts.body.CFrame = base * CFrame.new(0, -1.15, 0)
        parts.moon.CFrame = base * CFrame.new(-0.03, -1.1, -0.5)
        parts.moonCut.CFrame = base * CFrame.new(0.11, -1.03, -0.52)
        parts.jet.CFrame = base * CFrame.new(0, -1.85, 0)
        parts.jetGlow.CFrame = base * CFrame.new(0, -2.1 - math.sin(clock * 6) * 0.08, 0)

        for index, side in { "L", "R" } do
            local x = if index == 1 then -1.05 else 1.05
            local y, z = -1.05 + math.sin(clock * 2.4 + index * 2) * 0.14, -0.15
            if dancing then y = -0.6 + math.sin(clock * 9 + index * math.pi) * 0.6 end
            if side == "R" and waving then x, y = 1.35 + math.sin(clock * 11) * 0.25, 0.25 end
            if side == "R" and zap and clock < zap then x, y, z = 0.8, -0.6, -1.2 end
            parts["hand" .. side].CFrame = base * CFrame.new(x, y, z)
        end

        -- anel de estrelinhas em volta
        for i = 1, 10 do
            local angle = clock * 0.9 + i * math.pi / 5
            parts["star" .. i].CFrame = base
                * CFrame.new(math.cos(angle) * 1.65, -0.5 + math.sin(angle) * 0.35, math.sin(angle) * 1.65)
            local size = 0.08 + math.abs(math.sin(clock * 3 + i)) * 0.09
            parts["star" .. i].Size = V(size, size, size)
        end

        local color = override or getColor():Lerp(rgb(110, 220, 255), 0.65)
        local hidden = clock < hideUntil
        for name, object in parts do
            if not (name == "head" or name == "body" or name == "moonCut" or name == "stick"
                or name == "visor" or string.find(name, "hand") or string.find(name, "blush")) then
                object.Color = color
            end
            object.LocalTransparencyModifier = if hidden then 1 else 0
        end
        highlight.Enabled, light.Color = not hidden, color
        highlight.FillColor, highlight.OutlineColor = color, color:Lerp(WHITE, 0.35)

        -- raio do "me mata"
        if zap and clock < zap + 0.4 and clock > zap - 0.4 then
            local hand = parts.handR.Position
            parts.beam.Transparency = 0.1
            parts.beam.Size = V(0.2 + rng:NextNumber() * 0.25, 0.25, (root.Position - hand).Magnitude)
            parts.beam.CFrame = CFrame.lookAt((hand + root.Position) / 2, root.Position)
        else
            parts.beam.Transparency = 1
        end

        local camera = workspace.CurrentCamera
        local point, visible = camera:WorldToScreenPoint(position + V(0, bob + 2.3, 0))
        local shown = visible and not hidden
        tag.Visible = shown
        tag.Position = UDim2.fromOffset(point.X, point.Y)
        bubble.Visible = shown and talking
        bubble.Position = UDim2.fromOffset(point.X, point.Y - 18)
        local under = camera:WorldToScreenPoint(position + V(0, bob - 2.5, 0))
        prompt.Visible = shown and not chat.Visible and (root.Position - position).Magnitude < 14
        prompt.Position = UDim2.fromOffset(under.X, under.Y + 14)
    end))

    Library:OnUnload(destroy)

    return function(enabled)
        if enabled and not model then
            build()
        elseif not enabled then
            destroy()
        end
    end
end

-- ============================================================
-- TEMA LUNARIS: estrelas, estrela cadente, linha neon e abas com brilho
function Library._Beautify(MainFrame)
    local rgb = Color3.fromRGB
    local function make(class, props, parent)
        local object = Instance.new(class)
        for key, value in props do object[key] = value end
        object.Parent = parent
        return object
    end
    local function round(object)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, object)
    end
    local function sequence(a, b, c)
        return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.5, b),
            ColorSequenceKeypoint.new(1, c) })
    end

    local sky = make("Frame", { Name = "LunarisSky", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        ClipsDescendants = true, Active = false, ZIndex = 49 }, MainFrame)
    for i = 1, 34 do
        local size = if i % 7 == 0 then 3 else 2
        local star = make("Frame", {
            Position = UDim2.fromScale((i * 0.618) % 1, (i * 0.377) % 1), Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = if i % 3 == 0 then rgb(150, 220, 255) else rgb(225, 220, 255),
            BorderSizePixel = 0, ZIndex = 49,
        }, sky)
        round(star)
        Library.FX.add(star, function(t)
            star.BackgroundTransparency = 0.45 + math.abs(math.sin(t * (0.6 + i % 4 * 0.35) + i)) * 0.55
        end)
    end

    local comet = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(70, 2),
        Rotation = 24, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 49 }, sky)
    make("UIGradient", { Transparency = NumberSequence.new(1, 0.15) }, comet)
    Library.FX.add(comet, function(t)
        local p = (t % 6) / 1.1
        comet.Visible = p <= 1
        local start = (math.floor(t / 6) * 0.29) % 0.6
        comet.Position = UDim2.fromScale(start + p * 0.5, 0.05 + p * 0.4)
    end)

    local line = make("Frame", { Name = "NeonLine", Position = UDim2.fromOffset(0, 47), Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 51 }, MainFrame)
    local neon = make("UIGradient", { Color = sequence(rgb(124, 108, 255), rgb(90, 230, 255), rgb(255, 120, 210)) }, line)
    Library.FX.add(neon, function(t) neon.Offset = Vector2.new(math.sin(t * 1.2) * 0.6, 0) end)

    local sidebar = Library.BasaltSidebar
    local function shine(button)
        if not button:IsA("TextButton") then return end
        local gradient = make("UIGradient", {
            Color = sequence(rgb(190, 180, 255), rgb(255, 255, 255), rgb(170, 235, 255)), Rotation = 15,
        }, button)
        Library.FX.add(gradient, function(t) gradient.Offset = Vector2.new(math.sin(t * 1.6) * 0.7, 0) end)
    end
    if sidebar then
        for _, child in sidebar:GetChildren() do shine(child) end
        Library:GiveSignal(sidebar.ChildAdded:Connect(shine))
    end
end

-- ============================================================
-- FOGOS DE ANO-NOVO: ceu 3D, contagem regressiva e show a meia-noite
function Library._InstallFireworks(ScreenGui)
    local rng = Random.new()
    local rgb = Color3.fromRGB
    local COLORS = { rgb(255, 80, 90), rgb(255, 205, 70), rgb(90, 220, 255), rgb(130, 255, 140),
        rgb(200, 120, 255), rgb(255, 120, 200), rgb(255, 255, 255) }

    local function make(class, props, parent)
        local object = Instance.new(class)
        for key, value in props do object[key] = value end
        object.Parent = parent
        return object
    end
    local function pick() return COLORS[rng:NextInteger(1, #COLORS)] end

    local showEnds, nextRocket, clock = 0, 0, 0
    local live = {} -- tudo que esta no ceu

    local function spot(position)
        local part = make("Part", { Size = Vector3.new(0.8, 0.8, 0.8), Position = position, Anchored = true,
            CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
            Material = Enum.Material.Neon, Shape = Enum.PartType.Ball }, workspace.CurrentCamera)
        live[part] = true
        return part
    end
    local function remove(part, after)
        task.delay(after, function()
            live[part] = nil
            part:Destroy()
        end)
    end
    local function emitter(part, color, props)
        local base = { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(color),
            LightEmission = 1, LightInfluence = 0, Rate = 0 }
        for key, value in props do base[key] = value end
        return make("ParticleEmitter", base, part)
    end

    local function explode(position)
        local color, second = pick(), pick()
        local part = spot(position)
        part.Transparency = 1
        local big = rng:NextNumber(0.8, 1.4)
        for index, tone in { color, second } do
            local burst = emitter(part, tone, {
                Lifetime = NumberRange.new(1.3, 2.4), Drag = 2.5, SpreadAngle = Vector2.new(180, 180),
                Speed = NumberRange.new(55 * big / index, 70 * big / index),
                Acceleration = Vector3.new(0, -14, 0),
                Size = NumberSequence.new(3.2 * big, 0),
            })
            burst:Emit(if index == 1 then 160 else 70)
        end
        local flash = make("PointLight", { Color = color, Range = 60, Brightness = 6 }, part)
        TweenService:Create(flash, TweenInfo.new(1.2), { Brightness = 0 }):Play()
        remove(part, 3)
    end

    local function rocket()
        local camera = workspace.CurrentCamera
        local look = camera.CFrame.LookVector
        local forward = math.atan2(look.X, look.Z) + rng:NextNumber(-0.9, 0.9) -- na frente da camera
        local distance = rng:NextNumber(110, 200)
        local start = camera.CFrame.Position + Vector3.new(math.sin(forward) * distance, -10, math.cos(forward) * distance)
        local finish = start + Vector3.new(rng:NextNumber(-20, 20), rng:NextNumber(70, 120), rng:NextNumber(-20, 20))
        local part = spot(start)
        part.Color = pick()
        local tail = emitter(part, rgb(255, 200, 110), { Rate = 90, Lifetime = NumberRange.new(0.3, 0.6),
            Speed = NumberRange.new(0, 2), Size = NumberSequence.new(1.4, 0) })
        local time = rng:NextNumber(0.9, 1.4)
        TweenService:Create(part, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Position = finish }):Play()
        task.delay(time, function()
            if not live[part] or Library.Unloaded then return end
            part.Transparency, tail.Enabled = 1, false
            explode(finish)
            remove(part, 0.8)
        end)
    end

    -- ---------- textos na tela ----------
    local counter = make("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(240, 36),
        BorderSizePixel = 0, TextColor3 = Color3.new(1, 1, 1), TextSize = 16, Font = Enum.Font.GothamBold,
        Visible = false, ZIndex = 855,
    }, ScreenGui)
    Library._Style(counter, 0.25)

    local banner = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromScale(0.9, 0.18),
        BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), TextScaled = true,
        Font = Enum.Font.FredokaOne, TextStrokeTransparency = 0.3, Visible = false, ZIndex = 856,
    }, ScreenGui)
    local paint = make("UIGradient", { Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, rgb(255, 215, 80)), ColorSequenceKeypoint.new(0.5, rgb(255, 110, 200)),
        ColorSequenceKeypoint.new(1, rgb(100, 230, 255)) }) }, banner)
    local bannerScale = make("UIScale", {}, banner)
    local bannerEnds = 0
    local function announce(text, duration)
        banner.Text, banner.Visible, bannerEnds = text, true, clock + duration
        bannerScale.Scale = 0.2
        TweenService:Create(bannerScale, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Scale = 1 }):Play()
    end

    -- ---------- funcoes publicas ----------
    function Library:Fireworks(seconds)
        if Library.LowMode then return end
        showEnds = math.max(showEnds, clock + (seconds or 30))
    end
    function Library:StopFireworks()
        showEnds, banner.Visible = 0, false
    end
    -- a ordem importa: "parar fogos" precisa vir antes de "fogos"
    Library:AddHoloCommand("parar fogos", "Parei o show.", function() Library:StopFireworks() end)
    Library:AddHoloCommand("fogos", "Soltando os fogos! 🎆", function() Library:Fireworks(30) end)

    -- ---------- meia-noite (hora do seu aparelho) ----------
    local now = os.date("*t")
    local year = if now.month == 12 then now.year + 1 else now.year
    local midnight = DateTime.fromLocalTime(year, 1, 1, 0, 0, 0).UnixTimestamp
    local celebrated, hideCounter = false, false
    local function celebrate()
        celebrated, counter.Visible = true, false
        announce("FELIZ " .. year .. "! 🎆", 15)
        Library:Fireworks(120)
        if Library.BotCelebrate then Library.BotCelebrate("FELIZ ANO NOVO!! 🎆🥳") end
    end
    Library:GiveSignal(counter.Activated:Connect(function() hideCounter = true end))

    Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
        if Library.Unloaded then return end
        clock += dt
        local left = midnight - os.time()
        if not celebrated and left <= 0 then
            if left > -86400 then celebrate() else celebrated = true end
        end
        counter.Visible = not celebrated and not hideCounter and left <= 86400
        if counter.Visible and (left <= 10 or left ~= Library.LastSecond) then
            Library.LastSecond = left
            counter.Text = string.format("🎆 %d em %02d:%02d:%02d", year, left // 3600, left // 60 % 60, left % 60)
            if left <= 10 then -- contagem gigante
                counter.Visible = false
                local text = tostring(left)
                if banner.Text ~= text then announce(text, 1.2) end
            end
        end
        if banner.Visible then
            paint.Offset = Vector2.new(math.sin(clock * 2) * 0.5, 0)
            if clock > bannerEnds then banner.Visible = false end
        end
        nextRocket -= dt
        if clock < showEnds and nextRocket <= 0 then
            nextRocket = rng:NextNumber(0.25, 0.8)
            rocket()
        end
    end))

    Library:OnUnload(function()
        showEnds = 0
        for part in live do part:Destroy() end
        table.clear(live)
    end)
end

function Library._InstallWardrobe()
    local ScreenGui, Button, Body = Library.ScreenGui, Library.FloatingButton, Library.FloatingIcon
    if not ScreenGui or not Button or not Body then return end
    local HttpService = game:GetService("HttpService")
    local WHITE, BLACK = Color3.fromRGB(240, 244, 255), Color3.fromRGB(20, 20, 28)
    local RED, GOLD = Color3.fromRGB(215, 40, 55), Color3.fromRGB(255, 205, 60)
    local PINK = Color3.fromRGB(255, 95, 150)
    local rgb = Color3.fromRGB

    -- ---------- estilo salvo ----------
    local DEFAULT = { cor = "Azul", roupa = "Nenhuma", oculos = "Nenhum", chapeu = "Auto",
        extra = "Nenhum", tamanho = "Normal", lua = "Sim", mascote = "Sim" }
    local style = table.clone(DEFAULT)
    pcall(function()
        for key, value in HttpService:JSONDecode(readfile("BasaltRoupa.json")) do
            style[key] = value
        end
    end)
    if style.falas then Library.Falas = style.falas == "Sim" end
    local function save()
        pcall(function() writefile("BasaltRoupa.json", HttpService:JSONEncode(style)) end)
    end

    -- ---------- ferramentas de desenho ----------
    local function make(class, props, parent)
        local object = Instance.new(class)
        for key, value in props do
            object[key] = value
        end
        object.Parent = parent
        return object
    end
    local function round(object, radius)
        make("UICorner", { CornerRadius = radius or UDim.new(1, 0) }, object)
        return object
    end
    local function layer(parent, z)
        return make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z }, parent)
    end
    local function box(parent, x, y, w, h, color, z, radius, angle)
        local frame = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0,
            ZIndex = z, Rotation = angle or 0,
        }, parent)
        if radius then round(frame, UDim.new(radius, 0)) end
        return frame
    end
    local function text(parent, value, x, y, size, color, z)
        return make("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Text = value,
            TextSize = size, TextColor3 = color, Font = Enum.Font.GothamBold, ZIndex = z,
        }, parent)
    end
    -- faixa que acompanha a curva do corpo (usada nas roupas)
    local function band(parent, top, bottom, color, z)
        for y = top, bottom - 1 do
            local half = math.floor(math.sqrt(math.max(0, 784 - (y + 0.5 - 28) ^ 2)) + 0.5)
            make("Frame", {
                Position = UDim2.fromOffset(28 - half, y), Size = UDim2.fromOffset(half * 2, 2),
                BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z or 802,
            }, parent)
        end
    end

    -- ---------- roupas (abaixo do rosto, y >= 45) ----------
    local CLOTHES = {
        { "Nenhuma" },
        { "Camiseta", function(p)
            band(p, 45, 56, rgb(40, 180, 130))
            box(p, 28, 45, 14, 4, rgb(25, 120, 90), 803, 1)
        end },
        { "Terno", function(p)
            band(p, 45, 56, BLACK)
            box(p, 28, 45, 10, 10, WHITE, 803, 0, 45)
            box(p, 28, 50, 4, 10, RED, 804, 0.3)
        end },
        { "Moletom", function(p)
            band(p, 45, 56, rgb(110, 115, 130))
            box(p, 24, 49, 2, 8, WHITE, 803, 1)
            box(p, 32, 49, 2, 8, WHITE, 803, 1)
        end },
        { "Brasil", function(p)
            band(p, 45, 56, rgb(250, 215, 30))
            box(p, 28, 45, 14, 4, rgb(20, 140, 60), 803, 1)
            text(p, "10", 28, 51, 9, rgb(20, 90, 50), 804)
        end },
        { "Pijama", function(p)
            band(p, 45, 56, rgb(150, 190, 255))
            for x = 16, 40, 8 do box(p, x, 49, 3, 8, WHITE, 803) end
        end },
        { "Noel", function(p)
            band(p, 45, 56, RED)
            box(p, 28, 45, 30, 4, WHITE, 803, 1)
            box(p, 28, 51, 36, 4, BLACK, 803)
            box(p, 28, 51, 7, 6, GOLD, 804, 0.2)
        end },
        { "Ninja", function(p)
            band(p, 32, 56, BLACK)
            band(p, 8, 16, BLACK)
            box(p, 28, 12, 10, 5, rgb(170, 175, 190), 804, 0.2)
        end },
        { "Heroi", function(p, cape)
            band(p, 45, 56, rgb(40, 70, 190))
            text(p, "★", 28, 50, 13, GOLD, 804)
            box(cape, 16, 46, 24, 34, RED, 800, 0.2, 18)
            box(cape, 40, 46, 24, 34, RED, 800, 0.2, -18)
        end },
    }

    -- ---------- oculos (olhos em x=19 e x=37, y=24) ----------
    local function frames(p, radius, color)
        for _, x in { 19, 37 } do
            local lens = box(p, x, 24, 15, 15, color, 808, radius)
            lens.BackgroundTransparency = 1
            make("UIStroke", { Thickness = 2, Color = color }, lens)
        end
        box(p, 28, 23, 4, 2, color, 808)
    end
    local GLASSES = {
        { "Nenhum" },
        { "Redondo", function(p) frames(p, 1, GOLD) end },
        { "Nerd", function(p) frames(p, 0.2, BLACK) end },
        { "Escuro", function(p)
            for _, x in { 19, 37 } do
                box(p, x, 24, 17, 13, BLACK, 808, 0.35)
                box(p, x - 3, 21, 6, 2, WHITE, 809, 1, -25)
            end
            box(p, 28, 21, 6, 3, BLACK, 808)
        end },
        { "Coracao", function(p)
            text(p, "♥", 19, 24, 27, PINK, 808).TextTransparency = 0.3
            text(p, "♥", 37, 24, 27, PINK, 808).TextTransparency = 0.3
            box(p, 28, 22, 5, 2, PINK, 809)
        end },
        { "3D", function(p)
            box(p, 19, 24, 16, 12, RED, 808, 0.2).BackgroundTransparency = 0.4
            box(p, 37, 24, 16, 12, rgb(40, 150, 255), 808, 0.2).BackgroundTransparency = 0.4
            box(p, 28, 22, 4, 2, WHITE, 809)
        end },
    }

    -- ---------- chapeus ("Auto" mantem o seu sistema de nivel/noite) ----------
    local autoHat = layer(Body, 810)
    local gorro
    for _, child in Body:GetChildren() do
        if child ~= autoHat and child:IsA("GuiObject") and child.ZIndex == 810 then
            if child:IsA("Frame") then gorro = child end
            child.Parent = autoHat
        end
    end
    local HATS = {
        { "Auto" }, { "Nenhum" },
        { "Gorro", function(p)
            if gorro then
                local copy = gorro:Clone()
                copy.Visible = true
                copy.Parent = p
            end
        end },
        { "Bone", function(p)
            box(p, 28, 5, 34, 18, RED, 811, 0.6)
            box(p, 45, 11, 24, 6, rgb(160, 25, 40), 812, 1)
            box(p, 28, -4, 6, 4, WHITE, 812, 1)
        end },
        { "Cartola", function(p)
            box(p, 28, -10, 28, 28, BLACK, 811, 0.1)
            box(p, 28, 0, 28, 5, RED, 812)
            box(p, 28, 5, 44, 6, BLACK, 813, 1)
        end },
        { "Coroa", function(p)
            for _, x in { 17, 28, 39 } do box(p, x, -2, 10, 10, GOLD, 811, 0, 45) end
            box(p, 28, 4, 34, 10, GOLD, 812, 0.2)
            box(p, 28, 4, 6, 6, RED, 813, 1)
        end },
        { "Palha", function(p)
            box(p, 28, -1, 30, 18, rgb(225, 185, 100), 811, 0.5)
            box(p, 28, 3, 31, 4, rgb(140, 70, 40), 812)
            box(p, 28, 7, 60, 7, rgb(235, 200, 115), 813, 1)
        end },
        { "Laco", function(p)
            box(p, 34, 3, 15, 11, PINK, 811, 0.4, 25)
            box(p, 50, 8, 15, 11, PINK, 811, 0.4, 25)
            box(p, 42, 5, 8, 8, rgb(220, 50, 110), 812, 1)
        end },
        { "Fone", function(p)
            box(p, 28, 0, 40, 5, BLACK, 811, 1)
            box(p, 8, 7, 5, 16, BLACK, 811, 1, 35)
            box(p, 48, 7, 5, 16, BLACK, 811, 1, -35)
            box(p, 2, 24, 10, 20, rgb(60, 200, 255), 812, 0.5)
            box(p, 54, 24, 10, 20, rgb(60, 200, 255), 812, 0.5)
        end },
    }

    -- ---------- acessorios ----------
    local EXTRAS = {
        { "Nenhum" },
        { "Bigode", function(p)
            box(p, 23, 34, 12, 5, rgb(60, 35, 20), 805, 1, -15)
            box(p, 33, 34, 12, 5, rgb(60, 35, 20), 805, 1, 15)
        end },
        { "Gravata", function(p)
            box(p, 22, 48, 11, 8, RED, 806, 0.25, 12)
            box(p, 34, 48, 11, 8, RED, 806, 0.25, -12)
            box(p, 28, 48, 6, 6, rgb(150, 20, 35), 807, 1)
        end },
        { "Cachecol", function(p)
            band(p, 44, 49, rgb(230, 90, 40), 805)
            box(p, 40, 53, 9, 16, rgb(230, 90, 40), 806, 0.3, -10)
        end },
        { "Flor", function(p)
            for i = 0, 4 do
                local a = i * math.pi * 2 / 5
                box(p, 47 + math.cos(a) * 5, 11 + math.sin(a) * 5, 8, 8, PINK, 815, 1)
            end
            box(p, 47, 11, 6, 6, GOLD, 816, 1)
        end },
    }

    -- ---------- cores (tons medios para o rosto branco aparecer) ----------
    local COLORS = {
        { "Azul", rgb(32, 55, 128) }, { "Roxo", rgb(105, 55, 180) }, { "Rosa", rgb(215, 70, 145) },
        { "Vermelho", rgb(185, 40, 50) }, { "Laranja", rgb(220, 110, 30) }, { "Verde", rgb(30, 135, 80) },
        { "Ciano", rgb(20, 135, 170) }, { "Preto", rgb(40, 40, 52) }, { "Arco-iris" },
    }
    local SIZES = { { "Mini", 0.75 }, { "Normal", 1 }, { "Grande", 1.3 }, { "Gigante", 1.65 } }
    local YESNO = { { "Sim" }, { "Nao" } }

    -- ---------- aplicar ----------
    local moon
    for _, child in Button:GetChildren() do
        if child:IsA("Frame") and child.Size.X.Offset == 9 then moon = child end
    end
    local scale = make("UIScale", {}, Button)
    local worn, cape = {}, nil

    local function find(list, name)
        for _, item in list do
            if item[1] == name then return item end
        end
        return list[1]
    end

    local function apply()
        for _, item in worn do item:Destroy() end
        worn = {}
        cape = layer(Button, 800)
        cape.AnchorPoint = Vector2.new(0.5, 0.5)
        table.insert(worn, cape)
        for _, slot in { { CLOTHES, style.roupa }, { GLASSES, style.oculos },
            { HATS, style.chapeu }, { EXTRAS, style.extra } } do
            local item = find(slot[1], slot[2])
            if item[2] then
                -- o ZIndex do grupo define quem fica por cima
                local z = if slot[1] == CLOTHES then 802 elseif slot[1] == GLASSES then 808
                    elseif slot[1] == EXTRAS then 809 else 815
                local holder = layer(Body, z)
                table.insert(worn, holder)
                item[2](holder, cape)
            end
        end
        autoHat.Visible = style.chapeu == "Auto"
        scale.Scale = find(SIZES, style.tamanho)[2]
        if moon then moon.Visible = style.lua == "Sim" end
    end

    -- ---------- janela de configuracoes ----------
    local panel = make("Frame", {
        Name = "MascotSettings", Size = UDim2.fromOffset(250, 340), Visible = false, Active = true,
        BackgroundColor3 = rgb(22, 24, 36), BorderSizePixel = 0, ZIndex = 880,
    }, ScreenGui)
    round(panel, UDim.new(0, 12))
    make("UIStroke", { Thickness = 2, Color = rgb(122, 163, 255) }, panel)

    local header = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "  ⚙️ Lunaris Bot",
        TextColor3 = WHITE, TextSize = 15, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 881,
    }, panel)
    Library._Style(panel, 0.35, true)
    Library:MakeDraggable(panel, header, true)

    local function button(parent, label, z)
        local object = make("TextButton", {
            Text = label, TextColor3 = WHITE, TextSize = 12, Font = Enum.Font.GothamBold,
            BackgroundColor3 = rgb(40, 44, 64), BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = z or 883,
        }, parent)
        round(object, UDim.new(0, 7))
        return object
    end

    local close = button(panel, "X", 884)
    close.Position, close.Size = UDim2.new(1, -32, 0, 6), UDim2.fromOffset(24, 24)

    local scroll = make("ScrollingFrame", {
        Position = UDim2.fromOffset(8, 38), Size = UDim2.new(1, -12, 1, -46), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 881,
    }, panel)
    make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)

    local options, order = {}, 0
    local function refresh()
        for _, option in options do
            local current = style[option.key]
            if option.key == "falas" then current = Library.Falas and "Sim" or "Nao" end
            option.button.BackgroundColor3 = current == option.name and rgb(75, 110, 220) or rgb(40, 44, 64)
        end
    end
    local function choose(key, name)
        style[key] = name
        if key == "falas" then Library.Falas = name == "Sim" end
        apply()
        refresh()
        save()
    end
    local function section(title, key, list)
        order += 1
        make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = title, LayoutOrder = order,
            TextColor3 = rgb(160, 175, 215), TextSize = 13, Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 882,
        }, scroll)
        order += 1
        local grid = make("Frame", {
            Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 882,
        }, scroll)
        make("UIGridLayout", {
            CellSize = UDim2.fromOffset(72, 26), CellPadding = UDim2.fromOffset(5, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, grid)
        for index, item in list do
            local name = item[1]
            local object = button(grid, name)
            object.LayoutOrder = index
            if key == "cor" and item[2] then
                make("UIStroke", { Thickness = 2, Color = item[2]:Lerp(Color3.new(1, 1, 1), 0.25),
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object)
            end
            table.insert(options, { button = object, key = key, name = name })
            Library:GiveSignal(object.Activated:Connect(function() choose(key, name) end))
        end
    end

    section("Cor", "cor", COLORS)
    section("Roupa", "roupa", CLOTHES)
    section("Oculos", "oculos", GLASSES)
    section("Chapeu", "chapeu", HATS)
    section("Acessorio", "extra", EXTRAS)
    section("Tamanho", "tamanho", SIZES)
    section("Luazinha", "lua", YESNO)
    section("Falas", "falas", YESNO)

    order += 1
    local random = button(scroll, "🎲 Visual aleatorio")
    random.Size, random.LayoutOrder = UDim2.new(1, -6, 0, 30), order
    order += 1
    local reset = button(scroll, "↺ Voltar ao original")
    reset.Size, reset.LayoutOrder = UDim2.new(1, -6, 0, 30), order

    -- ---------- tirar / trazer o mascote ----------
    order += 1
    local remove = button(scroll, "🚫 Tirar mascote")
    remove.Size, remove.LayoutOrder = UDim2.new(1, -6, 0, 30), order
    remove.BackgroundColor3 = rgb(140, 40, 55)

    local restore = button(ScreenGui, "🌙", 870)
    restore.Position, restore.Size = UDim2.new(1, -52, 1, -52), UDim2.fromOffset(40, 40)
    restore.TextSize = 22
    Library:MakeDraggable(restore, restore, true)

    local hologram = Library._InstallHologram(ScreenGui, function()
        if style.cor == "Arco-iris" then return Color3.fromHSV((os.clock() * 0.12) % 1, 0.75, 0.9) end
        return find(COLORS, style.cor)[2]
    end)
    order += 1
    local holoButton = button(scroll, "🤖 Lunaris Bot")
    holoButton.Size, holoButton.LayoutOrder = UDim2.new(1, -6, 0, 30), order
    holoButton.BackgroundColor3 = rgb(25, 110, 150)

    local function setMascot(shown)
        if shown then
            style.holo = "Nao"
            hologram(false)
        end
        style.mascote = if shown then "Sim" else "Nao"
        Library.MascoteEscondido = not shown
        Button.Visible = shown
        restore.Visible = not shown
        if not shown then panel.Visible = false end
    end
    setMascot(style.mascote ~= "Nao")

    -- toque: abre/fecha o hub. Segurar 0,6s: o mascote volta
    local holding, startedAt, used = nil, nil, false
    Library:GiveSignal(restore.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        holding, startedAt, used = input, restore.AbsolutePosition, false
        task.delay(0.6, function()
            if holding == input and (restore.AbsolutePosition - startedAt).Magnitude < 10 then
                used = true
                setMascot(true)
                save()
            end
        end)
    end))
    Library:GiveSignal(restore.InputEnded:Connect(function(input)
        if input == holding or input.UserInputType == Enum.UserInputType.MouseButton1 then holding = nil end
    end))
    Library:GiveSignal(restore.Activated:Connect(function()
        holding = nil
        if used or (startedAt and (restore.AbsolutePosition - startedAt).Magnitude > 10) then return end
        Library:Toggle()
    end))
    Library:GiveSignal(remove.Activated:Connect(function()
        style.holo = "Nao"
        hologram(false)
        setMascot(false)
        save()
    end))
    Library:GiveSignal(holoButton.Activated:Connect(function()
        style.holo = "Sim"
        setMascot(false)
        hologram(true)
        save()
    end))
    if style.holo == "Sim" then
        setMascot(false)
        hologram(true)
    end

    order += 1
    local show = button(scroll, "🎆 Soltar fogos")
    show.Size, show.LayoutOrder = UDim2.new(1, -6, 0, 30), order
    Library:GiveSignal(show.Activated:Connect(function()
        panel.Visible = false
        if Library.Fireworks then Library:Fireworks(30) end
    end))

    Library:GiveSignal(random.Activated:Connect(function()
        for key, list in { cor = COLORS, roupa = CLOTHES, oculos = GLASSES, chapeu = HATS, extra = EXTRAS } do
            style[key] = list[math.random(1, #list)][1]
        end
        apply(); refresh(); save()
    end))
    Library:GiveSignal(reset.Activated:Connect(function()
        for key, value in DEFAULT do
            if key ~= "mascote" then style[key] = value end
        end
        apply(); refresh(); save()
    end))
    Library:GiveSignal(close.Activated:Connect(function() panel.Visible = false end))

    -- ---------- engrenagem no menu de segurar ----------
    local gear = Library._MascotGear

    local function center()
        return Button.AbsolutePosition - ScreenGui.AbsolutePosition + Button.AbsoluteSize / 2
    end

    Library:GiveSignal(gear.Activated:Connect(function()
        local screen, at = ScreenGui.AbsoluteSize, center()
        local height = math.min(340, screen.Y - 20)
        local x = if at.X > screen.X / 2 then at.X - 310 else at.X + 60
        panel.Size = UDim2.fromOffset(250, height)
        panel.Position = UDim2.fromOffset(math.clamp(x, 6, math.max(6, screen.X - 256)),
            math.clamp(at.Y - height / 2, 6, math.max(6, screen.Y - height - 6)))
        panel.Visible = not panel.Visible
        refresh()
    end))

    -- ---------- atualizacao ----------
    local gradient = Body:FindFirstChildOfClass("UIGradient")
    local stroke = Body:FindFirstChildOfClass("UIStroke")
    local angry
    for _, child in Body:GetChildren() do
        if child:IsA("TextLabel") and (child.Text == "💢" or child:GetAttribute("Emoji") == "💢") then angry = child end
    end
    local painted = false

    Library:GiveSignal(RunService.RenderStepped:Connect(function()
        if Library.Unloaded or not Button.Parent then return end

        if cape and cape.Parent then
            cape.Position, cape.Size, cape.Rotation = Body.Position, Body.Size, Body.Rotation
        end

        -- cor escolhida (quando esta brava continua ficando vermelha)
        local color = find(COLORS, style.cor)[2]
        if style.cor == "Arco-iris" then color = Color3.fromHSV((os.clock() * 0.12) % 1, 0.75, 0.75) end
        if angry and angry.Visible then color = rgb(190, 40, 45) end
        if (style.cor ~= "Azul" or painted) and (color ~= Library.LastTint or not painted) then
            Library.LastTint = color
            gradient.Color = ColorSequence.new(color, color:Lerp(Color3.new(0, 0, 0), 0.6))
            stroke.Color = color:Lerp(Color3.new(1, 1, 1), 0.45)
            painted = style.cor ~= "Azul"
        end
    end))

    apply()
    refresh()
end

local CreateWindowWithMascot = Library.CreateWindow
Library.CreateWindow = function(self, WindowInfo)
    local Window = CreateWindowWithMascot(self, WindowInfo)
    Library._InstallWardrobe()
    if Library.ScreenGui then Library._InstallFireworks(Library.ScreenGui) end
    if Window and Window.MainFrame then Library._Beautify(Window.MainFrame) end
    return Window
end

-- ============================================================
-- LUNARIS BOT COMPARTILHADO: quem usa a library ve o bot dos outros
function Library._InstallHoloSync()
    if Library.HoloSyncAtivo then return end
    Library.HoloSyncAtivo = true

    local BASE, PASSO = 0.0137, 0.0005 -- a velocidade leva o sinal + a cor
    local ANIMS = {
        [Enum.HumanoidRigType.R15] = "rbxassetid://507770453",
        [Enum.HumanoidRigType.R6] = "rbxassetid://128853357",
    }
    local bots = {} -- [player] = dados do bot
    local track, trackAnimator = nil, nil
    local timer, clock = 0, 0
    local V = Vector3.new

    local function animatorDe(player)
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        return hum and hum:FindFirstChildOfClass("Animator"), hum
    end

    -- ---------- avisar os outros ----------
    local function codigoDaCor(color)
        local h, s = color:ToHSV()
        if s < 0.15 then return 0 end
        return 1 + math.floor(h * 12 + 0.5) % 12
    end

    local function pararSinal()
        if track then track:Stop(0) end
        track, trackAnimator = nil, nil
    end

    local function atualizarSinal()
        local meu = workspace.CurrentCamera:FindFirstChild("LunarisBot")
        local antena = meu and meu:FindFirstChild("antenna")
        local animator, hum = animatorDe(LocalPlayer)
        if not antena or not animator then
            pararSinal()
            return
        end
        local speed = BASE + codigoDaCor(antena.Color) * PASSO
        if not track or trackAnimator ~= animator or not track.IsPlaying then
            pararSinal()
            local anim = Instance.new("Animation")
            anim.AnimationId = ANIMS[hum.RigType]
            local ok, novo = pcall(animator.LoadAnimation, animator, anim)
            if not ok then return end
            track, trackAnimator = novo, animator
            track.Priority = Enum.AnimationPriority.Core
            track.Looped = true
            track:Play(0, 0.001, speed)
        elseif math.abs(track.Speed - speed) > PASSO / 2 then
            track:AdjustSpeed(speed)
        end
    end

    local function lerSinal(player)
        local animator, hum = animatorDe(player)
        if not animator then return nil end
        for _, t in animator:GetPlayingAnimationTracks() do
            local code = math.floor((t.Speed - BASE) / PASSO + 0.5)
            if t.Animation and t.Animation.AnimationId == ANIMS[hum.RigType]
                and code >= 0 and code <= 12 and math.abs(t.Speed - BASE - code * PASSO) < 0.0002 then
                return code
            end
        end
        return nil
    end

    -- ---------- desenhar o bot dos outros ----------
    local function remover(player)
        if bots[player] then
            bots[player].model:Destroy()
            bots[player] = nil
        end
    end

    local function criar(player)
        local model = Instance.new("Model")
        model.Name = "LunarisBotRemoto"
        local bot = { model = model, parts = {}, tint = {}, yaw = 0 }
        local SHELL, DARK = Color3.fromRGB(236, 240, 255), Color3.fromRGB(16, 18, 40)

        -- color = nil significa que a peca usa a cor do bot
        local function oval(name, size, color)
            local p = Instance.new("Part")
            p.Name, p.Size, p.Anchored = name, size, true
            p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
            p.Material = if color then Enum.Material.SmoothPlastic else Enum.Material.Neon
            if color then p.Color = color else table.insert(bot.tint, p) end
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
            p.Parent = model
            bot.parts[name] = p
        end

        oval("head", V(2, 1.75, 1.7), SHELL)
        oval("visor", V(1.6, 1.05, 0.5), DARK)
        for _, side in { "L", "R" } do
            oval("eye" .. side, V(0.27, 0.42, 0.1))
            oval("ear" .. side, V(0.3, 0.7, 0.7))
            oval("hand" .. side, V(0.46, 0.55, 0.46), SHELL)
        end
        oval("mouth", V(0.24, 0.06, 0.06))
        oval("stick", V(0.07, 0.45, 0.07), SHELL)
        oval("antenna", V(0.35, 0.35, 0.35))
        oval("body", V(1.25, 1.15, 1.05), SHELL)
        oval("moon", V(0.5, 0.5, 0.12))
        oval("moonCut", V(0.42, 0.42, 0.13), SHELL)
        oval("jet", V(0.75, 0.18, 0.75))
        for i = 1, 10 do oval("star" .. i, V(0.13, 0.13, 0.13)) end

        local gui = Instance.new("BillboardGui")
        gui.Size, gui.StudsOffset = UDim2.fromOffset(200, 24), V(0, 2, 0)
        gui.AlwaysOnTop, gui.MaxDistance = true, 100
        local label = Instance.new("TextLabel")
        label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
        label.Text = "🌙 Lunaris Bot • " .. player.DisplayName
        label.TextColor3, label.TextStrokeTransparency = Color3.new(1, 1, 1), 0.4
        label.Font, label.TextSize = Enum.Font.GothamBold, 13
        label.Parent = gui
        Library._Iconify(label)
        gui.Parent = bot.parts.head

        model.Parent = workspace.CurrentCamera
        bots[player] = bot
        return bot
    end

    local function animar(player, bot, dt)
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end

        local goal = (root.CFrame * CFrame.new(3.2, 1.9, 2.8)).Position
        if not bot.position or (goal - bot.position).Magnitude > 120 then bot.position = goal end
        local move = (goal - bot.position) * (1 - math.exp(-dt * 3.5))
        bot.position += move

        local look = if move.Magnitude / dt > 4 then move else root.Position - bot.position
        if V(look.X, 0, look.Z).Magnitude > 0.01 then
            local target = math.atan2(-look.X, -look.Z)
            bot.yaw += math.atan2(math.sin(target - bot.yaw), math.cos(target - bot.yaw)) * math.min(1, dt * 8)
        end

        local P = bot.parts
        local base = CFrame.new(bot.position + V(0, math.sin(clock * 2.4) * 0.25, 0))
            * CFrame.Angles(0, bot.yaw, math.sin(clock * 1.3) * 0.05)
        local head = base * CFrame.new(0, 0.35, 0)
        local blink = if clock % 3.4 < 0.13 then 0.12 else 1

        P.head.CFrame = head
        P.visor.CFrame = head * CFrame.new(0, -0.02, -0.66)
        for index, side in { "L", "R" } do
            local sinal = if index == 1 then -1 else 1
            P["eye" .. side].Size = V(0.27, 0.42 * blink, 0.1)
            P["eye" .. side].CFrame = head * CFrame.new(0.34 * sinal, 0.08, -0.92)
            P["ear" .. side].CFrame = head * CFrame.new(0.99 * sinal, 0, 0)
            P["hand" .. side].CFrame = base
                * CFrame.new(1.05 * sinal, -1.05 + math.sin(clock * 2.4 + index * 2) * 0.14, -0.15)
        end
        P.mouth.CFrame = head * CFrame.new(0, -0.26, -0.91)
        P.stick.CFrame = head * CFrame.new(0, 1.05, 0)
        P.antenna.CFrame = head * CFrame.new(0, 1.35, 0)
        P.body.CFrame = base * CFrame.new(0, -1.15, 0)
        P.moon.CFrame = base * CFrame.new(-0.03, -1.1, -0.5)
        P.moonCut.CFrame = base * CFrame.new(0.11, -1.03, -0.52)
        P.jet.CFrame = base * CFrame.new(0, -1.85, 0)
        for i = 1, 10 do
            local a = clock * 0.9 + i * math.pi / 5
            P["star" .. i].CFrame = base * CFrame.new(math.cos(a) * 1.65, -0.5 + math.sin(a) * 0.35, math.sin(a) * 1.65)
        end
    end

    Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
        if Library.Unloaded then return end
        dt = math.clamp(dt, 1 / 240, 1 / 30)
        clock += dt
        timer += dt

        if timer > 0.5 then
            timer = 0
            atualizarSinal()
            for _, player in Players:GetPlayers() do
                if player == LocalPlayer then continue end
                local code = lerSinal(player)
                if not code then
                    remover(player)
                    continue
                end
                local bot = bots[player]
                if not bot or not bot.model.Parent then
                    remover(player)
                    bot = criar(player)
                end
                local color = if code == 0 then Color3.new(1, 1, 1) else Color3.fromHSV((code - 1) / 12, 0.55, 1)
                for _, p in bot.tint do p.Color = color end
            end
        end

        for player, bot in bots do
            animar(player, bot, dt)
        end
    end))

    Library:GiveSignal(Players.PlayerRemoving:Connect(remover))
    Library:OnUnload(function()
        pararSinal()
        for player in bots do remover(player) end
        Library.HoloSyncAtivo = false
    end)
end

do
    local CreateWindowBeforeSync = Library.CreateWindow
    Library.CreateWindow = function(self, WindowInfo)
        local Window = CreateWindowBeforeSync(self, WindowInfo)
        Library._InstallHoloSync()
        return Window
    end
end

-- ============================================================
-- CARTAO DE PERFIL: canto inferior esquerdo, dentro da janela
function Library._ProfileCard(MainFrame)
    local sidebar = Library.BasaltSidebar
    if not MainFrame or not sidebar or MainFrame:FindFirstChild("ProfileCard") then return end

    local player = game:GetService("Players").LocalPlayer
    local Stats = game:GetService("Stats")
    local HEIGHT, FOOTER = 52, 20
    local width = sidebar.Size.X.Offset

    local function make(class, props, parent, theme)
        local object = Instance.new(class)
        for key, value in pairs(props) do object[key] = value end
        if theme then
            for property, color in pairs(theme) do object[property] = Library.Scheme[color] end
            Library:AddToRegistry(object, theme)
        end
        object.Parent = parent
        return object
    end

    -- a lista de abas encolhe para o cartao caber embaixo
    sidebar.Size = UDim2.new(0, width, 1, sidebar.Size.Y.Offset - HEIGHT)

    local holder = make("Frame", { Name = "ProfileCard", AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, -FOOTER), Size = UDim2.fromOffset(width, HEIGHT),
        BorderSizePixel = 0, ZIndex = 3 }, MainFrame, { BackgroundColor3 = "SidebarColor" })
    local card = make("Frame", { Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 1, -8),
        BorderSizePixel = 0, ZIndex = 4 }, holder, { BackgroundColor3 = "MainColor" })
    make("UICorner", { CornerRadius = UDim.new(0, 8) }, card)
    make("UIStroke", { Thickness = 1 }, card, { Color = "OutlineColor" })

    local avatar = make("ImageLabel", { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(32, 32),
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=48&h=48",
        BorderSizePixel = 0, ZIndex = 5 }, card, { BackgroundColor3 = "BackgroundColor" })
    make("UICorner", { CornerRadius = UDim.new(1, 0) }, avatar)
    make("UIStroke", { Thickness = 1.5 }, avatar, { Color = "AccentColor" })

    local function label(y, size, font, text)
        return make("TextLabel", { Position = UDim2.fromOffset(44, y), Size = UDim2.new(1, -48, 0, 14),
            BackgroundTransparency = 1, Font = font, TextSize = size, Text = text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 5 }, card, { TextColor3 = "FontColor" })
    end
    label(8, 13, Enum.Font.GothamBold, player.DisplayName)
    local info = label(23, 11, Enum.Font.Gotham, "...")
    info.TextTransparency = 0.35

    -- FPS e ping: o texto muda so uma vez por segundo, para nao pesar
    local frames, last = 0, os.clock()
    Library:GiveSignal(game:GetService("RunService").RenderStepped:Connect(function()
        frames = frames + 1
        local elapsed = os.clock() - last
        if elapsed < 1 then return end
        local fps = math.floor(frames / elapsed + 0.5)
        frames, last = 0, os.clock()
        local ok, ping = pcall(function()
            return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        info.Text = fps .. " FPS" .. (ok and (" | " .. math.floor(ping + 0.5) .. " ms") or "")
    end))
end

do
    local CreateWindowBeforeProfile = Library.CreateWindow
    Library.CreateWindow = function(self, WindowInfo)
        local Window = CreateWindowBeforeProfile(self, WindowInfo)
        local ok, err = pcall(Library._ProfileCard, Window and Window.MainFrame)
        if not ok then warn("[Basalt perfil] " .. tostring(err)) end
        return Window
    end
end

-- ============================================================
-- PAINEL DE PERFIL, COSMETICOS E MENU DO BOTAO DIREITO
function Library._InstallProfilePanel(Window)
    local gui = Library.ScreenGui
    if Library.PanelStarted or not gui or not Window or not Window.MainFrame then return end
    Library.PanelStarted = true

    local Players = game:GetService("Players")
    local UIS = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local HttpService = game:GetService("HttpService")
    local player = Players.LocalPlayer
    local rgb, v3 = Color3.fromRGB, Vector3.new

    local function make(class, props, parent, theme)
        local object = Instance.new(class)
        for key, value in pairs(props) do object[key] = value end
        if theme then
            for property, color in pairs(theme) do object[property] = Library.Scheme[color] end
            Library:AddToRegistry(object, theme)
        end
        object.Parent = parent
        return object
    end
    local function corner(object, radius)
        make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
        return object
    end
    local function button(parent, text, x, y, w, h, z, action)
        local item = corner(make("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
            Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, BorderSizePixel = 0, ZIndex = z },
            parent, { BackgroundColor3 = "MainColor", TextColor3 = "FontColor" }), 6)
        Library:GiveSignal(item.Activated:Connect(function() action(item) end))
        return item
    end
    local function window(w, h, title, z)
        local frame = corner(make("TextButton", { Text = "", AutoButtonColor = false, Visible = false,
            Size = UDim2.fromOffset(w, h), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            BorderSizePixel = 0, ZIndex = z }, gui, { BackgroundColor3 = "BackgroundColor" }), 10)
        make("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame, { Color = "AccentColor" })
        local header = make("TextButton", { Text = "  " .. title, AutoButtonColor = false, BackgroundTransparency = 1,
            Size = UDim2.new(1, -30, 0, 28), Font = Enum.Font.GothamBold, TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = z + 1 }, frame, { TextColor3 = "FontColor" })
        return frame, header
    end

    -- ---------- cosmeticos (so voce ve) ----------
    -- pecas oficiais: o proprio Roblox monta um boneco com os IDs do catalogo
    local LIST = { { "headless", "Headless" }, { "korblox", "Perna Korblox" }, { "coroa", "Coroa 8 bits" },
        { "chifres", "Chifres de fogo" }, { "gelo", "Chifres de gelo" }, { "veneno", "Chifres de veneno" },
        { "semcabeca", "Tirar acessorios da cabeca" },
        { "stcp", "Sparkle Time Pumpkin" }, { "ghostly", "Ghostly Pumpkin" }, { "spooky", "Spooky Pumpkin" },
        { "dusekkar", "The Dusekkar" }, { "doomsekkar", "Doomsekkar" }, { "shedletsekkar", "Shedletsekkar" } }
    -- aboboras ocupam a cabeca inteira: so uma por vez
    local PUMPKIN = { stcp = true, ghostly = true, spooky = true, dusekkar = true, doomsekkar = true,
        shedletsekkar = true }
    local OTHERS = { korblox = true } -- o resto vai na aba Head
    local ASSETS = { coroa = 10159600649, chifres = 215718515, gelo = 74891470, veneno = 1744060292,
        stcp = 311450131, ghostly = 84271337813105, spooky = 14847637885, dusekkar = 1474657,
        doomsekkar = 132809431, shedletsekkar = 93762663362787 }
    local KORBLOX_LEG = 139607718 -- Korblox Deathspeaker, perna direita
    local SCALES = { "HeightScale", "WidthScale", "DepthScale", "HeadScale", "ProportionScale", "BodyTypeScale" }
    local weak = { __mode = "k" }
    local worn, cache, tokens = {}, {}, setmetatable({}, weak)
    local moved, hidden = setmetatable({}, weak), setmetatable({}, weak)
    pcall(function()
        for _, id in ipairs(HttpService:JSONDecode(readfile("LunarisCosmeticos.json"))) do worn[id] = true end
    end)
    pcall(function() Library.LowMode = readfile("LunarisModoLeve.txt") == "1" end)

    local SAVED = { LunarisOld = "Transparency", LunarisOn = "Enabled" }
    local function restore(model)
        tokens[model] = (tokens[model] or 0) + 1 -- cancela montagem em andamento
        local folder = model:FindFirstChild("LunarisCosmetics")
        if folder then folder:Destroy() end
        for _, object in ipairs(model:GetDescendants()) do
            hidden[object] = nil
            for attribute, property in pairs(SAVED) do
                local original = object:GetAttribute(attribute)
                if original ~= nil then
                    object[property] = original
                    object:SetAttribute(attribute, nil)
                end
            end
        end
        -- {objeto, pai original}; sem pai = foi criado por nos e sai
        for _, entry in ipairs(moved[model] or {}) do entry[1].Parent = entry[2] end
        moved[model] = nil
    end

    local function change(object, attribute, value)
        local property = SAVED[attribute]
        if object:GetAttribute(attribute) == nil then object:SetAttribute(attribute, object[property]) end
        object[property] = value
    end

    local function hide(object, preview)
        if object:IsA("BasePart") or object:IsA("Decal") then
            change(object, "LunarisOld", 1)
            if not preview then hidden[object] = true end
        elseif object:IsA("ParticleEmitter") or object:IsA("Fire") or object:IsA("Sparkles") then
            change(object, "LunarisOn", false)
        end
    end

    -- esconde cabelo, chapeu, oculos etc. que o avatar ja usa
    local function hideHeadItems(model, head, preview)
        for _, accessory in ipairs(model:GetChildren()) do
            local handle = accessory:IsA("Accessory") and accessory:FindFirstChild("Handle")
            local mine = handle and handle:FindFirstChildWhichIsA("Attachment")
            if mine and head:FindFirstChild(mine.Name) then
                hide(handle, preview)
                for _, object in ipairs(handle:GetDescendants()) do hide(object, preview) end
            end
        end
    end

    -- boneco oficial com as mesmas proporcoes do seu avatar
    local function official(humanoid, worn)
        local applied = humanoid:GetAppliedDescription()
        local description = Instance.new("HumanoidDescription")
        local key = { humanoid.RigType.Name }
        for _, scale in ipairs(SCALES) do
            description[scale] = applied[scale]
            table.insert(key, tostring(applied[scale]))
        end
        local ids = {}
        for _, item in ipairs(LIST) do
            if worn[item[1]] and ASSETS[item[1]] then table.insert(ids, tostring(ASSETS[item[1]])) end
        end
        description.HatAccessory = table.concat(ids, ",")
        if worn.korblox and humanoid.RigType == Enum.HumanoidRigType.R15 then description.RightLeg = KORBLOX_LEG end
        table.insert(key, description.HatAccessory .. tostring(worn.korblox))
        key = table.concat(key, "|")
        if not cache[key] then
            cache[key] = Players:CreateHumanoidModelFromDescription(description, humanoid.RigType)
        end
        return cache[key]
    end

    local function loose(part, preview)
        part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, true
        part.Anchored = preview
    end

    local function glue(base, part, c0, c1, preview)
        part.CFrame = base.CFrame * c0 * c1:Inverse()
        if preview then return end
        local weld = Instance.new("Weld")
        weld.Part0, weld.Part1, weld.C0, weld.C1 = base, part, c0, c1
        weld.Parent = part
    end

    local function addAccessory(model, folder, source, preview)
        local item = source:Clone()
        local handle = item:FindFirstChild("Handle")
        if not handle then item:Destroy() return end
        for _, object in ipairs(item:GetDescendants()) do
            if object:IsA("JointInstance") or object:IsA("WeldConstraint") or object:IsA("BaseScript") then
                object:Destroy()
            elseif object:IsA("BasePart") then
                loose(object, preview)
            elseif Library.LowMode and (object:IsA("Fire") or object:IsA("ParticleEmitter") or object:IsA("Sparkles")) then
                object.Enabled = false
            end
        end
        local mine = handle:FindFirstChildWhichIsA("Attachment")
        local base, c0, c1 = model:FindFirstChild("Head"), CFrame.new(0, 0.6, 0), item.AttachmentPoint
        for _, part in ipairs(model:GetChildren()) do
            local match = mine and part:IsA("BasePart") and part:FindFirstChild(mine.Name)
            if match then base, c0, c1 = part, match.CFrame, mine.CFrame end
        end
        glue(base, handle, c0, c1, preview)
        item.Parent = folder
    end

    local LEG = { RightUpperLeg = "RightHipRigAttachment", RightLowerLeg = "RightKneeRigAttachment",
        RightFoot = "RightAnkleRigAttachment" }
    local function addLeg(model, folder, dummy, preview)
        for name, joint in pairs(LEG) do
            local part, source = model:FindFirstChild(name), dummy:FindFirstChild(name)
            local mine, theirs = part and part:FindFirstChild(joint), source and source:FindFirstChild(joint)
            if mine and theirs then
                local copy = source:Clone()
                for _, object in ipairs(copy:GetChildren()) do
                    if not (object:IsA("SurfaceAppearance") or object:IsA("DataModelMesh")) then object:Destroy() end
                end
                loose(copy, preview)
                glue(part, copy, mine.CFrame, theirs.CFrame, preview)
                copy.Parent = folder
                hide(part, preview)
            end
        end
    end

    -- R6: troca a malha direto na perna (CharacterMesh colocado pelo cliente nem sempre aparece)
    local function legR6(model, leg)
        moved[model] = moved[model] or {}
        local list = moved[model]
        local function remove(item)
            table.insert(list, { item, item.Parent })
            item.Parent = nil
        end
        for _, child in ipairs(model:GetChildren()) do
            if child:IsA("CharacterMesh") and child.BodyPart == Enum.BodyPart.RightLeg then remove(child) end
        end
        for _, child in ipairs(leg:GetChildren()) do
            if child:IsA("DataModelMesh") then remove(child) end
        end
        local mesh = make("SpecialMesh", { MeshType = Enum.MeshType.FileMesh,
            MeshId = "rbxassetid://101851696", TextureId = "rbxassetid://101851254" }, leg)
        table.insert(list, { mesh })
    end

    local function dress(model, preview, set)
        local worn = set or worn -- set = itens de outro jogador
        restore(model)
        local head = model:FindFirstChild("Head")
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if not head or not humanoid then return end
        local folder = make("Folder", { Name = "LunarisCosmetics" }, model)
        local token = tokens[model]

        if worn.semcabeca then hideHeadItems(model, head, preview) end
        if worn.headless then
            hide(head, preview)
            for _, child in ipairs(head:GetChildren()) do
                if child:IsA("Decal") then hide(child, preview) end
            end
        end

        local rightLeg = model:FindFirstChild("Right Leg")
        if worn.korblox and rightLeg then legR6(model, rightLeg) end

        local any = worn.korblox and not rightLeg
        for key in pairs(ASSETS) do any = any or worn[key] end
        if not any then return end

        task.spawn(function()
            local ok, err = pcall(function()
                local built, dummy = pcall(official, humanoid, worn)
                if not built then
                    for key, id in pairs(ASSETS) do
                        if worn[key] and tokens[model] == token then
                            addAccessory(model, folder, game:GetObjects("rbxassetid://" .. id)[1], preview)
                        end
                    end
                    if worn.korblox and not rightLeg then error(dummy) end
                    return
                end
                -- o jogador pode ter clicado de novo enquanto carregava
                if tokens[model] ~= token or folder.Parent ~= model then return end
                if worn.korblox and not rightLeg then addLeg(model, folder, dummy, preview) end
                for _, child in ipairs(dummy:GetChildren()) do
                    if child:IsA("Accessory") then addAccessory(model, folder, child, preview) end
                end
            end)
            if not ok then warn("[Lunaris] " .. tostring(err)) end
        end)
    end

    local panel, header = window(430, 330, "Meu perfil", 950)

    -- ---------- animacao de abrir e fechar ----------
    local TweenService = game:GetService("TweenService")
    local wanted = {}
    local function show(frame, open)
        if wanted[frame] == open then return end
        wanted[frame] = open
        local scale = frame:FindFirstChild("PopScale") or make("UIScale", { Name = "PopScale" }, frame)
        if open then
            scale.Scale, frame.Rotation, frame.Visible = 0, -12, true
            TweenService:Create(scale, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Scale = 1 }):Play()
            TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = 0 }):Play()
            local stroke = frame:FindFirstChildOfClass("UIStroke")
            if stroke then
                stroke.Thickness = 8
                TweenService:Create(stroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), { Thickness = 1.5 }):Play()
            end
            -- os botoes aparecem um depois do outro
            local order = 0
            for _, child in ipairs(frame:GetChildren()) do
                if child:IsA("GuiButton") and child.Position.Y.Offset > 28 then
                    local pop = child:FindFirstChild("RowScale") or make("UIScale", { Name = "RowScale" }, child)
                    pop.Scale = 0
                    TweenService:Create(pop, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out,
                        0, false, 0.15 + order * 0.05), { Scale = 1 }):Play()
                    order = order + 1
                end
            end
        else
            local tween = TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
                { Scale = 0 })
            tween.Completed:Once(function()
                if not wanted[frame] then frame.Visible = false end
            end)
            tween:Play()
        end
    end

    -- ---------- avatar 3D ----------
    local view = corner(make("ViewportFrame", { Position = UDim2.fromOffset(10, 34), Size = UDim2.fromOffset(200, 286),
        BorderSizePixel = 0, ZIndex = 951, Ambient = rgb(200, 200, 210), LightColor = rgb(255, 255, 255),
        Active = true }, panel, { BackgroundColor3 = "MainColor" }))
    local world = make("WorldModel", {}, view)
    local camera = make("Camera", { FieldOfView = 40 }, view)
    view.CurrentCamera = camera
    local doll, center, angle = nil, v3(), 0

    local function preview()
        if doll then doll:Destroy() doll = nil end
        local character = player.Character
        if not character then return end
        restore(character)
        local was = character.Archivable
        character.Archivable = true
        doll = character:Clone()
        character.Archivable = was
        dress(character, false)
        if not doll then return end
        for _, object in ipairs(doll:GetDescendants()) do
            if object:IsA("BaseScript") or object:IsA("ModuleScript") or object:IsA("Sound") then
                object:Destroy()
            elseif object:IsA("BasePart") then
                object.Anchored = true
            end
        end
        doll.Parent = world
        dress(doll, true)
        local root = doll:FindFirstChild("HumanoidRootPart")
        if root then center = root.Position end
    end

    local function refresh()
        if player.Character then dress(player.Character, false) end
        if panel.Visible then preview() end
    end
    Library.RefreshCosmetics = refresh

    -- ---------- informacoes ----------
    local executor = "desconhecido"
    pcall(function() executor = (identifyexecutor or getexecutorname)() end)
    local function info(y, text)
        make("TextLabel", { Position = UDim2.fromOffset(220, y), Size = UDim2.fromOffset(200, 16), Text = text,
            BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 951 }, panel, { TextColor3 = "FontColor" })
    end
    info(34, "Nome: " .. player.DisplayName)
    info(50, "Usuario: @" .. player.Name)
    info(66, "Executor: " .. tostring(executor))
    -- ---------- abas Head e Others ----------
    local pages, tabs, rows = {}, {}, {}
    local function openPage(name)
        for key, page in pairs(pages) do
            page.Visible = key == name
            tabs[key].Text = key == name and ("[ " .. key .. " ]") or key
        end
    end
    for index, name in ipairs({ "Head", "Others" }) do
        pages[name] = make("ScrollingFrame", { Position = UDim2.fromOffset(220, 118), Size = UDim2.fromOffset(200, 202),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ZIndex = 951,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, panel)
        make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, pages[name])
        tabs[name] = button(panel, name, 220 + (index - 1) * 102, 88, 98, 24, 951, function()
            openPage(name)
        end)
    end

    for index, item in ipairs(LIST) do
        local id, name = item[1], item[2]
        local function caption() return (worn[id] and "[ON]  " or "[OFF]  ") .. name end
        local row = button(pages[OTHERS[id] and "Others" or "Head"], caption(), 0, 0, 192, 25, 951, function()
            local on = not worn[id]
            if on and PUMPKIN[id] then
                for key in pairs(PUMPKIN) do worn[key] = nil end
            end
            worn[id] = on or nil
            for _, entry in ipairs(rows) do entry[1].Text = entry[2]() end
            local saved = {}
            for key in pairs(worn) do table.insert(saved, key) end
            pcall(function() writefile("LunarisCosmeticos.json", HttpService:JSONEncode(saved)) end)
            refresh()
        end)
        row.LayoutOrder = index
        table.insert(rows, { row, caption })
    end
    openPage("Head")
    button(panel, "X", 402, 4, 22, 22, 952, function() show(panel, false) end)

    -- ---------- configuracoes ----------
    local config, configHeader = window(250, 190, "Configuracoes", 970)

    local function setColor(color)
        Library.Scheme.AccentColor = color
        Library:UpdateColorsUsingRegistry()
    end
    local function label(y2, text)
        make("TextLabel", { Position = UDim2.fromOffset(10, y2), Size = UDim2.fromOffset(230, 16), Text = text,
            BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 971 }, config, { TextColor3 = "FontColor" })
    end
    label(32, "Cor de destaque")
    local colors = { rgb(124, 108, 255), rgb(80, 170, 255), rgb(60, 220, 170), rgb(255, 190, 60),
        rgb(255, 90, 90), rgb(255, 110, 200), rgb(230, 230, 240) }
    for i, color in ipairs(colors) do
        local swatch = corner(make("TextButton", { Text = "", Position = UDim2.fromOffset(10 + (i - 1) * 33, 52),
            Size = UDim2.fromOffset(26, 26), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 971 }, config), 13)
        Library:GiveSignal(swatch.Activated:Connect(function()
            setColor(color)
            pcall(function() writefile("LunarisCor.txt", color:ToHex()) end)
        end))
    end
    label(88, "Tamanho do hub")
    for i, scale in ipairs({ 85, 100, 115 }) do
        button(config, scale .. "%", 10 + (i - 1) * 78, 108, 72, 26, 971, function() Library:SetDPIScale(scale) end)
    end
    button(config, "Ligar / desligar modo leve", 10, 148, 230, 28, 971, function()
        Library.LowMode = not Library.LowMode
        if Library.LowMode and Library.StopFireworks then Library:StopFireworks() end
        pcall(function() writefile("LunarisModoLeve.txt", Library.LowMode and "1" or "0") end)
        refresh()
        Library:Notify(Library.LowMode and "Modo leve ligado" or "Modo leve desligado", 3)
    end)
    button(config, "X", 222, 4, 22, 22, 972, function() show(config, false) end)

    -- ---------- menu do botao direito ----------
    local menu = corner(make("Frame", { Visible = false, Size = UDim2.fromOffset(150, 40), BorderSizePixel = 0,
        ZIndex = 990 }, gui, { BackgroundColor3 = "BackgroundColor" }))
    make("UIStroke", { Thickness = 1 }, menu, { Color = "AccentColor" })
    button(menu, "Configuracoes", 6, 6, 138, 28, 991, function()
        menu.Visible = false
        show(config, true)
    end)

    local function watch(tabButton)
        if not tabButton:IsA("GuiButton") then return end
        Library:GiveSignal(tabButton.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
            local at = tabButton.AbsolutePosition - gui.AbsolutePosition
            menu.Position = UDim2.fromOffset(at.X + tabButton.AbsoluteSize.X + 6, at.Y)
            menu.Visible = true
        end))
    end
    local sidebar = Library.BasaltSidebar
    if sidebar then
        for _, child in ipairs(sidebar:GetChildren()) do watch(child) end
        Library:GiveSignal(sidebar.ChildAdded:Connect(watch))
    end

    -- ---------- abrir pelo cartao ----------
    -- confere a posicao do clique: funciona mesmo com outra camada por cima do cartao
    local card = Window.MainFrame:FindFirstChild("ProfileCard")
    local function inside(object, point)
        local at, size = object.AbsolutePosition, object.AbsoluteSize
        return point.X >= at.X and point.X <= at.X + size.X and point.Y >= at.Y and point.Y <= at.Y + size.Y
    end
    if card then
        Library:GiveSignal(UIS.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            if not Library.Toggled or not inside(card, input.Position) then return end
            if (panel.Visible and inside(panel, input.Position)) or (config.Visible and inside(config, input.Position)) then
                return
            end
            local open = not wanted[panel]
            Library.PlayClick()
            if open then
                local screen = gui.AbsoluteSize
                local at = card.AbsolutePosition - gui.AbsolutePosition
                local x = math.clamp(at.X + card.AbsoluteSize.X + 223, 215, math.max(215, screen.X - 215))
                local y2 = math.clamp(at.Y + card.AbsoluteSize.Y - 165, 165, math.max(165, screen.Y - 165))
                panel.Position = UDim2.fromOffset(x, y2)
            end
            show(panel, open)
            if open then
                local ok, err = pcall(preview)
                if not ok then Library:Notify("Avatar 3D: " .. tostring(err), 15) end
            end
        end))
    else
        Library:Notify("Cartao de perfil nao encontrado", 15)
    end

    -- ---------- arrastar janelas e girar o avatar ----------
    local drag, from, origin = nil, nil, nil
    local function pressed(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
    end
    local function grab(handle, target)
        Library:GiveSignal(handle.InputBegan:Connect(function(input)
            if not pressed(input) then return end
            drag, from, origin = target, input.Position, target ~= view and target.Position or angle
        end))
    end
    grab(header, panel)
    grab(configHeader, config)
    grab(view, view)
    Library:GiveSignal(UIS.InputChanged:Connect(function(input)
        if not drag or (input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch) then return end
        local delta = input.Position - from
        if drag == view then
            angle = origin - delta.X * 0.012
        else
            drag.Position = origin + UDim2.fromOffset(delta.X, delta.Y)
        end
    end))
    Library:GiveSignal(UIS.InputEnded:Connect(function(input)
        if pressed(input) then drag = nil end
    end))
    Library:GiveSignal(UIS.InputBegan:Connect(function(input)
        if pressed(input) and menu.Visible then
            task.delay(0.2, function() menu.Visible = false end)
        end
    end))

    Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
        if not Library.Toggled then
            panel.Visible, config.Visible, menu.Visible = false, false, false
            wanted[panel], wanted[config] = false, false
        end
        if not panel.Visible then return end
        if drag ~= view then angle = angle + dt * 0.45 end
        local offset = v3(math.sin(angle) * 10, 1, -math.cos(angle) * 10)
        camera.CFrame = CFrame.lookAt(center + offset, center + v3(0, 0.3, 0))
    end))

    Library:GiveSignal(player.CharacterAdded:Connect(function()
        task.wait(1.5)
        refresh()
    end))
    Library:GiveSignal(player.CharacterAppearanceLoaded:Connect(function()
        task.defer(refresh)
    end))
    -- ---------- quem usa o hub ve os itens um do outro ----------
    -- cada um toca uma animacao invisivel; a velocidade dela diz quais itens estao ligados
    local BASE, STEP = 0.0211, 0.00001
    local SIGNAL = {
        [Enum.HumanoidRigType.R15] = "rbxassetid://507767968",
        [Enum.HumanoidRigType.R6] = "rbxassetid://180436148",
    }
    local others, track, trackAnimator = {}, nil, nil

    local function animatorOf(who)
        local model = who.Character
        local humanoid = model and model:FindFirstChildOfClass("Humanoid")
        return humanoid and humanoid:FindFirstChildOfClass("Animator"), humanoid, model
    end

    local function stopSignal()
        if track then track:Stop(0) end
        track, trackAnimator = nil, nil
    end

    local function sendSignal()
        local mask = 0
        for index, item in ipairs(LIST) do
            if worn[item[1]] then mask = mask + 2 ^ (index - 1) end
        end
        local animator, humanoid = animatorOf(player)
        if mask == 0 or not animator then stopSignal() return end
        local speed = BASE + mask * STEP
        if not track or trackAnimator ~= animator or not track.IsPlaying then
            stopSignal()
            local animation = Instance.new("Animation")
            animation.AnimationId = SIGNAL[humanoid.RigType]
            track, trackAnimator = animator:LoadAnimation(animation), animator
            track.Priority = Enum.AnimationPriority.Core
            track.Looped = true
            track:Play(0, 0.001, speed)
        else
            track:AdjustSpeed(speed)
        end
    end

    local function readSignal(who)
        local animator, humanoid, model = animatorOf(who)
        if not animator then return nil end
        for _, playing in ipairs(animator:GetPlayingAnimationTracks()) do
            local mask = math.floor((playing.Speed - BASE) / STEP + 0.5)
            if playing.Animation and playing.Animation.AnimationId == SIGNAL[humanoid.RigType]
                and mask >= 1 and mask < 2 ^ #LIST and math.abs(playing.Speed - BASE - mask * STEP) < 0.000002 then
                return mask, model
            end
        end
        return nil
    end

    local function forget(who)
        local old = others[who]
        others[who] = nil
        if old and old.model.Parent then restore(old.model) end
    end

    local function watchOthers()
        for _, who in ipairs(Players:GetPlayers()) do
            if who == player then continue end
            local mask, model = readSignal(who)
            local old = others[who]
            if not mask then
                forget(who)
            elseif not old or old.mask ~= mask or old.model ~= model
                or not model:FindFirstChild("LunarisCosmetics") then
                local set = {}
                for index, item in ipairs(LIST) do
                    if math.floor(mask / 2 ^ (index - 1)) % 2 == 1 then set[item[1]] = true end
                end
                others[who] = { mask = mask, model = model }
                dress(model, false, set)
            end
        end
    end

    local syncing = true
    task.spawn(function()
        while syncing and not Library.Unloaded do
            local ok, err = pcall(sendSignal)
            if not ok then warn("[Lunaris] " .. tostring(err)) end
            ok, err = pcall(watchOthers)
            if not ok then warn("[Lunaris] " .. tostring(err)) end
            task.wait(1)
        end
    end)
    Library:GiveSignal(Players.PlayerRemoving:Connect(forget))
    Library:OnUnload(function()
        syncing = false
        stopSignal()
        for who in pairs(others) do forget(who) end
    end)

    -- alguns jogos voltam a transparencia: reforca a cada quadro
    Library:GiveSignal(RunService.RenderStepped:Connect(function()
        for object in pairs(hidden) do
            if object.Transparency ~= 1 then object.Transparency = 1 end
        end
    end))
    Library:OnUnload(function()
        if player.Character then restore(player.Character) end
    end)

    refresh()
    task.delay(6, function() -- depois que o tema salvo terminar de carregar
        pcall(function() setColor(Color3.fromHex(readfile("LunarisCor.txt"))) end)
    end)
end

do
    local CreateWindowBeforePanel = Library.CreateWindow
    Library.CreateWindow = function(self, WindowInfo)
        local Window = CreateWindowBeforePanel(self, WindowInfo)
        -- esconde a aba de favoritos (a aba continua existindo para o script nao quebrar)
        local addTab = Window.AddTab
        Window.AddTab = function(window, ...)
            local tab = addTab(window, ...)
            local info = ...
            local name = type(info) == "table" and info.Name or info
            if type(name) == "string" and name:lower():find("favorit") then tab:SetVisible(false) end
            return tab
        end
        local ok, err = pcall(Library._InstallProfilePanel, Window)
        if not ok then
            warn("[Lunaris perfil] " .. tostring(err))
            task.delay(3, function() Library:Notify("Erro no painel de perfil: " .. tostring(err), 30) end)
        end
        return Window
    end
end

-- ============================================================
-- SOM DE CLIQUE em todos os botoes do hub
do
    local sound = Instance.new("Sound")
    -- audio "ui click" embutido no arquivo; sem getcustomasset usa um clique do Roblox
    local DATA = [[
//PkZAAgkgrgADHsvp9b/elqGEblvc7J6SJekJivTs/YMDx0cwocWIaMkA0BoTGiQDQQAaFjUISHjiIljuXBEdQhH/2IbHFWj+52
h6HqNXnOzIWwHeONeWUPjJxC4DWaa2wKx4nEewPFZFZ5FZBJwhFVwdC+o1fH3AYEMcH86kNBbiQ4SsQxkPw4JFIdB7i5oW/V6Hsp
puSsgxk4yRLyIY6P861ec51spzoec5O2Y5FBEUhoKDUBWMkF+wFsRjGo2ND52Bz8kFR4P9pcGSHHbDkVEr9SHXZvdoY4NhyMp0L5
prbzTGzHQ+eIsnarvD2pywN7PZgiMDJe6fQuBgng/BIJmYYLSe85sBPOy2HA+P02x/q/GzN9IeDAhAmQ8CITiwiiK7ugcDM03NwM
XBuSNgUY2iBC4iIicJE3hB36aJ/0AJzShxb13d9Pponu58SvE8/gAILKF+iIj+lNK5bu57np7nC8wgh2EV/p2ACeiE8SwX9c9KIr
/vEcXERESpQ7nlTeITnYQATm5oVRC0Ln9dzROhwN88iRZQAGFiOQBPwYfIsxhyMHCQYOcHAviwUGiwH7woFf7RmLMYOFjRY3/weC
AvsHgtIsFB0C/C4Q8APgYSM62jO/wfC+4YV8C8U3//PkREkaLgruAC2LEjn0BdQAe1/EXgAVAvd+4ZjNEBJsC8KheM6cAiExY1rQ
rFTQ6FhVQvws5wwCsJtaLBe4YOAIFlOGDRni+weGAkAEGeL3YsrgWVAvAEAD5GYPBELgAfIUBYAAYYsbtDoWB8VIgJNrwAwCxeLx
U0Z1LRhcC93wL6GEjNEBKhgKbcAP//2jNosFAIjNwwkZ1IsaAHgq9lQUFfUryyrUqA1BHEUUgtpE5K+pUFBQwx6WUr9f2Ky1iorg
rMlfWpT7/9SorUoLfhq+VFalQRoqysKgoCMlQ9KfJX1qUBQVxCE2i/BV23Yo9WKwexZ2/oimKrrFNQZ9aIew6ItSMgTk20TEE5Nn
+CFh7DoiorN+sETWN/Ur9YsV+Cs5HlZa1iv1YrLFXkpynfFZv+xHEeVZZ2yVGCkKPZXlQU8UqK68IpMFGUlv6lAU5H6wVgau3wVZ
ZlJcqBC8WI2VGSnKAL8pyvI4ew9yOIsNQRvJX1qVBH1KgjAmr4pLWKiuCrtVF4E7FcJ14RUV4qQToI0NmCcwiYqisERgnYrivBOB
VwjAnXFQE74JzFYXBX4SISsLQL4qgX4qcC7hHCNFaK8E7/FXisK0VfFcVsE4FYsi1E1/LITUtOFGJqJu//PkRFocdgroADXt4DqM
FdAAa9vAWhacTQTYsy1FQVxXgWYrivgnAqRUFcVvxVFQIwR4F2CccE4FfFQVBX/CI4RuAgFQA34RgjYriqK0VQLkVBVAv4RAqAIM
VQ2eKobwREC/AvoqivgG/AQgIQjQTgixXxWFSETAuwiBVCIBO8VQTgAniuK0ikeK4R4J2KoFyCohECuCchHgnIJzFSKwvAnArBOP
CLivFWCdBHgBHgnMIiKorBE4J2K4rQTgVMI4J1wB8BOuCcxXF0V+EjAyQtYvCqBeipwLqEYI8VorQTr8VMC2K4rRU8VhXwTkVyyL
UTQLblkJqWn4mgm5alrxNhNyyLQVQB5FfAsCsK2CcCrFQVhX4FvFQVAjhGgXQJxwTgV8VBUFf8InhH5HFQA3IRwj4riqK0VQLgVB
VAvYRIqEfFUAI/FUAIYRMC9AvIqivgG5IxGCPBOACaK+KwqQiIF0ESKoRIJ3iqCcESK4rQCYBBFcI0E7FUC4AAtwiRXBOQjQTkE5
ipFZCVUOHkh5cLI4eeHkCyDhZCFkHh5sLIfDy4eWFkYefAxEGCDBwMAhEcPLw82EZA4gIzhGAjPCMBGMGSEZBkcIzgcxBk4MkGRg
yAjEIwEYA5nwOJ4RgGRC//PkZFca2grmGUoN8DvD/VAAtazcMhGIMiDJCM4RgGMGEDH4MQYQNOEWDHBgDSDVBpBpwaIAu4NQNIAu
YNPBoBqBqg0+DSDWALvAF3wBeBrgC4DQDXgC+DTg0cGiALmDRg0A0gC9g1AC6DR8GqDUDQDVBpgC4DVgC4DVBqAF4GvBrBo4AvgC
7g0A1g14NYNWDRwaQaoMiKEYiAyyQMslgzoeEehQjZKEbJQj0PBlk+DLJcGdCCPQ+DOhAyyQMsmEbJ/4MslBlk4MskEbJBGyeEbJ
hGyXwZZMI2SwOyVksGWT4R6GDOhf/4RslCNkgjZL/wjZKEbJYMsl4RskEbJcGWTwjZP+DLJcGWShGyWEbJcGWS/gdkrJgyyfgyyX
hGyQMskEbJgdkrJeB2Ssn8GWTBlk4RslhGyQMskB2TskDLJ+B2TsmEbJgyyQMsnwjZIGWTgzoUI9C/hHoXBnQ/4H0PofhHof8GWT
CNkgOyVksGWS+EbJAyyUI2SCNk+DLJwZZMGWTQMhcD1rwiUGbBm8D3oGbgzQM2DNeDNQjsD3sGbBmsGa4R0DN8D1sI6wZoI7wZ4H
/AzoR4GfhHgjv4HrXBmwPe4R0B614M2EdQjrBmoM1BmuDNwjrwjoGbA9aBm4//PkZFwdtgrYAE5ToDX8DcwQbJtQR1wjuB614M1C
OvCOwZoD3vge94HrXCOwjrhHXgzYR3wZrgzQHrYM1wZuEdfgzfBmgZqEdAetYR2DNcI6Bm4R3COwjvCOwZuEdAzQR0EdYHvYHrYM
1BmwZsGaBmwjsGbA9bBm8GaBmsGaget4R0B62EdwjsD1rBmwjv+DNhHQHvcD3sGbBmwZoI6wZvge9YR0DNMlg1A1g0YNQNQAvQaA
afBrBqg1A1g1g0A0g0A0waINWDUDUALsGqDVBrBpBq+DBwMQBggwQiMIyEYBkBGfCMgyAZAMGEQ4RGEQ/Dyfh5eHnh54HM8DiIMm
DJ/gyAZINANMGjg08GnBoBog1YNHwaYNINHBowa8GsGmDQALoNANANXAF4Grg0A0wBdBo4NINEGrBqg0A0waQagaAaYNWDTg1g1Q
awaQBcBqAF2DUDQDXg1YAvwaINHAF0AXgaoNQNOALgNANQNQNANEAX/g0A1g0A0g1eDXBoUIg8GBwiEIhwiAGABgcLIQZzhEAMBh
EIRCDAfwMIeBrwigw/wMcIoMANMInwY4MQiAxwYfBhgaYRQYeDHBgEUGPAwwihEBhgxA0BhgxgxgYgw4ReDEGOEWDDBgBphFCL4R
//PkZGEbvgriAE4TnjbkFbgIlOWAMDADUIoMYGoMOEXCL+EQAwODA8DBwGACIYGAIGEIRADAwYEDCAGBgwAMCEQQiAGBCIYMCBgA
BgADAgwIRCEQgwAMBCIQYCDAwiAGAwYAIhAwhhEAGAIRDhEAGAMIghEEGACIQiADCGDAgwAMBBgYGAMIh4GEAMBCIQYHhEJAPv8G
cEfA+/CP4R8I8B/34H3wZ4M+DOBnhHwjwM+Ef4R4D/gj8D7wj+DO/CPYH/fgz4R+DPBnge9hHUI7wZuB73wjrwPvA+/CPYR/hH+E
f4R8I+B90GcDPhHoH/BHoR7BnQZ8I/Bn8I9Bngzgj3+Eewj0I+EfCPQZwR7hHgj4R4I/hHwj4M8D7wj4R4I9A//gz4R+EfgzwZ3B
nQZ4M8GfCPBHvBnQj4M4I/CP4R4GdCPYM8GdBnBHgZ/wj8GcB/8I9BnAzoM4GfBnwj4H3eDPBn/CPBHgPvCP/BnKgHBAYRT/BjRI
MPKDDywY0XgxooMaLCLRANorRcIp++BtFaKBtFaJwY0ThFongbRGigxon+EWi8ItEwi0WDGi8GNE4MaKEehQj0IGdCCPQ/wj0KB2
Ssl/hGyWDLJQZZPhFouEWieEWigxonhFosItE+DG//PkZHIfggCwGqtYAECUBUwBVrAAiBFomEWiAbRWiYMaJ+DGiQi0QDsnZPhG
yQHZOyWEbJAyyYMsngdkrJgdk7JcGWSBlkvCNkuDGicGNF4RaLwi0XgxogMaJ/gxonCLRQi0XA2itE+DGi4G0RogRaJhFouDGi8G
NFwY0QItE4RaKDGicGNFwY0XwY0QItEwY0QGNECLRODGiAxokGNFBnQgj0LCNkwZZKBxFiKEYiAzoeDOhQj0PBnQwZ0L+Eehwj0P
hHoWB9C6GEehcIxFCMRAjEQIxEBkRAZEXhHoXwZ0MI9DCPQ/CPQwZ0PgzoUGWS/CNksDslZODLJfhGyWDLJYMsnBlksI2SwjZII2
ThGyYMsnwZZKEbJgyyYRskDLJ8GWThGyfgyyYMsmDLJwjZIGWTCNk4Rsn8I2S/wOyVkwOyVkuB2TslhGyUI2ShGyfwZ0MI9CCPQ8
GdDBnQ4M6F/gzof8GdD/CPQ+DOhQj0MI9DgzoeB9C6GB9C6H4R6FgzoQM6FgzofCPQ4R6EEeh4R6HhHoeDOhfhHofCPQ/BnQqpim
TEyjiQ5QzOKBGjGw3ov+MOirsEgAWFTADL/+jIgNfjOwwDMBTBUtMsPjIAi/d//S0L8DQ4nmnQGNQELR//PkZD4lRhcEAMZsACTk
LgwJg0AAE1mFLBo7P9F//QAYcQnpBt84qV5oJabQCGwiJsokZIVmCjH//0H+knGP+j/zIRYw4WMkBjYDQcHTMRMx1VoPo/+ioP//
+goPjf0ZspOYcHGykBy0ULOB6hkb7Um1ip87j////Rf9B9H///0X//0NGZlIHFGR2jIKmZloSZCKpjKejTqM4Lkf9H//9D/0FF/0
f0f/9B//9D//QfGFO3XVvjVF8YoHUfF1wUBptBggZAKBYJoaP///+gofoPov//jX///9F9F/0X/////R//+YqAmNipEPoKK6LkL8
BQAp2rtW9f7OF/JiPkrhndGEF1tIoy7hdvGXMqYRr7tVtrCWBeUhUgvdLqAmLTi7aeZq7k6hXNi+epFcYOFBgqKl2PghJ4SK05mY
lTYsxzQfsLg4gQbSkNDTmmPckX1Qyoks8LmGdoe1jHtFm7u7g+4aFS6tmSZS0WF6V5v22aHAUM9c1BudP21Wpi/yPu3tR5a1b3Fy
hf5oSCkigSGS0U1xa3BlAACRWbIBG49SrxKBy+D8A0KCjdH/gFikHssStbxJ6IQEy6DYFbM5bKG/h5OlsOLTUVYOXeqvTLsQAKaF
+y0bIUNUMn9BIUmXA12B//PkZEsodhESxMbsACXzrhQBgVgB6a5SL/kTTHNYm55gYUHAxhRGWAszIjEB0Zkt+/j/P7JFTSeTyZ//
f5kjJDA4I1M7NrqjO4M6oCNqzTYlI4syNLapI/8lLkiECf1MkwIDVKqeSNXZJJJK/ip2qnFkRvS2aEthzKY2FFykNlTsmZIhmycF
ApYAmRSeSyX/kskkvsiBQImQm3J2TMkf/5JJfTNZFJH+kr/e/slf1qjJTAwIQBbJzChP///////9/v/////////38f+S+YERBxKY
mBJloZIZpmpkslaoqVDJ/02mRtWVLJmr//sif7/+SP9/v9JJNJv/////6KhdeMUEboI1GY268YoaKjjBGKOclMIISOmv+u4MB3vI
razG3Opz3UzuZfETdMeWbbiq+ZgxdcbCqC4pD0WW+O+TKpZyQI7AFQwGYCw7w1IGq7vHdEse6ZplMGIOg9EMO2pe+Y6pkvmp6MDO
/hrHtpsQ7b9Of/Bi2Wv+Ivf3zMuMa+I5b3X7i8d5mGJkUlzSkzl1c2ZmJBT/Nyzb5WJVqF5fifXFFvwL+oqFBACWDIICoQAAABAU
mkmEAhqF8Fygxe1aoIQozwSNSJDa4MyY9LJtlIVUzsHAbubsFCMDf060Y1gZ//PkZDomghNJf83oACYcJjQBmogAW8SnHAFgEWhm
/3pELsbSNLtL9CRQsClSNWLlSUwABijwFwE1DBAxCDQyDixchv3Lu326NgLKKQSAh9/H8ZCOA2TplKmZPJ5KhoyT3HjfY3D+amkm
f9/mqsgTbk8lf+TKnk/qkcTj+OBIIbf+fZwyFqz+ydUskf5kUlZJJvksnkr//J06Lzef9PfpKe//oYoYv9JH+kskkv/J/k8lfxkn
yV/5PJZP8kz7hhzuG5zuFSURTVT////6Wlpr9+kiP0z+Xv/7t+ki//FKS/dp5ZlSZzcXznM6lrn552+bz//id/6R/bn///fvfd+m
pab//6f/uXaeKf9/6S//3vZ35hAhWFMIF8rCnGjGFTFYT5JJisIVhSwE8Lh8GQGWEZjnjnkuSsGQGUI3C4WOfkrC4YRSIt+So55L
kvxFBFIisRbEVEXje+KD+Ip/EVG//FBjcG/igsUDFBjfjcG9xvDf/+Fwwin///tdXQoKZPlyel+cPnDx0vnS8Xcbw3hv/////+Sk
lo5mSvkv/xzpLyW5LZKkpkqS9SAAioAvyiY4DLpWyZhCgE/SrL9lrH2MaGjMSiSNKaG1tAIPB5lB+hyXa2ZdUrfcw0GEYMZ/QGYD
//PkZDgl/f8uUM3sAKKL8kQBj1gBb+NMaQ075NJ5KWuMGNwcHGNFICUZPJn9bK/kTv0tNEkLDGz40VMQ5mKDYCKfk7TpI/7//7SX
+k8kUOLJIXAwNMoKTGg0Riknk8kkknkjSJL/+/0lf0zdEM/MFDQADmGBqAVAKYMNiMGf6Tyb/k/tlkjT/kr/tN9/ZN5g4YY2fGDB
qkFDUqmnJUyVAK0z5O/z/e/v////0dDQ/RUX///QLuLVLtkzSZKu1pv+0qSIBpO2Vpt2SU3/Tfdpb125fpqW7vnP/Wq2X/zLvcmQ
xZxb0Qi0SpKa68LJaWmpaSJP9Tf/3vvXKS7/01N/3fuXP///97xzuYXSLkoqC7tS38l2bKVzZXuPru3QenRtnKTEBUhvb8QxpgUj
uLvc+Y+5sbQ8wVW+vruutjaY4bnFLabDm9cx1QeQ8sc63OndD+OuOrbTIhpAlU3VbYprqnuImGXx9/3U1dMvbtr3tr31F/Dv6rj2
f/HXs6h99vY177Z3Df4n+882XcNfzM+2G/049J/M4pAWDAUfGJD4qPGJlRj5UaC4HEphoAmL3JrI+CYg3ESMSHzE0wxITKyoysHM
SEjQQcFEpYNjcSo0EeMGEzBgYx8SMkHLlFySwTMM//PkZEkraeMIAO3oAB9zjegB05gASLlptAhUZMkLPCwfFnwIJgoaLPhYeKhg
UmBQ8EKzbTRYaCD5ng6RibYKTFYcrDqIM7LBMEBjDhy5BniabYJDJJAoYChgqGFhhckEBhYaoiCQz5s7BQ1I0WGJJpHPkCQySCbR
hwz5Ak8ChxhwwKHigcyYZI0EnxZIztnb5vmChpckVDAgm+QIJCoYFDmdAlsLVxQkXJBQ9JEEkhQOYdUkmYckkakc+Rhw4KHAoczk
uQoiWAz5FgOLDHx98mdezp8/fBnYJDFyvfN8P//fH/fFnL5ezn3xfH/////////98P/////2dPmzn2df///vizlnLOf///3yZyzl
nLOWcvn//7OWcs5ZyzpnTOmdf/////xn6HhEAGHoGAMI0BlQjSB1qDKAdaYMTwZUI1BlPBlPhGoRr4RrBlQjX4Mr/wiAIg4RABgA
EehEAMDgyn/////4Mrgyn//wjX/8GJgaUcGI//////+BhADAgwARADA8SqJriahirDFIYqiVALmDFQYqDFQYq4YpiaiVBisTQMUx
NMEskpTFhcrFjFzAzEXNkZSqyFR+N9FioYG/pRYMTSjECixmIsWmAhiZgYmYpRsswYuLgZhTZLAuYsLg//PkZDsmLZD4AK3sAB5j
BdABU5gAZiQLAxamwWlAgsBRcDZIFSjmDADMZpYsBiwCiyBYGLS0pixiBi5NlAoxcWLTFpgKLFpgILoFgZhQLMWSgN/mYGJixiZg
ygQwAzEBmAsGJYSgMxmACJWANWLAAqRqqpfVK1ZUvqmLSlpUCkC02AKLFpiwYlpwMxGlpQFFjFjEsJRi5iVmCBYEF02S0qBXlpSw
LmlJYGYQILmLiyBZaVNgtOWlAguYsLgYtAguBTAxZKKzEDFqbJacxYxMwFy0qBZiwuYsLgYtTYLSlpf//+Dv/4Ng3///g74P+D/9
yoP////fH////////3x//98///fL3x////9q4YbhF4McEdgetgzQHrcD3oD3oI7ge9QjoI7+DH4HvX4M2B62DNBHcI6+EdQjoGPh
F3wNz4R1COgZuB61hHcDe4Iv///A96/wZv8I6A96Bm4R3+EdAe9fBm/ge9f/DD/8LrhdYGwfwusGHBsGBh8MNhEv//4RJwYXgwiA
AAaGAYFmDYRmOwMmGonHh9eGrhJhANmBoVmaxdG6wumVo1CIQDEMMw4JzTEszJ8fjK0TjCYCzXTUv02Y12SMnCjGE4woLbMYyMGb
kJWGhAIZuBnrVgBJjkzU//PkZFsuGfUsUs7sAB3L6iQBlZgA6GSNBhBGFAA1MKJzGCYBGAACjGBgSFAhXMWVTFwM2s3MqVSsMCgG
MC402hQNM0JgEKNlMmChGFiQuYuGmbFZlQaZUlmgBphos1dkqGT/MmZC5KK8HuSivB6K5hROIgoSFxIzNcXF2Fkf9s5fUzRBbJ7V
389/H8VJJn/kphYkhimaPCwcKslEAGmQYEBwdBnwbBn+5XuX7luX7lwf6scGORB46BMgkr/JkMikiGT+GFgRWBJlM5jD5Rmi+NRj
3VoPciDvchyFYHI9yIO9yINg/3LU+p2vpMYwABok3V+xlW1XCuVbXSdF1aGi+gdajo/+Mf9HQ/QqxuXB/wf///////////q3RlnU
bjVHQ0H0P////////3SKEUhEAgaIRIMG8foMG+JQPAwbQYFImmBgDCIeOYRAvjQA61wZQI1455fkPL/BgPBgY55XUT5gwYoxNf8u
HT5/L/gYQ/8i5bLeW///+XJcnj2XJ3/xNPyEISP8XOP5CZ0vl/+cLh8v///j8P+Qnx+////////FzTI+S9NHoZcyYBMzFUBpMEYI
ssAjGDSDQYI4IxgCA0mCOCOYEwE5g0ACmCMCOYIwI5gTACmAUAWip5aYtIgU//PkZD4huZkaAO9oACArLgwB2mgABQFkVQgBRTlR
tRtFcxQsKnzjH0VFGk2UCk2UCwMuTZQKk6BFpK72nA4a0hK8KswjKiupwo0iuiso36KqnHqNhQUiv6jf+iq1VUnlgA1ZqzV1S+1d
q/tWUaRWCooxZ42Z4ILIr+o16jXqceo2px/++T4Pmzl8HzSNfD/98v9nXuQ5C1lPwc5HuS5K1oPg7/clyYMg/////4Mcpy3K9y3K
/4Ng74M+DP/4Pcr4Ng5yvg1yHLg74Mg//g9yXJchy4PcmDv///3K////+NRmioP+jN/8PagN+QKwLVCsAYACqdqjVlTKnap6pmrt
U9qjVv/2r+1dq0VQToVIrxV4J0KvFbFXFfioK3FeCc8VRVioK4J0K+K0VP4rRVgnIrCoKorxV8E5BOsE68VfFcV8VhVBOYrCqK0V
MVf4Jz+KorRU//4qfiuKn4qit+KorYrf/iqKyjGBQjNAg+8yuBMzmDEr5TSmUDZJi1mYsyG/zBv0yWEoCGJi7IbKYFgwApgZi/GY
GJiwsBi8xYXKzACGJixiBi0DFgESjFpkCC5aUCiybJaUCyzLyjYyitiBsQFYmwlmWLgeQZcsBsZadAsDYS0xsJaBZaZAsCF0Ciss
//PkZHogFXsEAHt6DiGKqfQAzJqsBCwGXFp0CzLFy0pYLAVgBsZly5aUCF02C0ybIFLFZYDLi0ybP///6jfhQ+Z4X6KyjaKvqNIr
f6janH////tW9q6pfat//7VVS++D4pGlyXyZ0XKSSSNfF8nz/////////4Ng34NTFWrBzk+5X///Bn//+5Tlf8GuT8GQfB3/B/wZ
//////BxllmWUebynKK6KyK6KiKynCjSnKnKnKKqKyjaK4ioi2ItiLiKiLCLiK8LhgjQi4ioXCCKCLwiQiIRoRIRgDdhEBGwjBEg
G5CJhHhGCOAbwBuhGwiAiQDdCJAN3/wHcA9giC6LwvxdF6Lv8ZhGhGo6CM46cZxGQif////CIAN4A3v//8E5BOZMQU1FMy4xMDCq
qqqqqqqqqqqqqqqqqjHqe2G9CZmZZmGZpyGP4YmTAymC4yAYlzGQFzGQZQMMKbIEBcwWBcxKGUx+GUxKBfwIC5WCxacDBaBQWAwX
mJQLpsGJYlAYyDM1TTWYmTDAFjGUZAKMoFOQ0ZGQyzUwwWGQwxGQxLDArDE2Es8mU2BY5bACMQMuTYApY2LA5bArLlpSwWMuWLSo
FGXLGXLAZeZZibBibBiBloFLGxYAZcWmTZAtAAeA//PkZKceDgDwBHdNlCCsFeQ0y9oAtgWgLAFkC1/FUE6FUVfBO4qRWBOcVuK4
r/8VoqRU/+KkVsVsVvFWCcYJwK3itFXBOv///4Rv4RP///As//4FjhHCNhEf+ER+ETADBgN/II+CpQOYbY2MA3hWFaEaEQAbwBvQ
LIFjwiAiQjcIkI3AN0IkIwBvQiMA3QjeAboBu4R/hEhGwiYRAR4vC8FoF0LTi/FwXPwLMC1gWQLcC3Asf+Kv///xV////COERCPC
NhE8C1wLAFgCzgAd/8Cx///wj//+ER//FTFb//xXTEFNRThzmThwoCtXzP4QTEEQDEAQSsgmQCD/+WCCVi3/8rIJYIJWQCsglZB/
ysgf5WQTX6+LC/ODL/ysWFYsMhkIsEE1AoTIShK1AZBIBYIPwZB/gyCDIODFgMWgxZhFZwYsCKyETQMNgZs0ETYMNYMNQYbAzRsD
NGgYaCJuETYRNAw1BhoDNmgM0aBhuBmjYGaNBE0BmzYMNQYbBhuBmjYRN4RNgZs2DDcGGgYbAzRrhFbwitgxZ+BrVnwYtCK3CK3g
axb4MW8GLf+EVsGLAZB/4RgBGDhGCEYP+DIGBwIHhGCDIIMgBGCDIHBkEDgQAOBA///4RgwjBCMCDIH4//PkZPsglgrYAHeUHjCb
8ZwA1SgARgYMg/gyD/hGAWNxXvK98I78GboMb+DN4R3BHcEd/Bm+DNwR3gzdCO8I7/Bk4IzwjOwZOgyf4MnwjOBm6Ed3CO/wju+D
N8Gb+B79//CO/wZugzcEd/8GToRnwZPBk4Iz8DnTgjOgyeDJ8DnTwjOA50+Ed/8Gbv/Bm7/hHdBm/4M3Azd4M3/Bm+Ed/4R3+DN8
GbsGboR34R3cI74M3QZuCO8GboR3/CO7ge/f/Bm4Gb+EdwM3fCO6Ed4R38GbwZuwjvCO8I7+DNwM3wjuTEFNRTMuMTAwqqqqqqqq
qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqpAGEn8FkXOn3AUfOnOf/AkVnznA45zgoFR46dOnPz4EinnAGFJ88cOHeKjv/504eAW
JwefE2A+IQ4QwGQGCCIQ+IIDxD4gBQAIGhIHg04eFZzis4Kud4rDp/nOdFXPnzx04KOKOeOfioU8/zh3ijnucPCs4e50UHT3FZ7n
D3PcDxUBfPHRWcOCoOikVfn+dOf/nTv4qFPP8+KTnFXPHRQKfzxwUnDh46K+KDp49zvO88K+KeKhQKzp08f/OCk4KT584ePnBWKj
h0+cO/8Vc4ApxJ/RoucP//PkRNYaEgz2WCTptDQ0GewASVKAOOHzh0Dj+Fio8d/O84KRSeOHQLO/gOdFHOnxSePnDhzis7/+dOnz
x0Uf8Dud4dFPOnjnFfFZznT/S6NP/9I6KTwKvPHTwrO8VnBXznFfPc4HTgo54+fOnBRxXzx38VCrng4cOcVc/zp4VnT/Oik4fA8V
nudP8/+KTvPnRQdOCrigV/n+dO//gWd/FYq54OnxQBPFXPHRUKfzxwUHTh46KABCoCTx7nA6c4CCgOirioVio4cAY9+cFBwUnz5w
8fOCgVnDh86c/4r50+dqTEFNRTMuMTAwqqqqqqqqqqqqqqqqqqqqEF1wutCPcIrA/8GfhHwZ8GcEfCP+DPwP+/4H3AzsGcEewZwM
/CPQZ2EeCPYR8I8EfwjwR/hHgP+hHwP+8D7/COwZrA9aBm4R0DNhHeDNAzQHvcI8EeCPYM4I/wZ4M/BnhHwZ/gzoH3+EfA/7A/4D
/wZ+Ee4M8D/uEfBn8D/sGfA//CPQZ2DOBnwj/wZ4R/gzoM+B/wH/YM6DPBnQZ4M8Gd/A+/BnBHoM6Efgz4H/BHwj0I9CPwj8I+DP
CPQZ4H/4R8D/gZ2DPCPBHsI8B98I/BnYM4Gf4H/hH8D/wj2EfINUgYngxAig//PkZOcb2grcBEpy0DT8FcAylOWIMX8IoBqsIqEU
+DF4H/BHwP/A+78GKEVgxQiuBqgMTCKfCKhFQZ0Gdgf/wj2DNgzQHvfgzf4R3COwjvgzUD1vBmuDN8I7hHYM1Bm+DNBHeDPBnwj8
GfhHsGdgzgZwM/wj8GLCKBFcDVeEUCKwioRTCKgxQYgMTCKwYuBqgMUIoDE+DF4MQGLA1QDRcGKDFBiYMUDRANECKYR4I8EfwZ0G
dCP+DPwZ4R6DOCPhHgZwM8I9gzwj4R8D/sGKEVCKfwikGJgxMGLgap8IoBolTEFNRTMuMTAwVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VSCLCLQZPC6wMvBlBlhGgcoHZwjAZYRgHIDIDLgy8I3wjAZcIwDlwuuF1ww0MMGGC68MMEb8DkwjQZQZ+EfA+8GfhHgZ2B/4YYLr
QbB4XXC6/C60MPC6wXWC6+EZgdoMgMmEYDKDJwjIRmDJCNBkA7eB24RoRvgycDt4MgHZwZQOyEaDKB2cGX4MmEZCMBkCMBk4RgMk
I0GThGAdgMsI2B24MoRgRuB2gyYRgMoHaEYDIDIB2gyBGBGgdgHaDJBlBlBlBkCMA5YRkGUGTA5YRsI0DlA5AZYMgRvgyhGYMoHL
//PkZOAdBgTgBEZRwDDsCczUhKGQgcgRgMuDKDJv9aqVgawiBF8IkIgGkDEIsGARQNYMMGIMQiBECLgYBEBjAw/CLBhgw/gwBiBr
+DDwjPhGAZIRiEZwZHhGOEYwZIMj8GRBkAyAjIRkGRgyAOJCMYMn8GTBkYHEwjARjgczwjMGTA4gGSDJ4MgIz4MmDIwZMIwEZgyA
jIRYGgMAYwicGP8Iv4RMIsGAMQihEBgEUGIMeESDEGEDCDCDEGIRAMQigYAxwYgxBgDCBgDEIgRAY/BgDHBgEQGIRIMANAicDGDF
TEFNRTMuMTAwVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVS0+Pc
ZbQ3v9ntlkJJlDAdIAHDBayD3H/h9IFpgiQQWPISmZhA9YAFhwAaFg5IIB0ggWsgSCD1xeweimYiTMRCxA8AGhYIGAZyBmW32Ptt
ltlsgY6ZhpMQGAZELEKJnIH7f7e6QPUAzggWHAEhZaZj7H/g/SB02ChKCYhE4gMis4YJ1jZAqbKMk5xyBPUC5oQIRWdE5AeFbRBE
nZFaIUFzYUJQTKhsQHgusSEb0cHN1k6+XsL/nT1I//PkRLgZLhSgBhjJnq6EEgI8MkV8o0mCOQoSMI1mF5MLso6dMIHkAVyqm3Pp
SzkuSvFrUtB7bD0v/yT2UUX0e6koIx7R/7I7ACv/wAYyZkErmHh2dDI7OoAln9FWLnAio1wRqHBL5cwRONyQABhQygELGA8EQkQE
wdCAuNCIdnRUCc8BkPwUJjQsPQgZmWnZZsaBLJksx0EoC46cRzHZluPCwEk2bQWP/rT//gdFBg1xTxT+cMGuKeKYK4FmmoHT3FV5
+cE2+5iqdFTM//A+Zn4FRMM8Mc4k8COAxL+4D1EqTEFNRTMuMTAwqqqqqqqqqqoWnanyrlsrz2p0TVAI8JBg4BMCRQ4FQJPLftpp
SRqgUgFCVEixoMUOBTBwKQCgVMJKWCmBQKgRMSNjZbadRzqJHhIlABAY0GTCTlVuU+VL5T5VonRRsEi0SSZItEkmRKSN2f5WhSNE
RsMnBMFTAqOtK41eS/lNCoTEJgVFyYqZFSMlLPQquRJsol2VoNKpNEKAVB8mEI6AxsEWBU2KkYZOCYBRIAIbDQhEoDE4ZODwVXJV
psynkkmlYS9WyVPCouJREThkPGREfFKjSFRpZslWehSeqHJgbGKZeaiUHJBJBbNTKGJccwuXo+6fHJeO//PkRO4adhyQAhjJjjlk
GawAYNklC0SSogk0rJ3MZahQdSaWWWHmrblWkqEw/2wPurkrbl4LurmWHTJDUE4qrC0SUNRG7/PLUyE2w24fMxGRKL5YHYQROLY6
jkXEFbNrurkOMxKRuOo5EsfQSE4tlkyQ3Ht7c/vdXFUhFQjCSXjM1Jw4kIgGahUtz1qZh5aw+pXHJWLx2oLRiXj8miEQjM1PlsF8
1lpKkXoj4xLyRGtavXHlsLjy1h5bR46SnCCYpl6k6cMi6sLRJLiCJJdPC0Ypl6lczd1ptx6rUN0UxVFVTEFNRTMuMTAwVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVV]]
    local function decode(text)
        local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local out, buffer, bits = {}, 0, 0
        for char in text:gmatch("[%w%+/]") do
            buffer = buffer * 64 + alphabet:find(char, 1, true) - 1
            bits = bits + 6
            if bits >= 8 then
                bits = bits - 8
                table.insert(out, string.char(math.floor(buffer / 2 ^ bits)))
                buffer = buffer % 2 ^ bits
            end
        end
        return table.concat(out)
    end
    sound.SoundId = "rbxasset://sounds/clickfast.wav"
    sound.Volume = 0.5
    local ok, err = pcall(function()
        writefile("LunarisClick.mp3", decode(DATA))
        sound.SoundId = getcustomasset("LunarisClick.mp3")
    end)
    if not ok then warn("[Lunaris] click sound: " .. tostring(err)) end
    local audio = game:GetService("SoundService")

    function Library.PlayClick()
        pcall(function() audio:PlayLocalSound(sound) end)
    end

    local hooked = setmetatable({}, { __mode = "k" })
    local function hook(object)
        if not object:IsA("GuiButton") or hooked[object] then return end
        hooked[object] = true
        Library:GiveSignal(object.Activated:Connect(function()
            -- fundos de janela tambem sao botoes: esses ficam mudos
            local size = object.AbsoluteSize
            if size.X > 150 and size.Y > 80 then return end
            Library.PlayClick()
        end))
    end

    local CreateWindowBeforeSound = Library.CreateWindow
    Library.CreateWindow = function(self, WindowInfo)
        local Window = CreateWindowBeforeSound(self, WindowInfo)
        local gui = Library.ScreenGui
        if gui and not Library.ClickSoundStarted then
            Library.ClickSoundStarted = true
            for _, object in ipairs(gui:GetDescendants()) do hook(object) end
            Library:GiveSignal(gui.DescendantAdded:Connect(hook))
        end
        return Window
    end
end

return Library
