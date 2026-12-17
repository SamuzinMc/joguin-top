local QuestConfig = {}

QuestConfig.MainQuests = {
    {
        Id = "FirstPurge",
        Title = "Primeira Limpeza",
        Description = "Derrote 3 espectros de treinamento.",
        Type = "EnemyKills",
        Target = 3,
        RewardYen = 180,
        RewardExperience = 100,
    },
    {
        Id = "StationClear",
        Title = "Ecos da Estação",
        Description = "Conclua a dungeon Estação Esquecida.",
        Type = "DungeonClear",
        Target = 1,
        DungeonId = "ForgottenStation",
        RewardYen = 320,
        RewardExperience = 220,
    },
    {
        Id = "FestivalClear",
        Title = "Festival Violeta",
        Description = "Conclua a dungeon Festival Violeta.",
        Type = "DungeonClear",
        Target = 1,
        DungeonId = "VioletFestival",
        RewardYen = 620,
        RewardExperience = 480,
    },
    {
        Id = "RiftClear",
        Title = "Além do Véu",
        Description = "Conclua a dungeon Fenda do Eclipse.",
        Type = "DungeonClear",
        Target = 1,
        DungeonId = "EclipseRift",
        RewardYen = 1200,
        RewardExperience = 900,
    },
}

return QuestConfig
