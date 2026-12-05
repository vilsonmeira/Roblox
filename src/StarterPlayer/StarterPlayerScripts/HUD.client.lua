-- HUD da Aventura do Davi Gael
-- LocalScript: StarterPlayer/StarterPlayerScripts/HUD.client.lua

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("DaviGaelHUD")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "DaviGaelHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Painel"
panel.Size = UDim2.new(0, 280, 0, 104)
panel.Position = UDim2.new(0, 14, 0, 14)
panel.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
panel.BackgroundTransparency = 0.1
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.fromOffset(8, 5)
title.BackgroundTransparency = 1
title.Text = "⭐ AVENTURA DO DAVI GAEL"
title.TextColor3 = Color3.fromRGB(255, 230, 90)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = panel

local score = Instance.new("TextLabel")
score.Size = UDim2.new(1, -16, 0, 27)
score.Position = UDim2.fromOffset(8, 38)
score.BackgroundTransparency = 1
score.TextColor3 = Color3.new(1, 1, 1)
score.Font = Enum.Font.GothamSemibold
score.TextScaled = true
score.Parent = panel

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -16, 0, 25)
hint.Position = UDim2.fromOffset(8, 72)
hint.BackgroundTransparency = 1
hint.Text = "Pule, explore e pegue as estrelas!"
hint.TextColor3 = Color3.fromRGB(180, 220, 255)
hint.Font = Enum.Font.Gotham
hint.TextScaled = true
hint.Parent = panel

local function refresh()
    local stats = player:FindFirstChild("leaderstats")
    local stars = stats and stats:FindFirstChild("Estrelas")
    local wins = stats and stats:FindFirstChild("Vitorias")
    score.Text = string.format("⭐ Estrelas: %d     🏆 Vitorias: %d", stars and stars.Value or 0, wins and wins.Value or 0)
end

task.spawn(function()
    local stats = player:WaitForChild("leaderstats")
    local stars = stats:WaitForChild("Estrelas")
    local wins = stats:WaitForChild("Vitorias")
    stars:GetPropertyChangedSignal("Value"):Connect(refresh)
    wins:GetPropertyChangedSignal("Value"):Connect(refresh)
    refresh()
end)

local victory = Instance.new("TextLabel")
victory.Name = "MensagemVitoria"
victory.Size = UDim2.new(0.72, 0, 0, 64)
victory.Position = UDim2.new(0.14, 0, 0.18, 0)
victory.BackgroundColor3 = Color3.fromRGB(25, 110, 65)
victory.BackgroundTransparency = 0.1
victory.TextColor3 = Color3.new(1, 1, 1)
victory.Font = Enum.Font.GothamBlack
victory.TextScaled = true
victory.TextWrapped = true
victory.Visible = false
victory.Text = "PARABENS, DAVI! VOCE VENCEU! +10 ESTRELAS"
victory.Parent = gui

local victoryCorner = Instance.new("UICorner")
victoryCorner.CornerRadius = UDim.new(0, 14)
victoryCorner.Parent = victory

local function updateVictory()
    victory.Visible = player:GetAttribute("Won") == true
end

player:GetAttributeChangedSignal("Won"):Connect(updateVictory)
updateVictory()
