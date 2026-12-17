local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DomainConfig = require(ReplicatedStorage.Shared.Config.DomainConfig)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local DomainService = {}
local activeDomains = {} -- [player] = domainState
local PvPService
local remotes
local heartbeatConnection

local function clashConfig()
	return GameConfig.Domain or {}
end

local function getRoot(character)
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid(character)
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function domainPower(def)
	if def.Power then
		return def.Power
	end
	return math.floor(def.TickDamage * 5 + def.Radius * 0.8 + def.Duration * 1.5)
end

local function createDomainVisual(position, radius, color, expandTime)
	local folder = Instance.new("Folder")
	folder.Name = "EclipseDomain"
	folder.Parent = workspace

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

	TweenService:Create(ring, TweenInfo.new(expandTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(1.2, radius * 2, radius * 2),
	}):Play()
	TweenService:Create(dome, TweenInfo.new(expandTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(radius * 2, radius * 1.4, radius * 2),
		Transparency = 0.82,
	}):Play()

	return folder, ring, dome
end

local function syncVisual(state)
	if state.ring and state.ring.Parent then
		state.ring.CFrame = CFrame.new(state.center) * CFrame.Angles(0, 0, math.rad(90))
		state.ring.Size = Vector3.new(1.2, state.radius * 2, state.radius * 2)
	end
	if state.dome and state.dome.Parent then
		state.dome.CFrame = CFrame.new(state.center + Vector3.new(0, state.radius * 0.15, 0))
		state.dome.Size = Vector3.new(state.radius * 2, state.radius * 1.4, state.radius * 2)
	end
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

local function spawnClashSpark(position, colorA, colorB)
	local spark = Instance.new("Part")
	spark.Name = "DomainClash"
	spark.Shape = Enum.PartType.Ball
	spark.Size = Vector3.new(2, 2, 2)
	spark.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
	spark.Anchored = true
	spark.CanCollide = false
	spark.CanTouch = false
	spark.CanQuery = false
	spark.Material = Enum.Material.Neon
	spark.Color = colorA:Lerp(colorB, 0.5)
	spark.Transparency = 0.15
	spark.Parent = workspace

	TweenService:Create(spark, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(10, 10, 10),
		Transparency = 1,
	}):Play()
	Debris:AddItem(spark, 0.35)
end

local function notify(player, payload)
	if remotes and remotes.CombatFeedback and player and player.Parent then
		remotes.CombatFeedback:FireClient(player, payload)
	end
end

local function pointInside(state, position)
	return state and (position - state.center).Magnitude <= state.radius
end

function DomainService:Init(remoteTable, pvpService)
	remotes = remoteTable
	PvPService = pvpService

	Players.PlayerRemoving:Connect(function(player)
		self:EndDomain(player)
	end)

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
	end

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		self:Tick(dt)
	end)
end

function DomainService:IsActive(player)
	return activeDomains[player] ~= nil
end

function DomainService:GetActive(player)
	return activeDomains[player]
end

function DomainService:EndDomain(player, reason)
	local state = activeDomains[player]
	if not state then
		return
	end

	activeDomains[player] = nil

	if state.ownerHumanoid and state.ownerOriginalWalk then
		restoreHumanoidSpeed(state.ownerHumanoid, state.ownerOriginalWalk, state.ownerOriginalJump)
	end

	if state.slowed then
		for humanoid, data in pairs(state.slowed) do
			restoreHumanoidSpeed(humanoid, data.Walk, data.Jump)
		end
	end

	fadeAndDestroy(state.folder, 0.4)

	notify(player, {
		Style = reason == "Clash" and "DomainCollapse" or "DomainEnd",
		Name = state.name,
		Reason = reason,
	})
end

function DomainService:OpenDomain(player, characterId)
	local domainDef = DomainConfig.Get(characterId)
	if not domainDef then
		return false
	end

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

	activeDomains[player] = {
		player = player,
		name = domainDef.Name,
		center = center,
		radius = domainDef.Radius,
		baseRadius = domainDef.Radius,
		power = domainPower(domainDef),
		strain = 0,
		clashing = false,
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
		lastSpark = 0,
		endsAt = os.clock() + domainDef.Duration,
	}

	notify(player, {
		Style = "DomainStart",
		Name = domainDef.Name,
		Duration = domainDef.Duration,
		Radius = domainDef.Radius,
		Power = activeDomains[player].power,
	})

	return true
end

local function applyEnemyTick(player, state, damageScale)
	local centerPos = state.center
	local radius = state.radius

	for _, model in ipairs(CollectionService:GetTagged("EclipseEnemy")) do
		local ownerUserId = model:GetAttribute("OwnerUserId") or 0
		if ownerUserId == 0 or ownerUserId == player.UserId then
			local targetHumanoid = model:FindFirstChildOfClass("Humanoid")
			local targetRoot = getRoot(model)
			if targetHumanoid and targetHumanoid.Health > 0 and targetRoot then
				local dist = (targetRoot.Position - centerPos).Magnitude
				if dist <= radius then
					model:SetAttribute("LastDamagerUserId", player.UserId)
					targetHumanoid:TakeDamage(state.tickDamage * damageScale)

					if not state.slowed[targetHumanoid] then
						state.slowed[targetHumanoid] = {
							Walk = targetHumanoid.WalkSpeed,
							Jump = targetHumanoid.JumpPower,
						}
						targetHumanoid.WalkSpeed = targetHumanoid.WalkSpeed * state.slowFactor
						targetHumanoid:SetAttribute("EclipseDomainSlow", true)
					end
				else
					local saved = state.slowed[targetHumanoid]
					if saved then
						restoreHumanoidSpeed(targetHumanoid, saved.Walk, saved.Jump)
						state.slowed[targetHumanoid] = nil
					end
				end
			end
		end
	end

	if PvPService then
		local opponent = PvPService:GetOpponent(player)
		if opponent and PvPService:CanDamage(player, opponent) then
			local oppRoot = getRoot(opponent.Character)
			local oppHumanoid = getHumanoid(opponent.Character)
			if oppHumanoid and oppHumanoid.Health > 0 and oppRoot and (oppRoot.Position - centerPos).Magnitude <= radius then
				local enemyDomain = activeDomains[opponent]
				local protected = enemyDomain and pointInside(enemyDomain, oppRoot.Position)
				if not protected then
					oppHumanoid:TakeDamage(state.tickDamage * 0.85 * damageScale)
				end
			end
		end
end

function DomainService:ResolveClashes(dt)
	local cfg = clashConfig()
	if cfg.ClashEnabled == false then
		return
	end

	local list = {}
	for player, state in pairs(activeDomains) do
		table.insert(list, state)
		state.clashing = false
	end

	local limit = cfg.ClashStrainLimit or 100
	local dominance = cfg.ClashDominanceRatio or 1.12
	local shrink = (cfg.ClashShrinkPerSecond or 6) * dt
	local recover = (cfg.ClashRecoverPerSecond or 4) * dt
	local minScale = cfg.MinRadiusScale or 0.35
	local toCollapse = {}

	for i = 1, #list do
		for j = i + 1, #list do
			local a = list[i]
			local b = list[j]
			if a and b and activeDomains[a.player] and activeDomains[b.player] then
				local dist = (a.center - b.center).Magnitude
				local overlap = (a.radius + b.radius) - dist
				if overlap > 0 then
					a.clashing = true
					b.clashing = true

					local stronger, weaker
					if a.power > b.power * dominance then
						stronger, weaker = a, b
					elseif b.power > a.power * dominance then
						stronger, weaker = b, a
					end

					if stronger and weaker then
						weaker.radius = math.max(weaker.baseRadius * minScale, weaker.radius - shrink)
						weaker.strain += 18 * dt
						stronger.strain = math.max(0, stronger.strain - 6 * dt)
						stronger.radius = math.min(stronger.baseRadius, stronger.radius + recover * 0.35)
					else
						a.radius = math.max(a.baseRadius * minScale, a.radius - shrink * 0.45)
						b.radius = math.max(b.baseRadius * minScale, b.radius - shrink * 0.45)
						a.strain += 8 * dt
						b.strain += 8 * dt
					end

					local now = os.clock()
					if now - math.max(a.lastSpark, b.lastSpark) > 0.45 then
						a.lastSpark = now
						b.lastSpark = now
						local mid = (a.center + b.center) * 0.5
						spawnClashSpark(mid, a.color, b.color)
						notify(a.player, {
							Style = "DomainClash",
							Name = a.name,
							Other = b.name,
							Winning = a.power >= b.power,
							Strain = math.floor(a.strain),
						})
						notify(b.player, {
							Style = "DomainClash",
							Name = b.name,
							Other = a.name,
							Winning = b.power > a.power,
							Strain = math.floor(b.strain),
						})
					end

					if a.strain >= limit then
						toCollapse[a.player] = true
					end
					if b.strain >= limit then
						toCollapse[b.player] = true
					end
				end
			end
		end
	end

	for player, state in pairs(activeDomains) do
		if not state.clashing then
			state.radius = math.min(state.baseRadius, state.radius + recover)
			state.strain = math.max(0, state.strain - 10 * dt)
		end
	end

	for player in pairs(toCollapse) do
		self:EndDomain(player, "Clash")
	end
end

function DomainService:Tick(dt)
	local now = os.clock()
	local expired = {}

	for player, state in pairs(activeDomains) do
		if now >= state.endsAt then
			expired[player] = true
		else
			local ownerRoot = getRoot(player.Character)
			if ownerRoot then
				state.center = ownerRoot.Position
			end
			syncVisual(state)
		end
	end

	for player in pairs(expired) do
		self:EndDomain(player)
	end

	self:ResolveClashes(dt)

	local contested = clashConfig().ContestedDamageScale or 0.45

	for player, state in pairs(activeDomains) do
		if now - state.lastTick >= state.tickInterval then
			state.lastTick = now
			local scale = state.clashing and contested or 1
			applyEnemyTick(player, state, scale)
		end
	end
end

return DomainService
