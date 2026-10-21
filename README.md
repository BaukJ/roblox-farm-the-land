# Mining Valley

Working folder: `D:\work\roblox\mining-valley`.
Open **MiningValley-Shop.rbxlx** in Roblox Studio and press F5. Keep one Studio window open. The map is generated when Play starts.

## Play

- WASD moves; approach Clay and hold E for one mining hit. Release and press again for the next hit.
- Every hit has one server-controlled duration. The pickaxe completes one forward/back swing in that same duration. Leaving range, unequipping, dying, releasing E or losing window focus cancels the current hit.
- Walk up to the green SELL ORE shop to choose ore quantities. Each row has None / minus / plus / All controls, unit price, selected and owned amounts, and the row sale value. Toggle all switches between everything and nothing; Sell displays the exact selected total. Nothing is sold until you press Sell.
- Walk over the gold **$1,000** coin pile on the path from camp toward Clay to collect it. It disappears for everyone after one successful claim. A new play session creates a fresh test pile.
- Walk up to the **blue PICKAXES stall** or **purple UPGRADES stall** beside the camp loop. Each shop opens within 7 studs of its counter (previously 10) and closes when you walk away. The green selling stall uses the same range. Purchases require server-checked proximity to that specific shop.

## Pickaxes

| Pickaxe | Cost | Mines | Ore per hit |
|---|---:|---|---:|
| Wooden | Free | Clay | 1 |
| Copper | $40 | Clay, Copper | 1 |
| Iron | $180 | Clay, Copper, Coal | 2 |

Purchased tools can be re-equipped at the pickaxe shop for free. All use an unrotated grip, a forward-facing head and forward/backward swing.

## Upgrades

| Upgrade | First cost | Levels | Effect |
|---|---:|---:|---|
| Continuous mining | $75 | 1 | Hold E to repeat completed mining hits until you release, move away or fill your bag. |
| Mining speed | $60 | 5 | Multiply mining rate by 1.2 each level; both animation and awards accelerate. |
| Bigger bag | $50 | 3 | Add 15 ore capacity per level (30 initially, 75 maximum). |

Repeatable upgrade prices double each level. Baseline mining duration is 0.7 seconds; speed level 5 takes about 0.281 seconds per hit. Prices and maximum levels live in Config. Progression supplies the shared duration and capacity rules. Config also supports a future per-pickaxe Speed multiplier.

## Source

- `src/Config.lua`, `Progression.lua`: ore/tool/upgrade definitions and shared progression rules.
- `src/World.lua`: looping map, ore walls, fixed signs, shop stalls and test coins.
- `src/Server.server.lua`: player setup, sell prompt and request wiring.
- `src/MiningController.lua`: cancellable server-timed mining cycles and continuous mining.
- `src/MiningService.lua`: range, tier, inventory, ore awards and selling.
- `src/ShopService.lua`: server-validated tool and upgrade purchases.
- `src/Pickups.lua`: reusable server-only coin collection. Give a trigger part a positive integer CoinValue attribute and call Pickups.Bind(part); its child visuals disappear with it.
- `src/Mining.client.lua`: E/gamepad/touch input, nearby ore hint and swing driven by the server cycle deadline.
- `src/Shop.client.lua`: nearby shop menus.
- `src/Hud.client.lua`: cash, bag and feedback display.

Edit these files and run `./Build.ps1` in PowerShell to rebuild the current place. Close the project tab without saving the old loaded version, then reopen the built file in the same Studio window. Save any intentional Studio-only source edits separately before rebuilding. The original MiningValley.rbxlx is retained as an early prototype.

## Validation

During Studio Play, run the contents of `tests/StudioSmoke.lua` in the **Server** command bar. It checks coin claims and duplicates, shop distance and prices, single and repeat upgrades, timing, cancellation, continuous mining, faster production and full bags. It resets the test player afterward and restores the test coin pile.

Session progress survives respawning, but stopping Play resets inventory, purchases and cash. Saving, offline production, shortcut walls and auto-miners remain future work.

Run tests/StudioSell.lua in the Server command bar for range, partial-sale, price, invalid/stale basket, duplicate-request and proximity checks. It leaves sample inventory at the sell shop for menu testing.
