local QuestConfig = {}

QuestConfig.MainQuests = {
    {
        Id = "FirstExorcism",
        Title = "Primeiro Exorcismo",
        Description = "Derrote 3 maldições de treinamento.",
        Type = "EnemyKills",
        Target = 3,
        RewardYen = 180,
        RewardExperience = 100,
    },
    {
        Id = "DetentionClear",
        Title = "Área de Detenção",
        Description = "Conclua a dungeon Centro de Detenção.",
        Type = "DungeonClear",
        Target = 1,
        DungeonId = "DetentionCenter",
        RewardYen = 320,
        RewardExperience = 220,
    },
    {
        Id = "ExchangeClear",
        Title = "Intercâmbio Jujutsu",
        Description = "Conclua a dungeon Evento de Intercâmbio.",
        Type = "DungeonClear",
        Target = 1,
        DungeonId = "ExchangeEvent",
        RewardYen = 620,
        RewardExperience = 480,
    },
    {
        Id = "ShibuyaClear",
        Title = "Incidente Urbano",
        Description = "Conclua a dungeon Incidente de Shibuya.",
        Type = "DungeonClear",
        Target = 1,
        DungeonId = "ShibuyaIncident",
        RewardYen = 1200,
        RewardExperience = 900,
    },
}

return QuestConfig
