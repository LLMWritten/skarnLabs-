local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local CoreGui = (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Env = (getgenv and getgenv()) or _G

local Config = {
    ListaURL = "https://raw.githubusercontent.com/LLMWritten/skarnLabs-/refs/heads/main/SkanGames.lua",
    FondoId = "86047516625986",
    FondoOpacidad = 45,
    LogoId = "71813321884703",
    LogoAncho = 300,
    LogoAlto = 70,
    Titulo = "skarn",
    Titulo2 = "Labs",
    Reintentos = 3,
    TiempoMinimo = 2.2,
    EsperaMaxima = 25,
}

if Env.SkarnLoaderCleanup then pcall(Env.SkarnLoaderCleanup) end

local W, H = 1052, 528
local WHITE = Color3.new(1, 1, 1)
local Alive = true
local Connections = {}
local Spinners = {}
local ImageToken = {}

local function Connect(Signal, Fn)
    local C = Signal:Connect(Fn)
    table.insert(Connections, C)
    return C
end

local function New(Class, Props, Parent)
    local O = Instance.new(Class)
    if O:IsA("GuiObject") then O.BorderSizePixel = 0 end
    for k, v in pairs(Props) do O[k] = v end
    O.Parent = Parent
    return O
end

local function Tw(Obj, Time, Props, Style, Delay)
    local T = TweenService:Create(Obj, TweenInfo.new(Time, Style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, Delay or 0), Props)
    T:Play()
    return T
end

local function Corner(Obj, R) return New("UICorner", { CornerRadius = UDim.new(0, R) }, Obj) end

local function Gray(List)
    local Keys = {}
    for i, v in ipairs(List) do Keys[i] = ColorSequenceKeypoint.new(v[1], Color3.fromRGB(v[2], v[2], v[2])) end
    return ColorSequence.new(Keys)
end

local function Tail(Obj, A, B, C)
    return New("UIGradient", { Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, A), NumberSequenceKeypoint.new(0.5, B), NumberSequenceKeypoint.new(1, C),
    }) }, Obj)
end

local function JuraFont(Weight) return Font.new("rbxasset://fonts/families/Jura.json", Weight or Enum.FontWeight.Medium) end

local function Txt(Parent, Str, Size, Pos, Dim, Color, Align)
    return New("TextLabel", { BackgroundTransparency = 1, Text = Str, TextSize = Size, TextColor3 = Color or WHITE,
        Position = Pos, Size = Dim, FontFace = JuraFont(), RichText = true,
        TextXAlignment = Align or Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd }, Parent)
end

local function SetCustomImage(Image, Id, OnFail)
    Id = string.gsub(tostring(Id or ""), "%s", "")
    local Token = {}
    ImageToken[Image] = Token
    if Id == "" then Image.Image = "" return end
    local Number = string.match(Id, "^%d+$") or string.match(Id, "^rbxassetid://(%d+)$")
    if not Number then Image.Image = Id return end
    task.spawn(function()
        local Url = "rbxassetid://" .. Number
        pcall(function()
            local Obj = game:GetObjects(Url)[1]
            if Obj:IsA("Decal") then Url = Obj.Texture
            elseif Obj:IsA("ImageLabel") then Url = Obj.Image end
        end)
        if not Alive or ImageToken[Image] ~= Token then return end
        local function Fails(Link)
            local Failed = false
            pcall(function()
                ContentProvider:PreloadAsync({ Link }, function(_, Status)
                    if Status == Enum.AssetFetchStatus.Failure then Failed = true end
                end)
            end)
            return Failed
        end
        if Fails(Url) then
            Url = "rbxthumb://type=Asset&id=" .. Number .. "&w=420&h=420"
            if Fails(Url) and OnFail then OnFail() end
        end
        if not Alive or ImageToken[Image] ~= Token then return end
        Image.Image = Url
    end)
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "SkarnLabsLoader"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.DisplayOrder = 60
local Mounted = pcall(function() Gui.Parent = (gethui and gethui()) or CoreGui end)
if not Mounted or not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local function Cleanup()
    Alive = false
    for _, C in ipairs(Connections) do C:Disconnect() end
    Gui:Destroy()
    if Env.SkarnLoaderCleanup == Cleanup then Env.SkarnLoaderCleanup = nil end
end
Env.SkarnLoaderCleanup = Cleanup

local Window = New("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, 0, 0, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.2, ClipsDescendants = true }, Gui)
local WindowCorner = Corner(Window, 105)
New("UIGradient", { Color = Gray({ { 0, 25 }, { 0.35, 13 }, { 0.7, 9 }, { 1, 21 } }), Rotation = 55 }, Window)
local Scale = New("UIScale", { Scale = 1 }, Window)

local Edge = New("UIStroke", { Color = WHITE, Thickness = 1.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Window)
local EdgeGradient = New("UIGradient", { Color = Gray({ { 0, 12 }, { 0.22, 172 }, { 0.42, 28 }, { 0.58, 28 }, { 0.78, 172 }, { 1, 12 } }), Rotation = 30 }, Edge)

local Wallpaper = New("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
    ImageTransparency = 1, ZIndex = 1 }, Window)
SetCustomImage(Wallpaper, Config.FondoId)
local Shade = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.8, ZIndex = 1 }, Window)

local function Fit()
    local V = Gui.AbsoluteSize
    if V.X < 10 or V.Y < 10 then V = workspace.CurrentCamera.ViewportSize end
    Scale.Scale = math.clamp(math.min(V.X * 0.8 / W, V.Y * 0.849 / H), 0.2, 3)
end
Fit()
Connect(Gui:GetPropertyChangedSignal("AbsoluteSize"), Fit)

local function Ring(Parent, Size, Thick, Pos, Dir, Tl)
    local R = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = Pos, Size = UDim2.new(0, Size, 0, Size),
        BackgroundTransparency = 1, ZIndex = 3 }, Parent)
    Corner(R, 400)
    local S = New("UIStroke", { Color = WHITE, Thickness = Thick, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, R)
    local G = Tail(S, 0, Tl * 0.45, Tl)
    table.insert(Spinners, { G = G, Dir = Dir })
    return R, S
end

local Stage = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, W, 0, H),
    BackgroundTransparency = 1, ZIndex = 3 }, Window)

local Pulse = Ring(Stage, 62, 4, UDim2.new(0.5, 0, 0.5, -16), 1.6, 1)
local PulseLine = Pulse:FindFirstChildOfClass("UIStroke")
local Status = Txt(Stage, "Loading...", 22, UDim2.new(0.5, -200, 0.5, 30), UDim2.new(0, 400, 0, 30), Color3.fromRGB(190, 190, 190))
Status.ZIndex = 3
Status.TextTransparency = 1

local Retry = New("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", Visible = false, ZIndex = 9 }, Stage)

local Content = New("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, W, 0, H),
    BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 4 }, Window)

local Logo = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, W / 2, 0, 52),
    Size = UDim2.new(0, Config.LogoAncho, 0, Config.LogoAlto), BackgroundTransparency = 1 }, Content)
New("UIScale", { Scale = 0.78 }, Logo)
local LogoText = New("TextLabel", { BackgroundTransparency = 1, RichText = true, Size = UDim2.new(1, 0, 1, 0),
    Text = "<b>" .. string.upper(Config.Titulo) .. "</b>" .. string.upper(Config.Titulo2), TextSize = 46, TextColor3 = WHITE,
    Visible = Config.LogoId == "", FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular, Enum.FontStyle.Italic) }, Logo)
local LogoImage = New("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ScaleType = Enum.ScaleType.Fit }, Logo)
SetCustomImage(LogoImage, Config.LogoId, function() LogoText.Visible = true end)

local Close = New("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, W - 40, 0, 40), Size = UDim2.new(0, 38, 0, 38),
    BackgroundColor3 = WHITE, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 6 }, Content)
Corner(Close, 19)
for _, Rot in ipairs({ 45, -45 }) do
    local Bar = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 18, 0, 2.5),
        BackgroundColor3 = WHITE, Rotation = Rot, ZIndex = 7 }, Close)
    Corner(Bar, 2)
end
Connect(Close.InputBegan, function(I)
    if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then
        Tw(Close, 0.12, { BackgroundTransparency = 0.82 }, Enum.EasingStyle.Sine)
    end
end)
Connect(Close.InputEnded, function() Tw(Close, 0.25, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine) end)
Connect(Close.Activated, Cleanup)

local LIST_X, LIST_Y, LIST_W, LIST_H, ROW_H, ROW_P = 176, 100, 700, 316, 64, 74
local Scroll = New("ScrollingFrame", { Position = UDim2.new(0, LIST_X, 0, LIST_Y), Size = UDim2.new(0, LIST_W, 0, LIST_H),
    BackgroundTransparency = 1, ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0), ScrollingDirection = Enum.ScrollingDirection.Y,
    ClipsDescendants = true, ZIndex = 5 }, Content)

local Empty = Txt(Content, "No games available.", 24, UDim2.new(0, LIST_X, 0, LIST_Y + 120), UDim2.new(0, LIST_W, 0, 40), Color3.fromRGB(150, 150, 150))
Empty.Visible = false

local LoadButton = New("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0, W / 2, 0, H - 92), Size = UDim2.new(0, 300, 0, 58),
    BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, Text = "", AutoButtonColor = false, ZIndex = 6 }, Content)
Corner(LoadButton, 14)
New("UIStroke", { Color = Color3.fromRGB(150, 150, 150), Thickness = 1.5, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, LoadButton)
local LoadText = Txt(LoadButton, "Load", 28, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0))
LoadText.ZIndex = 7
LoadText.FontFace = JuraFont(Enum.FontWeight.Bold)

local View = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, W, 0, H),
    BackgroundTransparency = 1, Visible = false, ZIndex = 4 }, Window)
local ViewRing, ViewRingLine = Ring(View, 230, 10, UDim2.new(0, W / 2, 0, H / 2 - 26), -0.7, 0.62)
local ViewRing2, ViewRingLine2 = Ring(View, 150, 6, UDim2.new(0, W / 2, 0, H / 2 - 26), 1.1, 0.5)
local Badge = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, W / 2, 0, H / 2 - 26), Size = UDim2.new(0, 104, 0, 104),
    BackgroundColor3 = Color3.fromRGB(8, 8, 10), BackgroundTransparency = 0.15, ZIndex = 4 }, View)
Corner(Badge, 22)
local BadgeScale = New("UIScale", { Scale = 0 }, Badge)
local BadgePic = New("ImageLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 1, -12), ZIndex = 5 }, Badge)
Corner(BadgePic, 17)
local ViewText = Txt(View, "", 24, UDim2.new(0, 126, 0, H / 2 + 116), UDim2.new(0, W - 252, 0, 34), WHITE)
ViewText.ZIndex = 5
ViewText.TextTransparency = 1

Connect(RunService.RenderStepped, function()
    local T = os.clock()
    for _, S in ipairs(Spinners) do S.G.Rotation = (T * 230 * S.Dir) % 360 end
    EdgeGradient.Rotation = (30 + T * 40) % 360
end)

local Rows, Selected, Busy, Released = {}, nil, false, false
local Entries = {}

local function Say(Str, Color)
    Status.TextColor3 = Color or Color3.fromRGB(190, 190, 190)
    Tw(Status, 0.12, { TextTransparency = 1 }, Enum.EasingStyle.Sine)
    task.delay(0.13, function()
        if not Alive then return end
        Status.Text = Str
        Status.Position = UDim2.new(0.5, -200, 0.5, 40)
        Tw(Status, 0.3, { Position = UDim2.new(0.5, -200, 0.5, 30), TextTransparency = 0 })
    end)
end

local function Pick(Index)
    Selected = Index
    for i, R in ipairs(Rows) do
        local On = i == Index
        Tw(R.Frame, 0.22, { BackgroundTransparency = On and 0.12 or 0.4 }, Enum.EasingStyle.Sine)
        Tw(R.Line, 0.22, { Transparency = On and 0.05 or 0.65 }, Enum.EasingStyle.Sine)
        Tw(R.Name, 0.22, { TextTransparency = On and 0 or 0.25 }, Enum.EasingStyle.Sine)
    end
end

local function BuildRows(List)
    for _, R in ipairs(Rows) do R.Frame:Destroy() end
    Rows, Selected = {}, nil
    Entries = List
    Empty.Visible = #List == 0
    Scroll.CanvasSize = UDim2.new(0, 0, 0, #List * ROW_P)
    Scroll.CanvasPosition = Vector2.new(0, 0)
    for i, Entry in ipairs(List) do
        local Y = (i - 1) * ROW_P + 4
        local Row = New("CanvasGroup", { Position = UDim2.new(0, 0, 0, Y + 36), Size = UDim2.new(0, LIST_W, 0, ROW_H),
            BackgroundColor3 = Color3.fromRGB(20, 20, 22), BackgroundTransparency = 0.4, GroupTransparency = 1 }, Scroll)
        Corner(Row, 14)
        local Line = New("UIStroke", { Color = WHITE, Thickness = 1.6, Transparency = 0.65, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Row)
        local Pic = New("ImageLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 10), Size = UDim2.new(0, 44, 0, 44) }, Row)
        Corner(Pic, 10)
        local Icon = Entry.Icon
        if (Icon == nil or Icon == "") and tonumber(Entry.GameId) then
            Icon = "rbxthumb://type=GameIcon&id=" .. tonumber(Entry.GameId) .. "&w=150&h=150"
        end
        SetCustomImage(Pic, Icon)
        local Label = Txt(Row, tostring(Entry.Name), 25, UDim2.new(0, 70, 0, 0), UDim2.new(1, -140, 1, 0), WHITE)
        Label.TextTransparency = 0.25
        local Hit = New("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, Row)
        Rows[i] = { Frame = Row, Line = Line, Name = Label, Pic = Pic }
        Connect(Hit.Activated, function()
            if not Busy then Pick(i) end
        end)
        local Delay = math.min(i - 1, 10) * 0.07
        Tw(Row, 0.65, { Position = UDim2.new(0, 0, 0, Y) }, nil, Delay)
        Tw(Row, 0.5, { GroupTransparency = 0 }, Enum.EasingStyle.Sine, Delay)
    end
    if #List > 0 then Pick(1) end
end

local function Valid(List)
    if type(List) ~= "table" then return nil end
    local Out = {}
    for _, E in ipairs(List) do
        if type(E) == "table" and type(E.Name) == "string" and type(E.URL) == "string" and E.URL ~= "" then table.insert(Out, E) end
    end
    return Out
end

local function Download(Url)
    local Joint = string.find(Url, "?", 1, true) and "&" or "?"
    local Ok, Body = pcall(function() return game:HttpGet(Url .. Joint .. "t=" .. math.floor(os.clock() * 1000), true) end)
    if not Ok or type(Body) ~= "string" or Body == "" then return nil end
    return Body
end

local function Release()
    if Released or not Alive then return end
    Released = true
    Tw(ViewText, 0.3, { TextTransparency = 1 }, Enum.EasingStyle.Sine)
    Tw(BadgeScale, 0.3, { Scale = 0 })
    Tw(ViewRingLine, 0.3, { Transparency = 1 }, Enum.EasingStyle.Sine)
    Tw(ViewRingLine2, 0.3, { Transparency = 1 }, Enum.EasingStyle.Sine)
    Tw(Window, 0.55, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
    Tw(Edge, 0.55, { Transparency = 1 }, Enum.EasingStyle.Sine)
    Tw(Wallpaper, 0.55, { ImageTransparency = 1 }, Enum.EasingStyle.Sine)
    Tw(Shade, 0.55, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
    task.delay(0.8, Cleanup)
end

local function ShowList()
    View.Visible = false
    Content.Visible = true
    Busy = false
    Tw(Content, 0.4, { GroupTransparency = 0 }, Enum.EasingStyle.Sine)
end

local function Launch()
    if Busy or not Selected or not Alive then return end
    local Entry = Entries[Selected]
    if not Entry then return end
    Busy = true
    Tw(Content, 0.3, { GroupTransparency = 1 }, Enum.EasingStyle.Sine)
    SetCustomImage(BadgePic, Entry.Icon or (tonumber(Entry.GameId) and ("rbxthumb://type=GameIcon&id=" .. tonumber(Entry.GameId) .. "&w=150&h=150")) or "")
    ViewText.Text = "Loading " .. tostring(Entry.Name)
    ViewText.TextColor3 = WHITE
    BadgeScale.Scale = 0
    task.delay(0.3, function()
        if not Alive then return end
        Content.Visible = false
        View.Visible = true
        Tw(BadgeScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
        Tw(ViewRingLine, 0.3, { Transparency = 0.2 }, Enum.EasingStyle.Sine)
        Tw(ViewRingLine2, 0.3, { Transparency = 0 }, Enum.EasingStyle.Sine)
        Tw(ViewText, 0.4, { TextTransparency = 0 }, Enum.EasingStyle.Sine)
    end)
    task.spawn(function()
        local Started = os.clock()
        local Body = Download(Entry.URL)
        local Fn = Body and loadstring(Body)
        local Wait = 1.4 - (os.clock() - Started)
        if Wait > 0 then task.wait(Wait) end
        if not Alive then return end
        if not Fn then
            ViewText.Text = "Could not load this game"
            ViewText.TextColor3 = Color3.fromRGB(235, 70, 70)
            task.wait(2)
            if not Alive then return end
            Tw(ViewText, 0.25, { TextTransparency = 1 }, Enum.EasingStyle.Sine)
            Tw(BadgeScale, 0.25, { Scale = 0 })
            task.wait(0.3)
            ShowList()
            return
        end
        Env.SkarnBoot = { Active = true, Ready = Release, Game = Entry.Name }
        local Ok = pcall(Fn)
        if not Ok then
            Env.SkarnBoot = nil
            ViewText.Text = "The script failed to start"
            ViewText.TextColor3 = Color3.fromRGB(235, 70, 70)
            task.wait(2)
            if not Alive then return end
            Tw(ViewText, 0.25, { TextTransparency = 1 }, Enum.EasingStyle.Sine)
            Tw(BadgeScale, 0.25, { Scale = 0 })
            task.wait(0.3)
            ShowList()
            return
        end
        task.wait(Config.EsperaMaxima)
        Release()
    end)
end

Connect(LoadButton.InputBegan, function(I)
    if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then
        Tw(LoadButton, 0.1, { BackgroundTransparency = 0.7 }, Enum.EasingStyle.Sine)
    end
end)
Connect(LoadButton.InputEnded, function() Tw(LoadButton, 0.25, { BackgroundTransparency = 0.9 }, Enum.EasingStyle.Sine) end)
Connect(LoadButton.Activated, Launch)

local Running = false
local function Start()
    if Running then return end
    Running = true
    Retry.Visible = false
    Tw(Window, 0.5, { Size = UDim2.new(0, 300, 0, 210) })
    Tw(PulseLine, 0.4, { Transparency = 0.05 }, Enum.EasingStyle.Sine)
    Tw(Status, 0.4, { TextTransparency = 0 }, Enum.EasingStyle.Sine)
    Status.Text = "Loading..."
    local Started = os.clock()
    task.delay(1.1, function()
        if Alive and Running and not Retry.Visible and Status.Text == "Loading..." then Say("Connecting to server...") end
    end)
    task.spawn(function()
        local List
        for Try = 1, math.max(1, Config.Reintentos) do
            local Body = Download(Config.ListaURL)
            local Fn = Body and loadstring(Body)
            if Fn then
                local Ok, Result = pcall(Fn)
                if Ok then List = Valid(Result) end
            end
            if List or not Alive then break end
            task.wait(1.2)
        end
        if not Alive then return end
        local Wait = Config.TiempoMinimo - (os.clock() - Started)
        if Wait > 0 then task.wait(Wait) end
        if not Alive then return end
        if not List then
            Running = false
            Tw(PulseLine, 0.3, { Transparency = 1 }, Enum.EasingStyle.Sine)
            Tw(Window, 0.5, { Size = UDim2.new(0, 560, 0, 210) })
            Say("Could not load the games list. Tap to retry.", Color3.fromRGB(235, 70, 70))
            Retry.Visible = true
            return
        end
        Tw(PulseLine, 0.25, { Transparency = 1 }, Enum.EasingStyle.Sine)
        Tw(Status, 0.25, { TextTransparency = 1 }, Enum.EasingStyle.Sine)
        Tw(Window, 1, { Size = UDim2.new(0, W, 0, H) })
        Tw(WindowCorner, 1, { CornerRadius = UDim.new(0, 18) })
        Tw(Wallpaper, 0.9, { ImageTransparency = 1 - Config.FondoOpacidad / 100 }, Enum.EasingStyle.Sine, 0.2)
        task.wait(0.55)
        if not Alive then return end
        Content.Visible = true
        Tw(Content, 0.5, { GroupTransparency = 0 }, Enum.EasingStyle.Sine)
        BuildRows(List)
        Running = false
    end)
end

Connect(Retry.Activated, Start)

Window.Size = UDim2.new(0, 120, 0, 120)
WindowCorner.CornerRadius = UDim.new(0, 105)
Tw(Window, 0.8, { Size = UDim2.new(0, 300, 0, 210) }, Enum.EasingStyle.Back)
Start()
