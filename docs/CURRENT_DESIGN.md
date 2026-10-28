# Accepted game design

Current as of 2026-10-28. This consolidates the user's decisions; earlier chat ideas are superseded where they conflict. Read PROGRESSION_LOGIC.md and ECONOMY.md for balance constraints and numbers.

## Identity and direction

Entrance rock flooring meets the meadow at its edge without coplanar overlap; village passage landings sit 0.12 studs beneath the grass to prevent surface flicker.

Mining Valley is a readable, attractive mountain-village mining/automation game. Exploration and upgrades should feel rewarding and regular. Dedicated deposits live in identifiable rooms; avoid random ore hunting, a flat wall of coloured tiers, or a featureless grey cave enclosing the village. Real resource names are used, but extraction strength represents gameplay difficulty/host rock, not Mohs hardness. Preserve extensibility for future parts, failure, storage and offline production without implementing unrequested future systems.

## Mining, tools and bag

- Wooden pickaxe and Clay have strength 2; each successive tool/head and ore adds 1 strength. Yield is floor(tool strength / ore strength), limited by free capacity. Strength 3 yields 1 Clay; 4 yields 2; 6 yields 3. Too-weak tools yield nothing.
- Mining uses E for both deposits and passage blocks. Without Continuous mining, hold for one complete cycle, then release before another; with it, holding repeats.
- A full server-validated hit spends energy equal to pickaxe strength, wears the tool by ore strength (passage hits use passage requirement), and awards manual ore XP once by ore strength, independent of yield (twice that with the permanent Double XP pass). Cancellation and rejected hits give no XP/ore/wear/energy cost. Insufficient exact energy blocks mining; rounded HUD energy is not authoritative.
- The graphic must work on first spawn without re-equipping. The cutter end hits the wall; rotating the head must not rotate the forward/back swing plane. Swing duration matches the server mining cycle, including future speed improvements.
- No normal target-name/mining-progress popup. Keep useful error feedback and sound. The `+N Clay` note accumulates actual consecutive same-ore awards until fully faded, then starts fresh; changing message/ore resets the count. Current quiet delay/fade is .85s + .25s.
- Pickaxes wear and break. Group each type into one bag/toolbelt card with a ×count and a durability bar (green at34% or above, orange below34%) for the active pickaxe. Combine incoming remaining durability exactly: full spares plus at most one partial top tool, without creating wear. Retain stable IDs where possible; each resulting tool uses one bag space. Old saves and death-chest pickups use the same consolidation. Miners are also individual and non-stackable, including identical builds. Earlier agreement to stack identical miners was superseded.
- Ores are displayed as stacks (40 Clay = one card with 40), but each unit uses one capacity. Items take one space each. Bag is the user-facing term, even though the internal folder remains `Inventory`.
- Use the custom toolbelt explicitly requested on27 October2026. Bag is a fixed first button on the left, toggles the bag with its count and Close Bag label, and fills bottom-up green through80%, orange above80%, red at100%+. Ten separately numbered item shortcuts use1–9/0; B toggles Bag. Item strip scrolls horizontally on small screens while Bag stays fixed. Drag pickaxes/supplies from Bag into slots and rearrange/remove shortcuts only while Bag is open; removing shortcuts never deletes possessions. Auto-fill empty slots on acquiring usable items, preserve order/dismissals across rejoins, retain zero-count consumables greyed out only in the toolbelt until removed. A removed zero shortcut is absent from Bag as well. Broken pickaxes disappear. All bag/toolbelt item cards use background pictures and readable translucent text. Durable items (pickaxes, orbs and carried mining heads) use bottom bars instead of remaining-durability numbers; green at34% or above, orange below34%. Native Tool equip/unequip remains; default Backpack UI/Inventory entry is disabled.
- Wooden pickaxes cost 5 gold coins; a new player receives 5, gold coins not a free tool. Death does not award a replacement.
- Visible right-hip bag grows with capacity upgrades. The optional left bag is one permanent 100-Robux unlock, then has its own coin upgrade ranks, independent of the main bag. Existing higher paid stages stay preserved. Bag parts are massless/noncolliding; never weld/anchor them in a way that hides or immobilizes the avatar.

## Automation and settings

- The item shop calls the optional paid unlock “Second bag”; internal SecondPouch save/pass IDs stay stable.
- Auto-run is a one-rank temple upgrade at player level7 for500 coins, requiring Run rank1. Auto-mine is one rank at level14 for2,500 coins. Buying either exposes a cog and its owned toggle. Toggles default off, save across rejoins and clear on gameplay reset.
- Auto-mine selects nearby mineable deposits or uncleared passages with the equipped pickaxe. It uses the same server timing, energy, durability, bag space and XP rules as held mining. Leaving range, changing tools, opening a modal or disabling the setting cancels the current swing. Idle automatic failures stay quiet.
- Auto-run hides the Run button, uses the purchased Run speed, pauses for menus/focus loss/death/seating, and resumes after exhausted energy recovers to20. Preserve the selected mode through boundary recovery and resynchronize input after respawning.
- Admin “All temple upgrades” maxes all coin temple ranks, including the two automation upgrades, without granting paid passes or storage ranks.
- All20 warehouse material requirements are exactly twice their previous amounts, including128 Diamond at the last rank. Coin prices/capacities/boxes are unchanged.

## Movement and energy

- Walk speed16. Running is HOLD: Shift, controller input or mobile Run, unless the purchased Auto-run setting is enabled. No running until purchased. Thirty ranks increase speed from18 to81; rank30 unlocks at player level98.
- Run animation/cadence and walking sound should follow movement. Keep gentle walk/run graphics rather than a running-looking walk; changing cadence must not unintentionally change speed. Footstep playback was doubled to address a beat only every second step.
- Energy starts at100; twenty Endurance ranks add45 each, up to1,000, finishing at player level99. Running drains1.25/s while moving. Base recovery.1/s after a one-second delay; twenty Recovery ranks reach approximately3.65/s at player level100. Existing recovery ranks convert two-for-one so their rate is preserved. Benches still multiply recovery by10, but omit that detail from the temple upgrade description.
- Temple unlocks are staggered around existing pickaxe, machine and storage unlocks, leaving at least one unlock at every player level2–100. Run prices grow1.6× per rank, Endurance2× and Recovery1.75×. Endurance's last rank costs262,144,000 coins; temple and bag categories retain64 Diamond at their final rank; warehouse now requires128 Diamond at rank20.
- Exhaustion stops running; at least 20 energy is needed to clear exhaustion. Release/cancel, loss of focus, character removal and entering a shop clear held running input. Sitting must not strand running in a stale toggle state.
- Energy resets on respawn and is not saved. Admin +10,000 energy is additive, can exceed the normal cap, and must not be clamped away during regeneration.

## Shops and interfaces

Admin controls include Level up, an adjacent Level100 shortcut that adds XP to the maximum-level threshold, and an additive100-million gold coin grant. Keep the actions in two rows of six columns; all grants remain server-authorized and require a loaded profile.
The Level100 shortcut clears queued level-up celebrations and skips celebrations for its jump. Ordinary earned levels and the single Level up admin button still celebrate.

Daily gifts require five minutes of online play each UTC calendar day, accumulated across rejoins. The ten-day track is XP, coins, XP, coins, small chest, XP, coins, XP, coins, grand chest. Miss a claim day or finish day10 and the next day starts at day1. Today's ready gift glows, future days are grey, claimed days are solid. Show XP/coin artwork but no fixed XP/coin amounts: calculate at collection using the current level. Ordinary XP and small-chest XP are 10% of the XP span to the next level; ordinary coins and small-chest coins are 10% of the level-based dwarf chest value. Grand chest uses20% of both. Round rewards up; at maximum level use the final level's XP span. Day5 also gives1 village teleport orb,1 energy drink and3 bread; day10 gives3 village teleport orbs,3 drinks and5 bread. Overflow supplies remain saved at the item shop for manual collection, one per click. Claim marker and reward share one profile save. First lifetime five minutes gets a one-time congratulatory tutorial above the daily screen; all timing/tutorial/streak progress saves and admin gameplay reset restarts it. The daily screen hides the custom toolbelt while open.

Below the top-right gold counter, show a warehouse fill bar labelled “Warehouse used/capacity”. It updates with stored ores, coin upgrades and double shelves; green through 80%, orange above 80%, red at or beyond full. Hide it with the normal HUD while a shop is open.

- Bag capacity uses the existing top feedback bubble: show “Bag full” once on reaching capacity, rearm after usage falls below capacity, and keep the final ore award from immediately replacing the notice. Retain the custom toolbelt counter.

- Game currency is gold coins: use a small gold coin symbol and gold amount text across HUD, shops, sales, feedback and ore signs. Resource shortages remain red. Robux prices remain distinct. Internal Cash save/replication fields stay compatible.
- Purchases above the player’s level show a translucent whole-card “Level N needed” overlay that blocks buying while retaining the icon, description and costs underneath. Once unlocked, remove the overlay and omit the unlock requirement from the normal description/price. Apply to pickaxes, personal/storage/second-bag upgrades, bread/pedlar bread and miner components.

- Physical shops open automatically when close (currently 7 studs from counter), close on leaving, and have visible workers. Avoid walk-over purchase pads.
- Every shop has X, especially mobile. Dismissal persists until leaving that shop's range and entering again.
- Menus should use available screen space and remain usable on phones, including short landscape screens. Energy is at the very top, money top right beside it, XP just below. Capacity is in the toolbelt Bag button rather than a separate HUD label. Feedback belongs below these bars.
- Pickaxe, Item Shop and temple purchases use icon grids/clickable cards. Purchase rows/cards are wholly clickable; no separate right-hand Buy buttons. Show costs on the right where appropriate; insufficient costs are red and the card slightly greyed out. Server still validates purchases.
- Costs use compact three-significant-figure formatting (the user called it 3dp): 1, 43, 675, 1.23k, 12.3k, 143k, 4.12m. Do not render fixed three decimal places.
- Pickaxe prices use cash and ores; payments use bag first, warehouse second. Shop shows every pickaxe; each locked tool has a translucent level-needed overlay.
- Item Shop sells item/storage upgrades and optional paid bag. The old `UpgradeShop` internal ID remains for compatibility; visible name is Item Shop, not Tinkerers.
- Personal upgrades (Run, Continuous mining, Mining speed, Auto-mine, Auto-run, Endurance, Recovery) belong to the Mining Temple priest. Run has 30 ranks; Endurance and Recovery each have 20. Mining speed has10 ranks at player levels5/13/23/34/45/55/65/75/87/100, each adding20% of baseline pickaxe speed up to3×. It affects manual/continuous/automatic pickaxe cycles and passage breaking, not machine production. Prices start at150 coins and grow3.5×; the final rank also costs64 Diamond. Preserve old hidden ranks with a one-time conversion that never reduces their speed.
- Sell first offers Sell from Bag / Sell from Warehouse. Ores are selected in a grid. Quantities support None/minus/plus/All, repeat on holding +/-; Toggle all and Sell sit side by side at the bottom. Sell shows the selected cash return. Holding E can sell as well as clicking. Warehouse sales never subtract from bag ores.
- Warehouse is a Minecraft-style ore-only grid: warehouse above, bag below. Click an ore for a bidirectional quantity slider limited by source quantity and destination capacity. Deposit All remains. Never show tools/miners as warehouse-transfer ores.

## Miners and repair

- Entire workshop creation/edit menu is gated at level 10. It offers New miner or one of your bag miners to edit. Machine parts are selected by clicking the displayed miner's parts, with thumbnail choices; avoid reverting to a plain part list.
- Parts: drill head (strength/yield), engine (cycle interval), basket (capacity), frame (currently one basic frame). Frame allows future failure/part progression; failures are not implemented yet.
- Purchase/edit shows complete cash/ore cost. A replacement part costs its full new cost, with no trade-in discount. Consume resources from bag before warehouse.
- Build miner hides purchase controls and shows one three-second bottom-up opacity loader; completion returns to the main menu with fading 'in your bag' feedback. Server reserves the paid item immediately so disconnecting mid-animation cannot lose it.
- Station interaction uses F, not E, plus contextual mobile/gamepad buttons. Show installed miner/current repair on one line at top and bag miner thumbnails beneath. Clicking a bag miner places/swaps it; clicking current retrieves it if capacity allows.
- Miners touch the wall with their drill tips. Local working motion/dust/hum stops when full or broken. Nearby players collect their own machine's stored ore up to free bag space; overflow stays in basket. Produce while playing only.
- Heads wear like pickaxes and have at least three visible wear stages. Zero durability looks broken and stops work. Nearby repairs use the head's original recipe ore: full repair costs half original ore quantity, rounded up; partial repair proportional to wear, capped at 100%; insufficient materials repair as much as affordable.
- Three repair/test bays run along the deeper workshop wall under one 'miner repair and testing stations' sign. Two are repair-only; the third has a Mud wall (strength 2, sale value 0).
- Early pads are scarce: Clay two, Copper one in room 2, Coal one. The first room still has manual Copper. Preserve stable station IDs and return obsolete stations' miners/ores/wear through migration.

Clicking the top-right coin balance opens both paid coin chests with full exact current-level coin amounts (including any saved offer floor), artwork and Roblox-reported prices. Gold is credited immediately on the confirmed receipt; the purchase offers close and an Open chest card waits for a click before opening the chest, flying gold coins to the HUD and counting up the displayed balance. Chests use their actual Roblox product pictures, with a compact matching small chest. All Robux prices use the Robux glyph. Orbs immediately fill available bag space and overflow stays saved at the item shop for manual pickup. Purchase prompts never award goods. Confirmed Roblox Studio receipts also work in temporary preview profiles, deduplicated in memory without cloud writes; live purchases still require durable saves.

## Village and route

- Shops and warehouse have closed front/rear roof gables, timber trusses/trim, shuttered framed windows and finished counter/sign details. Temple has a complete pitched slate roof spanning the rear chamber, closed stone pediments and a glazed skylight over the altar, with jade windows, gold mouldings, stone pilasters and crystal braziers. Inside, jade relief panels, vaulted ribs, a warm crystal chandelier, offering pedestals, aisle/altar mosaic and a crowned miner deity with a gold halo give the sanctuary a finished ceremonial character. The machinery shop rear displays a complete starter miner, a partly assembled one and loose components, all non-interactive. The well has matching timber trim. Static ornaments stay non-colliding; roof/enclosure remain solid, with native streaming.
- Village square has a well, benches and recognizable shops, trees, planted edges and distant mountain scenery. Surrounding green should be deep enough for the temple; do not enclose it with four tall grey walls.
- Warehouse first near valley path, small asymmetric front hatch on its left facing the square, large warehouse body. Side drop-off doorway/ore spill is quick to reach from the path and automatically deposits ores up to capacity. Avoid obstructing it with entrance boulders.
- Ore selling is close beside warehouse. Workshop is near the square corner, angled toward centre (currently 40 degrees including its bays). Temple is central at the back beside workshop, a grand mining-god-themed building up steps. Player enters to reach priest/shrine; rear door leads to an inaccessible future room. No trees inside buildings.
- `RoutePlan.lua` version 3: eleven rooms form a tighter star/zigzag descent. First six outdoors; later five underground; final chamber beneath village. Main route ~2,505 studs / 156s at normal walk without stops. Do not revert to the earlier four ineffective shortcut branches.
- Exactly two current shortcuts: room 1 to 3 (~51% saved), behind warehouse to room 7 (~85% saved; steeper passage). Both have separately breakable concealed ends. A sealed future-return feature in final room is not a third usable shortcut.
- Ten road rockfalls gate exploration by strength, after accessible ore groups. First room is larger with three Clay faces plus Copper and Coal before first blocker. Never require an inaccessible ore to buy the tool needed to reach it.
- Each rock block takes FIVE completed hits with increasing cracks. Only first roadblock gets a tutorial sign; opened signs disappear. Too-weak attempts explain 'Requires [pickaxe name] pickaxe or better'. Undamaged concealed shortcut ends should not advertise the tunnel with signs/cracks.
- Paths/floors must be continuous across full width and room joins, with slopes people can walk. Keep ore faces exposed and miner contact aligned. Natural boundaries prevent leaving/falling off map; server fallback recovers rare falls.
- Signs have larger legible text, fixed orientation. Directional signs are double-sided at actual entrances (e.g. Mining valley / Mining village) and fade fully as approached. Only path/directional signs fade; building/ore/shop signs remain visible.

## Multiplayer, saves, sound and admin

### Paid extras and visitors

- A travelling pedlar visits the square for five minutes every twenty minutes and sells energy drinks for 5 Robux each and bread for 10 game coins (half the item-shop prices). Each drink occupies one bag space and follows bag death-drop/reset rules. Equipping the custom toolbelt drink stack replaces Mine with Drink (also E/click/controller X); each activation consumes one, restoring up to 100 energy capped at maximum. Full-energy/dead/unequipped use consumes none. Bag cards equip instead of consuming. A full bag blocks a new prompt; already-paid undeliverable drinks remain at the item shop for pickup because the bag is full.
- One 500-Robux permanent Double shelves pass doubles the entire warehouse capacity, including future standard upgrades, and reveals its back rack. Each of20 standard warehouse ranks adds a box to the fixed four-row shelving. The back shelf mirrors the boxes. Visuals are personal; shared walkable boundaries remain fixed.
- A shared dwarf with a gold chest walks the valley for the first five minutes of each hour, stops when approached, and opens a dialogue. Open dialogues and purchase reservations extend his stay. His intended 100-Robux chest grants cash appropriate to the player's level: at least 5,000 gold coins or ten full level-appropriate tool investments. Show the exact amount before prompting. No XP/level gates are bypassed.
- One buyer reserves each dwarf visit's chest. Cancellation releases it; a sale removes the dwarf for everyone in that server. A reserved buyer disconnecting retires that encounter, while paid receipts remain deliverable on rejoin. Rewards/receipt IDs must save together, replay once, preserve promised offers and retain wallet overflow as credit. Purchase prompt completion alone never grants consumables/cash/passes.
- Real listings and exact intended prices are documented in `ROBLOX_PURCHASES.md`; all ten real listing IDs are configured. Client prices come from Roblox. Clearly labelled Studio previews never charge Robux. Native Roblox streaming handles map/NPC loading; there is no custom world streaming system.

### Multiplayer and admin

- Save cash, XP, individual tools/wear, ores, upgrades, bag and installed miners, basket contents, partial online production, passage damage/unlocks, carried/pending drinks, gold credit, receipt history and last safe location/facing. Rejoining restores that location after native streaming and server floor/headroom checks. Invalid/obstructed/old positions use village spawn. Death and admin reset clear the location and keep village respawning. Session locks and failed-load protection matter. No offline production yet.
- Miner models, dust and hum are visible/audible only to their owner. Coins and death chests are global, first-come. No global miner model for every owner's installation on a shared pad.
- One shared 1-coin pickup appears at an unobstructed village point every 60 occupied-server seconds (not five minutes). No permanent 1,000-coin testing pile. All floor drops expire after five minutes.
- Death drops bag contents into a small named shared chest. Walking over transfers only what fits and what the collector's level allows; excess/ineligible items remain. IDs/wear survive. Money, XP, warehouse and placed miners stay safe.
- Coin pickup and mining have sounds; active miners hum. Areas have a quiet common-theme background arrangement with fades. Current audio uses built-in Roblox samples; no custom uploaded music assets have been configured.
- BaukMaster UserId 5868545923 is live admin; Studio testers also have access. Private Admin button/popup, desktop L, passage debug counts, Level up (exact XP remaining to the next level, capped at100), +10,000 energy, +100 million gold coins, +1,000 every ore into warehouse, best pickaxe, fly/noclip, Reset progress. Only server ID/Studio checks grant permission; a spoofed UI flag grants nothing.
- Reset requires two taps within eight seconds and a single-use server confirmation. It resets only caller gameplay (including warehouse, placements, XP, upgrades, passages), gives starter 5 gold coins and preserves paid bag ownership. It requests a normal immediate save. Admin rewards affect the real profile in a live game.
- Fly supports keyboard and mobile joystick/Up/Down. Cleanup restores collision/rotation on stop/death/respawn. Private overlays are invisible to other players; the flying character is not invisible.

### Latest early progression and celebration

First level-up requires50 XP. Continuous mining unlocks at level2 for60 coins, just over one starter Clay trip. Miners unlock at10; later heads trail matching manual tools by10 levels. The miner action is hidden before10. The level-up celebration has a responsive teal/gold milestone card, a level medallion, individual scrolling unlock rows, restrained confetti and an Onward button; unlocks grant purchase access, not free items.

## First-player introduction

Three concise popups: welcome/buy a pickaxe; after the first successful pickaxe purchase, head into the valley and mine; after the first completed ore hit, congratulations/fill a bag and return to the ore shop to sell and grow the empire. Include the warning that dying loses everything carried in the bag. Server transactions advance the steps; acknowledged steps are saved and do not repeat on rejoin. Shop-open state postpones the next popup until the shop closes. Admin reset restarts the introduction while preserving paid entitlements and pending paid deliveries. Custom toolbelt remains unchanged with Bag used/capacity text; Roblox exposes no supported per-slot fill/background colour control.


## October 25 tutorial, supplies and valley update

The introduction covers first pickaxe, Clay mining, first ore and first sale, plus separate one-time hints for below-5 energy, eating bread, automatic ore drop-off and a worn-out pickaxe. Only the initial card warns about bag loss. All tutorial acknowledgements and pending hints persist; gameplay reset restarts them. Short landscape cards reserve space above the custom toolbelt.

Bread unlocks at level 3 for 20 game coins in the item shop or 10 from the pedlar. Buying adds a loaf to the bag, using one space, and updates the native Bread ×count tool. Equip and press Eat/E/click/controller X to consume one for 60 seconds of doubled recovery, including seated recovery. An active effect cannot stack or refresh and rejected use retains the loaf. Carried bread saves, drops into shared death chests, and clears on gameplay reset. A loaf preview with remaining minutes/seconds appears left of the energy bar while active. Confirmed bread/drink use plays a hand-to-mouth motion with a visible loaf/can and crumbs/bubbles, including the last item; rejected use plays nothing. Bread's first-use tip follows the motion.

Energy drinks cost 10 Robux in the item shop and 5 from the pedlar. The pedlar sells only those two supplies. Discount product3722009960 is configured; both drink products have managed pricing disabled to preserve the requested prices. Paid receipt handling remains durable and idempotent. Admin actions can summon each merchant without duplicates.

All 11 rooms have named landmarks, beginning with Willow Clay Quarry and Copper Cart Hollow. Arrival signs omit To; departure signs and every road-gate sign are present. Ten of 21 ore types defer miner pads to the next room, with a matching later outcrop. Copper gets one pad in room2; Clay two and Coal one remain scarce. There are 43 total pads including three workshop bays. Stable station IDs are retained. Warehouse confirmation says Deposit ores or Withdraw ores according to direction.


UI polish: level-up lists contain actual unlocks only; all machine-component unlock names begin “Mining machine - ”. Feedback messages use a rounded translucent dark bubble that fades with the text. Active bread icon is46×42. Item-shop and pickaxe tiles are120px high (previously250/230), with a small preview beside the description and price. Existing text sizes remain unchanged.


Pedlar dialogue uses the same UI.ShopTile cards as the item shop, a short “Bargains and special items” caption, crossed-out regular prices beside discounted offers, and reserves110px of vertical space for the custom toolbelt. Admin controls use exactly two rows (five actions then four), with mobile scaling and reserved toolbelt space. Gold dwarf retains its separate chest description/purchase flow.


Icon art: energy drink is a generic slim blue/silver can with gold lightning, rolled rims and pull tab, also reflected in the held Tool. Running uses a full posed runner and motion streaks. Other previews distinguish health/endurance, recovery, repeated mining, shelving, drill cutter, finned engine, wooden basket and tracked chassis. Double shelves shows two racks rather than reusing the standard warehouse icon. The five Roblox monetization entries have original listing pictures stored under assets/purchase-icons/.

## Passage boundaries and gold trader presentation

Blocked passages and valley cliff/room boundaries use smooth upright collision barriers above reachable ledges. Angled decorative rocks cannot provide a route around a required passage. Underground barriers stop at the cave ceiling rather than extending into routes above. Personal passage unlocks clear only the owner’s gate collision. Keep road floors and ore faces accessible; retain native streaming.

Borin’s chest offer shows a chest icon and a prominent coin amount with “Sold to the first buyer”. Player-facing dialogue avoids implementation terms such as server visits, profiles and save sessions.

Ore deposits sit within the surrounding cliff rather than as freestanding panels. Keep their mining faces exposed, partly bury coloured chunks into the host rock, and move attached signs and miner pads together so drilling still contacts the face.

Warehouse upgrades now have20 coin/ore ranks. The fixed building starts with empty four-row shelves and100 base ore spaces; each rank adds one front-shelf box and100 spaces, to2,100. Double shelves shows a matching back-shelf box for each rank and doubles capacity to4,200. Existing ranks and stored ore are preserved. No cosmetic building extensions.

The coin-balance popup sells small/large coin chests for50/200 Robux, scaled to current level; large gives exactly4x small. Coin chests are not item-shop cards. The temple sells permanent Double XP for500 Robux, doubling successful mining XP only. All three are listed in Roblox public Shop with pictures. Receipts grant once through durable profile saves, preserve wallet overflow and do not consume a visiting dwarf chest. Public chest rewards use level on receipt delivery; saved in-game offer floors protect prior quotes.

All eleven valley room landmarks have detailed static scenery: hanging willow strands/lance leaves, loaded rail cart, segmented limestone arch, braced hoist/pulley/bucket, stepped mineral spring, forked ironwood, curved fossil ribcage, faceted crystal organ, spotted glowcaps, forge/anvil/tools and buried stone arch/crest. Shallow winding streams with gravel banks/reeds/current marks appear at Willow, Limestone Arch, Greenstone Springs, Ironwood and Glowcap. Water is decorative with existing walkable floors intact; no swim or damage mechanics. Props do not collide/touch/query, and foliage does not add frame-update scripts or extra lights.

Every room stream now connects to two actual rock faces through dark openings with stone surrounds (the spring source feeds its raised basins). A continuous shallow side channel links Greenstone Springs and Ironwood Reach along Road5, eleven studs left of the passage centre. It drops over the overlapping room-floor rim as a short cascade. Walking/gates/mining remain unchanged.

Stream surfaces are translucent muted blue-green with visible gravel, subtle reflection and darker wet banks. Two native scrolling Beam layers per water section add downstream ripples/foam; ordinary flow1.8 studs/s, drops6 studs/s. Spring basins drift toward their front spillways. No custom animation loops or client streaming system.

## Village teleport orb

A polished mystical crystal ball with a glowing heart, soft mist and curved cyan/violet aura ribbons. One shared orb appears on unobstructed village grass every30 minutes while the server has players, expires through the usual five-minute dropped-item timer, and can be collected once. Each orb has three charges and disappears after its third successful teleport. Remaining charges appear in the custom toolbelt and bag card. Partly used orbs are used before fresh ones; wear survives rejoin and shared death-chest transfers. Existing saved orbs start with three charges; new pickups, purchases, daily gifts and admin grants are fully charged. Each orb uses one bag space, saves through rejoin, is lost into the shared death chest with other carried items, and appears as a counted native tool and bag card. Equip and use Teleport / E / click: a two-second swirling portal carries the player to CampSpawn in the village, with an arrival effect. Server owns the destination, alive/equipped/count checks and consumption; cancelled/dead/reset/interrupted teleports retain the orb. Native streaming prepares the destination.

Public Roblox shop and the empty-orb toolbelt shortcut:1 orb for5 Robux (product3722507768),3 orbs for10 (3722508373). Clicking a zero-count orb shortcut opens the two orb offers only with free bag space; a full bag gets a make-room message. The item shop also sells both orb offers; the temple does not. Atomic receipt awards retain paid overflow as saved pending orbs and deliver new rewards only into free space while alive; overflow stays at the item shop until manually collected. Internal TeleportCrystals/PendingTeleportCrystals keys remain stable. Admin has a guarded +1 orb button, with the same full-bag pending delivery. Admin controls remain two rows. Cave drips also play a quiet nearby water splash.

Tutorials explain ore XP and the level-4 pickaxe after the first sale. The first level-up (1 to2) uses the existing celebration once, with a priest/temple hint about click-and-hold continuous mining, plus the role of future unlocks. It waits for dismissal and reserves phone toolbelt space.

Daily gifts use a compact present icon and countdown/tick immediately left of coins; coin and warehouse boxes are narrower within a slightly wider top-right group. Successful claims close the calendar and show the actual server-awarded XP, gold coins and supplies with matching gift art, confetti and a dismiss button. Pending supplies are explained. Failed or repeated claims have no reward celebration. The custom toolbelt and mining/running actions stay hidden/blocked while the gift popup is open; any resulting level-up queues behind it.

Village mountain backdrop: two distinct textured alpine meshes (Willow Spires and Snowcap Summit), with rocky ridges, mossy/green slopes, snowy tips and six broad low foothills joining the garden banks. Uses Aerophagia’s free Creator Store Mountain model11386636281; only inspected geometry/appearance is embedded, no scripts/runtime model loading. Two mesh parts (about11,222 source triangles) and six simple noncolliding, nonquery, nontouch, shadowless foothills. Native streaming and all existing gameplay barriers stay unchanged.

Paid/chest supplies held for pickup appear first in the item shop as green cards with quantity and Collect one action. Claims validate server-side shop range, loaded/alive player, pending count and bag capacity, then transfer one. Freeing space or rejoining never automatically collects saved shop stock. New rewards only fill capacity up to their own newly awarded quantity, leaving the rest safe at the shop.

## Lost-bag receipts and jump height (28 October2026)

Picking up a fallen player’s chest shows a distinct brown-and-gold recovered-treasure popup with their display name, item pictures and quantities. List what was collected and anything remaining because of level/bag gates. Queue behind existing menus; the popup grants nothing. Jump height is half the native character baseline in either jumping mode. Automatic mining visibly swings continuously without a held button; hit receipts must not reset its animation.

Lost-bag pickups list collected items with pictures, but only count what remains. At capacity the note says “X items left in chest as you don’t have enough space.” Level-blocked leftovers use a level explanation. Walking over a chest with a full bag gives a throttled make-room notice.

## Pickaxe identity, purchase audio and energy continuity (28 October 2026)

Every one of the22 material tiers has a unique pickaxe silhouette and contrasting head/shaft/fitting palette. Early tools use timber, hooks and chisel/hammer heads; late tools grow broader crystal blades, luminous side gems, crowns and wings. Shared PickaxeModel supplies the same appearance in shop, bag, shortcuts, drag previews, loot receipts and held tools. PickaxeVisuals builds at most26 static massless non-colliding parts only while a tool is equipped; no extra lights, particles or backpack geometry. Material names, stable IDs, grip/swing plane and all statistics stay unchanged.

The item shop refreshes existing cards after purchases instead of rebuilding the scroll. Pending pickup cards update their count/visibility in place. Successful payments, bread purchases, confirmed developer-product receipts and newly verified prompted passes play a short purchase chime; rejected/cancelled/retried receipts do not. Background music group gain is0.50 (previously0.42); effects retain their own levels.

Save exact authoritative energy and exhausted-recovery state. Joining restores these before enabling gameplay and preserves them through initial character setup. No offline refill; zero stays zero. Legacy saves without energy start full at their owned maximum; ordinary death respawns/admin resets still refill. Finite saved admin bonus energy is retained.

## First-interaction tutorials (28 October 2026)

Seven additional one-time cards explain the level-10 workshop and component selection, a completed miner and placement controls, first successful installation and collection/full baskets/online-only production/no machine XP, the first broken miner head and repair/swap/retrieval, warehouse transfers and direct sales, temple purchase gates/settings, and custom Bag/toolbelt shortcuts. Workshop/warehouse/temple/Bag introductions appear above the relevant open menu; machine tips also work above their matching workshop/station menu. Other menus defer unrelated tips. Daily congratulations keep priority above daily rewards. Server validates shop proximity and workshop level, triggers successful miner milestones and accepts acknowledgements only for triggered hints. Seen and pending flags save across rejoins and clear with gameplay reset.
