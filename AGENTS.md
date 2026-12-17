# JujutsuRPG — Agent Development Rules

## Product scope
Build a Roblox action RPG with campaign quests, instanced PvE dungeons, fair earned-currency progression, character techniques, a rotating Yen shop, fixed permanent Game Pass offers, and an opt-in PvP arena.

The project is a fan-inspired experience. Do not add copied anime footage, manga panels, ripped models, ripped audio, logos, or other unlicensed assets. Use original placeholder geometry and only assets the team owns or is licensed to use.

## Source of truth
- Luau source under `src/` is authoritative.
- `default.project.json` is the Rojo mapping.
- Roblox Studio is the runtime/test environment.
- GitHub `main` is the shared source of truth.
- Never claim a Roblox Studio test passed unless it was actually run in Studio.

## Architecture
- Server-owned systems live in `src/ServerScriptService/Services`.
- Shared configuration and pure utilities live in `src/ReplicatedStorage/Shared`.
- Client presentation and input live in `src/StarterPlayer/StarterPlayerScripts`.
- Server services are required and initialized explicitly from `Bootstrap.server.lua`.
- Avoid circular service dependencies. Pass dependencies through `Init` or `Start`.
- Keep the game playable with placeholder parts and no third-party assets.

## Security
- Treat every client payload as untrusted.
- Validate types, ranges, ownership, distance, cooldown, state, and permissions on the server.
- Do not accept client-supplied damage, currency, XP, drops, character ownership, or purchase success.
- Use server-side MarketplaceService verification for fixed purchases.
- Gacha uses earned Yen only. Never sell random rolls, pity boosts, luck boosts, or spin tickets for Robux.
- Keep DataStore access on the server and use UpdateAsync for profile writes.

## Roblox runtime
- Use Roblox APIs documented by Creator Hub.
- Guard DataStore calls with pcall and provide a temporary Studio fallback.
- Clean up per-player connections, cooldowns, and session folders on leave.
- Use CollectionService tags and attributes for owned NPCs and encounter state.
- Keep expensive loops bounded and use task.wait/Heartbeat appropriately.
- UI must work with mouse, touch, and keyboard.

## Workflow
1. Inspect the current tree and relevant scripts before editing.
2. Make a focused change with a clear commit message.
3. Run `rojo build default.project.json --output build/JujutsuRPG.rbxlx`.
4. Run `selene src` and `stylua --check src` where available.
5. Report files changed, what is genuinely implemented, manual Studio setup, and tests not run.
6. Never overwrite unrelated project content or force-push.

## Required honesty
A script-created map is actual runtime geometry, not an imported map asset. Animation placeholders are not finished animations. Zero Game Pass IDs mean Robux purchases are not configured. State these limitations explicitly.
