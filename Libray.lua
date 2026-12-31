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
        BackgroundColor = Color3.fromHex("0E0E10"),
        SidebarColor    = Color3.fromHex("131316"),
        MainColor       = Color3.fromHex("1A1A1F"),
        HoverColor      = Color3.fromHex("2A2A32"),
        SelectedColor   = Color3.fromHex("32323C"),
        OutlineColor    = Color3.fromHex("3A3A44"),
        AccentColor     = Color3.fromHex("FF3737"),
        FontColor       = Color3.fromHex("FFFFFF"),
        SecondaryColor  = Color3.fromHex("A6A6B0"),
        DisabledColor   = Color3.fromHex("5E5E68"),
        OnAccentColor   = Color3.fromHex("FFFFFF"),
        GlassTransparency = 0.10,
        Mono = Font.fromEnum(Enum.Font.RobotoMono),
        Font = Font.fromEnum(Enum.Font.BuilderSans),
        BackgroundImage = "",
    },
}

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

-- ============================================================
-- HOLOGRAMMA: uma pessoa que te segue voando e conversa (tecla F)
// ============================================================
function Library._InstallHologram(ScreenGui, getColor)
    local rng = Random.new()
    local player = Library.LocalPlayer
    local rgb = Color3.fromRGB
    local WHITE = Color3.new(1, 1, 1)

    local model, highlight = nil, nil
    local parts = {}
    local position, stayAt = nil, nil
    local yaw, clock, waveUntil, danceUntil, sayUntil = 0, 0, 0, 0, 0

    local function make(class, props, parent)
        local object = Instance.new(class)
        for key, value in props do
            object[key] = value
        end
        object.Parent = parent
        return object
    end
    local function gui(class, props)
        local object = make(class, props, ScreenGui)
        make("UICorner", { CornerRadius = UDim.new(0, 8) }, object)
        return object
    end

    -- ---------- balao, aviso [F] e janela de conversa ----------
    local bubble = gui("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(220, 46), Visible = false,
        BackgroundColor3 = rgb(15, 25, 45), BackgroundTransparency = 0.15, BorderSizePixel = 0,
        TextColor3 = rgb(200, 245, 255), TextSize = 14, TextWrapped = true, Text = "",
        Font = Enum.Font.GothamBold, ZIndex = 865,
    })
    local prompt = gui("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(100, 30), Visible = false,
        BackgroundColor3 = rgb(15, 25, 45), BorderSizePixel = 0, TextColor3 = WHITE,
        TextSize = 14, Text = "[F] Falar", Font = Enum.Font.GothamBold, ZIndex = 864,
    })
    local chat = gui("Frame", {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -90),
        Size = UDim2.fromOffset(320, 188), Visible = false, Active = true,
        BackgroundColor3 = rgb(15, 25, 45), BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 875,
    })
    local function chatButton(text, x, y, w)
        local button = make("TextButton", {
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 30), Text = text,
            BackgroundColor3 = rgb(35, 65, 100), BorderSizePixel = 0, TextColor3 = WHITE,
            TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 876,
        }, chat)
        make("UICorner", { CornerRadius = UDim.new(0, 7) }, button)
        return button
    end

    local function say(text, duration)
        bubble.Text = text
        sayUntil = clock + (duration or 4)
    end

    local jokes = {
        "Por que o livro de matemática ficou triste? Tinha muitos problemas.",
        "O que o zero disse pro oito? Belo cinto!",
        "Por que o computador foi ao médico? Pegou um vírus.",
    }

    local follow -- botao que alterna seguir/ficar
    local function setStay(stay)
        stayAt = if stay then position else nil
        follow.Text = if stay then "Me segue" else "Fica aqui"
        say(if stay then "Beleza, fico te esperando aqui." else "Tô indo atrás de você!")
    end

    -- respostas simples por palavra-chave (nao e uma IA)
    local function answer(message)
        local text = string.lower(message)
        local function has(...)
            for _, word in { ... } do
                if string.find(text, word, 1, true) then return true end
            end
            return false
        end
        if has("piada") then
            say(jokes[rng:NextInteger(1, #jokes)], 6)
        elseif has("hora") then
            say("Agora são " .. os.date("%H:%M") .. ".")
        elseif has("danç", "danc") then
            danceUntil = clock + 5
            say("Olha esse passo!")
        elseif has("fica", "espera", "para") then
            setStay(true)
        elseif has("segue", "vem") then
            setStay(false)
        elseif has("nome", "quem") then
            say("Sou o holograma do Basalt, seu parceiro.")
        elseif has("menu", "hub") then
            say("Pronto!")
            Library:Toggle()
        elseif has("tchau", "flw", "falou") then
            say("Até mais!", 2)
            chat.Visible = false
        elseif has("oi", "ola", "olá", "eae", "salve") then
            waveUntil = clock + 3
            say("Oi, " .. player.DisplayName .. "! Tudo certo?")
        else
            say("Não entendi. Tenta: piada, horas, dança, fica, segue ou menu.", 5)
        end
    end

    local box = make("TextBox", {
        Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(260, 32), Text = "",
        PlaceholderText = "Fala comigo... (Enter envia)", ClearTextOnFocus = false,
        BackgroundColor3 = rgb(25, 40, 65), BorderSizePixel = 0, TextColor3 = WHITE,
        TextSize = 13, Font = Enum.Font.Gotham, ZIndex = 876,
    }, chat)
    make("UICorner", { CornerRadius = UDim.new(0, 7) }, box)

    local close = chatButton("X", 278, 11, 32)
    close.Modal = true -- libera o mouse enquanto a conversa esta aberta
    local hello = chatButton("Oi!", 10, 52, 145)
    local joke = chatButton("Conta uma piada", 165, 52, 145)
    local hours = chatButton("Que horas são?", 10, 90, 145)
    local dance = chatButton("Dança", 165, 90, 145)
    follow = chatButton("Fica aqui", 10, 128, 145)
    local menu = chatButton("Abre o menu", 165, 128, 145)

    for button, message in { [hello] = "oi", [joke] = "piada", [hours] = "hora", [dance] = "dança", [menu] = "menu" } do
        Library:GiveSignal(button.Activated:Connect(function() answer(message) end))
    end
    Library:GiveSignal(follow.Activated:Connect(function() setStay(stayAt == nil) end))
    Library:GiveSignal(close.Activated:Connect(function() chat.Visible = false end))
    Library:GiveSignal(box.FocusLost:Connect(function(enter)
        if enter and box.Text ~= "" then
            answer(box.Text)
            box.Text = ""
        end
    end))

    local function talk()
        chat.Visible = not chat.Visible
        if chat.Visible then
            waveUntil = clock + 2
            say("Oi! Pode falar.")
        end
    end
    Library:GiveSignal(prompt.Activated:Connect(talk))
    Library:GiveSignal(UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode ~= (Library.TeclaHolograma or Enum.KeyCode.F) or UserInputService:GetFocusedTextBox() then return end
        if model and (prompt.Visible or chat.Visible) then talk() end
    end))

    -- ---------- textbox animado com transparencia e efeito glow ----------
    -- Adicionado: efeito de glow usando UIStroke com cor animada
    local textBoxStroke = New("UIStroke", {
        Color = Color3.new(0, 200, 255),
        Thickness = 2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, box)
    table.insert(Library.Corners, New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius),
        Parent = box,
    }))

    -- Animação de fade-in do textbox
    TweenService:Create(box, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.75,
    }):Play()

    -- Efeito de pulsação no contorno
    local pulseConn
    pulseConn = TweenService:Create(textBoxStroke, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
        Color = Color3.new(0, 255, 255),
    }):Play()
    pulseConn.Completed:Connect(function()
        pulseConn:Reset()
        pulseConn = TweenService:Create(textBoxStroke, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Color = Color3.new(0, 200, 255),
        }):Play()
    end)

    -- ---------- holograma de avatar ----------
    -- cor e falha de holograma
    local color = getColor():Lerp(rgb(80, 220, 255), 0.55)
    local flicker = if rng:NextNumber() < 0.02 then 0.25 else 0
    local function updateHologramColor()
        local color = getColor():Lerp(rgb(80, 220, 255), 0.55)
        local flicker = if rng:NextNumber() < 0.02 then 0.25 else 0
        for name, object in parts do
            if name ~= "eyeL" and name ~= "eyeR" and name ~= "mouth" then
                object.Color = color
                object.LocalTransparencyModifier = flicker
            end
        end
        highlight.OutlineColor = color:Lerp(WHITE, 0.4)
    end

    local function getColor()
        if style.cor == "Arco-iris" then return Color3.fromHSV((os.clock() * 0.12) % 1, 0.75, 0.9) end
        return find(COLORS, style.cor)[2]
    end

    local function say(text, duration)
        bubble.Text = text
        sayUntil = clock + (duration or 4)
    end

    local jokes = {
        "Por que o livro de matemática ficou triste? Tinha muitos problemas.",
        "O que o zero disse pro oito? Belo cinto!",
        "Por que o computador foi ao médico? Pegou um vírus.",
    }

    local follow -- botao que alterna seguir/ficar
    local function setStay(stay)
        stayAt = if stay then position else nil
        follow.Text = if stay then "Me segue" else "Fica aqui"
        say(if stay then "Beleza, fico te esperando aqui." else "Tô indo atrás de você!")
    end

    -- respostas simples por palavra-chave (nao e uma IA)
    local function answer(message)
        local text = string.lower(message)
        local function has(...)
            for _, word in { ... } do
                if string.find(text, word, 1, true) then return true end
            end
            return false
        end
        if has("piada") then
            say(jokes[rng:NextInteger(1, #jokes)], 6)
        elseif has("hora") then
            say("Agora são " .. os.date("%H:%M") .. ".")
        elseif has("danç", "danc") then
            danceUntil = clock + 5
            say("Olha esse passo!")
        elseif has("fica", "espera", "para") then
            setStay(true)
        elseif has("segue", "vem") then
            setStay(false)
        elseif has("nome", "quem") then
            say("Sou o holograma do Basalt, seu parceiro.")
        elseif has("menu", "hub") then
            say("Pronto!")
            Library:Toggle()
        elseif has("tchau", "flw", "falou") then
            say("Até mais!", 2)
            chat.Visible = false
        elseif has("oi", "ola", "olá", "eae", "salve") then
            waveUntil = clock + 3
            say("Oi, " .. player.DisplayName .. "! Tudo certo?")
        else
            say("Não entendi. Tenta: piada, horas, dança, fica, segue ou menu.", 5)
        end
    end

    local box = make("TextBox", {
        Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(260, 32), Text = "",
        PlaceholderText = "Fala comigo... (Enter envia)", ClearTextOnFocus = false,
        BackgroundColor3 = rgb(25, 40, 65), BorderSizePixel = 0, TextColor3 = WHITE,
        TextSize = 13, Font = Enum.Font.Gotham, ZIndex = 876,
    }, chat)
    make("UICorner", { CornerRadius = UDim.new(0, 7) }, box)

    local close = chatButton("X", 278, 11, 32)
    close.Modal = true -- libera o mouse enquanto a conversa esta aberta
    local hello = chatButton("Oi!", 10, 52, 145)
    local joke = chatButton("Conta uma piada", 165, 52, 145)
    local hours = chatButton("Que horas são?", 10, 90, 145)
    local dance = chatButton("Dança", 165, 90, 145)
    follow = chatButton("Fica aqui", 10, 128, 145)
    local menu = chatButton("Abre o menu", 165, 128, 145)

    for button, message in { [hello] = "oi", [joke] = "piada", [hours] = "hora", [dance] = "dança", [menu] = "menu" } do
        Library:GiveSignal(button.Activated:Connect(function() answer(message) end))
    end
    Library:GiveSignal(follow.Activated:Connect(function() setStay(stayAt == nil) end))
    Library:GiveSignal(close.Activated:Connect(function() chat.Visible = false end))
    Library:GiveSignal(box.FocusLost:Connect(function(enter)
        if enter and box.Text ~= "" then
            answer(box.Text)
            box.Text = ""
        end
    end))

    local function talk()
        chat.Visible = not chat.Visible
        if chat.Visible then
            waveUntil = clock + 2
            say("Oi! Pode falar.")
        end
    end
    Library:GiveSignal(prompt.Activated:Connect(talk))
    Library:GiveSignal(UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode ~= (Library.TeclaHolograma or Enum.KeyCode.F) or UserInputService:GetFocusedTextBox() then return end
        if model and (prompt.Visible or chat.Visible) then talk() end
    end))

    -- ---------- corpo ----------
    local function part(name, size, shape, transparency)
        local object = make("Part", {
            Name = name, Size = size, Anchored = true, CanCollide = false, CanQuery = false,
            CanTouch = false, CastShadow = false, Material = Enum.Material.Neon,
            Transparency = transparency or 0.5,
        }, model)
        if shape then object.Shape = shape end
        parts[name] = object
        return object
    end

    local function destroy()
        if model then model:Destroy() end
        if highlight then highlight:Destroy() end
        model, highlight, position, stayAt = nil, nil, nil, nil
        parts = {}
        bubble.Visible, prompt.Visible, chat.Visible = false, false, false
    end

    local function build()
        model = make("Model", { Name = "BasaltHologram" }, workspace.CurrentCamera)
        part("torso", Vector3.new(1.7, 1.9, 0.9))
        part("head", Vector3.new(1.4, 1.4, 1.4), Enum.PartType.Ball, 0.4)
        for _, name in { "armL", "armR" } do part(name, Vector3.new(0.6, 1.9, 0.6)) end
        for _, name in { "legL", "legR" } do part(name, Vector3.new(0.7, 1.8, 0.7), nil, 0.6) end
        for _, name in { "eyeL", "eyeR" } do part(name, Vector3.new(0.18, 0.26, 0.1), nil, 0).Color = WHITE end
        part("mouth", Vector3.new(0.5, 0.08, 0.1), nil, 0).Color = WHITE
        part("ring", Vector3.new(0.08, 2.6, 2.6), Enum.PartType.Cylinder, 0.65)
        part("scan", Vector3.new(0.04, 2.8, 2.8), Enum.PartType.Cylinder, 0.85)
        highlight = make("Highlight", { Adornee = model, FillTransparency = 1,
            DepthMode = Enum.HighlightDepthMode.Occluded }, model)
        follow.Text = "Fica aqui"
        say("Modo holograma ligado! Chega perto e aperta F.", 5)
    end

    -- ---------- voo e animacao ----------
    Library:GiveSignal(RunService.RenderStepped:Connect(function(dt)
        if not model or Library.Unloaded then return end
        if not model.Parent then -- o jogo apagou: recria
            destroy()
            build()
        end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        clock += dt

        local goal = stayAt or (root.CFrame * CFrame.new(3.5, 1.8, 3.5)).Position
        if not position or (not stayAt and (goal - position).Magnitude > 120) then position = goal end
        local move = (goal - position) * (1 - math.exp(-dt * 3.5))
        position += move
        local speed = move.Magnitude / math.max(dt, 1 / 240)

        local look = if speed > 4 then move else root.Position - position
        if Vector3.new(look.X, 0, look.Z).Magnitude > 0.01 then
            local target = math.atan2(-look.X, -look.Z)
            yaw += math.atan2(math.sin(target - yaw), math.cos(target - yaw)) * math.min(1, dt * 8)
        end

        local dancing = clock < danceUntil
        local lean = math.clamp(speed / 40, 0, 1) * 0.7 -- inclina quando voa rapido
        local base = CFrame.new(position + Vector3.new(0, math.sin(clock * 2.2) * 0.35, 0))
            * CFrame.Angles(0, yaw + (if dancing then clock * 7 else 0), 0)
            * CFrame.Angles(-lean, 0, if dancing then math.sin(clock * 9) * 0.25 else 0)

        local function arm(side, angleX, angleZ)
            return base * CFrame.new(side * 1.2, 0.8, 0) * CFrame.Angles(angleX, 0, side * angleZ)
                * CFrame.new(0, -0.8, 0)
        end
        local rightX, rightZ, leftZ = -lean * 0.8, 0.15, 0.15
        if clock < waveUntil then rightZ = 2.5 + math.sin(clock * 10) * 0.35 end
        if dancing then rightZ, leftZ = 1.8 + math.sin(clock * 9), 1.8 - math.sin(clock * 9) end

        parts.torso.CFrame = base
        parts.head.CFrame = base * CFrame.new(0, 1.7, 0)
        parts.armL.CFrame = arm(-1, -lean * 0.8, leftZ)
        parts.armR.CFrame = arm(1, rightX, rightZ)
        parts.legL.CFrame = base * CFrame.new(-0.42, -1.85, 0.1) * CFrame.Angles(-0.15 - math.sin(clock * 2) * 0.08, 0, 0)
        parts.legR.CFrame = base * CFrame.new(0.42, -1.85, 0.1) * CFrame.Angles(-0.3 + math.sin(clock * 2) * 0.08, 0, 0)
        parts.eyeL.CFrame = base * CFrame.new(-0.24, 1.82, -0.7)
        parts.eyeR.CFrame = base * CFrame.new(0.24, 1.82, -0.7)
        parts.mouth.CFrame = base * CFrame.new(0, 1.42, -0.66)
        local talking = clock < sayUntil
        parts.mouth.Size = Vector3.new(0.45, if talking then 0.08 + math.abs(math.sin(clock * 14)) * 0.18 else 0.08, 0.1)
        local flat = CFrame.Angles(0, 0, math.pi / 2)
        parts.ring.CFrame = base * CFrame.new(0, -3.3, 0) * flat
        parts.scan.CFrame = base * CFrame.new(0, -0.6 + math.sin(clock * 1.7) * 2.6, 0) * flat

        -- cor e falha de holograma
        updateHologramColor()

        -- balao e aviso acompanham a cabeca na tela
        local camera = workspace.CurrentCamera
        local point, visible = camera:WorldToScreenPoint(parts.head.Position + Vector3.new(0, 1.4, 0))
        bubble.Visible = visible and talking
        bubble.Position = UDim2.fromOffset(point.X, point.Y)
        prompt.Visible = visible and not chat.Visible and (root.Position - position).Magnitude < 14
        prompt.Position = UDim2.fromOffset(point.X, point.Y + 26 + (if talking then 8 else 0))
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
-- CONFIGURACOES DO MASCOTE (com painel animado e semi-transparente)
// ============================================================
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

    local function getHat(p, id)
        if style.chapeu == "Auto" and id then
            return make("Part", {
                Name = "Hat", Size = Vector3.new(0, 0, 0), CanCollide = false, CanQuery = false,
                Anchored = true, Transparency = 1,
            }, p)
        end
        return nil
    end

    -- ---------- abaixo do rosto (y < 45) ----------
    local function belowFace(p)
        local below = {}
        for _, data in CLOTHES do
            if data[2] then
                table.insert(below, { data[1], data[2](p) })
            else
                table.insert(below, { data[1], nil })
            end
        end
        for _, data in GLASSES do
            if data[2] then
                table.insert(below, { data[1], data[2](p) })
            else
                table.insert(below, { data[1], nil })
            end
        end
        if style.chapeu ~= "Auto" then
            table.insert(below, { "Chapeu", getHat(p) })
        end
        table.insert(below, { "Extra", nil })
        return below
    end

    -- ---------- janela de configuracoes (painel animado e semi-transparente) ----------
    local panel = make("Frame", {
        Name = "MascotSettings", Size = UDim2.fromOffset(250, 340), Visible = false, Active = true,
        BackgroundColor3 = rgb(22, 24, 36), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 880,
    }, ScreenGui)
    -- Animacao de fade-in ao abrir
    panel.Size = UDim2.fromOffset(250, 0)
    TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(250, 340),
    }):Play()
    round(panel, UDim.new(0, 12))
    make("UIStroke", { Thickness = 2, Color = rgb(122, 163, 255), Transparency = 0.5 }, panel)

    local header = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "  ⚙️ Meu mascote",
        TextColor3 = WHITE, TextSize = 15, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 881,
    }, panel)
    Library:MakeDraggable(panel, header, true)

    local function button(parent, label, z)
        local object = make("TextButton", {
            Text = label, TextColor3 = WHITE, TextSize = 12, Font = Enum.Font.GothamBold,
            BackgroundColor3 = rgb(40, 44, 64), BorderSizePixel = 0, ZIndex = z or 883,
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
    end))
