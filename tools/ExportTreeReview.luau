local roblox=require("@lune/roblox")
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local source=require("../tools/SourcePath")
local catalog=require("../src/core/FarmCatalog")
local plots=require("../src/FarmPlots")
local rules=require("../src/FarmRebirthRules")
local module={}
local env=setmetatable(table.clone(roblox),{__index=getfenv()})
env.script={Parent={FindFirstChild=function(_,name) return name=="FarmCatalog" and module or nil end}}
env.require=function(target) if target==module then return catalog end return require(target) end
local config=setfenv(assert(loadstring(source.ConfigText(),"=FarmConfig")),env)()
local rows={}
for _,category in {"Grains","Bushes","Saplings"} do
 for _,c in catalog.Order[category] do
  table.insert(rows,{Id=c.Id,Name=c.Produce,Category=category,Unlock=c.UnlockPrice or 0,
   Plant=c.Price,Unit=rules.UnitPrice(c,0,config.RebirthRules),Yield=c.Yield,Harvests=c.Harvests,
   Grow=c.Grow,Ripen=c.Ripen,Size=c.Footprint or (category=="Grains" and 1 or category=="Bushes" and 2 or 3),
   Min=c.GrowLevel.Min,Max=c.GrowLevel.Max,Gate=rules.CropRequiredRebirths(c,config.FarmCropRebirthGates)})
 end
end
local tiles={}
for _,id in plots.UnlockOrder do
 local t=plots.Tiles[id]
 table.insert(tiles,{Level=t.Level,Price=plots.Cost(t.Terrace,t.RankInTerrace or 0)})
end
local costs={}
for terrace,ids in plots.Terraces do
 local list={}
 for n=0,#ids-(terrace==1 and plots.Start or 0)-1 do table.insert(list,plots.Cost(terrace,n)) end
 costs[terrace]=list
end
fs.writeFile(".tools/TreeReviewData.json",serde.encode("json",{Crops=rows,Costs=costs,Start=plots.Start},true))
