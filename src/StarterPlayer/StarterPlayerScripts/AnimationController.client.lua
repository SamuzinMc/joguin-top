local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local combatFeedback = remotes:WaitForChild("CombatFeedback")
local AnimationConfig = require(ReplicatedStorage.Shared.Config.AnimationConfig)

local currentTween
local swingBusy = false
local animationTracks = {}

local PROCEDURAL_POSES = {
    Basic = CFrame.Angles(math.rad(-42), math.rad(8), math.rad(62)),
    [1] = CFrame.Angles(math.rad(-48), math.rad(0), math.rad(78)),
    [2] = CFrame.Angles(math.rad(-70), math.rad(-12), math.rad(18)),
    [3] = CFrame.Angles(math.rad(-28), math.rad(25), math.rad(112)),
    [4] = CFrame.Angles(math.rad(-88), math.rad(5), math.rad(38)),
    [5] = CFrame.Angles(math.rad(-112), math.rad(-8), math.rad(95)),
}

local function getAnimationId(style, slot)
    local characterId = player:GetAttribute("EquippedCharacter") or "Starter"
    local characterConfig = AnimationConfig.Characters[characterId] or AnimationConfig.Default

    if style == "Basic" then
        return characterConfig.BasicAttack or AnimationConfig.Default.BasicAttack
    end

    if style == "Ultimate" then
        return characterConfig.Ultimate or AnimationConfig.Default.Ultimate
    end

    local abilities = characterConfig.Abilities or AnimationConfig.Default.Abilities
    return abilities[slot] or AnimationConfig.Default.Abilities[slot]
end

local function playConfiguredAnimation(animationId)
    if type(animationId) ~= "number" or animationId <= 0 then
        return false
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return false
    end

    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end

    local key = tostring(animationId)
    local track = animationTracks[key]
    if not track then
        local animation = Instance.new("Animation")
        animation.AnimationId = "rbxassetid://" .. key

        local success, result = pcall(function()
            return animator:LoadAnimation(animation)
        end)
        if not success or not result then
            warn("[AnimationController] Could not load animation " .. key .. ": " .. tostring(result))
            animation:Destroy()
            return false
        end

        track = result
        animationTracks[key] = track
    end

    track:Play(0.08, 1, 1)
    return true
end

local function playProceduralSwing(slot)
    if swingBusy then
        return
    end

    local character = player.Character
    if not character then
        return
    end

    local shoulder = character:FindFirstChild("RightShoulder", true)
        or character:FindFirstChild("Right Shoulder", true)
    if not shoulder or not shoulder:IsA("Motor6D") then
        return
    end

    swingBusy = true
    local originalC0 = shoulder.C0
    local pose = PROCEDURAL_POSES[slot] or PROCEDURAL_POSES.Basic

    if currentTween then
        currentTween:Cancel()
        currentTween = nil
    end

    local windup = TweenService:Create(
        shoulder,
        TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { C0 = originalC0 * pose }
    )
    currentTween = windup
    windup:Play()
    windup.Completed:Wait()

    local recover = TweenService:Create(
        shoulder,
        TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { C0 = originalC0 }
    )
    currentTween = recover
    recover:Play()
    recover.Completed:Wait()

    if shoulder.Parent then
        shoulder.C0 = originalC0
    end

    currentTween = nil
    swingBusy = false
end

combatFeedback.OnClientEvent:Connect(function(payload)
    if type(payload) ~= "table" then
        return
    end

    local style = payload.Style == "Ultimate" and "Ultimate"
        or payload.Style == "Ability" and "Ability"
        or "Basic"
    local slot = style == "Ultimate" and 5
        or style == "Ability" and math.clamp(math.floor(tonumber(payload.Slot) or 1), 1, 4)
        or nil
    local animationId = getAnimationId(style, slot)

    if not playConfiguredAnimation(animationId) then
        task.spawn(playProceduralSwing, slot or "Basic")
    end

    local camera = workspace.CurrentCamera
    if camera then
        local baseFov = camera.FieldOfView
        local pulse = TweenService:Create(
            camera,
            TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { FieldOfView = math.min(baseFov + 2, 82) }
        )
        pulse:Play()
        pulse.Completed:Connect(function()
            if workspace.CurrentCamera == camera then
                TweenService:Create(
                    camera,
                    TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { FieldOfView = baseFov }
                ):Play()
            end
        end)
    end
end)

player.CharacterAdded:Connect(function()
    if currentTween then
        currentTween:Cancel()
        currentTween = nil
    end
    swingBusy = false
    table.clear(animationTracks)
end)

print("[EclipseRPG] Procedural character swing animations loaded.")
