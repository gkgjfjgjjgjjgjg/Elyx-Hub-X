local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Variáveis de Controle das Funções
local ESP_Ativado = false
local Linhas_Ativadas = false
local Assistencia_Ativada = false
local Tamanho_FOV = 100

-- Tabelas para armazenar os efeitos visuais de cada jogador
local HighlightsAtivos = {}
local LinhasAtivas = {}

----------------------------------------------------------------
-- CÓDIGO DO FOV CIRCLE NATIVO PARA MOBILE (GUI VISUAL)
----------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MobileFovGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local sucesso, erro = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not sucesso then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local FovCircle = Instance.new("Frame")
FovCircle.Name = "FovCircle"
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FovCircle.BackgroundTransparency = 1 
FovCircle.BorderSizePixel = 0
FovCircle.Position = UDim2.new(0.5, 0, 0.5, 0) 
FovCircle.Size = UDim2.new(0, Tamanho_FOV * 2, 0, Tamanho_FOV * 2)
FovCircle.Visible = Assistencia_Ativada 
FovCircle.Parent = ScreenGui

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(255, 255, 255) 
UIStroke.Thickness = 1.5
UIStroke.Transparency = 0.3
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke.Parent = FovCircle

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(1, 0) 
UICorner.Parent = FovCircle

local function AtualizarCirculoVisual()
    FovCircle.Visible = Assistencia_Ativada
    FovCircle.Size = UDim2.new(0, Tamanho_FOV * 2, 0, Tamanho_FOV * 2)
end

----------------------------------------------------------------
-- 1. LÓGICA DE ESP EM CAIXAS (COMPATÍVEL COM CELULAR)
----------------------------------------------------------------
local function AtualizarESP()
   for _, player in ipairs(Players:GetPlayers()) do
      if player ~= LocalPlayer then
         local char = player.Character
         if ESP_Ativado and char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChildOfClass("Humanoid").Health > 0 then
            if not HighlightsAtivos[player] then
               local bGui = Instance.new("BillboardGui")
               bGui.Name = "EspMobileBox"
               bGui.Size = UDim2.new(4.5, 0, 6, 0)
               bGui.AlwaysOnTop = true 
               bGui.Adornee = char.HumanoidRootPart
               bGui.Parent = workspace.Terrain 
               
               local frame = Instance.new("Frame")
               frame.Size = UDim2.new(1, 0, 1, 0)
               frame.BackgroundTransparency = 1 
               frame.Parent = bGui
               
               local stroke = Instance.new("UIStroke")
               stroke.Color = Color3.fromRGB(255, 0, 0) 
               stroke.Thickness = 2
               stroke.Parent = frame
               
               HighlightsAtivos[player] = bGui
            end
         else
            if HighlightsAtivos[player] then
               HighlightsAtivos[player]:Destroy()
               HighlightsAtivos[player] = nil
            end
         end
      end
   end
end

----------------------------------------------------------------
-- 2. LÓGICA DAS LINHAS BRANCAS (SNAPLINES)
----------------------------------------------------------------
local function AtualizarLinhas()
   for _, player in ipairs(Players:GetPlayers()) do
      if player ~= LocalPlayer then
         local seuChar = LocalPlayer.Character
         local outroChar = player.Character
         
         if Linhas_Ativadas and seuChar and seuChar:FindFirstChild("HumanoidRootPart") and outroChar and outroChar:FindFirstChild("Head") and outroChar:FindFirstChildOfClass("Humanoid").Health > 0 then
            if not LinhasAtivas[player] then
               local line = Instance.new("LineHandleAdornment")
               line.Length = 0
               line.Thickness = 3
               line.Color3 = Color3.fromRGB(255, 255, 255)
               line.AlwaysOnTop = true
               line.Parent = workspace.Terrain
               LinhasAtivas[player] = line
            end
            
            local meuPe = seuChar.HumanoidRootPart.Position - Vector3.new(0, 3, 0)
            local cabecaAlvo = outroChar.Head.Position
            
            local adorn = LinhasAtivas[player]
            adorn.Adornee = seuChar.HumanoidRootPart
            adorn.CFrame = CFrame.new(meuPe, cabecaAlvo)
            adorn.Length = (meuPe - cabecaAlvo).Magnitude
         else
            if LinhasAtivas[player] then
               LinhasAtivas[player]:Destroy()
               LinhasAtivas[player] = nil
            end
         end
      end
   end
end

----------------------------------------------------------------
-- 3. LÓGICA DE ASSISTÊNCIA DE MIRA (SISTEMA DE LOCK-ON)
----------------------------------------------------------------
local function ObterJogadorMaisProximo()
   local melhorAlvo = nil
   local menorDistanciaCorpo = math.huge
   local mousePos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
   
   for _, player in ipairs(Players:GetPlayers()) do
      if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
         local char = player.Character
         local head = char.Head
         
         local telaPos, naTela = Camera:WorldToViewportPoint(head.Position)
         
         if naTela then
            local distanciaDoCentro = (Vector2.new(telaPos.X, telaPos.Y) - mousePos).Magnitude
            
            if distanciaDoCentro <= Tamanho_FOV then
               local parametrosRaycast = RaycastParams.new()
               parametrosRaycast.FilterDescendantsInstances = {LocalPlayer.Character, char}
               parametrosRaycast.FilterType = Enum.RaycastFilterType.Exclude
               
               local resultadoRay = workspace:Raycast(Camera.CFrame.Position, head.Position - Camera.CFrame.Position, parametrosRaycast)
               
               if not resultadoRay then
                  local distanciaMundo = (LocalPlayer.Character.HumanoidRootPart.Position - head.Position).Magnitude
                  if distanciaMundo < menorDistanciaCorpo then
                     menorDistanciaCorpo = distanciaMundo
                     melhorAlvo = head
                  end
               end
            end
         end
      end
   end
   return melhorAlvo
end

-- Loop principal executado a cada frame do jogo
RunService.RenderStepped:Connect(function()
   AtualizarESP()
   AtualizarLinhas()
   
   if Assistencia_Ativada and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
      local alvo = ObterJogadorMaisProximo()
      if alvo then
         Camera.CFrame = CFrame.new(Camera.CFrame.Position, alvo.Position)
      end
   end
end)

-- Limpeza ao desconectar jogadores
Players.PlayerRemoving:Connect(function(player)
   if HighlightsAtivos[player] then HighlightsAtivos[player]:Destroy() end
   if LinhasAtivas[player] then LinhasAtivas[player]:Destroy() end
end)

----------------------------------------------------------------
-- INTERFACE GRÁFICA DO MENU (RAYFIELD GUI)
----------------------------------------------------------------
local Window = Rayfield:CreateWindow({
   Name = "Elyx Hub X",
   LoadingTitle = "Painel de Desenvolvimento",
   LoadingSubtitle = "Modo Criador",
   ConfigurationSaving = { Enabled = false }
})

local BuffsTab = Window:CreateTab("Buffs", 4483362458)

BuffsTab:CreateToggle({
   Name = "Espectar Jogadores (ESP Caixas)",
   CurrentValue = false,
   Flag = "EspToggle",
   Callback = function(Value)
      ESP_Ativado = Value
   end,
})

BuffsTab:CreateToggle({
   Name = "Linhas para Cabeça (Brancas)",
   CurrentValue = false,
   Flag = "LinesToggle",
   Callback = function(Value)
      Linhas_Ativadas = Value
   end,
})

BuffsTab:CreateToggle({
   Name = "Assistência de Mira (Lock-on)",
   CurrentValue = false,
   Flag = "AimToggle",
   Callback = function(Value)
      Assistencia_Ativada = Value
      AtualizarCirculoVisual()
   end,
})

BuffsTab:CreateSlider({
   Name = "Raio de Detecção do FOV",
   Min = 30,
   Max = 400,
   CurrentValue = 100,
   Flag = "FovSlider",
   Callback = function(Value)
      Tamanho_FOV = Value
      AtualizarCirculoVisual()
   end,
})
