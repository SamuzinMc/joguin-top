# Copilot Instructions for Eclipse RPG

Read `AGENTS.md` before making changes.

Use Luau and the Rojo project at `default.project.json`. Edit files under `src/`; do not tell the user to copy and paste snippets when repository tools are available.

Server authority is mandatory for damage, abilities, progression, Yen, drops, dungeons, character ownership, and purchases. Validate all remote payloads and player proximity. The client only sends intent and renders UI.

Keep code modular: shared configuration, server services, and client controllers. Never place server-only logic in ReplicatedStorage or StarterPlayerScripts.

Use original characters, moves, maps, and story arcs. Do not copy manga/anime characters, distinctive named techniques, dialogue, artwork, soundtrack, or ripped models.

Character recruitment is a fixed-price selection using earned Yen. Do not add randomized character loot boxes or paid random rewards. Robux offers must be fixed Game Pass items whose IDs are configured and verified on the server.

Before claiming a change works, run available checks. Rojo build and static lint do not replace Roblox Studio multiplayer testing. Clearly list what still needs testing in Studio.
