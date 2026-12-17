local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DomainConfig = require(ReplicatedStorage.Shared.Config.DomainConfig)

local DomainService = {}
local activeDomains = {} -- [player] = domainState
local PvPService
local remotes

local function getRoot(character)
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid(character)
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function createDomainVisual(position, radius, color, expandTime)
	local folder = Instance.new("Folder")
	folder.Name = "EclipseDomain"
	folder.Parent = workspace

	-- Floor ring
	local ring = Instance.new("Part")
	ring.Name = "DomainRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(1.2, 2, 2)
	ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanTouch = false
	ring.CanQuery = false
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.35
	ring.Parent = folder

	-- Dome-ish volume (ball, semi transparent)
	local dome = Instance.new("Part")
	dome.Name = "DomainVolume"
	dome.Shape = Enum.PartType.Ball
	dome.Size = Vector3.new(4, 4, 4)
	dome.CFrame = CFrame.new(position + Vector3.new(0, radius * 0.15, 0))
	dome.Anchored = true
	dome.CanCollide = false
	dome.CanTouch = false
	dome.CanQuery = false
	dome.Material = Enum.Material.ForceField
	dome.Color = color
	dome.Transparency = 0.72
	dome.Parent = folder

	local targetRing = Vector3.new(1.2, radius * 2, radius * 2)
	local targetDome = Vector3.new(radius * 2, radius * 1.4, radius * 2)

	TweenService:Create(ring, TweenInfo.new(expandTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = targetRing,
	}):Play()
	TweenService:Create(dome, TweenInfo.new(expandTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = targetDome,
		Transparency = 0.82,
	}):Play()

	return folder, ring, dome
end

local function fadeAndDestroy(folder, duration)
	if not folder or not folder.Parent then
		return
	end

	for _, part in ipairs(folder:GetChildren()) do
		if part:IsA("BasePart") then
			TweenService:Create(part, TweenInfo.new(duration), {
				Transparency = 1,
				Size = part.Size * 0.2,
			}):Play()
		end
	end
	Debris:AddItem(folder, duration + 0.1)
end

local function restoreHumanoidSpeed(humanoid, originalWalk, originalJump)
	if humanoid and humanoid.Parent then
		humanoid.WalkSpeed = originalWalk
		humanoid.JumpPower = originalJump
		humanoid:SetAttribute("EclipseDomainSlow", nil)
	end
end

function DomainService:Init(remoteTable, pvpService)
	remotes = remoteTable
	PvPService = pvpService

	Players.PlayerRemoving:Connect(function(player)
		self:EndDomain(player)
	end)
end

function DomainService:IsActive(player)
	return activeDomains[player] ~= nil
end

function DomainService:EndDomain(player)
	local state = activeDomains[player]
	if not state then
		return
	end

	activeDomains[player] = nil

	if state.connection then
		state.connection:Disconnect()
		state.connection = nil
	end

	-- restore owner speed
	if state.ownerHumanoid and state.ownerOriginalWalk then
		restoreHumanoidSpeed(state.ownerHumanoid, state.ownerOriginalWalk, state.ownerOriginalJump)
	end

	-- restore slowed enemies
	if state.slowed then
		for humanoid, data in pairs(state.slowed) do
			restoreHumanoidSpeed(humanoid, data.Walk, data.Jump)
		end
	end

	fadeAndDestroy(state.folder, 0.4)

	if remotes and remotes.CombatFeedback then
		remotes.CombatFeedback:FireClient(player, {
			Style = "DomainEnd",
			Name = state.name,
		})
	end
end

function DomainService:OpenDomain(player, characterId)
	local domainDef = DomainConfig.Get(characterId)
	if not domainDef then
		return false
	end

	-- replace existing domain
	if activeDomains[player] then
		self:EndDomain(player)
	end

	local character = player.Character
	local root = getRoot(character)
	local humanoid = getHumanoid(character)
	if not root or not humanoid or humanoid.Health <= 0 then
		return false
	end

	local center = root.Position
	local folder, ring, dome = createDomainVisual(center, domainDef.Radius, domainDef.Color, domainDef.ExpandTime)

	local ownerOriginalWalk = humanoid.WalkSpeed
	local ownerOriginalJump = humanoid.JumpPower
	humanoid.WalkSpeed = ownerOriginalWalk * (domainDef.OwnerSpeedBonus or 1.1)

	local state = {
		name = domainDef.Name,
		center = center,
		radius = domainDef.Radius,
		tickDamage = domainDef.TickDamage,
		tickInterval = domainDef.TickInterval,
		slowFactor = domainDef.SlowFactor,
		color = domainDef.Color,
		folder = folder,
		ring = ring,
		dome = dome,
		ownerHumanoid = humanoid,
		ownerOriginalWalk = ownerOriginalWalk,
		ownerOriginalJump = ownerOriginalJump,
		slowed = {},
		lastTick = os.clock(),
		endsAt = os.clock() + domainDef.Duration,
		connection = nil,
	}

	activeDomains[player] = state

	if remotes and remotes.CombatFeedback then
		remotes.CombatFeedback:FireClient(player, {
			Style = "DomainStart",
			Name = domainDef.Name,
			Duration = domainDef.Duration,
			Radius = domainDef.Radius,
		})
	end

	state.connection = RunService.Heartbeat:Connect(function()
		local current = activeDomains[player]
		if not current then
			return
		end

		local now = os.clock()
		if now >= current.endsAt then
			self:EndDomain(player)
			return
		end

		-- keep center roughly with player (soft follow)
		local ownerRoot = getRoot(player.Character)
		if ownerRoot then
			current.center = ownerRoot.Position
			if current.ring and current.ring.Parent then
				current.ring.CFrame = CFrame.new(current.center) * CFrame.Angles(0, 0, math.rad(90))
			end
			if current.dome and current.dome.Parent then
				current.dome.CFrame = CFrame.new(current.center + Vector3.new(0, current.radius * 0.15, 0))
			end
		end

		if now - current.lastTick < current.tickInterval then
			return
		end
		current.lastTick = now

		local centerPos = current.center
		local radius = current.radius

		-- damage + slow enemies
		for _, model in ipairs(CollectionService:GetTagged("EclipseEnemy")) do
			local ownerUserId = model:GetAttribute("OwnerUserId") or 0
			if ownerUserId == 0 or ownerUserId == player.UserId then
				local targetHumanoid = model:FindFirstChildOfClass("Humanoid")
				local targetRoot = getRoot(model)
				if targetHumanoid and targetHumanoid.Health > 0 and targetRoot then
					local dist = (targetRoot.Position - centerPos).Magnitude
					if dist <= radius then
						model:SetAttribute("LastDamagerUserId", player.UserId)
						targetHumanoid:TakeDamage(current.tickDamage)

						if not current.slowed[targetHumanoid] then
							current.slowed[targetHumanoid] = {
								Walk = targetHumanoid.WalkSpeed,
								Jump = targetHumanoid.JumpPower,
							}
							targetHumanoid.WalkSpeed = targetHumanoid.WalkSpeed * current.slowFactor
							targetHumanoid:SetAttribute("EclipseDomainSlow", true)
						end
					else
						local saved = current.slowed[targetHumanoid]
						if saved then
							restoreHumanoidSpeed(targetHumanoid, saved.Walk, saved.Jump)
							current.slowed[targetHumanoid] = nil
						end
					end
				end
			end
		end

		-- PvP opponent inside domain
		if PvPService then
			local opponent = PvPService:GetOpponent(player)
			if opponent and PvPService:CanDamage(player, opponent) then
				local oppChar = opponent.Character
				local oppHumanoid = getHumanoid(oppChar)
				local oppRoot = getRoot(oppChar)
				if oppHumanoid and oppHumanoid.Health > 0 and oppRoot then
					if (oppRoot.Position - centerPos).Magnitude <= radius then
						oppHumanoid:TakeDamage(current.tickDamage * 0.85)
					end
				end
			end
		end
	end)

	return true
end

return DomainService
