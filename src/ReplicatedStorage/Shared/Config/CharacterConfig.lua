local CharacterConfig = {}

CharacterConfig.RarityOrder = {
    "Comum",
    "Incomum",
    "Raro",
    "Épico",
    "Lendário",
    "Especial",
}

CharacterConfig.Characters = {
    Starter = {
        DisplayName = "Aprendiz Jujutsu",
        Rarity = "Comum",
        Weight = 0,
        Description = "Um estudante que está começando a controlar sua energia.",
        Skills = {
            { Name = "Impacto Amaldiçoado", Damage = 18, Range = 14, Radius = 0, Cooldown = 2.5, Color = Color3.fromRGB(143, 120, 190) },
            { Name = "Passo Rápido", Damage = 22, Range = 18, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(120, 170, 220) },
            { Name = "Onda de Energia", Damage = 28, Range = 20, Radius = 5, Cooldown = 8, Color = Color3.fromRGB(170, 120, 220) },
            { Name = "Explosão de Energia", Damage = 45, Range = 22, Radius = 8, Cooldown = 16, Color = Color3.fromRGB(220, 190, 255) },
        },
    },
    Yuji = {
        DisplayName = "Yuji Itadori",
        Rarity = "Raro",
        Weight = 180,
        Description = "Combate físico veloz e impactos de energia amaldiçoada.",
        Skills = {
            { Name = "Punho Divergente", Damage = 26, Range = 14, Radius = 0, Cooldown = 3, Color = Color3.fromRGB(210, 85, 90) },
            { Name = "Soco em Sequência", Damage = 34, Range = 16, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(235, 120, 100) },
            { Name = "Black Flash", Damage = 48, Range = 17, Radius = 4, Cooldown = 9, Color = Color3.fromRGB(35, 30, 50) },
            { Name = "Impacto Total", Damage = 82, Range = 20, Radius = 8, Cooldown = 18, Color = Color3.fromRGB(245, 95, 90) },
        },
    },
    Megumi = {
        DisplayName = "Megumi Fushiguro",
        Rarity = "Épico",
        Weight = 105,
        Description = "Invocações sombrias e ataques de médio alcance.",
        Skills = {
            { Name = "Cães Divinos", Damage = 32, Range = 22, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(70, 70, 105) },
            { Name = "Nue", Damage = 38, Range = 25, Radius = 5, Cooldown = 7, Color = Color3.fromRGB(125, 140, 200) },
            { Name = "Sapo", Damage = 28, Range = 18, Radius = 6, Cooldown = 8, Color = Color3.fromRGB(105, 155, 120) },
            { Name = "Jardim das Sombras", Damage = 100, Range = 25, Radius = 11, Cooldown = 22, Color = Color3.fromRGB(55, 45, 90) },
        },
    },
    Nobara = {
        DisplayName = "Nobara Kugisaki",
        Rarity = "Raro",
        Weight = 170,
        Description = "Ataques precisos que alcançam alvos à distância.",
        Skills = {
            { Name = "Boneco de Palha", Damage = 28, Range = 26, Radius = 0, Cooldown = 4, Color = Color3.fromRGB(190, 120, 130) },
            { Name = "Ressonância", Damage = 36, Range = 28, Radius = 4, Cooldown = 7, Color = Color3.fromRGB(220, 145, 155) },
            { Name = "Grampo", Damage = 44, Range = 24, Radius = 6, Cooldown = 9, Color = Color3.fromRGB(200, 100, 110) },
            { Name = "Ressonância Máxima", Damage = 88, Range = 30, Radius = 10, Cooldown = 20, Color = Color3.fromRGB(245, 170, 175) },
        },
    },
    Maki = {
        DisplayName = "Maki Zenin",
        Rarity = "Épico",
        Weight = 100,
        Description = "Especialista em combate corpo a corpo.",
        Skills = {
            { Name = "Investida", Damage = 34, Range = 15, Radius = 2, Cooldown = 4, Color = Color3.fromRGB(80, 160, 115) },
            { Name = "Combo Marcial", Damage = 42, Range = 14, Radius = 3, Cooldown = 6, Color = Color3.fromRGB(110, 185, 135) },
            { Name = "Quebra-Guarda", Damage = 54, Range = 13, Radius = 3, Cooldown = 9, Color = Color3.fromRGB(155, 210, 160) },
            { Name = "Ataque Implacável", Damage = 92, Range = 16, Radius = 6, Cooldown = 19, Color = Color3.fromRGB(185, 230, 180) },
        },
    },
    Inumaki = {
        DisplayName = "Toge Inumaki",
        Rarity = "Épico",
        Weight = 95,
        Description = "Comandos de voz que atingem grupos de inimigos.",
        Skills = {
            { Name = "Pare", Damage = 30, Range = 22, Radius = 5, Cooldown = 5, Color = Color3.fromRGB(165, 130, 200) },
            { Name = "Recuar", Damage = 38, Range = 23, Radius = 6, Cooldown = 7, Color = Color3.fromRGB(145, 120, 220) },
            { Name = "Explosão Vocal", Damage = 50, Range = 25, Radius = 7, Cooldown = 10, Color = Color3.fromRGB(185, 150, 235) },
            { Name = "Comando Máximo", Damage = 96, Range = 28, Radius = 12, Cooldown = 22, Color = Color3.fromRGB(215, 180, 255) },
        },
    },
    Panda = {
        DisplayName = "Panda",
        Rarity = "Raro",
        Weight = 145,
        Description = "Força e resistência para controlar o campo.",
        Skills = {
            { Name = "Soco Pesado", Damage = 32, Range = 13, Radius = 2, Cooldown = 4, Color = Color3.fromRGB(190, 190, 190) },
            { Name = "Investida Panda", Damage = 40, Range = 16, Radius = 4, Cooldown = 7, Color = Color3.fromRGB(155, 155, 175) },
            { Name = "Impacto no Solo", Damage = 48, Range = 13, Radius = 7, Cooldown = 10, Color = Color3.fromRGB(210, 210, 220) },
            { Name = "Modo Núcleo", Damage = 90, Range = 16, Radius = 10, Cooldown = 21, Color = Color3.fromRGB(235, 235, 245) },
        },
    },
    Nanami = {
        DisplayName = "Kento Nanami",
        Rarity = "Lendário",
        Weight = 55,
        Description = "Golpes calculados com grande precisão.",
        Skills = {
            { Name = "Proporção", Damage = 45, Range = 16, Radius = 0, Cooldown = 5, Color = Color3.fromRGB(210, 175, 100) },
            { Name = "Ponto Crítico", Damage = 58, Range = 17, Radius = 2, Cooldown = 8, Color = Color3.fromRGB(230, 195, 120) },
            { Name = "Hora Extra", Damage = 68, Range = 18, Radius = 4, Cooldown = 12, Color = Color3.fromRGB(245, 210, 145) },
            { Name = "Colapso", Damage = 115, Range = 20, Radius = 9, Cooldown = 24, Color = Color3.fromRGB(255, 225, 160) },
        },
    },
    Todo = {
        DisplayName = "Aoi Todo",
        Rarity = "Épico",
        Weight = 90,
        Description = "Movimentação imprevisível e ataques de impacto.",
        Skills = {
            { Name = "Boogie Woogie", Damage = 28, Range = 22, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(90, 140, 210) },
            { Name = "Soco Brutal", Damage = 46, Range = 14, Radius = 3, Cooldown = 7, Color = Color3.fromRGB(115, 160, 225) },
            { Name = "Sequência de Palmas", Damage = 54, Range = 20, Radius = 6, Cooldown = 10, Color = Color3.fromRGB(145, 185, 240) },
            { Name = "Combo Impossível", Damage = 98, Range = 22, Radius = 9, Cooldown = 22, Color = Color3.fromRGB(180, 210, 255) },
        },
    },
    Yuta = {
        DisplayName = "Yuta Okkotsu",
        Rarity = "Especial",
        Weight = 24,
        Description = "Grande reserva de energia e técnicas versáteis.",
        Skills = {
            { Name = "Rajada de Energia", Damage = 48, Range = 25, Radius = 3, Cooldown = 5, Color = Color3.fromRGB(160, 195, 255) },
            { Name = "Manifestação", Damage = 58, Range = 22, Radius = 6, Cooldown = 8, Color = Color3.fromRGB(180, 205, 255) },
            { Name = "Cópia", Damage = 72, Range = 24, Radius = 5, Cooldown = 12, Color = Color3.fromRGB(205, 220, 255) },
            { Name = "Vínculo Completo", Damage = 145, Range = 28, Radius = 12, Cooldown = 26, Color = Color3.fromRGB(225, 235, 255) },
        },
    },
    Gojo = {
        DisplayName = "Satoru Gojo",
        Rarity = "Especial",
        Weight = 18,
        Description = "Controle espacial e ataques de energia concentrada.",
        Skills = {
            { Name = "Azul", Damage = 54, Range = 26, Radius = 6, Cooldown = 6, Color = Color3.fromRGB(75, 145, 255) },
            { Name = "Vermelho", Damage = 68, Range = 27, Radius = 7, Cooldown = 9, Color = Color3.fromRGB(255, 90, 100) },
            { Name = "Infinito", Damage = 42, Range = 12, Radius = 8, Cooldown = 12, Color = Color3.fromRGB(130, 190, 255) },
            { Name = "Roxo", Damage = 165, Range = 34, Radius = 13, Cooldown = 30, Color = Color3.fromRGB(175, 115, 255) },
        },
    },
    Sukuna = {
        DisplayName = "Ryomen Sukuna",
        Rarity = "Especial",
        Weight = 16,
        Description = "Cortes de energia e uma técnica de área devastadora.",
        Skills = {
            { Name = "Desmantelar", Damage = 55, Range = 28, Radius = 2, Cooldown = 6, Color = Color3.fromRGB(200, 70, 80) },
            { Name = "Cleave", Damage = 72, Range = 17, Radius = 4, Cooldown = 9, Color = Color3.fromRGB(220, 85, 95) },
            { Name = "Chama", Damage = 86, Range = 30, Radius = 8, Cooldown = 14, Color = Color3.fromRGB(255, 135, 65) },
            { Name = "Santuário Malevolente", Damage = 180, Range = 32, Radius = 15, Cooldown = 32, Color = Color3.fromRGB(180, 40, 65) },
        },
    },
    Mahito = {
        DisplayName = "Mahito",
        Rarity = "Lendário",
        Weight = 42,
        Description = "Manipulação de forma e ataques de curto alcance.",
        Skills = {
            { Name = "Toque Mutável", Damage = 48, Range = 12, Radius = 2, Cooldown = 5, Color = Color3.fromRGB(100, 160, 190) },
            { Name = "Distorção", Damage = 56, Range = 18, Radius = 5, Cooldown = 8, Color = Color3.fromRGB(120, 185, 210) },
            { Name = "Forma Evoluída", Damage = 78, Range = 16, Radius = 7, Cooldown = 13, Color = Color3.fromRGB(145, 210, 225) },
            { Name = "Autoperfeição", Damage = 138, Range = 22, Radius = 12, Cooldown = 28, Color = Color3.fromRGB(175, 230, 245) },
        },
    },
    Jogo = {
        DisplayName = "Jogo",
        Rarity = "Lendário",
        Weight = 38,
        Description = "Técnicas de calor e explosões em área.",
        Skills = {
            { Name = "Brasa", Damage = 50, Range = 22, Radius = 4, Cooldown = 5, Color = Color3.fromRGB(255, 120, 50) },
            { Name = "Erupção", Damage = 65, Range = 24, Radius = 7, Cooldown = 8, Color = Color3.fromRGB(255, 95, 35) },
            { Name = "Meteoro", Damage = 90, Range = 28, Radius = 9, Cooldown = 14, Color = Color3.fromRGB(255, 155, 55) },
            { Name = "Caixão da Montanha de Ferro", Damage = 150, Range = 30, Radius = 14, Cooldown = 30, Color = Color3.fromRGB(255, 175, 75) },
        },
    },
    Choso = {
        DisplayName = "Choso",
        Rarity = "Épico",
        Weight = 82,
        Description = "Ataques concentrados de médio e longo alcance.",
        Skills = {
            { Name = "Convergência", Damage = 40, Range = 25, Radius = 2, Cooldown = 5, Color = Color3.fromRGB(175, 55, 75) },
            { Name = "Perfuração", Damage = 52, Range = 30, Radius = 2, Cooldown = 8, Color = Color3.fromRGB(205, 65, 85) },
            { Name = "Supernova", Damage = 65, Range = 23, Radius = 8, Cooldown = 12, Color = Color3.fromRGB(225, 80, 105) },
            { Name = "Sangue Explosivo", Damage = 110, Range = 30, Radius = 12, Cooldown = 24, Color = Color3.fromRGB(245, 100, 120) },
        },
    },
    Toji = {
        DisplayName = "Toji Fushiguro",
        Rarity = "Especial",
        Weight = 20,
        Description = "Velocidade, precisão e força física extraordinária.",
        Skills = {
            { Name = "Passo do Caçador", Damage = 48, Range = 18, Radius = 2, Cooldown = 5, Color = Color3.fromRGB(120, 145, 130) },
            { Name = "Combo Relâmpago", Damage = 62, Range = 16, Radius = 4, Cooldown = 8, Color = Color3.fromRGB(145, 170, 150) },
            { Name = "Impacto Pesado", Damage = 80, Range = 18, Radius = 5, Cooldown = 12, Color = Color3.fromRGB(170, 195, 175) },
            { Name = "Caçador Implacável", Damage = 155, Range = 20, Radius = 10, Cooldown = 28, Color = Color3.fromRGB(195, 220, 200) },
        },
    },
    Geto = {
        DisplayName = "Suguru Geto",
        Rarity = "Lendário",
        Weight = 40,
        Description = "Comanda energia e espíritos para pressionar vários alvos.",
        Skills = {
            { Name = "Espírito Guardião", Damage = 45, Range = 22, Radius = 4, Cooldown = 5, Color = Color3.fromRGB(90, 110, 150) },
            { Name = "Rajada de Espíritos", Damage = 58, Range = 25, Radius = 6, Cooldown = 8, Color = Color3.fromRGB(110, 130, 175) },
            { Name = "Onda Amaldiçoada", Damage = 75, Range = 28, Radius = 8, Cooldown = 13, Color = Color3.fromRGB(135, 155, 200) },
            { Name = "Uzumaki", Damage = 140, Range = 32, Radius = 12, Cooldown = 28, Color = Color3.fromRGB(165, 185, 225) },
        },
    },
    Hakari = {
        DisplayName = "Kinji Hakari",
        Rarity = "Especial",
        Weight = 19,
        Description = "Um lutador de ritmo agressivo que cresce durante o confronto.",
        Skills = {
            { Name = "Sequência de Apostas", Damage = 52, Range = 15, Radius = 2, Cooldown = 5, Color = Color3.fromRGB(210, 175, 100) },
            { Name = "Impacto de Sorte", Damage = 66, Range = 18, Radius = 4, Cooldown = 8, Color = Color3.fromRGB(230, 195, 120) },
            { Name = "Pressão Contínua", Damage = 80, Range = 16, Radius = 5, Cooldown = 13, Color = Color3.fromRGB(245, 210, 145) },
            { Name = "Jackpot", Damage = 150, Range = 20, Radius = 12, Cooldown = 29, Color = Color3.fromRGB(255, 220, 150) },
        },
    },
    Yuki = {
        DisplayName = "Yuki Tsukumo",
        Rarity = "Especial",
        Weight = 17,
        Description = "Combina mobilidade e golpes de grande impacto.",
        Skills = {
            { Name = "Massa Virtual", Damage = 58, Range = 16, Radius = 3, Cooldown = 6, Color = Color3.fromRGB(140, 185, 235) },
            { Name = "Investida Estelar", Damage = 72, Range = 20, Radius = 5, Cooldown = 9, Color = Color3.fromRGB(160, 200, 245) },
            { Name = "Impacto Gravitacional", Damage = 94, Range = 18, Radius = 8, Cooldown = 14, Color = Color3.fromRGB(185, 220, 255) },
            { Name = "Colisão Cósmica", Damage = 170, Range = 24, Radius = 14, Cooldown = 30, Color = Color3.fromRGB(210, 235, 255) },
        },
    },
    Kenjaku = {
        DisplayName = "Kenjaku",
        Rarity = "Especial",
        Weight = 15,
        Description = "Controla diferentes formas de energia e pressão de área.",
        Skills = {
            { Name = "Rajada Manipulada", Damage = 54, Range = 26, Radius = 4, Cooldown = 6, Color = Color3.fromRGB(115, 100, 160) },
            { Name = "Barreira Amaldiçoada", Damage = 62, Range = 20, Radius = 7, Cooldown = 10, Color = Color3.fromRGB(135, 120, 185) },
            { Name = "Espírito Invocado", Damage = 88, Range = 25, Radius = 8, Cooldown = 14, Color = Color3.fromRGB(155, 140, 205) },
            { Name = "Comando Supremo", Damage = 165, Range = 30, Radius = 14, Cooldown = 30, Color = Color3.fromRGB(185, 170, 230) },
        },
    },
    MeiMei = {
        DisplayName = "Mei Mei",
        Rarity = "Lendário",
        Weight = 36,
        Description = "Ataques calculados e pressão de média distância.",
        Skills = {
            { Name = "Comando de Corvos", Damage = 44, Range = 25, Radius = 4, Cooldown = 5, Color = Color3.fromRGB(75, 80, 100) },
            { Name = "Investida Precisa", Damage = 55, Range = 18, Radius = 2, Cooldown = 8, Color = Color3.fromRGB(100, 105, 130) },
            { Name = "Enxame", Damage = 68, Range = 28, Radius = 8, Cooldown = 12, Color = Color3.fromRGB(125, 130, 155) },
            { Name = "Ataque do Corvo", Damage = 125, Range = 32, Radius = 12, Cooldown = 25, Color = Color3.fromRGB(155, 160, 185) },
        },
    },
    Kamo = {
        DisplayName = "Noritoshi Kamo",
        Rarity = "Épico",
        Weight = 70,
        Description = "Técnicas de sangue com foco em precisão.",
        Skills = {
            { Name = "Disparo Concentrado", Damage = 38, Range = 27, Radius = 1, Cooldown = 5, Color = Color3.fromRGB(155, 50, 75) },
            { Name = "Trajetória Carmesim", Damage = 48, Range = 29, Radius = 2, Cooldown = 7, Color = Color3.fromRGB(185, 60, 85) },
            { Name = "Rajada Rubra", Damage = 60, Range = 25, Radius = 6, Cooldown = 10, Color = Color3.fromRGB(210, 75, 100) },
            { Name = "Chuva Carmesim", Damage = 112, Range = 30, Radius = 10, Cooldown = 23, Color = Color3.fromRGB(235, 100, 125) },
        },
    },
    Miwa = {
        DisplayName = "Kasumi Miwa",
        Rarity = "Raro",
        Weight = 135,
        Description = "Estilo defensivo e contra-ataques rápidos.",
        Skills = {
            { Name = "Corte Rápido", Damage = 27, Range = 13, Radius = 1, Cooldown = 4, Color = Color3.fromRGB(115, 160, 210) },
            { Name = "Postura Simples", Damage = 33, Range = 12, Radius = 3, Cooldown = 7, Color = Color3.fromRGB(135, 180, 225) },
            { Name = "Contra-ataque", Damage = 42, Range = 14, Radius = 3, Cooldown = 9, Color = Color3.fromRGB(155, 195, 235) },
            { Name = "Corte de Alta Velocidade", Damage = 78, Range = 17, Radius = 7, Cooldown = 19, Color = Color3.fromRGB(180, 215, 250) },
        },
    },
    Hanami = {
        DisplayName = "Hanami",
        Rarity = "Lendário",
        Weight = 34,
        Description = "Energia natural, raízes e ataques de área.",
        Skills = {
            { Name = "Raízes", Damage = 44, Range = 20, Radius = 5, Cooldown = 5, Color = Color3.fromRGB(75, 145, 95) },
            { Name = "Broto Amaldiçoado", Damage = 56, Range = 23, Radius = 6, Cooldown = 8, Color = Color3.fromRGB(95, 165, 110) },
            { Name = "Onda da Floresta", Damage = 72, Range = 25, Radius = 9, Cooldown = 13, Color = Color3.fromRGB(115, 185, 130) },
            { Name = "Jardim Devastador", Damage = 132, Range = 29, Radius = 13, Cooldown = 27, Color = Color3.fromRGB(145, 210, 155) },
        },
    },
    Dagon = {
        DisplayName = "Dagon",
        Rarity = "Lendário",
        Weight = 32,
        Description = "Pressão em área com energia de maré.",
        Skills = {
            { Name = "Onda Crescente", Damage = 46, Range = 23, Radius = 5, Cooldown = 6, Color = Color3.fromRGB(70, 145, 190) },
            { Name = "Redemoinho", Damage = 58, Range = 22, Radius = 7, Cooldown = 9, Color = Color3.fromRGB(90, 165, 210) },
            { Name = "Maré Profunda", Damage = 78, Range = 26, Radius = 9, Cooldown = 14, Color = Color3.fromRGB(110, 185, 230) },
            { Name = "Domínio Oceânico", Damage = 140, Range = 30, Radius = 14, Cooldown = 28, Color = Color3.fromRGB(135, 205, 245) },
        },
    },
    Uraume = {
        DisplayName = "Uraume",
        Rarity = "Lendário",
        Weight = 31,
        Description = "Controle de área e técnicas de gelo.",
        Skills = {
            { Name = "Lança de Gelo", Damage = 46, Range = 28, Radius = 2, Cooldown = 5, Color = Color3.fromRGB(135, 215, 245) },
            { Name = "Nevasca", Damage = 58, Range = 24, Radius = 7, Cooldown = 9, Color = Color3.fromRGB(160, 225, 250) },
            { Name = "Prisão Congelante", Damage = 74, Range = 22, Radius = 8, Cooldown = 13, Color = Color3.fromRGB(185, 235, 255) },
            { Name = "Campo Glacial", Damage = 136, Range = 30, Radius = 13, Cooldown = 27, Color = Color3.fromRGB(210, 245, 255) },
        },
    },
    Higuruma = {
        DisplayName = "Hiromi Higuruma",
        Rarity = "Especial",
        Weight = 17,
        Description = "Técnicas de julgamento e controle do adversário.",
        Skills = {
            { Name = "Martelo", Damage = 52, Range = 16, Radius = 2, Cooldown = 6, Color = Color3.fromRGB(180, 150, 105) },
            { Name = "Sentença", Damage = 64, Range = 20, Radius = 4, Cooldown = 9, Color = Color3.fromRGB(200, 170, 120) },
            { Name = "Julgamento", Damage = 82, Range = 22, Radius = 7, Cooldown = 14, Color = Color3.fromRGB(220, 190, 140) },
            { Name = "Veredito Final", Damage = 150, Range = 25, Radius = 12, Cooldown = 29, Color = Color3.fromRGB(240, 210, 160) },
        },
    },
}

function CharacterConfig.Get(characterId)
    return CharacterConfig.Characters[characterId]
end

function CharacterConfig.GetGachaEntries()
    local entries = {}
    for id, character in pairs(CharacterConfig.Characters) do
        if character.Weight and character.Weight > 0 then
            table.insert(entries, {
                Id = id,
                DisplayName = character.DisplayName,
                Rarity = character.Rarity,
                Weight = character.Weight,
            })
        end
    end
    return entries
end

return CharacterConfig
