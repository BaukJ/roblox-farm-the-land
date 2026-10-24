# Progression rules

These are design constraints, not fixed tuning values. Honour them whenever XP, prices, durability, resources or unlocks change. Add rules here as decisions are made; update the matching checks too.

- Progression should be gradual but steady, with clear goals combining XP/levels, money and accessible ores. The first few levels should come slightly more easily than later levels.
- Reaching level 2 must require at least two full starter-bag mining runs, with no upgrades. Count the space used by the equipped pickaxe. The current first level-up requires 100 XP.
- Successful manual mining grants XP equal to the ore strength once per hit, regardless of yield. Failed, cancelled or throttled hits grant none. Passive miners, sales, pickups and passage breaking grant no XP.
- XP survives death. Levels are derived from permanent XP; the server enforces purchase and pickup gates.
- Spread meaningful unlocks through the journey, especially early on. Major systems should land on clear milestones. Current targets: running at 2, endurance at 10, miners at 15, recovery at 20, final equipment around 100.
- Unlocking a purchase does not award it for free. Shop requirements and level-up unlock announcements must agree.
- Hide future level-locked pickaxes except the next one, which shows its required level.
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
- Paid energy drinks are saved supplies outside ore/tool bag capacity and survive death/reset. A drink restores up to 100 exact energy, capped at maximum; rejected use consumes none. Permanent pouch/shelf entitlements and receipt history survive gameplay reset. Paid cash grants no XP or level-gated access; receipt ID and reward must persist together without duplicate grants or lost overflow.
- Shortcuts must connect nearby rooms across a substantially longer main-route detour. Each should save at least 45% of the corresponding walking distance; verify slopes, continuous floors and clear entrances whenever the map changes. Main-road gates must remain in progression order.
