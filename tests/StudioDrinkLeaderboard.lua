-- EDIT only. Actual presentation sources with synthetic players, no grants or saves.
assert(game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning())
local mining=game.ReplicatedStorage.Mining
local modules={}
local function load(source,parent)
 local module=Instance.new("ModuleScript");module.Name="DrinkRankAcceptance";module.Parent=parent;module.Source=source;table.insert(modules,module);return require(module)
end
local drinks=load(game.ServerScriptService.DrinkTools.Source,game.ServerScriptService)
local rig=Instance.new("Model");rig.Name="DrinkArtReview";rig.Parent=workspace
local humanoid=Instance.new("Humanoid");humanoid.Parent=rig
for _,name in {"Head","RightHand"} do local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CFrame=CFrame.new(0,100,0);p.Parent=rig end
local bag=Instance.new("Backpack")
local p={Character=rig,UserId=7,Name="MyActualSeventhPlace"}
function p:GetAttribute(k) return ({ProfileReady=true,EnergyDrinks=1})[k] end
function p:FindFirstChildOfClass(k)if k=="Backpack" then return bag end end
function p:GetAttributeChangedSignal()return Instance.new("BindableEvent").Event end
function p:WaitForChild()return game.CoreGui end
function p:SetAttribute()end
p.CharacterAdded=Instance.new("BindableEvent").Event;p.CharacterRemoving=p.CharacterAdded
_G.DrinkRankReviewPlayer=p
drinks.Sync(p);local tool=bag:FindFirstChildOfClass("Tool");assert(tool)
-- Emulate equip replication arriving at different transforms for each decoration.
for i,v in tool:GetChildren() do if v:IsA("BasePart") then v.Anchored=true;v.CFrame=CFrame.new(i*10,100,0) end end
tool.Parent=rig
local source=game.StarterPlayer.StarterPlayerScripts.Consume.Source
source=source:gsub("local player=game.Players.LocalPlayer","local player=_G.DrinkRankReviewPlayer")
source=source:gsub('local RunService=game:GetService%("RunService"%)',"local render;local RunService={RenderStepped={Connect=function(_,fn)render=fn end}}")
local consume=load(source.."\nreturn {Play=play,Render=function(t) current.Start=os.clock()-t;render();return current end,Stop=stop}",mining)
consume.Play("EnergyDrink")
for _,t in {.01,.2,.5,.9,1.2,1.39} do
 local c=consume.Render(t);local handle
 for _,entry in c.Parts do if entry.Part.Name=="Handle" then handle=entry.Part end end
 assert(handle and #c.Parts==6)
 for _,entry in c.Parts do
  local actual=handle.CFrame:ToObjectSpace(entry.Part.CFrame)
  local expected=entry.Part:GetAttribute("ConsumptionOffset")
  assert((actual.Position-expected.Position).Magnitude<.001,"Separated "..entry.Part.Name)
  assert(actual.RightVector:Dot(expected.RightVector)>.9999,"Rotated decoration")
 end
end
consume.Stop();rig:Destroy();bag:Destroy()
local rulesModule=mining.WealthRules:Clone();rulesModule.Parent=mining
local rules=require(rulesModule);table.insert(modules,rulesModule)
_G.DrinkRankReviewRules=rules
source=game.StarterPlayer.StarterPlayerScripts.Leaderboard.Source
source=source:gsub("local player=game.Players.LocalPlayer","local player=_G.DrinkRankReviewPlayer")
source=source:gsub("local Rules=require%(mining.WealthRules%)","local Rules=_G.DrinkRankReviewRules")
source=source:gsub("local UI=require%(mining.UI%)", "local UI=table.clone(require(mining.UI));function UI.DismissOutside()end;local resize;function UI.Responsive(_,fn)resize=fn end")
source=source:sub(1,assert(source:find("require%(mining.VillageClick%)"))-1)
source=source.."\nreturn {GUI=gui,Card=card,Draw=draw,Lists=popupLists,Resize=function(v)resize(false,v)end,Open=function()setOpen(true)end}"
local review=load(source,mining);review.GUI.Name="DrinkRankReview";review.Open()
local board=workspace.MiningValley["Village leaderboard"]:Clone();board.Parent=nil
local rows={};for i=1,10 do rows[i]={UserId=i,Name=i==7 and p.Name or "Miner"..i,Cash=1000-i,Level=10} end
for _,kind in {"Server","AllTime"} do board:SetAttribute(kind.."Rows",game.HttpService:JSONEncode(rows)) end
for _,width in {620,366} do
 review.Resize(Vector2.new(width+24,844))
 for _,kind in {"Server","AllTime"} do
  local list=review.Lists[kind];review.Draw(board,kind,list);review.Draw(board,kind)
  assert(list.Row6.Rank.Text=="7" and board[kind].Notice.Row6.Rank.Text=="7")
  assert(list.PersonalDivider.Visible and list.PersonalDivider.Size.Y.Offset==4)
  task.wait(.1);assert(list.Row6.PlayerName.TextFits and list.Row6.Rank.TextFits)
 end
end
p.UserId=3;review.Draw(board,"Server",review.Lists.Server)
assert(not review.Lists.Server.Row6.Visible and not review.Lists.Server.PersonalDivider.Visible)
p.UserId=7;review.Draw(board,"Server",review.Lists.Server)
review.Lists.AllTime.Visible=false
for _,module in modules do module:Destroy() end
board:Destroy();_G.DrinkRankReviewPlayer=nil;_G.DrinkRankReviewRules=nil
print("PASS native drink offsets across six animation phases after unsettled equip; board/popup actual rank7, top-five deduplication, thick divider and desktop/phone-width text fit")
-- Remove CoreGui.DrinkRankReview after visual inspection.
