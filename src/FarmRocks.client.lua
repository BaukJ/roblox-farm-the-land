-- Each rock on your farm shows what it costs in Gems to clear.
local Players=game:GetService("Players")
local Shared=game.ReplicatedStorage:WaitForChild("Mining")
local UI=require(Shared.UI)
local player=Players.LocalPlayer
local world=workspace:WaitForChild("MiningValley")
local farms=world:WaitForChild("Farms")
local gui=Instance.new("ScreenGui")
gui.Name="FarmRocks"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local boards={}
local watching

local function label(model)
	local anchor=model.PrimaryPart or model:FindFirstChild("Label")
	if not anchor or boards[model] then return end
	local board=Instance.new("BillboardGui")
	board.Name="RockCost"
	board.Adornee=anchor
	board.Size=UDim2.fromOffset(92,30)
	board.MaxDistance=70
	board.AlwaysOnTop=true
	board.Parent=gui
	local text=UI.Text(board,UI.GemText(model:GetAttribute("FarmRockCost") or 0),UDim2.fromScale(1,1),nil,16)
	text.Name="Cost"
	text.Font=Enum.Font.GothamBold
	text.TextStrokeTransparency=.2
	boards[model]=board
	model.Destroying:Once(function()
		board:Destroy()
		boards[model]=nil
	end)
end

local function watch()
	local slot=player:GetAttribute("FarmSlot")
	local farm=slot and farms:FindFirstChild(slot)
	if watching then watching:Disconnect() watching=nil end
	for model,board in boards do
		board:Destroy()
		boards[model]=nil
	end
	if not farm then return end
	for _,item in farm:GetChildren() do
		if item:GetAttribute("FarmRockKey") then label(item) end
	end
	watching=farm.ChildAdded:Connect(function(item)
		if item:GetAttribute("FarmRockKey") then label(item) end
	end)
end
player:GetAttributeChangedSignal("FarmSlot"):Connect(watch)
watch()
