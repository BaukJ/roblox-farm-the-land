-- Indexed min-heap. Updating/removing an event never leaves stale nodes behind.
local Queue = {}
Queue.__index = Queue

local function keyLess(a, b)
	if type(a) == type(b) and (type(a) == "number" or type(a) == "string") then
		return a < b
	end
	return tostring(a) < tostring(b)
end

local function less(a, b)
	if a.At ~= b.At then return a.At < b.At end
	return keyLess(a.Key, b.Key)
end

function Queue.new()
	return setmetatable({Heap = {}, Index = {}}, Queue)
end

function Queue:Size()
	return #self.Heap
end

function Queue:Peek()
	return self.Heap[1]
end

function Queue:_swap(a, b)
	local heap = self.Heap
	heap[a], heap[b] = heap[b], heap[a]
	self.Index[heap[a].Key] = a
	self.Index[heap[b].Key] = b
end

function Queue:_up(index)
	while index > 1 do
		local parent = math.floor(index / 2)
		if not less(self.Heap[index], self.Heap[parent]) then break end
		self:_swap(index, parent)
		index = parent
	end
	return index
end

function Queue:_down(index)
	local heap = self.Heap
	while true do
		local left = index * 2
		if left > #heap then break end
		local right = left + 1
		local child = right <= #heap and less(heap[right], heap[left]) and right or left
		if not less(heap[child], heap[index]) then break end
		self:_swap(index, child)
		index = child
	end
	return index
end

function Queue:Set(key, at, value)
	assert(key ~= nil and type(at) == "number", "queue key and numeric deadline required")
	local entry = self.Index[key]
	if entry then
		local node = self.Heap[entry]
		node.At, node.Value = at, value
		self:_down(self:_up(entry))
	else
		local node = {Key = key, At = at, Value = value}
		table.insert(self.Heap, node)
		self.Index[key] = #self.Heap
		self:_up(#self.Heap)
	end
	return self.Index[key]
end

function Queue:Remove(key)
	local index = self.Index[key]
	if not index then return nil end
	local heap = self.Heap
	local removed = heap[index]
	self.Index[key] = nil
	local last = table.remove(heap)
	if index <= #heap then
		heap[index] = last
		self.Index[last.Key] = index
		self:_down(self:_up(index))
	end
	return removed
end

function Queue:Pop()
	local first = self.Heap[1]
	if first then self:Remove(first.Key) end
	return first
end

function Queue:PopDue(now)
	local first = self.Heap[1]
	if first and first.At <= now then return self:Pop() end
	return nil
end

function Queue:Clear()
	table.clear(self.Heap)
	table.clear(self.Index)
end

return Queue
