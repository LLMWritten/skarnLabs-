local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Stats = game:GetService("Stats")
local MarketplaceService = game:GetService("MarketplaceService")
local ContentProvider = game:GetService("ContentProvider")
local CoreGui = (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local GuiService = game:GetService("GuiService")

local K = 1
local RealUDim2, RealUDim = UDim2, UDim
local UDim2 = { new = function(a, b, c, d) return RealUDim2.new(a or 0, (b or 0) * K, c or 0, (d or 0) * K) end }
local UDim = { new = function(a, b) return RealUDim.new(a or 0, (b or 0) * K) end }
local function FS(Size) return math.max(1, math.floor(Size * K + 0.5)) end

local Config = {
    LogoId = "71813321884703",
    LogoAncho = 300,
    LogoAlto = 70,
    LogoX = 120,
    LogoY = 64,
    EspacioArriba = 12,
    EspacioSecciones = 14,
    LogoRecortar = false,
    Titulo = "skarn",
    Titulo2 = "Labs",
    Version = "v1.0.0",
    Intro = true,
    Enlace = "",
    TextoVacio = "You are unable to access this tab.",
    TextoSinResultados = "No features found.",
    Rango = "Premium",
}

local Data
do
    local Shared = (getgenv and getgenv()) or _G
    local Given = Shared.SkarnData
    Shared.SkarnData = nil
    Data = type(Given) == "table" and Given or {}
    if type(Data.Fondo) ~= "table" then Data.Fondo = {} end
    Data.Fondo.Id = tostring(Data.Fondo.Id or "")
    Data.Fondo.Opacidad = tonumber(Data.Fondo.Opacidad) or 45
    if type(Data.Fondo.TemaURL) ~= "string" then Data.Fondo.TemaURL = "" end
    for _, Key in ipairs({ "Imagenes", "Sonidos", "AliasSonidos", "IconosExtra", "NombresIconos", "Glifos", "Tabs" }) do
        if type(Data[Key]) ~= "table" then Data[Key] = {} end
    end
    if type(Data.Paginas) ~= "function" then
        Data.Paginas = function() end
        Data.Tabs = {}
    end
    local Clean = {}
    for _, Info in ipairs(Data.Tabs) do
        if type(Info) == "table" and type(Info[1]) == "string" then table.insert(Clean, Info) end
    end
    Data.Tabs = Clean
    setmetatable(Data.Glifos, { __index = function() return "" end })
end
Config.FondoId, Config.FondoOpacidad, Config.TemaURL = Data.Fondo.Id, Data.Fondo.Opacidad, Data.Fondo.TemaURL

local W, H = 1052, 528
local PAGE_H = 352
local WIN_R = 14

local Env = (getgenv and getgenv()) or _G
if Env.SkarnCleanup then pcall(Env.SkarnCleanup) end
local Connections, Alive = {}, true
local function Connect(Signal, Fn)
    local C = Signal:Connect(Fn)
    table.insert(Connections, C)
    return C
end

local Settings = {
    PageTop = 12, SectionGap = 14,
    Particles = true, Stretch = true, Border = true, Toasts = true,
    Mute = false, Volume = 0.6, Scale = 1, BorderSpeed = 1, Dust = true, TouchRing = true, LowEnd = false,
}
Settings.PageTop = math.clamp(Config.EspacioArriba, 4, 24)
Settings.SectionGap = math.clamp(Config.EspacioSecciones, 8, 24)

local TAB_FRAME = Data.MarcoTab

local LoadAsset
do
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local Map = {}
for i = 1, 64 do Map[string.byte(B64, i)] = i - 1 end

local Native
do
    local Candidates = {
        function() return crypt.base64decode end,
        function() return crypt.base64.decode end,
        function() return base64.decode end,
        function() return base64_decode end,
        function() return syn.crypt.base64.decode end,
    }
    for _, Get in ipairs(Candidates) do
        local Ok, F = pcall(Get)
        if Ok and type(F) == "function" then
            local Done, Out = pcall(F, "QUJDREU=")
            if Done and Out == "ABCDE" then Native = F break end
        end
    end
end

local function Decode(Data)
    if Native then
        local Ok, Out = pcall(Native, Data)
        if Ok and type(Out) == "string" and #Out > 0 then return Out end
    end
    local Parts, Block, Count = {}, {}, 0
    local byte, char, floor = string.byte, string.char, math.floor
    for i = 1, #Data, 4 do
        local a, b, c, d = byte(Data, i, i + 3)
        local A, B, C, D = Map[a], Map[b], Map[c], Map[d]
        local n = A * 262144 + B * 4096 + (C or 0) * 64 + (D or 0)
        Block[Count + 1] = floor(n / 65536)
        if C == nil then
            Count = Count + 1
        elseif D == nil then
            Block[Count + 2] = floor(n / 256) % 256
            Count = Count + 2
        else
            Block[Count + 2] = floor(n / 256) % 256
            Block[Count + 3] = n % 256
            Count = Count + 3
        end
        if Count >= 3000 then
            Parts[#Parts + 1] = char(table.unpack(Block, 1, Count))
            Count = 0
        end
    end
    if Count > 0 then Parts[#Parts + 1] = char(table.unpack(Block, 1, Count)) end
    return table.concat(Parts)
end

function LoadAsset(File, Data)
    local Ok, Id = pcall(function()
        local Getter = getcustomasset or getsynasset
        if not (Getter and writefile) then return nil end
        if not (isfile and isfile(File)) then writefile(File, Decode(Data)) end
        return Getter(File)
    end)
    return (Ok and Id) or nil
end

end

local IconSheet = LoadAsset("skarn_icons_v3.png", Data.Imagenes.Iconos)
local PatternImage = LoadAsset("skarn_bg_v3.png", Data.Imagenes.Patron)
local SkullImage = LoadAsset("skarn_skull_v1.png", Data.Imagenes.Calavera)
local ArtSheet = LoadAsset("skarn_art_v2.png", Data.Imagenes.Arte)
local OkIcon = LoadAsset("skarn_ok_v1.png", Data.Imagenes.Ok)
local OffIcon = LoadAsset("skarn_off_v1.png", Data.Imagenes.Off)
local WarnIcon = LoadAsset("skarn_warn_v1.png", Data.Imagenes.Aviso)
local EmptyIcon = LoadAsset("skarn_x_v3.png", Data.Imagenes.Equis)

local SoundAPI
do
local SoundService = game:GetService("SoundService")
local Ok, Result = pcall(function()

local SOUNDS_B64 = {
    ["load"] = table.concat({
        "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",
        "RGhDKQAAAIC6PR0ysDw+yVrc5Da2qukKjGUB",
    }),
    ["release"] = table.concat({
        "T2dnUwACAAAAAAAAAAAAAAAAAAAAAB2bH1cBHgF2b3JiaXMAAAAAASJWAAAAAAAA7HYAAAAAAACpAU9nZ1MAAAAAAAAAAAAAAAAAAAEAAADx7HilDjD/////",
        "///////////FA3ZvcmJpcwYAAABmZm1wZWcBAAAAFgAAAGVuY29kZXI9TGF2YyBsaWJ2b3JiaXMBBXZvcmJpcyJCQ1YBAEAAABhCECoFrWOOOsgVIYwZoqBC",
        "yinHHULQIaMkQ4g6xjXHGGNHuWSKQsmB0JBVAABAAACkHFdQckkt55xzoxhXzHHoIOecc+UgZ8xxCSXnnHOOOeeSco4x55xzoxhXDnIpLeecc4EUR4pxpxjn",
        "nHOkHEeKcagY55xzbTG3knLOOeecc+Ygh1JyrjXnnHOkGGcOcgsl55xzxiBnzHHrIOecc4w1t9RyzjnnnHPOOeecc84555xzjDHnnHPOOeecc24x5xZzrjnn",
        "nHPOOeccc84555xzIDRkFQCQAACgoSiK4igOEBqyCgDIAAAQQHEUR5EUS7Ecy9EkDQgNWQUAAAEACAAAoEiGpEiKpViOZmmeJnqiKJqiKquyacqyLMuy67ou",
        "EBqyCgBIAABQURTFcBQHCA1ZBQBkAAAIYCiKoziO5FiSpVmeB4SGrAIAgAAABAAAUAxHsRRN8STP8jzP8zzP8zzP8zzP8zzP8zzP8zwNCA1ZBQAgAAAAgihk",
        "GANCQ1YBAEAAAAghGhlDnVISXAoWQhwRQx1CzkOppYPgKYUlY9JTrEEIIXzvPffee++B0JBVAAAQAABhFDiIgcckCCGEYhQnRHGmIAghhOUkWMp56CQI3YMQ",
        "Qrice8u59957IDRkFQAACADAIIQQQgghhBBCCCmklFJIKaaYYoopxxxzzDHHIIMMMuigk046yaSSTjrKJKOOUmsptRRTTLHlFmOttdacc69BKWOMMcYYY4wx",
        "xhhjjDHGGCMIDVkFAIAAABAGGWSQQQghhBRSSCmmmHLMMcccA0JDVgEAgAAAAgAAABxFUiRHciRHkiTJkixJkzzLszzLszxN1ERNFVXVVW3X9m1f9m3f1WXf",
        "9mXb1WVdlmXdtW1d1l1d13Vd13Vd13Vd13Vd13Vd14HQkFUAgAQAgI7kOI7kOI7kSI6kSAoQGrIKAJABABAAgKM4iuNIjuRYjiVZkiZplmd5lqd5mqiJHhAa",
        "sgoAAAQAEAAAAAAAgKIoiqM4jiRZlqZpnqd6oiiaqqqKpqmqqmqapmmapmmapmmapmmapmmapmmapmmapmmapmmapmmapmkCoSGrAAAJAAAdx3EcR3Ecx3Ek",
        "R5IkIDRkFQAgAwAgAABDURxFcizHkjRLszzL00TP9FxRNnVTV20gNGQVAAAIACAAAAAAAADHczzHczzJkzzLczzHkzxJ0zRN0zRN0zRN0zRN0zRN0zRN0zRN",
        "0zRN0zRN0zRN0zRN0zRN0zRN0zRNA0JDVgIAZAAAEJOQSk6xV0YpxiS0XiqkFJPUe6iYYkw67alCBikHuYdKIaWg094ypZBSDHunmELIGOqhg5AxhbDX2nPP",
        "vfceCA1ZEQBEAQAAxiDGEGPIMSYlgxIxxyRkUiLnnJROSialpFZazKSEmEqLkXNOSiclk1JaC6llkkprJaYCAAACHAAAAiyEQkNWBABRAACIMUgppBRSSjGn",
        "mENKKceUY0gp5ZxyTjnHmHQQKucYdA5KpJRyjjmnnHMSMgeVcw5CJp0AAIAABwCAAAuh0JAVAUCcAACAkHOKMQgRYxBCCSmFUFKqnJPSQUmpg5JSSanFklKM",
        "lXNSOgkpdRJSKinFWFKKLaRUY2kt19JSjS3GnFuMvYaUYi2p1Vpaq7nFWHOLNffIOUqdlNY6Ka2l1mpNrdXaSWktpNZiaS3G1mLNKcacMymthZZiK6nF2GLL",
        "NbWYc2kt1xRjzynGnmusucecgzCt1ZxayznFmHvMseeYcw+Sc5Q6Ka11UlpLrdWaWqs1k9Jaaa3GkFqLLcacW4sxZ1JaLKnFWFqKMcWYc4st19BarinGnFOL",
        "Ocdag5Kx9l5aqznFmHuKreeYczA2x547SrmW1nourfVecy5C1tyLaC3n1GoPKsaec87B2NyDEK3lnGrsPcXYe+45GNtz8K3W4FvNRcicg9C5+KZ7MEbV2oPM",
        "tQiZcxA66CJ08Ml4lGoureVcWus91hp8zTkI0VruKcbeU4u9156bsL0HIVrLPcXYg4ox+JpzMDrnYlStwcecg5C1FqF7L0rnIJSqtQeZa1Ay1yJ08MXooIsv",
        "AABgwAEAIMCEMlBoyIoAIE4AgEHIOaUYhEopCKGElEIoKVWMSciYg5IxJ6WUUloIJbWKMQiZY1Iyx6SEEloqJbQSSmmplNJaKKW1llqMKbUWQymphVJaK6W0",
        "llqqMbVWY8SYlMw5KZljUkoprZVSWqsck5IxKKmDkEopKcVSUouVc1Iy6Kh0EEoqqcRUUmmtpNJSKaXFklJsKcVUW4u1hlJaLKnEVlJqMbVUW4sx14gxKRlz",
        "UjLnpJRSUiultJY5J6WDjkrmoKSSUmulpBQz5qR0DkrKIKNSUootpRJTKKW1klJspaTWWoy1ptRaLSW1VlJqsZQSW4sx1xZLTZ2U1koqMYZSWmsx5ppaizGU",
        "ElspKcaSSmytxZpbbDmGUlosqcRWSmqx1ZZja7Hm1FKNKbWaW2y5xpRTj7X2nFqrNbVUY2ux5lhbb7XWnDsprYVSWislxZhai7HFWHMoJbaSUmylpBhbbLm2",
        "FmMPobRYSmqxpBJjazHmGFuOqbVaW2y5ptRirbX2HFtuPaUWa4ux5tJSjTXX3mNNORUAADDgAAAQYEIZKDRkJQAQBQAAGMMYYxAapZxzTkqDlHPOScmcgxBC",
        "SplzEEJIKXNOQkotZc5BSKm1UEpKrcUWSkmptRYLAAAocAAACLBBU2JxgEJDVgIAUQAAiDFKMQahMUYp5yA0xijFGIRKKcack1ApxZhzUDLHnINQSuaccxBK",
        "CSGUUkpKIYRSSkmpAACAAgcAgAAbNCUWByg0ZEUAEAUAABhjnDPOIQqdpc5SJKmj1lFrKKUaS4ydxlZ767nTGnttuTeUSo2p1o5ry7nV3mlNPbccCwAAO3AA",
        "ADuwEAoNWQkA5AEAEMYoxZhzzhmFGHPOOecMUow555xzijHnnIMQQsWYc85BCCFzzjkIoYSSOecchBBK6JyDUEoppXTOQQihlFI65yCEUkopnXMQSimllAIA",
        "gAocAAACbBTZnGAkqNCQlQBAHgAAYAxCzklprWHMOQgt1dgwxhyUlGKLnIOQUou5RsxBSCnGoDsoKbUYbPCdhJRaizkHk1KLNefeg0iptZqDzj3VVnPPvfec",
        "Yqw1595zLwAAd8EBAOzARpHNCUaCCg1ZCQDkAQAQCCnFmHPOGaUYc8w554xSjDHmnHOKMcacc85BxRhjzjkHIWPMOecghJAx5pxzEELonHMOQgghdM45ByGE",
        "EDrnoIMQQgidcxBCCCGEAgCAChwAAAJsFNmcYCSo0JCVAEA4AAAAIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQggh",
        "hBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEELonHPOOeecc84555xzzjnnnHPOOScA",
        "yLfCAcD/wcYZVpLOCkeDCw1ZCQCEAwAACkEopWIQSiklkk46KZ2TUEopkYNSSumklFJKCaWUUkoIpZRSSggdlFJCKaWUUkoppZRSSimllFI6KaWUUkoppZTK",
        "OSmlk1JKKaVEzkkpIZRSSimlhFJKKaWUUkoppZRSSimllFJKKaWEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQCALgbHAAgEmycYSXprHA0",
        "uNCQlQBASAAAoBRzjkoIKZSQUqiYoo5CKSmkUkoKEWPOSeochVBSKKmDyjkIpaSUQiohdc5BByWFkFIJIZWOOugolFBSKiWU0jkopYQUSkoplZBCSKl0lFIo",
        "JZWUQiohlVJKSCWVEEoKnaRUSgqppFRSCJ10kEInJaSSSgqpk5RSKiWllEpKJXRSQioppRBCSqmUEEpIKaVOUkmppBRCKCGFlFJKJaWSSkohlVRCCaWklFIo",
        "oaRUUkoppZJSKQAA4MABACDACDrJqLIIG0248AAUGrISACADAECUdNZpp0kiCDFFmScNKcYgtaQswxBTkonxFGOMOShGQw4x5JQYF0oIoYNiPCaVQ8pQUbm3",
        "1DkFxRZjfO+xFwEAAAgCAASEBAAYICiYAQAGBwgjBwIdAQQObQCAgQiZCQwKocFBJgA8QERIBQCJCYrShS4IIYJ0EWTxwIUTN5644YQObRAAAAAAABAA8AEA",
        "kFAAERHRzFVYXGBkaGxwdHh8gIQEAAAAAAAIAHwAACQiQERENHMVFhcYGRobHB0eHyAhAQAAAAAAAAAAQEBAAAAAAAAgAAAAQEBPZ2dTAATABwAAAAAAAAAA",
        "AAACAAAAIeQ3SgZQR0hOXwF82cyx99w+AArKUv3P5dG0io6cbR0H50aQZjDHHNOd/7SZeGkATSyEHdpeClMD0Po8FdcidHjlJnnL4//c7zURlwyVKj8bviW/",
        "4VcHjs0OA0zTSxKn666fAAup5tdP44oEEItjH2OA24oQL5qb8ePmzei0s05if4xN6XZidpZ8WKLm+liAZJLH1fLJVOTn1I57eNFm8l1uWombXjbf7hk9FRlu",
        "2h0JAAiAcBKTnZ1XP6zwIgAAACpP1wMAoMqUAoCnhm84F/czfMnDG0y6JljoXCdyOQGUcUYZv9SpAgUaflia3LcvczaCLo/2kCDkJAkAiAcAAOjjer3zVjpp",
        "JhRwtPJOeae0o22/ubPYAVtBTPbILgeWgSUmu+yap7zD0c5rnvKOxiLRiSUW2QkKfriy615VnMBZ0862bScJgHqeovsTPkXqvFOnvX3f4zAA/DLbfeO3lnrm",
        "qeck+6Zdmy0tdZP8LLJvYm22tOQm+S7sFVbT0pJF4lbtRzssUchOOyzhKV06LOEpTzoasQAO",
    }),
    ["open"] = table.concat({
        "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",
        "wJsiAKgC",
    }),
    ["close"] = table.concat({
        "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",
        "HRINx0kACJcB",
    }),
    ["ready"] = table.concat({
        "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",
    }),
}
for Name, Value in pairs(Data.Sonidos) do SOUNDS_B64[Name] = Value end

local Sounds, LastSound = {}, {}
local API = { Count = 0 }
task.spawn(function()
if not (type(Env.SkarnBoot) == "table" and Env.SkarnBoot.Active) then task.wait(0.8) end
local Count = 0
local Order, Seen = { "release", "ready", "tick", "load", "open", "click" }, {}
for _, Name in ipairs(Order) do Seen[Name] = true end
for Name in pairs(SOUNDS_B64) do if not Seen[Name] then table.insert(Order, Name) end end
for _, Name in ipairs(Order) do
    local Data = SOUNDS_B64[Name]
    if Data then
    local Id = LoadAsset("skarn_snd4_" .. Name .. ".ogg", Data)
    if Id then
        local Ok, S = pcall(function()
            local S = Instance.new("Sound")
            S.Name = "Skarn_" .. Name
            S.SoundId = Id
            S.Parent = SoundService
            return S
        end)
        if Ok then Sounds[Name] = S Count = Count + 1 end
    end
    task.wait(0.05)
    end
end
API.Count = Count
API.Done = true
for Name in pairs(SOUNDS_B64) do SOUNDS_B64[Name] = nil end
Data.Sonidos = {}
end)

local Alias = Data.AliasSonidos

function API.Play(Name, Pitch, Volume)
    local Key = Alias[Name] or Name
    local S = Sounds[Key]
    if not S then return end
    local Now = os.clock()
    if LastSound[Key] and Now - LastSound[Key] < 0.04 then return end
    LastSound[Key] = Now
    pcall(function()
        S.Volume = Volume or 0.6
        S.PlaybackSpeed = Pitch or 1
        SoundService:PlayLocalSound(S)
    end)
end

function API.Destroy()
    for _, S in pairs(Sounds) do pcall(function() S:Destroy() end) end
    Sounds = {}
end

return API
end)
if Ok then SoundAPI = Result end
end

local function Play(Name, Pitch)
    if not SoundAPI or Settings.Mute or Settings.Volume <= 0 then return end
    pcall(SoundAPI.Play, Name, Pitch, Settings.Volume)
end

local function SoundStatus()
    if not SoundAPI or not SoundAPI.Done then return "Loading" end
    return SoundAPI.Count > 0 and "Loaded" or "Not supported"
end

local function RGB(r, g, b) return Color3.fromRGB(r, g, b) end
local WHITE, TEXT, SOFT, DIM = RGB(255, 255, 255), RGB(255, 255, 255), RGB(200, 200, 200), RGB(104, 104, 104)
local STAT_HEAD = RGB(150, 150, 150)
local NOTE_TEXT = RGB(203, 213, 225)

local AccentList = { White = RGB(255, 255, 255) }
local AccentOrder = { "White" }
local Accent, AccentName, Accented = AccentList.White, "White", {}
local function OnAccent(Fn) table.insert(Accented, Fn) Fn(Accent) end
local function SetAccent(Name)
    Accent, AccentName = AccentList[Name], Name
    for _, Fn in ipairs(Accented) do Fn(Accent) end
end

local function New(Class, Props, Parent)
    local O = Instance.new(Class)
    if O:IsA("GuiObject") then O.BorderSizePixel = 0 end
    for k, v in pairs(Props) do O[k] = v end
    O.Parent = Parent
    return O
end

local TweenInfos = {}
local function InfoFor(Time, Style, Delay)
    local ByStyle = TweenInfos[Style]
    if not ByStyle then ByStyle = {} TweenInfos[Style] = ByStyle end
    local ByTime = ByStyle[Time]
    if not ByTime then ByTime = {} ByStyle[Time] = ByTime end
    local Info = ByTime[Delay]
    if not Info then
        Info = TweenInfo.new(Time, Style, Enum.EasingDirection.Out, 0, false, Delay)
        ByTime[Delay] = Info
    end
    return Info
end

local function Tw(Obj, Time, Props, Style, Delay)
    local T = TweenService:Create(Obj, InfoFor(Time, Style or Enum.EasingStyle.Cubic, Delay or 0), Props)
    T:Play()
    return T
end

local function Corner(Obj, R) return New("UICorner", { CornerRadius = UDim.new(0, R) }, Obj) end

local function Seq(List)
    local K = {}
    for i, v in ipairs(List) do K[i] = ColorSequenceKeypoint.new(v[1], RGB(v[2], v[2], v[2])) end
    return ColorSequence.new(K)
end

local IconFade = ColorSequence.new({
    ColorSequenceKeypoint.new(0, RGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, RGB(178, 178, 182)),
    ColorSequenceKeypoint.new(1, RGB(70, 70, 74)),
})

local TitleStops = { RGB(255, 255, 255), RGB(215, 215, 220), RGB(115, 115, 120) }

local LetterWidths = {}
local MeasureService = game:GetService("TextService")
local MeasureBox = Vector2.new(1000, 1000)
local function TitleLetters(Parent, Str, SizePx)
    local Gap = math.max(1, math.floor(SizePx * 0.06))
    local Items, Total = {}, 0
    local Widths = LetterWidths[SizePx]
    if not Widths then Widths = {} LetterWidths[SizePx] = Widths end
    for Ch in string.gmatch(Str, ".") do
        local Wd = Widths[Ch]
        if not Wd then
            Wd = MeasureService:GetTextSize(Ch, SizePx, Enum.Font.GothamBold, MeasureBox).X
            Widths[Ch] = Wd
        end
        table.insert(Items, { Ch = Ch, W = Wd })
        Total = Total + Wd + Gap
    end
    local Holder = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -14, 1, 0) }, Parent)
    local X = 0
    for _, It in ipairs(Items) do
        local T = math.clamp((X + It.W / 2) / math.max(Total, 1), 0, 1)
        local Color = T < 0.6 and TitleStops[1]:Lerp(TitleStops[2], T / 0.6) or TitleStops[2]:Lerp(TitleStops[3], (T - 0.6) / 0.4)
        New("TextLabel", {
            BackgroundTransparency = 1,
            Text = It.Ch,
            TextSize = SizePx,
            TextColor3 = Color,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Position = RealUDim2.new(0, X, 0, 0),
            Size = RealUDim2.new(0, It.W + 2, 1, 0)
        }, Holder)
        X = X + It.W + Gap
    end
    return Holder
end

local function Apply(Obj, Props, Time)
    if not Time or Time <= 0 then
        for K, V in pairs(Props) do Obj[K] = V end
    else
        Tw(Obj, Time, Props)
    end
end

local function Gradient(Obj, List, Rotation)
    return New("UIGradient", { Color = Seq(List), Rotation = Rotation or 0 }, Obj)
end

local function Fade(Obj, A, B, C, Rotation)
    return New("UIGradient", { Rotation = Rotation or 0, Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, A), NumberSequenceKeypoint.new(0.5, B), NumberSequenceKeypoint.new(1, C),
    }) }, Obj)
end

local Flowing = {}
local BuildThread, BuildPage = nil, nil
local SOFT_FLOW = { { 0, 168 }, { 0.25, 78 }, { 0.5, 48 }, { 0.75, 112 }, { 1, 168 } }
local function Outline(Obj, Thickness, List, Rotation)
    local S = New("UIStroke", { Color = WHITE, Thickness = Thickness * 1.34 * K, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Obj)
    local G = Gradient(S, List or SOFT_FLOW, Rotation or 35)
    local Entry = { G = G, Offset = (Rotation or 35) + (#Flowing * 47) % 360 }
    if BuildThread and coroutine.running() == BuildThread then Entry.Page = BuildPage end
    table.insert(Flowing, Entry)
    return S, G
end

local FLOW = { { 0, 12 }, { 0.22, 172 }, { 0.42, 28 }, { 0.58, 28 }, { 0.78, 172 }, { 1, 12 } }
local function FlowStroke(Obj, Thickness, Offset)
    return (Outline(Obj, Thickness, FLOW, Offset or 0))
end

local PAGE_FLOW = { { 0, 230 }, { 0.2, 60 }, { 0.5, 30 }, { 0.8, 60 }, { 1, 230 } }
local function Panel(Parent, X, Y, Wd, Ht, Radius, Class, Plain)
    local P = New(Class or "Frame", { Position = UDim2.new(0, X, 0, Y), Size = UDim2.new(0, Wd, 0, Ht),
        BackgroundColor3 = WHITE, BackgroundTransparency = 0.3 }, Parent)
    if Class == "TextButton" then P.Text = "" P.AutoButtonColor = false end
    Corner(P, Radius or 11)
    Gradient(P, { { 0, 30 }, { 0.5, 18 }, { 1, 12 } }, 75)
    if not Plain then
        local S = Outline(P, 2)
        OnAccent(function(C) S.Color = C end)
    end
    return P
end

local function Flat(Parent, X, Y, Wd, Ht, Radius, Class)
    local P = New(Class or "Frame", { Position = UDim2.new(0, X, 0, Y), Size = UDim2.new(0, Wd, 0, Ht),
        BackgroundColor3 = RGB(26, 26, 26), BackgroundTransparency = 0.25 }, Parent)
    if Class == "TextButton" then P.Text = "" P.AutoButtonColor = false end
    Corner(P, Radius or 8)
    OnAccent(function(C) P.BackgroundColor3 = RGB(22, 22, 22):Lerp(C, 0.08) end)
    return P
end

local function Jura(Weight) return Font.new("rbxasset://fonts/families/Jura.json", Weight or Enum.FontWeight.Medium) end

local function Label(Parent, Str, Size, X, Y, Wd, Ht, Color, AlignX)
    return New("TextLabel", { BackgroundTransparency = 1, Text = Str, TextSize = FS(Size), TextColor3 = Color or TEXT,
        Position = UDim2.new(0, X, 0, Y), Size = UDim2.new(0, Wd, 0, Ht), FontFace = Jura(),
        TextXAlignment = AlignX or Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.None }, Parent)
end

local Names, Glyphs = Data.NombresIconos, Data.Glifos
local Cells = {}
for i, N in ipairs(Names) do Cells[N] = i - 1 end

local FrameGuard = { List = {}, Started = false, Bad = false }
local function BreakFrame(Image, Fill)
    Image.Image = ""
    New("UIStroke", { Color = WHITE, Transparency = 0.6, Thickness = 1.5 * K,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Fill)
end
local function GuardFrame(Image, Fill)
    if FrameGuard.Bad then
        BreakFrame(Image, Fill)
        return
    end
    table.insert(FrameGuard.List, { Image, Fill })
    if FrameGuard.Started then return end
    FrameGuard.Started = true
    task.spawn(function()
        pcall(function()
            ContentProvider:PreloadAsync({ Image }, function(_, Status)
                pcall(function()
                    if Alive and Status ~= Enum.AssetFetchStatus.Success then
                        FrameGuard.Bad = true
                        for _, E in ipairs(FrameGuard.List) do BreakFrame(E[1], E[2]) end
                    end
                end)
            end)
        end)
    end)
end

local CustomIcons = {}
for Name, Value in pairs(Data.IconosExtra) do CustomIcons[Name] = LoadAsset("skarn_" .. Name .. "_v1.png", Value) end
Data.IconosExtra, Data.Imagenes = {}, {}

local function Icon(Parent, Name, Size, X, Y, Color)
    local O
    if CustomIcons[Name] then
        O = New("ImageLabel", { BackgroundTransparency = 1, Image = CustomIcons[Name], ImageColor3 = Color or TEXT,
            ScaleType = Enum.ScaleType.Fit }, Parent)
    elseif IconSheet and Cells[Name] then
        local i = Cells[Name]
        O = New("ImageLabel", { BackgroundTransparency = 1, Image = IconSheet, ImageColor3 = Color or TEXT,
            ImageRectSize = Vector2.new(56, 56), ImageRectOffset = Vector2.new((i % 5) * 56, math.floor(i / 5) * 56) }, Parent)
    else
        O = New("TextLabel", { BackgroundTransparency = 1, Text = Glyphs[Name], TextColor3 = Color or TEXT,
            TextSize = FS(math.floor(Size * 0.85)), Font = Enum.Font.GothamBold }, Parent)
    end
    O.Position = UDim2.new(0, X, 0, Y)
    O.Size = UDim2.new(0, Size, 0, Size)
    return O
end

local function SetIcon(O, Name)
    if O:IsA("ImageLabel") and Cells[Name] and not CustomIcons[Name] then
        local i = Cells[Name]
        O.ImageRectOffset = Vector2.new((i % 5) * 56, math.floor(i / 5) * 56)
    else
        O.Text = Glyphs[Name]
    end
end

local function Skull(Parent, Size, X, Y)
    if SkullImage then
        return New("ImageLabel", { BackgroundTransparency = 1, Image = SkullImage, ScaleType = Enum.ScaleType.Fit,
            Position = UDim2.new(0, X, 0, Y), Size = UDim2.new(0, Size, 0, Size) }, Parent)
    end
    local L = Label(Parent, "💀", math.floor(Size * 0.75), X, Y, Size, Size, TEXT, Enum.TextXAlignment.Center)
    L.TextTruncate = Enum.TextTruncate.None
    return L
end

local ART_CELL = { fps = 0, wifi = 1, arrow = 2 }
local ART_BACKUP = { fps = "bolt", wifi = "wifi", arrow = "back" }
local function Art(Parent, Name, Size, X, Y)
    if not ArtSheet then return Icon(Parent, ART_BACKUP[Name], Size, X, Y, WHITE) end
    return New("ImageLabel", { BackgroundTransparency = 1, Image = ArtSheet,
        ImageRectSize = Vector2.new(128, 128), ImageRectOffset = Vector2.new(ART_CELL[Name] % 5 * 128, math.floor(ART_CELL[Name] / 5) * 128),
        Position = UDim2.new(0, X, 0, Y), Size = UDim2.new(0, Size, 0, Size) }, Parent)
end

local ImageToken = setmetatable({}, { __mode = "k" })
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

local function IsPress(Input)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
end

local function Spring(Value, Speed, Damping, Eps) return { x = Value, v = 0, t = Value, s = Speed, d = Damping, e = Eps or 0.0005 } end
local function Step(S, Dt)
    local Err = S.t - S.x
    if Err == 0 and S.v == 0 then return S.x end
    local E = S.e
    if Err < E and Err > -E and S.v < E * 8 and S.v > -E * 8 then
        S.x, S.v = S.t, 0
        return S.x
    end
    local N = math.max(1, math.ceil(Dt * 120))
    local h = Dt / N
    for _ = 1, N do
        S.v = S.v + ((S.t - S.x) * S.s * S.s - 2 * S.d * S.s * S.v) * h
        S.x = S.x + S.v * h
    end
    return S.x
end
local function Main()
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SkarnLabsGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 50
local Mounted = pcall(function() ScreenGui.Parent = (gethui and gethui()) or CoreGui end)
if not Mounted or not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local function Cleanup()
    Alive = false
    for _, C in ipairs(Connections) do C:Disconnect() end
    if SoundAPI and SoundAPI.Destroy then pcall(SoundAPI.Destroy) end
    ScreenGui:Destroy()
    if Env.SkarnToasts then Env.SkarnToasts:Destroy() end
end
Env.SkarnCleanup = Cleanup

local function ViewSize()
    local V = ScreenGui.AbsoluteSize
    if V.X < 10 or V.Y < 10 then V = workspace.CurrentCamera.ViewportSize end
    return V
end

do
    local V = ViewSize()
    if ScreenGui.AbsoluteSize.Y < 10 then
        local Ok, Inset = pcall(function() return GuiService:GetGuiInset() end)
        if Ok then V = V - Vector2.new(0, Inset.Y) end
    end
    K = math.clamp(math.min(V.X * 0.8 / W, V.Y * 0.849 / H), 0.2, 3)
end

local Notify
do
local ToastGui = Instance.new("ScreenGui")
ToastGui.Name = "SkarnLabsToasts"
ToastGui.ResetOnSpawn = false
ToastGui.IgnoreGuiInset = true
ToastGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ToastGui.DisplayOrder = 60
ToastGui.Parent = ScreenGui.Parent
Env.SkarnToasts = ToastGui
local ToastW, ToastH, ToastGap = 330, 76, 10
local ToastHolder = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.045, 0, 1, -14),
    Size = UDim2.new(0, ToastW, 0, 3 * (ToastH + ToastGap)), BackgroundTransparency = 1 }, ToastGui)
local Toasts = {}

local function SlotY(Index)
    return 3 * (ToastH + ToastGap) - (#Toasts - Index + 1) * (ToastH + ToastGap) + ToastGap
end

local function Restack()
    for i, T in ipairs(Toasts) do Tw(T, 0.55, { Position = UDim2.new(0, 0, 0, SlotY(i)) }) end
end

local function Dismiss(T)
    for i, O in ipairs(Toasts) do
        if O == T then
            table.remove(Toasts, i)
            Tw(T, 0.4, { Position = UDim2.new(0, 0, 0, SlotY(i) + 170) }, Enum.EasingStyle.Quint, 0)
            task.delay(0.37, function() T:Destroy() end)
            Restack()
            return
        end
    end
end

local function Arm(T)
    local Bar = T:FindFirstChild("Bar")
    T:SetAttribute("Stamp", (T:GetAttribute("Stamp") or 0) + 1)
    local Mine = T:GetAttribute("Stamp")
    Bar.Size = UDim2.new(1, -28, 0, 3)
    Tw(Bar, 2.3, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
    task.delay(2.4, function()
        if Alive and T.Parent and T:GetAttribute("Stamp") == Mine then Dismiss(T) end
    end)
end

local function BarColor(Kind)
    if Kind == "ok" then return RGB(34, 197, 94) end
    if Kind == "off" then return RGB(239, 68, 68) end
    return RGB(245, 158, 11)
end

function Notify(Title, Body, Kind)
    if not Settings.Toasts then return end
    for _, O in ipairs(Toasts) do
        local Name = O:FindFirstChild("Title")
        if Name and Name.Text == Title then
            O:FindFirstChild("Body").Text = Body
            local Strip = O:FindFirstChild("Bar")
            if Strip then Strip.BackgroundColor3 = BarColor(Kind) end
            local Pic = O:FindFirstChild("Icon")
            if Pic then Pic.Image = (Kind == "ok" and OkIcon) or (Kind == "off" and OffIcon) or WarnIcon or "" end
            Arm(O)
            return
        end
    end
    local T = Panel(ToastHolder, 0, SlotY(#Toasts + 1) + 170, ToastW, ToastH, 5)
    T.BackgroundTransparency = 0.6
    local Picture = (Kind == "ok" and OkIcon) or (Kind == "off" and OffIcon) or WarnIcon
    if Picture then
        New("ImageLabel", { Name = "Icon", Position = UDim2.new(0, 16, 0, 16), Size = UDim2.new(0, 42, 0, 42), BackgroundTransparency = 1, Image = Picture }, T)
    else
        Label(T, "!", 34, 16, 14, 42, 46, RGB(255, 200, 30), Enum.TextXAlignment.Center)
    end
    local Head = Label(T, Title, 22, 72, 9, ToastW - 90, 28, WHITE)
    pcall(function() Head.Font = Enum.Font.BuilderSansBold end)
    Head.Name = "Title"
    local BodyText = Label(T, Body, 16, 72, 37, ToastW - 90, 22, NOTE_TEXT)
    BodyText.Name = "Body"
    pcall(function() BodyText.Font = Enum.Font.BuilderSans end)
    local Bar = New("Frame", { Name = "Bar", Position = UDim2.new(0, 14, 1, -11), Size = UDim2.new(1, -28, 0, 3),
        BackgroundColor3 = BarColor(Kind), BorderSizePixel = 0 }, T)
    Corner(Bar, 2)
    table.insert(Toasts, T)
    if #Toasts > 3 then table.remove(Toasts, 1):Destroy() end
    Restack()
    Arm(T)
end
end

local function Copy(Name, Value)
    local Ok = pcall(function()
        local F = setclipboard or toclipboard
        assert(F)
        F(tostring(Value))
    end)
    Play(Ok and "copy" or "error")
    Notify(Ok and "Copied" or "Could not copy", Ok and Name or "Your executor does not allow it")
end

local Floating = New("CanvasGroup", { Name = "OpenHub", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2),
    Size = UDim2.new(0, 104, 0, 84), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 100 }, ScreenGui)
local Box = New("Frame", { Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(1, -8, 1, -8),
    BackgroundColor3 = RGB(14, 14, 17), BackgroundTransparency = 0.12 }, Floating)
Corner(Box, 15)
FlowStroke(Box, 1.2, 0)
Box.BackgroundTransparency = 0.45
local ButtonSkull = Skull(Box, 60, 0, 0)
ButtonSkull.AnchorPoint = Vector2.new(0.5, 0.5)
ButtonSkull.Position = UDim2.new(0.5, 0, 0.5, 0)
ButtonSkull.Size = UDim2.new(0.84, 0, 0.94, 0)
if ButtonSkull:IsA("ImageLabel") then ButtonSkull.ScaleType = Enum.ScaleType.Stretch end
local FloatScale = New("UIScale", { Scale = 1 }, Floating)
local Hit = New("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 10 }, Floating)

local MenuOpen = false
local function RestScale() return MenuOpen and 0.4 or 1 end
local function SetFloating(Bool)
    MenuOpen = not Bool
    if Bool then Floating.Visible = true end
    Tw(FloatScale, 0.3, { Scale = RestScale() })
    Tw(Floating, 0.22, { GroupTransparency = Bool and 0 or 1 }, Enum.EasingStyle.Sine)
    if not Bool then
        task.delay(0.32, function() if MenuOpen then Floating.Visible = false end end)
    end
end

local Live = {}
local Window = New("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = RealUDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, W, 0, H),
    BackgroundColor3 = WHITE, BackgroundTransparency = 0.2, Visible = false, ZIndex = 5 }, ScreenGui)
Corner(Window, WIN_R)
Gradient(Window, { { 0, 25 }, { 0.35, 13 }, { 0.7, 9 }, { 1, 21 } }, 55)
local WindowStroke = FlowStroke(Window, 1.6, 30)
local WindowScale = New("UIScale", { Scale = 0.5 }, Window)
local DragArea = New("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 1 }, Window)

local Wallpaper = New("ImageLabel", { Name = "Wallpaper", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
    ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1 - Config.FondoOpacidad / 100, ZIndex = 1 }, Window)
Corner(Wallpaper, WIN_R)
local ColorFade = New("Frame", { Name = "ColorFade", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.84, ZIndex = 1 }, Window)
Corner(ColorFade, WIN_R)
New("UIGradient", { Rotation = 38, Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, RGB(120, 120, 126)),
    ColorSequenceKeypoint.new(0.35, RGB(238, 238, 242)),
    ColorSequenceKeypoint.new(0.7, RGB(150, 150, 156)),
    ColorSequenceKeypoint.new(1, RGB(70, 70, 76)),
}) }, ColorFade)
local Shade = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = RGB(0, 0, 0), ZIndex = 1 }, Window)
Corner(Shade, WIN_R)
Fade(Shade, 0.72, 0.84, 0.9, 90)

local Boot = type(Env.SkarnBoot) == "table" and Env.SkarnBoot or nil
local HttpService = game:GetService("HttpService")
local SAVED_FILE = "skarn_theme.json"
local BgState = { Id = "", Anim = nil, Opacity = Config.FondoOpacidad }

local function IsSheet(S)
    return type(S) == "table" and tonumber(S.frameSizeX) ~= nil and tonumber(S.frameSizeY) ~= nil and tonumber(S.columns) ~= nil
end

local function NormalizeBg(Source)
    if type(Source) ~= "table" then return nil end
    local Out = {}
    local F = Source.Fondo
    if type(F) == "table" then
        Out.Id = F.Id or F.id
        Out.Sheet = F
    elseif F ~= nil then
        Out.Id = F
    end
    Out.Id = Out.Id or Source.Id or Source.FondoId
    Out.Sheet = Out.Sheet or Source.Sheet
    Out.Opacity = tonumber(Source.Opacity or Source.FondoOpacidad)
    if Out.Id == nil or string.gsub(tostring(Out.Id), "%s", "") == "" then return nil end
    return Out
end

local function ReadSavedBg()
    local Ok, Data = pcall(function()
        if isfile and readfile and isfile(SAVED_FILE) then
            return HttpService:JSONDecode(readfile(SAVED_FILE))
        end
    end)
    if Ok then return NormalizeBg(Data) end
    return nil
end

local function SaveBg(Id, Sheet)
    pcall(function()
        if writefile then
            writefile(SAVED_FILE, HttpService:JSONEncode({ Id = tostring(Id), Sheet = Sheet, Opacity = BgState.Opacity }))
        end
    end)
end

local function ClearSavedBg()
    pcall(function()
        if isfile and isfile(SAVED_FILE) then
            if delfile then delfile(SAVED_FILE) elseif writefile then writefile(SAVED_FILE, "") end
        end
    end)
end

local function SetBackground(Id, Sheet, Opacity)
    BgState.Anim = nil
    BgState.Id = Id
    if IsSheet(Sheet) then
        local Cols = math.max(1, math.floor(tonumber(Sheet.columns)))
        local Lines = math.max(1, math.floor(tonumber(Sheet.rows) or 1))
        local Start = 0
        if Boot and type(Boot.BgTime) == "function" then
            local Ok, Value = pcall(Boot.BgTime)
            if Ok and type(Value) == "number" then Start = Value end
        end
        Wallpaper.ImageRectSize = Vector2.new(tonumber(Sheet.frameSizeX), tonumber(Sheet.frameSizeY))
        Wallpaper.ImageRectOffset = Vector2.new(0, 0)
        BgState.Anim = { FX = tonumber(Sheet.frameSizeX), FY = tonumber(Sheet.frameSizeY), Cols = Cols,
            Total = math.max(1, math.floor(tonumber(Sheet.totalFrames) or Cols * Lines)),
            Rate = math.max(1, tonumber(Sheet.frameRate) or 24), T = Start, Last = -1 }
    else
        Wallpaper.ImageRectSize = Vector2.new(0, 0)
        Wallpaper.ImageRectOffset = Vector2.new(0, 0)
    end
    Shade.Visible = not (IsSheet(Sheet) and Sheet.noGradient == true)
    ColorFade.Visible = (string.gsub(tostring(Id or ""), "%s", "")) == ""
    if Opacity then
        BgState.Opacity = Opacity
        Wallpaper.ImageTransparency = 1 - Opacity / 100
    end
    SetCustomImage(Wallpaper, Id)
end

local DefaultTheme = { Id = Config.FondoId, Opacity = Config.FondoOpacidad }
do
    local Tema = Boot and Boot.Tema
    if not Boot and Config.TemaURL ~= "" then
        pcall(function()
            local Data = game:HttpGet(Config.TemaURL .. "?t=" .. math.floor(os.clock() * 1000), true)
            local Result = loadstring(Data)()
            if type(Result) == "table" then Tema = Result.Tema end
        end)
    end
    local FromTema = NormalizeBg(Tema)
    if FromTema then DefaultTheme = FromTema end
    local Chosen = ReadSavedBg() or DefaultTheme
    SetBackground(Chosen.Id, Chosen.Sheet, Chosen.Opacity or Config.FondoOpacidad)
end

local PatternLayer = nil
if PatternImage then
    local Bg = New("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = PatternImage,
        ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.new(0, 112, 0, 112), ZIndex = 1 }, Window)
    Corner(Bg, WIN_R)
    Fade(Bg, 0.97, 0.94, 0.84, 65)
    PatternLayer = Bg
    OnAccent(function(C) Bg.ImageColor3 = C:Lerp(WHITE, 0.2) end)
end
local Glow = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = WHITE, ZIndex = 1 }, Window)
Corner(Glow, WIN_R)
Fade(Glow, 1, 0.996, 0.94, 80)
OnAccent(function(C) Glow.BackgroundColor3 = C end)

local Veil, VeilTarget, VeilActive = 0, 0, false
local function ApplyVeil()
    local Base = 1 - BgState.Opacity / 100
    Wallpaper.ImageTransparency = Base + (1 - Base) * Veil
    Shade.BackgroundTransparency = Veil
    ColorFade.BackgroundTransparency = 0.84 + 0.16 * Veil
    Glow.BackgroundTransparency = Veil
    if PatternLayer then PatternLayer.ImageTransparency = Veil end
    WindowStroke.Transparency = Veil
end

local DustLayer = New("Frame", { Size = UDim2.new(1, -20, 1, -20), Position = UDim2.new(0, 10, 0, 10),
    BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1 }, Window)
local Dust = {}
for i = 1, 12 do
    local S = math.random(3, 6)
    local D = New("Frame", { Size = UDim2.new(0, S, 0, S), BackgroundColor3 = WHITE, BackgroundTransparency = 0.7 + math.random() * 0.2 }, DustLayer)
    Corner(D, 4)
    Dust[i] = { F = D, X = math.random(), Y = math.random(), V = 0.012 + math.random() * 0.02, P = math.random() * 6 }
end

local Content = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, W, 0, H), BackgroundTransparency = 1, ZIndex = 2, Visible = false }, Window)

local State = { Busy = false, ActiveSlider = nil, OpenDrop = nil }
local function Hold(Obj) Connect(Obj.InputBegan, function(Input) if IsPress(Input) then State.Busy = true end end) end

local function Press(Button, Amount)
    local Sc = New("UIScale", { Scale = 1 }, Button)
    Connect(Button.InputBegan, function(Input) if IsPress(Input) then Tw(Sc, 0.08, { Scale = Amount or 0.95 }) end end)
    Connect(Button.InputEnded, function(Input) if IsPress(Input) then Tw(Sc, 0.25, { Scale = 1 }) end end)
end

local function Halo(Parent, X, Y, From, To, Color)
    local R = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = RealUDim2.new(X.Scale, X.Offset, Y.Scale, Y.Offset),
        Size = UDim2.new(0, From, 0, From), BackgroundColor3 = Color or Accent, BackgroundTransparency = 0.55, ZIndex = 5 }, Parent)
    Corner(R, 200)
    Tw(R, 0.5, { Size = UDim2.new(0, To, 0, To), BackgroundTransparency = 1 })
    task.delay(0.52, function() R:Destroy() end)
end
local function Flash(Button, Radius)
    local F = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Accent, BackgroundTransparency = 0.6, ZIndex = 6 }, Button)
    Corner(F, Radius or 9)
    Tw(F, 0.45, { BackgroundTransparency = 1 })
    task.delay(0.47, function() F:Destroy() end)
end

local GameName = "Loading game..."
local function Jura2(Obj) Obj.FontFace = Jura() return Obj end
local function Text(Parent, Str, Size, X, Y, Wd, Ht, Color, AlignX)
    return Jura2(Label(Parent, Str, Size, X, Y, Wd, Ht, Color, AlignX))
end

local TopLine = Text(Content, "", 20, 39, 10, 520, 24, WHITE)
TopLine.RichText = true
local function UpdateTopLine()
    local Line = Config.Version .. "  |  " .. string.gsub(GameName, "[<>&]", "")
    if Config.Enlace ~= "" then Line = Line .. "  |  <font color=\"rgb(40,235,70)\">" .. Config.Enlace .. "</font>" end
    TopLine.Text = Line
end
UpdateTopLine()

local Word = New("TextLabel", { BackgroundTransparency = 1, RichText = true,
    Text = "<b>" .. string.upper(Config.Titulo) .. "</b>" .. string.upper(Config.Titulo2), TextSize = FS(36), TextColor3 = WHITE,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, 24, 0, 36), Size = UDim2.new(0, 320, 0, 44),
    FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular, Enum.FontStyle.Italic) }, Content)
local WordShine = New("UIGradient", { Rotation = 0 }, Word)
Word.Visible = Config.LogoId == ""
local Logo = New("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0, Config.LogoX, 0, Config.LogoY), Size = UDim2.new(0, Config.LogoAncho, 0, Config.LogoAlto),
    ScaleType = Config.LogoRecortar and Enum.ScaleType.Crop or Enum.ScaleType.Fit }, Content)
SetCustomImage(Logo, Config.LogoId, function() Word.Visible = true end)

local Chip = Panel(Content, 582, 19, 308, 73, 12)
Text(Chip, "Logged in as", 19, 10, 6, 213, 22, SOFT, Enum.TextXAlignment.Right)
local ChipUser = LocalPlayer.Name
local ChipName = Text(Chip, ChipUser, math.clamp(math.floor(27 * 11 / math.max(#ChipUser, 11)), 14, 27), 10, 31, 213, 32, WHITE, Enum.TextXAlignment.Right)
local NameShine = New("UIGradient", { Rotation = 0 }, ChipName)
local function ShineColors(C)
    local Dark, Bright = C:Lerp(RGB(20, 20, 24), 0.35), C:Lerp(WHITE, 0.75)
    local Seq3 = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Dark), ColorSequenceKeypoint.new(0.5, Bright), ColorSequenceKeypoint.new(1, Dark),
    })
    WordShine.Color, NameShine.Color = Seq3, Seq3
end
OnAccent(ShineColors)
Icon(Chip, "account", 58, 237, 8, WHITE)

local Close = Panel(Content, 919, 19, 73, 73, 12, "TextButton")
Hold(Close)
do
    local Fill = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 1, ZIndex = 4 }, Close)
    Corner(Fill, 12)
    Connect(Close.InputBegan, function(Input) if IsPress(Input) then Tw(Fill, 0.15, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Sine) end end)
    Connect(Close.InputEnded, function(Input) if IsPress(Input) then Tw(Fill, 0.35, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine) end end)
end
Art(Close, "arrow", 54, 10, 8)

local Body = New("Frame", { Position = UDim2.new(0, 0, 0, 96), Size = UDim2.new(0, W, 0, H - 96),
    BackgroundTransparency = 1, ClipsDescendants = true }, Content)
local HomeView = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 1 }, Body)
local PageView = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, Body)
local Canvases = {
    [HomeView] = { Group = New("CanvasGroup", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 1 }, Body) },
    [PageView] = { Group = New("CanvasGroup", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, Body) },
}
local PageHolder = New("Frame", { Position = UDim2.new(0, 0, 0, 68), Size = UDim2.new(0, W, 0, PAGE_H),
    BackgroundTransparency = 1, ClipsDescendants = true }, PageView)
local Pages = {}

local function Executor()
    local Ok, N = pcall(function() return identifyexecutor() end)
    return (Ok and N) or "Roblox"
end
local function Timer(Seconds)
    Seconds = math.floor(Seconds)
    return string.format("%02d:%02d:%02d", math.floor(Seconds / 3600), math.floor(Seconds / 60) % 60, Seconds % 60)
end

local HomeParts, DockTiles = {}, {}
local Dock, DockHint
do
    local function Part(Obj, DX, DY)
        table.insert(HomeParts, { Obj = Obj, Pos = Obj.Position, From = Obj.Position + UDim2.new(0, DX, 0, DY) })
        return Obj
    end
    local NeutralFade = ColorSequence.new({
        ColorSequenceKeypoint.new(0, RGB(20, 20, 20)),
        ColorSequenceKeypoint.new(0.7, RGB(45, 45, 45)),
        ColorSequenceKeypoint.new(1, RGB(70, 70, 70)),
    })
    local function Soften(P)
        P.BackgroundTransparency = 0.5
        local G = P:FindFirstChildOfClass("UIGradient")
        if G then G.Color = NeutralFade end
        return P
    end

    local Profile = Part(Soften(Panel(HomeView, 24, 17, 335, 91, 11)), 0, 105)
    local AvatarBox = Panel(Profile, 8, 4, 83, 83, 11, nil, true)
    local Avatar = New("ImageLabel", { Position = UDim2.new(0, 3, 0, 3), Size = UDim2.new(1, -6, 1, -6), BackgroundTransparency = 1 }, AvatarBox)
    Corner(Avatar, 10)
    task.spawn(function()
        local Ok, Url = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        end)
        if Ok and Alive then Avatar.Image = Url end
    end)
    Text(Profile, LocalPlayer.DisplayName, 24, 101, 9, 224, 26, WHITE)
    Text(Profile, LocalPlayer.Name, 17, 101, 36, 224, 20, WHITE)
    Text(Profile, Config.Rango, 16, 101, 59, 200, 20, RGB(0, 16, 255))

    local Info = Part(New("Frame", { Position = UDim2.new(0, 0, 0, 156), Size = UDim2.new(0, 520, 0, 112), BackgroundTransparency = 1 }, HomeView), 0, 105)
    local SessionTitle = Text(Info, "Session Duration:", 21, 39, 4, 180, 26, TEXT)
    SessionTitle.TextTruncate = Enum.TextTruncate.None
    Live.Session = Text(Info, "00:00:00", 21, 226, 4, 180, 26, RGB(40, 235, 70))
    local Track = New("Frame", { Position = UDim2.new(0, 35, 0, 49), Size = UDim2.new(0, 314, 0, 19), BackgroundColor3 = RGB(4, 30, 8), BackgroundTransparency = 0.3 }, Info)
    Corner(Track, 8)
    local Fill = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = RGB(5, 205, 18) }, Track)
    Corner(Fill, 8)
    local IdRow = New("TextButton", { Position = UDim2.new(0, 35, 0, 80), Size = UDim2.new(0, 314, 0, 24), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false }, Info)
    Text(IdRow, "Player ID:  " .. tostring(LocalPlayer.UserId), 17, 4, 0, 270, 24, SOFT)
    Icon(IdRow, "copy", 17, 292, 4, SOFT)
    Hold(IdRow)
    Connect(IdRow.Activated, function() Flash(IdRow, 6) Copy("Player ID", LocalPlayer.UserId) end)

    local function Card(Y, Ht, Title, ArtName)
        local C = Part(Soften(Panel(HomeView, 686, Y, 309, Ht, 12)), 210, 0)
        Text(C, Title, 18, 27, 15, 220, 22, STAT_HEAD)
        Art(C, ArtName, 34, 246, 9)
        return Text(C, "--", 41, 32, 49, 270, 48, WHITE)
    end
    Live.Fps = Card(13, 126, "FPS", "fps")
    Live.Ping = Card(158, 126, "Network Latency", "wifi")

    Dock = New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 304), Size = UDim2.new(0, 658, 0, 93),
        BackgroundColor3 = RGB(15, 15, 15), BackgroundTransparency = 0.5, ClipsDescendants = true }, HomeView)
    Part(Dock, 0, 185)
    Corner(Dock, 11)
    local DockLine = Outline(Dock, 1.2)
    OnAccent(function(C) DockLine.Color = C end)
    DockHint = Part(Text(HomeView, "> Scroll to the right to show other tabs.", 20, 0, 404, W, 24, WHITE, Enum.TextXAlignment.Center), 0, 124)
end

task.spawn(function()
    local Name
    pcall(function()
        local Req = request or http_request or (syn and syn.request)
        local Url = "https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId)
        local Body
        if Req then
            Body = Req({ Url = Url, Method = "GET", Headers = { ["Accept-Language"] = "en-US,en;q=0.9" } }).Body
        else
            Body = game:HttpGet(Url)
        end
        Name = game:GetService("HttpService"):JSONDecode(Body).data[1].name
    end)
    if not Name then
        local Ok, Info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        Name = Ok and Info and Info.Name
    end
    if not Alive then return end
    GameName = Name or ("Place " .. tostring(game.PlaceId))
    UpdateTopLine()
end)

local Back = New("TextButton", { Position = UDim2.new(0, 36, 0, 10), Size = UDim2.new(0, 360, 0, 46), BackgroundTransparency = 1,
    Text = "", AutoButtonColor = false }, PageView)
Icon(Back, "back", 40, 0, 3, WHITE)
local PageTitle = Text(Back, "", 31, 71, 1, 290, 46, WHITE)
Hold(Back)
local SearchBg = Flat(PageView, 465, 10, 437, 47, 24)
SearchBg.BackgroundTransparency = 0.75
Icon(SearchBg, "search", 46, 20, 0, WHITE)
local Search = New("TextBox", { Position = UDim2.new(0, 78, 0, 0), Size = UDim2.new(1, -92, 1, 0), BackgroundTransparency = 1,
    FontFace = Jura(), TextSize = FS(22), TextColor3 = WHITE, Text = "", PlaceholderText = "Looking for a feature?",
    PlaceholderColor3 = DIM, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, SearchBg)
Hold(Search)

local Resetters, CurrentPage = {}, nil
local COL_W, ITEM_W = 494, 494
local COL_X = { 28, 530 }

local function HasContent(Page)
    for c = 1, 2 do
        for _, Sec in ipairs(Page.Columns[c]) do
            if #Sec.Items > 0 then return true end
        end
    end
    return false
end

local function MakeEmpty(Holder)
    local Root = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 6 }, Holder)
    local Mark, Fallback
    if EmptyIcon then
        Mark = New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, W / 2, 0, 111),
            Size = UDim2.new(0, 89, 0, 89), BackgroundTransparency = 1, Image = EmptyIcon }, Root)
    else
        Mark = Label(Root, "X", 90, 0, 60, W, 100, WHITE, Enum.TextXAlignment.Center)
        Fallback = true
    end
    local Message = Label(Root, "", 26, 40, 190, W - 80, 40, RGB(172, 54, 60), Enum.TextXAlignment.Center)
    local Showing = false
    local function Animate()
        Mark.Position = UDim2.new(0, W / 2, 0, 111 + 70)
        Message.Position = UDim2.new(0, 40, 0, 190 + 70)
        if Fallback then Mark.TextTransparency = 1 else Mark.ImageTransparency = 1 end
        Message.TextTransparency = 1
        Tw(Mark, 0.6, { Position = UDim2.new(0, W / 2, 0, 111) })
        Tw(Message, 0.6, { Position = UDim2.new(0, 40, 0, 190) }, nil, 0.05)
        Tw(Mark, 0.4, { [Fallback and "TextTransparency" or "ImageTransparency"] = 0 }, Enum.EasingStyle.Sine)
        Tw(Message, 0.4, { TextTransparency = 0 }, Enum.EasingStyle.Sine, 0.05)
    end
    return function(Visible, Str, Force)
        Root.Visible = Visible
        if Visible then
            Message.Text = Str
            if not Showing or Force then Animate() end
        end
        Showing = Visible
    end
end

local Slice = { Budget = nil, Start = 0, Default = 0.003 }
local Building = false
local function Breathe()
    local Budget = Slice.Budget
    if Budget and os.clock() - Slice.Start >= Budget then
        task.wait()
        Slice.Start = os.clock()
    end
end

local function Reflow(Page, Animate)
    Page.Token = (Page.Token or 0) + 1
    local Query = string.lower(Page.Query or "")
    local Panels = 0
    for c = 1, 2 do
        local Y = Settings.PageTop
        local List = Page.Columns[c]
        for Index, Sec in ipairs(List) do
            local IY, Count = 82, 0
            local All = Query == "" or string.find(string.lower(Sec.Title), Query, 1, true) ~= nil
            for _, Item in ipairs(Sec.Items) do
                local Show = All or (not Item.IsHeader and string.find(string.lower(Item.Name), Query, 1, true) ~= nil)
                Item.Frame.Visible = Show
                if Show then
                    local Pos, Size = UDim2.new(0, 0, 0, IY), UDim2.new(0, ITEM_W, 0, Item.Height)
                    if Animate then Tw(Item.Frame, 0.25, { Position = Pos, Size = Size })
                    else Item.Frame.Position, Item.Frame.Size = Pos, Size end
                    IY, Count = IY + Item.Height, Count + 1
                end
            end
            Sec.Panel.Visible = Count > 0
            if Count > 0 then
                Panels = Panels + 1
                local Height = IY + 12
                if Index == #List then Height = math.max(Height, PAGE_H - Y - 10) end
                local Pos, Size = UDim2.new(0, 6, 0, Y), UDim2.new(0, COL_W, 0, Height)
                if Animate then Tw(Sec.Panel, 0.25, { Position = Pos, Size = Size })
                else Sec.Panel.Position, Sec.Panel.Size = Pos, Size end
                Y = Y + Height + Settings.SectionGap
            end
        end
        local Total = Y - Settings.SectionGap + 10
        Page.Scrolls[c].CanvasSize = UDim2.new(0, 0, math.max(Total / PAGE_H, 1), 0)
    end
    Page.Empty(Panels == 0, HasContent(Page) and Config.TextoSinResultados or Config.TextoVacio)
end

local function ToTop(Page)
    for _, Scroll in ipairs(Page.Scrolls) do Scroll.CanvasPosition = Vector2.new(0, 0) end
end

local function AddItem(Sec, Name, Height, Class)
    Breathe()
    local F = New(Class or "Frame", { Size = UDim2.new(0, ITEM_W, 0, Height), BackgroundTransparency = 1 }, Sec.Panel)
    if Class == "TextButton" then F.Text = "" F.AutoButtonColor = false end
    local Item = { Frame = F, Height = Height, Name = Name }
    table.insert(Sec.Items, Item)
    return F, Item
end

local function Build(Name, Fn)
    local Holder = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false }, PageHolder)
    local Page = { Holder = Holder, Scrolls = {}, Columns = { {}, {} }, Query = "" }
    for c = 1, 2 do
        local Scroll = New("ScrollingFrame", { Position = UDim2.new(0, COL_X[c] - 6, 0, 0), Size = UDim2.new(0, COL_W + 12, 1, 0),
            BackgroundTransparency = 1, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.Y }, Holder)
        OnAccent(function(C) Scroll.ScrollBarImageColor3 = C end)
        Hold(Scroll)
        local EdgeLine = New("Frame", { Size = UDim2.new(0, COL_W - 20, 0, 2), Position = UDim2.new(0, COL_X[c] + 10, 0, 0),
            BackgroundColor3 = WHITE, Visible = false, ZIndex = 9 }, Holder)
        New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }) }, EdgeLine)
        Connect(Scroll:GetPropertyChangedSignal("CanvasPosition"), function() EdgeLine.Visible = Scroll.CanvasPosition.Y > 2 end)
        Page.Scrolls[c] = Scroll
    end
    Page.Empty = MakeEmpty(Holder)
    Pages[Name] = Page
    local function Fill()
    BuildThread, BuildPage = coroutine.running(), Page
    local Ok, Err = pcall(Fn, function(Column, Title, Sub)
        Breathe()
        local P = Panel(Page.Scrolls[Column], 6, Settings.PageTop, COL_W, 100, 9, nil, true)
        P.BackgroundTransparency = 0.72
        local Line = Outline(P, 1, PAGE_FLOW, 20)
        Flowing[#Flowing].Speed = 4
        OnAccent(function(C) Line.Color = C end)
        local Head = New("Frame", { Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(0, COL_W - 8, 0, 68),
            BackgroundTransparency = 1 }, P)
        Corner(Head, 9)
        New("UIStroke", { Color = RGB(80, 80, 80), Thickness = 0.88 * K, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Head)
        TitleLetters(Head, string.upper(Title), FS(56))
        New("TextLabel", { BackgroundTransparency = 1, Text = string.upper(Sub or "universal"), TextSize = FS(14), TextColor3 = WHITE,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.05, 4, 0.875, 0), Size = UDim2.new(0, 0, 0, 0),
            TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold }, Head)
        local Sec = { Panel = P, Items = {}, Page = Page, Title = Title, Scroll = Page.Scrolls[Column] }
        table.insert(Page.Columns[Column], Sec)
        return Sec
    end)
    BuildThread, BuildPage = nil, nil
    if not Ok and Alive then warn("[skarnLabs] Error en la tab " .. Name .. ": " .. tostring(Err)) end
    Reflow(Page, false)
    end
    Page.Populate = function(Sliced)
        if Sliced then
            if Building then return end
        else
            Slice.Budget = nil
            while Building do task.wait() end
        end
        if Page.Populated or not Alive then return end
        Page.Populated = true
        Building = true
        Slice.Budget = Sliced and Slice.Default or nil
        Slice.Start = os.clock()
        local Done, Problem = pcall(Fill)
        BuildThread, BuildPage = nil, nil
        Building = false
        Slice.Budget = nil
        if not Done and Alive then warn("[skarnLabs] Error construyendo " .. Name .. ": " .. tostring(Problem)) end
    end
end

do
    local API = {
        UDim2 = UDim2, UDim = UDim, FS = FS, K = K, W = W, ITEM_W = ITEM_W,
        New = New, Tw = Tw, Apply = Apply, Corner = Corner, Fade = Fade, Outline = Outline, Panel = Panel, Flat = Flat,
        Jura = Jura, Label = Label, Text = Text, Icon = Icon, Hold = Hold, Press = Press, Flash = Flash, Connect = Connect,
        Play = Play, Notify = Notify, Copy = Copy, OnAccent = OnAccent, IsPress = IsPress, RGB = RGB,
        WHITE = WHITE, TEXT = TEXT, SOFT = SOFT, DIM = DIM, Accent = Accent,
        State = State, Reflow = Reflow, AddItem = AddItem, Resetters = Resetters, Pagina = Build, Pages = Pages, PageHolder = PageHolder,
        Settings = Settings, Config = Config, Live = Live, Timer = Timer, Executor = Executor,
        Floating = Floating, Box = Box, DustLayer = DustLayer, Wallpaper = Wallpaper, BgState = BgState, DefaultTheme = DefaultTheme,
        SetBackground = SetBackground, SaveBg = SaveBg, ClearSavedBg = ClearSavedBg,
        SoundAPI = SoundAPI, SoundStatus = SoundStatus, Alive = function() return Alive end,
    }
    local Ok, Err = pcall(Data.Paginas, API)
    if not Ok then warn("[skarnLabs] Error en el archivo 2: " .. tostring(Err)) end
end

local Leaving = setmetatable({}, { __mode = "k" })
local FadeIn, FadeOut
do
local Fading = setmetatable({}, { __mode = "k" })

local function EachFade(Root, Fn)
    for _, O in ipairs(Root:GetChildren()) do
        if O:IsA("UIStroke") then
            Fn(O, "Transparency")
        elseif O:IsA("GuiObject") then
            if O.Visible ~= false then
                Fn(O, "BackgroundTransparency")
                if O:IsA("TextLabel") or O:IsA("TextBox") then Fn(O, "TextTransparency") end
                if O:IsA("ImageLabel") then Fn(O, "ImageTransparency") end
                EachFade(O, Fn)
            end
        end
    end
end

local function Claim(Obj, Prop)
    local Saved = Fading[Obj] and Fading[Obj][Prop]
    local Goal = Saved and Saved.Goal or Obj[Prop] or 0
    if Goal >= 0.999 then return nil end
    Fading[Obj] = Fading[Obj] or {}
    local Mine = { Goal = Goal }
    Fading[Obj][Prop] = Mine
    return Mine
end

local function Release(Obj, Prop, Mine)
    if Fading[Obj] and Fading[Obj][Prop] == Mine then
        Fading[Obj][Prop] = nil
        return true
    end
    return false
end

function FadeIn(Root, Time, Delay)
    Leaving[Root] = nil
    EachFade(Root, function(Obj, Prop)
        local Mine = Claim(Obj, Prop)
        if not Mine then return end
        Obj[Prop] = 1
        Tw(Obj, Time, { [Prop] = Mine.Goal }, nil, Delay)
        task.delay(Time + (Delay or 0) + 0.03, function() Release(Obj, Prop, Mine) end)
    end)
end

function FadeOut(Root, Time)
    local Token, List = {}, {}
    Leaving[Root] = Token
    EachFade(Root, function(Obj, Prop)
        local Mine = Claim(Obj, Prop)
        if not Mine then return end
        Tw(Obj, Time, { [Prop] = 1 })
        table.insert(List, { Obj, Prop, Mine })
    end)
    task.delay(Time + 0.02, function()
        if not Alive then return end
        if Leaving[Root] == Token then
            Root.Visible = false
            Leaving[Root] = nil
        end
        for _, E in ipairs(List) do
            if Release(E[1], E[2], E[3]) then E[1][E[2]] = E[3].Goal end
        end
    end)
end

end

local function Lift(View)
    local C = Canvases[View]
    C.Group.Visible = true
    View.Parent = C.Group
    return C
end

local function Land(View)
    local C = Canvases[View]
    View.Parent = Body
    C.Group.Visible = false
end

local function GroupIn(View, Time)
    Leaving[View] = nil
    local C = Lift(View)
    local Mine = {}
    C.Token = Mine
    C.Group.GroupTransparency = 1
    Tw(C.Group, Time, { GroupTransparency = 0 })
    task.delay(Time + 0.03, function()
        if Alive and C.Token == Mine and not Leaving[View] then
            C.Token = nil
            Land(View)
        end
    end)
end

local function GroupOut(View, Time)
    local Token = {}
    Leaving[View] = Token
    local C = Lift(View)
    C.Token = Token
    C.Group.GroupTransparency = 0
    Tw(C.Group, Time, { GroupTransparency = 1 })
    task.delay(Time + 0.02, function()
        if Alive and Leaving[View] == Token then
            View.Visible = false
            Leaving[View] = nil
            C.Token = nil
            Land(View)
        end
    end)
end

local HoldData = 0
local function ShowHome(Mode)
    local Intro1 = Mode == true
    Leaving[HomeView] = nil
    HomeView.Visible = true
    local Dur = Intro1 and 0.8 or 0.5
    for _, P in ipairs(HomeParts) do
        P.Obj.Position = P.From
        Tw(P.Obj, Dur, { Position = P.Pos })
    end
    if Intro1 then
        Dock.Size = UDim2.new(0, 0, 0, 93)
        Tw(Dock, Dur, { Size = UDim2.new(0, 658, 0, 93) })
        HoldData = os.clock() + 0.9
        Live.Fps.Text, Live.Fps.TextColor3 = "60", WHITE
        Live.Ping.Text, Live.Ping.TextColor3 = "60ms", WHITE
    end
    GroupIn(HomeView, Dur)
    for i, T in ipairs(DockTiles) do
        if Intro1 then
            local Wait = 0.3 + (i - 1) * 0.06
            T.Pop.Scale, T.Zoom.Scale, T.Inner.Rotation, T.Ic.Rotation = 0, 1.09, -20, -20
            task.delay(Wait, function()
                if not Alive then return end
                T.Pop.Scale = 1.1
                Tw(T.Pop, 0.25, { Scale = 1.2 })
                Tw(T.Zoom, 0.25, { Scale = 1.18 })
                Tw(T.Inner, 0.25, { Rotation = -50 })
                Tw(T.Ic, 0.25, { Rotation = -50 })
                if i <= 8 then Play("tick", 0.8 + i * 0.07) end
                task.delay(0.25, function()
                    if not Alive then return end
                    Tw(T.Pop, 0.25, { Scale = 1 })
                    Tw(T.Zoom, 0.25, { Scale = 1 })
                    Tw(T.Inner, 0.25, { Rotation = 0 })
                    Tw(T.Ic, 0.25, { Rotation = 0 })
                end)
            end)
        else
            T.Pop.Scale, T.Zoom.Scale, T.Inner.Rotation, T.Ic.Rotation = 1, 1, 0, 0
        end
    end
end

local function Go(Name)
    if State.OpenDrop then State.OpenDrop() end
    local Animated = not Settings.NoTabAnim
    if Name == "Home" then
        local Page = CurrentPage and Pages[CurrentPage]
        CurrentPage = nil
        if Animated and Page then
            Tw(Page.Holder, 0.5, { Position = UDim2.new(0, 0, 0, 380) })
            GroupOut(PageView, 0.5)
        else
            PageView.Visible = false
        end
        ShowHome()
        return
    end
    if not Pages[Name] then Build(Name, function() end) end
    local Page = Pages[Name]
    if Page.Populate then Page.Populate() end
    if not Alive then return end
    CurrentPage = Name
    Leaving[PageView] = nil
    PageView.Visible = true
    for N, P in pairs(Pages) do P.Holder.Visible = N == Name end
    PageTitle.Text = Name
    Search.Text = ""
    SearchBg.Visible = Page.Columns ~= nil and HasContent(Page)
    if Page.Columns then
        Page.Query = ""
        Page.Empty(false)
        Reflow(Page, false)
        ToTop(Page)
    end
    PageTitle.Position = UDim2.new(0, 71, 0, 1)
    if Animated then
        if HomeView.Visible then
            for _, P in ipairs(HomeParts) do Tw(P.Obj, 0.5, { Position = P.From }) end
            GroupOut(HomeView, 0.5)
        end
        Page.Holder.Position = UDim2.new(0, 0, 0, 380)
        Tw(Page.Holder, 0.25, { Position = UDim2.new(0, 0, 0, 0) })
        GroupIn(PageView, 0.5)
    else
        HomeView.Visible = false
        Page.Holder.Position = UDim2.new(0, 0, 0, 0)
    end
end

Connect(Search:GetPropertyChangedSignal("Text"), function()
    local Page = CurrentPage and Pages[CurrentPage]
    if Page and Page.Columns and Page.Query ~= Search.Text then
        if State.OpenDrop then State.OpenDrop() end
        Page.Query = Search.Text
        ToTop(Page)
        Reflow(Page, false)
    end
end)
Connect(Back.Activated, function() Play("back") Go("Home") end)

do
    local Strip = New("ScrollingFrame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(0, 658, 0, 93), BackgroundTransparency = 1, ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X, ClipsDescendants = true }, Dock)
    Hold(Strip)
    local List = Data.Tabs
    if #List == 0 then
        Dock.Visible = false
        DockHint.TextColor3 = RGB(222, 62, 68)
        DockHint.TextTransparency = 1
        local Lines = { "There are no tabs, add one", "Or a connection was not made with your functions" }
        task.spawn(function()
            local N = 1
            while Alive do
                DockHint.Text = Lines[N]
                Tw(DockHint, 0.5, { TextTransparency = 0 }, Enum.EasingStyle.Sine)
                task.wait(3.2)
                if not Alive then return end
                Tw(DockHint, 0.5, { TextTransparency = 1 }, Enum.EasingStyle.Sine)
                task.wait(0.6)
                N = N % #Lines + 1
            end
        end)
    end
    local TILE, PITCH, PAD, ICON = 88, 94, 3, 50
    Strip.CanvasSize = UDim2.new(0, PAD * 2 + #List * PITCH - (PITCH - TILE), 0, 0)
    local TabBusy = false
    for i, Info in ipairs(List) do
        local B = New("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, PAD + TILE / 2 + (i - 1) * PITCH, 0.5, 0), Size = UDim2.new(0, TILE, 0, TILE),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, Strip)
        local Inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, B)
        local Fill = New("Frame", { Position = UDim2.new(0, 3, 0, 3), Size = UDim2.new(1, -6, 1, -6),
            BackgroundColor3 = RGB(10, 10, 10), BackgroundTransparency = 1, ZIndex = 1 }, Inner)
        Corner(Fill, 9)
        local Frame = New("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = TAB_FRAME, ZIndex = 2 }, Inner)
        GuardFrame(Frame, Fill)
        local Ic = Icon(Inner, Info[2], ICON, 0, 0, WHITE)
        Ic.AnchorPoint = Vector2.new(0.5, 0.5)
        Ic.Position = UDim2.new(0.5, 0, 0.5, 0)
        Ic.ZIndex = 3
        New("UIGradient", { Color = IconFade, Rotation = 90 }, Ic)
        table.insert(DockTiles, { Inner = Inner, Button = B, Ic = Ic, Pop = New("UIScale", { Scale = 1 }, Inner), Zoom = New("UIScale", { Scale = 1 }, Ic) })
        Connect(B.MouseEnter, function()
            if not TabBusy then Tw(Fill, 0.25, { BackgroundColor3 = RGB(100, 100, 100), BackgroundTransparency = 0 }) end
        end)
        Connect(B.MouseLeave, function()
            if not TabBusy then Tw(Fill, 0.25, { BackgroundColor3 = RGB(10, 10, 10), BackgroundTransparency = 1 }) end
        end)
        Connect(B.Activated, function()
            Play("tab", 0.95 + i * 0.012)
            if TabBusy then return end
            TabBusy = true
            Tw(Fill, 0.25, { BackgroundColor3 = RGB(255, 255, 255), BackgroundTransparency = 0.6 })
            task.delay(0.25, function()
                if not Alive then return end
                Go(Info[1])
                task.delay(0.5, function()
                    if not Alive then return end
                    TabBusy = false
                    Tw(Fill, 0.25, { BackgroundColor3 = RGB(10, 10, 10), BackgroundTransparency = 1 })
                end)
            end)
        end)
    end
end

local Intro = nil
local IntroDone = false
local BootMode = Boot ~= nil and Boot.Active == true
local BootHold = false
local AdoptBoot
local Shape = { W = Spring(1, 2.7, 1), H = Spring(1, 2.7, 1), R = Spring(WIN_R, 3, 1, 0.01), Breath = false, Corners = {} }
local RunIntro
do
for _, O in ipairs(Window:GetChildren()) do
    if O:IsA("GuiObject") then
        local C = O ~= DragArea and O:FindFirstChildOfClass("UICorner")
        if C then table.insert(Shape.Corners, C) end
    end
end
table.insert(Shape.Corners, Window:FindFirstChildOfClass("UICorner"))

local function SetShape(WideNow, TallNow, Radius)
    for Key, Value in pairs({ W = WideNow, H = TallNow, R = Radius }) do
        local S = Shape[Key]
        S.x, S.t, S.v = Value, Value, 0
    end
end

local function Reveal(Fancy)
    Intro, IntroDone, Shape.Breath = nil, true, false
    SetShape(1, 1, WIN_R)
    for _, C in ipairs(Shape.Corners) do C.CornerRadius = UDim.new(0, WIN_R) end
    DustLayer.Visible = Settings.Dust
    Content.Visible = true
    ShowHome(Fancy)
    if Fancy then
        for _, Obj in ipairs({ Chip, Close }) do
            local Goal, Home = Obj.Position, Obj.BackgroundTransparency
            FadeIn(Obj, 0.8, 0)
            Obj.BackgroundTransparency = 1
            Tw(Obj, 0.8, { BackgroundTransparency = Home })
            Obj.Position = Goal + UDim2.new(0, 0, 0, 53)
            Tw(Obj, 0.8, { Position = Goal })
        end
        local TopGoal = TopLine.Position
        TopLine.TextTransparency = 1
        TopLine.Position = TopGoal + UDim2.new(0, 0, 0, 26)
        Tw(TopLine, 0.8, { TextTransparency = 0, Position = TopGoal })
    end
end

function RunIntro()
    if IntroDone or Intro then return end
    if BootMode then
        local Token = {}
        Intro = Token
        BootHold = true
        Veil, VeilTarget, VeilActive = 1, 1, false
        ApplyVeil()
        DustLayer.Visible = false
        task.spawn(function()
            local Waited = 0
            while Alive and Intro == Token and not Boot.Go and Waited < 40 do
                Waited = Waited + task.wait()
            end
            if not Alive or Intro ~= Token then return end
            if AdoptBoot then AdoptBoot() end
            BootHold = false
            VeilTarget, VeilActive = 0, true
            Reveal(true)
            Play("ready")
        end)
        return
    end
    if not Config.Intro or Settings.NoOpenAnim then Reveal(false) return end
    local Spinners = {}
    Intro = Spinners
    DustLayer.Visible = false
    SetShape(0.04, 0.04, 600)
    Veil, VeilTarget, VeilActive = 1, 0, true
    ApplyVeil()

    local F = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(0, W, 0, H), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 3 }, Window)

    local function Current() return Alive and Intro == Spinners end

    local function ShapeTo(Key, To, Dur)
        local S = Shape[Key]
        local From = S.x
        local Began = os.clock()
        task.spawn(function()
            while Current() do
                local A = math.clamp((os.clock() - Began) / Dur, 0, 1)
                local V = From + (To - From) * TweenService:GetValue(A, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                S.x, S.t, S.v = V, V, 0
                if A >= 1 then break end
                RunService.Heartbeat:Wait()
            end
        end)
    end

    local function At(Time, Fn)
        task.delay(Time, function()
            if Current() then Fn() end
        end)
    end

    local function Circle(Parent, X, Y, Size, Thick, Color, Dir, Tail)
        local R = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, X, 0, Y),
            Size = UDim2.new(0, Size, 0, Size), BackgroundTransparency = 1 }, Parent)
        Corner(R, 400)
        local S = New("UIStroke", { Color = Color, Thickness = Thick * K, Transparency = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, R)
        local G = Fade(S, 0, Tail * 0.45, Tail)
        table.insert(Spinners, { G = G, Dir = Dir })
        return R, S
    end

    local CX, CY = W / 2, H / 2

    local Mark = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, W / 2, 0, 66),
        Size = UDim2.new(0, Config.LogoAncho, 0, Config.LogoAlto), BackgroundTransparency = 1, Visible = false }, F)
    local MarkScale = New("UIScale", { Scale = 1.55 }, Mark)
    local MarkText = New("TextLabel", { BackgroundTransparency = 1, RichText = true, Size = UDim2.new(1, 0, 1, 0),
        Text = "<b>" .. string.upper(Config.Titulo) .. "</b>" .. string.upper(Config.Titulo2), TextSize = FS(46), TextColor3 = WHITE,
        TextTransparency = 1, Visible = Config.LogoId == "",
        FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular, Enum.FontStyle.Italic) }, Mark)
    local MarkImage = New("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ImageTransparency = 1,
        ScaleType = Config.LogoRecortar and Enum.ScaleType.Crop or Enum.ScaleType.Fit }, Mark)
    SetCustomImage(MarkImage, Config.LogoId, function() MarkText.Visible = true end)

    local Status = Text(F, "Loading...", 23, 26, 322, W - 52, 30, WHITE, Enum.TextXAlignment.Center)
    Status.RichText = true
    Status.TextTransparency = 1
    local Spinner, SpinnerLine = Circle(F, W / 2, 388, 46, 3.5, WHITE, 0.52, 1)

    local Pic, Ring1, Ring1Line, Ring2, Ring2Line

    Play("load")
    ShapeTo("W", 1, 1.4)
    ShapeTo("H", 1, 1.4)
    At(1.4, function()
        ShapeTo("R", WIN_R, 0.7)
        DustLayer.Visible = Settings.Dust
        Mark.Visible = true
        Tw(Mark, 0.7, { Position = UDim2.new(0, W / 2, 0, 96) })
        Tw(MarkImage, 0.7, { ImageTransparency = 0 })
        Tw(MarkText, 0.7, { TextTransparency = 0 })
        Tw(Status, 0.7, { TextTransparency = 0 })
        Tw(SpinnerLine, 0.7, { Transparency = 0.05 })
        Play("release", 1.05)
    end)
    At(4.2, function()
        Tw(Status, 0.7, { TextTransparency = 1 })
        Tw(SpinnerLine, 0.7, { Transparency = 1 })
    end)
    At(5.0, function()
        Tw(Mark, 0.7, { Position = UDim2.new(0, Config.LogoX, 0, Config.LogoY) })
        Tw(MarkScale, 0.7, { Scale = 1 })
        Tw(MarkText, 0.7, { TextSize = FS(36) })
        local Id = tonumber(game.GameId) or 0
        if Id > 0 or SkullImage then
            Pic = New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, CX, 0, CY),
                Size = UDim2.new(0, 150, 0, 150), BackgroundTransparency = 1, ImageTransparency = 0.8,
                Image = Id > 0 and ("rbxthumb://type=GameIcon&id=" .. Id .. "&w=150&h=150") or SkullImage }, F)
            local PicCorner = Corner(Pic, 0)
            Tw(PicCorner, 0.7, { CornerRadius = UDim.new(0, 35) })
            Tw(Pic, 0.7, { Size = UDim2.new(0, 97, 0, 97), ImageTransparency = 0 })
        end
        Ring1, Ring1Line = Circle(F, CX, CY, 370, 9, WHITE, -0.5, 0.62)
        Ring2, Ring2Line = Circle(F, CX, CY, 739, 5, WHITE, 0.5, 0.5)
        Ring1Line.Transparency = 0.5
        Ring2Line.Transparency = 0.8
        Tw(Ring1, 0.7, { Size = UDim2.new(0, 132, 0, 132) })
        Tw(Ring1Line, 0.7, { Transparency = 0 })
        Tw(Ring2, 1.4, { Size = UDim2.new(0, 176, 0, 176) })
        Tw(Ring2Line, 1.4, { Transparency = 0 })
        Play("open", 1.3)
    end)
    At(6.8, function()
        if Pic then Tw(Pic, 0.7, { ImageTransparency = 1 }) end
        Tw(Ring1, 0.7, { Size = UDim2.new(0, 704, 0, 704) })
        Tw(Ring1Line, 0.7, { Transparency = 1 })
        Tw(Ring2, 0.7, { Size = UDim2.new(0, 880, 0, 880) })
        Tw(Ring2Line, 0.7, { Transparency = 1 })
        Mark.Visible = false
        Play("ready")
        task.delay(1.4, function() if F.Parent then F:Destroy() end end)
        Reveal(true)
    end)
end

end

local function Start()
local Open = false
local Progress = Spring(0, 14, 1)
local Stretch = Spring(0, 18, 0.85)
local PosX, PosY = Spring(0, 24, 0.9, 0.02), Spring(0, 24, 0.9, 0.02)
local Anchor = Vector2.new(0.5, 0.5)
local Origin = Vector2.new(0, 0)

local ParticleLayer = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 200 }, ScreenGui)
local Particles, Pool = {}, {}

local function Burst(From, To, Spread, FromSpread)
    if not Settings.Particles then return end
    for i = 1, Settings.LowEnd and 12 or 26 do
        local S = math.random(6, 13)
        local Dot = table.remove(Pool)
        if not Dot then
            Dot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE }, ParticleLayer)
            New("UICorner", { CornerRadius = RealUDim.new(1, 0) }, Dot)
            Gradient(Dot, { { 0, 255 }, { 1, 105 } }, 45)
        end
        Dot.Visible = false
        local A = From + Vector2.new((math.random() - 0.5) * FromSpread, (math.random() - 0.5) * FromSpread * 0.5)
        local B = To + Vector2.new((math.random() - 0.5) * Spread, (math.random() - 0.5) * Spread * 0.5)
        local C = (A + B) / 2 + Vector2.new((math.random() - 0.5) * 150 * K, (math.random() - 0.5) * 80 * K)
        table.insert(Particles, { Dot = Dot, A = A, B = B, C = C, T = -i * 0.011, D = 0.38 + math.random() * 0.27, S = S })
    end
end

local Held, Ring = nil, nil

local function Same(Drag, Input)
    if Input == Drag.Input then return true end
    return Drag.Input.UserInputType == Enum.UserInputType.MouseButton1
        and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.MouseButton1)
end

local function DropRing()
    local R = Ring
    if not R then return end
    Ring = nil
    Tw(R.Scale, 0.5, { Scale = 1.5 })
    for _, Disk in ipairs(R.Disks) do Tw(Disk, 0.42, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine) end
    task.delay(0.55, function() R.F:Destroy() end)
end

local function MakeRing(Input)
    DropRing()
    if not Settings.TouchRing then return end
    local P = Input.Position
    local F = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = RealUDim2.new(0, P.X, 0, P.Y),
        Size = UDim2.new(0, 84, 0, 84), BackgroundTransparency = 1 }, ParticleLayer)
    local TouchScale = New("UIScale", { Scale = 0.25 }, F)
    local Disks = {}
    for _, D in ipairs({ { 84, 0.93 }, { 58, 0.88 }, { 30, 0.8 } }) do
        local Disk = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = RealUDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, D[1], 0, D[1]), BackgroundColor3 = WHITE, BackgroundTransparency = 1 }, F)
        Corner(Disk, 100)
        Tw(Disk, 0.18, { BackgroundTransparency = D[2] }, Enum.EasingStyle.Sine)
        table.insert(Disks, Disk)
    end
    Tw(TouchScale, 0.3, { Scale = 1 })
    Ring = { F = F, Scale = TouchScale, Disks = Disks }
end

Connect(UserInputService.InputBegan, function(Input)
    if not (Open and IsPress(Input)) then return end
    MakeRing(Input)
end)

local function ButtonCenter()
    local V = ViewSize()
    return Vector2.new(V.X * Floating.Position.X.Scale + Floating.Position.X.Offset,
        V.Y * Floating.Position.Y.Scale + Floating.Position.Y.Offset + Floating.Size.Y.Offset / 2)
end

local ViewFactor = 1
local function RefreshView()
    local V = ViewSize()
    local F = math.min(V.X * 0.8 / W, V.Y * 0.849 / H) / K
    if math.abs(F - 1) < 0.04 then F = 1 end
    ViewFactor = F
end
RefreshView()
local function BaseScale()
    return ViewFactor * Settings.Scale
end

local function ShowOpen()
    if CurrentPage == nil and not HomeView.Visible then ShowHome() end
end

local function SetOpen(Bool, Boot)
    if Open == Bool then return end
    Open = Bool
    local V = ViewSize()
    local Target = Vector2.new(V.X * Anchor.X, V.Y * Anchor.Y)
    Origin = ButtonCenter()
    if Bool then
        PosX.x, PosX.t, PosX.v = Target.X, Target.X, 0
        PosY.x, PosY.t, PosY.v = Target.Y, Target.Y, 0
        Progress.s, Progress.d, Progress.t = 15, 0.9, 1
        SetFloating(false)
        if not Boot then
            Burst(Origin, Target, 240 * K, 24 * K)
            Play("open")
        end
        if IntroDone then ShowOpen() else RunIntro() end
        Held = nil
    else
        if State.OpenDrop then State.OpenDrop() end
        Held = nil
        DropRing()
        SetFloating(true)
        Progress.s, Progress.d, Progress.t = 16, 1, 0
        Burst(Vector2.new(PosX.x, PosY.x), Origin, 24 * K, 300 * K)
        Play("close")
    end
end

Connect(Close.Activated, function() Play("click") SetOpen(false) end)

local BtnDrag, WinDrag = nil, nil
Connect(Hit.InputBegan, function(Input)
    if not IsPress(Input) then return end
    Tw(FloatScale, 0.14, { Scale = 1.13 })
    BtnDrag = { Input = Input, Start = Input.Position, Pos = Floating.Position, Moved = false }
end)
Connect(DragArea.InputBegan, function(Input)
    if not (IsPress(Input) and Open) then return end
    Held = { Input = Input }
    WinDrag = { Input = Input, Start = Input.Position, X = PosX.t, Y = PosY.t, Moved = false }
end)

Connect(UserInputService.InputChanged, function(Input)
    if Ring and (Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseMovement) then
        Ring.F.Position = RealUDim2.new(0, Input.Position.X, 0, Input.Position.Y)
    end
    if State.ActiveSlider and Same(State.ActiveSlider, Input) then
        State.ActiveSlider.X = Input.Position.X
        State.ActiveSlider.Move(State.ActiveSlider.X)
    end
    if BtnDrag and Same(BtnDrag, Input) then
        local D = Input.Position - BtnDrag.Start
        if D.Magnitude > 6 then BtnDrag.Moved = true end
        if BtnDrag.Moved and not Settings.LockButton then
            local P = BtnDrag.Pos
            Floating.Position = RealUDim2.new(P.X.Scale, P.X.Offset + D.X, P.Y.Scale, P.Y.Offset + D.Y)
        end
    end
    if WinDrag and Same(WinDrag, Input) then
        if State.Busy then WinDrag = nil return end
        local D = Input.Position - WinDrag.Start
        if D.Magnitude > 4 and not WinDrag.Moved then
            WinDrag.Moved = true
            Play("tick", 0.7)
        end
        if WinDrag.Moved then
            local V = ViewSize()
            PosX.t = math.clamp(WinDrag.X + D.X, V.X * 0.1, V.X * 0.9)
            PosY.t = math.clamp(WinDrag.Y + D.Y, V.Y * 0.1, V.Y * 0.9)
            Anchor = Vector2.new(PosX.t / V.X, PosY.t / V.Y)
        end
    end
end)

Connect(UserInputService.InputEnded, function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseMovement then return end
    if State.ActiveSlider and Same(State.ActiveSlider, Input) then
        local S = State.ActiveSlider
        State.ActiveSlider = nil
        S.Done()
    end
    if BtnDrag and Same(BtnDrag, Input) then
        Tw(FloatScale, 0.2, { Scale = RestScale() })
        local Tap = not BtnDrag.Moved
        BtnDrag = nil
        DropRing()
        if Tap then
            Play("click")
            SetOpen(true)
        end
    end
    if WinDrag and Same(WinDrag, Input) then
        if WinDrag.Moved then Play("tick", 1.1) end
        WinDrag = nil
    end
    if IsPress(Input) then
        DropRing()
        if Held and Same(Held, Input) then Held = nil end
    end
    if IsPress(Input) then State.Busy = false end
end)

Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), function()
    RefreshView()
    local V = ViewSize()
    PosX.t, PosY.t = V.X * Anchor.X, V.Y * Anchor.Y
end)

AdoptBoot = function()
    if not (Boot and type(Boot.Take) == "function") then return end
    local function Mirror()
        local V = ViewSize()
        return PosX.x / V.X, PosY.x / V.Y, math.clamp(Stretch.x, 0, 1)
    end
    local Ok, Snap = pcall(Boot.Take, Mirror)
    if not Ok or type(Snap) ~= "table" then return end
    local V = ViewSize()
    local X, Y = Snap.X * V.X, Snap.Y * V.Y
    local TX, TY = math.clamp(Snap.TX * V.X, V.X * 0.1, V.X * 0.9), math.clamp(Snap.TY * V.Y, V.Y * 0.1, V.Y * 0.9)
    PosX.x, PosX.t, PosX.v = X, TX, (TX - X) * 16
    PosY.x, PosY.t, PosY.v = Y, TY, (TY - Y) * 16
    Anchor = Vector2.new(TX / V.X, TY / V.Y)
    Stretch.x, Stretch.v = math.clamp(Snap.Stretch or 0, 0, 1), 0
    local D = Snap.Drag
    if D and D.Input and D.Input.UserInputState ~= Enum.UserInputState.End then
        Held = { Input = D.Input }
        WinDrag = { Input = D.Input, Start = D.Start, X = D.X * V.X, Y = D.Y * V.Y, Moved = D.Moved }
        MakeRing(D.Input)
    end
end

local Elapsed, Frames, Acc, Spin = 0, 0, 0, 0
local FlowHz, ShineClock, BoxClock, DustCursor, FlowCursor = 30, 0, 0, 1, 1
local ActiveFlow, ActiveKey, ActiveCount, FlowDirty = {}, nil, -1, true
local Cache = {}
local BoxFlow
for _, F in ipairs(Flowing) do
    if F.G.Parent and F.G.Parent.Parent == Box then BoxFlow = F break end
end

local function RebuildFlow()
    local Active = CurrentPage and Pages[CurrentPage]
    local List = {}
    for i = #Flowing, 1, -1 do
        local F = Flowing[i]
        if not F.G.Parent then
            table.remove(Flowing, i)
        elseif not F.Page or F.Page == Active then
            List[#List + 1] = F
        end
    end
    ActiveFlow, ActiveKey, ActiveCount, FlowCursor, FlowDirty = List, CurrentPage, #Flowing, 1, false
end

local function Read(Fn, Fallback)
    local Ok, V = pcall(Fn)
    if Ok and V ~= nil then return V end
    return Fallback
end

local function Level(Value, Good, Mid, LowerIsBetter)
    local Ok = LowerIsBetter and Value <= Good or (not LowerIsBetter and Value >= Good)
    local Warn = LowerIsBetter and Value <= Mid or (not LowerIsBetter and Value >= Mid)
    return Ok and RGB(0, 255, 0) or (Warn and RGB(0, 200, 0) or RGB(255, 0, 0))
end

local function UpdateData(Fps)
    local Ping = Read(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end,
        Read(function() return LocalPlayer:GetNetworkPing() * 2000 end, 0))
    local FpsColor = Fps < 21 and RGB(255, 0, 0) or (Fps < 41 and RGB(0, 200, 0) or RGB(0, 255, 0))
    local PingColor = Ping < 61 and RGB(0, 255, 0) or (Ping < 121 and RGB(0, 200, 0) or RGB(255, 0, 0))
    Live.Fps.Text, Live.Fps.TextColor3 = string.format("%.2f", Fps), FpsColor
    Live.Ping.Text, Live.Ping.TextColor3 = string.format("%.2fms", Ping), PingColor
    Live.Session.Text = Timer(Elapsed)
    if Live.Players then Live.Players.Text = Read(function() return #Players:GetPlayers() .. " / " .. Players.MaxPlayers end, "--") end
    if Live.Uptime then Live.Uptime.Text = Read(function() return Timer(workspace.DistributedGameTime) end, "--") end
    if CurrentPage ~= "Stats" or not Live.GraphFps then return end
    Live.GraphFps(Fps, string.format("FPS   %.0f", Fps), 60)
    Live.GraphPing(Ping, string.format("PING   %.0f ms", Ping), 100)
    Live.Memory.Text = string.format("%.0f MB", Read(function() return Stats:GetTotalMemoryUsageMb() end, 0))
    local Character = LocalPlayer.Character
    Live.Position.Text = Read(function()
        local P = Character.HumanoidRootPart.Position
        return string.format("%.0f, %.0f, %.0f", P.X, P.Y, P.Z)
    end, "--")
    local Hum = Read(function() return Character:FindFirstChildOfClass("Humanoid") end, nil)
    Live.Health.Text = Hum and string.format("%.0f / %.0f", Hum.Health, Hum.MaxHealth) or "--"
    Live.Speed.Text = Hum and string.format("%.0f / %.0f", Hum.WalkSpeed, Hum.JumpPower) or "--"
end

Connect(RunService.RenderStepped, function(RealDt)
    local Dt = RealDt < 1 / 20 and RealDt or 1 / 20
    Elapsed = Elapsed + RealDt
    Frames, Acc = Frames + 1, Acc + RealDt
    if Acc >= 0.4 then
        local Fps = Frames / Acc
        Frames, Acc = 0, 0
        FlowHz = Fps >= 50 and 30 or (Fps >= 35 and 20 or 12)
        Slice.Default = Fps >= 50 and 0.003 or 0.0015
        if Open and os.clock() >= HoldData then UpdateData(Fps) end
    end

    if Settings.Border and not Settings.LowEnd then
        Spin = (Spin + Dt * 8 * Settings.BorderSpeed) % 360
        if Open then
            if ActiveKey ~= CurrentPage or ActiveCount ~= #Flowing or FlowDirty then RebuildFlow() end
            local Count = #ActiveFlow
            if Count > 0 then
                local Per = math.ceil(Count * Dt * FlowHz)
                if Per < 1 then Per = 1 end
                for _ = 1, Per do
                    local F = ActiveFlow[FlowCursor]
                    FlowCursor = FlowCursor % Count + 1
                    if F.G.Parent then
                        F.G.Rotation = (Spin * (F.Speed or 1) + F.Offset) % 360
                    else
                        FlowDirty = true
                    end
                end
            end
        elseif BoxFlow then
            BoxClock = BoxClock + Dt
            if BoxClock >= 1 / FlowHz then
                BoxClock = 0
                BoxFlow.G.Rotation = (Spin + BoxFlow.Offset) % 360
            end
        end
    end
    if Open and not Settings.LowEnd then
        ShineClock = ShineClock + Dt
        if ShineClock >= 1 / FlowHz then
            ShineClock = 0
            local Offset = Vector2.new(-1 + ((Elapsed % 3.2) / 3.2) * 2, 0)
            if Word.Visible then WordShine.Offset = Offset end
            NameShine.Offset = Offset
        end
    end

    if Held and Held.Input.UserInputState == Enum.UserInputState.End then Held = nil end
    Stretch.t = (Held and Settings.Stretch and not State.Busy and not State.ActiveSlider and Open) and 1 or 0
    local Dragging = WinDrag ~= nil and WinDrag.Moved
    local Follow = Dragging and 64 or 24
    local Damp = Dragging and 1 or 0.9
    PosX.s, PosY.s, PosX.d, PosY.d = Follow, Follow, Damp, Damp
    local P = Step(Progress, Dt)
    local S = Step(Stretch, Dt)
    local SW, SH, SR = Step(Shape.W, Dt), Step(Shape.H, Dt), Step(Shape.R, Dt)
    if Shape.Breath then
        local Wave = math.sin(Elapsed * 7)
        SW, SH = SW * (1 + 0.016 * Wave), SH * (1 + 0.024 * Wave)
    end
    local X, Y = Step(PosX, Dt), Step(PosY, Dt)
    if Settings.NoOpenAnim then P = Open and 1 or 0 end
    local Visible = Open or P > 0.035
    local Show = Visible and not BootHold
    if Cache.Show ~= Show then Cache.Show = Show Window.Visible = Show end
    if Visible then
        local A = math.clamp(P, 0, 1.03)
        local Grow = 0.25 + 0.75 * A
        local Zoom = 0.5 + 0.5 * A
        if A >= 0.985 then Zoom = 1 end
        local ScaleNow = BaseScale() * Zoom
        if Cache.Scale ~= ScaleNow then Cache.Scale = ScaleNow WindowScale.Scale = ScaleNow end
        local Lift13 = 13 * K * S
        local ContentY = Lift13 / math.max(ScaleNow, 0.01)
        if Cache.ContentY ~= ContentY then
            Cache.ContentY = ContentY
            Content.Position = RealUDim2.new(0.5, 0, 0.5, ContentY)
        end
        local PX, PY = math.floor(X + 0.5), math.floor(Y - Lift13 + 0.5)
        if Cache.PX ~= PX or Cache.PY ~= PY then
            Cache.PX, Cache.PY = PX, PY
            Window.Position = RealUDim2.new(0, PX, 0, PY)
        end
        local SX = math.floor((W + 54 * S) * Grow * SW + 0.5)
        local SY = math.floor((H + 38 * S) * Grow * SH + 0.5)
        if Cache.SX ~= SX or Cache.SY ~= SY then
            Cache.SX, Cache.SY = SX, SY
            Window.Size = UDim2.new(0, SX, 0, SY)
        end
        if Intro then
            local Radius = math.max(WIN_R, SR)
            if Cache.Radius ~= Radius then
                Cache.Radius = Radius
                local Corner = UDim.new(0, Radius)
                for _, C in ipairs(Shape.Corners) do C.CornerRadius = Corner end
            end
        else
            Cache.Radius = nil
        end
        local Clip = A < 0.985
        if Cache.Clip ~= Clip then Cache.Clip = Clip Window.ClipsDescendants = Clip end
        local Back = 0.2 + 0.6 * math.clamp(1 - A, 0, 1)
        if VeilActive then
            Veil = Veil + (VeilTarget - Veil) * (1 - math.exp(-Dt * 9))
            if math.abs(Veil - VeilTarget) < 0.004 then Veil, VeilActive = VeilTarget, false end
            ApplyVeil()
        end
        if Veil > 0.001 then Back = Back + (1 - Back) * Veil end
        if Cache.Back ~= Back then Cache.Back = Back Window.BackgroundTransparency = Back end
        local Sheet = BgState.Anim
        if Sheet then
            Sheet.T = Sheet.T + Dt
            local Frame = math.floor(Sheet.T * Sheet.Rate) % Sheet.Total
            if Frame ~= Sheet.Last then
                Sheet.Last = Frame
                Wallpaper.ImageRectOffset = Vector2.new((Frame % Sheet.Cols) * Sheet.FX, math.floor(Frame / Sheet.Cols) * Sheet.FY)
            end
        end

        if Settings.Dust and DustLayer.Visible then
            local N = #Dust
            local Per = math.ceil(N * Dt * FlowHz)
            if Per < 1 then Per = 1 end
            for _ = 1, Per do
                local D = Dust[DustCursor]
                DustCursor = DustCursor % N + 1
                local Span = Elapsed - (D.T or 0)
                if Span > 0.1 then Span = 0.1 end
                D.T = Elapsed
                D.Y = D.Y + D.V * Span * 2
                if D.Y > 1.02 then D.Y, D.X = -0.02, math.random() end
                D.F.Position = UDim2.new(D.X + math.sin(Elapsed * 0.4 + D.P) * 0.012, 0, D.Y, 0)
            end
        end
        if Intro then
            for _, R in ipairs(Intro) do R.G.Rotation = (Elapsed * 230 * R.Dir) % 360 end
        end
    end

    for i = #Particles, 1, -1 do
        local Q = Particles[i]
        Q.T = Q.T + Dt
        local A = Q.T / Q.D
        if A >= 1 then
            Q.Dot.Visible = false
            table.insert(Pool, Q.Dot)
            table.remove(Particles, i)
        elseif A > 0 then
            local E = A * A * (3 - 2 * A)
            local Ax, Ay, Bx, By, Cx, Cy = Q.A.X, Q.A.Y, Q.B.X, Q.B.Y, Q.C.X, Q.C.Y
            local P1x, P1y = Ax + (Cx - Ax) * E, Ay + (Cy - Ay) * E
            local P2x, P2y = Cx + (Bx - Cx) * E, Cy + (By - Cy) * E
            local Dot = Q.Dot
            Dot.Position = RealUDim2.new(0, P1x + (P2x - P1x) * E, 0, P1y + (P2y - P1y) * E)
            if not Q.On then Q.On = true Dot.Visible = true end
            Dot.BackgroundTransparency = math.clamp(A * A, 0, 1)
            local Sz = Q.S * (1 - 0.5 * A)
            Dot.Size = UDim2.new(0, Sz, 0, Sz)
        end
    end
end)

if BootMode then
    Progress.x, Progress.v, Progress.t = 1, 0, 1
    for Key, Value in pairs({ W = 1, H = 1, R = WIN_R }) do
        local Sp = Shape[Key]
        Sp.x, Sp.t, Sp.v = Value, Value, 0
    end
end
if BootMode and type(Boot.Anchor) == "function" then
    local Got, Pos = pcall(Boot.Anchor)
    if Got and typeof(Pos) == "Vector2" then Anchor = Vector2.new(math.clamp(Pos.X, 0.1, 0.9), math.clamp(Pos.Y, 0.1, 0.9)) end
end
SetOpen(true, true)
if BootMode then
    local Signal = Boot and Boot.Ready
    if Signal then task.spawn(pcall, Signal) end
end
task.spawn(function()
    task.wait(0.6)
    while Alive and not IntroDone do task.wait(0.2) end
    for _, Info in ipairs(Data.Tabs) do
        if not Alive then return end
        local Page = Pages[Info[1]]
        if Page and Page.Populate then Page.Populate(true) end
        task.wait(0.1)
    end
end)
end

Start()
end

Main()
