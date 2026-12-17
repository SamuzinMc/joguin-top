local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local ProgressionService = {}
local PlayerDataService

function ProgressionService:Init(dataService)
    PlayerDataService = dataService
end

function ProgressionService:GetRequiredExperience(level)
    local config = GameConfig.Progression
    return math.floor(config.BaseExperience * (config.ExperienceGrowth ^ math.max(0, level - 1)))
end

function ProgressionService:AwardExperience(player, amount)
    if type(amount) ~= "number" or amount <= 0 or amount ~= amount or amount > 1_000_000 then
        return false, "Quantidade de experiencia invalida."
    end

    local data = PlayerDataService:Get(player)
    if not data then
        return false, "Dados ainda nao carregados."
    end

    data.Experience += math.floor(amount)
    local levelsGained = 0

    while data.Level < GameConfig.Progression.MaximumLevel do
        local needed = self:GetRequiredExperience(data.Level)
        if data.Experience < needed then
            break
        end
        data.Experience -= needed
        data.Level += 1
        levelsGained += 1
    end

    if data.Level >= GameConfig.Progression.MaximumLevel then
        data.Experience = 0
    end

    PlayerDataService:Publish(player)
    return true, { Level = data.Level, LevelsGained = levelsGained }
end

return ProgressionService
