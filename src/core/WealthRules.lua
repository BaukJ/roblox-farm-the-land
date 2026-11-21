local Rules={}
function Rules.Valid(id,cash)
 return typeof(id)=="number" and id>0 and id%1==0 and typeof(cash)=="number" and cash==cash and cash>=0 and cash<=1e15 and cash%1==0
end
function Rules.Top(global,server,limit)
 local byId={}
 for _,list in {global,server} do for _,row in list do
  if Rules.Valid(row.UserId,row.Cash) then byId[row.UserId]={UserId=row.UserId,Name=row.Name,Cash=row.Cash,Level=row.Level} end
 end end
 local out={};for _,row in byId do table.insert(out,row) end
 table.sort(out,function(a,b) return a.Cash==b.Cash and a.UserId<b.UserId or a.Cash>b.Cash end)
 while #out>(limit or 10) do table.remove(out) end
 return out
end
-- Five leaders followed by the viewer's actual position, never a fake sixth rank.
function Rules.Visible(rows,userId,self)
 local out={};local present=false;local ownRank
 for i,row in rows do
  if row.UserId==userId and row.RankKnown~=false then ownRank=i end
  if i<=5 then
   local entry=table.clone(row);entry.Rank=i;table.insert(out,entry)
   if row.UserId==userId then present=true end
  end
 end
 if not present and self then
  local entry=table.clone(self);entry.Rank=ownRank
  -- A truncated all-time snapshot cannot establish a position beyond its range.
  table.insert(out,entry)
 end
 return out
end
return Rules
