local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local EnemyService = {}
local enemyFolder

local function makePart(parent, name, size, cframe, color, material, transparency)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = material or Enum.Material.Slate
    part.Transparency = transparency or 0
    part.Anchored = true
    part.CanCollide = false
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function getRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function findTarget(enemyRoot, ownerUserId)
    if ownerUserId and ownerUserId > 0 then
        local owner = Players:GetPlayerByUserId(ownerUserId)
        local character = owner and owner.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = getRoot(character)
        if humanoid and humanoid.Health > 0 and root then
            return owner, root
        end
        return nil, nil
    end

    local closestPlayer
    local closestRoot
    local closestDistance = 100

    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = getRoot(character)
        if humanoid and humanoid.Health > 0 and root then
            local distance = (root.Position - enemyRoot.Position).Magnitude
            if distance < closestDistance then
                closestDistance = distance
                closestPlayer = player
                closestRoot = root
            end
        end
    end

    return closestPlayer, closestRoot
end

function EnemyService:Init()
    enemyFolder = Workspace:FindFirstChild("JujutsuRPG_Enemies")
    if not enemyFolder then
        enemyFolder = Instance.new("Folder")
        enemyFolder.Name = "JujutsuRPG_Enemies"
        enemyFolder.Parent = Workspace
    end
end

function EnemyService:RemoveDungeonSession(sessionId)
    if type(sessionId) ~= "string" then
        return
    end

    for _, model in ipairs(CollectionService:GetTagged("JujutsuEnemy")) do
        if model:GetAttribute("DungeonSessionId") == sessionId then
            CollectionService:RemoveTag(model, "JujutsuEnemy")
            model:Destroy()
        end
    end
end

function EnemyService:Spawn(options)
    options = options or {}
    if not enemyFolder then
        self:Init()
    end

    local model = Instance.new("Model")
    model.Name = options.DisplayName or "Maldição"
    model:SetAttribute("EnemyId", options.EnemyId or "TrainingCurse")
    model:SetAttribute("OwnerUserId", options.OwnerUserId or 0)
    model:SetAttribute("DungeonSessionId", options.DungeonSessionId or "")
    model:SetAttribute("IsBoss", options.IsBoss == true)

    local position = options.Position or Vector3.new(0, 4, 0)
    local root = makePart(model, "HumanoidRootPart", Vector3.new(2.5, 4.5, 2.5), CFrame.new(position), Color3.fromRGB(35, 25, 48), Enum.Material.Slate, 1)
    local torso = makePart(model, "Torso", Vector3.new(3.2, 3.8, 2.2), CFrame.new(position), options.Color or Color3.fromRGB(88, 53, 112), Enum.Material.Slate)
    local head = makePart(model, "Head", Vector3.new(2.1, 2.1, 2.1), CFrame.new(position + Vector3.new(0, 2.8, 0)), options.HeadColor or Color3.fromRGB(145, 100, 160), Enum.Material.Neon)
    head.Shape = Enum.PartType.Ball

    local rootWeld = Instance.new("WeldConstraint")
    rootWeld.Part0 = root
    rootWeld.Part1 = torso
    rootWeld.Parent = root

    local headWeld = Instance.new("WeldConstraint")
    headWeld.Part0 = torso
    headWeld.Part1 = head
    headWeld.Parent = torso

    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = math.max(1, options.Health or 100)
    humanoid.Health = humanoid.MaxHealth
    humanoid.DisplayName = model.Name
    humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
    humanoid.BreakJointsOnDeath = false
    humanoid.Parent = model

    model.PrimaryPart = root
    model.Parent = enemyFolder
    CollectionService:AddTag(model, "JujutsuEnemy")

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "EnemyHealth"
    billboard.Size = UDim2.fromOffset(190, 48)
    billboard.StudsOffset = Vector3.new(0, 4.2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 22)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = model.Name
    nameLabel.TextColor3 = Color3.fromRGB(245, 225, 255)
    nameLabel.TextStrokeTransparency = 0.35
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextScaled = true
    nameLabel.Parent = billboard

    local barBack = Instance.new("Frame")
    barBack.Position = UDim2.fromOffset(8, 26)
    barBack.Size = UDim2.new(1, -16, 0, 12)
    barBack.BackgroundColor3 = Color3.fromRGB(45, 30, 48)
    barBack.BorderSizePixel = 0
    barBack.Parent = billboard

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.fromScale(1, 1)
    barFill.BackgroundColor3 = Color3.fromRGB(220, 70, 100)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBack

    humanoid.HealthChanged:Connect(function(health)
        barFill.Size = UDim2.fromScale(math.clamp(health / humanoid.MaxHealth, 0, 1), 1)
    end)

    humanoid.Died:Connect(function()
        CollectionService:RemoveTag(model, "JujutsuEnemy")
        model:SetAttribute("Defeated", true)
        if type(options.OnDied) == "function" then
            local ok, err = pcall(options.OnDied, model)
            if not ok then
                warn("[EnemyService] Death callback failed: " .. tostring(err))
            end
        end
        Debris:AddItem(model, 2)
    end)

    if options.Aggressive == true then
        task.spawn(function()
            local lastHit = 0
            while model.Parent and humanoid.Health > 0 do
                local targetPlayer, targetRoot = findTarget(root, options.OwnerUserId or 0)
                if targetPlayer and targetRoot then
                    local delta = targetRoot.Position - root.Position
                    local horizontal = Vector3.new(delta.X, 0, delta.Z)
                    local distance = horizontal.Magnitude

                    if distance > 5 and distance < 90 then
                        local step = math.min(1.15, distance - 4)
                        local nextPosition = root.Position + horizontal.Unit * step
                        model:PivotTo(CFrame.lookAt(nextPosition, Vector3.new(targetRoot.Position.X, nextPosition.Y, targetRoot.Position.Z)))
                    elseif distance <= 5 and os.clock() - lastHit >= 1.5 then
                        lastHit = os.clock()
                        local targetHumanoid = targetPlayer.Character and targetPlayer.Character:FindFirstChildOfClass("Humanoid")
                        if targetHumanoid and targetHumanoid.Health > 0 then
                            targetHumanoid:TakeDamage(math.max(1, options.Damage or 8))
                        end
                    end
                end
                task.wait(0.25)
            end
        end)
    end

    return model, humanoid
end

return EnemyService
