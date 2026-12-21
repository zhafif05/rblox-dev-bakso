local Visuals = {}
Visuals.__index = Visuals

function Visuals.new(counter, config, recipe)
	local self = setmetatable({ pools = {}, transforms = {}, last = {}, recipe = recipe }, Visuals)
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

function Visuals:carry(player, item, ticket)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local old = character:FindFirstChild("WarungCarry")
	if old then old:Destroy() end
	if not item and not ticket then return end
	local model = Instance.new("Model")
	model.Name = "WarungCarry"
	local hand = root.CFrame * CFrame.new(.58, .83, -1.34)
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
			Daging = Color3.fromRGB(153,54,49), Adonan = Color3.fromRGB(193,124,99),
			Mentah = Color3.fromRGB(217,154,131), Urat = Color3.fromRGB(152,124,101),
			GorenganMekar = Color3.fromRGB(244,168,52), Tahu = Color3.fromRGB(211,134,64),
			Garnish = Color3.fromRGB(94,145,65), Kuah = Color3.fromRGB(189,126,42),
		}
		if key == "Mangkuk" then
			place(key, "Unit_30", Vector3.zero, 1)
		elseif key == "Urat" or key == "Mentah" then
			solid("Baki batch", Vector3.new(1.35,.07,.74), hand, Color3.fromRGB(153,157,158), model)
			for i=1, item.count do
				local cols = math.ceil(item.count / 2)
				local x = ((i-1)%cols + .5) / cols - .5
				local p = solid(key, Vector3.one * math.min(.30,1.3/cols),
					hand * CFrame.new(1.3*x,.17,if i>cols then .17 else -.17),colors[key],model)
				p.Shape = Enum.PartType.Ball
			end
		else
			solid("Isi_" .. key,Vector3.new(.95,.27,.64),hand,colors[key] or Color3.fromRGB(241,228,207),model)
			local wrap = solid("Kemasan",Vector3.new(1.03,.3,.72),hand,Color3.new(1,1,1),model)
			wrap.Transparency = .67
			solid("Segel",Vector3.new(.22,.31,.73),hand,Color3.fromRGB(247,228,191),model)
		end
	else
		model:SetAttribute("Ticket",ticket.id)
		for index, step in self.recipe.steps do
			if index > ticket.progress then break end
			local key = step.key
			if key == "Mangkuk" then place(key,"Unit_30",Vector3.zero,1.22)
			elseif key == "Soun" then place(key,"Unit_01",Vector3.new(0,.002,0),.89)
			elseif key == "Kuah" then
				local soup = solid("Kuah", Vector3.new(.052,.84,.84),hand * CFrame.new(0,.094,0) * CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(177,114,46),model)
				soup.Shape = Enum.PartType.Cylinder
				soup.Transparency = .22
			elseif key == "Urat" then
				for j=1, step.amount do
					local angle = 2*math.pi*j/step.amount
					place(key,string.format("Unit_%02d",j),Vector3.new(.222*math.cos(angle),.18,.222*math.sin(angle)),.67)
				end
			elseif key == "GorenganMekar" then place(key,"Unit_01",Vector3.new(-.19,.39,-.19),.57)
			elseif key == "Tahu" then place(key,"Unit_01",Vector3.new(.14,.35,.12),.65)
			elseif key == "Garnish" then
				for j=1,18 do
					solid("Taburan",Vector3.new(.048,.029,.068),hand * CFrame.new(.17*math.cos(j*2.4),.366,.21*math.sin(j*2.4))
						* CFrame.Angles(0,j,0),if j%2==0 then Color3.fromRGB(80,150,52) else Color3.fromRGB(177,93,35),model)
				end
			end
		end
	end
	for _, p in model:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.Anchored = false,false,false,true,false
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = root,p,p
	end
	model.Parent = character
end

return Visuals
