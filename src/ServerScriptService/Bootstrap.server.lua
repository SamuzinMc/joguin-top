local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")

local function getOrCreateRemote(name)
    local remote = remotesFolder:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = remotesFolder
    end
    return remote
end

local remotes = {
    AttackRequest = getOrCreateRemote("AttackRequest"),
}

local servicesFolder = script:WaitForChild("Services")
local PlayerDataService = require(servicesFolder:WaitForChild("PlayerDataService"))
local EconomyService = require(servicesFolder:WaitForChild("EconomyService"))
local CombatService = require(servicesFolder:WaitForChild("CombatService"))

EconomyService:Init(PlayerDataService)
PlayerDataService:Start()
CombatService:Init(remotes)

print("[JujutsuRPG] Server foundation initialized.")
