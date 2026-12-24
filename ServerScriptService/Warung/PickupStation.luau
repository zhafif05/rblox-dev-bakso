-- Only the validated prompt starts a handoff. No client "complete" event.
local http=game:GetService("HttpService")
local motion=require(game.ReplicatedStorage.Warung.BowlConfig)
local cfg=motion.Pickup
local Pickup={}
Pickup.__index=Pickup

function Pickup.new(tray,templates,stock,cooking,valid,sync,feedback)
	local top=tray["Tray_Pickup [Oxblood]"]
	local height=(top.Size.Y+templates.Mangkuk.Porcelain.Size.Y)*.5
	local seat=CFrame.new(top.Position+Vector3.new(0,height+.004,-.23))*CFrame.Angles(0,math.pi,0)
	stock:SetAttribute("PickupSeat",seat)
	stock:SetAttribute("PickupTray",tray:GetPivot())
	return setmetatable({stock=stock,seat=seat,cooking=cooking,valid=valid,sync=sync,feedback=feedback},Pickup)
end

function Pickup:alive(s)
	return self.current==s and s.player.Character==s.character and s.root.Parent==s.character
		and self.cooking.orders:canServe(s.player,s.ticket) and self.valid(s.player,"Pickup")
		and motion.hasRig(s.character) and not s.human.Sit and (not s.locked or s.root.Anchored)
end

function Pickup:release(ticket)
	local s=self.current
	if not s or s.ticket~=ticket then return end
	self.current=nil
	s.character:SetAttribute("HandoffStart",nil)
	self.stock:SetAttribute("TrayStart",nil)
	if s.locked and s.root.Parent then s.root.Anchored=false end
	if s.human.Parent then
		s.human.AutoRotate=s.rotate
		s.human:Move(Vector3.zero)
	end
	if not self.stock:GetAttribute("PickupDish") then self.stock:SetAttribute("PickupBusy",false) end
end

function Pickup:run(s)
	local root,human=s.root,s.human
	local point=self.seat.Position+cfg.Stand
	local stand=Vector3.new(point.X,root.Position.Y,point.Z)
	if (stand-root.Position).Magnitude>1 then
		human:MoveTo(stand)
		local deadline=time()+2
		while (stand-root.Position).Magnitude>1 do
			if not self:alive(s) or time()>deadline then return end
			task.wait()
		end
	end
	if not self:alive(s) or root.Anchored or human.FloorMaterial==Enum.Material.Air then return end
	s.locked=true
	human.AutoRotate=false
	root.Anchored=true
	local from,to=root.CFrame,CFrame.new(stand)*self.seat.Rotation
	local began=time()
	repeat
		if not self:alive(s) then return end
		local t=math.min((time()-began)/.26,1)
		root.CFrame=from:Lerp(to,t*t*(3-2*t))
		if t>=1 then break end
		task.wait()
	until false
	local start=workspace:GetServerTimeNow()+motion.StartDelay
	s.character:SetAttribute("HandoffStart",start)
	self.stock:SetAttribute("TrayStart",start)
	while workspace:GetServerTimeNow()<start+cfg.Duration do
		if not self:alive(s) then return end
		task.wait(.04)
	end
	if not self:alive(s) then return end
	local ticket=s.ticket
	local dish=http:JSONEncode({id=ticket.id,contents=table.concat(ticket.contents,","),
		untilTime=workspace:GetServerTimeNow()+cfg.DisplayTime})
	local ok,message=self.cooking:interact(s.player,"Pickup",workspace:GetServerTimeNow(),ticket)
	if not ok then return end
	self.stock:SetAttribute("PickupDish",dish)
	task.delay(cfg.DisplayTime,function()
		if self.stock:GetAttribute("PickupDish")~=dish then return end
		self.stock:SetAttribute("PickupDish",nil)
		self.stock:SetAttribute("PickupBusy",false)
	end)
	for _,name in {"BowlStart","BowlSource","TongState","BrothAdded"} do
		s.character:SetAttribute(name,nil)
	end
	self:release(ticket)
	self.sync(s.player)
	self.feedback(s.player,message)
end

function Pickup:start(player,ticket)
	if not self.cooking.orders:canServe(player,ticket) then
		self.feedback(player,"Tambahkan kuah sebelum menyerahkan pesanan") return
	end
	if self.current or self.stock:GetAttribute("PickupBusy") then
		self.feedback(player,"Tunggu baki kosong") return
	end
	local c=player.Character
	if c~=ticket.character or c:GetAttribute("BrothState") or not motion.hasRig(c) then return end
	local root,human=c.HumanoidRootPart,c.Humanoid
	if root.Anchored or human.Sit or human.FloorMaterial==Enum.Material.Air then return end
	local s={ticket=ticket,character=c,root=root,human=human,player=player,rotate=human.AutoRotate}
	self.current=s
	self.stock:SetAttribute("PickupBusy",true)
	task.defer(function()
		if self.current~=s then return end
		local ok,err=pcall(self.run,self,s)
		if self.current==s then
			self:release(ticket)
			self.feedback(player,"Penyerahan tertunda • dekati baki")
		end
		if not ok then warn("PickupStation",err) end
	end)
end

return Pickup
