local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DungeonConfig = require(ReplicatedStorage.Shared.Config.DungeonConfig)

local DungeonService = {}
local sessions = {}
local nextSlot = 0
local rootFolder
local dependencies
local remotes
local world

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

local function getRoot(player)
    local character = player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function notify(player, message, kind)
    if remotes and remotes.UIMessage then
        remotes.UIMessage:FireClient(player, {
            Message = message,
            Kind = kind or "Info",
        })
    end
end

local function makeArena(folder, baseX, dungeonId)
    local themes = {
        DetentionCenter = { Floor = Color3.fromRGB(63, 56, 69), Accent = Color3.fromRGB(157, 91, 190), Wall = Color3.fromRGB(39, 34, 49) },
        NightMarket = { Floor = Color3.fromRGB(70, 48, 59), Accent = Color3.fromRGB(242, 142, 103), Wall = Color3.fromRGB(49, 31, 43) },
        EchoStation = { Floor = Color3.fromRGB(50, 64, 77), Accent = Color3.fromRGB(96, 190, 211), Wall = Color3.fromRGB(32, 46, 59) },
        SunkenArchive = { Floor = Color3.fromRGB(47, 65, 78), Accent = Color3.fromRGB(115, 181, 218), Wall = Color3.fromRGB(29, 43, 60) },
        EclipseCitadel = { Floor = Color3.fromRGB(53, 43, 69), Accent = Color3.fromRGB(204, 94, 144), Wall = Color3.fromRGB(34, 27, 48) },
    }
    local theme = themes[dungeonId] or themes.DetentioCenter or themes.DetetentionCenter

    makePart(folder, "DungeonFloor", Vector3.new(112, 2, 100), CFrame.new(baseX, -1, 0), theme.Floor, Enum.Material.Basalt)
    makePart(folder, "BackWall", Vector3.new(112, 22, 3), CFrame.new(baseX, 10, -51), theme.Wall, Enum.Material.Slate)
    makePart(folder, "FrontWall", Vector3.new(112, 22, 3), CFrame.new(baseX, 10, 51), theme.Wall, Enum.Material.Slate)
    makePart(folder, "LeftWall", Vector3.new(3, 22, 100), CFrame.new(baseX - 56, 10, 0), theme.Wall, Enum.Material.Slate)
    makePart(folder, "RightWall", Vector3.new(3, 22, 100), CFrame.new(baseX + 56, 10, 0), theme.Wall, Enum.Material.Slate)

    local altar = makePart(
        folder,
        "CursedAltar",
        Vector3.new(18, 2, 18),
        CFrame.new(baseX, 0.1, -32),
        theme.Accent,
        Enum.Material.Neon
    )
    altar.Transparency = 0.25

    local light = Instance.new("PointLight")
    light.Color = theme.Accent
    light.Brightness = 2
    light.Range = 34
    light.Parent = altar

    -- Each chapter receives its own landmark silhouette and lighting palette.
    if dungeonId == "NightMarket" then
        for side = -1, 1, 2 do
            for index = 1, 4 do
                local x = baseX + side * (34 + index * 5)
                local stall = makePart(folder, "MarketStall", Vector3.new(9, 7, 8), CFrame.new(x, 3.5, -28 + index * 14), Color3.fromRGB(87, 52, 66), Enum.Material.WoodPlanks)
                local canopy = makePart(folder, "MarketCanopy", Vector3.new(10, 1, 9), CFrame.new(x, 7.5, -28 + index * 14), theme.Accent, Enum.Material.Fabric)
                canopy.CanCollide = false
                local glow = Instance.new("PointLight")
                glow.Color = theme.Accent
                glow.Range = 13
                glow.Brightness = 0.8
                glow.Parent = canopy
                stall:SetAttribute("Decorative", true)
            end
        end
    elseif dungeonId == "EchoStation" then
        for side = -1, 1, 2 do
            for index = 1, 5 do
                local x = baseX + side * 48
                makePart(folder, "StationColumn", Vector3.new(4, 17, 4), CFrame.new(x, 8.5, -39 + index * 16), Color3.fromRGB(55, 73, 85), Enum.Material.Metal)
                makePart(folder, "StationLight", Vector3.new(1, 12, 1), CFrame.new(x - side * 2.6, 8, -39 + index * 16), theme.Accent, Enum.Material.Neon)
            end
        end
        makePart(folder, "PlatformLine", Vector3.new(2, 0.4, 84), CFrame.new(baseX, 0.25, 0), theme.Accent, Enum.Material.Neon).Transparency = 0.25
    elseif dungeonId == "SunkenArchive" then
        for index = 1, 6 do
            local x = baseX - 45 + index * 18
            makePart(folder, "ArchivePillar", Vector3.new(5, 16, 5), CFrame.new(x, 8, -43), Color3.fromRGB(68, 83, 105), Enum.Material.Marble)
            makePart(folder, "ArchivePillar", Vector3.new(5, 16, 5), CFrame.new(x, 8, 43), Color3.fromRGB(68, 83, 105), Enum.Material.Marble)
            local crystal = makePart(folder, "ArchiveCrystal", Vector3.new(2, 5, 2), CFrame.new(x, 10, -43), theme.Accent, Enum.Material.Neon)
            crystal.CanCollide = false
        end
    elseif dungeonId == "EclipseCitadel" then
        for index = 1, 8 do
            local angle = math.pi * 2 * index / 8
            local position = Vector3.new(baseX + math.cos(angle) * 43, 8, math.sin(angle) * 36)
            local spire = makePart(folder, "EclipseSpire", Vector3.new(4, 16, 4), CFrame.new(position) * CFrame.Angles(0, angle, math.rad(9)), Color3.fromRGB(61, 44, 75), Enum.Material.Slate)
            spire.Shape = Enum.PartType.Cylinder
            local beacon = makePart(folder, "EclipseBeacon", Vector3.new(1.4, 7, 1.4), CFrame.new(position + Vector3.new(0, 8, 0)), theme.Accent, Enum.Material.Neon)
            beacon.CanCollide = false
        end
    else
        for side = -1, 1, 2 do
            makePart(folder, "DetentionFence", Vector3.new(2, 12, 64), CFrame.new(baseX + side * 49, 6, 0), Color3.fromRGB(69, 58, 79), Enum.Material.Metal)
            for index = 1, 8 do
                makePart(folder, "FencePost", Vector3.new(0.5, 12, 0.5), CFrame.new(baseX + side * 49, 6, -31 + index * 8), theme.Accent, Enum.Material.Neon).CanCollide = false
            end
        end
    end
end
function DungeonService:Init(serviceDependencies, remoteTable, worldData)
    dependencies = serviceDependencies
    remotes = remoteTable
    world = worldData

    rootFolder = Workspace:FindFirstChild("EclipseRPG_DungeonSessions")
    if not rootFolder then
        rootFolder = Instance.new("Folder")
        rootFolder.Name = "EclipseRPG_DungeonSessions"
        rootFolder.Parent = Workspace
    end

    remotes.DungeonRequest.OnServerEvent:Connect(function(player, dungeonId, difficultyId)
        if type(dungeonId) ~= "string" or type(difficultyId) ~= "string" then
            return
        end
        self:Start(player, dungeonId, difficultyId, true)
    end)

    if world and world.DungeonPrompt then
        world.DungeonPrompt.Triggered:Connect(function(player)
            local root = getRoot(player)
            if not root or (root.Position - world.DungeonPortalPosition).Magnitude > 20 then
                return
            end
            self:Start(player, "DetentionCenter", "Normal", false)
        end)
    end

    Players.PlayerRemoving:Connect(function(player)
        self:Cleanup(player, false)
    end)
end

function DungeonService:GetCatalog(player)
    local catalog = {}
    for id, dungeon in pairs(DungeonConfig.Dungeons) do
        local difficulties = {}
        for difficultyId, difficulty in pairs(DungeonConfig.Difficulties) do
            table.insert(difficulties, {
                Id = difficultyId,
                DisplayName = difficulty.DisplayName,
                RequiredLevel = difficulty.RequiredLevel,
                RewardMultiplier = difficulty.RewardMultiplier,
            })
        end

        table.sort(difficulties, function(a, b)
            return a.Id < b.Id
        end)

        table.insert(catalog, {
            Id = id,
            DisplayName = dungeon.DisplayName,
            Arc = dungeon.Arc,
            Description = dungeon.Description,
            RequiredLevel = dungeon.RequiredLevel,
            RewardExperience = dungeon.ExperienceReward,
            RewardYen = dungeon.YenReward,
            Drops = dungeon.Drops,
            Unlocked = player == nil or dependencies.QuestService:IsDungeonUnlocked(player, id),
            Difficulties = difficulties,
        })
    end

    table.sort(catalog, function(a, b)
        return a.RequiredLevel < b.RequiredLevel
    end)
    return catalog
end

function DungeonService:Start(player, dungeonId, difficultyId, requirePortalDistance)
    if sessions[player] then
        notify(player, "Você já está em uma dungeon.", "Warning")
        return false
    end

    local dungeon = DungeonConfig.Dungeons[dungeonId]
    local difficulty = DungeonConfig.Difficulties[difficultyId]
    local data = dependencies.PlayerDataService:Get(player)
    local root = getRoot(player)

    if not dungeon or not difficulty or not data or not root then
        notify(player, "Não foi possível iniciar essa dungeon.", "Error")
        return false
    end

    if data.Level < dungeon.RequiredLevel then
        notify(player, ("Nível %d necessário para essa dungeon."):format(dungeon.RequiredLevel), "Warning")
        return false
    end

    if data.Level < (difficulty.RequiredLevel or 1) then
        notify(player, ("Nível %d necessário para a dificuldade %s."):format(difficulty.RequiredLevel, difficulty.DisplayName), "Warning")
        return false
    end

    if not dependencies.QuestService:IsDungeonUnlocked(player, dungeonId) then
        notify(player, "Conclua a missão principal anterior para liberar esta dungeon.", "Warning")
        return false
    end

    if requirePortalDistance then
        local distance = (root.Position - world.DungeonPortalPosition).Magnitude
        if distance > 34 then
            notify(player, "Aproxime-se do portal das dungeons para entrar.", "Warning")
            return false
        end
    end

    nextSlot += 1
    local baseX = 650 + ((nextSlot - 1) % 30) * 130
    local sessionId = tostring(player.UserId) .. "_" .. tostring(math.floor(os.clock() * 1000))

    local folder = Instance.new("Folder")
    folder.Name = "Dungeon_" .. sessionId
    folder:SetAttribute("OwnerUserId", player.UserId)
    folder.Parent = rootFolder
    makeArena(folder, baseX, dungeonId)

    local session = {
        Id = sessionId,
        Player = player,
        DungeonId = dungeonId,
        DifficultyId = difficultyId,
        Dungeon = dungeon,
        Difficulty = difficulty,
        Folder = folder,
        BaseX = baseX,
        Wave = 0,
        Alive = 0,
        Finished = false,
        CharacterConnection = nil,
    }
    sessions[player] = session

    local function moveCharacter(character)
        local characterRoot = character:WaitForChild("HumanoidRootPart", 12)
        if characterRoot and sessions[player] == session and not session.Finished then
            character:PivotTo(CFrame.new(baseX, 5, 27))
        end
    end

    session.CharacterConnection = player.CharacterAdded:Connect(moveCharacter)
    player.Character:PivotTo(CFrame.new(baseX, 5, 27))

    notify(player, "Dungeon iniciada: " .. dungeon.DisplayName .. " • " .. difficulty.DisplayName, "Success")
    self:SpawnNextWave(player, session)
    return true
end

function DungeonService:SpawnNextWave(player, session)
    if sessions[player] ~= session or session.Finished then
        return
    end

    session.Wave += 1
    local isBossWave = session.Wave > session.Dungeon.Waves

    if isBossWave then
        session.Alive = 1
    else
        session.Alive = session.Dungeon.EnemiesPerWave
    end

    local count = session.Alive
    for index = 1, count do
        local offset = (index - (count + 1) / 2) * 13
        local position = Vector3.new(session.BaseX + offset, 4, -25 - (index % 2) * 8)

        dependencies.EnemyService:Spawn({
            EnemyId = isBossWave and "DungeonBoss" or "DungeonCurse",
            DisplayName = isBossWave and ("Chefe: " .. session.Dungeon.DisplayName) or "Espectro da Ruptura",
            Health = (isBossWave and session.Dungeon.BossHealth or session.Dungeon.EnemyHealth)
                * session.Difficulty.HealthMultiplier,
            Damage = session.Dungeon.EnemyDamage * session.Difficulty.DamageMultiplier,
            Position = position,
            OwnerUserId = player.UserId,
            DungeonSessionId = session.Id,
            IsBoss = isBossWave,
            Aggressive = true,
            Color = isBossWave and Color3.fromRGB(118, 42, 88) or Color3.fromRGB(72, 50, 95),
            HeadColor = isBossWave and Color3.fromRGB(255, 90, 125) or Color3.fromRGB(154, 102, 190),
            OnDied = function()
                dependencies.QuestService:OnEnemyDefeated(player)
                self:OnEnemyDefeated(player, session.Id)
            end,
        })
    end

    local label = isBossWave and "CHEFE" or ("ONDA " .. session.Wave .. "/" .. session.Dungeon.Waves)
    if remotes.DungeonStatus then
        remotes.DungeonStatus:FireClient(player, {
            Active = true,
            DungeonName = session.Dungeon.DisplayName,
            Wave = session.Wave,
            TotalWaves = session.Dungeon.Waves + 1,
            Label = label,
        })
    end
end

function DungeonService:OnEnemyDefeated(player, sessionId)
    local session = sessions[player]
    if not session or session.Id ~= sessionId or session.Finished then
        return
    end

    session.Alive = math.max(0, session.Alive - 1)
    if session.Alive == 0 then
        task.delay(1.5, function()
            if sessions[player] ~= session or session.Finished then
                return
            end

            if session.Wave <= session.Dungeon.Waves then
                self:SpawnNextWave(player, session)
            else
                self:Complete(player, session)
            end
        end)
    end
end

function DungeonService:RollDrops(player, dungeon, difficulty)
    local data = dependencies.PlayerDataService:Get(player)
    if not data then
        return {}
    end

    local drops = {}
    local rng = Random.new()
    for _, drop in ipairs(dungeon.Drops) do
        local chance = math.clamp(drop.Chance * difficulty.DropMultiplier, 0, 1)
        if rng:NextNumber() <= chance then
            local amount = math.max(1, math.floor(drop.Amount * difficulty.RewardMultiplier))
            data.Inventory[drop.Id] = (data.Inventory[drop.Id] or 0) + amount
            table.insert(drops, {
                Id = drop.Id,
                Amount = amount,
            })
        end
    end
    return drops
end

function DungeonService:Complete(player, session)
    if sessions[player] ~= session or session.Finished then
        return
    end

    session.Finished = true
    local rewardMultiplier = session.Difficulty.RewardMultiplier
    local experience = math.floor(session.Dungeon.ExperienceReward * rewardMultiplier)
    local yen = math.floor(session.Dungeon.YenReward * rewardMultiplier)

    dependencies.ProgressionService:AwardExperience(player, experience)
    dependencies.EconomyService:Award(player, yen)
    dependencies.QuestService:OnDungeonCompleted(player, session.DungeonId)

    local drops = self:RollDrops(player, session.Dungeon, session.Difficulty)
    dependencies.PlayerDataService:Publish(player)

    remotes.DungeonResult:FireClient(player, {
        Success = true,
        DungeonName = session.Dungeon.DisplayName,
        Experience = experience,
        Yen = yen,
        Drops = drops,
    })

    notify(player, "Dungeon concluída! Recompensas recebidas.", "Success")
    self:Cleanup(player, true)
end

function DungeonService:Cleanup(player, returnToLobby)
    local session = sessions[player]
    if not session then
        return
    end

    sessions[player] = nil
    session.Finished = true

    if session.CharacterConnection then
        session.CharacterConnection:Disconnect()
        session.CharacterConnection = nil
    end

    dependencies.EnemyService:RemoveDungeonSession(session.Id)

    if session.Folder and session.Folder.Parent then
        session.Folder:Destroy()
    end

    if remotes.DungeonStatus then
        remotes.DungeonStatus:FireClient(player, {
            Active = false,
        })
    end

    if returnToLobby and player.Parent == Players then
        task.delay(5, function()
            if player.Parent == Players and player.Character and world then
                player.Character:PivotTo(world.LobbySpawn)
            end
        end)
    end
end

return DungeonService
