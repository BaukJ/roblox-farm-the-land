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
-- The sixth visible seat belongs to the viewer when they are outside the leaders.
function Rules.Visible(rows,userId,self)
 local out={};local present=false
 for i=1,math.min(6,#rows) do out[i]=rows[i];if rows[i].UserId==userId then present=true end end
 if not present and self then out[math.min(6,#out+1)]=self end
 return out
end
return Rules
