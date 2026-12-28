--[[
    ChromaUI - Roblox Luau UI Library
    Owner: Nvrmorrow
    Developers: LTRSD3, WermdDevs

    Original UI implementation. Single-file distribution.
    Usage:
        local ChromaUI = loadstring(game:HttpGet("YOUR_RAW_URL"))()
        local Window = ChromaUI:CreateWindow({ Title = "ChromaUI", Theme = "Chroma" })
        local Tab = Window:CreateTab({ Name = "Main", Icon = "◆" })
        Tab:CreateButton({ Name = "Example", Callback = function() print("Hello") end })

    Notes:
    - Config file operations use executor file APIs when available.
    - Roblox experience scripts cannot write arbitrary local files.
    - Auto Save is intentionally always enabled.
]]

local ChromaUI = {}
ChromaUI.__index = ChromaUI

ChromaUI.Version = "1.0.0"
ChromaUI.Owner = "Nvrmorrow"
ChromaUI.Developers = { "LTRSD3", "WermdDevs" }

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        pcall(function() object[property] = value end)
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or Color3.fromRGB(65, 68, 82),
        Transparency = transparency or 0,
        Thickness = thickness or 1
    }, parent)
end

local function padding(parent, left, right, top, bottom)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0)
    }, parent)
end

local function tween(object, duration, properties, style)
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local function safeCallback(callback, ...)
    if type(callback) ~= "function" then return end
    task.spawn(function()
        local ok, err = pcall(callback, ...)
        if not ok then warn("[ChromaUI] Callback error:", err) end
    end)
end

local Themes = {
    Chroma = { Accent = Color3.fromRGB(153, 111, 255), Accent2 = Color3.fromRGB(68, 202, 255), Background = Color3.fromRGB(17, 18, 25), Sidebar = Color3.fromRGB(21, 22, 31), Surface = Color3.fromRGB(27, 29, 40), Surface2 = Color3.fromRGB(34, 36, 49), Text = Color3.fromRGB(245, 245, 250), Muted = Color3.fromRGB(150, 153, 170) },
    Carmersim = { Accent = Color3.fromRGB(220, 45, 67), Accent2 = Color3.fromRGB(255, 105, 105) },
    Vinho = { Accent = Color3.fromRGB(125, 35, 67), Accent2 = Color3.fromRGB(190, 70, 105) },
    Rose = { Accent = Color3.fromRGB(238, 115, 165), Accent2 = Color3.fromRGB(255, 175, 205) },
    Black = { Accent = Color3.fromRGB(115, 120, 135), Accent2 = Color3.fromRGB(170, 175, 190), Background = Color3.fromRGB(10, 10, 12), Sidebar = Color3.fromRGB(15, 15, 18), Surface = Color3.fromRGB(23, 23, 27), Surface2 = Color3.fromRGB(31, 31, 36) },
    Gray = { Accent = Color3.fromRGB(135, 145, 160), Accent2 = Color3.fromRGB(190, 195, 205) },
    White = { Accent = Color3.fromRGB(90, 115, 160), Accent2 = Color3.fromRGB(125, 155, 210), Background = Color3.fromRGB(225, 228, 235), Sidebar = Color3.fromRGB(215, 219, 228), Surface = Color3.fromRGB(242, 243, 247), Surface2 = Color3.fromRGB(232, 234, 241), Text = Color3.fromRGB(30, 32, 42), Muted = Color3.fromRGB(95, 100, 115) },
    Lunar = { Accent = Color3.fromRGB(125, 145, 220), Accent2 = Color3.fromRGB(170, 185, 255) },
    Moonlight = { Accent = Color3.fromRGB(105, 170, 220), Accent2 = Color3.fromRGB(165, 215, 255) },
    Vulcan = { Accent = Color3.fromRGB(230, 105, 55), Accent2 = Color3.fromRGB(255, 165, 85) },
    Yellow = { Accent = Color3.fromRGB(225, 185, 55), Accent2 = Color3.fromRGB(255, 225, 105) },
    Sunshine = { Accent = Color3.fromRGB(255, 170, 45), Accent2 = Color3.fromRGB(255, 220, 105) }
}

local TextColors = {
    Color3.fromRGB(245,245,250), Color3.fromRGB(255,255,255), Color3.fromRGB(255,95,95),
    Color3.fromRGB(255,145,75), Color3.fromRGB(255,205,75), Color3.fromRGB(190,235,90),
    Color3.fromRGB(95,220,135), Color3.fromRGB(65,210,190), Color3.fromRGB(75,190,255),
    Color3.fromRGB(90,140,255), Color3.fromRGB(130,110,255), Color3.fromRGB(185,105,255),
    Color3.fromRGB(235,105,220), Color3.fromRGB(255,135,180), Color3.fromRGB(190,195,210),
    Color3.fromRGB(145,150,165), Color3.fromRGB(110,115,130), Color3.fromRGB(70,75,90),
    Color3.fromRGB(255,230,190), Color3.fromRGB(180,235,255), Color3.fromRGB(190,255,210)
}

local Fonts = {
    "Gotham", "GothamMedium", "GothamBold", "GothamBlack", "SourceSans", "SourceSansBold",
    "Arial", "ArialBold", "Code", "Roboto", "RobotoMono", "Ubuntu", "TitilliumWeb",
    "FredokaOne", "Bodoni", "SciFi"
}

local Languages = {
    "English", "Português", "Español", "Français", "Deutsch", "Italiano", "日本語",
    "한국어", "简体中文", "繁體中文", "Русский", "Türkçe", "Polski", "العربية"
}

local function merge(base, extra)
    local result = {}
    for key, value in pairs(base) do result[key] = value end
    for key, value in pairs(extra or {}) do result[key] = value end
    return result
end

function ChromaUI:Notify(options)
    options = options or {}
    local title = options.Title or "ChromaUI"
    local message = options.Content or options.Description or "Notification"
    local duration = tonumber(options.Duration) or self.Settings.NotificationTime or 4
    local frame = create("Frame", {
        Name = "Notification",
        BackgroundColor3 = self.Theme.Surface,
        BackgroundTransparency = 0.04,
        Size = UDim2.fromOffset(285, 82),
        Position = UDim2.new(1, 310, 1, -105),
        AnchorPoint = Vector2.new(1, 1),
        BorderSizePixel = 0
    }, self.NotificationHolder)
    corner(frame, 10)
    stroke(frame, self.Theme.Accent, 0.35, 1)
    local bar = create("Frame", { BackgroundColor3 = self.Theme.Accent, Size = UDim2.new(0, 3, 1, -18), Position = UDim2.fromOffset(9, 9), BorderSizePixel = 0 }, frame)
    corner(bar, 3)
    create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 10), Size = UDim2.new(1, -32, 0, 22), Font = Enum.Font.GothamBold, Text = title, TextSize = 13, TextColor3 = self.Theme.Text, TextXAlignment = Enum.TextXAlignment.Left }, frame)
    create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 34), Size = UDim2.new(1, -32, 0, 36), Font = Enum.Font.Gotham, Text = message, TextSize = 11, TextWrapped = true, TextColor3 = self.Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, frame)
    tween(frame, 0.35, { Position = UDim2.new(1, -14, 1, -14) })
    task.delay(math.max(1, duration), function()
        if frame and frame.Parent then
            tween(frame, 0.25, { Position = UDim2.new(1, 310, 1, -105), BackgroundTransparency = 1 })
            task.wait(0.28)
            frame:Destroy()
        end
    end)
end

function ChromaUI:SetTheme(name)
    local selected = Themes[name]
    if not selected then return false end
    self.ThemeName = name
    self.Theme = merge(self.BaseTheme, selected)
    self:RefreshTheme()
    return true
end

function ChromaUI:RefreshTheme()
    if not self.Gui then return end
    self.Main.BackgroundColor3 = self.Theme.Background
    self.Sidebar.BackgroundColor3 = self.Theme.Sidebar
    self.Header.BackgroundColor3 = self.Theme.Background
    self.TitleLabel.TextColor3 = self.Theme.Text
    self.SubtitleLabel.TextColor3 = self.Theme.Muted
    self.AccentLine.BackgroundColor3 = self.Theme.Accent
    for _, item in ipairs(self.ThemeObjects) do
        if item.Object and item.Object.Parent then
            pcall(function() item.Object[item.Property] = self.Theme[item.Key] end)
        end
    end
    for _, tab in ipairs(self.Tabs) do
        tab:Refresh()
    end
end

function ChromaUI:SetTextColor(color)
    if typeof(color) ~= "Color3" then return end
    self.Settings.TextColor = color
    self.TitleLabel.TextColor3 = color
    for _, object in ipairs(self.TextObjects) do
        if object and object.Parent then object.TextColor3 = color end
    end
end

function ChromaUI:SetFont(fontName)
    local font = Enum.Font[fontName]
    if not font then return false end
    self.Settings.Font = fontName
    for _, object in ipairs(self.TextObjects) do
        if object and object.Parent then object.Font = font end
    end
    return true
end

function ChromaUI:SetScale(sizeName)
    local scales = { Default = 1, Medium = 0.92, Big = 1.08, Large = 1.17, Huge = 1.28 }
    local scale = scales[sizeName]
    if not scale then return false end
    self.Settings.Size = sizeName
    tween(self.UIScale, 0.2, { Scale = scale })
    return true
end

function ChromaUI:SetTransparency(value)
    value = math.clamp(tonumber(value) or 0.04, 0, 0.72)
    self.Settings.Transparency = value
    self.Main.BackgroundTransparency = value
    self.Sidebar.BackgroundTransparency = math.min(value, 0.18)
    for _, surface in ipairs(self.SurfaceObjects) do
        if surface and surface.Parent then surface.BackgroundTransparency = math.min(value, 0.35) end
    end
end

function ChromaUI:CreateWindow(options)
    options = options or {}
    self.Settings = {
        NotificationTime = 4, TextSize = 13, Font = "Gotham", Size = "Default",
        Transparency = 0.04, Language = "English", TextColor = Color3.fromRGB(245,245,250),
        AutoSave = true, Theme = options.Theme or "Chroma"
    }
    self.ThemeName = options.Theme or "Chroma"
    self.BaseTheme = Themes.Chroma
    self.Theme = merge(self.BaseTheme, Themes[self.ThemeName] or {})
    self.Tabs, self.ThemeObjects, self.TextObjects, self.SurfaceObjects = {}, {}, {}, {}
    self.CurrentTab = nil
    self.Unloaded = false

    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local old = playerGui:FindFirstChild("ChromaUI")
    if old then old:Destroy() end

    self.Gui = create("ScreenGui", {
        Name = "ChromaUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = false, DisplayOrder = 50
    }, playerGui)

    self.UIScale = create("UIScale", { Scale = 1 }, self.Gui)
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local width = math.clamp(viewport.X * 0.72, 570, 850)
    local height = math.clamp(viewport.Y * 0.72, 390, 570)

    self.Main = create("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = self.Theme.Background, BackgroundTransparency = 0.04,
        BorderSizePixel = 0, ClipsDescendants = true
    }, self.Gui)
    corner(self.Main, 13)
    stroke(self.Main, self.Theme.Accent, 0.45, 1)
    self.Sidebar = create("Frame", { Name = "Sidebar", Size = UDim2.new(0, 174, 1, 0), BackgroundColor3 = self.Theme.Sidebar, BorderSizePixel = 0 }, self.Main)
    self.Header = create("Frame", { Name = "Header", Position = UDim2.fromOffset(174, 0), Size = UDim2.new(1, -174, 0, 62), BackgroundColor3 = self.Theme.Background, BorderSizePixel = 0 }, self.Main)
    self.AccentLine = create("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = self.Theme.Accent, BorderSizePixel = 0 }, self.Header)

    local icon = create("ImageLabel", {
        Name = "BrandIcon", BackgroundTransparency = 1, Image = "rbxassetid://108088496125449",
        Position = UDim2.fromOffset(17, 15), Size = UDim2.fromOffset(31, 31), ScaleType = Enum.ScaleType.Fit
    }, self.Sidebar)
    self.TitleLabel = create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(55, 13), Size = UDim2.new(1, -65, 0, 22),
        Font = Enum.Font.GothamBold, Text = options.Title or "ChromaUI", TextSize = 15,
        TextColor3 = self.Theme.Text, TextXAlignment = Enum.TextXAlignment.Left
    }, self.Sidebar)
    self.SubtitleLabel = create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(56, 34), Size = UDim2.new(1, -65, 0, 16),
        Font = Enum.Font.Gotham, Text = "v" .. self.Version .. "  •  " .. self.Owner, TextSize = 9,
        TextColor3 = self.Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left
    }, self.Sidebar)

    local close = create("TextButton", { Name = "Close", Text = "×", Font = Enum.Font.Gotham, TextSize = 23, TextColor3 = self.Theme.Muted, BackgroundColor3 = self.Theme.Surface, BorderSizePixel = 0, Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -43, 0, 16), AutoButtonColor = false }, self.Header)
    corner(close, 7)
    close.MouseButton1Click:Connect(function() self:Destroy() end)
    local minimize = create("TextButton", { Name = "Minimize", Text = "—", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = self.Theme.Muted, BackgroundColor3 = self.Theme.Surface, BorderSizePixel = 0, Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -80, 0, 16), AutoButtonColor = false }, self.Header)
    corner(minimize, 7)

    self.PageTitle = create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 8), Size = UDim2.new(1, -125, 0, 25), Font = Enum.Font.GothamBold, Text = "Welcome", TextSize = 16, TextColor3 = self.Theme.Text, TextXAlignment = Enum.TextXAlignment.Left }, self.Header)
    self.PageDescription = create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 32), Size = UDim2.new(1, -125, 0, 17), Font = Enum.Font.Gotham, Text = "A new way to customize your experience.", TextSize = 10, TextColor3 = self.Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left }, self.Header)

    self.TabHolder = create("ScrollingFrame", { Name = "TabHolder", Position = UDim2.fromOffset(10, 72), Size = UDim2.new(1, -20, 1, -84), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = self.Theme.Accent, CanvasSize = UDim2.new() }, self.Sidebar)
    local tabLayout = create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, self.TabHolder)
    tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() self.TabHolder.CanvasSize = UDim2.fromOffset(0, tabLayout.AbsoluteContentSize.Y + 4) end)

    self.Content = create("Frame", { Name = "Content", Position = UDim2.fromOffset(174, 62), Size = UDim2.new(1, -174, 1, -62), BackgroundTransparency = 1, BorderSizePixel = 0 }, self.Main)
    self.NotificationHolder = create("Frame", { Name = "Notifications", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -10), Size = UDim2.fromOffset(300, 350), ZIndex = 100 }, self.Gui)

    local dragging, dragStart, startPosition = false, nil, nil
    self.Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, dragStart, startPosition = true, input.Position, self.Main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            self.Main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    local expanded = true
    minimize.MouseButton1Click:Connect(function()
        expanded = not expanded
        self.Content.Visible = expanded
        self.Sidebar.Visible = expanded
        self.Header.Visible = expanded
        if expanded then
            tween(self.Main, 0.22, { Size = UDim2.fromOffset(width, height) })
        else
            tween(self.Main, 0.22, { Size = UDim2.fromOffset(48, 42) })
            self.Sidebar.Visible = false
            self.Header.Visible = false
        end
    end)

    self:CreateTab({ Name = "Settings", Icon = "⚙", Description = "Personalize your ChromaUI experience." }):BuildSettings()
    self:CreateTab({ Name = "Config", Icon = "▤", Description = "Manage your saved configurations." }):BuildConfig()
    self:CreateTab({ Name = "Profile", Icon = "◉", Description = "Your player profile and avatar." }):BuildProfile()
    self:CreateTab({ Name = "About", Icon = "ⓘ", Description = "Information and credits." }):BuildAbout()

    self:Notify({ Title = "ChromaUI", Content = "Interface successfully loaded.", Duration = 3 })
    return self
end

function ChromaUI:CreateTab(options)
    options = options or {}
    local tab = { Library = self, Name = options.Name or "Tab", Icon = options.Icon or "◇", Description = options.Description or "", Elements = {} }
    tab.Button = create("TextButton", { Name = tab.Name .. "Tab", Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = self.Theme.Sidebar, BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, self.TabHolder)
    corner(tab.Button, 7)
    tab.Indicator = create("Frame", { Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 0, 0.5, -9), BackgroundColor3 = self.Theme.Accent, BackgroundTransparency = 1, BorderSizePixel = 0 }, tab.Button)
    corner(tab.Indicator, 3)
    tab.IconLabel = create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(20, 36), Font = Enum.Font.GothamBold, Text = tab.Icon, TextSize = 14, TextColor3 = self.Theme.Muted }, tab.Button)
    tab.NameLabel = create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(39, 0), Size = UDim2.new(1, -45, 1, 0), Font = Enum.Font.GothamMedium, Text = tab.Name, TextSize = 11, TextColor3 = self.Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left }, tab.Button)
    tab.Page = create("ScrollingFrame", { Name = tab.Name .. "Page", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -36, 1, -28), ScrollBarThickness = 3, ScrollBarImageColor3 = self.Theme.Accent, CanvasSize = UDim2.new(), Visible = false }, self.Content)
    tab.Layout = create("UIListLayout", { Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, tab.Page)
    tab.Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() tab.Page.CanvasSize = UDim2.fromOffset(0, tab.Layout.AbsoluteContentSize.Y + 8) end)

    function tab:Refresh()
        local active = self.Library.CurrentTab == self
        self.Button.BackgroundTransparency = active and 0 or 1
        self.Button.BackgroundColor3 = self.Library.Theme.Surface
        self.Indicator.BackgroundColor3 = self.Library.Theme.Accent
        self.Indicator.BackgroundTransparency = active and 0 or 1
        self.NameLabel.TextColor3 = active and self.Library.Theme.Text or self.Library.Theme.Muted
        self.IconLabel.TextColor3 = active and self.Library.Theme.Accent or self.Library.Theme.Muted
        self.Page.Visible = active
    end

    function tab:Select()
        self.Library.CurrentTab = self
        self.Library.PageTitle.Text = self.Name
        self.Library.PageDescription.Text = self.Description
        for _, item in ipairs(self.Library.Tabs) do item:Refresh() end
    end

    tab.Button.MouseButton1Click:Connect(function() tab:Select() end)
    function tab:BuildSettings() return self.Library:BuildSettings(self) end
    function tab:BuildConfig() return self.Library:BuildConfig(self) end
    function tab:BuildProfile() return self.Library:BuildProfile(self) end
    function tab:BuildAbout() return self.Library:BuildAbout(self) end
    for _, method in ipairs({ "CreateSection", "CreateButton", "CreateToggle", "CreateSlider", "CreateDropdown", "CreateInput", "CreateParagraph", "CreateKeybind", "CreateColorPicker" }) do
        tab[method] = function(tabSelf, options)
            options = options or {}
            options.Tab = tabSelf
            return tabSelf.Library[method](tabSelf.Library, options)
        end
    end
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then tab:Select() end
    return tab
end

local function makeCard(tab, height)
    local lib = tab.Library
    local card = create("Frame", { BackgroundColor3 = lib.Theme.Surface, BackgroundTransparency = 0.02, Size = UDim2.new(1, 0, 0, height or 54), BorderSizePixel = 0 }, tab.Page)
    corner(card, 9)
    stroke(card, lib.Theme.Accent, 0.88, 1)
    table.insert(lib.SurfaceObjects, card)
    return card
end

local function makeText(tab, parent, text, size, bold, position, dimensions)
    local lib = tab.Library
    local label = create("TextLabel", { BackgroundTransparency = 1, Position = position, Size = dimensions, Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham, Text = text or "", TextSize = size or 12, TextColor3 = lib.Settings.TextColor, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center }, parent)
    table.insert(lib.TextObjects, label)
    return label
end

function ChromaUI:CreateSection(options)
    options = options or {}
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local label = create("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.GothamBold, Text = options.Name or "Section", TextSize = 11, TextColor3 = self.Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left }, tab.Page)
    table.insert(self.TextObjects, label)
    return label
end

function ChromaUI:CreateButton(options)
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local card = makeCard(tab, 52)
    makeText(tab, card, options.Name or "Button", 12, true, UDim2.fromOffset(14, 0), UDim2.new(1, -115, 1, 0))
    makeText(tab, card, options.Description or "", 9, false, UDim2.fromOffset(14, 25), UDim2.new(1, -115, 0, 16))
    local button = create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(82, 29), BackgroundColor3 = self.Theme.Accent, Text = options.ButtonText or "Run", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.new(1,1,1), AutoButtonColor = false, BorderSizePixel = 0 }, card)
    corner(button, 7)
    button.MouseButton1Click:Connect(function() tween(button, 0.1, { BackgroundTransparency = 0.25 }); task.delay(0.12, function() if button.Parent then tween(button, 0.15, { BackgroundTransparency = 0 }) end end); safeCallback(options.Callback) end)
    return { SetText = function(_, text) button.Text = text end }
end

function ChromaUI:CreateToggle(options)
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local card = makeCard(tab, 54)
    makeText(tab, card, options.Name or "Toggle", 12, true, UDim2.fromOffset(14, 0), UDim2.new(1, -80, 1, 0))
    makeText(tab, card, options.Description or "", 9, false, UDim2.fromOffset(14, 26), UDim2.new(1, -80, 0, 15))
    local state = options.Default == true
    local switch = create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -13, 0.5, 0), Size = UDim2.fromOffset(39, 21), BackgroundColor3 = state and self.Theme.Accent or self.Theme.Surface2, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, card)
    corner(switch, 11)
    local knob = create("Frame", { Size = UDim2.fromOffset(15, 15), Position = state and UDim2.new(1, -18, 0.5, -7) or UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0 }, switch)
    corner(knob, 10)
    local function set(value, callback)
        state = value == true
        tween(switch, 0.16, { BackgroundColor3 = state and self.Theme.Accent or self.Theme.Surface2 })
        tween(knob, 0.16, { Position = state and UDim2.new(1, -18, 0.5, -7) or UDim2.fromOffset(3, 3) })
        if callback ~= false then safeCallback(options.Callback, state) end
    end
    switch.MouseButton1Click:Connect(function() set(not state) end)
    if options.Callback then safeCallback(options.Callback, state) end
    return { Set = set, Get = function() return state end }
end

function ChromaUI:CreateSlider(options)
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local card = makeCard(tab, 72)
    makeText(tab, card, options.Name or "Slider", 12, true, UDim2.fromOffset(14, 5), UDim2.new(1, -100, 0, 22))
    local min, max = tonumber(options.Min) or 0, tonumber(options.Max) or 100
    local value = math.clamp(tonumber(options.Default) or min, min, max)
    local valueLabel = makeText(tab, card, tostring(value), 10, true, UDim2.new(1, -65, 0, 5), UDim2.fromOffset(50, 22))
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    local track = create("Frame", { Position = UDim2.fromOffset(14, 45), Size = UDim2.new(1, -28, 0, 5), BackgroundColor3 = self.Theme.Surface2, BorderSizePixel = 0 }, card)
    corner(track, 4)
    local fill = create("Frame", { Size = UDim2.new((value-min)/math.max(max-min, 0.0001), 0, 1, 0), BackgroundColor3 = self.Theme.Accent, BorderSizePixel = 0 }, track)
    corner(fill, 4)
    local knob = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new((value-min)/math.max(max-min, 0.0001), 0, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0 }, track)
    corner(knob, 8)
    local dragging = false
    local function setValue(v, callback)
        value = math.clamp(v, min, max)
        local alpha = (value-min)/math.max(max-min, 0.0001)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = tostring(math.floor(value * 100 + 0.5)/100)
        if callback ~= false then safeCallback(options.Callback, value) end
    end
    track.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; setValue(min + (max-min)*math.clamp((input.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)) end end)
    UserInputService.InputChanged:Connect(function(input) if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then setValue(min + (max-min)*math.clamp((input.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    return { Set = setValue, Get = function() return value end }
end

function ChromaUI:CreateDropdown(options)
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local values = options.Options or {}
    local selected = options.Default or values[1] or "Select"
    local card = makeCard(tab, 56)
    makeText(tab, card, options.Name or "Dropdown", 12, true, UDim2.fromOffset(14, 0), UDim2.new(0.45, 0, 1, 0))
    local button = create("TextButton", { AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-10,0.5,0), Size = UDim2.fromOffset(150,32), BackgroundColor3 = self.Theme.Surface2, Text = tostring(selected) .. "  ▾", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = self.Theme.Text, AutoButtonColor = false, BorderSizePixel = 0 }, card)
    corner(button, 7)
    local menu
    local function closeMenu() if menu then menu:Destroy(); menu = nil end end
    button.MouseButton1Click:Connect(function()
        if menu then closeMenu(); return end
        menu = create("Frame", { Position = UDim2.new(0,0,1,5), Size = UDim2.new(1,0,0,math.min(#values*29,145)), BackgroundColor3 = self.Theme.Surface, BorderSizePixel = 0, ZIndex = 20 }, button)
        corner(menu, 7); stroke(menu, self.Theme.Accent, 0.5, 1)
        local layout = create("UIListLayout", { Padding = UDim.new(0,2) }, menu)
        for _, item in ipairs(values) do
            local choice = create("TextButton", { Size = UDim2.new(1,0,0,27), BackgroundTransparency = 1, Text = tostring(item), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = self.Theme.Text, ZIndex = 21 }, menu)
            choice.MouseButton1Click:Connect(function() selected = item; button.Text = tostring(item) .. "  ▾"; closeMenu(); safeCallback(options.Callback, item) end)
        end
    end)
    return { Set = function(_, value) selected = value; button.Text = tostring(value) .. "  ▾" end, Get = function() return selected end }
end

function ChromaUI:CreateInput(options)
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local card = makeCard(tab, 58)
    makeText(tab, card, options.Name or "Input", 12, true, UDim2.fromOffset(14,0), UDim2.new(0.4,0,1,0))
    local input = create("TextBox", { AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-10,0.5,0), Size = UDim2.new(0.55,0,0,32), BackgroundColor3 = self.Theme.Surface2, Text = options.Default or "", PlaceholderText = options.Placeholder or "Enter text...", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = self.Theme.Text, PlaceholderColor3 = self.Theme.Muted, ClearTextOnFocus = false, BorderSizePixel = 0 }, card)
    corner(input, 7); padding(input, 9, 9, 0, 0)
    input.FocusLost:Connect(function(enter) if enter or options.FireOnFocusLost then safeCallback(options.Callback, input.Text) end end)
    return { Set = function(_, value) input.Text = tostring(value) end, Get = function() return input.Text end }
end

function ChromaUI:CreateParagraph(options)
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local card = makeCard(tab, options.Height or 78)
    makeText(tab, card, options.Title or "Information", 12, true, UDim2.fromOffset(13,7), UDim2.new(1,-26,0,20))
    local body = makeText(tab, card, options.Content or "", 10, false, UDim2.fromOffset(13,29), UDim2.new(1,-26,1,-35))
    body.TextWrapped = true; body.TextYAlignment = Enum.TextYAlignment.Top
    return { Set = function(_, value) body.Text = tostring(value) end }
end

function ChromaUI:CreateKeybind(options)
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local card = makeCard(tab, 54)
    makeText(tab, card, options.Name or "Keybind", 12, true, UDim2.fromOffset(14,0), UDim2.new(1,-115,1,0))
    local key = options.Default or Enum.KeyCode.RightShift
    local listening = false
    local button = create("TextButton", { AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-10,0.5,0), Size = UDim2.fromOffset(92,29), BackgroundColor3 = self.Theme.Surface2, Text = key.Name, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = self.Theme.Text, BorderSizePixel = 0 }, card)
    corner(button, 7)
    button.MouseButton1Click:Connect(function() listening = true; button.Text = "Press key..." end)
    local connection
    connection = UserInputService.InputBegan:Connect(function(input, processed)
        if listening and input.KeyCode ~= Enum.KeyCode.Unknown then key = input.KeyCode; listening = false; button.Text = key.Name
        elseif not listening and not processed and input.KeyCode == key then safeCallback(options.Callback) end
    end)
    return { Set = function(_, newKey) key = newKey; button.Text = newKey.Name end, Destroy = function() connection:Disconnect() end }
end

function ChromaUI:CreateColorPicker(options)
    local tab = options.Tab or self.CurrentTab
    if not tab then return end
    local card = makeCard(tab, 54)
    makeText(tab, card, options.Name or "Color", 12, true, UDim2.fromOffset(14,0), UDim2.new(1,-75,1,0))
    local color = options.Default or self.Theme.Accent
    local swatch = create("TextButton", { AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-13,0.5,0), Size = UDim2.fromOffset(42,25), BackgroundColor3 = color, Text = "", BorderSizePixel = 0 }, card)
    corner(swatch, 6)
    local index = 1
    swatch.MouseButton1Click:Connect(function()
        index = index % #TextColors + 1
        color = TextColors[index]
        swatch.BackgroundColor3 = color
        safeCallback(options.Callback, color)
    end)
    return { Set = function(_, newColor) color = newColor; swatch.BackgroundColor3 = color; safeCallback(options.Callback, color) end, Get = function() return color end }
end

function ChromaUI:BuildSettings()
    local tab = self
    local lib = tab.Library
    lib:CreateSection({ Tab = tab, Name = "APPEARANCE" })
    lib:CreateDropdown({ Tab = tab, Name = "Theme", Options = { "Chroma", "Carmersim", "Vinho", "Rose", "Black", "Gray", "White", "Lunar", "Moonlight", "Vulcan", "Yellow", "Sunshine" }, Default = lib.ThemeName, Callback = function(v) lib:SetTheme(v) end })
    lib:CreateDropdown({ Tab = tab, Name = "Font", Options = Fonts, Default = "Gotham", Callback = function(v) lib:SetFont(v) end })
    lib:CreateDropdown({ Tab = tab, Name = "Text color", Options = { "White", "Red", "Orange", "Yellow", "Green", "Cyan", "Blue", "Purple", "Pink", "Gray" }, Default = "White", Callback = function(v) local map = { White=TextColors[1], Red=TextColors[3], Orange=TextColors[4], Yellow=TextColors[5], Green=TextColors[7], Cyan=TextColors[9], Blue=TextColors[10], Purple=TextColors[12], Pink=TextColors[14], Gray=TextColors[16] }; lib:SetTextColor(map[v]) end })
    lib:CreateSlider({ Tab = tab, Name = "Text size", Min = 9, Max = 18, Default = 13, Callback = function(v) lib.Settings.TextSize = math.floor(v); for _, obj in ipairs(lib.TextObjects) do if obj.Parent then obj.TextSize = math.floor(v) end end end })
    lib:CreateSlider({ Tab = tab, Name = "Background transparency", Min = 0, Max = 0.72, Default = 0.04, Callback = function(v) lib:SetTransparency(v) end })
    lib:CreateDropdown({ Tab = tab, Name = "UI size", Options = { "Default", "Medium", "Big", "Large", "Huge" }, Default = "Default", Callback = function(v) lib:SetScale(v) end })
    lib:CreateSection({ Tab = tab, Name = "BEHAVIOR" })
    lib:CreateToggle({ Tab = tab, Name = "Auto Save  🔒", Description = "Always enabled to protect your settings.", Default = true, Callback = function() end })
    lib:CreateSlider({ Tab = tab, Name = "Notification duration", Min = 1, Max = 12, Default = 4, Callback = function(v) lib.Settings.NotificationTime = math.floor(v) end })
    lib:CreateDropdown({ Tab = tab, Name = "Language", Options = Languages, Default = "English", Callback = function(v) lib.Settings.Language = v end })
    lib:CreateButton({ Tab = tab, Name = "Test notification", Description = "Preview the notification style.", ButtonText = "Preview", Callback = function() lib:Notify({ Title = "ChromaUI", Content = "Your notification system is working." }) end })
    lib:CreateSection({ Tab = tab, Name = "AVAILABLE OPTIONS" })
    lib:CreateParagraph({ Tab = tab, Title = "Customization", Content = "Your selected appearance settings are applied immediately. Some platform and executor capabilities may limit persistence or advanced options." })
end

function ChromaUI:BuildConfig()
    local tab = self
    local lib = tab.Library
    lib:CreateSection({ Tab = tab, Name = "CONFIGURATION MANAGER" })
    local configName = "untitled"
    lib:CreateInput({ Tab = tab, Name = "Config name", Placeholder = "untitled", Callback = function(v) configName = v end })
    local function fileAvailable()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end
    local function path()
        local clean = string.gsub(configName, "[^%w_%-]", "")
        if clean == "" then clean = "untitled" end
        return "ChromaUI/" .. clean .. ".json"
    end
    lib:CreateButton({ Tab = tab, Name = "Create / Save Config", Description = "Save the current ChromaUI settings.", ButtonText = "Save", Callback = function()
        if not fileAvailable() then lib:Notify({ Title = "Config", Content = "File APIs are unavailable in this environment." }); return end
        pcall(function() if type(makefolder) == "function" and not isfolder("ChromaUI") then makefolder("ChromaUI") end end)
        local data = { Theme = lib.ThemeName, Font = lib.Settings.Font, Size = lib.Settings.Size, Transparency = lib.Settings.Transparency, NotificationTime = lib.Settings.NotificationTime, Language = lib.Settings.Language }
        local ok = pcall(writefile, path(), HttpService:JSONEncode(data))
        lib:Notify({ Title = "Config", Content = ok and ("Saved " .. path()) or "Could not save config." })
    end })
    lib:CreateButton({ Tab = tab, Name = "Reload Config", Description = "Load the selected config.", ButtonText = "Load", Callback = function()
        if not fileAvailable() or not isfile(path()) then lib:Notify({ Title = "Config", Content = "Config file was not found." }); return end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path())) end)
        if not ok or type(data) ~= "table" then lib:Notify({ Title = "Config", Content = "Invalid config file." }); return end
        if data.Theme then lib:SetTheme(data.Theme) end
        if data.Font then lib:SetFont(data.Font) end
        if data.Size then lib:SetScale(data.Size) end
        if data.Transparency then lib:SetTransparency(data.Transparency) end
        if data.NotificationTime then lib.Settings.NotificationTime = data.NotificationTime end
        if data.Language then lib.Settings.Language = data.Language end
        lib:Notify({ Title = "Config", Content = "Config loaded." })
    end })
    lib:CreateButton({ Tab = tab, Name = "Delete Config", Description = "Delete the selected config file.", ButtonText = "Delete", Callback = function()
        if type(delfile) ~= "function" or not isfile(path()) then lib:Notify({ Title = "Config", Content = "Delete API unavailable or file missing." }); return end
        local ok = pcall(delfile, path())
        lib:Notify({ Title = "Config", Content = ok and "Config deleted." or "Could not delete config." })
    end })
    lib:CreateButton({ Tab = tab, Name = "Clear Config List", Description = "Remove all ChromaUI JSON configs.", ButtonText = "Clear", Callback = function()
        if type(listfiles) ~= "function" or type(delfile) ~= "function" then lib:Notify({ Title = "Config", Content = "File listing APIs unavailable." }); return end
        local ok, files = pcall(listfiles, "ChromaUI")
        if ok then for _, file in ipairs(files) do if string.match(file, "%.json$") then pcall(delfile, file) end end end
        lib:Notify({ Title = "Config", Content = "Config list cleared." })
    end })
    lib:CreateParagraph({ Tab = tab, Title = "Environment note", Content = "Config file actions require executor file APIs such as writefile, readfile, isfile and delfile. These APIs are not available to ordinary Roblox LocalScripts." })
    lib:CreateSection({ Tab = tab, Name = "SERVER INFORMATION" })
    lib:CreateButton({ Tab = tab, Name = "Copy Game JobID", Description = "Copy the current server instance ID.", ButtonText = "Copy", Callback = function()
        local job = game.JobId
        if type(setclipboard) == "function" then setclipboard(job); lib:Notify({ Title = "JobID", Content = "JobID copied." }) else lib:Notify({ Title = "JobID", Content = job ~= "" and job or "JobID unavailable in Studio." }) end
    end })
    lib:CreateButton({ Tab = tab, Name = "Player Info", Description = "Show the current server player count.", ButtonText = "Refresh", Callback = function()
        lib:Notify({ Title = "Player Info", Content = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers) .. " players" })
    end })
    local placeInput = ""
    lib:CreateInput({ Tab = tab, Name = "Place ID", Placeholder = "Enter a place ID", Callback = function(v) placeInput = v end })
    lib:CreateButton({ Tab = tab, Name = "Join Place", Description = "Teleport to the specified place.", ButtonText = "Join", Callback = function()
        local id = tonumber(placeInput)
        if id and id > 0 then
            local ok, err = pcall(function() game:GetService("TeleportService"):Teleport(id, LocalPlayer) end)
            if not ok then lib:Notify({ Title = "Teleport", Content = tostring(err) }) end
        else lib:Notify({ Title = "Teleport", Content = "Enter a valid numeric Place ID." }) end
    end })
end

function ChromaUI:BuildProfile()
    local tab = self
    local lib = tab.Library
    lib:CreateSection({ Tab = tab, Name = "PLAYER PROFILE" })
    local card = makeCard(tab, 245)
    local viewport = create("ViewportFrame", { Name = "AvatarViewport", Position = UDim2.fromOffset(12, 12), Size = UDim2.new(0.48, -12, 1, -24), BackgroundColor3 = lib.Theme.Surface2, BorderSizePixel = 0, Ambient = Color3.fromRGB(190,190,200), LightColor = Color3.fromRGB(255,255,255), LightDirection = Vector3.new(-1,-1,-1) }, card)
    corner(viewport, 9)
    local world = create("WorldModel", {}, viewport)
    local camera = create("Camera", { FieldOfView = 35 }, viewport)
    viewport.CurrentCamera = camera
    local function updateAvatar()
        world:ClearAllChildren()
        local character = LocalPlayer.Character
        if not character then return end
        local ok, model = pcall(function() return Players:CreateHumanoidModelFromUserId(LocalPlayer.UserId) end)
        if not ok or not model then
            local cloneOk, clone = pcall(function() return character:Clone() end)
            if cloneOk then model = clone end
        end
        if not model then return end
        model.Parent = world
        for _, descendant in ipairs(model:GetDescendants()) do
            if descendant:IsA("Script") or descendant:IsA("LocalScript") then descendant:Destroy() end
        end
        local root = model:FindFirstChild("HumanoidRootPart")
        if root then
            model:PivotTo(CFrame.new(0, 0, 0))
            camera.CFrame = CFrame.new(Vector3.new(0, 1.4, 6.5), Vector3.new(0, 1.2, 0))
        end
    end
    updateAvatar()
    LocalPlayer.CharacterAppearanceLoaded:Connect(function() task.wait(0.5); updateAvatar() end)
    local info = create("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0.5, 5, 0, 10), Size = UDim2.new(0.5, -17, 1, -20) }, card)
    makeText(tab, info, "DISPLAY NAME", 9, true, UDim2.fromOffset(0, 8), UDim2.new(1,0,0,16))
    makeText(tab, info, LocalPlayer.DisplayName, 14, true, UDim2.fromOffset(0, 25), UDim2.new(1,0,0,23))
    makeText(tab, info, "USERNAME", 9, true, UDim2.fromOffset(0, 58), UDim2.new(1,0,0,16))
    makeText(tab, info, "@" .. LocalPlayer.Name, 11, false, UDim2.fromOffset(0, 75), UDim2.new(1,0,0,20))
    makeText(tab, info, "USER ID", 9, true, UDim2.fromOffset(0, 106), UDim2.new(1,0,0,16))
    makeText(tab, info, tostring(LocalPlayer.UserId), 11, false, UDim2.fromOffset(0, 123), UDim2.new(1,0,0,20))
    makeText(tab, info, "SERVER PLAYERS", 9, true, UDim2.fromOffset(0, 154), UDim2.new(1,0,0,16))
    local count = makeText(tab, info, tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers), 11, false, UDim2.fromOffset(0, 171), UDim2.new(1,0,0,20))
    Players.PlayerAdded:Connect(function() count.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers) end)
    Players.PlayerRemoving:Connect(function() count.Text = tostring(math.max(0,#Players:GetPlayers()-1)) .. "/" .. tostring(Players.MaxPlayers) end)
    lib:CreateParagraph({ Tab = tab, Title = "Avatar preview", Content = "The preview is rendered inside an isolated 3D viewport. Dragging the model is supported by the viewport camera controls in a future refinement; it will not move the main interface." })
end

function ChromaUI:BuildAbout()
    local tab = self
    local lib = tab.Library
    lib:CreateSection({ Tab = tab, Name = "ABOUT CHROMAUI" })
    lib:CreateParagraph({ Tab = tab, Title = "ChromaUI", Content = "ChromaUI is an original, customizable interface library created to provide a clean, flexible and polished user experience. Built with Luau." , Height = 86 })
    lib:CreateSection({ Tab = tab, Name = "CREATORS" })
    lib:CreateParagraph({ Tab = tab, Title = "Owner", Content = "Nvrmorrow" , Height = 48 })
    lib:CreateParagraph({ Tab = tab, Title = "Developers", Content = "LTRSD3\nWermdDevs", Height = 66 })
    lib:CreateSection({ Tab = tab, Name = "LEGAL" })
    lib:CreateParagraph({ Tab = tab, Title = "Copyright", Content = "© 2026 ChromaUI. All rights reserved. ChromaUI and its original source code, visual identity and assets are protected by their respective rights holders. Redistribution or modification must follow the project's license and terms of service.", Height = 100 })
    lib:CreateParagraph({ Tab = tab, Title = "Terms of Service", Content = "Use ChromaUI responsibly and in accordance with Roblox rules and applicable laws. The creators are not responsible for misuse, unauthorized distribution, or modifications made by third parties.", Height = 88 })
end

function ChromaUI:Destroy()
    if self.Unloaded then return end
    self.Unloaded = true
    if self.Gui then self.Gui:Destroy() end
end

function ChromaUI:Unload()
    self:Destroy()
end

function ChromaUI:CreateTabObject(options)
    return self:CreateTab(options)
end

function ChromaUI:CreateWindowObject(options)
    return self:CreateWindow(options)
end

return setmetatable(ChromaUI, {
    __call = function(_, options)
        return ChromaUI:CreateWindow(options)
    end
})
