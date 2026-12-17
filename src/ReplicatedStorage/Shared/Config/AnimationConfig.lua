-- Replace zero values with animation asset IDs created by your team.
-- When an ID is zero, the client uses the procedural swing fallback.
local AnimationConfig = {}

AnimationConfig.Default = {
    BasicAttack = 0,
    Abilities = {
        [1] = 0,
        [2] = 0,
        [3] = 0,
        [4] = 0,
    },
}

AnimationConfig.Characters = {
    Starter = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Ren = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Mika = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Kairo = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Akari = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Rei = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Vesper = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Orion = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
}

return AnimationConfig
