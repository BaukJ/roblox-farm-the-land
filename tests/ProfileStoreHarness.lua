local backing={}
local fail=false
local studio=false
local warn=function() end
local store={UpdateAsync=function(_,key,callback) if fail then error("network failure") end; local nextValue=callback(backing[key]); if nextValue~=nil then backing[key]=nextValue end; return nextValue end}
local sequence=0
local Codec={Apply=function(p,data) p.Cash=data and data.Cash or 0; return true end,Capture=function(p) return {Cash=p.Cash,XP=p.XP or 0} end}
local task={wait=function() end}
local game={GameId=1,GetService=function(_,name)
 if name=="DataStoreService" then return {GetDataStore=function() return store end} end
 if name=="RunService" then return {IsStudio=function() return studio end} end
 if name=="HttpService" then return {GenerateGUID=function() sequence+=1; return tostring(sequence) end} end
end}
local function player() return {UserId=42,Cash=0,Parent=true,GetAttribute=function(self,k) return self[k] end,SetAttribute=function(self,k,v) self[k]=v end,Kick=function(self,message) self.Kicked=message end} end
