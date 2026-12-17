local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local CombatService = {}
local lastAttackAt = {}

local function getRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function findNearestTarget(attackerCharacter, maximumRange)
    local attackerRoot = getRoot(attackerCharacter)
    if not attackerRoot then
        return nil
    end

    local nearestHumanoid
    local nearestDistance = maximumRange

    for _, model in CollectionService:GetTagged("JujutsuTrainingEnemy") do
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local targetRoot = getRoot(model)

        if humanoid and humanoid.Health > 0 and targetRoot then
            local distance = (targetRoot.Position - attackerRoot.Position).Magnitude
            if distance <= nearestDistance then
                nearestDistance = distance
                nearestHumanoid = humanoid
            end
        end
    end

    return nearestHumanoid
end

function CombatService:HandleBasicAttack(player)
    local now = os.clock()
    local previous = lastAttackAt[player] or 0
    local cooldown = math.max(GameConfig.Combat.BasicAttackCooldown, GameConfig.Combat.RequestRateLimit)

    if now - previous < cooldown then
        return
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return
    end

    lastAttackAt[player] = now

    local target = findNearestTarget(character, GameConfig.Combat.BasicAttackRange)
    if target then
        target:TakeDamage(GameConfig.Combat.BasicAttackDamage)
    end
end

function CombatService:Init(remotes)
    remotes.AttackRequest.OnServerEvent:Connect(function(player)
        self:HandleBasicAttack(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        lastAttackAt[player] = nil
    end)
end

return CombatService
