local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)

local GachaService = {}
local PlayerDataService
local EconomyService
local CharacterService
local remotes

local ROLL_PRICE = 200
local PITY_LEGENDARY = 25
local PITY_SPECIAL = 60
local DUPLICATE_REFUND = 120
local rng = Random.new()

local function chooseWeighted(entries, minimumRarity)
    local eligible = {}
    local totalWeight = 0

    for _, entry in ipairs(entries) do
        local allowed = true
        if minimumRarity == "Legendary" then
            allowed = entry.Rarity == "Lendário" or entry.Rarity == "Especial"
        elseif minimumRarity == "Special" then
            allowed = entry.Rarity == "Especial"
        end

        if allowed then
            totalWeight += entry.Weight
            table.insert(eligible, entry)
        end
    end

    if totalWeight <= 0 then
        return nil
    end

    local roll = rng:NextNumber(0, totalWeight)
    local cursor = 0
    for _, entry in ipairs(eligible) do
        cursor += entry.Weight
        if roll <= cursor then
            return entry
        end
    end

    return eligible[#eligible]
end

function GachaService:Init(dataService, economyService, characterService, remoteTable)
    PlayerDataService = dataService
    EconomyService = economyService
    CharacterService = characterService
    remotes = remoteTable

    remotes.GachaRequest.OnServerEvent:Connect(function(player, count)
        self:Roll(player, count)
    end)
end

function GachaService:GetOdds()
    local entries = CharacterConfig.GetGachaEntries()
    local totalWeight = 0
    for _, entry in ipairs(entries) do
        totalWeight += entry.Weight
    end

    local odds = {}
    for _, entry in ipairs(entries) do
        table.insert(odds, {
            Id = entry.Id,
            DisplayName = entry.DisplayName,
            Rarity = entry.Rarity,
            Percent = totalWeight > 0 and (entry.Weight / totalWeight) * 100 or 0,
        })
    end

    table.sort(odds, function(a, b)
        if a.Percent == b.Percent then
            return a.DisplayName < b.DisplayName
        end
        return a.Percent > b.Percent
    end)

    return odds
end

function GachaService:Roll(player, count)
    if count == nil then
        count = 1
    end

    if type(count) ~= "number" or count % 1 ~= 0 or (count ~= 1 and count ~= 10) then
        return
    end

    local data = PlayerDataService:Get(player)
    if not data then
        remotes.GachaResult:FireClient(player, {
            Success = false,
            Message = "Seus dados ainda estão carregando.",
        })
        return
    end

    local totalPrice = ROLL_PRICE * count
    local spent = EconomyService:Spend(player, totalPrice)
    if not spent then
        remotes.GachaResult:FireClient(player, {
            Success = false,
            Message = ("Você precisa de ¥%d para %s."):format(totalPrice, count == 10 and "10 invocações" or "uma invocação"),
        })
        return
    end

    local results = {}
    local duplicateRefund = 0
    local entries = CharacterConfig.GetGachaEntries()

    for index = 1, count do
        local pity = data.GachaPity or 0
        local guarantee
        if pity + 1 >= PITY_SPECIAL then
            guarantee = "Special"
        elseif pity + 1 >= PITY_LEGENDARY then
            guarantee = "Legendary"
        end

        local result = chooseWeighted(entries, guarantee)
        if not result then
            EconomyService:Award(player, totalPrice)
            remotes.GachaResult:FireClient(player, {
                Success = false,
                Message = "Tabela de invocação indisponível. Seus Yens foram devolvidos.",
            })
            return
        end

        local added, addReason = CharacterService:AddCharacter(player, result.Id)
        local duplicate = not added and addReason == "DUPLICATE"

        if duplicate then
            duplicateRefund += DUPLICATE_REFUND
        elseif not added then
            EconomyService:Award(player, totalPrice)
            remotes.GachaResult:FireClient(player, {
                Success = false,
                Message = "Não foi possível concluir a invocação. Seus Yens foram devolvidos.",
            })
            return
        end

        if result.Rarity == "Lendário" or result.Rarity == "Especial" then
            data.GachaPity = 0
        else
            data.GachaPity = pity + 1
        end

        table.insert(results, {
            CharacterId = result.Id,
            DisplayName = result.DisplayName,
            Rarity = result.Rarity,
            Duplicate = duplicate,
        })
    end

    if duplicateRefund > 0 then
        EconomyService:Award(player, duplicateRefund)
    end

    PlayerDataService:Publish(player)

    local summary = {}
    for _, result in ipairs(results) do
        table.insert(summary, result.DisplayName .. " (" .. result.Rarity .. ")")
    end

    remotes.GachaResult:FireClient(player, {
        Success = true,
        Count = count,
        Results = results,
        DuplicateRefund = duplicateRefund,
        Yen = data.Yen,
        Pity = data.GachaPity,
        Message = table.concat(summary, " • "),
    })
end

function GachaService:GetInfo()
    return {
        Price = ROLL_PRICE,
        TenRollPrice = ROLL_PRICE * 10,
        PityLegendary = PITY_LEGENDARY,
        PitySpecial = PITY_SPECIAL,
        DuplicateRefund = DUPLICATE_REFUND,
        PityUsesEarnedYenOnly = true,
        RobuxRandomPurchases = false,
        Odds = self:GetOdds(),
    }
end

return GachaService
