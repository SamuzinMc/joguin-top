-- Replace zero values with animation asset IDs that your team owns or is licensed to use.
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
    Yuji = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Megumi = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Nobara = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Gojo = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
    Sukuna = { BasicAttack = 0, Abilities = { [1] = 0, [2] = 0, [3] = 0, [4] = 0 } },
}

return AnimationConfig
