local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)
local Store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local PlayerDataService = {}
local Profiles = {}
local Saving = {}
local UpdateRemote

local DEFAULTS = {
    SchemaVersion = GameConfig.DataSchemaVersion,
    Level = GameConfig.Progression.StartingLevel,
    Experience = 0,
    Yen = GameConfig.Economy.StartingYen,
    OwnedCharacters = { "Starter" },
    EquippedCharacter = "Starter",
    Inventory = {},
    QuestProgress = {},
    CompletedQuests = {},
    PvPWins = 0,
    PvPLosses = 0,
    PvPRating = 1000,
}

local function deepCopy(value)
    if type(value) ~= "table" then
        return value
    end

    local result = {}
    for key, child in pairs(value) do
        result[key] = deepCopy(child)
    end
    return result
end

local function mergeDefaults(loaded)
    local data = deepCopy(DEFAULTS)

    if type(loaded) == "table" then
        for key, value in pairs(loaded) do
            if type(value) == "table" and type(data[key]) == "table" then
                for childKey, childValue in pairs(value) do
                    data[key][childKey] = deepCopy(childValue)
                end
            elseif data[key] ~= nil then
                data[key] = value
            end
        end
    end

    data.SchemaVersion = GameConfig.DataSchemaVersion
    data.Level = math.clamp(math.floor(tonumber(data.Level) or 1), 1, GameConfig.Progression.MaximumLevel)
    data.Experience = math.max(0, math.floor(tonumber(data.Experience) or 0))
    data.Yen = math.clamp(math.floor(tonumber(data.Yen) or GameConfig.Economy.StartingYen), 0, GameConfig.Economy.MaximumYen)
    data.PvPWins = math.max(0, math.floor(tonumber(data.PvPWins) or 0))
    data.PvPLosses = math.max(0, math.floor(tonumber(data.PvPLosses) or 0))
    data.PvPRating = math.clamp(math.floor(tonumber(data.PvPRating) or 1000), 0, 5000)

    if type(data.OwnedCharacters) ~= "table" then
        data.OwnedCharacters = { "Starter" }
    end
    if not table.find(data.OwnedCharacters, "Starter") then
        table.insert(data.OwnedCharacters, "Starter")
    end
    if not CharacterConfig.Get(data.EquippedCharacter) or not table.find(data.OwnedCharacters, data.EquippedCharacter) then
        data.EquippedCharacter = "Starter"
    end

    if type(data.Inventory) ~= "table" then
        data.Inventory = {}
    end
    if type(data.QuestProgress) ~= "table" then
        data.QuestProgress = {}
    end
    if type(data.CompletedQuests) ~= "table" then
        data.CompletedQuests = {}
    end

    return data
end

local function keyFor(player)
    return "Player_" .. tostring(player.UserId)
end

function PlayerDataService:SetDataUpdatedRemote(remote)
    UpdateRemote = remote
end

-- Backward-compatible alias for older local scripts.
function PlayerDataService:SetUpdateRemote(remote)
    self:SetDataUpdatedRemote(remote)
end

function PlayerDataService:Get(player)
    return Profiles[player]
end

function PlayerDataService:WaitForProfile(player, timeout)
    local deadline = os.clock() + (timeout or 15)
    while player.Parent and not Profiles[player] and os.clock() < deadline do
        task.wait(0.1)
    end
    return Profiles[player]
end

function PlayerDataService:GetPublicData(player)
    local data = Profiles[player]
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
    local public = self:GetPublicData(player)
    if not public then
        return
    end

    player:SetAttribute("Level", public.Level)
    player:SetAttribute("Experience", public.Experience)
    player:SetAttribute("Yen", public.Yen)
    player:SetAttribute("EquippedCharacter", public.EquippedCharacter)

    if UpdateRemote then
        UpdateRemote:FireClient(player, public)
    end
end

function PlayerDataService:Load(player)
    local loaded
    local success = false

    for attempt = 1, 3 do
        local ok, result = pcall(function()
            return Store:GetAsync(keyFor(player))
        end)

        if ok then
            loaded = result
            success = true
            break
        end

        warn(("[Data] Load %d/3 for %s failed: %s"):format(attempt, player.Name, tostring(result)))
        if attempt < 3 then
            task.wait(attempt * 2)
        end
    end

    if not success then
        if RunService:IsStudio() then
            warn("[Data] DataStore indisponivel no Studio; usando dados temporarios desta sessao.")
            loaded = nil
        else
            player:Kick("Nao foi possivel carregar seus dados. Tente novamente.")
            return false
        end
    end

    if not player.Parent then
        return false
    end

    Profiles[player] = mergeDefaults(loaded)
    self:Publish(player)
    return true
end

function PlayerDataService:Save(player)
    local data = Profiles[player]
    if not data then
        return true
    end

    local waitDeadline = os.clock() + 8
    while Saving[player] and os.clock() < waitDeadline do
        task.wait(0.1)
    end
    if Saving[player] then
        warn("[Data] Save ignorado por timeout de bloqueio para " .. player.Name)
        return false
    end

    Saving[player] = true
    local snapshot = deepCopy(data)
    local success = false

    for attempt = 1, 3 do
        local ok, err = pcall(function()
            Store:UpdateAsync(keyFor(player), function()
                return snapshot
            end)
        end)

        if ok then
            success = true
            break
        end

        warn(("[Data] Save %d/3 for %s failed: %s"):format(attempt, player.Name, tostring(err)))
        if attempt < 3 then
            task.wait(attempt * 2)
        end
    end

    Saving[player] = nil
    return success
end

function PlayerDataService:Start()
    Players.PlayerAdded:Connect(function(player)
        task.spawn(function()
            self:Load(player)
        end)
    end)

    Players.PlayerRemoving:Connect(function(player)
        self:Save(player)
        Profiles[player] = nil
        Saving[player] = nil
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function()
            self:Load(player)
        end)
    end

    task.spawn(function()
        while true do
            task.wait(60)
            for player in pairs(Profiles) do
                task.spawn(function()
                    self:Save(player)
                end)
            end
        end
    end)

    game:BindToClose(function()
        local pending = 0
        for player in pairs(Profiles) do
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
