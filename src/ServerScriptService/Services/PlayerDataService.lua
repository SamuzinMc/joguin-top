local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local PlayerDataService = {}
local Profiles = {}
local Saving = {}
local UpdateRemote

local DEFAULTS = {
    SchemaVersion = 3,
    Level = 1,
    Experience = 0,
    Yen = 250,
    OwnedCharacters = { "Adept" },
    EquippedCharacter = "Adept",
    Inventory = {},
    Materials = {},
    CompletedQuests = {},
    SummonPity = 0,
    PvpWins = 0,
    PvpLosses = 0,
    PvpRating = 1000,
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

    data.SchemaVersion = 3
    data.Level = math.clamp(math.floor(tonumber(data.Level) or 1), 1, GameConfig.Progression.MaximumLevel)
    data.Experience = math.max(0, math.floor(tonumber(data.Experience) or 0))
    data.Yen = math.clamp(math.floor(tonumber(data.Yen) or 250), 0, GameConfig.Economy.MaximumYen)
    data.SummonPity = math.max(0, math.floor(tonumber(data.SummonPity) or 0))
    data.PvpWins = math.max(0, math.floor(tonumber(data.PvpWins) or 0))
    data.PvpLosses = math.max(0, math.floor(tonumber(data.PvpLosses) or 0))
    data.PvpRating = math.clamp(math.floor(tonumber(data.PvpRating) or 1000), 0, 5000)
    return data
end

local function keyFor(player)
    return "Player_" .. tostring(player.UserId)
end

function PlayerDataService:SetUpdateRemote(remote)
    UpdateRemote = remote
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
        SummonPity = data.SummonPity,
        PvpWins = data.PvpWins,
        PvpLosses = data.PvpLosses,
        PvpRating = data.PvpRating,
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

    for _, player in Players:GetPlayers() do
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
