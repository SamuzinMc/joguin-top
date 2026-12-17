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
    if type(amount) ~= "number" or amount <= 0 or amount ~= amount or amount > 10_000_000 then
        return false, "Quantidade invalida."
    end
    local data = PlayerDataService:Get(player)
    if not data then
        return false, "Dados ainda nao carregados."
    end
    data.Yen = math.clamp(data.Yen + math.floor(amount), 0, GameConfig.Economy.MaximumYen)
    PlayerDataService:Publish(player)
    return true, data.Yen
end

function EconomyService:Spend(player, amount)
    if type(amount) ~= "number" or amount <= 0 or amount ~= amount then
        return false, "Quantidade invalida."
    end
    local data = PlayerDataService:Get(player)
    if not data then
        return false, "Dados ainda nao carregados."
    end
    local cost = math.floor(amount)
    if data.Yen < cost then
        return false, "Yens insuficientes."
    end
    data.Yen -= cost
    PlayerDataService:Publish(player)
    return true, data.Yen
end

return EconomyService
