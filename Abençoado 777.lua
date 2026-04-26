-- 777_SKYWARD MASTER V4.8 (FINAL) - BY ABENÇOADO_77

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local lp = Players.LocalPlayer

-- [ VARIÁVEIS DE CONTROLE ]
local CorSelecionada = nil
local ModoRGB = false
local GhostModeAtivo = false
local AntiAtravessarForte = false
local ReachAtivo = false
local AntiPuloAtivo = false
local AntiPedraAtivo = false
local ReachSize = 20
local CurrentBall = nil

-- Configurações Anti Pedra / Posse
local DISTANCIA_POSSE = 5

-- [ COMPATIBILIDADE DE UI - FORÇADA ]
local function GetUIFolder()
    local success, folder = pcall(function()
        return gethui and gethui() or CoreGui:FindFirstChild("RobloxGui") or CoreGui
    end)
    return success and folder or lp:WaitForChild("PlayerGui")
end

if GetUIFolder():FindFirstChild("Skyward_V4") then GetUIFolder().Skyward_V4:Destroy() end

local ScreenGui = Instance.new("ScreenGui", GetUIFolder())
ScreenGui.Name = "Skyward_V4"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- [ NOTIFICAÇÃO ]
local function Notify(text, color)
    local Notification = Instance.new("Frame", ScreenGui)
    Notification.Size = UDim2.new(0, 200, 0, 40)
    Notification.Position = UDim2.new(1, 10, 0.9, -10)
    Notification.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Notification.BorderSizePixel = 0

    local Line = Instance.new("Frame", Notification)
    Line.Size = UDim2.new(0, 3, 1, 0)
    Line.BackgroundColor3 = color or Color3.fromRGB(0, 150, 255)
    Line.BorderSizePixel = 0

    local Label = Instance.new("TextLabel", Notification)
    Label.Size = UDim2.new(1, -10, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.Font = "Gotham"
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left

    Notification:TweenPosition(UDim2.new(1, -210, 0.9, -10), "Out", "Quart", 0.5, true)
    task.delay(3, function()
        pcall(function()
            Notification:TweenPosition(UDim2.new(1, 10, 0.9, -10), "In", "Quart", 0.5, true, function()
                Notification:Destroy()
            end)
        end)
    end)
end

-- [ ARRASTAR ]
local function MakeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = true; dragStart = input.Position; startPos = gui.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- [ LÓGICA DA BOLA ]
local function IsBall(obj)
    return obj:IsA("BasePart") and (obj.Name:lower():find("ball") or obj.Name:lower():find("bola") or (obj:IsA("Part") and obj.Shape == Enum.PartType.Ball))
end

local function ApplyBallMods(obj)
    if not obj or not IsBall(obj) then return end
    
    if ModoRGB then
        obj.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1)
    elseif CorSelecionada then
        obj.Color = CorSelecionada
    end

    if ReachAtivo then
        obj.Size = Vector3.new(ReachSize, ReachSize, ReachSize)
        obj.CanCollide = false
    else
        if obj.Size.X > 5 then
            obj.Size = Vector3.new(2.8, 2.8, 2.8)
            obj.CanCollide = true
        end
    end

    obj.Material = Enum.Material.SmoothPlastic
    if obj:IsA("MeshPart") then obj.TextureID = "" end
    for _, child in ipairs(obj:GetChildren()) do
        if child:IsA("Texture") or child:IsA("Decal") or child:IsA("SurfaceAppearance") then
            child:Destroy()
        elseif child:IsA("SpecialMesh") then
            child.TextureId = ""
        end
    end
    CurrentBall = obj
end

Workspace.DescendantAdded:Connect(function(d) task.wait(0.1); if IsBall(d) then ApplyBallMods(d) end end)

-- [ FUNÇÕES AUXILIARES ]
local function grudar(ball)
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp or ball:FindFirstChild("AntiBallWeld") then return end
    local weld = Instance.new("WeldConstraint")
    weld.Name = "AntiBallWeld"
    weld.Part0 = hrp; weld.Part1 = ball; weld.Parent = ball
    ball.CanCollide = false; ball.Massless = true
end

local function soltar(ball)
    if ball:FindFirstChild("AntiBallWeld") then
        ball.AntiBallWeld:Destroy()
        ball.CanCollide = true; ball.Massless = false
    end
end

-- [ INTERFACE PRINCIPAL ]
local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 300, 0, 380)
Main.Position = UDim2.new(0.5, -150, 0.5, -190)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Main.BorderSizePixel = 1; Main.BorderColor3 = Color3.fromRGB(40, 40, 40)
Main.Visible = true 
MakeDraggable(Main)

local Shortcut = Instance.new("TextButton", ScreenGui)
Shortcut.Size = UDim2.new(0, 50, 0, 50); Shortcut.Position = UDim2.new(0.02, 0, 0.1, 0)
Shortcut.BackgroundColor3 = Color3.fromRGB(15, 15, 15); Shortcut.Text = "7"; Shortcut.TextColor3 = Color3.new(0, 1, 1)
Shortcut.Font = "GothamBold"; Shortcut.TextSize = 25; Shortcut.Visible = false
Instance.new("UICorner", Shortcut).CornerRadius = UDim.new(1, 0)
MakeDraggable(Shortcut)

local TopBar = Instance.new("Frame", Main)
TopBar.Size = UDim2.new(1, 0, 0, 30); TopBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20); TopBar.BorderSizePixel = 0

local CloseBtn = Instance.new("TextButton", TopBar)
CloseBtn.Size = UDim2.new(0, 30, 1, 0); CloseBtn.Position = UDim2.new(1, -30, 0, 0); CloseBtn.Text = "X"; CloseBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0); CloseBtn.TextColor3 = Color3.new(1,1,1); CloseBtn.Font = "GothamBold"; CloseBtn.BorderSizePixel = 0

local MiniBtn = Instance.new("TextButton", TopBar)
MiniBtn.Size = UDim2.new(0, 30, 1, 0); MiniBtn.Position = UDim2.new(1, -60, 0, 0); MiniBtn.Text = "_"; MiniBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30); MiniBtn.TextColor3 = Color3.new(1,1,1); MiniBtn.Font = "GothamBold"; MiniBtn.BorderSizePixel = 0

CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)
MiniBtn.MouseButton1Click:Connect(function() Main.Visible = false; Shortcut.Visible = true; Notify("Minimizado", Color3.new(1,1,1)) end)
Shortcut.MouseButton1Click:Connect(function() Main.Visible = true; Shortcut.Visible = false end)

UserInputService.InputBegan:Connect(function(input, proc)
    if not proc and input.KeyCode == Enum.KeyCode.K then
        Main.Visible = not Main.Visible
        Shortcut.Visible = false
    end
end)

-- [ ABAS ]
local SideBar = Instance.new("Frame", Main)
SideBar.Size = UDim2.new(0, 70, 1, -30); SideBar.Position = UDim2.new(0, 0, 0, 30); SideBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20); SideBar.BorderSizePixel = 0

local bBall = Instance.new("TextButton", SideBar); bBall.Size = UDim2.new(1, 0, 0, 50); bBall.Text = "BOLA"; bBall.TextColor3 = Color3.new(1, 1, 1); bBall.BackgroundTransparency = 1; bBall.Font = "GothamBold"
local bOpt = Instance.new("TextButton", SideBar); bOpt.Size = UDim2.new(1, 0, 0, 50); bOpt.Position = UDim2.new(0, 0, 0, 50); bOpt.Text = "MENU"; bOpt.TextColor3 = Color3.fromRGB(150, 150, 150); bOpt.BackgroundTransparency = 1; bOpt.Font = "GothamBold"
local bUtil = Instance.new("TextButton", SideBar); bUtil.Size = UDim2.new(1, 0, 0, 50); bUtil.Position = UDim2.new(0, 0, 0, 100); bUtil.Text = "ÚTIL"; bUtil.TextColor3 = Color3.fromRGB(150, 150, 150); bUtil.BackgroundTransparency = 1; bUtil.Font = "GothamBold"

local Container = Instance.new("Frame", Main); Container.Size = UDim2.new(1, -80, 1, -40); Container.Position = UDim2.new(0, 75, 0, 35); Container.BackgroundTransparency = 1

local BallPage = Instance.new("ScrollingFrame", Container); BallPage.Size = UDim2.new(1, 0, 1, 0); BallPage.BackgroundTransparency = 1; BallPage.ScrollBarThickness = 2
local OptPage = Instance.new("ScrollingFrame", Container); OptPage.Size = UDim2.new(1, 0, 1, 0); OptPage.BackgroundTransparency = 1; OptPage.Visible = false; OptPage.ScrollBarThickness = 2
local UtilPage = Instance.new("ScrollingFrame", Container); UtilPage.Size = UDim2.new(1, 0, 1, 0); UtilPage.BackgroundTransparency = 1; UtilPage.Visible = false; UtilPage.ScrollBarThickness = 2

local function Layout(p) local l = Instance.new("UIListLayout", p); l.Padding = UDim.new(0, 8); l.HorizontalAlignment = Enum.HorizontalAlignment.Center end
Layout(BallPage); Layout(OptPage); Layout(UtilPage)

local function OpenPage(page, btn)
    BallPage.Visible = false; OptPage.Visible = false; UtilPage.Visible = false
    bBall.TextColor3 = Color3.fromRGB(150,150,150); bOpt.TextColor3 = Color3.fromRGB(150,150,150); bUtil.TextColor3 = Color3.fromRGB(150,150,150)
    page.Visible = true; btn.TextColor3 = Color3.new(1,1,1)
end

bBall.MouseButton1Click:Connect(function() OpenPage(BallPage, bBall) end)
bOpt.MouseButton1Click:Connect(function() OpenPage(OptPage, bOpt) end)
bUtil.MouseButton1Click:Connect(function() OpenPage(UtilPage, bUtil) end)

-- [ SISTEMA DE CORES ]
local cores = {{"VERMELHO", Color3.new(1, 0, 0)}, {"VERDE", Color3.new(0, 1, 0)}, {"AZUL", Color3.new(0, 0.5, 1)}, {"AMARELO", Color3.new(1, 1, 0)}, {"BRANCO", Color3.new(1, 1, 1)}}
for _, d in ipairs(cores) do
    local b = Instance.new("TextButton", BallPage); b.Size = UDim2.new(0.9, 0, 0, 35); b.BackgroundColor3 = d[2]; b.Text = d[1]; b.Font = "GothamBold"; b.BorderSizePixel = 0
    b.MouseButton1Click:Connect(function() ModoRGB = false; CorSelecionada = d[2]; for _, v in ipairs(Workspace:GetDescendants()) do if IsBall(v) then ApplyBallMods(v) end end end)
end

local bRGB = Instance.new("TextButton", BallPage); bRGB.Size = UDim2.new(0.9, 0, 0, 40); bRGB.Text = "MODO RGB"; bRGB.BackgroundColor3 = Color3.fromRGB(30, 30, 30); bRGB.TextColor3 = Color3.new(0, 1, 1); bRGB.Font = "GothamBold"; bRGB.BorderSizePixel = 0
bRGB.MouseButton1Click:Connect(function() ModoRGB = not ModoRGB end)

-- [ FUNÇÃO CRIAR BOTÃO ]
local function CreateButton(txt, parent, color, cb)
    local b = Instance.new("TextButton", parent); b.Size = UDim2.new(0.95, 0, 0, 35); b.BackgroundColor3 = color; b.Text = txt; b.TextColor3 = Color3.new(1, 1, 1); b.Font = "GothamBold"; b.BorderSizePixel = 0
    b.MouseButton1Click:Connect(cb)
end

-- [ TOGGLES ]
local function CreateToggle(txt, parent, cb)
    local b = Instance.new("TextButton", parent); b.Size = UDim2.new(0.95, 0, 0, 35); b.BackgroundColor3 = Color3.fromRGB(25, 25, 25); b.Text = txt; b.TextColor3 = Color3.new(1, 1, 1); b.Font = "GothamBold"; b.BorderSizePixel = 0
    local active = false
    b.MouseButton1Click:Connect(function()
        active = not active
        b.BackgroundColor3 = active and Color3.fromRGB(0, 100, 255) or Color3.fromRGB(25, 25, 25)
        cb(active); Notify(txt .. (active and " ON" or " OFF"), b.BackgroundColor3)
    end)
end

-- ABA MENU (Otimizações)
CreateToggle("otimização", OptPage, function(v) GhostModeAtivo = v end)
CreateToggle("otimização 2", OptPage, function(v) AntiAtravessarForte = v end)
CreateToggle("otimização 3", OptPage, function(v) ReachAtivo = v end)

-- [ OPÇÕES INTEGRADAS DO PAINEL JOSHZZ ]
CreateButton("Limpar Texturas", OptPage, Color3.fromRGB(40, 40, 40), function()
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("BasePart") then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
        elseif v:IsA("Decal") or v:IsA("Texture") then
            v:Destroy()
        end
    end
    Notify("Texturas Removidas!", Color3.new(1, 1, 1))
end)

CreateButton("Otimizar Iluminação", OptPage, Color3.fromRGB(60, 60, 60), function()
    local lighting = game:GetService("Lighting")
    lighting.GlobalShadows = false
    lighting.FogEnd = 9e9
    lighting.Brightness = 1
    for _, v in pairs(lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("BloomEffect") or v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") then
            v.Enabled = false
        end
    end
    Notify("Luzes Otimizadas!", Color3.new(1, 0.8, 0))
end)

CreateButton("Remover Efeitos/Partículas", OptPage, Color3.fromRGB(80, 80, 80), function()
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        elseif v:IsA("MeshPart") then
            v.RenderFidelity = Enum.RenderFidelity.Performance
        end
    end
    Notify("Efeitos Desativados!", Color3.new(0.5, 1, 0.5))
end)

-- ABA ÚTIL
CreateToggle("Anti Pulo", UtilPage, function(v) AntiPuloAtivo = v end)
CreateToggle("Anti Pedra", UtilPage, function(v) AntiPedraAtivo = v end)

-- [ LOOP PRINCIPAL ]
RunService.Heartbeat:Connect(function()
    local char = lp.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        if not CurrentBall or not CurrentBall.Parent then
            for _, v in ipairs(Workspace:GetDescendants()) do if IsBall(v) then CurrentBall = v break end end
        end

        local estouComABola = false
        if CurrentBall then
            ApplyBallMods(CurrentBall)
            
            local dist = (CurrentBall.Position - char.HumanoidRootPart.Position).Magnitude
            if dist <= DISTANCIA_POSSE then
                estouComABola = true
                if AntiPedraAtivo then grudar(CurrentBall) end
            else
                if AntiPedraAtivo then soltar(CurrentBall) end
            end
        end

        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= lp and other.Character then
                for _, part in ipairs(other.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if GhostModeAtivo then
                            part.CanCollide = not estouComABola
                        elseif AntiAtravessarForte then 
                            part.CanCollide = true 
                        end
                    end
                end
            end
        end

        if char:FindFirstChild("Humanoid") then
            char.Humanoid.JumpPower = AntiPuloAtivo and 0 or 50
        end
    end
end)

Notify("Skyward V4 Carregado!", Color3.new(0, 1, 1))
