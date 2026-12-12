# AGENTS.md — KedaiKek (Roblox Bakery Game)

Strict rules for every agent and contributor working on this project.

## 1. Server-authoritative logic
- All gameplay logic lives in `ServerScriptService` (and modules in `ServerStorage`/`ReplicatedStorage` required by server scripts).
- **Never trust the client.** `RemoteEvent`/`RemoteFunction` payloads from clients are requests only. The server must never accept client-supplied values for:
  - `RM` cash / currency / rewards
  - timers (bake time, order timeouts, round timers)
  - order validation (what was served, whether it matches the order)
- The server re-validates everything: player distance to station, station state, item ownership, and cooldowns.
- Clients only render UI/effects; they never mutate authoritative state.

## 2. Multiplayer-ready state via Attributes
- Store game state as **Instance Attributes** on the relevant station/item/player, not in single-player globals or script-local variables.
- Required attributes:
  - `Stage` (e.g. `Batter`, `Baking`, `Baked`, `Frosted`)
  - `Frosting` (e.g. `""`, `Strawberry`, `Chocolate`)
  - `IsOccupied` (boolean, on stations)
- Any state that V2 Overcooked-style co-op needs to share between players must be readable from Attributes so multiple players can interact seamlessly.

## 3. Mobile-first interaction
- Every station is operated through a `ProximityPrompt` (clear `ActionText`, `ObjectText`, reasonable `MaxActivationDistance`, `RequiresLineOfSight = false`).
- No keyboard-only or mouse-only interactions. All UI must work on touch.

## 4. Static geometry
- All static floor, wall, and station Parts **must** have `Anchored = true`.

## 5. Conventions
- Map objects live under `Workspace.BakeryMap`.
- Station names: `BatterCounter`, `Oven`, `FrostingCounter`, `ServingCounter`, `TrashBin`, `HoldingTable`.
- Keep Parts blocky and clean; name every instance descriptively.

## 6. Version control (Git + GitHub + Studio Script Sync)
- Repo: git, branch `main`, pushed to a **private** GitHub repo (`origin`: `https://github.com/irfansyafie96/kedai-kek`). Design: `docs/superpowers/specs/2026-12-12-github-version-control-design.md`.
- The live place is the **cloud place "Kek Rush!"** (placeId `73941201557046`). `KedaiKek.rbxl` in the repo is a backup copy of it, not the source of truth.
- **Scripts** are mirrored to disk by Roblox Studio **Script Sync** (two-way):
  - `ServerScriptService` ↔ `src/ServerScriptService/`
  - `StarterPlayer.StarterPlayerScripts` ↔ `src/StarterPlayerScripts/`
  - `ReplicatedFirst` ↔ `src/ReplicatedFirst/`
  - File suffixes (as Studio writes them): `.legacy.luau` = Script (RunContext Legacy), `.server.luau` / `.client.luau` = Script with RunContext Server/Client, `.local.luau` = LocalScript, plain `.luau` = ModuleScript.
  - When setting up a sync, choose `src` itself in *Script Sync → Sync to…*; Studio creates the `<ServiceName>` subfolder.
- **Script Sync only syncs Scripts, LocalScripts, ModuleScripts and Folders.** Parts, models, UI, ProximityPrompts and Attributes live only in the place, so they are backed up via `KedaiKek.rbxl`.
- Editing scripts: edit either in Studio (e.g. via the Roblox Studio MCP) **or** the `.luau` files on disk; Script Sync propagates both ways. Do not edit the same script on both sides at once.
- When adding a script in a new service/container, tell the user to add a Script Sync mapping for it and update the list above.
- **Never delete a root sync folder** (`src/ServerScriptService`, etc.) from disk; the user must use *Script Sync → Stop Sync* in Studio.
- Before committing: the user saves the place in Studio (*File → Download a Copy* over `KedaiKek.rbxl`) so the map backup is current. Studio must stay open with Script Sync active for `src/` to be up to date.
- Commit messages: short, imperative, conventional style (`feat: add frosting counter`, `fix: oven timer`). Agents must **not** push, force-push, rewrite history, or create/delete branches without the user's approval.
- Never commit: `*.rbxl.lock`, `.freebuff/`, generated `.codememory/codememory/.viewer/` output, secrets/API keys (see `.gitignore`).

<!-- codememory:start -->
## CodeMemory

This project keeps its engineering memory in CodeMemory (MCP server `codememory`, notes in `D:\Projects\KedaiKek\.codememory\codememory`).

* Before fixing a bug or building a feature, search it (`search_memory`, `lookup_error`).
* After the work is verified, PROPOSE what to log and wait for the user's approval before calling `log_entry`.
* Follow the `codememory` skill for formatting rules.
<!-- codememory:end -->
