# Skill: Roblox Luau Game Development

## When to use
Use for every gameplay, UI, world-generation, persistence, multiplayer, monetization, or Rojo change in Eclipse RPG.

## Process
1. Read `AGENTS.md` and inspect the current module tree.
2. Identify client/server responsibilities before coding.
3. Add or update typed configuration first; avoid magic values.
4. Implement state changes on the server.
5. Expose only narrow RemoteEvents/RemoteFunctions with validated payloads.
6. Add cleanup for players, sessions, NPCs, and event connections.
7. Update HUD through server-published public state; never replicate private profile tables.
8. Build with Rojo and run Selene/StyLua.
9. Document manual Roblox Studio setup and actual testing status.

## Combat
- Client sends only an ability slot/action intent.
- Server selects the equipped character's configured ability.
- Server validates cooldown, character state, target tags, range, and duel consent.
- Client never supplies damage or target Humanoid as authority.
- Use server-created hit results and cosmetic-only client effects.

## Data
- Use versioned player profiles.
- Use DataStoreService on the server and UpdateAsync.
- Guard requests, validate the loaded schema, and support temporary Studio data only when DataStore access fails.
- Never silently reset a failed live profile load.

## Economy and recruitment
- All Yen, XP, inventory changes, and drops are server-owned.
- Character recruitment is deterministic: users select a character and see its fixed Yen price before purchase.
- Do not add gambling-style randomized character rolls or paid random items.
- Permanent Robux offers are fixed, clearly described Game Pass items. Verify ownership with MarketplaceService.
- Do not grant paid items based solely on a client purchase-finished event.

## Dungeons and NPCs
- Validate entry range, level, difficulty, and active session.
- Give each player/session isolated encounter state.
- Tie rewards to server-observed enemy deaths and completion.
- Cap enemy counts and clean up session geometry and NPCs on completion or leave.
- Keep drop tables and difficulty multipliers in configuration.

## UI and accessibility
- Use ScreenGui and scalable constraints.
- Support mouse, touch, and keyboard with ContextActionService.
- Keep health, XP, Yen, objective, ability cooldown, and minimap readable.
- Avoid using UI as the source of truth for game state.

## Assets
- Use placeholder geometry and configurable asset IDs until the team provides owned/licensed models, animations, and sounds.
- Never claim a placeholder is a finished asset.
