-- Run with official Lune: lune run tools/ConvertPlace.luau input.rbxl output.rbxlx
-- Only converts serialized instances; never executes embedded game scripts.
local fs=require("@lune/fs")
local roblox=require("@lune/roblox")
local process=require("@lune/process")
local input,output=process.args[1],process.args[2]
assert(input and output,"Expected input.rbxl and output.rbxlx paths")
assert(not fs.isFile(output),"Output already exists; choose a new path to preserve it")
fs.writeFile(output,roblox.serializePlace(roblox.deserializePlace(fs.readFile(input)),true))
print("Converted",input,"to",output)
