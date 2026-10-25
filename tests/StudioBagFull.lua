-- Client command bar in disposable Studio preview only; restores client-only inventory.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local player=game.Players.LocalPlayer
assert((player:GetAttribute("SaveStatus") or ""):lower():find("preview"))
local Rules=require(game.ReplicatedStorage.Mining.Rules)
local Progression=require(game.ReplicatedStorage.Mining.Progression)
local clay=player.Inventory.Clay;local original=clay.Value
local welcome=player.PlayerGui.Welcome;local welcomeEnabled=welcome.Enabled;welcome.Enabled=false
local toast=player.PlayerGui.GameInterface.Toast
local other=Rules.BagUsed(player)-original
local max=Progression.Capacity(player)
assert(other<max-1,"Needs preview space")
local ok,message=xpcall(function()
 clay.Value=max-other-1;task.wait(.2)
 assert(toast.Text~="Bag full" or not toast.Visible,"Premature capacity notice")
 clay.Value+=1;task.wait(.2)
 assert(toast.Visible and toast.Text=="Bag full" and toast.BackgroundTransparency==.25)
 print("BAG FULL VISIBLE AT CAPACITY")
 task.wait(3)
 assert(not toast.Visible,"Full bag must not repeat its notice")
 clay.Value-=1;task.wait(.2)
 clay.Value+=1;task.wait(.2)
 assert(toast.Visible and toast.Text=="Bag full","Refilling must notify again")
end,debug.traceback)
clay.Value=original;welcome.Enabled=welcomeEnabled
assert(ok,message)
print("PASS BAG FULL: exact capacity, shared top bubble, no repeats, rearmed after making space; preview restored")
