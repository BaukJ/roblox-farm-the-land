local Farmers={
	Order={
		{Id="Hand",Name="Farmhand",Speed=5,Price=50000,Color="879A60"},
		{Id="Grower",Name="Grower",Speed=8,Price=400000,Color="9B7753"},
		{Id="Harvester",Name="Harvester",Speed=12,Price=3200000,Color="557B9E"},
		{Id="Foreman",Name="Foreman",Speed=17,Price=25600000,Color="A86355"},
		{Id="Steward",Name="Steward",Speed=23,Price=204800000,Color="85639C"},
		{Id="Master",Name="Master Farmer",Speed=30,Price=1638400000,Color="C19A48"},
	},
	ById={},
}
for _,worker in Farmers.Order do Farmers.ById[worker.Id]=worker end
-- Up to twenty farmers can work at once; rank n gives n+1 slots.
Farmers.MaxSlots=20
Farmers.MaxRank=Farmers.MaxSlots-1

-- Rebirth Tokens for the next slot: tripling for the first six slots, then five times dearer each time
-- (3, 9, 27, 81, 243, then 1,215 ... about 1.5 trillion for the twentieth).
function Farmers.SlotCost(rank)
	if rank<=4 then return 3*3^rank end
	return 243*5^(rank-4)
end

function Farmers.HireCost(offer,hired)
	return offer.Price*(hired+1)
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
