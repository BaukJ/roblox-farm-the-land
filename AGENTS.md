# Instructions for Codex and other coding agents

## Start here

This is Farm the Land, a Roblox farming game being built from Mining Valley's working game. Read the Farm README and the inherited docs before changing relevant systems. The inherited mining design describes the starting baseline and supplies shared-system context.

1. `docs/HANDOFF.md` for the last verified state, pending work and rollback points.
2. `docs/CURRENT_DESIGN.md` for accepted product behaviour.
3. `PROGRESSION_LOGIC.md` whenever changing progression, resources, durability, travel or saves. These are design invariants, not optional suggestions.
4. `ECONOMY.md` for current tuning and milestones.
5. `docs/DEVELOPMENT.md` for building, testing, Studio synchronization and Windows lessons.

Current explicit user requests take precedence over these documents. When a new decision supersedes an old one, update the relevant document rather than leaving contradictory notes. `docs/DEVELOPMENT_HISTORY.md` is historical evidence only. Code/configuration defines current numeric implementation; call out discrepancies with the design instead of silently choosing one.

## Workspace and collaboration

- The canonical repository is `D:\work\roblox\farm-the-land`. The local `upstream` remote points to Mining Valley. Work in the canonical repo. Do not create another project copy or another Studio window by accident.
- Inspect Git status before edits; preserve unrelated user work. Commit completed changes in coherent parts, especially layout and economy revisions, so the user can roll back. Do not automatically push or publish.
- Use the existing Git author configuration. Never invent an identity or overwrite global Git settings.
- Be autonomous on authorized implementation, reversible edits and relevant checks. Avoid repeated permission questions. Ask only for missing decisions/access that actually blocks work.
- Explain changes in plain language. The user prefers concise progress updates and a completed result, not implementation jargon or a plan without execution.
- Do not create subagents unless the user or an applicable instruction explicitly requests delegation.
- Record useful shared fixes in TO-BE-BACKPORTED.txt. Apply them upstream only when requested.

## Implementation rules

- `src/core` is a git subtree of the shared `roblox-core` repo (git@github.com:BaukJ/roblox-core.git) and must stay identical in every game. Game differences go in `src/Config.lua`, not in a forked core file. Make core edits as their own commit, then `./tools/Core.ps1 Pull` and `./tools/Core.ps1 Push` (`Check` verifies it); the other games pull the change. Read `src/core/README.md` before changing core.
- `src/` is the source of truth. Update the source files, synchronize Studio when available using `./SyncStudio.cmd` and the Rojo plugin, and rebuild the tracked `FarmTheLand.rbxlx`. See the [Rojo setup](docs/DEVELOPMENT.md#rojo-script-sync). Never fix only the loaded Studio copy.
- Keep configuration, pure progression/rules, server transactions, persistence, client UI and visuals separate. Follow the existing modules; do not consolidate everything into one script.
- The server owns permissions, money, XP, inventory, durability, mining completion, recipes, range checks, timing and capacity checks. Clients request actions and display results. Never trust client amounts, prices, admin flags or item IDs without validation.
- Keep save and placement IDs stable. Preserve possessions/wear/ore overflow during migrations. Never wipe a profile or fabricate progression just to accommodate a refactor or balance change.
- Never use the live admin Reset progress button for development testing. `tests/StudioAdminReset.lua` is explicitly Studio-only and restores its captured preview state.
- Preserve paid entitlements when resetting gameplay. Game pass ownership is verified by Roblox, not awarded by a purchase prompt.
- Respect privacy scope: miner models/audio are owner-local; coins and death chests are shared server objects. Local HUD/debug visibility does not authorize server actions.
- The user explicitly replaced the native toolbelt on27 October2026. Keep the custom fixed Bag shortcut, ten saved drag-and-drop item slots, 1–9/0 hotkeys, B toggle and native Tool equip/unequip behavior. Disable the default Backpack UI/Inventory menu entry. Bag remains visible beside the scrolling item strip, including while its menu is open.
- Test mobile layout and touch controls as well as desktop for UI changes. Avoid mining progress/target popups; normal mining feedback is the swing, sound and accumulating ore note. Debug passage counts are allowed.
- Run relevant checks, including `tests/RunCore.ps1` for gameplay changes. Geometry needs Studio collision/floor checks, not just coordinate arithmetic. UI needs visual checks. State exactly what was and was not verified.
- Do not silently publish. Saving to Roblox from Studio is a draft save, not publishing the playable version. Phone testing needs the updated place published and a fresh server/rejoin. Follow the user's publication instructions.

## Player-facing writing

- Write the finished game, not a report about building it. This applies to tutorials, menus, tooltips, dialogue, signs, notifications, error messages and item descriptions.
- Include only what a player needs to act: the goal, control, cost, consequence or reason an action failed. Use short, natural language and the game's existing terms.
- Never expose agent workings, implementation details, change history, old/new comparisons, tuning rationale, save/migration mechanics or assurances about what stayed unchanged. Keep those in development documentation and chat.
- Do not explain self-evident UI behaviour or narrate a feature's implementation. For example, omit “Ore shortcuts show carried counts and are never added automatically.” Show the count; give a short drag instruction if needed.
- Review every added or changed visible string in context before finishing. Ask whether a player needs it to play; remove it if it only explains the developer's work. Preserve useful gameplay rules and clear failure feedback.

## Tool/environment discipline

- On Windows, use UTF-8 explicitly for text, particularly Python; default cp1250 can corrupt symbols. Do not interpolate Luau source into executable shell strings.
- Use installed purpose-built Roblox tools if available and sufficient. Otherwise read/apply the available computer-use skill before operating Studio. Tool availability differs between sessions: do not assume this chat's globals, window IDs, indexes or plugins still exist.
- Keep one Studio session. Inspect actual window state before actions. Refresh UI state after each action; never reuse stale control indexes across changed contexts.
- If Windows is locked, continue useful source/build/test work and request unlocking only for the outstanding UI work. Do not claim Studio checks passed without performing them.
