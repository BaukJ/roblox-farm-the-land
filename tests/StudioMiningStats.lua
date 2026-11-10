-- Studio Command Bar, Edit or Client Play. Cosmetic fixture; no purchases, grants or profile access.
assert(game:GetService("RunService"):IsStudio())
local shared=game.ReplicatedStorage.Mining
local root=Instance.new("Folder");root.Name="MiningStatsReviewModules";root.Parent=game.ReplicatedStorage
for _,id in {"Config","Rules","Progression","UI","PickaxeModel","MinerModel","MinerPreview"} do local m=shared[id]:Clone();m.Parent=root end
local shop=game.StarterPlayer.StarterPlayerScripts.Shop.Source
local first=assert(shop:find("local function closePickaxeStats()",1,true))
local last=assert(shop:find("local function drawPickaxes()",first,true))
local factory=Instance.new("ModuleScript");factory.Name="StatsFixture";factory.Parent=root
factory.Source=[[
local root=script.Parent
local Config=require(root.Config)
local Rules=require(root.Rules)
local Progression=require(root.Progression)
local UI=require(root.UI)
local MinerPreview=require(root.MinerPreview)
local compact=tostring
local signal=Instance.new("BindableEvent")
local player={GetAttribute=function(_,key) return key=="MiningSpeed" and 0 or nil end,GetAttributeChangedSignal=function() return signal.Event end}
local screen=Instance.new("ScreenGui");screen.Name="MiningStatsReview";screen.IgnoreGuiInset=true;screen.DisplayOrder=200;screen.Parent=game.CoreGui
local gui=Instance.new("Frame");gui.Size=UDim2.fromOffset(380,450);gui.Position=UDim2.new(.5,-190,.5,-225);gui.BackgroundColor3=UI.Colors.Panel;gui.Parent=screen
local panel=Instance.new("Frame");panel.Parent=gui
local mode="Inventory"
local pickaxeStats
]]..shop:sub(first,last-1)..[[
return {Show=showPickaxeStats,Close=closePickaxeStats,Info=pickaxeInfo,Gui=gui,Screen=screen,Signal=signal,Root=root}
]]
local review=require(factory)
_G.MiningStatsReview=review
task.spawn(function()
 local spec={Head="H22",Engine="E10",Basket="B10",Frame="F2"}
 for _,size in {Vector2.new(380,680),Vector2.new(780,450),Vector2.new(380,450)} do
  review.Gui.Size=UDim2.fromOffset(size.X,size.Y);review.Gui.Position=UDim2.new(.5,-size.X/2,.5,-size.Y/2)
  for _,case in {{"Wooden"},{"Industrialdiamond"},{"Iron",nil,321},{nil,spec},{nil,spec,12345,true}} do
   review.Show(table.unpack(case));task.wait(.15)
   local stats=review.Gui.PickaxeStats
   for _,obj in stats:GetDescendants() do if obj:IsA("TextLabel") then assert(obj.TextFits,"Clipped "..tostring(size).." "..obj.Text) end end
   if case[4] then
    local geometry=stats.Card.StatsScroll.PickaxeIcon:FindFirstChildWhichIsA("ViewportFrame").Miner.Geometry
    local frame=false;for _,part in geometry:GetChildren() do if part:GetAttribute("Component")=="Frame" then frame=true end end
    assert(frame,"Bagged miner picture must include its frame")
   end
   review.Close()
  end
 end
 review.Show(nil,spec,12345,true)
 print("PASS native actual-source stats: portrait/landscape/desktop text fit and complete bagged-miner picture")
end)
-- Cleanup: local r=_G.MiningStatsReview;r.Close();r.Screen:Destroy();r.Signal:Destroy();r.Root:Destroy();_G.MiningStatsReview=nil
