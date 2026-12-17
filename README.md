# Eclipse RPG — Roblox

Eclipse RPG is an original supernatural action RPG prototype for Roblox. It uses Luau, Rojo, GitHub, VS Code, and server-authoritative gameplay systems.

This project uses original characters, locations, ability names, and story arcs. Do not add unlicensed anime/manga artwork, character models, logos, dialogue, soundtrack, or copied story scenes. Animation and Game Pass asset IDs are intentionally left as placeholders until the team publishes assets it owns or is licensed to use.

## Current Alpha systems

- Procedurally generated 3D academy hub with dojo, market, archive, torii gate, pond, trees, lanterns, lighting, Dungeon portal, and PvP arena.
- 19 original selectable characters including the starter, each with four configured techniques and one character-specific Ultimate.
- Server-authoritative basic attacks, four character-specific techniques, and a fifth Ultimate slot with its own cooldown.
- Procedural client-side swing and Ultimate animations with configurable animation asset IDs.
- Training specter with health bar, respawn, XP and Yen rewards.
- Level and experience progression.
- Versioned player profile with Yen, owned characters, inventory, quests, fixed-price direct character recruitment, and PvP record.
- Five solo instanced dungeons with distinct generated arenas, waves, bosses, five difficulties, and guaranteed material bundles that scale with difficulty.
- Main campaign quest chain.
- Fixed-price character recruitment using earned Yen.
- Daily rotating Yen shop.
- Permanent fixed-character Game Pass offers (IDs still need to be configured in Creator Dashboard).
- Opt-in 1v1 PvP queue with wins, losses, and rating.
- Responsive HUD, health/XP bars, minimap, mission tracker, character menu, recruitment, shop, dungeon, inventory, and PvP panels.

This is an alpha foundation, not a finished commercial game. NPC rigs/AI, custom character models, final animation assets, sound, final art, matchmaking scale, party dungeons, and production balance still need additional work and Studio tests.

## Development requirements

- Roblox Studio
- Visual Studio Code
- Git
- Rokit
- Rojo 7.8.0
- StyLua 2.7.0
- Selene 0.33.0

## Clone and update

Clone the repository once:

```powershell
git clone https://github.com/SamuzinMc/joguin-top.git
cd joguin-top
```

To update an existing clone:

```powershell
git pull origin main
```

Install the project-pinned toolchain:

```powershell
rokit install
```

If the global `rojo` command is intercepted by Aftman on Windows, run the Rokit-installed executable directly:

```powershell
& "$env:USERPROFILE\.rokit\bin\rojo.exe" serve default.project.json
```

Keep this terminal open. In Roblox Studio, open the Rojo plugin and connect to `localhost:34872`.

## Alpha controls

- **F** or mouse click: basic attack.
- **1, 2, 3, 4**: equipped character techniques; **5**: character Ultimate.
- Mobile players receive an on-screen attack button; ability buttons are visible in the HUD.
- Use the bottom navigation for Dungeons, Characters, Recruitment, Inventory, Shop, Quests, and PvP.
- The purple portal opens the dungeon entry flow; the red portal is the 1v1 arena queue.
- Proximity prompts at the Academy, Market, and Character Archive open the relevant menus.

## DataStore testing

In Studio, if DataStore access fails, the profile service creates temporary session data so the prototype can still be tested. Temporary data is not saved between sessions.

For persistent-data testing:
1. Publish the experience to Roblox.
2. Prefer a separate test experience rather than the public game.
3. Open **File → Game Settings → Security**.
4. Enable **Enable Studio Access to API Services** in the test experience.

Roblox warns that Studio API access can affect the same DataStores as the live experience, so do not test with production data.

## Monetization setup

The permanent character offers are fixed Game Pass items. Their IDs are zero placeholders in `ShopConfig.lua`; create the exact passes in Creator Dashboard and replace those IDs before enabling purchases. Purchase completion is checked server-side.

Randomized character purchases and Robux-funded random rolls are not part of this project. Character recruitment is deterministic: players choose the exact character and see the Yen price before confirming.

## Source layout

```text
src/
  ReplicatedStorage/Shared/Config/
  ServerScriptService/
    Bootstrap.server.lua
    Services/
  StarterPlayer/StarterPlayerScripts/
```

- Server-owned progression, damage, Yen, inventory, dungeon rewards, recruitment, and PvP state live in server services.
- Shared configuration lives in ReplicatedStorage.
- Client code handles HUD, inputs, minimap, and local animation presentation.
- `default.project.json` is the Rojo source mapping.

## Validation

From the repository root:

```powershell
rojo build default.project.json --output build/EclipseRPG.rbxlx
selene src
stylua src
```

A successful Rojo build and static lint do not replace live Roblox Studio testing. Use **Test → Start** with multiple clients to test PvP, remote validation, dungeon sessions, and saving.

## Safety and security

- Client requests are intents only; the server validates cooldowns, range, character ownership, dungeon level, purchase results, and rewards.
- Never accept client-provided damage, Yen, XP, drops, inventory, or purchase success.
- Keep secrets and credentials out of Git.
- Use only assets your team owns or is licensed to use.
- Studio changes to Rojo-managed instances may be overwritten by the next sync. Edit source files in VS Code.
