local Queue = require("../src/FarmWorkerQueue")

local queue = Queue.new()
queue:Set("late", 50, "L")
queue:Set("first", 10, "A")
queue:Set("middle", 30, "M")
queue:Set("first", 20, "updated")
assert(queue:Size() == 3, "updating a key does not duplicate it")
assert(queue:Peek().Key == "first" and queue:Peek().At == 20, "updated deadline moves in heap")
assert(queue:PopDue(19) == nil, "future event does not pop early")
assert(queue:Remove("middle").Value == "M" and queue:Size() == 2, "remove is indexed")
assert(queue:PopDue(20).Value == "updated", "due event preserves updated payload")
assert(queue:PopDue(50).Key == "late" and queue:Size() == 0, "due events pop in order")

queue:Set(5, 100, "numeric first")
queue:Set(2, 100, "numeric second")
queue:Set(9, 100, "numeric third")
assert(queue:Pop().Key == 2 and queue:Pop().Key == 5 and queue:Pop().Key == 9, "equal deadlines use deterministic numeric keys")

for i = 1, 5000 do queue:Set(i, (i * 7919) % 997, i) end
for i = 1, 5000, 3 do queue:Remove(i) end
local prior = -math.huge
while queue:Size() > 0 do
	local event = queue:Pop()
	assert(event.At >= prior, "heap remains sorted after mixed inserts and removals")
	prior = event.At
end
print("PASS: indexed farmer scheduler heap, updates, cancellation, stable ordering and 5,000 event stress")
