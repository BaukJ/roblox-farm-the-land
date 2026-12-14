local Players=game:GetService("Players")
local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local Notice=require(Shared:WaitForChild("FarmHarvestNotice"))
local player=Players.LocalPlayer
local state={}

local interface=player:WaitForChild("PlayerGui"):WaitForChild("GameInterface")
local toast=interface:WaitForChild("LocalToast")

Shared:WaitForChild("FarmHarvestNoticeEvent").OnClientEvent:Connect(function(payload)
	if typeof(payload)~="table" or type(payload.CropId)~="string" or type(payload.Count)~="number" then return end
	local total=Notice.Add(state,payload.CropId,payload.Count,os.clock())
	if not total then return end
	local noun=total==1 and payload.Singular or payload.Plural
	if type(noun)~="string" then return end
	-- The plus prefix uses the same short-lived toast timing as mining.
	toast:Fire("+"..total.." "..noun.." harvested")
end)
