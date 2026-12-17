local Players = game:GetService("Players")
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

    for _, descendant in workspace:GetDescendants() do
        if descendant:IsA("Humanoid") and descendant.Health > 0 then
            local model = descendant.Parent
            local targetRoot = getRoot(model)
            if model ~= attackerCharacter and targetRoot then
                local targetPlayer = Players:GetPlayerFromCharacter(model)
                if not targetPlayer then
                    local distance = (targetRoot.Position - attackerRoot.Position).Magnitude
                    if distance <= nearestDistance then
                        nearestDistance = distance
                        nearestHumanoid = descendant
                    end
                end
            end
        end
    end

    return nearestHumanoid
end

function CombatService:HandleBasicAttack(player)
    local now = os.clock()
    local previous = lastAttackAt[player] or 0
    if now - previous < math.max(GameConfig.Combat.BasicAttackCooldown, GameConfig.Combat.RequestRateLimit) then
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
