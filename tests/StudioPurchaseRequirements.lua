-- EDIT-only cosmetic UI review. No transactions or profile changes.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local module=game.ReplicatedStorage.Mining.UI:Clone();module.Parent=game.ReplicatedStorage
local UI=require(module)
local gui=Instance.new("ScreenGui");gui.Name="PurchaseReview";gui.IgnoreGuiInset=true;gui.Parent=game.CoreGui
local panel=Instance.new("Frame");panel.Size=UDim2.fromOffset(380,320);panel.Position=UDim2.fromOffset(400,8);panel.BackgroundColor3=UI.Colors.Panel;panel.Parent=gui
local compact=require(game.ReplicatedStorage.Mining.NumberFormat).Compact
local Config=require(game.ReplicatedStorage.Mining.Config)
local bag,warehouse={},{}
for _,ore in Config.InventoryOreOrder do bag[ore]={Value=0};warehouse[ore]={Value=0} end
bag.Clay.Value=12;warehouse.Coal.Value=10
local cash={Value=100};local frames=0
local player={GetAttribute=function() return frames end}
local Rules={BagUsed=function()return 12 end,Count=function()return 10 end}
local Progression={Capacity=function()return 30 end,WarehouseCapacity=function()return 100 end}
local watch=function(fn)fn()end
local transferSelection=nil
local remotes={GameRequest={FireServer=function()error("Review must not transact")end}}
local footer=Instance.new("Frame");footer.Size=UDim2.new(1,-24,0,44);footer.Position=UDim2.new(0,12,1,-52);footer.BackgroundTransparency=1;footer.Parent=panel
local body=UI.Scroll(panel,UDim2.new(1,-24,1,-106),UDim2.fromOffset(12,50))
local function quoteText(quote,separator,shortFrame)
 local costs={UI.Requirement("◉ "..compact(quote.Cash),cash.Value<quote.Cash)}
 for _,ore in ipairs(Config.InventoryOreOrder) do
  local n=quote.Ores[ore] or 0
  local available=bag[ore].Value+warehouse[ore].Value
  if n>0 then table.insert(costs,UI.Requirement(ore.." "..compact(math.min(n,available)).."/"..compact(n),available<n)) end
 end
 local frames=quote.DoubleFrames or 0
 if frames>0 then
  local available=player:GetAttribute("DoubleFrames") or 0
  table.insert(costs,UI.Requirement(frames.." double frame"..(frames==1 and "" or "s")..(shortFrame and "" or " ("..available.." available)"),available<frames))
 end
 return table.concat(costs,separator or " • ")
end
local function drawWarehouse()
 local stage=UI.Row(body,math.max(190,body.AbsoluteSize.Y));stage.Name="WarehouseStorage"
 stage.BackgroundTransparency=1
 local function section(name,storage,y)
  local frame=Instance.new("Frame");frame.Name=name.."Ores";frame.Size=UDim2.new(1,0,.5,-5);frame.Position=UDim2.fromScale(0,y);frame.BackgroundColor3=UI.Colors.Row;frame.Parent=stage
  local caption=UI.Text(frame,"",UDim2.new(1,0,0,24))
  watch(function() caption.Text=name.." • "..(name=="Bag" and Rules.BagUsed(player).."/"..Progression.Capacity(player) or Rules.Count(warehouse).."/"..Progression.WarehouseCapacity(player)) end)
  local grid=Instance.new("ScrollingFrame");grid.Name="OreGrid";grid.Size=UDim2.new(1,-8,1,-26);grid.Position=UDim2.fromOffset(4,24);grid.BackgroundTransparency=1;grid.BorderSizePixel=0;grid.ScrollBarThickness=5;grid.CanvasSize=UDim2.new();grid.AutomaticCanvasSize=Enum.AutomaticSize.Y;grid.Parent=frame
  local layout=Instance.new("UIGridLayout");local columns=math.max(3,math.floor((body.AbsoluteSize.X-15)/69));layout.CellSize=UDim2.fromOffset(64,64);layout.FillDirectionMaxCells=columns;layout.CellPadding=UDim2.fromOffset(5,5);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=grid
  local count=0
  for _,ore in Config.InventoryOreOrder do
   if storage[ore].Value>0 then
    count+=1
    local tile=UI.Button(grid,ore.."\n"..compact(storage[ore].Value),UDim2.fromOffset(64,64),nil,function() transferSelection={Ore=ore,Source=name};render() end)
    tile.Name=ore;tile.LayoutOrder=count;tile.TextSize=12;tile.BackgroundColor3=Config.Ores[ore].Color;tile.TextStrokeTransparency=.4
   end
  end
  for i=count+1,math.max(columns*2,count) do
   local empty=Instance.new("Frame");empty.LayoutOrder=i;empty.BackgroundColor3=Color3.fromRGB(55,65,74);empty.BorderSizePixel=0;empty.Parent=grid
  end
 end
 section("Warehouse",warehouse,0);section("Bag",bag,.5)
 local deposit=UI.Button(footer,"Deposit all",UDim2.fromScale(1,1),nil,function() remotes.GameRequest:FireServer("DepositAll") end)
 deposit.Name="DepositAll";deposit.BackgroundColor3=UI.Colors.Accent;deposit.ZIndex=2

end

local q={Cash=50,Ores={Clay=12,Coal=20},DoubleFrames=1}
local text=quoteText(q)
assert(not text:find('color="#F46F69">◉'))
assert(not text:find('color="#F46F69">Clay'))
assert(text:find('color="#F46F69">Coal 10/20'))
assert(text:find('color="#F46F69">1 double frame'))
local formatted=UI.GoldText(text);assert(UI.GoldText(formatted)==formatted)
cash.Value=0;frames=1;warehouse.Coal.Value=20
local other=quoteText(q);assert(other:find('color="#F46F69">◉ 50'));assert(not other:find('color="#F46F69">Coal'));assert(not other:find('color="#F46F69">1 double frame'))
UI.Text(panel,"WAREHOUSE",UDim2.new(1,0,0,42),nil,20)
task.wait(.2)
drawWarehouse()
local examples=Instance.new("Frame");examples.Size=UDim2.fromOffset(380,180);examples.Position=UDim2.fromOffset(8,8);examples.BackgroundColor3=UI.Colors.Panel;examples.Parent=gui
UI.Text(examples,"BUILD MINER",UDim2.new(1,0,0,40),nil,20)
local cost=UI.Text(examples,text,UDim2.new(1,-16,0,90),UDim2.fromOffset(8,40),16)
UI.Affordability(examples,cost,false)
task.wait(.2)
assert(cost.TextColor3==UI.Colors.Text and cost.RichText)
local cashOnly=UI.Text(examples,UI.Requirement("◉ 50",true),UDim2.fromOffset(120,30),UDim2.fromOffset(8,135));assert(cashOnly.RichText)
assert(footer.DepositAll.AbsoluteSize.Y==44)
assert(footer.DepositAll.AbsolutePosition.Y>=body.AbsolutePosition.Y+body.AbsoluteSize.Y)
print("PASS PURCHASE_REQUIREMENTS_NATIVE and WAREHOUSE_FOOTER",panel.AbsoluteSize)
module:Destroy()
