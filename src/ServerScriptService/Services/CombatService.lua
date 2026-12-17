local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)

local CombatService = {}
local lastBasicAttack = {}
local abilityCooldowns = {}
local CharacterService
local PvPService
local remotes

local function getRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getNearestEnemy(player, maximumRange)
    local root = getRoot(player.Character)
    if not root then
        return nil, nil
    end

    local nearestModel
    local nearestHumanoid
    local nearestDistance = maximumRange

    for _, model in ipairs(CollectionService:GetTagged("EclipseEnemy")) do
        local ownerUserId = model:GetAttribute("OwnerUserId") or 0
        if ownerUserId == 0 or ownerUserId == player.UserId then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local targetRoot = getRoot(model)
            if humanoid and humanoid.Health > 0 and targetRoot then
                local distance = (targetRoot.Position - root.Position).Magnitude
                if distance <= nearestDistance then
                    nearestDistance = distance
                    nearestModel = model
                    nearestHumanoid = humanoid
                end
            end
        end
    end

    return nearestModel, nearestHumanoid
end

local function createImpact(position, color, radius)
    local effect = Instance.new("Part")
    effect.Name = "EclipseImpactVFX"
    effect.Shape = Enum.PartType.Ball
    effect.Size = Vector3.new(1, 1, 1)
    effect.CFrame = CFrame.new(position)
    effect.Anchored = true
    effect.CanCollide = false
    effect.CanTouch = false
    effect.CanQuery = false
    effect.Material = Enum.Material.Neon
    effect.Color = color
    effect.Transparency = 0.28
    effect.Parent = workspace

    TweenService:Create(
        effect,
        TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = Vector3.new(radius, radius, radius), Transparency = 1 }
    ):Play()
    Debris:AddItem(effect, 0.4)
end

local function markNpcHit(model, player)
    if model and model:IsA("Model") then
        model:SetAttribute("LastDamagerUserId", player.UserId)
    end
end

function CombatService:Init(remoteTable, characterService, pvpService)
    remotes = remoteTable
    CharacterService = characterService
    PvPService = pvpService

    remotes.AttackRequest.OnServerEvent:Connect(function(player)
        self:HandleBasicAttack(player)
    end)

    remotes.AbilityRequest.OnServerEvent:Connect(function(player, slot)
        self:HandleAbility(player, slot)
    end)

    Players.PlayerRemoving:Connect(function(player)
        lastBasicAttack[player] = nil
        abilityCooldowns[player] = nil
    end)
end

function CombatService:HandleBasicAttack(player)
    local now = os.clock()
    local previous = lastBasicAttack[player] or 0
    if now - previous < GameConfig.Combat.BasicAttackCooldown then
        return
    end

    local character = player.Character
    local attackerHumanoid = character and character:FindFirstChildOfClass("Humanoid")
    local attackerRoot = getRoot(character)
    if not attackerHumanoid or attackerHumanoid.Health <= 0 or not attackerRoot then
        return
    end

    lastBasicAttack[player] = now
    remotes.CombatFeedback:FireClient(player, { Style = "Basic" })

    local opponent = PvPService:GetOpponent(player)
    if opponent and PvPService:CanDamage(player, opponent) then
        local targetCharacter = opponent.Character
        local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
        local targetRoot = getRoot(targetCharacter)
        if targetHumanoid and targetHumanoid.Health > 0 and targetRoot
            and (targetRoot.Position - attackerRoot.Position).Magnitude <= GameConfig.Combat.BasicAttackRange then
            targetHumanoid:TakeDamage(GameConfig.Combat.BasicAttackDamage)
            createImpact(targetRoot.Position, Color3.fromRGB(215, 185, 255), 5)
        end
        return
    end

    local targetModel, targetHumanoid = getNearestEnemy(player, GameConfig.Combat.BasicAttackRange)
    local targetRoot = targetModel and getRoot(targetModel)
    if targetHumanoid and targetRoot then
        markNpcHit(targetModel, player)
        targetHumanoid:TakeDamage(GameConfig.Combat.BasicAttackDamage)
        createImpact(targetRoot.Position, Color3.fromRGB(190, 135, 245), 4)
    end
end

function CombatService:HandleAbility(player, slot)
    if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > 5 then
        return
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = getRoot(character)
    if not humanoid or humanoid.Health <= 0 or not root then
        return
    end

    local equippedId = CharacterService:GetEquippedId(player)
    local characterData = CharacterConfig.Get(equippedId) or CharacterConfig.Get("Starter")
    local isUltimate = slot == 5
    local skill = isUltimate and characterData.Ultimate or characterData.Skills[slot]
    if not skill then
        return
    end

    abilityCooldowns[player] = abilityCooldowns[player] or {}
    local now = os.clock()
    local nextAllowed = abilityCooldowns[player][slot] or 0
    if now < nextAllowed then
        return
    end
    abilityCooldowns[player][slot] = now + skill.Cooldown
    remotes.CombatFeedback:FireClient(player, { Style = isUltimate and "Ultimate" or "Ability", Slot = slot })

    local opponent = PvPService:GetOpponent(player)
    if opponent and PvPService:CanDamage(player, opponent) then
        local targetCharacter = opponent.Character
        local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
        local targetRoot = getRoot(targetCharacter)
        if targetHumanoid and targetHumanoid.Health > 0 and targetRoot
            and (targetRoot.Position - root.Position).Magnitude <= skill.Range then
            targetHumanoid:TakeDamage(skill.Damage)
            createImpact(targetRoot.Position, skill.Color, math.max(5, skill.Radius * 2))
        end
        remotes.AbilityResult:FireClient(player, {
            Slot = slot,
            Name = skill.Name,
            Cooldown = skill.Cooldown,
        })
        return
    end

    local targetModel, targetHumanoid = getNearestEnemy(player, skill.Range)
    local targetRoot = targetModel and getRoot(targetModel)
    if not targetHumanoid or not targetRoot then
        return
    end

    local hitPosition = targetRoot.Position
    local radius = math.max(0, skill.Radius)
    local hitCount = 0

    if radius <= 0 then
        markNpcHit(targetModel, player)
        targetHumanoid:TakeDamage(skill.Damage)
        hitCount = 1
    else
        for _, model in ipairs(CollectionService:GetTagged("EclipseEnemy")) do
            local ownerUserId = model:GetAttribute("OwnerUserId") or 0
            local modelHumanoid = model:FindFirstChildOfClass("Humanoid")
            local modelRoot = getRoot(model)
            if (ownerUserId == 0 or ownerUserId == player.UserId)
                and modelHumanoid and modelHumanoid.Health > 0 and modelRoot
                and (modelRoot.Position - hitPosition).Magnitude <= radius then
                markNpcHit(model, player)
                modelHumanoid:TakeDamage(skill.Damage)
                hitCount += 1
            end
        end
    end

    createImpact(hitPosition, skill.Color, math.max(6, radius * 2.5))
    remotes.AbilityResult:FireClient(player, {
        Slot = slot,
        Name = skill.Name,
        Cooldown = skill.Cooldown,
        HitCount = hitCount,
    })
end

return CombatService
