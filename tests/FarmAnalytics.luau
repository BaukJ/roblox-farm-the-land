local fs=require("@lune/fs")
local Tutorial=require("../src/FarmTutorial")
local events={}
local failAt
local studio=false
local tokens={}
local analytics={LogFunnelStepEvent=function(_,_,name,session,step,label)
	assert(session==nil)
	if failAt==label then error("temporary analytics error") end
	table.insert(events,{Name=name,Step=step,Label=label})
end}
local service=assert(loadstring(fs.readFile("src/FarmAnalytics.lua"),"=FarmAnalytics"))
local env=setmetatable({
	game={ReplicatedStorage={Mining={FarmCatalog="catalog",FarmTutorial="tutorial"}},GetService=function(_,name)
		return name=="AnalyticsService" and analytics or {IsStudio=function() return studio end}
	end},
	require=function(name)
		return name=="tutorial" and Tutorial or {Order={Grains={},Bushes={},Saplings={},Candy={}}}
	end,
	Enum={AnalyticsCustomFieldKeys={CustomField01={Name="1"},CustomField02={Name="2"},CustomField03={Name="3"}}},
},{__index=getfenv()})
local Analytics=setfenv(service,env)()
local player={Parent=true,GetAttribute=function(_,key) return tokens[key] end}
local function profile(step,flags)
	return {Tutorial=step,OnboardingFlags=flags or {},OnboardingStep=0}
end

local data=profile(Tutorial.Buy)
Analytics.Bind(player,data)
assert(#events==1 and events[1].Label=="Joined Farm the Land")
assert(Analytics.MarkTutorialCheckpoint(player,data,"BuyShopOpened"))
assert(#events==2 and events[2].Label=="Opened Buy stall")
data.Tutorial=Tutorial.Plant
Analytics.SyncTutorial(player,data)
assert(#events==3 and events[3].Label=="Bought Wheat seed")
assert(Analytics.MarkTutorialCheckpoint(player,data,"FieldEntered"))
assert(#events==4 and events[4].Label=="Reached own field")
assert(not Analytics.MarkTutorialCheckpoint(player,data,"PlotBought"))

failAt="Collected first coins"
data.Tutorial=Tutorial.CollectFinal
Analytics.SyncTutorial(player,data)
assert(#events==6 and data.OnboardingStep==6)
failAt=nil
Analytics.Bind(player,data)
assert(#events==12 and events[7].Label=="Collected first coins" and events[12].Label=="Sold leftover Wheat")
data.Tutorial=Tutorial.Complete
Analytics.SyncTutorial(player,data)
assert(#events==15 and events[13].Label=="Collected final coins")
assert(Analytics.MarkTutorialCheckpoint(player,data,"PlotBought"))
assert(Analytics.MarkTutorialCheckpoint(player,data,"BarleyPlanted"))
assert(#events==17 and events[16].Name=="FarmFirstExpansion" and events[17].Name=="FarmFirstBarley")
assert(not Analytics.MarkTutorialCheckpoint(player,data,"BarleyPlanted"))
Analytics.Bind(player,data)
assert(#events==17,"rejoining a completed funnel doesn't report it again")

local old=profile(Tutorial.Complete,{Joined=true})
Analytics.Bind(player,old)
assert(not Analytics.MarkTutorialCheckpoint(player,old,"PlotBought") and #events==17)
local skipped=profile(Tutorial.Buy)
skipped.TutorialSkipped=true
Analytics.Bind(player,skipped)
studio=true
Analytics.Bind(player,profile(Tutorial.Buy))
studio=false
tokens.AdminEnabled=true
Analytics.Bind(player,profile(Tutorial.Buy))
assert(#events==17,"no replay of historical or skipped tutorials and no Studio or admin emission")

print("PASS: farm tutorial funnel order, saved retry, final collection, independent milestones and cohort guards")
