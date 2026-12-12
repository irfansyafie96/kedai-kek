# GitHub Version Control Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Put KedaiKek under git with Script Sync'd `.luau` files plus the `.rbxl`, pushed to a private GitHub repo, with the workflow documented in `AGENTS.md`.

**Architecture:** Studio Script Sync mirrors the three script containers to `src/`; the full place is saved to `KedaiKek.rbxl`; git tracks both.

**Tech Stack:** git 2.51, Roblox Studio Script Sync, GitHub (HTTPS + Git Credential Manager).

**Spec:** `docs/superpowers/specs/2026-12-12-github-version-control-design.md`

## Global Constraints
- Branch name: `main`. Repo visibility: private.
- Sync folders exactly: `src/ServerScriptService`, `src/StarterPlayerScripts`, `src/ReplicatedFirst`.
- Never commit `*.rbxl.lock`, `.freebuff/`, or generated `.codememory/codememory/.viewer/docs/` + `port.txt`.

## Review Focus
- Stale `.rbxl`: committing without re-saving the cloud place → verify `KedaiKek.rbxl` LastWriteTime is today before first commit.
- Missing scripts: a container not synced → verify all 7 scripts appear as files under `src/`.
- Lock file committed while Studio has a local file open → `git check-ignore KedaiKek.rbxl.lock` must match.
- Auth failure on push → user signs in via the GCM browser prompt; never paste tokens into chat.

---

### Task 1: Repo + ignore rules + AGENTS.md
**Files:** Create `.gitignore`; Modify `AGENTS.md` (add "Version control" section).
- [ ] `git init -b main`
- [ ] Write `.gitignore`; verify `git check-ignore -v KedaiKek.rbxl.lock .freebuff/project-id` prints both.
- [ ] Add "Version control" section to `AGENTS.md`.

### Task 2: Script Sync (user, in Studio)
- [ ] Sync the three containers to the folders above.
- [ ] Verify: 7 files exist under `src/` (`CakeModule.luau`, `LeaderboardManager.server.luau`, `KitchenManager.server.luau`, `CustomerManager.server.luau`, `LevelManager.server.luau`, `BakeryHud.client.luau`, `LoadingScreen.client.luau`).
- [ ] User saves place over `KedaiKek.rbxl` (File → Save to File As…); verify LastWriteTime is today.

### Task 3: First commit
- [ ] `git add -A`; `git status` shows no lock/freebuff files.
- [ ] `git commit -m "chore: initial commit with Script Sync and place backup"`

### Task 4: GitHub
- [ ] User creates empty private repo at https://github.com/new (no README/gitignore/license).
- [ ] `git remote add origin <url>`; `git push -u origin main` (GCM browser sign-in).
- [ ] Verify `git status -sb` shows `## main...origin/main`.
