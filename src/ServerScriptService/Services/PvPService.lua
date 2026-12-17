local Players = game:GetService("Players")

local PvPService = {}
local queue = {}
local sessionsByPlayer = {}
local nextSessionId = 0

local remotes
local world
local progressionService
local economyService
local playerDataService

local function getRoot(player)
    local character = player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function notify(player, message, kind)
    if remotes and remotes.UIMessage then
        remotes.UIMessage:FireClient(player, {
            Message = message,
            Kind = kind or "Info",
        })
    end
end

local function removeFromQueue(player)
    for index = #queue, 1, -1 do
        if queue[index] == player then
            table.remove(queue, index)
        end
    end
end

function PvPService:Init(remoteTable, worldData, progression, economy, dataService)
    remotes = remoteTable
    world = worldData
    progressionService = progression
    economyService = economy
    playerDataService = dataService

    remotes.DuelQueueRequest.OnServerEvent:Connect(function(player)
        self:QueuePlayer(player)
    end)

    if world and world.PvPPrompt then
        world.PvPPrompt.Triggered:Connect(function(player)
            self:QueuePlayer(player)
        end)
    end

    Players.PlayerRemoving:Connect(function(player)
        removeFromQueue(player)
        local session = sessionsByPlayer[player]
        if session then
            local opponent = session.PlayerA == player and session.PlayerB or session.PlayerA
            self:Finish(session, opponent, "O oponente saiu da partida.")
        end
    end)
end

function PvPService:QueuePlayer(player)
    if sessionsByPlayer[player] then
        notify(player, "Você já está em uma partida PvP.", "Warning")
        return
    end

    local root = getRoot(player)
    if not root or not world then
        return
    end

    if (root.Position - world.PvpQueuePosition).Magnitude > 38 then
        notify(player, "Aproxime-se do portal da arena PvP.", "Warning")
        return
    end

    if table.find(queue, player) then
        removeFromQueue(player)
        notify(player, "Você saiu da fila PvP.", "Info")
        if remotes.DuelStatus then
            remotes.DuelStatus:FireClient(player, { Queued = false })
        end
        return
    end

    local opponent
    while #queue > 0 do
        local candidate = table.remove(queue, 1)
        if candidate.Parent == Players and candidate ~= player and not sessionsByPlayer[candidate] then
            opponent = candidate
            break
        end
    end

    if not opponent then
        table.insert(queue, player)
        notify(player, "Você entrou na fila 1v1. Aguardando outro jogador.", "Success")
        remotes.DuelStatus:FireClient(player, { Queued = true })
        return
    end

    self:StartDuel(player, opponent)
end

function PvPService:StartDuel(playerA, playerB)
    if sessionsByPlayer[playerA] or sessionsByPlayer[playerB] then
        return
    end

    nextSessionId += 1
    local session = {
        Id = nextSessionId,
        PlayerA = playerA,
        PlayerB = playerB,
        Finished = false,
        Connections = {},
    }

    sessionsByPlayer[playerA] = session
    sessionsByPlayer[playerB] = session

    playerA:SetAttribute("InDuel", true)
    playerB:SetAttribute("InDuel", true)

    local function place(player, spawnCFrame)
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if character then
            character:PivotTo(spawnCFrame)
        end
        if humanoid then
            humanoid.Health = humanoid.MaxHealth
            table.insert(session.Connections, humanoid.Died:Connect(function()
                local winner = player == playerA and playerB or playerA
                self:Finish(session, winner, "Partida encerrada.")
            end))
        end
    end

    place(playerA, world.PvpSpawns[1])
    place(playerB, world.PvpSpawns[2])

    remotes.DuelStatus:FireClient(playerA, {
        Active = true,
        Opponent = playerB.DisplayName,
    })
    remotes.DuelStatus:FireClient(playerB, {
        Active = true,
        Opponent = playerA.DisplayName,
    })
    notify(playerA, "Duelo iniciado contra " .. playerB.DisplayName .. "!", "Success")
    notify(playerB, "Duelo iniciado contra " .. playerA.DisplayName .. "!", "Success")
end

function PvPService:GetOpponent(player)
    local session = sessionsByPlayer[player]
    if not session then
        return nil
    end
    return session.PlayerA == player and session.PlayerB or session.PlayerA
end

function PvPService:CanDamage(attacker, target)
    local session = sessionsByPlayer[attacker]
    return session ~= nil and session == sessionsByPlayer[target] and not session.Finished
end

function PvPService:Finish(session, winner, message)
    if not session or session.Finished then
        return
    end
    session.Finished = true

    local playerA = session.PlayerA
    local playerB = session.PlayerB
    sessionsByPlayer[playerA] = nil
    sessionsByPlayer[playerB] = nil

    for _, connection in ipairs(session.Connections) do
        connection:Disconnect()
    end

    for _, player in ipairs({ playerA, playerB }) do
        if player and player.Parent == Players then
            player:SetAttribute("InDuel", false)
            remotes.DuelStatus:FireClient(player, {
                Active = false,
                Winner = winner and winner.DisplayName or "Ninguém",
            })
            if world and player.Character then
                task.delay(4, function()
                    if player.Parent == Players and player.Character then
                        player.Character:PivotTo(world.LobbySpawn)
                    end
                end)
            end
        end
    end

    if winner and winner.Parent == Players and playerA.Parent == Players and playerB.Parent == Players then
        local loser = winner == playerA and playerB or playerA
        local winnerData = playerDataService:Get(winner)
        local loserData = playerDataService:Get(loser)

        if winnerData then
            winnerData.PvPWins = (winnerData.PvPWins or 0) + 1
            winnerData.PvPRating = math.clamp((winnerData.PvPRating or 1000) + 25, 0, 5000)
        end
        if loserData then
            loserData.PvPLosses = (loserData.PvPLosses or 0) + 1
            loserData.PvPRating = math.clamp((loserData.PvPRating or 1000) - 10, 0, 5000)
        end

        if winnerData then
            playerDataService:Publish(winner)
        end
        if loserData then
            playerDataService:Publish(loser)
        end

        progressionService:AwardExperience(winner, 90)
        economyService:Award(winner, 100)
        notify(winner, "Vitória no PvP! +90 EXP, +100 Yens e +25 de rating.", "Success")
        notify(loser, "Você perdeu o duelo. Continue treinando!", "Info")
    end

    if message then
        notify(playerA, message, "Info")
        notify(playerB, message, "Info")
    end
end

return PvPService
