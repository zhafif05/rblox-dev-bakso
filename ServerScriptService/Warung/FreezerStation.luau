local shared=game.ReplicatedStorage.Warung
local cfg=require(shared.FreezerConfig)
local motion=require(shared.BowlConfig)
local http=game:GetService("HttpService")
local Freezer={}
Freezer.__index=Freezer

function Freezer.new(model,stock,cooking,valid,sync,feedback)
	local origin=model:GetBoundingBox().Position
	local self=setmetatable({stock=stock,origin=origin,cooking=cooking,inv=cooking.inventory,
		columns=table.create(cfg.Slots,0),revision=0,valid=valid,sync=sync,feedback=feedback},Freezer)
	stock:SetAttribute("FreezerOrigin",origin)
	local remote=Instance.new("RemoteEvent")
	remote.Name="FreezerAction"
	remote.OnServerEvent:Connect(function(player,revision,command,index)
		self:input(player,revision,command,index)
	end)
	remote.Parent=stock
	return self
end

-- Inventory is authoritative. Deposits from the supplier and returned packets
-- fill the least occupied slots; taking a packet preserves the selected gap.
function Freezer:leastFilled(except)
	local best
	for i,n in self.columns do
		if i~=except and (not best or n<self.columns[best]) then best=i end
	end
	return best
end

function Freezer:refresh()
	if self.displayed==self.inv.meat then return end
	local delta=math.floor(self.inv.meat)
	for _,n in self.columns do delta-=n end
	local reserved=self.current and self.current.returnSlot
	if math.abs(delta)>=cfg.Slots and not reserved then
		local total=math.floor(self.inv.meat)
		for i=1,cfg.Slots do
			self.columns[i]=math.floor(total/cfg.Slots)+(if i<=total%cfg.Slots then 1 else 0)
		end
		delta=0
	end
	while delta~=0 do
		local best=self:leastFilled(reserved)
		if delta<0 then
			for i,n in self.columns do
				if n>self.columns[best] then best=i end
			end
		end
		self.columns[best]+=math.sign(delta)
		delta-=math.sign(delta)
	end
	self.displayed=self.inv.meat
	self.stock:SetAttribute("MeatSlots",http:JSONEncode(self.columns))
end

function Freezer:phase(s,mode,duration,slot,layer)
	self.revision+=1
	s.phase=mode
	local now=workspace:GetServerTimeNow()+(if mode=="RETURNING" then .09 else 0)
	s.deadline=now+(duration or motion.IdleLimit)
	local carry=self.cooking.hands[s.player]
	local packs=if carry and carry.key=="Daging" then carry.packs else 0
	self.stock:SetAttribute("FreezerState",http:JSONEncode({
		user=s.player.UserId,mode=mode,time=now,revision=self.revision,slot=slot,layer=layer,
		packs=packs,hand=if slot then packs else nil,
	}))
end

function Freezer:release(player)
	local s=self.current
	if not s or s.player~=player then return end
	self.current=nil
	self.stock:SetAttribute("FreezerState",nil)
	if s.locked and s.root.Parent then s.root.Anchored=false end
	if s.human.Parent then
		s.human.AutoRotate=s.rotate
		s.human:Move(Vector3.zero)
	end
end

function Freezer:alive(s)
	return self.current==s and s.character==s.player.Character and s.root.Parent==s.character
		and self.valid(s.player,"Daging") and motion.hasRig(s.character) and not s.human.Sit
		and not s.player:GetAttribute("CustomerCarry") and not s.player:GetAttribute("DeliveryPackage")
		and (not s.locked or s.root.Anchored)
end

function Freezer:input(player,revision,command,index)
	local s=self.current
	if not s or player~=s.player or revision~=self.revision or s.phase~="OPEN" or not self:alive(s) then return end
	local cooking=self.cooking
	if command=="Close" then
		self:phase(s,"CLOSING",cfg.Close)
	elseif command=="Take" then
		if typeof(index)~="number" or index%1~=0 or index<1 or index>cfg.Slots then return end
		local layer=self.columns[index]
		if layer==0 or not cooking:takeMeat(player) then return end
		self.columns[index]-=1
		local carry=cooking.hands[player]
		carry.slots=carry.slots or {}
		carry.slots[carry.packs]=index
		self:phase(s,"TAKING",cfg.Take,index,layer)
		self.sync(player)
	elseif command=="Return" then
		local carry=cooking.hands[player]
		if not carry or carry.key~="Daging" or carry.packs<1 then return end
		local slot=carry.slots and carry.slots[carry.packs]
		if not slot or self.columns[slot]>=cfg.Layers then slot=self:leastFilled() end
		-- Keep this packet in the hand ledger until the descent completes.
		-- A delivery during the flight fills the other slots first.
		s.returnSlot,s.returnCarry,s.returnCount=slot,carry,carry.packs
		self:phase(s,"RETURNING",cfg.Return,slot,self.columns[slot]+1)
	elseif command=="Resume" and #self.inv.returns>0 and not cooking.hands[player] then
		if not cooking:interact(player,"Daging",workspace:GetServerTimeNow()) then return end
		self:phase(s,"CLOSING",cfg.Close)
		self.sync(player)
	end
end

function Freezer:run(s)
	local root,human=s.root,s.human
	local point=self.origin+cfg.Stand
	local stand=Vector3.new(point.X,root.Position.Y,point.Z)
	if (root.Position-stand).Magnitude>1 then
		human:MoveTo(stand)
		local deadline=time()+2
		while (root.Position-stand).Magnitude>1 do
			if not self:alive(s) or time()>deadline then return end
			task.wait()
		end
	end
	if not self:alive(s) or root.Anchored or human.FloorMaterial==Enum.Material.Air then return end
	s.locked=true
	human.AutoRotate=false
	root.Anchored=true
	local from,to=root.CFrame,CFrame.new(stand)*CFrame.Angles(0,math.pi/2,0)
	local began=time()
	repeat
		if not self:alive(s) then return end
		local t=math.min((time()-began)/.26,1)
		root.CFrame=from:Lerp(to,t*t*(3-2*t))
		if t>=1 then break end
		task.wait()
	until false
	self:phase(s,"OPENING",cfg.Open)
	while self:alive(s) do
		if workspace:GetServerTimeNow()>=s.deadline then
			if s.phase=="RETURNING" then
				local carry=self.cooking.hands[s.player]
				if not carry or carry~=s.returnCarry or carry.packs~=s.returnCount
					or not self.cooking:returnMeat(s.player) then return end
				self.columns[s.returnSlot]+=1
				if carry.slots then carry.slots[s.returnCount]=nil end
				s.returnSlot,s.returnCarry,s.returnCount=nil,nil,nil
				self.sync(s.player)
				self:phase(s,"OPEN")
			elseif s.phase=="OPEN" then self:phase(s,"CLOSING",cfg.Close)
			elseif s.phase=="CLOSING" then return true
			else self:phase(s,"OPEN") end
		end
		task.wait(.05)
	end
end

function Freezer:start(player)
	if self.current then self.feedback(player,"Freezer sedang dipakai") return end
	local cooking=self.cooking
	local carry=cooking.hands[player]
	if cooking.busy[player] or cooking.orders.active[player] or (carry and carry.key~="Daging") then return end
	local c=player.Character
	if not motion.hasRig(c) then self.feedback(player,"Diperlukan avatar R15") return end
	local root,human=c.HumanoidRootPart,c.Humanoid
	if root.Anchored or human.Sit or root.Position.X<self.origin.X+1.75 then return end
	local s={player=player,character=c,root=root,human=human,rotate=human.AutoRotate}
	self.current=s
	self.sync(player)
	task.defer(function()
		if self.current~=s then return end
		local ok,done=pcall(self.run,self,s)
		if self.current~=s then return end
		self:release(player)
		self.sync(player)
		if not ok then warn("FreezerStation",done) end
		if not ok or not done then self.feedback(player,"Dekati bagian depan freezer") end
	end)
end

return Freezer
