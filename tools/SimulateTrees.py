"""Illustrative base-price farm simulation. No rebirths, boosts or movement."""
import heapq, json, collections
from pathlib import Path

data=json.loads(Path(".tools/TreeReviewData.json").read_text())
crops=data["Crops"]
prices=[(level,price) for level,group in enumerate(data["Costs"]) for price in group]
times=[60,300,900,1800,3600,7200,18000,36000,72000]

def rate(c):
    if c["Category"]=="Grains":
        return c["Unit"]*(c["Yield"]-1)*60/(c["Grow"]+c["Ripen"])
    return (c["Unit"]*c["Yield"]*c["Harvests"]-c["Plant"])*60/(c["Grow"]+c["Ripen"]*c["Harvests"])/c["Size"]**2

def run(categories):
    choices=sorted((i for i,c in enumerate(crops) if c["Category"] in categories),
                   key=lambda i:rate(crops[i]),reverse=True)
    free=[0]*20
    free[0]=data["Start"]
    cash=10; earned=0; bought=0; seq=0; events=[]; unlocked=set()
    active=collections.Counter(); stock=collections.Counter(); first={}
    def plant(i,level,now):
        nonlocal seq
        c=crops[i]; free[level]-=c["Size"]**2; active[i]+=1;seq+=1
        heapq.heappush(events,(now+c["Grow"]+c["Ripen"],seq,i,level,c["Harvests"]))
        first.setdefault(c["Id"],now)
    cash-=crops[0]["Plant"]; plant(0,0,0)
    snapshots=[]
    def snapshot(t):
        best=max((i for i in active if active[i]>0),key=lambda i:rate(crops[i]),default=0)
        return {"seconds":t,"best":crops[best]["Name"],"tiles":data["Start"]+bought,
                "tree_tiles":sum(n*crops[i]["Size"]**2 for i,n in active.items() if crops[i]["Category"]=="Saplings"),
                "earned":round(earned),"cash":round(cash)}
    def assign(now):
        nonlocal cash,earned,bought
        # Unsold grain can be planted directly. Treat the rest as cash for decisions.
        budget=cash+sum(crops[i]["Unit"]*n for i,n in stock.items())
        while True:
            selected=None
            for i in choices:
                c=crops[i]; size=c["Size"]**2
                level=next((l for l in range(c["Min"],c["Max"]+1) if free[l]>=size),None)
                if level is None: continue
                cost=c["Unit"] if stock[i]>0 else c["Plant"]
                if c["Unlock"] and i not in unlocked: cost+=c["Unlock"]
                if budget>=cost:
                    selected=(i,level,cost);break
            if selected:
                i,level,cost=selected;c=crops[i];budget-=cost
                if stock[i]>0: stock[i]-=1
                if c["Unlock"]: unlocked.add(i)
                plant(i,level,now)
                continue
            # Buy the next plot with a cash reserve. Newly bought plots can be planted immediately.
            if bought<len(prices) and budget>=2*prices[bought][1]:
                level,price=prices[bought]; budget-=price;free[level]+=1;bought+=1
                continue
            break
        sales=sum(crops[i]["Unit"]*n for i,n in stock.items())
        earned+=sales;stock.clear();cash=budget
    si=0
    while events and events[0][0]<=times[-1]:
        now=events[0][0]
        while si<len(times) and times[si]<now:
            snapshots.append(snapshot(times[si]));si+=1
        while events and events[0][0]==now:
            _,_,i,level,left=heapq.heappop(events);c=crops[i]
            if c["Category"]=="Grains": stock[i]+=c["Yield"]
            else:
                sale=c["Unit"]*c["Yield"];cash+=sale;earned+=sale
            if left>1:
                seq+=1;heapq.heappush(events,(now+c["Ripen"],seq,i,level,left-1))
            else:
                active[i]-=1;free[level]+=c["Size"]**2
        assign(now)
    while si<len(times): snapshots.append(snapshot(times[si]));si+=1
    return {"categories":categories,"snapshots":snapshots,"first":first}

out=[run(c) for c in [["Grains"],["Grains","Bushes"],["Grains","Bushes","Saplings"]]]
Path(".tools/TreeReviewResults.json").write_text(json.dumps(out,indent=2))
for r in out:
    print(r["categories"])
    for s in r["snapshots"]: print(s)
    print("first trees",[(i,round(t/60,1)) for i,t in r["first"].items() if any(c["Id"]==i and c["Category"]=="Saplings" for c in crops)])
