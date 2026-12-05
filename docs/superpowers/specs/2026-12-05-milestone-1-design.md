# robloxdefense milestone 1: playable vertical slice

Date: 2026-12-05. Status: draft, awaiting approval.

## Intent
A 3D Roblox tower defense in the style of Trenchfire (the user's pixel-art web game in `C:\Users\TUF\Documents\Claude\pixel-defense`). Goal is a real Roblox release; milestone 1 proves the core loop is fun before any meta layer is built.

## Decided with the user
- Keep Trenchfire's theme and roster (names and stats are a starting point taken from `index.html`: Archers 90g, Knights 100g, Mortar 220g; Goblin and Beetle enemies). Code is rewritten in Luau; nothing is ported line by line.
- Solo focus: one player per server. Co-op (1-4 players on one shared map) was the original scope; the code still supports it but only solo is tuned and tested. Versus mode and the Cloudflare match server are out.
- 3D, chunky blocky models built from Parts with a pixel-art-style palette, generated in code.
- Mobile first: tap to select, tap to place, large buttons, no right-click or keyboard.
- Workflow: Rojo 7.7.1 plus this repo. Terrain, lighting and the map layout live in the Studio place.

## Milestone 1 scope
One map with one enemy path, 3 tower types, 3 enemy types, 10 waves, shared gold, shared base HP, win and lose screens.

## Non-goals
Bosses, tower upgrade trees, hero units, the shop, gamepasses, DataStore saves, lobby and matchmaking, versus, sound polish, more than one map.

## Anti-goals
Clicking placement that only works with a mouse. Gameplay decided on the client. A slice that looks good but is not fun at wave 10.

## Approaches considered (for how enemies move)
1. **Server-driven enemies, server-stepped CFrame along waypoints.** Simple, authoritative, easy to target. Costs server CPU at high enemy counts and looks choppy without smoothing.
2. **Server owns enemy state (position as a number along the path); clients render and interpolate.** Smoothest, cheapest on bandwidth, scales to hundreds of enemies. More code: a client renderer.
3. **Humanoid and PathfindingService.** Overkill for a fixed path and slower.

Recommended: 1 for milestone 1 (enemy models are real server Parts, replicated by Roblox), with enemy state kept as `distanceAlongPath` so we can move to 2 later without changing towers or waves. This is my call; confirm or override.

## Design
Folders (Rojo): `src/shared` (config: towers, enemies, waves, path helpers), `src/server` (WaveService, EnemyService, TowerService, EconomyService, BaseService), `src/client` (placement input, HUD, tower shop UI).

- **Path:** an ordered list of waypoint Parts in `Workspace.Map.Path` (named `1..N`), authored in Studio. Enemies track `distanceAlongPath`.
- **Enemies:** spawn at waypoint 1, advance by speed each Heartbeat, reach the end: base loses HP equal to the enemy's `damage`, enemy is removed. Killed: shared gold awarded.
- **Towers:** placed on Parts tagged `TowerSlot` (fixed slots, not free placement; simpler to make work on mobile). The client sends one RemoteEvent `PlaceTower(slot, towerId)`; the server validates the slot is free, the tower id exists and gold is enough. Towers pick the target with the highest `distanceAlongPath` in range ("first"), and fire on a cooldown. Mortar has a minimum range and splash.
- **Waves:** a table in shared config; first wave after 10 s, then each wave starts when the previous is cleared plus a 5 s break. 10 waves, then the win screen.
- **Economy:** one shared gold pool and one shared base HP, held on the server and replicated via Attributes on a `GameState` object for the HUD.
- **Authority:** all damage, gold and placement is server-side. The client only sends `PlaceTower` and reads state.

## Calls I made (check these)
- Fixed tower slots instead of free placement.
- Shared gold (not per-player gold).
- Server-stepped enemies with `distanceAlongPath` state.
- Starting stats copied from Trenchfire, then tuned in play.
- Models are simple Part assemblies built by a script, not meshes.

## Verification plan
Static: `rojo build`. Then single-session Play: a full 10-wave run, no new Output errors. Then Server & Clients with 2 clients: placement is replicated, gold is shared, one client cannot place on an occupied slot or without gold. Mobile: Device Simulator tap test.

## Left to the builder
Exact numbers, model look, HUD layout, wave contents.
