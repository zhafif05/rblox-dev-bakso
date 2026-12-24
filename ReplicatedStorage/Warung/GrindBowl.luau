-- Same prep bowl on the side bench, on the scale and in the cook's arms.
local cfg=require(script.Parent:WaitForChild("GrinderConfig"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local flat=R(0,0,math.pi/2)
local rgb=Color3.fromRGB
local colors={rgb(183,64,68),rgb(206,87,85),rgb(169,57,68),rgb(224,115,104),rgb(195,74,78)}
local Bowl={}
Bowl.__index=Bowl

local function add(m,name,shape,color)
	local p=Instance.new("Part")
	p.Name,p.Shape,p.Color=name,shape,color
	p.Material=Enum.Material.SmoothPlastic
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
	p.Parent=m
	return p
end

function Bowl.new(source)
	local m=source:Clone()
	m.Name="MangkukGiling"
	local cap=m:FindFirstChild("Chilli red")
	if cap then cap:Destroy() end
	m:ScaleTo(cfg.BowlScale)
	m:PivotTo(CFrame.identity)
	for _,p in m:GetChildren() do
		if not p:IsA("BasePart") then continue end
		p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
		p.Transparency=0
	end
	m.WorldPivot=CFrame.identity
	return setmetatable({model=m,amount=0},Bowl)
end

function Bowl:fill(amount)
	amount=math.clamp(amount,0,1)
	if self.amount==amount then return end
	self.amount=amount
	if amount==0 then
		self.ground:Destroy()
		self.ground=nil
		return
	end
	if not self.ground then
		self.ground=Instance.new("Model")
		self.ground.Name="Gilingan"
		self.ground.Parent=self.model
		self.disk=add(self.ground,"Isi",Enum.PartType.Cylinder,colors[1])
		self.mound=add(self.ground,"Tumpukan",Enum.PartType.Ball,colors[2])
		self.curls={}
		for i=1,38 do
			self.curls[i]=add(self.ground,"Serat",Enum.PartType.Ball,colors[i%#colors+1])
		end
	end
	local cf=self.model:GetPivot()
	local u=amount^.70
	local radius=.14+.43*u
	local y=-.145+.316*amount^.84
	local height=.018+.104*amount
	self.disk.Size=V(.034,2*radius,2*radius)
	self.disk.CFrame=cf*C(0,y-.016,0)*flat
	self.mound.Size=V(1.94*radius,2*height,1.94*radius)
	self.mound.CFrame=cf*C(0,y,0)
	for i,p in self.curls do
		local a=i*2.39996
		local d=math.sqrt((i-.6)/#self.curls)*.89
		local h=height*math.sqrt(1-d*d)
		p.Size=V(radius*(.32+.12*math.sin(i)),.034+.033*u,.036+.037*u)
		p.CFrame=cf*C(radius*d*math.cos(a),y+h,radius*d*math.sin(a))*R(.13,-a+1.29+.42*math.sin(i*7),.13*math.cos(i))
	end
end

return Bowl
