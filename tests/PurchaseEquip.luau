local fs=require("@lune/fs")
local source=fs.readFile("src/PurchaseEquip.lua")
local equipped={}
local env=setmetatable({script={Parent={DrinkTools=true}},require=function()
	return {Equip=function(player,kind) table.insert(equipped,{player,kind}) end}
end},{__index=getfenv()})
local helper=setfenv(assert(loadstring(source,"=PurchaseEquip")),env)()
local player={attributes={}}
function player:GetAttribute(key) return self.attributes[key] end
local function buy(p,success)
	if success then p.attributes.Bread=(p.attributes.Bread or 0)+1 end
	return success,"receipt"
end
local ok,receipt=helper.Run(player,"Bread","BreadTool",buy,false)
assert(not ok and receipt=="receipt" and #equipped==0,"failed purchase never equips")
ok,receipt=helper.Run(player,"Bread","BreadTool",buy,true)
assert(ok and receipt=="receipt" and #equipped==1 and equipped[1][1]==player and equipped[1][2]=="BreadTool","first purchase equips")
helper.Run(player,"Bread","BreadTool",buy,true)
assert(#equipped==1,"additional copies preserve the held item")
player.attributes.Bread=0
helper.Run(player,"Bread","BreadTool",buy,true)
assert(#equipped==2,"a new first copy equips after depletion")
print("PASS: first-purchase equip, failed purchases, repeat purchases and depletion")
