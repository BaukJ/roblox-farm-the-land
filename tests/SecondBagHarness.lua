local studio=false;local near=true;local fail=false;local owns={};local prompts=0
local Marketplace={UserOwnsGamePassAsync=function(_,_,id)if fail then error('offline') end return owns[id]==true end,PromptGamePassPurchase=function()prompts+=1 end}
local RunService={IsStudio=function()return studio end}
local Config={SecondBagPassIds={0,0,0},Upgrades={BagCapacity={MaxLevel=2}}}
local Commerce={Passes={SecondPouch={Id=0}}}
local Shop={Near=function()return near end}
local p={Parent=true,UserId=42,Attributes={SecondBagLevel=-1}}
function p:GetAttribute(k)return self.Attributes[k]end
function p:SetAttribute(k,v)self.Attributes[k]=v end
local function factory()
