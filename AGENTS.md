# Eclipse RPG — Agent Development Rules

## Product scope
Build an original Roblox supernatural action RPG with campaign quests, instanced PvE dungeons, fair progression, character techniques, deterministic Yen recruitment, a rotating Yen shop, fixed permanent Game Pass offers, and an opt-in PvP arena.

The project must use original character names, abilities, locations, dialogue, and story. Do not copy anime/manga characters, distinctive named techniques, story scenes, logos, artwork, music, or ripped models. Use placeholder geometry and original/licensed assets only.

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
- Character recruitment is deterministic: players choose an exact character and pay a displayed Yen price. Do not add gambling-style random character rolls or paid random rewards.
- Keep DataStore access on the server and use UpdateAsync for profile writes.

## Roblox runtime
- Use Roblox APIs documented by Creator Hub.
- Guard DataStore calls with pcall and provide a temporary Studio fallback.
- Clean up per-player connections, cooldowns, sessions, and NPCs on leave.
- Use CollectionService tags and attributes for NPCs and encounter state.
- Keep expensive loops bounded and use task.wait/Heartbeat appropriately.
- UI must work with mouse, touch, and keyboard.

## Workflow
1. Inspect the current tree and relevant scripts before editing.
2. Make a focused change with a clear commit message.
3. Run `rojo build default.project.json --output build/EclipseRPG.rbxlx`.
4. Run `selene src` and `stylua --check src` where available.
5. Report files changed, what is genuinely implemented, manual Studio setup, and tests not run.
6. Never overwrite unrelated project content or force-push.

## Required honesty
A script-created map is runtime geometry, not an imported map asset. Procedural swing animations are placeholders, not finished character animations. Zero Game Pass IDs mean Robux purchases are not configured. Static lint does not replace Roblox Studio multiplayer tests.
