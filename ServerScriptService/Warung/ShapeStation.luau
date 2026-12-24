-- Reserve the existing Adonan batch for one operator. No new inventory is
-- created, including when a player resumes a partly filled tray.
local shared=game.ReplicatedStorage.Warung
local cfg=require(shared.ShapeConfig)
local motion=require(shared.BowlConfig)
local http=game:GetService("HttpService")
local Station={}
Station.__index=Station
local nextMode={TAKE="SCOOP",ROLL="TURN",TRAY="DROP",READY="LIFT"}

function Station.new(set,stock,cooking,valid,sync,feedback)
	local top=set.Parent:FindFirstChild("Station_Shaping [Brushed stainless]",true)
	local origin=top.Position+Vector3.yAxis*top.Size.Y*.5
	local self=setmetatable({stock=stock,cooking=cooking,valid=valid,sync=sync,
		feedback=feedback,origin=origin,revision=0},Station)
	stock:SetAttribute("ShapeOrigin",origin)
	local props=Instance.new("ObjectValue")
	props.Name,props.Value,props.Parent="ShapeDecor",set,stock
	local event=Instance.new("RemoteEvent")
	event.Name="ShapeAction"
	event.OnServerEvent:Connect(function(player,rev,action)
		local s=self.current
		if not s or s.player~=player or rev~=self.revision or not self:alive(s) then return end
		local mode=nextMode[s.mode]
		if not mode then return end
		if action=="Cancel" and s.mode~="READY" then
			self:release(player)
			sync(player)
			feedback(player,`Adonan dibawa • {s.done}/{s.total} pentol tersimpan`)
		elseif action==s.mode then
			self:phase(s,mode)
		end
	end)
	event.Parent=stock
	return self
end

function Station:phase(s,mode)
	self.revision+=1
	local now=workspace:GetServerTimeNow()
	local duration=cfg.Duration[mode]
	s.mode=mode
	s.deadline=now+(duration or motion.IdleLimit)
	self.stock:SetAttribute("ShapeState",http:JSONEncode({
		mode=mode,time=now,duration=duration,user=s.player.UserId,revision=self.revision,
		done=s.done,total=s.total,turns=s.turns,packs=s.batch.packs,
	}))
end

function Station:alive(s)
	return self.current==s and s.player.Character==s.character and s.root.Parent==s.character
		and self.cooking.hands[s.player]==s.batch and self.valid(s.player,"Shape")
		and motion.hasRig(s.character) and not s.human.Sit and (not s.locked or s.root.Anchored)
		and not s.player:GetAttribute("CustomerCarry") and not s.player:GetAttribute("DeliveryPackage")
		and (s.finished or self.cooking.busy[s.player]==s.job)
end

function Station:release(player)
	local s=self.current
	if not s or s.player~=player then return end
	self.current=nil
	self.stock:SetAttribute("ShapeState",nil)
	if self.cooking.busy[player]==s.job then self.cooking:stop(player) end
	if s.locked and s.root.Parent then s.root.Anchored=false end
	if s.human.Parent then
		s.human.AutoRotate=s.rotate
		s.human:Move(Vector3.zero)
	end
end

function Station:advance(s)
	if s.mode=="PLACE" then
		self:phase(s,"TAKE")
	elseif s.mode=="SCOOP" then
		self:phase(s,"ROLL")
	elseif s.mode=="TURN" then
		s.turns+=1
		self:phase(s,if s.turns==cfg.Turns then "TRAY" else "ROLL")
	elseif s.mode=="DROP" then
		if s.turns~=cfg.Turns or s.batch.count~=s.total then return false end
		s.done+=1
		s.turns=0
		if s.done==s.total then
			if not self.cooking:complete(s.player,s.job,workspace:GetServerTimeNow()) then return false end
			s.finished=true
			s.batch.shaped=nil
			self:phase(s,"READY")
		else
			s.batch.shaped=s.done
			self:phase(s,"TAKE")
		end
	elseif s.mode=="LIFT" or s.mode=="READY" then
		return true
	else
		return false -- Idle before completion: keep the same bowl and saved count.
	end
end

function Station:run(s)
	local p=self.origin+cfg.Stand
	local stand=Vector3.new(p.X,s.root.Position.Y,p.Z)
	if (stand-s.root.Position).Magnitude>.85 then
		s.human:MoveTo(stand)
		local limit=time()+2.8
		while (stand-s.root.Position).Magnitude>.85 do
			if time()>=limit or not self:alive(s) then return false end
			task.wait()
		end
	end
	if not self:alive(s) or s.root.Anchored or s.human.FloorMaterial==Enum.Material.Air then return false end
	s.locked=true
	s.human.AutoRotate=false
	s.root.Anchored=true
	local from,start=s.root.CFrame,time()
	repeat
		if not self:alive(s) then return false end
		local u=math.min(1,(time()-start)/.28)
		s.root.CFrame=from:Lerp(CFrame.new(stand),u*u*(3-2*u))
		if u>=1 then break end
		task.wait()
	until false
	self:phase(s,"PLACE")
	self.sync(s.player)
	while self:alive(s) do
		if workspace:GetServerTimeNow()>=s.deadline then
			local result=self:advance(s)
			if result~=nil then return result end
		end
		task.wait(.035)
	end
	return false
end

function Station:start(player)
	if self.current then self.feedback(player,"Meja adonan sedang dipakai") return end
	local batch=self.cooking.hands[player]
	if not batch or batch.key~="Adonan" or (batch.packs~=1 and batch.packs~=2)
		or batch.count~=batch.packs*self.cooking.inventory.config.Batch then
		self.feedback(player,"Bawa mangkuk dari penggiling dulu") return
	end
	local c=player.Character
	if not c or not motion.hasRig(c) then self.feedback(player,"Diperlukan avatar R15") return end
	local root,human=c.HumanoidRootPart,c.Humanoid
	if root.Anchored or human.Sit or root.Position.Z<self.origin.Z+1.8 then
		self.feedback(player,"Dekati sisi depan meja adonan") return
	end
	local ok,msg,job=self.cooking:interact(player,"Shape",workspace:GetServerTimeNow())
	if not ok or not job then self.feedback(player,msg) return end
	local s={player=player,character=c,root=root,human=human,rotate=human.AutoRotate,
		job=job,batch=batch,done=batch.shaped or 0,total=batch.count,turns=0}
	self.current=s
	self.sync(player)
	task.defer(function()
		if self.current~=s then return end
		local success,result=pcall(self.run,self,s)
		if self.current~=s then return end
		self:release(player)
		self.sync(player)
		if not success then warn("ShapeStation",result) end
		self.feedback(player,if s.finished then `{s.total} pentol siap • ke panci bakso`
			else "Pembentukan berhenti • adonan masih dibawa")
	end)
end

return Station
