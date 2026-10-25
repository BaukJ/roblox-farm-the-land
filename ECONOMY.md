# 100-level progression and economy

Design constraints for future revisions are maintained in PROGRESSION_LOGIC.md.

Total XP is permanent; manual hits award ore strength once, regardless of yield. Selling, miners, passageways and coins award none. Daily gifts additionally award10% of the current level's full XP span, or20% on day10. Level L begins at max(0, floor(100 × (L−1)^1.7) − 50) total XP. Level 2 requires 50 XP (25 Clay hits); level 3 requires 274 XP; level 4 requires 597 XP; level 100 requires about 247,000 XP. XP numbers in existing saves stay unchanged; their level is recalculated against this slower curve. Death preserves XP.

## Early milestones

| Level | Unlock for purchase |
|---:|---|
| 2 | Running rank 1, $100 |
| 2 | Continuous mining, $60 (30 Clay in sale value; starter trip holds29) |
| 4 | Copper pickaxe, $500, no ore toll |
| 5 | Bag rank 1, $150 |
| 6 | Warehouse rank 1, $300 + 6 Clay |
| 8 | Iron pickaxe, $2,000 + 8 Copper |
| 10 | Endurance rank 1, $500 |
| 12 | Bronze pickaxe, $3,400 + 10 Coal |
| 10 | Miners workshop, basic miner $2,500 + 8 Clay + 2 Copper |
| 16 | Steel pickaxe |
| 20 | Recovery rank 1, $1,000 |

Later pickaxes unlock at 21, 26, 31, then every five levels through 96; the final pickaxe requires 100. Ten-rank upgrades distribute their remaining ranks between their first milestone and level 100. Heads unlock ten levels after matching manual pickaxes (basic head at10); requirements above100 stay locked. Engines/baskets unlock at 10,20,30,40,50,60,70,80,90,100. Unlocks grant access to purchases, not free items. Not every level grants content. The shared unlock catalogue drives celebration text and matches shop gates.

The pickaxe shop shows every level-available tool and only the next level-locked pickaxe. Level changes refresh this immediately. A popup, coloured confetti and a local chime celebrate earned levels; profile loading does not. Multiple earned levels queue their individual celebrations.

## Costs and earning potential

Robux extras (implemented, listings configured, draft saved; unpublished): energy drink 10 Robux, one permanent second pouch unlock 100, followed by independent coin upgrades, permanent doubled warehouse shelves 500, shared visiting dwarf's level-scaled cash chest 100. Standard bag/warehouse upgrades retain their cash/ore prices. The chest grants at least $5,000 or ten times the full investment of the best level-unlocked pickaxe; see `docs/ROBLOX_PURCHASES.md` for examples and delivery rules. Cash purchases grant no XP and do not remove level/strength gates. This is generous initial tuning that needs live playtesting.

Ore sale values and extraction strengths remain unchanged. Wooden costs $5, Copper $500, Iron $2,000; subsequent pickaxe cash prices multiply by 1.7. Later pickaxes also require a recently accessible ore trade-in, never an inaccessible crafting ingredient. Tests traverse every road gate and ensure its required trade-in is available before that gate.

Durability is calculated against the entire investment: cash plus the sale value of ore trade-ins. Every new pickaxe can extract at least four times that investment from its intended ore before wearing out, assuming complete hits and selling the yield. It can also recover at least its whole investment even if used exclusively on any weaker supported ore. Passage breaking spends durability without producing saleable ore; losing tools on death also reduces actual returns. Partial last hits and bag capacity can waste yield, so actual player returns depend on use. Copper has at least 1,002 durability: 334 Copper hits worth $2,004, compared with its $500 price. Iron lasts at least 683 Coal hits worth $8,196 against $2,048 cash-plus-trade-in value.

Personal/bag upgrades use cash and levels until the final 64-Diamond rank. Warehouse upgrades use staged local ores. Ten-rank prices multiply by 3.25. Basic miner parts now total $2,500; head prices multiply by 1.7, engines by 2.2, baskets by 2.1. Automation retains wear and repair costs, produces no XP, and requires manual progress to unlock. Two Clay pads, one Copper pad in room 2 and one Coal pad keep early automation scarce.

Existing ores, cash, upgrades and owned equipment remain in saves; XP is not artificially inflated to preserve the old fast levels. Legacy profiles with no XP retain the established migration based on their equipment. Removed station items/ores remain protected. Mining now requires enough energy for the equipped pickaxe strength, including passage hits. Recovery rates are unchanged; benches provide faster recovery.

Validation covers all 100 XP boundaries, milestone gates, complete pickaxe lifetime values, server purchase checks, per-hit XP, save round trips, repair logic and all road-resource dependencies. Balance still needs playtesting, particularly late-game travel, storage and replacement-tool frequency.


Bread unlocks at level 3: 20 game coins in the item shop, 10 from the pedlar. Each carried loaf uses one bag space; eating doubles recovery for 60 seconds, without stacking or refreshing an active effect. Energy drinks cost 10 Robux at the shop or 5 from the pedlar.
