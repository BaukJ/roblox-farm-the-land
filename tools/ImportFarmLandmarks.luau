local fs=require("@lune/fs")
local r=require("@lune/roblox")
local args=require("@lune/process").args
local place=r.deserializePlace(fs.readFile(assert(args[1],"Provide the Studio place export")))
local world=place:GetService("Workspace")
local windmill=assert(world:FindFirstChild("Windmill"),"Windmill missing from Studio export")
local silos={}
for _,model in world:GetChildren() do
	if model.Name=="Farm Silo" then table.insert(silos,model) end
end
assert(#silos==2,"Expected the two Studio silos")
local landmarks=require("./PrepareFarmLandmarks")(windmill,silos,r)
fs.writeFile("assets/FarmLandmarks.rbxm",r.serializeModel({landmarks}))
