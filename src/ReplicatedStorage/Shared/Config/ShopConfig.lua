local ShopConfig = {}

ShopConfig.RotationSeconds = 86400
ShopConfig.PurchasePrices = {
    Yuji = 1200,
    Megumi = 2400,
    Nobara = 1100,
    Maki = 2200,
    Inumaki = 2600,
    Panda = 1000,
    Nanami = 5200,
    Todo = 2500,
    Yuta = 0,
    Gojo = 0,
    Sukuna = 0,
}

ShopConfig.RotatingStock = {
    { Id = "Yuji", Price = 1200 },
    { Id = "Nobara", Price = 1100 },
    { Id = "Panda", Price = 1000 },
    { Id = "Megumi", Price = 2400 },
    { Id = "Maki", Price = 2200 },
    { Id = "Inumaki", Price = 2600 },
    { Id = "Todo", Price = 2500 },
    { Id = "Nanami", Price = 5200 },
}

-- Create these Game Passes in Creator Dashboard and replace the zero IDs.
-- Each pass grants the exact character listed; no randomized Robux purchase is used.
ShopConfig.PermanentPasses = {
    { Id = 0, CharacterId = "Gojo", DisplayName = "Satoru Gojo Permanente" },
    { Id = 0, CharacterId = "Sukuna", DisplayName = "Ryomen Sukuna Permanente" },
    { Id = 0, CharacterId = "Yuta", DisplayName = "Yuta Okkotsu Permanente" },
}

return ShopConfig
