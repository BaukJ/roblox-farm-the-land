## First-room miner layout (8 November 2026)

Two of the three first-room Clay faces each have one miner spot. The Clay face nearest the willow and the first-room Copper face are for manual mining. The first-room Coal face has one miner spot, and Copper_1 remains in room2.

## Shared manual deposit stock (8 November 2026)

Each manual deposit has300 ores (15 blocks ×20) shared within a server. A completely emptied block regenerates20 ores after five real minutes, independently of other blocks. Partly mined blocks do not regenerate until emptied. A hit can cross block boundaries; its actual award is capped by free bag space and all remaining deposit stock. Empty deposits grant no ore/XP and cost no energy/wear. Miners draw from a separate unlimited supply.

# 100-level progression and economy

Design constraints for future revisions are maintained in PROGRESSION_LOGIC.md.

Daily walking quests: new sets require400–1,600 steps after a second doubling from200–800 (originally100–400), while retaining the original generated coin reward (base + original steps ×0.05, rounded up). Saved sets remain unchanged until normal rollover. Other quest targets/rewards are unchanged.

Total XP is permanent; manual hits award ore strength once, regardless of yield. Selling, miners, passageways and coins award none. Daily gifts and seasonal advent XP presents additionally award10% of the current level's full XP span, or20% on day10. Level L begins at max(0, floor(100 × (L−1)^1.7) − 50) total XP. Level 2 requires 50 XP (25 Clay hits); level 3 requires 274 XP; level 4 requires 597 XP; level 100 requires about 247,000 XP. XP numbers in existing saves stay unchanged; their level is recalculated against this slower curve. Tutorial milestone rewards top up to the exact threshold after the mining XP is awarded. Smaller tutorial XP rewards are capped below the next milestone. The first 10-Clay sale pays the normal 20 coins plus a 50-coin tutorial bonus. Extra tutorial coins cover Run and help fund the 500-coin copper pickaxe. Death preserves XP.

Mining speed has 10 temple ranks at levels5/13/23/34/45/55/65/75/87/100. Each adds20% of baseline speed, reaching3×, with a minimum swing time of0.5 seconds. Rank r costs round(150 ×3.5^(r−1)) gold coins. Rank10 also requires64 Diamond. Base swing times start at1, 1.1 and1.2 seconds for Wooden, Copper and Iron, then increase through Industrial diamond at60 seconds (20 seconds at rank10). Snow matches Iron. Per-hit energy, wear, ore yield and XP are unchanged.

## Early milestones

| Level | Unlock for purchase |
|---:|---|
| 2 | Continuous mining, $60 (the tutorial sale adds 50 coins) |
| 3 | Running rank 1, $100 |
| 4 | Copper pickaxe, $500, no ore toll |
| 5 | Bag rank 1, $150. Warehouse counter and Double shelves offer unlock. |
| 6 | Warehouse rank 1, ◉300 + 12 Clay |
| 7 | Automatic warehouse ore drop-off, ◉500. |
| 30 | Auto-run, ◉500, requires Run. |
| 14 | Auto-mine, ◉2,500 |
| 8 | Iron pickaxe, $2,000 + 8 Copper |
| 6 | Endurance rank 1, $500 |
| 12 | Bronze pickaxe, $3,400 + 10 Coal |
| 10 | Miners workshop, basic miner $3,000 + 84 Clay + 28 Copper + 16 Coal |
| 16 | Steel pickaxe |
| 20 | Recovery rank 1, $1,000 |

Later pickaxes unlock at21,26,31, then every five levels through96; the final pickaxe requires100. Temple upgrades have30 Run,45 Endurance and20 Recovery ranks, staggered around other content so every level2–100 unlocks something. Their final ranks unlock at98,99 and100 respectively. Bag retains ten ranks; warehouse has twenty. All22 heads unlock between10 and100, with H3 at18; no part exceeds100. Engines/baskets unlock at10,20,30,40,50,60,70,80,90,100. Unlocks grant access to purchases, not free items. The shared unlock catalogue drives celebration text and matches shop gates.

The pickaxe shop shows every tool, with a translucent level-needed overlay on locked pickaxes. Level changes refresh this immediately. A popup, coloured confetti and a local chime celebrate earned levels; profile loading does not. Multiple earned levels queue their individual celebrations.

## Costs and earning potential

Robux extras (implemented, listings configured, draft saved; unpublished): energy drink 50 Robux, one permanent second bag unlock 100, followed by independent coin upgrades, permanent doubled warehouse shelves 500, shared visiting dwarf's level-scaled cash chest 100. Standard bag/warehouse upgrades retain their cash/ore prices. The chest grants at least $5,000 or ten times the full investment of the best level-unlocked pickaxe; see `docs/ROBLOX_PURCHASES.md` for examples and delivery rules. Cash purchases grant no XP and do not remove level/strength gates. This is generous initial tuning that needs live playtesting.

Ore sale values and extraction strengths remain unchanged. Wooden costs $5, Copper $500, Iron $2,000; subsequent pickaxe cash prices multiply by 1.7. Later pickaxes also require a recently accessible ore trade-in, never an inaccessible crafting ingredient. Tests traverse every road gate and ensure its required trade-in is available before that gate.

Durability is calculated against the entire investment: cash plus the sale value of ore trade-ins. Every new pickaxe can extract at least four times that investment from its intended ore before wearing out, assuming complete hits and selling the yield. It can also recover at least its whole investment even if used exclusively on any weaker supported ore. Passage breaking spends durability without producing saleable ore; losing tools on death also reduces actual returns. Partial last hits and bag capacity can waste yield, so actual player returns depend on use. Copper has at least 1,002 durability: 334 Copper hits worth $2,004, compared with its $500 price. Iron lasts at least 683 Coal hits worth $8,196 against $2,048 cash-plus-trade-in value.

Personal/bag upgrades use coins and levels until the final64-Diamond rank. Warehouse upgrades use staged local ores. Run starts at100 coins and grows1.6×, Endurance at500 and grows by about 1.349×, Recovery at1,000 and grows1.75×. Last-rank prices are approximately83.1m,262.1m and41.5m; full Endurance costs 1,013,416,763 coins. Thirty running ranks reach81 speed, 45 Endurance ranks add 20 energy each and reach 1,000 energy, and twenty Recovery ranks preserve the former maximum of about3.65 energy/s. Existing recovery ranks double once on loading to preserve their effect. Bag prices retain3.25× growth; warehouse now grows1.75× across20 ranks, with doubled staged local ores and128 Diamond at the final rank. Basic miner parts total3,000 coins including the500-coin frame; head prices multiply by1.7, engines by2.2, baskets by2.1. Automation retains wear and repair costs, produces no XP, and requires manual progress to unlock. Two Clay pads, one Copper pad in room2 and one Coal pad keep early automation scarce.

Existing ores, cash, upgrades and owned equipment remain in saves. Legacy profiles with no XP retain the established migration based on their equipment. Removed station items and ores remain protected. A completed swing spends energy equal to the pickaxe's strength. Santa's Snow Pickaxe has Iron strength and durability and spends 2 energy per swing. Clay and Mud require level 1, Copper requires level 4, and Coal requires level 8. Each ore and breakable passage wall requires the level of its first capable shop pickaxe. Players also need the unlock level of the pickaxe they swing.

Validation covers all 100 XP boundaries, milestone gates, complete pickaxe lifetime values, server purchase checks, per-hit XP, save round trips, repair logic and all road-resource dependencies. Balance still needs playtesting, particularly late-game travel, storage and replacement-tool frequency.


Bread unlocks at level 3: 20 game coins in the item shop, 10 from the pedlar. Each carried loaf uses one bag space; eating doubles recovery for 60 seconds, without stacking or refreshing an active effect. Energy drinks cost 50 Robux at the shop or 25 from the pedlar; each can has four full-energy refills.

Shop coin chests:50 Robux small,200 large. Dwarf and shop chest awards round upward to three significant figures. Small pays one quarter of the rounded dwarf value, rounded up again; large pays four times small, rounded up again. Minimum1,250/5,000 coins; level100 120m/480m. Permanent Double XP costs500 Robux and doubles successful manual mining XP, retaining unchanged daily gifts/admin level targets. Warehouse ranks add100 ore spaces and one visible box each across20 ranks; base100, maximum2,100 (4,200 with double shelves). Existing owned ranks retain their capacity.

## 2026-10-27 automation and warehouse revision

- Auto-run: level30,500 coins, requires purchased Run; Auto-mine: level14,2,500 coins. Each unlocks one saved, initially disabled settings toggle.
- Warehouse ranks1–19 now require2×ceil(6×1.15^(rank−1)) of their existing stage ore; rank20 requires128 Diamond. This doubles materials only, preserving coin prices and capacity progression.
- The paid secondary storage unlock is displayed as Second bag; compatible internal SecondPouch keys and its100-Robux price remain.

## Miner workshop revision (28 October 2026)

Basic complete recipe is3,000 coins +84 Clay +28 Copper +16 Coal. F1 alone is500 +16 Clay +8 Copper +4 Coal. Head ore requirements are12+6×(tier−1) of one ore; durability still meets20× full-repair output. Engines/baskets retain coin curves but require three ores, increasing to400 Topaz +320 Corundum +240 Diamond for E10 and420 Scheelite +340 Corundum +260 Diamond for B10. Every recipe is accessible to ordinary pickaxes at its unlock level; the largest twin build fits maximum ordinary bag/warehouse storage without a second storage purchase.

Spanners cost1,500 coins +16 Clay +8 Copper +4 Coal,10 repair uses. Single/twin repairs both use1 charge plus the rounded repair-ore bill, doubled for twins. F2 is100 Robux per frame, with two same-type heads charged twice and2× per-cycle production. No machine XP/offline production. A full twin repair costs twice the repair ores and the same single spanner charge. Miner resale is10% of recorded fitted-part coin payments; no ore or Robux reimbursement. Mud now sells for1 coin and still awards no XP.

Ground torches:1,000 gold coins +10 Coal each at the item shop, with coal taken from bag then warehouse. One bag space each;5 minutes burning while held, with final30-second smooth fade. Storage pauses wear. Placement preserves wear and consumes it five times more slowly:25 minutes fresh, final150-second smooth fade. Placed torches are shared and cannot be picked up. No XP or resale payout from placement.

Pedlar torches cost500 gold coins +5 Coal, exactly half the item-shop recipe. Torch lifetime/placement and one-space inventory behaviour are unchanged.

Daily quests provide ten fixed daily opportunities at the player’s first-login level. Gold uses a base of max(10, five times the strongest eligible ore’s sale value), plus target quantity × ore value ×0.35 for general mining, ×0.6 for specific ores, ×2 for warehouse deliveries and ×0.2 for sales/deposits. Bench recovery pays three bases; 15/30/60-minute visits pay12/28/64 bases respectively. The all-claimed bonus reuses the existing level-scaled small daily chest, including its10% XP-span and gold component plus1 orb/1 drink/3 bread. Quest generation/claim markers and warehouse deductions persist atomically; ordinary quest claims award coins only. Initial tuning needs playtesting.

Expanded quest pool: walking pays base +0.05 per step; a named pickaxe purchase pays base +5% of its coin price; temple purchase pays3×base +5% of the cheapest eligible rank’s coin price; eating bread pays the required loaf count ×(2×base +half the bread coin price); placing a torch pays4×base +10% of the torch coin price. Miner collection uses the existing0.2 quantity/value factor. Purchases/consumption/torch placement must succeed before they count, and these goals never require Robux. Eligibility uses the login snapshot of level, temple ranks and working placements; existing daily sets remain unchanged. Ten goals are selected from fourteen types, with walking guaranteed and limited low-level mining repeats.

The pedlar-purchase quest pays3×base and becomes eligible at level3, allowing a10-coin bread purchase without requiring Robux. Any completed pedlar bread/torch/drink purchase counts; paid drink quest progress is saved inside the receipt grant and cannot repeat on receipt replay. New visit goals are exactly900/1800/3600 seconds; longer visits pay12/28/64 bases, increasing both total payout and gold per minute. Newly generated bread goals require1–5 successful consumptions with proportionate rewards. Previously saved daily targets and rewards do not change.

Dorin offers one permanent personal minecart for5,000 coins and20 Bauxite held in the bag. It stores100 ores, with no recurring payment; cart cargo and position are saved.

Torch end-of-life presentation: during the existing final30 held /150 placed seconds, flame size, brightness and light range smoothly decrease from100% to20%, then extinguish at expiry. Forest torch sight bonus and reach shrink with the light range. Burn duration, storage pause and placement wear stay unchanged. Legacy FlickerSeconds configuration names now specify this fade window.

Village teleport orb prices (1Nov2026): one orb20 Robux, three orbs40 Robux. Each orb retains three teleport charges. Standard four-use energy drink50 Robux; pedlar25 at the existing half-price discount. Roblox catalog prices verified, managed pricing disabled.


4 November 2026: Miner engine E1–E10 unlock levels are 10/22/30/40/50/62/70/80/90/99; basket B1–B10 levels are 10/17/27/38/48/58/68/77/88/97. Starter parts still unlock together at10 so a complete miner can be built. Later basket/engine levels are all distinct; heads, prices, ore recipes, output and capacity remain unchanged. All levels2–100 retain an unlock and every recipe is obtainable by its required level. Existing owned parts and builds are preserved.

## Christmas advent calendar

Personal, once per matching UTC date1–25December, repeating each year without catch-up. Six coin gifts (1/6/10/15/20/24) each use10% of current level-equivalent chest gold; five XP gifts (2/8/13/17/23) each use10% of that level's XP span, rounded up, matching ordinary daily gifts. Pickaxe days5/12/19/25 each give one full best level-unlocked pickaxe. Bread days3/9/16/22 each give3; orb days4/11/18 each give1 three-charge village orb; drink days7/14/21 each give1 fresh four-use energy drink. Current level at collection determines scalable rewards. Full bags reject item collection without consuming the day's claim. Claim records survive gameplay reset; ordinary reward possessions follow existing inventory/reset rules. No Robux products or entitlements are granted.
