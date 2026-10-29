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
return Rules
