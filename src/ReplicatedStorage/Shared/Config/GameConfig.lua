local GameConfig = {}

GameConfig.DataStoreName = "JujutsuRPG_PlayerData_v1"
GameConfig.DataSchemaVersion = 1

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
    BasicAttackDamage = 10,
    BasicAttackRange = 10,
    BasicAttackCooldown = 0.65,
    RequestRateLimit = 0.2,
}

return GameConfig
