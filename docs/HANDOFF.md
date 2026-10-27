## Temple automation, bags, warehouse recipes and thumbnails (2026-10-27)

User confirmed “bag”, not “pouch”: item-shop paid unlock and its feedback now say Second bag; internal SecondPouch IDs/save fields are unchanged. Doubled all20 warehouse ore recipes after their existing rounding, including128 Diamond at rank20; coin prices/capacities/cosmetic boxes unchanged.

Auto-run is one temple rank at level7 for500 coins, requiring Run rank1. Auto-mine is one rank at14 for2,500 coins. Buying either exposes responsive settings cog and owned ON/OFF toggle(s). Server validates allowed IDs/boolean/ownership/profile readiness. Both default off, persist through ProfileCodec and clear on gameplay reset. Auto-mine requests the existing timed server controller and repeats without click/ContinuousMining, selecting eligible nearby ore/uncleared passages with equipped pickaxe, remaining energy, durability and bag space. Stops on target/range/tool change, setting off, menus/focus loss/death; automatic validation failures stay quiet. Auto-run hides Run, uses purchased speed/normal energy, pauses behind modals/focus loss/seating/death and resumes at20energy after exhaustion. New All temple upgrades admin fills the twelfth two-row slot and maxes only Config.PersonalUpgrades; paid DoubleXP/storage/XP/gold untouched.

RunCore passes, including new actual-controller coroutine fixture, validated settings, purchase/prerequisite/level checks, all20 exact warehouse recipes, auto-run exhausted recovery/menu/seating, profile toggle roundtrips/legacy/unowned normalization, guarded admin grants. BakedCliffs/BakedMountains pass unchanged world/native streaming; generated place rebuilt. Studio fresh Play loaded without game-script errors; settings cog/panel visually checked desktop and iPhone17 Pro landscape, admin twelve-button layout checked. UI ownership preview was client-only and disappeared on Stop. No real admin grant/reset, live profile write or Robux purchase. Native API access remains disabled. All68 source strings were synchronized and equality-asserted; native streamingtrue; user’s original edit camera restored. Final Roblox draft save completed21:31:52.526; no publish/push.

Two 1920×1080 gameplay screenshots in assets/thumbnails/ (under0.8MB each), captured through native Studio Screenshot. Creator Dashboard uploads completed and moderation approved: village overview active on Home; detail gallery saved order existing branded cover, village, willow quarry. Proof .tools/home-thumbnail-proof.png and .tools/thumbnail-gallery-proof.png. Current browser tab is thumbnail gallery. Updated release review. No audience/access settings changed. Preserve unrelated public/ and src/.Welcome.client.lua.swp.

## Release review and polish (2026-10-27)

Full findings/acceptance checklist: docs/RELEASE_REVIEW.md. Added shared narrow-screen HUD positions and a readable three-column portrait daily calendar; level/tutorial/shop/daily modal sequencing, action guards and toolbelt hiding; longer auto-height feedback bubbles; narrow admin shortcut position; repaired pouch separator and several player-facing messages. ProfileCodec preserves >1e12 saved cash as wallet plus GoldCredit (previously the entire balance became zero), with repeat-roundtrip regression coverage. No geometry/economy changes. Updated stale documentation/checks and added StudioReleaseModals; physical corridor wall test now approaches across X from the actual walking lane rather than running along Z past a segment end.

RunCore and all three baked scenery checks pass. Studio expanded map and flowing-water checks pass (108 channel samples); physical18-rig jump check passes14 gates/four wall categories. Desktop/iPhone17 Pro landscape and portrait HUD/calendar reviewed; every portrait calendar label/long grand-chest description fits and full card is within GUI bounds. Shop warehouse all ranks/mirrors, currency gates and modal queuing pass. Normal disposable-preview walkthrough bought Wooden with starter5coins, mined1Clay through the server controller (native Tool/grip and nonoverlapping Mine/Jump checked), sold it through UI for2coins, and verified tutorial transitions. An actually earned five-minute preview gift was collected with confetti/reward popup. No admin grants/reset, real Robux spend or durable profile change.

Chrome dashboard read-only: private, Minimal rating complete; identity/2FA/Kids fee complete;250 highly engaged players incomplete and under16 access still gated. Ten IDs/prices correct,7 public-listed offers (3passes,2coinchests,2orbproducts); merchant offers and normal drink unlisted; native public-shop buttonoff. MaxPlayers50 has no load-test evidence. Icon/one detailthumbnail present, homepage thumbnails/video absent. Last7day error report0/no-data; performance has insufficient traffic. Latest published version123; latest polish is saved draft only. Final UTF8 source audit Missing[] Changed[], native streamingtrue, EDIT. Camera restored; Ctrl+S completed16:53:58.298. Generated place rebuilt; no agent publish/push. Preserve unrelated public/ and src/.Welcome.client.lua.swp.

## Alpine mountain backdrop (2026-10-27)

Replaced the two groups of four plain Distant alpine peak wedges with Aerophagia’s free Mountain model11386636281: two textured MeshParts with SurfaceAppearance, rocky spires/green slopes/snow tips. Added six broad low SpecialMesh sphere foothills joining the village garden banks and burying flat stock bases. Peaks at(-235,400) and(230,435), scaled4.4/4; eight static scenery parts total, no collision/query/touch/shadow casting, automatic render fidelity. Source store reports11,222 triangles/2 MeshParts. The other initially acquired free pack2884964461 was inspected only in browser and is not used in the game.

assets/AlpineMountains.rbxmx contains only two inspected meshes/appearance maps, no scripts. Build embeds templates into ServerStorage and merges shared strings with prefixed referents. New MountainScenery.Upgrade is repeat-safe; VillageDetails calls it for fresh worlds. tools/UpdateMountains.lua and tools/BakeMountains.luau cover Studio and offline scenery-only migration. MountainScenery added as eighth watched generator. Credit/licensing link in assets/ALPINE_MOUNTAINS.md. Native asset preload completed with zero failures; client Play confirmed both streamed meshes, desktop/player-height and iPhone17Pro landscape visuals reviewed. Phone preview .tools/mountains-phone-preview.png; acquisition proof .tools/alpine-mountain-owned.png.

RunCore, BakedMountains, BakedCliffs and BakedRoomScenery pass. BakedMountains also compares all other parts/collision to .tools/BeforeMountains.xml, within binary-save precision. A full Studio export had pre-existing cave-puddle placement differences from the tracked bake; the final artifact instead applies only mountain changes to the old tracked world, retaining its other geometry. The loaded Studio scene retains its pre-existing other edits. User’s current editor camera was captured/restored; generated place retains explicit OverviewCamera.json bookmark. No profile grants/reset or agent-triggered game publish/push. User independently published v123 during work (observed in Studio output); latest metadata/source cleanup saved as a draft afterwards. Unrelated public/ and Welcome swap file preserved. Commit includes regenerated place and scenery assets.

## Tutorial guidance and daily gift celebration (2026-10-27)

First ore tutorial now explains XP and improving mining; first sale explicitly points to the level4 pickaxe. Existing level-up celebration has a special first level-up (1 to2) card with the temple priest/click-and-hold hint and future unlocks. It waits for dismissal, scales compactly on short screens and reserves native toolbelt space. No extra tutorial save flags or duplicate level-up popup.

Daily present/countdown or tick sits immediately left of coins, using a slightly wider27% top-right group; money and warehouse occupy the right remainder. No long daily label. Successful DailyService claims return the actual awarded reward table; Server sends it via Feedback DailyGift exactly once. Daily UI closes the calendar and shows matching XP/coin/chest art, awarded amounts and supplies, a full-bag waiting note, confetti and a dismiss button. Shop suppresses the redundant generic toast. Rejected/duplicate claims return no reward payload/celebration. LocalGiftActive blocks mining, consumption and running, hides the native backpack during the modal, and suppresses other tutorial overlays. Level-ups queue behind the calendar/gift rather than being lost underneath.

RunCore passes, including exact reward payload vs actual grants across all10 days, early/repeated rejection and chest pending items. Generated place rebuilt. Studio iPhone7 landscape first ore/sale TextFits passed; final first-level card text fits and button is above the toolbelt. Present/coin/warehouse spacing and labels fit. Grand-chest cosmetic Feedback preview closed the calendar, displayed all supplies/full-bag note, hid the toolbelt, showed confetti and dismissed correctly. Desktop XP gift uses XP artwork; a client-only level-up queued until dismissal and then displayed correctly. No real reward claim, inventory/XP grant, admin reset or DataStore access change; previews discarded on Stop. Final sources synchronized; Studio draft save completed. No game publish/push. Edit camera, unrelated public/ and src/.Welcome.client.lua.swp preserved.

## Three-charge teleport orbs (2026-10-26)

Each orb now lasts three successful teleports, then expires. Rules tracks counts of partly used one/two-charge orbs separately from total TeleportCrystals; full orbs are inferred. Lowest-charge orb is used first. New rewards/purchases/pickups/admin grants start full; legacy saves also start full. Codec stores normalized wear; death chests preserve wear even on partial pickup into a nearly full bag. Reset/death clears carried wear. Cancelled/interrupted teleports retain charges. Native stack and bag card show next-orb charges and refresh even if total count stays unchanged.

RunCore passes including nine trips/three orbs, mixed wear, codec roundtrip, partial death recovery and native tool charge updates. Studio isolated actor passes all three teleports and one expiration, twenty grass spawn/expiry checks, no real inventory grants/reset. Desktop bag and iPhone17 Pro landscape card inspected; TextFits and live 2/3 to1/3 refresh pass. Source synchronized and generated place rebuilt. Both public Roblox descriptions now specify three charges per orb, pack nine trips. Prices remain5/10. No real purchase. Browser proof .tools/orb-three-charges-proof.png and .tools/orb-three-charges-pack-proof.png. Studio draft saved; no publish/push. User edit camera and unrelated public/ preserved.

## Daily chest orbs (2026-10-26)

Day5 small daily chest now additionally grants1 village teleport orb; day10 grand chest additionally grants3. Other days give none. DailyRewards returns explicit Orbs count; DailyService queues PendingTeleportCrystals inside existing atomic GrantReward claim, then uses capacity/alive-safe delivery. The full-bag claim message includes pending orbs. Existing saves already preserve this pending key. Chest descriptions list the orb quantities. No retroactive reward for already-claimed days.

RunCore passes, with all100 level chest counts, non-chest exclusion, full-bag backlog and duplicate/failed-save chest claim checks. Built tracked place. Final daily sources synchronized into Studio; desktop small chest and iPhone17 Pro landscape small/large descriptions pass TextFits and visual checks. Cosmetic client preview only; no real reward claim/reset/grant. Studio draft save completion confirmed. No game publish/push; unrelated public/ preserved.

## Village teleport orb and cave splash (2026-10-26)

Implemented the requested server-shared30-minute grass pickup with normal DroppedItem five-minute expiry, capacity-safe atomic collection, counted native tool, bag card/graphic, saved carried and pending inventory, shared death-chest capture/recovery and server-validated two-second teleport to CampSpawn. Consumption occurs only on a successful teleport, with alive/equipped/duplicate/cancellation/death/reset guards, native destination streaming and location capture. Nearby clients render departure/arrival rings and spiralling sparks with a soft sound. Cave drips play bundled impact_water.mp3 quietly within22 studs; invisible ripple persists2s so audio tail can finish.

User corrected faceted crystal design to polished mystical crystal ball, then renamed it Village teleport orb. Final CrystalModel has glass sphere, opaque tinted heart (transparent interiors disappear through Roblox Glass), highlight, low-rate mist/vortex particles,8 curved aura beams and one small shadowless light. UI preview and bag card match. Internal TeleportCrystals/PendingTeleportCrystals/TeleportCrystalTool/product keys intentionally remain stable. Guarded admin +1 orb queues pending if bag is full; panel now6 columns and still2 rows.

Created real products3722507768 (1 orb /5 Robux) and3722508373 (3 /10), managed pricing disabled. Both renamed, given generated crystal-ball pictures and explicitly published into the public Shop ONLY; custom item shop/temple have no orb purchase card. Browser proof .tools/orb-public-shop-proof.png. Receipt awards use existing atomic GrantPurchase and profile codec, preserve paid overflow through rejoin and never affect dwarf offers/gold. No real purchase was made. New PNGs in assets/purchase-icons/.

RunCore passes (including new receipt/retry/full bag, native tools/count, codec, death recovery, teleport/timer/cancel and admin permission/pending tests). Built tracked place; BakedCliffs passes unchanged geometry/camera/native streaming. Studio isolated native actor test passes20 actual grass spawns, expiry tag, fixed CampSpawn arrival, one consumption and anchor release; no real player profile altered. Final polished orb inspected on iPhone17 Pro landscape emulator; two-row admin +1 orb panel passes screen bounds and label checks, bag card/viewport/count passes. Cosmetic local-only inventory preview restored; no real profile grants/reset. A temporary control issue came from a command helper retaining the old Studio window; recovered by passing current window983088 explicitly. All final sources synchronized; Studio draft save completion confirmed (Saved new changes in Mining Valley to Roblox). User edit camera retained, runtime previews removed. No game publish or push. Preserve unrelated public/.

## Cave puddles and occasional drips (2026-10-26)

Replaced five blue rectangular cave pools with ten small irregular dark reflective puddles, one beneath each ceiling stalactite. Scenery.CavePuddles is repeat-safe and called by fresh MineLayout and existing-map Upgrade. Five overlapping flat rounded lobes per puddle have slight height offsets to prevent coplanar flicker; all cosmetic/noncolliding/nonquery. CaveDrips.client watches streamed attachments and emits one falling drop every random3–5s only within140 studs of the camera, then an expanding fading circular splash. Client-only parts expire within2s; no server replication/custom streaming.

Changed sources compile; BakedCliffs and BakedRoomScenery pass. Studio EDIT raycasts pass all10 landing positions on Room floor; play observed6 drops in12s nearby with no effect errors. Existing Studio edit sources and puddles synchronized; user camera restored before draft saving. No gameplay balances, grants/reset, game publish or push.

# Handoff to the next Codex session

## Flowing water surface (2026-10-25)

RoomScenery version4 adds64 translucent water surfaces with downstream metadata and two native Beam layers each, using bundled smoke_main.dds as soft moving ripple/foam texture. Water muted36/83/90, transparency.34, reflectance.04, visible pebble beds/darker wet banks. Removed static glint bars. Native texture scrolling1.8 studs/s on level sections and6 on drops; positive TextureSpeed moves Attachment0 to1, never uphill. Basin direction is toward spring spillway. Six beam segments are required for four-keypoint fade (one segment made both transparent endpoints interpolate invisible, fixed during preview). No scripts/frame loops/custom streaming. Glass preview was too opaque/glary, reverted to translucent SmoothPlastic.

BakedRoomScenery and live StudioRoomArt assert all64 surfaces/two beams, downstream attachment order, visible fade segment count, correct speed and faster drops. Saved modern TextureContent is supported by Lune test fallback; legacy Texture accessor works in Studio. BakedCliffs still passes unchanged camera/streaming/barriers. Desktop spring/passage and phone landscape surfaces inspected. Source/scene synced; captured camera restored; final draft save completion confirmed. No profile changes/publish/push.


## Rock-face rivers and passage channel (2026-10-25)

RoomScenery version3 extends all five room streams to two actual wall blocks each, with dark rock-mouth panels and stone arches/jambs; spring source enters raised basins. Select nearest unused physical Quarry/Cavern wall, not ideal circle coordinates (mouths must not fall into a passage opening). Store StreamEndpoint metadata. New PassageStream connects existing Greenstone/ironwood water via room arcs and Road5 left edge atX=-11, with noncolliding gravel banks/glints. Native streaming and all progression/gates unchanged. Room5 flat floor overlaps the slope: analytic cylinder-edge intersection inserts a tiny cascade at the rim so water never disappears under its floor. MineLayout calls ConnectPassage after room creation; Upgrade replaces the channel repeat-safely.

BakedRoomScenery passes10 mouth endpoints/6+ passage segments/alignment/static budget/repeat migrations; BakedCliffs passes unchanged walls/gates/bookmarked camera/streaming. StudioStreamConnections checks raycast hits against actual wall faces (filter excludes overlapping invisible shields), passage side clearance,108 supported water samples including cascade. Full live EDIT ExpandedMap audit passes. Desktop passage/ironwood visually inspected; no physical-phone FPS claim. Sources and geometry synced in existing Studio edit; captured user camera restored and final draft save completion confirmed. No publish/push/profile changes.


## Eleven-room art and streams (2026-10-25)

New RoomScenery module replaces all11 landmark assemblies with detailed themed props, especially willow32 curved hanging leaf strands (160 segments/320 lance leaves), roots and arched boughs. Wagon has rails/sleepers/wheels/straps/cargo/shovel; arches segmented/weathered; hoist braced with pulley/rope/staved bucket; spring has connected basins/cascades/outlet; red ironwood, curved fossil ribcage, pointed crystal organ, spotted glowcaps, forge/anvil/tools and Stonebridge arch/crest/rubble. Five shallow streams in rooms1/3/5/6/9 with gravel/reed banks, current glints and seep rocks. Retuned cavern pool material to avoid glass glare. Water remains decorative over intact floors; no swimming/gameplay changes.

1214 static cosmetic parts total, all anchored/noncolliding/nontouch/nonquery; willow strand/leaf shadows disabled, no dynamic scripts or additional lights. Native streaming retained. MineLayout delegates only its landmark function; Build now tracks RoomScenery as seventh scenery generator. tools/UpdateRoomScenery.lua is repeat-safe landmark-only migration using a fresh module clone (Studio requires cache modules). Old duplicate-name children are unordered: use unique anchors or all-part centroids/known crystal size. A fossil frame issue was caught during visual review and fixed before final build; BakedRoomScenery/StudioRoomArt now assert exact room-floor height, upright axes and protected alcove radius.

RunCore passed; final changed modules compile. BakedRoomScenery passes all11 aligned landmarks,5 streams, leaf structure/static budget and repeat migration. BakedCliffs passes unchanged784 shields/14gates/camera/native streaming. Actual Studio EDIT full ExpandedMap raycast audit passes after final art, including paths/floors/ore/drill access. All11 landmarks visually inspected desktop, willow/spring on iPhone17 Pro landscape emulator. No FPS or physical-phone performance claim. Source and geometry synchronized into existing Studio; review camera restored and final draft save completion confirmed. No purchases/grants/profile reset/publish/push.


## Public coin chests, Double XP and warehouse boxes (2026-10-25)

User chose50/200/500 Robux and permanent XP. Created real products SmallCoinChest3722366049 and LargeCoinChest3722366319; DoubleXP pass2053788192. Configured prices and disabled managed pricing, uploaded chest artwork and new code-drawn XP picture. Published ONLY public shop catalog listing changes explicitly requested by user: all three Listed; existing merchant/drink products remain unlisted. No game publish. Proof .tools/new-shop-listings.png.

Chest rewards use quarter of level-equivalent dwarf value (rounded up) for small, four times small for large. Receipt-level calculation supports public purchases; saved per-product quote floors protect in-game quotes after disconnect/reset. Atomic receipt history/gold credit, overflow preservation, no XP, no dwarf encounter/quote interference. Double XP verified by Roblox ownership on join/purchase, doubles successful mining XP only. Daily/admin unchanged. Cards in item shop / temple respectively.

Warehouse20 coin/ore ranks now add100 ore capacity and exactly one cosmetic box; base100 no boxes, maximum2100 or4200 with double shelves. Four rows of five; paid back shelf mirrors all owned front boxes. Removed depth extensions. Existing ranks/capacity/ores preserved. Costs1.75x, staged local ores1..19, final64 Diamond; required levels6..100 retain all former warehouse milestones so every level2..100 still has an unlock. Fixed maximum-rank warehouse quote indexing (previously max-rank shop refresh could throw).

RunCore passes, with added external/repeated/delayed chest receipt/dwarf isolation, XP entitlement and doubled hit, quote save/rejoin, all100 chest scaling and all21 warehouse capacity states. Targeted commerce rerun after pass-check isolation passes. Built tracked place with official Lune shelf migration preserving surrounding world/camera/native streaming; BakedCliffs passes. tools/UpdateWarehouseShelves.lua is repeat-safe EDIT migration. StudioShopWarehouse PASS desktop and iPhone17 Pro landscape, all ranks and mirrors/noncolliding props; item/temple phone cards and four rows visually inspected. Reversible client preview only, no admin grants/reset or purchase prompts. Sources/geometry synced in edit and draft saved; final CommerceService pass-check refinement synced and draft save completion confirmed. Real money/durable cloud purchase remains untested. Publish updated game code before live testing.


## Temple expansion (2026-10-25)

Run now has30 ranks (18 to81 studs/s), Endurance20 (+45 each, max1000), Recovery20 (same old maximum3.6483/s). Removed bench multiplier copy; sitting mechanic unchanged. Explicit rank unlock schedules fill every player level2..100 together with other upgrades; final Run98/Endurance99/Recovery100. Endurance doubles in price each rank: final262,144,000 coins, all ranks524,287,500. Other final ranks retain64 Diamond requirement, now tied to MaxLevel rather than rank10. Old Recovery saves migrate two ranks per old rank once via TempleUpgradeVersion=1, preserving their rates; Run/Endurance owned ranks stay intact.

RunCore passes including every-level coverage, caps/costs/transactions and all old Recovery ranks migrating and rejoining without doubling twice. Config baked into the existing editable world and tracked place rebuilt; BakedCliffs passes, overview/native streaming retained. Config/Progression/ProfileCodec synced into Studio edit and draft save confirmed. StudioTempleBalance PASS on desktop and iPhone17 Pro landscape: actual temple cards/caps/copy and max stats; temporary client attributes/position only, no purchases/admin grants/reset or persistent profile changes. This draft save also includes the preceding quiet Level100 fix; its separate regression remains unexecuted. No publish/push.

## Quiet admin level100 (2026-10-25)

Level100 button signals HUD locally before its server request to clear queued/current celebrations and suppress only the exact maximum-level XP jump for five seconds. Intermediate XP gains still celebrate; LevelUp explicitly cancels suppression, and profile reset clears it. No progression/permission changes. StudioSilentLevel100 is a guarded reversible client-only regression: normal popup, shortcut clears popup/queue, normal popup works again; never invokes an admin grant.

Both changed clients compile; tracked place rebuilt and both sources synced in Studio edit before starting preview. User actively tested admin grants/gameplay during preview; repeated native input-interruption guards prevented executing the automated client regression. Do not claim that test passed. Leave their active preview alone; draft save after Stop remains pending. Source/build/commit retain the change. No publish or profile edits by assistant.

## Admin coin grant and level100 (2026-10-25)

Admin Money now adds100 million coins. Added server-validated Level100 action setting XP to level100 threshold, preserving surplus XP if already capped. New Level100 button directly beside LevelUp. Rearranged remaining actions into exactly two rows of five (Fly/reset move to final two slots). DebugLiveAssertions covers unauthorized/unready rejection, level100 threshold/surplus and100-million grant.

RunCore and build pass. Both sources synced in Studio edit. StudioAdminLayout verifies labels/adjacency/ten unique slots with no grants/reset; desktop and iPhone17 Pro previews checked. The money label assertion strips rich-text tags before matching. No profile changes, publish or push.

## Running energy halved again (2026-10-25)

Latest user request halves drain again: Config.Energy.Drain now1.25/s (was2.5), so a base100-energy bar lasts80 seconds of running. Updated rounded HUD and exact fractional server-energy assertions plus StudioFeatures expectation. No mining/recovery/speed changes.

## Five-minute daily gifts (2026-10-25)

Added shared DailyRewards, server DailyService and Daily.client. Server counts online seconds per player, persisted per UTC date plus first lifetime300 seconds. One claim per date; consecutive claim stages1..10 reset after a missed claim date or completion. Track XP/coins alternating, small chest on5, grand chest on10. XP uses10% of current level's full next-level XP span, coins10% of CommerceRules.ChestGold(level); day10 uses20% of both, rounded up. Day5 adds1 drink/3 bread, day10 adds3 drinks/5 bread. No fixed XP/coin amounts in the UI. Claim marker/rewards share ProfileStore.GrantReward's existing session/save lock; save failure retains in-memory marker and autosave retries without duplicate grants. Added saved PendingBread and capacity-safe mixed drink/bread delivery; bag shows waiting supplies. All daily state and first-five-minute hint reset with admin gameplay reset (paid entitlements/receipt ledger preserved).

Daily screen auto-opens when ready, shows ten cells with dim future/solid claimed/glowing current gift, coin/chest previews, countdown and selected gift contents. DisplayOrder105 puts it above admin100, below Welcome110. Daily first-five-minute hint has priority over other intro hints and appears above this screen. Existing Shop menuCore also watches LocalDailyActive to hide/restore native toolbelt without conflicting shop state; mining/drinking/running controls respect the daily modal.

RunCore passes, including new RunDaily rules/service tests (300s, same-day progress, date rollover, all10 days, missing day, duplicates, failed save, claim crossing midnight, all100 reward levels), real ProfileStore marker/reward atomicity/rejoin tests, full-bag mixed chest delivery, and daily fields/tip/backlog codec round-trip. StudioDailyUI uses only reversible client display attributes in guarded disposable preview; verified state/first-tip layering, chest/coin pictures and toolbelt hiding. iPhone17 Pro landscape and desktop previews inspected; PASS DAILY UI confirmed from actual client test result. Tests use unique fake calendar days so repeat preview runs can auto-open again. No purchases/admin reset/profile grants for testing. Final Daily.client DisplayOrder105 source synced in edit and draft save requested. No publish.

## Warehouse capacity HUD (2026-10-25)

Hud.client adds WarehouseBar directly beneath Cash, same aligned width, with “Warehouse used/capacity” and clamped proportional fill. Green through80%, orange above80%, red at/above100%. Uses Rules.Count and authoritative replicated capacity/DoubleShelvesOwned; subscribes to ore values, child additions/removals and capacity/shop changes. Hides with gold while shopping. Source synced and place rebuilt/compiled. StudioWarehouseHUD uses reversible client-only storage/attribute snapshots to check empty/33/80/81/100/overflow plus paid and coin capacity changes; desktop and iPhone17 Pro previews checked. No inventory/profile purchases or publish.

## Consumable motions and first-use hints (2026-10-25)

New Consume.client plays cosmetic hand-to-mouth loaf/can motions with crumbs/bubbles only after server-confirmed use, caching equipped geometry so the last item remains visible during the motion. Cleans up/restores arm joints after 1.4 seconds and on death/respawn. Commerce confirms kind/sequence; rejected/stacked use triggers neither visuals nor tips. Sprint HUD shows minutes:seconds beside active bread. Bread first-use hint follows eating; automatic warehouse deposit and actual pickaxe break trigger their own pending tips. Welcome queues these behind initial progression/energy tips, waits for shops/merchants to close, and keeps mobile text above native toolbelt. All three pending/seen states persist through ProfileCodec and clear on admin gameplay reset. No paid entitlement/profile changes for testing.

RunCore passes including new rejected/accepted consumption and pending/seen profile round-trip assertions. StudioConsumables uses temporary cosmetic props, client-only attribute/camera snapshots and restoration; tests both last-item motions, cleanup, three tips, countdown tick/expiry. Desktop preview visually checked; iPhone17 Pro landscape test PASS confirmed from LogService. The initial exact-second timer assertion was too strict across a wall-clock tick, so it now accepts 44/45 before verifying a subsequent decrement. Temporary fixture folder removed from ReplicatedStorage; sources synced and Studio draft save requested. No publish.

## Half running energy cost (2026-10-25)

Config.Energy.Drain reduced from 5 to 2.5 per second while moving/running. Base full energy now lasts 40 rather than 20 seconds of running. Updated exact-energy regression expectations, StudioFeatures expectation and accepted design. RunCore passes; baked Config updated without changing scenery.

## Remaining entrance bridge overlap (2026-10-25)

User still saw flicker after apron fix: Village trail connection was also coplanar with Meadow, extending to Z=23. Trimmed bridge to Z=-1..10 (size28x4x11, center0,-2,4.5). Source and existing Studio geometry synced; user camera retained. Expanded seam regression includes this bridge and 35 floor raycasts spanning both sides of entrance. Full StudioExpandedMap passes. Rebuilt baked place with official Lune migration. No publish/profile changes.

## Entrance floor flicker (2026-10-25)

Removed coplanar rock/grass overlap at the valley entrance. Entrance apron now ends at meadow edge Z=10; the two village passage landings sit 0.12 studs beneath the meadow. MineLayout and existing Studio edit geometry synced; baked map rebuilt through official Lune migration, preserving scenery and bookmarked baked camera. StudioExpandedMap adds apron separation, 15 seam floor raycasts and both landing-depth assertions; full Studio audit passes. RunCore and BakedCliffs pass. User's current entrance camera retained; no profile changes or publishing. Unrelated public/ untouched.

## Complete pickaxe catalog (2026-10-25)

Shop.client no longer skips tools after the first locked pickaxe. All22 catalog entries render in the scrollable grid, retaining shared per-item level-needed overlays and red resource shortages. Unlocked costs omit the unlock requirement. Updated CURRENT_DESIGN and PROGRESSION_LOGIC to supersede old next-locked-only rule. Source synced and rebuilt/compiled. Actual Galaxy Tab A9+ Studio client verified all22 rows exist and each lock overlay matches current level; future pickaxe rows visually present. Disposable preview position guarded/captured/restored, no purchases/progression edits. No assistant publish.


## Embedded ore deposits (2026-10-25)

Moved all34 complete ore assemblies back into matching cliff faces: reach63.5 in first quarry (was53),47 elsewhere (was37). Faces project2.5/1 studs from cliff interiors; first quarry needs extra1.5 clearance because portal shoulders otherwise occluded three edge rays. Moved34 signs,68 flank rocks,40 miner pads and their WallContact attributes with deposits, preserving stable wall/pad IDs. All510 coloured chunks now localZ-1.92 (was-2.3), emerging0.095 studs from the host face instead of floating0.125 studs away. Source MineLayout and existing editable Studio scenery synchronized. Clay/Coal transition visual checked in the user’s current Samsung tablet preview; current quarry camera/view retained. StudioExpandedMap PASSES all floors/lanes/ore-face raycasts/drill contacts plus new depth/partly-buried-chunk assertions. No profile edits or Play needed. RunCore, Build and baked cliff/camera/streaming checks pass.

Used official Lune collision-preserving assembly translation (.tools/EmbedOreDeposits.luau -> .tools/EmbeddedOreBake.rbxlx -> Build -BakeFrom), matching generator params; retained all other scenery/bookmarked baked overview. Existing Studio window is now1707x985, command bar y969 (old y871 wrong); use fresh state before input. User actively uses/publishes Studio, causing occasional input interruptions. No assistant publish; final draft save requested. Unrelated public/ untouched.


## Tablet Mine button clearance (2026-10-25)

UI.TouchAction has opt-in avoidJump, enabled for MineOre (also Eat/Drink through same action). Calculates desired button rectangle in screen coordinates against actual native TouchGui JumpButton bounds; on overlap moves center40px above jump top (56px action plus12px gap). Recalculates with viewport/layout changes; existing phone/nonoverlap positions retained. UI and Mining sources synced to existing Studio edit place; Build and both changed sources compile. User actively used Studio/published while trying to select tablet simulator; repeated input-interruption guard prevented completing tablet visual QA. Do not claim physical/tablet preview passed. No assistant publish. Unrelated public/ preserved.


## Bag full popup (2026-10-25)

Shop.client monitors total bag usage against current combined capacity in existing0.1s UI update after ProfileReady. On nonfull->full, displays exact “Bag full” in existing top translucent Toast; no repeat while full, rearms below capacity. Brief ore-award priority guard keeps final +ore feedback from immediately overwriting it. Native toolbelt unchanged. tests/StudioBagFull.lua PASSED real client exact-capacity/no-repeat/refill checks, with guarded disposable-preview client-only Clay snapshot restored. Desktop and iPhone17 Pro landscape bubble visually verified above gameplay/toolbelt; original inventory/welcome states restored before Stop. Source synced in edit, draft saved, tracked place rebuilt and RunCore passed. No publish/push; public/ untouched.


## Energy bar copy (2026-10-25)

Removed the unpurchased-run “Run locked” suffix from Sprint.client energy bar. Running/resting indicators and purchased desktop Shift hint retained. Source and tracked place rebuilt/compiled, Studio synced and draft saved; no publish.


## Gold coins and level lock overlays (2026-10-25)

Replaced game dollar symbols with gold ◉ coin glyphs in HUD, shops/selling, pedlar, gold chest, feedback/admin rewards, ore signs and village exchange emblem. UI.GoldText/BindGold colour just currency amounts gold or shortage red and preserve Robux/discount markup; internal Cash fields/save schema unchanged. World signs use shared gold formatter. Plain player-facing cash wording changed to gold coins. UI.LevelGate covers locked cards with55%-transparent dark overlay and “Level N needed”; no inline unlock-level text remains after access. Separate resource affordability keeps red for insufficient coins/ores, rather than colouring a purely level lock red. Covers pickaxes, upgrades, bread/pedlar, owned pouch upgrades, miner component choices and build purchase.

Desktop actual item shop checked locked1 and unlocked6 using client-only XP/Level snapshot/restoration; red shortage retained, no leftover level text. iPhone17 Pro landscape checked item shop and pickaxe shop: gold affordable wooden5, Copper “Level4 needed”, bread3/bags5/warehouse6 overlays readable with content beneath. tests/StudioCurrencyUI.lua PASSED actual UI module gold/red transitions, repeated refresh without nested tags, Robux unchanged, struck RRP and exact21->22 overlay removal. Only disposable preview position moved under SaveStatus preview guard and restored. No inventory/currency/entitlement purchases, no admin Reset.

All changed scripts synced to existing Studio edit place, native signs/attributes updated to match generators; exact overview restored and desktop/edit returned. Draft save observed, no publish/push. Exported .tools/GoldUIOct25.rbxl, converted with official Lune and reapplied exact bookmarked camera in .tools/GoldUIOverviewOct25.rbxlx before Build -BakeFrom (Studio export otherwise carried a stale camera). Final bake source/hash match, all784 cliff shields/14 gates/streaming/bookmarked camera and68 gold price signs without dollars verified. RunCore and Build pass. Unrelated public/ artwork untouched.


## Chest dialogue and anti-climb boundaries (2026-10-25, verified)

Borin's offer uses a rounded treasure card, open gold chest preview, large compact coin amount and "Sold to the first buyer". Plain reservation, purchase-error, reconnect and merchant-summon wording replaces profile/session/server terms. Receipt/reservation/payment behaviour retained. Actual admin SummonDwarf + proximity opened real desktop offer with5k coins and actual100-Robux price. iPhone17 Pro landscape checked with a synthetic visual offer using level100's479m amount; clear of native toolbelt/touch controls. No purchase clicked.

MineLayout adds784 invisible upright frictionless cliff shields matching corridor walls, portal shoulders and room boundaries, with bases12 studs below original walls. OUTDOOR height128; UNDERGROUND height wall.Size.Y+12 meets original tops/ceilings. Important:128-high cavern shields intersected WarehouseLink at three points; Studio raycast caught this and final caps fixed it. Gates carry CollisionHeight52 underground/128 outside. Client seal32×height×7 stays upright, clears with owner unlock, destroys on streamed removal. Visual local rocks noncolliding. Keep cave caps so underground geometry does not block paths above.

Synced all eight changed source containers in existing Studio edit place and applied matching geometry preserving scenery. StudioExpandedMap passes in EDIT and CLIENT Play: full784 shield coverage, clear lanes including WarehouseLink, floors, deposits,43 pads and14 personal gate seals. tests/StudioAntiClimb.lua uses disposable client-only cloned humanoids (no player profile changes), normal16 speed/50 jump power and6s repeated movement/jumps: PASS18 barriers (all14 gates plus one each quarry/cavern/valley/tunnel wall),17 rigs visibly exercised vertical jumps, no boundary crossed. Wall fixtures start on playable inward side. All14 personal gate attributes temporarily toggled client-only and restored, confirming collision disables/re-enables.

Disposable preview SaveStatus guarded before moving the real preview character for desktop encounter; server captured/restored pivot before Stop. No admin Reset, inventory/progression edits or real purchases. Phone visual preview did not move character. Returned to edit/desktop, restored exact assets/OverviewCamera.json CFrame/Focus/FOV. Final draft save completed; no publish/push.

Downloaded native verified map .tools/CliffsVerifiedOct25.rbxl, converted with official Lune. Reapplied exact saved overview to exported camera (.tools/CliffsOverviewVerified.rbxlx), then Build -BakeFrom. Generator source match enforced. tests/BakedCliffs.luau passes784 footprint/base/height checks,14 upright gates, camera against bookmark JSON and streaming. RunCore/Build pass. Unrelated public/ untouched. Physical-phone performance and real payment remain unverified.

## Icon and Roblox purchase artwork refresh (2026-10-25)

UI.Preview now draws a generic blue/silver aluminum lightning can with pull tab/rims, a full running figure with motion streaks, a green endurance heart, recovery cross/arrows, repeated-mining pickaxe/ring, stocked warehouse racks, separate double shelves, tapered drill head, finned engine, wooden basket and tracked frame. The held DrinkTools Tool matches the can, with welded trim and upright grip. Existing bag and bread previews retained after review. All12 models inspected in a disposable client-only desktop gallery at actual56×70 shop size; six main icons checked in iPhone17 Pro landscape. Gallery changes existed only in Play and were discarded; no profile changes or admin Reset.

Four original PNGs generated with imagegen and saved in assets/purchase-icons/. Uploaded through Chrome Creator Dashboard to five existing listings: standard drink3721702032 and pedlar3722009960 share can, gold chest3721906223, pouch pass2053619209, shelves pass2053547528. Save verified and all five thumbnails visibly present together in shop catalog; screenshot .tools/purchase-icons-proof.png. No prices, IDs, listing eligibility or shop publication changed. Chrome user enabled file-URL access after initial chooser limitation; normal native picker worked for first three, browser chooser for passes. Browser refreshed from id3 to4, user catalog tab247656450 retained.

RunCore passes including updated real DrinkTools can/stack/equip/depletion tests. Tracked place rebuilt and UI, Shop and DrinkTools synced to existing Studio. Final draft save checked; no playable-place publish or push. Untracked public/ artwork remains untouched.


## Pedlar/admin phone layout (2026-10-25)

Extracted UI.ShopTile so pedlar and item-shop cards share the exact renderer. Pedlar shows short caption, loaf/drink previews and rich-text struck regular prices20->10 coins and10->5 Robux (actual Marketplace prices). Panel226px, centered45px higher and scales into viewport minus110px to leave native toolbelt visible. Dwarf keeps original transaction/reservation flow in a290px panel. Admin panel700×218 with five top and four bottom actions, preserving Reset arming and server guards. iPhone17 Pro landscape inspected: both panels clear toolbelt, both discounted offers render, actual admin Summon pedlar works, actual bread purchase cash100->90 and Bread0->1. Disposable preview captured/restored; no admin Reset used. RunCore/Build passed; UI sources synced and draft saved, no publish or push.


## UI readability update (2026-10-25)

Level-up list iterates actual unlocks only: level7 phone preview visibly has zero rows. Machine head/engine/basket unlocks all begin Mining machine -; actual-source test traverses every component gate. Feedback Toast now has rounded dark25%-transparent background, text and background fade together, hidden when idle, above shop layers and below HUD at y50. Bread indicator46×42 with closer preview camera. Item/pickaxe cards now120px tall, horizontal icon/description/price, unchanged13/12px text. All six item-shop cards fit two rows in iPhone17 Pro landscape; pickaxe labels/prices checked there too. Desktop earlier compact layout checked; final arrangement uses the same font and responsive columns. Preview snapshot restored before Stop, no live data reset. RunCore/Build pass; source synced, Roblox draft saved, no publish or push.


## Latest verified update (2026-10-25)

Implemented expanded tutorial (Clay, first sale, one-time below-5 energy hint), carried level3 bread (20 coins shop/10 pedlar), 10/5 Robux drinks, admin merchant summons, and themed/signposted 11-room valley. Bread is a saved native Tool stack, one space per loaf, consumed through Eat/E/click/controller X; active recovery doubles for60s and cannot stack or refresh. HUD loaf icon sits left of energy. Warehouse confirmation names its transfer direction. Native landscape iPhone17 Pro preview verified the initial tutorial fully above toolbelt, actual shop purchase of two loaves, count2->1 after Eat, retained second loaf on active boost, and both warehouse labels. Disposable preview guarded by saving-unavailable status and snapshot restored before Stop.

Map bake: 3807 descendants, 11 unique landmarks, 14 gates, 43 pads (40 valley +3 workshop). 10 of21 ores defer pads to next room; Copper_1 now inroom2. Full Studio geometry audit passes including continuous floors, slopes, clear lanes, exposed deposits and drill contact; willow and copper cart visually inspected. Overview CFrame/Focus/FOV restored exactly afterwards. Generator sources, editable asset and tracked place rebuilt; all changed scripts synced into existing Studio. Roblox draft save completion observed; no publish/push.

RunCore passes including bread range/level/cash/capacity, rejected consumption, save round-trip, death/chest partial transfer and native stack tests; receipt replay and shared merchant guards remain green. Earlier desktop preview verified first-sale and low-energy prompts plus actual admin summon and pedlar bread flow. Real money purchases, durable live save/rejoin, physical phone performance and two-player merchant contention are still unverified. Discount developer product3722009960 created; both drink listings managed-pricing disabled, exact bases10/5. Artwork evidence .tools/drink-pricing-oct25.png. Unrelated public/ remains untouched.


Recorded 2026-10-24. Read AGENTS.md first. This is a snapshot, not proof of current desktop state.

## Guided first-player introduction (2026-10-24)

Added Welcome.client.lua: three succinct teal/gold cards for first join/buy pickaxe, successful pickaxe purchase/go mine, first validated ore hit/fill bag and return to ore shop. Death/bag-loss reminder included. TutorialStep0..2 and TutorialSeenStep-1..2 are server maintained and captured/validated by ProfileCodec. Dismissal acknowledges only the current server step and saves. Existing profiles without fields receive the introduction once. Card waits until shop closes. Admin Reset clears both fields and client closes admin panel on confirmation. Normal gameplay reset still preserves paid entitlements/pending paid goods. Native toolbelt Bag counter retained; no unsupported CoreGui slot recolouring attempted.

RunCore passes, including actual transaction milestone assertions and tutorial codec round-trip/legacy defaults. Actual Studio disposable-preview check guarded by SaveStatus preview: initial welcome dismissed and server acknowledgement verified; successful wooden pickaxe purchase advanced to valley guidance; actual validated Clay hit advanced to congratulations; armed Debug reset restored welcome, XP0/cash5; preview snapshot restored before stopping. All three desktop cards seen. iPhone XR landscape welcome layout seen; no physical-device or durable live rejoin check. Seven changed/new scripts synchronized in edit mode; tracked place rebuilt. No publish. User untracked public/ artwork left untouched.

## Saved user overview camera (2026-10-24)

Captured the user-positioned Studio edit camera overlooking the village square/temple. Stored exact float components in assets/OverviewCamera.json, updated only Camera CFrame/Focus in assets/EditableWorld.xml and rebuilt the tracked place. tools/RestoreOverview.lua restores this view through the edit command bar. Studio Workspace attributes OverviewCFrame, OverviewFocus and OverviewFieldOfView also retain a bookmark. No scenery or gameplay changes. Leave unrelated untracked public/ artwork alone.

## Latest admin next-level button (2026-10-24)

Added Admin > Level up. The server derives the next XP threshold from current XP, grants only the remainder, updates Level and refuses at100. Existing admin/profile-ready guards apply; client supplies no XP amount. Panel expanded and scales to fit short phone views. RunCore passes including partial XP37->50, a later threshold, maximum cap and non-admin rejection. Rebuilt tracked place and synchronized both Debug sources into the existing Studio edit place. Actual button click advanced level1 to2 and triggered the celebration. Desktop and landscape iPhone17 Pro emulation checked; no physical phone test. Returned to edit/desktop. Ctrl+S after Play reports no changes pending; draft had been saved before Play. No publish.

Investigated apparent free Robux extras without changing entitlements: direct server MarketplaceService.UserOwnsGamePassAsync returned success=true, owned=true for both2053619209 and2053547528 on the current BaukMaster account. ProductInfo identifies BaukMaster/5868545923 as creator of both. Existing join checks are using real configured pass IDs; there is no blanket Studio ownership grant. Testing a non-owner flow requires a different account or explicit Studio-only entitlement override in future. Real payment flow was not tested.

## Latest progression and level-up UI (2026-10-24)

First level-up is50 XP (level1 to2). Continuous mining unlocks at2 for60 coins: one starter run holds29 Clay plus a pickaxe, worth58 coins. Later XP thresholds use the previous curve minus50, retaining later interval pacing. XP totals/possessions are preserved. Miners unlock at10; the basic head is available then and later heads require matching manual pickaxe level+10. Requirements above100 remain locked. Engines/baskets begin at10,20,30...100. Miner action rejects/does not show before10.

Replaced the celebration with a teal/gold gradient milestone card, level medallion, individually styled scrollable unlock rows, restrained confetti, animated entrance, and an Onward button plus timed dismissal. Single-rank upgrades omit redundant rank1 text. Phone landscape gets shorter unlock rows and a raised button to clear the native toolbelt. Checked desktop and740x360 Samsung phone emulation in Studio. Actual client assertions passed: miner button hidden at9 and visible near a pad at10. Client preview XP/location were restored; no cloud player profile was edited. Portrait and physical-phone checks are still pending.

RunCore passes with explicit50-XP/one-trip-price/manual-vs-head-delay checks and updated legacy migration expectations. Generated editable map still has3433 descendants/11 rooms. Config source hash refreshed only after evaluating old/new Config with official Lune and comparing every generator-read value (Ores, OreOrder, RoomOres, MinerSlots, PickaxeOrder/names and walk speed); geometry inputs are unchanged, so no scenery regeneration was needed. Four changed scripts synchronized to Studio via imported model; final HUD/Progression refinements assigned through the edit command bar. Draft save completion observed at16:07:26: Saved new changes in "Mining Valley" to Roblox. No publish.

## Latest completed work (2026-10-24)

The user clarified that the 100-Robux second pouch is a permanent unlock followed by its own coin upgrades, independent of the main bag. Implemented SecondPouchRank save/reset/UI/visual handling, matching the main bag cash curve and level gates with no ore charge. Higher legacy paid stages remain preserved. The dwarf chest grants ordinary spendable game coins.

The full village and eleven-room valley are now editable in the existing Studio place. Observed edit-mode map: 3,433 descendants, 11 rooms, StreamingEnabled true; overview frames village before Play. All 55 source scripts synchronized using native Import Roblox Model and short recursive source merge. Studio Download a Copy produced `.tools/WorldBake.rbxl`; official Lune 0.11.1 converted it to XML offline. Terrain's unknown VoxelGridAssetContentMap binary property warned during conversion; Terrain is excluded from the extracted scenery, which is built from Parts. Build verifies all six generator sources. Tracked assets/EditableWorld.xml preserves Workspace map/camera, Lighting and SharedStrings. Default build succeeds; no custom streaming or whole-map persistent/atomic setting. Keep native engine defaults.

RunCore passes including independent coin pouch ranks, drink capacity/tools, paid delivery, receipt retry/replay and saved location guards. Studio Play starts with the baked map. Command-bar actual-module preview checks passed for independent coin spend/rank, real drink Tool equip, capped recovery and full-energy rejection, and safe village position resolution against real geometry. Command-bar requires maintain isolated module state, so tests explicitly initialized Position/Sprint state. Native client toolbelt visibly shows Energy drink Ă—2 equipped and Bag 2/135, with a bottle in the avatar hand. Preview data is disposable and saving was unavailable; no cloud player profile was overwritten. Real phone UI, underground restore, stream-out/in, two-player purchase contention and durable live rejoin remain unverified.

Drinks occupy one bag space each, use the native toolbelt, and replace Mine with Drink when equipped. Server checks real equipped Tool, quantity, life and exact energy. Full/max/dead rejection consumes none. Paid receipts arriving after a bag fills enter saved pending delivery. Drinks follow shared death-chest/reset rules. PlayerPosition saves last safe coordinates/yaw, restores first rejoin spawn with bounded native streaming prefetch, checks floor/headroom/body clearance, clears velocity, and falls back to village for invalid locations. Death/reset clear the old point.

CommerceService is the sole receipt callback; ProfileStore atomically records reward and receipt under session lock. Passes are server verified; gameplay resets preserve entitlement/receipts/pending paid delivery. Pedlar visits five minutes per twenty; dwarf first five minutes/hour, held while dialogue/purchase is open, shared one sale/server visit, gold min5000 or10x best level-eligible tool investment. Warehouse upgrades visibly extend the personal cosmetic shell; paid shelves double capacity and toggle back shelving. See ROBLOX_PURCHASES.md.

All four real listings are configured: Energy Drink product3721702032 (existing,base10, existing managed pricing retained), Second Bag pass2053619209 (existing, enabled at100), Double warehouse shelves pass2053547528 (created,500), Dwarf chest product3721906223 (created,100). Descriptions match the final behaviour. Real IDs synchronized into Studio; observed LISTING_IDS_SYNCED. Final Ctrl+S completion observed at15:45:28: Saved new changes in "Mining Valley" to Roblox. No publish or real Robux transaction occurred. Default listing artwork is used. Source and generated place are current.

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
- Real purchase testing remains pending; listings and IDs are configured. With nonzero IDs, native purchase flows replace unconfigured free Studio previews. Legacy stage IDs remain zero for compatibility. See ROBLOX_PURCHASES.md.
- Audio is a simple common-theme arrangement using installed Roblox samples, not bespoke uploaded music.
- Late-game economy/travel/energy/storage and replacement frequency need actual playtesting despite invariant checks.
- No offline production, miner frame variety/failure simulation, or usable final room-to-village return passage yet. These are future directions, not current implementation obligations.
- Existing live test snippets include historical assertions (Studio-only debug visibility, ten-hit passages, old map/pad counts). Read them before use; current design and code win over obsolete tests.
- No Git remote was configured as of this handoff. There was an earlier request involving GitHub issues, but no current claim is made that all online issues are closed. Inspect any connected repository/issues only if relevant to a new request.

## Next-session orientation

1. Open this repo in Codex rather than the former OneDrive folder.
2. Check Git status/history and current instructions. Inspect the latest commit and draft-save note; live listing setup and remaining visual/purchase tests are still pending.
3. Inspect available tools and actual Studio state; do not reuse old process/window IDs or command-bar indexes. The editable bake is complete; resume remaining visual checks and live listing validation.
4. For a new task, read its relevant modules and current design, implement on disk, run meaningful checks, rebuild/sync, visually verify when needed, draft-save and commit.
5. Update these docs when decisions change. Keep product rules out of an ever-growing contradictory history section.
