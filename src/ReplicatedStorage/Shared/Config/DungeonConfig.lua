local DungeonConfig = {}

DungeonConfig.Difficulties = {
    Facil = { Label = "Facil", Multiplier = 0.75, RewardMultiplier = 0.75, Level = 1 },
    Normal = { Label = "Normal", Multiplier = 1, RewardMultiplier = 1, Level = 5 },
    Dificil = { Label = "Dificil", Multiplier = 1.55, RewardMultiplier = 1.55, Level = 12 },
    Extremo = { Label = "Extremo", Multiplier = 2.25, RewardMultiplier = 2.2, Level = 25 },
    Pesadelo = { Label = "Pesadelo", Multiplier = 3.2, RewardMultiplier = 3, Level = 40 },
}

DungeonConfig.Dungeons = {
    VeilOutskirts = {
        Id = "VeilOutskirts", Name = "Periferia do Véu", Chapter = 1,
        Description = "Investigue os primeiros sinais de energia anomala nos arredores da academia.",
        BaseHealth = 90, Waves = { 2, 3, 1 }, BaseXP = 130, BaseYen = 100,
        UnlockLevel = 1,
        Drops = {
            { Id = "CursedDust", Name = "Poeira Espiritual", Chance = 0.65, Min = 1, Max = 3 },
            { Id = "VeilShard", Name = "Fragmento do Véu", Chance = 0.12, Min = 1, Max = 1 },
        },
    },
    EchoStation = {
        Id = "EchoStation", Name = "Estacao dos Ecos", Chapter = 2,
        Description = "Uma estacao abandonada repete vozes que nao pertencem a este mundo.",
        BaseHealth = 145, Waves = { 3, 3, 2 }, BaseXP = 220, BaseYen = 180,
        UnlockLevel = 5,
        Drops = {
            { Id = "CursedDust", Name = "Poeira Espiritual", Chance = 0.75, Min = 2, Max = 4 },
            { Id = "EchoCore", Name = "Nucleo de Eco", Chance = 0.18, Min = 1, Max = 2 },
        },
    },
    SunkenArchive = {
        Id = "SunkenArchive", Name = "Arquivo Submerso", Chapter = 3,
        Description = "Recupere os registros selados no arquivo subterraneo.",
        BaseHealth = 220, Waves = { 3, 4, 2 }, BaseXP = 340, BaseYen = 280,
        UnlockLevel = 12,
        Drops = {
            { Id = "EchoCore", Name = "Nucleo de Eco", Chance = 0.35, Min = 1, Max = 2 },
            { Id = "ArchiveSeal", Name = "Selo do Arquivo", Chance = 0.14, Min = 1, Max = 1 },
        },
    },
    RedLanternWard = {
        Id = "RedLanternWard", Name = "Distrito das Lanternas", Chapter = 4,
        Description = "Encontre a origem da barreira que cobriu o antigo distrito.",
        BaseHealth = 310, Waves = { 4, 4, 3 }, BaseXP = 520, BaseYen = 430,
        UnlockLevel = 25,
        Drops = {
            { Id = "ArchiveSeal", Name = "Selo do Arquivo", Chance = 0.32, Min = 1, Max = 2 },
            { Id = "LanternHeart", Name = "Coracao de Lanterna", Chance = 0.13, Min = 1, Max = 1 },
        },
    },
    EclipseCitadel = {
        Id = "EclipseCitadel", Name = "Cidadela do Eclipse", Chapter = 5,
        Description = "Atravesse a cidadela e encerre a fonte da distorcao.",
        BaseHealth = 460, Waves = { 4, 5, 1 }, BaseXP = 850, BaseYen = 720,
        UnlockLevel = 40,
        Drops = {
            { Id = "LanternHeart", Name = "Coracao de Lanterna", Chance = 0.35, Min = 1, Max = 2 },
            { Id = "EclipseRelic", Name = "Reliquia do Eclipse", Chance = 0.08, Min = 1, Max = 1 },
        },
    },
}

return DungeonConfig
