-- One owner, one original carry table, one commit (Cooking:complete).
-- Unwrapping and feeding only reserve the contents. Never credit a second batch.
local shared=game.ReplicatedStorage.Warung
local cfg=require(shared.GrinderConfig)
local motion=require(shared.BowlConfig)
local http=game:GetService("HttpService")
local Grinder={}
Grinder.__index=Grinder

local actions={
	SIDE="STOW", BOARD="PLACE", OPEN="PEEL", FEED="INSERT", NEXT="SWAP",
	BOWL="REACH", HOLD="SET", POWER="PRESS", READY="LIFT",
}
local after={STOW="BOARD",PLACE="OPEN",PEEL="FEED",SWAP="OPEN",REACH="HOLD",SET="POWER"}

function Grinder.new(machine,stock,cooking,valid,sync,feedback)
	local lip=machine:FindFirstChild("Station_Grinder [Polished lip]",true)
	local origin=lip and lip.Position-Vector3.new(0,1.468,1.721)
		or machine:GetBoundingBox().Position-Vector3.new(.167,1.745,.643)
	local self=setmetatable({stock=stock,cooking=cooking,origin=origin,valid=valid,
		sync=sync,feedback=feedback,revision=0},Grinder)
	stock:SetAttribute("GrinderOrigin",origin)
	-- The original mesh combines the moving cap and the red indicator.
	local panel=Instance.new("ObjectValue")
	panel.Name="GrinderRedMesh"
	panel.Value=machine:FindFirstChild("Station_Grinder [Chilli red]",true)
	panel.Parent=stock
	local remote=Instance.new("RemoteEvent")
	remote.Name="GrinderAction"
	remote.OnServerEvent:Connect(function(player,revision,command,index)
		self:input(player,revision,command,index)
	end)
	remote.Parent=stock
	return self
end

function Grinder:phase(s,mode,index)
	self.revision+=1
	local now=workspace:GetServerTimeNow()
	local duration=cfg.Duration[mode]
	if mode=="RUN" then duration=s.job.deadline-now end
	s.mode=mode
	s.index=index
	s.deadline=now+(duration or motion.IdleLimit)
	self.stock:SetAttribute("GrinderState",http:JSONEncode({
		mode=mode,user=s.player.UserId,time=now,duration=duration,revision=self.revision,
		packs=s.packs,pack=s.pack,mask=s.mask,loaded=#s.order,order=s.order,index=index,
	}))
end

function Grinder:alive(s)
	return self.current==s and s.player.Character==s.character and s.root.Parent==s.character
		and self.cooking.hands[s.player]==s.batch and self.valid(s.player,"Grind")
		and motion.hasRig(s.character) and not s.human.Sit and (not s.locked or s.root.Anchored)
		and not s.player:GetAttribute("CustomerCarry") and not s.player:GetAttribute("DeliveryPackage")
end

function Grinder:release(player)
	local s=self.current
	if not s or s.player~=player then return end
	self.current=nil
	if s.job and self.cooking.busy[player]==s.job then self.cooking:stop(player) end
	self.stock:SetAttribute("GrinderState",nil)
	if s.locked and s.root.Parent then s.root.Anchored=false end
	if s.human.Parent then
		s.human.AutoRotate=s.rotate
		s.human:Move(Vector3.zero)
	end
end

function Grinder:input(player,revision,command,index)
	local s=self.current
	if not s or player~=s.player or revision~=self.revision or not self:alive(s) then return end
	local nextMode=actions[s.mode]
	if not nextMode then return end
	if command=="Cancel" and s.mode~="READY" then
		self:release(player)
		self.sync(player)
		self.feedback(player,"Giling dibatalkan • daging masih dibawa")
		return
	end
	if command~=s.mode then return end
	if command=="FEED" then
		if typeof(index)~="number" or index%1~=0 or index<1 or index>cfg.Pieces then return end
		if bit32.btest(s.mask,bit32.lshift(1,index-1)) then return end
	else
		index=nil
	end
	self:phase(s,nextMode,index)
end

function Grinder:advance(s)
	local mode=s.mode
	if mode=="FOCUS" then
		self:phase(s,if s.packs==2 then "SIDE" else "BOARD")
	elseif mode=="INSERT" then
		s.mask=bit32.bor(s.mask,bit32.lshift(1,s.index-1))
		table.insert(s.order,s.index)
		if #s.order==s.packs*cfg.Pieces then self:phase(s,"BOWL")
		elseif #s.order==s.pack*cfg.Pieces then self:phase(s,"NEXT")
		else self:phase(s,"FEED") end
	elseif mode=="PRESS" then
		if #s.order~=s.packs*cfg.Pieces or s.batch.packs~=s.packs then return false end
		local ok,_,job=self.cooking:interact(s.player,"Grind",workspace:GetServerTimeNow())
		if not ok or not job then return false end
		s.job=job
		self:phase(s,"RUN")
	elseif mode=="RUN" then
		if not self.cooking:complete(s.player,s.job,workspace:GetServerTimeNow()) then return false end
		s.job=nil
		self:phase(s,"READY")
	elseif mode=="LIFT" or mode=="READY" then
		return true
	elseif after[mode] then
		if mode=="SWAP" then s.pack+=1 s.mask=0 end
		self:phase(s,after[mode])
	else
		-- Idle timeout before switching on: the original sealed packets remain owned.
		return false
	end
	return nil
end

function Grinder:run(s)
	local point=self.origin+cfg.Stand
	local stand=Vector3.new(point.X,s.root.Position.Y,point.Z)
	if (s.root.Position-stand).Magnitude>1 then
		s.human:MoveTo(stand)
		local timeout=time()+2.5
		while (s.root.Position-stand).Magnitude>1 do
			if time()>=timeout or not self:alive(s) then return false end
			task.wait()
		end
	end
	if not self:alive(s) or s.root.Anchored or s.human.FloorMaterial==Enum.Material.Air then return false end
	s.locked=true
	s.human.AutoRotate=false
	s.root.Anchored=true
	local from,to=s.root.CFrame,CFrame.new(stand)*CFrame.Angles(0,math.pi/2,0)
	local start=time()
	repeat
		if not self:alive(s) then return false end
		local u=cfg.ease((time()-start)/.26)
		s.root.CFrame=from:Lerp(to,u)
		if u>=1 then break end
		task.wait()
	until false
	self:phase(s,"FOCUS")
	while self:alive(s) do
		if workspace:GetServerTimeNow()>=s.deadline then
			local result=self:advance(s)
			if result~=nil then return result end
		end
		task.wait(.035)
	end
	return false
end

function Grinder:start(player)
	if self.current then self.feedback(player,"Penggiling sedang dipakai") return end
	local cooking=self.cooking
	local batch=cooking.hands[player]
	if cooking.busy[player] or cooking.orders.active[player] or cooking.locks.Grind then return end
	if not batch or batch.key~="Daging" or (batch.packs~=1 and batch.packs~=2) then
		self.feedback(player,"Ambil daging di freezer dulu")
		return
	end
	local c=player.Character
	if not c or not motion.hasRig(c) then self.feedback(player,"Diperlukan avatar R15") return end
	local root,human=c.HumanoidRootPart,c.Humanoid
	if root.Anchored or human.Sit or root.Position.X<self.origin.X+1.38 then
		self.feedback(player,"Dekati sisi tombol penggiling")
		return
	end
	local s={player=player,character=c,root=root,human=human,rotate=human.AutoRotate,
		batch=batch,packs=batch.packs,pack=1,mask=0,order={}}
	self.current=s
	self.sync(player)
	task.defer(function()
		if self.current~=s then return end
		local ok,result=pcall(self.run,self,s)
		if self.current~=s then return end
		self:release(player)
		self.sync(player)
		if not ok then warn("GrinderStation",result) end
		self.feedback(player,if s.batch.key=="Adonan" then "Daging giling siap • ke meja adonan"
			else "Penggilingan berhenti • daging masih dibawa")
	end)
end

return Grinder
