local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local CharacterConfig = require(ReplicatedStorage.Shared.Config.CharacterConfig)

local CombatService = {}
local lastBasicAttack = {}
local abilityCooldowns = {}
local spiritEnergy = {}
local lastEnergyTick = {}
local CharacterService
local PvPService
local DomainService
local remotes

local function getRoot(character)
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid(character)
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function clampEnergy(value)
	local max = GameConfig.Combat.SpiritEnergyMax or 100
	return math.clamp(value, 0, max)
end

local function ensureEnergy(player)
	if spiritEnergy[player] == nil then
		spiritEnergy[player] = GameConfig.Combat.SpiritEnergyMax or 100
		lastEnergyTick[player] = os.clock()
	end
	return spiritEnergy[player]
end

local function regenEnergy(player)
	local now = os.clock()
	local last = lastEnergyTick[player] or now
	local dt = now - last
	if dt <= 0 then
		return ensureEnergy(player)
	end

	local current = ensureEnergy(player)
	local regen = (GameConfig.Combat.SpiritEnergyRegenPerSecond or 8) * dt
	spiritEnergy[player] = clampEnergy(current + regen)
	lastEnergyTick[player] = now
	return spiritEnergy[player]
end

local function spendEnergy(player, cost)
	regenEnergy(player)
	local current = spiritEnergy[player] or 0
	if current < cost then
		return false
	end
	spiritEnergy[player] = clampEnergy(current - cost)
	lastEnergyTick[player] = os.clock()
	return true
end

local function gainEnergy(player, amount)
	regenEnergy(player)
	spiritEnergy[player] = clampEnergy((spiritEnergy[player] or 0) + amount)
	lastEnergyTick[player] = os.clock()
end

local function getEnergySnapshot(player)
	regenEnergy(player)
	return {
		Current = math.floor(spiritEnergy[player] or 0),
		Max = GameConfig.Combat.SpiritEnergyMax or 100,
	}
end

local function isInFront(attackerRoot, targetRoot, minDot)
	if not attackerRoot or not targetRoot then
		return true
	end
	local toTarget = (targetRoot.Position - attackerRoot.Position)
	if toTarget.Magnitude < 0.1 then
		return true
	end
	local look = attackerRoot.CFrame.LookVector
	local dir = toTarget.Unit
	return look:Dot(dir) >= (minDot or GameConfig.Combat.FrontConeDot or 0.2)
end

local function getNearestEnemy(player, maximumRange, preferFront)
	local root = getRoot(player.Character)
	if not root then
		return nil, nil
	end

	local nearestModel
	local nearestHumanoid
	local bestScore = -math.huge

	for _, model in ipairs(CollectionService:GetTagged("EclipseEnemy")) do
		local ownerUserId = model:GetAttribute("OwnerUserId") or 0
		if ownerUserId == 0 or ownerUserId == player.UserId then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			local targetRoot = getRoot(model)
			if humanoid and humanoid.Health > 0 and targetRoot then
				local distance = (targetRoot.Position - root.Position).Magnitude
				if distance <= maximumRange then
					local score = -distance
					if preferFront and isInFront(root, targetRoot) then
						score += 40
					end
					if score > bestScore then
						bestScore = score
						nearestModel = model
						nearestHumanoid = humanoid
					end
				end
			end
		end
	end

	return nearestModel, nearestHumanoid
end

local function createImpact(position, color, radius)
	local effect = Instance.new("Part")
	effect.Name = "EclipseImpactVFX"
	effect.Shape = Enum.PartType.Ball
	effect.Size = Vector3.new(1, 1, 1)
	effect.CFrame = CFrame.new(position)
	effect.Anchored = true
	effect.CanCollide = false
	effect.CanTouch = false
	effect.CanQuery = false
	effect.Material = Enum.Material.Neon
	effect.Color = color
	effect.Transparency = 0.28
	effect.Parent = workspace

	TweenService:Create(
		effect,
		TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(radius, radius, radius), Transparency = 1 }
	):Play()
	Debris:AddItem(effect, 0.4)
end

local function applyKnockback(targetRoot, fromPosition, force)
	if not targetRoot or not force or force <= 0 then
		return
	end

	local direction = (targetRoot.Position - fromPosition)
	if direction.Magnitude < 0.05 then
		direction = targetRoot.CFrame.LookVector
	end
	direction = direction.Unit

	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Name = "EclipseKnockback"
	bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	bodyVelocity.Velocity = direction * force + Vector3.new(0, force * 0.35, 0)
	bodyVelocity.Parent = targetRoot
	Debris:AddItem(bodyVelocity, 0.18)
end

local function applyStun(humanoid, duration)
	if not humanoid or not duration or duration <= 0 then
		return
	end

	local originalWalk = humanoid.WalkSpeed
	local originalJump = humanoid.JumpPower
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid:SetAttribute("EclipseStunned", true)

	task.delay(duration, function()
		if humanoid and humanoid.Parent then
			humanoid.WalkSpeed = originalWalk
			humanoid.JumpPower = originalJump
			humanoid:SetAttribute("EclipseStunned", nil)
		end
	end)
end

local function markNpcHit(model, player)
	if model and model:IsA("Model") then
		model:SetAttribute("LastDamagerUserId", player.UserId)
	end
end

local function dealDamageToTarget(player, targetModel, targetHumanoid, targetRoot, damage, skill, originPosition)
	if not targetHumanoid or targetHumanoid.Health <= 0 then
		return false
	end

	markNpcHit(targetModel, player)
	targetHumanoid:TakeDamage(damage)

	if targetRoot then
		applyKnockback(targetRoot, originPosition or targetRoot.Position, skill and skill.Knockback or 0)
		applyStun(targetHumanoid, skill and skill.Stun or 0)
	end

	return true
end

function CombatService:Init(remoteTable, characterService, pvpService, domainService)
	remotes = remoteTable
	CharacterService = characterService
	PvPService = pvpService
	DomainService = domainService

	remotes.AttackRequest.OnServerEvent:Connect(function(player)
		self:HandleBasicAttack(player)
	end)

	remotes.AbilityRequest.OnServerEvent:Connect(function(player, slot)
		self:HandleAbility(player, slot)
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastBasicAttack[player] = nil
		abilityCooldowns[player] = nil
		spiritEnergy[player] = nil
		lastEnergyTick[player] = nil
	end)
end

function CombatService:HandleBasicAttack(player)
	local now = os.clock()
	local previous = lastBasicAttack[player] or 0
	if now - previous < GameConfig.Combat.BasicAttackCooldown then
		return
	end

	local character = player.Character
	local attackerHumanoid = getHumanoid(character)
	local attackerRoot = getRoot(character)
	if not attackerHumanoid or attackerHumanoid.Health <= 0 or not attackerRoot then
		return
	end

	if attackerHumanoid:GetAttribute("EclipseStunned") then
		return
	end

	lastBasicAttack[player] = now
	gainEnergy(player, GameConfig.Combat.BasicAttackEnergyGain or 6)

	remotes.CombatFeedback:FireClient(player, {
		Style = "Basic",
		Energy = getEnergySnapshot(player),
	})

	local opponent = PvPService:GetOpponent(player)
	if opponent and PvPService:CanDamage(player, opponent) then
		local targetCharacter = opponent.Character
		local targetHumanoid = getHumanoid(targetCharacter)
		local targetRoot = getRoot(targetCharacter)
		if targetHumanoid and targetHumanoid.Health > 0 and targetRoot
			and (targetRoot.Position - attackerRoot.Position).Magnitude <= GameConfig.Combat.BasicAttackRange then
			targetHumanoid:TakeDamage(GameConfig.Combat.BasicAttackDamage)
			createImpact(targetRoot.Position, Color3.fromRGB(215, 185, 255), 5)
			applyKnockback(targetRoot, attackerRoot.Position, 18)
		end
		return
	end

	local targetModel, targetHumanoid = getNearestEnemy(player, GameConfig.Combat.BasicAttackRange, true)
	local targetRoot = targetModel and getRoot(targetModel)
	if targetHumanoid and targetRoot then
		markNpcHit(targetModel, player)
		targetHumanoid:TakeDamage(GameConfig.Combat.BasicAttackDamage)
		createImpact(targetRoot.Position, Color3.fromRGB(190, 135, 245), 4)
		applyKnockback(targetRoot, attackerRoot.Position, 14)
	end
end

function CombatService:HandleAbility(player, slot)
	if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > 5 then
		return
	end

	local character = player.Character
	local humanoid = getHumanoid(character)
	local root = getRoot(character)
	if not humanoid or humanoid.Health <= 0 or not root then
		return
	end

	if humanoid:GetAttribute("EclipseStunned") then
		return
	end

	local equippedId = CharacterService:GetEquippedId(player)
	local characterData = CharacterConfig.Get(equippedId) or CharacterConfig.Get("Starter")
	local isUltimate = slot == 5
	local skill = isUltimate and characterData.Ultimate or characterData.Skills[slot]
	if not skill then
		return
	end

	abilityCooldowns[player] = abilityCooldowns[player] or {}
	local now = os.clock()
	local nextAllowed = abilityCooldowns[player][slot] or 0
	if now < nextAllowed then
		return
	end

	local energyCost = skill.EnergyCost or (isUltimate and 45 or (10 + slot * 5))
	if not spendEnergy(player, energyCost) then
		remotes.CombatFeedback:FireClient(player, {
			Style = "NoEnergy",
			Energy = getEnergySnapshot(player),
			Slot = slot,
		})
		return
	end

	abilityCooldowns[player][slot] = now + skill.Cooldown
	remotes.CombatFeedback:FireClient(player, {
		Style = isUltimate and "Ultimate" or "Ability",
		Slot = slot,
		Energy = getEnergySnapshot(player),
	})

	-- Domínio de Campo: Ultimate abre zona persistente
	local domainOpened = false
	if isUltimate and DomainService and GameConfig.Domain and GameConfig.Domain.OpenOnUltimate then
		domainOpened = DomainService:OpenDomain(player, equippedId) == true
	end

	local hits = math.max(1, skill.Hits or 1)
	local damagePerHit = skill.Damage / hits

	local opponent = PvPService:GetOpponent(player)
	if opponent and PvPService:CanDamage(player, opponent) then
		local targetCharacter = opponent.Character
		local targetHumanoid = getHumanoid(targetCharacter)
		local targetRoot = getRoot(targetCharacter)
		if targetHumanoid and targetHumanoid.Health > 0 and targetRoot
			and (targetRoot.Position - root.Position).Magnitude <= skill.Range then
			for _ = 1, hits do
				targetHumanoid:TakeDamage(damagePerHit)
			end
			createImpact(targetRoot.Position, skill.Color, math.max(5, (skill.Radius or 0) * 2))
			applyKnockback(targetRoot, root.Position, skill.Knockback or 0)
			applyStun(targetHumanoid, skill.Stun or 0)
		end
		remotes.AbilityResult:FireClient(player, {
			Slot = slot,
			Name = skill.Name,
			Cooldown = skill.Cooldown,
			Energy = getEnergySnapshot(player),
			HitCount = 1,
			DomainOpened = domainOpened,
		})
		return
	end

	local targetModel, targetHumanoid = getNearestEnemy(player, skill.Range, true)
	local targetRoot = targetModel and getRoot(targetModel)
	if not targetHumanoid or not targetRoot then
		gainEnergy(player, math.floor(energyCost * 0.4))
		remotes.AbilityResult:FireClient(player, {
			Slot = slot,
			Name = skill.Name,
			Cooldown = skill.Cooldown,
			Energy = getEnergySnapshot(player),
			HitCount = 0,
			DomainOpened = domainOpened,
		})
		return
	end

	local hitPosition = targetRoot.Position
	local radius = math.max(0, skill.Radius or 0)
	local hitCount = 0

	if radius <= 0 then
		for _ = 1, hits do
			if dealDamageToTarget(player, targetModel, targetHumanoid, targetRoot, damagePerHit, skill, root.Position) then
				hitCount = 1
			end
		end
	else
		for _, model in ipairs(CollectionService:GetTagged("EclipseEnemy")) do
			local ownerUserId = model:GetAttribute("OwnerUserId") or 0
			local modelHumanoid = model:FindFirstChildOfClass("Humanoid")
			local modelRoot = getRoot(model)
			if (ownerUserId == 0 or ownerUserId == player.UserId)
				and modelHumanoid and modelHumanoid.Health > 0 and modelRoot
				and (modelRoot.Position - hitPosition).Magnitude <= radius then
				for _ = 1, hits do
					dealDamageToTarget(player, model, modelHumanoid, modelRoot, damagePerHit, skill, root.Position)
				end
				hitCount += 1
			end
		end
	end

	createImpact(hitPosition, skill.Color, math.max(6, radius * 2.5))
	remotes.AbilityResult:FireClient(player, {
		Slot = slot,
		Name = skill.Name,
		Cooldown = skill.Cooldown,
		Energy = getEnergySnapshot(player),
		HitCount = hitCount,
		DomainOpened = domainOpened,
	})
end

return CombatService
