# Handoff to the next Codex session

Recorded 2026-10-24. Read AGENTS.md first. This is a snapshot, not proof of current desktop state.

## Last completed work

### Latest source change: carried drinks and saved location (2026-10-24)

User superseded the earlier free-space drink-supplies design: each drink must take a bag space, appear in the native toolbelt and replace Mine with Drink when equipped. Also requested saving player location. Source now counts each drink in Rules.BagUsed; DrinkTools maintains one native bottle Tool with the stack count. Bag card equips; E/controller X/mobile Drink/native click consumes one via server checks. Full/max/dead/unequipped requests consume nothing. Carried drinks use the existing shared death-chest and gameplay reset rules. Full bags cannot open another prompt; paid receipts arriving after capacity fills are recorded as pending delivery and automatically enter a living player's bag when space frees. Existing carried quantities are retained even if over capacity after migration.

PlayerPosition saves last safe server-observed coordinates/yaw with the normal profile, caches before character removal and restores on the first spawn of a rejoin. It validates finite bounds, current floor/headroom/body clearance, requests native streaming around the destination with a bounded wait, and clears velocity. Invalid/missing positions use the village. Death/admin reset clear the old point; later respawns stay in the village. Flying/falling does not overwrite a safe point. Position capture does not overwrite a loaded point with the temporary village spawn, including a departure/reset while prefetching.

Automated RunCore checks pass, including actual-source native Tool creation/equip/stack/depletion, bag capacity and partial shared-chest transfers, full-bag paid delivery, profile round-trip of drinks/backlog/location, and safe restore/streaming/death/reset/old-save scenarios. Rebuilt local place with RuntimeWorld. Windows remains locked; Studio synchronization, actual phone/toolbelt/Drink UI, geometry-safe restore/rejoin and cloud saving are still unverified. All four live listing IDs remain zero. No publish or real purchase occurred. This update supersedes earlier statements below about drinks surviving death/reset as free supplies.

### In progress: editable world and streaming (2026-10-24)

User requested the village and, if practical, the entire valley in edit mode, with nearby scenery loading for players. Source changes are prepared but **the scenery bake, generated place rebuild, Studio synchronization, live streaming checks and draft save are still pending**. Windows was locked during this session. Do not describe this work as complete.

Prepared: Server reuses an existing MiningValley rather than rebuilding it; passage rocks and workers handle streamed descendants; owner-local miner visuals are removed when their pad streams out. `tools/BakeWorld.lua` generates the full world in edit mode with fresh generator dependencies, enables native streaming (64 minimum / 512 target, opportunistic stream-out, pause outside loaded area), and frames the village camera. It intentionally uses Legacy model-container behavior so client organizational folders remain available while individual parts stream. No whole-valley Atomic/Persistent setting or custom streaming system. The user explicitly prefers Roblox's automatic streaming.

To finish: unlock/inspect the existing Studio window, synchronize changed source and verify all six generator dependencies match disk. Run `tools/BakeWorld.lua` through the EDIT command bar, save a local XML place to `.tools/WorldBake.rbxlx`, then run `./Build.ps1 -BakeFrom .tools/WorldBake.rbxlx`. This extracts scenery/lighting/camera into tracked `assets/EditableWorld.xml` and records generator source hashes. Default builds reject stale or missing assets. Check baked-world reuse, streaming out/in (rocks, workers, miners), collision/floors and edit overview. Synchronize and draft-save the cloud place without publishing; update this note. The local generated place now includes the purchase features below but was deliberately rebuilt with `-RuntimeWorld`: scenery still appears only on Play until the bake finishes.

Verified so far: RunCore passed including compilation of all changed src files; BakeWorld.lua compiles; git diff --check passed. No Studio input was issued through the locked desktop.

### Source prepared: Robux merchants and permanent extras (2026-10-24)

While still away with Windows locked, user requested occasional pedlar energy drinks (10 Robux, saved consumable +100 energy up to maximum), second pouch (100), permanent doubled warehouse shelves (500), visibly lengthening standard warehouse upgrades, and a shared wandering dwarf (five minutes/hour) selling one level-scaled gold chest (100) per server visit. Source/build and offline tests are implemented; read `ROBLOX_PURCHASES.md` for product descriptions, reward formula, setup, invariants and pending checks. Assumed gold means spendable cash and the pouch is a single permanent unlock matching main-bag upgrades; an optional clarification was sent, with no response by checkpoint time.

Key new modules: CommerceConfig/CommerceRules (shared); CommerceService, MerchantsService, MerchantModel (server); Merchants.client and WarehouseVisuals.client. Two new remotes are generated. ProfileStore now atomically persists receipt IDs with rewards under its existing session lock. ProfileCodec saves drinks, gold overflow credit and promised gold quotes. Passes are verified with Roblox; legacy pouch stage owners are preserved. Standard warehouse capacity is multiplied in Progression; appearance is owner-local, noncolliding, with the existing rear wall as partition.

All four live listing IDs are zero. No real listings, Robux transactions, Studio sync, mobile visual review, draft save or publish happened. RunCore passes, including new actual-source save/receipt replay, energy/drink, all-level rewards/storage, concurrent buyer reservation/cancellation/disconnect and dialogue expiry tests. Generated XML is current for source via RuntimeWorld. Do not describe the new features as live or visually verified. Remaining work requires an unlocked Studio/browser, Creator Dashboard listings and appropriate purchase testing, not more custom streaming.

The last Studio-verified gameplay baseline is commit **31c9dc5** (`Add account admin popup and progress reset; refine mining and running controls`). It was synchronized into the one existing Studio project, Play tested and draft-saved to Roblox; the save completion was observed. No publish was performed in that change. Newer source-only work is described above. The generated place is `MiningValley-Shop.rbxlx`.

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
- Paid live setup is pending: the new two passes/two products have zero IDs; no listings were created. Legacy stage IDs remain zero for compatibility. Studio has explicit free preview, live does not. See ROBLOX_PURCHASES.md.
- Audio is a simple common-theme arrangement using installed Roblox samples, not bespoke uploaded music.
- Late-game economy/travel/energy/storage and replacement frequency need actual playtesting despite invariant checks.
- No offline production, miner frame variety/failure simulation, or usable final room-to-village return passage yet. These are future directions, not current implementation obligations.
- Existing live test snippets include historical assertions (Studio-only debug visibility, ten-hit passages, old map/pad counts). Read them before use; current design and code win over obsolete tests.
- No Git remote was configured as of this handoff. There was an earlier request involving GitHub issues, but no current claim is made that all online issues are closed. Inspect any connected repository/issues only if relevant to a new request.

## Next-session orientation

1. Open this repo in Codex rather than the former OneDrive folder.
2. Check Git status/history and current instructions. The source implementation above is checked in as a rollback checkpoint; Studio baking, visuals, listings and purchase testing remain pending while Windows is locked.
3. Inspect available tools and actual Studio state; do not reuse old process/window IDs or command-bar indexes. Resume the pending editable-world bake and purchase/listing validation described above when the user unlocks Windows.
4. For a new task, read its relevant modules and current design, implement on disk, run meaningful checks, rebuild/sync, visually verify when needed, draft-save and commit.
5. Update these docs when decisions change. Keep product rules out of an ever-growing contradictory history section.
