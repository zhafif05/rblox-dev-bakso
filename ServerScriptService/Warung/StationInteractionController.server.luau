local Players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Warung")
local config = require(shared.DisplayStockConfig)
local recipe = require(shared.RecipeConfig)
local motion = require(shared.BowlConfig)
local refs = require(script.Parent.StationReferences)
local inv = require(script.Parent.InventoryService).new(config)
local orders = require(script.Parent.OrderService).new(inv,recipe)
local cooking = require(script.Parent.CookingService).new(inv,orders)
local interior = workspace.Map.Interior
local function resolve(path)
	local model = interior
	for name in path:gmatch("[^.]+") do model = model:WaitForChild(name) end
	return model
end
local counter = resolve(refs.Stations.Display).Parent
local visuals = require(script.Parent.DisplayVisuals).new(counter,config,recipe)
local state = Instance.new("Folder")
state.Name = "Stock"
visuals.edge.templates.Parent=state
local action=Instance.new("RemoteEvent")
action.Name="ServingAction"
action.Parent=state
local prompts, cooldown = {}, {}
local stationOwner
local freezer,grinder,shaping
local function poseState(player,ticket)
	player:SetAttribute("BowlState",if ticket then ticket.state else "EMPTY")
	player:SetAttribute("PentolCount",if ticket then ticket.count else 0)
	player:SetAttribute("WarungStep",if ticket then ticket.progress else 0)
	player:SetAttribute("BowlContents",if ticket then table.concat(ticket.contents,",") else "")
end
local function sync(player)
	visuals:sync(inv)
	for key,bin in inv.bins do
		state:SetAttribute(key,bin.ready)
		state:SetAttribute(key.."Reserve",bin.reserve)
		state:SetAttribute(key.."Held",bin.held)
	end
	state:SetAttribute("DagingReserve",inv.meat)
	freezer:refresh()
	state:SetAttribute("Returns",#inv.returns)
	state:SetAttribute("Queued",#orders.queue)
	state:SetAttribute("Completed",orders.completed)
	if not player or not player.Parent then return end
	local item,ticket,job = cooking.hands[player],orders.active[player],cooking.busy[player]
	player:SetAttribute("WarungItem",item and item.key)
	player:SetAttribute("WarungAmount",item and item.count)
	player:SetAttribute("WarungPacks",if item and item.key=="Daging" then item.packs else 0)
	player:SetAttribute("WarungTicket",ticket and ticket.id)
	poseState(player,ticket)
	local atFreezer=freezer.current and freezer.current.player==player
	local atGrinder=grinder.current and grinder.current.player==player
	local atShape=shaping.current and shaping.current.player==player
	player:SetAttribute("WarungJob",if atFreezer then "Daging" elseif atGrinder then "Grind" elseif atShape then "Shape" else job and job.station)
	player:SetAttribute("WarungUntil",if atShape then nil else job and job.deadline)
	visuals:carry(player,if atGrinder or (atShape and shaping.current.mode) then nil else item)
end
local function feedback(player,message)
	player:SetAttribute("WarungMessage",message)
	player:SetAttribute("WarungMessageTime",workspace:GetServerTimeNow())
end
local function valid(player,name)
	local prompt = prompts[name]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not human or human.Health <= 0 or not prompt.Enabled
		or not prompt:IsDescendantOf(workspace) then return false end
	local pos = prompt.Parent.WorldPosition
	local diff = root.Position-pos
	if diff.Magnitude > config.Range or math.abs(diff.Y)>4 then return false end
	-- No reaching across the counter from the dining room or through the pantry wall.
	if name=="Register" or name=="Display" or name=="Cancel" or name=="Pickup" then
		if root.Position.Z > counter.DisplayCase_Bakso:GetPivot().Position.Z-2.55 then return false end
	elseif name=="Soun" and diff.X > 0 then return false
	elseif name=="Mangkuk" and diff.X < 0 then return false
	elseif name=="Garnish" and diff.X > 0 then return false end
	local ray = RaycastParams.new()
	ray.RespectCanCollide = true
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = {workspace.Map.Building_1_5x}
	return workspace:Raycast(root.Position,pos-root.Position,ray)==nil
end

freezer=require(script.Parent.FreezerStation).new(resolve(refs.Stations.Freezer),state,cooking,valid,sync,feedback)
grinder=require(script.Parent.GrinderStation).new(resolve(refs.Stations.Grind),state,cooking,valid,sync,feedback)
shaping=require(script.Parent.ShapeStation).new(resolve(refs.Stations.Shape),state,cooking,valid,sync,feedback)
local broth=require(script.Parent.BrothStation).new(resolve(refs.Stations.Kuah),state,orders,valid,sync,feedback)
local pickup=require(script.Parent.PickupStation).new(resolve(refs.Stations.Pickup),visuals.edge.templates,state,cooking,valid,sync,feedback)

local function monitor(player,job)
	while cooking.busy[player]==job do
		if not valid(player,job.station) then
			cooking:stop(player)
			sync(player)
			feedback(player,"Proses berhenti • bahan masih dibawa")
			return
		end
		if cooking:complete(player,job,workspace:GetServerTimeNow()) then
			sync(player)
			feedback(player,"Proses selesai")
			return
		end
		task.wait(.12)
	end
end

local function unlock(ticket)
	if stationOwner~=ticket then return end
	stationOwner = nil
	visuals.edge:useTongs(false)
	if ticket.root and ticket.root.Parent then ticket.root.Anchored = false end
	if ticket.human and ticket.human.Parent then
		ticket.human:Move(Vector3.zero)
		ticket.human.AutoRotate = ticket.rotate
	end
end

local function cancelBowl(player)
	local ticket = orders.active[player]
	if not ticket then return end
	broth:release(ticket)
	pickup:release(ticket)
	if ticket.character then
		for _,name in {"BowlStart","BowlSource","TongState","BrothAdded"} do ticket.character:SetAttribute(name,nil) end
	end
	unlock(ticket)
end

-- One atomic snapshot also lets a newly streamed observer rebuild an unfinished bowl.
local function phase(ticket,name,at)
	ticket.phase=name
	ticket.revision+=1
	ticket.changed=at or workspace:GetServerTimeNow()
	local pos=ticket.source
	ticket.character:SetAttribute("TongState",game:GetService("HttpService"):JSONEncode({
		phase=name,time=ticket.changed,revision=ticket.revision,key=ticket.key,
		point=pos and {pos.X,pos.Y,pos.Z},contents=table.concat(ticket.contents,","),
	}))
end

-- The client requests an action, never a position, portion size or stock delta.
action.OnServerEvent:Connect(function(player,start,revision,command)
	local ticket=orders.active[player]
	if not ticket or stationOwner~=ticket or ticket.character~=player.Character
		or ticket.start~=start or not start or ticket.revision~=revision or ticket.request
		or typeof(command)~="string" or #command>24 then return end
	local now=workspace:GetServerTimeNow()
	if now<(ticket.nextInput or 0) then return end
	ticket.nextInput=now+.12
	if not valid(player,"Display") then return end
	if command=="Cancel" then
		cancelBowl(player)
		local _,message=orders:finish(player,true)
		sync(player)
		feedback(player,message)
		return
	end
	if ticket.phase=="IDLE" then
		if command=="Finish" then
			if #ticket.contents==0 then feedback(player,"Pilih bahan dahulu") return end
		elseif not motion.Ingredients[command] then return end
	elseif ticket.phase=="HELD" then
		if command~="Drop" and command~="Return" then return end
	else return end
	ticket.request=command
end)

local function prepare(player,ticket)
	local character = ticket.character
	local root,human = character.HumanoidRootPart,character.Humanoid
	local function alive()
		return stationOwner==ticket and orders.active[player]==ticket and player.Character==character
			and root.Parent==character and human.Health>0 and motion.hasRig(character)
			and (not ticket.root or root.Anchored) and valid(player,"Display")
	end
	local frame = visuals.edge.frame
	local stand = Vector3.new(frame.X,root.Position.Y,frame.Z)
	if root.Anchored or human.Sit or human.FloorMaterial==Enum.Material.Air then return end
	ticket.human,ticket.rotate = human,human.AutoRotate
	if (stand-root.Position).Magnitude>1 then
		human:MoveTo(stand)
		local endTime = time()+1.6
		while (stand-root.Position).Magnitude>1.1 do
			if not alive() or time()>endTime then return end
			task.wait()
		end
	end
	if not alive() or root.Anchored or human.FloorMaterial==Enum.Material.Air then return end
	-- A short final alignment keeps the same reachable position on every client.
	ticket.root = root
	human.AutoRotate = false
	root.Anchored = true
	local from = root.CFrame
	local target = CFrame.new(stand)*frame.Rotation
	local started = time()
	repeat
		if not alive() then return end
		local t = math.min((time()-started)/.26,1)
		root.CFrame = from:Lerp(target,t*t*(3-2*t))
		if t>=1 then break end
		task.wait()
	until false
	local start = workspace:GetServerTimeNow()+motion.StartDelay
	ticket.start=start
	character:SetAttribute("BowlSource",assert(visuals.edge:source("Mangkuk",inv.bins.Mangkuk.ready)))
	visuals.edge:useTongs(true)
	phase(ticket,"BOWL",start)
	character:SetAttribute("BowlStart",start)
	local function waitFor(deadline)
		while workspace:GetServerTimeNow()<deadline do
			if not alive() then return false end
			task.wait()
		end
		return alive()
	end
	local grab=start+motion.Raise+motion.Reach
	if not waitFor(grab) or not orders:take(player,ticket) then return end
	sync(player)
	if not waitFor(grab+motion.Transfer) or not orders:place(player,ticket) then return end
	poseState(player,ticket)
	if not waitFor(start+motion.BowlEnd) then return end
	ticket.state=`MEATBALLS_0_OF_{motion.Count}`
	poseState(player,ticket)
	phase(ticket,"IDLE")
	while alive() do
		local command=ticket.request
		if not command then
			if workspace:GetServerTimeNow()-ticket.changed>motion.IdleLimit then return end
			task.wait(.06)
			continue
		end
		ticket.request=nil
		local at=workspace:GetServerTimeNow()+.10
		if command=="Finish" then
			phase(ticket,"FINISH",at)
			if not waitFor(at+motion.Finish) then return end
			ticket.state="READY_FOR_BROTH"
			phase(ticket,"READY")
			poseState(player,ticket)
			unlock(ticket)
			feedback(player,"Mangkuk siap menerima kuah")
			return true
		elseif command=="Drop" then
			phase(ticket,"DROP",at)
			if not waitFor(at+motion.Release+motion.Drop) or not orders:place(player,ticket) then return end
			poseState(player,ticket)
			if not waitFor(at+motion.Release+motion.Return) then return end
		elseif command=="Return" then
			phase(ticket,"RETURN",at)
			if not waitFor(at+motion.Grab) or not orders:putBack(player,ticket) then return end
			sync(player)
			if not waitFor(at+motion.Grab+motion.Lift) then return end
		else
			local source=visuals.edge:source(command,inv.bins[command].ready)
			if not source then feedback(player,"Stok habis") continue end
			local ok,message=orders:select(player,ticket,command,motion.Ingredients)
			if not ok then feedback(player,message or "Bahan tidak tersedia") continue end
			ticket.source,ticket.key=source,command
			phase(ticket,"PICK",at)
			sync(player)
			if not waitFor(at+motion.Grab) or not orders:take(player,ticket) then return end
			sync(player)
			if not waitFor(at+motion.Grab+motion.Lift) then return end
			phase(ticket,"HELD")
			continue
		end
		ticket.source,ticket.key=nil,nil
		phase(ticket,"IDLE")
	end
end

local function trigger(player,name)
	local now = workspace:GetServerTimeNow()
	if now < (cooldown[player] or 0) or not valid(player,name) then return end
	cooldown[player] = now + config.InteractionDelay
	if freezer.current and freezer.current.player==player then return end
	if grinder.current and grinder.current.player==player then return end
	if shaping.current and shaping.current.player==player then return end
	if player:GetAttribute("DeliveryPackage") then feedback(player,"Setor atau taruh paket dulu") return end
	if name=="Daging" then freezer:start(player) return end
	if name=="Grind" then grinder:start(player) return end
	if name=="Shape" then shaping:start(player) return end
	if name=="Pickup" then
		pickup:start(player,orders.active[player])
		return
	end
	if name=="Kuah" then
		if orders.active[player] then broth:start(player,orders.active[player]) return end
		if broth.current then feedback(player,"Panci sedang dipakai") return end
	end
	if name=="Cancel" then cancelBowl(player)
	elseif orders.active[player] then return end
	local start = name=="Display" and not cooking.hands[player]
	if name=="Display" and stationOwner then feedback(player,"Etalase sedang dipakai") return end
	if start then
		local c=player.Character
		if not motion.hasRig(c) then
			feedback(player,"Diperlukan avatar R15") return
		end
	end
	local ok,message,job = cooking:interact(player,name,now)
	if ok and start then
		local ticket = orders.active[player]
		stationOwner,ticket.character = ticket,player.Character
		task.defer(function()
			local success,result = pcall(prepare,player,ticket)
			if not success then warn("BowlPrep",result) end
			if not result or not success then
				if orders.active[player]~=ticket then return end
				cancelBowl(player)
				orders:finish(player,true)
				sync(player)
				feedback(player,"Persiapan batal • dekati sisi petugas")
			end
		end)
	end
	if job then task.defer(monitor,player,job) end
	if ok then sync(player) end
	feedback(player,message)
end

local function bind(name,point)
	local model = resolve(refs.Stations[point[1]])
	local center = model:GetBoundingBox().Position
	if name=="Display" or name=="Cancel" then center=Vector3.new(visuals.edge.frame.X,center.Y,center.Z) end
	local part = model:FindFirstChildWhichIsA("BasePart",true)
	assert(part and part.Anchored,name)
	local marker = Instance.new("Attachment")
	marker.Name = "Warung_"..name
	marker.Parent = part
	marker.WorldPosition = center + point[2]
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "WarungPrompt"
	prompt:SetAttribute("Station",name)
	prompt.ObjectText = point[4]
	prompt.ActionText = point[3]
	prompt.HoldDuration = .18
	prompt.MaxActivationDistance = config.Range
	prompt.RequiresLineOfSight = false
	if name=="Cancel" then
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
		prompt.HoldDuration = .8
		prompt.UIOffset = Vector2.new(0,86)
	end
	prompts[name] = prompt
	prompt.Triggered:Connect(function(player) trigger(player,name) end)
	prompt:AddTag("WarungPrompt")
	prompt.Parent = marker
	marker:SetAttribute("WarungStation",name)
	state:SetAttribute("At"..name,marker.WorldPosition)
end

local function release(player)
	cooldown[player] = nil
	freezer:release(player)
	grinder:release(player)
	shaping:release(player)
	cancelBowl(player)
	cooking:cancel(player)
	sync(player)
end
local function watch(player)
	poseState(player,nil)
	player.CharacterRemoving:Connect(function() release(player) end)
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(release)
for _,player in Players:GetPlayers() do watch(player) end
for name,point in config.Points do bind(name,point) end
bind("Cancel",{"Display",config.Points.Display[2],"Kembalikan","Batal"})
sync()
local stockAccess=script.Parent:FindFirstChild("StockAccess")
if stockAccess then require(stockAccess).bind(inv,sync) end
state.Parent = shared
