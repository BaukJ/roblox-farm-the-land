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
Farmers.MaxRank=#Farmers.Order-1

function Farmers.SlotCost(rank)
	return 3*3^rank
end

function Farmers.Count(owned)
	local count=0
	for _,definition in Farmers.Order do
		if owned[definition.Id] then count+=1 end
	end
	return count
end

function Farmers.Active(owned,rank)
	local active={}
	for i=#Farmers.Order,1,-1 do
		local worker=Farmers.Order[i]
		if owned[worker.Id]==true then
			table.insert(active,worker)
			if #active>=1+rank then break end
		end
	end
	return active
end

return Farmers
