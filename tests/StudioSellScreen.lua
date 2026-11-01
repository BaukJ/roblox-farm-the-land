-- Client Play only: real drawSell with synthetic stores and intercepted requests.
-- No grants, character movement or real sale requests. Stop discards the fixture.
assert(game:GetService("RunService"):IsStudio())
local source=game.StarterPlayer.StarterPlayerScripts.Shop.Source:gsub("\r\n","\n")
local draw=assert(source:match("(local function drawSell%(%) .-)local function drawWarehouse" ) or source:match("(local function drawSell%(%)\n.-)local function drawWarehouse"))
local warehouseDraw=assert(source:match("(local function drawWarehouse%(%)\n.-)local function drawSharedBin"))
local module=Instance.new("ModuleScript");module.Name="SellScreenFixture";module.Parent=game.Players.LocalPlayer.PlayerGui
module.Source=[==[
local player=game.Players.LocalPlayer
local native=require(game.ReplicatedStorage.Mining.UI)
local Config=require(game.ReplicatedStorage.Mining.Config)
local Rules={Count=function(store)local n=0;for _,v in store do n+=v.Value end;return n end,BagUsed=function()return 0 end}
local Progression={WarehouseCapacity=function()return 40000 end,Capacity=function()return 1000 end}
local compact=require(game.ReplicatedStorage.Mining.NumberFormat).Compact
local RunService=game:GetService("RunService");local Input=game:GetService("UserInputService")
local callbacks={};local preview
local UI=setmetatable({}, {__index=native})
function UI.Button(parent,text,size,position,callback)
 local b=native.Button(parent,text,size,position,callback);callbacks[b]=callback;return b
end
function UI.Slider(parent,range,update,commit) preview=update;return native.Slider(parent,range,update,commit) end
local gui=Instance.new("ScreenGui");gui.Name="SellScreenPreview";gui.IgnoreGuiInset=true;gui.DisplayOrder=200;gui.Parent=player.PlayerGui
local panel=Instance.new("Frame");panel.Name="MainPanel";panel.Size=UDim2.new(.96,0,1,-16);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.BackgroundColor3=UI.Colors.Panel;panel.Parent=gui
local title=UI.Text(panel,"SELL ORE",UDim2.new(1,-76,0,42),UDim2.fromOffset(12,4),18)
local body=UI.Scroll(panel,UDim2.new(1,-24,1,-134),UDim2.fromOffset(12,50))
local footer=Instance.new("Frame");footer.Name="Footer";footer.Size=UDim2.new(1,-24,0,72);footer.Position=UDim2.new(0,12,1,-80);footer.BackgroundTransparency=1;footer.Parent=panel
local bag,warehouse={},{}
local selection={}
for _,id in Config.InventoryOreOrder do bag[id]={Value=id=="Copper" and 12 or id=="Clay" and 9 or 0};warehouse[id]={Value=id=="Copper" and 30 or 7};selection[id]=0 end
local mode="Sell";local componentPopup;local sellSource,transferSelection;local sellHeld=false;local sellStarted=0;local sellUnits,sellTotal=0,0;local render;local refreshers={};local requests={}
local remotes={GameRequest={FireServer=function(_,...)table.insert(requests,{...})end}}
local function request(category,basket,store)table.insert(requests,{Category=category,Basket=basket,Source=store})end
local function watch(fn)table.insert(refreshers,fn);fn()end
local function labelRow(text,height)local r=UI.Row(body,height);UI.Text(r,text,UDim2.fromScale(1,1))end
local function tileGrid(height)
 local grid=Instance.new("Frame");grid.Name="ShopGrid";grid.Size=UDim2.new(1,0,0,height);grid.BackgroundTransparency=1;grid.Parent=body
 local layout=Instance.new("UIGridLayout");layout.CellSize=UDim2.fromOffset(150,height);layout.CellPadding=UDim2.fromOffset(8,8);layout.Parent=grid;return grid
end
]==]..draw..warehouseDraw..[==[
render=function() refreshers={};body:ClearAllChildren();local layout=Instance.new("UIListLayout",body);layout.Padding=UDim.new(0,8);footer:ClearAllChildren();local h=mode=="Warehouse" and 40 or 72;footer.Size=UDim2.new(1,-24,0,h);footer.Position=UDim2.new(0,12,1,-h-8);body.Size=UDim2.new(1,-24,1,-h-62);sellHeld=false;if componentPopup then componentPopup:Destroy();componentPopup=nil end;if mode=="Warehouse" then drawWarehouse()else drawSell()end end
local function click(name)local b=assert(gui:FindFirstChild(name,true),name);assert(callbacks[b],name.." callback");callbacks[b]()end
local function check(store,count)
 sellSource=nil;transferSelection=nil;render();click("SellFrom"..store)
 assert(footer.SellButton.Text=="Sell All" and not footer:FindFirstChild("ToggleAll"))
 click("SellButton");assert(requests[#requests].Source==store and requests[#requests].Basket.Copper==count,"Bulk source/count")
 assert(gui:FindFirstChild("SellFromBag",true) and gui:FindFirstChild("SellFromWarehouse",true),"Bulk sale returns to store menu")
 click("SellFrom"..store)
 click("SellOre_Copper");assert(body:FindFirstChild("SaleQuantity") and not body:FindFirstChild("ShopGrid") and not footer:FindFirstChild("SellButton"),"Bulk screen replaced")
 assert(not footer:FindFirstChild("SellAllOre"),"No duplicate individual sell-all button")
 assert(footer.CloseSaleQuantity.Position.Y==footer.SellQuantity.Position.Y,"Sell beside Close")
 click("SellQuantity");assert(requests[#requests].Basket.Copper==count,"Defaults to all selected ore")
 assert(not body:FindFirstChild("SaleQuantity") and body:FindFirstChild("ShopGrid"),"Ore sale returns to same store grid")
 click("SellOre_Copper");preview(3);click("SellQuantity");local r=requests[#requests];assert(r.Source==store and r.Basket.Copper==3 and r.Basket.Clay==0 and r.Basket.Coal==0,"Individual source/quantity/isolation")
 assert(not body:FindFirstChild("SaleQuantity") and body:FindFirstChild("ShopGrid"),"Partial sale closes ore page")
 click("SellOre_Copper")
 click("CloseSaleQuantity");assert(body:FindFirstChild("ShopGrid") and footer:FindFirstChild("SellButton"),"Close restores ore list")
end
check("Bag",12);check("Warehouse",30)
local function layout()if gui.AbsoluteSize.X>0 then render()end end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
render()
local control=Instance.new("BindableEvent");control.Name="SellPreviewControl";control.Parent=gui
control.Event:Connect(function(action)if action=="List" then transferSelection=nil;render() elseif action=="Warehouse" then mode="Warehouse";transferSelection=nil;render() elseif action=="Copper" then mode="Sell";sellSource="Warehouse";transferSelection=nil;render();click("SellOre_Copper") end end)
print("PASS sale screen: Bag/Warehouse bulk, selected quantity, ore isolation, full replacement and Close; all requests intercepted")
return gui
]==]
require(module)
