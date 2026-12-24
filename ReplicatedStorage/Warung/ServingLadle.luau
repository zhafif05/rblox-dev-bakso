-- Client-side prop animation, evaluated from the server clock for every observer.
local cfg=require(script.Parent:WaitForChild("BrothConfig"))
local V=Vector3.new
local C=CFrame.new
local R=CFrame.Angles
local rgb=Color3.fromRGB
local steel=rgb(175,186,192)
local silver=rgb(227,235,234)
local shadow=rgb(77,91,102)
local amber=rgb(213,133,41)
local honey=rgb(255,195,83)
local flat=R(0,0,math.pi/2)
local Ladle={}

local function ease(x)
	x=math.clamp(x,0,1)
	return x*x*(3-2*x)
end

local function arc(a,b,t,height)
	local u=ease(t)
	return a:Lerp(b,u)+Vector3.yAxis*(4*u*(1-u)*height)
end

local function piece(parent,name,shape,size,cf,color,material)
	local p=Instance.new("Part")
	p.Name,p.Shape,p.Size,p.CFrame=name,shape,size,cf
	p.Color,p.Material=color,material or Enum.Material.SmoothPlastic
	p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=false,false,false,false
	p.Anchored,p.Massless=true,true
	p.Parent=parent
	return p
end

local function disk(parent,name,d,h,cf,color,material)
	return piece(parent,name,Enum.PartType.Cylinder,V(h,d,d),cf*flat,color,material)
end

local function makeLadle(parent)
	local m=Instance.new("Model")
	m.Name="Entong_Kuah"
	local metal=Enum.Material.Metal
	local cyl=Enum.PartType.Cylinder
	piece(m,"Cawan",Enum.PartType.Ball,V(.666,.24,.666),C(0,-.118,0),steel,metal)
	disk(m,"Tepi",.66,.10,C(0,-.054,0),steel,metal)
	disk(m,"Bibir",.70,.053,C(),silver,metal)
	disk(m,"Dalam",.635,.022,C(0,.026,0),shadow,metal)
	disk(m,"Pantulan",.49,.014,C(0,.038,0),rgb(118,136,146),metal)
	local liquid=disk(m,"Kuah",.62,.016,C(0,.05,0),amber)
	local shaft=C(.275,-.026,0)*R(0,math.rad(-7),.30)
	local function handle(name,x,length,diameter,color,mat)
		piece(m,name,cyl,V(length,diameter,diameter),shaft*C(x,0,0),color,mat)
	end
	handle("Leher",.46,.96,.093,steel,metal)
	handle("Cincin",.891,.14,.168,silver,metal)
	handle("Kayu",1.282,.71,.19,rgb(157,77,36),Enum.Material.Wood)
	handle("Ujung",1.642,.055,.195,rgb(94,45,27),Enum.Material.Wood)
	for _,x in {.98,1.57} do handle("Lis",x,.031,.196,rgb(224,154,69),metal) end
	m.WorldPivot=C()
	m.Parent=parent
	return m,liquid
end

-- A welded surface follows the existing porcelain socket, including after walking away.
local function fill(a,amount)
	if amount<=0 then
		if a.soup then a.soup.part:Destroy() a.soup=nil end
		return
	end
	local socket=a.items[0].socket
	if not a.soup then
		local p=disk(nil,"Kuah",.6,.026,socket.WorldCFrame,amber)
		p.Transparency=.27
		p.Anchored=false
		local weld=Instance.new("Weld")
		weld.Part0,weld.Part1,weld.Parent=socket.Parent,p,p
		local steam=Instance.new("ParticleEmitter")
		steam.Name="UapMangkuk"
		steam.Texture="rbxasset://textures/particles/smoke_main.dds"
		steam.Color=ColorSequence.new(rgb(255,241,214))
		steam.EmissionDirection=Enum.NormalId.Right
		steam.Lifetime=NumberRange.new(.66,1.08)
		steam.Speed=NumberRange.new(.35,.65)
		steam.Size=NumberSequence.new(.12,.54)
		steam.Transparency=NumberSequence.new(.78,1)
		steam.Rate=4
		steam.SpreadAngle=Vector2.new(13,13)
		steam.Parent=p
		a.soup={part=p,weld=weld}
	end
	local soup=a.soup
	if soup.amount==amount then return end
	soup.amount=amount
	local diameter=.60+.29*amount
	soup.part.Size=V(.026,diameter,diameter)
	soup.weld.C0=socket.CFrame*C(0,-.05+.139*amount,0)*flat
	soup.part.Parent=a.items[0].model
end

function Ladle.fillServedBowl(dish)
	fill(dish,1)
end

local function rig(pot)
	local lid=pot:FindFirstChild("Lid_Kuah")
	local surface=pot:FindFirstChild("Broth")
	local source=pot:FindFirstChild("SteamBurstSource")
	local idle=pot:FindFirstChild("SteamIdleSource")
	if not (surface and lid and lid:FindFirstChild("Lid") and lid:FindFirstChild("Knob")
		and source and source:FindFirstChild("SteamBurst") and idle and idle:FindFirstChild("SteamIdle")) then return end
	local m=Instance.new("Model")
	m.Name="WarungKuah"
	local ladle,liquid=makeLadle(m)
	local steam=source.SteamBurst:Clone()
	steam.Name="UapPanci"
	steam.Rate=8
	steam.Speed=NumberRange.new(.65,1.27)
	steam.SpreadAngle=Vector2.new(22,22)
	steam.Lifetime=NumberRange.new(.91,1.53)
	steam.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,.96),NumberSequenceKeypoint.new(.18,.66),NumberSequenceKeypoint.new(1,1),
	})
	steam.Parent=source
	local stream={}
	for i=1,7 do
		local p=piece(m,"Aliran",Enum.PartType.Cylinder,V(.1,.08,.08),C(),if i==1 then honey else amber)
		p.Transparency=1
		stream[i]=p
	end
	local ripple=disk(m,"Riak",.4,.012,C(),honey)
	ripple.Transparency=1
	m.Parent=workspace
	return {model=m,pot=pot,origin=surface.Position,lid=lid,closed=lid:GetPivot(),idle=idle.SteamIdle,
		oldIdle=idle.SteamIdle.Enabled,steam=steam,ladle=ladle,liquid=liquid,stream=stream,ripple=ripple}
end

local function cover(r,u)
	if r.openness==u then return end
	r.openness=u
	local pivot=r.closed.Position
	local shift=V(0,.89*u+.37*math.sin(math.pi*u),-1.63*u)
	r.lid:PivotTo(C(pivot+shift)*R(-1.01*u,0,0)*r.closed.Rotation)
	local open=u>.19
	if open and not r.steam.Enabled then r.steam:Emit(11) end
	r.steam.Enabled=open
	r.idle.Enabled=not open and r.oldIdle
end

local function pour(r,lip,target,flow)
	if flow<=0 or flow>=1 then
		for _,p in r.stream do p.Transparency=1 end
		return
	end
	local thickness=.092*math.min(1,flow*8,(1-flow)*7)
	local last=lip
	for i,p in r.stream do
		local u=i/#r.stream*math.min(1,flow*8)
		local point=lip:Lerp(target,u)+Vector3.yAxis*((lip.Y-target.Y)*.68*u*(1-u))
		local diameter=math.max(.012,thickness*(1-.34*u))
		p.Size=V((point-last).Magnitude+.012,diameter,diameter)
		p.CFrame=CFrame.lookAt((last+point)*.5,point)*R(0,math.pi/2,0)
		p.Transparency=.12
		last=point
	end
end

local function animate(r,a,t,mode)
	local open=if mode=="CLOSED" then 0 elseif mode=="OPENING" then ease(t/cfg.Open)
		elseif mode=="CLOSING" then 1-ease(t/cfg.Close) else 1
	cover(r,open)
	local rest=cfg.Dock
	local high=V(.26,.78,.51)
	local pos,yaw,tilt,amount=rest,-1.35,0,0
	local flow=0
	local target
	r.ripple.Transparency=1
	if mode=="SCOOPING" then
		local f=math.clamp(t/cfg.Scoop,0,1)
		local edge=V(.51,.60,.31)
		local dip=V(-.12,-.08,.12)
		if f<.37 then pos=arc(rest,edge,f/.37,.44)
		elseif f<.65 then pos=arc(edge,dip,(f-.37)/.28,0)
		else pos=arc(dip,high,(f-.65)/.35,.09) end
		yaw+=.98*ease(f/.58)
		tilt=.43*math.sin(math.pi*ease((f-.29)/.47))
		amount=ease((f-.57)/.13)
		local wave=(f-.59)/.41
		if wave>0 then
			r.ripple.Size=V(.014,.43+wave*1.31,.43+wave*1.31)
			r.ripple.CFrame=C(r.origin+V(-.12,.044,.12))*flat
			r.ripple.Transparency=.65+.35*wave
		end
	elseif mode=="FULL" then
		pos,yaw,amount=high,-.37,1
	elseif mode=="POURING" then
		target=a.items[0].socket.WorldPosition+Vector3.yAxis*.09
		local above=target-r.origin+V(.71,1.10,-.42)
		local travel=ease(t/cfg.Travel)
		local back=ease((t-cfg.StreamEnd)/cfg.Return)
		pos=arc(high,above,t/cfg.Travel,.38)
		if back>0 then pos=arc(above,rest,(t-cfg.StreamEnd)/cfg.Return,.68) end
		yaw=-.37+.18*travel-1.16*back
		flow=math.clamp((t-cfg.StreamStart)/cfg.Flow,0,1)
		tilt=(.43*ease((t-cfg.Travel)/cfg.Tip)+.57*ease(flow))*(1-ease(back*2.6))
		amount=1-ease(flow)
	elseif mode=="CLOSING" and not a.broth.filled and r.closingFrom then
		local f=t/cfg.Close
		pos=arc(r.closingFrom,rest,f,.27)
		yaw=-.37-.98*ease(f)
		amount=1-ease(f*2)
	end
	if mode~="CLOSING" then r.closingFrom=if mode=="FULL" then high else nil end
	local at=C(r.origin+pos)*R(0,yaw,0)*R(0,0,tilt)
	r.ladle:PivotTo(at)
	r.liquid.Transparency=1-.95*amount
	pour(r,at*V(-.32,.052,0),target,flow)
end

local scene
function Ladle.render(actors)
	local actor
	local now=workspace:GetServerTimeNow()
	for _,a in actors do
		local s=a.broth
		local amount=if a.c:GetAttribute("BrothAdded") or (s and s.filled) then 1 else 0
		if s then
			actor=a
			if s.phase=="POURING" then
				amount=ease((now-s.time-cfg.StreamStart-.07)/(cfg.Flow-.07))
			end
		end
		if amount>0 or a.soup then fill(a,amount) end
	end
	if not actor and not scene then return end
	if scene and (not scene.pot:IsDescendantOf(workspace) or not scene.lid:IsDescendantOf(workspace)
		or not scene.steam:IsDescendantOf(workspace)) then
		scene.model:Destroy()
		scene.steam:Destroy()
		scene=nil
	end
	if not actor then
		if scene then
			cover(scene,0)
			scene.steam:Destroy()
			scene.model:Destroy()
			scene=nil
		end
		return
	end
	if not scene then
		local pot=workspace
		for _,name in {"Map","Interior","KitchenEquipment","Stove_Broth","Pot_Kuah"} do
			pot=pot:FindFirstChild(name)
			if not pot then return end
		end
		scene=rig(pot)
	end
	if scene then animate(scene,actor,math.max(0,now-actor.broth.time),actor.broth.phase) end
end

return Ladle
