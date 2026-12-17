local DungeonConfig = {}

DungeonConfig.Difficulties = {
    Facil = { DisplayName = "Fácil", HealthMultiplier = 0.8, DamageMultiplier = 0.7, RewardMultiplier = 0.8, DropMultiplier = 0.8 },
    Normal = { DisplayName = "Normal", HealthMultiplier = 1, DamageMultiplier = 1, RewardMultiplier = 1, DropMultiplier = 1 },
    Dificil = { DisplayName = "Difícil", HealthMultiplier = 1.65, DamageMultiplier = 1.4, RewardMultiplier = 1.8, DropMultiplier = 1.7 },
}

DungeonConfig.Dungeons = {
    DetentionCenter = {
        DisplayName = "Centro de Detenção",
        Arc = "Introdução",
        Description = "Investigue uma área contaminada e derrote a maldição que controla o local.",
        RequiredLevel = 1,
        Waves = 2,
        EnemiesPerWave = 2,
        EnemyHealth = 90,
        BossHealth = 220,
        EnemyDamage = 8,
        ExperienceReward = 160,
        YenReward = 140,
        Drops = {
            { Id = "FragmentoAmaldicoado", Chance = 0.65, Amount = 2 },
            { Id = "NucleoSombrio", Chance = 0.12, Amount = 1 },
        },
    },
    ExchangeEvent = {
        DisplayName = "Evento de Intercâmbio",
        Arc = "Intercâmbio",
        Description = "Supere ondas de maldições em uma área de treinamento entre escolas.",
        RequiredLevel = 5,
        Waves = 3,
        EnemiesPerWave = 3,
        EnemyHealth = 150,
        BossHealth = 420,
        EnemyDamage = 12,
        ExperienceReward = 330,
        YenReward = 260,
        Drops = {
            { Id = "FragmentoAmaldicoado", Chance = 0.8, Amount = 3 },
            { Id = "NucleoSombrio", Chance = 0.28, Amount = 1 },
        },
    },
    ShibuyaIncident = {
        DisplayName = "Incidente de Shibuya",
        Arc = "Incidente",
        Description = "Enfrente uma sequência de inimigos em uma zona urbana tomada por maldições.",
        RequiredLevel = 15,
        Waves = 4,
        EnemiesPerWave = 3,
        EnemyHealth = 260,
        BossHealth = 720,
        EnemyDamage = 18,
        ExperienceReward = 720,
        YenReward = 520,
        Drops = {
            { Id = "FragmentoAmaldicoado", Chance = 0.95, Amount = 4 },
            { Id = "NucleoSombrio", Chance = 0.5, Amount = 2 },
            { Id = "RelicarioAntigo", Chance = 0.08, Amount = 1 },
        },
    },
}

return DungeonConfig
