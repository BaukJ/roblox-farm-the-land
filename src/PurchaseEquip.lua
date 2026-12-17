-- Equip a supply only when a successful purchase changes its carried count from zero.
local Drinks=require(script.Parent.DrinkTools)
local PurchaseEquip={}

function PurchaseEquip.Run(player,attribute,tool, purchase,...)
	local before=player:GetAttribute(attribute) or 0
	local results=table.pack(purchase(player,...))
	if before==0 and (player:GetAttribute(attribute) or 0)>0 then
		Drinks.Equip(player,tool)
	end
	return table.unpack(results,1,results.n)
end

return PurchaseEquip
