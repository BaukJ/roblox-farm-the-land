# Progression rules

These are design constraints, not fixed tuning values. Honour them whenever XP, prices, durability, resources or unlocks change. Add rules here as decisions are made; update the matching checks too.

- Progression should be gradual but steady, with clear goals combining XP/levels, money and accessible ores. The first few levels should come slightly more easily than later levels.
- The first level-up (level 1 to 2) requires 50 XP and unlocks Continuous mining for 60 coins: just over one starter trip of 29 Clay worth58 coins, allowing one bag space for the pickaxe. Later XP thresholds retain their previous pacing minus50 total XP.
- Successful manual mining grants XP equal to the ore strength once per hit, regardless of yield. Failed, cancelled or throttled hits grant none. Passive miners, sales, pickups and passage breaking grant no XP.
- XP survives death. Levels are derived from permanent XP; the server enforces purchase and pickup gates.
- Spread meaningful unlocks through the journey, especially early on. Major systems should land on clear milestones. Current targets: running at 2, endurance at 10, miners at 10, recovery at 20, final equipment around 100.
- Unlocking a purchase does not award it for free. Shop requirements and level-up unlock announcements must agree.
- Show every pickaxe in the shop, with a translucent level-needed overlay on each locked tool.
- Every pickaxe must extract at least **4 times its full purchase value** from its intended ore before breaking. Purchase value includes cash plus the sale value of ore trade-ins. It must also recover at least its purchase value when used on any weaker supported saleable ore.
- Every mining head must produce at least **20 times the quantity of ore needed for a full repair**, when mining its intended ore from full durability. Round the full repair bill up as the real repair logic does. This is an output-quantity rule, not a sale-value rule.
- Lifetime-output rules assume successful full-yield hits/cycles and sufficient bag/basket space. Spending durability on passageways, wasting yield at capacity or losing items on death can reduce realised returns.
- Costs should grow exponentially enough that starter ores cannot cheaply fund endgame equipment. Income, equipment lifetime and repair costs must be considered together.
- Required payment ores must be obtainable with equipment available before that purchase or road gate. No circular progression dependencies. Copper's first pickaxe has a cash price and no ore toll; later ore payments are trade-ins, not literal crafting recipes.
- Spend payment ores from the bag before the warehouse. Never charge for a rejected transaction.
- Ore output is floor(tool strength / ore strength), capped by available storage. Each hit wears the pickaxe/head by the ore strength. Broken heads stop; repairs are partial when supplies are limited, capped at 100%, and a full repair costs half the original ore bill, rounded up.
- Manual ore and passage mining require enough energy for the equipped pickaxe strength before starting and throughout the cycle. Only a completed hit spends it; zero or insufficient energy cannot grant ore, XP or passage damage. Benches provide the faster recovery route.
- Each passage block takes five successful hits, with visible cracking between hits. Both ends of a shortcut are separate blocks.
- Upgrades, equipment and storage must retain distinct useful roles. Passive production should help with materials and money without replacing manual XP progression.
- Preserve saved possessions, wear and stored ores during migrations; never silently delete them to make a balance change fit.
- Death drops bag contents into a shared chest; cash, warehouse contents, XP and placed miners stay safe. Chest pickups obey level and bag-capacity gates. Coins and chests are shared, first-come; drops expire after five minutes. Placed miner visuals/audio are private to their owner.
- Each energy drink occupies one bag space and is saved as a carried consumable. A native toolbelt stack equips it; Drink replaces Mine and consumes one for up to 100 exact energy, capped at maximum. Rejected use consumes none. Drinks follow bag death-drop/reset rules. A paid receipt that arrives after the bag fills is preserved as pending delivery until space is available, never lost or forced over capacity. Permanent pouch/shelf entitlements and receipt history survive gameplay reset. Paid cash grants no XP or level-gated access; receipt ID and reward must persist together without duplicate grants or lost overflow.
- Rejoining restores the last safe server-observed position and facing, saved with the existing profile. Invalid/out-of-bounds/obstructed positions and saves without a position use the village spawn. Death and admin gameplay reset clear the previous location; ordinary respawning stays in the village. Flying/falling locations must not overwrite a safe position. Native Roblox streaming prepares a restored destination.
- Shortcuts must connect nearby rooms across a substantially longer main-route detour. Each should save at least 45% of the corresponding walking distance; verify slopes, continuous floors and clear entrances whenever the map changes. Main-road gates must remain in progression order.

- Miner heads trail matching manual pickaxes by ten levels; the basic head unlocks at level10 (nine after Wooden). Higher head requirements above the level100 cap remain locked. Preserve existing equipment and saved resources. Hide the miner action until level10.


- Bread unlocks for purchase at level 3; buying stores it in the bag. Eating one grants 60 seconds of doubled recovery, including bench recovery, without stacking or refreshing. Rejected use retains the loaf. Each loaf consumes one bag space, saves and follows normal bag death/reset rules.
- About half the ores (10 of 21) first gain automation pads in the following room, with an additional matching outcrop. Copper has one stable Copper_1 pad in room2; the level10 miner gate and existing head unlock gaps still apply.
