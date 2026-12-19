-- Walk between neighboring plot centers without returning to the farm entrance.
local Routes={}

function Routes.Between(tiles,fromId,toId,index)
	local first,last=tiles[fromId],tiles[toId]
	if not first or not last then return nil end
	if fromId==toId then return {} end
	local queue={fromId}
	local previous={[fromId]=fromId}
	local head=1
	while head<=#queue do
		local id=queue[head]
		head+=1
		local tile=tiles[id]
		local neighbors={}
		for _,nextId in tile.Neighbors do
			local nextTile=tiles[nextId]
			-- Larger drops need the authored entrance route.
			if nextTile and not previous[nextId] and math.abs(nextTile.Height-tile.Height)<=2.05 then
				table.insert(neighbors,nextId)
			end
		end
		table.sort(neighbors,function(a,b)
			local x,y=tiles[a],tiles[b]
			local da=math.abs(x.X-last.X)+math.abs(x.Row-last.Row)
			local db=math.abs(y.X-last.X)+math.abs(y.Row-last.Row)
			return da==db and a<b or da<db
		end)
		for _,nextId in neighbors do
			if not previous[nextId] then
				previous[nextId]=id
				if nextId==toId then
					local path={}
					local cursor=toId
					while cursor~=fromId do
						table.insert(path,1,cursor)
						cursor=previous[cursor]
					end
					if not index then return path end
					local function clear(a,b)
						local prior=a
						local steps=math.max(math.abs(b.X-a.X),math.abs(b.Row-a.Row))*5
						for step=1,steps do
							local x=math.round(a.X+(b.X-a.X)*step/steps)
							local row=math.round(a.Row+(b.Row-a.Row)*step/steps)
							if x==0 then x=0 end
							local nextTile=tiles[index[row..":"..x]]
							if not nextTile or math.abs(nextTile.Height-prior.Height)>2.05 then return false end
							if x~=prior.X and row~=prior.Row then
								local side1=tiles[index[row..":"..prior.X]]
								local side2=tiles[index[prior.Row..":"..x]]
								if not side1 or not side2 or math.abs(side1.Height-prior.Height)>2.05
									or math.abs(side2.Height-prior.Height)>2.05
									or math.abs(nextTile.Height-side1.Height)>2.05
									or math.abs(nextTile.Height-side2.Height)>2.05 then return false end
							end
							prior=nextTile
						end
						return true
					end
					local smooth={}
					local start,offset=first,1
					while offset<=#path do
						local furthest=offset
						for i=#path,offset,-1 do
							if clear(start,tiles[path[i]]) then furthest=i;break end
						end
						table.insert(smooth,path[furthest])
						start=tiles[path[furthest]]
						offset=furthest+1
					end
					return smooth
				end
				table.insert(queue,nextId)
			end
		end
	end
	return nil
end

return Routes
