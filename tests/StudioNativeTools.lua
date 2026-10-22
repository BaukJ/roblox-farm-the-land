-- Server command bar in Play. Restores bag contents and selected tool.
local p=game.Players:GetPlayers()[1];local s=game.ServerScriptService
local Shop=require(s.ShopService);local Items=require(s.BagItems)
local old=p:GetAttribute("EquippedPickaxeItem")
local a=Items.Pickaxe(p,"Copper");local b=Items.Pickaxe(p,"Copper")
local ok,err=pcall(function()
 Shop.Give(p);Shop.Give(p)
 local tools={}
 for _,folder in {p.Backpack,p.Character} do for _,t in folder:GetChildren() do
  if t:IsA("Tool") and t:GetAttribute("PickaxeId") then
   local id=t:GetAttribute("ItemId");assert(not tools[id],"Duplicate physical tool");tools[id]=t
  end
 end end
 assert(tools[a.Name] and tools[b.Name] and tools[a.Name]~=tools[b.Name],"Missing duplicate pickaxe tools")
 local humanoid=p.Character.Humanoid
 humanoid:EquipTool(tools[a.Name]);task.wait(.1)
 assert(Items.Equipped(p)==a and p:GetAttribute("EquippedPickaxe")=="Copper","Native selection did not update mining state")
 Items.Wear(p,2);assert(a:GetAttribute("Durability")==598 and b:GetAttribute("Durability")==600)
 assert(tools[a.Name].ToolTip:find("598"),"Durability tooltip stale")
 humanoid:UnequipTools();task.wait(.1);assert(not Items.Equipped(p),"Hidden tool can mine")
 humanoid:EquipTool(tools[b.Name]);task.wait(.1);Items.Wear(p,10000);task.wait(.1)
 assert(not b.Parent and not tools[b.Name].Parent and a.Parent==p.Pickaxes,"Breaking damaged another tool")
 a:Destroy();task.wait(.1);assert(not tools[a.Name].Parent,"Removed item left a tool")
 print("PASS NATIVE TOOLS: separate duplicates, idempotent sync, default equip/unequip, correct wear, tooltip and break cleanup")
end)
if a.Parent then a:Destroy() end;if b.Parent then b:Destroy() end
p:SetAttribute("EquippedPickaxeItem",old);Shop.Give(p)
assert(ok,err)
