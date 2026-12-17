local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)

local CharacterService = {}
local PlayerDataService
local CharacterChangedRemote
local UIMessageRemote

function CharacterService:Init(dataService, remotes)
    PlayerDataService = dataService
    CharacterChangedRemote = remotes.CharacterChanged
    UIMessageRemote = remotes.UIMessage

    remotes.CharacterEquipRequest.OnServerEvent:Connect(function(player, characterId)
        if type(characterId) ~= "string" or #characterId > 40 then
            return
        end

        local success, message = self:Equip(player, characterId)
        if UIMessageRemote then
            UIMessageRemote:FireClient(player, {
                Message = message,
                Kind = success and "Success" or "Warning",
            })
        end
    end)
end

function CharacterService:GetEquippedId(player)
    local data = PlayerDataService:Get(player)
    return data and data.EquippedCharacter or "Starter"
end

function CharacterService:GetEquipped(player)
    return CharacterConfig.Get(self:GetEquippedId(player)) or CharacterConfig.Get("Starter")
end

function CharacterService:GetOwned(player)
    local data = PlayerDataService:Get(player)
    return data and data.OwnedCharacters or {}
end

function CharacterService:Owns(player, characterId)
    return table.find(self:GetOwned(player), characterId) ~= nil
end

function CharacterService:AddCharacter(player, characterId)
    local character = CharacterConfig.Get(characterId)
    local data = PlayerDataService:Get(player)
    if not character or not data then
        return false, "Personagem inválido ou dados não carregados."
    end

    if self:Owns(player, characterId) then
        return false, "DUPLICATE"
    end

    table.insert(data.OwnedCharacters, characterId)
    PlayerDataService:Publish(player)
    return true
end

function CharacterService:Equip(player, characterId)
    local data = PlayerDataService:Get(player)
    if not data or not CharacterConfig.Get(characterId) then
        return false, "Personagem inválido."
    end

    if not self:Owns(player, characterId) then
        return false, "Você ainda não possui esse personagem."
    end

    data.EquippedCharacter = characterId
    PlayerDataService:Publish(player)

    local character = CharacterConfig.Get(characterId)
    if CharacterChangedRemote then
        CharacterChangedRemote:FireClient(player, {
            Id = characterId,
            DisplayName = character.DisplayName,
            Skills = character.Skills,
        })
    end

    return true, "Personagem equipado: " .. character.DisplayName
end

function CharacterService:GetOwnedDetails(player)
    local result = {}
    for _, characterId in ipairs(self:GetOwned(player)) do
        local character = CharacterConfig.Get(characterId)
        if character then
            table.insert(result, {
                Id = characterId,
                DisplayName = character.DisplayName,
                Rarity = character.Rarity,
                Description = character.Description,
                Equipped = characterId == self:GetEquippedId(player),
            })
        end
    end
    return result
end

return CharacterService
