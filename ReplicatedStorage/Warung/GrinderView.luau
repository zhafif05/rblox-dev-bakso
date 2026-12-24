-- Client only. Every observer reconstructs the same bench from the replicated
-- phase, slot mask and server clock. Nothing in this module changes inventory.
local cfg=require(script.Parent:WaitForChild("GrinderConfig"))
local Bowl=require(script.Parent:WaitForChild("GrindBowl"))
local packet=require(script.Parent:WaitForChild("MeatPacket"))
local http=game:GetService("HttpService")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local pi=math.pi
local arc,ease=cfg.arc,cfg.ease
local View={}
local raw,state,scene
local cuts={V(-.32,0,.187),V(.115,0,.19),V(-.23,0,-.19),V(.26,0,-.185)}
-- R2 cut outlines in the same order as the four portions under the film.
local outlines={
	{{-53,-23},{-50,-36},{-32,-39},{-24,-38},{-17,-26},{-11,-9},{-8,1},{-16,4},{-37,-1},{-51,-6}},
	{{-22,-39},{6,-41},{28,-38},{42,-32},{50,-14},{47,-6},{31,-3},{9,4},{-5,1},{-13,-20}},
	{{-51,-4},{-30,2},{-14,6},{0,4},{6,11},{-3,32},{-9,40},{-38,36},{-52,26}},
	{{3,5},{19,4},{40,-3},{51,-3},{53,17},{48,34},{31,40},{5,39},{-2,36},{8,13}},
}
-- Width of the fat cap at each contour vertex, and the two main veins of
-- each cut, in the original Blender packet's hundredths of a stud.
local fat={
	{4.7,5,3,.7,.25,1,4,2.7,1.7,4},
	{1.3,1,4,6.6,5.2,3,1,.5,1,.18},
	{2,.35,1,.4,1.5,1.2,4,6.5,4},
	{2.1,1.2,.6,2.5,5.2,6.2,4,1,.3,1.4},
}
local veins={
	{{{-46,-13},{-36,-18},{-29,-17},{-19,-19}},{{-39,-32},{-36,-18},{-32,-7}}},
	{{{-13,-27},{4,-23},{17,-16},{33,-10},{39,-8}},{{8,-36},{4,-23},{7,-8},{5,-3}}},
	{{{-47,18},{-28,20},{-22,16},{-6,10}},{{-29,30},{-28,20},{-24,12},{-17,9}}},
	{{{12,33},{20,26},{23,19},{35,9},{43,7}},{{11,14},{23,19},{32,22},{42,26}}},
}
local reds={rgb(174,51,62),rgb(141,37,51),rgb(155,45,57),rgb(180,55,63)}
local cream=rgb(244,199,164)
local pink=rgb(221,140,137)
local function part(parent,name,cf,size,color,shape)
	local p=Instance.new("Part")
	p.Name,p.CFrame,p.Size,p.Color=name,cf,size,color
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
	p.Material=Enum.Material.SmoothPlastic
	if shape then p.Shape=shape end
	p.Parent=parent
	return p
end
local function model(parent,name)
	local m=Instance.new("Model")
	m.Name=name
	m.Parent=parent
	return m
end
local function rod(p,a,b,d)
	p.Size=V((b-a).Magnitude+.018,d,d)
	p.CFrame=CFrame.lookAt((a+b)/2,b)*R(0,pi/2,0)
end

-- Split a triangular prism along the altitude to its longest edge.
local function prism(m,a,b,c,height,color)
	local ab,ac,bc=b-a,c-a,c-b
	if ab.Magnitude>ac.Magnitude and ab.Magnitude>bc.Magnitude then a,c=c,a
	elseif ac.Magnitude>bc.Magnitude then a,b=b,a end
	ab,ac,bc=b-a,c-a,c-b
	local normal=ac:Cross(ab)
	if normal.Magnitude<.00001 then return end
	local x,z=normal.Unit,bc.Unit
	local y=z:Cross(x)
	local h=math.abs(ab:Dot(y))
	local function half(center,sign,length)
		if length<.001 then return end
		local p=Instance.new("WedgePart")
		p.Name="Irisan"
		p.Size=V(height,h,length)
		p.CFrame=CFrame.fromMatrix(center,x*sign,y,z*sign)
		p.Color,p.Material=color,Enum.Material.SmoothPlastic
		p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch=true,false,false,false
		p.Parent=m
	end
	half((a+b)/2,1,math.abs(ab:Dot(z)))
	half((a+c)/2,-1,math.abs(ac:Dot(z)))
end

-- The sealed mesh is a single object. Rebuild the outlines as pickable pieces.
local function cut(parent,i)
	local m=model(parent,"Irisan_"..i)
	local poly=outlines[i]
	local function vertex(p) return V(p[1],0,-p[2])*.00955-cuts[i] end
	local offset=V(0,.006,0)
	local function lean(v,j)
		return v*.965-v.Unit*(fat[i][j]*.00745)+offset
	end
	for j,p in poly do
		local k=j%#poly+1
		local a,b=vertex(p),vertex(poly[k])
		prism(m,Vector3.zero,a,b,.158,cream)
		prism(m,offset,lean(a,j),lean(b,k),.161,reds[i])
	end
	local top=V(0,.088,0)
	for branch,line in veins[i] do
		for j=2,#line do
			local p=part(m,"Serat",C(),V(.1,.01,.01),if branch==1 then pink else rgb(206,115,111),Enum.PartType.Cylinder)
			rod(p,vertex(line[j-1])+top,vertex(line[j])+top,if branch==1 then .012 else .009)
		end
	end
	m.WorldPivot=C()
	return m
end

local function sealed(parent,at)
	local m=packet:Clone()
	m:PivotTo(C(at))
	m.Parent=parent
	return m
end

local function indicator(m,name,at,off,on)
	local lens=part(m,name,C(at),V(.108,.219,.219),off,Enum.PartType.Cylinder)
	local glow=Instance.new("PointLight")
	glow.Color,glow.Range,glow.Brightness=on,.72,.85
	glow.Enabled=false
	glow.Parent=lens
	return function(active)
		if active==glow.Enabled then return end
		glow.Enabled=active
		lens.Material=if active then Enum.Material.Neon else Enum.Material.SmoothPlastic
		lens.Color=if active then on else off
	end
end

-- The original red lens and button share a mesh. Only mask that mesh locally;
-- restore its previous visibility on cancellation, streaming out or completion.
local function maskPanel(s,original)
	if s.original==original then return end
	if s.original then s.original.LocalTransparencyModifier=s.alpha end
	s.original=original
	if original then
		s.alpha=original.LocalTransparencyModifier
		original.LocalTransparencyModifier=1
	end
end

local function setup(stock,origin)
	local m=model(workspace,"PersiapanGiling")
	local wood=part(m,"Talenan",C(origin+cfg.Deck-V(0,.147,0)),V(1.42,.064,1.21),rgb(184,121,70))
	wood.Material=Enum.Material.Wood
	local mat=part(m,"Alas",C(origin+cfg.Spare-V(0,.14,0)),V(1.43,.038,1.19),rgb(61,105,105))
	local lamp=Instance.new("Attachment")
	lamp.Position=V(1.12,3.45,2.55)
	lamp.Parent=mat
	local light=Instance.new("PointLight")
	light.Color=rgb(255,240,217)
	light.Range,light.Brightness=7,1.42
	light.Parent=lamp
	local bowl=Bowl.new(stock.BowlTemplates.Mangkuk)
	bowl.model.Parent=m
	local button=part(m,"TombolMerah",C(origin+cfg.Button-V(.075,0,0)),
		V(.15,.314,.314),rgb(200,32,33),Enum.PartType.Cylinder)
	local s={model=m,origin=origin,bowl=bowl,button=button,cut={},jets={}}
	s.red=indicator(m,"Proses",origin+cfg.RedLamp,rgb(81,19,27),rgb(255,44,27))
	s.green=indicator(m,"Selesai",origin+cfg.GreenLamp,rgb(16,72,51),rgb(39,255,121))
	s.deck=sealed(m,origin+cfg.Deck)
	s.spare=sealed(m,origin+cfg.Spare)
	return s
end

local function show(m,visible)
	if visible then
		if not m.Parent then m.Parent=scene.model end
	elseif m.Parent then m.Parent=nil end
end

local function cleanup()
	if not scene then return end
	maskPanel(scene,nil)
	scene.deck:Destroy()
	scene.spare:Destroy()
	for _,m in scene.cut do m:Destroy() end
	scene.model:Destroy()
	scene=nil
end

-- Each strand starts at an actual 0.15-stud hole in the perforated plate.
-- Its leading and trailing ends pass through the curve as the motor cycles.
local function extrude(o,t,duration,amount)
	if not scene.stream then
		scene.stream=model(scene.model,"SeratKeluar")
		for x=-2,2 do
			for y=-2,2 do
				if math.abs(x)==2 and math.abs(y)==2 then continue end
				local jet={start=o+cfg.Outlet+V(.15*x,.15*y,0),parts={}}
				for j=1,7 do
					local p=part(scene.stream,"Giling",C(),V(.1,.06,.06),
						if (x+y)%3==0 then rgb(223,111,101) else rgb(191,69,73),Enum.PartType.Cylinder)
					p.CastShadow=false
					jet.parts[j]=p
				end
				table.insert(scene.jets,jet)
			end
		end
	end
	local surface=o+cfg.Seat+V(0,-.127+.316*amount^.84+.104*amount,0)
	for i,jet in scene.jets do
		local delay=(i%5)*.021
		local head=math.clamp((t-.11-delay)/.38,0,1)
		local tail=math.clamp((t-duration+.49-delay)/.36,0,1)
		local phase=i*1.6+t*4.32
		local goal=surface+V(.16*math.sin(phase),-.018,.14*math.cos(phase))
		local function point(v)
			local delta=goal-jet.start
			return jet.start+V(delta.X*v+.025*math.sin(15*v-phase)*v,
				delta.Y*v*v+.02*math.cos(9*v+phase)*v,
				delta.Z*v+.14*math.sin(pi*v)+.018*math.sin(13*v+phase)*v)
		end
		for j,p in jet.parts do
			local a,b=math.max((j-1)/#jet.parts,tail),math.min(j/#jet.parts,head)
			if b>a then
				rod(p,point(a),point(b),.068+.007*math.sin(i+j+t*19))
				p.Transparency=0
			else p.Transparency=1 end
		end
	end
end

local deckModes={OPEN=true,PEEL=true}
local cutModes={PEEL=true,FEED=true,INSERT=true}
local seatedModes={POWER=true,PRESS=true,RUN=true,READY=true,LIFT=true}

-- Same landing pose on the last INSERT frame and the first resting frame.
-- Pack number is part of the identity: both packets have their own A/B/C/D.
local function hopperPose(o,slot,total,u)
	local layer=math.floor(slot/2)
	local lane=if slot==1 or slot==total then 0 elseif slot%2==0 then 1 else -1
	local depth=ease((u*(total+1.25)-(slot-1))/2.1)
	if depth>=1 then return nil end
	local turn=.72*u+.75*depth
	local offset=.244*lane*(1-depth)
	local height=-.486+math.max(0,.173*layer-u*(total+1.25)*.0865)-.76*depth
	local yaw=pi/2+(if slot%2==0 then .16 else -.19)
	return C(o+cfg.Hopper+V(offset*math.cos(turn),height,-offset*math.sin(turn)))
		*R(.06*math.sin(u*34)+depth*.98,yaw+turn,.07*math.sin(u*27))
end

local function insertPose(o,at,slot,total,u)
	local rest=hopperPose(o,slot,total,0)
	local lift=o+V(1.48,1.87,2.14)
	local high=o+cfg.Hopper+V(.14,.63,.06)
	local release=C(high)*R(.12,1.15,-.18)
	local tilt=R(.13,.38,-.24)
	if u<.14 then
		return C(at)
	elseif u<.46 then
		local v=(u-.14)/.32
		local middle=o+V(1.94,.51,2.94)
		local pos=at:Lerp(middle,v):Lerp(middle:Lerp(lift,v),v)
		return C(pos)*CFrame.identity:Lerp(tilt,ease(v))
	elseif u<.74 then
		local v=(u-.46)/.28
		return C(lift:Lerp(high,v)+V(0,2.25*v*(1-v),0))*tilt:Lerp(release.Rotation,ease(v))
	elseif u<.94 then
		return release:Lerp(rest,((u-.74)/.20)^2)
	end
	return rest+V(0,.026*math.sin(pi*(u-.94)/.06),0)
end

local function render(s,t,u)
	local o,mode=scene.origin,s.mode
	local deck=o+cfg.Deck
	local spare=o+cfg.Spare
	local left,right
	show(scene.spare,s.packs==2 and s.pack==1 and not (mode=="FOCUS" or mode=="SIDE" or mode=="STOW"))
	if mode=="SWAP" then
		local pos=arc(spare,deck,(u-.14)/.72,.36)
			+V(1.50*ease(u/.26)*(1-ease((u-.71)/.29)),.36*math.sin(pi*u),0)
		scene.spare:PivotTo(C(pos)*R(0,.16*math.sin(pi*u),0))
		if u<.5 then right=pos else left=pos end
	elseif scene.spare.Parent then scene.spare:PivotTo(C(spare)) end
	show(scene.deck,deckModes[mode])
	if mode=="PEEL" then
		local pull=ease(u)
		left=deck+V(.24,.04,.24)
		right=deck+V(.27,.03+.75*pull,-.62*pull)
		for _,p in scene.deck:GetChildren() do
			if not p:IsA("BasePart") then continue end
			if p.Name=="Vakum" or p.Name=="Segel" or p.Name=="Kilau" then
				local rest=scene.film[p]
				p.CFrame=C(deck+V(0,.82*pull,-.55*pull))*R(-1.24*pull,0,0)*rest.pose
				p.Size=rest.size*V(1,1,1-.80*pull)
				p.LocalTransparencyModifier=ease((pull-.70)/.30)
			elseif p~=scene.deck.PrimaryPart then p.LocalTransparencyModifier=ease((pull-.08)/.25) end
		end
	elseif mode=="OPEN" then
		for p,rest in scene.film do
			p.CFrame,p.Size,p.LocalTransparencyModifier=C(deck)*rest.pose,rest.size,0
		end
	end
	local total=s.packs*cfg.Pieces
	local progress=if mode=="RUN" then u elseif mode=="READY" or mode=="LIFT" then 1 else 0
	for id=1,total do
		local i=(id-1)%cfg.Pieces+1
		local current=id-i==(s.pack-1)*cfg.Pieces
		local slot=s.slots[id]
		local pose
		if slot then
			pose=hopperPose(o,slot,total,progress)
		elseif current and cutModes[mode] and (mode~="PEEL" or u>.31) then
			local at=deck+cuts[i]-V(0,.035,0)
			pose=C(at)
			if mode=="INSERT" and i==s.index then
				pose=insertPose(o,at,s.loaded+1,total,u)
				-- Release above the lip; keep the wrist out of the funnel.
				local release=ease((u-.46)/.16)
				left=pose.Position:Lerp(o+V(1.6,2.28,1.87),release)+V(.19,.12,.06)
			end
		end
		local m=scene.cut[id]
		if pose and not m then
			m=cut(scene.model,i)
			scene.cut[id]=m
		end
		if m then
			show(m,pose~=nil)
			if pose and scene.poses[id]~=pose then
				m:PivotTo(pose)
				scene.poses[id]=pose
			end
		end
	end
	local bowl=scene.bowl
	local pos=o+cfg.Clean
	if mode=="REACH" then
		pos=arc(pos,o+cfg.Raised,u,.59)
		left=pos
	elseif mode=="HOLD" then
		pos=o+cfg.Raised
		left=pos
	elseif mode=="SET" then
		pos=arc(o+cfg.Raised,o+cfg.Seat,u,.16)
		left=pos
	elseif seatedModes[mode] then
		pos=o+cfg.Seat
	end
	local amount=0
	if mode=="RUN" then
		amount=s.packs*.5*math.clamp((t-.44)/(s.duration-.52),0,1)
		extrude(o,t,s.duration,amount)
	elseif mode=="LIFT" or mode=="READY" then
		amount=s.packs*.5
		if scene.stream then scene.stream:Destroy() scene.stream=nil end
		if mode=="LIFT" then
			local owner=game.Players:GetPlayerByUserId(s.user)
			local root=owner and owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
			local dest=if root then root.CFrame*cfg.Carry else o+V(1.52,.60,.46)
			local clear=o+V(1.32,.62,2.32)
			pos=if u<.53 then arc(pos,clear,u/.53,.06) else arc(clear,dest,(u-.53)/.47,.26)
			right=pos
		end
	end
	if pos~=scene.bowlPos then
		bowl.model:PivotTo(C(pos)*R(0,pi/2,0))
		scene.bowlPos=pos
	end
	bowl:fill(amount)
	local press=if mode=="PRESS" then ease((u-.29)/.18)*(1-ease((u-.65)/.18)) else 0
	local face=o+cfg.Button-V(cfg.Travel*press,0,0)
	scene.button.Position=face-V(.075,0,0)
	scene.red(mode=="RUN")
	scene.green(mode=="READY" or mode=="LIFT")
	if mode=="PRESS" then
		local gap=1-ease(u/.29)+ease((u-.83)/.17)
		right=face+V(.035+.52*gap,-.09-.13*gap,.15)
	end
	scene.left,scene.right=left,right
end

function View.update(stock,now)
	local data=stock:GetAttribute("GrinderState")
	if data~=raw then
		raw=data
		state=if data then http:JSONDecode(data) else nil
		if state then
			state.slots={}
			for slot,index in state.order do
				local offset=math.floor((slot-1)/cfg.Pieces)*cfg.Pieces
				state.slots[offset+index]=slot
			end
		end
		if not state or not scene or scene.user~=state.user or state.mode=="FOCUS" then cleanup() end
	end
	if not state then return end
	if not scene then
		local origin=stock:GetAttribute("GrinderOrigin")
		if not origin then return end
		scene=setup(stock,origin)
		scene.poses={}
		scene.user=state.user
		scene.film={}
		for _,p in scene.deck:GetChildren() do
			if p:IsA("BasePart") then
				scene.film[p]={pose=C(origin+cfg.Deck):ToObjectSpace(p.CFrame),size=p.Size}
			end
		end
	end
	local panel=stock:FindFirstChild("GrinderRedMesh")
	maskPanel(scene,panel and panel.Value)
	local t=math.max(0,now-state.time)
	local u=if state.duration then math.min(1,t/state.duration) else 0
	if scene.revision~=state.revision or state.duration then
		scene.revision=state.revision
		render(state,t,u)
	end
	scene.s,scene.u=state,u
	return scene
end

function View.camera(g,aspect)
	local mode,u=g.s.mode,g.u
	-- Frame the switch for the press, show the red pilot, then follow the
	-- strands. Pull back before READY so the green light stays in view.
	local panel=if mode=="SET" then ease((u-.36)/.64)
		elseif mode=="POWER" or mode=="PRESS" then 1
		elseif mode=="RUN" then 1-ease((u-.04)/.24) else 0
	local motor=if mode=="RUN" then 1-panel elseif mode=="READY" then 1
		elseif mode=="LIFT" then 1-ease(u*1.45) else 0
	local close=if mode=="RUN" then ease((u-.31)/.19)*(1-ease((u-.74)/.23)) else 0
	-- Keep the cutting board and hopper in one continuous shot across selections.
	local prep=if mode=="PEEL" then ease(u) elseif mode=="FEED" then 1
		elseif mode=="INSERT" then (if g.s.loaded+1==g.s.pack*cfg.Pieces then 1-ease((u-.62)/.38) else 1) else 0
	local target=V(.22,1.59,.74):Lerp(V(.36,1.76,2.22),prep)
	local delta=V(5.65,4.45,2.82):Lerp(V(3.85,5.34,.94),prep)
	local height=math.max(5.95,9.1/aspect)
	height+=(math.max(5.65,5.3/aspect)-height)*prep
	target=target:Lerp(V(.18,1.64,.68),motor):Lerp(V(1.11,1.55,-.49),panel):Lerp(V(0,1.00,1.98),close)
	delta=delta:Lerp(V(5.42,2.97,4.35),motor):Lerp(V(3.75,1.82,-2.02),panel):Lerp(V(2.45,1.38,3.36),close)
	height+=(math.max(4.95,5.92/aspect)-height)*motor
	height+=(math.max(2.32,3.04/aspect)-height)*panel
	height+=(math.max(3.20,3.8/aspect)-height)*close
	local centre=g.origin+target
	local offset=delta.Unit*math.max(delta.Magnitude,math.min(8.4,height*.74))
	return centre,centre+offset,math.deg(2*math.atan(height/(2*offset.Magnitude)))
end

View.cuts=cuts
View.cleanup=cleanup
return View
