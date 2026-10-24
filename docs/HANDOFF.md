# Handoff to the next Codex session

Recorded 2026-10-24. Read AGENTS.md first. This is a snapshot, not proof of current desktop state.

## Last completed work

Gameplay source/build baseline is commit **31c9dc5** (`Add account admin popup and progress reset; refine mining and running controls`). It was synchronized into the one existing Studio project, Play tested and draft-saved to Roblox; the save completion was observed. No publish was performed in that change. The generated place is `MiningValley-Shop.rbxlx`.

That change added BaukMaster's live admin access by permanent UserId **5868545923**, private Admin button/popup, confirmed gameplay reset, mobile joystick/vertical fly controls, hold-to-run, removal of normal mining target/progress popup, and ore-note accumulation through fade. Studio testers also have admin access. Server checks don't trust AdminEnabled from a client.

Verified: all RunCore tests and source compilation passed; actual Studio reset cleared seeded gameplay state and preserved paid entitlement, then restored preview state; popup was checked after fresh Play at 300x340; timed feedback at .7s intervals accumulated +1 Clay to +2 Clay, then a fresh note reset after fade. The final save completion was observed. Git working tree was clean before this documentation handoff.

A fresh phone session has NOT been used to validate these changes. The user must publish the updated place and rejoin/new server before phone clients receive them. Do not describe draft saving as live deployment.

## Useful rollback points

- `31c9dc5`: account admin/reset, hold running, cumulative ore notes.
- `0589d1b`: compact star/zigzag route and exactly two meaningful shortcuts.
- `17fa140`: village hatch/workshop facing, five-hit passages, exact mining energy gate, Studio flight.
- `ea34b68`: progression invariants, audio and shared death chests.
- `f1a24b3`: slower 100-level progression, steeper economy, celebrations.
- `checkpoint-before-expanded-mine-af78dfb` (historical tag recorded in README; verify it exists before using): pre-expansion map.

Inspect history and current work before restoring anything. Prefer a reversible commit and preserve user changes. The user values rollback particularly for map layout changes.

## Outstanding limitations / future work

- Actual phone/touch usability needs testing. Menus were made responsive, but keyboard/desktop inspection does not establish all touch interactions.
- Real cloud save/rejoin and session behaviour are not end-to-end verified in live Roblox. Local harnesses cover logic. Studio currently reports API access unavailable and uses preview state.
- Paid bag live setup is pending: all 11 pass IDs are zero; no prices/products were created. Studio has explicit free preview, live does not.
- Audio is a simple common-theme arrangement using installed Roblox samples, not bespoke uploaded music.
- Late-game economy/travel/energy/storage and replacement frequency need actual playtesting despite invariant checks.
- No offline production, miner frame variety/failure simulation, or usable final room-to-village return passage yet. These are future directions, not current implementation obligations.
- Existing live test snippets include historical assertions (Studio-only debug visibility, ten-hit passages, old map/pad counts). Read them before use; current design and code win over obsolete tests.
- No Git remote was configured as of this handoff. There was an earlier request involving GitHub issues, but no current claim is made that all online issues are closed. Inspect any connected repository/issues only if relevant to a new request.

## Next-session orientation

1. Open this repo in Codex rather than the former OneDrive folder.
2. Check Git status/history and current instructions. No gameplay change is pending from the chat; this handoff documents finished work.
3. Inspect available tools and actual Studio state; do not reuse old process/window IDs or command-bar indexes.
4. For a new task, read its relevant modules and current design, implement on disk, run meaningful checks, rebuild/sync, visually verify when needed, draft-save and commit.
5. Update these docs when decisions change. Keep product rules out of an ever-growing contradictory history section.
