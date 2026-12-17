local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")

local function getOrCreateRemote(name, className)
    local remote = remotesFolder:FindFirstChild(name)
    if remote and remote.ClassName ~= className then
        remote:Destroy()
        remote = nil
    end

    if not remote then
        remote = Instance.new(className)
        remote.Name = name
        remote.Parent = remotesFolder
    end

    return remote
end

local remotes = {
    AttackRequest = getOrCreateRemote("AttackRequest", "RemoteEvent"),
    PlayerDataUpdated = getOrCreateRemote("PlayerDataUpdated", "RemoteEvent"),
    GetPlayerData = getOrCreateRemote("GetPlayerData", "RemoteFunction"),
}

local servicesFolder = script.Parent:WaitForChild("Services")
local PlayerDataService = require(servicesFolder:WaitForChild("PlayerDataService"))
local EconomyService = require(servicesFolder:WaitForChild("EconomyService"))
local ProgressionService = require(servicesFolder:WaitForChild("ProgressionService"))
local CombatService = require(servicesFolder:WaitForChild("CombatService"))
local WorldService = require(servicesFolder:WaitForChild("WorldService"))

PlayerDataService:SetDataUpdatedRemote(remotes.PlayerDataUpdated)
EconomyService:Init(PlayerDataService)
ProgressionService:Init(PlayerDataService)

remotes.GetPlayerData.OnServerInvoke = function(player)
    return PlayerDataService:GetPublicData(player)
end

PlayerDataService:Start()
CombatService:Init(remotes)
WorldService:Start(ProgressionService, EconomyService)

print("[JujutsuRPG] Alpha 0.1 server initialized.")
