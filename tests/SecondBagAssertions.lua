end
local service=factory()
service.Request(p);assert(p:GetAttribute('SecondBagLevel')==-1 and prompts==0,'Unconfigured live purchases must not grant or prompt')
studio=true;near=false;service.Request(p);assert(p:GetAttribute('SecondBagLevel')==-1,'Workshop range required')
near=true;for i=0,2 do service.Request(p);assert(p:GetAttribute('SecondBagLevel')==i)end
service.Request(p);assert(p:GetAttribute('SecondBagLevel')==2,'Preview cap')
studio=false;Config.SecondBagPassIds={101,102,103};owns[102]=true
assert(service.Sync(p) and p:GetAttribute('SecondBagLevel')==1,'Pass ownership restores stage on joining')
fail=true;assert(not service.Sync(p) and p:GetAttribute('SecondBagLevel')==1 and not p:GetAttribute('SecondBagVerified'),'Ownership failure must not erase verified tier')
service.Request(p);assert(prompts==0,'Do not prompt while ownership is unknown')
fail=false;assert(service.Sync(p));service.Request(p);assert(prompts==1 and p:GetAttribute('SecondBagLevel')==1,'Prompt alone cannot grant a paid upgrade')
owns[103]=true;service.Sync(p);assert(p:GetAttribute('SecondBagLevel')==2,'Verified pass grants final stage')
print('PASS paid bag: live preview rejected, range/cap, restored pass ownership, failed verification and no grant from prompting')
