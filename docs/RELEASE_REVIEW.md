# Release review — 27 October 2026

The local code/Studio polish pass is complete. Release still requires the live acceptance checks below. This review did not publish the game, change audience/security settings, spend Robux, reset progress or grant goods to a real profile.

## Changes made

- Added one shared responsive HUD layout. Narrow screens retain readable gold/warehouse/XP displays, a separate present button, and space for the bread icon/countdown below Roblox's top controls. Landscape positioning is retained.
- Reflowed the daily calendar into three columns on narrow screens, with a taller card and readable descriptions/buttons instead of shrinking the whole desktop calendar.
- Queued level-up celebrations behind shops, merchants, tutorial cards and daily gifts. Tutorials/daily popups defer while a level card is active. Reset/profile reload clears pending level celebrations.
- Blocked bag/shop opening and mining/consumption/running input behind the relevant popups. Nearby shops open after the blocking popup closes without requiring the player to walk out and back.
- Hid the native toolbelt during level celebrations and restored its prior state afterwards.
- Let feedback bubbles grow to fit wrapped text and gave longer messages more reading time, while retaining quick cumulative mining notes.
- Moved the admin shortcut below the narrow-screen HUD.
- Fixed a corrupted separator in the second-pouch name; replaced technical death wording and inconsistent SELL/green-shop messages with lost-bag/ore-shop wording; simplified the bread-effect rejection.
- Fixed saved wallets above one trillion coins: retain the wallet cap and move excess to saved gold credit, instead of rejecting the entire balance as invalid. Regression checks include a second save/reload without duplication.
- Updated stale daily UI/scenery assertions, corrected the physical wall test to approach corridor walls across their thin axis from the walking lane, and added a reversible popup sequencing test.
- Corrected design/purchase/economy documentation to match all pickaxes, 30/20/20 temple ranks, two-row admin layout and ten configured purchase listings. Rebuilt the tracked place and synchronized changed Studio sources.

## Verification

- RunCore passes: all source compilation; progression/economy, inventory and wear, death chests, admin authorization, location, daily rewards, session locks, receipt replay/retries and pending paid delivery.
- BakedMountains, BakedCliffs and BakedRoomScenery pass. No geometry or balance changes were needed in this pass.
- Studio EDIT expanded-map checks pass: 11 rooms, 14 gates, 43 pads, floors/lanes/slopes, ore access and wall contact. Live flowing-water/stream checks pass, including 108 supported channel samples.
- Physical Studio jump test passes with 18 jumping rigs: all 14 closed gates and four representative wall categories. Structural checks cover 784 wall shields. This is a representative physical check, not a claim to have jumped against every individual wall.
- Desktop and iPhone 17 Pro emulation checked. Portrait HUD labels fit; the entire portrait daily card stays within the phone's GUI bounds and every calendar label/long grand-chest description fits. Phone landscape Mine and Jump bounds do not overlap.
- Reversible client preview verifies level-up queuing, first-level text fit and native belt restoration. Mobile currency/locked-level overlays and all warehouse ranks/mirrored boxes pass; item-shop chest cards and temple Double XP card are present.
- Normal first-player preview: starter five coins buy one pickaxe; tool/grip appears immediately; completed server mining cycle gives Clay/XP; normal shop sale gives two coins and first-sale guidance. An actually earned five-minute preview gift closes the calendar and shows its XP/confetti celebration.
- Studio uses a disposable preview because API access is disabled. No durable cloud save or real purchase is claimed. Native streaming remains enabled; no new custom streaming or scenery work was added.

## Creator Dashboard findings (Chrome, read-only)

- Experience remains private/available to collaborators and eligible early testers. The Manage audience page still requires the explicit public-release step.
- Content rating is completed: Minimal, no descriptors/non-compliant regions shown.
- Identity, two-step verification and the Kids & Select publishing fee are marked complete. The 250 highly engaged players step is incomplete (zero shown), and the page says under-16 testers cannot access yet. Confirm Roblox's younger-audience review/eligibility status before promising that audience a launch. Do not pay the fee again merely because this step is incomplete.
- Latest published version is 123 (27 October, 12:24 PM); later draft versions are not the playable version. Publish the final tested draft before live acceptance testing.
- Maximum visitor count is 50; no load-test evidence supports that capacity yet. Social slots are Roblox optimized.
- Ten configured listings: seven products and three passes. Prices match 5/10 orb offers, 50/200 coin chests, 5/10 drinks, 100 dwarf chest/pouch, and 500 shelves/Double XP. Managed pricing is disabled in the displayed listing tables.
- Public Shop lists both orb offers, both coin chests and all three passes. Dwarf/pedlar offers are unlisted as intended; the ordinary energy drink is also unlisted (available through the item shop). The optional native in-game Shop button is off.
- Icon and one experience-detail thumbnail are present. Two current-game screenshots were added on27 October: village overview and willow quarry. Village is the active Home thumbnail; detail page has the existing branded cover followed by village and quarry. No gameplay video is configured.
- Error report shows zero/no reported errors for the last seven days. Traffic is too small to establish stability; performance page has no meaningful phone/tablet/load metrics.

## Required before public release

1. Publish the tested draft while retaining private/test access; start fresh Roblox servers for acceptance checks.
2. Test durable live save/rejoin with test accounts: coins, ores, tools/wear, saved toolbelt ordering/removals, upgrades, installed miners, warehouse, tutorial/daily state, orb charges and surface/underground location. Verify death and an interrupted/rejoined session without wiping anyone's real progress.
3. Test official purchase flows/delivery: pass ownership after rejoin; one repeatable product exactly once; full-bag supplies retained at the item shop and collected one per click; public-shop orb/chest purchase delivered after joining; cancellation and delayed receipt. Use Roblox's supported test flow where available; arrange controlled paid testing separately if needed. No real purchase was made here.
4. Two-player live test: shared coin/death chest pickup, private miners, independently opened passages, dwarf reservation/cancellation/one sale for everyone, disconnect during reservation and dialogue staying open beyond his expiry.
5. Physical phone/tablet playtest with durability stack counts/bars, auto-mine swing, auto-run after death/boundary recovery, lost-bag receipt contents, reduced jumping, custom toolbelt scrolling, hold-and-drag assignment/reordering/removal, fixed Bag visibility, touch held mining, movement, consuming, selling, warehouse transfers and streamed travel/teleport. Measure loading, frame rate and memory on an older phone; emulator layout checks do not establish device performance.
6. Load-test the configured 50-player limit or choose a smaller launch cap before opening to everyone.
7. Have fresh players play the early loop without admin boosts, and sample later progression; confirm tool replacement, energy/resting, prices/travel and unlock pacing feel fair. Automated invariants cannot decide whether it is fun.
8. Complete the public audience/release step when checks pass; resolve the younger-audience review if under-16 access is part of launch.

## Recommended launch polish (not code blockers)

- Home and detail thumbnails are now configured. A short gameplay clip remains optional.
- The user confirmed bag terminology: the in-game unlock is now Second bag, consistent with the public Second Bag listing. Decide whether the normal energy drink should also be listed in the public Shop.
- Watch errors, save failures, crash/memory and purchase delivery after the first small release cohort. No recurring monitoring automation was created.

Future offline production, more miner frames and the final-room return feature are outside this release review, not new launch blockers.

Final Studio draft save completed at 16:53:58; source audit reported no missing or changed sources, and the original editor camera was restored.
