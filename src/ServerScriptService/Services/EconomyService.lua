local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local EconomyService = {}
local PlayerDataService

function EconomyService:Init(dataService)
    PlayerDataService = dataService
end

function EconomyService:GetBalance(player)
    local data = PlayerDataService and PlayerDataService:Get(player)
    return data and data.Yen or 0
end

function EconomyService:Award(player, amount)
    if type(amount) ~= "number" or amount <= 0 or amount ~= amount then
        return false, "Invalid amount"
    end

    local data = PlayerDataService:Get(player)
    if not data then
        return false, "Player data is not loaded"
    end

    data.Yen = math.clamp(data.Yen + math.floor(amount), 0, GameConfig.Economy.MaximumYen)
    PlayerDataService:Publish(player)
    return true, data.Yen
end

function EconomyService:Spend(player, amount)
    if type(amount) ~= "number" or amount <= 0 or amount ~= amount then
        return false, "Invalid amount"
    end

    local data = PlayerDataService:Get(player)
    if not data then
        return false, "Player data is not loaded"
    end

    local safeAmount = math.floor(amount)
    if data.Yen < safeAmount then
        return false, "Insufficient Yen"
    end

    data.Yen -= safeAmount
    PlayerDataService:Publish(player)
    return true, data.Yen
end

return EconomyService
