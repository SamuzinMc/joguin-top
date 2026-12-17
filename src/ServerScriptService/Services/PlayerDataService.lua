local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local PlayerDataService = {}
local profiles = {}
local saving = {}
local dataUpdatedRemote

local DEFAULT_DATA = {
    SchemaVersion = GameConfig.DataSchemaVersion,
    Level = GameConfig.Progression.StartingLevel,
    Experience = 0,
    Yen = GameConfig.Economy.StartingYen,
    OwnedCharacters = { "Starter" },
    EquippedCharacter = "Starter",
    Inventory = {},
    CompletedQuests = {},
    QuestProgress = {},
    GachaPity = 0,
    PvPWins = 0,
    PvPLosses = 0,
    PvPRating = 1000,
}

local function cloneDefault()
    local copy = {}
    for key, value in pairs(DEFAULT_DATA) do
        copy[key] = type(value) == "table" and table.clone(value) or value
    end
    return copy
end

local function normalize(data)
    data = type(data) == "table" and data or cloneDefault()
    data.SchemaVersion = GameConfig.DataSchemaVersion
    data.Level = math.clamp(math.floor(tonumber(data.Level) or 1), 1, GameConfig.Progression.MaximumLevel)
    data.Experience = math.max(0, math.floor(tonumber(data.Experience) or 0))
    data.Yen = math.clamp(math.floor(tonumber(data.Yen) or GameConfig.Economy.StartingYen), 0, GameConfig.Economy.MaximumYen)
    data.OwnedCharacters = type(data.OwnedCharacters) == "table" and data.OwnedCharacters or { "Starter" }
    data.Inventory = type(data.Inventory) == "table" and data.Inventory or {}
    data.CompletedQuests = type(data.CompletedQuests) == "table" and data.CompletedQuests or {}
    data.QuestProgress = type(data.QuestProgress) == "table" and data.QuestProgress or {}
    data.GachaPity = math.clamp(math.floor(tonumber(data.GachaPity) or 0), 0, 1000)
    data.PvPWins = math.max(0, math.floor(tonumber(data.PvPWins) or 0))
    data.PvPLosses = math.max(0, math.floor(tonumber(data.PvPLosses) or 0))
    data.PvPRating = math.clamp(math.floor(tonumber(data.PvPRating) or 1000), 0, 5000)
    data.EquippedCharacter = type(data.EquippedCharacter) == "string" and data.EquippedCharacter or "Starter"

    if not table.find(data.OwnedCharacters, "Starter") then
        table.insert(data.OwnedCharacters, "Starter")
    end
    return data
end

local function getKey(player)
    return "Player_" .. player.UserId
end

function PlayerDataService:SetDataUpdatedRemote(remote)
    dataUpdatedRemote = remote
end

function PlayerDataService:Get(player)
    return profiles[player]
end

function PlayerDataService:GetPublicData(player)
    local data = profiles[player]
    if not data then
        return nil
    end

    return {
        Level = data.Level,
        Experience = data.Experience,
        Yen = data.Yen,
        EquippedCharacter = data.EquippedCharacter,
        PvPWins = data.PvPWins,
        PvPLosses = data.PvPLosses,
        PvPRating = data.PvPRating,
    }
end

function PlayerDataService:Publish(player)
    local publicData = self:GetPublicData(player)
    if not publicData then
        return
    end

    player:SetAttribute("Level", publicData.Level)
    player:SetAttribute("Experience", publicData.Experience)
    player:SetAttribute("Yen", publicData.Yen)
    player:SetAttribute("EquippedCharacter", publicData.EquippedCharacter)

    if dataUpdatedRemote then
        dataUpdatedRemote:FireClient(player, publicData)
    end
end

function PlayerDataService:Load(player)
    if profiles[player] then
        return true
    end

    local success, result
    for attempt = 1, 3 do
        success, result = pcall(function()
            return store:GetAsync(getKey(player))
        end)

        if success then
            break
        end

        warn(("[PlayerData] Load attempt %d failed for %s: %s"):format(attempt, player.Name, tostring(result)))
        if attempt < 3 then
            task.wait(attempt * 2)
        end
    end

    if not success then
        if RunService:IsStudio() then
            warn("[PlayerData] DataStore unavailable in Studio; this session will use temporary data.")
            result = nil
        else
            player:Kick("Não foi possível carregar seus dados. Tente entrar novamente.")
            return false
        end
    end

    profiles[player] = normalize(result)
    self:Publish(player)
    return true
end

function PlayerDataService:Save(player)
    local data = profiles[player]
    if not data then
        return false
    end

    while saving[player] do
        task.wait(0.1)
    end
    if not profiles[player] then
        return false
    end

    saving[player] = true
    local snapshot = table.clone(profiles[player])
    snapshot.OwnedCharacters = table.clone(profiles[player].OwnedCharacters)
    snapshot.Inventory = table.clone(profiles[player].Inventory)
    snapshot.CompletedQuests = table.clone(profiles[player].CompletedQuests)
    snapshot.QuestProgress = table.clone(profiles[player].QuestProgress)

    local success, err
    for attempt = 1, 3 do
        success, err = pcall(function()
            store:UpdateAsync(getKey(player), function()
                return snapshot
            end)
        end)

        if success then
            break
        end

        warn(("[PlayerData] Save attempt %d failed for %s: %s"):format(attempt, player.Name, tostring(err)))
        if attempt < 3 then
            task.wait(attempt * 2)
        end
    end

    saving[player] = nil
    return success
end

function PlayerDataService:Remove(player)
    self:Save(player)
    profiles[player] = nil
    saving[player] = nil
end

function PlayerDataService:Start()
    Players.PlayerAdded:Connect(function(player)
        self:Load(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        self:Remove(player)
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function()
            self:Load(player)
        end)
    end

    task.spawn(function()
        while true do
            task.wait(60)
            for player in pairs(profiles) do
                task.spawn(function()
                    self:Save(player)
                end)
            end
        end
    end)

    game:BindToClose(function()
        local pending = 0
        for player in pairs(profiles) do
            pending += 1
            task.spawn(function()
                self:Save(player)
                pending -= 1
            end)
        end

        local deadline = os.clock() + 25
        while pending > 0 and os.clock() < deadline do
            task.wait(0.1)
        end
    end)
end

return PlayerDataService
