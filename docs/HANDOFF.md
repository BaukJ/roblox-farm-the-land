## 23 December 2026 - Admin earnings editor

Admin → Earnings edits all-time earnings, earnings since the last rebirth and the spendable coin balance together. It opens with the current values.

Core, Farm and the place build passed. Disposable desktop and Samsung Galaxy A06 landscape sessions verified Apply, and desktop checked that inconsistent earnings leave all three amounts unchanged. The phone simulation verified text-box focus, text entry and a zero coin balance. Studio returned to the default viewport and the fixture was removed before publishing version 753. Live save and rejoin were not tested.

## 22 December 2026 - Admin rebirth editor

Admin → Rebirth opens two prefilled fields for rebirth level and the current Rebirth Token balance. Apply sets both values together. The existing farm and its current rebirth earnings remain in place.

Core, Farm and the place build passed. Disposable Studio profiles verified both values on desktop and in landscape phone simulation, including level zero and rejection of an out-of-range level without changing either value. Studio returned to the default viewport and the fixture was removed before publishing version 751. Live save and rejoin were not tested.

## 22 December 2026 - First wheat harvest popup

The first wheat harvest card shows the harvested grain count and explains that grains can be replanted. Collecting the 10 coins closes the card and continues the lesson.

Core, Farm and the place build passed. A disposable Studio profile bought and planted Wheat, harvested two grains, collected 10 coins and replanted one grain. Studio verified the copy and measured its text against both layout sizes. The locked desktop prevented rendered desktop and mobile touch checks. The preview fixture was removed and Studio returned to Edit. Existing map and landmark edits were preserved.

## 22 December 2026 - Quest navigation beside Close

Both journal pages put their page switch on the right, beside Close. The gold celebration uses the same new position.

Core and the place build passed. Disposable desktop and Galaxy A06 landscape sessions switched pages both ways and checked header spacing. The phone simulation verified the unlock sparkles beside Close. Studio returned to Edit and the fixture was removed before publishing Farm the Land as version 746.

## 21 December 2026 - Shared bin Extra Quest

A shared bin card asks for 3–10 items. Each accepted item advances it, including different types across deposits. Withdrawals and rejected transfers give no credit.

Core, Farm, focused bin and quest checks, and the place build passed. In a disposable Studio session, a request to deposit ten Wheat credited the two held. A withdrawal added no progress. A second deposit of Energy Fudge completed the same card. The fixture was removed before publishing Farm the Land as version 744. Studio confirmed the publish.

## 21 December 2026 - More Extra Quest objectives

Every new list of 30 includes one Items-stall Gem purchase. The rotation also offers replanted grain, repeat watering, bush and tree harvest actions, a mixed sale, farmer sales and dismissal, floor coins and a windmill visit. Current wealth is the wallet plus the best crop buy price reached, including across rebirths.

Core, Farm and the place build passed. Disposable Studio profiles verified a Gem purchase, a short and a qualifying mixed sale, one floor coin pickup and windmill distance. The cards fit on desktop and Galaxy A06 landscape. The preview shortcut needed a temporary position adjustment for simulated input. Studio returned to Edit, the fixture was removed and the local map and landmark edits were preserved.

## 21 December 2026 - Extra Quest delivery wording

New and existing crop deliveries show “Send X crop (taken from your bag when you claim)”. The ready button says Send.

Core, Farm and the place build passed. Desktop and Galaxy A06 landscape previews showed the full line for Wheat and Dragon Amaranth. The desktop claim removed the produce and awarded the coins. Studio returned to Edit with the default viewport and the fixture removed.

## 21 December 2026 - Quest prize and journal navigation

The daily finale announces “You've unlocked your prize!” Collecting keeps the journal open. The Extra quests button appears with a brief gold celebration in the top-left of the title bar. Daily quests uses the same button and screen position on the next page.

Core, Farm and the place build passed. Desktop and Galaxy A06 landscape previews claimed the daily prize and switched pages in both directions. A desktop preview with the optional gift celebration enabled verified that dismissing it left the journal open and revealed the animated button. The fixture was removed and Studio returned to Edit with the default viewport.

## 21 December 2026 - Food prices and Extra Quest rewards

Food sells Energy Drinks for 200 Gems and Energy Fudge for 20. Fudge is also a prize on selected Extra Quests and a weight-3 silo pickup. All crop delivery cards pay twice the sale value of the batch. Current bonuses and legacy produce prices apply, and any wallet overflow is saved as coin credit.

Core, Farm and the place build passed. A disposable Studio profile bought both foods for 220 Gems total. Desktop and Galaxy A06 landscape checks verified the food labels, Fudge info and journal rewards. Both input modes claimed Fudge and traded 10 boosted Wheat for 140 coins. Each delivery paid once across repeated claims. A normal silo prompt granted a piece, and the pickup reward rejected a full Bag. Studio returned to Edit with the default viewport and the fixture removed.

## 21 December 2026 - Energy Fudge

Items → Food sells Energy Fudge for 500 coins per piece. A piece occupies one Bag slot and restores up to 50 energy instantly. The info page is available from the shop and Bag. The wrapped fudge model also appears in hand and during the confirmed eating effect.

Core, Farm and the place build passed. A disposable Studio profile bought and equipped the sweet, restored 50 energy with one piece and kept the next at full energy. The profile, bin and death-chest round trips retained the correct count. The native info page contained the model and showed +50 energy, one use and an instant effect. The viewport was paused, so rendered desktop and touch checks remain pending. Studio returned to Edit and the fixture was removed.

## 21 December 2026 - One-hour Christmas lights

New purchases of either set last one hour. Jingles’s cards show the duration from the same configuration the server uses. Active sets keep their saved expiry.

The Core and Farm suites and place build passed. A disposable Studio profile bought both sets and received a 3,600-second duration for each. The shop cards showed 1h and the second purchase was blocked while the first set was active. Studio returned to Edit and the fixture was removed.

## 21 December 2026 - Full crop action highlights

The action pulse uses the same footprint as the planting rules. Plant uses the equipped crop, and Harvest, Water and Clear use the planted crop’s anchor, category and footprint size. Each highlighted tile follows its own surface height.

Core, Farm and the place build passed. A disposable Studio client probe confirmed exactly 1, 4, 9 and 16 highlighted cells for Wheat, Blueberry, Pear and a 4×4 preview tree. The multi-tile cases were harvested from a corner away from the anchor. Each harvest paid once and the pulse cleared. The viewport was paused during these checks, so desktop and touch visuals remain pending. Studio returned to Edit and the fixture was removed.

## 21 December 2026 - Immediate farm action feedback

The first action sends as soon as the player presses the control. Held movement still queues eligible nearby plots. The control flashes and the target plot pulses on the client. Crop changes, sounds and harvest amounts come from the server. Plant, Harvest and Water use their own burst budget with the existing sustained limit.

The Core and Farm suites and place build passed. In Studio, desktop E and Galaxy A06 landscape touch created the button flash and plot pulse within 2–14 ms of simulated input. Server plot updates followed after 461–543 ms under the existing network shaping. The keyboard hold test planted and harvested three plots in one pass each. One harvest reached the server before the avatar entered range and succeeded on a quiet retry while still nearby. Only one harvest was awarded per crop. The preview used disposable profiles. Studio returned to Edit with its default viewport, the fixture removed and the original network settings in place.

## 21 December 2026 - Responsive shop purchases

Repeat purchases use one shared server budget for bursts of up to eight requests, replenished at five per second. Each request still runs the existing transaction checks. Shared buttons flash on activation. Shop balance updates are grouped, list updates preserve scroll, and empty footers give the content more room.

Core and Farm suites and the place build passed. Desktop Studio registered five rapid Wheat clicks and five purchases, compared with two purchases before the fix. Samsung Galaxy A06 landscape simulation registered five Wheat taps and five Bread taps as five purchases each. A 20-coin balance bought two Wheat, and swiping a crop card scrolled without a purchase. Tests used disposable profiles and the existing network profile at about 155–170 ms measured ping. Studio returned to Edit with its default viewport. The existing local world and landmarks edits were preserved.

## 20 December 2026 - Complete next quest admin control

The Admin button completes the first unfinished daily objective, then the first unfinished active Extra Quest once the daily objectives are done. Rewards still use the journal claim buttons. Admin-completed deliveries leave produce untouched. The existing bulk daily completion button is also available.

Core, Farm and the quest tests passed. Desktop Studio verified the first daily objective and two Extra Quest completions without moving rewards or produce. The Galaxy A06 landscape simulator verified the button fit and completed one daily objective by touch. Studio returned to Edit with the default viewport. Nothing was published.

## 20 December 2026 - Extra Quests

Players can choose Extra Quests after the daily Gem pile. There are 30 quests, with up to three active and one replacement after each claim, plus a separate 100-Gem finale. New objectives use farm and Bag eligibility. The whole set resets with the daily list at midnight UTC. Same-day progress and claim markers save with the farm.

Core, Farm, the focused Extra Quests transaction test and the generated place build passed. Desktop and Samsung Galaxy A06 landscape previews used disposable profiles, claimed the daily finale, opted in through the journal and handed in 24 Wheat for a reward and a replacement quest. The focused test covered the 30th claim, duplicate requests, all four supply types and UTC rollover. The profile fixture was removed and Studio returned to Edit with the default viewport. Live saves and physical phones were outside the checks. Nothing was published.

## 20 December 2026 - Village and silo coin drops

Studio published version 707 before the coin changes. The subsequent local build scatters village coin drops across paving and open grass and excludes farm field tiles. Silos roll a 20-coin pile at weight 4, using three gold stacks for the world pickup. The reward goes straight to the wallet.

Studio sampled 160 coin drops across grass and paving without a field placement. A disposable profile with a full Bag claimed a silo pile for exactly 20 coins and could not claim it again. The test fixture was removed and Studio returned to Edit. The coin changes have not been published.

## 20 December 2026 - Rejoin on the assigned farm

Farm rejoin saves use an offset and facing relative to the player's own farm. The server captures the final point before giving up the slot and validates the destination against the newly assigned farm's floor. Locations outside the player's farm, older world coordinates and unsafe destinations fall back to CampSpawn.

The build, Farm suite and Core suite passed. Native Studio rays validated restoration across all eight farm frames. A disposable profile joined on its new farm while a different slot was marked occupied, and an older world-space position fell back to CampSpawn. The preview fixture was removed and the existing world and landmarks edits were preserved.

## 20 December 2026 - Illustrated shops and second gate

Buy, Items and Upgrades share illustrated category cards. The Upgrades ranks have larger pictures for the bags, Run, Endurance and Recovery. The Farmers stall shows a first-rebirth card before hiring unlocks and describes bag capacity in harvests. First ready is the default. Only admins can change crop priority. The gate picker stays open in range when a prompt hides or is replaced after purchase.

Core and Farm checks passed on the generated build. The committed place passed the baked-market check. The existing locally edited place still reports the same entrance attachment Position error as its original copy. The local map and landmarks edits were preserved. Rojo did not deliver the changes to the open place, so the changed source scripts were synchronized directly in Studio.

In a disposable Studio preview, desktop and Samsung Galaxy A06 landscape both purchased the second gate for exactly 5,000 Gems and showed the picker afterwards. Leaving the gate closed it. Phone simulation covered Items, Permanent Upgrades and the locked Farmers notice. It also verified the admin cog and server rejection of non-admin preference requests. The profile fixture was removed and Studio returned to Edit with the default viewport. Live saves and physical phones were outside the checks.

## 20 December 2026 - Super-boost silo drops and item details

Each silo can spawn one Super-boost sweet at weight 3 out of 15.6. The server checks for Bag space before granting a sweet. Shop, Bag, rubbish bin and Sell cards look up Farm item details by ID.

Core tests and build passed. RunFarm passed the silo attachment check and stopped at the same baked entrance-post attachment Position error as the untouched place. Studio verified the sweet's floating model and claim prompt in an isolated floor test. The Bag details opened with desktop and iPhone 17 Pro simulated clicks, and Jingles opened the same panel on desktop. Live pickup and physical touch remain unverified. Studio was returned to Edit and the default viewport. The existing local world and landmark edits are outside the commits.

## 19 December 2026 - Upgrade categories and tutorial guidance

The Upgrades stall opens to Upgrades and Permanent Upgrades. Each category explains what happens on rebirth, and the Second Bag is the only permanent upgrade. The guidebook shows the active lesson by itself until its reward or completion. Both optional lessons open after the basics. The blue tutorial glow points out Food, Bread, the bench and Eat Bread, and the Upgrades category, Run card and touch Run button.

After the guided Run purchase, players sprint to the Buy stall. Walking and shop menus return when the sprint is complete. The first rank price and the Super Boost sweet remain the lesson's grant and prize.

Farm and Core checks passed. Desktop Studio verified both shop categories, the basic lesson gate, the active lesson popup and the full Energy guidance. The Galaxy A06 landscape simulator verified the blue Run highlight, zero movement while walking, the touch sprint to the Buy stall, normal walking after arrival and the sweet claim. Live profiles and physical devices were outside the playtests.

## 19 December 2026 - Tutorial rewards and running upgrade

Welcome pays coins and leaves a fresh player with 70 coins. Grow Barley awards a Watering Can, and Expand your farm awards 50 coins. Tutorial replaces Tips and the panel animates into and out of the guidebook button. On touch, the button sits below Jump to leave Run clear.

Running upgrade is an optional lesson available before Welcome. It grants the first upgrade price at the start, sends the player to Upgrades for Run, then checks a sprint to the Sell stall. Owners see an overlay. The prize is one Super Boost sweet. Watering Can and Super Boost rewards wait if the Bag is full.

Farm and Core checks passed, and the tracked place contains the revised scripts. Studio desktop Play verified the Barley-first payout sequence and the running lesson. The Samsung Galaxy A06 landscape simulator verified touch open and close, the shop purchase, clearance between Run and Tutorial, the Run touch control and the sweet claim. Live profile rejoin and physical phones remain unverified.

## 19 December 2026 - Tutorial list and optional Energy lesson

Welcome guides players through three Wheat plots and the sale of one spare Wheat. Players leave Welcome with three planted plots and 60 coins. Barley and Expand your farm are available in either order, and each pays 10 coins at its planting milestone. The list reopens after each lesson. Players can skip the remaining basics between lessons, and existing profiles start with the three basics marked complete.

The optional Energy lesson adds 200 coins for Bread and caps current energy at 50. It guides players through buying Bread, sitting on a bench and eating while seated. The reward is one Energy Drink. Tutorial sits beside Tips and disappears when all available lessons are complete.

The Farm and Core suites and the place build passed. Studio playtests covered both basic lesson orders, including harvesting and replanting Barley during expansion. Galaxy A06 landscape covered the tutorial list and lesson flow. Desktop covered the final 200-coin grant, eating Bread via the lesson button and collecting the Energy Drink. Live save and rejoin and a physical phone remain unverified.

## 18 December 2026 - Three starter plots and two tutorial purchases

New farms and rebirths start with the three center tiles in the front row. The two first-layer rocks sit in the back corners, outside the initial purchase frontier. The first plot costs 30 coins. Existing land and rock clears retain their saved IDs.

After Wheat, Buy Barley and Expand your farm are optional goals in either order. The selected goal and a pending reward save with the farm. Each successful guided purchase offers 10 coins and returns to the remaining choice and Finish. The usual 60-coin Wheat finish plus both prizes pays for both purchases and leaves 10 coins.

The place build, Farm and Core suites passed. Studio confirmed floor collision and a route to the first clear expansion tile on all eight farms, plus physical collision on the two corner rocks of the test farm. A Galaxy A06 landscape run completed land first, and a separate desktop run completed Barley first. Both collected two prizes and finished with 10 coins. Live rejoin and publication were outside these checks.

## 18 December 2026 - Tutorial funnel and optional first goals

FarmTutorialV4 follows new players from Buy through the final coin collection. FarmFirstBarley and FarmFirstExpansion measure the two follow-up milestones independently. Collecting the final coins opens the plot frontier immediately. The funnel and frontier fix are in their own commit.

The separate goal experiment offers Try Barley and Expand your farm on the completion card. Players can finish without a goal or dismiss a goal in play. The Galaxy A06 landscape test reached 60 coins at the tutorial finish, then verified each route in a separate disposable profile. Buying and planting Barley left 20 coins, and purchasing the first plot left 10. Both successful actions ended their guidance. A desktop fixture showed both choices and Finish within the card. The Farm and Core suites and place build passed. No publication or live dashboard verification.

## 18 December 2026 - Flagship play review

The Welcome Back illustration follows the top corners of its card. The tutorial trail now targets an empty owned tile when planting and prioritizes ready Wheat when harvesting. The controls guide describes the custom Bag and farm actions. The 40-coin Barley price leaves 20 coins after the usual 60-coin tutorial finish.

Farm and Core checks passed. The place build refreshed the scripts, with the checked-in map and landmarks preserved. In a disposable Studio profile, the tutorial reached the Sell stall through the normal Buy, Plant and Harvest interactions. Studio viewport input stopped responding at Sell. The normal game requests then verified the 10-coin sale, 20-coin final reward, 60-coin balance and completion dismissal. Welcome Back rendered on desktop and Galaxy A06 landscape with all three crop categories, and its button dismissed the card in both views. The Galaxy preview also showed the completion card and Finish button within the safe area. No physical phone, multiplayer or live save and rejoin was tested. No publication.

## 18 December 2026 - Tutorial completion and original Jingles

The completion card appears behind the final coin reward. After collecting the coins, players can read the farming tips and finish. The card stays available across rejoins until the watering can is claimed and the player finishes. Skipping the tutorial does not show the card.

Jingles uses the original pre-built elf rig recovered from Studio’s place recovery file. The model is bundled in assets/Jingles.rbxmx and placed beside the leaderboard during snow season.

## 18 December 2026 - Welcome-back farm summary

The return screen groups planted crops by grains, bushes and trees, showing growth since departure and harvest readiness on arrival. The server uses the saved crop clock and keeps a recent departure estimate for unexpected shutdowns. Older saves without a timestamp show planted and ready counts on their first return.

Farm and Core checks and the place build passed. Studio showed the illustrated screen on desktop and iPhone 17 Pro landscape using a local display preview. The return button closed it in the phone preview. The growth calculation has boundary and watering tests. A live save and rejoin cycle remains unverified. Studio is back in Edit with the default viewport. Nothing was published.

## 18 December 2026 - Short tutorial and Jingles placement

The wheat tutorial now offers 10 coins after the first harvest, 20 after harvesting two and 20 after selling two. Players plant two again before selling. The sale adds 10 coins, covering the 60-coin Barley seed with the prizes. Collect animates coins toward the balance. The final collection awards the Watering Can when Bag space permits. Jingles stands beside the leaderboard during snow season.

Farm and Core checks and the place build passed. Studio verified Jingles’ position and ground contact. Desktop and iPhone 17 Pro landscape previews showed the reward card, and a local preview verified the flying coins disappear. Studio reset to the default viewport. The complete tutorial was not played through in Studio. The existing asset-type warning for 203785492 remains. No publication or push.

## 18 December 2026 - First impression and local build review

The first-join card now illustrates a field and gives the first farming steps. Four decorative flower boxes frame the market benches. They have no collision or query behavior. The minecart touch helper now runs only while its release action is bound. Local builds now include the bundled Santa scene and its shared assets, matching the Rojo mapping.

Farm and Core suites passed before the final build fix. The rebuilt place passed the baked market and Santa template checks. Studio showed the welcome card on desktop and iPhone 17 Pro landscape, and native floor rays passed under all four boxes. A synced Play session created the Santa template and showed no repeat of the ContextActionService warning. Studio returned to Edit with the default viewport. No publication was performed.

The play review covered the welcome and entering the Buy stall. Full crop growth, harvest, save/rejoin and a physical phone were not verified. Studio still reported an asset type mismatch for `203785492`; no matching Sound, image, mesh or animation was found in the client or server instance trees. See [the review](REVIEW_2026-12-18.md) for recommendations.

## 17 December 2026 - Christmas lights and farmer bags

Jingles sells two timed sets of solid, glowing path lights. Farmer upgrades are now per type, with separate hire and salary reductions and bags holding up to five harvests. Existing shared reduction ranks carry over to each type.

Farm and Core suites and the place build passed. Studio Edit showed the generated lights on the path; desktop Play showed the farmer upgrade pages. An iPhone 17 Pro landscape preview showed the farmer and Jingles shop layouts. The phone shop preview used a local display fixture. Live purchases, multi-harvest journeys and timer expiry were not exercised in Play. Studio is back in Edit with the default viewport. No publication was performed.

## 17 December 2026 - Farm maintainability review

Crop gate effects now share one calculation between server transactions and shop previews. Sell cards use the existing crop-card builder, and new farm profile defaults are grouped by purpose. Existing profile conversions remain in place for published accounts.

Farm and Core suites passed. Studio's Rojo panel reported a WebSocket error, and the open Edit place did not receive the updated scripts after restarting the local sync server. Desktop and touch shop visuals remain unverified. The tracked place scripts were refreshed while preserving the existing local map edits. Nothing was published.

## 17 December 2026 - Flatten plot purchase prices

The approved tile curve starts at 50, 200 and 1,000 coins for levels 0–2 and reaches 30 billion at level 19. Grain prices and grow-level requirements remain unchanged. Players can expand faster than they buy seeds.

Farm and Core suites and a place build pass. Studio Edit contains the new plot prices. Existing local map edits were preserved. Nothing was published.

## 17 December 2026 - Set minimum tree payback to three harvests

Apple, Pear and Apricot now cost 12,000, 72,000 and 120,000 to plant. All trees require at least three base harvests to recover planting cost, excluding the one-time unlock. Orange and later trees retain their prices. Unlocks and sale prices are unchanged.

Farm and Core suites and a place build pass. Studio Edit contains the three updated prices. Existing local map edits were preserved. No publication or Play-mode verification was performed.

## 17 December 2026 - Adjust early bush planting costs

Blueberry unlocks for 1,000 and costs 400 to plant. Raspberry, Boysenberry, Blackberry and Gooseberry planting costs are 1,200, 2,200, 8,000 and 16,000. These five recover their planting cost on the second base harvest. Later bushes retain their longer payback periods. Unlocks and sale prices otherwise stay unchanged.

Farm and Core suites and a place build pass. Studio Edit contains the updated Blueberry and Raspberry configuration. Existing local map edits were preserved. No publication or Play-mode verification was performed.

## 16 December 2026 - Extend bush and tree timers

Bushes and trees now take twice their catalog grow time and 120% of their catalog ripen time, rounded up to seconds. Prices, grain timings and existing saved deadlines are unchanged. Base profit rates rise within each crop category, with some dips between categories. Offline crops can ripen once and await collection.

Farm and Core suites pass, and a place build passes. The place configuration was updated without replacing existing local map edits. Studio was in Play during verification, so Edit-mode synchronization and visual checks remain pending. Nothing was published.

## 16 December 2026 - Restore Farm and Core test suites

Both full suites pass. The baked entrance check now measures sign height relative to the farm ground. Crown energy and notification checks use the documented 30%, 20% and 10% bonuses. No gameplay code changed.

## 16 December 2026 - Redistribute bush and tree prices

The full crop ladder now places Blueberry between Oats and Rye and Apple after three bushes. Each later grain gap contains one to three perennials. Five crops follow Dragon Amaranth, ending with Eclipse Tree at 73.2 quadrillion to unlock and about 612 million base coins per tile per minute. Perennial rebirth requirements follow the combined price order. Unlocks have no prior-crop ownership requirement.

The interleaved balance, perennial returns, sell ranks and source compilation pass. The place was rebuilt and the updated Config and FarmRebirthRules were confirmed in Studio Edit through Rojo. No publication or Play-mode review was performed. The full Farm suite stops at the existing entrance-sign assertion in `BakedFarmMarket.luau:194`, also reproduced against the original committed place. Core stops at the existing crown energy assertion in `EnergyTests.lua:1369`.

## 15 December 2026 - Rebalance Rebirth Shop crop upgrades

Sell Price adds 20% of base per rank, capped at +200% (10 ranks). Extra Yield adds one item per harvest, capped at 5 ranks, and uses the Extra Harvests token costs. Time upgrades retain their prior cost curve. Farm-specific rules apply to player and farmer sales and the shop preview.

On loading an older profile, price ranks convert to the new percentage up to the cap, rounding up. Original token costs for ranks beyond the new caps are refunded once. Existing harvest and time ranks remain in place.

The upgrade and migration checks, source compilation and place build pass. Farm still stops at `FarmerJourney.luau:12` and Core at the existing crown energy assertion. Studio is in Play with the previous Config; edit-mode sync and visual review remain pending. Nothing was published.

## 15 December 2026 - Align bush and tree prices with grains

Farm-specific bush and tree prices now preserve their old positions between grain prices. Sale values retain approximately the prior lifetime returns. Eclipse Tree remains 5,000× the final grain, at 3.75 quintillion coins. The 100k rebirth threshold and grain prices are unchanged.

The new checks verify all 35 perennial prices against their original grain intervals and lifetime returns. The place build and source compilation pass. Farm still stops at `FarmerJourney.luau:12`; Core stops at the crown energy assertion in `.tools/EnergyTests.lua:1320`. Studio is in Play with the previous Config. Edit-mode sync and visual review remain pending. Nothing was published.

## 15 December 2026 - Increase grain sale steps

Grain sale prices now rise 3–5× after Oats. Each seed price was scaled by the same factor as its crop's sale price, retaining its prior buy-to-sell ratio. Dragon Amaranth costs 750t and sells for 3b. The first rebirth remains 100k earned coins. Bushes and trees are unchanged.

The economy checks, source compilation and place build pass. Farm and Core still stop at the existing `FarmerJourney.luau:12` and `EnergyTests.lua:1274` assertions. Studio remains in Play with the previous configuration; edit-mode sync and visual review are pending. Nothing was published to Roblox.

## 15 December 2026 - Flatten grain prices and lower rebirth threshold

Farm grain buys and sells use the approved rounded curve at five times the proposed values. Wheat costs 10 and sells for 5; Dragon Amaranth costs 250b and sells for 1m. Starting coins remain 10. Rebirth requires 100k earned coins, and the token formula and upgrade percentages remain unchanged. Bushes and trees retain their catalog prices.

The new grain and rebirth checks pass, as do all-source compilation and the place build. The full Farm suite still stops at the existing `FarmerJourney.luau:12` assertion, and Core stops at the existing `EnergyTests.lua:1274` assertion. The tracked place was rebuilt. Studio was in Play with the previous Config when checked, so edit-mode synchronization and visual review remain pending. Nothing was published to Roblox.

## 15 December 2026 - Native Rebirths leaderboard

The server now writes saved Rebirth counts to `FarmTheLand_Rebirths_v1` under the plain user ID in the default `global` scope. The earnings store remains separate. Writes follow successful profile saves, retry failures, respect the write throttle and reflect resets. Studio never writes the live index. Existing players populate the new store on their next successful live save.

The isolated leaderboard checks and `Build.ps1` pass. All source compiles. The full Farm and Core suites stop at the existing `FarmerJourney.luau:12` and `EnergyTests.lua:1275` assertions. Studio Edit contains the updated Config and FarmLeaderboard scripts through Rojo. Live Creator Hub display has not been verified and requires a published version with a successful player save.

## 14 December 2026 - Separate gold tutorial notices and silence occupied plots

Plant requests on an occupied crop footprint no longer show an occupied-space message. Tutorial notices use their own gold toast below the regular and warning toasts, so the two can remain visible without covering one another. The original shared toast remains unchanged.

Source compilation passes. `RunFarm.ps1` passes the FarmRules and worker-queue checks, then stops at the existing `FarmerJourney.luau:12` assertion; `RunCore.ps1` compiles all source and passes its earlier checks, then stops at the existing `EnergyTests.lua:1274` assertion. `git diff --check` passes. The tracked place and landmark asset were already dirty, so preserve them and do not rebuild/save the place. Studio visual review and publication have not been done.

## 14 December 2026 - Stacking harvest notices

Successful player harvests now send a crop-specific amount notice through the existing toast. Repeated harvests of that crop add together while the toast is visible; switching crops resets the total. This applies to produce, candy canes and gem-tree harvests. The farm uses its own notifier and shared aggregation rules, leaving the shared mining core unchanged.

Farm rule regression coverage was added for same-crop stacking, expiry and crop switching. `RunFarm.ps1` passes the changed FarmRules and worker-queue checks, then stops at the existing `FarmerJourney.luau:12` assertion. `RunCore.ps1` compiles all source and passes its earlier checks, then stops at the existing `EnergyTests.lua:1274` assertion. `git diff --check` passes. The tracked place and landmark asset were already dirty, so preserve them and do not rebuild or save the place; no Studio visual check or publication has been done.

## 14 December 2026 - Keep the Boosts shortcut under other screens

The Boosts shortcut now uses DisplayOrder 39, below the HUD overlays at 40 and FarmGuide at 41, while staying above the item toolbar at 30. The separate Boosts popup remains at 42 so it can open over the toolbar.

`RunCore.ps1` compiles all Luau sources and passes the earlier core/admin checks, then stops at the existing `EnergyTests.lua:1274` failure. `git diff --check` passes. The tracked place and landmark asset were already modified, so I preserved them and did not run `Build.ps1`; Studio Play and desktop/mobile visual review remain pending. No place save or publication.

## 14 December 2026 - Keep shops scrolled after farmer sales

Confirmed the grain-shop reset path: a farmer's grain sale adds to `RebirthEarned`, `setState` replicates that attribute, and `Shop.client` re-rendered Farm's Buy/crop shop on that change. The crop shop does not depend on `RebirthEarned`, so it no longer rebuilds. The Shared Bin still refreshes because its unlock list uses earnings, but now restores its scroll position after redraw.

`git diff --check` and all-source compilation pass. `RunCore.ps1` continues past the item-spawn and admin checks before the existing `EnergyTests.lua:1274` failure; `RunFarm.ps1` stops at the existing `FarmerJourney.luau:12` failure. `Core.ps1 Check` passes and the shared-core update is pushed (`e5cb913`). The tracked place and landmark asset were already dirty at task start, so I left them untouched and did not run `Build.ps1`; Studio stayed in Edit and no live scroll test, place save or publication was done.

## 14 December 2026 - Random silo item placement, visible claims and gem model

Core item spawn points now sample random horizontal positions inside the parent floor part, raycast candidates against the actual floor surface, align each item's bounding box just above it, and place the native claim prompt beside the item. Farm watering cans now use a neutral world pivot so the rotated visual handle no longer tips the can spout downward. The gem visual is an octagonal emerald mesh with per-face color and normal data; the local primitive fallback remains for experiences where runtime mesh creation is disabled. Each silo floor is the spawn area. The design, core README, and baked-market check reflect this.

`Build.ps1` passes. `RunCore.ps1` passes item spawn rules, Farm spawn configuration, source compilation, save guards and admin action checks, then stops at the existing unrelated `EnergyTests.lua:1274` assertion. `RunFarm.ps1` passes its earlier checks, then stops at the existing `FarmerJourney.luau:12` assertion. `git diff --check` passes. In Studio Edit, all eight silo floor center rays hit their floor; `CreateEditableMesh` and `CreateMeshPartAsync` work. A temporary clone of the shared gem module rendered the final taller proportions as one MeshPart. The Rojo widget remained at "Connecting to server" after restarting its project listener, so the final proportion tweak was not confirmed on the mapped module in the place; there was no item pickup/claim Play review. The game change is committed as `784aa4b` and the rebuilt place as `c9dc0a8`. Core changes are committed in Farm and pushed to roblox-core (`54923b7`); `Core.ps1 Check` passes. No place save or publication.

## 14 December 2026 - Boosts shortcut and popup layout

FarmBoosts now places its regular-weight shortcut immediately left of the candy-cane balance, keeps the modal on a layer above the toolbar, aligns the active count beside the title and uses a flexed-arm icon. Source-only change; Studio is still in Play with a loaded profile, so sync and desktop/mobile visual review remain pending. No place save or publication.

## 14 December 2026 - Gate boost scopes and next-star cards

Named-crop boosts are fixed at +25%, +50%, +100%, +200% and +500% to grow speed, harvest speed and sale price at stars 1–5. Category boosts are zero at star 1, then +1n%, +2n%, +3n% and +4n%; stars 4–5 also add +1n% and +2n% to all crops. Overlapping category/global scopes use the strongest percentage once per gate and crop; separate gates multiply. The gate info popup has scrollable, differently colored cards for the named crop, category and all crops, plus a next-star preview; star 0 shows only the next-star section. Crop cards use leaf/hourglass, apple/hourglass, corn and tree/× icons. `FarmGateProgression.luau`, changed-source compiles and `git diff --check` pass. `RunFarm.ps1` stops at the unrelated `FarmerJourney.luau:12` assertion after gate checks pass; `RunCore.ps1` stops at the unrelated `EnergyTests.lua:1257` assertion after compiling all source. Studio remains in Play with a loaded profile, so sync and visual review are pending approval to stop that session. No place save or publication.

## 13 December 2026 - First farmer assignment popup

After the first successful farmer hire, a top card explains how to assign farmers, that players can assign multiple crops, and that farmers harvest and sell ripe crops while only re-sowing grain. The card has a clear first-farmer badge, close and “Got it” controls, and responsive sizing. The ordinary hire toast is suppressed for this cue so the notice appears once.

Rojo source sync and `Build.ps1` completed. Studio Play screenshots verified the full message and controls in iPhone 17 Pro landscape (749×381 viewport) and desktop (1162×570). A temporary feedback cue displayed the popup; no farmer was purchased and no profile was changed. Studio output showed repeated existing `ContextActionService could not find the function passed in` warnings. Play stopped and Device Simulator was returned to default. The place was not saved to Roblox or published.

## 11 December 2026 - Slow Santa's clockwise walk

Santa's local loop now moves at 5.76 studs per second (20% slower than 7.2), runs the leg and arm gait at half its previous cadence, and always moves clockwise around the octagon. Source compilation and diff check pass. Rojo sync was confirmed in Studio Edit. No Play-mode visual review, place save or publish.

## 11 December 2026 - Return Santa to the ring and keep farmers moving off-screen

After saluting at a selected farm, each local Santa walks back up the same path to the ring and resumes circling the central octagon. The shared trip lock stays active through that walk back. Farmer visuals keep animating while inside the render distance even when outside the camera viewport; visible farmers retain priority when the render budget fills. The Boosts count badge is anchored to the button's top-right corner. Rojo sync was confirmed in Studio Edit by checking the script sources. No Play-mode review, place save or publish.

## 11 December 2026 - Stop Santa as the local player approaches

The current shared field-visit flow replaces the earlier local-only route. Santa has no moving Workspace/server marker. Each client clones the static Santa template and advances a local circular route; approach pausing remains local. A buyer can pay 1,000 candy canes for their own field or 500 to select another player in the server. One server-owned trip validates and charges the buyer; all local Santas reach the selected farm base in ten seconds. They salute, then walk back along the path and resume the ring route. The server applies a saved five-minute 2× growth boost to every crop on that farm. It stacks with watering-can timers and leaves their wet-ground visuals intact. Repeating a snowfall settles the old boost progress and restarts its five-minute timer. The shared trip lock lasts through Santa's return to the ring; another snowfall can be ordered while the farm boost continues. The gold choice buttons, candy-cane previews and friends list remain; Close sits below the choices. The Boosts tab shows “Santa snowfall.” The field storm's low fog and heavy snow begin with Santa's raised hands and last five minutes, restarting when a new snowfall reaches that farm. Ambient ground snow uses four balls per eight-stud cell (down from ten). Studio sync and Play-mode behavior have not yet been checked for this revision. The place was not saved or published.

## 11 December 2026 - Smooth Santa movement and walk cycle

Santa now has a local visual clone on each client. It interpolates the authoritative model's replicated position and facing on render frames, moves his legs and counter-swings his arms continuously, and blends his salute. The server now derives its walking attribute from actual horizontal displacement, while the renderer also derives gait from recent snapshots. The existing seasonal gate, candy-cane charge, route and crop snowfall remain server-owned. Studio Play review confirmed the client clone appeared and its leg pose changed during route motion. No place save or publication; pre-existing dirty place/assets files remain untouched.

## 11 December 2026 - Seasonal Santa and farm snowfall

Santa reuses the bundled textured Santa model and appears only while `SnowSeason` is active. He walks the ring outside the central octagon; Talk pauses him and opens a candy-cane offer. A server-validated 1,000-cane purchase sends him to the buyer's farm entrance, where he raises both arms, plays the free Santa “Ho Ho Ho” clip, and applies the Christmas Watering Can's snow ground effect and 3×/5-minute growth boost to every crop that can be watered. Santa returns to his loop afterward. Changed Luau files compile, the design note is updated, and Rojo synchronized the scripts into the open Edit place. Play-mode behavior, model placement, and sound playback remain unverified. No Studio save or publication; the pre-existing dirty `FarmTheLand.rbxlx` and `assets/FarmLandmarks.rbxm` were preserved.

## 11 December 2026 - Snap farmer journeys to floor surfaces

Before publishing a journey, `FarmWorkers` raycasts its start and route waypoints to the visible walkable surface. Farm plot routes use only marked plot tops, while market and world routes use the farm map. This prevents marker anchors inside floors from creating height changes across flat landings before a staircase. It adds a small batch of raycasts when a route starts, with no per-frame server movement updates or added network replication. Studio visual review and tests have not been run.

## 10 December 2026 - Keep farmers on stair treads and restore live positions

`FarmerJourney.At()` now keeps horizontal route timing unchanged while converting meaningful height changes into stair risers (up to 0.72 studs each), so octagon stairs and farm terrace climbs no longer interpolate as straight ramps. `FarmerWalk.client.lua` now decodes and caches journey state once when a marker's journey attribute changes, and recreates a farmer at its current journey position instead of the marker's stale starting CFrame. Marker listeners are disconnected on removal. The direct journey regression test, `RunCore.ps1`, changed-module Luau compilation, and `Build.ps1` passed. In Studio, 14 samples across the actual octagon stair treads raycast to the expected surfaces with no misses. A temporary client-play route showed the farmer stepping up the treads; after camera-distance culling and re-entry, it resumed within 0.03 studs of the timestamped route position. The fixture was removed without saving. A full farm-profile terrace walk remains to be checked. The pre-existing dirty `FarmTheLand.rbxlx` was restored byte-for-byte after the build. No save or publication.

## 9 December 2026 - Crop-specific gate harvest thresholds

Each grain, bush and tree category starts its own five-star harvest ladder at 100. Each later crop in that category adds 20 to its first-star requirement, and each successive star multiplies the requirement by ten; the second crop therefore unlocks at 120, 1,200, 12,000, 120,000 and 1,200,000 harvests. Seasonal Snow Gate thresholds and all five gate multipliers are unchanged. `FarmGateProgression.luau`, changed-module compilation, `Build.ps1` and both repos' `RunCore.ps1` checks pass. `RunFarm.ps1` reaches its existing unrelated failure at `BakedFarmMarket.luau:174` (entrance sign path position). No Studio save or publication.
# 9 December 2026 - Farmer server/client load and 3G replication
FarmWorkers continues to simulate routes and harvests on the server at its existing ~12.5 Hz cadence, while publishing moving marker CFrames every 0.12 seconds (~8 Hz); route completion still publishes the exact endpoint. This reduced per-worker position replication without changing crop selection or harvest timing.

Studio load test used the `Bad Connection (3G)` preset (IN 150 ms delay / 70 ms jitter / 0.5% loss; OUT 180 / 90 / 0.5%). The synthetic workload called the actual `FarmWorkers.Step` for 20 maximum-rank workers, assigned all 624 farm plots as ready, and used fake harvest/sale callbacks, so no profile or saved farm state changed. Before/after on the same local Studio machine, the 20-worker client received about 2.85 to 2.45 KB/s and sent 1.80 to 1.60 KB/s; client PreRender p95 was about 32.5 to 29.5 ms. The patched run wrote about 166 marker CFrames/sec across 20 moving workers. `Workers.Step` p95 was 2.4 to 2.6 ms; Heartbeat p95 varied 32.9 to 30.9 ms. These frame numbers are noisy local Studio timings, not Roblox cloud capacity.

A crowded view with four synthetic farms (80 workers total and 2,496 ready assigned plot candidates) measured an aggregate worker-step p95 of 8.35 ms, client PreRender p95 of 43.6 ms, 9.0 KB/s received and 3.6 KB/s sent. The local client rendered all 80 synthetic farmers. Studio's 3G preset adds latency, jitter and packet loss but does not cap bandwidth; this is not a real bandwidth-limited phone or multi-client test. All temporary markers were destroyed when Play stopped. The 3G settings remain applied because this request explicitly called for 3G testing. No place save or publication.

`tests/RunFarm.ps1` passed crop, gate, and catalog checks, then stopped at the baked market assertion that the entrance sign sits at the start of the path (`tests/BakedFarmMarket.luau:174`); no FarmMarket files were changed for this work.

## 9 December 2026 - Farm frame and replication smoothing
FarmGrowth updates crop visuals at 5Hz and only within 192 studs of the camera. MinersService caches static spot/build lookups and spreads player updates over roughly ten Heartbeat frames; Progress, which clients do not read, is replicated at most twice per second. Farm worker actions batch state publication to once per worker tick. FarmSave now stays in a server-private ProfileCodec section, avoiding JSON encoding and full-save replication on ordinary farm state changes; ProfileStore copies it into each normal profile snapshot. Idle network-shaper samples measured 19.5ms ping at Ideal Fiber and 402ms at Bad Connection (3G), with under 1.3KB/s in each direction; those samples did not measure farm-action latency or loaded capacity. Studio was left unsaved in Edit mode with 3G shaping; the requested farmer stress test is recorded above. No cloud save or publication.

## 9 December 2026 - More room for farm names
Gate name signs are 19% taller and sit 0.25 studs higher, keeping their lower edge seated while giving long farm names more room. Source compilation passes; Studio visual review remains pending. No save or publication.
## 9 December 2026 - Improve gate previews and info cards

Crop and Snow Gate cards now render miniature versions of the live gate models. The crop crests use distinct grain heads, attached berry clusters and small orchard trees, with colors from each crop. The info popup shows the gate picture and current-tier stats only. Harvest count changes update the card and open info stats in place instead of rebuilding the card list. In Studio, a simulated harvest changed Wheat from 0 to 75 while `CanvasPosition` stayed at 130. The menu and info popup were visually checked in Play on iPhone 17 Pro landscape and desktop; cards and stats fit both screens. Changed-module Luau compilation, `Build.ps1` and `git diff --check` passed. The pre-existing dirty `FarmTheLand.rbxlx` and `assets/FarmLandmarks.rbxm` were restored after the build. Studio is in Edit mode with device simulation returned to default. No cloud save or publication.

## 9 December 2026 - Five crop-gate stars

Crop gates now unlock and level at 100, 1,000, 10,000, 100,000 and 1,000,000 lifetime harvests, with speed and sale multipliers of 1.5×, 2×, 5×, 10× and 20×. The menu shows five filled/empty stars and progress to the next tier. Gate posts stay based at the path edge; basic and 1-star gates are 20% shorter, and each later star adds height until 5-star gates are twice the 1-star height, with posts five times wider. The gate sign retains the player's farm name. Admin debug adds “Next gate star,” which raises each eligible crop counter to the next shared threshold and saves. The gate popup absorbs clicks on locked, active and empty panel areas, closes when its prompt hides, and retains outside-click and close-button dismissal. Seasonal snow follows the active crop gate model and refreshes when its tier changes. An earlier temporary Studio probe measured 8.4-stud basic/1-star posts and 42-stud 5-star posts; the new 16.8-stud 5-star sizing has not been re-probed in Studio. `FarmGateProgression.luau` and changed-module compilation are being rerun for this revision. A farm review found `FarmRules.luau` expected every farmer tier to cost exactly 8× the prior tier, contrary to the documented rounded prices; the regression check now verifies the configured prices. The suite was not rerun for this review. No Studio save or publication.

## 9 December 2026 - Move farm gates to path starts

Farm entrance signs/posts and the equipped crop-specific gate now sit at the inner end of each entry path, beside the central octagon where the grass begins. Farm geometry uses one shared path-start coordinate, including map refreshes for older places. `Build.ps1`, `BakedFarmMarket.luau`, `RunCore.ps1`, and changed-module compilation pass. Studio Play-mode ground rays checked both post positions for each of the eight farms; all land on the existing octagon edge at radius 48.3. The current dirty place and landmark files were preserved; no save or publication.

## 8 December 2026 - Keep farmers on visible terrace surfaces

Farmers now raycast against the marked plot-top colliders while crossing the farm grid, avoiding the broad collidable fill face just below each ledge. Outside the grid they continue using the market/world floor ray. `Build.ps1` passed. A Studio Edit-mode top-surface ray check found all624 plots and no misses. `RunFarm.ps1` still stops at the existing farmer-price assertion in `FarmRules.luau:112`; no live worker walk or publication was run.

## 8 December 2026 - Increase watering can uses

Regular watering cans now have rounded uses rising from 20 on the Watering Can to 500 on Aurora; the first two counts are doubled and Aurora is ten times its previous stack. Seasonal Christmas can uses are unchanged. `CanStats.luau`, `Build.ps1`, and `git diff --check` passed. No Studio review, save or publication.

## 8 December 2026 - Tune Gem chest earnings multipliers

The 500-Gem small chest pays 1× current-rebirth earnings and the 2,000-Gem large chest pays 10×, with minimum payouts of 5,000 and 50,000 coins. Server charges and displayed quotes use the same calculation. `Build.ps1`, `RunCore.ps1`, and the chest assertions in `RunFarm.ps1` passed; `RunFarm.ps1` then stopped at its pre-existing farmer-price assertion in `FarmRules.luau:112`. No Studio save or publication.

## 8 December 2026 - Compact chest rewards and four-figure HUD balances

Farm Gem chests now scale from current-rebirth earnings only (1× small, 10× large, with minimums of 5,000 and 50,000); current wallet and crop holdings do not affect the reward. The offers and open-chest reward use compact coin notation. Farm's top-right coin, Gem and candy-cane balances display four significant figures and stay compact while the coin animation runs. `Build.ps1` and `RunCore.ps1` passed before this multiplier adjustment; `RunFarm.ps1` still stops at the pre-existing farmer-price assertion in `FarmRules.luau:105`. No Studio visual review, save or publication.

## 8 December 2026 - Keep Gem currency purchases out of the action throttle

Coin chest and candy-cane Gem purchases now use their own per-player request throttle, so rapid farming or toolbelt requests cannot silently drop them. Duplicate Gem purchases remain throttled. `Build.ps1`, `RunCommerce.ps1`, `RunCore.ps1` and `git diff --check` passed. `RunFarm.ps1` still fails its pre-existing farmer-price assertion at `FarmRules.luau:105`. Studio purchase play was not run; no save or publication.

## 8 December 2026 - Lower Millet's planting level

Millet's minimum planting level is now1; Corn and the later grain gates are unchanged. `Build.ps1`, the dedicated config regression test, Studio's loaded Config value and `git diff --check` passed. `RunFarm.ps1` still stops at the pre-existing farmer-price assertion in `FarmRules.luau:105`. No save or publication.

## 8 December 2026 - Move farm hills and full-length paths clear of the market

All eight farm frames move outward so each full-length entry path meets the enlarged octagon's outer edge without cutting into the plaza. The four pasture grass strips now begin at that same edge, including when an older place is refreshed. Farm extensions, silos, windmills and boundary use the shifted farm positions; shops and spawn remain in place. `Build.ps1`, `BakedFarmMarket.luau`, Studio path/floor review and `git diff --check` passed. No save or publication.

## 8 December 2026 - Enlarge the central octagon

The central octagonal square and its four riser rings are 10% larger horizontally. Corner grass and pasture boundaries meet the enlarged outer ring. Shop and spawn placements remain fixed; the farm-path alignment is recorded above. `Build.ps1`, the baked market geometry check, Studio geometry/collidable floor review and `git diff --check` passed. `RunFarm.ps1` still stops at the existing farmer-price assertion in `FarmRules.luau:105`. No save or publication.

## 8 December 2026 - Close rear gaps on market stall roofs

The recessed Upgrades and Items stalls have longer awnings that reach and slightly overlap their rear stone walls. The open Buy and Sell stalls keep the shorter awning. `Build.ps1`, the direct `BakedFarmMarket.luau` check, Studio visual/native rear-edge checks and `git diff --check` passed. `RunFarm.ps1` remains blocked by its unrelated farmer-price assertion at `FarmRules.luau:105`. No save or publication.

## 8 December 2026 - Farm plot purchase curve

Tile prices now start at100 coins on level0 and increase tenfold per level, making the first level4 tile1,000,000 coins. Later tiles rise by up to6.5% each; wide terraces adjust that rate to keep the price below the next level's first tile. The ceiling matches Farm's1e33 wallet limit. `RunCore.ps1`, `Build.ps1` and `git diff --check` passed. No Studio review or publication.

## 8 December 2026 - Item Shop card layout

The Farm Items stall uses taller cards with centered pictures at the top and item names/prices along the bottom; information buttons remain in the top-right clear of text. The shared layout is also applied to Mining Valley's item shop. Build and RunCore passed in both repositories. Farm the Land was synced to Studio and visually checked on the desktop shop view; the mobile simulator check remains unverified. Mining Valley was not open in Studio.

## 8 December 2026 - Per-crop harvest totals

Farm saves now keep one lifetime count per crop ID, incremented once per successful harvest action whether the player or a farmer performs it. Counts are not displayed and persist through rebirth; a full Farm progress reset clears them. Older saves start with empty counts. `RunCore.ps1`, `Build.ps1` and `git diff --check` passed; Studio visual review is not applicable.

## 8 December 2026 - Rebirth Shop category gates

The Rebirth Shop's Shops category unlocks at 5 rebirths and Upgrades at 10. Locked category cards show the requirement and cannot be opened. Server purchase handlers enforce both gates. `Build.ps1` and `git diff --check` passed; no Studio visual review or publication.

## 8 December 2026 - Crop GrowLevel planting ranges

Farm Config now attaches a `GrowLevel` minimum and maximum to every crop, based on its category and per-grain overrides. The first terrace displays as Level 0 and the top as Level 19; a left-aligned Level label appears beside the current crop under the energy bar while standing on a field. Planting checks the anchor plot's displayed level server-side and reports the valid range when a crop cannot grow there. Existing crops remain in place. `Build.ps1` and `git diff --check` passed; no Studio visual review or publication.

## 8 December 2026 - Crop boost times in info cards

Crop info cards now show the active Grow time and Ripen time when either the matching crop upgrade or global speed upgrade applies. The base time is struck through beside the boosted time, and open cards refresh when either rank changes. Build and diff checks pending; no Studio visual review or publication.

## 8 December 2026 - Crop progress bar transparency

Crop growth bars now use slightly transparent track and fill layers while keeping their existing stage colours and ready pulse. `Build.ps1` and `git diff --check` passed; no Studio visual review or publication.

## 8 December 2026 - Food stats and cake

Farm Bread now grants 1.5× energy recovery for one minute and its details list one use. Energy drink details show four uses and Instant duration. Added Cake for 10,000 coins at three rebirths: three uses, 2× recovery for five minutes. The Food stall uses a decorated strawberry-and-cream cake model in its shop preview and equipped tool. Uses are saved and preserved through lost bags/shared bins; active recovery duration is saved. The shared-core addition is optional and off by default in other games; see `TO-BE-BACKPORTED.txt`. `Build.ps1` and `git diff --check` passed. No Studio visual review, draft save or publication.

## 8 December 2026 - Item shop categories and supply details

Farm's Items stall now opens to Watering Cans and Food submenus. The Food submenu shows Bread and Energy Drinks with (i) details; Bread is labelled “Bread (1.5x faster energy recovery)”. `Build.ps1` and `git diff --check` passed; Studio visual review was not run. No draft save or publication.

## 8 December 2026 - Rebirth gates for crops and coin upgrades

Farm crops now have server-checked rebirth requirements: Sorghum starts at 1, Blackberry at 2 and Apple at 3; each category then increases by triangular steps. Buying and planting both check the requirement, and locked crop cards show it. Bag and Run rank 1 remain available at zero rebirths; the other 103 Bag, Run, Endurance and Recovery ranks are spread across rebirths 1–200, making a new rank available roughly every one or two rebirths. The second Gem bag is unchanged. `Build.ps1` and `git diff --check` passed; Studio visual review and live play were not run. No draft save or publication.

## 7 December 2026 - Harvest and Water across crop footprints

Harvest and Water requests now resolve from any occupied plot back to that crop's anchor, even when the anchor is beyond the normal action radius. This matches the existing client availability check and lets large bushes and trees be harvested or watered from anywhere on their footprint. `Build.ps1` passed; no draft save or publication.

## 7 December 2026 - Admin money and rebirth earnings

The Farm admin Money action now grants the wallet coins and adds the same amount to saved current-rebirth earnings. This makes the +1no admin grant count toward rebirth eligibility; it is not added to all-time crop sales. `Build.ps1` passed; no draft save or publication.

## 7 December 2026 - Unified farm purchase action

Removed the separate Buy/Clear control. The existing action button now activates and highlights for Buy Plot or Clear and handles the same hold-to-repeat requests; the contextual coin/gem price remains under that button. `Build.ps1` passed; Studio visual review remains pending. No draft save or publication.

## 7 December 2026 - Plant action availability and Rebirth progress

The Plant action is available only on owned plots with no crop or rock, checked through both occupancy and crop-anchor state. The HUD Rebirth shortcut fills a gold border clockwise with current-rebirth earnings; its segments are centered within the button bounds. It becomes fully outlined at eligibility and displays the token award below “Rebirth” to three significant figures. `Build.ps1` passed. Studio visual/runtime review remains pending; no draft save or publication.

## 7 December 2026 - Hold to buy plots and clear rocks

The purchase action now queues nearby buyable plot IDs or clearable rock keys while held, supporting mouse, keyboard and touch input. Each target is attempted once per hold; the server checks the specific plot/rock and proximity before charging. `Build.ps1` passed. In-Studio hold and touch play checks remain pending; no draft save or publication.

## 7 December 2026 - Bush fruit contact and detail

Reviewed temporary previews of all 17 bushes. Farm crop visuals now tuck each fruit group into the foliage, lift it slightly, and add a visible green fruiting stem and small leaf collar. Currant and elderberry groups keep a lower hanging placement, and each collar takes a subtle tint from its fruit. `Build.ps1` passed and the temporary Studio preview was removed. Visual review covered full-grown Edit-mode models; live growth-stage presentation remains unverified. No draft save or publication.

## 7 December 2026 - Preserve energy on death respawn

Character setup now reinitializes sprint state from the current authoritative energy and exhaustion values for both the first spawn and later respawns. Ordinary death respawns no longer refill energy; admin gameplay reset remains a full refill. `Build.ps1` passed. Studio respawn behavior was not checked; no draft save or publication.

## 7 December 2026 - One more tile on the farm approach

The first plot row moved out by one 8-stud tile, and the paved entrance landing grew with it to keep a continuous join. The entry starts at local Z=52. Farm build passed; Studio floor/collision review remains unverified; no draft save or publication.

## 7 December 2026 - Silos two tiles opposite the prior move

Each silo moved two plot tiles opposite the previous move, ending one tile beyond the original position in the requested direction. Their inward offset and orientation remain the same. Farm build pending; Studio floor/collision review remains unverified; no draft save or publication.

## 6 December 2026 - Local run response and silo move

Run speed and animation now predict immediately on the client, while server sprint requests still account for energy. Each Farm silo moved three tile widths inward from the pasture edge, retaining its orientation and side offset. Both game builds passed. Studio floor/collision and touch review remain unverified; no draft save or publication.

## 6 December 2026 - Earnings leaderboard

The Farm leaderboard now ranks current-rebirth sales on Server and lifetime player/farmer sales on All-time. `AllTimeEarned` is saved in FarmSave and accumulates across rebirths; the server score continues to use `RebirthEarned` and clears on rebirth. A separate `FarmTheLand_Earnings_v1` ordered store avoids mixing the old wallet-balance scores with earnings. Ordered scores compress the very large Farm totals for sorting; leaderboard rows show the full saved or live totals. The popup tabs read “Server earnings” and “All-time earnings” with their respective rebirth-reset notes. Build passed. Studio visual review is pending because the open place still has old scripts and the Studio window could not be activated for Rojo sync; no save or publication.

## 6 December 2026 - Rojo port conflict guidance

Stopped the Farm Rojo server on port 34873. `SyncStudio.ps1` now checks for an existing listener before starting, reports its process and command line, and prints a PID-specific `Stop-Process` command; the same guidance is included for a bind failure after preflight. Conflict behavior and script parsing verified with a temporary local listener. Port 34873 is clear; the server remains stopped.

## 6 December 2026 - Silos one tile closer to the center

The owner specified a 150° anticlockwise bearing from the inward-facing direction, viewed from above. The yaw is encoded as `360° - 150°` (210°). The changed angle caused some silo base corners to touch raised plots, so their local X is 62 (one stud sideways from X=63) to keep the footprint clear. `Build.ps1` and `tests/RunFarm.ps1` pass. Studio Edit received the Rojo source and landmark refresh; all eight angles and positions match, nine floor rays per silo hit flat ground at Y=-0.12, and a close view confirms the requested orientation. Farm Rojo is stopped and port 34873 is clear. No draft save or publication.

## 6 December 2026 - Silos one tile closer to the center

The silos moved one local-Z tile inward from the pasture edge. That position clipped a raised plot, so their local X is 63 (one stud from the requested X=64 line) to keep the whole base on the flat pasture; nine Studio floor rays per footprint hit flat pasture at Y=-0.12. This keeps them 15 studs farther left than the earlier X=48 position. `Build.ps1` and `tests/RunFarm.ps1` pass. The machine locked before the final Rojo sync and visual check; no draft save or publication. Farm Rojo is stopped and port 34873 is clear.

## 6 December 2026 - Corrected silo direction and angle

The owner asked for the silos to go much farther left in the same direction as the last move. Their local X is now 64 (16 studs farther), while keeping the 180° turn. Floor checks showed one corner touching a raised plot, so they are also moved one tile outward; all nine points in that footprint now rest on pasture ground. Build/tests and final Studio view are pending. No draft save or publication.

## 6 December 2026 - Corrected silo direction and angle

The first follow-up moved each silo to the wrong side. Their center is now at local X=48, six studs to the opposite side of the earlier X=42 position, beside ledge 3. Each silo is turned 180° from the previous X=36/30° orientation. `Build.ps1` and `tests/RunFarm.ps1` pass. Studio Edit received the current Rojo source and the FarmMarket refresh command; nine native floor rays per silo all hit ground at Y=-0.12. A close Studio view confirmed the revised placement. Farm Rojo was stopped and port 34873 is clear. Studio is not saved and nothing was published.

## 6 December 2026 - Silo position and angle

FarmMarket places each silo 6 studs toward its farm's ledge from the prior center (local X=36), beside ledge 3, and turns it 90° anticlockwise from the prior orientation (net 30° clockwise from facing inward). `Build.ps1` and `tests/RunFarm.ps1` pass, including all eight centers, angles and ground contact. Studio Edit source was synced and refreshed; a close view confirms the silos beside the hill. Native Studio floor rays at nine points per silo hit plot or pasture ground, with every silo's lowest part at Y=0. Studio remains unsaved and the temporary Farm Rojo process will be stopped. No draft save or publication.

## 6 December 2026 - Farm action state and tutorial notices

The farm action control is blank and non-interactive when the current tile has no Harvest, Plant or Water action; desktop uses the existing button style collapsed to a muted circle, while a held mode remains active internally. On touch, the built-in action title is blank in this state and its control is grey. Toast text is 16px on narrow screens and 20px on wider screens. Advancing the tutorial shows a gold next-step notice, ending with the watering-can claim. Build and `tests/RunFarm.ps1` pass. Studio Edit source matched the repo; an iPhone 17 Pro landscape play preview confirmed the enlarged gold notice and empty action state. Studio was returned to its default viewport. No draft save or publication.

## 6 December 2026 - Farm silo offset and rotation

The eight silos remain beside ledge 3 on the right of their farms, shifted two studs toward the hill center and rotated 120° clockwise from their prior center-facing orientation. `Build.ps1` and `RunFarm.ps1` pass. Studio Edit was refreshed and checked from above; no draft save or publication.

## 6 December 2026 - Four corner windmills and farm silos

Farm landmark refresh now normalizes older places to four windmills, one at each pasture corner, and one silo beside the right side of each of the eight farms around ledge 3. Each silo entrance faces the market and its base meets the pasture floor. Refresh is repeat-safe. Build and RunFarm checks pass; the existing Studio Edit session was refreshed and a top-down view confirmed all four corners and eight silos. No draft save or publication.

## 6 December 2026 - Farm reset, guidance arrows and entrance path

The farm tutorial resolves its starter plot from the current plot ID table, so arrows continue after the buy step. The admin reset button remains open while the server resets and re-enables when the server replies. The farm approach is two more 8-stud tiles longer: the first plot edge is at local Z=44 and the paved landing overlaps that row slightly to keep the floor continuous at the join. Farm and core checks pass; a Studio preview confirmed arrows after the buy step and native floor rays across every entrance and landing-to-plot join. No live reset or publication.

## 6 December 2026 - Aligned ledges and windmill clearance

The upper hill widens at the first row of each ledge; all four-row bands keep a constant width. `Market.Extend` positions both windmills for 32 studs of clearance from the full plot projection, shifts their rotor rest frames, and expands the meadow and boundary to enclose the full models. The square meadow and invisible boundary extend at least five 8-stud tiles farther overall than the farm edge. Before the next path extension, the first plot edge was at local Z=28, two tiles farther from the entrance sign; the last three upper bands are four rows deep and total depth is 36. `Build.ps1`, `RunFarm.ps1`, and baked geometry checks pass. Synced the modules and landmark model into the existing Studio place, ran the in-Studio refresh, visually checked the windmill clearance, and saved draft version 247 (not published).

## 5 December 2026 - Farm high terraces and purchase price label

The final four original terraces are split into eleven levels (1–9, a, b) across the same four depth bands: first band split in half, then a seven-tile middle on each of the next three bands. These are actual terrace levels 10–20; original levels 1–9 stay in place. `Plots.Footprint` now rejects a tree bed if any tile lies more than one terrace above or below its anchor. The contextual buy/clear price has a separate, inset-free ScreenGui above touch controls and is centered below the purchase button. `Build.ps1`, `RunFarm.ps1` and `RunCore.ps1` pass. Baked layout and path rules pass; price/mobile appearance and native terrace walking remain unreviewed because the connected Studio session is in Play mode.

## 5 December 2026 - Farm terrace depth and plot IDs

`FarmPlots` uses numeric IDs `terrace*1000+plotNumber`, leaving 999 IDs per terrace, and stores dense purchase rank separately for ownership/unlock progression. The first two terraces are two plot rows deep; the following layout is shifted two rows toward the entrance. Each farm's paved Entry landing is 16 studs longer (two 8-stud plot lengths), with its plot-side edge still joined to row 1. Profile layout version is 5. `Build.ps1`, `RunFarm.ps1` and `RunCore.ps1` pass. Baked checks cover plot colliders, landing join and grid lookup. Native Studio walk/collision review is pending because the only Farm Studio session is currently in Play mode.

## 5 December 2026 - Farm crop growing times

Grow and Ripen are separate. Wheat has a 6-second Grow and its existing 3-second Ripen; the first three crops in each main category otherwise retain their previous timings. Later Grow phases rise by rank to Dragon Amaranth (3 hours), Emberberry (6 hours), Dragon Fruit (10 hours), Eclipse Tree (12 hours), and Christmas Gem Tree (24 hours). Ripen values remain unchanged. Grow times round more coarsely as they lengthen, reaching 10-minute steps above an hour; times within 10 minutes of a whole hour round to that hour. `RunCore.ps1`, `RunFarm.ps1`, and `Build.ps1` passed. No Studio visual review or publication.

## 30 November 2026 - Twenty farmer slots

- The Rebirth shop's Farmers page now sells slots up to 20 active farmers (`FarmerCatalog.MaxSlots`, `MaxRank` 19; it was one per farmer type, six). Prices in Rebirth Tokens: the first five extra slots keep 3, 9, 27, 81, 243; after that each costs five times the one before (1,215, 6,075 ... about 1.5 trillion for the twentieth). You can hire several of the same type to fill them (hire prices already rise with each one). Saves keep their slots; up to 20 of one type are now kept on load (was 6). Not seen in Studio.

## 30 November 2026 - Christmas Gem Tree rebuilt

- `ChristmasGemTree.lua` is a new model: a 25.5-stud spruce on a red and gold tree skirt, with a dark inner core, about twelve layers of drooping boughs in three greens with snow tips, a three-turn gold garland, 26 reflective baubles and a glowing two-plane five-pointed star with a point light. 48 cut gems (glass with a neon core, in six colours, larger low down) sit on the outside of the boughs and ripen from tiny buds in place.
- Solid: the trunk and a hidden stepped hull (`Hull` parts, attribute `GemTreeHull`) collide. The bottom step is 8 studs tall, more than a jump, so the tree cannot be climbed. Every gem sits clear of the hull (checked in `CropModels`).
- Harvest: the server tags the effect "Gem"; gems fall as glassy cut stones, and when they meet the hull they bounce outwards off it with a small chime instead of dropping into it, then land on the ground, settle and fade over three seconds.
- Icon: core `UI.Preview` "CandyCrop" now uses a crop's own model module when one is named after it (here `ChristmasGemTree`), so the tree shows in Jingles' shop and the Bag.
- Not seen in Studio: the tree's look, the bounce, the shop icon. About 430 parts per tree.

## 30 November 2026 - Drinking and eating

- Energy drink animation (`core/Consume.client`): the can rises upright, its lid meets the lips, then it tips back about 108 degrees so the base rises, with a gentle gulping sway, and lowers again (1.8 s). It used to be held sideways at the mouth with the bread's chewing bob and blue bubbles. Bread, super-boosts and hot chocolate keep their motions.
- Sounds: bread and super-boosts play "Apple Chew 1" (bite and chew, 9113138343), and energy drinks and hot chocolate play "Drinking Cu Gulping 4" (soda-can gulps, 9114171957), both from Roblox's Pro Sound Effects library, usable in every experience (`Audio` cues `BreadChew` and `Gulp`). The old cues were short slices of bundled footstep and splash samples that were inaudible or unlike drinking. Not heard in Studio; the core change also reaches Mining Valley.

## 30 November 2026 - Orb button

- Holding a village teleport orb no longer teleports on any click: `Mining.client` skips the Tool click hook for `TeleportCrystalTool`. Keyboard players get a "Teleport [E]" button where Plant/Harvest sits (touch players keep the Teleport action button); E still works. The same change is applied to Mining Valley's `Mining.client`, which gains its own `OrbActionButton` (Mining.client is a game file, not core).

## 30 November 2026 - Bread and drinks on the toolbelt

- Core `ToolbeltRules` gave Farm a short supply list (orbs, super-boosts and cans), so bread and energy drinks never filled a toolbelt slot. When a game has both `Energy` and `Consumables`, Bread, EnergyDrinks and HotChocolates join the list: buying them now fills an empty slot like other items, and they can be dragged and equipped from the Bag. Mining Valley is unchanged (it already had them).

## 30 November 2026 - Buying under a rock: the real cause

- Solid parts cannot be made invisible to rays in Roblox (CanQuery only turns off when CanCollide is off), so the rocks' `CanQuery=false` never applied. Standing on a rock, the ground ray hit the stone, which is not a plot, and the grid fallback only ran when the ray hit nothing (hence the button appearing mid-jump). `Plots.StandingTile` now runs the grid lookup whenever the ray does not land on one of the farm's plots. Earlier notes calling rocks invisible to rays were wrong.

## 30 November 2026 - Buying under a rock, by grid position

- Earlier fixes still depended on rays or on rock models (`PrimaryPart`, tags), which can be missing on the client with streaming, so the Buy button only appeared at a rock's edge, where the ordinary ground ray reaches past the stone. `Plots.StandingTile` now converts the character's position into the farm grid when the ground ray finds nothing: each farm folder carries a `FarmFrame` CFrame attribute (set by `Market.Build`, and by `Market.Extend` for older places), the root position gives row and column, and a plot covered by a rock (`FarmRock` attribute) counts while the character is 0-16 studs above it. No ray has to pass through the rock. Client button and server purchase use the same function. `BakedFarmMarket` checks the frame maps plots back to themselves. Not walked in Studio.

## 30 November 2026 - Admin crown trial

- Admin panel "Crown" opens a popup with Gold, Silver, Bronze and None. The server (`DebugService` action `Crown`, admin-only like every debug action) sets `AdminCrown` and `WealthCrown` to 1, 2, 3 or 0, so you get the real crown and its boosts (+50%, +30%, +10% walk speed, run speed, energy and recovery). Core `WealthLeaderboard.AssignCrowns` keeps an `AdminCrown` in place of the leaderboard rank, so the choice lasts until you rejoin (None keeps you uncrowned even if you top the board). Not seen in Studio.

## 30 November 2026 - Recorded music, buying under rocks

- Music: `Config.Music` (Farm) lists seven acoustic pieces from Roblox's APM library (distributed audio, usable by any experience): calm fingerpicked waltz 9042551721, warm acoustic fingerpicking 9040514814, guitar and banjo 9042548090, cozy countryside guitar 9039510984, gentle pastoral guitar 1842181702, relaxed Americana strum 9042549156, ukulele and whistling 9039987814. `AreaAudio.client` plays them as a shuffled playlist with a short pause between pieces, one shared playlist for the village and farms (no restart when you cross between them), crossfaded with the existing group. The Christmas and Halloween areas keep the built-in tune. A track that has not loaded after ten seconds is skipped; if none load the built-in tune plays instead. Pick other pieces by editing `Config.Music.Tracks`; volume is `Config.Music.Volume` (0.55) times the Settings music slider. The IDs came from search results, not from playing them: listen once in Studio and swap any that are missing or wrong for the game.
- Buying under a rock: `Plots.StandingTile` no longer casts a long ray; when the ground ray finds nothing and the character is over a rock of this farm near its top, it returns the covered square nearest the character's feet (the same call serves the client button and the server purchase). Not seen in Studio.

## 30 November 2026 - Fainter shop pads

- The glowing rectangles in front of the stalls (Buy, Sell, Upgrades, Items and Farmers) are more transparent: 0.93 instead of 0.87 (`FarmMarket.AddShopPads`, which also refreshes pads in an older baked place at startup).

## 30 November 2026 - Buying under a rock, hidden rock costs, bigger tutorial text

- Standing on a rock now finds the plot beneath reliably. The old test read `Humanoid.FloorMaterial`, which the server does not see, so the server refused the purchase. `Plots.StandingTile` now checks whether the character is over a rock of its own farm (rock models are tagged `FarmRock`; within 1.5 rock radii and no more than 6 studs above the rock's label point) and then casts a ray 32 studs further down.
- A rock's Gem cost is shown only once every square under it is bought (all four for a boulder), in `FarmPlay.client` (the billboard is enabled or disabled each half second).
- The tutorial-complete card is as wide as the screen allows (up to 720) and picks the largest text size (26 down to 14) whose card fits the screen without shrinking, measured with `TextService:GetTextBoundsAsync`; the button grows with it. On phones the card now fills the screen rather than scaling a 420-wide card down. Not seen on a device.

## 30 November 2026 - Energy costs revised

- Planting now costs 0.5 energy per square of the bed (`FarmEnergy.PlantPerSquare`): grains 0.5, a 2x2 bush 2, a 3x3 tree 4.5 (the 4x4 Eclipse Tree 8). Harvesting (0.5 / 1.5 / 3) and watering (0.25 / 0.5 / 1) are unchanged. The wheat tutorial is no longer free; the starting 100 energy covers it.

## 30 November 2026 - Farm jobs cost energy

- `Config.FarmEnergy` (Farm): planting costs 0.5 / 1 / 2 energy (grain / bush / tree), harvesting 0.5 / 1.5 / 3, and each watering 0.25 / 0.5 / 1 (a can wets a bed of 1, 4 or 9 plots). The cost depends only on the crop type, not on which crop. Candy canes count as grains. A job refused for lack of energy says "You are too tired to ... Rest on a bench or have some bread." Farmers are free, and the wheat tutorial costs nothing. `FarmService` spends through `Sprint.SpendMining`/`CanMine` (core names; they are general). Watering is tested on a copy of the crop first so a bed that cannot be watered neither costs energy nor shows the tired message.
- With 100 energy and no upgrades that is about 200 grain plantings, 100 bush plantings or 50 tree plantings, or 66 bush harvests, 33 tree harvests. Unupgraded recovery is 0.1 a second (1 a second on a bench), so heavy farming needs Endurance, Recovery, bread (x2) and drinks. Needs tuning in play.

## 30 November 2026 - Energy is back

- Farm turns `Features.Energy` and `Features.Consumables` on again (the Mining defaults). Running drains energy (1.25 a second from 100) and it recovers slowly; sitting on a bench recovers ten times faster (`Energy.BenchRegenMultiplier`, the farm benches carry the `EnergyRestBench` attribute). Only running uses energy in Farm: planting, harvesting, watering and clearing do not.
- Upgrades Endurance (maximum energy, +20 a rank, 45 ranks) and Recovery (20 ranks) join Bag and Run in `Config.UpgradeOrder`, bought at the Upgrades stall with coins (base 250 each, as before; Rebirth resets them with Bag and Run, and refills energy).
- Items stall: Bread costs 200 coins (`Config.Bread.Price`, doubles energy recovery for a minute) and an Energy drink costs 100 Gems (`CommerceConfig.Products.EnergyDrink`, four refills). Items bought with a full bag wait at the Items stall as "Collect one" rows; Bread, Energy drinks (and Hot chocolate) now also show in the Bag. `Config.CounterAliases.UpgradeShop` now points at the Items stall, so Bread, drink and orb pickup are checked against it (it pointed at the Buy stall).
- `core/Shop.client` changed: the Farm Items stall draws Bread and Energy drink when both features are on. Pip's cards are unchanged (his Farm window shows only cans).
- Not seen in Studio: the energy bar's place beside the farm HUD, bench regen on the farm benches, and the Items stall layout.

## 30 November 2026 - Snow no longer hangs where a rock was

- The local ground snow (`Snowfall.client`) rests balls on solid surfaces, including the rocks, and keeps them until that patch is refilled, so cleared rocks left floating snowballs. `Snowfall.client` now listens for `FarmRockBreak` and removes every ground ball, falling flake and resting flake within the rock's squares (radius about 5.8 studs, 11.6 for a boulder, above the ground), so nothing is left hanging. Not seen in Studio.

## 30 November 2026 - Rocks per six plots, louder rubble

- Each ledge now has one covered square for every six of its plots, rounded up (`Rocks.Budget(plotCount)`): 3, 4, 5, 9, 4, 4, 4, 6, 10, 11, 12, 13, 14 for ledges 1-13 (99 squares; was ledge number, 91). Boulders still only from ledge 5 and count as four squares. Cost is unchanged at 20 Gems per square times the ledge number. Cleared rocks are saved by key, so rocks that moved or vanished with the new layout are dropped on load and any that appear are uncleared.
- Clearing sounds are layered stone thumps (`rockSound` in `FarmHarvest.client`) at much higher volume (1.2 to 1.5 for the first hit, was 0.18) with a 110-stud range and a low rumble: about one second for a rock, about two and a quarter seconds for a boulder (nine falling thumps). Not heard in Studio.

## 30 November 2026 - Standing on rocks, rock break effect

- You can stand on top of a rock and still buy its square or clear it. Rock pieces are invisible to rays, so `Plots.StandingTile` now casts a longer ray (14 studs more) when the character's floor is Slate (the rock stone) and the first ray found nothing; the same call serves the client button and the server's buy and clear checks. The moss patch does not collide, so the floor under your feet is always the stone. The clear range allows 14 studs of height difference (a boulder's top).
- Clearing breaks the rock apart (`FarmRockBreak` remote, handled in `FarmHarvest.client`): a pale construction-dust cloud plus a darker burst of grit (smoke particles, bigger for boulders), and two or three fragments per stone (three for boulders) in the rock's own colours that fly outwards, fall, bounce once, settle and fade out after about two seconds, with a rubble sound. The model is removed on the server at once; the effect is client-only.
- Not seen in Studio: the look of the cloud and fragments, standing on a boulder, and whether the Slate floor check misses on very thin edges.

## 30 November 2026 - Solid rocks

- Rocks and boulders are solid (CanCollide on, CanQuery off, pieces kept inside their squares). You clear one by standing beside it: within about 3 studs of its edge, with every square under it bought. `Farms.Clear` picks the nearest rock in range on the server; the client (`Mining.client` `farmAction`) uses the same test on the rock models (`FarmRockKey`, `FarmRockRadius`, `FarmRockCells`, `FarmRockCost`). Clear is offered before Plant, after Buy, Water and Harvest.
- The button reads "Clear [gem] cost [E]" (the gem icon, red when short of Gems). The cost over each rock now sits in `FarmPlay.client` in the same billboard style as plot prices (86x30, 42 studs); the separate `FarmRocks.client` script is gone, so no new Rojo script is needed. The phone button still says only "Clear".
- Not seen in Studio: whether solid rocks block a route anywhere (a rock on the T's stem leaves two of its three squares free), and the phone button.

## 30 November 2026 - Ledge 4 and 9 at +1.5, two-deep ledge 8

- Ledges 4 and 9 rise 1.5 studs; every other ledge rises 2 (ledge 2 1.05, ledge 3 1.4 as before). The hill is about 21.5 studs tall.
- Ledge 8 is two rows deep (rows 19-20); the T's stem still cuts its first row (row 19). Ledges 9 onwards each start one row earlier (9: rows 21-23 ... 13: rows 33-35), so the farm is 35 rows deep (was 36) and 561 plots. The pasture and wall are 340 from the centre (were 348). Plot IDs after the removed row (mostly the outer columns) shift again, and the rock keys on ledges 9 and up (row:x) change with them, so any rocks already cleared there return. `Market.Extend` removes the leftover plots of the longer layout in an older baked place.
- Not walked in Studio: the 1.5-stud steps and the shorter hill.

## 30 November 2026 - Rocks and boulders

- Some squares are covered by rocks. Ledge n has n covered squares in total (1 on ledge 1, 2 on ledge 2 ... 13 on ledge 13); the starting five plots are never covered. From ledge 5 a rock can be a 2x2 boulder, which counts as four squares. Clearing costs 20 Gems per square times the ledge number, so a boulder costs four times a single rock (ledge 3: 60 or 240; ledge 13: 260 or 1,040). Gems are spent server side (`Farms.Clear`, request `FarmClear`).
- You still buy the squares as normal; you cannot plant (or place a tree or bush footprint) on a covered square until it is cleared, and a boulder needs every square under it bought. Standing on an owned rock shows a Clear button where Plant/Harvest sits (also E on keyboard). The Gem cost floats over each rock (`FarmRocks.client`).
- The layout is fixed and shared by every farm (`src/FarmRocks.lua`, pure, seeded; keys are "row:x" of the rock's first square). Cleared rocks are saved as `data.Cleared[key]` and survive rebirth (rebirth resets plots and crops, not rocks); an admin progress reset restores them. Keys that no longer name a rock are dropped on load. Rock models are server-built (`FarmRockVisuals`, no collision, you walk over them) and live in your farm folder.
- Not seen in Studio: the rock look and scale on a tile and a 2x2 bed, the Clear button on phone, and the cost labels.

## 30 November 2026 - Admin debug mode

- Admin panel button "Debug mode: OFF/ON" (Farm only, client-side; it sets the local attribute `LocalFarmDebug` and asks the server for nothing). When on, each ledge of your own farm gets a label: "LEDGE n / +rise (height h)" (ledge 1 reads "ground"), at the first row of the ledge; split ledges (5-8) are labelled on both halves and ledge 4 on its own rows. It stays on after the panel closes and is rebuilt when your farm changes. Later debug options can hang off the same toggle. Not seen in Studio.

## 30 November 2026 - The T returns

- The fourth ledge's three middle columns (|x| <= 1) stay at its height through rows 13-19: up through the three two-deep ledges (5-7), which they split into a left and a right half, and one row into the eighth ledge, where the stem ends in a notch. Those plots belong to ledge 4 for pricing and unlock order (ledge 4 has 54 plots; ledges 5, 6, 7, 8 have 20, 24, 24, 48). The stem's end is the only wall taller than 2 studs; players climb out by stepping from the stem onto ledge 5, then 6, 7 and 8 along the rows. `FarmWorkers.farmPath` goes up the stem again.
- Not walked in Studio: the climb around the stem, and farmers' routes.

## 30 November 2026 - Ledge heights and two-deep ledges

- No ledge rises more than the third-to-fourth step (2 studs): the fifth ledge onwards rise 2 instead of 2.5 and 3, and `Plots.UpperRise`/`FourthRise` are 2. The hill is about 22.5 studs tall (was 31).
- The two split ledges (rows 13-19 with a lowered centre lane) are gone. Rows 13-18 are now three ledges two rows deep (ledges 5-7, widths 13, 15, 15); there is no centre lane and every ledge is climbed with the 2-stud automatic jump. There are 13 ledges. Row 15 is one group wider, adding two plots (578 plots in total). Plots in the outermost columns after row 15 and the thirteenth ledge's plots take new IDs; everything inside keeps its ID. Plot prices follow the ledge number, so ledges 8-13 now cost one tenth step more than before.
- `FarmWorkers.farmPath` walks the middle column ledge by ledge instead of via the lane. `Market.Extend` also rebuilds plots in an older baked place whose height or position no longer matches.
- Not walked in Studio: jumping every ledge on phone and keyboard, and the farmers' routes.

## 30 November 2026 - Stale world fix

- Rojo syncs scripts only, so a Studio place baked before the twelfth ledge had no plots 496+ and `FarmService` failed with "attempt to index nil with 'SetAttribute'". `Market.Extend` (called from `Server.server.lua` when the place already holds the market) adds the missing ground ring, replaces the wall and builds any missing plots; it does nothing on a current world. Reopening the rebuilt `FarmTheLand.rbxlx` also works. The asset-permission, DataStore and ContextActionService messages in the same log are unrelated to this change.

## 30 November 2026 - Core history joined, bigger farm, bag prices

- Farm's history now shares roblox-core's: an earlier hand copy of two core commits had given them different hashes, so `git subtree push` was rejected. The join commit carries `git-subtree-*` trailers (dir, mainline, split) so `git subtree split --prefix=src/core` now descends from roblox-core main (9f9cfcb). `tools/Core.ps1 Push` is a fast-forward again. Do not run `Pull` when nothing new exists: git-subtree's split then fails with "cache already exists" (delete `.git/subtree-cache` and reset the no-op merge).

## 30 November 2026 - Quest Pile of Gems, linear second bag prices

- New feature flag `Config.Features.QuestGemPile` (core default false = Mining's chest; Farm sets true). When on, finishing all ten daily quests pays only `QuestRules.ChestGems` (100) Gems as a "Pile of Gems": no coins, supplies or XP. `QuestService.Claim` builds a `Kind="Gems"` reward; `Quests.client` shows the GemPile preview and pile wording; `Daily.client` titles the popup "YOUR PILE OF GEMS!". The five-minute daily calendar gifts are unchanged.
- Hill top teleport: the inherited Mining `MapBounds` (Z up to 310) sent players back to the village once they climbed past it; the farm now reaches 344. Farm's `Config.MapBounds` raises MaxZ to 470 (the fall-recovery floor and saved-position checks remain). The existing invisible `WorldBoundary` walls (now 6 thick, 100 high, inner face at the pasture edge, x/z ±348) are what keep players in.
- Twelfth ledge: `FarmPlots` gains a third-row-deep ledge (rows 34-36, 27 wide, one column wider each side, 3 studs above the eleventh), 81 plots appended after every existing one so saved plot IDs and ownership are untouched (`LayoutVersion` stays 4). The pasture/boundary grow with `Plots.Depth` (extent 324 to 348). The windmill landmarks now start about 2 studs beyond the hill's top edge on the two diagonal axes. Ledge 12's plots cost 4e11 each, capped at 1e12, like the earlier ledges' formula. Not walked in Studio: check the new ledge's jump-up, the windmills' clearance, and the farms at the diagonal corners.
- Second bag rank prices: `Upgrades.BagCapacity.GemRankPrices` (core `Progression.SecondPouchQuote`) is an explicit list. Farm: 500, 1,000, 2,000, 4,000, 6,000, 10,000, 15,000, 20,000, 25,000, 30,000 (was 12 x 3.25^rank, up to about 350k). Mining is unchanged. Not seen in Studio.

## 30 November 2026 - Warehouse gem artwork

- `assets/gem-packs/Warehouse.png` (512px) is a polished 3D gem-vault illustration matching the Pile, Bag and Chest artwork. Farm's Roblox developer product `3737866047` is Warehouse of Gems: 30,000 Gems for 2,000 Robux, on sale with managed pricing disabled. The uploaded icon is In Review; Roblox may not show it until moderation completes. `CommerceConfig.Products.GemWarehouse.Id` is wired to the new ID. The Farm script sync reached Studio and the cloud draft was saved as place version 148; the tracked place was rebuilt too.

## 28 November 2026 - Warehouse art, can card colours, Emberforge

- Items stall can tiles, Pip's can cards and the can detail Buy button now use `UI.Affordability` like every other shop (neutral card, dimmed when unaffordable) instead of the bright green that hid the green Gem amounts.
- Emberforge Can is now 4×, 2 minutes, 30 uses, a deliberate exception to the rising-multiplier rule; `tests/CanStats.luau` skips it when comparing neighbours.

## 28 November 2026 - Pip's two cans, can ladder, Gem warehouse, coin colours, floor coins

- Pip (`MerchantsService`, `Merchants.client`) now sells two watering cans, the same for every player and every server: `Catalog.PedlarOffer(hour,order)` seeds from the hour. One is traded for a stack of one crop or fruit (any crop, so it may be one the player cannot grow yet) and is always one of the first five cans (counts 5, 8, 10, 12, 15 by can); the other is any of the ten cans at half the Gem price. Pip visits for 30 minutes at the start of every hour (`CommerceConfig.Pedlar`). The server only accepts the offered half-price can.
- Can ladder (`Config.lua`): 1.5×/10 uses/1 min, 1.6×/25/2 min, then up to 10×/50/10 min on the Aurora can; multipliers never fall, nothing above 50 uses or 10 minutes, and total effect (uses × (multiplier − 1) × duration) rises every can. `tests/CanStats.luau` checks it. The seasonal Christmas can (30 uses, 3×, 5 min) was left alone.
- Coin colours: `UI.GoldText` only knew k/m/b/t, so amounts like 1no lost their suffix colour. It now covers q, qi, sx, sp, oc, no and dc.
- Gem warehouse: `GemWarehouse` (30,000 Gems, 2,000 Robux) is in `CommerceConfig` and listed last in the Gems view, with its own building artwork in `UI.Preview`. At this point the card said "Coming soon" until the Roblox product existed. Product `3737866047` was created on 30 November 2026; its icon moderation is pending.
- Floor coins are worth 1 (`FarmCoinScale=1`; it was 10).

## 28 November 2026 - Farm tutorial checklist and welcome card

- The Farm tutorial now uses Mining Valley's top-left checklist. The shared client (`src/core/Checklist.client.lua`) reads `Config.ChecklistSteps` when a game defines them (Farm's are in `src/Config.lua`, in the order of `FarmTutorial`'s steps) and otherwise Mining's list; the old centre-top tip text in `FarmPlay.client.lua` is gone, the trail on the ground stays. `FarmService.setState` publishes `ChecklistStep`, `ChecklistCount` and `ChecklistCompletedStep` (set before the step so the client shows the finished step).
- New step: after harvesting four wheat the player plants four of the eight again (`Tutorial.Replant`), then sells the four left over. Replanted wheat is not a harvest round, so harvesting it does not skip the sale. Steps are now Buy 1 … HarvestFour 7, Replant 8, Sell 9, Complete 10, with `TutorialVersion` 3; version 2 saves move Sell and Complete up by one in `Tutorial.Restore`.
- First-join welcome card: `src/FarmWelcome.client.lua` shows "WELCOME TO FARM THE LAND / Complete the tutorial to get started." once (`data.WelcomeSeen`, request `FarmWelcomeSeen`), only while the tutorial is at its first step.
- The finish card shows the new message (keep growing, grains replant but tree and bush fruit cannot, watering cans speed crops, good luck) on a taller card. Not seen in Studio: check the checklist position on phone beside the Farm HUD, and the finish card text fit.

## 28 November 2026 - Farm view admin button

- Admin panel button "Farm view" (`FarmView` Debug action, Farm only) calls `Farms.FarmView` in `FarmService`. It builds real plots for every crop north of the farms (z -560 to -640, ground to -680, inside the old map bounds) and plants each crop fresh (just planted: full grow and ripen timers) in its own bed, then teleports the admin there facing north. Planting, watering, harvesting and replanting use the normal farm code. Pressing the button again clears the view's crops and plants everything fresh again.
- Rows from south to north: grains (1 tile each), bushes (3×3 tile beds, planted as 2×2), trees (4×4 tile beds; the Eclipse Tree fills its bed). A gap tile separates beds and rows. Signs show each name and buy price. Order comes from `Catalog.Order`, so new crops appear automatically; a crop with a bigger `Footprint` widens its bed and row.
- How it works: `src/FarmViewLayout.lua` (shared, pure) lays out the beds and `Layout.Register(Plots,Catalog)` adds them to `Plots` as admin tiles (`Plots.AdminTiles`, ids from 100001, rows from 101, reached through `Plots.Tiles` by a metatable so `#Plots.Tiles`, the unlock order and the baked farms are unchanged). The server (`FarmService`) and client (`FarmPlay.client`) both register the layout at start. `src/FarmView.lua` builds the shared ground and signs once and the plot parts in the admin's own farm folder; `FarmView.Release` removes them when the farm is released. An admin owns the plots only while `data.AdminFarm` is set; it is cleared on load, so view crops and drops are never restored in a later session. Only one admin can use the view at a time.
- Candy crops are not included (they are not in the stalls). Not seen in Studio: check that crops water and harvest on the view's plots, the signs, and the 790-stud width.

## 28 November 2026 - Chests, candy bundles, rebirth shop tiers and Shops page

- Removed the Farm coin pouch and coin crate. Small and large coin chests use `Catalog.ChestCoins`, based on current-rebirth earnings only. Current wallet and crop holdings do not affect the reward. Server (`CommerceService`) and card display (`PurchaseOffers.client`) share the formula. Gem prices (500 / 2,000) are unchanged.
- Candy cane Gem bundles now give 100 / 1,000 / 10,000 canes at the old Gem prices (10 / 100 / 1000), so canes cost 10× more Gems each. Change `Config.FarmCandyGemOffers` prices if that was not intended.
- Rebirth shop rank costs double per crop within each category from the first crop (`Catalog.TierCost`, replacing the price^0.2 curve).
- Rebirth shop "Global" is now "Shops": Sell stall bonus (existing `GlobalSaleRank`) and new Buy stall bonus (`BuyStallRank`, `Farm.BuyBuyStall`, `FarmBuyStall` request). Both +0.5% per rank up to +100%. Buy bonus is buying power, so seeds cost 200/(200+rank): half price at the maximum, because a literal 100% discount would make seeds free.

## 28 November 2026 - Eclipse Tree

- New apex crop `EclipseTree` (src/core/FarmCatalog.lua, `Apex` flag): a 4×4 sapling at the end of the tree list, priced 5,000× Dragon Amaranth (2e29, below the 1e33 Farm wallet limit), 8 fruit × 25 harvests, lifetime sales 3× price, grow 5400 s, ripen 1150 s. It is skipped by the tree ladder and priced from `Catalog.Pacing.Apex`.
- Art in `WoodyCropModel`: about 26 studs tall, reaching 15 studs from the trunk, seven-lobed violet-teal crown, buttress roots, two tilted rings of 28 glowing beads, ten drifting diamonds, gold sparkles and ten golden glowing fruit (Neon gold orb, pale corona, amber band, flares, white sparks). No lights are used, to keep many plots cheap on mobile. Not seen in Studio yet; check the crown against the 32-stud plot and the farm terraces.
- Tests: `tests/CropModels.luau` (size, fruit attachment, glow) and `tests/FarmRules.luau` (price, best per-plot earner, hours model).

## 28 November 2026 - Exponential late ladders, four new crops, tiered rebirth costs

- Four new endgame crops: Moonberry and Emberberry bushes, Crystal Pear and Dragon Fruit trees (`Catalog`, `WoodyCropModel` profiles with glowing fruit forms `moon`, `ember`, `crystal`, `dragon` and Neon sparkle flecks). The art is untested in Studio; check them next to Opal Sorghum and Dragon Amaranth.
- `Catalog.Pacing` ladders now grow exponentially (`Ratio` rising to `EndRatio` or `EndPrice`): grains ×7 to ×5,000, bushes ×5.5 to ×286, trees ×3.5 to ×85; the bush and tree ends are solved so the last crops interleave with the last grain. The old Crimson Spelt/Opal Sorghum/Dragon Amaranth hand-set prices are gone; every price above Teff, Blackcurrant and Apricot comes from the ladders. Top price is 4e25.
- Rebirth shop costs scale with the crop: `Catalog.BonusCost(rank,kind,crop)` multiplies by `Catalog.TierCost(crop)` = (price/1e5)^0.2 above 100,000. Callers in `FarmService`, `FarmShopView` and `Rebirth.client` pass the crop.
- Wallet limit: new `Config.CashMax`/`CreditMax` (BaseConfig 1e12/1e15, Farm 1e33) replace hard-coded 1e12/1e15 in `CommerceService`, `ProfileCodec`, `Economy`. Before this a Farm player holding over 1 trillion was cut to 1 trillion on rejoin, so late crops could not be bought. Tokens cap 1e15; the wealth leaderboard clamps to 1e15. `NumberFormat` gained qi/sx/sp/oc/no/dc.
- Not verified here: Studio visuals of the four new plants, mobile layout of the longer cost strings, and a live balance playtest. The hours table in ECONOMY.md is a model (60 tiles, best earlier crop funds the next), not a playtest.

## 28 November 2026 - Crop pacing and price ranks

`Catalog.Pacing` (src/core/FarmCatalog.lua) reprices everything above Apricot, Blackcurrant and Teff: separate ×7/×5.5/×3.5 ladders for grains, bushes and trees so they leapfrog, falling sale returns, and top prices of about 154T. Sale price ranks are now +50% to rank 20 and +500% to rank 38 (`Catalog.PricePercent`, `PriceMaxRank`), 101× in total; saved ranks above 38 are clamped in Farms.Bind. FarmRules now asserts the staggering, the early/late time-to-afford bounds and the rank maths. Balance is from a model (60 tiles, best earlier crop pays for the next), not playtesting. FarmCatalog sits in core, so push the change with `./tools/Core.ps1 Push`.

## 28 November 2026 - Shared roblox-core subtree

`src/core` is now a git subtree of `git@github.com:BaukJ/roblox-core.git` (main) and is byte-identical in Mining Valley and Farm the Land; `./tools/Core.ps1 Check` verifies it against the remote, `Pull` and `Push` sync it. Core was reconciled by taking Farm's version, whose Farm behaviour is switched by `Config.FarmMode` and is inert in Mining, then confirming every Mining test script gives the same result as before (RunCore, Miners, ProgressReset, Residents and SharedBin already failed in both games). FarmCatalog, WateringCanModel, CandyCaneModel, GrainModel, WoodyCropModel and SnowballModel moved into core because core requires them. `core.manifest.json` lists core's Shared modules and `tools/ScriptLayout.ps1` reads it. Mining's baked-world hash for SharedBinWorld was refreshed because core's bin builder gained an optional scale; a Lune comparison at scale 1 matched the old geometry to 5e-6, but a Studio rebake is still the authoritative check. Remaining cleanup is in `src/core/README.md`: moving the game-provided modules and the `FarmMode` branches behind hooks.

## 28 November 2026 - Watering can grip, pour and field effects

WateringCanModel.Grip(scale,tilt) now converts the handle-bar point from can space into the Handle part's frame (the Handle is turned a quarter turn about Z), so the bar sits in the palm instead of floating about a stud away. tilt is in radians and dips the spout about the hand; the old boolean pouring pose turned the can about 127° too far. Verified by a Lune check: the grip point maps to the hand origin and the spout points forward (-Z), dipping 54° at tilt .95. Not yet checked in Studio: whether the hand's grip axes match that convention.

FarmService.Water eases the tilt in, holds and eases out (0.22 s, 0.65 s, 0.3 s); PourUntil now lasts that whole 1.17 s. The client water effect in FarmHarvest.client.lua fires droplets along the rose's own direction under gravity, ripples where they land, and gives every can except the first two a shimmer at the spout. Neon droplets for Emberforge, Sunspire, Stormcoil and Aurora; Aurora droplets run through the rainbow.

FarmMarket.WetPlot no longer draws the blue neon square. Field effects live in the new server module FarmWaterGround, chosen by each can's GroundEffect: Damp (Watering Can, just darker patches), Droplets (Large, pools and beads), Snow, Bloom, Crystal, Lotus, Forge, Mist, Sun, Coil and Aurora (rainbow arches). Particles, lights and beams render on each client, with 7-28 parts per tile. There is no separate rainbow can; Aurora is the rainbow one.

Checked: all sources compile, tests/FarmRules.luau and BakedFarmMarket pass, and a Lune run built every effect with valid properties. The effects have not been looked at in Studio, and FarmTheLand.rbxlx has not been rebuilt.

## 28 November 2026 - Gold equipped-item border

The active shortcut in the custom toolbelt is now identified by a thin gold border instead of the short top bar. `tests/RunFarm.ps1` passed and the place was rebuilt. Studio source sync verified the `EquippedMarker` gold `UIStroke`; Play preview showed the full inset perimeter on the first and last slots. The cosmetic preview stock was local to Studio and discarded on Stop.

## 28 November 2026 - Christmas Gem Tree and Gem currency shops

Jingles' offers include the 100,000-candy-cane Christmas Gem Tree (10× the Candy Cane Forest). It occupies a 4×4 plot footprint, grows for one hour, then produces 20 Gems every five minutes for 50 harvests. The custom evergreen is about 25 studs tall, broad, tiered, snow-capped and gem-decorated. Gems and candy-cane harvest balances save immediately. The candy balance opens the Gem exchange year-round (1k/10 Gems, 10k/100, 100k/1k); the coin balance opens the 500/2,000 Gem chest offers.

JinglesService now creates a small elf beside the Items stall if the authored model is absent, so a rebuilt place still has a seasonal seller. Authored Jingles models take precedence. `tests/RunFarm.ps1` passed, including crop/footprint/catalog checks and the new giant tree geometry smoke check. `Build.ps1` rebuilt the place. The Studio Rojo project was regenerated with the new tree and seasonal modules, then the stale Farm server was restarted and reconnected to the correct Farm the Land place (`120676807868782`); port `34872` is Mining Valley and Farm uses `34873`. Studio Edit confirmed the tree, snow, candy-cane and Jingles modules plus the toolbar source. A fresh Play session now opens without the previous missing-module startup errors. The large tree's in-game appearance and shop interactions still need a visual check. No save or publication was made.

## 26 November 2026 - Jingles the Elf, candy crops and growing fruit

JinglesService finds the hand-placed elf at server start. It takes a Workspace Model named Jingles, or tagged with a Jingles attribute, and otherwise falls back to a model whose name contains the word "elf". It anchors him and adds a Chat prompt. Off-season he moves to ServerStorage; he follows the ReplicatedStorage.Mining.SnowSeason attribute. The first chat grants one candy cane and sets the saved JinglesMet flag. Buy opens the Shop client's Jingles mode, which stays open within Config.JinglesRange (14 studs). Offers live in Config.JinglesOffers and are bought through ShopRequest "JinglesBuy". The server checks the season, range, candy-cane balance and a free Bag space.

Candy crops are in FarmCatalog.Order.Candy and have Candy=true and Price 0. Farms.Buy and Farms.Bonus reject them; farmer assignment supports Candy crops except the Gem Tree. Farmer yields credit candy crops' normal currency, and Candy-cane seed grains deplete after their single harvest instead of replanting. Player harvest adds to the saved CandyCanes attribute (shown in the HUD under the coins) instead of Bag produce, and forest-sized harvests save at once. CandyCaneModel builds the canes, the snowy bush, the seven-cane forest (solid canes), the sweet and the icons. Candy harvests topple their canes on the client. The Christmas Watering Can (3× for 300 s, 30 uses) is listed in FarmWateringBagOrder but not FarmWateringOrder, so it never appears at the Items stall. It pours snowballs and leaves a Snow ground effect. Super-boosts are a SuperBoosts Bag supply (SuperBoostTool). Eating one sets SuperBoostUntil, and Progression.TravelMultiplier doubles walk and run speed until then.

FarmGrowth no longer fades fruit in. It records every Fruit part at full size and scales it about its FruitPivot attribute (fruit centre, stalk top or cane foot) from 3% to 100% over the ripen time. Tree trunks are now collidable. Ground snow cells that find no streamed ground retry with a backoff, and the ground snow waits for the character. That fixes the empty spawn area on first join.

RunFarm passed (farm rules including the new candy checks, compilation of all source, farm bake). RunCore still fails only in inherited mining-mode suites: energy precision, live debug CompleteTutorial, temple item upgrade, XP toolbelt save, the death-chest harness and the Gems pouch price. None of them reach the changed code. The place was rebuilt and the Rojo project regenerated. Not checked in Studio: the elf discovery on the real model, dialogue and shop layout on desktop and phone, candy art, topple and fruit growth visuals, the snowy can effect and the boost speed. The tracked place does not contain the elf, so export it to assets before relying on rebuilt places. No publication or push.

## 26 November 2026 - Winter snow

Snowfall.client speckles open ground near each player's camera with static snow balls. 8-stud cells within 100 studs hold 10 balls each at fixed, seeded positions, about 4,900 balls at once, reused as the player moves. They settle only on fixed, anchored, collidable, near-level surfaces, and skip crops and players. Light snowfall (20 flakes a second within 90 studs) rests 10 seconds, then fades over 3 seconds, with a 2,000-flake cap. It stops under cover. SnowCover (server) lays thin Snow-material slabs on the open upward faces of block parts in MiningValley, plus small drifts on meshes, unions and wedges. It skips ground, farmland, crops, characters and windmill rotors. Both follow SnowSeason, 25 November to 2 February UTC, using the admin date offset; the server publishes ReplicatedStorage.Mining.SnowSeason. Christmas.client no longer owns snow.

The SnowSeason date rule passed a Lune check. A stubbed Luau harness checked ground-ball counts, reuse while walking 400 studs and back, and season-off clearing. All new scripts compile, the place was rebuilt and the Rojo project regenerated. RunCore stops at an energy precision assertion in files these changes do not touch. Not yet checked in Studio: cover placement, the box-collision fallback for meshes, ground-ball look or phone performance. No publication or push.

## 26 November 2026 - Farmers pad

The Farmers booking window now opens its shop from a brown ground pad directly in front of the window, like the other stalls; the Talk prompt is gone and the doorway has no pad. FarmMarket.AddShopPads creates the pad (and removes the old prompt from baked maps), and Shop.client treats FarmersShopPad like the other pads. The place was rebuilt and RunFarm passed. Not checked in Studio or on a phone; no publication or push.

## 25 November 2026 - Farm landmarks

Farm the Land now has two opposing windmills and two opposing pairs of corn silos, sourced from the three Studio models. The baked landmarks contain no Toolbox scripts, sounds or welds. FarmWindmills turns the anchored, noncolliding rotors on each client.

RunFarm, the main build and Rojo sourcemap passed. The open Farm the Land Edit scene received the same layout and animation source. Studio checked 54 foundation rays, no plot or market overlap, and both rotors turning about fixed axles. The review camera and rotor poses were restored. The original Studio models are backed up in ServerStorage with their script disabled. Studio saved the pre-change Roblox draft when downloading the source copy. No publication or fresh Play test.

## 28 November 2026 - Clipped equipped-item outline

Replaced the shortcut tile's outer UIStroke with a thin gold stroke on a 2-pixel inset frame. This keeps the top edge and the first/last scrolling-tile sides visible. The tracked place build passed. `tests/RunCore.ps1` passed its progression, save, energy, shop and source-compilation sections, then stopped at the existing death-chest harness failure (`.tools/DeathChestTests.lua:551`, nil `ReplicatedStorage`). Studio visual review covered Farm the Land's first and last slots; Mining Valley's matching source is backported, but a Mining Valley Studio session was not open for its own visual review. No save or publication.

## 28 November 2026 - Auto-equip purchased pickaxes

Successful pickaxe purchases equip the bought tier immediately when another tier is active; buying a tier already in use preserves the current equipment. Added transaction assertions for both cases.

RunCore, including assertions that a new tier equips and an already-equipped matching tier stays active, and Luau compilation passed. The tracked place was rebuilt. Studio visual review was not performed. No Studio sync, draft save, publication or push.

## 28 November 2026 - Sell 25 Clay before Run

The starter route now orders Mine25 Clay, Sell25 Clay, Buy Run, and sit on a bench. A successful Run purchase during its checklist objective closes the Temple screen. Checklist save order version3 migrates old active steps6–8 back to Sell25 and auto-skips Run/bench already completed. Funnel event labels follow the new order.

RunCore, including tutorial ordering, Run close, analytics and checklist migration assertions, and Luau compilation passed. The tracked place was rebuilt. Studio visual review was not performed. No Studio sync, draft save, publication or push.

## 28 November 2026 - Close Temple after tutorial upgrade

Successful purchase of Continuous Mining during checklist step4 now returns a tutorial completion cue. The client closes the Temple screen and keeps the ordinary purchase confirmation; unsuccessful or later purchases do not trigger it.

RunCore, including the active Continuous Mining purchase assertion, and Luau compilation passed. The tracked place was rebuilt. Studio visual review was not performed. No Studio sync, draft save, publication or push.

## 28 November 2026 - Tutorial level and sale flow

Level2 now requires32 total XP; levels3+ retain their existing thresholds. With the Wooden checklist reward and Double XP, five Clay hits reach at most30 XP, so the first level-up waits until the sixth hit completes Mine6 Clay. The Sell All tutorial completion now returns a server cue that closes the entire Sell screen after the sale succeeds.

RunCore, including the normal and Double XP tutorial route plus the successful-sale cue, and Luau compilation passed. The tracked place was rebuilt. Studio visual review was not performed. No Studio sync, draft save, publication or push.

## 28 November 2026 - Leaderboard tip on first open

The server records the leaderboard introduction only after the popup opens, validating that the player is within 30 studs or using an eligible bench. Proximity alone no longer triggers it. Existing unacknowledged proximity-only triggers migrate back to pending; already acknowledged introductions stay seen.

RunCore, including first-open, proximity-only and profile migration assertions, and Luau compilation passed. The tracked place was rebuilt. Studio visual review was not performed. No Studio sync, draft save, publication or push.

## 28 November 2026 - Close pickaxe shop after tutorial purchase

The successful Wooden pickaxe purchase that completes the first checklist objective now sends a specific feedback cue; the client closes the Pickaxe shop and shows the normal purchase confirmation. Other purchases and failed attempts do not close the shop.

RunCore, including the purchase transaction assertion, and Luau compilation passed. The tracked place was rebuilt. The connected Studio sessions were for other projects, so no Studio sync or visual review was performed. No draft save, publication or push.

## 28 November 2026 - Welcome and crown feedback

The welcome card body is now only “Complete the tutorial for a special prize”; its title and death warning remain. Crown rank changes use the existing top-of-screen feedback notification, with the new rank's speed/energy bonus or a top-three loss message. The first-crown full-screen tutorial was removed. Updated the accepted design and source harness expectations.

RunCore, including the welcome/wealth harnesses and Luau compilation, passed. The tracked place was rebuilt. The connected Studio sessions were FarmTheLand Play and Paint War Edit, so no Studio sync or visual review was performed. No draft save, publication or push.

## 19 November 2026 - Larger Advent sign lettering

ChristmasWorld v15 gives the green sign by the tree a large date heading and three larger instruction lines on a fixed canvas. The place was rebuilt, Rojo synchronized the source, and the existing Studio Edit scene was refreshed. Both labels fit in the desktop preview, and BakedChristmas and Luau compilation passed. Phone readability remains unverified. No publication or push.

## 19 November 2026 - Santa gift date gate

Santa uses the active Christmas season's year and the server's effective calendar to unlock the Snow Pickaxe at midnight UTC on 25 December. The November opening and a date override back into the waiting period both keep the gift locked. January retains the December claim year.

RunCore, RunEventSchedule and RunHotChocolate passed. The place was rebuilt and the Rojo mapping regenerated. Studio was in an existing Play session, so Edit synchronization and a native claim were left unverified. No profile changes, publication or push.

## 19 November 2026 - Simpler backing for the valley theme

Restored the original lead envelope and replaced the short accompaniment figures with low bass and harmony that start once per bar. Christmas Valley adds a quiet held fifth and keeps its brighter filtering.

RunMusic and Luau compilation passed. Rebuilt the place and verified the synchronized scripts in the existing Studio Edit session. The in-game mix still needs a listening check. No publication or push.

## 19 November 2026 - Lodge sign and item sounds

ChristmasWorld v14 removes the sign above Holly Lodge's entrance, including in older Studio drafts. Confirmed drink and food uses play timed sip/swallow or bite/chew cues. Village teleport orb effects play a whoosh and chime at departure and arrival. The cues use bundled Roblox samples.

RunCore, RunMusic, BakedChristmas and Luau compilation passed. The place was rebuilt and the open Studio scene refreshed. Studio Edit verified the sign was gone and all seven sound layers loaded and played. End-to-end in-game sound timing and mix remain unverified. No publication or push.

## 19 November 2026 - Fuller theme and Christmas music

The existing melody keeps its tempo and phrasing. Longer bass and harmony notes and a quiet inner voice carry the arrangement between phrases. Christmas Valley brings in bright offbeat bells through the existing synchronized crossfade. The graveyard retains a sparser backing.

RunMusic and Luau compilation passed. The rebuilt place matches the saved source for both music scripts, and all other XML matches the previous build. The existing Studio Edit session verified both synchronized scripts. Audible balance and the Christmas transition in Client Play remain unverified. No publication or push.

## 19 November 2026 - Seven walking Christmas elves

ChristmasWorld v13 adds a seventh elf and gives all seven separate loops along the trail, around the tree and in front of Holly Lodge. The client animates turns and strides using synchronized time, and the server moves each elf's snowball target on the same route. A hit still causes a startled hop before the elf continues walking.

RunCore, BakedChristmas, RunSnowballs and source compilation passed. The place was rebuilt and the existing Studio scene refreshed. Native Edit checks passed 28 body sweeps, 588 floor samples and an animated elf preview. The preview cleared. A full multi-client Play session and physical-phone performance remain unverified. No publication or push.

## 10 November 2026 - Tier strength, yields and equipment info

## 19 November 2026 - Mrs. Claus and hot chocolate

Holly Lodge has a cocoa counter and Mrs. Claus. Her walk-up dialogue offers one cup for five carried snowballs. The server checks season, sight, range, stock and the offer again under the profile lock. Cups take one Bag space and preserve partial sips in saves, lost bags and shared bins. Each cup has two sips of up to 50 energy and uses the equipped Drink action with a custom ceramic mug and sip pose.

RunCore, RunSharedBin, RunSnowballs and RunHotChocolate passed. The canonical place was rebuilt and existing Studio received the Rojo sources and version 12 lodge refresh. Studio Edit verified 264 floor and headroom samples, sight from the counter approach, the character and compact 380-pixel offer, native mug welds and isolated 50-energy sips. The camera was restored and the review overlay removed. Live avatar drinking, an end-to-end player trade and physical touch remain unverified. No publication or push.


The 21 ore tiers use strength5–105; all22 progression pickaxes and22 heads use5–110. Rules.Yield owns the requested deterministic diminishing-returns formula. Clay yields1/1/2 at tiers1/2/3 and14 at22. Snow remains an Iron equivalent; Mud remains a tier1 test ore. Passage IDs/requirements retain their existing encoding and resolve to the matching pickaxe. Explicit EnergyCost, WearCost and XP preserve their old values; maximum durability remains byte-for-byte numerically equal to the baseline for every tool/head, preserving stack and partial wear.

Pickaxe info adds durability (current/max in Bag). Heads have info in the build preview and picker; fitted engine/frame determine active per-head mining interval. Bagged miners show a complete machine picture, fitted head name, strength, current/max durability, base/active speed, basket capacity and the same per-head yield table. Twin frames retain twice the output per engine cycle, represented as half the effective per-head interval.

RunCore passed, including462 exact tier pairs, transactions, saves and miner production. A baseline catalogue comparison passed all maximum-wear/energy/ore-wear/XP values. StudioMiningStats passed native actual-source portrait380×680, landscape380×450 and desktop780×450 text fitting and complete miner-picture checks, with desktop/compact visual review. Cosmetic fixtures removed; no grants, reset, purchase, real profile writes, push or publication. Full fresh-server mining and physical touch/device interaction remain unverified. Existing Play was stopped; Rojo synchronized the current sources into that same Edit session. Main place rebuilt from the current bake; an offline source-only refresh verified every Workspace/Lighting object unchanged. No Roblox draft save performed.

## 9 November 2026 - Warehouse shortcut entrance cliff

Trimmed 13 studs from the east end of the entrance shoulder cliff to clear the left side of the warehouse descent. The rebuilt place includes the trim, and older maps receive it on startup or through the existing `SyncStudioObjects.txt` command after Rojo sync. RunCore, BakedCliffs, and an offline before/after lane check passed. The rest of the baked workspace matched the previous build. Studio sync and walkthrough are with BaukMaster.

## 9 November 2026 - Valley passage floor joins

The active cloud-draft playtest was still using the old baked slopes, even after the local place had been rebuilt. The server now applies the passage upgrades to older main-valley geometry at startup, after the existing room migrations. The current Studio server preview was refreshed in place without restarting the client. Native floor raycasts measured the largest adjacent height change over 0.2 studs dropping from 3.50 to 0.07 on the Willow to Limestone shortcut and from 2.54 to 0.07 on Limestone to Old Zinc, with continuous floor support on both routes. The connected Studio Edit scene was subsequently refreshed with the synced source modules and saved to the Roblox draft. Edit-mode native raycasts measured 3.50 to 0.07 studs on the shortcut and 2.54 to 0.05 on Limestone to Old Zinc, with zero gaps. Studio confirmed the draft save.

Copper Cart to Limestone, the Willow to Limestone shortcut, and Limestone to Old Zinc received the same floor trim at both ends. PassageFloors clips just the room flooring within the mouths and keeps the existing stone landings and ramp grades. RunCore, BakedCliffs, repeat safety, non-floor preservation and 25,172 offline floor samples passed. The main place and Rojo project were rebuilt for BaukMaster's Studio walkthrough.

Follow-up at the Willow exit to Copper Cart Hollow: the grassy floor now ends 1.5 studs inside the passage mouth, overlapping the stone landing on the room side. FirstRoom v10 clips only the Road1 mouth and rebuilds the existing ground wedges without reapplying the deposit or wall migration. The repeat bake, RunCore and 6,466 baked floor samples passed. The rebuilt local place is ready for BaukMaster's Studio walkthrough.

All 13 passage approaches now meet the room floors on level landings and descend past the floor rims. The worn track is cosmetic. The Road5 side channel follows the new grade. Route markers, rockfalls and miner pad positions are retained.

RunCore, BakedCliffs, and an offline floor sample across all 13 baked lanes passed. Willow to Copper Cart's largest sampled height change fell from 0.78 to 0.03 studs over a 0.2-stud interval. BakedRoomScenery still stops at its existing noncolliding-landmark assertion on both builds. The main place was rebuilt and the Rojo project regenerated. BaukMaster is doing the Studio visual, walking and cart checks in the rebuilt place.

## 9 November 2026 - Admin God and shop upgrades

The gold God button is first. It combines the existing admin grants with max bag and warehouse upgrades, ten torches and minecart ownership. Existing carts keep their location and cargo fields. Max item upgrades also maxes an owned second bag. Max warehouse upgrades includes ore drop-off. Roblox still verifies paid passes.

RunCore passed in PowerShell 7, and the tracked place was rebuilt. The Rojo mapping was regenerated. Studio was in an active minecart playtest, which was left open. Edit-mode synchronization and native desktop and touch layout checks remain pending.

## 9 November 2026 - Minecart physics

Step assist now detects rises up to 0.9 studs, with extra drive force for the taller steps and more clearance under the chassis. RunCore and the rebuilt place passed. The upper end of the step range still needs Studio testing.

Steering now uses a higher yaw rate, with enough avatar follow speed to stay at the handle. Four rounded contacts and a short drive boost help the cart climb low steps. When a held turn stalls, corner probes find the wall and the planar drive briefly nudges away. RunCore and the rebuilt place passed. Studio checks remain with BaukMaster. Try a turn starting flush against a wall and cross track and slope joins from both directions.

The owner simulates a server-created cart chassis while pushing. Native collisions stop the chassis, which turns around its centre and pitches with the slope. The upright avatar follows the rear handle using native walking. The server validates movement before using the pose for saving or cargo. Walls and slopes keep the player attached. Use the jump control or the touch Let go button to release.

RunCore and the main build passed. Studio validation remains with BaukMaster. Check a push and turn into a quarry wall, reverse away while attached, stop on a slope in both directions and try the touch prompt and release. The server transaction fixture still covers walk-up loading in a fresh preview.

## 9 November 2026 - Main-road rockfall appearance

Main-road rockfalls show solid boulders with a hidden personal barrier behind them. Clearing a rockfall disables that barrier for the player. Shortcut walls and seasonal blockers use visible collision. RunCore, the rebuilt place, and offline passage clear and relock checks passed. Studio visual testing remains with BaukMaster.

## 9 November 2026 - World collision

Extended visible scenery collision from Willow Clay Quarry to the village, all eleven rooms and both seasonal areas. Removed 946 remaining invisible boundary and rock parts, including the forest edge. Visible seasonal and personal passage geometry now supplies the block. All seven village terrace sections rose from 7 to 10.5 studs with their bases and openings preserved. Flowers, foliage and cosmetic overlays remain pass-through. Native bench seats and interaction anchors are retained.

RunCore, the seasonal schedule, baked cliff/entrance/rockfall checks, and an offline comparison against the previous place passed. The comparison preserved camera and part transforms except for the intended wall height change. Reopen MiningValley-Shop.rbxlx for Studio testing, which remains with BaukMaster.

## 9 November 2026 - Starter checklist funnel

Onboarding keeps its first four step names and numbers and adds ten checkpoints based on the server-owned starter checklist. The final event requires mining and selling 50 Copper. The Clay and Copper pairs each count as one checkpoint because players can finish the mining and selling objectives in either order. Returning tracked players report completed objectives from their saved checklist. See docs/ANALYTICS.md for cohort and publication details.

RunOnboarding, RunCore and the main build passed. The Rojo mapping was regenerated. Studio was in an existing Play test, so synchronization in Edit and live analytics ingestion remain unverified. The rebuilt place contains unrelated in-progress changes and stays outside the source commit.

## 9 November 2026 - Copper Cart Hollow deposits

Copper and Limestone exchange the two outdoor sites. Copper_1 follows its existing deposit and drill contact. CopperOutcrop2_4 is a manual deposit to the left of Copper_1 as seen from the quarry floor. Tutorial streaming follows the moved Copper deposit.

The main place was rebuilt from the pre-change current bake. Studio Edit confirmed the two copper signs and the slot placement, 78 room/cave floor rays, both passage lanes, 24 outdoor approach sweeps and all 45 outdoor veins visible. Baked checks confirmed the swap, stable pad IDs and unchanged cave/rail geometry. The rebuilt assets also contain unrelated in-progress work and stay outside the source commit. Local build and Studio Edit only.

## 9 November 2026 - Willow-side clay

The manual copper face nearest the willow is clay, with matching veins and sign. FirstRoom v9 applies the conversion before deposit stock initializes, including in older place drafts. The first room has three clay faces, one copper face and one coal face.

RunCore and the main bake passed. In Studio Edit, Rojo supplied FirstRoom v9, the conversion was applied, and 15 floor/approach samples passed. The deposit was visually reviewed on desktop. No live mining or publication. The rebuilt place and editable-world assets also contain unrelated in-progress work and stay outside the source commit.

## 8 November 2026 - Fit notification ovals to text

Ordinary and red warning notes measure their own text, retain12pixel side padding and centre independently. Long messages wrap within600pixels or the viewport minus24pixels. Font/viewport/message changes recalculate width; warning spacing follows ordinary note height.

Client Luau compilation, main rebuild and diff checks passed. Cosmetic-only; RunCore not rerun. Rojo mapping regenerated; existing connection and native desktop/mobile appearance remain unverified because Windows is still locked. No publication/push. Unrelated edits preserved and excluded, including rebuilt main place.

## 8 November 2026 - Separate red warning notifications

Shop has an independent opaque red warning banner for bag/warehouse full and purchase coin/ore shortages. Full transitions are observed client-side; server deposit results also report already-full/reaches-full warehouse attempts. Automatic drop-off limits repeated notices to entry or positive transfers. Ore notes continue accumulating independently.

RunCore (including new actual Economy shortage/full/retry/withdrawal/conservation checks), main build and diff checks passed. Existing Rojo server is listening and mapping regenerated, but Windows is locked: plugin synchronization and desktop/mobile native visual/touch checks remain unverified. No publication/push/profile reset. Pre-existing unrelated edits preserved; generated main place includes them and stays outside source commit.

## 8 November 2026 - Steady deposit hit shake

MiningEffects now uses a small slower in-plane translation with no rotation/depth movement. Shake copies preserve source CastShadow and SurfaceAppearance instead of removing/changing their lighting. Depletion still follows actual ore size/transparency; original colliders stay fixed. Client module synchronized into existing EDIT Studio and main place rebuilt.

Source/native fixture compilation, build and diff checks passed. Isolated EDIT native check used the actual Clay wall and15 nested veins with test-only exports from a fresh copy of the current effect: four hits, unchanged size/color/material/transparency/shadows/orientation, movement below0.07studs, fixed originals and restoration passed. Repeated desktop gallery reviewed; camera/art/module restored/removed. No new Client Play/phone/touch or real reward-mining check. Cosmetic-only change; RunCore not rerun. No profile/reset/publication/push. Unrelated changes and generated main place preserved outside the source commit.

## 8 November 2026 - Protect triggered popups and clarify first miner placement

Removed outside-click/touch dismissals from tutorial messages/completion, level-up/access notices, daily screen/reward celebrations and lost-bag receipts. Christmas gift already uses its own close button. Ordinary menus retain outside-click dismissal; later level-up seven-second expiry remains. Existing server MinerBuilt completion/saved-seen flag drives revised bag/floor-slot/shop-side help, prioritized over pending workshop tips.

RunCore including extended actual Welcome state/first-miner/once-only acknowledgement checks and main build passed. Sources synchronized directly into the existing EDIT Studio session after Rojo disconnected; SyncStudio.cmd restarted the server. Native isolated actual Welcome source with synthetic player passed text fitting in short-screen layout, real outside mouse click ignored and Got it sent exactly the expected synthetic acknowledgement. Review GUI/modules removed; no real purchase/grants/profile/reset/publication/push. Phone viewport state harness passed; no new device-emulator/touch or live purchase test. Pre-existing unrelated edits preserved and excluded, including generated place/assets.

## 8 November 2026 - Individual purchase shortages and warehouse footer

Shop/miner/upgrade/pedlar costs highlight each missing resource independently; shared gold binding preserves explicit shortage spans, including cash-only offers. Warehouse retains a fixed green44px Deposit all footer. Source synchronized into the existing EDIT Studio session; Rojo connection observed, mapping regenerated and main place rebuilt. RunCore and native isolated cosmetic requirement/cash-only/frame/ore and warehouse footer checks passed. Native380px-wide compact layout visually reviewed. No actual touch/live purchase/deposit transaction or full device-emulator run; no profiles/reset/publication/push. Cosmetic CoreGui review removed. Existing unrelated edits preserved and excluded from this source commit, including generated place/assets containing them.

## 8 November 2026 - Random ore order and first-room working faces

Shared deposit accounting now chooses first/next stocked blocks randomly on the server, retaining a partly mined current block and all300-ore/five-minute rules. FirstRoom v8 gives the old coal site clay/Clay_2, the old copper site coal/Coal_1, the original ClayWall one Clay_1 spot, and the other two old clay sites copper without pads. Wall and saved pad IDs remain stable; Copper_1 remains in room2. Coal is1.5studs lower/3studs recessed, with a shallow continuous sloping pocket. Opened physical cliff/portal shoulders and cleared decorative skins expose every ore block. Tutorial fallback and residents follow their matching relocated faces.

RunCore including randomized selection/cross-block/stock conservation and all36 actual15-vein faces passed. BakedFirstRoom repeat/IDs/coal offset and25,040 outside geometry signatures passed. Resident models/routines passed5,137 samples. Native EDIT checks passed357 coal floor/slope rays,75 near-face body sweeps, three miner pad supports and75 visible ore centres, including nonqueryable decorative art. Coal and relocated clay visuals reviewed on desktop. Existing Studio window recovered after a stale app listing; no second session opened. Source synchronized through Rojo, edit geometry refreshed and main place/assets rebuilt from the current pre-change map. No new Play walking/cart, mobile/touch or physical-phone test, profile grants/reset/save, publication or push. Review camera restored. Existing unrelated changes preserved; generated output includes them and remains outside source commits.

## 8 November 2026 - Bind depletion graphics to actual nested ore art

Fixed the graphics failure: real baked veins live under MiningValley.Scenery, while the original resolver searched only direct wall siblings. DepositVisuals now finds both runtime siblings and nested Scenery veins; MiningEffects uses that same resolver. Deposits.client handles descendant streaming/removal rather than only top-level map changes. Shared stock/timers/rewards are unchanged.

RunCore and new BakedDepositVisuals passed: all36 actual walls resolve15 unique veins apiece (the old lookup found zero). StudioDeposits now clones the actual Clay wall/veins into a nested Scenery fixture, checks shrinking/disappearance/independent return/fixed collision and all16 shake pieces. Native checks and desktop/phone landscape visual review passed; no fresh portrait result for this fix. Source synced through existing Rojo, main place rebuilt; preview stopped/discarded and EDIT fixture removed. No real reward mining, physical-phone/touch or live multi-client test; no grants/profile writes/reset/publication/push. Existing unrelated work preserved; rebuilt place remains outside source commit.

## 8 November 2026 - Shared manual deposit depletion

User selected300 total:15 visible blocks of20 ores, shared by all players in a server. DepositRules/DepositService maintain independent300second respawns starting only when each block empties. Hits span block boundaries; actual inventory/XP receipts cap at bag space and total stock. Empty deposits return the requested message with no energy/wear/XP charge. Miners remain on their existing unlimited path; Auto-mine skips empty manual deposits. State is temporary per server, independent of player profiles/reset/calendar overrides. Only small count attributes replicate; client tweens shrink/regrow veins and shake clones follow their live sizes/transparency. Colliders and world/save IDs stay fixed.

RunCore (including actual MiningService last-stock/empty cases, service contention/replication/lifecycle, exact staggered five-minute deadlines and10,000 conservation steps), source/native fixture compilation, main build and diff checks passed. Rojo synchronized all new modules/client into the existing Studio session. Native cosmetic-only Client Play checks passed shrink/disappearance/independent regrowth/fixed collider/impact compatibility on desktop1094×456 and phone landscape749×381; desktop and phone portrait/landscape visuals reviewed. No real reward mining, live multi-client contention, full five-minute wall-clock wait or physical-phone/touch transaction test. Temporary preview stopped/discarded and EDIT DepositReview removed. No grants/reset/profile writes, publication or push. Existing unrelated changes preserved; rebuilt main place includes them and remains outside the source commit.

## 8 November 2026 - Slightly wider ore fragment bounce

Ore fragments launch a little further out/up (outward5–8, upward6–9studs/second) and retain68% of tangential velocity with42% normal rebound after impact, instead of damping every direction to32%. This gives a short visible hop/spread during repeated mining. Counts, lifetime, two-impact settling and client-only/noncolliding scope are unchanged.

Luau compilation, main build and diff checks passed; existing Rojo mapping retained. No new native visual/touch or physical-phone run for this tuning adjustment. No gameplay changes; RunCore not rerun. No publication/push. Existing unrelated work preserved and generated main place remains outside the source commit.

## 8 November 2026 - Owner-local mining impact effects

Confirmed ore hits now tumble exactly one colored fragment per actual awarded ore (including nearly-full bags), with brief face/vein shake, dust, existing impact and one quiet randomized landing rattle. Local anchored animation/raycast bounces leave all real geometry/collisions, rewards, timing, wear, energy and saves unchanged. Existing private Hit receipt carries wall/count; no extra server simulation or messages. Effects fade after1.65seconds and the active-only Heartbeat disconnects. No camera shake/new popup.

RunCore (including exact capacity-limited receipts), full source compilation, build and diff checks passed. Existing Rojo session synchronized new module/client and server receipt source; main place rebuilt. Disposable native client checks passed1/10/11 counts, all15 veins plus face, unchanged collider, restoration, invalid receipts, overlap, cleanup and sound playback on desktop1094×456 and phone landscape749×381. Desktop and phone portrait/landscape visuals reviewed. Initial fixture sound timing/camera and overlapping-gallery issues were corrected; isolated rerun passed. Play stopped/discarded and temporary EDIT fixture removed. No actual touch mining transaction, physical phone, multi-client rollout, profile rewards/reset, publication or push. Source commit excludes pre-existing unrelated work and rebuilt generated place containing that work.

## 8 November 2026 - Event path square boundary and grass verges

EventEntrance v11 ends the worn surface and foundation at the square western edge X=-42.5. First edging stones move two studs toward the gate. Foundation top is lowered to -0.12 beneath meadow grass, removing coplanar ground/grass flicker beside the rocks. Source synchronized through the existing Rojo session and edit scene refreshed; canonical assets/place rebuilt from the current place. Native EDIT boundary/support checks and 378 floor/grass rays passed, with desktop visual review. Baked preservation checks cover the gate and every other map child. No new Play walking/cart or phone test; no gameplay changes, RunCore not rerun. No publication/push. Existing unrelated changes and generated artifacts containing them remain outside this source commit.

## 8 November 2026 - Explicit Christmas edit-mode refresh

Added tools/RefreshChristmas.lua and documented script-only Rojo versus edit geometry. The helper refuses Play, uses a fresh builder clone to avoid cached requires, applies the authored version and creates undo waypoints. Existing open Studio scene still shows two lodges because only the Play copy runs the updated generator. Both node_repl and cua_repl failed to initialize with “failed to write kernel assets: The system cannot find the path specified”; live edit refresh could not be performed in this chat. User can execute the helper after sync or reopen the rebuilt canonical place in the same Studio window. No publication/push.

## 8 November 2026 - Next-present countdown

Christmas.client adds a live next-midnight UTC countdown beneath the festive reward, using EventClock including admin offsets. Hours/minutes switch to minutes/seconds below3600seconds; singular/plural units and fractional final seconds handled. An open card becomes today-ready at midnight; after day25 it says More presents next December. Card maximum340×274 with a40pixel close button. No reward/calendar/claim changes.

Extracted actual formatter checks passed24hours,3661/3600/3599/61/fractional seconds, midnight/day25 readiness and post-advent state. Client compilation, main build and diff checks passed; Rojo mapping regenerated. Studio visual/mobile checks remain with the user. Existing unrelated source edits, including ChristmasWorld notice wording, preserved. No publication/push/profile changes.

## 8 November 2026 - Right tree line and round elf hats

ChristmasWorld v10 shifts the entering-right border firs20studs outward to X−68..−74, matching the preceding wall widening. All six elves now have round tapered red/green hats made from24 thin circular sections, round white brims and top gold bells, replacing WedgeParts. Source and baked geometry updated; unrelated work preserved.

Main build, Luau compilation, baked repeat/preservation/right-tree-offset/144 round hat sections and existing gift/bench/fire/boundary checks passed. Rojo mapping regenerated. No gameplay changes; RunCore not rerun. Studio visual/collision checks remain with the user. No publication/push or profile changes.

## 8 November 2026 - Slightly wider right side and usable lodge seats

ChristmasWorld v9 widens the entering-right side20studs: authored minimum X−95, invisible wall−80, hill centre−107 and floor apron minimum−133. Left side/lodge unchanged. All six lodge Seat parts explicitly enable CanTouch and disable Disabled; the shared scenery helper had set CanTouch=false, preventing ordinary touch-based seating. Their5× recovery and village-shopping exclusion remain.

RunCore, annual event regression, baked current-world preservation/repeat/seat touch/enabled/recovery and snow-floor checks, rebuild and diff checks passed. Rojo project regenerated. Studio/native sitting validation remains with the user. No publication/push or profile changes. Existing unrelated work preserved.

## 8 November 2026 - Correct entering-left layout and restore full snow walls

ChristmasWorld v8 corrects the previous side interpretation: positive local X is left when entering along +Z. Holly Lodge is at X91; the wide side is positive X, with authored bounds−75..180 and inset walls−60/165. Border trees and lodge elves follow the flipped layout. Restored original side hill52×48 and rear hill48×52 footprints; a snow apron beneath them reaches X−113..218/Z418. Front hills remain absent. Tree,25 presents and festive reward card retained.

RunCore, annual seasonal regression, baked preservation/repeat/lodge-left/snow-floor extents checks, main build and diff checks passed. Rojo project regenerated. Native Studio checks remain delegated to the user. No publication/push or profile changes. Generated files include unrelated existing work and remain outside the source commit.

## 8 November 2026 - Narrower Christmas clearing and festive gift card

ChristmasWorld v7 removes front snow hills and Starfall Lodge, trims105studs from the right (floor local X−180..75) and retains the tree/gifts in place. Side/rear invisible walls move inward to X−165/60 and Z365. Snow hills sit just beyond those walls entirely over the snow floor, with no front protrusion into the village. Border firs and the displaced lodge elf move within the narrower clearing. Holly Lodge retains six5× recovery seats and its fireplace. Client snow/inside detection, saved positions and movement/seasonal guard follow asymmetric authored bounds with compatibility defaults.

Successful advent claims send a server-authored AdventGift payload to a340×234maximum compact festive card with reward/date, UI gift art and a Lovely! close button. The generic success banner is suppressed only for AdventGift; failures retain normal feedback. No full-screen backdrop.

RunCore (including confirmed reward payload checks), annual scheduling/service regression, baked preservation/repeat and hill extents/remaining lodge/seat/fire checks, compilation and diff checks passed. Main place rebuilt from the current map preserving unrelated work. Studio synchronization, visual/collision and mobile interaction checks intentionally left to the user; Rojo mapping regenerated. No publication/push/profile changes. Generated assets and main place still include prior unrelated work.

## 7 November 2026 - Christmas scenery and lodge recovery

ChristmasWorld v6 adds lit brick hearths in both lodges, twelve usable seats with5× recovery and no village shop/browsing access, larger detailed elf faces with raised hats, an unobstructed green advent notice and rounded snow hills immediately outside the retained invisible perimeter. Present lids, top ribbons and bows animate together on a new local claim, with gold sparkles and a warm opened glow. Initial loaded claims open without replaying the burst.

RunCore, current-baseline BakedChristmas preservation/repeat/seat/fire/hill checks, main bake/build and diff checks passed. Rojo project regenerated; no Studio synchronization or native visual/collision/mobile checks performed, as requested. Open the rebuilt canonical MiningValley-Shop.rbxlx for geometry review. No publication/push/profile changes. Existing unrelated changes preserved; generated assets/main place include those changes and remain outside the source commit.

## 7 November 2026 - Readable small notice text

EventEntranceStatus v4 replaces the low-contrast small carving with bold cream lettering and a dark outline, increasing its font cap38→54. EventNotice gives the countdown38% of board height starting halfway down, allowing wrapping without crowding the heading. The angled timber board and physical barriers retain their positions. Rebuilt assets/main place and Rojo sources updated. Baked preservation/contrast/font checks and native EDIT collision/floor/text-fit suite passed. Desktop and iPhone portrait EDIT views reviewed; no new live-client/touch or physical-phone test, no publication/push or profile changes. Temporary review state restored. Existing unrelated work remains outside commit.

## 7 November 2026 - Inward-facing carved notice and safer barrier spacing

EventEntranceStatus v3 rotates the complete board30degrees toward the path. Lighter timber carries dark recessed lettering with a pale bevel instead of white/gold print. Works, closed Halloween leaves, snow bank and their continuous32×64 collider move8studs toward the village, so ordinary bodies stop before the server return boundary at localZ−3. Recovery still protects players already beyond closed access; opening clears the wall as before.

RunCore, annual schedule regression, baked state/preservation/spacing/board-facing checks, rebuild and diff checks passed. Existing Studio collaboration connection dropped during verification; opened the canonical rebuilt local place in the same Studio process and reconnected Rojo. Native EDIT checks passed80 gap rays, body/cart sweeps for all4modes, board approach floor and both text layouts. Works and Christmas/board visuals reviewed on desktop; board also reviewed in iPhone17Pro portrait EDIT emulation. No new live-client walking/jumping or touch/reward transaction tests; no physical phone. Review scenery/camera restored, no profiles/reset/publication/push. Main rebuilt output continues outside the source commit because it includes unrelated Shop/Welcome work.

## 7 November 2026 - Seasonal entrance barriers and notice board

The shared entrance now has a persistent wooden notice board, building-work hoarding/cones/timber when no event is visible, closed iron Halloween gates before opening and a Christmas snow bank before opening. Closed states have a continuous server-owned collision barrier; opening removes it and all closed-state scenery. SeasonalService refreshes these immediately at startup, hourly/milestones and on date override. The board shows the current event title and smaller live countdown, or exactly “There is no special event on at the moment. Come back another day.” Open events without a closing countdown show their title. Closed approaches receive calendar-aware feedback; winter rejection lands safely before the snow bank.

RunCore, annual schedule/offset/access/notice checks, baked transition/restoration and existing-world preservation checks passed. Main place rebuilt with new geometry assets. Native Studio collision/floor and desktop/mobile visual checks remain outstanding: the UI tool sees another desktop (Chrome/Hubstaff), although the existing Studio process is running. No second Studio session was launched. New Rojo mappings were generated; Studio connection/source synchronization of these new modules has not been verified. tests/StudioEntranceStatus.lua provides EDIT-only collision/body-sweep/floor/text-fit checks and restores the prior mode/text. No profile rewards/reset, publication or push. Existing Shop/Welcome/public edits preserved; rebuilt main place includes unrelated work and remains outside the source commit.

## 7 November 2026 - Lower event words and explain pre-opening entry

EventGateFX lowers the complete event heading/countdown by4studs, including return projection, without modifying scenery/collision. EventSchedule.EntryMessage supplies the matching opening countdown when a visible event is not open yet, or a closed-event message off-season. Halloween uses its existing entry debounce; Christmas now sends the same server-owned Feedback when returning a rejected entrant, limited to once per3seconds per player using weak keys.

RunCore, annual schedule/access/message/cooldown checks, main build and diff checks passed. Rojo source synchronization retained. Paired Studio-only server/client fixtures refused durable profiles, set the preview date to14Nov and verified actual Christmas rejection, village return and real Feedback delivery. Lowered heading/countdown and real toast fit passed desktop1094×456 and iPhone17Pro portrait401×776; both visually reviewed. A Windows battery notice interrupted the later landscape check; no landscape result is claimed for this revision. Preview stopped/discarded, both temporary scripts removed, and date verified back to0 in EDIT. No rewards, gameplay reset, cloud profile edits, publication or push. Existing Shop/Welcome/public edits preserved; rebuilt generated place remains outside source commit.

## 7 November 2026 - Admin event date offset

Admin → Date override opens a second popup with real UTC date/time, ticking candidate date/time, Reset date, a signed whole-day box, minus on the left, plus on the right and Save. Reset stages zero and Save applies it; close discards draft. Positive/negative offsets are always real synchronized server time plus days×86400, within±36525. Offset is server-wide/session-only, not a profile/published setting. Existing admin-ID/Studio and ProfileReady checks validate requests; clients cannot authorize themselves.

EventClock is shared and registered in ScriptLayout. SeasonalService.SetDays replicates the server-owned offset and immediately calls the same Refresh used hourly; cached access is cleared and its next milestone/hour deadline recomputed. The existing0.2-second heartbeat handles deadlines, avoiding a stale sleep after date jumps. Visibility, entry rules, countdowns and advent date checks all follow the offset; animations, wear, save locks and ordinary daily/quest time retain real time. Direct Christmas→open Halloween jumps force evacuation of the closing larger winter region before floor removal. The offset is reset to0 in the verified preview.

RunCore, admin-only/invalid/signed/reset/readiness checks, default advent clock routing and actual EventClock/seasonal regression tests passed, including immediate model/access changes, advancing seconds, backwards offsets, rescheduled milestones and direct-season evacuation. Main place rebuilt. Existing Rojo Studio sources synchronized. Disposable Client Play popup checks passed desktop1094×343, iPhone17Pro landscape748×380 and portrait401×777, including range±36525, text fit, button order and both displays ticking. Actual touch clicks verified−1/+1, Save+24 immediately opening Christmas, reopening with24, Reset→Save immediately restoring real-date Halloween. No advent collection, XP/item grants, gameplay reset or real profile/cloud operations. No physical-phone test or live multi-client rollout test. Preview stopped/discarded; no publication/push. Existing Shop/Welcome/public work preserved; generated place includes existing work and remains outside source commit.

## 7 November 2026 - Christmas valley and daily advent presents

Christmas repeats annually at midnight UTC: visible14Nov, opens1Dec, closing countdown20Jan, closes/disappears2Feb. The shared seasonal entrance leads to a360×380 snow clearing with a70-stud decorated central tree,25 reachable numbered gifts, smaller snow-topped firs, two lit lodges, six idle elves, lanterns and camera-local snowfall (suppressed under roofs). ChristmasWorld v5 is baked into the main place and integrated by World/server startup for older drafts. Halloween and Christmas worlds/gates are shown independently; Christmas bypasses the hidden Halloween guard, and closed Christmas ejects before hiding the floor. Movement/save validation accepts only the authored winter extension. Forest.client now detaches/rebinds spider art and collector access across seasonal removal/reappearance.

AdventRules defines1–25Dec UTC-only personal gifts; missed days are lost. Coins/XP match ordinary10% daily gifts; bread3, orb1, drink1, or one full best level-unlocked pickaxe. Reward track is documented in CURRENT_DESIGN/ECONOMY. Server prompt transactions validate date, identity, range, line of sight, life/profile/readiness and capacity, then recheck under the save lock. ProfileCodec stores AdventYear plus25-bit AdventClaims atomically with rewards; gameplay reset retains claims. Full bags leave item gifts unclaimed. Existing wear/possessions/paid entitlements are preserved. Clients only choose presentation: today's prompt, numbered/claimed labels, open lids, elf motion and snow. Late/streamed descendants are handled; label sizes use world units to avoid overlapping numbers.

RunCore (including new RunAdvent), ProgressReset, twelve-year annual/New Year schedule plus two-event access/closure/isolation tests, actual codec claim roundtrips/invalid-field normalization, ordinary-vs-winter movement containment, current-place generation/repeat/preservation checks and final main build passed. Native EDIT final full-map check passed586 floor/headroom samples covering entrance, all25 gifts, both lodge interiors and rear/perimeter floor; source synchronized through the existing Rojo plugin. Actual cosmetic Client Play checks passed desktop1094×456, iPhone17Pro landscape799×381 and portrait401×776: snow follows camera, elves animate, every present label fits when approached, exactly today's prompt enabled, claimed gift visibly opens, retired Halloween spiders disappear. Visuals reviewed on desktop/both phone orientations. Preview stopped; temporary builder/script and gallery removed/restored. No physical phone, actual reward collection on a real profile, cloud save/rejoin, or real calendar rollover test. No grants/resets/publication/push. Existing Shop/Welcome/public work preserved; generated main place includes existing work and stays outside the source commit. Geometry assets and generator hashes are committed with the source.

## 7 November 2026 - Corrected Halloween closing date

User corrected the annual Halloween closing date to10November (midnight UTC). Visibility1October, opening15October and closing countdown1November stay as accepted. Updated EventSchedule, independent/native date assertions and current design. Annual schedule/service regression checks and main build passed. Rojo uses the existing EventSchedule mapping; no new native UI run for this date-only correction. Existing unrelated changes preserved, rebuilt place remains outside the source commit. No publication/push.

## 7 November 2026 - Recurring annual event countdowns

EventSchedule defines annual UTC visibility/opening/closing-countdown/end dates with no fixed year. Halloween appears1Oct, opens15Oct, starts Ends in1Nov, closes/disappears at the start of10Nov. EventGateFX shows two adjacent time units, updates each second from synchronized server time and fits the incoming title/countdown to the viewport. EventId identifies configured events independently, ready for other event content/schedules, including New Year crossings.

SeasonalService starts after forest initialization, checks immediately/hourly/at exact milestones, caches permissions only until the next boundary, and keeps hidden forest/gate instances in ServerStorage for annual restoration. The general path remains. EventTravel returns players before the forest floor disappears and checks saved-position access using the retained forest reference; forest transactions/danger also reject closed dates. No inventory/save migration.

RunCore, twelve-year UTC/countdown fixtures, actual SeasonalService hide/restore/start-once checks, level100 closure/reopening guard, main build and whitespace checks passed. Sources synchronized through the existing Rojo plugin. Disposable Client Play passed native DateTime/live sign/text-fit checks on desktop1094x348 and iPhone17Pro landscape749x381/portrait400x775; both phone orientations visually reviewed. Actual client LocalScript probe passed second-by-second Starts in updates and text fit; command-bar-only override was ineffective because its module cache is separate. Preview stopped/discarded. No physical-phone test or real server annual rollover test. No grants/resets, publication or push. Existing Shop/Welcome/public edits preserved; rebuilt tracked place includes that existing work and stays outside the source commit.

## 7 November 2026 - Shop glow margins

Shop scroll content now has a 10px margin on every side, including pickaxes, temple, supplies and sale navigation. Grid column selection accounts for the narrower content area. Padding is recreated after each render clears the content. This prevents the tutorial glow being cut off at the first card's top/left edge.

Main-place build, Shop Luau compilation and diff checks passed. Existing disposable Client Play in iPhone17Pro landscape showed the complete wooden-pickaxe glow with the source padding applied; native assertions confirmed at least10px top/left clearance. No desktop/full shop touch walkthrough or physical-phone check. Existing unrelated Shop footer/Welcome/public/generated work preserved. No publication/push.

## 7 November 2026 - Tutorial button glow

Added layered outer blue rims matching the floor arrows for active Wooden/Copper purchases, Continuous Mining/Run, bread recovery and bag sale navigation. Sell All is highlighted only on the bag grid. Contextual Mine glows only near Clay for checklist step 2. Tutorial.client follows the same objective/paired-sale/recovery routing as the arrows; existing completion/affordability/input styling stays separate.

RunCore and main-place build passed. Four changed sources synchronized through the existing Studio Rojo connection. Isolated EDIT desktop240px/phone170px native glow creation, colour and toggle/reuse assertions passed, and the top purchase/temple cards were visually reviewed. Full tutorial playthrough, actual touch actions and physical phone checks remain unverified. Existing Shop footer, Welcome, public/ and generated-place work preserved; generated place includes existing changes and remains outside the source commit. No publication/push.

## 7 November 2026 - Completed upgrade cards

Single-purchase upgrades omit rank counters and show Owned after purchase. Completed ranks, permanent passes, ore drop-off and the final second-bag rank use a gold rim, normal background and disabled interaction/selection. Ranked upgrades retain their maximum label. RunCore, main-place build and diff checks passed. Sources synchronized into the existing Studio EDIT session; isolated native desktop240px/phone170px cards passed completion/restoration assertions and visual review. Full shop touch/device interaction was not tested. Temporary CoreGui review removed. No publish/push. Existing Shop footer and Welcome edits preserved; rebuilt place includes them and remains outside the source commit.

## 7 November 2026 - Retired standalone Halloween build

Removed MiningValley-Halloween.rbxlx, BuildEvent.ps1 and standalone forest assets. Build.ps1 now produces only MiningValley-Shop.rbxlx. Updated the event bake helper and regression check to use the integrated forest only. The main map and gameplay sources are unchanged; legacy cross-place arrival compatibility remains. The separate cloud forest is no longer needed by the current integrated map. No cloud removal, publication or push performed. Build passed with no main-place diff. BakedEventWorlds passed against the pre-cleanup HEAD main place; its historical October baseline failed because mining rooms have since changed, so the check now accepts an optional current baseline. git diff --check passed. No gameplay source changes; RunCore and Studio checks were not run for this build-only cleanup.

## Rojo script sync

`./SyncStudio.ps1` generates the Rojo project and serves it on localhost. It shares the script layout with `Build.ps1`. The project targets the village and preserves Studio instances outside the script mapping. The build now produces only the main place, including the integrated forest (7 November cleanup below).

Rojo 7.7.1 served the generated project successfully. Its script-only build matched all 132 village scripts by path, class and source. RunCore passed and both place files rebuilt with no Git diff. The first Studio plugin connection still needs checking on a disposable local copy.

## 7 November 2026 - Revised unlock levels

Auto-run unlocks at player level 30 and the first Endurance rank at level 6. The unlock report uses these gates directly from Config. Relevant gameplay/profile checks and both builds passed; full RunCore still stops at the existing death-chest harness error. Studio application and visuals remain unverified.

## 7 November 2026 - Earlier Endurance and unlock report

The first Endurance rank now unlocks at player level 6. The remaining ranks finish at 99. scripts/print_unlocks.py prints levels 1–100 using the real Config/Progression modules, formats upgrade ranks with their maximum and includes configured spanner/frame gates. It requires Python 3 and the Luau CLI, supports Linux/Windows paths and can run from any directory.

Windows report execution passed, including all 100 levels, all 45 Endurance ranks and first/final gates. Both places rebuilt. RunCore passed the gameplay and profile checks before the existing death-chest harness failed on its missing mock game. Linux execution and Studio visual checks remain unverified.

## 7 November 2026 - Endurance ranks

Endurance has 45 ranks that each add 20 energy, reaching 1,000 from a base of 100. The first and final ranks now unlock at player levels 6 and 99. The price curve keeps the 500-coin entry and the 262,144,000-coin final rank with 64 Diamond. All ranks together cost 1,013,416,763 coins. Existing ranks convert once, rounding up to preserve energy capacity.

Energy, upgrade and profile checks passed. RunCore then stopped in the existing death chest harness because its mock game was missing. Both places rebuilt. The existing Studio process had a Rojo connection, but the window was unavailable to computer-use tools, so script application and visual checks are unverified.

## 6 November 2026 - Admin tutorial closure

Admin → Complete tutorial closes the starter and energy checklists, route arrows, and welcome/finale cards for that admin. It saves the skip without XP, coins, or items. Feature tips still appear when earned.

RunCore passed, including permission checks and a profile round trip. Both places rebuilt and sources synchronized into the existing Studio edit session. Desktop and landscape iPhone 17 Pro emulation both closed the starter tutorial from the welcome card. The phone preview also showed the independent crown tip after closure. Both previews stopped. No physical device or live profile was used.

## 5 November 2026 - Player-facing copy review

Reviewed tutorials, menus, tooltips, dialogue, world labels, rewards and transaction/error text in src. Removed the ore-shortcut implementation commentary from the Bag tutorial; shortened shortcut/purchase confirmations, miner edit confirmation, reward descriptions, rest-quest hint, torch tooltip and rubbish-bin help. Retained practical gameplay rules, controls, costs, failure explanations and existing character dialogue. AGENTS.md now requires finished-product writing and explicitly excludes workings, implementation details and change-history narration; README links the rule.

RunCore and both place builds passed. Existing unrelated working-tree edits preserved; generated places contain those edits and remain outside the source commit. Changed sources synchronized into the existing Studio EDIT session. Native desktop/mobile-width Bag tutorial and narrow rubbish-bin footer text-fit assertions passed; both tutorial widths visually reviewed. Temporary CoreGui review only; no gameplay/profile changes or physical-phone check. No publication or push.

## 4 November 2026 - Staggered miner parts and ore/wrench toolbelt

Engine unlocks:10/22/30/40/50/62/70/80/90/99. Baskets:10/17/27/38/48/58/68/77/88/97. Starter set stays10; every later engine/basket tier has its own level. Heads, prices, recipes, capacity and production unchanged. RunCore verifies all-level unlock coverage and recipe access. Existing possessions/wear/build IDs preserved.

Ore cards drag manually from Bag into saved shortcut slots and show carried quantities; never auto-fill/equip ores. Wrenches auto-fill like usable supplies, drag/equip normally, and show active remaining-use wear. Equipped wrench uses click/E/controller or contextual mobile Repair to repair the nearest owned miner within server-validated range. Existing menu repair remains. Missing-ore feedback names minimum missing quantities; rejected/full repairs spend nothing. Updated Bag/wrench/miner-care tutorial text and repair-bay hint.

RunCore and both place builds passed. Existing Studio EDIT sources synchronized. Native isolated wrench creation/wear/exhaustion/noncollision and desktop/touch-sized card fit passed. Disposable Client Play assertions passed on desktop and landscape iPhone17Pro: live carried-count updates, captions, draggable ore/wrench Bag cards, ten editing targets and fixed Bag. Emulated touch closed Bag. Native synthetic server miner repair/twin-charge/resale checks passed. Preview stopped/discarded. Physical-phone tests, actual shortcut dragging/hotkeys and a full equipped-wrench-to-installed-miner interaction were not performed. No profile grants, publication or push. Config changes only unlock metadata, so retained exact editable-world XML and refreshed only its Config hash; no geometry regeneration. Generated places include existing unrelated workspace edits and remain outside the source commit.

## 4 November 2026 - Independent mine/sell pairs and tutorial finale

After the initial Clay/upgrade/bench introduction, the repeated Clay trips are a simultaneous mine 50 / sell 50 pair. Copper uses the same independent counters, allowing arbitrary batches and mining beyond 25 before selling. Arrows follow actual full-bag/mining-complete state. Saved ChecklistOrderVersion 2 preserves legacy partial trips and both counters; reset clears them. Copper completion adds a colourful dismissible exploration card, confetti and a rising chime built from bundled audio. Wrench bag cards use the standard wear bar.

RunCore passed, including arbitrary 29/21 batches, mining past 25, both-goal completion, duplicate reward protection, and legacy partial progress/save round trips. Both place builds passed. Studio was already simulating. Stop clicks and Shift+F5 did not end simulation, including after activation/reobservation. Source synchronization and native desktop/mobile visual/touch/audio checks remain pending. Do not save the stale loaded Studio over the rebuilt places. No live profile changes, publication or push. Existing unrelated edits preserved; generated places contain the existing workspace changes.

## 3 November 2026 - Copper counters and low-energy checklist

The Copper phase displays both 50-unit goals with running totals across the two bag-sized trips. The first dip below 5 energy starts the independent saved purchase, seated bread use and 100-energy recovery checklist. Existing saves skip the retired linear bread steps while preserving partial Clay sales and completed Copper trips.

RunCore and both builds passed. The existing Studio session was synchronized. Disposable Client Play verified 37/50 mined, 25/50 sold and 42/100 recovery using client preview values. Desktop and iPhone landscape layout were checked, and Bag opened by touch. Preview discarded. No physical phone, live save, or publication. Rebuilt place files retain existing workspace changes outside the source commit.

## 3 November 2026 - Checklist position and route guidance

The starter checklist moved to the top left. Arrows now follow the active objective through shops, ore faces and available village benches. Each eating objective follows a purchase. Lost bread brings back an item shop prompt and route.

RunCore passed and both places rebuilt. All 20 checklist route legs passed native Studio pathfinding after moving the bench waypoint into the aisle. Disposable Client Play showed the checklist and first floor-arrow trail on desktop and in iPhone landscape emulation, including touch dismissal of the welcome card. Synchronized the sources into the existing Studio session. No physical phone or live server test. Generated places include existing workspace changes and stay outside the source commit.

## 3 November 2026 - Starter tutorial checklist

New profiles and gameplay resets receive a saved two-row tutorial with a faded previous objective, live counts, and a completion chime, sparks and reward text. Server transactions count the actions and grant rewards. Rank 1 Run unlocks at level 3. The route includes sales sized for the starter bag and ends with seated bread use and a final Copper sale. Existing profiles past the original welcome are exempt.

RunCore exercises the exact route with ordinary and Double XP, the starter bag and purchase prices. Both place files rebuilt. Checklist sources synchronized in the existing Studio edit session. Client Play displayed the two rows, 7/10 count and +10 XP receipt with local preview values, and iPhone 17 Pro landscape emulation verified layout and opening Bag by touch. No physical phone, live save, or full Studio route playthrough. Preview discarded. Generated places include unrelated working-tree changes and stay outside the source commit.

## 3 November 2026 — Purchasable ore drop-off

At level7 the warehouse offers a one-time500-coin drop-off purchase. The server checks readiness, range, level, cash and ownership before payment. The saved entitlement controls automatic bag and cart deposits. The sign and 24 spilled ores are personal visuals and follow ownership on stream-in and reset. The Upgrades card depicts the warehouse side door and spilled ore.

RunCore passed, including level/range/cash rejection and exact-once payment. Both places rebuilt. Native disposable Client Play checked all 24 rocks, the sign and its surfaces through unowned, owned and cleared states, and rendered the icon at card size. The final tighter icon framing compiled and synchronized into Studio edit mode after the preview. Live saves, purchases, deposit transactions and physical phones were not exercised. Preview discarded. Rebuilt places retain existing unrelated changes outside this source commit. No publication or push.

## 3 November 2026 — Warehouse access and upgrades

The warehouse counter unlocks at level5 and shows the workshop-style level notice below that. The level6 first capacity rank and Double shelves are sold from the warehouse Upgrades page. Its header button pulses when a rank or pass is available independently of coins and ores. The automatic bag ore drop-off unlocks at level7 and appears on the same page. Both new unlocks appear in the level-up notices.

RunCore, both builds and diff checks passed. The existing Studio edit session was synchronized. Disposable Client Play verified the level lock, unaffordable rank glow and navigation on the landscape iPhone emulator, and the cards on desktop. The milestone text was synchronized after Play and compiled. No physical-phone test, live purchase or live drop-off transaction was performed. Preview discarded. Place files were rebuilt with existing unrelated changes and kept outside the source commit. No publication or push.

## 2 November 2026 — Joined drink markings and truthful personal leaderboard rank

DrinkTools authors handle-relative ConsumptionOffset attributes for every can piece and recreates the lid weld after final placement. Consume uses those offsets instead of sampling unsettled equipped physics. Village board and popup show only five leaders, then a4px divider and the viewer's actual rank when outside the top five. No ordinary sixth-place row; top-five viewers appear once. Incomplete all-time snapshots mark positions beyond the fetched range unknown (—), never a fabricated sixth or truncated rank. Crowns, saves and transactions unchanged.

RunCore, final RunWealth, both builds and whitespace checks passed. Native EDIT StudioDrinkLeaderboard passed six actual consume animation phases after deliberately separating equipped art, board/popup rank7, top-five deduplication, divider and desktop/phone-width text fit. Native phone-landscape popup visually reviewed. No physical-phone/touch or live global store test. Sources synchronized into existing EDIT Studio; no publication/push. Existing unrelated forest/assets/reset/generated changes preserved outside this commit; both tracked place outputs rebuilt with existing work. Source-only rollback is the commit for this entry. Native fixture uses synthetic players and no inventory grants/profile saves.

## 2 November 2026 — Walking goals doubled again

New walking quests now require400–1,600 steps (was200–800), with exactly the same original generated coin prizes and random sequence. Changed only the target multiplier2→4; no save migration or reroll of existing current-day goals. Updated design/economy docs and100-level quest assertions. RunCore, both builds, native EDIT generation/unchanged-prize checks and whitespace checks passed. QuestRules synchronized into the existing Studio EDIT session; no real profile changes or quest rewards. Not published or pushed. Existing unrelated forest/assets/generated edits preserved outside the source/docs/test commit; tracked places rebuilt.

## 2 November 2026 — Corrected NPC grip synchronized and natively verified

Final EDIT assertions confirmed corrected ResidentModel, automatic tutorial tracking and no review fixtures at12:04:08. Draft save completed12:04:17. This was Save to Roblox, not publication.

User still saw the wrong pickaxe orientation because the open Studio draft retained the original ResidentModel: native source inspection at11:51:57 confirmed no quarter-turn and no OnboardingAnalytics module. Synchronized the current ResidentModel, OnboardingAnalytics, ProfileCodec and Server source into the same existing EDIT session. No further gameplay/rotation change was necessary. Native StudioResidents passed518 floor/body samples, sharp-axis impact checks and compact name fit at11:54:50. Fixed its temporary cloned module lifetime (Create lazily requires PickaxeModel) and gave the review clone a unique name; cleaned up the failed review clone and restored the original editor camera.

Fresh disposable Client Play passed live animation/physics checks and a pointed-axis check at11:57:55; side view and native two-model impact gallery visually reviewed. Updated StudioResidentsClient checks both actual live wooden/copper head axes; it passed12:02:17. No real avatar movement, grants, resets or transactions. Onboarding/reset harnesses and both builds passed. No physical-phone/live cloud analytics verification. Preview discarded; temporary art/camera hooks disappear with Play. Draft synchronization includes the pending tutorial analytics from the previous change, not just NPC art. No publication or push; existing unrelated forest/assets/generated changes preserved.

## 2 November 2026 — Point-first resident pickaxes and automatic tutorial analytics

ResidentModel rotates held pickaxe art90degrees around its shaft after the existing grip/swing transform, putting its pointed head in the mining swing plane. Other pickaxe visuals and NPC routes/poses remain unchanged. BakedResidents adds real wooden/copper head-axis regression checks; native StudioResidents clones the art module and checks the same axis at the impact pose to avoid stale edit-mode requires.

Server binds/cleans up OnboardingAnalytics after successful profile loading/on removal. New profiles get additive saved OnboardingAnalyticsStep0–4: Profile ready → First pickaxe purchased → First ore mined → First ore sold. Only ordered positive authoritative purchase/mining/sale counter changes advance it. Legacy saves without the field are excluded from the ordered funnel; no fabricated history. Actual saved milestones replay on rejoin for Roblox one-time deduplication/recovery. Calls are queued outside gameplay transactions, protected and retried. Admin accounts/Studio/reset activity are excluded; reset preserves the saved marker.

User extended scope to every tutorial message: the same service automatically observes any server FeatureTipTriggered/FeatureTipSeen pair and TutorialStep/TutorialSeenStep. Independent TutorialMessage custom events report CustomField01=feature,02=Unlocked/Acknowledged,03=Tracked newcomer/Existing player. Existing players can contribute new discoveries without load-history replay. Generic pattern detection covers future feature names without an analytics list. First warehouse auto-dropoff uses the existing DepositTipTriggered, set only after a positive WarehouseDelivery transfer. Acknowledged means a server-accepted dismissal, not proof of reading. Nonlinear tips are deliberately not successive ordered funnel steps; their custom delivery is best-effort, without an exactly-once ledger or historical flag replay. Existing normal tutorial acknowledgement/save implementation remains required for new messages.

RunCore, RunOnboarding, RunProgressReset, BakedResidents(5,165samples) and both builds passed; actual codec tests cover cohort defaults/migration/invalid fields/round trips. Reset test retains analytics progress. Service harness covers strict order, duplicates, readiness, retries/outages, rejoin, admin/reset/Studio exclusions, first auto-dropoff, arbitrary future tips, energy, main-step acknowledgements and cleanup. New native checks are prepared but NOT run: Studio input twice returned coordinate input geometry is unavailable after re-selection/activation recovery. The unexecuted synchronization command was cleared. Native visual confirmation and Studio draft synchronization/save remain pending; do not assume the open Studio contains this change. No live analytics ingestion verification, publication or push. docs/ANALYTICS.md gives both Creator Dashboard paths and explains that live events require publishing and an updated server. Pre-existing forest/assets/generated edits preserved outside the source/docs/test commits; both tracked place artifacts rebuilt with those existing changes.

## 2 November 2026 — Two first-room quarry residents

Studio EDIT draft save completed11:12:03 on2November2026 after preview cleanup/camera restoration. This was Save to Roblox only; the playable place was not published by this change.

Added client-local Tomas (Wooden pickaxe/Clay) and Mira (Copper pickaxe/Copper), with distinct layered overalls, gloves/boots, caps/headlamps, satchels/packs and the actual shared pickaxe art. Pure ResidentRules provides staggered, room-relative mining/walking/rest/inspection routines with acceleration/deceleration and pose timing. ResidentModel owns articulated art; Residents.client owns30Hz nearby motion, slow turns, occasional nearby-player waves and quiet local mining impacts/dust. Models are noncolliding/nonquery/nontouch with no Humanoid or real Player/progression/transaction state. Both stay within60studs of the first-room centre and leave ClayOutcrop1_2 clear. Native floor/body checks suppress unsafe samples during streaming or later geometry edits. No server/save/economy/world-generator changes or rebake. Both modules are explicitly shared in Build; legacy standalone forest excludes the new client.

RunCore and both place builds passed; BakedResidents passed5,165 samples with real PickaxeModel art, continuous confined routes, all poses, no physics interaction and conservative world obstacle checks. Native EDIT StudioResidents passed518 real floor/body-overlap/headroom/sweep samples, plus120/180px name/role text-fit checks at11:10:43. Desktop close-up native art gallery and actual in-world mining reviewed. Disposable Client Play StudioResidentsClient passed11:05:12 for both models, live animation, dust emitter and no gameplay collisions. No real avatar movement, grants, resets or transactions. No physical-phone/touch/performance or live multiplayer verification; phone-width labels were checked, not a full device-emulator session. Preview discarded, review fixtures removed and editor camera restored; resident sources synchronized into the existing Studio EDIT draft. Not published or pushed. Existing unrelated forest/assets/generated edits preserved outside the source/docs/test commit; tracked place files rebuilt with those existing changes.

docs/ANALYTICS.md explains built-in Roblox engagement/retention and Robux product/pass reports, traffic eligibility, and recommended future server-validated onboarding/economy events. No analytics instrumentation added in this change. Metrics cannot infer a player's subjective reason for leaving or reconstruct previously unrecorded coin purchases.

## 2 November 2026 — Longer walking quests, complete reset and native Roblox stats

New daily walking quests double100–400 to200–800 steps while preserving the exact previous generated reward/random sequence. Saved current-day quests remain intact until normal rollover. Reset now imports Rules in BagItems (missing import could abort LoseCarried at drink-wear clearing), clears quest service listeners/fractional walking samples/counters, removes the active cart record/paused state, rebinds quests, and increments GameplayResetVersion to clear Welcome's local dismissals even when ProfileReady false/true coalesces in replication. Existing complete saved tutorial-flag clearing retained. Paid entitlements/receipt history, unused frame credits and pending paid drink/orb/coin delivery retained.

Server's existing Roblox leaderstats Cash now has IsPrimary=true and server-derived Level/XP columns updated on XP changes/load/reset. RobloxLeaderboard.client explicitly enables the native player list at startup, respecting an already active modal. Existing Shop modal hide/restore, native Backpack disable, custom toolbelt, village boards and crowns remain unchanged. Implementation follows Roblox Creator Hub players/leaderboards documentation.

RunCore, RunQuests, new RunProgressReset and RunRobloxLeaderboard passed; both tracked places rebuilt; diff whitespace check passed. Reset harness uses real BagItems/Rules with isolated service stubs and no real profiles. Studio was already running a preview, but computer-use clicks/keys/text/activation produced no observable response: source synchronization, native reset/tutorial and desktop/phone player-list checks are NOT verified. Do not assume the open Studio draft contains these edits or save it over the generated place. No publication or push. Pre-existing forest/assets/generated changes preserved; source/docs/tests committed separately from those unrelated changes. Reload/synchronize rebuilt sources into the existing Studio window once input works, then perform native desktop/mobile checks before any authorized publication.

## 1 November 2026 — Four-use full-refill energy drinks and new Robux prices

Each energy drink now has four successful uses, each restoring energy to the full upgraded maximum (up to1,000). One can remains one bag space until its fourth use. Full-energy/dead/unequipped/unready rejection retains uses. Rules stores separate1/2/3-use partial-can counts; ProfileCodec preserves them as DrinkWear and legacy cans start fresh. Death chests, bin transfers and reset preserve/clear wear with the corresponding carried cans. Existing reward/receipt/admin quantities remain can counts. Bag/toolbelt cards show remaining-use bars; native Tool names show active uses.

CommerceConfig and actual Roblox catalog updated/verified: standard drink50 Robux, single orb20, three-orb pack40. Existing pedlar half-price policy retained at25 Robux. Both drink listing descriptions updated for four full refills; managed pricing remains disabled. Orb charges stay three each; listing/save IDs unchanged. Catalog changes are already applied independently of game publication.

RunCore, RunSharedBin, both place builds and diff whitespace checks passed. Native EDIT StudioDrinkUses passed22:57:43 with a synthetic rig and no-save service: four zero→1,000 refills, full-energy rejection and last-can removal. Native desktop280px/phone180px offer text fit and all four use-bar fractions passed and were visually reviewed. No real inventory/progression grants, resets or purchases. Fixture removed; sources synchronized to existing Studio draft. No physical-phone/touch or live cloud receipt/rejoin test. Not published. Pre-existing forest/assets/generated changes preserved; source/docs/test commit excludes unrelated work, while both tracked place outputs are rebuilt.

## 1 November 2026 — Solid rubble piles around a central cart lane

User supersedes the noncolliding20stud opening:72 larger overlapping stones now form solid two-layer side piles extending into the path. Rotated half-extents keep every stone outside±6studs, leaving a12stud central lane for the approximately6.85stud-wide minecart. CanCollide/CanQuery follow cleared visibility; hidden uncleared piles remain disabled. Touch remains disabled. Collapse timing, saved progress and other gates remain unchanged.

RunCore, BakedRockfallRubble, Luau compilation and both place builds passed. Native EDIT StudioRockfallPiles passed19:38:15 at all ten real gates: floor/headroom, seven-stud cart sweeps with offset/yaw margin, solid side collision and hidden-pile collision reset. Road1 pile with actual cart visually reviewed in landscape phone emulator; clear central lane and dense side piles confirmed, fixture removed and editor camera restored. Disposable Client Play StudioRockfallBreak passed19:40:14 for gravity/tumbling, character exclusion, delayed fade/cleanup and72 surviving solid stones. No real progress/grants/resets. Play discarded; source synchronized into existing Studio edit draft and draft save confirmed19:40:48. No physical-phone/performance or live multiplayer check. Existing unrelated forest/assets/generated work preserved outside the source/docs/test commit; both tracked places rebuilt. Not published.

## 1 November 2026 — Gravity-driven rockfall collapse and thicker rubble

RockfallModel now releases24 owner-local unanchored boulders with modest outward velocity/spin; native gravity and floor/scenery collision drive the fall/roll. NoCollisionConstraints exclude player characters (including newly added parts/respawns) and the overlapping boulders from one another. Passage collision opens immediately. Rocks remain opaque for10seconds, fade over2seconds, then clean up at12.2seconds with listeners disconnected. Lasting owner-local verge rubble doubled36→72 in two layers; retained20stud visual opening and clear/rejoin visibility. No progression/save changes or geometry rebake.

RunCore, both builds and BakedRockfallRubble passed. Native disposable Client Play StudioRockfallBreak passed19:31:13 for real falling/tumbling, character exclusions, single transition/load suppression, immediate open seal, delayed fade/cleanup and72 lasting rocks. Desktop collapse/pile visually reviewed with cosmetic fixture near village; no real passage progress, grants or resets. Preview discarded; source synchronized into existing Studio edit draft. No fresh phone/performance or live multiplayer check; not published. Generated places rebuilt with pre-existing unrelated forest work preserved outside this source/docs/test commit.

## 1 November 2026 — Ten-percent transparent shop panels

UI.ShopPanelTransparency=.1 is applied to the shared main shop panel (including bag/warehouse/miners), its three nested selection/transfer panels, merchant dialogue, Dorin, leg collector and purchase-offer cards. Text/art/buttons retain their current opacity. No action/layout/progression changes.

All six affected sources compiled and both builds passed. Native Client Play asserted all five root shop/dialogue backgrounds at.1. Cloned main-panel desktop/portrait visual review confirmed readable native orb cards and faint background visibility; no purchases or inventory changes. No fresh physical-phone test. Sources synchronized to the existing Studio edit draft, preview discarded and draft saved only; not published. Source/docs commit preserves unrelated forest/assets/generated changes; tracked places rebuilt.

## 1 November 2026 — Return after submitting ore sales

Submitting an individual ore sale now closes its quantity screen and restores the same store’s ore list. Submitting Sell All returns to the two Sell from Bag / Sell from Warehouse buttons. This happens immediately on click/hold-E submission; existing server feedback still reports acceptance/rejection. Sale callbacks capture their store locally, fixing a stale hint’s nil-source concatenation seen in the prior Studio preview. Pricing, quantities, validation and saved state unchanged.

RunCore and both builds passed. Native isolated actual drawSell callbacks passed both store menu returns, default/partial individual sale returns, store/ore isolation and Close; manual desktop Sell All navigation reviewed; portrait touch ore sale returned to its list and Sell All restored both store buttons. Synthetic stock and intercepted requests only, no real sales/grants. No fresh physical-phone or live transaction test. Sources synchronized to existing Studio draft; preview discarded, draft saved only, no publication. Unrelated forest/assets/generated changes preserved outside source/docs/test commit.

## 1 November 2026 — Polished orb pictures and true three-orb pack

Shared UI.Preview now draws a glossy violet/azure orb with turquoise glow, reflections and a gold orbit. New TeleportCrystalPack preview draws three distinct orb models in a triangle. Both frame responsively for shop, shortcut/bag and popup sizes. Item shop uses each product’s actual preview kind and product name only (×3 retained); removed redundant1 orb/3 orbs lines. Orb purchase popup also uses the native pictures, retains ×3 in the product name, removes its duplicate amount/charge line and permits a two-line name. Coin marketplace artwork and all purchase IDs/prices/receipts/charges remain unchanged.

RunCore and both builds passed. Native StudioOrbPictures passed one/three model counts, conservative all-part camera framing and actual shared-card text fit on desktop810×329 and iPhone17Pro portrait401×776. Gallery and small shop cards visually reviewed; fixture has no purchase callbacks/grants. No fresh physical-phone or full receipt transaction test. Sources synchronized into existing Studio draft; preview discarded, desktop restored and draft saved only. Not published. Source/docs/test commit excludes unrelated forest/assets/generated work; both tracked places rebuilt preserving existing changes.

## 1 November 2026 — Compact sell and warehouse controls

Individual ore Sell now sits beside Close on one44px bottom row; footer returns to72px rather than126px, and the quantity block is174px high. Warehouse uses64px square ore tiles (previously72px high with wider cells),5px gaps and a40px Deposit All footer (was72px), giving32px back to its two grids. Headings tightened; short warehouse stage minimum190px retains one full tile row per section. Existing actions/quantities/range/capacity checks unchanged.

RunCore and both builds passed. Native isolated actual sale callbacks passed; one-page sale/no-scroll and text-fit passed at810×329. Portrait401×776 warehouse passed64px tile sizes, all visible button text-fit and40px Deposit All; five columns reviewed. Side-by-side portrait sale visually reviewed; touch Close restored the ore grid. Test stock and transaction requests synthetic/intercepted; no real grants/sales/transfers. Physical phone/live cloud transactions not retested. Sources synchronized to the existing Studio session; preview discarded and draft saved only, no publication. Source/docs/tests commit preserves existing unrelated forest/generated work.

## 1 November 2026 — One sale action per ore

Removed the redundant individual Sell all [ore] button. The quantity sale still defaults to all of the selected ore; Close now fills the bottom row. Bulk Sell All on the store grid remains. RunCore and both builds passed. Native isolated drawSell checks passed default-all, partial quantities, Bag/Warehouse isolation, absent duplicate button and full-width Close; desktop and portrait footer visuals reviewed. Preview requests intercepted, no real sales. Source synchronized to Studio; draft only, not published. Existing unrelated forest/generated work preserved.

## 1 November 2026 — Separate bulk and individual ore sale screens

Sell from Bag/Warehouse now shows a single full-width green Sell All button for that store’s current ores. Ore clicks replace the complete contents/footer with an individual screen: quantity slider, Sell [quantity] [ore] showing proceeds, then Close and Sell all [ore] at the bottom. Close restores the same store’s grid. Individual requests include only the selected ore; bulk requests include the full selected store. Existing server transaction validation, prices, persistence and hold-E timing remain.

RunCore and both builds passed. StudioSellScreen exercised the actual drawSell code with synthetic stores/intercepted requests: Bag/Warehouse bulk, partial quantity, other-ore isolation, full content/footer replacement and return via Close passed. Native footer bounds/TextFits passed desktop810×456 and iPhone17Pro portrait401×776; touch slider changed30→9 Copper and Close restored the grid. Fixture made no real sale requests, grants or progression changes. No fresh physical-phone or live transaction test. Source synchronized into the existing Studio edit draft; preview discarded and desktop restored. Draft only, no publication. Source/docs/test commit excludes unrelated forest/generated work; tracked places rebuilt with that existing work preserved.

## 1 November 2026 — Bench temple browsing and outside popup dismissal

Temple now participates in whole-building bench clicks/taps and the server BenchAccess whitelist. Workshop remains visit-only; real occupied village-seat/profile/alive checks remain. Daily quests and five-minute gifts now use48px close buttons with32px X glyphs. Shared UI.DismissOutside connects existing close/acknowledgement paths for shops/bag/bin, daily screens and gifts, collector/Dorin/pedlar/dwarf, leaderboard, settings, purchase offers, loot receipts, tutorials and level notices. It checks rendered card bounds, ancestor visibility, enabled screens and higher display layers; destroyed cards release their input listener.

RunCore and both builds passed. Native temple ray targeting and daily close dimensions passed in disposable Client Play. Desktop daily/quest/tutorial outside clicks passed; iPhone17Pro portrait daily/quest outside touch, quest inside-touch retention and isolated cloned collector-card touch dismissal passed. Collector fixture has no trading callbacks; no inventory/progression grants or resets. Physical phone and an actual seated temple transaction were not retested. Existing unrelated forest sources/assets/generated work preserved; source changes committed separately, generated places rebuilt with existing work. Studio synchronization completed; draft only, no publication.

## 1 November 2026 — Louder music and corrected slider direction

User supersedes the previous slider direction: left is now off, right is loudest. Doubled music gain across the range: default middle1.20 (was0.60), maximum2.40 (was1.20). Labels/percentage and native assertions follow the new direction. Gear/toolbar layout unchanged; session preference still defaults to50.

RunCore and both builds passed. Native desktop settings/text/endpoints passed13:53:00; iPhone17Pro portrait visual and touch drag toward right/louder verified. No fresh physical-phone or subjective listening assessment; prior crossfade regression remains applicable. Sources synchronized, preview discarded, desktop restored. Draft only, no publication. Existing unrelated forest/generated work preserved outside the source commit.

## 1 November 2026 — Permanent corner settings and music volume

Settings now has a permanent36px bottom-right gear, independent of temple/automation ownership. ToolBar reserves48px so its scrolling strip stays clear. Background music slider defaults to middle, louder at left and off at right; midpoint gain0.60 replaces0.50. Local session preference survives respawn, resets on rejoin. Owned automation toggles and server validation remain unchanged. AreaAudio nests crossfade groups under a separate volume bus, leaving effects unchanged.

RunCore and both builds passed. Native desktop bounds/text/default/endpoints passed13:33:36; iPhone17Pro portrait401×776 passed13:35:17 after closing/reopening Settings to refresh disabled toolbar bounds following emulator switch. Desktop click-to-off and phone touch opening/dragging visually verified. StudioMusic passed bundled loading/playback13:35:54 and graveyard crossfade/cleanup/return13:36:04. Physical phone and audible loudness preference were not assessed. Preview discarded, desktop restored; sources synchronized into existing Studio EDIT draft. No publication. Existing forest edits/generated places remain separate from the source commit.

## 1 November 2026 — Gentle willow branch sway

Willow.client animates the first-room willow's32 hanging strands locally from their original top attachments, keeping connected rods/leaves together. Slow2°/1.3° wind axes have staggered phases; trunk/crown/geometry remain static. Discovers existing baked art and streamed replacements without a world rebake; skips frame updates beyond180studs from the camera.

RunCore and both builds passed. Native disposable Client Play preview passed12:49:20: all480 hanging pieces moved, noncollision/query/touch stayed disabled, and other scenery remained static. Desktop visual reviewed. Play discarded; source synchronized into existing Studio EDIT draft. No fresh mobile/physical-phone or streaming traversal test; no publication. Generated places retain pre-existing unrelated forest changes and remain outside the source commit.

## 1 November 2026 — Finished central village well

VillageArchitecture v2 replaces the plain well with staggered sandstone masonry and pale coping, inset water, iron-bound oak posts/braces, a wound-rope spindle/crank, open stave bucket, individual teal slate tiles, ridge caps and timber/brass gable details. World delegates well creation to that existing finishing module. Position, square, spawn and progression remain unchanged. Solid masonry/posts/roof; ornaments remain noncolliding/touch-free.

RunCore, both builds and BakedWell passed, including preservation of all non-well geometry against .tools/BeforeWell.rbxlx and repeat-safe upgrades. Native StudioWell passed32 floor/headroom probes plus solid-wall/anchored-art checks at10:44:05; desktop EDIT visual reviewed. Sources/geometry synchronized to the existing Studio session, editor camera restored and draft saved only. No fresh Play/mobile/physical-phone check, no publication. Source/docs/tests/tool committed separately; generated places/assets retain unrelated existing forest changes. tools/UpdateWell.luau accepts the current place and bakes .tools/WellBake.rbxlx for Build -BakeFrom.

## 1 November 2026 — Clearer shop card wording

Removed journeys-home copy from both item-shop orb offers, retaining name and quantity. Pickaxe Mines up to line is pale blue (#9FC9DC) using RichText; names remain white. No transaction or orb-charge changes. Shop source compiles and both places rebuilt. Native EDIT preview used actual source label expressions/shared ShopTile at280px desktop and160px phone-card widths: TextFits passed10:34:08, including longest pickaxe name and both orb offers. Preview visually reviewed and removed. Shop source synchronized; Studio draft saved only, not published. No fresh Play/physical phone test. Existing unrelated forest/generated changes preserved outside source commit.

## 1 November 2026 — Multiple simultaneous arrow trains

Replaced full-route loop with a fixed8-beat/2.4second repeat: arrow5 finishes fading out exactly as arrow1 begins again; arrows9/17/etc repeat the same phase, so long routes show multiple trains. Arrow1 still fades out as arrow4 fades in. Route length no longer affects phase. Walking crossfade/clear behaviour retained. Core tests and both builds passed; pure tests cover repeated distant trains, fifth-arrow restart and path-length independence. StudioArrowStyle native geometry/opacity/rebuild tests passed; desktop preview reviewed, camera/fixtures restored and draft saved only. No fresh Play or physical-phone test. Not published; generated places retain unrelated forest edits.

## 1 November 2026 — Sequential looping floor-arrow fade

TutorialTrail now fades arrows in sequentially every0.3seconds. Arrow1 starts fading out as arrow4 starts fading in; each fade takes one beat with smooth easing, and the wave loops down the complete route. Removed bobbing. Walking route replacements retain the chase clock and crossfade over0.25seconds; retired parts/tweens and heartbeat connections clean up. Full tutorial clear resets the clock. Destinations, saved progress, six-piece art, hover and collision rules stay unchanged.

RunCore and both builds passed. Pure assertions cover sequential timing/three-arrow overlap and looping at1/3/5/64 arrows. Native StudioArrowStyle passed10:11:46 including hover/shoulder/noncollision, stationary animation, preserved walking clock, old-route crossfade and cleanup. Desktop native preview reviewed; no fresh Play/physical-phone/touch test for this change. Preview discarded and camera restored; source synchronized and Studio draft saved only, not published. Generated places retain pre-existing unrelated forest work and remain outside the source commit.

## 1 November 2026 — Larger floating, pulsing tutorial arrows

TutorialTrail now uses larger warm-white arrows with turquoise neon rims, spaced6studs apart. Centre plus four footprint raycasts raise each marker0.7stud above its highest sampled ground; a staggered0.85second sine pulse changes opacity and bobs another0.14stud. Each marker has six anchored/noncolliding/nonquery/nontouch pieces; destroying/rebuilding cancels its tweens. Tutorial destinations, progress and saves are unchanged.

RunCore and both builds passed. Native StudioArrowStyle passed10:01:22 for six-piece art, hover/noncollision and raised shoulder missed by the centre ray; actual pulse measurement passed10:01:58 (~0.10stud movement/0.25 opacity change). Desktop and iPhone17Pro portrait route visually reviewed. Source synchronized, preview/camera restored and Studio draft saved only; not published. This was an EDIT art/animation review, not a fresh Play-flow or physical-phone test. Existing forest work/generated artifacts remain separate. Published version remains257.

## 1 November 2026 — Published level guards and floor-arrow tutorial v257

User explicitly requested publication. Existing Mining Valley Studio draft published successfully at09:43:30; Studio confirmed Place published and version257. Includes Halloween level3/server entry guard, shared miners level10 popup and the two-step pickaxe-shop → willow-side Clay floor arrows. Rejoin a fresh server for the update; existing servers were not shut down.

## 1 November 2026 — Level-access popups and two floor-arrow tutorial steps

Shared AccessRules/UI.LevelLock replaces the under-level full miners screen (existing level10) and guards Halloween/graveyard entry at level3. EventTravel enforces continuous entrance/restored-position rejection on the server; ForestService also rejects under-level harvesting/trading. Dismissal waits for leaving/reapproaching, and reaching the level unlocks automatically. XP, not the Level display attribute, determines access.

Tutorial.client/TutorialTrail renders owner-local noncolliding gold floor arrows along native walkable paths: pickaxe shop at saved TutorialStep0, ClayOutcrop1_2 beside the willow at1, gone permanently at2 (first successful mined ore). Existing server purchase/mining transitions and saves stay unchanged. Welcome removes only the old four main onboarding popups; contextual feature tips remain. User confirmed pickaxe shop as the first destination.

RunCore and both builds passed. Native EDIT StudioGuidance passed09:25:09: level2 entry/interior recovery, level3 continuous entry, real paths and noncollision floor art,360/780px popup text fit. Both routes and willow-side Clay visually reviewed. Actual client transition/level-unlock checks passed desktop09:28:21 and iPhone17Pro portrait09:30:30; touch Got it dismissed the popup. Client tests use local cosmetic XP/stage/position only; server checks use a synthetic rig. Play discarded, desktop restored, final sources synchronized and Studio draft saved only; not published. Physical phone/cloud rejoin remain unverified. Prior forest work and generated assets remain separate; only this task's three ForestService access additions belong in its commit. Current published place is v255 from the preceding task.

## 31 October 2026 — Smooth dying torch flame and light

Replaced end-of-life blinking with a linear100%→20% fade over the existing final30 held /150 placed seconds. TorchModel.Fade scales particle flame size/motion, brightness and light range every client frame; forest sight bonus/reach scale with range. Native Fire clamps small sizes, so the flame now uses bundled fire_main.dds particles. Expiry extinguishes it. Timings, possessions and saves are unchanged; legacy FlickerSeconds names retain their fade-window meaning. Tooltip/design/economy/invariants updated.

RunCore and both builds passed. StudioTorchFade native edit assertions passed22:57:07 for held/placed full/intermediate/20%/expiry/reset and stable output.100%/60%/20% preview visually reviewed22:58:38, then fixtures removed and camera/lighting restored. All three sources synchronized to existing Studio session; draft save only, not published. Actual client forest traversal/physical phone were not retested. Generated artifacts retain unrelated existing forest work; source/docs/tests committed separately.

## 31 October 2026 — Actual three-significant-figure gold chests

CommerceRules rounds dwarf/small/large awards upward to three significant figures, so actual newly quoted payouts match compact labels. Upward rounding retains ten-investment and at-least-four-times-small promises. Existing saved quote floors/credits remain protected. Daily rewards inherit the rounded dwarf base. Core suite and both builds passed; native edit-mode fresh-module assertions passed all 100 levels at21:56:25. Source synchronized to the existing Studio session; draft saved only, not published. No purchases or player state changes. Generated artifacts retain unrelated pre-existing forest work and remain outside this source commit.

## 31 October 2026 — More lasting cleared-rockfall rubble

RockfallModel adds36 owner-local settled stones per main-road gate, supplementing the8 existing shared verge boulders. They show only for that player's cleared progress and remain after the24-boulder collapse effect expires, including already-cleared loads. No new save fields, gate changes or world rebake. Settled pieces are anchored/noncolliding/nonquery/nontouch and every rotated corner stays outside the20stud central opening. Shortcut walls unchanged.

BakedRockfallRubble checks36 stones, repeated visibility updates, noncollision and rotated clearance; RunCore and both builds passed. Native StudioRockfallBreak passed20:41:29 including already-open animation suppression, instant collision release,24 animated boulders/dust, single transition, effect cleanup and36 visible surviving stones. Cosmetic residue reviewed20:42:07; disposable fake gate/local progress/camera changes discarded on Stop. No real inventory/progression edits. Source synchronized to Studio; draft only, not published. Generated artifacts remain with pre-existing unrelated forest work.

## 31 October 2026 — BaukMasterTest admin access

Verified BaukMasterTest through Roblox public username API: permanent UserId11881557245. Config grants the same existing admin permissions as BaukMaster5868545923. RunCore passed including new live-ID authorization/name-spoof rejection assertions. Both places rebuilt; only the Config manifest hash was refreshed because this allowlist change has no geometry effect. Studio edit Config synchronized and fresh-clone assertions passed19:29:05; draft saved only, not published. Actual test-account login remains unverified. Live access requires later publication and a fresh server. Source/docs/test committed separately; generated places/assets remain alongside pre-existing forest work.

## 31 October 2026 — Independent Rubbish Bins and first-open introduction

Each bin now owns its own server-local contents. Records carry a stable BinLeft/BinRight identity; server range/sight resolves the actual nearby bin and rejects opposite-bin claims. Client filters entries and resets transfer selection when switching bins. Expiry/wear/charges/level/capacity rules remain. SharedBinWorld v4 replaces signed wooden boxes with tapered fluted green metal dustbins, open rolled rims and carry handles; no sign/SurfaceGui. User-visible name is Rubbish Bin.

First opening queues the user's exact introduction in Welcome: "Put items in the rubbish bin you no longer want, they will disappear eventually. Maybe someone else might want it too... One man's trash is another man's gold!" RubbishBinTipTriggered/Seen persist through ProfileCodec and reset with normal gameplay reset. Server validates the visit and acknowledgement; client retries delayed first-visit validation while the bin stays open. Other tutorial/modal priorities remain in place.

RunSharedBin independent/cross-bin/duplicate/expiry/wear/capacity checks, RunTutorials exact text/once-only check, ProfileCodec seen roundtrip in RunCore, full core suite, both builds and BakedSharedBins (against .tools/BeforeSeparateBins.rbxlx, excluding deliberately replaced bins) passed. Native18 approach and isolated cross-bin/range/sight/profile/death checks passed19:09:46. Sign-free model visually reviewed. Native tutorial validated through a real server visit after server-authoritative disposable avatar positioning (client-only anchored preview positions do not replicate), exact copy/title/text fit desktop19:12:28 and portrait399×777 at19:13:31. No real possessions/grants/resets/API changes. Play discarded, final sources synchronized and editor camera restored. Draft only; not published. Existing unrelated forest edits and generated artifacts remain in working tree.

## 31 October 2026 — Temple shared bins, verified draft

SharedBinWorld v3 places one open wooden/iron bin beside each temple side (X±31/Z149), grounded on meadow0, with approaches clear of flower beds. Both open one server-local temporary store. BinItems defines carried non-ore presentation/level gates; SharedBinService validates profile/alive/range/sight, actual possession, item/full-build level, bag capacity and exact1800second per-item expiry. Records retain pickaxe/head wear, miner paid parts, torch seconds, orb charges and wrench uses. Pending/placed/ore/entitlement inputs cannot be donated. Synchronous takes reject duplicates; partial wrench takes retain leftover uses/deadline; normal profile saves follow successful transfers.1000entry cap; contents clear at server closure. Shop provides shared/bag grids, quantity selection, countdowns and level overlays. Phone header reserves Roblox menu space.

RunSharedBin, RunCore, both builds, BakedSharedBins repeat/full prior-map preservation passed. Native18 bin floor/headroom probes passed15:19:11; isolated synthetic-wallet two-bin/range/sight/low-level/duplicate/profile/death checks passed15:19:53. Desktop screen, phone landscape and portrait401×776 layout/text/level overlay checks passed (final portrait15:28:15); native touch opened deposit popup and moved slider1→3 without submitting cosmetics. Play discarded; no real inventory grants/purchases/resets or API setting changes. Client cosmetic records were never server inventory. Physical phone and cloud rejoin remain unverified. Sources/map synchronized; draft save only, NOT published. Generated assets/places contain prior unrelated forest work and remain uncommitted alongside it; commit source/docs/tests separately.

The pending limestone v6 source/map was also synchronized. Native652 opaque perimeter,135road-join and102arch/ore/bench probes passed15:19:11; prior checks supersede the pending note below. Desktop restored after emulator review; restore captured editor camera before saving. Online place remains v243 until a new publication request.

## 31 October 2026 — Limestone-led quarry faces, native review pending

LimestoneQuarry v6 adds two manual limestone deposits (LimestoneQuarryWest/North) with cloned limestone veins/signs and full pale25stud working faces. Together with the original there are3. Sphalerite/Galena retain existing coordinates/pads/contacts but have smaller15stud dark slate host-rock bays. No additional automation pads, save IDs changed, resource tuning or progression changes. Core suite, both builds, baked repeat/preservation/face assertions and conservative head/body approach samples passed. Existing forest work preserved; generated places/assets remain with that pre-existing uncommitted work.

Studio synchronization, native floor/road-join/ore raycasts and visual review are PENDING. Two activation attempts failed with "failed to activate captured window"; no geometry source or map mutation was applied to Studio in this task. User was asked whether the desktop is available. On recovery, synchronize src/LimestoneQuarry.lua, clone/require its Upgrade in EDIT, then run tests/StudioQuarryWalls.lua and tests/StudioLimestoneQuarry.lua separately, review all3 limestone faces/low slate bays, restore the editor camera and save draft. Do not publish without a new request. Current online place remains v243. Offline bake baseline is .tools/BeforeQuarryFaces.rbxlx; tests/BakedLimestoneQuarry.luau accepts it as its argument. Supplemental tests/BakedQuarryFaceClearance.luau is not a substitute for native checks.

## 31 October 2026 — Published music update v243

User explicitly requested publication. Existing Mining Valley Studio draft published successfully at10:57:45; Studio confirmed Place published and version243. Includes shared village/descent/graveyard music. Rejoin a fresh server to hear it; existing servers were not shut down.

## 31 October 2026 — Shared village, descent and graveyard score

MusicScore defines a16-bar melody with bass/harmony and bright arpeggios. Rooms1-4 remain major/lighthearted;5-10 progressively add suspension, minor harmony, low register, filtering and reverb. Existing room11 retains the darkest variation. Village has its own brighter bed; graveyard has a sparse minor arrangement, now selected before village detection using the forest region. AreaAudio keeps a shared tick phase across3second crossfades, envelopes voices and skips missed ticks after stalls. Uses bundled Roblox tone, not uploaded instrumental recordings.

RunMusic and full RunCore passed; both tracked places rebuilt preserving existing forest work. Native Studio sample load/voice playback/bus fade passed10:21:41; temporary client-only forest region preview passed entry/crossfade/old-group cleanup/return10:23:02. No avatar movement, purchases, grants or profile changes. Play discarded and acceptance fixture removed; Studio sources synchronized, draft only. Audible artistic quality, physical phone and real-client region traversal were not assessed. Generated places already included unrelated uncommitted forest edits, so music commit contains source/docs/tests; rebuilt artifacts remain in the working tree with that existing work. Not published.

## 31 October 2026 — Seal room3 wall holes

LimestoneQuarry v5 limits passage cutouts to the actual authored road segments. Previously extending each lane60% beyond both ends removed the concave west wall behind the Copper Cart Hollow road mouth. Rebuilt the quarry shell without changing ore/pad/passage identities or any geometry outside room3, including current forest work. UpdateLimestoneQuarry now accepts a current input place rather than silently rebuilding an old pre-quarry snapshot.

Native opaque-wall audit failed28samples before the fix and passed652perimeter probes afterward; invisible anti-climb barriers are excluded so they cannot mask visual gaps. All135full-width slope/room road-join floor/headroom probes and existing96arch/ore/bench/entrance samples passed. Player-height west shoulder reviewed. Baked repeat/ore/pad/gate/other-room and whole-map-outside-room3 preservation passed against the current pre-fix snapshot. RunCore and both builds passed. Sources/map synchronized, editor camera restored, draft saved only; not published. No player/profile changes.

## 31 October 2026 — Reliable cart loading and native push attachment

Nearby owner loading no longer depends on menus, mounting or momentary Humanoid FloorMaterial. Full 3D reach/line-of-sight and100-ore capacity remain authoritative; mixed ores transfer together with overflow retained. E/native touch Push cart explicitly attaches; menus/jump release and require remount. Native massless noncolliding local welds carry art with the avatar instead of interpolating ten-Hz cart positions. Server still validates floor/headroom/sweeps, saved location and warehouse deposits. Cargo updates adjust weld offsets without moving the character assembly; Bed primary pivot tracks safe detach/parking.

RunCore and both local builds passed using current pwsh. Native StudioMinecart passed08:38:25: synthetic purchase/repeat guard, proximity load/100cap, mixed-ore loading while paused, explicit mount/remount, half-speed run/follow, jump, restore, wall guard and warehouse overflow. StudioMinecartMount passed08:40:29:90 moving/turning frames without drift, safe cargo changes, massless/noncolliding parts, detach/parking and real-avatar isolation. Desktop native prompt visually reviewed; phone touch/cloud rejoin remain unverified. No real inventory grants/purchases/resets; API settings unchanged. Play fixtures discarded, acceptance module removed from edit tree, sources synchronized and draft saved only; not published. Existing forest work preserved separately.

## 30 October 2026 — Collector art and torch-responsive forest mist

EventForest v9 replaces the collector with a layered hood/coat, readable gaunt face, belt, leg satchel and staff, preserving ForestTrader position/interaction identity. Permanent warm iron/glass village-style lantern stands off the entrance walkway. CaveLighting uses58stud unlit distance fog, smoothly expanded by nearby active unobstructed torch lights (up to~110) and entrance lamp. Detaches local Atmosphere in forest so FogEnd actually works; restores original village atmosphere/daylight on exit. Torch economy/durability and shared placement unchanged.

Return words project at the gate's world position in screen space so they remain visible through fog/trees; perspective retained, portrait width capped. Original village HALLOWEEN EVENT title remains occluded by obstacles. Core suite and baked preservation passed. Native264 floor/headroom samples passed23:34:38; final visibility fixture passed23:37:53 including obstruction, expiry, lamp and daylight restoration without grants. Projected guidance lifecycle/TextFits/viewport assertions passed23:40:20. Collector close-up and return words140studs away reviewed desktop/portrait; all temporary Play fixtures discarded. Main Studio draft synced/saved only; not published.

## 30 October 2026 — Remove decorative rocks across gate path

User reported visible rocks across the opening. They were Broken ridge stone wedges in Valley rock faces, left after original Weathered rock collision parts were removed. These have CanCollide/CanQuery false, so earlier walking/raycast checks did not detect the visual obstruction. EventEntrance v10 removes only ridge art whose full rotated bounds overlap the14stud gate walkway (near X-190..-130/Z87..103), preserving side scenery. Rebuilt both artifacts; baked inspection finds no overlapping rocks and BakedEventWorlds passed. Native player-height view(-134,5,95) verified an unobstructed opening, forest and trader at23:15:52. Source synced, map upgraded, editor camera restored, draft saved only; not published.

## 30 October 2026 — Visible, continuously walkable forest

User clarified the forest must be visible beyond the gate before crossing. Replaced isolated forest region with a continuous extension at ForestFrame(-146,0,95), facing+X/local+Z west. Forest v8/EventEntrance v9 remove the invisible event stop wall, forest front boundary and duplicate gate/spawn. WalkThrough=true disables gate movement and the fade overlay. Sky/sign change only when root crosses local Z=0; daylight returns on crossing back. Forest footprint stays inside normal Config.MapBounds.

Root cause of the previous bounce: Sprint.Step still rejected the far(-2400) forest, resetting real players to centre. Earlier isolated EventTravel checks missed the full movement loop. New StudioUnifiedGate walks a cloned humanoid through the actual gate, down the forest trail and back while explicitly running Sprint.Step and Event.Step, asserting no position jumps/teleports/inventory changes; passed22:59:39. Native264 floor/headroom probes include the village and gate join (whole-map collision filter), passed22:57:51. Core suite and baked preservation checks passed. Native outside-gate daylight/visible forest reviewed; just-inside black sky/MINING VILLAGE/no reset passed23:03:14. Portrait return daylight/HALLOWEEN EVENT one stud outside passed23:04:59. No grants/purchases; disposable fixtures discarded, API disabled. Source synced, both artifacts rebuilt, main Studio draft saved only; not published.

## 30 October 2026 — Same-place Halloween forest

User replaced the failed separate-place trial. Main place now contains the forest region under MiningValley/Halloween forest (ForestFrame -2400,0,0), no second SpawnLocation. Walking into either gate moves the existing character within the same server, briefly fades/holds for streaming, lands safely19studs inside the destination, and debounces3seconds. No TeleportService call, session handoff, inventory replacement or orb cost on this route. Full ordinary village/item services and clients remain active; spider targets/trader resolve the nested forest. Validated forest positions save/rejoin normally. Existing legacy forest cloud place remains untouched and unused by the integrated gates.

Per-player black night/mist in forest retains readable ground; held/placed torches brighten it. Local sign becomes MINING VILLAGE; leaving restores HALLOWEEN EVENT/daylight/original atmosphere. ForestTrader live bag popup works in the same session.

RunCore passed (including added forest-region saved position bounds); BakedEventWorlds preserves11rooms/pads/rockfalls and checks integrated forest/no extra spawn/fixed gate frames. Native isolated StudioUnifiedGate roundtrip passed22:32:02 with same rig/tool identity/wear/items/energy/charges, profile/ground/sitting/cooldown guards and streaming holds. Translated StudioForestSpiders passed22:32:19 harvesting/capacity/corpse/trader/red chase/lethal touch; StudioForestTorch passed22:32:58 preserving partial600second placed life/flame/light. Client forest night/sign/full controls/13+spider graphics passed22:33:49; trader popup passed; daylight/sign restoration22:35:09. Portrait night/sign/fullscreen fade passed22:37:53; portrait return22:38:33. Synthetic wallets/rigs and client preview only; no real grants/purchases, API disabled. All Play fixtures discarded; editor view retained. Final native198 integrated floor/headroom samples and all116source hashes passed22:42:14. Main Studio synced and draft saved; not published. Legacy standalone artifact rebuilt for compatibility; forest cloud editor is closed.

## 30 October 2026 — Whole-board and wider shop bench clicks

VillageClick checks the whole board bounding box first with padding; larger shop volumes cover more roofs/awnings/sides/fronts. Leaderboard client makes display SurfaceGuis passive so parchment clicks reach world interaction. Eligibility/modal/range/server transaction rules unchanged. Both places rebuilt; native62 target probes passed22:19:40 across6bench origins/full board and expanded shop edges. Actual lower parchment click opened popup while temporarily preview-seated22:21:55; portrait iPhone17Pro tap also opened it22:22. Client camera/cosmetic fixtures discarded on Stop; no resource grants/purchases. Main Studio sources synced and draft saved only, not published. Forest editor is closed; its rebuilt local artifact includes shared VillageClick update.

## 30 October 2026 — Fifty-percent larger Halloween title

Enlarged current88×14.85stud title by50% to132×22.275studs. Height48, perspective and occlusion retained. EventGate v6/EventEntrance v8. Both places rebuilt; Studio drafts synced/saved, not published.

## 30 October 2026 — Slightly larger Halloween title

Enlarged world title10% to88×14.85studs; fixed48stud height, perspective and occlusion retained. EventGate v5/EventEntrance v7. Rebuilt both places and synced Studio drafts; not published.

## 30 October 2026 — Physical-perspective Halloween title

Supersedes previous artificial distance effect: fixed80×13.5stud BillboardGui, fixed48stud anchor, normal perspective growth with approach, obstacles still occlude. Forest return styling unchanged. Native centre walkway sightline samples42/48/54studs passed; visual review from(-12,8,100) clearly readable above both shop roofs. Exact centre lies inside roofed well; opaque well roof intentionally blocks that view. Editor camera restored. Both places rebuilt/BakedEventWorlds passed; shared sources synced, drafts only.

## 30 October 2026 — Quest display priority

Ready-to-claim rows first, unfinished next, claimed bottom. Original row/claim IDs and order within each state preserved. Updates with existing100ms refresh, including warehouse deliveries. Both places rebuilt and Quests client synced in both Studio editors; drafts saved, not published. Build passed; no gameplay transaction changes.

## 30 October 2026 — Distance-aware Halloween title

Retains full nearby size/height within35 horizontal camera studs. Smoothly shrinks to50% and rises10 extra studs by150studs; obstacle occlusion remains. Forest return title unchanged. Build passed; native client20/90/150stud checks passed21:04:57–58 (width570/436/285). Preview discarded; sources synced, drafts only.

## 30 October 2026 — Halloween sign readability

Village event title now respects obstacles (AlwaysOnTop false), rises32→36studs, shrinks650×110→570×96 with proportional phone sizing, and uses darker orange/purple text. Forest return title retains its previous appearance. EventEntrance v5/EventGate v3 preserve these settings on migration. Rebuilt both tracked places; BakedEventWorlds passed. Source synced to both Studio editors, village native property assertions passed; drafts saved only, not republished.

## 30 October 2026 — Halloween forest, spiders and publication

Published both places with explicit user approval: Halloween Forest126765627359892 v4 at19:48:20.633, Mining Valley77987254689440 v221 at19:49:22.930, same universe10772407568. EventConfig enables both gate directions. New western square path/open Gothic gate/title leads to readable moonlit forest and matching return gate. Shared profile handoff preserves village position; forest coordinates never replace it.

Forest has12 black stop/start crawling spiders,4 strength per leg/eight visible legs, bag-capacity-aware harvesting, disappearing legs and5minute corpses. Larger red fanged spider chases visible nearby players and kills on contact; safe entrance. Creepy entrance trader pays5coins/leg or30legs/full three-charge teleport orb. Leg bag/persistence/death-chest flows included; no ore XP/quest credit. Forest orbs return to village with reserved-charge rollback on failed travel.

RunCore passed, including leg rules/profile/death chest and orb rollback/session handoff. BakedEventWorlds passed after final rebuild. Native map87 village/198 forest floor/headroom samples and disposable rig walking/partial torch checks passed. StudioForestSpiders synthetic rig/wallet passed19:26:00; client spider leg/corpse/fang animation checks19:30:58. Trader UI desktop810×329 and portrait401×776 bounds/TextFits/affordability passed19:36:26/19:36:53 using client cosmetics only. No real profile grants/purchases/reset; API settings unchanged. All Play fixtures discarded. Final source audits116 village/103 intended forest modules passed; cloud forest floor checks repeated19:48:07. Actual Roblox-client teleport, physical phone and cloud rejoin remain untested. Rejoin fresh servers; no forced shutdown.

Local-file Publish As stalled. Registered destination using cloud village Save As, then opened existing forest cloud place with supported Studio CLI, applied current sources/deterministic EventForest v6 and client whitelist, audited, then normal Publish succeeded. Creator Dashboard renamed destination Halloween Forest. Local preview/home windows closed; village and cloud forest editors retained. Tracked main/forest places rebuilt from src.

## 30 October 2026 — Energy recovery boost icons

Energy bar now groups bread/timer, occupied bench and current crown at the left. Wooden backrest and pale stone slab icons distinguish village10×/quarry2× benches. Independent right-anchored gold multiplier shows combined bench × bread × crown boost, including ×1 with no boosts. Capacity fraction remains current / base + crown extra. No recovery rules changed.

Build passed. StudioRecoveryBoostUI passed seven combinations at desktop334px12:59:04.415, portrait241px13:00:07.930 and compact210px13:01:13.830/160px13:02:59.444; both bench icons/all3 crowns, visibility/order, bounds, text fit and right anchor checked with local cosmetic attributes only. No real profile grants/purchases/reset; API disabled. Preview discarded, source synchronized, tracked place rebuilt and Studio draft saved only; not published. Physical phone/cloud rejoin not tested.

## 30 October 2026 — Limestone Arch Garden quarry

Room3 rebuilt as irregular dog-leg pale limestone quarry with broad walk-through arch, layered cliffs/embedded working faces, rocky floor/worn paths, moss/ferns/wildflowers, hand crane/cut blocks/broken barrow and sheltered stone Seat. Existing ores, pad/contact IDs and passage progress retained; obsolete local circular-room portal wings removed. Bench gives2× recovery, village10× remains; resting HUD shows actual multiplier. Quarry seat does not grant village shop browsing/tutorial visits. Bread/crown multipliers and natural bench-refill quest still apply.

RunCore, editable-world build and BakedLimestoneQuarry repeat/preservation checks passed. Final native96 floor/headroom samples/all3 entrances/ore reach passed12:19:48.405; cloned rig walked arch/working floor/shortcut approach and auto-seated via touch, exact2× recovery passed12:20:03.821. Desktop334px/portrait iPhone17Pro241px resting label TextFits passed12:21:00.520/12:22:06.802 using client cosmetic attributes. No real profile grants/purchases/reset; API disabled. Preview discarded, source synced, world/place rebuilt, edit camera restored, Studio draft saved only; not published. Cloud rejoin and physical phone not tested.

## 30 October 2026 — Gem pickaxe glow and minecart handle fixes

Equipped gem pickaxes16–22 now cast small coloured lights; best is range12/brightness0.65, progressively above other gem tools and far below torch34/2. Native client all22 tool checks passed; ground illumination visually reviewed in dark Bauxite cave with cosmetic sample. Previews remain unlit. Dorin’s spare is visible before purchase on track spawn; wheel spacing matches rail gauge. Only paid owner can use server cart. Menu/tutorial pause no longer leaves a release latch: server grabs within4 studs of rear handle once menu closes. Jump latch resets after horizontal separation, not jump height.

RunCore and build passed. Native StudioMinecart synthetic wallet/cloned rig passed purchase, handle grab, menu pause/immediate resume, running, follow, jump, cargo/location restore and warehouse overflow at11:11:25.460. StudioPickaxeGlow passed all22 lights and unowned cart visibility at11:14:49.836; ownership transition verified cosmetically. No real profile grants/purchases/reset; API disabled. Source synced, place rebuilt, preview discarded, draft saved only; not published.

## 30 October 2026 — Published version205

User requested publication. Studio confirmed Published new changes in Mining Valley to Roblox at08:07:08.190, followed by Place published and version205 link. Includes Dorin minecarts/nearby capacity, unified crown perks/correct energy fraction,3D overhead crowns/direct bench browsing/third-sit tutorial, slower rockfalls and bread effect inside energy bar through commit ccedc15. Rejoin a fresh server to see the update. No server shutdown requested or performed.

## 30 October 2026 — Bread effect inside energy bar

Moved active bread icon/countdown inside the left end of EnergyBar. The energy/crown text reserves its width while active; narrow bars omit optional state suffixes to fit. Presentation only; no effect-duration or recovery changes. Build passed, native desktop470px and portrait phone240px bar checks passed timer/energy TextFits and bounds using client-only bread expiry. No bread consumed or server effect granted. Source synchronized and place rebuilt; draft saved, not published.

## 30 October 2026 — 3D overhead crowns and direct bench browsing

Completed: gold/silver/bronze above-head crowns are actual welded3D metal bands with raised points/gems. Board/HUD icons unchanged. Removed floating bench Open buttons and labels; mouse-click/tap actual eligible shop buildings or wooden leaderboard while seated. Temple/workshop remain excluded. Saved BenchVisits counts separate occupied entries (capped3), and the third sit queues a saved tutorial explaining browsing while recovering.

RunCore/build passed; exact third-visit/no tick duplication/unoccupied guard and codec visit+seen roundtrip covered. Native StudioPlayerLevels passed all ranks, safe welds, replaced head/respawn/readiness. Actual bench desktop ore-shop and physical leaderboard clicks worked; portrait phone warehouse tap opened while seated. New tutorial fits desktop and was visually checked on portrait phone; daily modal priority correctly deferred it. No real currency/ore/XP grants, purchases or profile resets; Studio API disabled, no cloud rejoin/physical-device test. Changes synchronized and tracked place rebuilt; draft save only, not published.

## 30 October 2026 — Nearby minecart capacity box

Added a cart picture/count/capacity fill tile directly above Bag, shown only for the owned cart within authoritative loading range. MinecartService publishes transient MinecartInRange, using the same check as bag transfer even when full. ToolBar supplies the matching tile; shared MinecartModel.Preview renders its icon. Mobile controls move above the extra row while visible. Core checks/build passed, desktop visual and portrait/landscape phone previews checked37/100,100/100, out-of-range hiding, text fit, fill tolerance and touch reserve. Fixtures were client-only and discarded. Studio draft saved; not published.

## 30 October 2026 — Dorin minecart, slower rockfalls and unified crowns

Completed: curved Bauxite rail spur ends halfway to Limestone, with Dorin. One-time cart purchase costs20 bag Bauxite and5,000 coins, with live affordability counters/disabled button and returning-owner greeting. Saved tutorial,100-ore visual cargo, nearby owner loading, automatic warehouse deposit with overflow preservation, walk/run half speed, jump release and persisted cart position/cargo. Server owns transactions/movement. Gold/silver/bronze now use1.5/1.3/1.1 for walking, running, max energy and recovery; energy reads current / base + crown capacity. Rockfall animation slowed and permanent verge boulders enlarged.

Verified: RunCore (including cart rules and real codec roundtrip), build, baked/repeat geometry; native StudioMinecart synthetic wallet/cloned rig covers purchase,100-cap loading, running, jump release, location/cargo restoration, wall checks and overflow; StudioMinecartGeometry and78-ray StudioCopperHollow passed; StudioRockfallBreak passed at01:24:35.435. Desktop/portrait phone purchase/tutorial text fit checked with client cosmetic fixtures, cargo grows3 to12 visible chunks. All103 Studio sources matched repository at01:25:58.657; preview fixtures discarded and editor camera restored. Studio APIs remain disabled: no actual cloud save/rejoin or physical-phone test; no real profile grants/purchases/reset.

Draft save completed to Roblox at01:26:18.124. Not published or pushed. Tracked place and editable world rebuilt. Prior published version199 was observed at task start; publishing this task remains a separate user action. Unrelated TODO and public/ left untouched.

## Wider rail bay and crown leaderboards (2026-10-30)

CopperHollow v6 keeps the entrance/first30 studs at24-stud clear width, then widens the back working bay to36 studs. Bauxite faces sideways from the wall; both original Bauxite pads/contact metadata rotate with it and sit beside the rails. Ore/pad IDs, all other rooms, passage progress and the entrance sign are retained. Bake/Studio collision checks and cloned-rig walking pass.

The wooden board sits two studs lower with shorter posts. Both lists show six larger rows, with the viewer in seat6 when outside the leading six. Names scale down only when necessary; level/current-wallet money retain three significant figures. Server ranks1–3 use improved bevelled/jewel-set gold/silver/bronze crown art, also above player levels and beside crown energy in the HUD. Walking multipliers are2/1.5/1.2; running1.5/1.3/1.1; maximum energy1.5/1.25/1.1 after endurance. WealthLeaderboard alone assigns transient ranks every2 seconds, using current wallets and stable UserId ties. No saved entitlement or refill on rank gain. Rank loss clamps former excess capacity, preserving admin bonus energy. Quest walking accepts the revised maximum running speed.

Leaderboard.client renders each viewer’s own sixth seat. A bench/nearby Open button opens a responsive server/all-time tabbed popup without interrupting rest. Shared modal flags suppress other menus. Full crown energy reads100 +50 beside its crown rather than150; available base/bonus split declines as energy is spent. First approach within30 studs and first crown each trigger separate saved tutorials; acknowledgements, old saves and reset paths include both flags.

RunCore/source compilation/build/diff checks pass, including exact crown speed/capacity/loss/no-refill cases, step sampling, rank changes/joins/leaves/loading, personal six-seat selection, first-use acknowledgement and codec round-trip. Offline bakes pass repeat/fresh generation within serialization tolerance, stable pad/gate IDs/other rooms and unchanged village collision. Native StudioCopperHollow passed78 floor rays, headroom, side-face/pad exposure and both road lanes; a cloned rig walked the rail cave in/out. Native leaderboard placement passed54 path lanes and15 apron probes. StudioLeaderboard snapshots/offline names/local-current override/formatting and StudioPlayerLevels crown ranks/head replacement/respawn/ready guards pass. Desktop/portrait iPhone17Pro previews passed six full rows/long names/level100/personal sixth seat, both tabs, crown energy TextFits, bounds and new tutorial text. Actual village bench seating/Open/popup and natural gold-crown walking speed were checked in disposable Play. A daily gift auto-overlay correctly deferred the crown introduction; after closing it the phone tutorial passed.

All final src hashes match Studio, fixtures are absent, desktop/edit camera restored. Rebuilt editable-world assets and place; CrownIcon is now an eighteenth watched generator dependency for baked board art. Draft save completion observed00:33:21.198 on30 October: Saved new changes in Mining Valley to Roblox. No publish/push or real profile/inventory/currency/XP grants, paid transaction or API-setting changes. Real multi-player/live store/rejoin and physical-device checks remain pending. TODO/public preserved.

## Whole quest button attention pulse (2026-10-29)

Ready quest rewards or the unlocked chest now smoothly pulse the entire HUD button from100% to118% and back over1.2seconds, retaining gold glow and count badge. Opening the journal, hiding the button or collecting everything cancels and resets its size. Adjusted badge, bread timer and mobile energy/XP spacing to keep the expanded button clear.

RunCore/build/diff checks pass. Native desktop and portrait iPhone17Pro cosmetic previews sampled the full scale range and verified energy/badge/bread separation. Journal-open and all-claimed states reset to1; chest-ready state pulses. Phone journal text/bounds/modal checks pass. No real profile rewards, purchases or API changes; fixtures discarded on Stop and desktop restored. Both final Studio source hashes match disk. Draft save completion observed18:48:53.473: Saved new changes in Mining Valley to Roblox. Tracked place rebuilt. No publish/push; actual phone hardware/live testing remains pending. TODO/public preserved.

## Published revised quests (2026-10-29)

At the user's explicit request, published the current tested draft: expanded quest pool, gold progress bars,15/30/60-minute prize ladder,1–5 bread and pedlar purchases. Studio confirmed18:35:54.618 Published new changes in Mining Valley to Roblox, version194. No server restart or player data changes. New servers receive the update; existing saved daily sets retain their targets until the next daily generation.

## Visit durations, bread quantities and pedlar purchase quest (2026-10-29)

New visit goals select exactly15/30/60 minutes (900/1800/3600 seconds), paying12/28/64 level-scaled reward bases respectively. Larger total and per-minute payouts reward longer visits. New bread goals require1–5 successful consumptions and multiply their prior per-loaf reward by that quantity; labels use loaf/loaves. Added Buy anything from the pedlar, making14 quest types total. Eligible from level3 so discounted coin bread can complete it without Robux. Bread/torch coin purchases count only after success; the dedicated pedlar energy-drink product counts inside the durable receipt grant, excluding prompts/cancellation and receipt replays. QuestRules.PedlarPurchase updates today’s encoded progress synchronously so its receipt snapshot includes the progress. Ordinary item-shop/dwarf purchases do not count. Existing daily goals and rewards retain their saved values; new targets enter newly generated sets.

RunCore/source compilation/build/diff checks pass. Rules tests cover all100 levels, all three duration/prize pairs, all five bread quantities, fourteen eligible types, bounds/plurals, wrong-day/unready pedlar updates, synchronous progress and existing save/claim guards. Commerce tests confirm normal shop exclusion, successful versus failed pedlar bread, paid drink exact-once replay and progress present inside the receipt snapshot. Native StudioPedlarQuest verifies real bread and torch purchase logic with an isolated wallet/inventory, failed/ordinary-shop exclusions and no actual paid prompt or player grant. Desktop and portrait iPhone17Pro previews show15/30/1h labels/rewards, five-loaf progress and pedlar goal; text/bounds/modal/progress-bar checks pass, with phone scrolling reviewed. No real player money/ore/XP changes, purchases, reset, API changes or live paid/save/rejoin test. Fixtures discarded on Stop; desktop/edit camera retained. All three final source hashes match Studio and fixtures are absent. Draft save completion observed18:05:15.901: Saved new changes in Mining Valley to Roblox. Tracked place rebuilt, no world rebake. No publish/push; TODO/public preserved.

## Gold quest progress bars (2026-10-29)

Quests.client replaces plain progress text with a dark track, fixed gold fill and centred outlined current/target count. Fill follows the existing authoritative progress (minutes retain their minute counter), clamps0–100%, and remains full for claimed deliveries despite spent warehouse stock. Separate small hints retain send-at-claim and bench-recovery instructions. Increased desktop/phone row heights to fit guidance. No quest logic, generation, rewards or persistence changes.

RunCore/source compilation/build/diff checks pass. Native desktop and portrait iPhone17Pro cosmetic fixtures reviewed empty/half/full/claimed bars; exact fractions, unchanged gold colour, count overlay order, counter strings and all label TextFits pass. No real player grants/claims or API changes. Fixtures discarded, desktop/edit camera retained. Final Quests source hash matches disk. Draft save completion observed17:54:16.102: Saved new changes in Mining Valley to Roblox. Tracked place rebuilt; no world rebake. No publish/push; TODO/public preserved.

## Expanded daily quest pool (2026-10-29)

Added six types to the previous seven: walk steps, buy any eligible temple upgrade, buy a named level-unlocked pickaxe, eat bread, place a torch, and collect ores from miners. Thirteen types total. Walking is guaranteed each day; the other nine rotate among distinct eligible types, with a larger mining repeat only when the early-level pool is too small. Snapshot generation options inspect actual temple ranks/prerequisites and working non-workshop placements. Exclude maxed/currently level-locked temple upgrades, pre-level3 bread, pre-Coal torches and collection without a working miner. Existing generated daily sets/claims remain intact until the next UTC reset; no forced reroll or migration.

QuestSteps samples server-observed grounded horizontal travel every0.25seconds, three studs per step, retaining fractional distance. Dead/seated/airborne/flying/teleporting states reset sampling; respawn identities, long frame gaps and implausible horizontal/vertical displacement do not count. ShopService counters fire only after actual paid purchases, with exact named-pickaxe matching and temple-only classification. Successful bread/torch placement and actually collected miner units emit separate counters. No new remotes or client progress amounts. New rewards are documented in ECONOMY.md; no Robux goals.

RunCore/source compilation/build/diff checks pass. Expanded rules tests cover all100 levels across11 dates, all13 types, level gates, temple maxing, specific pickaxe matching, published-set preservation and existing claim/persistence guards. QuestSteps tests fractions/stationary/teleport/respawn/inactive/lag/vertical and upgraded-running cases. Actual transaction assertions verify paid pickaxe/temple successes and failure/item-shop exclusions; bread repeat prevention and miner production-versus-collection pass. Native StudioQuestTypes passed all new attribute signals, wrong/right pickaxe matching, actual grounded walking on a separate server-owned cloned character, flying exclusion, ten claims and chest with synthetic wallet only. Desktop/portrait iPhone17Pro journal text/bounds/modal checks pass, including the long Polycrystalline diamond pickaxe name. No real player gold/ores/XP changes, purchases, reset or API-setting changes; fixtures discarded on Stop. No live save/rejoin or physical-device test. All seven final source hashes match Studio and disposable fixtures are absent. Draft save completion observed17:49:41.920: Saved new changes in Mining Valley to Roblox. Desktop/edit camera retained. Tracked place rebuilt, no world rebake required. No publish/push; TODO/public preserved.

## Published daily quests (2026-10-29)

Published the tested daily-quests build at the user's explicit request. Studio confirmed17:35:12.370 Published new changes in Mining Valley to Roblox, version191. No server restart, player data change or live purchase/rejoin test. New server/rejoin needed to see the updated version.

## Daily quests (2026-10-29)

QuestRules generates ten personal UTC-day goals at first loaded login, using the starting level’s mineable ore list. Save the exact goals, rewards, progress and claims as a validated compact DailyQuests profile field. Goals remain fixed across rejoin/level-up; a new UTC day refreshes online players too. Mix two generic mining, two ore-specific, two warehouse sends, one natural occupied-bench refill, sales, deposits and5–10 minutes visiting. Server-only monotonic event counters in MiningService/Economy/SprintService drive progress; no client progress submissions or miner-production credit. Bench already-full/drink/unoccupied-seat cases do not count.

QuestService uses the existing session-locked GrantReward transaction: claim flag, warehouse deduction and gold credit share one durable profile snapshot. Two sends cannot reuse spent ores. Failed saves retain the in-memory marker just like daily gifts, preventing duplicate payouts. Ten individual claims unlock one independently claimed small chest, using DailyRewards stage5 at the day’s starting level: XP/gold plus1 orb/1 drink/3 bread. Pending supplies use existing full-bag pickup. Remote validates index and displayed day; stale-day clicks and lock waits crossing midnight cannot claim a new/different quest. Gameplay reset clears the quest journal; paid entitlements remain.

Quests.client adds a scroll/checklist button left of energy, gold pulse, ready-count badge, completion chime/toast, ten scrollable rows with progress/rewards, explicit send-at-claim wording, chest footer and UTC countdown. Shared LocalDailyActive modal flag blocks gameplay/other menus, with LocalQuestActive distinguishing this journal from the login gift; both coexist without overlap. Daily celebration supports QuestGift without consuming daily-login auto-open state. Shop suppresses duplicate chest toast.

RunCore, all source compilation, build and diff checks pass. New RunQuests covers all100 levels over11 daily seeds, determinism, allowed ores, ten varied goals, same-day/rejoin, exact warehouse spend, incomplete/duplicate/failed-save claims, chest gating, pending supplies, stale-day and midnight races. Actual ProfileCodec round-trip and bench recovery/drink/full/unoccupied guards pass. Native StudioQuests synthetic proxy passes real attribute progress signals, ten claims, send deduction and chest replay without touching real profiles. Actual first-login generation passed in fresh Play, including final sources. Desktop/portrait iPhone17Pro emulation reviewed quest HUD/list/completion/chest; TextFits, bounds, energy separation, ready count and modal isolation pass. Corrected a test assumption about ScreenGui’s negative safe-inset origin; product layout stayed inside its bounds. Cosmetic QuestGift confirms exact supplied contents/pending pickup and journal dismissal. No real player grants, transactions, reset, API-setting changes or live save/rejoin test; no physical-device test. Fixtures discarded, desktop/edit camera retained. All twelve final source hashes match Studio. Draft save completion observed17:33:25.525: Saved new changes in Mining Valley to Roblox. Tracked place rebuilt; no world geometry or generator changes. No publish/push; unrelated TODO/public preserved.

## Village balance leaderboard (2026-10-29)

Added an oak village notice board with two parchment lists, All time and Server, each capped at10. Rows display username, XP-derived level and current wallet balance using NumberFormat.Compact (three significant figures with suffix rollover). Board faces the square at(-25,0,42), beside the approach. Level never influences sorting; ties use user ID. Online values replace stale global records, so spending lowers rank immediately on the local server.

WealthLeaderboard publishes exact balances to MiningValley_Wealth_v1 only after successful durable profile saves; failed/lost-session/Studio-preview saves never publish. Writes retry and retain newer queued snapshots, with30-second per-user throttling and final-release bypass. Global reads every60seconds retain last good results on errors. Offline displayed levels read XP from the existing MiningValley_v1 profile, with last-good cache on failure; no profile writes or schema changes. Studio never accesses the live index or live profiles. Existing players populate the new global index on their next successful save; live cross-server ordering/refresh is not verified. Server display refreshes every2seconds.

RunCore, source compilation, build and diff checks pass. Tests cover decreases, authoritative online overrides, top10 versus level, loading/departure, offline XP levels/read failure, failed global reads/writes, in-flight newer snapshots, optional save-listener failure and Studio isolation. Offline scenery updater checks idempotence and unchanged existing village collision. Native placement passes54 path lanes and15 reading-floor probes. Fresh Studio Play passes actual-player wallet/level and a synthetic12-player/offline fixture (long20-character username, large money and rollover). All board labels pass TextFits on desktop and portrait iPhone17Pro emulation; wooden board/populated columns visually reviewed. No real profile grants, purchases, reset or API-setting changes; fixtures discarded. Six final source hashes match Studio. Editable bake/tracked place rebuilt; generator manifest watches17 sources. Original editor camera and desktop retained. Draft save completion observed16:57:31.819: Saved new changes in Mining Valley to Roblox. No publish/push. Unrelated TODO/public preserved.

## Faceted valley cliffs (2026-10-29)

ValleyWalls adds joined irregular triangular rock planes, deeper upper relief, sloping caps and eroded shoulders to542 quarry/cavern/trail/portal walls.211 rounded Weathered rock visuals (ridge/ore backing/village rocks) are hidden and replaced by angular ridge stones. Existing invisible/visible collision parts retain transforms, sizes, collision/query flags; only decorative visibility changes. Superseded RoomFinish strips/facets/buttresses and Hollow moss ribbons are removed. New rock art is10,786 static non-colliding/non-query/non-touch Wedge/CornerWedge parts, no scripts/lights/animation. Lower relief stays shallow for walking and ore access. World applies this last, after RoomFinish/FlowerScenery. When refreshing older scenery with a separate update tool, apply ValleyWalls last as well. Generator manifest now watches16 sources; editable bake and tracked place rebuilt.

RunCore/source compilation/build/diff checks pass. Offline updater verifies idempotence, static flags and unchanged original collision transforms/sizes/query flags. Existing BakedRoomScenery and BakedCopperHollow pass. Native Studio reviewed ground-height quarry, close rock face and broad quarry/trail silhouettes; StudioRoomFinish passed275 floor rays/34 ore faces and StudioCopperHollow passed78 floor rays, walk-in cave/headroom, three ore faces and approach lanes. New StudioValleyWalls uses a disposable query-enabled art copy:306 visible ore samples and78 walking/headroom lane rays clear. All fixtures cleaned. No player/profile changes. Desktop edit-mode geometry/visual review; no physical-device or separate-client performance measurement. Both changed source hashes match Studio. Original editor camera restored. Draft save completion observed15:06:38.368: Saved new changes in Mining Valley to Roblox. No publish/push; TODO/public preserved.

## Player levels and bench shops (2026-10-29)

Added replicated XP-derived overhead Level labels, updated on XP/profile readiness and on respawn or avatar head replacement; gold text/stroke,60-stud visibility, always on top. Bench-only local Open buttons above Pickaxes, Item shop, Sell ore and Warehouse support browsing and ordinary transactions while seated. Temple/workshop excluded. Normal camera remains free; buttons hide behind menus and return on close. Standing clears bench mode, closes remote shop and hides buttons, retaining normal nearby-counter access. BenchAccess validates the server humanoid is alive and actually occupies a tagged Seat under MiningValley with a ready profile. Shop.Near and the separate Mining.Sell range gate use that permission. Existing prices, quantities, progression and recovery remain.

RunCore/source compilation/build/diff checks pass. Added pure guards for four-shop whitelist, excluded shops, forged Resting, missing/wrong/outside/unoccupied seats, unready/dead players. Native StudioBenchShops passed actual village seating/rest bonus, four server shop permissions, excluded temple/workshop, synthetic-inventory sale and replicated level. Clicked Open Warehouse on desktop and portrait iPhone17Pro emulation; shop stayed seated/resting, buttons hidden behind menu and returned on close. Standing revoked server permission/rest, closed client bench shop and hid all buttons. Actual client overhead text fits on phone. Synthetic StudioPlayerLevels passed actual script XP update, head replacement, respawn and profile-ready suppression without real player XP/respawn changes. Initial head lifetime and server-only TextFits assumptions were corrected; final fresh Play initialization passed. No real profile grants, purchases or reset; no physical-device/separate-client test. All five final source hashes match Studio, fixtures discarded, desktop/edit camera retained. Tracked build current. Draft save completion observed14:51:57.674: Saved new changes in Mining Valley to Roblox. No publish/push; TODO/public preserved.

## Rooted flower scenery (2026-10-29)

FlowerScenery replaces all104 round blossom markers (32 flower-bed,72 meadow) with static plants: slender stems, two pointed leaves, five broad flattened petal meshes and contrasting pollen discs. Preserves positions/colours, modest height variation; all936 decorative parts anchored/non-colliding/non-query/non-touch, no lights/prompts/scripts. World.Build applies the idempotent upgrade after generation. Existing flower geometry can be refined without duplicates. Build manifest now watches15 generators. Editable bake and tracked place rebuilt.

RunCore/compile/build/diff checks pass. Offline upgrade checks104 plants, nine parts each, repeated-upgrade idempotence and unchanged surrounding collision. Native Studio reviewed bed patch and meadow close-ups, corrected spherical Part rendering to flattened SpecialMesh petals, checked static/collision flags and final source equality. Original editor camera restored. No gameplay/profiles changed. Desktop edit-mode visual review only; no device/performance test. Draft saved, not published/pushed. TODO/public preserved.

## Merchant countdowns, energy colours and shop bag counts (2026-10-29)

Both merchant models now carry a second overhead label, refreshed only when remaining whole seconds change by the authoritative encounter service. Existing schedule, dialogue/reservation holds and expiry remain; held expired visits say Leaving after this visit. Energy fill blends green at50% to red at0%, using the smoothed fraction of the player’s upgraded maximum. Two-line shop headers put money beside Bag used/capacity; pedlar balance row does too. Updates include ores, tools, miners, consumables and bag upgrades without rebuilding shop grids for header changes.

RunCore/source compilation/build/diff checks pass. Merchant harness covers initial/elapsed/held-expired countdowns. Native disposable Play passed actual header live ore/consumable/cash refresh, TextFits on desktop/portrait iPhone17Pro emulation, energy colour at100/50/25/0%, and native merchant label format/held-expiry wording. Pedlar header visually reviewed on portrait; both overhead labels reviewed on desktop. Cosmetic local state and synthetic merchant models discarded on Stop; no real profile grants/purchases/resets, desktop/edit camera retained. Final immediate-open header/second-bag refresh refinements compiled and all five final Studio source hashes match. Rebuilt tracked place. Draft save completion observed14:17:04.226: Saved new changes in Mining Valley to Roblox. No physical-device/multiclient test, publish or push. TODO/public preserved.

## Copper Cart Hollow, Bauxite rail cave and rockfall clearing (2026-10-29)

Room2 is now an asymmetric rocky quarry with two outdoor ore bays rather than a circle/three alcoves. CopperHollow version5 fills the polygon with level Rock slabs (13,417 square studs before the cave), retains the cart landmark anchor and turns its rail spur20 degrees clear of Road2. The cave is48 studs long,24 wide inside,13 clear height. BauxiteWall, both Bauxite miner pads, veins/backing and WallContact metadata are transformed into its back; BauxiteSign is on the left outside the low entrance. Limestone and Copper outcrops/pads move into the enlarged bays. Existing deposit/pad names, saved installations and road gate IDs are retained. Other ten room geometries compare unchanged. General RoomFinish dressing now also finds nested cliff faces, with correct inward-facing strata/facets in room2.

RockfallRemnants adds80 permanent shared non-colliding side boulders (eight per main-road gate) as separate editable map scenery. Shortcuts/RockfallModel now create24 tumbling/fading fragments and a brief dust puff only for a nearby personal uncleared-to-cleared transition. No replay on already-open load or hit refresh. Collision opens immediately; all fragments are non-colliding/non-query and auto-clean within1.6 seconds. Shortcut blocked walls and personal five-hit progress are unchanged.

Verification: RunCore/compile/build/diff checks pass. BakedCopperHollow checks repeat/fresh geometry, rocky floor/cave/Bauxite/sign, all saved pad/gate IDs, other rooms and80 static remnants; BakedRoomScenery passes11 landmarks/5 streams/repeat migration. Native EDIT checks passed78 room/cave floor rays, headroom/body-width paths, all three ore faces/pads and both full-width approach lanes; general RoomFinish checks passed275 floor rays across11 rooms and34 unobstructed ore faces. A cloned rig in Server Play walked in along the rail towards Bauxite and back out, then was removed. Client-only fake gate acceptance passed24 tumbling rocks/dust, loaded-clear suppression, one-shot transition, immediate collision removal, cleanup and permanent rubble persistence. Collapse and real Road1 verge boulders were visually reviewed; no real player position/progression/inventory/reset changes or purchases. No physical-phone or separate-client performance testing.

All six changed/new source hashes match Studio. World generator manifest now watches14 sources including CopperHollow and RockfallRemnants. Tracked editable bake and built place are current. Disposable fixtures discarded, desktop/edit state and editor camera restored. Draft save completion observed14:02:47.818: Saved new changes in Mining Valley to Roblox. No publish or push. Unrelated untracked TODO and public/ preserved.

## Pedlar/wrench introductions and wording review (2026-10-29; verified and draft saved)

Added saved Pedlar/Spanner tip flags across initialization, acknowledgement whitelist, codec and gameplay reset. A validated server pedlar Open triggers its introduction; LocalMerchantKind lets Welcome show only that introduction over the pedlar screen, ahead of pending starter cards, while keeping unrelated tutorials out of merchant dialogue. Gift/settings/level/daily exclusions remain. Successful wrench purchase triggers repair guidance; failed purchases do not. Copy says one wrench use plus some ores, with10 uses per wrench, without repair-cost formulas. Existing broken-drill guidance agrees. Player-facing Spanner wording is now Wrench; internal IDs and saves retain Spanner names.

Reviewed temple descriptions, pickaxe/shop/tool tips, workshop engine comparisons/repair actions/frame offers, consumables and feedback. Temple speed/recovery use plain benefits instead of raw movement/recovery values; pickaxes name the hardest ore they mine instead of Clay yield/durability points. Removed displayed machine IDs and per-hit XP formula. Repairs show resulting condition percentage and actual ore/wrench bill. Engine choices compare speed with the starter engine. Prices, quantities, level gates, durability percentages, paid-item terms and gameplay rules remain.

RunCore/compile/build/diff checks pass. Added real Welcome client logic harness covering pedlar first-visit priority, dwarf isolation, gift exclusion, acknowledgement/reopen, wrench menu context and saved seen suppression. Merchant trigger, failed/successful wrench trigger and profile round-trip checks pass. Extended native StudioTutorials is ready for eight menu cards plus the pedlar exception. Rebuilt tracked place and refreshed Config bake hash; scenery unchanged.

Completed after Windows unlocked: all16 changed source files synchronized into the existing Studio edit place and final source-hash equality passed. Native StudioTutorials passed on desktop and portrait iPhone17Pro emulation: eight matching-menu cards fit, first pedlar overlay beats pending starter tips, dwarf/gift exclusions hold, and seen/reopened screens suppress repeats. Cosmetic server dialogue event opened the actual pedlar screen; its introduction was visually reviewed over the offers. Actual temple and workshop screens were opened using client-only trigger positions; Run/Recovery/MiningSpeed descriptions and Buy Wrench caption passed TextFits checks, and the repair introduction was reviewed on phone and desktop. No real profile purchases, inventory/progression grants or resets; local fixture attributes/trigger positions were discarded on Stop. Desktop/edit mode and editor camera preserved. Final draft save completion observed12:00:35.951: Saved new changes in Mining Valley to Roblox. No publish/push; physical-device and live save/rejoin remain unverified. public/ and src/.Welcome.client.lua.swp untouched.

## Torch durability (2026-10-29)

Supersedes the earlier30-minute placed lifecycle. Each torch has300 held-equivalent seconds, burns only while equipped, and flickers during its final30 seconds. Placement retains exact remaining wear and burns five times more slowly:1500 seconds fresh, final150-second flicker; half-used placement lasts750 seconds. No placed pickup, shared server flames/light, continues after owner leaves. Storage/offline time pauses carried wear. Full spares are implicit; each partial torch is retained independently, sorted most-worn first, through saves, purchases and partial death-chest transfers without pooling/refilling or changing occupancy. Legacy torches start full. Exact synchronized deadlines prevent rapid equip toggling from avoiding wear; authoritative quarter-second maintenance handles burnout and tool rollover. Bag/shortcut bars show live remaining wear. Held flame is smaller than the ground flame. Item/pedlar prices remain1000+10 Coal /500+5 Coal.

RunCore, full source compile, build and diff checks pass; pure checks cover exact burn/pause/burnout, legacy/invalid wear, codec partial round-trip and capacity-limited death-chest transfers preserving60/120/240-second torches. Native Studio server acceptance passed real tool equip/light, pause/resume, burnout, preserved750-second shared placement, expiry/payment/placement guards and pedlar prices. Client held30-second flicker threshold and live Bag bar/caption assertions passed. Desktop and portrait iPhone17Pro emulation reviewed using cosmetic client-only fixtures; no real profile grants or purchases. Timer checks use shortened/injected deadlines, not a25-minute wait; physical-device, separate-client and live save/rejoin checks remain unverified. Twelve changed source hashes match Studio; final flame refinement synchronized, disposable fixtures discarded and desktop/edit camera restored. Draft save completion observed10:15:19.623. No publish or push; public/ and src/.Welcome.client.lua.swp preserved.

## Pedlar torch discount (2026-10-29)

Added the third pedlar offer: the same torch for500 gold +5 Coal, with original1,000/10 struck through. MerchantRequest BuyTorch requires a valid active encounter/holder, loaded alive nearby player, Pedlar kind and the shared request cooldown. Only this server route supplies the internal discount flag; ordinary shop requests retain full price. The common purchase function validates affordability/capacity, spends bag coal before warehouse and adds one torch. Same saved/native-tool/placement/lifetime behaviour.

Pedlar cards use three columns on desktop and stack on portrait phone. Pixel-sized cells avoid grid rounding wrapping the last card outside the panel; close button moved to the left for the pedlar so the admin HUD cannot cover it. Gold dwarf layout/receipt behaviour retained. RunCore/build/compile/diff checks passed, including encounter/holder/distance/profile/cooldown/Dwarf rejection routing. Extended StudioTorches passed native500/5 exact charge, mixed bag/warehouse payment and full-bag/insufficient-gold guards. Fresh final-source UI reviewed on desktop/iPhone17Pro portrait; desktop all-card TextFits/bounds passed and phone offers fit visibly within the panel. Cosmetic dialogue events only, no real purchases/Robux/profile grants. Preview discarded, desktop and editor camera preserved;3 sources synchronized and draft saved. Not published/pushed; public/ and src/.Welcome.client.lua.swp retained.

## Shared ground torches, admin drink and rockfalls (2026-10-29)

Item-shop torches cost1,000 gold +10 Coal (final user correction from100), one bag space each. Bag/warehouse payment and capacity are server-validated; purchases/invalid placement do not grant or spend on failure. Equip a distinct wooden pitch-wrapped stake and place on clear nearby ground. Exposed native Fire and warm34-stud light distinguish them from framed permanent outdoor lanterns. Server-owned SharedTorches/ExpiresAt provide30-minute lifetime, final60-second client flicker using synchronized server time and server expiry cleanup; placed lights survive the owner leaving. Unused Torches count saves/defaults to zero, participates in bag capacity, custom shortcuts, native Tools, depletion/reset/death loss and shared lost-bag transfer. Placed torches are temporary server objects, not cross-server saved objects.

Removed27 covered fixed lamps/posts and their decorative frames;25 outdoor lamps remain. Runtime generation omits underground lamps. Covered client ambient dims only beneath Tunnel/Cavern ceiling geometry, restoring the exact authored outdoor lighting on exit. Three crystal/glowcap/forge landmark lights remain dim at.4 brightness/range12. RoomFinish is idempotent; editable world/build updated without changing other room collision/floors.

Admin +1 energy drink sits directly beside +1 orb. Exact one supply, with full-bag backlog retained at item shop; same loaded-profile/admin authorization as other grants. Panel now has three rows of five columns so all13 actions fit, including fly/reset/temple controls. Native desktop/iPhone portrait adjacency and TextFits passed; synthetic native grant/full-bag/unready/later-delivery tests and live non-admin harness guards passed. No admin grants to an actual player profile.

MainRoad rockfalls use24 individual ellipsoid boulders/toe stones and progressive fractures instead of the flat cloned wall. Shortcut blocked-passage walls keep their graphics. Existing smooth32-wide anti-climb seals remain128 tall outside /52 in covered routes, extending above the rubble and into cave roofs. All boulders/fractures are non-colliding/non-query/touch; clearing disables the seal and hides all rubble. Ten rockfall signs raised above piles in generator and editable bake. Personal IDs/hits/gates unchanged. RockfallModel is shared; remaining presentation stays owner-local.

RunCore, final source/test compilation, offline bake idempotence/static/collision preservation and diff checks passed. Native StudioTorches passed final1,000-gold payment, bag/warehouse splits, missing resource/full bag/distant shop/unequipped/invalid ground rejection, shared floor placement/duplicate guard, held Tool/depletion, lost-bag recovery and1800s/final60s lifecycle. Actual server-created torch replicated into client cave view; actual PointLight flicker/extinguishing observed, desktop/iPhone portrait lit/unlit cave reviewed, outdoor ambient restoration passed. Native lighting audit found zero covered fixed lamps,25 retained outdoors,3 dim landmarks. Final84-source equality audit passed;275 floor rays across11 rooms,34 unobstructed ore faces and all10 sign positions passed. Native rockfall checks passed24 stones,18 full-width/height collision rays, damage/clear/restore, unchanged shortcut walls; actual walking and repeated jumps stopped at local Z4.4075 before the seal. Source-exact final rounded model was reviewed using a temporary fresh clone. Both desktop/phone admin and final1,000-gold shop text bounds passed.

QA corrected temporary helper assumptions and old-price/float-tolerance assertions, then reran successfully. Expected disabled-API Studio warnings remain. No real Robux purchase, API/security changes, live profile grants, publish or push. All synthetic/client preview fixtures discarded by Stop; desktop/editor overview restored, final sources synchronized and Roblox draft saved. Physical phone/multiple simultaneous clients/cloud rejoin remain release acceptance checks. Unrelated public/ and src/.Welcome.client.lua.swp preserved. Previous quarry improvements published as v160 on user request.

## Quarry and shared room finish (2026-10-29)

New idempotent RoomFinish.Upgrade adds layered slate strata, angled cliff facets/buttresses, varied rock tones and mossy outdoor crowns across11 rooms. First quarry gets worn paths to its ore faces, timber pit props with iron collars, willow-bank stones/ferns, a sample workbench and supply crates. All52 trail/room lantern cubes now have warm glass, small candle, iron frames and pitched hoods. Existing light count/range/brightness retained; no scripts, animation loops or new lights in the dressing.2,583 static decorative parts, all anchored/collision/touch/query disabled. Deposits, pads, signs, floor/collision geometry, progression and saves retained. MineLayout invokes the same module for runtime regeneration; added generator source/hash and offline update tool. Editable world and tracked place rebuilt.

RunCore passed; final RoomFinish/native acceptance script compiled. Offline upgrade verified idempotence, static flags and unchanged colliding part transforms/sizes. Native StudioRoomFinish passed275 floor rays across11 rooms and34 unobstructed ore faces, repeated after final lantern update. Desktop quarry overhead/player-height and cavern wall views reviewed; disposable client quarry reviewed desktop/iPhone17Pro portrait before the final lantern refinement, final lanterns reviewed natively in edit mode. No physical-device performance measurement. Both changed loaded sources matched disk exactly; temporary camera/player fixtures discarded/restored, desktop and original editor overview restored. Draft saved; not published. Prior toolbar update published as v158 at00:11:18.865 on user request. Unrelated public/ and src/.Welcome.client.lua.swp preserved.

## Hide empty toolbar slots (2026-10-28)

Normal toolbelt hides every unassigned/depleted shortcut and sizes its strip to visible cards; original slot numbers/hotkeys and saved assignments remain intact. Bag editing retains all ten targets. Built place and Luau compile passed. Native desktop/iPhone17Pro portrait review passed with sparse slots2/0 and depleted slot4 hidden; Bag editing targets remain visible. Client-only fixtures discarded by Stop, desktop restored. Source synchronized; draft saved. Not published for this change. Earlier miner update was published as v157 at23:06:30.825 on user request.

## Miner workshop rework (2026-10-28)

Implemented detailed shared MinerModel geometry (68-part starter,90-part endgame twin) for workshop/part selection/bag/placed machines. Crawler rollers/cleats, armoured chassis, head teeth/pilot tips, tier engine paint/power stripes and reinforced baskets. Every part choice has an exact-component thumbnail with fitted camera. New/Edit pages keep clickable model hotspots; narrow screens stack New miner and icon-bearing Buy spanner. Owner-local positional hum boosted and less heavily filtered, starts/fades within30 studs only while producing; dust/rotation stop full/broken/repair-only/distant. Artwork preview from exported actual geometry: .tools/MinerReworkPreview.png (offline rendering, not native Studio).

All22 heads unlock10–100 (H3 at18 preserves an unlock every player level); manual equipment/ore gates unchanged. Heads cost12+6×(tier−1) of one ore, retain20× full-repair output. Engines/baskets need3 escalating attainable ores. F1 costs500 coins +16 Clay +8 Copper +4 Coal; complete starter3,000 +84 Clay +28 Copper +16 Coal. Largest twin full build fits maximum ordinary storage. Mud sells for1 coin with no XP. XP-less legacy profiles retain the old head-derived level floor, preserving their migration progression despite lowered new gates.

Spanners:1,500 coins +16 Clay +8 Copper +4 Coal,10 uses, one bag space each. Positive repair consumes1 use for the whole miner, including twin heads; rejected/full/no-resource/insufficient-charge repairs consume none. Charge pooling persists and respects partial full-bag death chest recovery. F2:100 Robux for one saved workshop frame credit, two identical heads with doubled coin/ore price,2× output per engine cycle and doubled repair ores (still one spanner charge). Created real product3723402701 at100, managed pricing disabled; saved/reopened dashboard confirmed. Receipt-only grants use existing durable atomic/deduplicated path, preserve full-bag delivery and unused credits across gameplay reset. Prompts/cancellation grant nothing. No real Robux spent. Proof: .tools/DoubleFrameDashboard.png.

Edit-page Sell miner requires confirmation and pays floor(10% of historical coin payments for fitted parts), regardless of wear; no ore/Robux/frame-credit refunds. Per-part paid cash survives editing, placement/retrieval, save/rejoin and shared chests. Legacy free F1 frames migrate with zero paid cost. Wallet-full and duplicate sales retain/protect the item. Native Tool/toolbelt behaviour unchanged; spanners are used directly by the station Repair action.

RunCore/compile and model geometry checks passed: new actual Economy/MinersService transaction harness, all recipe/level access, frame credit validation/consumption,2× output/no XP, exact twin ore costs and single-charge repairs, ten-use exhaustion, failed/full repairs, historic resale/edit/swap/duplicate/wallet caps, legacy price/level migration, paid frame receipt/prompt/cancel/dedup/full-bag safety, codec and chest charge/payment round trips. Workshop exhibits refreshed offline with other scenery/camera/streaming preserved; tracked place rebuilt using tools/UpdateMinerWorkshop.luau + Build.ps1 -BakeFrom. Updated StudioMinerRepairs uses synthetic instances only; StudioMinerArt supplies44-picture native crop/gallery acceptance.

Native acceptance completed after Codex restart restored screen control. Synchronized the18 changed sources in the existing Studio window and refreshed only WorkshopExhibits; all127 exhibit descendants passed anchored/non-collision checks. Final audit matched all79 loaded scripts to disk. StudioMinerRepairs passed actual synthetic-instance purchase, twin production, one-spanner-charge/twice-ore repair, retrieval, wear-independent resale and duplicate-sale protection. StudioMinerArt passed all44 actual component pictures and fitted bounds in phone portrait. Actual workshop/New/Edit/head/engine selection and sale-confirmation layouts were inspected across desktop and iPhone17Pro landscape/portrait; portrait main/engine text-fit checks passed. No sale was confirmed during cosmetic UI review.

Added tests/StudioMinerAudio.lua; native client fixtures confirmed the bundled sample loaded and played nearby, twin geometry, silence for full/broken/distant/repair-bay machines, resume and cleanup. Temporary client menu/placement fixtures were discarded by Stop; desktop restored and editor overview preserved. Roblox draft save completed23:05:24.914. Physical phone, real paid receipt and cloud rejoin remain acceptance checks. No publish/push, Robux spend, live profile changes or API/security setting changes. Unrelated public/ and src/.Welcome.client.lua.swp preserved.

## First-interaction tutorial cards (2026-10-28)

Added seven saved one-time cards: workshop components, completed miner/placement controls, first installation/collection/online-only/no-XP production, first broken head/repair/retrieval, warehouse transfer/direct selling, temple upgrade gates/settings, and Bag/toolbelt drag/drop shortcuts. Server validates tutorial visit shop range/level; miner milestones originate from successful server actions. Acknowledgements require a triggered flag. Codec/init/gameplay reset cover every flag. Matching-menu overlays keep guidance at the interaction; unrelated cards wait, and daily congratulations retain their daily-screen exception and priority.

RunCore, build and diff checks passed, including all seven seen/pending flags in profile round trips. Seven changed sources synchronized into the existing Studio session. Native StudioTutorials passed all seven cards' TextFits, matching-menu display, seen suppression, gift exclusion and daily exception on desktop and iPhone17Pro landscape; final fresh Play also passed daily priority with a pending workshop card. Phone Got it click dismissed the card. Cosmetic client fixtures only; Stop discarded them, desktop mode restored. No real miner purchase/placement transaction or physical-device/cloud-rejoin acceptance was performed; API access remains disabled. Rebuilt tracked place. No publish/push. Unrelated public/ and src/.Welcome.client.lua.swp preserved.

## Server capacity benchmark (2026-10-28)

Added Studio-only `tests/StudioLoad.lua`, raw `tests/LoadResults-2026-10-28.json` and methodology/results in `docs/LOAD_TEST.md`. Ten loaded modules matched disk before testing. Native Studio Run, zero connected players: synthetic profiles use actual Instances/services, all43 placements (41 producing), fastest engines and deliberately beyond-gate H22 heads so every deposit works. Mixed mining/wear/energy/sales/transfers/repairs and synchronized profile capture/JSON encoding; no ProfileStore sessions/DataStore/Marketplace requests or actual user grants.

At25 profiles service p95 was13.28ms;50 was25.29ms, repeating at27.09ms over60seconds;50-profile forced production storm30.64ms;100 profiles48.99ms. Dominant bottleneck: MinersService updates all profiles in one5Hz callback. Recommend20–25 as a cautious initial planning range pending live testing, optimize/distribute miner work before targeting50. This does not measure cloud hardware, networking, full avatars/client rendering, actual join/leave or player-bound inventory listeners. Studio memory rose throughout; no memory-soak pass or production-leak diagnosis. See report for limits and follow-up.

Test finished successfully with25,710 mining hits,10,010 sales,2,002 repairs,1,920 capture/JSON encodes and all fixtures removed. RunCore/test compilation/diff checks passed. No production-source/balance/build changes, publish, push or cloud profile mutations.

## Shop scroll, saved energy, purchase chime and distinctive pickaxes (2026-10-28)

Item-shop carried-item/ore changes now refresh existing cards, rather than rebuilding the scroll. All three manual pickup cards exist once and update quantity/visibility in place. Native StudioShopScroll regression kept the same grid and CanvasPosition40 through bread, ore and pending pickup changes. Temporary local fixtures restored/discarded; no server supply grants.

ProfileCodec saves SprintService.Balance exact energy plus exhausted-recovery state. Valid zero/fractional balances and admin energy bonuses survive; missing/invalid old data defaults to the loaded maximum. Server restores immediately after profile load, before ProfileReady, preserves that state through first character setup, and retains existing full refills on later death respawns/admin reset. No offline recharge. RunCore verifies zero/decimal/full/upgraded/bonus round trips, exhaustion, invalid/legacy defaults and exact mining thresholds. Studio cloud rejoin remains an acceptance check with API access left disabled.

Background music bus0.42→0.50. Transient PurchaseSoundSequence drives a bundled purchase chime at0.65 volume/1.45 pitch. Accepted Economy.Spend, bread and newly awarded developer receipts increment it; prompted passes increment only after newly verified ownership. Ordinary join ownership, rejected requests, cancellation and duplicate receipts do not. Native normal5-coin wooden purchase observed Sound.IsPlaying=true; unit assertions cover prompt silence and receipt dedup. No Robux spent.

New shared PickaxeModel has22 unique silhouettes and adjacent contrasting palettes; material names/IDs/stats/price/wear and mining swing plane retained. Timber/hooks/chisels/hammers/forks progress to large jewelled crowns/crystal wings, with side gems on the last7 tools. Same model in shop, bag, toolbelt/drag ghosts and loot receipts. Thumbnail camera fits projected bounding corners on size/FOV changes, so large heads fit narrow cards. PickaxeVisuals builds detailed local art only for equipped player Tools, observes all characters, welds massless non-colliding/query/touch-disabled parts to the unchanged native Handle, hides/restores template parts with local Transparency, and cleans up on unequip. Maximum26 parts; no extra lights/particles/backpack art. Shared module explicitly added to Build; no world bake/config/stat changes.

RunCore/build/compile checks passed. Native full family/gallery reviewed desktop/iPhone17Pro landscape; StudioPickaxeArt passed22 unique forms/adjacent palette contrast/static flags/26-part budget and all projected bounds inside thumbnails. StudioPickaxeEquipped passed actual26-part client-only epic prop attachment, exact grip alignment, template hiding, cleanup and no duplicate geometry on re-equip, without inventory/progression grants. Normal wooden purchase/held12-part appearance checked too. Temporary previews/cash/props removed by Stop, no admin reset/API changes. Only expected disabled-API Studio preview warnings; physical phone, multiplayer observers and cloud rejoin remain release checks. Final14-source equality audit passed; native streaming remains true and the current editor overview is preserved. Roblox draft save completed15:44:10.136. No publish/push.

## Coin celebrations, product artwork, orb shop and lost-bag feedback (2026-10-28)

Confirmed coin receipts send a server-derived award/before/after payload exactly once. CoinCelebration closes the coin offer popup, queues behind other game menus, and waits for an explicit Open chest click, so the native purchase dialog can clear first. Animated hinged oak/iron chest,18 flying gold coins, responsive card and exact eased HUD count; actual cash remains server-owned and immediately credited. Display holds the old balance until opening. LocalGiftActive prevents competing menus; effects dispose after2.8s. Coin chests are removed from item-shop cards; both1/3-orb offers are sold there via existing validated receipt flow. All player-facing R$ prices now use the native Robux glyph.

PurchaseOffers loads actual Marketplace IconImageAssetId pictures. Generated compact matching small-gold-chest.png from the existing large chest and uploaded to product3722366049 through Chrome; saved/reloaded and verified in dashboard and native Play. Large art and all prices/IDs unchanged. Proof: .tools/SmallChestDashboard.png.

Death-chest contact with a full bag now gives a throttled3-second make-room toast. Partial receipts retain the collected pictures/counts, but expose only RemainingCount and SpaceLimited for leftovers. A fixed footer above the close button shows the count/reason without a remaining-item list; level-gated leftovers say to gain levels. Preserved transfer capacity, level gates, item pooling and exact wear.

Final RunCore/build/diff checks passed, including exact-once animation payload and actual Collect full-bag notice/throttle/count-only receipt assertions. Native fresh Play: item shop shows both orb offers at5/10 with Robux glyph and no coin chests; phone coin popup displays approved matching raster pictures and exact1,250/5,000 rewards at50/200. Cosmetic local receipt copies verified click-to-open, old balance held at5, hinged opening,18 visible flying coins at the sample with balance583, eventual1,255/compact1.25k, and queued loot note with17 leftovers on desktop and iPhone landscape. All cosmetic scripts/cash discarded on Stop; no real purchases, server inventory grants/admin resets or security changes. No game errors, only expected disabled-API Studio preview warnings. Physical phone and platform purchase acceptance remain release checks. Eight final sources synchronized; editor camera preserved. Final exact-source audit passed all8 changed sources; native streaming true. Roblox draft saved14:47:55.977. No publish/push.

## Coin/orb purchase shortcuts and Studio receipt delivery (2026-10-28)

Cash HUD is now clickable and opens both premium coin chests with exact comma-separated current-level rewards, saved offer floors, art and Roblox-reported prices. New PurchaseOffers client uses the existing LocalGiftActive modal guard; closes before requesting a server prompt. Empty TeleportCrystals toolbelt slots/hotkeys open single/three-orb offers when there is bag space, otherwise a make-room toast. Existing orbs still equip normally. Item shop still has only pending-orb pickup cards, no ordinary orb sales. Server RequestCoinChest works away from the shop; RequestOrb validates kind/free space and uses the same receipt flow. Prompting never grants goods.

Confirmed receipts already moved gold/orbs immediately; added explicit native Tool sync after awards. Full/partly full orb packs deliver only what fits and preserve the rest for manual item-shop pickup. Fixed the Studio case: CanPurchase permits a ready Studio-only preview profile; GrantPurchase deduplicates valid platform receipts in that temporary session without cloud writes. Live purchases still require durable state and atomic reward/receipt persistence. Stop discards Studio preview purchases. API/security settings unchanged.

RunCore passed: exact amount formatting, remote chest offer, orb prompt/full-bag guards, partially fitting packs, duplicate receipt/overflow protection, Studio-only one-time preview receipt and live fail-closed persistence. Build/compile/diff checks passed. Native fresh Play: clicking Cash opened exact1,250/5,000 coin offers at50/200 Robux; empty cosmetic zero-orb shortcut opened1/3 orb offers at5/10 Robux. Reviewed desktop and iPhone landscape/portrait; enlarged orb art and constrained long text. One initial cosmetic helper passed an incomplete shortcut array and errored; corrected to ten entries and reran successfully, no game-source error. No purchases/Robux spend, inventory grants or admin/reset during UI checks. Platform purchase acceptance and physical phone remain release checks. Restored desktop, stopped preview, edit camera preserved, synchronized7 changed sources. Roblox draft saved12:50:12.510; no publish/push.

## Ten temple mining-speed ranks (2026-10-28)

Made MiningSpeed a visible personal temple upgrade with ten ranks at levels5/13/23/34/45/55/65/75/87/100, chosen mostly from single-unlock levels. Each rank adds20% baseline speed (1.2× through3×); authoritative Duration=.7/(1+.2×rank), with rank clamped0–10. Applies to manual, continuous and auto pickaxe mining and passages; machine engine timing and per-hit awards/energy/wear unchanged. Prices start150 gold coins, grow3.5× and require64 Diamond at final rank. Existing shop gates, level-up unlock lists and All temple upgrades admin action include it through Config. Added gold-pick speed icon.

ProfileCodec captures MiningSpeedVersion=1. Old hidden0–5 ranks convert once to ceil((1.2^rank−1)/.2), retaining equal-or-higher speed; new0–10 ranks save/rejoin unchanged. Previously hidden legacy ranks do not fabricate XP when reconstructing XP-less saves. Existing XP/possessions retained.

RunCore passed including all ten durations, cap, unlocks, prices, temple-only purchase, level/cash/final-ore/cap authority, legacy migration and rejoin. Rebuilt tracked place and refreshed Config bake hash without modifying geometry. Fresh Studio Play had only expected disabled-API preview warnings; native helper confirmed.233333s at max vs.7s baseline. Actual temple card/icon/level5 overlay reviewed on desktop and iPhone17Pro landscape. Preview character moved to priest; no progression or inventory/admin grants. Play discarded, desktop restored, edit camera preserved; all4 changed sources synchronized. Draft save completed12:24:28.738. No publish/push; physical phone/live mining at max rank remains acceptance work.

## Sanctuary interior and workshop exhibits (2026-10-28)

Expanded Temple.Upgrade with jade/gold carved relief panels, dark stone dado, vaulted ribs, crystal chandelier, offering pedestals, gilded statue halo/crown/beard/eyes, detailed altar tablets and aisle/mosaic inlays. New ornaments are non-colliding. One warm shadow-free chandelier light balances the original altar glow. Final TempleArchitecture has336 descendants including its light.

Added two display-only starter machines at the back of MinersShop: one complete, one chassis/engine awaiting head and basket, plus loose cutter/basket/spanner and a warm shadow-free work lamp. WorkshopScenery reuses the exact existing shop-preview geometry extracted to shared MinerModel.Populate; component hotspots remain in MinerPreview. No owners, placements, prompts, production, sounds or animation loops on scenery. All workshop parts anchored with collision/touch/query disabled. World.Build adds exhibits; MinerModel and WorkshopScenery join the eleven checked bake generators. Baked world and tracked place rebuilt with source checks.

RunCore passed; final changed modules compiled. Offline assertions check complete/partial components and static flags. Studio EDIT reviewed sanctuary altar/walls, ceiling chandelier and lit workshop; native thumbnail helper still creates all34 original pieces. Native workshop prompt/script/collision assertions passed, and sanctuary entrance headroom plus6 stair/aisle floor rays passed. Current user camera restored. Draft save completed11:55:53.233. No publish/push or profile/admin mutations; physical phone performance not measured. Unrelated public/ and src/.Welcome.client.lua.swp retained.

## Temple roof and sanctuary finish (2026-10-28)

Temple.Upgrade replaces the split flat roofs with one pitched slate roof across sanctuary/rear chamber, closed stone pediments and side upper walls, a framed glazed skylight and gold seams/ridge. Crossed-pick crown is raised once using its recorded original CFrame. Added exterior pilasters/jade windows, entrance mouldings/seals, static crystal braziers and aisle inlay. Existing stairs, altar, priest/shop trigger, sealed sanctum door and progression retained. Upgrade is shared by Temple.Build and the editable offline bake;177 new static parts, roof/enclosure solid, ornaments non-colliding.

Compile/build/diff checks passed; offline repeated-upgrade check preserves crown height. Studio EDIT exterior/interior inspection passed, plus native roof-coverage rays at15 locations, stair/aisle floor checks at6 locations, clear entrance headroom and sealed-door assertion. Source synchronized; camera restored to its state at task start (user had moved it since prior overview). Draft save completed11:34:54.529. Baked artifact retains the stored overview camera. No publish/push. Physical phone performance not measured; no new loops/lights/particles.

## Village building finish (2026-10-28)

Filled both roof ends on all four shops and the warehouse with fitted plaster gables. Added oak trusses, ridge caps, verge/eaves trim, corner framing and braces, shuttered/mullioned amber windows on side/rear walls, counter panels/studs and sign rails. Warehouse hatch/delivery trim, temple cornice/banner hardware and open timber well trusses complete the pass. New VillageArchitecture.Upgrade is deterministic/idempotent, reused by World.Build and the offline editable bake; added to Build.ps1 generator hash checks. Existing scenery/doors/counters and saves retained. 662 anchored decorative parts, all collision/touch/query disabled, no scripts/loops/lights per part; native streaming remains enabled.

RunCore passed; final module compiled and Build.ps1 rebake succeeded. Native EDIT checks confirmed all final collision flags and twenty triangular gable halves; front/side/rear shop and warehouse views inspected in Studio. Original overview camera restored, draft save completed11:26:14.481. No publish/push. Physical phone performance has not been measured. Unrelated public/ and src/.Welcome.client.lua.swp preserved.

## Low durability colour (2026-10-28)

Shared Bag/toolbelt durability meters now turn orange below34%, and return to green at34% or above. This supersedes the fixed-green decision below. Capacity colours are unchanged. Build/compile and diff checks passed. Native Studio helper checks passed at33.9%,34%,one-third and100%, including return to green on the same card. UI source synchronized in EDIT; draft saved10:06:21.805. No publish/push; overview unchanged.

## Durability stacks, automatic swings, lost-bag receipts and jump tuning (2026-10-28)

Final source equality audit passed all72 scripts/modules; native streaming remains enabled and the current editor overview camera was restored. Roblox draft save completed09:46:37.924. No publish/push. Unrelated public/ and src/.Welcome.client.lua.swp preserved.

Pickaxes now appear once per type with a ×count in Bag and the saved toolbelt. All bag/toolbelt durability numbers were replaced by fixed-green bottom meters for the active pickaxe/orb and carried miner head. BagItems consolidates total remaining wear into full spares plus at most one partial top item. Two half-worn tools become one full tool, with no durability created; physical bag space uses the resulting count. Keep the equipped ID where possible through rollover; held Tool remains valid and automatically uses a spare. Canonical shortcuts are PickaxeStack:<kind>; old per-item slots/suppressions migrate before redundant IDs disappear. ProfileCodec loads every legacy record before consolidating and retains exact total wear through repeated saves. Death-chest pickup uses the same incoming-item function and can merge into a full bag only if no extra space is required. Future storage transfers should use Items.Pickaxe plus Rules.PickaxeSpace, not create raw records. Orb wear/save fields remain unchanged.

Fixed automatic swing presentation: server Start packets identify automatic mode, and shared SwingTiming maintains local visual phase across Hit/Start messages and late deadlines. PreRender animates independently of target scanning; Stop/unequip/death restores the grip. Awards, energy and durability timing stay server-owned; manual animation still uses the server hit deadline. Auto-run retains intent on boundary recovery; SprintResetSequence invalidates the client request cache after a server reset/respawn. Native character jump height is halved once per humanoid in either mode (power ×sqrt(.5), height ×.5).

Lost-bag pickup returns a server-derived receipt with owner display name and grouped collected/remaining items, without persistent IDs. New LootReceipt client shows a distinct brown-and-gold chest popup with pictures and scrolling lists, queues behind other menus and uses LocalGiftActive to pause controls. Partial pickups say what remains rather than implying it was all collected.

RunCore passes, including actual-item pooling/conservation/one-partial/rollover/full-bag-transfer tests, legacy save/rejoin and shortcut migration, exact public loot summaries, reset/boundary recovery and automatic/manual animation mode/timing. Built tracked place and git diff --check clean. Studio: fresh Play had no game-script errors; normal starter purchase and canonical stack equip worked. iPhone17Pro landscape showed counted four-pickaxe card, quarter wear, one-charge orb meter and miner head meter; cosmetic inventories discarded on Stop. Distinct lost-bag receipt with owner and collected/remaining lists reviewed in phone landscape; icons enlarged afterwards. Native half-jump values confirmed (35.355 power,3.6 height). Final swing probe used a normally bought real Tool with display-only automatic cycle packets (including stale deadline and repeated hits), measured1.047rad in both consecutive sample windows; no XP/ore/wear or upgrades granted. Studio API access stayed disabled. Unit tests cover auto-run respawn/boundary logic; full owned-auto-run live death/rejoin and physical phone checks remain release acceptance work. No admin reset, cloud inventory grant or Robux spend.

## Custom toolbelt and manual supply pickup (2026-10-27)

Final EDIT source audit passed all70 exact source strings; native streaming remains enabled, original editor camera restored. Roblox draft save completed23:40:01.651. No publish/push. Unrelated public/ and src/.Welcome.client.lua.swp preserved.

Replaced native Backpack UI at the user’s explicit request. Fixed first Bag/Close Bag button with item count and bottom-up green/orange (>80%)/red (100%+) capacity fill; ten separately numbered 1–9/0 item shortcuts, B bag toggle, horizontal scrolling, picture backgrounds, equipped outline and bag-open-only drag/drop/reorder/removal. Touch drag uses hold before moving; touch movement/jump controls reserve the bottom strip. Auto-fill newly acquired usable items; persist ordering, holes and deliberately removed owned shortcuts. Zero-count supplies stay grey only in the belt until removed, never in Bag; replenishing can fill a free slot again. Broken pickaxe references are pruned. ToolbeltRules validates references without granting possessions; ToolbeltService owns saved layout attributes. Native Tools still perform equip/consume/mining. Icons/counts update without rebuilding preview models for every durability/count change.

Full-bag purchased/daily supplies retain existing Pending* save keys and wait at the item shop. Green first cards show owned quantities and collect exactly one selected item per click; server validates profile, proximity, alive state and capacity. Sync/freeing space/rejoining no longer automatically empties backlog; new awards deliver only up to their newly awarded quantities. Existing pending stock remains recoverable.

RunCore passes including layout ownership/ten-slot/empty retention-removal-refill/suppression/possession-safety tests, save roundtrip and exact-one pending collection. Rebuilt tracked place; git diff --check clean. Studio fresh Play checked desktop and iPhone17Pro landscape/portrait: normal starter purchase auto-filled, real shortcut dragged from1 to3, B closed Bag with belt retained; ten-slot cosmetic preview scrolled while Bag stayed fixed, zero drink grey only in belt, native dropdown has no Inventory. Green pickup cards precede ordinary items. Read-only StudioToolbelt assertions passed at400×775 for panel separation, fixed Bag, ten hotkeys, capacity tint/fill and no empty Bag supplies. Cosmetic inventory/stock previews were client-only and discarded on Stop; API access stayed disabled, no live admin grants/reset, cloud save or Robux purchase. Physical touch dragging and durable live rejoin/purchase acceptance remain in release checklist.

## Temple automation, bags, warehouse recipes and thumbnails (2026-10-27)

User confirmed “bag”, not “pouch”: item-shop paid unlock and its feedback now say Second bag; internal SecondPouch IDs/save fields are unchanged. Doubled all20 warehouse ore recipes after their existing rounding, including128 Diamond at rank20; coin prices/capacities/cosmetic boxes unchanged.

Auto-run is one temple rank at level7 for500 coins, requiring Run rank1. Auto-mine is one rank at14 for2,500 coins. Buying either exposes responsive settings cog and owned ON/OFF toggle(s). Server validates allowed IDs/boolean/ownership/profile readiness. Both default off, persist through ProfileCodec and clear on gameplay reset. Auto-mine requests the existing timed server controller and repeats without click/ContinuousMining, selecting eligible nearby ore/uncleared passages with equipped pickaxe, remaining energy, durability and bag space. Stops on target/range/tool change, setting off, menus/focus loss/death; automatic validation failures stay quiet. Auto-run hides Run, uses purchased speed/normal energy, pauses behind modals/focus loss/seating/death and resumes at20energy after exhaustion. New All temple upgrades admin fills the twelfth two-row slot and maxes only Config.PersonalUpgrades; paid DoubleXP/storage/XP/gold untouched.

RunCore passes, including new actual-controller coroutine fixture, validated settings, purchase/prerequisite/level checks, all20 exact warehouse recipes, auto-run exhausted recovery/menu/seating, profile toggle roundtrips/legacy/unowned normalization, guarded admin grants. BakedCliffs/BakedMountains pass unchanged world/native streaming; generated place rebuilt. Studio fresh Play loaded without game-script errors; settings cog/panel visually checked desktop and iPhone17 Pro landscape, admin twelve-button layout checked. UI ownership preview was client-only and disappeared on Stop. No real admin grant/reset, live profile write or Robux purchase. Native API access remains disabled. All68 source strings were synchronized and equality-asserted; native streamingtrue; user’s original edit camera restored. Final Roblox draft save completed21:31:52.526; no publish/push.

Two 1920×1080 gameplay screenshots in assets/thumbnails/ (under0.8MB each), captured through native Studio Screenshot. Creator Dashboard uploads completed and moderation approved: village overview active on Home; detail gallery saved order existing branded cover, village, willow quarry. Proof .tools/home-thumbnail-proof.png and .tools/thumbnail-gallery-proof.png. Current browser tab is thumbnail gallery. Updated release review. No audience/access settings changed. Preserve unrelated public/ and src/.Welcome.client.lua.swp.

## Release review and polish (2026-10-27)

Full findings/acceptance checklist: docs/RELEASE_REVIEW.md. Added shared narrow-screen HUD positions and a readable three-column portrait daily calendar; level/tutorial/shop/daily modal sequencing, action guards and toolbelt hiding; longer auto-height feedback bubbles; narrow admin shortcut position; repaired pouch separator and several player-facing messages. ProfileCodec preserves >1e12 saved cash as wallet plus GoldCredit (previously the entire balance became zero), with repeat-roundtrip regression coverage. No geometry/economy changes. Updated stale documentation/checks and added StudioReleaseModals; physical corridor wall test now approaches across X from the actual walking lane rather than running along Z past a segment end.

RunCore and all three baked scenery checks pass. Studio expanded map and flowing-water checks pass (108 channel samples); physical18-rig jump check passes14 gates/four wall categories. Desktop/iPhone17 Pro landscape and portrait HUD/calendar reviewed; every portrait calendar label/long grand-chest description fits and full card is within GUI bounds. Shop warehouse all ranks/mirrors, currency gates and modal queuing pass. Normal disposable-preview walkthrough bought Wooden with starter5coins, mined1Clay through the server controller (native Tool/grip and nonoverlapping Mine/Jump checked), sold it through UI for2coins, and verified tutorial transitions. An actually earned five-minute preview gift was collected with confetti/reward popup. No admin grants/reset, real Robux spend or durable profile change.

Chrome dashboard read-only: private, Minimal rating complete; identity/2FA/Kids fee complete;250 highly engaged players incomplete and under16 access still gated. Ten IDs/prices correct,7 public-listed offers (3passes,2coinchests,2orbproducts); merchant offers and normal drink unlisted; native public-shop buttonoff. MaxPlayers50 has no load-test evidence. Icon/one detailthumbnail present, homepage thumbnails/video absent. Last7day error report0/no-data; performance has insufficient traffic. Latest published version123; latest polish is saved draft only. Final UTF8 source audit Missing[] Changed[], native streamingtrue, EDIT. Camera restored; Ctrl+S completed16:53:58.298. Generated place rebuilt; no agent publish/push. Preserve unrelated public/ and src/.Welcome.client.lua.swp.

## Alpine mountain backdrop (2026-10-27)

Replaced the two groups of four plain Distant alpine peak wedges with Aerophagia’s free Mountain model11386636281: two textured MeshParts with SurfaceAppearance, rocky spires/green slopes/snow tips. Added six broad low SpecialMesh sphere foothills joining the village garden banks and burying flat stock bases. Peaks at(-235,400) and(230,435), scaled4.4/4; eight static scenery parts total, no collision/query/touch/shadow casting, automatic render fidelity. Source store reports11,222 triangles/2 MeshParts. The other initially acquired free pack2884964461 was inspected only in browser and is not used in the game.

assets/AlpineMountains.rbxmx contains only two inspected meshes/appearance maps, no scripts. Build embeds templates into ServerStorage and merges shared strings with prefixed referents. New MountainScenery.Upgrade is repeat-safe; VillageDetails calls it for fresh worlds. tools/UpdateMountains.lua and tools/BakeMountains.luau cover Studio and offline scenery-only migration. MountainScenery added as eighth watched generator. Credit/licensing link in assets/ALPINE_MOUNTAINS.md. Native asset preload completed with zero failures; client Play confirmed both streamed meshes, desktop/player-height and iPhone17Pro landscape visuals reviewed. Phone preview .tools/mountains-phone-preview.png; acquisition proof .tools/alpine-mountain-owned.png.

RunCore, BakedMountains, BakedCliffs and BakedRoomScenery pass. BakedMountains also compares all other parts/collision to .tools/BeforeMountains.xml, within binary-save precision. A full Studio export had pre-existing cave-puddle placement differences from the tracked bake; the final artifact instead applies only mountain changes to the old tracked world, retaining its other geometry. The loaded Studio scene retains its pre-existing other edits. User’s current editor camera was captured/restored; generated place retains explicit OverviewCamera.json bookmark. No profile grants/reset or agent-triggered game publish/push. User independently published v123 during work (observed in Studio output); latest metadata/source cleanup saved as a draft afterwards. Unrelated public/ and Welcome swap file preserved. Commit includes regenerated place and scenery assets.

## Tutorial guidance and daily gift celebration (2026-10-27)

First ore tutorial now explains XP and improving mining; first sale explicitly points to the level4 pickaxe. Existing level-up celebration has a special first level-up (1 to2) card with the temple priest/click-and-hold hint and future unlocks. It waits for dismissal, scales compactly on short screens and reserves native toolbelt space. No extra tutorial save flags or duplicate level-up popup.

Daily present/countdown or tick sits immediately left of coins, using a slightly wider27% top-right group; money and warehouse occupy the right remainder. No long daily label. Successful DailyService claims return the actual awarded reward table; Server sends it via Feedback DailyGift exactly once. Daily UI closes the calendar and shows matching XP/coin/chest art, awarded amounts and supplies, a full-bag waiting note, confetti and a dismiss button. Shop suppresses the redundant generic toast. Rejected/duplicate claims return no reward payload/celebration. LocalGiftActive blocks mining, consumption and running, hides the native backpack during the modal, and suppresses other tutorial overlays. Level-ups queue behind the calendar/gift rather than being lost underneath.

RunCore passes, including exact reward payload vs actual grants across all10 days, early/repeated rejection and chest pending items. Generated place rebuilt. Studio iPhone7 landscape first ore/sale TextFits passed; final first-level card text fits and button is above the toolbelt. Present/coin/warehouse spacing and labels fit. Grand-chest cosmetic Feedback preview closed the calendar, displayed all supplies/full-bag note, hid the toolbelt, showed confetti and dismissed correctly. Desktop XP gift uses XP artwork; a client-only level-up queued until dismissal and then displayed correctly. No real reward claim, inventory/XP grant, admin reset or DataStore access change; previews discarded on Stop. Final sources synchronized; Studio draft save completed. No game publish/push. Edit camera, unrelated public/ and src/.Welcome.client.lua.swp preserved.

## Three-charge teleport orbs (2026-10-26)

Each orb now lasts three successful teleports, then expires. Rules tracks counts of partly used one/two-charge orbs separately from total TeleportCrystals; full orbs are inferred. Lowest-charge orb is used first. New rewards/purchases/pickups/admin grants start full; legacy saves also start full. Codec stores normalized wear; death chests preserve wear even on partial pickup into a nearly full bag. Reset/death clears carried wear. Cancelled/interrupted teleports retain charges. Native stack and bag card show next-orb charges and refresh even if total count stays unchanged.

RunCore passes including nine trips/three orbs, mixed wear, codec roundtrip, partial death recovery and native tool charge updates. Studio isolated actor passes all three teleports and one expiration, twenty grass spawn/expiry checks, no real inventory grants/reset. Desktop bag and iPhone17 Pro landscape card inspected; TextFits and live 2/3 to1/3 refresh pass. Source synchronized and generated place rebuilt. Both public Roblox descriptions now specify three charges per orb, pack nine trips. Prices remain5/10. No real purchase. Browser proof .tools/orb-three-charges-proof.png and .tools/orb-three-charges-pack-proof.png. Studio draft saved; no publish/push. User edit camera and unrelated public/ preserved.

## Daily chest orbs (2026-10-26)

Day5 small daily chest now additionally grants1 village teleport orb; day10 grand chest additionally grants3. Other days give none. DailyRewards returns explicit Orbs count; DailyService queues PendingTeleportCrystals inside existing atomic GrantReward claim, then uses capacity/alive-safe delivery. The full-bag claim message includes pending orbs. Existing saves already preserve this pending key. Chest descriptions list the orb quantities. No retroactive reward for already-claimed days.

RunCore passes, with all100 level chest counts, non-chest exclusion, full-bag backlog and duplicate/failed-save chest claim checks. Built tracked place. Final daily sources synchronized into Studio; desktop small chest and iPhone17 Pro landscape small/large descriptions pass TextFits and visual checks. Cosmetic client preview only; no real reward claim/reset/grant. Studio draft save completion confirmed. No game publish/push; unrelated public/ preserved.

## Village teleport orb and cave splash (2026-10-26)

Implemented the requested server-shared30-minute grass pickup with normal DroppedItem five-minute expiry, capacity-safe atomic collection, counted native tool, bag card/graphic, saved carried and pending inventory, shared death-chest capture/recovery and server-validated two-second teleport to CampSpawn. Consumption occurs only on a successful teleport, with alive/equipped/duplicate/cancellation/death/reset guards, native destination streaming and location capture. Nearby clients render departure/arrival rings and spiralling sparks with a soft sound. Cave drips play bundled impact_water.mp3 quietly within22 studs; invisible ripple persists2s so audio tail can finish.

User corrected faceted crystal design to polished mystical crystal ball, then renamed it Village teleport orb. Final CrystalModel has glass sphere, opaque tinted heart (transparent interiors disappear through Roblox Glass), highlight, low-rate mist/vortex particles,8 curved aura beams and one small shadowless light. UI preview and bag card match. Internal TeleportCrystals/PendingTeleportCrystals/TeleportCrystalTool/product keys intentionally remain stable. Guarded admin +1 orb queues pending if bag is full; panel now6 columns and still2 rows.

Created real products3722507768 (1 orb /5 Robux) and3722508373 (3 /10), managed pricing disabled. Both renamed, given generated crystal-ball pictures and explicitly published into the public Shop ONLY; custom item shop/temple have no orb purchase card. Browser proof .tools/orb-public-shop-proof.png. Receipt awards use existing atomic GrantPurchase and profile codec, preserve paid overflow through rejoin and never affect dwarf offers/gold. No real purchase was made. New PNGs in assets/purchase-icons/.

RunCore passes (including new receipt/retry/full bag, native tools/count, codec, death recovery, teleport/timer/cancel and admin permission/pending tests). Built tracked place; BakedCliffs passes unchanged geometry/camera/native streaming. Studio isolated native actor test passes20 actual grass spawns, expiry tag, fixed CampSpawn arrival, one consumption and anchor release; no real player profile altered. Final polished orb inspected on iPhone17 Pro landscape emulator; two-row admin +1 orb panel passes screen bounds and label checks, bag card/viewport/count passes. Cosmetic local-only inventory preview restored; no real profile grants/reset. A temporary control issue came from a command helper retaining the old Studio window; recovered by passing current window983088 explicitly. All final sources synchronized; Studio draft save completion confirmed (Saved new changes in Mining Valley to Roblox). User edit camera retained, runtime previews removed. No game publish or push. Preserve unrelated public/.

## Cave puddles and occasional drips (2026-10-26)

Replaced five blue rectangular cave pools with ten small irregular dark reflective puddles, one beneath each ceiling stalactite. Scenery.CavePuddles is repeat-safe and called by fresh MineLayout and existing-map Upgrade. Five overlapping flat rounded lobes per puddle have slight height offsets to prevent coplanar flicker; all cosmetic/noncolliding/nonquery. CaveDrips.client watches streamed attachments and emits one falling drop every random3–5s only within140 studs of the camera, then an expanding fading circular splash. Client-only parts expire within2s; no server replication/custom streaming.

Changed sources compile; BakedCliffs and BakedRoomScenery pass. Studio EDIT raycasts pass all10 landing positions on Room floor; play observed6 drops in12s nearby with no effect errors. Existing Studio edit sources and puddles synchronized; user camera restored before draft saving. No gameplay balances, grants/reset, game publish or push.

# Handoff to the next Codex session

## Flowing water surface (2026-10-25)

RoomScenery version4 adds64 translucent water surfaces with downstream metadata and two native Beam layers each, using bundled smoke_main.dds as soft moving ripple/foam texture. Water muted36/83/90, transparency.34, reflectance.04, visible pebble beds/darker wet banks. Removed static glint bars. Native texture scrolling1.8 studs/s on level sections and6 on drops; positive TextureSpeed moves Attachment0 to1, never uphill. Basin direction is toward spring spillway. Six beam segments are required for four-keypoint fade (one segment made both transparent endpoints interpolate invisible, fixed during preview). No scripts/frame loops/custom streaming. Glass preview was too opaque/glary, reverted to translucent SmoothPlastic.

BakedRoomScenery and live StudioRoomArt assert all64 surfaces/two beams, downstream attachment order, visible fade segment count, correct speed and faster drops. Saved modern TextureContent is supported by Lune test fallback; legacy Texture accessor works in Studio. BakedCliffs still passes unchanged camera/streaming/barriers. Desktop spring/passage and phone landscape surfaces inspected. Source/scene synced; captured camera restored; final draft save completion confirmed. No profile changes/publish/push.


## Rock-face rivers and passage channel (2026-10-25)

RoomScenery version3 extends all five room streams to two actual wall blocks each, with dark rock-mouth panels and stone arches/jambs; spring source enters raised basins. Select nearest unused physical Quarry/Cavern wall, not ideal circle coordinates (mouths must not fall into a passage opening). Store StreamEndpoint metadata. New PassageStream connects existing Greenstone/ironwood water via room arcs and Road5 left edge atX=-11, with noncolliding gravel banks/glints. Native streaming and all progression/gates unchanged. Room5 flat floor overlaps the slope: analytic cylinder-edge intersection inserts a tiny cascade at the rim so water never disappears under its floor. MineLayout calls ConnectPassage after room creation; Upgrade replaces the channel repeat-safely.

BakedRoomScenery passes10 mouth endpoints/6+ passage segments/alignment/static budget/repeat migrations; BakedCliffs passes unchanged walls/gates/bookmarked camera/streaming. StudioStreamConnections checks raycast hits against actual wall faces (filter excludes overlapping invisible shields), passage side clearance,108 supported water samples including cascade. Full live EDIT ExpandedMap audit passes. Desktop passage/ironwood visually inspected; no physical-phone FPS claim. Sources and geometry synced in existing Studio edit; captured user camera restored and final draft save completion confirmed. No publish/push/profile changes.


## Eleven-room art and streams (2026-10-25)

New RoomScenery module replaces all11 landmark assemblies with detailed themed props, especially willow32 curved hanging leaf strands (160 segments/320 lance leaves), roots and arched boughs. Wagon has rails/sleepers/wheels/straps/cargo/shovel; arches segmented/weathered; hoist braced with pulley/rope/staved bucket; spring has connected basins/cascades/outlet; red ironwood, curved fossil ribcage, pointed crystal organ, spotted glowcaps, forge/anvil/tools and Stonebridge arch/crest/rubble. Five shallow streams in rooms1/3/5/6/9 with gravel/reed banks, current glints and seep rocks. Retuned cavern pool material to avoid glass glare. Water remains decorative over intact floors; no swimming/gameplay changes.

1214 static cosmetic parts total, all anchored/noncolliding/nontouch/nonquery; willow strand/leaf shadows disabled, no dynamic scripts or additional lights. Native streaming retained. MineLayout delegates only its landmark function; Build now tracks RoomScenery as seventh scenery generator. tools/UpdateRoomScenery.lua is repeat-safe landmark-only migration using a fresh module clone (Studio requires cache modules). Old duplicate-name children are unordered: use unique anchors or all-part centroids/known crystal size. A fossil frame issue was caught during visual review and fixed before final build; BakedRoomScenery/StudioRoomArt now assert exact room-floor height, upright axes and protected alcove radius.

RunCore passed; final changed modules compile. BakedRoomScenery passes all11 aligned landmarks,5 streams, leaf structure/static budget and repeat migration. BakedCliffs passes unchanged784 shields/14gates/camera/native streaming. Actual Studio EDIT full ExpandedMap raycast audit passes after final art, including paths/floors/ore/drill access. All11 landmarks visually inspected desktop, willow/spring on iPhone17 Pro landscape emulator. No FPS or physical-phone performance claim. Source and geometry synchronized into existing Studio; review camera restored and final draft save completion confirmed. No purchases/grants/profile reset/publish/push.


## Public coin chests, Double XP and warehouse boxes (2026-10-25)

User chose50/200/500 Robux and permanent XP. Created real products SmallCoinChest3722366049 and LargeCoinChest3722366319; DoubleXP pass2053788192. Configured prices and disabled managed pricing, uploaded chest artwork and new code-drawn XP picture. Published ONLY public shop catalog listing changes explicitly requested by user: all three Listed; existing merchant/drink products remain unlisted. No game publish. Proof .tools/new-shop-listings.png.

Chest rewards use quarter of level-equivalent dwarf value (rounded up) for small, four times small for large. Receipt-level calculation supports public purchases; saved per-product quote floors protect in-game quotes after disconnect/reset. Atomic receipt history/gold credit, overflow preservation, no XP, no dwarf encounter/quote interference. Double XP verified by Roblox ownership on join/purchase, doubles successful mining XP only. Daily/admin unchanged. Cards in item shop / temple respectively.

Warehouse20 coin/ore ranks now add100 ore capacity and exactly one cosmetic box; base100 no boxes, maximum2100 or4200 with double shelves. Four rows of five; paid back shelf mirrors all owned front boxes. Removed depth extensions. Existing ranks/capacity/ores preserved. Costs1.75x, staged local ores1..19, final64 Diamond; required levels6..100 retain all former warehouse milestones so every level2..100 still has an unlock. Fixed maximum-rank warehouse quote indexing (previously max-rank shop refresh could throw).

RunCore passes, with added external/repeated/delayed chest receipt/dwarf isolation, XP entitlement and doubled hit, quote save/rejoin, all100 chest scaling and all21 warehouse capacity states. Targeted commerce rerun after pass-check isolation passes. Built tracked place with official Lune shelf migration preserving surrounding world/camera/native streaming; BakedCliffs passes. tools/UpdateWarehouseShelves.lua is repeat-safe EDIT migration. StudioShopWarehouse PASS desktop and iPhone17 Pro landscape, all ranks and mirrors/noncolliding props; item/temple phone cards and four rows visually inspected. Reversible client preview only, no admin grants/reset or purchase prompts. Sources/geometry synced in edit and draft saved; final CommerceService pass-check refinement synced and draft save completion confirmed. Real money/durable cloud purchase remains untested. Publish updated game code before live testing.


## Temple expansion (2026-10-25)

Run now has30 ranks (18 to81 studs/s), Endurance20 (+45 each, max1000), Recovery20 (same old maximum3.6483/s). Removed bench multiplier copy; sitting mechanic unchanged. Explicit rank unlock schedules fill every player level2..100 together with other upgrades; final Run98/Endurance99/Recovery100. Endurance doubles in price each rank: final262,144,000 coins, all ranks524,287,500. Other final ranks retain64 Diamond requirement, now tied to MaxLevel rather than rank10. Old Recovery saves migrate two ranks per old rank once via TempleUpgradeVersion=1, preserving their rates; Run/Endurance owned ranks stay intact.

RunCore passes including every-level coverage, caps/costs/transactions and all old Recovery ranks migrating and rejoining without doubling twice. Config baked into the existing editable world and tracked place rebuilt; BakedCliffs passes, overview/native streaming retained. Config/Progression/ProfileCodec synced into Studio edit and draft save confirmed. StudioTempleBalance PASS on desktop and iPhone17 Pro landscape: actual temple cards/caps/copy and max stats; temporary client attributes/position only, no purchases/admin grants/reset or persistent profile changes. This draft save also includes the preceding quiet Level100 fix; its separate regression remains unexecuted. No publish/push.

## Quiet admin level100 (2026-10-25)

Level100 button signals HUD locally before its server request to clear queued/current celebrations and suppress only the exact maximum-level XP jump for five seconds. Intermediate XP gains still celebrate; LevelUp explicitly cancels suppression, and profile reset clears it. No progression/permission changes. StudioSilentLevel100 is a guarded reversible client-only regression: normal popup, shortcut clears popup/queue, normal popup works again; never invokes an admin grant.

Both changed clients compile; tracked place rebuilt and both sources synced in Studio edit before starting preview. User actively tested admin grants/gameplay during preview; repeated native input-interruption guards prevented executing the automated client regression. Do not claim that test passed. Leave their active preview alone; draft save after Stop remains pending. Source/build/commit retain the change. No publish or profile edits by assistant.

## Admin coin grant and level100 (2026-10-25)

Admin Money now adds100 million coins. Added server-validated Level100 action setting XP to level100 threshold, preserving surplus XP if already capped. New Level100 button directly beside LevelUp. Rearranged remaining actions into exactly two rows of five (Fly/reset move to final two slots). DebugLiveAssertions covers unauthorized/unready rejection, level100 threshold/surplus and100-million grant.

RunCore and build pass. Both sources synced in Studio edit. StudioAdminLayout verifies labels/adjacency/ten unique slots with no grants/reset; desktop and iPhone17 Pro previews checked. The money label assertion strips rich-text tags before matching. No profile changes, publish or push.

## Running energy halved again (2026-10-25)

Latest user request halves drain again: Config.Energy.Drain now1.25/s (was2.5), so a base100-energy bar lasts80 seconds of running. Updated rounded HUD and exact fractional server-energy assertions plus StudioFeatures expectation. No mining/recovery/speed changes.

## Five-minute daily gifts (2026-10-25)

Added shared DailyRewards, server DailyService and Daily.client. Server counts online seconds per player, persisted per UTC date plus first lifetime300 seconds. One claim per date; consecutive claim stages1..10 reset after a missed claim date or completion. Track XP/coins alternating, small chest on5, grand chest on10. XP uses10% of current level's full next-level XP span, coins10% of CommerceRules.ChestGold(level); day10 uses20% of both, rounded up. Day5 adds1 drink/3 bread, day10 adds3 drinks/5 bread. No fixed XP/coin amounts in the UI. Claim marker/rewards share ProfileStore.GrantReward's existing session/save lock; save failure retains in-memory marker and autosave retries without duplicate grants. Added saved PendingBread and capacity-safe mixed drink/bread delivery; bag shows waiting supplies. All daily state and first-five-minute hint reset with admin gameplay reset (paid entitlements/receipt ledger preserved).

Daily screen auto-opens when ready, shows ten cells with dim future/solid claimed/glowing current gift, coin/chest previews, countdown and selected gift contents. DisplayOrder105 puts it above admin100, below Welcome110. Daily first-five-minute hint has priority over other intro hints and appears above this screen. Existing Shop menuCore also watches LocalDailyActive to hide/restore native toolbelt without conflicting shop state; mining/drinking/running controls respect the daily modal.

RunCore passes, including new RunDaily rules/service tests (300s, same-day progress, date rollover, all10 days, missing day, duplicates, failed save, claim crossing midnight, all100 reward levels), real ProfileStore marker/reward atomicity/rejoin tests, full-bag mixed chest delivery, and daily fields/tip/backlog codec round-trip. StudioDailyUI uses only reversible client display attributes in guarded disposable preview; verified state/first-tip layering, chest/coin pictures and toolbelt hiding. iPhone17 Pro landscape and desktop previews inspected; PASS DAILY UI confirmed from actual client test result. Tests use unique fake calendar days so repeat preview runs can auto-open again. No purchases/admin reset/profile grants for testing. Final Daily.client DisplayOrder105 source synced in edit and draft save requested. No publish.

## Warehouse capacity HUD (2026-10-25)

Hud.client adds WarehouseBar directly beneath Cash, same aligned width, with “Warehouse used/capacity” and clamped proportional fill. Green through80%, orange above80%, red at/above100%. Uses Rules.Count and authoritative replicated capacity/DoubleShelvesOwned; subscribes to ore values, child additions/removals and capacity/shop changes. Hides with gold while shopping. Source synced and place rebuilt/compiled. StudioWarehouseHUD uses reversible client-only storage/attribute snapshots to check empty/33/80/81/100/overflow plus paid and coin capacity changes; desktop and iPhone17 Pro previews checked. No inventory/profile purchases or publish.

## Consumable motions and first-use hints (2026-10-25)

New Consume.client plays cosmetic hand-to-mouth loaf/can motions with crumbs/bubbles only after server-confirmed use, caching equipped geometry so the last item remains visible during the motion. Cleans up/restores arm joints after 1.4 seconds and on death/respawn. Commerce confirms kind/sequence; rejected/stacked use triggers neither visuals nor tips. Sprint HUD shows minutes:seconds beside active bread. Bread first-use hint follows eating; automatic warehouse deposit and actual pickaxe break trigger their own pending tips. Welcome queues these behind initial progression/energy tips, waits for shops/merchants to close, and keeps mobile text above native toolbelt. All three pending/seen states persist through ProfileCodec and clear on admin gameplay reset. No paid entitlement/profile changes for testing.

RunCore passes including new rejected/accepted consumption and pending/seen profile round-trip assertions. StudioConsumables uses temporary cosmetic props, client-only attribute/camera snapshots and restoration; tests both last-item motions, cleanup, three tips, countdown tick/expiry. Desktop preview visually checked; iPhone17 Pro landscape test PASS confirmed from LogService. The initial exact-second timer assertion was too strict across a wall-clock tick, so it now accepts 44/45 before verifying a subsequent decrement. Temporary fixture folder removed from ReplicatedStorage; sources synced and Studio draft save requested. No publish.

## Half running energy cost (2026-10-25)

Config.Energy.Drain reduced from 5 to 2.5 per second while moving/running. Base full energy now lasts 40 rather than 20 seconds of running. Updated exact-energy regression expectations, StudioFeatures expectation and accepted design. RunCore passes; baked Config updated without changing scenery.

## Remaining entrance bridge overlap (2026-10-25)

User still saw flicker after apron fix: Village trail connection was also coplanar with Meadow, extending to Z=23. Trimmed bridge to Z=-1..10 (size28x4x11, center0,-2,4.5). Source and existing Studio geometry synced; user camera retained. Expanded seam regression includes this bridge and 35 floor raycasts spanning both sides of entrance. Full StudioExpandedMap passes. Rebuilt baked place with official Lune migration. No publish/profile changes.

## Entrance floor flicker (2026-10-25)

Removed coplanar rock/grass overlap at the valley entrance. Entrance apron now ends at meadow edge Z=10; the two village passage landings sit 0.12 studs beneath the meadow. MineLayout and existing Studio edit geometry synced; baked map rebuilt through official Lune migration, preserving scenery and bookmarked baked camera. StudioExpandedMap adds apron separation, 15 seam floor raycasts and both landing-depth assertions; full Studio audit passes. RunCore and BakedCliffs pass. User's current entrance camera retained; no profile changes or publishing. Unrelated public/ untouched.

## Complete pickaxe catalog (2026-10-25)

Shop.client no longer skips tools after the first locked pickaxe. All22 catalog entries render in the scrollable grid, retaining shared per-item level-needed overlays and red resource shortages. Unlocked costs omit the unlock requirement. Updated CURRENT_DESIGN and PROGRESSION_LOGIC to supersede old next-locked-only rule. Source synced and rebuilt/compiled. Actual Galaxy Tab A9+ Studio client verified all22 rows exist and each lock overlay matches current level; future pickaxe rows visually present. Disposable preview position guarded/captured/restored, no purchases/progression edits. No assistant publish.


## Embedded ore deposits (2026-10-25)

Moved all34 complete ore assemblies back into matching cliff faces: reach63.5 in first quarry (was53),47 elsewhere (was37). Faces project2.5/1 studs from cliff interiors; first quarry needs extra1.5 clearance because portal shoulders otherwise occluded three edge rays. Moved34 signs,68 flank rocks,40 miner pads and their WallContact attributes with deposits, preserving stable wall/pad IDs. All510 coloured chunks now localZ-1.92 (was-2.3), emerging0.095 studs from the host face instead of floating0.125 studs away. Source MineLayout and existing editable Studio scenery synchronized. Clay/Coal transition visual checked in the user’s current Samsung tablet preview; current quarry camera/view retained. StudioExpandedMap PASSES all floors/lanes/ore-face raycasts/drill contacts plus new depth/partly-buried-chunk assertions. No profile edits or Play needed. RunCore, Build and baked cliff/camera/streaming checks pass.

Used official Lune collision-preserving assembly translation (.tools/EmbedOreDeposits.luau -> .tools/EmbeddedOreBake.rbxlx -> Build -BakeFrom), matching generator params; retained all other scenery/bookmarked baked overview. Existing Studio window is now1707x985, command bar y969 (old y871 wrong); use fresh state before input. User actively uses/publishes Studio, causing occasional input interruptions. No assistant publish; final draft save requested. Unrelated public/ untouched.


## Tablet Mine button clearance (2026-10-25)

UI.TouchAction has opt-in avoidJump, enabled for MineOre (also Eat/Drink through same action). Calculates desired button rectangle in screen coordinates against actual native TouchGui JumpButton bounds; on overlap moves center40px above jump top (56px action plus12px gap). Recalculates with viewport/layout changes; existing phone/nonoverlap positions retained. UI and Mining sources synced to existing Studio edit place; Build and both changed sources compile. User actively used Studio/published while trying to select tablet simulator; repeated input-interruption guard prevented completing tablet visual QA. Do not claim physical/tablet preview passed. No assistant publish. Unrelated public/ preserved.


## Bag full popup (2026-10-25)

Shop.client monitors total bag usage against current combined capacity in existing0.1s UI update after ProfileReady. On nonfull->full, displays exact “Bag full” in existing top translucent Toast; no repeat while full, rearms below capacity. Brief ore-award priority guard keeps final +ore feedback from immediately overwriting it. Native toolbelt unchanged. tests/StudioBagFull.lua PASSED real client exact-capacity/no-repeat/refill checks, with guarded disposable-preview client-only Clay snapshot restored. Desktop and iPhone17 Pro landscape bubble visually verified above gameplay/toolbelt; original inventory/welcome states restored before Stop. Source synced in edit, draft saved, tracked place rebuilt and RunCore passed. No publish/push; public/ untouched.


## Energy bar copy (2026-10-25)

Removed the unpurchased-run “Run locked” suffix from Sprint.client energy bar. Running/resting indicators and purchased desktop Shift hint retained. Source and tracked place rebuilt/compiled, Studio synced and draft saved; no publish.


## Gold coins and level lock overlays (2026-10-25)

Replaced game dollar symbols with gold ◉ coin glyphs in HUD, shops/selling, pedlar, gold chest, feedback/admin rewards, ore signs and village exchange emblem. UI.GoldText/BindGold colour just currency amounts gold or shortage red and preserve Robux/discount markup; internal Cash fields/save schema unchanged. World signs use shared gold formatter. Plain player-facing cash wording changed to gold coins. UI.LevelGate covers locked cards with55%-transparent dark overlay and “Level N needed”; no inline unlock-level text remains after access. Separate resource affordability keeps red for insufficient coins/ores, rather than colouring a purely level lock red. Covers pickaxes, upgrades, bread/pedlar, owned pouch upgrades, miner component choices and build purchase.

Desktop actual item shop checked locked1 and unlocked6 using client-only XP/Level snapshot/restoration; red shortage retained, no leftover level text. iPhone17 Pro landscape checked item shop and pickaxe shop: gold affordable wooden5, Copper “Level4 needed”, bread3/bags5/warehouse6 overlays readable with content beneath. tests/StudioCurrencyUI.lua PASSED actual UI module gold/red transitions, repeated refresh without nested tags, Robux unchanged, struck RRP and exact21->22 overlay removal. Only disposable preview position moved under SaveStatus preview guard and restored. No inventory/currency/entitlement purchases, no admin Reset.

All changed scripts synced to existing Studio edit place, native signs/attributes updated to match generators; exact overview restored and desktop/edit returned. Draft save observed, no publish/push. Exported .tools/GoldUIOct25.rbxl, converted with official Lune and reapplied exact bookmarked camera in .tools/GoldUIOverviewOct25.rbxlx before Build -BakeFrom (Studio export otherwise carried a stale camera). Final bake source/hash match, all784 cliff shields/14 gates/streaming/bookmarked camera and68 gold price signs without dollars verified. RunCore and Build pass. Unrelated public/ artwork untouched.


## Chest dialogue and anti-climb boundaries (2026-10-25, verified)

Borin's offer uses a rounded treasure card, open gold chest preview, large compact coin amount and "Sold to the first buyer". Plain reservation, purchase-error, reconnect and merchant-summon wording replaces profile/session/server terms. Receipt/reservation/payment behaviour retained. Actual admin SummonDwarf + proximity opened real desktop offer with5k coins and actual100-Robux price. iPhone17 Pro landscape checked with a synthetic visual offer using level100's479m amount; clear of native toolbelt/touch controls. No purchase clicked.

MineLayout adds784 invisible upright frictionless cliff shields matching corridor walls, portal shoulders and room boundaries, with bases12 studs below original walls. OUTDOOR height128; UNDERGROUND height wall.Size.Y+12 meets original tops/ceilings. Important:128-high cavern shields intersected WarehouseLink at three points; Studio raycast caught this and final caps fixed it. Gates carry CollisionHeight52 underground/128 outside. Client seal32×height×7 stays upright, clears with owner unlock, destroys on streamed removal. Visual local rocks noncolliding. Keep cave caps so underground geometry does not block paths above.

Synced all eight changed source containers in existing Studio edit place and applied matching geometry preserving scenery. StudioExpandedMap passes in EDIT and CLIENT Play: full784 shield coverage, clear lanes including WarehouseLink, floors, deposits,43 pads and14 personal gate seals. tests/StudioAntiClimb.lua uses disposable client-only cloned humanoids (no player profile changes), normal16 speed/50 jump power and6s repeated movement/jumps: PASS18 barriers (all14 gates plus one each quarry/cavern/valley/tunnel wall),17 rigs visibly exercised vertical jumps, no boundary crossed. Wall fixtures start on playable inward side. All14 personal gate attributes temporarily toggled client-only and restored, confirming collision disables/re-enables.

Disposable preview SaveStatus guarded before moving the real preview character for desktop encounter; server captured/restored pivot before Stop. No admin Reset, inventory/progression edits or real purchases. Phone visual preview did not move character. Returned to edit/desktop, restored exact assets/OverviewCamera.json CFrame/Focus/FOV. Final draft save completed; no publish/push.

Downloaded native verified map .tools/CliffsVerifiedOct25.rbxl, converted with official Lune. Reapplied exact saved overview to exported camera (.tools/CliffsOverviewVerified.rbxlx), then Build -BakeFrom. Generator source match enforced. tests/BakedCliffs.luau passes784 footprint/base/height checks,14 upright gates, camera against bookmark JSON and streaming. RunCore/Build pass. Unrelated public/ untouched. Physical-phone performance and real payment remain unverified.

## Icon and Roblox purchase artwork refresh (2026-10-25)

UI.Preview now draws a generic blue/silver aluminum lightning can with pull tab/rims, a full running figure with motion streaks, a green endurance heart, recovery cross/arrows, repeated-mining pickaxe/ring, stocked warehouse racks, separate double shelves, tapered drill head, finned engine, wooden basket and tracked frame. The held DrinkTools Tool matches the can, with welded trim and upright grip. Existing bag and bread previews retained after review. All12 models inspected in a disposable client-only desktop gallery at actual56×70 shop size; six main icons checked in iPhone17 Pro landscape. Gallery changes existed only in Play and were discarded; no profile changes or admin Reset.

Four original PNGs generated with imagegen and saved in assets/purchase-icons/. Uploaded through Chrome Creator Dashboard to five existing listings: standard drink3721702032 and pedlar3722009960 share can, gold chest3721906223, pouch pass2053619209, shelves pass2053547528. Save verified and all five thumbnails visibly present together in shop catalog; screenshot .tools/purchase-icons-proof.png. No prices, IDs, listing eligibility or shop publication changed. Chrome user enabled file-URL access after initial chooser limitation; normal native picker worked for first three, browser chooser for passes. Browser refreshed from id3 to4, user catalog tab247656450 retained.

RunCore passes including updated real DrinkTools can/stack/equip/depletion tests. Tracked place rebuilt and UI, Shop and DrinkTools synced to existing Studio. Final draft save checked; no playable-place publish or push. Untracked public/ artwork remains untouched.


## Pedlar/admin phone layout (2026-10-25)

Extracted UI.ShopTile so pedlar and item-shop cards share the exact renderer. Pedlar shows short caption, loaf/drink previews and rich-text struck regular prices20->10 coins and10->5 Robux (actual Marketplace prices). Panel226px, centered45px higher and scales into viewport minus110px to leave native toolbelt visible. Dwarf keeps original transaction/reservation flow in a290px panel. Admin panel700×218 with five top and four bottom actions, preserving Reset arming and server guards. iPhone17 Pro landscape inspected: both panels clear toolbelt, both discounted offers render, actual admin Summon pedlar works, actual bread purchase cash100->90 and Bread0->1. Disposable preview captured/restored; no admin Reset used. RunCore/Build passed; UI sources synced and draft saved, no publish or push.


## UI readability update (2026-10-25)

Level-up list iterates actual unlocks only: level7 phone preview visibly has zero rows. Machine head/engine/basket unlocks all begin Mining machine -; actual-source test traverses every component gate. Feedback Toast now has rounded dark25%-transparent background, text and background fade together, hidden when idle, above shop layers and below HUD at y50. Bread indicator46×42 with closer preview camera. Item/pickaxe cards now120px tall, horizontal icon/description/price, unchanged13/12px text. All six item-shop cards fit two rows in iPhone17 Pro landscape; pickaxe labels/prices checked there too. Desktop earlier compact layout checked; final arrangement uses the same font and responsive columns. Preview snapshot restored before Stop, no live data reset. RunCore/Build pass; source synced, Roblox draft saved, no publish or push.


## Latest verified update (2026-10-25)

Implemented expanded tutorial (Clay, first sale, one-time below-5 energy hint), carried level3 bread (20 coins shop/10 pedlar), 10/5 Robux drinks, admin merchant summons, and themed/signposted 11-room valley. Bread is a saved native Tool stack, one space per loaf, consumed through Eat/E/click/controller X; active recovery doubles for60s and cannot stack or refresh. HUD loaf icon sits left of energy. Warehouse confirmation names its transfer direction. Native landscape iPhone17 Pro preview verified the initial tutorial fully above toolbelt, actual shop purchase of two loaves, count2->1 after Eat, retained second loaf on active boost, and both warehouse labels. Disposable preview guarded by saving-unavailable status and snapshot restored before Stop.

Map bake: 3807 descendants, 11 unique landmarks, 14 gates, 43 pads (40 valley +3 workshop). 10 of21 ores defer pads to next room; Copper_1 now inroom2. Full Studio geometry audit passes including continuous floors, slopes, clear lanes, exposed deposits and drill contact; willow and copper cart visually inspected. Overview CFrame/Focus/FOV restored exactly afterwards. Generator sources, editable asset and tracked place rebuilt; all changed scripts synced into existing Studio. Roblox draft save completion observed; no publish/push.

RunCore passes including bread range/level/cash/capacity, rejected consumption, save round-trip, death/chest partial transfer and native stack tests; receipt replay and shared merchant guards remain green. Earlier desktop preview verified first-sale and low-energy prompts plus actual admin summon and pedlar bread flow. Real money purchases, durable live save/rejoin, physical phone performance and two-player merchant contention are still unverified. Discount developer product3722009960 created; both drink listings managed-pricing disabled, exact bases10/5. Artwork evidence .tools/drink-pricing-oct25.png. Unrelated public/ remains untouched.


Recorded 2026-10-24. Read AGENTS.md first. This is a snapshot, not proof of current desktop state.

## Guided first-player introduction (2026-10-24)

Added Welcome.client.lua: three succinct teal/gold cards for first join/buy pickaxe, successful pickaxe purchase/go mine, first validated ore hit/fill bag and return to ore shop. Death/bag-loss reminder included. TutorialStep0..2 and TutorialSeenStep-1..2 are server maintained and captured/validated by ProfileCodec. Dismissal acknowledges only the current server step and saves. Existing profiles without fields receive the introduction once. Card waits until shop closes. Admin Reset clears both fields and client closes admin panel on confirmation. Normal gameplay reset still preserves paid entitlements/pending paid goods. Native toolbelt Bag counter retained; no unsupported CoreGui slot recolouring attempted.

RunCore passes, including actual transaction milestone assertions and tutorial codec round-trip/legacy defaults. Actual Studio disposable-preview check guarded by SaveStatus preview: initial welcome dismissed and server acknowledgement verified; successful wooden pickaxe purchase advanced to valley guidance; actual validated Clay hit advanced to congratulations; armed Debug reset restored welcome, XP0/cash5; preview snapshot restored before stopping. All three desktop cards seen. iPhone XR landscape welcome layout seen; no physical-device or durable live rejoin check. Seven changed/new scripts synchronized in edit mode; tracked place rebuilt. No publish. User untracked public/ artwork left untouched.

## Saved user overview camera (2026-10-24)

Captured the user-positioned Studio edit camera overlooking the village square/temple. Stored exact float components in assets/OverviewCamera.json, updated only Camera CFrame/Focus in assets/EditableWorld.xml and rebuilt the tracked place. tools/RestoreOverview.lua restores this view through the edit command bar. Studio Workspace attributes OverviewCFrame, OverviewFocus and OverviewFieldOfView also retain a bookmark. No scenery or gameplay changes. Leave unrelated untracked public/ artwork alone.

## Latest admin next-level button (2026-10-24)

Added Admin > Level up. The server derives the next XP threshold from current XP, grants only the remainder, updates Level and refuses at100. Existing admin/profile-ready guards apply; client supplies no XP amount. Panel expanded and scales to fit short phone views. RunCore passes including partial XP37->50, a later threshold, maximum cap and non-admin rejection. Rebuilt tracked place and synchronized both Debug sources into the existing Studio edit place. Actual button click advanced level1 to2 and triggered the celebration. Desktop and landscape iPhone17 Pro emulation checked; no physical phone test. Returned to edit/desktop. Ctrl+S after Play reports no changes pending; draft had been saved before Play. No publish.

Investigated apparent free Robux extras without changing entitlements: direct server MarketplaceService.UserOwnsGamePassAsync returned success=true, owned=true for both2053619209 and2053547528 on the current BaukMaster account. ProductInfo identifies BaukMaster/5868545923 as creator of both. Existing join checks are using real configured pass IDs; there is no blanket Studio ownership grant. Testing a non-owner flow requires a different account or explicit Studio-only entitlement override in future. Real payment flow was not tested.

## Latest progression and level-up UI (2026-10-24)

First level-up is50 XP (level1 to2). Continuous mining unlocks at2 for60 coins: one starter run holds29 Clay plus a pickaxe, worth58 coins. Later XP thresholds use the previous curve minus50, retaining later interval pacing. XP totals/possessions are preserved. Miners unlock at10; the basic head is available then and later heads require matching manual pickaxe level+10. Requirements above100 remain locked. Engines/baskets begin at10,20,30...100. Miner action rejects/does not show before10.

Replaced the celebration with a teal/gold gradient milestone card, level medallion, individually styled scrollable unlock rows, restrained confetti, animated entrance, and an Onward button plus timed dismissal. Single-rank upgrades omit redundant rank1 text. Phone landscape gets shorter unlock rows and a raised button to clear the native toolbelt. Checked desktop and740x360 Samsung phone emulation in Studio. Actual client assertions passed: miner button hidden at9 and visible near a pad at10. Client preview XP/location were restored; no cloud player profile was edited. Portrait and physical-phone checks are still pending.

RunCore passes with explicit50-XP/one-trip-price/manual-vs-head-delay checks and updated legacy migration expectations. Generated editable map still has3433 descendants/11 rooms. Config source hash refreshed only after evaluating old/new Config with official Lune and comparing every generator-read value (Ores, OreOrder, RoomOres, MinerSlots, PickaxeOrder/names and walk speed); geometry inputs are unchanged, so no scenery regeneration was needed. Four changed scripts synchronized to Studio via imported model; final HUD/Progression refinements assigned through the edit command bar. Draft save completion observed at16:07:26: Saved new changes in "Mining Valley" to Roblox. No publish.

## Latest completed work (2026-10-24)

The user clarified that the 100-Robux second pouch is a permanent unlock followed by its own coin upgrades, independent of the main bag. Implemented SecondPouchRank save/reset/UI/visual handling, matching the main bag cash curve and level gates with no ore charge. Higher legacy paid stages remain preserved. The dwarf chest grants ordinary spendable game coins.

The full village and eleven-room valley are now editable in the existing Studio place. Observed edit-mode map: 3,433 descendants, 11 rooms, StreamingEnabled true; overview frames village before Play. All 55 source scripts synchronized using native Import Roblox Model and short recursive source merge. Studio Download a Copy produced `.tools/WorldBake.rbxl`; official Lune 0.11.1 converted it to XML offline. Terrain's unknown VoxelGridAssetContentMap binary property warned during conversion; Terrain is excluded from the extracted scenery, which is built from Parts. Build verifies all six generator sources. Tracked assets/EditableWorld.xml preserves Workspace map/camera, Lighting and SharedStrings. Default build succeeds; no custom streaming or whole-map persistent/atomic setting. Keep native engine defaults.

RunCore passes including independent coin pouch ranks, drink capacity/tools, paid delivery, receipt retry/replay and saved location guards. Studio Play starts with the baked map. Command-bar actual-module preview checks passed for independent coin spend/rank, real drink Tool equip, capped recovery and full-energy rejection, and safe village position resolution against real geometry. Command-bar requires maintain isolated module state, so tests explicitly initialized Position/Sprint state. Native client toolbelt visibly shows Energy drink Ă—2 equipped and Bag 2/135, with a bottle in the avatar hand. Preview data is disposable and saving was unavailable; no cloud player profile was overwritten. Real phone UI, underground restore, stream-out/in, two-player purchase contention and durable live rejoin remain unverified.

Drinks occupy one bag space each, use the native toolbelt, and replace Mine with Drink when equipped. Server checks real equipped Tool, quantity, life and exact energy. Full/max/dead rejection consumes none. Paid receipts arriving after a bag fills enter saved pending delivery. Drinks follow shared death-chest/reset rules. PlayerPosition saves last safe coordinates/yaw, restores first rejoin spawn with bounded native streaming prefetch, checks floor/headroom/body clearance, clears velocity, and falls back to village for invalid locations. Death/reset clear the old point.

CommerceService is the sole receipt callback; ProfileStore atomically records reward and receipt under session lock. Passes are server verified; gameplay resets preserve entitlement/receipts/pending paid delivery. Pedlar visits five minutes per twenty; dwarf first five minutes/hour, held while dialogue/purchase is open, shared one sale/server visit, gold min5000 or10x best level-eligible tool investment. Warehouse upgrades visibly extend the personal cosmetic shell; paid shelves double capacity and toggle back shelving. See ROBLOX_PURCHASES.md.

All four real listings are configured: Energy Drink product3721702032 (existing,base10, existing managed pricing retained), Second Bag pass2053619209 (existing, enabled at100), Double warehouse shelves pass2053547528 (created,500), Dwarf chest product3721906223 (created,100). Descriptions match the final behaviour. Real IDs synchronized into Studio; observed LISTING_IDS_SYNCED. Final Ctrl+S completion observed at15:45:28: Saved new changes in "Mining Valley" to Roblox. No publish or real Robux transaction occurred. Default listing artwork is used. Source and generated place are current.

## Useful rollback points

- `31c9dc5`: account admin/reset, hold running, cumulative ore notes.
- `0589d1b`: compact star/zigzag route and exactly two meaningful shortcuts.
- `17fa140`: village hatch/workshop facing, five-hit passages, exact mining energy gate, Studio flight.
- `ea34b68`: progression invariants, audio and shared death chests.
- `f1a24b3`: slower 100-level progression, steeper economy, celebrations.
- `checkpoint-before-expanded-mine-af78dfb` (historical tag recorded in README; verify it exists before using): pre-expansion map.

Inspect history and current work before restoring anything. Prefer a reversible commit and preserve user changes. The user values rollback particularly for map layout changes.

## Outstanding limitations / future work

- Actual phone/touch usability needs testing. Menus were made responsive, but keyboard/desktop inspection does not establish all touch interactions.
- Real cloud save/rejoin and session behaviour are not end-to-end verified in live Roblox. Local harnesses cover logic. Studio currently reports API access unavailable and uses preview state.
- Real purchase testing remains pending; listings and IDs are configured. With nonzero IDs, native purchase flows replace unconfigured free Studio previews. Legacy stage IDs remain zero for compatibility. See ROBLOX_PURCHASES.md.
- Audio is a simple common-theme arrangement using installed Roblox samples, not bespoke uploaded music.
- Late-game economy/travel/energy/storage and replacement frequency need actual playtesting despite invariant checks.
- No offline production, miner frame variety/failure simulation, or usable final room-to-village return passage yet. These are future directions, not current implementation obligations.
- Existing live test snippets include historical assertions (Studio-only debug visibility, ten-hit passages, old map/pad counts). Read them before use; current design and code win over obsolete tests.
- No Git remote was configured as of this handoff. There was an earlier request involving GitHub issues, but no current claim is made that all online issues are closed. Inspect any connected repository/issues only if relevant to a new request.

## Next-session orientation

1. Open this repo in Codex rather than the former OneDrive folder.
2. Check Git status/history and current instructions. Inspect the latest commit and draft-save note; live listing setup and remaining visual/purchase tests are still pending.
3. Inspect available tools and actual Studio state; do not reuse old process/window IDs or command-bar indexes. The editable bake is complete; resume remaining visual checks and live listing validation.
4. For a new task, read its relevant modules and current design, implement on disk, run meaningful checks, rebuild/sync, visually verify when needed, draft-save and commit.
5. Update these docs when decisions change. Keep product rules out of an ever-growing contradictory history section.
## 1 November 2026 — Compact shop and rubbish-bin cards

Shop/UI shorten requested labels, remove pickaxe bag counts and wrench uses/counts, show ore costs as capped owned/required (bag+warehouse), reduce pickaxe/item cards120→100px and bin cards132→110px with more columns. Transparent miner action container exposes the existing button gap. Removed editing explanation and reclaimed workshop landing footer space. Presentation only; prices, inventory, saves and transaction authority unchanged.

RunCore and both builds passed. Native EDIT disposable StudioCompactShop preview passed text-fit at360/780px for all six requested item labels, costs and bin captions/timers; narrow shop and desktop/bin visuals reviewed. These are component previews, not full Play/touch-flow or physical-phone checks. Sources synchronized to the existing Studio session; draft only, not published. Prior forest work/generated assets remain separate. Studio was already showing user publication v253 on arrival; this task did not publish.

## 1 November 2026 — Reward pickup notices ignore older shop stock

DailyService/QuestService previously marked a reward Pending if any supplies remained at the shop, including an old orb from another award. They now compare this award's supply count with its limited Deliver result. Daily popup/toast describes remaining supplies from this reward without asserting current bag fullness. Old pending stock and manual pickup remain unchanged.

Daily/quest regression harnesses cover an old orb plus a non-supply gift, fully delivered chest, partial chest and blocked chest, preserving old stock. RunCore and both builds passed. Native EDIT isolated harnesses passed09:02:50; final three sources synchronized to the existing Studio session and draft saved only. Existing unrelated forest edits and rebuilt artifacts remain outside the source commit. No publication or real profile changes.

## 1 November 2026 — Published compact shops and reward-notice fix v255

User explicitly requested publication. Existing Mining Valley Studio draft published successfully at09:14:00; Studio confirmed Place published and version255. Includes compact shop/bin interfaces and current-award-only daily/quest pickup notices. Rejoin a fresh server to receive the update; existing servers were not shut down.

## 9 November 2026 - Willow Clay Quarry collision

Room 1 and its immediate approaches now collide against the visible cliff surfaces and fixed scenery. Removed 75 hidden cliff shields and rock cores and made 1,070 visible parts solid. Fading signs, moving willow foliage, ore overlays and the water surface remain visual. The main place build and Rojo mapping both set StarterPlayer.CharacterMaxSlopeAngle to 70°.

RunCore, the repeat bake and the before/after part comparison passed. Reopen MiningValley-Shop.rbxlx for the baked changes in Studio Edit. Walking, floor and passage checks are with BaukMaster before extending the change to other rooms.



## 5 December 2026 - Farm controls, speed cap and upgrades

- Farm now has a persistent circular Harvest/Plant/Water action control. Selecting an available action keeps that mode over later fields and performs it as tiles become eligible. A muted circle remains when none are available. Buy plot and Clear use a separate lower contextual button; Run is positioned between them.
- Settings includes a saved 25–100% Run speed limit, default 100%, with the server enforcing the cap and preserving walking pace. Gem, coin and candy-cane offer close buttons now match the shop close button size.
- Coin upgrade growth is steeper: max Endurance/Recovery/Bag prices are approximately 1e23/1e22/1e24; max Run is approximately 2e29, around the Eclipse Tree price.
- RunFarm, RunCore and the tracked-place build passed. Studio source sync was present and the live Farm play session visually showed the muted action circle and Settings slider at 100%. Server-setting validation and the 100%→50% speed cap were checked in a Studio fixture. Mobile interaction and on-device layout remain unchecked. No cloud draft save, publication or push.

## 5 December 2026 — Farm controls, speed cap and upgrade update published

The user requested publication after the Farm controls and progression update was complete. Studio published the saved Farm the Land place (placeId 120676807868782) from version196 and confirmed: “Place published. Eligible players can now play this place in Roblox.” No additional profile or entitlement changes were made.

## 5 December 2026 — Farm action hold and control styling correction

After the first published Farm controls, the user asked to restore the previous action-button styling and reported that Plant continued after release. Mining.client now uses the previous rounded desktop button and built-in Roblox mobile action button. Harvest, Plant and Water repeat only while held; release, focus loss and character removal clear the active mode. Farm requests begin on the next frame and retry at the server's 0.2-second action limit; the active mode is evaluated independently of the currently equipped seed action, so Harvest remains Harvest across empty tiles. Buy/Clear use the matching previous-style desktop button or a separate native mobile touch action at the bottom of the control arc.

RunFarm, RunCore, the tracked-place build and Studio source synchronization passed. Desktop and iPhone 17 Pro landscape Play previews showed the restored control styles and positions. The Studio profile had not unlocked a farm action, so an actual harvest/plant hold-and-release transaction was not performed. Studio returned to Edit mode and the device simulator was reset to its default viewport. Studio saved the corrected build as version199; it awaits the action-time publish confirmation.

## 5 December 2026 — Second bag rank display and Gem ladder

Second bag shop cards display `Second bag rank/10`, including `0/10` before the permanent unlock. The separate permanent unlock remains 1,000 Gems. The ten upgrade ranks now cost 1,000, 1,500, 2,500, 4,500, 6,500, 10,500, 15,500, 20,500, 25,500 and 30,500 Gems.

RunFarm, RunCore and Build passed. Source synchronization into the existing Farm Studio edit session is confirmed, including the rank label source and Gem ladder. The Studio Play check stopped at the first-run tutorial overlay before the shop could open, so visual card inspection remains outstanding. No profile was changed. Studio saved the synced Farm place as version201; publication awaits action-time confirmation.
# 5 December 2026 - Farm touch actions and held field work

- The fixed Harvest / Plant / Water action returns to its former touch position. Run and the Buy / Clear action sit above and to the left of Roblox's Jump button, making a quarter-circle; the shared UI helper anchors them to the live Jump button when available.
- Holding a farm action queues eligible plot IDs while the player walks, retries a target after 0.3 seconds if it is still eligible, and sends the plot ID for server-side ownership, state and proximity validation. Farm action requests use a 0.08-second server cooldown.
- Touch release now matches the original touch ID when Roblox exposes it, with a button-area fallback; releasing another touch elsewhere does not cancel the held action. Mouse release and focus loss also stop the mode.
- `tests/RunFarm.ps1`, `tests/RunCore.ps1` and `Build.ps1` passed. Rojo source sync was confirmed in the open Studio session. The mobile device menu only exposed desktop profiles, so mobile placement and touch-release behavior remain unverified on a phone. Studio published the corrected version as version 205 on 5 December.

## 5 December 2026 - Touch controls around Jump

- Roblox's Jump button keeps its built-in position. On touch, Harvest/Plant/Water sits northwest of it, Run sits north, and Buy/Clear sits west. The purchase action title is set on first display. Buy and Clear prices appear below the action in gold (coins) or green (Gems), with a currency icon and no background box.
- Studio published version 210 on 5 December. The iPhone 17 Pro preview shows Jump still in the lower-right and the Farm action northwest of it. The tutorial overlay covered the conditional Buy/Clear UI, so its price label and the Run/Purchase positions still need a gameplay preview.
## 5 December 2026 - Immediate toolbelt toggles

- Toolbelt clicks now equip or unequip an existing Backpack Tool on the client, so the held model and equipped shortcut respond without waiting for an equip request round trip. Server actions still validate the equipped Tool. Farm planting and watering Tools remain in the Backpack after unequipping, allowing subsequent toggles to be local; they are runtime instances and are not restored equipped on a rejoin. First-time farm tool creation still uses the server.
- `tests/RunCore.ps1` passes, including all Luau source compilation and the farm toolbelt checks. The shared core was pulled and the updated tree was pushed to `roblox-core` as `c45bfc3`; `tools/Core.ps1 Check` passes. In Studio Bad Connection (3G), local Tool equip and unequip returned in 0.44ms, the Tool parent and gold shortcut marker changed locally, while a server round trip measured 498ms and NetworkPing measured 397ms. The Studio input simulator hung, so a real button click was not verified. Test seed/tool and network probe objects were removed; no place save or publish occurred. Studio network settings remain on 3G pending the user's choice to restore the original zero values or keep the preset.
# 6 December 2026 - Rebirth curve and shop alignment

- Farm rebirth awards use `floor(1 + log(earned / 10m) / log(1.1))` with no artificial earned-coins or token ceiling. The 1e33 wallet limit bounds a single award at about 629 tokens.
- Farm-specific shop tier scaling is 1.475× per crop tier. The first Price and Yield ranks on Dragon Amaranth are 502 tokens each; its first Harvest rank is 2,510; the Eclipse Tree's first Price rank is 741. Rebirth offers a normal award or 2× for 1,000 Gems. Formula and shop tuning live in `src/FarmRebirthRules.lua`, leaving the shared core unchanged.
- `tests/RunFarm.ps1`, `tests/RunCore.ps1`, and `Build.ps1` pass. The new module is shared through `ReplicatedStorage.Mining`; the existing Studio place synced successfully. A local preview showed 450 normal / 900 doubled tokens for 40 septillion earned. No rebirth button was triggered, no Studio save was made, and the place was not published.

## 7 December 2026 - Farm tips

- Added a Tips button beneath the candy-cane balance, styled like Daily Quests. It pulses and shows an unread count while tips are new. Its scrollable popup puts unread tips first in gold; each tip has a Dismiss button, and simply opening or closing the list does not mark tips read.
- Tips unlock from lifetime earnings, including farmer sales. Eligibility is recomputed at join and when earnings change. Read IDs are saved in FarmSave, while release state is derived from each tip's threshold. Adding a new unique ID therefore makes it unread for returning players who already earned enough, without per-event listeners or polling.
- The first tip introduces buying crops and selling harvests without describing tutorial steps. A Jingles tip is temporary: it appears only while `SnowSeason` is active and returns if still undismissed when the season next opens.
- Tip copy and thresholds are in `src/Config.lua`; UI is Farm-only in `src/FarmTips.client.lua`. Built the place from source. Studio visual/mobile review and publishing were not performed.

## 7 December 2026 - Farmer salaries

- Rounded the six farmer base hire prices to 50k, 400k, 3m, 25m, 200m and 1.6b coins. Each farmer costs one tenth of its tier's first rounded hire price every five online minutes. The Farmers shop shows each hire price with its added salary and the combined current salary.
- Wages are deducted atomically from Cash. A shortfall takes nothing, displays a sticky red strike notice in Farmer Feed, sends non-selling workers home and pauses them. Workers already walking to Sell can complete that trip. Once a full wage is affordable it is charged, the notice clears and work resumes. Salary charges save the profile.
- Added ten saved Farmers rebirth ranks that each reduce wages by5%, halving them at rank10. Rank prices are 5 through2,560 Rebirth Tokens, doubling each tier. These ranks carry through rebirth; hired farmers and their five-minute timer reset as before. No offline wages accrue.
- `Build.ps1` passed and the built place contains the salary UI and transaction source. Automated tests and Studio desktop/mobile preview were not run; no publish.

## 7 December 2026 - Farmer bush and tree assignments

- Farmers can be assigned to grains, bushes, fruit saplings and candy crops. Standing anywhere on a multi-plot crop resolves to its anchor, and the saved assignment is restored for all supported crops. Gem trees remain excluded from farmer auto-sales.
- Grain farmers still reserve a seed and replant. Bush/tree farmers sell each harvest; after the final one they clear all occupied tiles, remove the assignment, do not replant, and send an orange “Crop depleted: [crop name]” Farmer Feed message.
- `Build.ps1` passed and the built place includes the assignment attributes, server harvesting and orange feed event. Tests and Studio visual/mobile review were not run; no publish.

## 7 December 2026 - Rebirth and crop time upgrades

- Rebirth now has normal and 2× Super Rebirth choices side by side, followed by a confirmation page. The Rebirth Shop uses upgrade card grids for Farmers and Shops and adds an Upgrades category for Starting Coins. Nine Starting Coins ranks increase the next farm's initial balance from 10 to 100 by 10; costs double from 1 to 256 tokens, and ranks persist across rebirth.
- Added saved Grow Time and Harvest Time ranks for each non-candy crop. Each rank cuts the base duration by 5%, capped at half duration/rank 10. A rank costs the matching crop's Yield upgrade price. Ranks affect planting and regrowth and shorten existing timers when their affected stage is still underway. The crop upgrade card places these beneath Price and Yield, with Extra Harvests full width at the bottom.
- The source build passed; a Studio log later exposed a Luau numeric concatenation typo in the time-upgrade label. Fixed it in source, rebuilt, and play-tested the current Studio copy. GameInterface, Shop and Rebirth loaded; the shortcut was behind the first-time tutorial overlay in this API-disabled Studio session. No save or publish.

## 7 December 2026 - Rebirth spacing and global crop speed

- Added 8px left, right, top and bottom padding to the Rebirth scroll so card borders are not clipped. Crop time upgrades now show one current-to-next duration pair; durations below 10 seconds show one decimal place.
- Added persistent global Grow Speed and Harvest Speed upgrades to Rebirth Shop > Upgrades. Each has 20 ranks, adds 1 percentage point of speed per rank, affects all crops including existing active timers, and uses coin prices doubling from 10. Ranks persist through rebirth and clear with a full Farm reset.
- `Build.ps1` and `git diff --check` passed. No publish.

## 7 December 2026 - Farmer assignment action

- The contextual Farmer button is labeled simply “Farmer” and indicates the assigned state with blue styling. The initial crop chooses the hold mode, and each traversed eligible crop is set to that same assigned/unassigned state. Intermediate crossed tiles are sampled along the movement path, multi-tile crops resolve to their anchor, and the server validates each request's distance and eligibility.
- `Build.ps1` passed. Studio visual review and playtest remain to be run; no Studio save or publish.

## 8 December 2026 - Farmer touch button and crop outlines

- Touch Farmer now uses the circular ContextActionService button, placed west of Jump to keep it separate from the farm action button. The blue ground outline follows the outer perimeter of the assigned crop's full plot footprint, including large bushes and saplings.
- `Build.ps1` and `git diff --check` passed. Studio visual review and playtest remain to be run; no Studio save or publish.

## 8 December 2026 - Farmer Feed message timing

- Sale and crop-depletion messages now remain for10seconds; salary payment messages remain for30seconds. The persistent strike notice is unchanged.
- `Build.ps1` and `git diff --check` passed. Studio visual review remains pending; no Studio save or publish.

## 8 December 2026 - Cancel stale farmer routes

- Plot-bound workers validate their target while traveling. If it is no longer assigned or harvestable, they release the claim and try to claim another ready crop in speed order. They retain any shared farm-route waypoints; when the next crop is on another branch, they backtrack only to the farm entrance rather than walking through the sell shop. If no work is available, they retrace their actually traveled waypoints to their previous station and return to base if needed. Route history is tracked as each waypoint is reached, so another lost target after a redirect still returns cleanly.
- `Build.ps1` and `git diff --check` passed. Worker route behavior has not been playtested in Studio; no Studio save or publish.

## 8 December 2026 - Crop name beneath Energy bar

- Farm crop anchors replicate their produce name. Walking over any occupied plot resolves its crop anchor and shows that name below the Energy bar, using the bar's live text sizing and no background. This covers all17 grain entries, including endgame grains, while displaying produce names rather than seed-bag descriptions.
- `Build.ps1` and `git diff --check` passed. Studio visual review remains pending; no Studio save or publish.

## 8 December 2026 - Distinctive grain field crops

- Added Farm-specific field profiles for all17 grain crops without changing the shared GrainModel. Field height, stalk density and head colors now vary by grain; corn has tall, thick stalks, harvestable large ears and long leaves, while millet is shorter and compact with smaller copper heads. Corn visuals add only a small number of non-colliding parts per plant.
- `Build.ps1` and `git diff --check` passed. Studio visual review remains pending; no Studio save or publish.

## 8 December 2026 - Rebirth speed costs and Super Rebirth label

- Global Grow Speed and Harvest Speed purchases now spend Rebirth Tokens on the server; the menu shows token prices and checks the token balance. The existing exponential sequence remains 10, 20, 40, and so on.
- Super Rebirth now shows its 1,000 Gem cost on the title line and the doubled token award beneath it.
- `Build.ps1` and `git diff --check` passed. Studio visual review remains pending; no Studio save or publish.

## 8 December 2026 - Rebirth token progress ring

- The gold Rebirth border now resets when the player earns a token and fills toward the following token threshold, while the available token count remains under the button label.
- `Build.ps1` and `git diff --check` passed. Studio visual review remains pending; no Studio save or publish.

## 8 December 2026 - Grain price and sale curve

- Farm overrides grain seed prices and per-item sale prices in `Config.FarmGrainPrices`, leaving bush and tree pricing untouched. Grain buy and sell values use at most two significant figures, with the first four kept close to their previous values.
- Sorghum sells for250k against Teff's27m seed price (about108 items); the required sales per next grain rise tier by tier, reaching about7.5million Opal Sorghum items for Dragon Amaranth.
- `Build.ps1` and `git diff --check` passed. Studio shop review and gameplay economy playtest remain pending; no Studio save or publish.

## 8 December 2026 - Farmer salary progress and rate

- Raised each farmer's five-minute salary from10% to20% of its tier's rounded first hire price; the existing salary reduction ranks still lower that rate by5% each, to half at max rank.
- The Farmers shop shows a faint green countdown fill behind Current salary. Its deadline uses synchronized server time and updates at 4Hz locally; the server publishes only deadline changes, not per-frame progress.
- `Build.ps1` and `git diff --check` passed. Studio visual review remains pending; no Studio save or publish.

## 8 December 2026 - Farm entrance gates and market positioning

- Moved Buy and Sell stalls toward the octagon and moved farm entrance boards/posts to the upper landing. Existing map extension and generated map source apply the same positions.
- Added Configure Entrance prompts at each owner's farm entrance. The Shop-style menu groups grain, bush and tree gates and shows progress toward 10,000 lifetime harvests per crop, including farmer harvests. Players can equip any unlocked gate or return to the basic entrance.
- Each crop gate adds a custom-colored, crop-family design to the entrance. The active crop grows/ripens at twice the speed and sells for twice the price. Gate choice and harvest tallies are saved and survive rebirth; gameplay reset clears the gate.
- `Build.ps1`, `tests/RunCore.ps1`, `tests/BakedFarmMarket.luau` and `git diff --check` passed. Refreshed the existing Studio edit scene and checked the menu on desktop and iPhone 17 Pro landscape; the two entrance posts, sign position and shop trigger positions also matched the intended layout in Studio. The game is landscape-only. Studio viewport reset to default. No Studio cloud save or publish.
# 9 December 2026 - Farmer stair falls

Farmer routes now visit each collidable stair tread at its walkable height in both directions. A later report identified the top stair and plaza as exactly edge-to-edge. `FarmMarket` now overlaps the plaza floor over the top tread by0.35 studs and keeps the spawn pad four studs from the new floor edge. The focused baked-geometry check passes. `tests/BakedFarmMarket.luau` reaches an existing entrance-sign height assertion after the stair checks; the farm entrance source was already dirty and offsets the sign by `FarmPlots.GroundY`, while that assertion still expects the previous absolute height. Build passed. Pre-existing edits to `FarmTheLand.rbxlx` and `assets/FarmLandmarks.rbxm` were restored after the check; no Studio save or publication.
## 9 December 2026 - Add second farm gates and seasonal Snow Gate

Each farm now has two ground gate spots at the hill base. Square ground pads show the second posts' positions. The second gate permanently unlocks for 5,000 Gems, shown with the shared green Gem icon and amount. A player may have basic gates at both entrances, while each non-basic gate type can be equipped at only one entrance. Both entrances use the same replaceable model for their posts, farm-name sign and crop decorations. Seasonal snow is attached to each live gate model and rebuilt at its current size, avoiding snow left at a former gate height. The gates align to the meadow surface. The Seasonal section has a Snow Gate with five lifetime Candy Cane harvest thresholds (100 to 1,000,000), global sale multipliers (1.01× to 1.2×), and grow/ripen speed boosts for Candy crops except the Gem Tree (1.5× to 20×). Server transactions enforce unlocking and gate selection; saved crops are retimed on join when an active gate changes their rates. The bake uses `FarmPlots.GroundY` instead of reading an unset `Position` in Lune's generated instance model. `Build.ps1`, `RunCore.ps1`, `FarmGateProgression.luau` and `git diff --check` pass. The pre-existing edited place and landmark files were restored after the build check. Studio remains in Play mode, so no sync, save or publication was done.

## 9 December 2026 - Farmer performance architecture pass

- Client farmer rendering now uses camera-distance thresholds, enter/exit hysteresis, staggered scans, on-screen prioritization, render and full-detail caps, animation-rate LOD, stationary pose settling, and a bounded per-type rig pool. Journey positions are reconstructed from synchronized server time; markers no longer need per-frame server position updates.
- Server worker movement is now timestamped and resolved by one indexed due-event heap. Journeys use shared route math, no routine movement raycasts, and update marker state only at journey changes/arrival. Per-farm crop-ready heaps and O(1) reservations replace plot/worker scans, and worker rosters are cached. Save fields, 20-slot progression and pricing remain unchanged; save validation can retain up to 100 hires of a type for future progression decisions.
- Added pure-Luau route/heap regressions and a repeatable 20–5,000 primitive benchmark. `RunCore.ps1` passes. `RunFarm.ps1` reaches the known baked entrance-sign assertion at `BakedFarmMarket.luau:174`; its farmer heap/journey tests and benchmark pass. Studio primitive benchmarks measured about10.7 ms for a 5,000-entry server queue/interpolation workload, and about0.232 s for 5,760 client rig pose calls across96 models. These are not end-to-end farm capacity results; no 2,000–5,000 active-worker server run, streamed multi-client run, or bandwidth measurement was completed. Keep the production 20-slot limit and do not set a higher per-server recommendation until those tests are run.
- To exercise marker replication and client LOD in Studio without profiles or rewards, set server attributes `FarmerBenchmarkEnable=true`, `FarmerBenchmarkMode` to `Idle`, `Travelling`, `Selling`, `Mixed`, `Concentrated`, or `Distributed`, and `FarmerBenchmarkPopulation` to a value up to5,000. The server fixture publishes marker count, creation time and memory on Workspace; enable `FarmerPerformance.Debug.Enabled` for per-client rendering/animation attributes. Set population to0 or disable the harness to clean up.
- Studio was returned to Edit mode, the temporary 1,000-marker fixture was removed, and no place save or publish was performed. The existing modified place and landmark asset were left untouched.

## 10 December 2026 - Food boosts, cake grip and Boosts button

- Food-use rejection messages now name the active bread or cake recovery effect. Failed consumption for other reasons gets a neutral retry message.
- Shared `SprintService` can clear active bread, cake and crop super-boost timers. Farm invokes it once on character death and saves cleared food timers, so effects do not survive a respawn or reload.
- Cake tool grip is rotated to hold the layered cake upright. The Boosts button uses Gotham regular weight instead of the shared bold button default.
- Added regressions for cake blocking bread and death cleanup of temporary boosts. Shared-core commit `6d4508a` is on `roblox-core/main` and has been pulled into Mining Valley.
## 13 December 2026 - Fix boost layering, rebirth login popup and crown tuning

The Boosts HUD shortcut now sits below modal popups, and its active count is reserved at the button's right edge. Rebirth celebration now waits for `ProfileReady` and uses the loaded rebirth count as its baseline, so loading a saved profile cannot trigger a false celebration. Gold, silver and bronze crown multipliers are 1.3×, 1.2× and 1.1× for walking, running, max energy and recovery; leaderboard feedback uses matching +30%, +20% and +10% text. Rojo source sync was confirmed in Studio Edit and draft version 565 was saved to Roblox; it was not published. Code tests were not run. The reviewed gameplay export is 50.8 seconds at 1920×1080 and 68.9 MB.

## 13 December 2026 - Expand Farm onboarding funnel

Replaced Farm the Land's separate `FarmTutorialDetailed` funnel and five-stage main funnel with one 12-stage Roblox Onboarding funnel: joined, walked onto an owned plot, opened the Buy stall, then the ten saved wheat tutorial milestones. The shop checkpoint comes from the Farm UI and is accepted only when the server verifies Buy-stall proximity. The field checkpoint watches the server-observed character and requires an owned plot tile. New checkpoint flags and the highest contiguous step are stored in FarmSave; older saved wheat-purchase/plant progress establishes the corresponding shop/field checkpoints on load. Existing Roblox Onboarding events keep their older labels and may mix with the new steps. Changed modules compile and `git diff --check` passes. `RunFarm.ps1` stops at the existing `FarmerJourney.luau:12` assertion; its preceding farm rule/tutorial checks pass. `RunCore.ps1` compiles all Luau source but stops at the existing `EnergyTests.lua:1243` assertion. Studio sync, visual/runtime verification, draft save and publication were not performed. The place and landmark asset were already dirty and were left untouched.

## 14 December 2026 - Candy-cane farmer and display fixes

Harvested candy-cane pieces now lower their pivot to the farm floor while toppling, so raised bush canes land on the ground. The Boosts shortcut matches the candy balance box size and shows its active count as “0 BOOSTS”, “1 BOOST” or “2 BOOSTS”, without a floating badge. Farmers can be assigned to candy crops, collect candy cane yields to the candy balance, and candy-cane seed grains deplete after their single harvest instead of being replanted. The Gem Tree remains unavailable to farmers. All Luau sources compile. `RunCore.ps1` and `RunFarm.ps1` still stop at their existing unrelated `EnergyTests.lua:1256` and `FarmerJourney.luau:12` assertions. Studio is in Play with a loaded profile; Rojo sync and desktop/mobile visual review await approval to stop that session. No place save or publication.

## 14 December 2026 - Keep shortcuts below popup windows

Rebirth and Quests shortcuts now use the low HUD display layer. The quest panel stays on its high popup layer with only its button moved to the HUD layer, so other popups cover the shortcut. Changed modules compile; Studio visual review is pending because the existing Play session remains untouched.

## 14 December 2026 - Show hired farmer slot usage

The Farmers shop now shows the number hired over the available capacity, for example “3/3 farmer slots used,” and updates the count as farmers are hired or fired. All Luau source compiles. Studio visual review, sync, save and publication have not been performed.

## 14 December 2026 - Round Barley sale price to 25

Farm's Barley grain override now pays 25 coins per item instead of 27; `ECONOMY.md` matches. All Luau source compiles. `RunCore.ps1` and `RunFarm.ps1` stop at their existing unrelated `EnergyTests.lua:1257` and `FarmerJourney.luau:12` assertions. Studio sync, place save and publication were not performed.
## 14 December 2026 - Shareable silo item spawns

The shared core now has `ItemSpawnRules` and server-side `ItemSpawnService`; core-owned deterministic tests cover point validation, exponential intervals, capacity and the eight-point 30-minute arrival probability. Farm opts in through `Config.Features.ItemSpawnPoints` and configures eight silo attachments, each with a six-item pool (five watering cans through Jade Lotus and a 10-Gem pickup), a 7,200-second mean and a two-item cap. Can grants add 3–5 uses after a Bag-capacity check; all rewards save and notify, and world items float and use a proximity claim. The Farm admin panel has an `Item spawn` action that tries each point once and skips full points; the shared service leaves scheduled timers unchanged. `GemModel` shares the wallet icon's green faceted palette. Core commits `32dced4` and `045f4e0` are pushed to `roblox-core` as `107c6d2` and `3d84558`; `Core.ps1 Check` passes. `RunCore.ps1` passes the new rule/config/admin tests and compiles all Luau, then stops at the existing `EnergyTests.lua:1274` assertion. `RunFarm.ps1` stops at the existing `FarmerJourney.luau:12` assertion; the baked silo attachment checks ran before the existing `BakedFarmMarket.luau:192` sign-position assertion. Studio remains in Play with a loaded profile, so Studio sync and visual inspection are pending approval to stop that session. No place save or publication.


## 14 December 2026 - Prioritize higher-tier farmer crops

When farmers choose a ripe assigned crop, they select the highest-tier available grain and highest-tier available tree within their categories. Readiness time still decides between categories and for bushes. The ripening-time heap remains in place for efficient wake scheduling, while crop choice inspects all ready assignments. Regression checks cover grain/tree tier priority and cross-category readiness order. Farm rules and Luau source compilation pass. RunFarm still stops at the existing FarmerJourney.luau:12 assertion; RunCore compiles all Luau and stops at the existing EnergyTests.lua:1274 assertion. git diff --check passes. Studio sync and the tracked place build were skipped because FarmTheLand.rbxlx already has user changes; no save or publication.


## 14 December 2026 - Farmer shop preference

The Farmers stall has a cog with the saved farm-wide choices First ready and Highest value. Existing and new farms default to Highest value; First ready restores earliest-ripening selection. The server validates the choice, republishes it to the shop and saves it in FarmSave. Regression coverage checks both selection modes and preference validation. FarmRules and changed-source Luau compilation pass; RunFarm and RunCore stop at the pre-existing FarmerJourney.luau:12 and EnergyTests.lua:1274 assertions after their checks compile/pass. Studio visual review and tracked-place rebuild were not done because FarmTheLand.rbxlx and FarmLandmarks.rbxm already have local user changes; no place save or publication.
## 15 December 2026 - Clear coins on rebirth and confirm the reset

Farm rebirth now clears the current wallet and all saved coin credits, including Gem-purchased coins. The persistent Starting Coins upgrade still grants its configured new-farm balance. Both rebirth choices show the exact token reward and a concise loss notice with Confirm and Close controls. Updated progression/economy notes and the farm reset assertion.

The focused reset/rebirth harness passes, including a Gem-paid Super Rebirth. All-source compilation passes in `RunCore.ps1`; that suite then stops at the existing `EnergyTests.lua:1274` assertion. `RunFarm.ps1` passes farm rules and worker scheduling, then stops at the existing `FarmerJourney.luau:12` assertion. `git diff --check` passes. The tracked place and landmark asset were already dirty, so I preserved them and did not rebuild or sync; Studio visual review, place save and publication have not been done.
## 15 December 2026 - Economy alignment audit

Farmer highest-value selection now compares expected coin payouts across crop categories while keeping grain and tree tier priority. Candy competes by ready time because its currency differs. Plot bases and final coin-upgrade prices have been reduced to follow the flattened crop economy. Farmer hire and salary prices, food and Gem prices remain unchanged.

The new economy alignment checks and all Luau compilation pass. The Farm suite reaches a pre-existing baked entrance-sign geometry assertion, also reproduced with the previously committed place. Core stops at the existing crown energy assertion in the generated EnergyTests.lua. Studio is in Play, so edit-mode sync and in-game review remain pending. Nothing was published.
## 15 December 2026 - Native total coins leaderboard

The server writes lifetime crop-sale earnings to `FarmTheLand_TotalCoinsEarned_v1` after successful live saves. The native score uses whole coins and is capped below the signed 64-bit limit. The in-game board retains its compressed index for ranking larger totals. Both use the same lifetime earnings metric. Creator Hub settings are in `docs/LEADERBOARDS.md`. Live display requires a published update and a successful live save.

## Seasonal snowfall presentation

Seasonal flakes now drift near outdoor cameras as soft particles. Thin, noncolliding Snow material covers the village meadows, pastures and grass around the market. Crop plots and paths stay clear. The tracked place was rebuilt and its two snow script entries were refreshed without taking ownership of the pre-existing place or landmark edits. In the running desktop Studio session, a temporary client preview showed the new snowfall and grass cover. A temporary roof stopped the emitter and removing it resumed the snowfall. The preview was removed, and the loaded play session was left running. Edit-mode synchronization and mobile review remain pending. No draft save or publication.

## Seasonal snow on fields

Snow sits beneath the raised plot caps and shows through the gaps. Each contiguous row section shares one sheet at its terrace height. Desktop Studio showed snow between soil and planted tiles. All eight farms used 616 noncolliding, nonqueryable sheets for 4,992 tiles. Rojo sync, the place build and RunCore passed. Studio returned to Edit. No mobile preview, Studio draft save or publication.
