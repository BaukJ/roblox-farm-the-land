## First-room miner layout (8 November 2026)

Two of the three first-room Clay faces each have one miner spot. The Clay face nearest the willow and the first-room Copper face are for manual mining. The first-room Coal face has one miner spot, and Copper_1 remains in room2.

## Shared manual deposit stock (8 November 2026)

Each manual deposit has300 ores (15 blocks ×20) shared within a server. A completely emptied block regenerates20 ores after five real minutes, independently of other blocks. Partly mined blocks do not regenerate until emptied. A hit can cross block boundaries; its actual award is capped by free bag space and all remaining deposit stock. Empty deposits grant no ore/XP and cost no energy/wear. Miners draw from a separate unlimited supply.

# 100-level progression and economy

## Crop profit progression

Five sell-price ranks give grains +100% and bushes and trees +50% sell price. Profit uses the upgraded lifetime sale revenue and deducts the recurring planting cost once for bushes and trees. Grain seed costs and perennial unlock costs are excluded from the per-tile rate. `tests/FarmFiveRankSell.luau` checks the rank effects across all crops.

Bushes and trees use the Buy field as their unlock price for each rebirth, Plant as their recurring planting cost and Sell as their per-item sale price. Bushes yield 3 items per harvest for 5 harvests; trees yield 4 for 20. Planting and sale prices keep every base planting profitable. Higher ordinary crops approach a 10% lifetime return on planting cost. Eclipse Tree also targets 10%. Profit rates exclude the unlock and grain seed costs. Longer perennial growth and ripening can put a perennial below the preceding grain in profit per tile per minute. The first five bushes recover their planting cost on the second harvest at base prices. Blackcurrant takes three harvests, Redcurrant and Salmonberry four, and later bushes five. Trees need at least three harvests to recover planting cost. Apple, Pear and Apricot recover it on the third harvest; Orange also takes three, and later trees take six to nineteen. Buy stall discounts apply to unlocks and planting. Upgrades and gate boosts can change the order.

## Farm item upgrade prices

Energy Fudge costs 500 coins at the Items stall. One piece restores up to 50 energy instantly.

Coin upgrades retain their starting prices. The final rank costs 20 trillion for Bag Capacity, 4 quintillion for Run, 2 trillion for Endurance and 200 billion for Recovery, before rounding. Second bag ranks cost Gems. Bread costs 200 coins and Cake costs 10,000 coins, with Cake unlocked at three rebirths.

Design constraints for future revisions are maintained in PROGRESSION_LOGIC.md.

Daily walking quests: new sets require400–1,600 steps after a second doubling from200–800 (originally100–400), while retaining the original steps as the basis of the difficulty score. Saved goals and progress carry through to normal rollover.

Total XP is permanent; manual hits award configured ore XP (ore tier+1) once, regardless of yield. Selling, miners, passageways and coins award none. Daily gifts and seasonal advent XP presents additionally award10% of the current level's full XP span, or20% on day10. Level1 begins at0 XP, level2 at32 XP, and levels3–200 use max(0, floor(90 × (L−1)^1.7) − 68) total XP. This keeps players below level2 through five Clay hits, including with Double XP; completing the sixth Clay hit reaches level2 through the tutorial milestone top-up. Existing earned XP stays unchanged and determines level on the new curve. Tutorial milestone rewards top up to the exact threshold after the mining XP is awarded. Smaller tutorial XP rewards are capped below the next milestone. The first 6-Clay sale pays the normal 12 coins plus a 58-coin tutorial bonus. The paired Clay and Copper targets are 40 each. The Copper purchase objective reaches level 5 to unlock Copper ore. Extra tutorial coins cover Run and help fund the 500-coin copper pickaxe. Death preserves XP.

Mining speed has70 temple ranks from player level5 to200. Ten-rank bands add5,10,20,40,80,160 and320 percentage points per rank. The maximum bonus is +6,350%, with a minimum swing time of0.2 seconds. Prices grow exponentially from150 coins to252 million, with64 Diamond at rank70. Base swing times start at1, 1.1 and1.2 seconds for Wooden, Copper and Iron, then increase through Industrial diamond at60 seconds (about0.93 seconds at rank70). Snow matches Iron. Per-hit energy, wear, ore yield and XP are unchanged.

## Early milestones

| Level | Unlock for purchase |
|---:|---|
| 2 | Continuous mining, $60 (the tutorial sale adds 58 coins) |
| 3 | Running rank 1, $100 |
| 4 | Copper pickaxe, $500, no ore toll |
| 5 | Copper ore, Bag rank 1, Mining speed rank 1, and the warehouse counter |
| 6 | Warehouse rank 1, ◉300 + 12 Clay, and Endurance rank 1, ◉500 |
| 7 | Automatic warehouse ore drop-off, ◉500. |
| 8 | Iron pickaxe, $2,000 + 8 Copper |
| 10 | Miners workshop, basic miner ◉3,000 + 84 Clay + 44 Copper |
| 12 | Coal ore |
| 14 | Auto-mine, ◉2,500 |
| 15 | Bronze pickaxe, ◉3,400 + 10 Coal |
| 20 | Recovery rank 1, $1,000 |
| 24 | Steel pickaxe |
| 30 | Auto-run, ◉500, requires Run |

Later pickaxes and ores unlock at separate milestones, ending with Diamond ore at187 and the Industrial diamond pickaxe at194. Temple upgrades have30 Run,45 Endurance and20 Recovery ranks. Their final ranks unlock at198,199 and200 respectively. The ten bag ranks and twenty warehouse ranks are also staggered. Every level from2 to200 unlocks something. Starter miner parts unlock together at10 with Clay and Copper recipes. Later heads, engines and baskets unlock into the 190s. Unlocks grant access to purchases, not free items. The shared unlock catalogue drives celebration text and matches shop gates.

The pickaxe shop shows every tool, with a translucent level-needed overlay on locked pickaxes. Level changes refresh this immediately. A popup, coloured confetti and a local chime celebrate earned levels; profile loading does not. Multiple earned levels queue their individual celebrations.

## Costs and earning potential

Gem extras: energy drink 500 Gems, one permanent second bag unlock 1,000, followed by independent Gem upgrades using the main bag’s numeric price curve, permanent doubled warehouse shelves 5,000, shared visiting dwarf's level-scaled cash chest 1,000. Standard bag/warehouse upgrades retain their cash/ore prices. The chest grants at least $5,000 or ten times the full investment of the best level-unlocked pickaxe; see `docs/ROBLOX_PURCHASES.md` for examples and delivery rules. Cash purchases grant no XP and do not remove level/strength gates. This is generous initial tuning that needs live playtesting.

Ore sale values remain unchanged. Extraction strength is tier×5; yields use the diminishing-returns tier formula in PROGRESSION_LOGIC.md. Wooden costs $5, Copper $500, Iron $2,000; subsequent pickaxe cash prices multiply by 1.7. Later pickaxes also require a recently accessible ore trade-in, never an inaccessible crafting ingredient. Tests traverse every road gate and ensure its required trade-in is available before that gate.

Durability is calculated against the entire investment: cash plus the sale value of ore trade-ins. Every new pickaxe can extract at least four times that investment from its intended ore before wearing out, assuming complete hits and selling the yield. It can also recover at least its whole investment even if used exclusively on any weaker supported ore. Passage breaking spends durability without producing saleable ore; losing tools on death also reduces actual returns. Partial last hits and bag capacity can waste yield, so actual player returns depend on use. Copper has at least 1,002 durability: 334 Copper hits worth $2,004, compared with its $500 price. Iron lasts at least 683 Coal hits worth $8,196 against $2,048 cash-plus-trade-in value.

## Farm the Land crop economy

Land plot prices follow the terrace prices in `FarmPlots.PriceBases`. Level 0 starts at 30 coins and level 1 at 200. Level 2 starts at 1,000, level 4 at 50,000, level 8 at 2 million, level 12 at 200 million and level 19 at 30 billion. Later plots within a level rise by up to 3.25% each. The increase is half the previous rate, including on wide levels where the next level limits the step. Plot prices cap at 1e33. Farm expansion can run ahead of grain purchases.

Grow and Ripen are separate phases. Wheat takes 5 seconds to grow and 3 seconds to ripen. Catalog grow times rise by tier to Dragon Amaranth at 3 hours, Emberberry at 6 hours, Dragon Fruit at 10 hours and Eclipse Tree at 12 hours. Farm applies 200% of catalog Grow and 120% of catalog Ripen to bushes and trees, rounding up to whole seconds. This makes those perennial grow times 12, 20 and 24 hours respectively. Grain and candy timings remain unchanged. The Christmas Gem Tree takes 24 hours to grow. Existing saved deadlines remain intact; future planting and ripening use the new durations.

Farm uses the grain prices in `Config.FarmGrainPrices`. Per-item sale prices rise 2× from Wheat to Barley, 2.5× to Oats, and 3–5× for each subsequent grain. Seed prices scale with each crop's sale price to preserve its buy-to-sell ratio. Buying the next seed takes 8, 15, 60, 150, 200, 360, 834, 2,000, 3,000, 6,667, 20,000, 40,000, 75,000, 133,334, 500,000 and 750,000 of the previous grain, without boosts or discounts. Dragon Amaranth costs 750t and sells for 3b per item. Bush and tree prices in `Config.FarmPerennialPrices` interleave with the grain ladder. Blueberry unlocks for 1,000 between Oats and Rye. The widest grain gaps contain three perennials, other gaps contain one or two, and five crops follow Dragon Amaranth. Eclipse Tree costs 73.2 quadrillion to unlock. Farm's wallet ceiling remains 1e33.

Sell price ranks add 20% of the base price per rank for grains, up to +200% at rank 10 (3×). Bushes and trees gain 10% per rank, up to +100% (2×) at rank 10. Price ranks start at 1 token and scale by 1.65 per rank. Extra Yield and Extra Harvests each start at 5 tokens and scale by 2.6 per rank. Extra Yield adds one item per harvest, up to five ranks. Extra Harvests adds one picking, with category caps of 2 for grains, 5 for bushes and 10 for trees. Each cost is multiplied by 1.475^(crop tier − 1) and rounded up. Existing price ranks are converted to the new percentage up to the cap, rounding up. Tokens spent on ranks beyond the new caps are refunded once.

The starting balance is 10 coins. A Wheat seed costs 10 and each harvested Wheat sells for 5. Grain yields remain two per harvest. Welcome pays 10, 20 and 35 coins after the first harvest, the two-Wheat harvest and the sale of the one Wheat left after replanting three. The sale adds 5 coins, for a balance of 70. A Barley seed costs 40 and the first plot costs 30. Barley awards a Watering Can, and expansion awards 50 coins. Completing both guided purchases and collecting both prizes leaves 50 coins. A lesson at the purchase step tops up any shortfall to the current price. The optional running upgrade lesson grants the price of rank one, currently 150 coins, and awards a Super Boost sweet after the purchase and run. Outside the tutorial, retain part of each harvest to replant. All base grain sale prices are multiples of five, so a 20% increase in the base price can be expressed in whole coins. Sale transactions round to whole coins.

Blueberry unlocks for 1,000 coins between Oats and Rye. Apple unlocks for 20,000 coins after Blueberry, Raspberry and Boysenberry, and before Blackberry. Apple costs 12,000 coins to plant. Unlocks depend on coins and rebirths, with no previous-crop ownership requirement. The per-crop rebirth requirements in `FarmCropRebirthGates.ById` follow the combined price ladder. Base profit per tile per minute rises within each crop category. The longer perennial timers can produce dips between categories. The ladder ends at Eclipse Tree, at about 388 million base coins per tile per minute.

Harvest upgrades add one picking per rank to a crop, with caps of two for grains, five for bushes and ten for trees. The first rank costs 5 Rebirth Tokens before crop-tier scaling; prices multiply by 2.6 per rank before rounding. Plants ripen again between pickings without needing another seed.

Shops upgrades (the Shops page of the Rebirth Shop) unlock at5 rebirths and add 0.5 percentage points per rank, up to +100%, to either stall. The Sell stall bonus raises the Sell stall payout. The Buy stall bonus adds buying power: seeds and saplings cost 200/(200+rank) of their price, so half price at the maximum (`Catalog.BuyStallPrice`). Each upgrade costs 20 Rebirth Tokens at its first rank and prices multiply by 1.065 per rank before rounding; the two ranks are separate. The stall compares the per-crop sale price with the boosted price and rounds each crop subtotal to whole coins. Farmers use their own sale payouts.

The Upgrades page of the Rebirth Shop unlocks at10 rebirths and contains Starting Coins, Global Grow Speed and Global Harvest Speed upgrades.

Coin chests (Gem purchases): a small chest pays coins earned since the latest rebirth; a large chest pays 10× that amount. Current wallet balance and crop holdings do not affect the payout. They never pay less than 5,000 and 50,000 coins. Chest amounts use compact notation. The old coin pouch and coin crate are gone. Candy cane bundles from Gems are now 100, 1,000 and 10,000 canes at the old Gem prices. The top-right coin, Gem and candy-cane balances use four significant figures.

Rebirth tokens are `floor(1 + log(earned ÷ 100k) ÷ log(1.1))`, with no rebirth-earnings cap. Earning 100k grants 1 token; each additional 10% earned adds another. Examples include 1m for 25 tokens, 10m for 49 and 1t for 170. The 2× option costs 1,000 Gems.

Farm daily chests pay 30 or 60 coins. Finishing all ten daily quests pays a Pile of Gems (100 Gems) instead of a chest. Second bag upgrades are shown as rank/10 and cost Gems: 1,000, 1,500, 2,500, 4,500, 6,500, 10,500, 15,500, 20,500, 25,500, 30,500. The permanent unlock costs 1,000 Gems. Gem items, plot expansion, Run, bag upgrades, and farmer prices were reviewed at their current values. Farmers already need rebirth, and capacity and speed purchases compete with seed investment. Coin pack amounts require configured product IDs.

Farm the Land’s upgrade shop offers every Run and bag rank from the start, with coin prices for Run and the right bag and Gem prices for the second bag.

In the inherited mining mode, personal/bag upgrades use coins and levels until the final64-Diamond rank. Warehouse upgrades use staged local ores. Run starts at100 coins and grows1.6×, Endurance at500 and grows by about 1.349×, Recovery at1,000 and grows1.75×. Last-rank prices are approximately83.1m,262.1m and41.5m; full Endurance costs 1,013,416,763 coins. Thirty running ranks reach81 speed, 45 Endurance ranks add 20 energy each and reach 1,000 energy, and twenty Recovery ranks preserve the former maximum of about3.65 energy/s. Existing recovery ranks double once on loading to preserve their effect. Bag prices retain3.25× growth; warehouse now grows1.75× across20 ranks, with doubled staged local ores and128 Diamond at the final rank. Basic miner parts total3,000 coins including the500-coin frame; head prices multiply by1.7, engines by2.2, baskets by2.1. Automation retains wear and repair costs, produces no XP, and requires manual progress to unlock. Two Clay pads, one Copper pad in room2 and one Coal pad keep early automation scarce.

Existing ores, cash, upgrades and owned equipment remain in saves. Legacy profiles with no XP retain the established migration based on their equipment. Removed station items and ores remain protected. A completed swing spends its configured EnergyCost (pickaxe tier+1). Santa's Snow Pickaxe has Iron strength and durability and spends 2 energy per swing. Clay and Mud require level 1, Copper ore requires level 5, and Coal requires level 12. Passages use the matching pickaxe’s level. The current gates apply to returning players as well.

The tutorial's Novice Pickaxe has Iron durability and strength 15. It spends 2 energy per swing and has a base swing duration of 0.9 seconds. Its hardest supported ore is Coal, which requires level 12.

Validation covers all 100 XP boundaries, milestone gates, complete pickaxe lifetime values, server purchase checks, per-hit XP, save round trips, repair logic and all road-resource dependencies. Balance still needs playtesting, particularly late-game travel, storage and replacement-tool frequency.


Bread unlocks at level 3: 20 game coins in the item shop, 10 from the pedlar. Each carried loaf uses one bag space; eating doubles recovery for 60 seconds, without stacking or refreshing an active effect. Energy drinks cost 500 Gems at the shop or 250 from the pedlar; each can has four full-energy refills.

Shop coin chests:500 Gems small,200 Gems large. Dwarf and shop chest awards round upward to three significant figures. Small pays one quarter of the rounded dwarf value, rounded up again; large pays four times small, rounded up again. Minimum1,250/5,000 coins; level200 120m/480m. Special pickaxes grant twice the manual ore XP. The retired Double XP pass remains valid for existing owners. Warehouse ranks add100 ore spaces and one visible box each across20 ranks; base100, maximum2,100 (4,200 with double shelves). Existing owned ranks retain their capacity.

## 2026-10-27 automation and warehouse revision

- Auto-run: level30,500 coins, requires purchased Run; Auto-mine: level14,2,500 coins. Each unlocks one saved, initially disabled settings toggle.
- Warehouse ranks1–19 now require2×ceil(6×1.15^(rank−1)) of their existing stage ore; rank20 requires128 Diamond. This doubles materials only, preserving coin prices and capacity progression.
- The paid secondary storage unlock is displayed as Second bag; compatible internal SecondPouch keys and its1,000-Gem price remains.

## Miner workshop revision (28 October 2026)

The starter recipe is3,000 coins +84 Clay +44 Copper. F1 alone is500 +16 Clay +12 Copper. Head ore requirements are12+6×(tier−1) of one ore and durability meets20× full-repair output. Starter engines and baskets use Clay and Copper. Later tiers require three ores, increasing to400 Topaz +320 Corundum +240 Diamond for E10 and420 Scheelite +340 Corundum +260 Diamond for B10. Every recipe is accessible to ordinary pickaxes at its unlock level. The largest twin build fits maximum ordinary bag and warehouse storage.

Spanners cost1,500 coins +16 Clay +12 Copper and have10 repair uses. Single and twin repairs both use1 charge plus the rounded repair-ore bill, doubled for twins. F2 is1,000 Gems per frame, with two same-type heads charged twice and2× per-cycle production. No machine XP or offline production. Miner resale is10% of recorded fitted-part coin payments. Mud sells for1 coin and awards no XP.

Ground torches:1,000 gold coins +10 Coal each at the item shop, with coal taken from bag then warehouse. One bag space each;5 minutes burning while held, with final30-second smooth fade. Storage pauses wear. Placement preserves wear and consumes it five times more slowly:25 minutes fresh, final150-second smooth fade. Placed torches are shared and cannot be picked up. No XP or resale payout from placement.

Pedlar torches cost500 gold coins +5 Coal, exactly half the item-shop recipe. Torch lifetime/placement and one-space inventory behaviour are unchanged.

The first four five-minute gifts in each row award 5 gems, XP, 10 gems and XP. The small and grand chests each include 20 gems. Daily quests provide ten fixed daily opportunities at the player’s first-login level. The persisted difficulty score uses a base of max(10, five times the strongest eligible ore’s sale value), plus target quantity × ore value ×0.35 for general mining, ×0.6 for specific ores, ×2 for warehouse deliveries and ×0.2 for sales/deposits. Bench recovery scores three bases and 15/30/60-minute visits score12/28/64 bases. The gem payout starts at 1 for a score of 10, adds 2 per doubling before rounding down, and is capped at 25. Existing quests use their saved score. The all-claimed bonus chest pays 100 gems, the small daily chest’s level-scaled10% XP-span and gold component, plus1 orb/1 drink/3 bread. Quest generation/claim markers and warehouse deductions persist atomically; ordinary quest claims award gems. Initial tuning needs playtesting.

Expanded quest scoring: walking scores base +0.05 per step; a named pickaxe purchase scores base +5% of its coin price; temple purchase scores3×base +5% of the cheapest eligible rank’s coin price; eating bread scores the required loaf count ×(2×base +half the bread coin price); placing a torch scores4×base +10% of the torch coin price. Miner collection uses the existing0.2 quantity/value factor. Purchases/consumption/torch placement must succeed before they count, and these goals never require Robux. Eligibility uses the login snapshot of level, temple ranks and working placements; existing daily sets remain unchanged. Ten goals are selected from fourteen types, with walking guaranteed and limited low-level mining repeats.

The pedlar-purchase quest scores3×base and becomes eligible at level3, allowing a10-coin bread purchase without requiring Robux. Any completed pedlar bread/torch/drink purchase counts; paid drink quest progress is saved inside the receipt grant and cannot repeat on receipt replay. New visit goals are exactly900/1800/3600 seconds; longer visits use difficulty scores of12/28/64 bases. Newly generated bread goals require1–5 successful consumptions with proportionate rewards. Previously saved targets, progress and claim markers are preserved.

Dorin offers one permanent personal minecart for5,000 coins and20 Bauxite held in the bag. It stores100 ores, with no recurring payment; cart cargo and position are saved.

Torch end-of-life presentation: during the existing final30 held /150 placed seconds, flame size, brightness and light range smoothly decrease from100% to20%, then extinguish at expiry. Forest torch sight bonus and reach shrink with the light range. Burn duration, storage pause and placement wear stay unchanged. Legacy FlickerSeconds configuration names now specify this fade window.

Village teleport orb prices (1Nov2026): one orb200 Gems, three orbs400 Gems. Each orb retains three teleport charges. Standard four-use energy drink500 Gems; pedlar250 at the existing half-price discount.


Historical schedule (4 November 2026): Miner engine E1–E10 unlock levels are 10/22/30/40/50/62/70/80/90/99; basket B1–B10 levels are 10/17/27/38/48/58/68/77/88/97. Starter parts still unlock together at10 so a complete miner can be built. Later basket/engine levels are all distinct; heads, prices, ore recipes, output and capacity remain unchanged. All levels2–100 retain an unlock and every recipe is obtainable by its required level. Existing owned parts and builds are preserved.

## Christmas advent calendar

Perimeter snow mounds use Copper's manual mining level, strength, yield, XP, wear and stock. Snowballs take one bag space each and are used as throwable supplies. A throw costs one energy, and a player hit loses two energy down to zero.

Personal, once per matching UTC date1–25December, repeating each year without catch-up. Six coin gifts (1/6/10/15/20/24) each use10% of current level-equivalent chest gold; five XP gifts (2/8/13/17/23) each use10% of that level's XP span, rounded up, matching the daily small chest's scaling. Pickaxe days5/12/19/25 each give one full best level-unlocked pickaxe. Bread days3/9/16/22 each give3; orb days4/11/18 each give1 three-charge village orb; drink days7/14/21 each give1 fresh four-use energy drink. Current level at collection determines scalable rewards. Full bags reject item collection without consuming the day's claim. Claim records survive gameplay reset; ordinary reward possessions follow existing inventory/reset rules. No Robux products or entitlements are granted.


10 November 2026: For P=tool tier, O=ore tier and D=P−O, yield is zero when P<O; otherwise use progress=max(0,P−3)/19 and return 1+floor((1.3+1.2×progress)×max(0,D−(1.2+1.3×progress))^0.58). Rules.Yield is the shared authority for manual tools, heads and info tables. Strength is tier×5: ores5–105 and tools/heads5–110, retaining the existing order. Clay yields1/1/2 for tiers1/2/3 and14 for tier22. No random bonus yields. Maximum equipment durability, ore wear, swing energy, XP, prices and all purchased upgrades retain their prior values. The historical durability allowance remains fixed to preserve existing stacks and partial wear; it does not calculate extraction yields.

### Special pickaxes

| After | Pickaxe | Level | Gems | Ore cap |
| --- | --- | ---: | ---: | --- |
| Iron | Emberfang | 2 | 100 | Coal |
| Hardened steel | Stormreaver | 10 | 200 | Sphalerite |
| Titanium | Venomspire | 40 | 350 | Chalcopyrite |
| Vanadium steel | Voidcleaver | 74 | 500 | Pyrite |
| Ceramic tip | Sunshard | 104 | 650 | Quartz |
| Diamond tip | Bloodmoon | 134 | 800 | Beryl |
| Nanodiamond | Aurora Crown | 164 | 1,000 | Diamond |

Specials use twice the preceding pickaxe's durability, the midpoint strength of the adjacent tools, the first tool's swing energy, and the midpoint swing time of the first two tools in each group. Ore and passage level gates still apply. Specials are consumable tools bought with Gems. Uncollected paid copies wait at the pickaxe shop until the player meets the level and bag requirements.

### Gem packs

The HUD shows Gems to the left of coins. Clicking Gems or attempting an unaffordable Gem purchase opens the pack shop. The Pile grants 100 Gems for 10 Robux, the Bag 500 for 45, and the Chest 2,500 for 200. The larger packs cost 10% and 20% less per Gem than the Pile. Gems and permanent Gem unlocks survive gameplay reset in the inherited mining mode. Farm the Land clears them on admin reset and retains them on rebirth. Rebirth clears all current coins and saved coin credits, including Gem-purchased coins; the separate Starting Coins rank grants the next farm's starting balance. Existing Gem balances convert once at ten times their previous denomination.

Watering cans, in shop order: Watering Can 1.5× for 1 minute, 20 uses; Large 1.6×, 2 minutes, 50 uses; Copper Bloom 1.6×, 4 minutes, 100; Frostglass 2×, 4 minutes, 150; Jade Lotus 2×, 5 minutes, 200; Emberforge 4×, 2 minutes, 250 (a deliberate burn-quick can that breaks the rising-multiplier rule); Lavender Mist 3×, 7 minutes, 300; Sunspire 4.5×, 6 minutes, 350; Stormcoil 6×, 7 minutes, 400; Aurora 10×, 10 minutes, 500. Uses rise in rounded steps and the seasonal Christmas can is unchanged.

Each of the eight silo spawn points averages one item every hour and holds up to two. Each independently has a 50% chance to spawn one item at server startup. The weighted pool includes the first five shop cans through Jade Lotus, a 10-Gem pickup, the Machete, the Axe and one Super-boost sweet. The sweet has weight 3 out of 15.6, or 19.23% per spawn. Spawned tools carry 3–5 uses. This is a free, randomized supply source and Gem reward alongside the regular shop economy.

Pip the pedlar visits for the first 30 minutes of every hour. He trades one of the first five cans for a stack of one crop (5, 8, 10, 12 or 15) and sells a second, any can, at half the Gem price. The hour picks both offers, so every player sees the same. Coins on the village floor are worth 1.

Farm rocks: each ledge has one covered square for every six plots (rounded up); clearing costs 20 Gems per square times the ledge number, and a 2x2 boulder (ledge 5 and up) is four squares.

Farm energy: running drains it, benches restore it ten times faster; Endurance and Recovery are coin upgrades beside Bag and Run. At the Items stall, Bread costs 200 coins and grants 1.5× recovery for one minute (one use); Energy drinks cost 100 Gems and instantly refill energy (four uses); Cake costs 10,000 coins, has three uses, grants 2× recovery for five minutes, and unlocks at three rebirths. Machete and Axe cost 200 and 400 Gems respectively and come with 10 uses when purchased.

Farmer slots (Rebirth shop): up to 20 active farmers. Extra slots cost 3, 9, 27, 81, 243 Rebirth Tokens, then five times more each (1,215 ... about 1.5 trillion for the twentieth). Rounded first-hire prices are 25k, 200k, 1.5m, 12.5m, 100m and 800m coins. Each farmer's wage every five online minutes is one fifth of the tier's base hire price. Each farmer type has separate salary and purchase reductions, each capped at 50% in 5% steps. The four bag upgrades increase capacity from one to five harvests. All three upgrade types start at 5 Rebirth Tokens for Farmhands, double for each subsequent farmer type and double per rank.

Jingles sells Small Christmas Lights for 500 candy canes and Large Christmas Lights for 1,000. Both last one hour and increase farmer walking speed by 20% and 50% respectively.

Crop time ranks: every non-candy crop has Grow Time and Harvest Time upgrades. Each rank reduces the corresponding base duration by 5%, with ten ranks maximum (half the original duration). At rank N, the cost is 1.65^N multiplied by crop-tier scaling, rounded up. Existing crops get the matching remaining timer shortened when that stage is still active; new plantings and regrowth use the current ranks.

Starting Coins (Rebirth Shop > Upgrades): rank0 starts the next farm at 10 coins. Each of nine ranks adds 10, ending at 100; costs are 1, 2, 4, 8, 16, 32, 64, 128 and 256 Rebirth Tokens. The rank persists across rebirth.

Global crop speeds (Rebirth Shop > Upgrades): Grow Speed and Harvest Speed each add one percentage point of speed per rank, up to +20%. Effective duration is divided by 1 + rank/100, so the maximum rank makes crops 20% faster (duration is 83.3% of its prior value). Both apply to every crop and persist through rebirth. Rebirth Token prices double from 10 tokens: purchases cost 10, 20, 40, ... up to 5,242,880 for rank20. Existing crops preserve elapsed time when a speed rank is bought; only their remaining time for the affected stage is reduced.

Farm upgrade curves (5 December 2026): Run starts at 150 coins and grows exponentially to about 2e29 for rank 30, roughly the Eclipse Tree price. Endurance starts at 250 and reaches about 1e23 at rank 45; Recovery starts at 250 and reaches about 1e22 at rank 20. Bag capacity starts at 120 and reaches about 1e24 at rank 10. Final Endurance, Recovery and Bag ranks are aimed at late regular trees, so the Eclipse Tree is not required for them. Run speed has a saved 25–100% limiter in Settings, default 100%, in 5% steps; it never slows below walking speed.

Farm rebirth gates (8 December 2026): Grain gates start at Sorghum with 1 rebirth; the next grain requires +1, then +2, +3 and so on. Bush gates start at Blackberry with 2 rebirths and tree gates at Apple with 3; both use the same increasing steps. Bag Capacity 1, Run 1 and Endurance 1 require zero rebirths; Recovery 1 requires two. Later coin upgrade ranks are spaced through rebirth 200, filling gaps between crop and feature unlocks so every rebirth through 100 unlocks something. The second Gem bag remains ungated.

Crop gates use gate number `n` (the crop's position in the Grain, Bush or Tree gate list). The named crop gets fixed +25%, +50%, +100%, +200% and +500% grow speed, harvest speed and sale price at stars 1–5. Its category gets no bonus at star 1, then +1n%, +2n%, +3n% and +4n% to those stats at stars 2–5. Stars 4–5 also give +1n% and +2n% to all crops. Overlapping category/global scopes do not add: use the strongest matching bonus once per gate and crop (a 5-star Wheat gate gives Oats 4%, not 6%; Wheat gets its specific 500%). Separate equipped gates multiply together. Harvest speed shortens harvest/ripen time. Snow Gate tuning is separate.
