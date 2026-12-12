# GitHub Version Control — Design (short)

**Intent:** Back KedaiKek up on GitHub and be able to see line-by-line script changes, without changing how the game is built (in Studio, partly by AI agents via the Roblox Studio MCP). Every AI tool the user runs must know the workflow, so it lives in `AGENTS.md`.

**Goals:** private GitHub repo; readable diffs for every Luau script; full place (map, parts, attributes, UI) backed up; documented workflow for agents.
**Non-goals:** CI, Rojo/Wally toolchains, branching strategy, Team Create setup.
**Anti-goals:** anything that makes Studio edits get overwritten from disk unexpectedly; committing secrets or local tool state.

## Approaches
| Approach | Trade-off | Verdict |
|---|---|---|
| Commit `.rbxl` only | Simplest, but scripts are opaque binary | Rejected — no script diffs |
| Rojo | Disk is source of truth, mostly one-way; poor fit for Studio-built map and MCP edits in Studio | Rejected |
| **Studio Script Sync + commit `.rbxl`** | Built-in, two-way, scripts as `.luau`; map still only in binary | **Chosen by user** |

## Design
- Script Sync targets (right-click in Explorer → Script Sync → Sync with Directory…):
  - `ServerScriptService` → `src/ServerScriptService`
  - `StarterPlayer.StarterPlayerScripts` → `src/StarterPlayerScripts`
  - `ReplicatedFirst` → `src/ReplicatedFirst`
- The place itself is cloud-published ("Kek Rush!", placeId 73941201557046). Before each commit, the user saves a local copy over `KedaiKek.rbxl` (File → Save to File As…) so the map backup is current.
- `.gitignore` excludes `*.rbxl.lock`, `*.rbxlx.lock`, `.freebuff/`, `.codememory/codememory/.viewer/` generated files (`docs/`, `port.txt`), OS junk.
- `AGENTS.md` gains a "Version control" section describing all of the above.
- Remote: private GitHub repo, branch `main`, HTTPS auth via Git Credential Manager.

**Left to the builder:** exact `.gitignore` lines, commit message wording.
