local DomainConfig = {}

-- Domínios de Campo (zonas temporárias ativadas pela Ultimate).
-- Nomes e efeitos originais do Eclipse RPG.
DomainConfig.Defaults = {
	Duration = 9,
	Radius = 22,
	TickInterval = 0.75,
	TickDamage = 12,
	SlowFactor = 0.55, -- multiplicador de WalkSpeed dos inimigos dentro
	OwnerSpeedBonus = 1.12,
	ExpandTime = 0.45,
}

-- Domínio por personagem (fallback usa Defaults + cor da Ultimate).
DomainConfig.ByCharacter = {
	Starter = {
		Name = "Campo do Véu Absoluto",
		Duration = 8,
		Radius = 18,
		TickDamage = 10,
		TickInterval = 0.8,
		SlowFactor = 0.6,
		Color = Color3.fromRGB(225, 190, 255),
	},
	Ren = {
		Name = "Câmara da Ressonância",
		Duration = 9,
		Radius = 16,
		TickDamage = 14,
		TickInterval = 0.7,
		SlowFactor = 0.5,
		Color = Color3.fromRGB(255, 110, 105),
	},
	Mika = {
		Name = "Teia do Horizonte",
		Duration = 10,
		Radius = 24,
		TickDamage = 11,
		TickInterval = 0.65,
		SlowFactor = 0.45,
		Color = Color3.fromRGB(245, 170, 220),
	},
	Nami = {
		Name = "Maré Selada",
		Duration = 9,
		Radius = 22,
		TickDamage = 12,
		TickInterval = 0.7,
		SlowFactor = 0.5,
		Color = Color3.fromRGB(160, 220, 255),
	},
	Kairo = {
		Name = "Procissão Sombria",
		Duration = 10,
		Radius = 20,
		TickDamage = 13,
		TickInterval = 0.7,
		SlowFactor = 0.48,
		Color = Color3.fromRGB(90, 80, 145),
	},
	Sora = {
		Name = "Olho do Vendaval",
		Duration = 8,
		Radius = 26,
		TickDamage = 12,
		TickInterval = 0.6,
		SlowFactor = 0.55,
		Color = Color3.fromRGB(190, 235, 250),
	},
	Daichi = {
		Name = "Fortaleza Mineral",
		Duration = 11,
		Radius = 18,
		TickDamage = 15,
		TickInterval = 0.8,
		SlowFactor = 0.4,
		Color = Color3.fromRGB(190, 190, 205),
	},
	Akari = {
		Name = "Aurora em Brasas",
		Duration = 9,
		Radius = 22,
		TickDamage = 16,
		TickInterval = 0.65,
		SlowFactor = 0.55,
		Color = Color3.fromRGB(255, 195, 95),
	},
	Toma = {
		Name = "Labirinto Prismático",
		Duration = 10,
		Radius = 20,
		TickDamage = 11,
		TickInterval = 0.75,
		SlowFactor = 0.42,
		Color = Color3.fromRGB(195, 220, 255),
	},
	Yori = {
		Name = "Réquiem Ressonante",
		Duration = 9,
		Radius = 21,
		TickDamage = 12,
		TickInterval = 0.7,
		SlowFactor = 0.5,
		Color = Color3.fromRGB(210, 190, 255),
	},
	Rei = {
		Name = "Trono do Zero",
		Duration = 11,
		Radius = 24,
		TickDamage = 14,
		TickInterval = 0.7,
		SlowFactor = 0.35,
		Color = Color3.fromRGB(210, 245, 255),
	},
	Hana = {
		Name = "Jardim Primordial",
		Duration = 10,
		Radius = 23,
		TickDamage = 13,
		TickInterval = 0.75,
		SlowFactor = 0.48,
		Color = Color3.fromRGB(145, 210, 155),
	},
	Kuro = {
		Name = "Céu Sem Constelações",
		Duration = 10,
		Radius = 25,
		TickDamage = 15,
		TickInterval = 0.65,
		SlowFactor = 0.5,
		Color = Color3.fromRGB(145, 130, 220),
	},
	Sena = {
		Name = "Singularidade Selada",
		Duration = 9,
		Radius = 20,
		TickDamage = 17,
		TickInterval = 0.7,
		SlowFactor = 0.4,
		Color = Color3.fromRGB(220, 205, 255),
	},
	Ryo = {
		Name = "Coroa da Tempestade",
		Duration = 9,
		Radius = 24,
		TickDamage = 16,
		TickInterval = 0.6,
		SlowFactor = 0.52,
		Color = Color3.fromRGB(255, 245, 165),
	},
	Vesper = {
		Name = "Eclipse Eterno",
		Duration = 12,
		Radius = 28,
		TickDamage = 18,
		TickInterval = 0.6,
		SlowFactor = 0.4,
		Color = Color3.fromRGB(215, 175, 255),
	},
	Orion = {
		Name = "Constelação do Fim",
		Duration = 12,
		Radius = 30,
		TickDamage = 17,
		TickInterval = 0.6,
		SlowFactor = 0.45,
		Color = Color3.fromRGB(190, 225, 255),
	},
	Astra = {
		Name = "Alvorada Radiante",
		Duration = 11,
		Radius = 27,
		TickDamage = 16,
		TickInterval = 0.65,
		SlowFactor = 0.48,
		Color = Color3.fromRGB(255, 250, 210),
	},
	Emi = {
		Name = "Santuário do Véu",
		Duration = 10,
		Radius = 20,
		TickDamage = 8,
		TickInterval = 0.9,
		SlowFactor = 0.65,
		Color = Color3.fromRGB(180, 250, 210),
	},
}

function DomainConfig.Get(characterId)
	local entry = DomainConfig.ByCharacter[characterId]
	if not entry then
		return nil
	end

	local defaults = DomainConfig.Defaults
	return {
		Name = entry.Name or "Campo Espiritual",
		Duration = entry.Duration or defaults.Duration,
		Radius = entry.Radius or defaults.Radius,
		TickInterval = entry.TickInterval or defaults.TickInterval,
		TickDamage = entry.TickDamage or defaults.TickDamage,
		SlowFactor = entry.SlowFactor or defaults.SlowFactor,
		OwnerSpeedBonus = entry.OwnerSpeedBonus or defaults.OwnerSpeedBonus,
		ExpandTime = entry.ExpandTime or defaults.ExpandTime,
		Color = entry.Color or Color3.fromRGB(180, 140, 255),
	}
end

return DomainConfig
