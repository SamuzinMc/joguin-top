# Jujutsu RPG — Roblox

A Rojo-managed Roblox action RPG prototype. Alpha 0.1 adds a generated training courtyard, a training curse, server-authoritative basic combat, XP/level progression, Yen rewards, and a player HUD.

> This is a playable foundation, not a finished game. Character-specific abilities, dungeons, PvP, gacha, animation assets, VFX, audio, and production balancing are not included yet. Use original or properly licensed assets and content.

## Requirements

- Roblox Studio
- Visual Studio Code
- Rojo 7.8.x
- Git

## Pull the latest project

From the cloned repository folder:

```powershell
git pull origin main
```

If the global `rojo` command is intercepted by Aftman on Windows, run the Rokit-installed executable directly:

```powershell
& "$env:USERPROFILE\.rokit\bin\rojo.exe" serve default.project.json
```

Connect the Rojo plugin in Roblox Studio to `localhost:34872`.

## Alpha 0.1 controls

- Press **F** or click/tap the on-screen **ATACAR** button to attack.
- Approach the training curse in the courtyard before attacking.
- Defeating the training curse awards **45 XP** and **35 Yen**.
- The curse respawns after a short delay.
- The HUD displays level, XP progress, Yen, and player health.

## DataStore testing

In Studio, if DataStore access is unavailable, the game uses temporary session data so you can test the prototype without being kicked. Temporary Studio data is not saved between sessions.

For persistent-data testing:
1. Publish the experience to Roblox.
2. Use a separate test experience where possible.
3. Open **Game Settings → Security** and enable **Enable Studio Access to API Services**.
4. Test with multiple clients before enabling public servers.

## Security and development notes

- Damage, cooldowns, XP, and Yen rewards are validated and applied on the server.
- Never trust currency, damage, cooldown, inventory, or drop values supplied by a client.
- Do not commit secrets, private keys, or credentials.
- Changes made in Studio to Rojo-managed instances may be overwritten by the next sync. Make source changes in VS Code.
- The current training enemy is a simple prototype target; it does not yet have attack AI, pathfinding, custom animations, or advanced rigging.
