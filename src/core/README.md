# roblox-core

Shared gameplay library for the BaukJ Roblox games (Mining Valley, Farm the Land, ...).
Each game contains an identical copy at `src/core` (a git subtree of
`git@github.com:BaukJ/roblox-core.git`). Never fork it inside a game: change it here,
push it, and pull it into the other games.

## Working with it

Run these from a game repo root with `tools/Core.ps1`:

- `./tools/Core.ps1 Check` fails if `src/core` differs from the last fetched core `main`.
- `./tools/Core.ps1 Pull` brings new core commits into the game.
- `./tools/Core.ps1 Push` sends core edits made in the game to the core repo.

Commit core edits on their own, without game files, so they push cleanly. Run `Pull` before `Push`.

## Rules

- Core files must work in every game. Behaviour that differs per game comes from that
  game's `src/Config.lua` (for example `Config.Features.Crops`, `Config.FarmCoinScale`), never from a copy of the file.
- Core never asks which game it is in. It asks what the game can do: branch on a
  `Config.Features` capability, never on a game name or mode flag. A new game that needs
  different behaviour adds a capability to `BaseConfig.Features` with the current behaviour
  as its default, so the existing games are unchanged.
- New optional features are fine in core even if only one game uses them (torches, minecart,
  crowns, drinks, watering cans). Keep them inert unless the game's Config turns them on.
- `core.manifest.json` lists the core modules that belong in the Shared (ReplicatedStorage)
  group. Everything named `*.client.lua` is a LocalScript, `*.server.lua` a Script, and any
  other module is server-only unless listed. `tools/ScriptLayout.ps1` reads it.
- Do not require a game module that only one game has unless the require is behind the
  Config flag that game sets.

## Modules a game must provide

Only per-game data: `Config`, `CommerceConfig` (Roblox product IDs), `HudOptions`, `LeaderboardBoard`
(its placement), and, only when `Config.Features.Crops` is on, `FarmCatalog`, `FarmShopView` and `FarmMarket`.
Everything else core needs (mining, deposits, forest events, minecart, pickaxes, miner models,
player position, route planning, swing timing and so on) lives in core itself.

## Configuration

Games offering Energy Fudge set `Config.Features.EnergyFudge=true` and supply `Config.EnergyFudge.GemPrice` and `Restore`.

`BaseConfig.lua` holds the shared defaults (upgrades, energy, bag, gems, quests, ores, pickaxes ...).
A game's `src/Config.lua` is only its overrides:

```lua
local Config=require(script.Parent.BaseConfig)
Config.ProfileDataStore="MyGame_v1"
Config.StudioProfileDataStore="MyGame_Studio_v1"
Config.WealthDataStore="MyGame_Wealth_v1"
return Config
```

### Features

`Config.Features` lists the capabilities core switches on. The defaults describe Mining Valley,
so a game that matches it changes nothing. Farm the Land, for example, sets:

```lua
for key,value in {Energy=false,Consumables=false,Crops=true,SavedToolbelt=false,RebirthRanks=true,
 CoinRewards=true,FractionalCoins=true,LegacyGems=false,PaidCoinTracking=true,CoinPacks=true} do
 Config.Features[key]=value
end
Config.Terms.Worker="farmer"
Config.UpgradeStall={Shop="TempleShop",Text="the Upgrades stall."}
Config.CounterAliases={UpgradeShop="PickaxeShop"}
```

`BaseConfig.lua` documents each one. `Terms`, `UpgradeStall` and `CounterAliases` cover the
wording and shop counters that differ between maps.

Always `require` the game's `Config`, never `BaseConfig` directly. Test scripts get the combined
text from `Get-GameSourcePath 'Config.lua'` (PowerShell) or `SourcePath.ConfigText()` (Lune).
Defaults that every game would change belong in `BaseConfig`, so improve them there once.

### Runtime-only profile sections

`ProfileCodec.SetPrivateSection(player, name, value)` and `GetPrivateSection(player, name)` keep
large or frequently changing server-owned profile sections out of replicated Instances. The
codec includes a copied section in `Capture` and restores it in `Apply`; callers can store the
live table and update it in place without serializing or replicating it after every action. Use
stable section names and keep captured values DataStore-serializable. `Apply(player, nil)` clears
the player's private sections. Game services can continue reading legacy serialized fields and
migrate them to tables.

## Tests

Game test scripts in `tests/` still exercise core. Core's own tests move here as they are made to pass.

## Generic world item spawns

`ItemSpawnRules` contains deterministic point validation, exponential-delay sampling, item selection, capacity and footprint-aware spawn offsets. `ItemSpawnService` is the server scheduler and proximity-claim flow. A game opts in with `Config.Features.ItemSpawnPoints=true` and provides `Config.ItemSpawnPoints.Points`. Each entry contains `SpawnPointId`, an `Items` list, an optional `ItemWeights` map keyed by item ID, `AverageSeconds`, `Limit` and an optional `BootSpawnChance` from 0 to 1. Weights are positive finite numbers. Unlisted items have weight 1, and an item's chance is its weight divided by the total pool weight. The same weighted selection applies to all arrivals. The service rolls once per point at startup, spawning at most one item if capacity permits. An omitted chance defaults to zero. Regular arrival timers start independently of the boot roll. The game starts the service after its world is ready and supplies callbacks for visual creation, display names, server reward validation and notifications. Spawn locations are `Attachment` instances carrying a matching `SpawnPointId` attribute; each attachment's parent BasePart defines the spawn area, and sampled positions are checked against its real surface. `ForceSpawnAll()` attempts one immediate spawn at each point with available capacity, without changing its scheduled timer. The core service does not interpret item IDs, rewards, bags or game names.
