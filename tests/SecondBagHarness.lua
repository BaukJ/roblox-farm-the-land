local studio=false;local near=true;local fail=false;local owns={};local prompts=0
local Marketplace={UserOwnsGamePassAsync=function(_,_,id)if fail then error('offline') end return owns[id]==true end,PromptGamePassPurchase=function()prompts+=1 end}
local RunService={IsStudio=function()return studio end}
local Config={SecondBagPassIds={0,0,0},Upgrades={BagCapacity={MaxLevel=2}}}
local Commerce={Passes={SecondPouch={Id=0,GemPrice=100}}}
local Shop={Near=function()return near end}
local coins=1000;local gems=0
local Progression={SecondBagStage=function(p)return math.max(p:GetAttribute('SecondBagLevel') or -1,p:GetAttribute('SecondPouchRank') or 0)end,SecondPouchQuote=function()return {GemPrice=150,RequiredLevel=5}end,PlayerLevel=function()return 100 end}
local Economy={SpendGems=function(_,price) if gems<price then return false end;gems-=price;return true end,Spend=function(_,quote)if coins<quote.Cash then return false,'Not enough coins' end;coins-=quote.Cash;return true end}
local p={Parent=true,UserId=42,Attributes={SecondBagLevel=-1}}
function p:GetAttribute(k)return self.Attributes[k]end
function p:SetAttribute(k,v)self.Attributes[k]=v end
local function factory()
