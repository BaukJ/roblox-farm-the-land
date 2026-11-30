# Gem purchases and travelling merchants

Farm the Land also lists a fourth pack, the Warehouse of Gems: 30,000 Gems for 2,000 Robux. Its code is complete (`CommerceConfig.Products.GemWarehouse`, shown last in the Gems view, credited by the same receipt path as the other packs). It needs a developer product created in the Roblox creator dashboard with a 2,000 Robux price; paste that product ID into `GemWarehouse.Id` and the "Coming soon" label becomes the live price. Its 512px listing picture is `assets/gem-packs/Warehouse.png`, drawn by `tools/GemWarehouseArt.ps1` (re-run it to regenerate); upload it to the product in the creator dashboard.

The current game sells three Gem packs for Robux. Pile grants 100 Gems for 10 Robux, Bag grants 500 for 45, and Chest grants 2,500 for 200. Their 512px artwork is in `assets/gem-packs`. Gem pack receipts credit the saved wallet exactly once. The wallet and permanent Gem unlocks survive gameplay reset. All former in-game Robux offers now use the ten Gems per former Robux, and special pickaxes cost 100–1,000 Gems. The sections below record the legacy listings and receipt compatibility.

Mining Valley place v467 and all three Gem listings were published on 13 November 2026. Managed pricing is disabled.

Second bag capacity ranks also cost Gems, using the main bag’s numeric price curve.

## Legacy release notes

Implemented and synchronized into Studio 2026-10-24. All ten real listing IDs are configured in CommerceConfig. Studio preview checks passed; no real Robux purchase or publish occurred.

## Configured listings

| Type | Name | Intended price | Description | Config entry |
|---|---|---:|---|---|
| Developer product | Energy drink | 50 Robux | One energy drink occupying one bag space. Equip in your toolbelt and press Drink for a full energy refill. Four uses per can; remaining uses save and survive transfers. | Products.EnergyDrink.Id |
| Developer product | Pedlar energy drink | 25 Robux | Same carried drink, half the item-shop price. | Products.PedlarEnergyDrink.Id |
| Pass | Second pouch | 100 Robux | A permanent second hip pouch with its own coin upgrade track after unlocking. | Passes.SecondPouch.Id |
| Pass | Double warehouse shelves | 500 Robux | Permanently doubles warehouse ore capacity, including future upgrades, and reveals the back shelving. | Passes.DoubleShelves.Id |
| Developer product | Dwarf's gold chest | 100 Robux | A substantial amount of spendable gold coins based on your level. The dwarf shows the exact amount before purchase. | Products.GoldChest.Id |
| Developer product | Small chest of coins | 50 Robux | Level-scaled gold coins. | Products.SmallCoinChest.Id |
| Developer product | Large chest of coins | 200 Robux | At least four times the small coin chest at the same level. | Products.LargeCoinChest.Id |
| Pass | Double XP | 500 Robux | Permanently doubles successful manual mining XP. | Passes.DoubleXP.Id |
| Developer product | Village teleport orb | 20 Robux | One orb with three teleport charges. | Products.TeleportCrystal.Id |
| Developer product | Village teleport orbs ×3 | 40 Robux | Three orbs, nine charges in total. | Products.TeleportCrystalPack.Id |

Configured for universe 10772407568: Energy Drink product 3721702032 (existing), Second Bag pass 2053619209 (existing, enabled at100), Double warehouse shelves pass2053547528 (created,500), gold chest product3721906223 (created,100). Standard drink product3721702032 is50 Robux; pedlar drink product3722009960 is25 Robux (updated and verified1Nov2026). Managed pricing is disabled for both drink products; the other listings retain their requested prices. Config cannot change Roblox's sales price. The client queries MarketplaceService to display the actual local price. Standard coin chests and Double XP are Listed in the public Shop; merchant-specific products remain unlisted. The receipt handler honours legitimate externally initiated or delayed purchases.

Original purchase artwork was uploaded and saved on2026-10-25 for all five entries: both energy-drink products share the generic can; second pouch, double shelves and gold chest have dedicated pictures. All five thumbnails were visibly present in the Roblox shop item catalog. Originals live in assets/purchase-icons/. Creating listings does not publish the new game code. Rebuild/synchronize, verify in Studio, draft-save, and publish only under the user's publication instructions. No placeholder IDs or purchase-finished events should be used to grant live products.

## Player behaviour

- Pip the pedlar visits the square for five minutes every twenty minutes. Each repeat-purchasable drink occupies one bag space. A native Roblox Tool shows the drink stack/count. Equipping it changes the existing Mine action to Drink, including E/controller X; clicking activates it too. Each press spends one of four uses, with no hold-to-repeat. The can disappears after its fourth successful use; remaining uses save and survive shared transfers. Bag cards equip the drink and close the menu. The server requires the real tool equipped. Drinking at maximum energy or while dead/unready is rejected without consuming one. Energy above the normal cap from admin testing is preserved. Carried drinks drop into the shared lost-bag chest on death (capacity-limited pickup) and are cleared by gameplay reset, like other bag contents.
- A full bag blocks opening a drink purchase. If the bag fills or the player dies after a prompt is opened, its paid receipt is still recorded: the drink waits in saved pending delivery and enters the bag once capacity and a living character are available. Undelivered drinks cannot be equipped/consumed. This protects purchases without creating free carried storage. Existing saved carried drink quantities are preserved, including temporarily over-capacity inventories.
- Borin the dwarf arrives at the first quarry and walks the main valley route. Each server has one chest per hourly visit (the first five minutes of each UTC hour). Walking within 11 studs opens dialogue and stops him; leaving 18 studs, closing, dying or disconnecting releases that dialogue. A dialogue or pending purchase keeps him present after the normal five-minute expiry. A completed sale removes him for all players in that server. Closing alone never cancels an active Roblox transaction.
- First buyer reserves the shared chest synchronously before saving/prompting. Other players see that it is reserved. A cancelled or failed prompt releases it. If the buyer disconnects with the chest reserved, the encounter retires instead of selling the same chest again; any eventual paid receipt still grants the buyer their reward on rejoin.
- Gold means spendable cash, not Gold ore. The reward is at least $5,000, or ten times the full investment (cash plus sale value of required ores) of the best level-unlocked pickaxe, whichever is greater. Examples: level 1 $5,000; level 25 $101,890; level 50 $1,427,550; level 100 $479,432,870. It grants no XP, equipment or access through level/strength gates. This is an initial generous tuning choice, pending playtesting.
- The exact displayed chest offer is saved before prompting. A persistent offer floor ensures delayed receipts never award less than an earlier promise, even following an admin reset. Wallet overflow is retained as saved gold credit and released as cash is spent.
- The 100-Robux pouch is a single permanent unlock. Its own saved SecondPouchRank controls capacity/appearance independently of the main bag. Upgrades use the same coin price curve and level gates as the main bag, without ore costs; any higher legacy paid stage is preserved. Old stage pass IDs stay verifiable for existing owners. There are no new separate Robux stage upgrades.
- Warehouse now has20 ranks adding100 capacity and one front-shelf box each. Four rows of five boxes; no boxes at rank0. Fixed shell, no depth extension. Base100 through2,100; double shelves mirrors the exact box positions at the rear and doubles capacity to200 through4,200. Cosmetics are owner-local and noncolliding. Existing ranks and ore contents stay intact.

## Purchase and save implementation

`CommerceService` owns the only `MarketplaceService.ProcessReceipt` callback. `ProfileStore.GrantPurchase` records the receipt ID and reward in one update of the existing session-locked profile. In live servers it returns PurchaseGranted only after a successful save. Failed saves retain the in-memory receipt marker, so retries save rather than repeat the reward. Reloaded receipt history prevents repeats after rejoining. Unknown products and unavailable/unready profiles return NotProcessedYet. Live product prompts require a durable saving profile. Official Studio test receipts can deliver once into the explicitly labelled temporary preview without cloud writes; stopping Play discards those rewards.

Permanent ownership is checked with Roblox on joining and after a pass purchase. A prompt by itself grants nothing. API failures do not erase already verified ownership in that session. Admin gameplay reset preserves verified passes, pending paid delivery, gold credit and receipt history; actual carried drinks follow ordinary bag reset rules.

## Validation and remaining work

Run `./tests/RunCore.ps1`. It includes actual-source tests for capped energy, all 100 gold reward levels, pouch/warehouse scaling, legacy ownership, receipt replay across save/rejoin, failed-save retry, rejected/unconfigured/full-bag prompts, paid delivery backlog, real drink tool creation/equip/stack/depletion, drink death-chest transfers, gold overflow, cancellation and competing buyers, dialogue expiry holds, stopped/walking actors and reserved-buyer disconnects. `./tests/RunCommerce.ps1` runs the commerce-specific subset; `./tests/RunInventoryLocation.ps1` covers real DrinkTools and PlayerPosition modules. Existing progression, purchase, save and collision-coordinate checks remain intact.

The generated local place includes the full editable village and eleven-room valley, overview camera and native Roblox streaming. Default builds use the checked-in scenery bake and validate generator hashes.

Still required in the existing Studio window: verify merchant model/pivot and valley walking, two-player contention/cancellation, held dialogue beyond five minutes, shelf visibility and all warehouse ranks/clearance, streamed-out/in geometry, phone portrait/landscape dialogue, mobile Drink button/click and last-bottle removal, native test purchases with configured listings, durable receipt/save/rejoin in the correct test environment, saved-position restore above/below ground and safe village fallback, remaining visual checks. Do not enable security/API access or make real purchases as a shortcut. No live performance or real-money test is claimed.

References: [Developer products](https://create.roblox.com/docs/production/monetization/developer-products), [passes](https://create.roblox.com/docs/production/monetization/passes), [receipt guarantees](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService), [session-locked purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).


## October 25 tutorial, supplies and valley update

The introduction now covers first pickaxe, Clay mining, first ore and first sale, plus a separate one-time below-5-energy hint. Only the initial card warns about bag loss. Tutorial acknowledgement and energy-tip flags persist; gameplay reset restarts both. Short landscape cards reserve space above the native toolbelt.

Bread unlocks at level 3 for 20 game coins in the item shop or 10 from the pedlar. Buying adds a loaf to the bag, using one space, and updates the native Bread ×count tool. Equip and press Eat/E/click/controller X to consume one for 60 seconds of doubled recovery, including seated recovery. An active effect cannot stack or refresh and rejected use retains the loaf. Carried bread saves, drops into shared death chests, and clears on gameplay reset. A small loaf preview appears left of the energy bar while active.

Energy drinks cost 50 Robux in the item shop and 25 from the pedlar. Each can has four uses, each fully restoring energy to the player’s upgraded maximum. The pedlar sells only those two supplies. Discount product3722009960 is configured; both drink products have managed pricing disabled to preserve the requested prices. Paid receipt handling remains durable and idempotent. Admin actions can summon each merchant without duplicates.

All 11 rooms have named landmarks, beginning with Willow Clay Quarry and Copper Cart Hollow. Arrival signs omit To; departure signs and every road-gate sign are present. Ten of 21 ore types defer miner pads to the next room, with a matching later outcrop. Copper gets one pad in room2; Clay two and Coal one remain scarce. There are 43 total pads including three workshop bays. Stable station IDs are retained. Warehouse confirmation says Deposit ores or Withdraw ores according to direction.

## New public offers (2026-10-25)

Small chest of coins product3722366049:50 Robux. Large chest of coins product3722366319:200 Robux. Both scale with delivery-time player level; dwarf gold rounds upward to three significant figures; small is one quarter of that rounded upward to three significant figures, and large is four times small rounded upward to three significant figures. In-game cards show the amount; saved per-product quote floors ensure delayed receipts honour a previously displayed offer. GrantPurchase records receipt and gold credit atomically; repeat receipts cannot duplicate coins. These receipts do not clear dwarf dialogue/quotes or consume his shared chest. Wallet overflow remains saved.

Double XP pass2053788192:500 Robux, permanent, verified by Roblox ownership on joining/after purchase. Doubles successful manual mining XP only; daily rewards and admin targets unchanged. No saved ownership boolean or grant from purchase-finished events. Shown in the temple; coin chests in the clickable coin-balance popup, not the item shop. All three Listed in public Shop, catalog changes explicitly published as requested; this does not publish the game code. Large chest uses gold-chest.png; small chest now uses matching small-gold-chest.png. XP uses double-xp.png. Managed pricing disabled on all three to match requested prices.

RunCore and reversible StudioShopWarehouse pass, including all ranks and matching back boxes, desktop/phone menus. Sources and shelf geometry synced in Studio edit, draft saved. Real-money/durable cloud purchase flow remains untested; publish the updated game before live purchase testing.


Coin balance opens Small/Large chest offers with exact level-based rewards and actual Roblox prices. Empty orb shortcuts open single/three-orb offers when the bag has space. Confirmed receipts deliver immediately; overflow orbs stay at the item shop for manual collection. Official Studio receipts deliver into a temporary preview without cloud writes and are lost on Stop; live receipt persistence remains required.

28Oct2026: Both orb products also appear in the item shop. PurchaseOffers uses Marketplace IconImageAssetId for actual public-shop pictures and Roblox-reported prices with the Robux glyph. Small chest artwork replaced on product3722366049 and verified after reload. Confirmed coin receipts send exact server-derived before/after/award data for the click-to-open celebration; receipt retries do not replay it.

## Double miner frame (28 October 2026)

Created developer product3723402701, “Double miner frame”,100 Robux, for sale with managed pricing disabled. Products.DoubleFrame stores this real ID. One confirmed receipt adds one saved DoubleFrames credit, independent of bag space and preserved through gameplay reset. Prompt/cancellation never grants a frame; receipt persistence/deduplication uses the existing atomic GrantPurchase path. New F2 builds and F1→F2 upgrades consume a credit only after all coin/ore/level/capacity validation; editing an existing F2 retains it. Two same-type heads double coin/ore cost, production, repair ore cost; a repair still costs one spanner charge. Miner resale returns no Robux or frame credit. Client displays Marketplace's actual product price. Saved dashboard proof: .tools/DoubleFrameDashboard.png. No real Robux purchase or game publication was performed. Native receipt acceptance remains pending.
