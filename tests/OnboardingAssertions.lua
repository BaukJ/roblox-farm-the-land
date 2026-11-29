local sent={};local messages={};local saved=0;local studio=false;local failures=0
local Config={PickaxeOrder={'Wooden','Copper'},InventoryOreOrder={'Clay','Copper'}}
local Profiles={Save=function() saved+=1 end}
local Run={IsStudio=function() return studio end}
local Analytics={LogOnboardingFunnelStepEvent=function(_,p,step,name)
 if failures>0 then failures-=1;error('temporary analytics failure') end
 table.insert(sent,{Player=p,Step=step,Name=name})
end}
function Analytics:LogCustomEvent(p,event,value,fields) table.insert(messages,{Player=p,Event=event,Value=value,Fields=fields}) end
local game={GetService=function(_,name) return name=='RunService' and Run or Analytics end}
local task={spawn=function(f,...)f(...)end,wait=function()end}
local warn=function()end
local function fixture(step)
 local a={ProfileReady=true,OnboardingAnalyticsStep=step};local listeners={}
 local p={}
 function p:GetAttributes()return table.clone(a)end
 local all={};p.AttributeChanged={Connect=function(_,f)
  local c={Active=true,Callback=f};function c:Disconnect()self.Active=false end;table.insert(all,c);return c
 end}
 function p:GetAttribute(k)return a[k]end
 function p:SetAttribute(k,v)
  local before=a[k];a[k]=v
  if before~=v then for _,c in listeners[k] or {} do if c.Active then c.Callback() end end end
  if before~=v then for _,c in all do if c.Active then c.Callback(k) end end end
 end
 function p:GetAttributeChangedSignal(k)
  return {Connect=function(_,f)
   listeners[k]=listeners[k] or {};local c={Callback=f,Active=true};table.insert(listeners[k],c)
   function c:Disconnect()self.Active=false end;return c
  end}
 end
 return p
end
local function run(Service)
 local p=fixture(0);Service.Bind(p);Service.Bind(p)
 assert(#sent==1 and sent[1].Step==1 and p:GetAttribute('OnboardingAnalyticsStep')==1)
 p:SetAttribute('QuestSold',1);p:SetAttribute('QuestMined_Clay',1);assert(#sent==1,'Skipped steps fabricated completion')
 p:SetAttribute('QuestBought_Wooden',1);assert(#sent==2 and sent[2].Step==2)
 p:SetAttribute('QuestBought_Copper',1);assert(#sent==2,'Repeat purchases duplicated milestone')
 p:SetAttribute('ProfileReady',false);p:SetAttribute('QuestMined_Clay',2);assert(#sent==2)
 p:SetAttribute('ProfileReady',true);p:SetAttribute('QuestMined_Clay',3);assert(#sent==3 and sent[3].Step==3)
 failures=2;p:SetAttribute('QuestSold',2);assert(#sent==4 and sent[4].Step==4 and failures==0,'Retry/order failure')
 Service.Cleanup(p);p:SetAttribute('QuestSold',3);assert(#sent==4)
 local again=fixture(3);Service.Bind(again);assert(#sent==7 and sent[5].Step==1 and sent[7].Step==3,'Actual saved milestones must replay for deduplicated recovery')
 again:SetAttribute('QuestSold',1);assert(#sent==8 and sent[8].Step==4,'Rejoin cannot finish onboarding')
 local legacy=fixture(-1);Service.Bind(legacy);legacy:SetAttribute('QuestBought_Wooden',1);assert(#sent==8,'Legacy player counted as new')
 local admin=fixture(0);admin:SetAttribute('AdminEnabled',true);Service.Bind(admin);assert(#sent==8)
 local reset=fixture(0);Service.Bind(reset);reset:SetAttribute('GameplayResetVersion',1);reset:SetAttribute('QuestBought_Wooden',1);assert(#sent==9 and reset:GetAttribute('OnboardingAnalyticsStep')==1,'Reset contaminated cohort')
 studio=true;local preview=fixture(0);Service.Bind(preview);preview:SetAttribute('QuestBought_Wooden',1);assert(#sent==9,'Studio emitted production analytics')
 assert(saved>=6)
 studio=false;failures=3;local outage=fixture(0);local before=#sent;Service.Bind(outage)
 assert(outage:GetAttribute('OnboardingAnalyticsStep')==1 and #sent==before,'Analytics outage blocked or fabricated progress')
 outage:SetAttribute('QuestBought_Wooden',1);assert(outage:GetAttribute('OnboardingAnalyticsStep')==2 and #sent==before+1,'Analytics outage broke later tracking')
 local tips=fixture(-1);tips:SetAttribute('BreadTipTriggered',true);tips:SetAttribute('BreadTipSeen',true);Service.Bind(tips)
 assert(#messages==0,'Loaded tutorial history replayed as new events')
 tips:SetAttribute('DepositTipTriggered',true);tips:SetAttribute('DepositTipSeen',true)
 assert(#messages==2 and messages[1].Fields.CustomField01=='Deposit' and messages[1].Fields.CustomField02=='Unlocked' and messages[2].Fields.CustomField02=='Acknowledged','First warehouse auto-dropoff not tracked')
 tips:SetAttribute('FutureFeatureTipTriggered',true);tips:SetAttribute('FutureFeatureTipSeen',true)
 assert(#messages==4 and messages[3].Fields.CustomField01=='FutureFeature','Future tip needs manual registration')
 tips:SetAttribute('EnergyTipTriggered',true);tips:SetAttribute('EnergyTipSeen',true);assert(#messages==6)
 tips:SetAttribute('ForgedTipSeen',true);assert(#messages==6,'Acknowledgement without trigger')
 tips:SetAttribute('FutureFeatureTipTriggered',false);tips:SetAttribute('FutureFeatureTipTriggered',true);assert(#messages==6,'Repeated first message duplicated')
 tips:SetAttribute('TutorialStep',2);tips:SetAttribute('TutorialSeenStep',2);assert(#messages==8 and messages[7].Fields.CustomField01=='MainStep2')
 tips:SetAttribute('GameplayResetVersion',1);tips:SetAttribute('ResetFeatureTipTriggered',true);assert(#messages==8,'Reset tip emitted')
 Service.Cleanup(tips);tips:SetAttribute('AfterCleanupTipTriggered',true);assert(#messages==8)
 studio=true;local localTips=fixture(-1);Service.Bind(localTips);localTips:SetAttribute('DepositTipTriggered',true);assert(#messages==8,'Studio tip emitted')
 for _,event in messages do assert(event.Event=='TutorialMessage' and event.Value==1 and event.Fields.CustomField03=='Existing player') end
 studio=false
 table.clear(sent)
 local tutorial=fixture(3);tutorial:SetAttribute('ChecklistStep',2);Service.Bind(tutorial)
 tutorial:SetAttribute('ChecklistStep',3);assert(#sent==3,'Checklist jumped ahead of first ore sale')
 tutorial:SetAttribute('QuestSold',1)
 assert(#sent==5 and sent[4].Name=='First ore sold' and sent[5].Name=='Mined 6 Clay')
 -- A sale can complete the current objective and an already-owned upgrade
 -- before the deferred listener reads the latest checklist index.
 tutorial:SetAttribute('ChecklistStep',5)
 assert(#sent==7 and sent[6].Name=='Sold 6 Clay' and sent[7].Name=='Bought Continuous Mining')
 for _,index in {6,7,8,9,15,16} do tutorial:SetAttribute('ChecklistStep',index) end
 assert(#sent==13 and sent[12].Name=='Mined and sold 40 Clay' and sent[13].Name=='Bought Copper pickaxe')
 assert(sent[8].Name=='Mined 25 Clay' and sent[9].Name=='Sold 25 Clay' and sent[10].Name=='Bought Run' and sent[11].Name=='Sat on a bench','Funnel analytics match the reordered tutorial route')
 tutorial:SetAttribute('ChecklistCount',50);assert(#sent==13,'Mining alone completed the Copper pair')
 tutorial:SetAttribute('ChecklistStep',22);assert(#sent==14 and sent[14].Name:match('^Tutorial completed'))
 tutorial:SetAttribute('ChecklistStep',16);tutorial:SetAttribute('ChecklistStep',22);assert(#sent==14,'Checklist duplicated milestones')
 for index,event in sent do assert(index==event.Step,'Checklist milestone order changed') end
 table.clear(sent)
 local returning=fixture(4);returning:SetAttribute('ChecklistStep',15);Service.Bind(returning)
 assert(#sent==12 and sent[12].Name=='Mined and sold 40 Clay','Saved checklist was not recovered on rejoin')
 returning:SetAttribute('GameplayResetVersion',1);returning:SetAttribute('ChecklistStep',22);assert(#sent==12,'Reset advanced checklist analytics')
 for _,excluded in {legacy,admin,reset,preview} do excluded:SetAttribute('ChecklistStep',22);assert(#sent==12) end
 local skipped=fixture(4);skipped:SetAttribute('ChecklistStep',0);Service.Bind(skipped)
 assert(#sent==16 and sent[16].Name=='First ore sold','Inactive checklist fabricated completion')
 local earlySale=fixture(4);earlySale:SetAttribute('ChecklistStep',2);Service.Bind(earlySale)
 assert(#sent==20,'First sale alone completed the Clay objective')
 earlySale:SetAttribute('ChecklistStep',3);assert(#sent==21 and sent[21].Step==5)
 studio=true
 local tutorialPreview=fixture(4);tutorialPreview:SetAttribute('ChecklistStep',16);Service.Bind(tutorialPreview)
 tutorialPreview:SetAttribute('ChecklistStep',22);assert(#sent==21,'Studio emitted checklist analytics')
 print('PASS starter checklist funnel: ordered milestones, early sale, coalesced objectives, rejoin, Copper completion and exclusion')
 print('PASS actual onboarding service: ordered real milestones, duplicates, readiness, legacy/admin/reset exclusion, rejoin/retry and Studio isolation')
 print('PASS automatic contextual tutorials: warehouse auto-dropoff, future names, energy, main-step acknowledgements, saved-history exclusion, deduplication and cleanup')
end
