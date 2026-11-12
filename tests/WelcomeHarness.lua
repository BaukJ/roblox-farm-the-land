-- Runs the real Welcome client state/acknowledgement logic with UI-only stubs.
local function signal()
 local handlers={}
 return {Connect=function(_,fn)table.insert(handlers,fn)end,Fire=function(_,...)for _,fn in handlers do fn(...) end end}
end
local methods={}
function methods:WaitForChild(name)return self[name]end
function methods:GetAttribute(name)return self.Attributes[name]end
function methods:GetAttributeChangedSignal(name)
 self.Signals[name]=self.Signals[name] or signal();return self.Signals[name]
end
function methods:SetAttribute(name,value)
 if self.Attributes[name]==value then return end
 self.Attributes[name]=value;if self.Signals[name] then self.Signals[name]:Fire() end
end
function methods:FindFirstChildOfClass(class)
 for _,child in self.Children do if child.ClassName==class then return child end end
end
local function node(class,parent)
 local n=setmetatable({ClassName=class,Children={},Attributes={},Signals={}}, {
  __index=methods,
  __newindex=function(self,key,value)
   rawset(self,key,value)
   if key=="Parent" and value then table.insert(value.Children,self);value[self.Name or self.ClassName]=self end
  end,
 })
 if parent then n.Parent=parent end;return n
end
local Instance={new=node}
local UDim={new=function(...)return {...}end}
local UDim2={new=function(xs,xo,ys,yo)return {X={Scale=xs or 0,Offset=xo or 0},Y={Scale=ys or 0,Offset=yo or 0}}end}
UDim2.fromScale=function(x,y)return UDim2.new(x,0,y,0)end
UDim2.fromOffset=function(x,y)return UDim2.new(0,x,0,y)end
local Vector2={new=function(x,y)return {X=x,Y=y}end}
local Color3={new=function(...)return {...}end,fromRGB=function(...)return {...}end}
local ColorSequence={new=function(...)return {...}end}
local Enum={Font={GothamBold="bold"}}
local task={defer=function(fn)fn()end,delay=function(_,fn)fn()end}
local requests={};local responsive
local UI={}
function UI.DismissOutside(card,callback) card.DismissOutside=callback end
function UI.Text(parent,text,size,position,fontSize)
 local n=node("TextLabel");n.Text=text;n.Size=size;n.Position=position;n.TextSize=fontSize;n.Parent=parent;return n
end
function UI.Button(parent,text,size,position,callback)
 local n=UI.Text(parent,text,size,position);n.Activate=callback;return n
end
function UI.Responsive(_,callback)responsive=callback end
local player=node("Player");player.PlayerGui=node("PlayerGui")
local mining={GameRequest={FireServer=function(_,...)table.insert(requests,{...})end}}
local game={Players={LocalPlayer=player},ReplicatedStorage={WaitForChild=function()return mining end}}
player:SetAttribute("ProfileReady",true);player:SetAttribute("TutorialStep",0);player:SetAttribute("TutorialSeenStep",-1)
local function run(gui)
 assert(gui.Enabled,'Fresh/reset players must see the welcome popup alongside arrows')
 local prizeLine=false
 for _,v in gui.Backdrop.WelcomeCard.Children do
  if v.Text and v.Text:find("\nComplete the tutorial for a special prize",1,true) then prizeLine=true end
 end
 assert(prizeLine,"The welcome message must promise the tutorial prize on its own line")
 local button=gui.Backdrop.WelcomeCard.Children[#gui.Backdrop.WelcomeCard.Children]
 button.Activate();assert(not gui.Enabled and requests[#requests][1]=='TutorialSeen' and requests[#requests][2]==0)
 player:SetAttribute('TutorialSeenStep',0)
 for step=1,3 do
  player:SetAttribute('TutorialStep',step)
  assert(not gui.Enabled,'The checklist replaces the old milestone popup')
 end
 local function set(values)for key,value in values do player:SetAttribute(key,value)end end
 assert(gui.Backdrop.WelcomeCard.DismissOutside==nil,"Tutorial must require its own acknowledgement button")
 set({LocalShopActive=true,LocalMenuMode="Miners",WorkshopTipTriggered=true,MinerBuiltTipTriggered=true})
 local minerText=false
 for _,v in gui.Backdrop.WelcomeCard.Children do if v.Text and v.Text:find("Your new miner is in your bag!",1,true) then
  minerText=v.Text:find("miner slot on the floor",1,true) and v.Text:find("side of the shop",1,true)
 end end
 assert(gui.Enabled and minerText,"First completed miner must show placement help above the workshop")
 button.Activate();assert(requests[#requests][1]=="SideTipSeen" and requests[#requests][2]=="MinerBuilt")
 set({MinerBuiltTipSeen=true,WorkshopTipSeen=true,LocalShopActive=false})
 set({MinerBuiltTipTriggered=false});set({MinerBuiltTipTriggered=true});assert(not gui.Enabled,"Later miners must not repeat first-miner help")
 set({PedlarTipTriggered=true,LocalMerchantKind="Dwarf",LocalMerchantActive=true})
 assert(not gui.Enabled,"Pedlar tip must not cover another merchant")
 player:SetAttribute("LocalMerchantKind","Pedlar")
 assert(gui.Enabled,"First pedlar introduction must beat pending starter tutorial")
 set({LocalGiftActive=true});assert(not gui.Enabled,"Gifts keep priority")
 set({LocalGiftActive=false});assert(gui.Enabled)
 button=gui.Backdrop.WelcomeCard.Children[#gui.Backdrop.WelcomeCard.Children]
 assert(button.Name=="Continue");button.Activate()
 assert(not gui.Enabled and requests[#requests][1]=="SideTipSeen" and requests[#requests][2]=="Pedlar")
 set({LocalMerchantActive=false});set({LocalMerchantActive=true});assert(not gui.Enabled,"Dismissed tip must not repeat before server acknowledgement")
 set({PedlarTipSeen=true,LocalMerchantActive=false,TutorialSeenStep=3,LocalShopActive=true,LocalMenuMode="Miners",SpannerTipTriggered=true})
 assert(gui.Enabled,"Wrench purchase tip must appear above workshop")
 for _,size in {{X=1280,Y=720},{X=390,Y=844},{X=740,Y=360}} do responsive(false,size);assert(gui.Enabled) end
 set({LocalMenuMode="Warehouse"});assert(not gui.Enabled,"Defer wrench instructions in unrelated menu")
 set({LocalMenuMode="Miners",SpannerTipSeen=true});assert(not gui.Enabled,"Saved seen flag suppresses wrench tip")
 set({SpannerTipTriggered=false});set({SpannerTipTriggered=true});assert(not gui.Enabled,"Later wrench purchases must not repeat tutorial")
 set({LocalShopActive=false,LeaderboardTipTriggered=true});assert(gui.Enabled and gui.Backdrop.WelcomeCard.Children[4]~=nil)
 button.Activate();assert(requests[#requests][2]=="Leaderboard")
 set({LeaderboardTipSeen=true,CrownTipTriggered=true});assert(gui.Enabled)
 button.Activate();assert(requests[#requests][2]=="Crown")
 set({CrownTipSeen=true,CrownTipTriggered=false});set({CrownTipTriggered=true});assert(not gui.Enabled,"First-crown tip must not repeat")
 set({LocalShopActive=true,LocalMenuMode="SharedBin",RubbishBinTipTriggered=true})
 assert(gui.Enabled,"First bin introduction must appear over its menu")
 local found=false
 for _,v in gui.Backdrop.WelcomeCard.Children do if v.Text=="Put items in the rubbish bin you no longer want, they will disappear eventually. Maybe someone else might want it too... One man's trash is another man's gold!" then found=true end end
 assert(found,"Rubbish bin tutorial wording changed")
 button.Activate();assert(requests[#requests][2]=="RubbishBin" and not gui.Enabled)
 set({RubbishBinTipSeen=true,LocalShopActive=false});set({LocalShopActive=true});assert(not gui.Enabled,"Bin tutorial repeated")
 -- Replication may omit the brief ProfileReady=false interval. Generation alone
 -- must clear all local dismissals and restart both main/contextual messages.
 set({LocalShopActive=false,TutorialStep=0,TutorialSeenStep=-1,GameplayResetVersion=1})
 assert(gui.Enabled,'Reset did not restore welcome without a readiness transition')
 button.Activate();assert(requests[#requests][1]=='TutorialSeen' and requests[#requests][2]==0)
 set({TutorialSeenStep=0,LocalMenuMode='Pickaxes',LocalShopActive=true,TutorialStep=1})
 assert(not gui.Enabled,'The checklist replaces the first-pickaxe popup')
 set({LocalShopActive=false,TutorialStep=2});assert(not gui.Enabled,'The checklist replaces the first ore popup')
 set({LocalMenuMode='Sell',LocalShopActive=true,TutorialStep=3});assert(not gui.Enabled,'The checklist replaces the first sale popup')
 set({TutorialSeenStep=3,LocalShopActive=false,SpannerTipSeen=false,SpannerTipTriggered=false,GameplayResetVersion=2})
 set({LocalMenuMode='Miners',LocalShopActive=true,SpannerTipTriggered=true});assert(gui.Enabled,'Contextual dismissal survived reset')
 print("PASS real tutorial client: explicit acknowledgement, first-miner placement help/priority/once-only, first pedlar priority, merchant isolation, gift exclusion, acknowledgements/reopen, wrench context and seen suppression")
end
