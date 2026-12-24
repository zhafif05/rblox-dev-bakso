-- Presentation only. Reconstruct the tray and the in-flight portion from one
-- server snapshot, including for someone who streams in halfway through a turn.
local cfg=require(script.Parent:WaitForChild("ShapeConfig"))
local Bowl=require(script.Parent:WaitForChild("GrindBowl"))
local motion=require(script.Parent:WaitForChild("GrinderConfig"))
local http=game:GetService("HttpService")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local ease,arc=motion.ease,motion.arc
local View={}
local raw,state,scene
local stages={"Gumpal","Padat","Bulat"}
for _,name in {"Gumpal","Padat","Bulat","Nampan"} do
	local folder=script.Parent:WaitForChild("Pentol_R1")
	folder:WaitForChild(name.."_Node"):WaitForChild(name)
end

local function mask(p)
	if p:IsA("BasePart") and scene.hidden[p]==nil then
		scene.hidden[p]=p.LocalTransparencyModifier
		p.LocalTransparencyModifier=1
	end
end

local function decor(set)
	if scene.set==set then return end
	if scene.added then scene.added:Disconnect() scene.added=nil end
	for p,alpha in scene.hidden do
		if p.Parent then p.LocalTransparencyModifier=alpha end
	end
	table.clear(scene.hidden)
	scene.set=set
	if set then
		for _,p in set:GetDescendants() do mask(p) end
		scene.added=set.DescendantAdded:Connect(mask)
	end
end

function View.cleanup()
	if scene then
		decor(nil)
		scene.model:Destroy()
		scene=nil
	end
end

local function setup(stock,o,s)
	local m=Instance.new("Model")
	m.Name="PembentukanPentol"
	local bowl=Bowl.new(stock.BowlTemplates.Mangkuk)
	bowl.model.Parent=m
	local tray=cfg.tray(C(o+cfg.Tray),s.done,s.total)
	tray.Parent=m
	local pieces={}
	for i,name in stages do
		local p=cfg.prop(name)
		p.Transparency=1
		p.Parent=m
		pieces[i]=p
	end
	local lamp=Instance.new("Attachment")
	lamp.Position=V(.94,3.1,.54)
	lamp.Parent=tray.PrimaryPart
	local light=Instance.new("PointLight")
	light.Color=Color3.fromRGB(255,239,217)
	light.Range,light.Brightness=6,1.24
	light.Parent=lamp
	m.Parent=workspace
	return {model=m,origin=o,user=s.user,bowl=bowl,tray=tray,done=s.done,pieces=pieces,hidden={}}
end

local function render(g,s,u)
	local mode,o=s.mode,g.origin
	local pick=mode=="SCOOP"
	local drop=mode=="DROP"
	local working=pick or mode=="ROLL" or mode=="TURN" or mode=="TRAY" or drop
	local placing=mode=="PLACE"
	local lifting=mode=="LIFT"
	local tray=o+cfg.Tray
	local bowl=o+cfg.Bowl
	local left=o+V(-.85,.92,1.72)
	local right=o+V(.82,1.05,1.79)
	local roll=o+cfg.Roll
	local player=game.Players:GetPlayerByUserId(s.user)
	local c=player and player.Character
	local root=c and c:FindFirstChild("HumanoidRootPart")
	local hand=if root then root.CFrame*cfg.Carry else o+V(.58,.73,1.53)
	if placing then
		bowl=arc(hand,bowl,u,.24)
		right=(bowl+V(.10,-.43,.16)):Lerp(right,ease((u-.69)/.31))
	elseif lifting then
		tray=arc(tray,hand,(u-.19)/.81,.32)
		left=left:Lerp(tray+V(-.65,-.3,.07),ease(u/.19)):Lerp(left,ease((u-.62)/.38))
		right=right:Lerp(tray+V(.10,-.428,.16),ease(u/.38))
	end
	if g.bowlAt~=bowl then g.bowl.model:PivotTo(C(bowl)) g.bowlAt=bowl end
	if lifting then g.tray:PivotTo(C(tray)) end
	while g.done<s.done do
		g.done+=1
		cfg.add(g.tray,g.done,s.total)
	end
	local fraction=if pick then ease((u-.46)/.24) elseif working then 1 else 0
	local fill=s.packs*.5*(s.total-s.done)/s.total
	g.bowl:fill(fill-s.packs*.5*fraction/s.total)
	local pos=roll
	local spin=s.turns+(if mode=="TURN" then u else 0)
	local progress=spin/cfg.Turns
	local angle=2*math.pi*spin
	local pulse=math.sin(math.pi*(spin%1))
	local orbit=V(.175*(math.cos(angle)-1),.037*math.sin(angle*2),.172*math.sin(angle))
	local diameter=.427-.13*progress
	local yaw=angle*.5
	local squash=.06*pulse
	local visible=working
	local under=V(-.13,-.44,.032)
	local over=V(.134,.434,.012)
	if pick then
		local at=bowl+V(0,.035+.316*fill^.84+.104*fill,.054)
		local lift=ease((u-.49)/.51)
		pos=arc(at,roll,(u-.49)/.51,.16)
		right=right:Lerp(pos+over,ease(u/.46))
		left=left:Lerp(roll+under,ease((u-.38)/.56))
		visible=u>.46
		diameter*=.64+.36*lift
	elseif drop then
		local target=(C(tray)*cfg.slot(s.done+1,s.total)).Position
		-- Release from the front edge of the far slots so short arms do not
		-- have to extend through the rim or previously placed portions.
		local above=target+V(0,.73,math.max(.02,o.Z+1.36-target.Z))
		local travel=ease((u-.12)/.43)
		local release=ease((u-.53)/.085)
		local fall=math.clamp((u-.586)/.054,0,1)
		local settle=math.clamp((u-.64)/.082,0,1)
		pos=arc(roll,above,(u-.12)/.43,.14):Lerp(target,fall*fall)
		pos+=V(0,.024*math.sin(settle*math.pi),0)
		squash=.095*math.max(0,1-math.abs(u-.64)/.044)
		yaw+=((s.done+1)*2.4%(2*math.pi))*travel
		right=(roll+over):Lerp(right,ease(u/.18))
		left=(pos+under):Lerp(above+V(-.41,-.25,.36),release):Lerp(left,ease((u-.63)/.37))
	elseif working then
		pos+=orbit*.25+V(0,.029*math.sin(2*angle),0)
		left=pos+under-orbit*.52
		right=pos+over+orbit*.58
	end
	-- The three baked silhouettes share one texture. Interpolate dimensions
	-- and roll the mesh in the same direction as the upper wrist.
	local index=if progress<.26 then 1 elseif progress<.69 then 2 else 3
	for i,p in g.pieces do
		if visible and i==index then
			local loose=1-progress
			p.Size=V(1+.19*loose+.5*squash,1-.13*loose-squash,1+.5*squash)*diameter
			p.CFrame=C(pos)*R(.73*math.sin(angle),yaw,.8*(1-math.cos(angle)))
			p.Transparency=0
		else
			p.Transparency=1
		end
	end
	g.left,g.right=left,right
	g.close=if pick then ease((u-.55)/.45) elseif drop then 1-ease(u/.45) elseif working then 1 else 0
end

function View.update(stock,now)
	local data=stock:GetAttribute("ShapeState")
	if raw~=data then
		raw=data
		state=if data then http:JSONDecode(data) else nil
		if not state or (scene and (scene.user~=state.user or state.mode=="PLACE")) then View.cleanup() end
	end
	if not state then return end
	if not scene then
		local origin=stock:GetAttribute("ShapeOrigin")
		if not origin then return end
		scene=setup(stock,origin,state)
	end
	local ref=stock:FindFirstChild("ShapeDecor")
	decor(ref and ref.Value)
	local u=if state.duration then math.clamp((now-state.time)/state.duration,0,1) else 0
	scene.s,scene.u=state,u
	if scene.revision~=state.revision or state.duration then
		scene.revision=state.revision
		render(scene,state,u)
	end
	return scene
end

function View.camera(g,aspect)
	local zoom=g.close
	local centre=(g.origin+V(0,.63,1.21)):Lerp(g.origin+cfg.Roll,zoom)
	local delta=V(.14,4.44,3.39):Lerp(V(.84,1.44,3.33),zoom)
	local h=math.max(3.99,5.36/aspect)
	h+=(math.max(2.89,3.39/aspect)-h)*zoom
	return centre,centre+delta,math.deg(2*math.atan(h/(2*delta.Magnitude)))
end

return View
