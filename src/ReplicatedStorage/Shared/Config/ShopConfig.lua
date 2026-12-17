local ShopConfig = {}

ShopConfig.RotationSeconds = 900
ShopConfig.RotationSlots = 2
ShopConfig.RotatingItems = {
    "Stormcaller",
    "Marionettist",
    "Riftweaver",
    "EmberMonk",
}

-- Replace zero with Game Pass IDs created by the experience owner.
-- Passes are fixed direct purchases, never randomized rewards.
ShopConfig.PermanentPasses = {
    { Id = "RiftweaverPass", CharacterId = "Riftweaver", GamePassId = 0, DisplayName = "Tecelao de Fendas" },
    { Id = "EmberMonkPass", CharacterId = "EmberMonk", GamePassId = 0, DisplayName = "Monge das Cinzas" },
}

ShopConfig.Summon = {
    SingleCost = 300,
    TenCost = 2700,
    EpicOrBetterPity = 50,
    SpecialPity = 100,
    Odds = {
        Comum = 0.55,
        Raro = 0.28,
        Epico = 0.12,
        Lendario = 0.04,
        Especial = 0.01,
    },
}

return ShopConfig
