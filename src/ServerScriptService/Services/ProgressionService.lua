local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local ProgressionService = {}
local PlayerDataService

function ProgressionService:Init(dataService)
    PlayerDataService = dataService
end

function ProgressionService:GetRequiredExperience(level)
    local progression = GameConfig.Progression
    return math.floor(progression.BaseExperience * (progression.ExperienceGrowth ^ math.max(0, level - 1)))
end

function ProgressionService:AwardExperience(player, amount)
    if type(amount) ~= "number" or amount <= 0 or amount ~= amount then
        return false, "Invalid experience amount"
    end

    local data = PlayerDataService:Get(player)
    if not data then
        return false, "Player data is not loaded"
    end

    if data.Level >= GameConfig.Progression.MaximumLevel then
        data.Experience = 0
        PlayerDataService:Publish(player)
        return true, data.Level
    end

    data.Experience += math.floor(amount)

    while data.Level < GameConfig.Progression.MaximumLevel do
        local required = self:GetRequiredExperience(data.Level)
        if data.Experience < required then
            break
        end

        data.Experience -= required
        data.Level += 1
    end

    if data.Level >= GameConfig.Progression.MaximumLevel then
        data.Experience = 0
    end

    PlayerDataService:Publish(player)
    return true, data.Level
end

return ProgressionService
