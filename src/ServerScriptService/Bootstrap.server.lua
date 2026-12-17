local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("[EclipseRPG][BOOT] Bootstrap iniciado.")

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
    CombatFeedback = getOrCreateRemote("CombatFeedback", "RemoteEvent"),
    AbilityRequest = getOrCreateRemote("AbilityRequest", "RemoteEvent"),
    AbilityResult = getOrCreateRemote("AbilityResult", "RemoteEvent"),
    PlayerDataUpdated = getOrCreateRemote("PlayerDataUpdated", "RemoteEvent"),
    CharacterChanged = getOrCreateRemote("CharacterChanged", "RemoteEvent"),
    CharacterEquipRequest = getOrCreateRemote("CharacterEquipRequest", "RemoteEvent"),
    CharacterRecruitRequest = getOrCreateRemote("CharacterRecruitRequest", "RemoteEvent"),
    CharacterRecruitResult = getOrCreateRemote("CharacterRecruitResult", "RemoteEvent"),
    ShopPurchaseRequest = getOrCreateRemote("ShopPurchaseRequest", "RemoteEvent"),
    DungeonRequest = getOrCreateRemote("DungeonRequest", "RemoteEvent"),
    DungeonResult = getOrCreateRemote("DungeonResult", "RemoteEvent"),
    DungeonStatus = getOrCreateRemote("DungeonStatus", "RemoteEvent"),
    DuelQueueRequest = getOrCreateRemote("DuelQueueRequest", "RemoteEvent"),
    DuelStatus = getOrCreateRemote("DuelStatus", "RemoteEvent"),
    QuestUpdated = getOrCreateRemote("QuestUpdated", "RemoteEvent"),
    UIMessage = getOrCreateRemote("UIMessage", "RemoteEvent"),
    OpenMenu = getOrCreateRemote("OpenMenu", "RemoteEvent"),
    GetGameState = getOrCreateRemote("GetGameState", "RemoteFunction"),
}

local servicesFolder = script.Parent:WaitForChild("Services")
print("[EclipseRPG][BOOT] Pasta Services encontrada: " .. servicesFolder:GetFullName())

local PlayerDataService = require(servicesFolder:WaitForChild("PlayerDataService"))
local EconomyService = require(servicesFolder:WaitForChild("EconomyService"))
local ProgressionService = require(servicesFolder:WaitForChild("ProgressionService"))
local CharacterService = require(servicesFolder:WaitForChild("CharacterService"))
local QuestService = require(servicesFolder:WaitForChild("QuestService"))
local EnemyService = require(servicesFolder:WaitForChild("EnemyService"))
local CombatService = require(servicesFolder:WaitForChild("CombatService"))
local DungeonService = require(servicesFolder:WaitForChild("DungeonService"))
local PvPService = require(servicesFolder:WaitForChild("PvPService"))
local RecruitmentService = require(servicesFolder:WaitForChild("RecruitmentService"))
local ShopService = require(servicesFolder:WaitForChild("ShopService"))

local WorldService = require(servicesFolder:WaitForChild("WorldService"))
print("[EclipseRPG][BOOT] Todos os módulos de serviço foram carregados.")
local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)

PlayerDataService:SetDataUpdatedRemote(remotes.PlayerDataUpdated)

EconomyService:Init(PlayerDataService)
ProgressionService:Init(PlayerDataService)
CharacterService:Init(PlayerDataService, remotes)
QuestService:Init(PlayerDataService, EconomyService, ProgressionService, remotes)
EnemyService:Init()

print("[EclipseRPG][BOOT] Inicializando mapa e inimigo de treinamento...")
local worldData = WorldService:Start({
    EnemyService = EnemyService,
    ProgressionService = ProgressionService,
    EconomyService = EconomyService,
    QuestService = QuestService,
})

print("[EclipseRPG][BOOT] Mundo criado; inicializando sessões, combate e lojas.")

local function connectMenuPrompt(prompt, menuName)
    if not prompt then
        return
    end

    prompt.Triggered:Connect(function(player)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local promptPart = prompt.Parent
        if not root or not promptPart or not promptPart:IsA("BasePart") then
            return
        end

        if (root.Position - promptPart.Position).Magnitude > prompt.MaxActivationDistance + 4 then
            return
        end

        remotes.OpenMenu:FireClient(player, menuName)
    end)
end

connectMenuPrompt(worldData.AcademyPrompt, "Quests")
connectMenuPrompt(worldData.ShopPrompt, "Shop")
connectMenuPrompt(worldData.ArchivePrompt, "Characters")

PvPService:Init(remotes, worldData, ProgressionService, EconomyService, PlayerDataService)
DungeonService:Init({
    PlayerDataService = PlayerDataService,
    ProgressionService = ProgressionService,
    EconomyService = EconomyService,
    QuestService = QuestService,
    EnemyService = EnemyService,
}, remotes, worldData)

RecruitmentService:Init(PlayerDataService, EconomyService, CharacterService, remotes)
ShopService:Init(PlayerDataService, EconomyService, CharacterService, remotes)
CombatService:Init(remotes, CharacterService, PvPService)

remotes.GetGameState.OnServerInvoke = function(player)
    -- The client can ask for its first state before GetAsync finishes.
    -- Wait here so the UI never mistakes an in-progress profile load for an empty profile.
    local data = PlayerDataService:WaitForProfile(player, 20)
    if not data then
        warn("[EclipseRPG][BOOT] Perfil não ficou pronto para " .. player.Name .. " em 20 segundos.")
        return nil
    end

    local equippedId = CharacterService:GetEquippedId(player)
    local equippedCharacter = CharacterConfig.Get(equippedId) or CharacterConfig.Get("Starter")
    local skills = {}

    for index, skill in ipairs(equippedCharacter.Skills) do
        table.insert(skills, {
            Slot = index,
            Name = skill.Name,
            Cooldown = skill.Cooldown,
        })
    end

    local ultimate = equippedCharacter.Ultimate and {
        Name = equippedCharacter.Ultimate.Name,
        Cooldown = equippedCharacter.Ultimate.Cooldown,
        Damage = equippedCharacter.Ultimate.Damage,
        Range = equippedCharacter.Ultimate.Range,
        Radius = equippedCharacter.Ultimate.Radius,
    } or nil

    return {
        Data = PlayerDataService:GetPublicData(player),
        Characters = CharacterService:GetOwnedDetails(player),
        EquippedCharacter = {
            Id = equippedId,
            DisplayName = equippedCharacter.DisplayName,
            Rarity = equippedCharacter.Rarity,
            Skills = skills,
            Ultimate = ultimate,
        },
        Quest = QuestService:GetPublicSummary(player),
        Dungeons = DungeonService:GetCatalog(player),
        Recruitment = RecruitmentService:GetCatalog(player),
        Inventory = data.Inventory,
        Shop = ShopService:GetShopInfo(player),
    }
end

PlayerDataService:Start()

print("[EclipseRPG][BOOT] Todos os serviços inicializados; DataStore e perfil de jogadores ativos.")
print("[EclipseRPG] Alpha server initialized: profile, progression, original character roster, combat, campaign, dungeons, PvP, recruitment, shop and world.")
