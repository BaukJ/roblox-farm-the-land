# Progression and economy pass

XP is permanent total experience. Only successful manual ore cycles grant XP, equal to ore strength once, independent of ore yield. Passive miners, coin pickups, selling and passage breaking give none. There are 30 levels; level L starts at 20 × (L−1)² XP. Death preserves XP. Server checks derive levels from XP rather than trusting a displayed level.

| Milestone | Level | Total XP | Cash / material gate |
|---|---:|---:|---|
| Wooden pickaxe | 1 | 0 | $5 |
| Copper pickaxe | 2 | 20 | $30, no clay toll |
| Continuous mining | 2 | 20 | $35 |
| First bag / Endurance upgrade | 2 | 20 | $35 / $40 |
| Iron pickaxe, manual Coal | 3 | 80 | $90 + 8 Copper trade-in |
| Run / Recovery | 3 | 80 | $60 / $50 |
| Bronze pickaxe, first road opening | 4 | 180 | $139 + 10 Coal trade-in |
| Warehouse expansion | 4 | 180 | $80 + 6 Clay |
| Miners workshop, Steel tier | 5 | 320 | Basic miner $100 + 8 Clay + 2 Copper; stronger build priced separately |
| First engine / basket choice | 6 | 500 | New part purchased in full; level, cash and Coal |
| Further machine tiers | 8,10,13,16,19,22,25,28 | quadratic XP curve | Exponential cash plus increasingly advanced ore trade-ins |
| Last pickaxe | 22 | 8,820 | Cash + Diamond trade-in |
| Final Endurance / Bag rank | 28 | 14,580 | Exponential cash + 64 Diamond |
| Final Run / Recovery rank | 29 | 15,680 | Exponential cash + 64 Diamond |
| Final Warehouse rank | 30 | 16,820 | Exponential cash + 64 Diamond |

Copper is sold by the smith, so the first upgrade does not ask a wooden-tool player to supply inaccessible Copper or irrelevant Clay. Subsequent pickaxes use a single ore reachable with the previous tier as a trade-in. These are shop payments rather than literal metallurgical crafting recipes. This keeps later materials useful without returning to Clay for every purchase. Tests walk all road blockers and confirm every tool material is accessible on the starting side.

At one ore per hit, Copper takes 15 Clay sales, granting 30 XP, so money and level arrive together. Iron needs 23 Copper hits (15 sold for $90, 8 retained), granting 69 XP; combined with those initial Clay hits that exceeds its 80-XP threshold. Extra early income can instead buy convenience upgrades. The first miner needs level 5 and a mixture of manual Clay and Copper, making automation a separate milestone after manual Coal and the first passage.

Personal upgrades and bag upgrades use cash + levels until their final Diamond offering. Warehouse expansion retains staged ore payments. Ten-rank prices still multiply by 3.25 per rank; machine engines and baskets now also have escalating prices and local ore requirements, avoiding cheap endgame machinery funded by starter resources. All purchase and component selectors display level requirements and disable unaffordable/locked choices.

Energy affects sprint availability and travel time. Mining remains usable at zero energy (existing behaviour), so this pass does not introduce a forced idle timer. The unchanged 0.1/s base rate makes restoring running energy slow without Recovery. Recovery now scales as 0.1 × (rank+1)^1.5 energy/s, with benches retaining 10×. Rank 1 gives about 0.283/s, rank 5 about 1.47/s, rank 10 about 3.65/s. Maximum-energy upgrades give longer expeditions; recovery restores sprint availability sooner. Bench rests remain optional. No nominal 'seconds to unlock' estimate here treats bench waits, travel, bag trips, tool wear or passage hits as free time.

Scarcity: Clay has two miner pads, Copper none, Coal one centred pad. Later deposits retain two. Automation produces money/materials but never XP, so manual progression remains worthwhile. Existing saves without XP receive a one-time level floor for already-owned tools, machines and upgrade ranks. Miners removed from Copper pads or the second Coal pad return to the bag, with their stored ore preserved in the warehouse; this migration can temporarily exceed storage capacity rather than deleting progress.

Validation includes actual completed-hit XP for a five-Clay yield, cooldown/full-bag/rejected-hit guards, XP level boundaries, server purchase locks, save migration, and resource availability before every road gate. This is a first balance pass; timing assumptions should be tuned against real player sessions rather than claiming that economic coherence alone proves enjoyable pacing.
