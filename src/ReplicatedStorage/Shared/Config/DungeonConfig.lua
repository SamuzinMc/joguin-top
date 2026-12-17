local DungeonConfig = {}

-- Difficulty scales are shared by enemy health, enemy damage, drop chance and rewards.
-- Material quantities are guaranteed on completion and increase with difficulty.
DungeonConfig.Difficulties = {
    Facil = {
        DisplayName = "Fácil",
        RequiredLevel = 1,
        HealthMultiplier = 0.75,
        DamageMultiplier = 0.6,
        RewardMultiplier = 0.75,
    },
    Normal = {
        DisplayName = "Normal",
        RequiredLevel = 1,
        HealthMultiplier = 1,
        DamageMultiplier = 1,
        RewardMultiplier = 1,
    },
    Dificil = {
        DisplayName = "Difícil",
        RequiredLevel = 8,
        HealthMultiplier = 1.55,
        DamageMultiplier = 1.25,
        RewardMultiplier = 1.5,
    },
    Extremo = {
        DisplayName = "Extremo",
        RequiredLevel = 20,
        HealthMultiplier = 2.25,
        DamageMultiplier = 1.7,
        RewardMultiplier = 2.15,
    },
    Pesadelo = {
        DisplayName = "Pesadelo",
        RequiredLevel = 35,
        HealthMultiplier = 3.2,
        DamageMultiplier = 2.35,
        RewardMultiplier = 3,
    },
}

DungeonConfig.Dungeons = {
    DetentionCenter = {
        DisplayName = "Centro de Detenção Abandonado",
        Arc = "Capítulo 1 • O Primeiro Véu",
        Description = "Investigue uma instalação abandonada onde a energia espiritual começou a se acumular.",
        RequiredLevel = 1,
        Waves = 2,
        EnemiesPerWave = 2,
        EnemyHealth = 95,
        BossHealth = 360,
        EnemyDamage = 8,
        ExperienceReward = 150,
        YenReward = 120,
        Drops = {
            { Id = "FragmentoDeVéu", Amounts = { Facil = 1, Normal = 2, Dificil = 3, Extremo = 4, Pesadelo = 5 } },
            { Id = "NucleoPrismatico", Amounts = { Facil = 0, Normal = 0, Dificil = 1, Extremo = 1, Pesadelo = 2 } },
        },
    },
    NightMarket = {
        DisplayName = "Mercado da Meia-Noite",
        Arc = "Capítulo 2 • Luzes que Não Dormem",
        Description = "Rastreie uma sequência de desaparecimentos pelas ruas fechadas do mercado.",
        RequiredLevel = 5,
        Waves = 3,
        EnemiesPerWave = 2,
        EnemyHealth = 145,
        BossHealth = 520,
        EnemyDamage = 11,
        ExperienceReward = 240,
        YenReward = 190,
        Drops = {
            { Id = "FragmentoDeVéu", Amounts = { Facil = 1, Normal = 2, Dificil = 3, Extremo = 4, Pesadelo = 5 } },
            { Id = "NucleoPrismatico", Amounts = { Facil = 0, Normal = 1, Dificil = 1, Extremo = 2, Pesadelo = 2 } },
        },
    },
    EchoStation = {
        DisplayName = "Estação dos Ecos",
        Arc = "Capítulo 3 • A Linha Silenciosa",
        Description = "Encontre a origem das mensagens que atravessam uma estação subterrânea vazia.",
        RequiredLevel = 10,
        Waves = 3,
        EnemiesPerWave = 3,
        EnemyHealth = 205,
        BossHealth = 760,
        EnemyDamage = 14,
        ExperienceReward = 360,
        YenReward = 290,
        Drops = {
            { Id = "NucleoPrismatico", Amounts = { Facil = 1, Normal = 2, Dificil = 3, Extremo = 4, Pesadelo = 5 } },
            { Id = "SeloAntigo", Amounts = { Facil = 0, Normal = 0, Dificil = 1, Extremo = 1, Pesadelo = 2 } },
        },
    },
    SunkenArchive = {
        DisplayName = "Arquivo Submerso",
        Arc = "Capítulo 4 • Memórias Seladas",
        Description = "Recupere registros protegidos por uma barreira que distorce o espaço.",
        RequiredLevel = 20,
        Waves = 3,
        EnemiesPerWave = 3,
        EnemyHealth = 285,
        BossHealth = 1050,
        EnemyDamage = 18,
        ExperienceReward = 560,
        YenReward = 450,
        Drops = {
            { Id = "NucleoPrismatico", Amounts = { Facil = 1, Normal = 2, Dificil = 3, Extremo = 4, Pesadelo = 5 } },
            { Id = "SeloAntigo", Amounts = { Facil = 0, Normal = 1, Dificil = 1, Extremo = 2, Pesadelo = 3 } },
        },
    },
    EclipseCitadel = {
        DisplayName = "Cidadela do Eclipse",
        Arc = "Capítulo 5 • O Coração da Ruptura",
        Description = "Atravesse a cidadela e enfrente a entidade que alimenta as distorções.",
        RequiredLevel = 35,
        Waves = 4,
        EnemiesPerWave = 3,
        EnemyHealth = 390,
        BossHealth = 1550,
        EnemyDamage = 23,
        ExperienceReward = 900,
        YenReward = 760,
        Drops = {
            { Id = "SeloAntigo", Amounts = { Facil = 1, Normal = 2, Dificil = 3, Extremo = 4, Pesadelo = 5 } },
            { Id = "ReliquiaEclipse", Amounts = { Facil = 0, Normal = 0, Dificil = 1, Extremo = 1, Pesadelo = 2 } },
        },
    },
}

return DungeonConfig
