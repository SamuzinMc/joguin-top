local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local attackRemote = remotes:WaitForChild("AttackRequest")
local dataUpdatedRemote = remotes:WaitForChild("PlayerDataUpdated")
local getPlayerData = remotes:WaitForChild("GetPlayerData")

local ACTION_NAME = "JujutsuBasicAttack"
local currentData = {
    Level = 1,
    Experience = 0,
    Yen = 0,
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local screenGui = create("ScreenGui", {
    Name = "JujutsuRPG_HUD",
    ResetOnSpawn = false,
    IgnoreGuiInset = false,
}, player:WaitForChild("PlayerGui"))

local panel = create("Frame", {
    Name = "PlayerPanel",
    Size = UDim2.fromOffset(310, 126),
    Position = UDim2.fromOffset(20, 20),
    BackgroundColor3 = Color3.fromRGB(19, 18, 29),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
}, screenGui)
create("UICorner", { CornerRadius = UDim.new(0, 12) }, panel)
create("UIStroke", { Color = Color3.fromRGB(120, 87, 160), Transparency = 0.25, Thickness = 1.5 }, panel)

local title = create("TextLabel", {
    Name = "Title",
    Size = UDim2.new(1, -24, 0, 25),
    Position = UDim2.fromOffset(12, 8),
    BackgroundTransparency = 1,
    Text = "JUJUTSU RPG",
    TextColor3 = Color3.fromRGB(218, 190, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local levelLabel = create("TextLabel", {
    Name = "Level",
    Size = UDim2.new(0.5, -12, 0, 22),
    Position = UDim2.fromOffset(12, 38),
    BackgroundTransparency = 1,
    Text = "NÍVEL 1",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local yenLabel = create("TextLabel", {
    Name = "Yen",
    Size = UDim2.new(0.5, -12, 0, 22),
    Position = UDim2.new(0.5, 0, 0, 38),
    BackgroundTransparency = 1,
    Text = "¥ 0",
    TextColor3 = Color3.fromRGB(255, 213, 125),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Right,
}, panel)

local healthBack = create("Frame", {
    Name = "HealthBack",
    Size = UDim2.new(1, -24, 0, 15),
    Position = UDim2.fromOffset(12, 68),
    BackgroundColor3 = Color3.fromRGB(65, 38, 48),
    BorderSizePixel = 0,
}, panel)
create("UICorner", { CornerRadius = UDim.new(1, 0) }, healthBack)

local healthFill = create("Frame", {
    Name = "HealthFill",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(222, 76, 100),
    BorderSizePixel = 0,
}, healthBack)
create("UICorner", { CornerRadius = UDim.new(1, 0) }, healthFill)

local healthText = create("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "VIDA",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    ZIndex = 2,
}, healthBack)

local xpBack = create("Frame", {
    Name = "ExperienceBack",
    Size = UDim2.new(1, -24, 0, 12),
    Position = UDim2.fromOffset(12, 94),
    BackgroundColor3 = Color3.fromRGB(47, 42, 64),
    BorderSizePixel = 0,
}, panel)
create("UICorner", { CornerRadius = UDim.new(1, 0) }, xpBack)

local xpFill = create("Frame", {
    Name = "ExperienceFill",
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = Color3.fromRGB(148, 105, 230),
    BorderSizePixel = 0,
}, xpBack)
create("UICorner", { CornerRadius = UDim.new(1, 0) }, xpFill)

local xpText = create("TextLabel", {
    Name = "ExperienceText",
    Size = UDim2.new(1, -24, 0, 15),
    Position = UDim2.fromOffset(12, 108),
    BackgroundTransparency = 1,
    Text = "EXP 0 / 100",
    TextColor3 = Color3.fromRGB(204, 190, 225),
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, panel)

local function requiredExperience(level)
    return math.floor(100 * (1.22 ^ math.max(0, level - 1)))
end

local function updateHud(data)
    if type(data) ~= "table" then
        return
    end

    currentData.Level = tonumber(data.Level) or currentData.Level
    currentData.Experience = tonumber(data.Experience) or currentData.Experience
    currentData.Yen = tonumber(data.Yen) or currentData.Yen

    local required = requiredExperience(currentData.Level)
    levelLabel.Text = "NÍVEL " .. tostring(currentData.Level)
    yenLabel.Text = "¥ " .. tostring(currentData.Yen)
    xpText.Text = ("EXP %d / %d"):format(currentData.Experience, required)
    xpFill.Size = UDim2.fromScale(math.clamp(currentData.Experience / math.max(1, required), 0, 1), 1)
end

local function bindCharacter(character)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then
        return
    end

    local function updateHealth()
        local ratio = humanoid.MaxHealth > 0 and humanoid.Health / humanoid.MaxHealth or 0
        healthFill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
        healthText.Text = ("VIDA %d / %d"):format(math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))
    end

    humanoid.HealthChanged:Connect(updateHealth)
    updateHealth()
end

local function onAttack(_, inputState)
    if inputState == Enum.UserInputState.Begin then
        attackRemote:FireServer()
    end
    return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction(
    ACTION_NAME,
    onAttack,
    true,
    Enum.KeyCode.F,
    Enum.UserInputType.MouseButton1
)
ContextActionService:SetTitle(ACTION_NAME, "ATACAR")
ContextActionService:SetPosition(ACTION_NAME, UDim2.fromScale(0.82, 0.72))

dataUpdatedRemote.OnClientEvent:Connect(updateHud)

player.CharacterAdded:Connect(bindCharacter)
if player.Character then
    task.spawn(bindCharacter, player.Character)
end

local success, data = pcall(function()
    return getPlayerData:InvokeServer()
end)
if success and data then
    updateHud(data)
end

print("[JujutsuRPG] HUD and combat controls loaded.")
