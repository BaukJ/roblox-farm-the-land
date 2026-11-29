for _,case in ipairs({{1,"1"},{43,"43"},{675,"675"},{1230,"1.23k"},{12300,"12.3k"},{143000,"143k"},{4120000,"4.12m"},{999999,"1m"},{1000,"1k"},{1000000000,"1b"},{0,"0"},{1e15,"1q"},{1e18,"1qi"},{1.5e21,"1.5sx"},{4e25,"40sp"},{3.14e30,"3.14no"},{1e33,"1dc"}}) do
 assert(Format.Compact(case[1])==case[2],tostring(case[1]).." -> "..Format.Compact(case[1]))
end
print("PASS compact costs: three significant figures, trimmed zeroes and suffix rollover")
for _,case in {{0,"0"},{999,"999"},{1250,"1,250"},{1234567890,"1,234,567,890"},{-1000,"-1,000"},{1e18,"1qi"},{4e25,"40sp"}} do assert(Format.Exact(case[1])==case[2]) end
print("PASS exact purchase amounts retain every digit")
