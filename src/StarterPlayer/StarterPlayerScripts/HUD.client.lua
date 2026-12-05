-- HUD da Aventura do Davi Gael
-- Coloque este LocalScript em StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "DaviGaelHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(250, 92)
panel.Position = UDim2.new(0, 16, 0, 16)
panel.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
panel.BackgroundTransparency = 0.12
panel.BorderSizePixel = 0
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -18, 0, 30)
title.Position = UDim2.fromOffset(9, 5)
title.BackgroundTransparency = 1
title.Text = "⭐ AVENTURA DO DAVI GAEL"
title.TextColor3 = Color3.fromRGB(255, 230, 90)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = panel

local score = Instance.new("TextLabel")
score.Size = UDim2.new(1, -18, 0, 24)
score.Position = UDim2.fromOffset(9, 38)
score.BackgroundTransparency = 1
score.TextColor3 = Color3.new(1, 1, 1)
score.Font = Enum.Font.GothamSemibold
score.TextScaled = true
score.Parent = panel

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -18, 0, 20)
hint.Position = UDim2.fromOffset(9, 65)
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
    score.Text = "Estrelas: " .. (stars and stars.Value or 0) .. "   🏆 Vitórias: " .. (wins and wins.Value or 0)
end

task.spawn(function()
    local stats = player:WaitForChild("leaderstats")
    local stars = stats:WaitForChild("Estrelas")
    local wins = stats:WaitForChild("Vitorias")
    stars.Changed:Connect(refresh)
    wins.Changed:Connect(refresh)
    refresh()
end)

local message = Instance.new("TextLabel")
message.Size = UDim2.new(0.7, 0, 0, 58)
message.Position = UDim2.new(0.15, 0, 0.18, 0)
message.BackgroundColor3 = Color3.fromRGB(25, 110, 65)
message.BackgroundTransparency = 0.15
message.TextColor3 = Color3.new(1, 1, 1)
message.Font = Enum.Font.GothamBlack
message.TextScaled = true
message.Visible = false
message.Text = "PARABÉNS! VOCÊ VENCEU! +10 ESTRELAS"
message.Parent = gui
local msgCorner = Instance.new("UICorner")
msgCorner.CornerRadius = UDim.new(0, 14)
msgCorner.Parent = message

player:GetAttributeChangedSignal("Won"):Connect(function()
    if player:GetAttribute("Won") then
        message.Visible = true
    end
end)
