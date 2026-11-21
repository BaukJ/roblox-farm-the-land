# Building another game from Mining Valley

Fork the whole repository and keep `src/core/` in sync between games. The folder contains the shared gameplay and presentation code. Build and Rojo map its files into the existing Roblox services alongside the game-specific files.

| Keep in `src/core/` | Own in each game |
| --- | --- |
| HUD layout, coins and pickup sounds, gems, quest and daily reward machinery | World and spawn placement, coin and orb spawn surfaces, quest types and progression criteria that depend on the game's activities |
| Bag and worn pouches, toolbelt, settings and shop interfaces | Item catalogue, ore/pickaxe models, mining and deposit implementation, shops and the offers available in each game |
| Bread, energy drinks, teleport orbs, tool visuals and effects | Prices, unlocks, commerce product/pass IDs, orb destination and save-store names |
| Rubbish bin model, item lists, expiry and transfer logic, wildflower model | Bin names and positions, flower placement and colours |

## First fork

1. Start from a working build. Keep `Build.ps1`, `SyncStudio.ps1` and `tools/ScriptLayout.ps1` initially. Change the named place, Rojo place ID allowlist and bake checks for the new world before connecting to it.
2. Replace the scene and catalogue in the fork. `src/Config.lua` owns the ore and pickaxe lists, recipes, world root, shop and energy tuning, coin scatter, orb destination and bin names. `src/CommerceConfig.lua` owns the new Roblox product and pass IDs. Set the fork's profile, Studio profile and wealth store names in `Config.lua`. Review the admin account IDs there as well.
3. Keep the existing Roblox contract as you swap features. The root server scripts still assemble the remotes, profile, player folders and shared services. `ReplicatedStorage.Mining`, the remote names, player attributes, inventory folders and shortcut IDs are the interfaces between services. World-dependent modules outside `src/core/` include `Server.server.lua`, `World.lua`, `PlayerPosition.lua`, `MiningService.lua`, and `VillageClick.lua`. Provide corresponding instances for features you keep and change the game-specific adapters for features you remove.
4. Keep the catalogue shape when swapping ores and pickaxes. Review the starter/checklist flow and any prices, quest types, pictures and shop pages that refer to the old catalogue. Shared rules still expect mining-style item categories and the shop and quest screens still include mining options. A different genre needs those pages or quest definitions adapted. Keep those game-specific patches in the fork or move the differing content into its configuration before upstreaming shared updates.
5. Build, run the relevant tests, and check the new place in Studio. Test a fresh profile, HUD and settings on desktop and touch, equip a saved shortcut, collect a coin with its sound, use the consumables, claim a quest, and transfer items through a bin before publishing.

## Place a bin and flowers

Use the reusable builders from the server or the bake script. Pass the new map model as the parent and choose positions at ground level.

```lua
local Bins = require(game.ServerScriptService.SharedBinWorld)
local Flowers = require(game.ServerScriptService.FlowerScenery)

Bins.Build(map, {
    { Name = "MarketBin", Position = Vector3.new(24, 0, 18) },
})
Flowers.Plant(map, CFrame.new(26, 0, 19), Color3.fromRGB(230, 164, 208))
```

Set `Config.BinNames = {"MarketBin"}` and call `SharedBinService.Start()` once in the new server bootstrap, after placing the bin. Keep the normal server request route to `SharedBinService.Transfer`. Bin IDs must be unique per map. The builder places the models in `SharedBins` and the service keeps a separate inventory for each ID. `Build` creates that container once. For Mining Valley, the existing upgrade code also handles older saves of the scene. `Flowers.Plant` creates a rooted model at the given frame and accepts optional height, scale and model name. Both models are procedural, so the fork can build them without importing the Mining Valley scenery bake.

## Customize tutorial and HUD controls

The shared `TutorialTrail.Render(folder, map, points)` draws animated floor arrows on the client using the supplied path and map surfaces. Supply the tutorial objectives, target locations and pathfinding from the game's client. Mining Valley keeps its destinations in `src/TutorialRoute.lua` and its tutorial triggers and pathfinding in `src/Tutorial.client.lua`. Use `UI.TutorialGlow(button, enabled)` to highlight the next control.

`TutorialCard.Create(playerGui, name, onDismiss, warningText, buttonText)` creates a hidden tutorial box with the standard look and optional warning and button text. Set `view.Title.Text` and `view.Message.Text`, call `view.BindLayout()` once for desktop and touch sizing, and show it with `view.Gui.Enabled = true`. Supply triggers and acknowledgement in the game script. Mining Valley's copy and tutorial state are in `src/Welcome.client.lua`.

For a different button where the five-minute present appears, set `FiveMinuteGift=false` in `src/HudOptions.lua`. The switch turns off that client panel and the default server timer and claim route. Create the replacement in a game-owned LocalScript and position it using the shared HUD slot:

```lua
button.AnchorPoint = Vector2.new(1, 0)
UI.Responsive(gui, function(_, viewport)
    local layout = UI.HUDLayout(viewport)
    button.Position = layout.ActionPosition
    button.Size = layout.ActionSize
end)
```

Set `HudOptions.Layout = function(layout, viewport) ... end` in the game module if the fork needs to change shared HUD positions or sizes. The function can change the supplied layout table for the current viewport.

## Bring shared changes across

Keep common fixes in commits that touch `src/core/` where practical. Cherry-pick those commits into the other game. For a fresh fork or a full shared-code refresh, fetch the source repository and restore only the core folder from a known revision. From a clean working tree, with the source repository configured as the `upstream` remote:

```powershell
git fetch upstream
git restore --source upstream/main -- src/core
git diff -- src/core
./Build.ps1
./SyncStudio.cmd -ProjectOnly
```

That refresh replaces the fork's tracked core files, so review any local core changes before doing it. Keep the build tools in sync when the shared Roblox module layout changes. Commit the refreshed shared source and the fork's rebuilt place together.
