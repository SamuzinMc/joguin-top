local CharacterConfig = {}

CharacterConfig.RarityOrder = {
    "Comum",
    "Incomum",
    "Raro",
    "Épico",
    "Lendário",
    "Especial",
}

-- Original roster created for Eclipse RPG. Add only characters and moves the team owns.
CharacterConfig.Characters = {
    Starter = {
        DisplayName = "Aprendiz do Véu",
        Rarity = "Comum",
        Description = "Um novo guardião que aprendeu a concentrar energia espiritual.",
        Skills = {
            { Name = "Pulso Inicial", Damage = 18, Range = 14, Radius = 0, Cooldown = 2.5, Color = Color3.fromRGB(143, 120, 190) },
            { Name = "Passo de Bruma", Damage = 22, Range = 18, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(120, 170, 220) },
            { Name = "Onda Etérea", Damage = 28, Range = 20, Radius = 5, Cooldown = 8, Color = Color3.fromRGB(170, 120, 220) },
            { Name = "Ruptura do Véu", Damage = 45, Range = 22, Radius = 8, Cooldown = 16, Color = Color3.fromRGB(220, 190, 255) },
        },
    },
    Ren = {
        DisplayName = "Ren, Punho Ressonante",
        Rarity = "Raro",
        Description = "Um combatente de curta distância que amplifica o impacto de cada movimento.",
        Skills = {
            { Name = "Eco de Impacto", Damage = 26, Range = 14, Radius = 0, Cooldown = 3, Color = Color3.fromRGB(210, 85, 90) },
            { Name = "Sequência Sísmica", Damage = 34, Range = 16, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(235, 120, 100) },
            { Name = "Ressonância Negra", Damage = 48, Range = 17, Radius = 4, Cooldown = 9, Color = Color3.fromRGB(55, 35, 75) },
            { Name = "Colisão de Núcleo", Damage = 82, Range = 20, Radius = 8, Cooldown = 18, Color = Color3.fromRGB(245, 95, 90) },
        },
    },
    Mika = {
        DisplayName = "Mika, Tecelã de Fios",
        Rarity = "Raro",
        Description = "Controla fios de energia que alcançam alvos em diferentes ângulos.",
        Skills = {
            { Name = "Fio Condutor", Damage = 28, Range = 26, Radius = 0, Cooldown = 4, Color = Color3.fromRGB(190, 120, 190) },
            { Name = "Laço Prismático", Damage = 36, Range = 28, Radius = 4, Cooldown = 7, Color = Color3.fromRGB(220, 145, 195) },
            { Name = "Trama Cortante", Damage = 44, Range = 24, Radius = 6, Cooldown = 9, Color = Color3.fromRGB(200, 100, 175) },
            { Name = "Teia de Mil Ecos", Damage = 88, Range = 30, Radius = 10, Cooldown = 20, Color = Color3.fromRGB(245, 170, 220) },
        },
    },
    Nami = {
        DisplayName = "Nami, Condutora das Marés",
        Rarity = "Raro",
        Description = "Usa correntes de água espiritual para controlar o espaço.",
        Skills = {
            { Name = "Jato Lunar", Damage = 30, Range = 22, Radius = 5, Cooldown = 5, Color = Color3.fromRGB(90, 155, 220) },
            { Name = "Correnteza", Damage = 38, Range = 23, Radius = 6, Cooldown = 7, Color = Color3.fromRGB(110, 175, 230) },
            { Name = "Espiral Azul", Damage = 50, Range = 25, Radius = 7, Cooldown = 10, Color = Color3.fromRGB(130, 195, 245) },
            { Name = "Maré Ascendente", Damage = 96, Range = 28, Radius = 12, Cooldown = 22, Color = Color3.fromRGB(160, 220, 255) },
        },
    },
    Kairo = {
        DisplayName = "Kairo, Pastor das Sombras",
        Rarity = "Épico",
        Description = "Invoca formas sombrias que cercam e pressionam os inimigos.",
        Skills = {
            { Name = "Lobo de Sombra", Damage = 32, Range = 22, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(70, 70, 105) },
            { Name = "Corvo Espectral", Damage = 38, Range = 25, Radius = 5, Cooldown = 7, Color = Color3.fromRGB(125, 140, 200) },
            { Name = "Manto Sombrio", Damage = 44, Range = 18, Radius = 6, Cooldown = 8, Color = Color3.fromRGB(90, 80, 135) },
            { Name = "Círculo do Eclipse", Damage = 100, Range = 25, Radius = 11, Cooldown = 22, Color = Color3.fromRGB(55, 45, 90) },
        },
    },
    Sora = {
        DisplayName = "Sora, Dançarina do Vendaval",
        Rarity = "Épico",
        Description = "Movimenta correntes de ar para atingir vários alvos.",
        Skills = {
            { Name = "Lâmina de Vento", Damage = 35, Range = 24, Radius = 2, Cooldown = 5, Color = Color3.fromRGB(125, 190, 215) },
            { Name = "Salto de Corrente", Damage = 44, Range = 20, Radius = 4, Cooldown = 7, Color = Color3.fromRGB(145, 210, 230) },
            { Name = "Turbilhão", Damage = 56, Range = 25, Radius = 8, Cooldown = 11, Color = Color3.fromRGB(165, 220, 240) },
            { Name = "Ciclone Celeste", Damage = 104, Range = 30, Radius = 12, Cooldown = 23, Color = Color3.fromRGB(190, 235, 250) },
        },
    },
    Daichi = {
        DisplayName = "Daichi, Guardião de Pedra",
        Rarity = "Épico",
        Description = "Cria impactos de energia mineral e protege o próprio espaço.",
        Skills = {
            { Name = "Punho de Granito", Damage = 34, Range = 15, Radius = 2, Cooldown = 4, Color = Color3.fromRGB(120, 130, 145) },
            { Name = "Muralha Ascendente", Damage = 42, Range = 18, Radius = 4, Cooldown = 7, Color = Color3.fromRGB(145, 150, 165) },
            { Name = "Abalo de Rocha", Damage = 54, Range = 18, Radius = 7, Cooldown = 10, Color = Color3.fromRGB(165, 165, 180) },
            { Name = "Colosso Mineral", Damage = 102, Range = 22, Radius = 10, Cooldown = 22, Color = Color3.fromRGB(190, 190, 205) },
        },
    },
    Akari = {
        DisplayName = "Akari, Chama da Aurora",
        Rarity = "Épico",
        Description = "Concentra energia térmica em ataques explosivos.",
        Skills = {
            { Name = "Faísca Dourada", Damage = 36, Range = 22, Radius = 4, Cooldown = 5, Color = Color3.fromRGB(255, 145, 65) },
            { Name = "Arco Flamejante", Damage = 48, Range = 24, Radius = 7, Cooldown = 8, Color = Color3.fromRGB(255, 115, 45) },
            { Name = "Chuva de Brasas", Damage = 62, Range = 27, Radius = 9, Cooldown = 12, Color = Color3.fromRGB(255, 165, 75) },
            { Name = "Sol Interior", Damage = 112, Range = 30, Radius = 13, Cooldown = 24, Color = Color3.fromRGB(255, 195, 95) },
        },
    },
    Toma = {
        DisplayName = "Toma, Arquiteto de Barreiras",
        Rarity = "Épico",
        Description = "Constrói campos de energia e ondas de repulsão.",
        Skills = {
            { Name = "Parede de Luz", Damage = 34, Range = 20, Radius = 4, Cooldown = 5, Color = Color3.fromRGB(120, 155, 220) },
            { Name = "Prisma Defletor", Damage = 42, Range = 22, Radius = 6, Cooldown = 8, Color = Color3.fromRGB(145, 175, 235) },
            { Name = "Cúpula Reativa", Damage = 58, Range = 24, Radius = 8, Cooldown = 12, Color = Color3.fromRGB(165, 195, 245) },
            { Name = "Labirinto Prismático", Damage = 108, Range = 28, Radius = 12, Cooldown = 24, Color = Color3.fromRGB(195, 220, 255) },
        },
    },
    Yori = {
        DisplayName = "Yori, Guardião dos Ecos",
        Rarity = "Épico",
        Description = "Canaliza vibrações para afastar e interromper inimigos.",
        Skills = {
            { Name = "Nota Grave", Damage = 30, Range = 22, Radius = 5, Cooldown = 5, Color = Color3.fromRGB(145, 120, 200) },
            { Name = "Pulso Harmônico", Damage = 38, Range = 23, Radius = 6, Cooldown = 7, Color = Color3.fromRGB(165, 140, 220) },
            { Name = "Onda de Frequência", Damage = 52, Range = 25, Radius = 7, Cooldown = 10, Color = Color3.fromRGB(185, 160, 235) },
            { Name = "Sinfonia do Vazio", Damage = 96, Range = 28, Radius = 12, Cooldown = 22, Color = Color3.fromRGB(210, 190, 255) },
        },
    },
    Rei = {
        DisplayName = "Rei, Monge do Inverno",
        Rarity = "Lendário",
        Description = "Controla a temperatura e restringe grandes áreas.",
        Skills = {
            { Name = "Agulha de Geada", Damage = 46, Range = 28, Radius = 2, Cooldown = 5, Color = Color3.fromRGB(135, 215, 245) },
            { Name = "Nevasca Prateada", Damage = 58, Range = 24, Radius = 7, Cooldown = 9, Color = Color3.fromRGB(160, 225, 250) },
            { Name = "Prisão de Cristal", Damage = 74, Range = 22, Radius = 8, Cooldown = 13, Color = Color3.fromRGB(185, 235, 255) },
            { Name = "Trono Glacial", Damage = 136, Range = 30, Radius = 13, Cooldown = 27, Color = Color3.fromRGB(210, 245, 255) },
        },
    },
    Hana = {
        DisplayName = "Hana, Oráculo das Raízes",
        Rarity = "Lendário",
        Description = "Faz brotar estruturas de energia que cercam o campo.",
        Skills = {
            { Name = "Raízes Errantes", Damage = 44, Range = 20, Radius = 5, Cooldown = 5, Color = Color3.fromRGB(75, 145, 95) },
            { Name = "Broto Luminar", Damage = 56, Range = 23, Radius = 6, Cooldown = 8, Color = Color3.fromRGB(95, 165, 110) },
            { Name = "Onda de Seiva", Damage = 72, Range = 25, Radius = 9, Cooldown = 13, Color = Color3.fromRGB(115, 185, 130) },
            { Name = "Santuário Verdejante", Damage = 132, Range = 29, Radius = 13, Cooldown = 27, Color = Color3.fromRGB(145, 210, 155) },
        },
    },
    Kuro = {
        DisplayName = "Kuro, Astrônomo do Breu",
        Rarity = "Lendário",
        Description = "Desenha constelações sombrias para atacar vários alvos.",
        Skills = {
            { Name = "Estrela Obscura", Damage = 48, Range = 24, Radius = 4, Cooldown = 5, Color = Color3.fromRGB(75, 65, 125) },
            { Name = "Órbita Sombria", Damage = 60, Range = 22, Radius = 7, Cooldown = 9, Color = Color3.fromRGB(95, 85, 155) },
            { Name = "Chuva de Fragmentos", Damage = 78, Range = 27, Radius = 9, Cooldown = 14, Color = Color3.fromRGB(115, 105, 185) },
            { Name = "Noite Sem Estrelas", Damage = 142, Range = 31, Radius = 14, Cooldown = 28, Color = Color3.fromRGB(145, 130, 220) },
        },
    },
    Sena = {
        DisplayName = "Sena, Cartógrafa Gravitacional",
        Rarity = "Lendário",
        Description = "Manipula a atração de objetos e concentra impactos.",
        Skills = {
            { Name = "Ponto de Massa", Damage = 48, Range = 18, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(170, 145, 220) },
            { Name = "Órbita Invertida", Damage = 60, Range = 22, Radius = 5, Cooldown = 8, Color = Color3.fromRGB(185, 160, 235) },
            { Name = "Campo de Pressão", Damage = 80, Range = 23, Radius = 8, Cooldown = 13, Color = Color3.fromRGB(200, 180, 245) },
            { Name = "Colapso Celeste", Damage = 150, Range = 28, Radius = 13, Cooldown = 28, Color = Color3.fromRGB(220, 205, 255) },
        },
    },
    Ryo = {
        DisplayName = "Ryo, Muralha do Trovão",
        Rarity = "Lendário",
        Description = "Converte energia em descargas de grande alcance.",
        Skills = {
            { Name = "Centelha", Damage = 50, Range = 25, Radius = 2, Cooldown = 5, Color = Color3.fromRGB(225, 210, 95) },
            { Name = "Arco Elétrico", Damage = 62, Range = 27, Radius = 5, Cooldown = 8, Color = Color3.fromRGB(240, 220, 110) },
            { Name = "Tempestade Curta", Damage = 84, Range = 26, Radius = 9, Cooldown = 13, Color = Color3.fromRGB(255, 235, 130) },
            { Name = "Coração da Tempestade", Damage = 148, Range = 32, Radius = 13, Cooldown = 27, Color = Color3.fromRGB(255, 245, 165) },
        },
    },
    Vesper = {
        DisplayName = "Vesper, Arauto do Eclipse",
        Rarity = "Especial",
        Description = "Combina luz e vazio em técnicas de enorme alcance.",
        Skills = {
            { Name = "Lança Crepuscular", Damage = 54, Range = 26, Radius = 6, Cooldown = 6, Color = Color3.fromRGB(105, 125, 220) },
            { Name = "Contraluz", Damage = 68, Range = 27, Radius = 7, Cooldown = 9, Color = Color3.fromRGB(160, 100, 220) },
            { Name = "Horizonte Partido", Damage = 92, Range = 28, Radius = 9, Cooldown = 14, Color = Color3.fromRGB(185, 125, 245) },
            { Name = "Eclipse Absoluto", Damage = 172, Range = 34, Radius = 14, Cooldown = 30, Color = Color3.fromRGB(215, 175, 255) },
        },
    },
    Orion = {
        DisplayName = "Orion, Vigia das Constelações",
        Rarity = "Especial",
        Description = "Marca pontos no espaço e os conecta em ataques concentrados.",
        Skills = {
            { Name = "Marca Astral", Damage = 55, Range = 26, Radius = 3, Cooldown = 6, Color = Color3.fromRGB(100, 160, 230) },
            { Name = "Linha de Órion", Damage = 70, Range = 29, Radius = 5, Cooldown = 9, Color = Color3.fromRGB(125, 180, 245) },
            { Name = "Chuva Celeste", Damage = 95, Range = 30, Radius = 10, Cooldown = 15, Color = Color3.fromRGB(155, 200, 255) },
            { Name = "Coroa das Estrelas", Damage = 178, Range = 35, Radius = 15, Cooldown = 31, Color = Color3.fromRGB(190, 225, 255) },
        },
    },
    Astra = {
        DisplayName = "Astra, Sentinela do Alvorecer",
        Rarity = "Especial",
        Description = "Canaliza luz astral para marcar e atingir diversos pontos.",
        Skills = {
            { Name = "Raio Matinal", Damage = 54, Range = 26, Radius = 3, Cooldown = 6, Color = Color3.fromRGB(255, 220, 140) },
            { Name = "Círculo Radiante", Damage = 68, Range = 24, Radius = 7, Cooldown = 9, Color = Color3.fromRGB(255, 230, 160) },
            { Name = "Aurora Ascendente", Damage = 92, Range = 30, Radius = 10, Cooldown = 15, Color = Color3.fromRGB(255, 240, 185) },
            { Name = "Alvorada Infinita", Damage = 170, Range = 34, Radius = 14, Cooldown = 30, Color = Color3.fromRGB(255, 250, 210) },
        },
    },
    Emi = {
        DisplayName = "Emi, Curandeira do Véu",
        Rarity = "Raro",
        Description = "Especialista em suporte e pulsos de proteção.",
        Skills = {
            { Name = "Pulso Restaurador", Damage = 24, Range = 14, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(100, 205, 160) },
            { Name = "Barreira Serena", Damage = 32, Range = 18, Radius = 5, Cooldown = 8, Color = Color3.fromRGB(125, 220, 175) },
            { Name = "Onda Vital", Damage = 42, Range = 22, Radius = 7, Cooldown = 11, Color = Color3.fromRGB(150, 235, 190) },
            { Name = "Renovação Radiante", Damage = 82, Range = 25, Radius = 11, Cooldown = 21, Color = Color3.fromRGB(180, 250, 210) },
        },
    },
}

function CharacterConfig.Get(characterId)
    return CharacterConfig.Characters[characterId]
end

function CharacterConfig.GetRoster()
    return CharacterConfig.Characters
end

return CharacterConfig
