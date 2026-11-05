-- EDIT or Client Play: actual Welcome source/native UI, synthetic attributes and intercepted requests.
assert(game:GetService('RunService'):IsStudio() and (not game:GetService('RunService'):IsRunning() or game:GetService('RunService'):IsClient()))
local mining=game.ReplicatedStorage.Mining
local old=game.CoreGui:FindFirstChild('WelcomeResetReview');if old then old:Destroy() end
local prior=mining:FindFirstChild('WelcomeResetReviewModule');if prior then prior:Destroy() end
local module=Instance.new('ModuleScript');module.Name='WelcomeResetReviewModule';module.Parent=mining
local source=game.StarterPlayer.StarterPlayerScripts.Welcome.Source
source=source:gsub('local player=game%.Players%.LocalPlayer',''):gsub('local mining=game%.ReplicatedStorage:WaitForChild%("Mining"%)',''):gsub('local UI=require%(mining%.UI%)','')
module.Source=[[
local realUI=require(game.ReplicatedStorage.Mining.UI)
local UI=table.clone(realUI);local resize;local acknowledge
function UI.DismissOutside(_,callback) acknowledge=callback end
function UI.Responsive(gui,callback) resize=callback;return realUI.Responsive(gui,callback) end
function UI.Button(parent,text,size,position,callback) acknowledge=callback;return realUI.Button(parent,text,size,position,callback) end
local attributes={ProfileReady=true,TutorialStep=0,TutorialSeenStep=-1}
local signals={};local requests={}
local player={}
function player:GetAttribute(key)return attributes[key]end
function player:SetAttribute(key,value)
 local previous=attributes[key];attributes[key]=value
 if previous~=value and signals[key] then signals[key]:Fire() end
end
function player:GetAttributeChangedSignal(key)
 if not signals[key] then signals[key]=Instance.new('BindableEvent') end
 return signals[key].Event
end
function player:WaitForChild()return game.CoreGui end
local mining={GameRequest={FireServer=function(_,...)table.insert(requests,{...})end}}
]]..source..[[
gui.Name='WelcomeResetReview'
return {GUI=gui,Title=title,Message=message,Player=player,Requests=requests,Resize=function(v)resize(false,v)end,Acknowledge=function()acknowledge()end}
]]
local review=require(module);local p=review.Player
local function set(values)for k,v in values do p:SetAttribute(k,v) end;task.wait(.05)end
local function visible(text)
 assert(review.GUI.Enabled and review.Title.Text==text,'Missing native message: '..text)
 for _,size in {Vector2.new(1280,720),Vector2.new(390,844),Vector2.new(740,360)} do
  review.Resize(size);task.wait(.05);assert(review.Title.TextFits and review.Message.TextFits,'Native message text clipped: '..text)
 end
end
visible('WELCOME TO MINING VALLEY');review.Acknowledge();assert(not review.GUI.Enabled)
set({TutorialSeenStep=0,TutorialStep=1,LocalMenuMode='Pickaxes',LocalShopActive=true})
visible('YOUR FIRST PICKAXE!');review.Acknowledge();assert(review.Requests[#review.Requests][2]==1)
set({TutorialSeenStep=1,TutorialStep=2,LocalShopActive=false});visible('YOUR FIRST ORE!');review.Acknowledge()
set({TutorialSeenStep=2,TutorialStep=3,LocalMenuMode='Sell',LocalShopActive=true});visible('YOUR FIRST SALE!');review.Acknowledge()
set({TutorialSeenStep=3,SpannerTipTriggered=true,LocalMenuMode='Miners'})
visible('REPAIRING YOUR MINERS');review.Acknowledge();assert(review.Requests[#review.Requests][2]=='Spanner')
set({SpannerTipSeen=true,SpannerTipTriggered=false,LocalShopActive=false,TutorialStep=0,TutorialSeenStep=-1,GameplayResetVersion=1})
visible('WELCOME TO MINING VALLEY')
review.Acknowledge();set({TutorialStep=3,TutorialSeenStep=3,SpannerTipSeen=false,SpannerTipTriggered=true,LocalShopActive=true,LocalMenuMode='Miners'})
visible('REPAIRING YOUR MINERS')
set({SpannerTipSeen=true,SpannerTipTriggered=false,LocalShopActive=false,TutorialStep=0,TutorialSeenStep=-1,GameplayResetVersion=2})
review.Resize(Vector2.new(390,844))
print('PASS native welcome/pickaxe/ore/sale messages, desktop/portrait/short text fit, shop overlays, intercepted acknowledgements and repeated main/contextual reset with no readiness transition')
-- Review fixture only: destroy CoreGui.WelcomeResetReview and Mining.WelcomeResetReviewModule afterwards.
