local F=require('../src/core/ForestRules')
local n,left,work=F.Hit(8,0,2,30);assert(n==0 and left==8 and work==2)
n,left,work=F.Hit(left,work,2,30);assert(n==1 and left==7 and work==0)
n,left,work=F.Hit(8,0,8,30);assert(n==2 and left==6 and work==0)
for strength=1,40 do for free=0,12 do for legs=0,8 do for damage=0,3 do
 local got,remain,partial=F.Hit(legs,damage,strength,free)
 assert(got>=0 and got<=free and got<=legs and remain+got==legs and partial>=0 and partial<4)
 if free==0 or legs==0 then assert(got==0 and remain==legs and partial==damage) end
end end end end
assert(F.Hit(8,0,100,1)==1 and F.Hit(8,0,100,30)==8)
local cost,cash,orb=F.Trade('SellOne',1);assert(cost==1 and cash==5 and orb==0)
cost,cash,orb=F.Trade('SellAll',37);assert(cost==37 and cash==185 and orb==0)
cost,cash,orb=F.Trade('Orb',29);assert(cost==0)
cost,cash,orb=F.Trade('Orb',30);assert(cost==30 and cash==0 and orb==1)
local tc,tm,to,tt=F.Trade('Torch',9);assert(tc==0)
tc,tm,to,tt=F.Trade('Torch',10);assert(tc==10 and tm==0 and to==0 and tt==1)
tc,tm,to,tt=F.Trade('Torch',27);assert(tc==10 and tt==1)
assert(F.Trade('forged',100)==0 and F.CorpseSeconds==300)
print('PASS spider cumulative strength, 8-leg exhaustion, partial work, capacity and trader prices')
