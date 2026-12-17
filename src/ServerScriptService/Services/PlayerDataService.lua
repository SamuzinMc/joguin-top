local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local PlayerDataService = {}
local profiles = {}
local saving = {}

local DEFAULT_DATA = {
    SchemaVersion = GameConfig.DataSchemaVersion,
    Level = GameConfig.Progression.StartingLevel,
    Experience = 0,
    Yen = GameConfig.Economy.StartingYen,
    OwnedCharacters = {},
    EquippedCharacter = "Starter",
    Inventory = {},
    CompletedQuests = {},
}

local function cloneDefault()
    local copy = {}
    for key, value in pairs(DEFAULT_DATA) do
        if type(value) == "table" then
            copy[key] = table.clone(value)
        else
            copy[key] = value
        end
    end
    return copy
end

local function getKey(player)
    return "Player_" .. player.UserId
end

function PlayerDataService:Get(player)
    return profiles[player]
end

function PlayerDataService:Load(player)
    local success, result
    for attempt = 1, 3 do
        success, result = pcall(function()
            return store:GetAsync(getKey(player))
        end)
        if success then
            break
        end
        warn(("[PlayerData] Load attempt %d failed for %s: %s"):format(attempt, player.Name, tostring(result)))
        task.wait(attempt * 2)
    end

    if not success then
        player:Kick("Não foi possível carregar seus dados. Tente entrar novamente.")
        return false
    end

    local data = type(result) == "table" and result or cloneDefault()
    data.SchemaVersion = GameConfig.DataSchemaVersion
    data.Level = math.clamp(tonumber(data.Level) or 1, 1, GameConfig.Progression.MaximumLevel)
    data.Experience = math.max(0, tonumber(data.Experience) or 0)
    data.Yen = math.clamp(tonumber(data.Yen) or GameConfig.Economy.StartingYen, 0, GameConfig.Economy.MaximumYen)
    data.OwnedCharacters = type(data.OwnedCharacters) == "table" and data.OwnedCharacters or {}
    data.Inventory = type(data.Inventory) == "table" and data.Inventory or {}
    data.CompletedQuests = type(data.CompletedQuests) == "table" and data.CompletedQuests or {}
    data.EquippedCharacter = type(data.EquippedCharacter) == "string" and data.EquippedCharacter or "Starter"

    profiles[player] = data
    return true
end

function PlayerDataService:Save(player)
    local data = profiles[player]
    if not data or saving[player] then
        return false
    end

    saving[player] = true
    local snapshot = table.clone(data)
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
        task.wait(attempt * 2)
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

    for _, player in Players:GetPlayers() do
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
