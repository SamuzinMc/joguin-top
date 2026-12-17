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
	SpiritEnergyMax = 100,
	SpiritEnergyRegenPerSecond = 9,
	BasicAttackEnergyGain = 7,
	FrontConeDot = 0.25,
}

GameConfig.Domain = {
	Enabled = true,
	OpenOnUltimate = true,
	ClashEnabled = true,
	ClashStrainLimit = 100,
	ClashDominanceRatio = 1.12,
	ClashShrinkPerSecond = 6,
	ClashRecoverPerSecond = 4,
	MinRadiusScale = 0.35,
	ContestedDamageScale = 0.45,
}

GameConfig.TrainingEnemy = {
	Name = "Espectro de Treinamento",
	MaximumHealth = 100,
	ExperienceReward = 45,
	YenReward = 35,
	RespawnTime = 5,
}

return GameConfig
