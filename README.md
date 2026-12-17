# Jujutsu RPG — Roblox

A Rojo-managed Roblox action RPG foundation. The initial codebase focuses on a secure server-authoritative foundation: player data, economy, basic combat remotes, and a small client input controller.

> This repository currently contains a starter framework, not a finished game. Character art, animation assets, maps, dungeon content, UI art, audio, and production balancing still need to be created and tested in Roblox Studio. Use original or properly licensed assets and content.

## Requirements

- Roblox Studio
- Visual Studio Code
- Rojo 7.8.x
- Git

## Open with Rojo

From the repository root:

```powershell
rojo serve default.project.json
```

Connect the Rojo plugin in Roblox Studio to `localhost:34872`.

## Current foundation

- Rojo project mapping in `default.project.json`
- Shared game configuration
- Server-side player data loading/saving with DataStoreService
- Server-side Yen economy methods
- Server-validated basic melee request with cooldown and range checks
- Client input controller for the basic attack request

## Studio setup

1. Open the project in Roblox Studio through the Rojo plugin.
2. For DataStore testing, publish the experience and enable **Game Settings → Security → Enable Studio Access to API Services** in a separate test experience.
3. Test with **Test → Start** using multiple clients before enabling public servers.
4. Keep all economy, damage, inventory, and reward decisions on the server.

## Development notes

- Never trust currency, damage, cooldown, inventory, or drop values supplied by a client.
- Do not commit secrets, private keys, or credentials.
- Changes made in Studio to Rojo-managed instances may be overwritten by the next sync. Make source changes in VS Code.
- The current combat is a prototype foundation; it does not yet include character-specific moves, hit reactions, animations, VFX, PvP matchmaking, dungeons, or drops.
