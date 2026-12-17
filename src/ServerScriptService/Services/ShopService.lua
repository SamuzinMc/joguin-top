local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)
local ShopConfig = require(ReplicatedStorage.Shared.Config.ShopConfig)

local ShopService = {}
local PlayerDataService
local EconomyService
local CharacterService
local remotes

local function getRotation()
    local period = math.floor(os.time() / ShopConfig.RotationSeconds)
    local count = #ShopConfig.RotatingStock
    local items = {}

    if count == 0 then
        return items, (period + 1) * ShopConfig.RotationSeconds
    end

    local startIndex = (period * 3 % count) + 1
    local itemCount = math.min(4, count)

    for offset = 0, itemCount - 1 do
        local index = ((startIndex + offset - 1) % count) + 1
        table.insert(items, ShopConfig.RotatingStock[index])
    end

    return items, (period + 1) * ShopConfig.RotationSeconds
end

function ShopService:Init(dataService, economyService, characterService, remoteTable)
    PlayerDataService = dataService
    EconomyService = economyService
    CharacterService = characterService
    remotes = remoteTable

    remotes.ShopPurchaseRequest.OnServerEvent:Connect(function(player, characterId)
        self:PurchaseRotatingItem(player, characterId)
    end)

    MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamePassId, wasPurchased)
        if not wasPurchased then
            return
        end

        task.spawn(function()
            local ownsPass = false
            local success, result = pcall(function()
                return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamePassId)
            end)
            if success then
                ownsPass = result
            end

            if not ownsPass then
                return
            end

            for _, pass in ipairs(ShopConfig.PermanentPasses) do
                if pass.Id > 0 and pass.Id == gamePassId then
                    local added, reason = CharacterService:AddCharacter(player, pass.CharacterId)
                    if added then
                        remotes.UIMessage:FireClient(player, {
                            Message = pass.DisplayName .. " desbloqueado permanentemente!",
                            Kind = "Success",
                        })
                    elseif reason == "DUPLICATE" then
                        remotes.UIMessage:FireClient(player, {
                            Message = "Você já possui esse personagem.",
                            Kind = "Info",
                        })
                    end
                    break
                end
            end
        end)
    end)
end

function ShopService:GetShopInfo(player)
    local rotationItems, refreshAt = getRotation()
    local items = {}

    for _, stockItem in ipairs(rotationItems) do
        local character = CharacterConfig.Get(stockItem.Id)
        if character then
            table.insert(items, {
                Id = stockItem.Id,
                DisplayName = character.DisplayName,
                Rarity = character.Rarity,
                Price = stockItem.Price,
                Owned = player and CharacterService:Owns(player, stockItem.Id) or false,
            })
        end
    end

    local passes = {}
    for _, pass in ipairs(ShopConfig.PermanentPasses) do
        local character = CharacterConfig.Get(pass.CharacterId)
        local owned = false

        if player and pass.Id > 0 then
            local success, result = pcall(function()
                return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)
            end)
            owned = success and result or false
        end

        if character then
            table.insert(passes, {
                Id = pass.Id,
                CharacterId = pass.CharacterId,
                DisplayName = pass.DisplayName,
                Rarity = character.Rarity,
                Owned = owned,
                Configured = pass.Id > 0,
            })
        end
    end

    return {
        RotationItems = items,
        RefreshAt = refreshAt,
        PermanentPasses = passes,
    }
end

function ShopService:PurchaseRotatingItem(player, characterId)
    if type(characterId) ~= "string" or #characterId > 40 then
        return
    end

    local data = PlayerDataService:Get(player)
    if not data then
        return
    end

    local rotationItems = getRotation()
    local currentItem
    for _, item in ipairs(rotationItems) do
        if item.Id == characterId then
            currentItem = item
            break
        end
    end

    if not currentItem then
        remotes.UIMessage:FireClient(player, {
            Message = "Esse personagem não está na rotação atual.",
            Kind = "Warning",
        })
        return
    end

    if CharacterService:Owns(player, characterId) then
        remotes.UIMessage:FireClient(player, {
            Message = "Você já possui esse personagem.",
            Kind = "Info",
        })
        return
    end

    local spent = EconomyService:Spend(player, currentItem.Price)
    if not spent then
        remotes.UIMessage:FireClient(player, {
            Message = "Yens insuficientes para essa compra.",
            Kind = "Warning",
        })
        return
    end

    local added = CharacterService:AddCharacter(player, characterId)
    if not added then
        EconomyService:Award(player, currentItem.Price)
        return
    end

    remotes.UIMessage:FireClient(player, {
        Message = CharacterConfig.Get(characterId).DisplayName .. " comprado!",
        Kind = "Success",
    })
end

return ShopService
