# Robux purchases and travelling merchants

Source implementation prepared 2026-10-24. All listing IDs are deliberately **0** until real listings are created for this experience. No live purchases, Studio synchronization, mobile visual checks, cloud save or publishing were performed while Windows was locked.

## Listings to create

| Type | Name | Intended price | Description | Config entry |
|---|---|---:|---|---|
| Developer product | Energy drink | 10 Robux | One saved energy drink. Use from your bag to restore up to 100 energy, capped at your maximum. | Products.EnergyDrink.Id |
| Pass | Second pouch | 100 Robux | A permanent second hip pouch that grows with your main bag upgrades. | Passes.SecondPouch.Id |
| Pass | Double warehouse shelves | 500 Robux | Permanently doubles warehouse ore capacity, including future upgrades, and reveals the back shelving. | Passes.DoubleShelves.Id |
| Developer product | Dwarf's gold chest | 100 Robux | A substantial amount of spendable cash based on your level. The dwarf shows the exact amount before purchase. | Products.GoldChest.Id |

Create these in Creator Dashboard for Mining Valley, then copy the product/pass IDs into `src/CommerceConfig.lua`. Set the actual listing prices there: config cannot change Roblox's sales price. The client queries MarketplaceService to display the actual local price. Keep the consumable/chest offers in-game; the receipt handler nevertheless honours legitimate externally initiated or delayed purchases.

Listings need their Dashboard artwork/category setup. Creating listings does not publish the new game code. Rebuild/synchronize, verify in Studio, draft-save, and publish only under the user's publication instructions. No placeholder IDs or purchase-finished events should be used to grant live products.

## Player behaviour

- Pip the pedlar visits the square for five minutes every twenty minutes. His saved drink supply is repeat-purchasable. Players use drinks from the bag; unused drinks occupy no ore/tool spaces and survive death and admin gameplay reset. Drinking at maximum energy or while dead is rejected without consuming one. Energy above the normal cap from admin testing is preserved.
- Borin the dwarf arrives at the first quarry and walks the main valley route. Each server has one chest per hourly visit (the first five minutes of each UTC hour). Walking within 11 studs opens dialogue and stops him; leaving 18 studs, closing, dying or disconnecting releases that dialogue. A dialogue or pending purchase keeps him present after the normal five-minute expiry. A completed sale removes him for all players in that server. Closing alone never cancels an active Roblox transaction.
- First buyer reserves the shared chest synchronously before saving/prompting. Other players see that it is reserved. A cancelled or failed prompt releases it. If the buyer disconnects with the chest reserved, the encounter retires instead of selling the same chest again; any eventual paid receipt still grants the buyer their reward on rejoin.
- Gold means spendable cash, not Gold ore. The reward is at least $5,000, or ten times the full investment (cash plus sale value of required ores) of the best level-unlocked pickaxe, whichever is greater. Examples: level 1 $5,000; level 25 $101,890; level 50 $1,427,550; level 100 $479,432,870. It grants no XP, equipment or access through level/strength gates. This is an initial generous tuning choice, pending playtesting.
- The exact displayed chest offer is saved before prompting. A persistent offer floor ensures delayed receipts never award less than an earlier promise, even following an admin reset. Wallet overflow is retained as saved gold credit and released as cash is spent.
- The 100-Robux pouch is a single permanent unlock. Its capacity/appearance tracks the main bag rank; any higher legacy paid stage is preserved. Old stage pass IDs stay verifiable for existing owners. There are no new separate Robux stage upgrades.
- Standard warehouse upgrades still add 100 base capacity per rank. Double shelves multiplies the entire capacity by two: 200 at rank 0 through 2,200 at rank 10. Each standard rank also adds two studs of visible building length. The shell extension and back shelf are owner-local so different personal ranks do not change other players' world/collision. The existing rear partition remains a collision boundary; the exterior addition is cosmetic and noncolliding.

## Purchase and save implementation

`CommerceService` owns the only `MarketplaceService.ProcessReceipt` callback. `ProfileStore.GrantPurchase` records the receipt ID and reward in one update of the existing session-locked profile. It returns PurchaseGranted only after a successful save. Failed saves retain the in-memory receipt marker, so retries save rather than repeat the reward. Reloaded receipt history prevents repeats after rejoining. Unknown products and unavailable/unready profiles return NotProcessedYet. Real product prompts require a durable saving profile; offline Studio previews are explicitly labelled and never charge Robux.

Permanent ownership is checked with Roblox on joining and after a pass purchase. A prompt by itself grants nothing. API failures do not erase already verified ownership in that session. Admin gameplay reset preserves verified passes, paid supplies, gold credit and receipt history.

## Validation and remaining work

Run `./tests/RunCore.ps1`. It includes actual-source tests for capped energy, all 100 gold reward levels, pouch/warehouse scaling, legacy ownership, receipt replay across save/rejoin, failed-save retry, rejected/unconfigured prompts, gold overflow, cancellation and competing buyers, dialogue expiry holds, stopped/walking actors and reserved-buyer disconnects. `./tests/RunCommerce.ps1` runs the commerce-specific subset. Existing progression, purchase, save and collision-coordinate checks remain intact.

The generated local place was rebuilt with `./Build.ps1 -RuntimeWorld` while the editable-world bake remains blocked by the locked desktop. It contains current scripts and native streaming settings but still builds scenery on Play. Default `./Build.ps1` intentionally requires a fresh baked scenery asset. See `tools/BakeWorld.lua` and HANDOFF for the edit-mode bake.

Still required in the existing Studio window: verify merchant model/pivot and valley walking, two-player contention/cancellation, held dialogue beyond five minutes, shelf visibility and all ten warehouse extents/clearance, streamed-out/in geometry, phone portrait/landscape dialogue and bag use, native test purchases with configured listings, durable receipt/save/rejoin in the correct test environment, draft save. Do not enable security/API access or make real purchases as a shortcut. No live performance or real-money test is claimed.

References: [Developer products](https://create.roblox.com/docs/production/monetization/developer-products), [passes](https://create.roblox.com/docs/production/monetization/passes), [receipt guarantees](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService), [session-locked purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).
