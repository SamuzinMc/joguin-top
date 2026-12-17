local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local WorldService = {}
local worldFolder
local enemySpawnCFrame = CFrame.new(0, 4, -42)
local progressionService
local economyService

local function makePart(parent, name, size, cframe, color, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = material or Enum.Material.Slate
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function makeLamp(parent, position)
    local post = makePart(parent, "LanternPost", Vector3.new(1, 8, 1), CFrame.new(position + Vector3.new(0, 4, 0)), Color3.fromRGB(48, 43, 55), Enum.Material.Wood)
    local lightBox = makePart(parent, "Lantern", Vector3.new(2.2, 2.2, 2.2), CFrame.new(position + Vector3.new(0, 8.5, 0)), Color3.fromRGB(255, 190, 105), Enum.Material.Neon)
    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(255, 174, 90)
    light.Brightness = 1.4
    light.Range = 18
    light.Parent = lightBox
    return post
end

local function createTrainingEnemy()
    local model = Instance.new("Model")
    model.Name = GameConfig.TrainingEnemy.Name

    local root = makePart(model, "HumanoidRootPart", Vector3.new(2.5, 4, 2), enemySpawnCFrame, Color3.fromRGB(35, 30, 45), Enum.Material.Slate)
    root.Transparency = 1
    root.CanCollide = false

    local torso = makePart(model, "Torso", Vector3.new(3, 3.5, 2), enemySpawnCFrame, Color3.fromRGB(72, 48, 93), Enum.Material.Slate)
    torso.CanCollide = true

    local head = makePart(model, "Head", Vector3.new(2.2, 2.2, 2.2), enemySpawnCFrame * CFrame.new(0, 2.8, 0), Color3.fromRGB(120, 91, 139), Enum.Material.Slate)
    head.Shape = Enum.PartType.Ball
    head.CanCollide = false

    local rootWeld = Instance.new("WeldConstraint")
    rootWeld.Part0 = root
    rootWeld.Part1 = torso
    rootWeld.Parent = root

    local headWeld = Instance.new("WeldConstraint")
    headWeld.Part0 = torso
    headWeld.Part1 = head
    headWeld.Parent = torso

    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = GameConfig.TrainingEnemy.MaximumHealth
    humanoid.Health = humanoid.MaxHealth
    humanoid.DisplayName = GameConfig.TrainingEnemy.Name
    humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
    humanoid.Parent = model

    model.PrimaryPart = root
    model.Parent = worldFolder
    CollectionService:AddTag(model, "JujutsuTrainingEnemy")

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "EnemyNameplate"
    billboard.Size = UDim2.fromOffset(190, 42)
    billboard.StudsOffset = Vector3.new(0, 4.4, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = GameConfig.TrainingEnemy.Name
    label.TextColor3 = Color3.fromRGB(231, 207, 255)
    label.TextStrokeTransparency = 0.35
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = billboard

    humanoid.Died:Connect(function()
        CollectionService:RemoveTag(model, "JujutsuTrainingEnemy")

        for _, player in Players:GetPlayers() do
            local character = player.Character
            local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
            if playerRoot and (playerRoot.Position - root.Position).Magnitude <= GameConfig.Combat.BasicAttackRange + 3 then
                progressionService:AwardExperience(player, GameConfig.TrainingEnemy.ExperienceReward)
                economyService:Award(player, GameConfig.TrainingEnemy.YenReward)
            end
        end

        task.delay(GameConfig.TrainingEnemy.RespawnTime, function()
            if model.Parent then
                model:Destroy()
            end
            createTrainingEnemy()
        end)
    end)

    return model
end

local function buildTrainingGround()
    local existing = Workspace:FindFirstChild("JujutsuRPG_World")
    if existing then
        existing:Destroy()
    end

    worldFolder = Instance.new("Folder")
    worldFolder.Name = "JujutsuRPG_World"
    worldFolder.Parent = Workspace

    makePart(worldFolder, "TrainingCourtyard", Vector3.new(180, 2, 180), CFrame.new(0, -1, 0), Color3.fromRGB(83, 87, 101), Enum.Material.Cobblestone)
    makePart(worldFolder, "CentralTrainingPlatform", Vector3.new(42, 1, 42), CFrame.new(0, 0.2, -42), Color3.fromRGB(58, 52, 72), Enum.Material.Slate)

    local spawn = makePart(worldFolder, "PlayerSpawn", Vector3.new(14, 1, 14), CFrame.new(0, 0.4, 25), Color3.fromRGB(55, 119, 120), Enum.Material.Neon)
    spawn.Transparency = 0.45
    spawn.CanCollide = true

    makePart(worldFolder, "BackWall", Vector3.new(180, 18, 3), CFrame.new(0, 8, -91), Color3.fromRGB(43, 40, 53), Enum.Material.Basalt)
    makePart(worldFolder, "LeftWall", Vector3.new(3, 18, 180), CFrame.new(-91, 8, 0), Color3.fromRGB(43, 40, 53), Enum.Material.Basalt)
    makePart(worldFolder, "RightWall", Vector3.new(3, 18, 180), CFrame.new(91, 8, 0), Color3.fromRGB(43, 40, 53), Enum.Material.Basalt)
    makePart(worldFolder, "FrontWall", Vector3.new(180, 18, 3), CFrame.new(0, 8, 91), Color3.fromRGB(43, 40, 53), Enum.Material.Basalt)

    makePart(worldFolder, "ToriiLeft", Vector3.new(3, 18, 3), CFrame.new(-12, 9, 2), Color3.fromRGB(130, 48, 57), Enum.Material.Wood)
    makePart(worldFolder, "ToriiRight", Vector3.new(3, 18, 3), CFrame.new(12, 9, 2), Color3.fromRGB(130, 48, 57), Enum.Material.Wood)
    makePart(worldFolder, "ToriiTop", Vector3.new(32, 3, 5), CFrame.new(0, 18, 2), Color3.fromRGB(150, 54, 62), Enum.Material.Wood)
    makePart(worldFolder, "ToriiLowerBeam", Vector3.new(25, 1.5, 4), CFrame.new(0, 14, 2), Color3.fromRGB(110, 42, 52), Enum.Material.Wood)

    makeLamp(worldFolder, Vector3.new(-22, 0, -42))
    makeLamp(worldFolder, Vector3.new(22, 0, -42))
    makeLamp(worldFolder, Vector3.new(-22, 0, 22))
    makeLamp(worldFolder, Vector3.new(22, 0, 22))

    local sign = makePart(worldFolder, "TrainingSign", Vector3.new(12, 7, 1), CFrame.new(0, 5, 12), Color3.fromRGB(39, 33, 50), Enum.Material.Wood)
    local surface = Instance.new("SurfaceGui")
    surface.Face = Enum.NormalId.Front
    surface.Parent = sign

    local signText = Instance.new("TextLabel")
    signText.Size = UDim2.fromScale(1, 1)
    signText.BackgroundTransparency = 1
    signText.Text = "AREA DE TREINAMENTO\nAproxime-se da maldição e pressione F ou clique para atacar."
    signText.TextColor3 = Color3.fromRGB(245, 231, 255)
    signText.TextScaled = true
    signText.Font = Enum.Font.GothamBold
    signText.Parent = surface
end

function WorldService:Start(progression, economy)
    progressionService = progression
    economyService = economy

    buildTrainingGround()

    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function(character)
            local root = character:WaitForChild("HumanoidRootPart", 10)
            local spawn = worldFolder and worldFolder:FindFirstChild("PlayerSpawn")
            if root and spawn then
                character:PivotTo(spawn.CFrame * CFrame.new(0, 4, 0))
            end
        end)
    end)

    for _, player in Players:GetPlayers() do
        if player.Character then
            local spawn = worldFolder:FindFirstChild("PlayerSpawn")
            if spawn then
                player.Character:PivotTo(spawn.CFrame * CFrame.new(0, 4, 0))
            end
        end
    end

    createTrainingEnemy()
    print("[JujutsuRPG] Training courtyard and enemy created.")
end

return WorldService
