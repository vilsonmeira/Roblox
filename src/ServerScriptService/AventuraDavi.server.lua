-- AVENTURA DO DAVI GAEL
-- Coloque este Script em ServerScriptService.
-- O mapa e toda a lógica principal são criados automaticamente.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local old = Workspace:FindFirstChild("AventuraDaviGael")
if old then old:Destroy() end

local world = Instance.new("Folder")
world.Name = "AventuraDaviGael"
world.Parent = Workspace

local checkpoints = {}
local function part(name, size, position, color, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = world
    return p
end

local function label(parent, text)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(220, 54)
    gui.StudsOffset = Vector3.new(0, 3, 0)
    gui.AlwaysOnTop = true
    gui.Parent = parent
    local t = Instance.new("TextLabel")
    t.Size = UDim2.fromScale(1, 1)
    t.BackgroundTransparency = 1
    t.Text = text
    t.TextColor3 = Color3.new(1, 1, 1)
    t.TextStrokeTransparency = 0.25
    t.Font = Enum.Font.GothamBold
    t.TextScaled = true
    t.Parent = gui
end

-- Ilha inicial e instruções
part("Ilha Inicial", Vector3.new(34, 2, 34), Vector3.new(0, 0, 0), Color3.fromRGB(64, 170, 93), Enum.Material.Grass)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "InicioDavi"
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(0, 2, 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Color = Color3.fromRGB(70, 190, 255)
spawn.Parent = world
label(spawn, "AVENTURA DO DAVI GAEL")

local info = part("Placa de Instrucoes", Vector3.new(12, 5, 1), Vector3.new(0, 4, -12), Color3.fromRGB(32, 45, 75), Enum.Material.Wood)
label(info, "Pule as plataformas! Colete estrelas!")

-- Caminho de plataformas
local platformPositions = {
    Vector3.new(0, 2, 25), Vector3.new(9, 4, 39), Vector3.new(18, 5, 53),
    Vector3.new(8, 7, 67), Vector3.new(-4, 8, 81), Vector3.new(-16, 10, 95),
    Vector3.new(-5, 12, 109), Vector3.new(8, 13, 123), Vector3.new(20, 15, 137),
    Vector3.new(8, 16, 151), Vector3.new(-5, 18, 165)
}
for i, pos in ipairs(platformPositions) do
    local p = part("Plataforma " .. i, Vector3.new(11, 2, 11), pos, i % 2 == 0 and Color3.fromRGB(255, 190, 70) or Color3.fromRGB(80, 170, 255))
    if i == 3 or i == 6 or i == 9 then
        local cp = part("Checkpoint " .. i, Vector3.new(8, 0.5, 8), pos + Vector3.new(0, 1.3, 0), Color3.fromRGB(80, 255, 130), Enum.Material.Neon)
        cp.CanCollide = false
        label(cp, "CHECKPOINT")
        checkpoints[#checkpoints + 1] = {part = cp, index = i}
    end
end

-- Pontes estreitas e obstáculos decorativos
for i = 1, 4 do
    local z = 48 + i * 24
    local beam = part("Ponte", Vector3.new(4, 1, 13), Vector3.new(3, 5 + i * 2, z), Color3.fromRGB(145, 105, 70), Enum.Material.WoodPlanks)
end

-- Lava abaixo do percurso: tocar nela reinicia no checkpoint
local lava = part("Lava", Vector3.new(100, 1, 190), Vector3.new(0, -8, 88), Color3.fromRGB(255, 70, 25), Enum.Material.Neon)
lava.Touched:Connect(function(hit)
    local character = hit:FindFirstAncestorOfClass("Model")
    local player = character and Players:GetPlayerFromCharacter(character)
    if player and character:FindFirstChild("HumanoidRootPart") then
        local stage = player:GetAttribute("CheckpointStage") or 0
        local target = stage == 0 and spawn.Position + Vector3.new(0, 5, 0) or platformPositions[stage] + Vector3.new(0, 6, 0)
        character:PivotTo(CFrame.new(target))
    end
end)

-- Estrelas colecionáveis
local starFolder = Instance.new("Folder")
starFolder.Name = "Estrelas"
starFolder.Parent = world
for i, pos in ipairs(platformPositions) do
    local star = Instance.new("Part")
    star.Name = "Estrela"
    star.Shape = Enum.PartType.Ball
    star.Size = Vector3.new(2.4, 2.4, 2.4)
    star.Position = pos + Vector3.new(0, 4, 0)
    star.Anchored = true
    star.CanCollide = false
    star.Material = Enum.Material.Neon
    star.Color = Color3.fromRGB(255, 235, 65)
    star.Parent = starFolder
    local light = Instance.new("PointLight")
    light.Color = star.Color
    light.Brightness = 1.5
    light.Range = 9
    light.Parent = star
    local taken = false
    star.Touched:Connect(function(hit)
        if taken then return end
        local character = hit:FindFirstAncestorOfClass("Model")
        local player = character and Players:GetPlayerFromCharacter(character)
        if not player then return end
        taken = true
        local stats = player:FindFirstChild("leaderstats")
        local stars = stats and stats:FindFirstChild("Estrelas")
        if stars then stars.Value += 1 end
        star.Transparency = 1
        light.Enabled = false
        star.CanTouch = false
    end)
end

-- Checkpoints salvam o progresso do jogador
for _, data in ipairs(checkpoints) do
    data.part.Touched:Connect(function(hit)
        local character = hit:FindFirstAncestorOfClass("Model")
        local player = character and Players:GetPlayerFromCharacter(character)
        if player and data.index > (player:GetAttribute("CheckpointStage") or 0) then
            player:SetAttribute("CheckpointStage", data.index)
            player:SetAttribute("RespawnPosition", platformPositions[data.index])
            data.part.Color = Color3.fromRGB(40, 255, 120)
        end
    end)
end

-- Chegada
local finish = part("CHEGADA", Vector3.new(18, 2, 14), platformPositions[#platformPositions] + Vector3.new(0, 0, 20), Color3.fromRGB(255, 215, 55), Enum.Material.Neon)
label(finish, "VOCÊ CONSEGUIU, DAVI!")
finish.Touched:Connect(function(hit)
    local character = hit:FindFirstAncestorOfClass("Model")
    local player = character and Players:GetPlayerFromCharacter(character)
    if not player or player:GetAttribute("Won") then return end
    player:SetAttribute("Won", true)
    local stats = player:FindFirstChild("leaderstats")
    local stars = stats and stats:FindFirstChild("Estrelas")
    if stars then stars.Value += 10 end
    local wins = stats and stats:FindFirstChild("Vitorias")
    if wins then wins.Value += 1 end
end)

local function setupPlayer(player)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player
    local stars = Instance.new("IntValue")
    stars.Name = "Estrelas"
    stars.Value = 0
    stars.Parent = stats
    local wins = Instance.new("IntValue")
    wins.Name = "Vitorias"
    wins.Value = 0
    wins.Parent = stats
    player:SetAttribute("CheckpointStage", 0)
    player:SetAttribute("Won", false)

    player.CharacterAdded:Connect(function(character)
        task.wait(0.25)
        local saved = player:GetAttribute("RespawnPosition")
        if saved and character:FindFirstChild("HumanoidRootPart") then
            character:PivotTo(CFrame.new(saved + Vector3.new(0, 6, 0)))
        end
    end)
end
Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end
