-- AVENTURA DO DAVI GAEL
-- Script de servidor: ServerScriptService/AventuraDavi.server.lua

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local previous = Workspace:FindFirstChild("AventuraDaviGael")
if previous then previous:Destroy() end

local world = Instance.new("Folder")
world.Name = "AventuraDaviGael"
world.Parent = Workspace

local function makePart(name, size, position, color, material)
    local item = Instance.new("Part")
    item.Name = name
    item.Size = size
    item.Position = position
    item.Anchored = true
    item.Color = color
    item.Material = material or Enum.Material.SmoothPlastic
    item.TopSurface = Enum.SurfaceType.Smooth
    item.BottomSurface = Enum.SurfaceType.Smooth
    item.Parent = world
    return item
end

local function addLabel(parent, message)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "Identificacao"
    billboard.Size = UDim2.fromOffset(250, 56)
    billboard.StudsOffset = Vector3.new(0, 3.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = parent

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = message
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextStrokeTransparency = 0.2
    text.Font = Enum.Font.GothamBold
    text.TextScaled = true
    text.Parent = billboard
end

-- Ilha de inicio
makePart("Ilha Inicial", Vector3.new(36, 2, 36), Vector3.new(0, 0, 0), Color3.fromRGB(64, 170, 93), Enum.Material.Grass)

local spawn = Instance.new("SpawnLocation")
spawn.Name = "InicioDavi"
spawn.Size = Vector3.new(9, 1, 9)
spawn.Position = Vector3.new(0, 2, 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Color = Color3.fromRGB(70, 190, 255)
spawn.Parent = world
addLabel(spawn, "AVENTURA DO DAVI GAEL")

local sign = makePart("Placa de Instrucoes", Vector3.new(15, 5, 1), Vector3.new(0, 4, -13), Color3.fromRGB(32, 45, 75), Enum.Material.Wood)
addLabel(sign, "Pule as plataformas e colete estrelas!")

local platformPositions = {
    Vector3.new(0, 2, 25),
    Vector3.new(9, 4, 39),
    Vector3.new(18, 5, 53),
    Vector3.new(8, 7, 67),
    Vector3.new(-4, 8, 81),
    Vector3.new(-16, 10, 95),
    Vector3.new(-5, 12, 109),
    Vector3.new(8, 13, 123),
    Vector3.new(20, 15, 137),
    Vector3.new(8, 16, 151),
    Vector3.new(-5, 18, 165)
}

for index, position in ipairs(platformPositions) do
    makePart(
        "Plataforma " .. index,
        Vector3.new(12, 2, 12),
        position,
        index % 2 == 0 and Color3.fromRGB(255, 190, 70) or Color3.fromRGB(80, 170, 255)
    )
end

-- Checkpoints colocados sobre as plataformas
local checkpointStages = {3, 6, 9}
for _, stage in ipairs(checkpointStages) do
    local checkpoint = makePart(
        "Checkpoint " .. stage,
        Vector3.new(8, 0.35, 8),
        platformPositions[stage] + Vector3.new(0, 1.18, 0),
        Color3.fromRGB(60, 255, 130),
        Enum.Material.Neon
    )
    checkpoint.CanCollide = false
    addLabel(checkpoint, "CHECKPOINT")

    local debounce = {}
    checkpoint.Touched:Connect(function(hit)
        local character = hit:FindFirstAncestorOfClass("Model")
        local player = character and Players:GetPlayerFromCharacter(character)
        if not player or debounce[player] then return end
        if stage <= (player:GetAttribute("CheckpointStage") or 0) then return end

        debounce[player] = true
        player:SetAttribute("CheckpointStage", stage)
        player:SetAttribute("RespawnPosition", platformPositions[stage])
        checkpoint.Color = Color3.fromRGB(40, 255, 120)
        task.delay(1, function() debounce[player] = nil end)
    end)
end

-- Piso de lava: retorna cada jogador ao seu ultimo checkpoint
local lava = makePart("Lava", Vector3.new(120, 1, 210), Vector3.new(0, -8, 88), Color3.fromRGB(255, 70, 25), Enum.Material.Neon)
local lavaDebounce = {}
lava.Touched:Connect(function(hit)
    local character = hit:FindFirstAncestorOfClass("Model")
    local player = character and Players:GetPlayerFromCharacter(character)
    if not player or lavaDebounce[player] then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then return end

    lavaDebounce[player] = true
    local saved = player:GetAttribute("RespawnPosition")
    local destination = saved or (spawn.Position + Vector3.new(0, 5, 0))
    character:PivotTo(CFrame.new(destination + Vector3.new(0, 5, 0)))
    task.delay(1.2, function() lavaDebounce[player] = nil end)
end)

-- Estrelas: cada jogador pode coletar cada estrela uma vez.
local starsFolder = Instance.new("Folder")
starsFolder.Name = "Estrelas"
starsFolder.Parent = world

local collectedByPlayer = {}
for index, position in ipairs(platformPositions) do
    local star = Instance.new("Part")
    star.Name = "Estrela " .. index
    star.Shape = Enum.PartType.Ball
    star.Size = Vector3.new(2.4, 2.4, 2.4)
    star.Position = position + Vector3.new(0, 4, 0)
    star.Anchored = true
    star.CanCollide = false
    star.Material = Enum.Material.Neon
    star.Color = Color3.fromRGB(255, 235, 65)
    star.Parent = starsFolder

    local light = Instance.new("PointLight")
    light.Color = star.Color
    light.Brightness = 1.5
    light.Range = 9
    light.Parent = star

    local touched = {}
    star.Touched:Connect(function(hit)
        local character = hit:FindFirstAncestorOfClass("Model")
        local player = character and Players:GetPlayerFromCharacter(character)
        if not player or touched[player] then return end
        touched[player] = true

        local stats = player:FindFirstChild("leaderstats")
        local score = stats and stats:FindFirstChild("Estrelas")
        if score then score.Value += 1 end
    end)
end

-- Chegada e premio
local finishPosition = platformPositions[#platformPositions] + Vector3.new(0, 0, 21)
local finish = makePart("CHEGADA", Vector3.new(18, 2, 15), finishPosition, Color3.fromRGB(255, 215, 55), Enum.Material.Neon)
addLabel(finish, "VOCE CONSEGUIU, DAVI!")
finish.Touched:Connect(function(hit)
    local character = hit:FindFirstAncestorOfClass("Model")
    local player = character and Players:GetPlayerFromCharacter(character)
    if not player or player:GetAttribute("Won") then return end

    player:SetAttribute("Won", true)
    local stats = player:FindFirstChild("leaderstats")
    local score = stats and stats:FindFirstChild("Estrelas")
    local wins = stats and stats:FindFirstChild("Vitorias")
    if score then score.Value += 10 end
    if wins then wins.Value += 1 end
end)

-- Pontuacao e respawn
local initialized = {}
local function setupPlayer(player)
    if initialized[player] then return end
    initialized[player] = true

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

    local function placeCharacter(character)
        local root = character:WaitForChild("HumanoidRootPart", 10)
        if not root then return end
        local saved = player:GetAttribute("RespawnPosition")
        if saved then
            character:PivotTo(CFrame.new(saved + Vector3.new(0, 5, 0)))
        end
    end

    player.CharacterAdded:Connect(placeCharacter)
    if player.Character then
        task.spawn(placeCharacter, player.Character)
    end
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
    initialized[player] = nil
    lavaDebounce[player] = nil
    collectedByPlayer[player] = nil
end)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end
