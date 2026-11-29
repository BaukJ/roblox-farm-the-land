local Format={}
local suffixes={"","k","m","b","t","q","qi","sx","sp","oc","no","dc"}
function Format.Exact(number)
 -- Past 15 digits a double no longer holds every digit, so show a compact figure instead.
 if math.abs(number)>=1e15 then return Format.Compact(number) end
 local text=tostring(math.floor(number+.5))
 local sign,digits=text:match("^(%-?)(%d+)$")
 if not digits then return text end
 return sign..digits:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
end
function Format.Compact(number,significantDigits)
 local sign=number<0 and "-" or "";local value=math.abs(number)
 local index=1
 while value>=1000 and index<#suffixes do value/=1000;index+=1 end
 if index==1 then return sign..tostring(math.floor(value+.5)) end
 local places=math.max(0,(significantDigits or 3)-1-math.floor(math.log10(math.max(value,1))))
 local power=10^places;value=math.floor(value*power+.5)/power
 if value>=1000 and index<#suffixes then value/=1000;index+=1;places=2 end
 local text=string.format("%."..places.."f",value)
 if text:find("%.") then text=text:gsub("0+$",""):gsub("%.$","") end
 return sign..text..suffixes[index]
end
return Format
