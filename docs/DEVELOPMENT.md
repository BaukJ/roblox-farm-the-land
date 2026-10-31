# Development workflow and lessons

## Repository and build

Canonical checkout: `D:\work\roblox\mining-valley`. The former chat working directory under OneDrive is not the project. Local branch is `main`; at this handoff no remote was configured. Inspect current Git configuration rather than assuming that remains true.

```powershell
Set-Location D:\work\roblox\mining-valley
./Build.ps1
./tests/RunCore.ps1
```

Git was installed at `D:/Programs/Git/Git/cmd/git.exe`; use PATH if available, otherwise that known path after verifying it. Git author is configured locally; do not ask for identity again unless actually missing. `.tools/` is ignored and contains the installed Luau compiler/runtime used by RunCore. A fresh clone will need those tools installed into `.tools/luau/` (or the script deliberately updated to an available runtime). Do not commit tool binaries, lock files, autosaves or temporary bundles.

Build.ps1 generates tracked `MiningValley-Shop.rbxlx` from every `src/*.lua`. `.server.lua` becomes Script in ServerScriptService, `.client.lua` becomes LocalScript in StarterPlayerScripts, other files become server ModuleScripts except the explicit shared list (Config, Progression, Rules, UI, BagModel, MinerPreview, NumberFormat, Audio) in ReplicatedStorage.Mining. It also generates remotes and the tool template. Add new shared modules to that list explicitly. `MiningValley.rbxlx` is an early prototype, not the current build.

MinerModel.Populate supplies the existing shop preview geometry and static WorkshopScenery exhibits. Keep component hotspots in MinerPreview only; scenery has no ownership, placements, prompts or production. MinerModel and WorkshopScenery are included in generator hash checks.

The complete editable world is tracked in `assets/EditableWorld.xml` with generator hashes. Default `./Build.ps1` includes scenery, Lighting, camera and SharedStrings; Server reuses that map. Regenerate only after synchronizing source into a freshly loaded edit-mode place, then run `tools/BakeWorld.lua` on a place without MiningValley. Studio Download a Copy currently saves binary `.rbxl`; convert offline with official Lune (`lune run tools/ConvertPlace.luau input.rbxl output.rbxlx`) before `./Build.ps1 -BakeFrom .tools/WorldBake.rbxlx`. The bake verifies all eighteen generator sources against disk, including RoomFinish for static room walls, quarry dressing and trail lanterns. `-RuntimeWorld` deliberately omits editable geometry for temporary development. Roblox native StreamingEnabled is true; engine streaming defaults apply. Building on disk does not synchronize an already loaded Studio project. Never save a stale loaded file over a newer generated file.

## Architecture map

| Concern | Main files |
|---|---|
| Catalog/strength/cost/level formulas | Config, Progression, Rules, NumberFormat |
| World/layout/landmarks | World, MineLayout, RoomScenery, RoutePlan, VillageDetails, VillageArchitecture, WorkshopScenery, Temple |
| Manual cycle/timing/awards | MiningController, MiningService; Mining.client |
| Purchases and resources | ShopService, Economy; Shop.client, UI |
| Bag/hip graphics and saved custom toolbelt | BagItems, HipBags, BagModel, ToolbeltRules, ToolbeltService, ToolBar.client |
| Carried drink stack / native Tool | DrinkTools, CommerceService; Mining.client, Shop.client |
| Saved rejoin position / safe restore | PlayerPosition, ProfileCodec, Server |
| Miners/build/repair/placement | MinersService, MinerConstruction; Miners.client, MinerPreview, MinerModel |
| Save encoding/session locks | ProfileCodec, ProfileStore |
| Energy and animation | SprintService; Sprint.client, Locomotion.client |
| Daily playtime/streak/rewards | DailyRewards, DailyService, Daily.client; ProfileStore, ProfileCodec |
| Personal daily quests | QuestRules, QuestSteps, QuestService, Quests.client; validated mining/sale/deposit/bench/purchase/consumption/placement/collection counters |
| Shared pickups/death/drop expiry | Pickups, DeathChests, DroppedItems.server |
| Owner-local passage rocks/sign fade | ShortcutsService; Shortcuts.client, PlaceSigns.client |
| Audio and workers | Audio; AreaAudio.client, Workers.client |
| Paid pouch / warehouse / product receipts | SecondBagService, CommerceService, CommerceConfig, CommerceRules |
| Visiting pedlar/dwarf, dialogue | MerchantsService, MerchantModel; Merchants.client |
| Personal warehouse size/back shelf | WarehouseVisuals.client; World |
| Admin/reset/fly | DebugService, ProgressReset; Debug.client, StudioFly.client |

Keep network requests narrow and server-validated. UI can show disabled/affordability state, but transactions check range, ownership, level, resource quantities, capacity and timing again. Preserve IDs in bag, placement and save round trips. Different clients have separate module caches; don't infer another script's exact internal energy state from a command-bar require plus a rounded replicated attribute.

## Studio workflow

1. Inspect whether Studio is already open and whether it is in edit, Client Play or Server Play. Use one window; do not launch another copy just because synchronization is needed.
2. Use available supported Roblox/Studio connectors when sufficient. For UI automation, read the currently installed computer-use skill and use its documented APIs. The prior environment used `@oai/sky` through a persistent Node REPL. That is environment-specific, not a repo dependency.
3. Edit source on disk. In edit mode, synchronize changed Source properties into the correct services, creating new ModuleScripts as needed. Alternatively safely reload the rebuilt place in the same Studio window. Do not patch only runtime Play copies; they disappear when Play stops.
4. When using the command bar, select the correct Client/Server context. Source synchronization belongs in edit mode; most transactions/tests belong on Server; UI and owner-local geometry on Client.
5. Take fresh UI state after every action. Window handles and accessibility element indexes change. The previous `win`, `sky`, `fs`, command-bar indexes and tab IDs must not be assumed in a new session. On stale-handle/input-interruption errors, reobserve/reselect rather than repeating the same action.
6. Long source text can safely be assigned through the command-bar UI as a Luau string literal, not shell interpolation. JSON-string encoding worked for the current sources; validate escapes when changing the mechanism. Avoid dumping whole source/base64 screenshots into text output.
7. F5 starts Play; Shift+F5 stops; Ctrl+S saves the edit project. Observe completion, not merely 'Saving to Roblox...'. Previous success text was `Saved new changes in "Mining Valley" to Roblox.`
8. Draft save is NOT publish. Do not publish unless authorized. Tell the user an updated publish and new server/rejoin are required for phone/live changes.

If desktop is locked, say which live check is pending and ask to unlock once while continuing disk work. 'Continue' does not prove unlock; inspect again. Never fabricate visual QA. The user sometimes uses Studio during work; recover from their input by reading fresh state.

## Tests and what they establish

RunCore compiles all Luau and runs plain-Luau harnesses: catalog/yield/recipe access, saves/session locking, exact energy, progression/value invariants, server purchase checks, paid bag ownership guards, admin authorization/reset arming, XP/profile migration, shared coins/chest transfer/drop expiry, and route distances/grades. Harnesses remove/replace selected require lines to load actual modules. Update those harness boundaries if introducing new dependencies; don't silently stop testing the real implementation.

Live tests are command-bar snippets. Read their header and assumptions before running. Older tests can assert superseded UI/map behaviour; fix or choose current ones rather than changing the product to satisfy historical expectations. Some seed items or move the player; use disposable Studio preview/test profiles, not live data.

| Change | Relevant current live checks |
|---|---|
| Map/rooms/shortcuts | StudioExpandedMap.lua (Client), StudioExpandedProgression.lua (Server) |
| Current village/energy/fly/signs | StudioPolish.lua (Server), StudioPolishClient.lua (Client; check current admin UI assumptions) |
| Admin gameplay reset | StudioAdminReset.lua (Server, asserts Studio, captures/restores preview) |
| Saves, purchase/placement | StudioIntegration.lua, StudioItemTransactions.lua, StudioItems.lua (read header) |
| Native tools/hip bags | StudioNativeTools.lua, StudioHipBags.lua, StudioClient.lua |
| Miner builder/repair/production/privacy | StudioMinerBuilder.lua, StudioConstruction.lua, StudioMinerRepairs.lua, StudioMinerPrivacy.lua |
| Sales/delivery | StudioSell.lua, StudioVillage.lua |
| XP/audio/chests | StudioXP.lua, StudioAudioClient.lua, StudioChests.lua |

The latest map audit checks 11 rooms, 14 gates (10 road + 4 shortcut ends), exactly 2 shortcuts, 43 pads including workshop bays, cross-width floor continuity, collision-free lanes, slopes, exposed ore faces, drill contact and final chamber beneath village. Local closed passage colliders intentionally live outside the audited map folder.

Numeric route tests alone missed actual geometry overlaps. Live checks found wide level landings/floors crossing adjacent descending lanes and an apron/decorative boulder blocking the warehouse tunnel. Fix foundations/clearance and rerun raycasts; don't disable meaningful collisions or weaken tests just to pass. Check room mouths and full walking width, not only centreline.

Past critical regressions to guard against:

- Tool graphic not initialized until unequip/re-equip; wait/reacquire the current tool and grip joint safely.
- Rotating pickaxe changed swing plane; head orientation and swing transform are distinct.
- Bench/run interaction left stale toggled input. Latest hold-to-run requires release to stop.
- Hip bag attachments made the avatar disappear. Use massless, noncolliding parts; preserve character state.
- Decorative cliffs/floors concealed deposits or created holes at diagonal entrances/steep tunnel joins.
- Shared station changes discarded saved miners/ores; migrate removed station records intact.
- Admin popup scale computed while viewport was uninitialized became nearly zero. Use ScreenGui.AbsoluteSize changes and ignore invalid startup sizes; verify after a fresh Play, not only manual rescaling.
- In Studio, separate command-bar/active-script module contexts can make internal state observations misleading. Exact energy checks belong to server code and tests, not HUD rounding.

## Persistence, release and limits

Profile v2 has individual items/wear and v1 migration. Studio store is `MiningValley_Studio_v1`; live is `MiningValley_v1`. No offline catch-up. A failed live load must not overwrite existing progress. Session loss protects against concurrent writes. Admin reset uses the normal profile save, not DataStore deletion.

Studio API errors currently produce a disposable preview; they are not proof of broken live saves. Real persistent save/rejoin, cloud service access and real-device touch usability remain separate checks. Do not enable Studio API access automatically or delete profiles to get a green test.

The shared module list additionally includes CommerceConfig and CommerceRules. CommerceConfig has all ten verified real listing IDs; see `ROBLOX_PURCHASES.md`. The new second pouch is a single unlock followed by separate coin upgrades using the main bag cash curve and level gates, without ore costs; legacy SecondBagPassIds stay for ownership migration. Verify pass ownership server-side. CommerceService owns the sole ProcessReceipt callback and uses ProfileStore.GrantPurchase to persist reward and receipt atomically. Do not invent IDs, grant from prompt-finished events, or use Studio preview ownership in live.

Use explicit UTF-8 for Python/file edits (`$env:PYTHONUTF8='1'`, encoding='utf-8'). PowerShell/Windows default encodings differ. Avoid shell interpolation of source and backticks/dollar expressions. Keep temporary bundles in ignored .tools. Run git diff --check, inspect changes, rebuild affected generated output, commit, and report verification limits accurately.

RoomScenery is a server ModuleScript with API injection for official-Lune builds/tests. MineLayout delegates landmark creation to it. tools/UpdateRoomScenery.lua replaces landmarks only on existing editable maps and clones the module to avoid Studio require-cache staleness. Frame metadata makes repeat migration stable; old landmarks use unique anchors/centroids rather than first duplicate-name child order. BakedRoomScenery checks upright placement at room-floor height and correct protected alcove radius, static part budget, noncolliding/query props, willow strands and repeat migration. StudioRoomArt is read-only and works in EDIT; StudioExpandedMap also works in EDIT for full floors/lanes/ore audit (runtime personal gates need Client Play). Never save review camera poses over the user overview; restore the captured CFrame/Focus/CameraType first.

StudioStreamConnections checks each mouth against room rock faces only, avoiding anti-climb shields with identical bounds, and samples water support along the passage. The Road5 stream stays at localX=-11; room-floor radius is Radius+7, so a short cascade handles its overlap with the slope. BakedRoomScenery covers mouth endpoint radius, channel side placement, noncollision and repeat-safe upgrades.

Water uses native Beam.TextureSpeed, positive from Attachment0 to1; TextureSpeed*TextureLength is studs/sec in Wrap mode. Match beam Segments to fade keypoint count (at least3 for4 keys; current6), or transparent endpoints can hide the effect. Bundled particle smoke_main.dds supplies soft foam without uploads. Modern rbxlx stores TextureContent; Lune read fallback uses that Content string, Studio still supports Texture. Reference: https://create.roblox.com/docs/reference/engine/classes/Beam .

MountainScenery is the eighth watched world generator. Build.ps1 embeds assets/AlpineMountains.rbxmx into ServerStorage, prefixes model referents and merges shared strings. Fresh VillageDetails builds clone these templates; runtime never calls InsertService. tools/UpdateMountains.lua updates Studio EDIT scenery only. tools/BakeMountains.luau applies the same migration to the current tracked editable world rather than replacing unrelated scenery from a Studio export. After a mountain-only bake, refresh the MountainScenery/VillageDetails SHA256 entries, normalize XML with .NET OuterXml and run Build.ps1. BakedMountains checks both peaks, foothills, script-free templates and repeat migration; when .tools/BeforeMountains.xml exists it also compares all other geometry/collision within.002 studs/components (binary save precision). Keep the explicit OverviewCamera.json bookmark in the generated place; restoring a temporary review camera must preserve the user’s current editor view separately.

Custom toolbelt (27Oct2026): ToolbeltRules is shared and listed explicitly in Build. ToolbeltService owns saved slot/suppression attributes; toolbar UI never grants inventory. Pending supply save keys are retained; DrinkTools.Sync does not deliver them. Award paths call Deliver with limits for the newly awarded quantities, and item-shop collection transfers one selected kind. Avoid CoreGuiChangedSignal: Roblox restricts it to RobloxScript; SetCoreGuiEnabled is public. Native touch controls reserve86pixels above the custom bottom strip.

Durability stacks (28Oct2026): Rules.PickaxeStack/Space are shared read-only summaries; BagItems.NormalizePickaxes owns consolidation. ProfileCodec defers merging until every legacy ID is loaded, then migrates per-item belt/suppression references before removing redundant IDs. New shortcuts use PickaxeStack:<kind>. Keep the equipped ID through rollover so the held native Tool and controller cycle remain valid. Pending supplies and orb wear fields are unchanged. Future storage transfers must call Items.Pickaxe and use Rules.PickaxeSpace before removing the source item. LootReceipt consumes an authoritative third Feedback payload on ChestPickup; it grants nothing and queues behind existing modals using LocalGiftActive. SprintResetSequence invalidates the client input cache whenever the server resets energy/input.

SwingTiming is a shared pure presentation module listed in Build. MiningController marks Start events with an automatic boolean. Automatic swings preserve a local phase across Hit/Start packets and render independently of target scanning; explicit Stop, unequip and death restore the grip. Server deadlines still govern hits/awards; manual visuals use those deadlines. RunSwing covers late packets and cadence continuity.

PickaxeModel is a shared module explicitly listed in Build. UI previews pass the stable pickaxe kind through Preview/ShopTile/ItemTile; ToolBar info includes the kind for drag ghosts as well. PickaxeVisuals observes equipped Tools on all player characters and creates local massless welded art, leaving the native handle/grip and server hit logic unchanged. Hide the template parts with local Transparency (camera transparency updates can overwrite LocalTransparencyModifier). StudioPickaxeArt validates all22 models, adjacent palette contrast, unique silhouettes and26-part budget; StudioShopScroll uses temporary client-only data to assert grid identity/scroll retention for item, ore and pending pickup changes. Neither test grants server inventory/progression.

ProfileCodec captures SprintService.Balance, including exact fractional energy/exhaustion, instead of the rounded HUD attribute. Server initializes restored sprint state immediately after profile load, before ProfileReady, then preserves its current balance through the first character setup. Later respawns retain the full reset. PurchaseSoundSequence is transient, incremented only by accepted payments/receipt grants or newly verified prompted pass ownership; it is not part of the save.

CopperHollow.Upgrade is a versioned, repeat-safe room2 geometry migration used by MineLayout before RoomFinish. It retains ore/pad IDs, moves complete Bauxite visuals/pads/contact metadata into the adit, leaves its sign outside on the left, and stores RailCaveTurn to prevent repeated rotation. Radius51 remains legacy landmark metadata; FloorShape/Outline attributes describe the asymmetric floor. RockfallRemnants builds static verge rocks independently of owner-local RockfallModel/Shortcuts collapse graphics. Both new server modules are watched world generators in Build.ps1. tools/UpdateCopperHollow.luau accepts an optional input place; use a pre-change place for clean geometry rebakes. tests/BakedCopperHollow.luau expects .tools/BeforeCopperHollow.rbxlx as a comparison, checks repeat/fresh geometry, other rooms and stable pad/gate IDs. StudioCopperHollow checks native floors/headroom/ore/pads/lanes; StudioCopperWalk uses a cloned rig; StudioRockfallBreak uses a client-only fake gate, including already-cleared suppression/cleanup. No real profile resets or grants.

Leaderboard.client renders each viewer’s sixth seat from replicated server-owned snapshots and supplies the bench/nearby readable popup. WealthLeaderboard alone assigns transient WealthCrown ranks; Progression/SprintService apply perks. CrownIcon is shared and is also a watched editable-world dependency because board art is baked. UpdateLeaderboard.luau injects its API for offline Lune generation. StudioLeaderboard and StudioPlayerLevels now cover six-seat snapshots/crowns; StudioCopperHollow checks the widened rail bay, wall-facing Bauxite and pads beside rails.

Minecarts (30Oct2026): MinecartRules is shared pure payment/cargo/save validation; MinecartService owns server range, placement sweeps, movement, release and warehouse deposit. MinecartModel is shared presentation; Minecart.client renders all replicated cart records and owns the Dorin dialogue only. Both shared modules are explicitly listed in Build. ProfileCodec captures Minecart owned/cargo/position, preserving legacy overflow. CopperHollow v7 adds the repeat-safe curved spur, Dorin and spawn metadata and removes the old decorative wagon. RockfallModel now cleans up at3.8s; native regression waits4s. RunMinecart covers rules and real ProfileCodec harness covers round trips. StudioMinecart uses isolated synthetic wallet/cargo and a cloned rig; StudioMinecartUI is client cosmetic data only (never click Buy). StudioMinecartGeometry checks native floors/headroom, rail endpoint and spawn clearance. Core, baked geometry, native service/rockfall checks and desktop/portrait phone layout passed; cloud rejoin and physical device are not verified while Studio APIs are disabled.

3D crowns/bench browsing: CrownModel is server-only; PlayerLevels welds noncolliding massless crown parts to the current head, recreating on rank/head changes and removing when unready/unranked. CrownIcon remains shared UI art. VillageClick is shared and explicitly listed in Build; it resolves screen rays against shop building bounds and the notice-board bounds, then verifies actual local bench occupancy/modal state before opening existing UI. Server BenchAccess still owns transaction eligibility. Mouse clicks and TouchTapInWorld share the same target resolution; temple/workshop excluded. SprintService counts rising occupied bench entries and ProfileCodec saves capped BenchVisits/BenchBrowse flags. RunCore covers exact third visit and codec roundtrip; StudioPlayerLevels validates all three welded ranks and lifecycle. Native desktop shop/board clicks and portrait phone warehouse tapping were verified while truly seated; phone tutorial visual reviewed.

Pickaxe gem lighting/cart handle fix: PickaxeVisuals adds one PointLight to equipped gem models (tiers16–22), destroyed with art on unequip. No lights in shop/bag previews. StudioPickaxeGlow checks every tier and unowned rail-spare visibility. Minecart.client displays a local locked spare until ownership; shared wheel centres match rail gauge. ReleaseMinecart Menu/Resume only pauses the owner’s automatic grab; server still validates ownership, ground, handle proximity and movement. Jump latch resets on horizontal separation from handle, not vertical jump height. StudioMinecart includes immediate menu-close re-grab.

LimestoneQuarry is a watched, repeat-safe editable-world generator, called by MineLayout before RoomFinish. It replaces room3 shell/landmark and only local obsolete portal wings/old dressing; preserves deposits, pads/contact metadata, gate IDs and adjacent rooms. RoomFinish skips its dedicated dressing; RoomScenery.Upgrade retains its custom landmark. tools/UpdateLimestoneQuarry.luau reads ignored .tools/BeforeLimestoneQuarry.rbxlx and produces .tools/LimestoneQuarryBake.rbxlx for Build -BakeFrom. BakedLimestoneQuarry checks repeat/preservation; StudioLimestoneQuarry checks native floor/headroom/ore access, StudioQuarryWalk uses a cloned rig plus synthetic energy attributes. Stone Seat must have CanTouch=true for automatic seating, unlike noninteractive quarry dressing. EnergyRecoveryMultiplier is a server-authored Seat attribute; server publishes transient RestRecoveryMultiplier for HUD. BenchShopAccess=false prevents village shopping/tutorial counts from quarry seats.

Recovery boost HUD: Sprint.client owns two small code-drawn bench icons (wooden backrest/stone slab), reuses CrownIcon in the left boost group and computes its displayed bench × bread × CrownSpeed factor. Right label is independently anchored; number and icons reserve widths each frame. No recovery/gameplay logic changes. StudioRecoveryBoostUI uses client-only cosmetic attrs to check seven combinations, all crown ranks/both bench styles, ordering/bounds/text fit/right anchoring. Native desktop334px, portrait241px and compact210/160px bars passed; discard Play to remove fixtures.

## Seasonal second-place build

`Build.ps1` also invokes `BuildEvent.ps1` to generate `MiningValley-Halloween.rbxlx` from the common village scripts, replacing only Workspace/Lighting and keeping a forest client whitelist. `assets/EventForest.xml` is generated by `EventForest`; its source manifest watches EventForest/EventGate. Preserve the village Lighting engine/migration metadata in forest output to avoid the legacy Compatibility migration dialog. Native StreamingMinRadius/TargetRadius were unavailable; only StreamingEnabled is assigned.

For world changes, run `tools/UpdateEventWorlds.luau` with Lune and bake `.tools/EventVillageBake.rbxlx` using Build.ps1 -BakeFrom. The helper currently requires the pre-event baseline `.tools/BeforeEventGate.rbxlx` (copy from the parent commit place when reproducing). New village generator dependencies EventEntrance/EventGate are watched by the editable-world build. `tests/BakedEventWorlds.luau` verifies rooms, pads and passages remain unchanged and forest has no village-only clients.

RunCore includes EventTravel guards/failure recovery and ProfileStore delayed-handoff checks. Native StudioEventVillage/Forest sample floor/headroom; StudioEventWalk uses a disposable cloned rig; StudioForestTorch places an isolated fixture with partial durability. StudioEventTitle runs on Client and checks desktop/phone title fit. Discard Play fixtures. Never combine destructive geometry rebuilds and read-only test assertions in one command-bar call: assertion rollback restores destroyed objects with locked parents and can remove the new geometry. Mutate, then test in separate commands.

Roblox teleports cannot run in Studio. Register the forest as an additional place in the same experience, set EventConfig.ForestPlaceId in both places, synchronize/save both, then publish only with user authorization. Verify real travel and source-session release in a Roblox client after publication; Studio mocks cannot prove that handoff. Save to Roblox As > existing Mining Valley > Add as new place stalled on this Studio version during this task without creating any place; inspect GetGamePlacesAsync before retry to avoid duplicates.

Forest publication workaround (30Oct): local-file Save/Publish As stalled even with an existing destination. Creating the second place from the cloud village editor succeeded; registered destination126765627359892 in universe10772407568. Prefer opening that existing cloud place and applying the deterministic forest generator plus source/client whitelist before normal Publish. Never create another destination on retry. ForestRules assertions, profile/death-chest leg fixtures, EventTravel orb rollback checks and StudioForestSpiders cover gameplay. StudioSpiderVisuals and StudioForestTraderUI use disposable client cosmetics; UI bounds are relative to the ScreenGui backdrop, since IgnoreGuiInset produces negative screen Y.

30Oct same-place migration supersedes the separate-place trial: EventForest.Integrate adds a persistent Halloween forest model under MiningValley, aligned to ForestFrame at(-146,0,95), facing+X so local+Z extends west beyond the shared gate, with no extra spawn. Server starts ordinary village services and ForestService together. WalkThrough=true bypasses all gate-movement logic. Remove the event stop wall, the forest front wall and duplicate return gate; forest ground starts exactly at its local Z=0 plane. Do not place the forest outside Config.MapBounds: Sprint.Step recovers out-of-bounds roots to the village centre. Tests must exercise the full movement service, not only EventTravel. PlayerPosition accepts only the additional authored forest region. CaveLighting owns per-client village/mine/forest lighting; EventGateFX swaps sign wording. Build watches EventForest too. UpdateEventWorlds bakes the integrated forest into the main place and also retains the legacy standalone artifact for compatibility; only the main place needs publication. Do not delete/reconfigure the existing cloud forest merely to finish this change. Native StudioUnifiedGate/UnifiedForestUI/UnifiedForestReturnUI plus translated spider/torch fixtures verify the integrated path.

Forest visibility: CaveLighting temporarily detaches the local Atmosphere in the forest because Atmosphere suppresses Lighting distance fog; it restores the same object on exit. Cached active PointLights named Torch light and ForestSightLight lamps determine the strongest nearby sight bonus, with expiry and line-of-sight checks. Village/mine modes retain prior lighting. EventGateFX projects the return words into a ScreenGui with perspective and portrait width fitting, because distance fog culls even AlwaysOnTop billboards. Outside the forest the original occluded world billboard is restored. EventForest v9 includes the detailed collector and permanent entrance lamp; all artwork retains ForestTrader proximity identity. StudioForestVisibility uses disposable client cosmetic lights/wall and tests fog, torch, obstruction, expiry, lamp and return/day restoration without grants.

31Oct cart movement supersedes the automatic handle-grab notes above: MountMinecart is an explicit server-validated request from the native E/touch prompt. MinecartModel.Mount uses massless, noncolliding native Welds attached to the owner's character root on each client; parked carts use authoritative frames. Do not PivotTo mounted art or set mounted cargo CFrames: cargo changes update Weld.C0. The Bed primary pivot follows physics for safe detach. Loading runs independently of menu/mount/grounded movement restrictions, retaining 3D reach and wall checks. StudioMinecart covers mixed-ore loading while paused/explicit remount; StudioMinecartMount covers90frames of native transforms and cargo/detach isolation. Run scripts with current pwsh; Windows PowerShell5 string Split overloads break existing test harness extraction.
