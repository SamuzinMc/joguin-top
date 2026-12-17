local ShopConfig = {}

ShopConfig.RotationSeconds = 86400

ShopConfig.RotatingStock = {
    { Id = "Ren", Price = 1200 },
    { Id = "Mika", Price = 1200 },
    { Id = "Nami", Price = 1200 },
    { Id = "Kairo", Price = 2600 },
    { Id = "Sora", Price = 2600 },
    { Id = "Daichi", Price = 2600 },
    { Id = "Akari", Price = 2600 },
    { Id = "Toma", Price = 2600 },
    { Id = "Yori", Price = 2600 },
    { Id = "Rei", Price = 5200 },
    { Id = "Hana", Price = 5200 },
    { Id = "Kuro", Price = 5200 },
    { Id = "Sena", Price = 5200 },
    { Id = "Ryo", Price = 5200 },
}

-- Create these Game Passes in Creator Dashboard and replace the zero IDs.
-- Each pass grants the exact character listed; no randomized Robux purchase is used.
ShopConfig.PermanentPasses = {
    { Id = 0, CharacterId = "Vesper", DisplayName = "Vesper Permanente" },
    { Id = 0, CharacterId = "Orion", DisplayName = "Orion Permanente" },
    { Id = 0, CharacterId = "Astra", DisplayName = "Astra Permanente" },
}

return ShopConfig
