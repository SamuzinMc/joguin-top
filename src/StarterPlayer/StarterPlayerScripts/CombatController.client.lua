local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local attackRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("AttackRequest")

local ACTION_NAME = "JujutsuBasicAttack"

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

ContextActionService:SetTitle(ACTION_NAME, "Ataque")
ContextActionService:SetPosition(ACTION_NAME, UDim2.fromScale(0.82, 0.72))
