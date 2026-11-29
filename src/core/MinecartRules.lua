local Config=require(script.Parent.Config)
local Cart={Capacity=100,Price=5000,Bauxite=20}
local function integer(n)return typeof(n)=="number" and n==n and n>=0 and n<=1e9 and n%1==0 end
function Cart.Position(p)
 if typeof(p)~="table" then return end
 for _,key in {"X","Y","Z","Yaw"} do if typeof(p[key])~="number" or p[key]~=p[key] or math.abs(p[key])==math.huge then return end end
 local b=Config.MapBounds
 if p.X<b.MinX or p.X>b.MaxX or p.Z<b.MinZ or p.Z>b.MaxZ or p.Y<b.MinY or p.Y>512 then return end
 return {X=p.X,Y=p.Y,Z=p.Z,Yaw=p.Yaw%(2*math.pi)}
end
function Cart.Count(folder)
 local total=0
 if folder then for _,ore in Config.InventoryOreOrder do local n=folder:GetAttribute(ore);if integer(n) then total+=n end end end
 return total
end
function Cart.Capture(player)
 local ores={};local folder=player:FindFirstChild("MinecartOres")
 for _,ore in Config.InventoryOreOrder do ores[ore]=folder and folder:GetAttribute(ore) or 0 end
 return {Owned=player:GetAttribute("MinecartOwned")==true,Ores=ores,Position=Cart.Position({X=player:GetAttribute("MinecartX"),Y=player:GetAttribute("MinecartY"),Z=player:GetAttribute("MinecartZ"),Yaw=player:GetAttribute("MinecartYaw")})}
end
function Cart.Restore(player,data,folder)
 data=typeof(data)=="table" and data or {};local ores=typeof(data.Ores)=="table" and data.Ores or {}
 for _,ore in Config.InventoryOreOrder do folder:SetAttribute(ore,integer(ores[ore]) and ores[ore] or 0) end
 -- Retain valid quantities even if an older/corrupt capacity was larger; never delete cargo.
 player:SetAttribute("MinecartOwned",data.Owned==true or Cart.Count(folder)>0)
 local at=Cart.Position(data.Position)
 for _,key in {"X","Y","Z","Yaw"} do player:SetAttribute("Minecart"..key,at and at[key] or nil) end
 player:SetAttribute("PushingMinecart",false)
end
function Cart.Buy(player,near)
 if not near or not player:GetAttribute("ProfileReady") then return false,"Walk up to Dorin." end
 if player:GetAttribute("MinecartOwned") then return false,"You already own a minecart." end
 if player.Inventory.Bauxite.Value<Cart.Bauxite or player.leaderstats.Cash.Value<Cart.Price then return false,"Bring 20 Bauxite in your bag and 5,000 coins." end
 player.Inventory.Bauxite.Value-=Cart.Bauxite;player.leaderstats.Cash.Value-=Cart.Price
 player:SetAttribute("MinecartOwned",true);player:SetAttribute("MinecartTipTriggered",true)
 player:SetAttribute("PurchaseSoundSequence",(player:GetAttribute("PurchaseSoundSequence") or 0)+1)
 return true,"Your minecart is ready!"
end
function Cart.LoadBag(player)
 if not player:GetAttribute("ProfileReady") or not player:GetAttribute("MinecartOwned") then return 0 end
 local folder=player:FindFirstChild("MinecartOres");if not folder then return 0 end
 local free=math.max(0,Cart.Capacity-Cart.Count(folder));local total=0
 for _,ore in Config.InventoryOreOrder do
  local n=math.min(free,player.Inventory[ore].Value)
  if n>0 then player.Inventory[ore].Value-=n;folder:SetAttribute(ore,(folder:GetAttribute(ore) or 0)+n);free-=n;total+=n end
 end
 return total
end
function Cart.Deposit(player,capacity)
 local folder=player:FindFirstChild("MinecartOres");if not folder or not player:GetAttribute("ProfileReady") then return 0 end
 local stored=0;for _,ore in Config.InventoryOreOrder do stored+=player.Warehouse[ore].Value end
 local free=math.max(0,capacity-stored);local total=0
 for _,ore in Config.InventoryOreOrder do
  local n=math.min(free,folder:GetAttribute(ore) or 0)
  if n>0 then folder:SetAttribute(ore,folder:GetAttribute(ore)-n);player.Warehouse[ore].Value+=n;free-=n;total+=n end
 end
 if total>0 then player:SetAttribute("QuestDeposited",(player:GetAttribute("QuestDeposited") or 0)+total) end
 return total
end
return Cart
