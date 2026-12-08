--[[
    skarnLabs.lua
    Reusable, UI-only Roblox interface library.
    This module contains no gameplay automation or exploit features.

    Example:
        local Skarn = loadstring(game:HttpGet("RAW_URL"))()
        local ok, reason = Skarn.ValidateGame(66654135)
        if not ok then
            Skarn.Notify({Title = "Wrong game", Content = reason, Duration = 4})
            return
        end

        local Window = Skarn.CreateWindow({
            Title = "skarnLabs",
            Subtitle = "Universal interface",
            Size = UDim2.fromOffset(720, 480)
        })
        local Tab = Window:CreateTab({Name = "Home", Icon = "⌂"})
        local Page = Tab:CreatePage("General")
        Page:CreateButton({Name = "Example", Callback = function() end})
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local Library = {
    Version = "1.0.0",
    Theme = {
        Background = Color3.fromRGB(15, 15, 18),
        Surface = Color3.fromRGB(23, 23, 28),
        SurfaceAlt = Color3.fromRGB(31, 31, 37),
        Text = Color3.fromRGB(242, 242, 245),
        Muted = Color3.fromRGB(155, 155, 165),
        Accent = Color3.fromRGB(178, 150, 255),
        Danger = Color3.fromRGB(235, 78, 85),
        Stroke = Color3.fromRGB(54, 54, 64),
    },
    _windows = {},
    _notifications = {},
}

local LocalPlayer = Players.LocalPlayer

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function stroke(parent, color, transparency)
    return make("UIStroke", {
        Color = color or Library.Theme.Stroke,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function tween(object, duration, properties, style)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.22, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local function text(parent, value, size, color, font, alignment)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(value or ""),
        TextColor3 = color or Library.Theme.Text,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = alignment or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.fromScale(1, 1),
    }, parent)
end

local function getGuiParent()
    local ok, result = pcall(function()
        return CoreGui
    end)
    if ok and result then
        return result
    end
    local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    return playerGui or CoreGui
end

function Library.SetTheme(theme)
    for key, value in pairs(theme or {}) do
        if Library.Theme[key] ~= nil then
            Library.Theme[key] = value
        end
    end
end

function Library.ValidateGame(expectedPlaceId)
    if typeof(expectedPlaceId) ~= "number" then
        return false, "A numeric PlaceId is required."
    end
    local currentId = game.PlaceId
    if currentId ~= expectedPlaceId then
        return false, ("This page is for PlaceId %s. Current PlaceId: %s."):format(
            tostring(expectedPlaceId),
            tostring(currentId)
        )
    end
    return true
end

function Library.Notify(options)
    options = options or {}
    local title = options.Title or "skarnLabs"
    local message = options.Content or options.Message or ""
    local duration = math.clamp(tonumber(options.Duration) or 3, 1, 12)
    local parent = getGuiParent()

    local gui = make("ScreenGui", {
        Name = "skarnLabs_Notification",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parent)

    local card = make("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 340, 0, 24),
        Size = UDim2.fromOffset(300, 82),
        BackgroundColor3 = Library.Theme.Surface,
        BorderSizePixel = 0,
    }, gui)
    corner(card, 10)
    stroke(card, Library.Theme.Stroke)

    local accent = make("Frame", {
        Size = UDim2.new(0, 3, 1, -20),
        Position = UDim2.fromOffset(10, 10),
        BackgroundColor3 = options.Color or Library.Theme.Accent,
        BorderSizePixel = 0,
    }, card)
    corner(accent, 3)

    local titleLabel = text(make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(24, 9),
        Size = UDim2.new(1, -36, 0, 22),
    }, card), title, 14, Library.Theme.Text, Enum.Font.GothamBold)

    local body = text(make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(24, 33),
        Size = UDim2.new(1, -36, 0, 38),
    }, card), message, 12, Library.Theme.Muted)
    body.TextWrapped = true
    body.TextYAlignment = Enum.TextYAlignment.Top

    tween(card, 0.35, {Position = UDim2.new(1, -18, 0, 24)})
    task.delay(duration, function()
        if gui.Parent then
            tween(card, 0.25, {Position = UDim2.new(1, 340, 0, 24)})
            task.wait(0.28)
            gui:Destroy()
        end
    end)
    return gui
end

local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = Tab

local Page = {}
Page.__index = Page

local function makeControl(parent, title, description)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, description and 64 or 48),
        BackgroundColor3 = Library.Theme.SurfaceAlt,
        BorderSizePixel = 0,
    }, parent)
    corner(row, 8)

    local titleFrame = make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, description and 7 or 0),
        Size = UDim2.new(1, -24, 0, 22),
    }, row)
    text(titleFrame, title, 13, Library.Theme.Text, Enum.Font.GothamMedium)

    if description then
        local descFrame = make("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 29),
            Size = UDim2.new(1, -24, 0, 25),
        }, row)
        local desc = text(descFrame, description, 11, Library.Theme.Muted)
        desc.TextWrapped = true
    end
    return row
end

function Page:CreateLabel(options)
    options = typeof(options) == "table" and options or {Text = tostring(options)}
    local row = makeControl(self.Content, options.Name or options.Title or "Information", options.Text)
    return row
end

function Page:CreateButton(options)
    options = options or {}
    local row = makeControl(self.Content, options.Name or "Button", options.Description)
    local button = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(92, 30),
        BackgroundColor3 = Library.Theme.Accent,
        Text = options.ButtonText or "Run",
        TextColor3 = Color3.fromRGB(20, 18, 25),
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, row)
    corner(button, 7)
    button.MouseButton1Click:Connect(function()
        tween(button, 0.1, {BackgroundTransparency = 0.25})
        task.delay(0.12, function()
            if button.Parent then tween(button, 0.15, {BackgroundTransparency = 0}) end
        end)
        if options.Callback then task.spawn(options.Callback) end
    end)
    return row
end

function Page:CreateToggle(options)
    options = options or {}
    local state = options.Default == true
    local row = makeControl(self.Content, options.Name or "Toggle", options.Description)
    local switch = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(42, 23),
        BackgroundColor3 = state and Library.Theme.Accent or Library.Theme.Stroke,
        Text = "",
        AutoButtonColor = false,
    }, row)
    corner(switch, 20)
    local knob = make("Frame", {
        Position = state and UDim2.new(1, -20, 0, 3) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, switch)
    corner(knob, 20)

    local control = {}
    function control:GetValue() return state end
    function control:SetValue(value, silent)
        state = value == true
        tween(switch, 0.18, {BackgroundColor3 = state and Library.Theme.Accent or Library.Theme.Stroke})
        tween(knob, 0.18, {Position = state and UDim2.new(1, -20, 0, 3) or UDim2.fromOffset(3, 3)})
        if not silent and options.Callback then options.Callback(state) end
    end
    switch.MouseButton1Click:Connect(function() control:SetValue(not state) end)
    return control
end

function Page:CreateSlider(options)
    options = options or {}
    local minimum = tonumber(options.Min) or 0
    local maximum = tonumber(options.Max) or 100
    if maximum <= minimum then maximum = minimum + 1 end
    local value = math.clamp(tonumber(options.Default) or minimum, minimum, maximum)

    local row = makeControl(self.Content, options.Name or "Slider", options.Description)
    local bar = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(112, 6),
        BackgroundColor3 = Library.Theme.Stroke,
        BorderSizePixel = 0,
    }, row)
    corner(bar, 6)
    local fill = make("Frame", {
        Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0),
        BackgroundColor3 = Library.Theme.Accent,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 6)
    local hitbox = make("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 12),
        Position = UDim2.fromOffset(0, -6),
        Text = "",
    }, bar)

    local control = {}
    function control:GetValue() return value end
    function control:SetValue(nextValue, silent)
        value = math.clamp(tonumber(nextValue) or minimum, minimum, maximum)
        tween(fill, 0.1, {Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0)})
        if not silent and options.Callback then options.Callback(value) end
    end
    local dragging = false
    local function update(input)
        local ratio = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        control:SetValue(minimum + (maximum - minimum) * ratio)
    end
    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return control
end

function Page:CreateDropdown(options)
    options = options or {}
    local items = options.Options or {}
    local selected = options.Default
    local row = makeControl(self.Content, options.Name or "Dropdown", options.Description)
    local button = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(112, 30),
        BackgroundColor3 = Library.Theme.Stroke,
        Text = tostring(selected or "Select"),
        TextColor3 = Library.Theme.Text,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
    }, row)
    corner(button, 7)

    local menu
    button.MouseButton1Click:Connect(function()
        if menu then menu:Destroy() menu = nil return end
        menu = make("Frame", {
            Position = UDim2.new(1, -124, 1, 4),
            Size = UDim2.fromOffset(112, math.min(#items * 30, 150)),
            BackgroundColor3 = Library.Theme.Surface,
            BorderSizePixel = 0,
            ZIndex = 20,
        }, row)
        corner(menu, 7)
        stroke(menu)
        local layout = make("UIListLayout", {Padding = UDim.new(0, 2)}, menu)
        for _, item in ipairs(items) do
            local choice = make("TextButton", {
                Size = UDim2.new(1, -8, 0, 28),
                Position = UDim2.fromOffset(4, 0),
                BackgroundColor3 = Library.Theme.SurfaceAlt,
                Text = tostring(item),
                TextColor3 = Library.Theme.Text,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                AutoButtonColor = true,
                ZIndex = 21,
            }, menu)
            choice.MouseButton1Click:Connect(function()
                selected = item
                button.Text = tostring(item)
                menu:Destroy()
                menu = nil
                if options.Callback then options.Callback(item) end
            end)
        end
    end)
    local control = {}
    function control:GetValue() return selected end
    function control:SetValue(value, silent)
        selected = value
        button.Text = tostring(value)
        if not silent and options.Callback then options.Callback(value) end
    end
    return control
end

function Tab:CreatePage(name)
    local pageFrame = make("ScrollingFrame", {
        Name = tostring(name),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Library.Theme.Accent,
        Visible = false,
    }, self.Window.PageHost)
    local padding = make("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, pageFrame)
    make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, pageFrame)

    local page = setmetatable({Content = pageFrame, Tab = self}, Page)
    table.insert(self.Pages, page)
    if #self.Pages == 1 then
        pageFrame.Visible = true
        self.Window.ActivePage = pageFrame
    end
    return page
end

function Window:CreateTab(options)
    options = typeof(options) == "table" and options or {Name = tostring(options)}
    local tabButton = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Library.Theme.SurfaceAlt,
        BackgroundTransparency = 1,
        Text = (options.Icon and (options.Icon .. "   ") or "") .. (options.Name or "Tab"),
        TextColor3 = Library.Theme.Muted,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
    }, self.TabList)
    local pages = {}
    local tab = setmetatable({Window = self, Button = tabButton, Pages = pages}, Tab)
    table.insert(self.Tabs, tab)

    tabButton.MouseButton1Click:Connect(function()
        for _, other in ipairs(self.Tabs) do
            tween(other.Button, 0.16, {
                BackgroundTransparency = other == tab and 0 or 1,
                TextColor3 = other == tab and Library.Theme.Text or Library.Theme.Muted,
            })
        end
        for _, otherTab in ipairs(self.Tabs) do
            for _, page in ipairs(otherTab.Pages) do
                page.Content.Visible = otherTab == tab and page.Content == self.ActivePage
            end
        end
        if pages[1] then
            if self.ActivePage then self.ActivePage.Visible = false end
            self.ActivePage = pages[1].Content
            self.ActivePage.Visible = true
        end
    end)

    if #self.Tabs == 1 then
        tabButton.BackgroundTransparency = 0
        tabButton.TextColor3 = Library.Theme.Text
    end
    return tab
end

function Window:SetVisible(value)
    self.Root.Visible = value == true
end

function Window:Destroy()
    if self.Gui then self.Gui:Destroy() end
    for index, item in ipairs(Library._windows) do
        if item == self then table.remove(Library._windows, index) break end
    end
end

function Library.CreateWindow(options)
    options = options or {}
    local gui = make("ScreenGui", {
        Name = "skarnLabs_UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, getGuiParent())

    local root = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = options.Size or UDim2.fromOffset(720, 480),
        BackgroundColor3 = Library.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(root, 12)
    stroke(root, Library.Theme.Stroke)
    root.Size = UDim2.fromOffset(0, 0)
    tween(root, 0.42, {Size = options.Size or UDim2.fromOffset(720, 480)}, Enum.EasingStyle.Back)

    local header = make("Frame", {
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = Library.Theme.Surface,
        BorderSizePixel = 0,
    }, root)
    local heading = make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(18, 7),
        Size = UDim2.new(1, -80, 0, 25),
    }, header)
    text(heading, options.Title or "skarnLabs", 17, Library.Theme.Text, Enum.Font.GothamBold)
    local subheading = make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(19, 31),
        Size = UDim2.new(1, -80, 0, 18),
    }, header)
    text(subheading, options.Subtitle or "Interface library", 10, Library.Theme.Muted)

    local close = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Library.Theme.SurfaceAlt,
        Text = "×",
        TextColor3 = Library.Theme.Text,
        TextSize = 20,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
    }, header)
    corner(close, 8)

    local tabList = make("ScrollingFrame", {
        Position = UDim2.fromOffset(12, 70),
        Size = UDim2.new(0, 156, 1, -82),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, root)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tabList)

    local pageHost = make("Frame", {
        Position = UDim2.fromOffset(180, 70),
        Size = UDim2.new(1, -192, 1, -82),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, root)

    local window = setmetatable({
        Gui = gui,
        Root = root,
        Tabs = {},
        TabList = tabList,
        PageHost = pageHost,
        ActivePage = nil,
    }, Window)

    local dragging, dragStart, startPosition
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = root.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    close.MouseButton1Click:Connect(function()
        tween(root, 0.22, {Size = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back)
        task.delay(0.24, function()
            if gui.Parent then gui:Destroy() end
        end)
    end)

    table.insert(Library._windows, window)
    return window
end

function Library.GetPlayerInfo()
    local fps = 0
    local last = os.clock()
    local frames = 0
    local connection
    connection = RunService.RenderStepped:Connect(function()
        frames += 1
        local now = os.clock()
        if now - last >= 1 then
            fps = frames
            frames = 0
            last = now
        end
    end)
    return {
        Player = LocalPlayer,
        GetFPS = function() return fps end,
        GetPing = function()
            local ok, value = pcall(function()
                return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            end)
            return ok and math.floor(value + 0.5) or nil
        end,
        Disconnect = function()
            if connection then connection:Disconnect() connection = nil end
        end,
    }
end

return Library
