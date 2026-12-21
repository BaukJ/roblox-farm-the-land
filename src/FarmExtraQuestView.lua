local Shared=game.ReplicatedStorage.Mining
local UI=require(Shared.UI)
local Rules=require(Shared.FarmExtraQuestRules)
local Catalog=require(Shared.FarmCatalog)
local View={}
local gold=Color3.fromHex("F4CF80")
local mint=Color3.fromHex("A8D3A9")
local field=Color3.fromHex("29433D")

local function questReady(quest)
	return quest.Progress>=quest.Target and not quest.NeedsRoom
end

local function finaleReady(state)
	return state.Completed==Rules.Total and not state.FinalClaimed
end

function View.ReadyCount(state)
	local ready=finaleReady(state) and 1 or 0
	for _,quest in state.Rows do
		if questReady(quest) then ready+=1 end
	end
	return ready
end

function View.ShortcutIcon(entry)
	local icon=Instance.new("Frame")
	icon.Name="ExtraQuestIcon"
	icon.Size=UDim2.fromOffset(26,26)
	icon.AnchorPoint=Vector2.new(.5,0)
	icon.Position=UDim2.new(.5,0,0,4)
	icon.BackgroundTransparency=1
	icon.Visible=false
	icon.Parent=entry
	local function facet(name,x,y,size,color)
		local part=Instance.new("Frame")
		part.Name=name
		part.Size=UDim2.fromOffset(size,size)
		part.AnchorPoint=Vector2.new(.5,.5)
		part.Position=UDim2.fromOffset(x,y)
		part.Rotation=45
		part.BackgroundColor3=color
		part.BorderSizePixel=0
		part.Parent=icon
	end
	facet("Amber diamond",12,14,13,Color3.fromHex("D49949"))
	facet("Gold face",12,12,10,gold)
	facet("Small sparkle",22,5,4,Color3.fromHex("FFE7AE"))
	return icon
end

function View.Build(card,claim,back)
	local panel=Instance.new("Frame")
	panel.Name="ExtraQuestPage"
	panel.Position=UDim2.fromOffset(16,54)
	panel.Size=UDim2.new(1,-32,1,-68)
	panel.BackgroundTransparency=1
	panel.Visible=false
	panel.Parent=card
	local status=UI.Text(panel,"",UDim2.new(1,-115,0,38),nil,17)
	status.TextXAlignment=Enum.TextXAlignment.Left
	status.Font=Enum.Font.GothamBold
	status.TextColor3=mint
	local daily=UI.Button(panel,"Daily quests",UDim2.fromOffset(108,38),UDim2.new(1,-108,0,0),back)
	daily.Name="BackToDailyQuests"
	daily.TextSize=13
	local rows={}
	for i=1,Rules.Slots do
		local row=Instance.new("Frame",panel)
		row.Name="ExtraQuest"..i
		row.Position=UDim2.fromOffset(0,46+(i-1)*74)
		row.Size=UDim2.new(1,0,0,67)
		row.BackgroundColor3=field
		Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
		local text=UI.Text(row,"",UDim2.new(1,-144,0,34),UDim2.fromOffset(10,3),14)
		text.TextXAlignment=Enum.TextXAlignment.Left
		text.Font=Enum.Font.GothamBold
		local track=Instance.new("Frame",row)
		track.Position=UDim2.fromOffset(10,41)
		track.Size=UDim2.new(1,-144,0,17)
		track.BackgroundColor3=Color3.fromHex("172D29")
		Instance.new("UICorner",track).CornerRadius=UDim.new(0,5)
		local fill=Instance.new("Frame",track)
		fill.BackgroundColor3=Color3.fromHex("597A58")
		fill.BorderSizePixel=0
		Instance.new("UICorner",fill).CornerRadius=UDim.new(0,5)
		local progress=UI.Text(track,"",UDim2.fromScale(1,1),nil,11)
		local cell={Row=row,Text=text,Fill=fill,Progress=progress}
		local button=UI.Button(row,"",UDim2.fromOffset(118,52),UDim2.new(1,-126,0,8),function()
			if cell.Id then claim(cell.Id) end
		end)
		button.Name="ClaimExtraQuest"
		button.TextSize=12
		cell.Button=button
		rows[i]=cell
	end
	local finale=UI.Button(panel,"",UDim2.new(1,0,0,44),UDim2.new(0,0,1,-44),function() claim("Finale") end)
	local deadline=UI.Text(panel,"",UDim2.new(1,0,0,18),UDim2.new(0,0,1,-67),12)
	deadline.TextColor3=mint
	finale.Name="ExtraQuestFinale"
	finale.TextSize=15
	local function update(state)
		status.Text=state.Completed.." / "..Rules.Total.." completed"
		local remaining=math.max(0,(state.Day+1)*86400-os.time())
		deadline.Text=string.format("Resets in %dh %02dm",math.floor(remaining/3600),math.floor(remaining%3600/60))
		for i,cell in rows do
			local quest=state.Rows[i]
			cell.Id=quest and quest.Id
			cell.Row.Visible=quest~=nil
			if not quest then continue end
			cell.Text.Text=quest.Text
			cell.Fill.Size=UDim2.fromScale(math.min(1,quest.Progress/quest.Target),1)
			cell.Progress.Text=quest.Detail or quest.Progress.." / "..quest.Target
			local ready=questReady(quest)
			local reward=quest.Reward.Coins and UI.GoldText("◉ "..Catalog.FormatCoins(quest.Reward.Coins))
				or quest.Reward.Gems and UI.GemText(quest.Reward.Gems,false,true) or quest.Reward.Name
			local verb=quest.Delivery and "Give • " or "Claim • "
			cell.Button.Text=quest.Progress>=quest.Target and quest.NeedsRoom and "Make Bag space" or (ready and verb or "")..reward
			cell.Button.Interactable=ready
			cell.Button.AutoButtonColor=ready
			cell.Button.BackgroundColor3=ready and Color3.fromHex("87632F") or Color3.fromHex("344D45")
			cell.Row.BackgroundColor3=ready and Color3.fromHex("3C5541") or field
		end
		local ready=finaleReady(state)
		finale.Text=state.FinalClaimed and "Extra quests complete ✓" or
			(ready and "Collect "..UI.GemText(Rules.FinalGems,false,true) or "Finish all "..Rules.Total.." to earn "..UI.GemText(Rules.FinalGems,false,true))
		finale.Interactable=ready
		finale.AutoButtonColor=ready
		finale.BackgroundColor3=ready and Color3.fromHex("87632F") or field
		finale.TextColor3=gold
	end
	return panel,update
end

return View
