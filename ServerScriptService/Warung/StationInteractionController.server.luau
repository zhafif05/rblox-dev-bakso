local Players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Warung")
local config = require(shared.DisplayStockConfig)
local recipe = require(shared.RecipeConfig)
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
local prompts, cooldown = {}, {}
local function sync(player)
	visuals:sync(inv)
	for key,bin in inv.bins do
		state:SetAttribute(key,bin.ready)
		state:SetAttribute(key.."Reserve",bin.reserve)
		state:SetAttribute(key.."Held",bin.held)
	end
	state:SetAttribute("DagingReserve",inv.meat)
	state:SetAttribute("Returns",#inv.returns)
	state:SetAttribute("Queued",#orders.queue)
	state:SetAttribute("Completed",orders.completed)
	if not player or not player.Parent then return end
	local item,ticket,job = cooking.hands[player],orders.active[player],cooking.busy[player]
	player:SetAttribute("WarungItem",item and item.key)
	player:SetAttribute("WarungAmount",item and item.count)
	player:SetAttribute("WarungTicket",ticket and ticket.id)
	player:SetAttribute("WarungStep",ticket and ticket.progress or 0)
	player:SetAttribute("WarungJob",job and job.station)
	player:SetAttribute("WarungUntil",job and job.deadline)
	visuals:carry(player,item,ticket)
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

local function trigger(player,name)
	local now = workspace:GetServerTimeNow()
	if now < (cooldown[player] or 0) or not valid(player,name) then return end
	cooldown[player] = now + config.InteractionDelay
	local ok,message,job = cooking:interact(player,name,now)
	if job then task.defer(monitor,player,job) end
	if ok then sync(player) end
	feedback(player,message)
end

local function bind(name,point)
	local model = resolve(refs.Stations[point[1]])
	local center = model:GetBoundingBox().Position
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
	cooking:cancel(player)
	sync(player)
end
local function watch(player)
	player.CharacterRemoving:Connect(function() release(player) end)
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(release)
for _,player in Players:GetPlayers() do watch(player) end
for name,point in config.Points do bind(name,point) end
bind("Cancel",{"Display",config.Points.Display[2],"Kembalikan","Batal"})
sync()
state.Parent = shared
