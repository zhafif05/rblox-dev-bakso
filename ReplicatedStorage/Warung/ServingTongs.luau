-- Visual only. The server owns every pickup time and the stock on the counter.
local cfg=require(script.Parent.BowlConfig)
local Tongs={}
Tongs.__index=Tongs

local function smooth(t)
	t=math.clamp(t,0,1)
	return t*t*(3-2*t)
end

local function flight(from,to,t,height)
	local u=smooth(t)
	-- Lift before moving sideways, then descend directly over the target.
	return from:Lerp(to,smooth((t-.12)/.76))+Vector3.yAxis*(4*u*(1-u)*height)
end

function Tongs.new(template,parent,work)
	local model=template:Clone()
	local centre=template:GetAttribute("Centre")
	local parts={}
	for _,part in model:GetChildren() do
		if not part:IsA("BasePart") then continue end
		part.Anchored,part.CanCollide,part.CanQuery,part.CanTouch=true,false,false,false
		parts[part]={pose=centre:ToObjectSpace(part.CFrame),size=part.Size}
	end
	-- This invisible joint is at the actual midpoint between the two steel tips.
	-- It never connects to the avatar, even for the frame of release.
	local tip=Instance.new("Part")
	tip.Name="TongTips"
	tip.Size=Vector3.one*.035
	tip.Transparency,tip.Anchored,tip.CanCollide,tip.CanQuery,tip.CanTouch=1,true,false,false,false
	tip.Parent=model
	local socket=Instance.new("Attachment")
	socket.Name="FoodGrip"
	socket.Parent=tip
	local dock=work:PointToObjectSpace(centre*Vector3.new(-cfg.TipOffset,0,0))
	local self=setmetatable({model=model,parts=parts,tip=tip,socket=socket,work=work,dock=dock},Tongs)
	self:pose(dock,0,-math.pi,cfg.MeshGap)
	model.Parent=parent
	return self
end

function Tongs:pose(point,pitch,yaw,gap)
	local at=self.work*CFrame.new(point)
	self.tip.CFrame=at
	local centre=at*CFrame.Angles(0,yaw,0)*CFrame.Angles(0,0,pitch)*CFrame.new(cfg.TipOffset,0,0)
	for part,data in self.parts do
		-- Each material mesh contains both arms. Compress the lateral axis only;
		-- changing the length would move the food off the ends of the tongs.
		if self.gap~=gap then
			part.Size=Vector3.new(data.size.X,data.size.Y,data.size.Z*gap/cfg.MeshGap)
		end
		part.CFrame=centre*data.pose
	end
	self.gap=gap
end

function Tongs:carry(item)
	if item.joint.Part0==self.tip then return end
	item.joint.C0=self.socket.CFrame
	item.joint.Part0=self.tip
	item.model.Parent=item.actor.props
end

-- Cross the open staff side before extending into either shelf. Only the
-- server-selected source is reachable; the pointer cannot move stock.
local function shelfPath(rest,source,t)
	local front=Vector3.new(source.X,source.Y+.08,-2.02)
	if t<.48 then return flight(rest,front,t/.48,.13) end
	return flight(front,source,(t-.48)/.52,.08)
end

function Tongs:update(state,t,hold,item,seat)
	local mode=state.phase
	local rest=cfg.RestTip
	if mode=="BOWL" or mode=="FINISH" then
		local f=if mode=="BOWL" then (t-cfg.BowlEnd+cfg.Settle)/cfg.Settle else 1-t/cfg.Finish
		local u=smooth(f)
		self:pose(flight(self.dock,rest,f,.14),.45*u,-math.pi+(math.pi-.84)*u,cfg.MeshGap+.13*u)
		return
	end
	if mode=="IDLE" then self:pose(rest,.45,-.84,cfg.MeshGap+.13) return end
	local p=cfg.Ingredients[state.key]
	local point,pitch,yaw,gap=rest,.45,-.84,p.gap
	local carrying=true
	if mode=="PICK" or mode=="RETURN" then
		local source=self.work:PointToObjectSpace(Vector3.new(table.unpack(state.point)))
		local returning=mode=="RETURN"
		local f=if t<cfg.Grab then math.min(t/cfg.Approach,1) else 1-(t-cfg.Grab)/cfg.Lift
		local u=smooth(f)
		point=shelfPath(rest,source,f)
		pitch,yaw=.45-.31*u,-.84-.64*u
		local closing=smooth((t-cfg.Approach)/cfg.Pinch)
		local spread=if returning then closing else 1-closing
		gap=p.gap+(p.open-p.gap)*spread
		carrying=if returning then t<cfg.Grab else t>=cfg.Grab
	elseif mode=="DROP" then
		local f=if t<cfg.Release then t/cfg.TransferToBowl else 1-(t-cfg.Release)/cfg.Return
		point=flight(rest,hold+seat+Vector3.yAxis*.39,f,.34)
		pitch,yaw=.45+.37*smooth(f),-.84+.71*smooth(f)
		gap=p.gap+(p.open-p.gap)*smooth((t-cfg.TransferToBowl)/cfg.Open)
		carrying=t<cfg.Release
	end
	self:pose(point,pitch,yaw,gap)
	if carrying then self:carry(item) end
end

return Tongs
