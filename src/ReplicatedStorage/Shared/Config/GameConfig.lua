local GameConfig = {}

GameConfig.DataStoreName = "EclipseRPG_PlayerData_v1"
GameConfig.DataSchemaVersion = 4

GameConfig.Economy = {
	StartingYen = 250,
	MaximumYen = 2_000_000_000,
}

GameConfig.Progression = {
	StartingLevel = 1,
	MaximumLevel = 100,
	BaseExperience = 100,
	ExperienceGrowth = 1.22,
}

GameConfig.Combat = {
	BasicAttackDamage = 18,
	BasicAttackRange = 12,
	BasicAttackCooldown = 0.55,
	RequestRateLimit = 0.2,
	-- Expanded jutsu / Spirit Energy
	SpiritEnergyMax = 100,
	SpiritEnergyRegenPerSecond = 9,
	BasicAttackEnergyGain = 7,
	FrontConeDot = 0.25,
}

GameConfig.Domain = {
	Enabled = true,
	-- Ultimate (slot 5) always opens the character domain when DomainConfig has an entry
	OpenOnUltimate = true,
}

GameConfig.TrainingEnemy = {
	Name = "Espectro de Treinamento",
	MaximumHealth = 100,
	ExperienceReward = 45,
	YenReward = 35,
	RespawnTime = 5,
}

return GameConfig
