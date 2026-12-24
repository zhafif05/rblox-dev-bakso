local GrindBowl=require(game.ReplicatedStorage.Warung.GrindBowl)
local grind=require(game.ReplicatedStorage.Warung.GrinderConfig)
local shape=require(game.ReplicatedStorage.Warung.ShapeConfig)
local Visuals = {}
Visuals.__index = Visuals

function Visuals.new(counter, config, recipe)
	local self = setmetatable({ pools = {}, transforms = {}, last = {}, recipe = recipe }, Visuals)
	self.inventoryBatch=config.Batch
	for key, item in config.Items do
		if key == "Kuah" then continue end
		local pool = if key == "Mangkuk" then counter.Shelf_DisplayBowls else counter.EtalaseStock[key]
		self.pools[key] = pool
		if key == "Garnish" then
			for _, p in pool:GetDescendants() do
				if p:IsA("BasePart") then self.transforms[p] = { p.Size, p.CFrame, p.Parent:GetPivot().Position } end
			end
		else
			assert(#pool:GetChildren() >= item.capacity, "Kurang unit: " .. key)
		end
	end
	self.edge = require(script.Parent.ServingEdge).new(counter,self.pools)
	-- R2 had two decorative dishes on the handoff tray. Keep the actual tray visible.
	for _, p in counter.Tray_Pickup:GetChildren() do
		if p:IsA("MeshPart") and not (p.Name:find("Enamel black") or p.Name:find("Oxblood")) then
			p.Transparency = 1
		end
	end
	return self
end

function Visuals:sync(inventory)
	for key, pool in self.pools do
		local amount = inventory.bins[key].ready
		if self.last[key] == amount then continue end
		self.last[key] = amount
		if key == "Garnish" then
			local fraction = amount / inventory.config.Items[key].capacity
			local drop = (1 - fraction) * .31
			for p, original in self.transforms do
				p.Transparency = if amount == 0 then 1 else 0
				local scale = Vector3.new(.82 + .18*fraction,1,.82 + .18*fraction)
				p.Size = original[1] * scale
				p.CFrame = original[2] - Vector3.yAxis * drop + (original[3]-original[2].Position)*(Vector3.one-scale)
			end
		else
			for _, unit in pool:GetChildren() do
				local n = tonumber(unit.Name:match("(%d+)$"))
				local alpha = if n <= amount then 0 else 1
				for _, part in unit:GetChildren() do
					if part.Transparency ~= alpha then part.Transparency = alpha end
				end
			end
		end
	end
end

local function solid(name, size, pose, color, parent)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = name, size, pose, color
	p.Parent = parent
	return p
end

function Visuals:carry(player, item)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local old = character:FindFirstChild("WarungCarry")
	if old then old:Destroy() end
	-- Raw packets use the animated wrist attachments on each client.
	if not item or item.key=="Daging" then return end
	local model = Instance.new("Model")
	model.Name = "WarungCarry"
	local hand = root.CFrame * CFrame.new(grind.Carry)
	local function place(key, unit, offset, scale)
		local source = self.pools[key][unit]
		local copy = source:Clone()
		copy.Name = key
		copy:ScaleTo(scale)
		copy:PivotTo(hand * CFrame.new(offset))
		for _, p in copy:GetChildren() do
			-- The decorative red rim on stacked bowls has a filled cap.
			if key=="Mangkuk" and p.Name=="Chilli red" then p:Destroy() else p.Transparency = 0 end
		end
		copy.Parent = model
	end
	if item then
		local key = item.key
		local colors = {
			Mentah = Color3.fromRGB(217,154,131), Urat = Color3.fromRGB(152,124,101),
			GorenganMekar = Color3.fromRGB(244,168,52), Tahu = Color3.fromRGB(211,134,64),
			Garnish = Color3.fromRGB(94,145,65), Kuah = Color3.fromRGB(189,126,42),
		}
		if key=="Adonan" then
			local bowl=GrindBowl.new(self.edge.templates.Mangkuk)
			bowl:fill((item.packs or 1)/2*(1-(item.shaped or 0)/item.count))
			bowl.model:PivotTo(hand)
			bowl.model.Parent=model
		elseif key == "Mangkuk" then
			place(key, "Unit_30", Vector3.zero, 1)
		elseif key=="Mentah" then
			local tray=shape.tray(root.CFrame*CFrame.new(shape.Carry),item.count,item.count)
			tray.Parent=model
		elseif key == "Urat" then
			solid("Baki batch", Vector3.new(1.35,.07,.74), hand, Color3.fromRGB(153,157,158), model)
			for i=1, item.count do
				local layer=math.floor((i-1)/self.inventoryBatch)
				local unit=(i-1)%self.inventoryBatch
				local cols = math.ceil(math.min(item.count,self.inventoryBatch) / 2)
				local x = (unit%cols + .5) / cols - .5
				local p = solid(key, Vector3.one * math.min(.30,1.3/cols),
					hand * CFrame.new(1.3*x,.17+layer*.28,if unit>=cols then .17 else -.17),colors[key],model)
				p.Shape = Enum.PartType.Ball
			end
		else
			solid("Isi_" .. key,Vector3.new(.95,.27,.64),hand,colors[key] or Color3.fromRGB(241,228,207),model)
			local wrap = solid("Kemasan",Vector3.new(1.03,.3,.72),hand,Color3.new(1,1,1),model)
			wrap.Transparency = .67
			solid("Segel",Vector3.new(.22,.31,.73),hand,Color3.fromRGB(247,228,191),model)
		end
	end
	-- Other items keep their server welds. Expose their actual underside so
	-- clients can support future loads without knowing the recipe or mesh.
	local centre,size=model:GetBoundingBox()
	model:SetAttribute("CarryBottom",root.CFrame:PointToObjectSpace(centre.Position-Vector3.yAxis*size.Y*.5))
	for _, p in model:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.Anchored = false,false,false,true,false
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = root,p,p
	end
	model.Parent = character
end

return Visuals
