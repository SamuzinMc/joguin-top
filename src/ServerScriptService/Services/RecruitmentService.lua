local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)

local RecruitmentService = {}
local PlayerDataService
local EconomyService
local CharacterService
local remotes

local PRICE_BY_RARITY = {
    Comum = 0,
    Incomum = 500,
    Raro = 1200,
    ["Épico"] = 2600,
    ["Lendário"] = 5200,
    Especial = 10000,
}

function RecruitmentService:Init(dataService, economyService, characterService, remoteTable)
    PlayerDataService = dataService
    EconomyService = economyService
    CharacterService = characterService
    remotes = remoteTable

    remotes.CharacterRecruitRequest.OnServerEvent:Connect(function(player, characterId)
        self:Recruit(player, characterId)
    end)
end

function RecruitmentService:GetCatalog(player)
    local offers = {}

    for id, character in pairs(CharacterConfig.Characters) do
        if id ~= "Starter" then
            table.insert(offers, {
                Id = id,
                DisplayName = character.DisplayName,
                Rarity = character.Rarity,
                Description = character.Description,
                Price = PRICE_BY_RARITY[character.Rarity] or 5000,
                Owned = player and CharacterService:Owns(player, id) or false,
            })
        end
    end

    table.sort(offers, function(a, b)
        local aPrice = PRICE_BY_RARITY[a.Rarity] or 5000
        local bPrice = PRICE_BY_RARITY[b.Rarity] or 5000
        if aPrice == bPrice then
            return a.DisplayName < b.DisplayName
        end
        return aPrice < bPrice
    end)

    return {
        Offers = offers,
        Randomized = false,
        RequiresRobux = false,
    }
end

function RecruitmentService:Recruit(player, characterId)
    if type(characterId) ~= "string" or #characterId > 40 then
        return
    end

    local character = CharacterConfig.Get(characterId)
    local data = PlayerDataService:Get(player)
    if not character or not data or characterId == "Starter" then
        return
    end

    if CharacterService:Owns(player, characterId) then
        remotes.CharacterRecruitResult:FireClient(player, {
            Success = false,
            Message = "Você já possui esse personagem.",
        })
        return
    end

    local price = PRICE_BY_RARITY[character.Rarity] or 5000
    local spent = EconomyService:Spend(player, price)
    if not spent then
        remotes.CharacterRecruitResult:FireClient(player, {
            Success = false,
            Message = ("Você precisa de ¥%d para recrutar %s."):format(price, character.DisplayName),
        })
        return
    end

    local added = CharacterService:AddCharacter(player, characterId)
    if not added then
        EconomyService:Award(player, price)
        remotes.CharacterRecruitResult:FireClient(player, {
            Success = false,
            Message = "Não foi possível concluir. Seus Yens foram devolvidos.",
        })
        return
    end

    PlayerDataService:Publish(player)
    remotes.CharacterRecruitResult:FireClient(player, {
        Success = true,
        CharacterId = characterId,
        DisplayName = character.DisplayName,
        Rarity = character.Rarity,
        Price = price,
        Message = character.DisplayName .. " recrutado por ¥" .. price .. "!",
    })
end

return RecruitmentService
