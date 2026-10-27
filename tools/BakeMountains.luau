-- Apply only mountain scenery to the existing editable bake; preserve all other edits.
local fs=require("@lune/fs");local r=require("@lune/roblox")
local S=require("../src/MountainScenery")
local place=r.deserializePlace(fs.readFile("assets/EditableWorld.xml"))
local template=r.deserializeModel(fs.readFile("assets/AlpineMountains.rbxmx"))[1]
assert(S.Upgrade(place:GetService("Workspace").MiningValley,template,r)==2)
fs.writeFile("assets/EditableWorld.xml",r.serializePlace(place,true))
print("MOUNTAINS_BAKED_WITH_OTHER_SCENERY_PRESERVED")
