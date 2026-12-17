local Farmers={
	Order={
		{Id="Hand",Name="Farmhand",Speed=5,Price=25000,Color="879A60",RequiredRebirths=0},
		{Id="Grower",Name="Grower",Speed=8,Price=200000,Color="9B7753",RequiredRebirths=3},
		{Id="Harvester",Name="Harvester",Speed=12,Price=1500000,Color="557B9E",RequiredRebirths=6},
		{Id="Foreman",Name="Foreman",Speed=17,Price=12500000,Color="A86355",RequiredRebirths=9},
		{Id="Steward",Name="Steward",Speed=23,Price=100000000,Color="85639C",RequiredRebirths=12},
		{Id="Master",Name="Master Farmer",Speed=30,Price=800000000,Color="C19A48",RequiredRebirths=15},
	},
	ById={},
}
for _,worker in Farmers.Order do Farmers.ById[worker.Id]=worker end
for index,worker in Farmers.Order do worker.UpgradeIndex=index end
-- Up to twenty farmers can work at once; rank n gives n+1 slots.
Farmers.MaxSlots=20
Farmers.MaxRank=Farmers.MaxSlots-1
-- Runtime/save structure support is intentionally independent of progression.
-- Raising MaxSlots still requires an explicit economy/UI decision.
Farmers.MaxSupported=100
Farmers.MaxSalaryRank=10
Farmers.SalaryPeriod=5*60
Farmers.MaxDiscountRank=10
Farmers.DiscountStep=5
Farmers.DiscountVersion=2
Farmers.DiscountCosts={5,10,20,40,80,160,320,640,1280,2560}
Farmers.SalaryReductionCosts={5,10,20,40,80,160,320,640,1280,2560}
Farmers.MaxBagRank=4

function Farmers.Rank(ranks,id,maximum)
	local rank=type(ranks)=="table" and ranks[id] or ranks
	return math.clamp(math.floor(tonumber(rank) or 0),0,maximum or 10)
end

-- Each farmer type has its own upgrade prices.
function Farmers.UpgradeCost(offer,kind,rank)
	local maximum=kind=="Bag" and Farmers.MaxBagRank or 10
	if not offer or rank>=maximum then return nil end
	return 5*2^(offer.UpgradeIndex-1)*2^rank
end

function Farmers.BagSize(ranks,id)
	return 1+Farmers.Rank(ranks,id,Farmers.MaxBagRank)
end

-- Rebirth Tokens for the next slot: tripling for the first six slots, then five times dearer each time
-- (3, 9, 27, 81, 243, then 1,215 ... about 1.5 trillion for the twentieth).
function Farmers.SlotCost(rank)
	if rank<=4 then return 3*3^rank end
	return 243*5^(rank-4)
end

function Farmers.HireCost(offer,hired,rank)
	rank=Farmers.Rank(rank,offer.Id,Farmers.MaxDiscountRank)
	return math.floor(offer.Price*(hired+1)*(100-Farmers.DiscountStep*rank)/100)
end

function Farmers.DiscountCost(rank)
	return Farmers.DiscountCosts[rank+1]
end

-- Preserve the old 20% discount up to the new cap and refund unused ranks.
function Farmers.MigrateDiscount(rank)
	rank=math.clamp(math.floor(tonumber(rank) or 0),0,5)
	local refund=rank>=3 and 10 or 0
	for index=4,rank do refund+=Farmers.DiscountCosts[index] end
	return math.min(Farmers.MaxDiscountRank,rank*4),refund
end

function Farmers.Salary(offer,rank)
	rank=Farmers.Rank(rank,offer.Id,Farmers.MaxSalaryRank)
	return math.floor(offer.Price*(100-5*rank)/500)
end

function Farmers.TotalSalary(owned,rank)
	local total=0
	for _,offer in Farmers.Order do
		total+=Farmers.Salary(offer,rank)*(owned[offer.Id] or 0)
	end
	return total
end

function Farmers.SalaryReductionCost(rank)
	return Farmers.SalaryReductionCosts[rank+1]
end

function Farmers.Count(owned)
	local count=0
	for _,definition in Farmers.Order do
		count+=owned[definition.Id] or 0
	end
	return count
end

function Farmers.WorkerKey(id,index)
	return index==1 and id or id..":"..index
end

function Farmers.OwnsWorker(owned,key)
	if type(key)~="string" then return false end
	local id,index=key:match("^(%w+):(%d+)$")
	if not id then return (owned[key] or 0)>0 end
	index=tonumber(index)
	return index>=2 and index<=(owned[id] or 0) and key==Farmers.WorkerKey(id,index)
end

function Farmers.Active(owned,rank)
	local active={}
	for i=#Farmers.Order,1,-1 do
		local definition=Farmers.Order[i]
		for index=1,owned[definition.Id] or 0 do
			table.insert(active,{Key=Farmers.WorkerKey(definition.Id,index),Definition=definition})
			if rank and #active>=1+rank then return active end
		end
	end
	return active
end

return Farmers
