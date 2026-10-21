# Mining Valley — first playable slice

Open `MiningValley.rbxlx` in Roblox Studio (File > Open from File), then press F5 to play. The map is generated when the session starts, so the editor initially looks empty.

1. Use WASD to walk and the mouse to look around.
2. Press 1 to equip the Wooden Pickaxe.
3. Walk to the brown Clay wall near spawn. Hold E until the prompt completes for one Clay; repeat to mine more.
4. Return to the green SELL pad and hold E. Each Clay sells for $2.
5. Follow the path around the central ridge to see Copper and Coal. The Wooden Pickaxe cannot mine either.
6. Press Shift+F5 to stop. Each new play session starts with an empty bag and $0.

The pickaxe swings when you begin holding the mining prompt. Clicking also swings it, but awards ore only through the E prompt.

## Source layout in Studio

- ReplicatedStorage / Mining / Config: ore prices, required tiers, bag size, pickaxe definitions.
- ServerScriptService / MiningServer: player setup and prompt connections.
- ServerScriptService / MiningService: server-owned inventory, mining, selling and validation.
- ServerScriptService / World: procedural loop and ore areas.
- StarterPlayer / StarterPlayerScripts / MiningHUD: inventory and feedback display.
- StarterPack / Wooden Pickaxe: welded wooden tool and cosmetic swing script.

Edit scripts directly in Studio and save the place, or edit the matching files in `src` and run `./Build.ps1` in PowerShell to regenerate the original place. Rebuilding replaces MiningValley.rbxlx, so save Studio changes under a different filename first.

## Quick checks

- Without equipping a pickaxe, Clay gives an equip message and no ore.
- With the Wooden Pickaxe, one completed Clay prompt adds one Clay.
- Copper and Coal give a locked message and no ore.
- The bag stops at 30; selling 30 Clay adds $60 and empties the bag.
- Selling an empty bag adds no cash.
- Respawning retains session inventory and cash; stopping Play resets them.

Upgrades, shortcuts, auto-miners, storage upgrades and persistence/offline earnings are future work. Add future production through the server economy rather than granting amounts from a client. Ore definitions and PickaxeId keep tiers independent of the map and tool appearance.

## Shop edition
Open MiningValley-Shop.rbxlx for the latest version. SHOP is in the lower-right corner. Copper Pickaxe costs 40 cash and unlocks Copper. Iron Pickaxe costs 180 cash, unlocks Coal, and produces two ore per completed mining action. Buy once and re-equip from the menu at no extra charge. Respawning retains purchases within the session; stopping Play resets purchases and money. PickaxeShop handles the menu; ShopService validates purchases and gives tools on the server. Build.ps1 now creates MiningValley-Shop.rbxlx and preserves the original MiningValley.rbxlx.
Ore signs are fixed, double-sided physical boards; tools use a 90-degree grip rotation and matching swing plane.

## Working folder
The project now lives at D:\work\roblox\mining-valley. Open MiningValley-Shop.rbxlx as the active project. The pickaxe head extends along local Z; the grip stays unrotated and the swing pitches only around local X, keeping the motion forward/backward.

