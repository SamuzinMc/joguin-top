local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestConfig = require(ReplicatedStorage.Shared.Config.QuestConfig)

local QuestService = {}
local PlayerDataService
local EconomyService
local ProgressionService
local QuestUpdatedRemote

function QuestService:Init(dataService, economyService, progressionService, remotes)
    PlayerDataService = dataService
    EconomyService = economyService
    ProgressionService = progressionService
    QuestUpdatedRemote = remotes.QuestUpdated
end

function QuestService:GetActive(player)
    local data = PlayerDataService:Get(player)
    if not data then
        return nil
    end

    for _, quest in ipairs(QuestConfig.MainQuests) do
        if not data.CompletedQuests[quest.Id] then
            local progress = data.QuestProgress[quest.Id] or 0
            return {
                Id = quest.Id,
                Title = quest.Title,
                Description = quest.Description,
                Type = quest.Type,
                Target = quest.Target,
                Progress = progress,
                RewardYen = quest.RewardYen,
                RewardExperience = quest.RewardExperience,
            }
        end
    end

    return {
        Id = "CampaignComplete",
        Title = "Campanha inicial concluída",
        Description = "Novas missões serão adicionadas em futuras atualizações.",
        Target = 1,
        Progress = 1,
    }
end

function QuestService:GetPublicSummary(player)
    return {
        Active = self:GetActive(player),
        CompletedCount = (function()
            local data = PlayerDataService:Get(player)
            if not data then
                return 0
            end
            local count = 0
            for _ in pairs(data.CompletedQuests) do
                count += 1
            end
            return count
        end)(),
        Total = #QuestConfig.MainQuests,
    }
end

function QuestService:Complete(player, quest)
    local data = PlayerDataService:Get(player)
    if not data or data.CompletedQuests[quest.Id] then
        return
    end

    data.CompletedQuests[quest.Id] = true
    EconomyService:Award(player, quest.RewardYen)
    ProgressionService:AwardExperience(player, quest.RewardExperience)
    PlayerDataService:Publish(player)

    if QuestUpdatedRemote then
        QuestUpdatedRemote:FireClient(player, self:GetPublicSummary(player), "Missão concluída: " .. quest.Title)
    end
end

function QuestService:Advance(player, eventType, dungeonId)
    local data = PlayerDataService:Get(player)
    if not data then
        return
    end

    for _, quest in ipairs(QuestConfig.MainQuests) do
        if not data.CompletedQuests[quest.Id] then
            local matches = quest.Type == eventType
            if eventType == "DungeonClear" then
                matches = matches and quest.DungeonId == dungeonId
            end

            if matches then
                data.QuestProgress[quest.Id] = math.min(quest.Target, (data.QuestProgress[quest.Id] or 0) + 1)
                if data.QuestProgress[quest.Id] >= quest.Target then
                    self:Complete(player, quest)
                else
                    PlayerDataService:Publish(player)
                    if QuestUpdatedRemote then
                        QuestUpdatedRemote:FireClient(player, self:GetPublicSummary(player))
                    end
                end
            end
            break
        end
    end
end


function QuestService:IsDungeonUnlocked(player, dungeonId)
    local data = PlayerDataService:Get(player)
    if not data then
        return false
    end

    -- Completed dungeons remain replayable.
    for _, quest in ipairs(QuestConfig.MainQuests) do
        if quest.DungeonId == dungeonId and data.CompletedQuests[quest.Id] == true then
            return true
        end
    end

    local active = self:GetActive(player)
    return active ~= nil and active.Type == "DungeonClear" and active.DungeonId == dungeonId
end

function QuestService:OnEnemyDefeated(player)
    self:Advance(player, "EnemyKills")
end

function QuestService:OnDungeonCompleted(player, dungeonId)
    self:Advance(player, "DungeonClear", dungeonId)
end

return QuestService
