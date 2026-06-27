--[[
    NEO Hub v1.0 - Premium Edition
    discord.gg/FAjBda9fvh
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local TS = game:GetService("TweenService")
local CG = game:GetService("CoreGui")
local TPS = game:GetService("TeleportService")
local LP = Players.LocalPlayer

if CG:FindFirstChild("NEO_Hub") then CG.NEO_Hub:Destroy() end

_G.NEO_Fly = false
_G.NEO_Noclip = false
_G.NEO_InfJump = false

local Theme = Color3.fromRGB(149, 76, 233)
local Themed = {}
local Waypoints = {}
local FlySpeed = 80

local SG = Instance.new("ScreenGui")
SG.Name = "NEO_Hub"
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.IgnoreGuiInset = true
SG.Parent = CG

-- ========== FLY FUNCIONAL ==========
local flyBV, flyBG, flyConn = nil, nil, nil

function StartFly()
    _G.NEO_Fly = true
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = hrp

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    flyBG.P = 9e4
    flyBG.Parent = hrp

    hum.PlatformStand = true

    flyConn = RS.RenderStepped:Connect(function()
        if not _G.NEO_Fly then return end
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
        flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * FlySpeed or Vector3.zero
        flyBG.CFrame = cam.CFrame
    end)
end

function StopFly()
    _G.NEO_Fly = false
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

-- ========== NOCLIP & INFJUMP ==========
RS.Stepped:Connect(function()
    if _G.NEO_Noclip and LP.Character then
        for _, p in pairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)

UIS.JumpRequest:Connect(function()
    if _G.NEO_InfJump then
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- ========== ARRASTRE ==========
local function MakeDraggable(frame, handle)
    handle = handle or frame
    local dragging, dragStart, startPos, moved = false, nil, nil, false

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            if not moved and (math.abs(d.X) > 5 or math.abs(d.Y) > 5) then moved = true end
            if moved then
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)
    return function() return moved end
end

-- ========== BOTÓN FLOTANTE CENTRADO ==========
local FB = Instance.new("TextButton")
FB.Name = "FloatBtn"
FB.Size = UDim2.new(0, 56, 0, 56)
FB.AnchorPoint = Vector2.new(0.5, 0.5)
FB.Position = UDim2.new(0.5, 0, 0.5, 0)
FB.BackgroundColor3 = Color3.fromRGB(17, 14, 21)
FB.Text = ""
FB.AutoButtonColor = false
FB.Parent = SG

local FBCorner = Instance.new("UICorner", FB)
FBCorner.CornerRadius = UDim.new(1, 0)

local FBS = Instance.new("UIStroke", FB)
FBS.Color = Theme
FBS.Thickness = 2.5
table.insert(Themed, {Obj = FBS, Prop = "Color"})

local FBIcon = Instance.new("TextLabel")
FBIcon.Size = UDim2.new(1, 0, 1, 0)
FBIcon.BackgroundTransparency = 1
FBIcon.Text = "N"
FBIcon.Font = Enum.Font.GothamBold
FBIcon.TextSize = 28
FBIcon.TextColor3 = Theme
FBIcon.Parent = FB
table.insert(Themed, {Obj = FBIcon, Prop = "TextColor3"})

RS.RenderStepped:Connect(function()
    FBS.Transparency = 0.2 + math.sin(tick() * 3) * 0.3
end)

local fbDragged = MakeDraggable(FB, FB)

-- ========== MENÚ PRINCIPAL ==========
local MF = Instance.new("Frame")
MF.Name = "MainFrame"
MF.Size = UDim2.new(0, 600, 0, 420)
MF.Position = UDim2.new(0.5, -300, 0.5, -210)
MF.BackgroundColor3 = Color3.fromRGB(17, 14, 21)
MF.Visible = false
MF.ClipsDescendants = true
MF.Parent = SG

local MFCorner = Instance.new("UICorner", MF)
MFCorner.CornerRadius = UDim.new(0, 10)

local MFS = Instance.new("UIStroke", MF)
MFS.Color = Theme
MFS.Thickness = 2
table.insert(Themed, {Obj = MFS, Prop = "Color"})

local TB = Instance.new("Frame")
TB.Size = UDim2.new(1, 0, 0, 45)
TB.BackgroundColor3 = Color3.fromRGB(22, 19, 28)
TB.BorderSizePixel = 0
TB.Parent = MF

local TBSep = Instance.new("Frame")
TBSep.Size = UDim2.new(1, 0, 0, 1)
TBSep.Position = UDim2.new(0, 0, 1, 0)
TBSep.BackgroundColor3 = Color3.fromRGB(40, 35, 50)
TBSep.BorderSizePixel = 0
TBSep.Parent = TB

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 200, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "NEO HUB <font color='rgb(120,120,140)'>v1.0</font>"
Title.RichText = true
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TB

MakeDraggable(MF, TB)

local SB = Instance.new("Frame")
SB.Size = UDim2.new(0, 140, 1, -46)
SB.Position = UDim2.new(0, 0, 0, 46)
SB.BackgroundColor3 = Color3.fromRGB(22, 19, 28)
SB.BorderSizePixel = 0
SB.Parent = MF

local SBL = Instance.new("UIListLayout", SB)
SBL.Padding = UDim.new(0, 5)

local SBP = Instance.new("UIPadding", SB)
SBP.PaddingTop = UDim.new(0, 10)
SBP.PaddingLeft = UDim.new(0, 10)
SBP.PaddingRight = UDim.new(0, 10)

local CT = Instance.new("Frame")
CT.Size = UDim2.new(1, -140, 1, -46)
CT.Position = UDim2.new(0, 140, 0, 46)
CT.BackgroundTransparency = 1
CT.Parent = MF

-- ========== CREADORES DE UI ==========
local Tabs = {}

local function CreateTab(name, icon)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 36)
    Btn.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
    Btn.Text = "   " .. icon .. "   " .. name
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 13
    Btn.TextColor3 = Color3.fromRGB(180, 180, 200)
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.AutoButtonColor = false
    Btn.Parent = SB
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.ScrollBarThickness = 2
    Page.ScrollBarImageColor3 = Theme
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.Visible = false
    Page.Parent = CT
    table.insert(Themed, {Obj = Page, Prop = "ScrollBarImageColor3"})

    local PL = Instance.new("UIListLayout", Page)
    PL.Padding = UDim.new(0, 8)
    PL.SortOrder = Enum.SortOrder.LayoutOrder

    local PP = Instance.new("UIPadding", Page)
    PP.PaddingTop = UDim.new(0, 15)
    PP.PaddingLeft = UDim.new(0, 15)
    PP.PaddingRight = UDim.new(0, 15)
    PP.PaddingBottom = UDim.new(0, 15)

    Tabs[name] = {Button = Btn, Page = Page}

    Btn.MouseButton1Click:Connect(function()
        for _, t in pairs(Tabs) do
            t.Page.Visible = false
            t.Button.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
            t.Button.TextColor3 = Color3.fromRGB(180, 180, 200)
        end
        Page.Visible = true
        Btn.BackgroundColor3 = Theme
        Btn.TextColor3 = Color3.new(1, 1, 1)
    end)
    return Page
end

local function CreateLabel(parent, text, size)
    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, 0, 0, size or 20)
    L.BackgroundTransparency = 1
    L.Text = text
    L.Font = Enum.Font.GothamBold
    L.TextSize = 13
    L.TextColor3 = Color3.new(1, 1, 1)
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.Parent = parent
end

local function CreateButton(parent, text, callback)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, 0, 0, 38)
    B.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
    B.Text = text
    B.Font = Enum.Font.GothamSemibold
    B.TextSize = 13
    B.TextColor3 = Color3.new(1, 1, 1)
    B.AutoButtonColor = false
    B.Parent = parent
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 6)

    local S = Instance.new("UIStroke", B)
    S.Color = Theme
    S.Thickness = 1
    S.Transparency = 0.7
    table.insert(Themed, {Obj = S, Prop = "Color"})

    B.MouseEnter:Connect(function()
        TS:Create(B, TweenInfo.new(0.2), {BackgroundColor3 = Theme}):Play()
    end)
    B.MouseLeave:Connect(function()
        TS:Create(B, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30, 26, 38)}):Play()
    end)
    B.MouseButton1Click:Connect(function() pcall(callback) end)
    return B
end

local function CreateToggle(parent, text, default, callback)
    local F = Instance.new("Frame")
    F.Size = UDim2.new(1, 0, 0, 38)
    F.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
    F.Parent = parent
    Instance.new("UICorner", F).CornerRadius = UDim.new(0, 6)

    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, -60, 1, 0)
    L.Position = UDim2.new(0, 15, 0, 0)
    L.BackgroundTransparency = 1
    L.Text = text
    L.Font = Enum.Font.GothamSemibold
    L.TextSize = 13
    L.TextColor3 = Color3.new(1, 1, 1)
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.Parent = F

    local SW = Instance.new("TextButton")
    SW.Size = UDim2.new(0, 42, 0, 22)
    SW.AnchorPoint = Vector2.new(1, 0.5)
    SW.Position = UDim2.new(1, -10, 0.5, 0)
    SW.BackgroundColor3 = default and Theme or Color3.fromRGB(60, 55, 75)
    SW.Text = ""
    SW.AutoButtonColor = false
    SW.Parent = F
    Instance.new("UICorner", SW).CornerRadius = UDim.new(1, 0)

    local D = Instance.new("Frame")
    D.Size = UDim2.new(0, 16, 0, 16)
    D.AnchorPoint = Vector2.new(0, 0.5)
    D.Position = default and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    D.BackgroundColor3 = Color3.new(1, 1, 1)
    D.Parent = SW
    Instance.new("UICorner", D).CornerRadius = UDim.new(1, 0)

    local state = default or false
    SW.MouseButton1Click:Connect(function()
        state = not state
        TS:Create(SW, TweenInfo.new(0.25), {BackgroundColor3 = state and Theme or Color3.fromRGB(60, 55, 75)}):Play()
        TS:Create(D, TweenInfo.new(0.25), {Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)}):Play()
        pcall(callback, state)
    end)
end

-- ========== CATEGORÍAS ==========
local Home = CreateTab("Home", "🏠")
local Player = CreateTab("Player", "👤")
local Teleport = CreateTab("Teleport", "🌀")
local Misc = CreateTab("Misc", "⚙")
local Settings = CreateTab("Settings", "🔧")

-- ====== HOME ======
local Banner = Instance.new("Frame")
Banner.Size = UDim2.new(1, 0, 0, 90)
Banner.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
Banner.Parent = Home
Instance.new("UICorner", Banner).CornerRadius = UDim.new(0, 8)

local BS = Instance.new("UIStroke", Banner)
BS.Color = Theme
BS.Thickness = 2
table.insert(Themed, {Obj = BS, Prop = "Color"})

local BT = Instance.new("TextLabel")
BT.Size = UDim2.new(1, 0, 0, 30)
BT.Position = UDim2.new(0, 0, 0, 20)
BT.BackgroundTransparency = 1
BT.Text = "NEO UNCOPYLOCKEDS"
BT.Font = Enum.Font.GothamBold
BT.TextSize = 22
BT.TextColor3 = Theme
BT.Parent = Banner
table.insert(Themed, {Obj = BT, Prop = "TextColor3"})

local BSub = Instance.new("TextLabel")
BSub.Size = UDim2.new(1, 0, 0, 20)
BSub.Position = UDim2.new(0, 0, 0, 50)
BSub.BackgroundTransparency = 1
BSub.Text = "discord.gg/FAjBda9fvh"
BSub.Font = Enum.Font.Gotham
BSub.TextSize = 13
BSub.TextColor3 = Color3.fromRGB(180, 180, 200)
BSub.Parent = Banner

local function InfoText(parent, t)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 25)
    l.BackgroundTransparency = 1
    l.Text = " • " .. t
    l.Font = Enum.Font.Gotham
    l.TextSize = 13
    l.TextColor3 = Color3.fromRGB(200, 200, 220)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
end

CreateLabel(Home, "📋 Panel de Información", 30)
InfoText(Home, "Juego: " .. game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name)
InfoText(Home, "Place ID: " .. game.PlaceId)
InfoText(Home, "Jugadores: " .. #Players:GetPlayers() .. " / " .. Players.MaxPlayers)
InfoText(Home, "Usa RightShift para ocultar/mostrar el menú.")

-- ====== PLAYER ======
CreateLabel(Player, "🚀 Movimiento")
CreateToggle(Player, "Fly (WASD + Space/Ctrl)", false, function(s)
    if s then StartFly() else StopFly() end
end)
CreateToggle(Player, "Noclip (Atravesar paredes)", false, function(s) _G.NEO_Noclip = s end)
CreateToggle(Player, "Salto Infinito", false, function(s) _G.NEO_InfJump = s end)

CreateLabel(Player, "⚡ Estadísticas")
CreateToggle(Player, "Velocidad Rápida (50)", false, function(s)
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = s and 50 or 16 end
end)
CreateToggle(Player, "Súper Velocidad (100)", false, function(s)
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = s and 100 or 16 end
end)
CreateToggle(Player, "Súper Salto (100)", false, function(s)
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = s and 100 or 50 end
end)

CreateLabel(Player, "🔧 Personaje")
CreateButton(Player, "Resetear Personaje", function()
    if LP.Character then LP.Character:BreakJoints() end
end)
CreateButton(Player, "Respawn (Forzar)", function() LP:LoadCharacter() end)

-- ====== TELEPORT ======
CreateLabel(Teleport, "👥 Teleport a Jugadores")

local PlayerList = Instance.new("Frame")
PlayerList.Size = UDim2.new(1, 0, 0, 10)
PlayerList.BackgroundTransparency = 1
PlayerList.AutomaticSize = Enum.AutomaticSize.Y
PlayerList.Parent = Teleport

local PL_Layout = Instance.new("UIListLayout", PlayerList)
PL_Layout.Padding = UDim.new(0, 5)

local function RefreshPlayers()
    for _, c in PlayerList:GetChildren() do if c:IsA("Frame") then c:Destroy() end end
    for _, p in Players:GetPlayers() do
        if p ~= LP then
            local Row = Instance.new("Frame")
            Row.Size = UDim2.new(1, 0, 0, 36)
            Row.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
            Row.Parent = PlayerList
            Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 6)

            local Name = Instance.new("TextLabel")
            Name.Size = UDim2.new(1, -70, 1, 0)
            Name.Position = UDim2.new(0, 12, 0, 0)
            Name.BackgroundTransparency = 1
            Name.Text = p.DisplayName
            Name.Font = Enum.Font.GothamSemibold
            Name.TextSize = 13
            Name.TextColor3 = Color3.new(1, 1, 1)
            Name.TextXAlignment = Enum.TextXAlignment.Left
            Name.Parent = Row

            local TPBtn = Instance.new("TextButton")
            TPBtn.Size = UDim2.new(0, 50, 0, 24)
            TPBtn.AnchorPoint = Vector2.new(1, 0.5)
            TPBtn.Position = UDim2.new(1, -8, 0.5, 0)
            TPBtn.BackgroundColor3 = Theme
            TPBtn.Text = "Ir"
            TPBtn.Font = Enum.Font.GothamBold
            TPBtn.TextSize = 12
            TPBtn.TextColor3 = Color3.new(1, 1, 1)
            TPBtn.AutoButtonColor = false
            TPBtn.Parent = Row
            Instance.new("UICorner", TPBtn).CornerRadius = UDim.new(0, 4)
            table.insert(Themed, {Obj = TPBtn, Prop = "BackgroundColor3"})

            TPBtn.MouseButton1Click:Connect(function()
                local my = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                local their = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if my and their then my.CFrame = their.CFrame * CFrame.new(0, 0, 3) end
            end)
        end
    end
end
RefreshPlayers()
spawn(function() while SG.Parent do wait(3) pcall(RefreshPlayers) end end)

CreateButton(Teleport, "🔄 Actualizar Jugadores", RefreshPlayers)

CreateLabel(Teleport, "📍 Waypoints Personalizados", 30)

local WPBox = Instance.new("Frame")
WPBox.Size = UDim2.new(1, 0, 0, 38)
WPBox.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
WPBox.Parent = Teleport
Instance.new("UICorner", WPBox).CornerRadius = UDim.new(0, 6)
local WPBoxStroke = Instance.new("UIStroke", WPBox)
WPBoxStroke.Color = Color3.fromRGB(60, 55, 75)
WPBoxStroke.Thickness = 1

local WPInput = Instance.new("TextBox")
WPInput.Size = UDim2.new(1, -90, 1, 0)
WPInput.Position = UDim2.new(0, 10, 0, 0)
WPInput.BackgroundTransparency = 1
WPInput.PlaceholderText = "Escribe un nombre..."
WPInput.PlaceholderColor3 = Color3.fromRGB(130, 130, 150)
WPInput.Text = ""
WPInput.Font = Enum.Font.Gotham
WPInput.TextSize = 13
WPInput.TextColor3 = Color3.new(1, 1, 1)
WPInput.TextXAlignment = Enum.TextXAlignment.Left
WPInput.ClearTextOnFocus = false
WPInput.Parent = WPBox

local WPSave = Instance.new("TextButton")
WPSave.Size = UDim2.new(0, 70, 0, 26)
WPSave.AnchorPoint = Vector2.new(1, 0.5)
WPSave.Position = UDim2.new(1, -6, 0.5, 0)
WPSave.BackgroundColor3 = Theme
WPSave.Text = "Guardar"
WPSave.Font = Enum.Font.GothamBold
WPSave.TextSize = 12
WPSave.TextColor3 = Color3.new(1, 1, 1)
WPSave.Parent = WPBox
Instance.new("UICorner", WPSave).CornerRadius = UDim.new(0, 4)
table.insert(Themed, {Obj = WPSave, Prop = "BackgroundColor3"})

local WPList = Instance.new("Frame")
WPList.Size = UDim2.new(1, 0, 0, 10)
WPList.BackgroundTransparency = 1
WPList.AutomaticSize = Enum.AutomaticSize.Y
WPList.Parent = Teleport

local WPL_Layout = Instance.new("UIListLayout", WPList)
WPL_Layout.Padding = UDim.new(0, 5)

local function RefreshWaypoints()
    for _, c in WPList:GetChildren() do if c:IsA("Frame") then c:Destroy() end end
    for name, pos in pairs(Waypoints) do
        local Row = Instance.new("Frame")
        Row.Size = UDim2.new(1, 0, 0, 36)
        Row.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
        Row.Parent = WPList
        Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 6)

        local Name = Instance.new("TextLabel")
        Name.Size = UDim2.new(1, -120, 1, 0)
        Name.Position = UDim2.new(0, 12, 0, 0)
        Name.BackgroundTransparency = 1
        Name.Text = "📌 " .. name
        Name.Font = Enum.Font.GothamSemibold
        Name.TextSize = 13
        Name.TextColor3 = Color3.new(1, 1, 1)
        Name.TextXAlignment = Enum.TextXAlignment.Left
        Name.Parent = Row

        local GoBtn = Instance.new("TextButton")
        GoBtn.Size = UDim2.new(0, 45, 0, 24)
        GoBtn.AnchorPoint = Vector2.new(1, 0.5)
        GoBtn.Position = UDim2.new(1, -65, 0.5, 0)
        GoBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
        GoBtn.Text = "Ir"
        GoBtn.Font = Enum.Font.GothamBold
        GoBtn.TextSize = 12
        GoBtn.TextColor3 = Color3.new(1, 1, 1)
        GoBtn.Parent = Row
        Instance.new("UICorner", GoBtn).CornerRadius = UDim.new(0, 4)

        GoBtn.MouseButton1Click:Connect(function()
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(pos) end
        end)

        local DelBtn = Instance.new("TextButton")
        DelBtn.Size = UDim2.new(0, 50, 0, 24)
        DelBtn.AnchorPoint = Vector2.new(1, 0.5)
        DelBtn.Position = UDim2.new(1, -8, 0.5, 0)
        DelBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
        DelBtn.Text = "Borrar"
        DelBtn.Font = Enum.Font.GothamBold
        DelBtn.TextSize = 11
        DelBtn.TextColor3 = Color3.new(1, 1, 1)
        DelBtn.Parent = Row
        Instance.new("UICorner", DelBtn).CornerRadius = UDim.new(0, 4)

        DelBtn.MouseButton1Click:Connect(function()
            Waypoints[name] = nil
            RefreshWaypoints()
        end)
    end
end

WPSave.MouseButton1Click:Connect(function()
    local name = WPInput.Text
    if name == "" then name = "WP " .. (#Waypoints + 1) end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        Waypoints[name] = hrp.Position
        WPInput.Text = ""
        RefreshWaypoints()
    end
end)

CreateLabel(Teleport, "🌍 Mapa", 30)
CreateButton(Teleport, "TP al Spawn", function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local spawnLoc = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
    if spawnLoc then hrp.CFrame = spawnLoc.CFrame + Vector3.new(0, 5, 0) else hrp.CFrame = CFrame.new(0, 50, 0) end
end)

-- ====== MISC ======
CreateLabel(Misc, "🛠 Servidor y Anti-Kick")
CreateToggle(Misc, "Anti AFK (Evitar desconexión)", false, function(s)
    if s then
        _G.NEO_AntiAFK = LP.Idled:Connect(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    else
        if _G.NEO_AntiAFK then _G.NEO_AntiAFK:Disconnect() _G.NEO_AntiAFK = nil end
    end
end)
CreateButton(Misc, "Reconectar al Servidor", function() TPS:Teleport(game.PlaceId, LP) end)
CreateButton(Misc, "Copiar Enlace del Juego", function()
    if setclipboard then setclipboard("https://www.roblox.com/games/"..game.PlaceId) end
end)
CreateButton(Misc, "Copiar JobID (Servidor Exacto)", function()
    if setclipboard then setclipboard(game.JobId) end
end)

CreateLabel(Misc, "🌟 Iluminación y Extras")
CreateToggle(Misc, "Fullbright (Ver en la oscuridad)", false, function(s)
    local light = game:GetService("Lighting")
    if s then
        light.Brightness = 2
        light.ClockTime = 14
        light.FogEnd = 100000
        light.GlobalShadows = false
        light.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    else
        light.Brightness = 1
        light.FogEnd = 1000
        light.GlobalShadows = true
    end
end)

CreateButton(Misc, "Activar Click TP (Herramienta)", function()
    local tool = Instance.new("Tool")
    tool.Name = "NEO Click TP"
    tool.RequiresHandle = false
    tool.Parent = LP.Backpack
    tool.Activated:Connect(function()
        local mouse = LP:GetMouse()
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp and mouse.Hit then hrp.CFrame = mouse.Hit + Vector3.new(0, 4, 0) end
    end)
end)

-- ====== SETTINGS ======
CreateLabel(Settings, "🎨 Personalización del Menú")

local Colors = {
    Color3.fromRGB(149, 76, 233),
    Color3.fromRGB(76, 150, 233),
    Color3.fromRGB(46, 204, 113),
    Color3.fromRGB(231, 76, 60),
    Color3.fromRGB(243, 156, 18),
    Color3.fromRGB(233, 76, 180),
    Color3.fromRGB(0, 212, 255),
}

local ColorGrid = Instance.new("Frame")
ColorGrid.Size = UDim2.new(1, 0, 0, 40)
ColorGrid.BackgroundTransparency = 1
ColorGrid.Parent = Settings

local CG_Layout = Instance.new("UIListLayout", ColorGrid)
CG_Layout.FillDirection = Enum.FillDirection.Horizontal
CG_Layout.Padding = UDim.new(0, 10)

for _, color in ipairs(Colors) do
    local CB = Instance.new("TextButton")
    CB.Size = UDim2.new(0, 36, 0, 36)
    CB.BackgroundColor3 = color
    CB.Text = ""
    CB.Parent = ColorGrid
    Instance.new("UICorner", CB).CornerRadius = UDim.new(1, 0)

    CB.MouseButton1Click:Connect(function()
        Theme = color
        for _, objData in ipairs(Themed) do
            pcall(function() objData.Obj[objData.Prop] = color end)
        end
        for _, t in pairs(Tabs) do
            if t.Page.Visible then t.Button.BackgroundColor3 = color end
        end
    end)
end

CreateLabel(Settings, "💬 Comunidad", 30)
CreateButton(Settings, "Copiar Enlace de Discord", function()
    if setclipboard then setclipboard("https://discord.gg/FAjBda9fvh") end
end)

-- INFO DEL DISCORD (debajo del botón de copiar enlace)
local DiscordInfo = Instance.new("Frame")
DiscordInfo.Size = UDim2.new(1, 0, 0, 75)
DiscordInfo.BackgroundColor3 = Color3.fromRGB(30, 26, 38)
DiscordInfo.Parent = Settings
Instance.new("UICorner", DiscordInfo).CornerRadius = UDim.new(0, 8)

local DiscordStroke = Instance.new("UIStroke", DiscordInfo)
DiscordStroke.Color = Color3.fromRGB(60, 55, 75)
DiscordStroke.Thickness = 1

local DiscordText = Instance.new("TextLabel")
DiscordText.Size = UDim2.new(1, -20, 1, -10)
DiscordText.Position = UDim2.new(0, 10, 0, 5)
DiscordText.BackgroundTransparency = 1
DiscordText.Text = "📢 En el Discord se publicarán nuevas actualizaciones del menú, nuevas funciones, soporte y más. ¡Únete!\n\ndiscord.gg/FAjBda9fvh"
DiscordText.Font = Enum.Font.Gotham
DiscordText.TextSize = 12
DiscordText.TextColor3 = Color3.fromRGB(180, 180, 200)
DiscordText.TextXAlignment = Enum.TextXAlignment.Left
DiscordText.TextYAlignment = Enum.TextYAlignment.Top
DiscordText.TextWrapped = true
DiscordText.Parent = DiscordInfo

CreateLabel(Settings, "⚠️ Peligro", 30)
local DestroyBtn = CreateButton(Settings, "Destruir Menú Completamente", function()
    StopFly()
    _G.NEO_Noclip = false
    _G.NEO_InfJump = false
    SG:Destroy()
end)
DestroyBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
DestroyBtn.TextColor3 = Color3.new(1, 0.8, 0.8)

-- ========== CONTROL DE APERTURA ==========
local menuOpen = false
local function ToggleMenu()
    menuOpen = not menuOpen
    MF.Visible = menuOpen
end

FB.MouseButton1Click:Connect(function()
    if not fbDragged() then ToggleMenu() end
end)

UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then ToggleMenu() end
end)

Tabs["Home"].Button.BackgroundColor3 = Theme
Tabs["Home"].Button.TextColor3 = Color3.new(1, 1, 1)
Tabs["Home"].Page.Visible = true

print("[NEO Hub v1.0] Cargado | discord.gg/FAjBda9fvh")
