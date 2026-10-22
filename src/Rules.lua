local Config=require(script.Parent.Config)
local Rules={}
function Rules.Integer(n,max)
 return typeof(n)=="number" and n==n and n>=0 and n%1==0 and n<=(max or 1e12)
end
function Rules.Yield(strength,ore)
 local definition=Config.Ores[ore]
 return definition and math.max(0,math.floor(strength/definition.Strength)) or 0
end
function Rules.Count(folder)
 local total=0
 if folder then for _,v in ipairs(folder:GetChildren()) do if v:IsA("IntValue") then total+=v.Value end end end
 return total
end
function Rules.BagUsed(player)
 local picks=player:FindFirstChild("Pickaxes"); local miners=player:FindFirstChild("Miners")
 return Rules.Count(player:FindFirstChild("Inventory"))+(picks and #picks:GetChildren() or 0)+(miners and #miners:GetChildren() or 0)
end
function Rules.Build(key)
 if typeof(key)~="string" or #key>40 then return end
 local h,e,b,f=key:match("^(H%d+)|(E%d+)|(B%d+)|(F%d+)$")
 if not h then h,e,b=key:match("^(H%d+)|(E%d+)|(B%d+)$"); f="F1" end
 if not h or not Config.Heads[h] or not Config.Engines[e] or not Config.Baskets[b] or not Config.Frames[f] then return end
 return {Head=h,Engine=e,Basket=b,Frame=f,Key=key}
end
function Rules.Quote(key)
 local build=Rules.Build(key)
 if not build then return end
 local quote={Cash=0,Ores={}}
 for _,component in ipairs({Config.Heads[build.Head],Config.Engines[build.Engine],Config.Baskets[build.Basket],Config.Frames[build.Frame]}) do
  quote.Cash+=component.Price
  for ore,n in pairs(component.Costs) do quote.Ores[ore]=(quote.Ores[ore] or 0)+n end
 end
 return quote
end
return Rules
