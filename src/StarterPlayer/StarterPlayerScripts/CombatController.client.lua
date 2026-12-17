local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local AttackRequest = remotes:WaitForChild("AttackRequest")
local AbilityRequest = remotes:WaitForChild("AbilityRequest")
local AbilityResult = remotes:WaitForChild("AbilityResult")
local PlayerDataUpdated = remotes:WaitForChild("PlayerDataUpdated")
local CharacterChanged = remotes:WaitForChild("CharacterChanged")
local CharacterEquipRequest = remotes:WaitForChild("CharacterEquipRequest")
local CharacterRecruitRequest = remotes:WaitForChild("CharacterRecruitRequest")
local CharacterRecruitResult = remotes:WaitForChild("CharacterRecruitResult")
local ShopPurchaseRequest = remotes:WaitForChild("ShopPurchaseRequest")
local DungeonRequest = remotes:WaitForChild("DungeonRequest")
local DungeonResult = remotes:WaitForChild("DungeonResult")
local DungeonStatus = remotes:WaitForChild("DungeonStatus")
local DuelQueueRequest = remotes:WaitForChild("DuelQueueRequest")
local DuelStatus = remotes:WaitForChild("DuelStatus")
local QuestUpdated = remotes:WaitForChild("QuestUpdated")
local UIMessage = remotes:WaitForChild("UIMessage")
local OpenMenu = remotes:WaitForChild("OpenMenu")
local GetGameState = remotes:WaitForChild("GetGameState")

local PALETTE = {
    Background = Color3.fromRGB(18, 16, 27),
    Panel = Color3.fromRGB(27, 23, 39),
    PanelLight = Color3.fromRGB(42, 35, 57),
    Stroke = Color3.fromRGB(118, 91, 151),
    Purple = Color3.fromRGB(173, 125, 235),
    PurpleDark = Color3.fromRGB(102, 69, 154),
    Text = Color3.fromRGB(244, 238, 250),
    Muted = Color3.fromRGB(185, 173, 201),
    Gold = Color3.fromRGB(255, 205, 115),
    Red = Color3.fromRGB(222, 83, 106),
    Green = Color3.fromRGB(108, 205, 151),
}

local state = nil
local currentPanel = nil
local activeDungeon = false
local queuedForDuel = false

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(parent, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10),
    }, parent)
end

local function addStroke(parent, color, transparency)
    create("UIStroke", {
        Color = color or PALETTE.Stroke,
        Transparency = transparency or 0.25,
        Thickness = 1,
    }, parent)
end

local function makeLabel(parent, text, size, position, textSize, color, bold)
    return create("TextLabel", {
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or PALETTE.Text,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextSize = textSize or 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

local function makeButton(parent, text, size, callback, color)
    local button = create("TextButton", {
        Size = size or UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = color or PALETTE.PanelLight,
        BorderSizePixel = 0,
        AutoButtonColor = true,
        Text = text,
        TextColor3 = PALETTE.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextWrapped = true,
    }, parent)
    addCorner(button, 8)
    addStroke(button, PALETTE.Stroke, 0.55)
    button.Activated:Connect(callback)
    return button
end

local screenGui = create("ScreenGui", {
    Name = "EclipseRPG_HUD",
    ResetOnSpawn = false,
    IgnoreGuiInset = false,
    DisplayOrder = 20,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, player:WaitForChild("PlayerGui"))

local rootScale = create("UIScale", {
    Scale = 1,
}, screenGui)

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local width = camera.ViewportSize.X
    rootScale.Scale = math.clamp(width / 1250, 0.72, 1)
end

updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Main player HUD.
local statusPanel = create("Frame", {
    Name = "PlayerStatus",
    Size = UDim2.fromOffset(310, 154),
    Position = UDim2.fromOffset(18, 18),
    BackgroundColor3 = PALETTE.Background,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
}, screenGui)
addCorner(statusPanel, 14)
addStroke(statusPanel)

makeLabel(statusPanel, "ECLIPSE RPG", UDim2.new(1, -24, 0, 25), UDim2.fromOffset(12, 8), 17, PALETTE.Purple, true)
local levelLabel = makeLabel(statusPanel, "NÍVEL 1", UDim2.new(0.5, -12, 0, 22), UDim2.fromOffset(12, 36), 14, PALETTE.Text, true)
local yenLabel = makeLabel(statusPanel, "¥ 250", UDim2.new(0.5, -12, 0, 22), UDim2.new(0.5, 0, 0, 36), 14, PALETTE.Gold, true)
yenLabel.TextXAlignment = Enum.TextXAlignment.Right

local characterLabel = makeLabel(statusPanel, "Aprendiz do Véu", UDim2.new(1, -24, 0, 19), UDim2.fromOffset(12, 58), 12, PALETTE.Muted, false)

local healthBack = create("Frame", {
    Size = UDim2.new(1, -24, 0, 15),
    Position = UDim2.fromOffset(12, 82),
    BackgroundColor3 = Color3.fromRGB(67, 37, 51),
    BorderSizePixel = 0,
}, statusPanel)
addCorner(healthBack, 8)

local healthFill = create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = PALETTE.Red,
    BorderSizePixel = 0,
}, healthBack)
addCorner(healthFill, 8)

local healthText = create("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "VIDA",
    TextColor3 = PALETTE.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    ZIndex = 2,
}, healthBack)

local xpBack = create("Frame", {
    Size = UDim2.new(1, -24, 0, 12),
    Position = UDim2.fromOffset(12, 105),
    BackgroundColor3 = Color3.fromRGB(48, 40, 64),
    BorderSizePixel = 0,
}, statusPanel)
addCorner(xpBack, 8)

local xpFill = create("Frame", {
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = PALETTE.Purple,
    BorderSizePixel = 0,
}, xpBack)
addCorner(xpFill, 8)

local xpText = makeLabel(statusPanel, "EXP 0 / 100", UDim2.new(1, -24, 0, 17), UDim2.fromOffset(12, 121), 10, PALETTE.Muted, false)

-- Minimap.
local minimapPanel = create("Frame", {
    Name = "Minimap",
    Size = UDim2.fromOffset(190, 190),
    Position = UDim2.new(1, -18, 0, 18),
    AnchorPoint = Vector2.new(1, 0),
    BackgroundColor3 = PALETTE.Background,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
}, screenGui)
addCorner(minimapPanel, 14)
addStroke(minimapPanel)

makeLabel(minimapPanel, "MAPA", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 5), 12, PALETTE.Purple, true)

local mapCanvas = create("Frame", {
    Name = "MapCanvas",
    Size = UDim2.new(1, -20, 1, -38),
    Position = UDim2.fromOffset(10, 29),
    BackgroundColor3 = Color3.fromRGB(48, 55, 58),
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, minimapPanel)
addCorner(mapCanvas, 9)

create("Frame", {
    Size = UDim2.new(0, 12, 1, 0),
    Position = UDim2.new(0.5, -6, 0, 0),
    BackgroundColor3 = Color3.fromRGB(91, 94, 102),
    BorderSizePixel = 0,
}, mapCanvas)

create("Frame", {
    Size = UDim2.new(1, 0, 0, 10),
    Position = UDim2.new(0, 0, 0.5, -5),
    BackgroundColor3 = Color3.fromRGB(91, 94, 102),
    BorderSizePixel = 0,
}, mapCanvas)

local function mapDot(name, position, color, size)
    local dot = create("Frame", {
        Name = name,
        Size = UDim2.fromOffset(size or 8, size or 8),
        Position = position,
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, mapCanvas)
    addCorner(dot, 20)
    return dot
end

mapDot("AcademyMarker", UDim2.fromScale(0.276, 0.229), Color3.fromRGB(255, 211, 140), 7)
mapDot("MarketMarker", UDim2.fromScale(0.724, 0.25), Color3.fromRGB(255, 205, 115), 7)
mapDot("ArchiveMarker", UDim2.fromScale(0.854, 0.374), Color3.fromRGB(150, 190, 255), 7)
mapDot("DungeonMarker", UDim2.fromScale(0.81, 0.77), Color3.fromRGB(186, 123, 255), 9)
mapDot("ArenaMarker", UDim2.fromScale(0.19, 0.78), Color3.fromRGB(255, 110, 130), 9)
local playerMarker = mapDot("PlayerMarker", UDim2.fromScale(0.5, 0.5), Color3.fromRGB(111, 226, 177), 10)

-- Mission tracker.
local missionPanel = create("Frame", {
    Name = "MissionTracker",
    Size = UDim2.fromOffset(285, 82),
    Position = UDim2.new(1, -18, 0, 222),
    AnchorPoint = Vector2.new(1, 0),
    BackgroundColor3 = PALETTE.Background,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
}, screenGui)
addCorner(missionPanel, 12)
addStroke(missionPanel, Color3.fromRGB(111, 86, 144), 0.45)

makeLabel(missionPanel, "MISSÃO PRINCIPAL", UDim2.new(1, -20, 0, 19), UDim2.fromOffset(10, 7), 11, PALETTE.Purple, true)
local missionTitle = makeLabel(missionPanel, "Carregando missão...", UDim2.new(1, -20, 0, 23), UDim2.fromOffset(10, 28), 12, PALETTE.Text, true)
local missionProgress = makeLabel(missionPanel, "0 / 3", UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 54), 10, PALETTE.Muted, false)

-- Ability bar.
local abilityBar = create("ScrollingFrame", {
    Name = "AbilityBar",
    Size = UDim2.new(1, -36, 0, 62),
    Position = UDim2.new(0.5, 0, 1, -139),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.X,
    ClipsDescendants = true,
}, screenGui)

create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 7),
}, abilityBar)

local abilityButtons = {}
for slot = 1, 5 do
    local label = slot == 5 and "ULTIMATE" or (slot .. ": Habilidade")
    local button = makeButton(abilityBar, label, UDim2.fromOffset(118, 54), function()
        AbilityRequest:FireServer(slot)
    end, PALETTE.Panel)
    button.TextSize = 11
    abilityButtons[slot] = button
end

-- Navigation bar.
local navBar = create("ScrollingFrame", {
    Name = "Navigation",
    Size = UDim2.new(1, -36, 0, 48),
    Position = UDim2.new(0, 18, 1, -66),
    BackgroundColor3 = PALETTE.Background,
    BackgroundTransparency = 0.06,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.X,
}, screenGui)
addCorner(navBar, 12)
addStroke(navBar)

create("UIPadding", {
    PaddingLeft = UDim.new(0, 7),
    PaddingRight = UDim.new(0, 7),
    PaddingTop = UDim.new(0, 6),
    PaddingBottom = UDim.new(0, 6),
}, navBar)

create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 7),
}, navBar)

-- Main modal panel.
local modal = create("Frame", {
    Name = "MenuPanel",
    Size = UDim2.fromOffset(470, 440),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = PALETTE.Background,
    BorderSizePixel = 0,
    Visible = false,
}, screenGui)
addCorner(modal, 15)
addStroke(modal, PALETTE.Purple, 0.2)

local modalTitle = makeLabel(modal, "MENU", UDim2.new(1, -70, 0, 34), UDim2.fromOffset(18, 10), 18, PALETTE.Purple, true)
local closeButton = makeButton(modal, "X", UDim2.fromOffset(34, 30), function()
    modal.Visible = false
    currentPanel = nil
end, Color3.fromRGB(89, 44, 62))
closeButton.Position = UDim2.new(1, -48, 0, 10)
closeButton.Size = UDim2.fromOffset(34, 30)

local modalContent = create("ScrollingFrame", {
    Name = "Content",
    Size = UDim2.new(1, -28, 1, -60),
    Position = UDim2.fromOffset(14, 51),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, modal)

create("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, modalContent)

create("UIPadding", {
    PaddingBottom = UDim.new(0, 8),
}, modalContent)

-- Toast notifications.
local toast = create("TextLabel", {
    Name = "Toast",
    Size = UDim2.fromOffset(430, 44),
    Position = UDim2.new(0.5, 0, 0, 20),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = PALETTE.Panel,
    BackgroundTransparency = 0.05,
    BorderSizePixel = 0,
    Text = "",
    TextColor3 = PALETTE.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextWrapped = true,
    Visible = false,
    ZIndex = 30,
}, screenGui)
addCorner(toast, 10)
addStroke(toast, PALETTE.Purple, 0.2)

local toastId = 0
local function showToast(message, kind)
    toastId += 1
    local thisToast = toastId
    toast.Text = tostring(message or "")
    toast.BackgroundColor3 = kind == "Error" and Color3.fromRGB(93, 34, 51)
        or kind == "Success" and Color3.fromRGB(35, 83, 69)
        or PALETTE.Panel
    toast.Visible = true
    toast.TextTransparency = 0

    task.delay(3.2, function()
        if toastId == thisToast then
            local tween = TweenService:Create(toast, TweenInfo.new(0.25), {
                TextTransparency = 1,
                BackgroundTransparency = 1,
            })
            tween:Play()
            tween.Completed:Wait()
            if toastId == thisToast then
                toast.Visible = false
                toast.BackgroundTransparency = 0.05
            end
        end
    end)
end

local function clearModalRows()
    for _, child in ipairs(modalContent:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function addModalLabel(text, color, height)
    local label = create("TextLabel", {
        Size = UDim2.new(1, -4, 0, height or 36),
        BackgroundColor3 = PALETTE.Panel,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = color or PALETTE.Text,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y,
    }, modalContent)
    label.TextXAlignment = Enum.TextXAlignment.Left
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 7),
    }, label)
    addCorner(label, 8)
    return label
end

local function addModalButton(text, callback, color)
    local button = makeButton(modalContent, text, UDim2.new(1, -4, 0, 42), callback, color)
    return button
end

local function requestState()
    local success, result = pcall(function()
        return GetGameState:InvokeServer()
    end)

    if success and type(result) == "table" then
        state = result
    end
    return state
end

local function requiredExperience(level)
    return math.floor(100 * (1.22 ^ math.max(0, level - 1)))
end

local function updateHud(data)
    if type(data) ~= "table" then
        return
    end

    levelLabel.Text = "NÍVEL " .. tostring(data.Level or 1)
    yenLabel.Text = "¥ " .. tostring(data.Yen or 0)

    local level = tonumber(data.Level) or 1
    local experience = tonumber(data.Experience) or 0
    local required = requiredExperience(level)
    xpText.Text = ("EXP %d / %d"):format(experience, required)

    TweenService:Create(xpFill, TweenInfo.new(0.2), {
        Size = UDim2.fromScale(math.clamp(experience / math.max(1, required), 0, 1), 1),
    }):Play()
end

local function updateCharacterHud()
    if not state or not state.EquippedCharacter then
        return
    end

    characterLabel.Text = state.EquippedCharacter.DisplayName or "Aprendiz Jujutsu"
    for slot = 1, 4 do
        local skill = state.EquippedCharacter.Skills and state.EquippedCharacter.Skills[slot]
        abilityButtons[slot].Text = skill and (slot .. "  " .. skill.Name) or (slot .. "  Habilidade")
    end

    local ultimate = state.EquippedCharacter.Ultimate
    abilityButtons[5].Text = ultimate and ("5  " .. ultimate.Name) or "5  ULTIMATE"
    abilityButtons[5].BackgroundColor3 = Color3.fromRGB(91, 65, 115)
end

local function updateMissionHud()
    local quest = state and state.Quest and state.Quest.Active
    if not quest then
        missionTitle.Text = "Carregando missão..."
        missionProgress.Text = ""
        return
    end

    missionTitle.Text = quest.Title
    missionProgress.Text = ("%d / %d  •  %s"):format(quest.Progress or 0, quest.Target or 1, quest.Description or "")
end

local function updateState()
    if not state then
        requestState()
    end
    if not state then
        return
    end

    updateHud(state.Data)
    updateCharacterHud()
    updateMissionHud()
end

local function buildDungeonsPanel()
    if not state then
        requestState()
    end

    addModalLabel(
        "CAMPANHA PRINCIPAL • Cada capítulo libera a próxima área. A entrada exige proximidade do portal roxo.",
        PALETTE.Muted,
        48
    )

    for _, dungeon in ipairs((state and state.Dungeons) or {}) do
        addModalLabel(
            dungeon.DisplayName .. "  •  " .. dungeon.Arc .. "  •  Nível " .. tostring(dungeon.RequiredLevel),
            PALETTE.Purple,
            34
        )
        addModalLabel(dungeon.Description or "", PALETTE.Muted, 42)
        addModalLabel(
            ("Recompensa base: %d EXP • ¥%d"):format(dungeon.RewardExperience or 0, dungeon.RewardYen or 0),
            PALETTE.Gold,
            26
        )

        local dropLines = {}
        local materialNames = {
            ["FragmentoDeVéu"] = "Fragmento do Véu",
            NucleoPrismatico = "Núcleo Prismático",
            SeloAntigo = "Selo Antigo",
            ReliquiaEclipse = "Relíquia do Eclipse",
        }
        for _, drop in ipairs(dungeon.Drops or {}) do
            local normalAmount = drop.Amounts and drop.Amounts.Normal or 0
            table.insert(dropLines, ("%s x%d"):format(materialNames[drop.Id] or drop.Id, normalAmount))
        end
        if #dropLines > 0 then
            addModalLabel(
                "Materiais garantidos por conclusão (quantidade maior nas dificuldades altas): "
                    .. table.concat(dropLines, "  |  "),
                PALETTE.Muted,
                42
            )
        end

        if not dungeon.Unlocked then
            addModalLabel(
                "BLOQUEADA • Conclua a missão principal anterior para liberar este capítulo.",
                PALETTE.Red,
                34
            )
        else
            addModalLabel("DIFICULDADE", PALETTE.Text, 24)
            for _, difficulty in ipairs(dungeon.Difficulties or {}) do
                local requirement = difficulty.RequiredLevel or 1
                local reward = difficulty.RewardMultiplier or 1
                local buttonText = ("%s • Nível %d • Recompensa x%.2f"):format(
                    difficulty.DisplayName,
                    requirement,
                    reward
                )

                addModalButton(buttonText, function()
                    if (state.Data and (state.Data.Level or 1) < requirement) then
                        showToast(("Você precisa do nível %d para essa dificuldade."):format(requirement), "Warning")
                        return
                    end
                    DungeonRequest:FireServer(dungeon.Id, difficulty.Id)
                    modal.Visible = false
                end, PALETTE.PanelLight)
            end
        end
    end
end

local function buildCharactersPanel()
    if not state then
        requestState()
    end

    local equipped = state and state.EquippedCharacter
    if equipped then
        addModalLabel("Equipado: " .. equipped.DisplayName .. " (" .. equipped.Rarity .. ")", PALETTE.Gold, 34)
        for _, skill in ipairs(equipped.Skills or {}) do
            addModalLabel(skill.Slot .. ". " .. skill.Name .. "  •  " .. skill.Cooldown .. "s", PALETTE.Muted, 28)
        end
        if equipped.Ultimate then
            addModalLabel(
                "ULTIMATE • " .. equipped.Ultimate.Name .. "  •  " .. equipped.Ultimate.Cooldown .. "s de recarga",
                PALETTE.Gold,
                34
            )
        end
    end

    addModalLabel("SEUS PERSONAGENS", PALETTE.Purple, 28)
    for _, character in ipairs((state and state.Characters) or {}) do
        local status = character.Equipped and " • EQUIPADO" or ""
        addModalButton(character.DisplayName .. " • " .. character.Rarity .. status, function()
            CharacterEquipRequest:FireServer(character.Id)
            task.delay(0.3, function()
                requestState()
                updateState()
                if currentPanel == "Characters" then
                    clearModalRows()
                    buildCharactersPanel()
                end
            end)
        end, character.Equipped and Color3.fromRGB(68, 53, 91) or PALETTE.PanelLight)
    end
end

local function buildRecruitmentPanel()
    if not state then
        requestState()
    end

    local recruitment = state and state.Recruitment
    if not recruitment then
        addModalLabel("Catálogo de recrutamento indisponível.", PALETTE.Muted)
        return
    end

    addModalLabel("Escolha exatamente qual personagem deseja recrutar. O preço é fixo e aparece antes da compra.", PALETTE.Muted, 50)
    addModalLabel("RECRUTAMENTO COM YENS • SEM SORTEIO", PALETTE.Purple, 30)

    for _, offer in ipairs(recruitment.Offers or {}) do
        local status = offer.Owned and " • JÁ POSSUI" or (" • ¥" .. tostring(offer.Price))
        addModalLabel(offer.DisplayName .. " • " .. offer.Rarity, PALETTE.Gold, 24)
        addModalLabel(offer.Description or "", PALETTE.Muted, 38)
        addModalButton(offer.DisplayName .. status, function()
            if not offer.Owned then
                CharacterRecruitRequest:FireServer(offer.Id)
            end
        end, offer.Owned and Color3.fromRGB(46, 71, 60) or PALETTE.PanelLight)
    end

    addModalLabel("Cada compra entrega o personagem exibido. Nenhuma recompensa é aleatória e nenhum Robux é necessário.", PALETTE.Green, 44)
end

local function buildInventoryPanel()
    if not state then
        requestState()
    end

    addModalLabel("MATERIAIS E RECURSOS", PALETTE.Purple, 30)

    local inventory = state and state.Inventory or {}
    local keys = {}
    for itemId in pairs(inventory) do
        table.insert(keys, itemId)
    end
    table.sort(keys)

    if #keys == 0 then
        addModalLabel("Seu inventário ainda está vazio. Complete dungeons para obter materiais.", PALETTE.Muted, 46)
        return
    end

    local itemNames = {
        ["FragmentoDeVéu"] = "Fragmento do Véu",
        NucleoPrismatico = "Núcleo Prismático",
        SeloAntigo = "Selo Antigo",
    }

    for _, itemId in ipairs(keys) do
        addModalLabel((itemNames[itemId] or itemId) .. "  •  x" .. tostring(inventory[itemId]), PALETTE.Text, 32)
    end
end

local function buildShopPanel()
    if not state then
        requestState()
    end

    local shop = state and state.Shop
    if not shop then
        addModalLabel("Loja indisponível.", PALETTE.Muted)
        return
    end

    addModalLabel("LOJA ROTATIVA • O estoque muda diariamente.", PALETTE.Purple, 32)
    if shop.RefreshAt then
        local remaining = math.max(0, shop.RefreshAt - os.time())
        local hours = math.floor(remaining / 3600)
        local minutes = math.floor((remaining % 3600) / 60)
        local seconds = remaining % 60
        addModalLabel(("Próxima rotação em %02d:%02d:%02d"):format(hours, minutes, seconds), PALETTE.Muted, 26)
    end
    for _, item in ipairs(shop.RotationItems or {}) do
        local status = item.Owned and " • JÁ POSSUI" or (" • ¥" .. item.Price)
        addModalButton(item.DisplayName .. " • " .. item.Rarity .. status, function()
            if not item.Owned then
                ShopPurchaseRequest:FireServer(item.Id)
                task.delay(0.3, function()
                    requestState()
                    updateState()
                    if currentPanel == "Shop" then
                        clearModalRows()
                        buildShopPanel()
                    end
                end)
            end
        end, item.Owned and Color3.fromRGB(46, 71, 60) or PALETTE.PanelLight)
    end

    addModalLabel("PERSONAGENS PERMANENTES • ROBUX", PALETTE.Gold, 32)
    for _, pass in ipairs(shop.PermanentPasses or {}) do
        local suffix
        if pass.Owned then
            suffix = " • POSSUÍDO"
        elseif pass.Configured then
            suffix = " • ABRIR COMPRA"
        else
            suffix = " • ID AINDA NÃO CONFIGURADO"
        end

        addModalButton(pass.DisplayName .. suffix, function()
            if pass.Owned then
                return
            end

            if not pass.Configured or pass.Id <= 0 then
                showToast("Esse Game Pass ainda precisa ser criado no Creator Dashboard e configurado no ShopConfig.", "Warning")
                return
            end

            MarketplaceService:PromptGamePassPurchase(player, pass.Id)
        end, pass.Owned and Color3.fromRGB(46, 71, 60) or PALETTE.PanelLight)
    end

    addModalLabel("Itens permanentes são compras diretas. Nenhum item aleatório é vendido por Robux.", PALETTE.Green, 42)
end

local function buildQuestsPanel()
    if not state then
        requestState()
    end

    local quest = state and state.Quest
    local active = quest and quest.Active
    if not active then
        addModalLabel("Missões ainda estão carregando.", PALETTE.Muted)
        return
    end

    addModalLabel("CAMPANHA PRINCIPAL", PALETTE.Purple, 30)
    addModalLabel(active.Title, PALETTE.Gold, 36)
    addModalLabel(active.Description, PALETTE.Text, 54)
    addModalLabel(("Progresso: %d / %d"):format(active.Progress or 0, active.Target or 1), PALETTE.Muted, 30)

    if active.RewardYen then
        addModalLabel(("Recompensa: ¥%d e %d EXP"):format(active.RewardYen, active.RewardExperience), PALETTE.Green, 32)
    end

    addModalLabel(
        ("Missões concluídas: %d / %d"):format(quest.CompletedCount or 0, quest.Total or 0),
        PALETTE.Muted,
        30
    )
end

local function buildPvPPanel()
    local data = state and state.Data or {}
    addModalLabel("Duelo 1v1 • A fila pareia dois jogadores. A arena só permite combate entre participantes da mesma partida.", PALETTE.Muted, 58)
    addModalLabel(
        ("Rating: %d  •  Vitórias: %d  •  Derrotas: %d"):format(
            data.PvPRating or 1000,
            data.PvPWins or 0,
            data.PvPLosses or 0
        ),
        PALETTE.Gold,
        34
    )
    addModalButton(queuedForDuel and "SAIR DA FILA 1v1" or "ENTRAR NA FILA 1v1", function()
        DuelQueueRequest:FireServer()
    end, PALETTE.PurpleDark)
    addModalLabel("Vitórias aumentam o rating; derrotas reduzem um pouco. Duelos são opcionais.", PALETTE.Green, 48)
end

local panelBuilders = {
    Dungeons = buildDungeonsPanel,
    Characters = buildCharactersPanel,
    Recruitment = buildRecruitmentPanel,
    Inventory = buildInventoryPanel,
    Shop = buildShopPanel,
    Quests = buildQuestsPanel,
    PvP = buildPvPPanel,
}

local function openPanel(panelName)
    currentPanel = panelName
    modalTitle.Text = panelName == "PvP" and "ARENA PvP" or string.upper(panelName)
    modal.Visible = true
    requestState()
    updateState()
    clearModalRows()

    local builder = panelBuilders[panelName]
    if builder then
        builder()
    end
end

OpenMenu.OnClientEvent:Connect(function(panelName)
    if type(panelName) == "string" and panelBuilders[panelName] then
        openPanel(panelName)
    end
end)

local navItems = {
    { "Dungeons", "DUNGEONS" },
    { "Characters", "PERSONAGENS" },
    { "Recruitment", "RECRUTAR" },
    { "Inventory", "INVENTÁRIO" },
    { "Shop", "LOJA" },
    { "Quests", "MISSÕES" },
    { "PvP", "PvP 1v1" },
}

for _, item in ipairs(navItems) do
    makeButton(navBar, item[2], UDim2.fromOffset(100, 34), function()
        openPanel(item[1])
    end, PALETTE.PanelLight)
end

-- Basic attack and keyboard ability shortcuts.
local function onBasicAttack(_, inputState)
    if inputState == Enum.UserInputState.Begin then
        AttackRequest:FireServer()
    end
    return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction(
    "EclipseBasicAttack",
    onBasicAttack,
    true,
    Enum.KeyCode.F,
    Enum.UserInputType.MouseButton1
)
ContextActionService:SetTitle("EclipseBasicAttack", "ATACAR")
ContextActionService:SetPosition("EclipseBasicAttack", UDim2.fromScale(0.83, 0.83))

local abilityKeys = {
    Enum.KeyCode.One,
    Enum.KeyCode.Two,
    Enum.KeyCode.Three,
    Enum.KeyCode.Four,
    Enum.KeyCode.Five,
}

for slot = 1, 5 do
    ContextActionService:BindAction("EclipseAbility" .. slot, function(_, inputState)
        if inputState == Enum.UserInputState.Begin then
            AbilityRequest:FireServer(slot)
        end
        return Enum.ContextActionResult.Sink
    end, false, abilityKeys[slot])
end

-- Character health tracking.
local function bindCharacter(character)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then
        return
    end

    local function updateHealth()
        local ratio = humanoid.MaxHealth > 0 and humanoid.Health / humanoid.MaxHealth or 0
        TweenService:Create(healthFill, TweenInfo.new(0.12), {
            Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1),
        }):Play()
        healthText.Text = ("VIDA %d / %d"):format(math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))
    end

    humanoid.HealthChanged:Connect(updateHealth)
    humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
    updateHealth()
end

player.CharacterAdded:Connect(bindCharacter)
if player.Character then
    task.spawn(bindCharacter, player.Character)
end

-- Minimap position updates; map bounds match the server-generated hub.
local minimapAccumulator = 0
RunService.Heartbeat:Connect(function(deltaTime)
    minimapAccumulator += deltaTime
    if minimapAccumulator < 0.15 then
        return
    end
    minimapAccumulator = 0

    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local x = math.clamp((root.Position.X + 250) / 500, 0.03, 0.97)
    local y = math.clamp((root.Position.Z + 190) / 380, 0.03, 0.97)
    playerMarker.Position = UDim2.fromScale(x, y)
end)

PlayerDataUpdated.OnClientEvent:Connect(function(data)
    if state then
        state.Data = data
    end
    updateHud(data)
end)

CharacterChanged.OnClientEvent:Connect(function()
    requestState()
    updateState()
    showToast("Personagem equipado.", "Success")
end)

CharacterRecruitResult.OnClientEvent:Connect(function(result)
    showToast(result.Message or "Recrutamento atualizado.", result.Success and "Success" or "Warning")
    requestState()
    updateState()
    if currentPanel == "Recruitment" then
        clearModalRows()
        buildRecruitmentPanel()
    elseif currentPanel == "Characters" then
        clearModalRows()
        buildCharactersPanel()
    end
end)

DungeonStatus.OnClientEvent:Connect(function(result)
    activeDungeon = result.Active == true
    if activeDungeon then
        showToast((result.Label or "Dungeon") .. " • " .. (result.DungeonName or ""), "Info")
    end
end)

DungeonResult.OnClientEvent:Connect(function(result)
    local dropText = ""
    for _, drop in ipairs(result.Drops or {}) do
        dropText ..= (" • %s x%d"):format(drop.Id, drop.Amount)
    end
    showToast(
        ("Dungeon concluída! +%d EXP • +¥%d%s"):format(result.Experience or 0, result.Yen or 0, dropText),
        "Success"
    )
    requestState()
    updateState()
end)

DuelStatus.OnClientEvent:Connect(function(result)
    queuedForDuel = result.Queued == true
    if result.Active then
        showToast("Duelo iniciado contra " .. tostring(result.Opponent), "Success")
    elseif result.Queued then
        showToast("Você entrou na fila PvP.", "Info")
    elseif result.Winner then
        showToast("Duelo finalizado. Vencedor: " .. tostring(result.Winner), "Info")
    else
        showToast("Status da fila PvP atualizado.", "Info")
    end

    if currentPanel == "PvP" then
        clearModalRows()
        buildPvPPanel()
    end
end)

QuestUpdated.OnClientEvent:Connect(function(_, message)
    if message then
        showToast(message, "Success")
    end
    requestState()
    updateState()
end)

UIMessage.OnClientEvent:Connect(function(payload)
    if type(payload) == "table" then
        showToast(payload.Message, payload.Kind)
    end
end)

AbilityResult.OnClientEvent:Connect(function(result)
    if result and result.HitCount and result.HitCount > 0 then
        showToast(result.Name .. " • " .. result.HitCount .. " alvo(s)", "Info")
    end
end)

task.spawn(function()
    for _ = 1, 10 do
        if requestState() then
            updateState()
            break
        end
        task.wait(1)
    end
end)

print("[EclipseRPG] HUD, minimap, menus and combat inputs loaded.")
