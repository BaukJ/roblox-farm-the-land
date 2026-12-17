# Tree balance review

## Method

Run `./.tools/lune/lune.exe run tools/ExportTreeReview.luau`, then
`python tools/SimulateTrees.py` and `python tools/TreePriceReview.py` from the repo root.
The exporter reads the current catalog, Farm config and plot prices. Results are written under `.tools/`.

The simulation starts with 10 coins and five plots. It buys wheat, harvests and replants grain directly, sells surplus, and buys plots with a cash reserve of twice the next plot price. At each harvest it plants the affordable crop with the highest base lifetime profit per tile per minute, including the one-time unlock when checking affordability. Perennials remain until depleted. It assumes immediate actions, unlimited bag space and perfectly packed square footprints on each terrace.

The three runs allow grains only, grains and bushes, or all three categories. They omit rebirths, rebirth requirements, upgrades, gates, farmers, watering, energy, walking and offline time. These are illustrative continuous-play comparisons, especially at 20 hours. The actual game requires rebirths for many crops. The policy is a heuristic and can make poor investments when a higher crop is close to affordable.

## Results

| Elapsed | Grains only earned | With bushes earned | With bushes and trees earned |
|---|---:|---:|---:|
| 5 min | 1,545 | 1,545 | 1,545 |
| 15 min | 23,520 | 23,520 | 23,520 |
| 30 min | 156,210 | 172,870 | 172,870 |
| 1 h | 1.463m | 1.531m | 1.531m |
| 2 h | 13.155m | 13.924m | 13.884m |
| 5 h | 103.415m | 147.811m | 140.747m |
| 10 h | 460.493m | 613.814m | 576.570m |
| 20 h | 2.112b | 3.801b | 3.968b |

The tree-enabled run first planted Pear at 87 minutes, Apricot at 150 minutes and Orange at 440 minutes. It never selected Apple under this policy. At 20 hours it earned about 4.4% more than the bush-enabled run. At 5 and 10 hours it earned about 4.8% and 6.1% less. The model does not uproot a planted perennial to switch crops.

## Tree prices and returns

Base rates deduct planting cost and include the full grow and harvest cycle. The one-time unlock is excluded from the rate. The comparison is the highest-rate grain or bush with an equal or lower first purchase cost and rebirth requirement. Plot-level access and space are assumed. The last column compares rates, not initial cash payback.

| Tree | Unlock | Plant | Harvests to repay plant | Harvests to repay unlock + one plant | Base coins/tile/min | Rate vs best affordable non-tree |
|---|---:|---:|---:|---:|---:|---:|
| Apple | 20k | 12k | 3 | 6 | 564 | 0.92× Rice |
| Pear | 193k | 72k | 3 | 8 | 2,687 | 1.61× Millet |
| Apricot | 373k | 120k | 3 | 9 | 3,374 | 2.02× Millet |
| Orange | 2.62m | 524k | 3 | 18 | 7,157 | 1.48× Blackcurrant |
| Lychee | 20m | 4m | 6 | 31 | 19,899 | 1.72× Redcurrant |
| Peach | 153m | 30.6m | 10 | 55 | 44,363 | 1.44× Salmonberry |
| Plum | 565m | 113m | 12 | 71 | 70,400 | 1.80× Quinoa |
| Pomegranate | 3.56b | 712m | 15 | 90 | 155k | 1.84× Amaranth |
| Cherry | 11.2b | 2.24b | 16 | 96 | 279k | 1.60× Golden currant |
| Mango | 92.8b | 18.6b | 19 | 109 | 699k | 1.67× Huckleberry |
| Guava | 766b | 57.5b | 19 | 261 | 1.45m | 1.51× Honeyberry |
| Starfruit | 2.62t | 130b | 19 | 382 | 2.59m | 2.03× Moon millet |
| Blood Orange | 15t | 357b | 19 | 782 | 5.45m | 1.69× Crimson Spelt |
| Black Sapote | 53.2t | 648b | 19 | 1,510 | 8.48m | 1.52× Cloudberry |
| Ice Cream Bean | 383t | 1.51t | 19 | 4,622 | 16.6m | 1.47× Sea buckthorn |
| Crystal Pear | 4.69q | 7.41t | 19 | 11,514 | 65.1m | 2.09× Moonberry |
| Dragon Fruit | 11.7q | 16.2t | 19 | 13,077 | 119m | 3.81× Moonberry |
| Eclipse Tree | 73.2q | 109t | 19 | 12,138 | 388m | 2.16× Emberberry |

The unlock is shared across all trees of that type. A value above 20 in the fifth column means one tree cannot recover its unlock and planting costs within its lifetime. Several trees together can recover the unlock. Rounded prices and rates in the table are for readability.

## Findings

Apple's unlock now exceeds its planting price. The other trees already satisfy that rule. Apple is below Rice on base sustained rate, so it offers a slower, lower-maintenance option. Pear and Apricot have the strongest early advantages, particularly Apricot at about twice Millet's rate. Dragon Fruit is a late outlier against the affordable non-tree alternatives. Eclipse remains the strongest absolute earner.

The simulation gives no evidence of a universal tree advantage throughout the first 20 hours. Keep the current prices for now and compare actual player crop usage and rebirth timing before reducing tree sales. Crop-specific gates and upgrades can change the comparison substantially.
