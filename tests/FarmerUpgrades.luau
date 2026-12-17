local Farmers=require("../src/FarmerCatalog")

local ranks={Hand=2,Grower=5,Master=10}
assert(Farmers.BagSize({Hand=0,Grower=4},"Hand")==1)
assert(Farmers.BagSize({Hand=0,Grower=4},"Grower")==5)
assert(Farmers.BagSize({Master=99},"Master")==5)
assert(Farmers.HireCost(Farmers.ById.Hand,1,ranks)==45000)
assert(Farmers.Salary(Farmers.ById.Grower,ranks)==30000)
assert(Farmers.Salary(Farmers.ById.Hand,ranks)==4500)
assert(Farmers.TotalSalary({Hand=2,Grower=1},ranks)==39000)
for i,offer in Farmers.Order do
	for _,kind in {"Salary","Discount","Bag"} do
		local cap=kind=="Bag" and 4 or 10
		assert(Farmers.UpgradeCost(offer,kind,0)==5*2^(i-1))
		assert(Farmers.UpgradeCost(offer,kind,cap-1)==5*2^(i+cap-2))
		assert(Farmers.UpgradeCost(offer,kind,cap)==nil)
	end
end
print("PASS: independent farmer costs, salaries and five-harvest bag limits")
