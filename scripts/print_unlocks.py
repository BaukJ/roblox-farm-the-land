#!/usr/bin/env python3
"""Print level unlocks using the game's real Config and Progression modules.

Run with python3 scripts/print_unlocks.py.
Requires the Luau CLI on PATH, in .tools/luau/, or supplied with --luau.
"""

import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--luau", help="Path to the Luau CLI executable")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    runtime = args.luau or shutil.which("luau")
    if not runtime:
        for name in ("luau", "luau.exe"):
            candidate = root / ".tools" / "luau" / name
            if candidate.is_file():
                runtime = str(candidate)
                break
    if not runtime:
        parser.error(
            "Luau CLI is required to evaluate Config.lua. "
            "Install https://github.com/luau-lang/luau/releases "
            "and put luau on PATH, or pass --luau /path/to/luau."
        )

    config = (root / "src" / "Config.lua").read_text(encoding="utf-8")
    progression = (root / "src" / "Progression.lua").read_text(encoding="utf-8")
    binding = "local Config = require(script.Parent.Config)"
    if progression.count(binding) != 1:
        parser.error("Progression.lua Config import changed. Update this script's module binding.")
    progression = progression.replace(binding, "local Config = GameConfig", 1)
    source = """
local Color3 = {
    fromRGB = function(...) return {...} end,
    fromHSV = function(...) return {...} end,
}
local GameConfig = (function()
""" + config + """
end)()
local Progression = (function()
""" + progression + """
end)()

local rankLabels = {}
for _, id in ipairs(GameConfig.UpgradeOrder) do
    local upgrade = GameConfig.Upgrades[id]
    for rank = 1, upgrade.MaxLevel do
        rankLabels[upgrade.Name .. " rank " .. rank] =
            upgrade.Name .. " level " .. rank .. "/" .. upgrade.MaxLevel
    end
end
for level = 1, GameConfig.MaxPlayerLevel do
    print("=== Lvl " .. level)
    local unlocks = Progression.Unlocks(level)
    for index, name in ipairs(unlocks) do
        unlocks[index] = rankLabels[name] or name
    end
    if level == GameConfig.Spanner.RequiredLevel then
        table.insert(unlocks, "Spanner")
    end
    for _, id in ipairs(GameConfig.FrameOrder) do
        local frame = GameConfig.Frames[id]
        if level == math.max(GameConfig.MinersLevel, frame.RequiredLevel or 1) then
            table.insert(unlocks, "Mining machine - " .. frame.Name)
        end
    end
    for _, name in ipairs(unlocks) do print(name) end
    if #unlocks == 0 then print("(No unlocks)") end
end
"""
    try:
        with tempfile.TemporaryDirectory(prefix="mining-valley-unlocks-") as directory:
            bundle = Path(directory) / "unlocks.luau"
            bundle.write_text(source, encoding="utf-8")
            result = subprocess.run([runtime, str(bundle)], check=False)
    except OSError as error:
        parser.exit(1, f"Could not run Luau: {error}\n")
    raise SystemExit(result.returncode)


if __name__ == "__main__":
    main()
