# WORKBOARD: who is working on what (Claude + Codex)

Shared board for every agent working on AskAH, AskQuest and AskPvP. Rules are
in `AGENTS.md` section 8. Short version:

1. Read this board before you start. Don't edit a file someone else has an
   open claim on (claims older than 24 hours are stale; say so here first).
2. Add a line to *Working now* with every file you'll touch.
3. When you've installed, move your line to the top of *Log* with the new
   version and what was tested.

Edit this file with small targeted edits, never rewrite it from an old copy.
Times are the owner's time zone (US Eastern). Who = `Claude` or `Codex`.

## Working now

| Started | Who | Task | Files |
|---|---|---|---|
| _(none)_ | | | |

## Log (newest first)

| Date | Who | Addon and version | Files | What changed | Tested |
|---|---|---|---|---|---|
| 2026-12-31 | Claude | (docs only) | `AGENTS.md`, `WORKBOARD.md` | Full Codex handoff updated; this board started | Codex read it back |
| 2026-12-31 | Claude | AskAH 0.23.0, AskQuest 0.12.0 | `WarlockGear.lua` (both), `Shop.lua`, `.toc`s, READMEs | Destruction and Demonology level 60 gear lists | Data checked; not tested in game |
| 2026-12-31 | Claude | AskAH 0.22.0, AskQuest 0.11.0 | `WarlockGear.lua` (both), `BiS.lua`, `Tooltip.lua`, `Effects.lua` (both), `Shop.lua`, AskQuest `Core.lua`, `Reward.lua`, `Route.lua` | Affliction level 60 gear plan (`/aq bis` on a warlock), tooltip BiS target | Not tested in game |
| 2026-12-30/31 | Claude | AskAH 0.21.0, AskQuest 0.10.0, AskPvP 0.8.0 | many (class rule), AskQuest `WarlockGuide.lua`, AskPvP `Honor.lua`, `Guide.lua` | Warlock 1-60 guide (`/aq warlock`), per-class scoring and guides, warlock PvP guide, `/pvp matches` ranks BGs by Rank Points | Not tested in game |
| Dec 11-20 | Claude, Codex | AskAH 0.19-0.20, AskQuest 0.9.x, AskPvP 0.6-0.7 | see backups | Reconstructed from `AskAH-backups\` file names only, so who did what is not recorded. Codex installed from its checkout around Dec 19 (`Effects.lua`, `Tooltip.lua`, `Route.lua`). | n/a |

Earlier history: git log in `pwoo32/askah-feed` and the backups in
`AskAH-backups\`.
