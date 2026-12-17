local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local WorldService = {}

local MAP_FOLDER_NAME = "EclipseRPG_World"
local LOBBY_SPAWN = CFrame.new(0, 5, 18)
local DUNGEON_PORTAL_POSITION = Vector3.new(155, 3, 105)
local PVP_QUEUE_POSITION = Vector3.new(-155, 3, 105)
local PVP_SPAWNS = {
    CFrame.new(-165, 5, 145) * CFrame.Angles(0, math.rad(90), 0),
    CFrame.new(-145, 5, 145) * CFrame.Angles(0, math.rad(-90), 0),
}

local function makePart(parent, name, size, cframe, color, material, options)
    options = options or {}
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = material or Enum.Material.Slate
    part.Anchored = true
    part.CanCollide = options.CanCollide ~= false
    part.CanQuery = options.CanQuery ~= false
    part.CanTouch = options.CanTouch == true
    part.Transparency = options.Transparency or 0
    part.CastShadow = options.CastShadow ~= false
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function addTextSign(parent, name, position, text, width, height, color)
    local board = makePart(
        parent,
        name,
        Vector3.new(width or 12, height or 5, 0.8),
        CFrame.new(position),
        Color3.fromRGB(35, 29, 43),
        Enum.Material.Wood
    )

    local gui = Instance.new("SurfaceGui")
    gui.Name = "SignSurface"
    gui.Face = Enum.NormalId.Front
    gui.LightInfluence = 0
    gui.PixelsPerStud = 40
    gui.Parent = board

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextWrapped = true
    label.TextColor3 = color or Color3.fromRGB(245, 231, 255)
    label.TextStrokeTransparency = 0.65
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = gui

    return board
end

local function addLamp(parent, position)
    makePart(
        parent,
        "LanternPost",
        Vector3.new(0.8, 8, 0.8),
        CFrame.new(position + Vector3.new(0, 4, 0)),
        Color3.fromRGB(52, 43, 55),
        Enum.Material.Wood
    )

    local lamp = makePart(
        parent,
        "WarmLantern",
        Vector3.new(2.2, 2.2, 2.2),
        CFrame.new(position + Vector3.new(0, 8.5, 0)),
        Color3.fromRGB(255, 187, 105),
        Enum.Material.Neon
    )
    lamp.Shape = Enum.PartType.Ball

    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(255, 171, 93)
    light.Brightness = 1.25
    light.Range = 22
    light.Shadows = true
    light.Parent = lamp
end

local function addTree(parent, position, scale)
    scale = scale or 1
    makePart(
        parent,
        "TreeTrunk",
        Vector3.new(2.1, 9 * scale, 2.1),
        CFrame.new(position + Vector3.new(0, 4.5 * scale, 0)),
        Color3.fromRGB(82, 57, 47),
        Enum.Material.Wood
    )

    for index = 1, 3 do
        local y = (7 + index * 2.1) * scale
        local size = (7.5 - index * 0.7) * scale
        local leaves = makePart(
            parent,
            "SakuraCanopy",
            Vector3.new(size, size, size),
            CFrame.new(position + Vector3.new(0, y, 0)),
            index == 2 and Color3.fromRGB(201, 113, 151) or Color3.fromRGB(163, 91, 139),
            Enum.Material.Grass,
            { CanCollide = false }
        )
        leaves.Shape = Enum.PartType.Ball
    end
end

local function makeBuilding(parent, name, position, width, depth, height, wallColor, roofColor)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = parent

    makePart(
        model,
        "Foundation",
        Vector3.new(width + 3, 1.5, depth + 3),
        CFrame.new(position + Vector3.new(0, 0.75, 0)),
        Color3.fromRGB(68, 64, 76),
        Enum.Material.Slate
    )

    makePart(
        model,
        "MainStructure",
        Vector3.new(width, height, depth),
        CFrame.new(position + Vector3.new(0, height / 2 + 1.5, 0)),
        wallColor,
        Enum.Material.WoodPlanks
    )

    makePart(
        model,
        "RoofBase",
        Vector3.new(width + 8, 1.8, depth + 8),
        CFrame.new(position + Vector3.new(0, height + 2.2, 0)),
        roofColor,
        Enum.Material.Slate
    )

    makePart(
        model,
        "RoofRidge",
        Vector3.new(width * 0.7, 1.2, 2),
        CFrame.new(position + Vector3.new(0, height + 3.7, 0)),
        Color3.fromRGB(45, 43, 57),
        Enum.Material.Metal
    )

    local frontZ = position.Z - depth / 2 - 0.08
    for _, xOffset in ipairs({ -width * 0.28, width * 0.28 }) do
        makePart(
            model,
            "WindowGlow",
            Vector3.new(width * 0.18, height * 0.32, 0.22),
            CFrame.new(position.X + xOffset, position.Y + height * 0.58 + 1.5, frontZ),
            Color3.fromRGB(255, 195, 122),
            Enum.Material.Neon,
            { CanCollide = false }
        )
    end

    makePart(
        model,
        "EntranceDoor",
        Vector3.new(width * 0.17, height * 0.58, 0.25),
        CFrame.new(position.X, position.Y + (height * 0.29) + 1.5, frontZ - 0.1),
        Color3.fromRGB(76, 43, 48),
        Enum.Material.Wood
    )

    return model
end

local function makePortal(parent, name, position, accentColor, actionText, objectText)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = parent

    makePart(
        model,
        "PortalBase",
        Vector3.new(20, 1.5, 15),
        CFrame.new(position + Vector3.new(0, -1.1, 0)),
        Color3.fromRGB(45, 39, 57),
        Enum.Material.Slate
    )

    for index = 1, 16 do
        local angle = (math.pi * 2 / 16) * index
        local radius = 8
        local point = position + Vector3.new(math.cos(angle) * radius, 7 + math.sin(angle) * radius, 0)
        local segment = makePart(
            model,
            "PortalSegment",
            Vector3.new(1.25, 1.25, 2),
            CFrame.lookAt(point, position + Vector3.new(0, 7, 0)),
            accentColor,
            Enum.Material.Neon,
            { CanCollide = false }
        )
        segment.Shape = Enum.PartType.Ball
    end

    local core = makePart(
        model,
        "PortalCore",
        Vector3.new(10, 10, 0.8),
        CFrame.new(position + Vector3.new(0, 7, 0)),
        accentColor,
        Enum.Material.ForceField,
        { Transparency = 0.38, CanCollide = false }
    )

    local light = Instance.new("PointLight")
    light.Color = accentColor
    light.Brightness = 2
    light.Range = 28
    light.Parent = core

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "InteractPrompt"
    prompt.ActionText = actionText
    prompt.ObjectText = objectText
    prompt.HoldDuration = 0.3
    prompt.MaxActivationDistance = 14
    prompt.RequiresLineOfSight = false
    prompt.Parent = core

    return model, prompt
end

local function buildLighting()
    Lighting.ClockTime = 18.2
    Lighting.Brightness = 2.1
    Lighting.Ambient = Color3.fromRGB(89, 82, 111)
    Lighting.OutdoorAmbient = Color3.fromRGB(117, 104, 140)
    Lighting.FogColor = Color3.fromRGB(71, 63, 90)
    Lighting.FogStart = 240
    Lighting.FogEnd = 650
    Lighting.EnvironmentDiffuseScale = 0.35
    Lighting.EnvironmentSpecularScale = 0.55

    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    if not atmosphere then
        atmosphere = Instance.new("Atmosphere")
        atmosphere.Parent = Lighting
    end
    atmosphere.Density = 0.22
    atmosphere.Offset = 0.15
    atmosphere.Color = Color3.fromRGB(179, 156, 205)
    atmosphere.Decay = Color3.fromRGB(83, 72, 112)
    atmosphere.Glare = 0.15
    atmosphere.Haze = 1.2

    local bloom = Lighting:FindFirstChild("JujutsuBloom")
    if not bloom then
        bloom = Instance.new("BloomEffect")
        bloom.Name = "JujutsuBloom"
        bloom.Parent = Lighting
    end
    bloom.Intensity = 0.25
    bloom.Size = 28
    bloom.Threshold = 1.2
end

local function buildMap()
    local existing = Workspace:FindFirstChild(MAP_FOLDER_NAME)
    if existing then
        existing:Destroy()
    end

    -- The default Baseplate template overlaps the generated map, so remove only these template parts.
    for _, child in ipairs(Workspace:GetChildren()) do
        local isTemplateBaseplate = child.Name == "Baseplate" and child:IsA("BasePart")
        local isTemplateSpawn = child.Name == "SpawnLocation" and child:IsA("SpawnLocation")
        if isTemplateBaseplate or isTemplateSpawn then
            child:Destroy()
        end
    end

    local folder = Instance.new("Folder")
    folder.Name = MAP_FOLDER_NAME
    folder:SetAttribute("MinimapMinX", -250)
    folder:SetAttribute("MinimapMaxX", 250)
    folder:SetAttribute("MinimapMinZ", -190)
    folder:SetAttribute("MinimapMaxZ", 190)
    folder.Parent = Workspace

    local ground = makePart(
        folder,
        "IslandGround",
        Vector3.new(520, 4, 400),
        CFrame.new(0, -2, 0),
        Color3.fromRGB(62, 75, 72),
        Enum.Material.Grass
    )
    ground.Locked = true

    makePart(
        folder,
        "CentralStoneRoad",
        Vector3.new(30, 0.35, 340),
        CFrame.new(0, 0.18, 0),
        Color3.fromRGB(89, 86, 98),
        Enum.Material.Cobblestone
    )

    makePart(
        folder,
        "CrossRoad",
        Vector3.new(450, 0.38, 22),
        CFrame.new(0, 0.2, 10),
        Color3.fromRGB(90, 86, 97),
        Enum.Material.Cobblestone
    )

    makePart(
        folder,
        "AcademyCourtyard",
        Vector3.new(150, 0.45, 116),
        CFrame.new(-105, 0.25, -65),
        Color3.fromRGB(111, 105, 116),
        Enum.Material.Slate
    )

    makePart(
        folder,
        "TrainingCourtyard",
        Vector3.new(116, 0.45, 100),
        CFrame.new(10, 0.3, -72),
        Color3.fromRGB(97, 91, 106),
        Enum.Material.Cobblestone
    )

    makePart(
        folder,
        "TownSquare",
        Vector3.new(130, 0.45, 110),
        CFrame.new(118, 0.3, -62),
        Color3.fromRGB(111, 102, 104),
        Enum.Material.Cobblestone
    )

    local academy = makeBuilding(
        folder,
        "EclipseAcademy",
        Vector3.new(-112, 0, -103),
        62,
        32,
        18,
        Color3.fromRGB(113, 86, 77),
        Color3.fromRGB(48, 48, 62)
    )

    makeBuilding(
        folder,
        "TrainingDojo",
        Vector3.new(-112, 0, -37),
        42,
        24,
        12,
        Color3.fromRGB(125, 93, 76),
        Color3.fromRGB(55, 48, 59)
    )

    local market = makeBuilding(
        folder,
        "YenMarket",
        Vector3.new(112, 0, -95),
        42,
        30,
        13,
        Color3.fromRGB(112, 67, 76),
        Color3.fromRGB(55, 39, 56)
    )

    local archive = makeBuilding(
        folder,
        "TechniqueArchive",
        Vector3.new(177, 0, -48),
        30,
        25,
        11,
        Color3.fromRGB(75, 81, 105),
        Color3.fromRGB(43, 48, 70)
    )

    local function addMenuPrompt(building, promptName, actionText, objectText)
        local door = building:FindFirstChild("EntranceDoor")
        if not door then
            return nil
        end
        local prompt = Instance.new("ProximityPrompt")
        prompt.Name = promptName
        prompt.ActionText = actionText
        prompt.ObjectText = objectText
        prompt.HoldDuration = 0.15
        prompt.MaxActivationDistance = 12
        prompt.RequiresLineOfSight = false
        prompt.Parent = door
        return prompt
    end

    local academyPrompt = addMenuPrompt(academy, "AcademyMenuPrompt", "Abrir", "Missões da Academia")
    local shopPrompt = addMenuPrompt(market, "ShopMenuPrompt", "Abrir", "Mercado de Yens")
    local archivePrompt = addMenuPrompt(archive, "ArchiveMenuPrompt", "Abrir", "Arquivo de Personagens")

    addTextSign(folder, "AcademySign", Vector3.new(-112, 13, -119), "ACADEMIA ECLIPSE\nÁREA DE TREINAMENTO", 28, 8)
    addTextSign(folder, "MarketSign", Vector3.new(112, 11, -111), "MERCADO\nYENS E PERSONAGENS", 20, 6, Color3.fromRGB(255, 215, 150))
    addTextSign(folder, "ArchiveSign", Vector3.new(177, 10, -61), "ARQUIVO\nDE TÉCNICAS", 18, 6, Color3.fromRGB(180, 205, 255))

    -- Main gate and torii landmark.
    makePart(folder, "ToriiLeftPillar", Vector3.new(4, 19, 4), CFrame.new(0, 9.5, 54), Color3.fromRGB(146, 53, 65), Enum.Material.Wood)
    makePart(folder, "ToriiRightPillar", Vector3.new(4, 19, 4), CFrame.new(24, 9.5, 54), Color3.fromRGB(146, 53, 65), Enum.Material.Wood)
    makePart(folder, "ToriiTopBeam", Vector3.new(38, 3.5, 6), CFrame.new(12, 20, 54), Color3.fromRGB(163, 59, 68), Enum.Material.Wood)
    makePart(folder, "ToriiLowerBeam", Vector3.new(29, 1.8, 4.5), CFrame.new(12, 15.5, 54), Color3.fromRGB(120, 43, 56), Enum.Material.Wood)

    -- A shallow pond and stepping stones make the hub visually distinct.
    local pond = makePart(
        folder,
        "QuietPond",
        Vector3.new(54, 1.2, 32),
        CFrame.new(-190, -0.1, -35),
        Color3.fromRGB(43, 101, 125),
        Enum.Material.Glass,
        { Transparency = 0.25 }
    )
    pond.Reflectance = 0.18

    for index = 1, 5 do
        makePart(
            folder,
            "PondSteppingStone",
            Vector3.new(7, 1, 5),
            CFrame.new(-212 + index * 10, 0.7, -35 + (index % 2) * 5),
            Color3.fromRGB(126, 126, 139),
            Enum.Material.Slate
        )
    end

    for index = 1, 8 do
        addTree(folder, Vector3.new(-205 + index * 18, 0, -160 + (index % 2) * 15), 0.8 + (index % 3) * 0.1)
        addTree(folder, Vector3.new(-205 + index * 18, 0, 158 - (index % 2) * 15), 0.8 + (index % 3) * 0.1)
    end

    for index = 1, 5 do
        addTree(folder, Vector3.new(195, 0, -130 + index * 45), 0.85)
        addTree(folder, Vector3.new(-230, 0, -130 + index * 45), 0.85)
    end

    for _, point in ipairs({
        Vector3.new(-32, 0, 26),
        Vector3.new(32, 0, 26),
        Vector3.new(-35, 0, -74),
        Vector3.new(45, 0, -74),
        Vector3.new(-90, 0, 8),
        Vector3.new(95, 0, 8),
        Vector3.new(-90, 0, -145),
        Vector3.new(122, 0, -140),
        Vector3.new(128, 0, 10),
        Vector3.new(-145, 0, 10),
    }) do
        addLamp(folder, point)
    end

    -- SpawnLocation is a real Roblox spawn point; the server also positions late joiners.
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "EclipseRPGSpawn"
    spawn.Size = Vector3.new(14, 1, 14)
    spawn.CFrame = CFrame.new(0, 0.6, 18)
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Duration = 0
    spawn.Color = Color3.fromRGB(79, 141, 153)
    spawn.Material = Enum.Material.Neon
    spawn.Transparency = 0.4
    spawn.Parent = folder

    addTextSign(folder, "WelcomeBoard", Vector3.new(0, 7, 42), "ECLIPSE RPG\nDerrote maldições • Evolua • Entre nas Dungeons", 26, 9)

    local _, dungeonPrompt = makePortal(
        folder,
        "DungeonGate",
        DUNGEON_PORTAL_POSITION,
        Color3.fromRGB(135, 84, 220),
        "Entrar",
        "Portal das Dungeons"
    )

    addTextSign(
        folder,
        "DungeonSign",
        DUNGEON_PORTAL_POSITION + Vector3.new(0, 13, -10),
        "DUNGEONS\nMISSÕES PRINCIPAIS",
        19,
        6,
        Color3.fromRGB(218, 190, 255)
    )

    local _, pvpPrompt = makePortal(
        folder,
        "PvPArenaGate",
        PVP_QUEUE_POSITION,
        Color3.fromRGB(220, 89, 107),
        "Entrar na fila",
        "Arena PvP 1v1"
    )

    addTextSign(
        folder,
        "PvPSign",
        PVP_QUEUE_POSITION + Vector3.new(0, 13, -10),
        "ARENA DE COMBATE\nFILA 1v1",
        19,
        6,
        Color3.fromRGB(255, 185, 195)
    )

    makePart(
        folder,
        "PvPArenaFloor",
        Vector3.new(76, 1, 54),
        CFrame.new(-155, 0.2, 165),
        Color3.fromRGB(58, 54, 70),
        Enum.Material.Slate
    )

    for index = 1, 4 do
        local x = -155 + (index <= 2 and -38 or 38)
        local z = 165 + (index % 2 == 0 and -27 or 27)
        makePart(
            folder,
            "ArenaPillar",
            Vector3.new(4, 14, 4),
            CFrame.new(x, 7, z),
            Color3.fromRGB(77, 69, 96),
            Enum.Material.Slate
        )
    end

    makePart(
        folder,
        "LobbyTrainingPlatform",
        Vector3.new(28, 1, 28),
        CFrame.new(0, 0.4, -72),
        Color3.fromRGB(71, 61, 92),
        Enum.Material.Slate
    )

    return {
        Folder = folder,
        LobbySpawn = LOBBY_SPAWN,
        DungeonPrompt = dungeonPrompt,
        AcademyPrompt = academyPrompt,
        ShopPrompt = shopPrompt,
        ArchivePrompt = archivePrompt,
        DungeonPortalPosition = DUNGEON_PORTAL_POSITION,
        PvPPrompt = pvpPrompt,
        PvpQueuePosition = PVP_QUEUE_POSITION,
        PvpSpawns = PVP_SPAWNS,
        MinimapBounds = {
            MinX = -250,
            MaxX = 250,
            MinZ = -190,
            MaxZ = 190,
        },
    }
end

function WorldService:Start(services)
    buildLighting()

    local world = buildMap()
    Workspace.FallenPartsDestroyHeight = -80

    local function placeCharacter(character)
        local root = character:WaitForChild("HumanoidRootPart", 12)
        if root and world.Folder.Parent then
            character:PivotTo(world.LobbySpawn)
        end
    end

    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(placeCharacter)
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        player.CharacterAdded:Connect(placeCharacter)
        if player.Character then
            task.spawn(placeCharacter, player.Character)
        end
    end

    if services and services.EnemyService then
        local function spawnTrainingSpecter()
            services.EnemyService:Spawn({
                EnemyId = "TrainingSpecter",
                DisplayName = "Espectro de Treinamento",
                Health = GameConfig.TrainingEnemy.MaximumHealth,
                Damage = 0,
                Position = Vector3.new(0, 4, -22),
                Color = Color3.fromRGB(75, 49, 100),
                HeadColor = Color3.fromRGB(157, 105, 194),
                Aggressive = false,
                OnDied = function(defeatedModel)
                    local lastDamagerUserId = defeatedModel and defeatedModel:GetAttribute("LastDamagerUserId")
                    local lastDamager = type(lastDamagerUserId) == "number"
                        and Players:GetPlayerByUserId(lastDamagerUserId)
                        or nil

                    if lastDamager and lastDamager.Parent == Players then
                        services.ProgressionService:AwardExperience(lastDamager, GameConfig.TrainingEnemy.ExperienceReward)
                        services.EconomyService:Award(lastDamager, GameConfig.TrainingEnemy.YenReward)
                        services.QuestService:OnEnemyDefeated(lastDamager)
                    end

                    task.delay(GameConfig.TrainingEnemy.RespawnTime, function()
                        if world.Folder.Parent then
                            spawnTrainingSpecter()
                        end
                    end)
                end,
            })
        end

        spawnTrainingSpecter()
    end

    print("[EclipseRPG] 3D hub, academy, market, dungeon gate, PvP arena and training enemy generated.")
    return world
end

return WorldService
