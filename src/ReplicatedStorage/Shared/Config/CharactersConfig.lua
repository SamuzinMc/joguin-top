local Characters = {
    Adept = {
        Id = "Adept", Name = "Aprendiz", Rarity = "Comum", Cost = 0,
        Description = "Um exorcista iniciante que domina impactos de energia.",
        Color = Color3.fromRGB(125, 190, 255), MaxEnergy = 100,
        BasicDamage = 18,
        Skills = {
            { Name = "Impacto Crescente", Description = "Um golpe concentrado.", Damage = 30, Range = 13, Radius = 0, Cooldown = 4, Energy = 12 },
            { Name = "Passo Veloz", Description = "Uma explosao curta de movimento e impacto.", Damage = 22, Range = 15, Radius = 5, Cooldown = 7, Energy = 18 },
            { Name = "Pulso Espiritual", Description = "Uma onda circular de energia.", Damage = 26, Range = 18, Radius = 8, Cooldown = 10, Energy = 25 },
            { Name = "Guarda Focada", Description = "Libera energia em uma explosao defensiva.", Damage = 38, Range = 12, Radius = 7, Cooldown = 13, Energy = 30 },
        },
        Ultimate = { Name = "Santuario Interior", Description = "Uma descarga de energia em grande area.", Damage = 75, Range = 24, Radius = 15, Cooldown = 45, Energy = 100 },
    },
    Riftweaver = {
        Id = "Riftweaver", Name = "Tecelao de Fendas", Rarity = "Lendario", Cost = 4200,
        Description = "Dobra distancias com cortes de espaco instavel.",
        Color = Color3.fromRGB(119, 205, 255), MaxEnergy = 120,
        BasicDamage = 22,
        Skills = {
            { Name = "Fenda Curta", Description = "Um corte espacial a media distancia.", Damage = 48, Range = 24, Radius = 3, Cooldown = 5, Energy = 18 },
            { Name = "Dobra de Passagem", Description = "Uma ruptura que atinge inimigos proximos.", Damage = 38, Range = 16, Radius = 8, Cooldown = 8, Energy = 24 },
            { Name = "Ponto de Colapso", Description = "Concentra energia em um ponto.", Damage = 72, Range = 20, Radius = 5, Cooldown = 13, Energy = 34 },
            { Name = "Vetor Reverso", Description = "Uma onda que afasta e atinge alvos.", Damage = 42, Range = 14, Radius = 11, Cooldown = 16, Energy = 30 },
        },
        Ultimate = { Name = "Horizonte Quebrado", Description = "Uma grande ruptura espacial.", Damage = 145, Range = 30, Radius = 19, Cooldown = 55, Energy = 120 },
    },
    Stormcaller = {
        Id = "Stormcaller", Name = "Dançarino da Tempestade", Rarity = "Epico", Cost = 2600,
        Description = "Canaliza descargas eletricas em sequencias rapidas.",
        Color = Color3.fromRGB(255, 231, 113), MaxEnergy = 110,
        BasicDamage = 20,
        Skills = {
            { Name = "Arco Eletrico", Description = "Uma descarga em linha curta.", Damage = 40, Range = 20, Radius = 4, Cooldown = 5, Energy = 16 },
            { Name = "Piso Trovejante", Description = "Energia se espalha pelo chao.", Damage = 36, Range = 15, Radius = 9, Cooldown = 8, Energy = 22 },
            { Name = "Lanca de Raio", Description = "Um disparo concentrado.", Damage = 62, Range = 28, Radius = 2, Cooldown = 11, Energy = 28 },
            { Name = "Carga Estatica", Description = "Uma explosao eletrica ao redor.", Damage = 48, Range = 13, Radius = 10, Cooldown = 15, Energy = 30 },
        },
        Ultimate = { Name = "Tempestade Celeste", Description = "Uma tempestade eletrica em grande area.", Damage = 120, Range = 28, Radius = 18, Cooldown = 52, Energy = 110 },
    },
    Marionettist = {
        Id = "Marionettist", Name = "Mestre das Marionetes", Rarity = "Raro", Cost = 1600,
        Description = "Usa fios de energia para prender e atingir alvos.",
        Color = Color3.fromRGB(207, 145, 255), MaxEnergy = 105,
        BasicDamage = 19,
        Skills = {
            { Name = "Fio Cortante", Description = "Um fio de energia alcanca um alvo.", Damage = 36, Range = 22, Radius = 2, Cooldown = 5, Energy = 15 },
            { Name = "No de Contencao", Description = "Uma rede atinge uma pequena area.", Damage = 30, Range = 17, Radius = 7, Cooldown = 8, Energy = 20 },
            { Name = "Replica Vazia", Description = "Uma marionete explode em energia.", Damage = 54, Range = 15, Radius = 8, Cooldown = 12, Energy = 29 },
            { Name = "Danca dos Fios", Description = "Varios fios atingem a area.", Damage = 46, Range = 20, Radius = 11, Cooldown = 15, Energy = 32 },
        },
        Ultimate = { Name = "Teatro do Abismo", Description = "Uma chuva de fios atinge uma area ampla.", Damage = 105, Range = 26, Radius = 17, Cooldown = 50, Energy = 105 },
    },
    EmberMonk = {
        Id = "EmberMonk", Name = "Monge das Cinzas", Rarity = "Especial", Cost = 6500,
        Description = "Controla brasas e ondas de calor sobrenatural.",
        Color = Color3.fromRGB(255, 125, 83), MaxEnergy = 130,
        BasicDamage = 25,
        Skills = {
            { Name = "Palma Incandescente", Description = "Um impacto envolto em brasas.", Damage = 55, Range = 14, Radius = 3, Cooldown = 5, Energy = 20 },
            { Name = "Circulo de Cinzas", Description = "Uma onda de calor circular.", Damage = 49, Range = 18, Radius = 10, Cooldown = 9, Energy = 28 },
            { Name = "Coluna de Brasa", Description = "Uma coluna de energia se ergue.", Damage = 80, Range = 22, Radius = 6, Cooldown = 14, Energy = 38 },
            { Name = "Manto Ardente", Description = "Uma descarga ao redor do usuario.", Damage = 65, Range = 14, Radius = 12, Cooldown = 17, Energy = 38 },
        },
        Ultimate = { Name = "Forja do Crepusculo", Description = "Uma erupcao de energia em grande escala.", Damage = 175, Range = 30, Radius = 20, Cooldown = 60, Energy = 130 },
    },
}

return Characters
