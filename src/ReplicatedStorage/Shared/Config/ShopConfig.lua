local ShopConfig = {}

-- Daily stock: rotation is deterministic and shared by all servers.
ShopConfig.RotationSeconds = 86400
ShopConfig.RotatingStock = {
    { Id = "Ren", Price = 1200 },
    { Id = "Mika", Price = 1200 },
    { Id = "Nami", Price = 1200 },
    { Id = "Emi", Price = 1200 },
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
    { Id = "Vesper", Price = 10000 },
    { Id = "Orion", Price = 10000 },
    { Id = "Astra", Price = 10000 },
}

-- Fixed direct Game Pass purchases. Create these passes in Creator Dashboard
-- and replace Id=0 with the matching Game Pass IDs before enabling purchases.
ShopConfig.PermanentPasses = {
    { Id = 0, CharacterId = "Vesper", DisplayName = "Vesper • Arauto do Eclipse" },
    { Id = 0, CharacterId = "Orion", DisplayName = "Orion • Vigia das Constelações" },
    { Id = 0, CharacterId = "Astra", DisplayName = "Astra • Sentinela do Alvorecer" },
}

return ShopConfig
