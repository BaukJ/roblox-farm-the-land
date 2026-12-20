# Farm the Land

Farm the Land starts from Mining Valley's working place and shared interface. The checked-in place uses a sunken octagonal market with eight terraced farms. The market's Buy, Sell, Upgrades and Items panels use the fork’s shared interface. Equip seeds or saplings, stand on an owned dirt plot, then tap Plant or press E. Use Harvest over a ripe crop when the Bag has room for its full yield. Replant part of each grain harvest to grow your stock. From Oats onward, one harvest sells for less than the seed bag costs at base prices. Click Sell All or press E in the Sell stall to sell your produce and close the menu. Use coins to expand the farm and spend Rebirth Tokens on permanent sell bonuses. Farm prices and rebirth requirements are in `src/Config.lua`, and plot rules are in `src/FarmPlots.lua`. Start with 10 coins and the three center plots on the first row. Wheat seeds cost 10 coins and harvested Wheat sells for 5. The server owns planting, growth deadlines, harvest overflow, wallet transactions and saved plots.

**For Codex: read [AGENTS.md](AGENTS.md) first.** The canonical repository is `D:\work\roblox\farm-the-land`. The earlier standalone prototype is on the local `prototype` branch. Record shared fixes in [TO-BE-BACKPORTED.txt](TO-BE-BACKPORTED.txt).

The fork uses its own profile and wealth stores. Farm Rojo runs on port 34873 (Mining Valley uses 34872 and Paint War 34874; pass `-Port` to `SyncStudio.cmd` to override) and accepts local places only until a Farm the Land place ID is configured. Add Farm Roblox commerce IDs before enabling Robux purchases.

After completing the tutorial, stand on grass sharing an edge with an owned plot to buy it. Finish buying one terrace to unlock the next. Ground-level expansion starts at 30 coins, the first raised terrace starts at 200 coins, and prices rise within and between terraces.

A welcome card greets a new player once. The checklist guides players to buy and plant Wheat, harvest it, collect coins, plant and harvest two Wheat, collect again, plant three Wheat and sell the one left over. A final coin collection funds the next crop. The Buy and Sell arrows lead to the coloured pads in front of the counters. Tutorial opens the lesson list from the right side of the HUD. Barley awards a Watering Can and expansion awards 50 coins. Players can do them in either order or skip the remaining basics between lessons. The optional Energy and recovery lesson awards an Energy Drink, and the running upgrade lesson awards a Super Boost sweet.

Returning players see a welcome-back screen showing plants grown while away and plants ready to harvest, grouped by grains, bushes and trees.

## Farmers

After your first rebirth, talk to the booking farmer between the benches to hire workers. Stand on planted grain to assign or unassign it. Your active farmers pick ripe assigned grain, replant one and take the rest to Sell. The fastest hires fill your available slots. Farmer slots bought with Rebirth Tokens carry over between rebirths.

## Run and build

Open **FarmTheLand.rbxlx** in Roblox Studio and press F5. Keep one Studio window open.

From this directory in PowerShell:

```powershell
./Build.ps1
./tests/RunFarm.ps1
```

Edit `src/` first. For live script sync, run `./SyncStudio.cmd` and connect the Rojo plugin from Studio edit mode. See the [Rojo setup and sync steps](docs/DEVELOPMENT.md#rojo-script-sync). Run `./Build.ps1` to refresh both place files on disk.

## Player-facing text

Keep in-game text short and useful to players. Tutorials, menus and messages describe how to play; development notes, implementation details and change history belong in the docs. Follow the player-facing writing rules in [AGENTS.md](AGENTS.md#player-facing-writing).

## Documentation

- [Current design](docs/CURRENT_DESIGN.md): controls, menus, machines, village, multiplayer and admin behaviour.
- [Progression invariants](PROGRESSION_LOGIC.md): rules future balance changes must honour.
- [Economy](ECONOMY.md): 100-level curve, milestone gates and lifetime value.
- [Development workflow](docs/DEVELOPMENT.md): architecture, Studio sync, tests and troubleshooting.
- [Handoff](docs/HANDOFF.md): last verified state, known gaps and rollback commits.
- [Robux purchases](docs/ROBLOX_PURCHASES.md): merchant offers, listing setup, receipt handling and pending Studio checks.
- [Native leaderboards](docs/LEADERBOARDS.md): Creator Hub settings and score limits.
- [Historical notes](docs/DEVELOPMENT_HISTORY.md): archived development narrative containing superseded decisions; not current requirements.

## Controls

WASD moves. Hold Shift to run after buying Run. Press or hold E for the available farm action. Use F to assign or unassign a crop after hiring a farmer. Shops open near their counters and close when leaving. Use the close button to dismiss a shop until you leave and re-enter. Press B or tap the fixed Bag button to open the bag. Use 1–9 and 0 for item shortcuts. Mobile shows contextual touch buttons.

Leave while on your own farm to return to the same spot on your farm, even if it moves to a different slot. Rejoining from anywhere else and respawning after death start at the main village spawn.

Admins can open their controls from Settings → Admin or press L on desktop. The server checks permission for each admin action. Reset progress requires a second confirmation. It clears farm progress, coins, Gems and Gem purchases, including watering cans. Roblox game pass ownership and receipt history are retained.

## Persistence and release

Progress saves during play; miners have no offline production. Studio and live profiles use separate stores. If API access is unavailable, Studio runs a disposable preview and reports that saving is unavailable. Never enable services or overwrite live data as a workaround without understanding the target experience.

The two permanent passes (second pouch, double shelves) and two repeat-purchase products (energy drink, dwarf's gold chest) still need real listing IDs/prices in Creator Dashboard. Live purchases remain unavailable until configured. Saving the Studio draft does not publish changes to phone clients. Real-device usability, live cloud save/rejoin and paid purchases require separate verification.

To build another game from this base, see [Forking and sharing the core](docs/PORTING.md).
