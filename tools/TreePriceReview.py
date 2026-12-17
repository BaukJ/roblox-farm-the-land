import json, math
from pathlib import Path
cs=json.loads(Path(".tools/TreeReviewData.json").read_text())["Crops"]
def rate(c):
    if c["Category"]=="Grains":
        return c["Unit"]*(c["Yield"]-1)*60/(c["Grow"]+c["Ripen"])
    return (c["Unit"]*c["Yield"]*c["Harvests"]-c["Plant"])*60/(c["Grow"]+c["Ripen"]*c["Harvests"])/c["Size"]**2
others=[c for c in cs if c["Category"]!="Saplings"]
for c in cs:
    if c["Category"]!="Saplings": continue
    full=c["Unlock"]+c["Plant"]; each=c["Unit"]*c["Yield"]
    affordable=[o for o in others if o["Unlock"]+o["Plant"]<=full and o["Gate"]<=c["Gate"]]
    alt=max(affordable,key=rate)
    print(f'{c["Name"]:16} gate {c["Gate"]:2} unlock {c["Unlock"]:.3g} plant {c["Plant"]:.3g} '
          f'payback {math.ceil(c["Plant"]/each):2}/{math.ceil(full/each):3} '
          f'first {(c["Grow"]+c["Ripen"])/60:6.1f}m rate {rate(c):.3g} '
          f'vs {alt["Name"]} {rate(alt):.3g} ({rate(c)/rate(alt):.2f}x)')
