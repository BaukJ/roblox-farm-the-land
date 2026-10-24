# Historical development notes — not current instructions

Archived on 2026-10-24 from the accumulated README. These notes contain superseded values and behaviours. Use AGENTS.md, CURRENT_DESIGN.md, PROGRESSION_LOGIC.md, ECONOMY.md and the current code for present decisions. Do not restore an old behaviour merely because it appears here.

# Mining Valley

Open **MiningValley-Shop.rbxlx** in Roblox Studio and press **F5**. Keep one Studio window open. The map is built when Play starts. Project and Git history: D:\work\roblox\mining-valley.

## Playing

- WASD moves. Approach a deposit and hold **E** for a mining cycle. Release between cycles until you buy **Continuous mining**. One forward/back swing uses the same server-controlled duration as the ore award. Speed upgrades shorten both.
- Shops open within **7 studs of their counter** and close when you leave: Pickaxes, Upgrades, Sell, Warehouse, and Miners.
- Sell shows unit prices and quantities. None / minus / plus / All change them; hold minus or plus to repeat. Toggle all and Sell sit side by side. Sell shows the selected total. Click Sell or hold **E for 0.7 seconds**; release before the next keyboard sale.
- Warehouse shows ore stacks in two grids: warehouse above, bag below. Tap an ore to choose a transfer quantity with a slider, then confirm. Deposit All transfers only ores up to available capacity.
- **B** or Bag shows stacked ores and separate pickaxes/miners. Forty clay is one card marked 40. Each ore unit, pickaxe and miner uses one bag space. Roblox’s default toolbelt shows each pickaxe separately; its Bag entry opens the ore/tool/miner screen.
- In Miners, choose a drill head, engine, and basket. The bottom shows cash/resource costs and combined available ores. Purchases consume bag ores first, then warehouse ores, and add the miner to your bag.
- Each deposit has **two blue miner pads**. Approach and press **F**, gamepad Y, or the contextual mobile Miners button. Select a bag miner to place/swap it. Click the current miner at the top to retrieve it. Retrieval also returns basket contents and requires bag space.
- Miners work while you play and pause at full baskets. Walking close collects as much as your bag holds; excess stays in the basket. Each player has their own installations on shared pads; visuals currently show your own miners.
- A shared 1-coin pickup appears at a random unobstructed spot in the village square every five active server minutes. Any player can collect it once. The old 1,000-coin fixture is removed.

## Progression

**21 resource types (25 ore faces), 22 pickaxes, 22 drill heads, 10 engines, and 10 baskets** are available in scrolling menus. Deposits: Clay, Copper, Coal, Limestone, Bauxite, Sphalerite, Galena, Malachite, Chalcopyrite, Hematite, Magnetite, Pyrite, Chromite, Cassiterite, Quartz, Wolframite, Scheelite, Beryl, Topaz, Corundum, Diamond.

Wooden pickaxe and Clay start at strength 2. Each subsequent pickaxe/head and deposit adds one strength. Yield is floor(tool strength / deposit strength); zero means too weak. Strength 3 gets 1 Clay, strength 4 gets 2, strength 6 gets 3. Awards clamp to free bag space. Strength is game extraction difficulty including host rock. This list mixes real ores, rocks and minerals; it is not a literal Mohs hardness scale.

Bag starts at **30**, warehouse **100**. Continuous mining costs $75 once. Run, Endurance and Recovery each have ten levels. Run unlocks at level 1 (18 studs/second) and reaches 27 at level 10. Endurance adds 25 maximum energy per level, up to 350. Recovery compounds base regeneration by 1.25 per level. Bag capacity adds 15 and warehouse capacity adds 100 per level. Every ten-level upgrade uses a rounded exponential cash price (base × 3.25^current level) plus a staged ore recipe, from Clay through Diamond. Level ten specifically requires Diamond, even if the player has enough cash. Mining speed remains in saved progression/rate calculations but is hidden and unavailable for purchase. Baseline mining takes 0.7 seconds.

The cheapest miner costs **$100 + 8 Clay + 2 Copper**, works every 4 seconds, and stores 10 ore. Heads unlock deposits and increase strength-based yield; engines shorten intervals; baskets increase capacity. Every miner has a unique identity and occupies a separate bag card and space, including identical builds.

## Saving

Saves include cash, ores, warehouse, purchased/equipped pickaxes, upgrades, bag miners, installed miners, basket contents and partial online production progress. **No offline catch-up.** Autosaves run every 60 seconds and on leaving/shutdown. Session locks prevent concurrent servers writing the same profile; failed live loads do not overwrite saves with defaults.

The local unpublished file runs in **Studio preview: saving unavailable** mode. Stopping Play resets preview progress. For persistent saves, publish a private test experience. For Studio DataStore testing, enable **Enable Studio Access to API Services** yourself in its settings. Studio uses MiningValley_Studio_v1, separate from the live MiningValley_v1 store. See [Roblox DataStore documentation](https://create.roblox.com/docs/cloud-services/data-stores).

Local tests verify save/reload, session exclusion/release, and protection after network or ownership failures with a simulated store. Profile round-trips were checked in Studio. Real cloud save/rejoin verification still needs a published experience.

## Development and checks

Edit src, then run **Build.ps1** in PowerShell. Reopen the built place in the same window; do not save an older loaded copy over a newer build. Original MiningValley.rbxlx remains an early prototype.

- Config, Progression, Rules: catalog, capacities, durations, yield and costs.
- World: loop, deposits, fixed signs, shops, pads and coins.
- MiningController, MiningService: validated cycles, cancellation, yield and sales.
- ShopService, Economy, MinersService: purchases, transfers, individual items, placement and production.
- ProfileCodec, ProfileStore: versioned data and persistence.
- UI and client scripts: menus, controls, swing and miner visuals.

Run **tests/RunCore.ps1** for rules, catalog checks, save-session tests and compilation of all Luau source. It uses the ignored .tools/luau CLI. During Play, paste **tests/StudioIntegration.lua** into the **Server command bar** for capacity, payment, placement, production, profile round-trip and timing checks; it restores player state. **tests/StudioSell.lua** validates sales and leaves sample ore at Sell. Use preview/test profiles.

Balance, art and later areas are first-pass content. Offline production remains future work. Mobile controls need a real-device usability pass.

For the initial graphic check, walk near Clay before re-equipping and run tests/StudioClient.lua in the Client command bar. It measures swing movement and return to rest on the original tool.

## Mountain village and shortcuts

The square is now Stonebridge village, with a roofed stone well, five timber-and-plaster shops, displays, benches, flower beds, trees and lanterns. A twin-rock entrance leads to the winding mining valley. Ore veins appear on rock outcrops, with two miner mounting pads immediately against each face.

The mine is a broad descending loop of eleven exploration rooms, about 2,240 studs / 140 seconds walking without stops. Six areas are open mountain valley/quarry spaces; the next five are underground caverns, with the final room directly beneath the village well. The larger initial quarry has three Clay faces plus Copper and Coal, so the first three resource types are available before the first roadblock. There are 21 resource types and 42 stable miner pads, preserving saved miner placements.

Ten main-road rockfalls require progressively stronger pickaxes after each group of two or three resources. Every pickaxe recipe can be completed using material reachable before its required roadblock. Four optional side passages provide alternate routes through small underground junction chambers. All 18 barriers (ten road rockfalls and eight shortcut ends) use E and ten completed hits, progressive cracks, and saved damage/open state. The first rockfall has the tutorial sign. The final chamber reserves a sealed spot for a future return passage to the village; it is not open yet.

The pre-expansion version is preserved at Git tag **checkpoint-before-expanded-mine-af78dfb** (commit af78dfb). Use that checkpoint if you want the earlier compact map restored. The new map has separate gate IDs, so old shortcut unlocks do not accidentally unlock new road gates.

Miners now have crawler tracks, engines, exhausts, baskets, horizontal stepped cutters and working dust. Their tips meet the ore wall; working motion/dust pauses when full. Their production/cost rules are unchanged.

Run tests/StudioExpandedMap.lua in the Client command bar for room/route geometry, floor continuity, deposit visibility and drill contact. Run tests/StudioExpandedProgression.lua in the Server command bar for road and shortcut gates, ten-hit opening, saved damage/open state and underground fall recovery. These replace the compact-map geometry checks in StudioWorld.lua and StudioFeatures.lua.

## Running, workers and map safety

Press **Shift** to toggle running; press it again to walk. Running requires a Run purchase, moving at 18–27 studs/second by level (walking is 16). Mobile has a Run toggle; gamepad uses L3. The energy bar starts at 100, drains 5 per second while actually moving at a sprint, and recovers 0.1 per second after a one-second pause. Exhaustion stops sprinting; recover at least 20 energy before starting again. Energy refills on respawn and is not saved.

All five shops have a named worker behind their counter, with subtle idle movement. Outer deposits and their miner pads have been moved clear of the cliff decorations. Continuous mountain barriers surround the playable ground, with a server recovery fallback for a rare physics fall.

Use tests/StudioFeatures.lua (Server command bar) for ten-hit passage timing/cancellation, tool requirements, partial-damage saving, deposit visibility, workers, boundary containment and energy behavior. tests/StudioSceneryClient.lua checks progressive cracks, first-sign-only behavior and sign removal after opening.

Studio debug: press **L** to toggle passage hit counts and mining timing details. These are hidden by default and unavailable outside Studio. Completed mining hits spend energy equal to pickaxe strength (clamped at zero); cancelled swings cost nothing. Mining remains possible at zero energy.

Sit on a village square bench to recover energy at 1 per second (10x normal). The energy bar shows RESTING ×10; jump to stand and return to normal regeneration.

Normal travel uses a walking-only animation at a gentler cadence, without changing walking speed. Running uses its own gentler run cycle; sitting, jumping and idle release the walking override.

Pickaxes cost cash and ores, shown with combined bag/warehouse availability in the shop. Payment uses the bag first and then the warehouse; re-equipping owned tools is free. Mining reward pop-ups fade out after 0.65 seconds. Passage floors have wider foundations and level room landings; checks cover the full walking width.

In Studio, L also shows three debug buttons: +10,000 energy, +1 million dollars, and Best pickaxe. Debug controls are hidden outside Studio and the server rejects debug reward requests in live games.

Debug energy adds 10,000 to the current total and can exceed the usual 100 cap. Bonus energy is spent normally and does not get clamped by regeneration.

## Visible hip bags and the Robux bag

Every character wears a right-hip pouch. Its graphic grows through the same 11 stages as the existing Bag capacity upgrade (30 spaces at stage 0, then +15 per stage up to 180). The Workshop includes a matching left-hip pouch with the same graphic, sizes and capacity steps. The two capacities combine automatically; ore, pickaxe and miner capacity counts combine. Bags are welded to the torso, massless, and do not collide.

The paid bag uses one permanent Roblox game pass per stage: entry 1 of Config.SecondBagPassIds buys stage 0, entries 2–11 upgrade stages 1–10. Create and price those passes in the experience's Creator Hub, then enter their real IDs in Config.lua. The native Roblox purchase dialog supplies the final Robux price. Ownership is verified on the server and restored from Roblox on joining; opening or cancelling a prompt never grants capacity. The default IDs are zero: live purchases are unavailable, while Studio explicitly offers a no-charge preview purchase/upgrade. See Roblox's pass setup documentation: https://create.roblox.com/docs/production/monetization/passes .

Tests: StudioEntrance.lua checks the formerly uncovered ground beside the diagonal valley entrance. StudioHipBags.lua checks all eleven matching left/right bag stages, placement and attachment safety. RunCore also tests server purchase guards, ownership restoration, unavailable verification and granting only after verified ownership. Live Robux purchases cannot be tested until the experience passes are configured.

## Village square and warehouse delivery
The warehouse is the first shop on the right from the valley entrance, followed by the ore exchange. The open service hatch retains the transfer menu; walking into the signed path-facing side delivery bay automatically deposits ore stacks up to available warehouse capacity. Any overflow and miners stay in the bag. Shop landmarks, awnings, lower terraces, trees and distant peaks replace the enclosing village walls. The nearby mine entrance is lower and grass-topped; underground progression is unchanged.

Validation: run tests/StudioVillage.lua in the server command bar during Play to check full and partial deposits, automatic delivery, range and doorway clearance. The test restores inventory and position.

## Durable tools and separate miner items
Pickaxes have maximum durability of 200 × strength (Wooden: 400). Completed hits deduct ore strength; passage hits deduct required passage strength. Cancelled/rejected swings cost no durability. A final swing can exhaust the remainder; zero-durability tools break and free their slot. Buy replacements at the toolsmith; wooden pickaxes cost 5 coins every time. New players receive 5 starting coins to buy one; existing empty bags receive no free replacement. Roblox’s default toolbelt handles selection and unequipping, with a separate slot for each pickaxe. Durability appears in the tool tooltip and Bag screen. The Bag shortcut is a handle-free client tool and uses no bag capacity.

Profile version 2 saves individual IDs and durability. Version 1 owned pickaxes migrate to full-durability individual tools and miner stacks expand into individual miners. Existing items are preserved even if the migrated bag is over capacity; deposits/sales free space. Installed miners retain their ID when returned or swapped. Miner drill heads wear per completed cycle and are repairable.

Each shortcut has an independent ten-hit wall at both room entrances. New far-end walls start closed, including for previously opened shortcuts. Undamaged shortcut rocks have no visible cracks or signs.

StudioItems.lua checks migration, save roundtrips and slot counts; StudioItemTransactions.lua checks real completed/cancelled mining, breakage, duplicate purchases, miner swaps and independent walls. Run both in the server command bar during Play.

## Clickable miner builder and frames
The machinery shop displays a complete 3D miner. Click the actual drill head, engine, basket or chassis, or its labeled touch target, to open that component's version picker. Choosing a version updates the assembled preview and cash/ore quote. Basic Frame (F1) is the initial chassis with no extra cost or failure effects yet. New build keys include the frame; old three-component builds automatically use F1. The delivery approach has a smaller eastern boulder and a clear spur from the main path.

Run StudioMinerBuilder.lua on the server to verify route width/floor continuity and purchasing/saving a frame-bearing miner.

## Editing miners, drill wear and repairs
The miners shop opens with New Miner and individual bag miners to edit. Changing components charges the full cash/ore recipe of each changed part, with no credit for the old part. The same miner ID is preserved. Replacing a drill head installs a fresh head; changing an engine, basket or frame preserves head condition.

Two repair-only bays and one mud-test bay sit beside the machinery shop. Repair bays never produce or wear their heads. The test bay produces strength-2 Mud worth $0, which can be collected and cleared at Sell. The original 21-resource mining progression remains unchanged.

Drill heads start with 200 × strength durability and spend deposit strength each completed production cycle. Full baskets pause wear; zero durability pauses production. Four visual stages show fresh, worn, damaged (missing teeth), and broken (tilted cutters, cracks and missing teeth). Condition persists in bag items, installed miners and saved profiles; older saves default to full condition.

Approach any installed miner and press F (or mobile Miners), then click the repair row. Repairs use the drill head's original ore recipe, bag first then warehouse, with no cash charge. Each ore charge is ceil(original ore cost × repaired durability / maximum durability / 2). The system chooses the largest affordable whole durability increase, capped at full. A complete repair therefore costs half the original ore recipe rounded up. Repeated tiny repairs can cost more due to rounding.

Run StudioMinerRepairs.lua in the server command bar during Play for edit prices, condition persistence, partial repairs, workshop bays, broken production and zero-value mud disposal.

## Shop prices and miner construction
Cash and material costs use compact three-significant-digit numbers (1.23k, 143k, 4.12m). Purchase rows are clickable throughout; unaffordable quotes turn red and rows become muted. Miner selection uses thumbnails, with the installed miner and repair control sharing a row.

New miners have one three-second bottom-up opacity reveal with purchase/component controls hidden. The server reserves and charges the miner once, blocks editing/installation until completion, and preserves paid progress on disconnect. Completing returns to the miner menu with a fading bag confirmation. Run tests/StudioConstruction.lua in the server command bar during Play for construction transaction and save-safety checks. Core tests cover compact number formatting.

## Mobile layout
Phone and small-screen layouts use top-centred energy and compact cash/bag totals. The native toolbelt Bag entry opens storage; Mine/Miners appear only near usable targets. The shorter tool belt stays between the movement stick and actions. Gameplay HUD/tool controls hide while menus are open. Shops use most of the safe screen, reserve space for feedback, and narrow sell rows put quantity controls below their description. Bag tiles adapt to available width. Studio iPhone XR landscape/portrait previews and touch-target overlap checks were used for validation.


## Native Roblox toolbelt
The custom toolbelt and floating Bag button are replaced by Roblox CoreGui’s Backpack. Every owned pickaxe has its own real Tool, linked to its saved item ID. Native equip events update mining strength/speed; putting a tool away prevents mining. Breaking or removing an item removes its Tool, and respawning restores all remaining tools. A handle-free Bag tool opens the existing bag screen immediately on selection; B also remains available. Menus restore the default belt when closed. Initial pickaxe creation is ordered weakest to strongest; subsequent rearrangement and overflow use Roblox’s normal behavior.

Run tests/StudioNativeTools.lua in the server command bar during Play for duplicate tools, repeated synchronization, native equip/unequip, correct durability, tooltip updates and break/removal cleanup. Desktop and phone Bag-slot clicks and respawn were also checked in Studio.


## Current shop, death and village-coin rules
All shop screens have an X. Dismissing a shop suppresses proximity reopening until leaving its range and entering again. Sell first offers Bag or Warehouse, with quantities and sale totals scoped to that source. The server validates the source, amounts, current ore counts and shop distance. Warehouse shows ore-only tile grids with a capacity-limited transfer popup and Deposit All; tools/miners never appear in these grids.

Death clears carried ores, pickaxes and bag miners, including a miner reserved during construction. Cash, warehouse ore, placed miners, permanent upgrades and shortcuts survive. Rejoining with an empty saved bag does not grant a wooden tool or another starting cash allowance. Remaining tools restore on ordinary respawns; death itself empties that collection first.

Walking/run animation and the built-in Running audio loop use the same actual-speed-relative cadence, with a slower walking footstep loop. Bench regeneration remains 10× the upgraded recovery rate. Normal energy cap/recovery derive from permanent upgrades; debug bonus energy remains additive above the cap.

RunCore additionally checks purchased-running enforcement, every upgrade tier/cost gate, energy scaling, bag-first material payment, sale-source isolation, death losses, wooden tool prices and the shared coin timer/single payout. Run tests/StudioProgressionShops.lua in the server command bar during Play for the live progression, actual death, sale and shared-coin checks. These passed in Studio, alongside desktop warehouse partial-transfer/dismissal checks and an iPhone landscape warehouse sale. Live checks caught and fixed nested village-floor lookup for coin spawning and transfer-popup control layering. Footstep cadence is covered by the movement-speed logic; subjective audio timing still benefits from playtesting.


## Mining temple, grid shops and floor cleanup
The walk-in Mining Temple sits beside the miners workshop at the back of the village. Elder Orin stands beside the crystal offering altar and miner deity statue. Run, Endurance, Recovery and Continuous Mining are purchased here; the server enforces this location. The former tinkerer is the Item Shop, retaining bag and warehouse capacity upgrades and the Robux bag preview. The sealed rear sanctum has a solid door and enclosing walls.

Pickaxes, item upgrades and temple gifts use icon grids with live cost/affordability states. Selling uses ore tiles for the chosen Bag/Warehouse source; tap a tile for its quantity slider and repeating +/- controls. Toggle All, the quoted Sell button and hold-E selling remain available. All shared menu screens now occupy almost the full safe screen height. Energy and cash sit at the top; carried capacity appears only on the native Bag toolbelt shortcut.

The shared village coin appears every 60 occupied-server seconds. Coins and other floor drops expire after 300 seconds. Future dropped models should use the DroppedItem CollectionService tag or the workspace.DroppedItems folder; native tools dropped into Workspace are tracked too. Carried tools and character-held items are excluded, and a re-drop starts a fresh lifetime. RunCore covers expiry, pickup cancellation, fresh re-drop lifetime, the one-minute coin timer and the temple/item purchase split. Studio phone selling/quantity and temple grids, plus desktop pickaxe/item grids and temple placement were visually checked.


## XP and rebalanced progression
Manual ore hits now award ore strength as XP exactly once per successful cycle, independent of ore yield. Levels 1–30 derive from permanent saved XP using 20 × (level−1)². Miners, passage hits and sales give no XP. The HUD shows progress below energy, with feedback below both. Workshop creation/editing and component purchases are gated by level; level 5 opens the full workshop menu. Server checks enforce all purchase and machine-part requirements.

Copper costs $30 at level 2 with no Clay requirement. Later pickaxes use one recently accessible ore as a trade-in. Early personal/bag upgrades offer cash-and-level choices, while warehouse expansions use staged ore recipes; final ten-rank upgrades require Diamond and levels 28–30. Recovery upgrades have a stronger curve to reduce energy downtime without changing the 0.1/s base or 10× benches. See ECONOMY.md for the milestone table, assumptions and reasoning.

Copper miner pads are removed, Coal has one centred pad, and Clay keeps two. Old removed-station records return the miner (including head wear) to the bag and store its ore without discarding overflow. Saves predating XP get a one-time level floor based on existing gear/upgrades. RunCore covers actual per-hit XP, rejection guards, level gates and real profile-codec migration. tests/StudioXP.lua provides live end-to-end checks after syncing the updated sources.


Latest balance: 100 levels, first level-up at 100 XP, milestone unlocks, steeper costs and pickaxe lifetime-value checks. See ECONOMY.md for the current progression; it supersedes older balance notes above. Level-ups now celebrate with confetti, a chime and the unlocked purchase list. The pickaxe shop reveals only the next level-locked tool.


Progression design constraints now live in PROGRESSION_LOGIC.md. Automated checks cover the two-run first level, pickaxe earning value, and drill heads producing at least 20x their full-repair ore quantity on their intended deposit.

Death now creates a named chest in workspace.DroppedItems when the bag contains anything. Anyone may walk over it; tools, then miners, then ores transfer up to free capacity and the collector's XP-derived level. Copper ore requires the Copper-pickaxe unlock level, and miners require their complete build level. Wear and unique item IDs survive transfer. Ineligible/excess contents remain for another collector until the chest empties or its original five-minute lifetime ends. Cash, XP, warehouse and placed miners never enter the chest. Coins remain global and atomic first-come pickups; miner visuals and their positional hum remain client-local to their owner.

Audio uses installed Roblox samples without uploaded asset IDs: a quiet shared pitched-note theme arranged differently for each mining room, village and temple, with three-second crossfades; coin/chest chimes, successful mining thuds, and nearby active-miner hums. Walking-loop playback is doubled; movement/animation speed is unchanged. Area changes wait briefly at boundaries to avoid repeated fades. Signs scale their captions to fill their boards on both faces.

Validation: RunCore includes partial chest transfers between collectors, capacity/level limits and wear preservation; StudioChests exercises actual death, respawn and walk-over looting; StudioAudioClient checks actual sound loading, area crossfades and sign sizing.


Latest village polish: warehouse service hatch is a 12-stud opening offset toward the square (world X 33); its awning, ledge and storekeeper follow that position. Workshop and repair stations use a 40-degree shared facing. Only directional path signs and the first rockfall sign carry FadeOnApproach; shop/ore/building signs stay visible. Cleared rockfall signs remain hidden.

PassageHits is now five throughout server damage, crack stages, debug text and save loading. Existing partial saves with five or more hits load as cleared, while smaller counts are retained. Mining ore or passages requires the exact server energy balance to cover the equipped pickaxe strength, at start and throughout a cycle; failed/interrupted cycles grant no reward or wear.

Studio admin menu [L] includes Fly. WASD follows the camera, Space rises, Ctrl descends, and holding Shift boosts from 100 to 220 studs/s. Flight ignores walls and map containment only in Studio. Turning it off, dying or respawning removes the movement constraints and restores character collision and rotation. Both the server debug handler and client flight script reject live experiences. StudioPolish and StudioPolishClient cover the layout, actual passage cycles, energy checks, selective fading and flight cleanup.


Route version 3 uses eleven rooms on a compact star-shaped zigzag, descending from the quarry to the village foundations. The full main route is about 2,505 studs (156 seconds walking without stops). Exactly two concealed shortcuts remain: room 1 to room 3 (about 51% distance saved), and behind the warehouse to room 7 (about 85% saved, with a steeper walkable tunnel). Both ends require five hits independently. New shortcut IDs avoid inheriting unrelated old unlocks; main-road progression and saved possessions are retained. RoutePlan.lua holds the coordinates and connections. RunCore checks distances, grades and progression; StudioExpandedMap checks lane clearance, floors across their width, visible deposits and miner contact. The live geometry audit passed after correcting overlapping landings and clearing the warehouse mouth.


Account admin: BaukMaster (UserId 5868545923) can use the Admin button in the published experience, including phones. Studio testers retain access. The server independently checks the ID for every action; client visibility never grants permission. The popup includes energy, money, ores, best pickaxe, fly and a two-tap Reset progress (eight-second, single-use server confirmation). Reset clears gameplay possessions, placements, warehouse, upgrades, XP, cash and passage progress, then grants the starter $5; Robux bag ownership remains intact. It requests an immediate profile save through the normal session lock. Fly supports the mobile joystick and Up/Down buttons as well as desktop controls. Admin panels and debug overlays are private, while character flight remains visible to others.

Running now lasts only while Shift/controller/mobile Run is held, stopping on release, cancellation, lost focus or shop entry. Ordinary mining has no target/progress popup; debug mode retains passage hit counts. Consecutive same-ore feedback accumulates until its 1.1-second display/fade interval expires; another message or a fully faded note starts a fresh count. StudioAdminReset checks the actual reset and restores the Studio preview afterward; RunCore checks live authorization, denied requests and reset arming.
