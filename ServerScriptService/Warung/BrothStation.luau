-- The pot has its own lock: someone else can still use the display.
local shared=game.ReplicatedStorage.Warung
local cfg=require(shared.BrothConfig)
local bowl=require(shared.BowlConfig)
local http=game:GetService("HttpService")
local portions={{key="Kuah",amount=1}}
local Station={}
Station.__index=Station

function Station.new(pot,stock,orders,valid,sync,feedback)
	local self=setmetatable({
		origin=pot.Broth.Position,orders=orders,valid=valid,sync=sync,feedback=feedback,
		sequence=0,
	},Station)
	stock:SetAttribute("BrothOrigin",self.origin)
	local remote=Instance.new("RemoteEvent")
	remote.Name="BrothAction"
	remote.OnServerEvent:Connect(function(player,revision,command)
		self:input(player,revision,command)
	end)
	remote.Parent=stock
	return self
end

function Station:phase(s,name,duration)
	self.sequence+=1
	s.revision=self.sequence
	s.phase=name
	local at=workspace:GetServerTimeNow()+.08
	s.deadline=at+(duration or bowl.IdleLimit)
	s.character:SetAttribute("BrothState",http:JSONEncode({
		phase=name,revision=s.revision,time=at,filled=s.filled,
	}))
end

function Station:alive(s)
	return self.current==s and self.orders.active[s.player]==s.ticket
		and s.player.Character==s.character and s.root.Parent==s.character
		and self.valid(s.player,"Kuah") and bowl.hasRig(s.character)
		and (not s.locked or s.root.Anchored)
end

function Station:release(ticket)
	local s=self.current
	if not s or s.ticket~=ticket then return end
	self.current=nil
	s.character:SetAttribute("BrothState",nil)
	if s.locked and s.root.Parent then s.root.Anchored=false end
	if s.human.Parent then
		s.human.AutoRotate=s.rotate
		s.human:Move(Vector3.zero)
	end
	if not s.filled then self.orders.inventory:finish(portions,0,true) end
	self.sync(s.player)
	self.feedback(s.player,if s.filled then "Kuah sudah dituang" else "Mangkuk masih siap menerima kuah")
end

function Station:input(player,revision,command)
	local s=self.current
	if not s or s.player~=player or not s.locked or s.revision~=revision
		or type(command)~="string" or not self:alive(s) then return end
	if s.phase=="CLOSED" and command=="Open" then
		self:phase(s,"OPENING",cfg.Open)
	elseif s.phase=="OPEN" and command=="Scoop" then
		self:phase(s,"SCOOPING",cfg.Scoop)
	elseif s.phase=="FULL" and command=="Pour" then
		self:phase(s,"POURING",cfg.Pour)
	elseif command=="Close" and (s.phase=="POURED" or s.phase=="OPEN" or s.phase=="FULL") then
		self:phase(s,"CLOSING",cfg.Close)
	elseif command=="Close" and s.phase=="CLOSED" then
		self:release(s.ticket)
	end
end

function Station:run(s)
	local root,human=s.root,s.human
	local target=self.origin+cfg.Stand
	target=Vector3.new(target.X,root.Position.Y,target.Z)
	if (target-root.Position).Magnitude>1 then
		human:MoveTo(target)
		local untilTime=time()+1.8
		while (target-root.Position).Magnitude>1 do
			if not self:alive(s) or time()>untilTime then return end
			task.wait()
		end
	end
	if not self:alive(s) or root.Anchored or human.Sit or human.FloorMaterial==Enum.Material.Air then return end
	s.locked=true
	human.AutoRotate=false
	root.Anchored=true
	local from=root.CFrame
	local began=time()
	repeat
		if not self:alive(s) then return end
		local t=math.min((time()-began)/.26,1)
		root.CFrame=from:Lerp(CFrame.new(target),t*t*(3-2*t))
		if t==1 then break end
		task.wait()
	until false
	self:phase(s,"CLOSED")
	while self:alive(s) do
		if workspace:GetServerTimeNow()>=s.deadline then
			if s.phase=="OPENING" then
				self:phase(s,"OPEN")
			elseif s.phase=="SCOOPING" then
				self:phase(s,"FULL")
			elseif s.phase=="POURING" then
				-- The reserved serving joins the same ledger as the solid ingredients.
				local ticket=s.ticket
				self.orders.inventory:addToBowl(portions[1])
				table.insert(ticket.units,portions[1])
				ticket.progress+=1
				ticket.counts.Kuah=1
				ticket.state="BROTH_ADDED"
				s.filled=true
				s.character:SetAttribute("BrothAdded",true)
				self:phase(s,"POURED",12)
				self.sync(s.player)
			elseif s.phase=="CLOSING" or s.phase=="CLOSED" then
				return
			else
				self:phase(s,"CLOSING",cfg.Close)
			end
		end
		task.wait(.04)
	end
end

function Station:start(player,ticket)
	if self.current then self.feedback(player,"Panci sedang dipakai") return end
	local c=player.Character
	if ticket.character~=c or ticket.phase~="READY" or ticket.state~="READY_FOR_BROTH"
		or ticket.pending or ticket.counts.Kuah or not bowl.hasRig(c) then return end
	local root,human=c.HumanoidRootPart,c.Humanoid
	if root.Anchored or human.Sit or root.Position.Z<self.origin.Z+1.75 then
		self.feedback(player,"Dekati sisi depan panci") return
	end
	if not self.orders.inventory:reserve(portions) then self.feedback(player,"Stok kuah habis") return end
	local s={player=player,ticket=ticket,character=c,root=root,human=human,rotate=human.AutoRotate}
	self.current=s
	self.sync(player)
	task.defer(function()
		local ok,err=pcall(self.run,self,s)
		if self.current==s then self:release(ticket) end
		if not ok then warn("BrothStation",err) end
	end)
end

return Station
