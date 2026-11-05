# Mining Valley

A Roblox mining game: explore a descending mountain valley, mine and sell ores, upgrade tools and personal abilities, and build miners.

**For Codex: read [AGENTS.md](AGENTS.md) first.** The canonical repository is `D:\work\roblox\mining-valley`.

## Run and build

Open **MiningValley-Shop.rbxlx** in Roblox Studio and press F5. Keep one Studio window open. The editable-world conversion is in progress; see `docs/HANDOFF.md` for its completion status.

From this directory in PowerShell:

```powershell
./Build.ps1
./tests/RunCore.ps1
```

While the first editable scenery bake is pending, use `./Build.ps1 -RuntimeWorld` to build the current scripts deliberately with runtime-generated scenery. The latest local file was rebuilt this way; it has not been synchronized into the locked Studio session.

Edit `src/` first. Rebuilding the file does not update an already-open Studio document: synchronize its scripts or reload the generated place safely in the same window. `MiningValley.rbxlx` is the old prototype.

## Player-facing text

Keep in-game text short and useful to players. Tutorials, menus and messages describe how to play; development notes, implementation details and change history belong in the docs. Follow the player-facing writing rules in [AGENTS.md](AGENTS.md#player-facing-writing).

## Documentation

- [Current design](docs/CURRENT_DESIGN.md): controls, menus, machines, village, multiplayer and admin behaviour.
- [Progression invariants](PROGRESSION_LOGIC.md): rules future balance changes must honour.
- [Economy](ECONOMY.md): 100-level curve, milestone gates and lifetime value.
- [Development workflow](docs/DEVELOPMENT.md): architecture, Studio sync, tests and troubleshooting.
- [Handoff](docs/HANDOFF.md): last verified state, known gaps and rollback commits.
- [Robux purchases](docs/ROBLOX_PURCHASES.md): merchant offers, listing setup, receipt handling and pending Studio checks.
- [Historical notes](docs/DEVELOPMENT_HISTORY.md): archived development narrative containing superseded decisions; not current requirements.

## Controls

WASD moves; hold Shift to run after buying Run. Hold E for one mining cycle; Continuous mining repeats while held. F opens a nearby miner station. Shops open near their counters and close when leaving; X dismisses them until you leave and re-enter. B or the native toolbelt's Bag entry opens the bag. Mobile has contextual touch buttons.

Energy drinks take one bag space each. Equip the drink stack from the native toolbelt or bag, then press Drink / E / click to consume one. Rejoining restores your last safe location and facing; death still respawns you in the village.

BaukMaster has a private Admin button, also available in the published game. L opens debug/admin controls on desktop. Server permission checks restrict live admin actions to UserId 5868545923. Reset progress requires a second confirmation and retains Robux ownership.

## Persistence and release

Progress saves during play; miners have no offline production. Studio and live profiles use separate stores. If API access is unavailable, Studio runs a disposable preview and reports that saving is unavailable. Never enable services or overwrite live data as a workaround without understanding the target experience.

The two permanent passes (second pouch, double shelves) and two repeat-purchase products (energy drink, dwarf's gold chest) still need real listing IDs/prices in Creator Dashboard. Live purchases remain unavailable until configured. Saving the Studio draft does not publish changes to phone clients. Real-device usability, live cloud save/rejoin and paid purchases require separate verification.
