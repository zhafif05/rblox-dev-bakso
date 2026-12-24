-- Each client renders every streamed R15 using the same server start time.
-- Only the server mutates stock. Character attributes describe each manual action.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local cfg = require(game.ReplicatedStorage:WaitForChild("Warung"):WaitForChild("BowlConfig"))
local Tongs = require(game.ReplicatedStorage.Warung:WaitForChild("ServingTongs"))
local Ladle = require(game.ReplicatedStorage.Warung:WaitForChild("ServingLadle"))
local broth = require(game.ReplicatedStorage.Warung:WaitForChild("BrothConfig"))
local templates = game.ReplicatedStorage.Warung:WaitForChild("Stock"):WaitForChild("BowlTemplates")
local stock=templates.Parent
local pickup=cfg.Pickup
local freezerCfg=require(stock.Parent:WaitForChild("FreezerConfig"))
local meatPacket=require(stock.Parent:WaitForChild("MeatPacket"))
local grindCfg=require(stock.Parent:WaitForChild("GrinderConfig"))
local grinderView=require(stock.Parent:WaitForChild("GrinderView"))
script.Destroying:Connect(grinderView.cleanup)
local shapeView=require(stock.Parent:WaitForChild("ShapeView"))
script.Destroying:Connect(shapeView.cleanup)
local carriers={}
local toolTemplate=templates:WaitForChild("Capit_Saji_01")
local actors = {}
local previous = {}
RunService.PreAnimation:Connect(function()
	for joint,pose in previous do
		if joint.Parent then joint.Transform=pose end
	end
	table.clear(previous)
end)
local function smooth(t)
	t=math.clamp(t,0,1)
	return t*t*(3-2*t)
end
local function arc(a,b,t,h)
	return a:Lerp(b,t)+Vector3.yAxis*(4*t*(1-t)*h)
end
local function attachment(parent,name,cf)
	local a=Instance.new("Attachment")
	a.Name,a.CFrame,a.Parent=name,cf,parent
	return a
end
local function arm(c,side,rot)
	local hand=c[side.."Hand"]
	local root=c.HumanoidRootPart
	local target=attachment(root,"Prep"..side.."Target",root.CFrame:ToObjectSpace(hand.CFrame))
	local grip=attachment(hand,"Prep"..side.."Grip",CFrame.identity)
	local shoulder=c[side.."UpperArm"][side.."Shoulder"]
	local elbow=c[side.."LowerArm"][side.."Elbow"]
	local wrist=hand[side.."Wrist"]
	return {hand=hand,forearm=c[side.."LowerArm"],target=target,grip=grip,rot=rot,sign=if side=="Right" then 1 else -1,
		shoulder=shoulder,elbow=elbow,wrist=wrist,
		upper=elbow.Attachment0.Position-shoulder.Attachment1.Position,
		lower=wrist.Attachment0.Position-elbow.Attachment1.Position}
end
-- Using the same point for the IK target and the prop weld keeps the food
-- against the square end of the arm regardless of the hidden hand's shape.
local function wristMount(limb,offset)
	return CFrame.new(limb.wrist.Attachment1.Position)*limb.rot:Inverse()*CFrame.new(offset)
end
local function supportOffset(limb,offset)
	local width=math.clamp(limb.forearm.Size.X/.812,.8,1.25)
	return offset+Vector3.yAxis*(width-1)*.34
end
local function apply(joint,parent,rotation,weight)
	local at=parent*joint.Attachment0.CFrame
	local delta=at.Rotation:Inverse()*rotation*joint.Attachment1.CFrame.Rotation
	previous[joint]=joint.Transform
	joint.Transform=joint.Transform:Lerp(delta,weight)
	return at*joint.Transform*joint.Attachment1.CFrame:Inverse()
end
local function childPose(parent,joint)
	return parent*joint.Attachment0.CFrame*joint.Transform*joint.Attachment1.CFrame:Inverse()
end
-- Solve the elbow triangle in root space. Only this arm's three kinematic joints
-- are layered over the current Animator result; limb lengths never change.
local function aim(a,pos,weight,curl)
	local rotation=CFrame.Angles(curl or 0,0,0)*a.rot
	a.target.CFrame=CFrame.new(pos)*rotation*CFrame.new(-a.wrist.Attachment1.Position)
	local c=a.hand.Parent
	local torso=childPose(childPose(CFrame.identity,c.LowerTorso.Root),c.UpperTorso.Waist)
	if weight<=0 then
		local upper=childPose(torso,a.shoulder)
		return childPose(childPose(upper,a.elbow),a.wrist)
	end
	local shoulder=(torso*a.shoulder.Attachment0.CFrame).Position
	local line=pos-shoulder
	local direction=line.Unit
	local u,v=a.upper.Magnitude,a.lower.Magnitude
	local d=math.clamp(line.Magnitude,math.abs(u-v)+.001,u+v-.001)
	local along=(u*u-v*v+d*d)/(2*d)
	local pole=Vector3.new(a.sign,if a.sign==1 then .68 else .42,1.1)
	local bend=(pole-direction*pole:Dot(direction)).Unit
	local upper=direction*along+bend*math.sqrt(math.max(0,u*u-along*along))
	local lower=direction*d-upper
	local up=apply(a.shoulder,torso,CFrame.fromRotationBetweenVectors(a.upper,upper),weight)
	local fore=apply(a.elbow,up,CFrame.fromRotationBetweenVectors(a.lower,lower),weight)
	return apply(a.wrist,fore,rotation,weight)
end
local function raiseArm(a,fraction,restWeight)
	local side=a.sign
	local low=cfg.Lowered*Vector3.new(side,1,1)
	local wide=Vector3.new(side*2.2,.20,-.12)
	local high=Vector3.new(cfg.Clear.X*side,cfg.Clear.Y,cfg.Clear.Z)
	local pos=low:Lerp(wide,smooth(fraction*1.7)):Lerp(high,smooth((fraction-.46)/.54))
	aim(a,pos,math.max(restWeight or 0,smooth(fraction*3.5)),-1.15*(1-smooth(fraction)))
end
local function object(actor,source,name)
	local clone=source:Clone()
	clone.Name=name
	local pivot=clone:GetPivot()
	local main=if source==meatPacket then clone.PrimaryPart else clone:FindFirstChild("Porcelain") or clone:FindFirstChildWhichIsA("BasePart")
	for _,part in clone:GetChildren() do
		part.Anchored,part.Massless,part.CanCollide,part.CanTouch,part.CanQuery=false,true,false,false,false
		if source~=meatPacket then part.Transparency=0 end
		if part~=main then
			local joint=Instance.new("Weld")
			joint.C0=main.CFrame:ToObjectSpace(part.CFrame)
			joint.Part0,joint.Part1,joint.Parent=main,part,part
		end
	end
	local socket=attachment(main,"PrepSocket",main.CFrame:ToObjectSpace(pivot))
	local joint=Instance.new("Weld")
	joint.Name="PrepGrip"
	joint.C1=socket.CFrame
	joint.Part1=main
	joint.Parent=main
	return {model=clone,joint=joint,socket=socket,actor=actor}
end
local function grip(obj,armData,offset)
	if obj.joint.Part0~=armData.hand then
		local mount=armData.grip
		mount.CFrame=wristMount(armData,offset)
		obj.joint.Part0=nil
		obj.joint.C0=mount.CFrame
		obj.joint.Part0=armData.hand
		obj.model.Parent=obj.actor.props
	end
end
local function deposit(obj,bowl,offset,t)
	if obj.seated then return end
	if obj.joint.Part0~=bowl.socket.Parent then
		-- Detach from the anchored jaws before mounting on the held bowl.
		obj.origin=CFrame.new(offset+Vector3.yAxis*.39)
		obj.joint.Part0=nil
		obj.joint.Part0=bowl.socket.Parent
		obj.model.Parent=obj.actor.props
	end
	local u=math.min(t,1)
	local slide=obj.origin:Lerp(CFrame.new(offset),smooth(u))
	local y=obj.origin.Y+(offset.Y-obj.origin.Y)*u*u
	obj.joint.C0=bowl.socket.CFrame*(slide+Vector3.yAxis*(y-slide.Y))
	obj.seated=t>=1
end
local function create(c,edge,start)
	if not c:FindFirstChild("HumanoidRootPart") or not cfg.hasRig(c) then return end
	if not c:GetAttribute("BowlSource") or not c:GetAttribute("TongState") or not edge:FindFirstChild("Mangkuk") then return end
	for key in cfg.Ingredients do
		if not edge:FindFirstChild(key) or not edge[key]:FindFirstChildWhichIsA("BasePart") then return end
	end
	local props=Instance.new("Model")
	props.Name="BowlInHands"
	-- Keep props outside the character so the first-person camera won't hide the food.
	props.Parent=workspace
	local work=edge:GetAttribute("WorkFrame")
	local a={c=c,props=props,root=c.HumanoidRootPart,start=start,items={},work=work}
	local stand=work+Vector3.yAxis*(a.root.Position.Y-work.Y)
	a.source=stand:PointToObjectSpace(c:GetAttribute("BowlSource"))
	a.pickup=Vector3.new(-.38,.86,-1.67)
	a.holdPoint=work:PointToObjectSpace(stand*cfg.Hold)
	if game:GetService("HttpService"):JSONDecode(c:GetAttribute("TongState")).phase~="READY" then
		a.tongs=Tongs.new(toolTemplate,props,work)
	end
	a.left=arm(c,"Left",cfg.LeftRotation)
	a.right=arm(c,"Right",cfg.RightRotation)
	a.support=supportOffset(a.left,cfg.LeftSupport)
	a.items[0]=object(a,edge.Mangkuk,"Mangkuk1")
	actors[c]=a
	return a
end
local function dispose(a)
	if a.meat then carriers[a.c]=nil else actors[a.c]=nil end
	for _,limb in {a.left,a.right} do
		limb.target:Destroy()
		limb.grip:Destroy()
	end
	for _,v in a.items do v.model:Destroy() end
	a.props:Destroy()
end

local function assemble(a,state)
	local counts={}
	local n=0
	local function ensure(key)
		n+=1
		counts[key]=(counts[key] or 0)+1
		local obj=a.items[n]
		if obj and obj.key~=key then obj.model:Destroy() obj=nil end
		if not obj then
			obj=object(a,templates[key],key..counts[key])
			obj.key=key
			a.items[n]=obj
		end
		local seat=cfg.Ingredients[key].seat(counts[key])
		if key~="Urat" and key~="Soun" and n==1 then seat=Vector3.new(0,.04,0) end
		return obj,seat
	end
	for key in state.contents:gmatch("[^,]+") do
		local obj,seat=ensure(key)
		deposit(obj,a.items[0],seat,1)
	end
	a.current,a.seat=nil,nil
	if state.key then a.current,a.seat=ensure(state.key) end
	for i,obj in a.items do
		if i>n then obj.model:Destroy() a.items[i]=nil end
	end
end

-- A released bowl stays level on its support; never anchor an avatar's assembly.
local function onTray(a,pose)
	local bowl=a.items[0]
	if not a.trayMount then
		local mount=Instance.new("Part")
		mount.Name="TraySocket"
		mount.Anchored,mount.CanCollide,mount.CanTouch,mount.CanQuery=true,false,false,false
		mount.Size=Vector3.one*.05
		mount.Transparency=1
		mount.CFrame=pose
		mount.Parent=a.props
		a.trayMount=mount
	end
	a.trayMount.CFrame=pose
	if bowl.joint.Part0~=a.trayMount then
		bowl.joint.Part0=nil
		bowl.joint.C0=CFrame.identity
		bowl.joint.Part0=a.trayMount
		bowl.model.Parent=a.props
	end
end

local function trayOffset(t)
	local pull=smooth(t/pickup.Reach)
	local push=smooth((t-pickup.Push)/(pickup.Delivered-pickup.Push))
	return pickup.Slide*(pull-push)
end

local function presentBowl(a,t)
	local seat=stock:GetAttribute("PickupSeat")
	local root=a.root.CFrame
	local contact=root:PointToObjectSpace((seat+pickup.Slide).Position)
	local above=Vector3.new(contact.X,math.max(contact.Y+.48,cfg.Hold.Y),contact.Z+.19)
	local reach=smooth(t/pickup.Reach)
	local down=smooth((t-pickup.Reach)/(pickup.SetDown-pickup.Reach))
	local draw=smooth((t-pickup.SetDown)/.37)
	local pos=arc(cfg.Hold,above,reach,.09):Lerp(contact,down)
	-- Move the palm behind the rim before the bowl touches the steel counter.
	local palm=pos-a.support+Vector3.new(0,.42,.47)*down
	palm=palm:Lerp(Vector3.new(-1.32,.98,-.47),draw)
	aim(a.left,palm,1-smooth((t-pickup.SetDown-.29)/.51))
	raiseArm(a.right,0,a.steady)
	if t<pickup.Reach then
		grip(a.items[0],a.left,a.support)
	elseif t<pickup.SetDown then
		onTray(a,root*CFrame.new(pos))
	else
		onTray(a,seat+trayOffset(t))
	end
end

local movingTray,served
local function updatePickup()
	local start=stock:GetAttribute("TrayStart")
	local now=workspace:GetServerTimeNow()
	if start or movingTray then
		local tray=workspace
		for _,name in {"Map","Interior","CashierFurniture","Counter_Cashier","Tray_Pickup"} do
			tray=tray:FindFirstChild(name)
			if not tray then break end
		end
		if tray then
			local offset=if start then trayOffset(now-start) else Vector3.zero
			tray:PivotTo(stock:GetAttribute("PickupTray")+offset)
		end
		movingTray=start
	end
	local raw=stock:GetAttribute("PickupDish")
	if served and served.raw~=raw then
		served.props:Destroy()
		served=nil
	end
	if not raw then return end
	if not served then
		-- The completed dish belongs to the tray, even if its cook has left.
		for _,a in actors do if a.handoff then return end end
		local dish=game:GetService("HttpService"):JSONDecode(raw)
		local props=Instance.new("Model")
		props.Name="Pesanan_"..dish.id
		local a={items={},props=props,raw=raw,expires=dish.untilTime}
		a.items[0]=object(a,templates.Mangkuk,"Mangkuk1")
		onTray(a,stock:GetAttribute("PickupSeat"))
		assemble(a,dish)
		Ladle.fillServedBowl(a)
		props.Parent=workspace
		served=a
	end
	if now>served.expires-.45 then
		local amount=smooth(1-(served.expires-now)/.45)
		for _,p in served.props:GetDescendants() do
			if p:IsA("BasePart") then p.LocalTransparencyModifier=amount end
			if p:IsA("ParticleEmitter") then p.Enabled=false end
		end
	end
end

local function update(a,elapsed)
	local raw=a.c:GetAttribute("TongState")
	if not raw then return end
	if a.raw~=raw then
		a.raw,a.state=raw,game:GetService("HttpService"):JSONDecode(raw)
		assemble(a,a.state)
	end
	local state=a.state
	a.handoff=a.c:GetAttribute("HandoffStart")
	local handing=a.handoff and workspace:GetServerTimeNow()-a.handoff
	local soup=a.c:GetAttribute("BrothState")
	if soup~=a.brothRaw then
		a.brothRaw=soup
		a.broth=if soup then game:GetService("HttpService"):JSONDecode(soup) else nil
	end
	local timeInPhase=math.max(0,workspace:GetServerTimeNow()-state.time)
	local l,r=a.left,a.right
	local bowl=a.items[0]
	local grab=cfg.Reach
	local pass=grab+cfg.Transfer
	local hold=cfg.Hold
	-- Stabilize the shoulders against idle torso twists only during the reach.
	-- PreAnimation restores the Animator's original transforms on the next frame.
	local steady=if state.phase=="READY" then 0 elseif state.phase=="FINISH" then 1-smooth(timeInPhase/cfg.Finish) else smooth(elapsed/cfg.Raise)
	if handing then
		steady=smooth(math.min(handing/.32,(pickup.Duration-handing)/.37))
	elseif a.broth then
		local t=workspace:GetServerTimeNow()-a.broth.time
		steady=if a.broth.phase=="CLOSED" then smooth(t/broth.Focus)
			elseif a.broth.phase=="CLOSING" then smooth((broth.Close-t)/broth.Focus) else 1
	end
	a.steady=steady
	if steady>0 then
		for _,joint in {a.c.LowerTorso.Root,a.c.UpperTorso.Waist} do
			previous[joint]=joint.Transform
			joint.Transform=joint.Transform:Lerp(CFrame.identity,steady)
		end
	end
	if a.tongs and state.phase=="BOWL" then a.tongs:update(state,timeInPhase,a.holdPoint) end
	if elapsed<cfg.Raise then
		raiseArm(l,elapsed/cfg.Raise)
		raiseArm(r,elapsed/cfg.Raise)
		return
	end
	if elapsed<cfg.BowlEnd then
		local t=elapsed-cfg.Raise
		local progress=smooth(t/grab)
		local handoff=smooth((t-pass)/cfg.Handoff)
		local transfer=smooth((t-grab)/cfg.Transfer)
		local settle=smooth((t-pass-cfg.Handoff)/cfg.Settle)
		local left=cfg.Pass-a.support
		local clear=Vector3.new(-cfg.Clear.X,cfg.Clear.Y,cfg.Clear.Z)
		-- Wait beside the bowl until the rim clears the supporting palm.
		local waiting=arc(clear,cfg.Waiting,progress,.12)
		local under=smooth(((t-grab)/cfg.Transfer-.36)/.64)
		aim(l,waiting:Lerp(left,under):Lerp(hold-a.support,settle),1)
		local pickup=a.pickup-cfg.RightRim
		local right=arc(cfg.Clear,pickup,progress,.38)
		if t>=grab then
			grip(bowl,if t<pass then r else l,if t<pass then cfg.RightRim else a.support)
			if t<pass then
				local offset=cfg.RightRim+(a.source-a.pickup)*(1-smooth((t-grab)/.28))
				bowl.joint.C0=wristMount(r,offset)
			end
			right=arc(pickup,cfg.Pass-cfg.RightRim,transfer,.24)
		end
		if t<pass+cfg.Handoff then
			aim(r,arc(right,cfg.Clear,handoff,.12),1)
		else
			raiseArm(r,1-settle,1)
		end
		return
	end
	if handing then
		presentBowl(a,handing)
		return
	end
	grip(bowl,l,a.support)
	aim(l,hold-a.support,1)
	-- Keep the free hand on the staff side of the counter until the worker
	-- turns or steps away. No persistent override of walking or idle tracks.
	local delta=a.work:PointToObjectSpace(a.root.Position)
	local distance=Vector3.new(delta.X,0,delta.Z).Magnitude
	local facing=a.work.LookVector:Dot(a.root.CFrame.LookVector)
	local guard=smooth(1-distance/.65)*smooth((facing-.65)/.35)
	raiseArm(r,0,math.max(guard,if a.broth then steady else 0))
	if a.tongs then
		if state.phase=="READY" then
			a.tongs.model:Destroy()
			a.tongs=nil
		elseif state.phase~="BOWL" then
			a.tongs:update(state,timeInPhase,a.holdPoint,a.current,a.seat)
		end
	end
	if state.phase=="DROP" and timeInPhase>=cfg.Release then
		deposit(a.current,bowl,a.seat,(timeInPhase-cfg.Release)/cfg.Drop)
	elseif state.phase=="RETURN" and timeInPhase>=cfg.Grab and a.current.model.Parent then
		a.current.joint.Part0=nil
		a.current.model.Parent=nil
	end
end

-- Server-welded loads keep their existing positions and ownership. Only aim
-- the arms. Each target is the end of the visible forearm, in root space.
local function loadTargets(player,c)
	if player:GetAttribute("DeliveryPackage") then
		return Vector3.new(-1.39,.02,-1.45),Vector3.new(1.39,.02,-1.45)
	end
	local cleaning=player:GetAttribute("CustomerCarry")
	if cleaning=="DISH" then
		return nil,Vector3.new(.53,-.46,-1.36)
	elseif cleaning=="TRASH" then
		return nil,Vector3.new(1.10,.26,-1.34)
	end
	local model=c:FindFirstChild("WarungCarry")
	local bottom=model and model:GetAttribute("CarryBottom")
	if bottom then return nil,bottom+Vector3.new(.10,-.32,.16),model end
	return nil,nil,nil
end

-- Raw meat shares the R15 arm solver, but never the bowl's recipe or tong state.
local freezerRaw,freezerState
local function carryItems(player,c,now,grinder,shaping)
	local s=freezerState
	if s and s.user~=player.UserId then s=nil end
	local g=grinder and grinder.user==player.UserId and grinder
	local forming=shaping and shaping.user==player.UserId and shaping
	-- Use the count from the same snapshot as the pose while at the freezer.
	local count=(s and s.packs) or player:GetAttribute("WarungPacks") or 0
	local a=carriers[c]
	local left,right,load
	if forming then
		count=0
		local root=c:FindFirstChild("HumanoidRootPart")
		if not root then return end
		left=root.CFrame:PointToObjectSpace(forming.left)
		right=root.CFrame:PointToObjectSpace(forming.right)
	elseif g then
		count=grindCfg.inHand(g.s)
		local root=c:FindFirstChild("HumanoidRootPart")
		if not root then return end
		if g.left then left=root.CFrame:PointToObjectSpace(g.left) end
		if g.right then right=root.CFrame:PointToObjectSpace(g.right) end
		local mode=g.s.mode
		if left and (mode=="REACH" or mode=="HOLD" or mode=="SET") then
			left+=Vector3.new(-.32,-.26,.13)
		end
		if right and mode=="LIFT" then right+=Vector3.new(.10,-.51,.16) end
	elseif not s and count==0 and not c:GetAttribute("BowlStart") then
		left,right,load=loadTargets(player,c)
	end
	if not g and not s and count==0 and not left and not right then
		if a then dispose(a) end
		return
	end
	if not a then
		if not c:FindFirstChild("HumanoidRootPart") or not cfg.hasRig(c) then return end
		local props=Instance.new("Model")
		props.Name="BawaanWarung"
		props.Parent=workspace
		a={meat=true,props=props,root=c.HumanoidRootPart,c=c,items={},targets={},start=now,
			left=arm(c,"Left",cfg.LeftRotation),right=arm(c,"Right",cfg.RightRotation)}
		carriers[c]=a
	end
	a.freezer=s
	a.grinder=g
	a.shaping=forming
	a.load=load
	a.targets[1],a.targets[2]=left,right
	local elapsed=if s then now-s.time else 0
	a.steady=if not s then 0 elseif s.mode=="OPENING" then smooth(elapsed/.51)
		elseif s.mode=="CLOSING" then smooth((freezerCfg.Close-elapsed)/.48) else 1
	if forming then
		a.steady=if forming.s.mode=="PLACE" then smooth(forming.u)
			elseif forming.s.mode=="LIFT" then 1-smooth((forming.u-.57)/.43) else 1
	elseif g then
		a.steady=if g.s.mode=="FOCUS" then smooth(g.u)
			elseif g.s.mode=="LIFT" then 1-smooth((g.u-.56)/.44) else 1
	end
	for i,limb in {a.left,a.right} do
		local obj=a.items[i]
		if i>count then
			if obj then obj.model:Destroy() a.items[i]=nil end
			if a.targets[i] then
				local weight=smooth((now-a.start)/.22)
				if forming and i==1 then weight*=a.steady end
				if g and g.s.duration then
					local mode=g.s.mode
					weight=if mode=="SET" then 1 else smooth(g.u/.19)
					if mode=="PRESS" then
						-- Keep the square wrist on the cap through its return stroke.
						weight=smooth(g.u/.29)*(1-smooth((g.u-.83)/.17))
					elseif mode~="REACH" and mode~="LIFT" then
						weight*=1-smooth((g.u-.78)/.22)
					end
				end
				aim(limb,a.targets[i],weight)
			end
			continue
		end
		if not obj then
			obj=object(a,meatPacket,"Daging_"..i)
			a.items[i]=obj
		end
		local mirror=Vector3.new(limb.sign,1,1)
		local support=supportOffset(limb,freezerCfg.Support*mirror)
		local hold=freezerCfg.Hold*mirror
		local hand=hold-support
		local flight=s and (s.mode=="TAKING" or s.mode=="RETURNING") and i==s.hand
		local setting=g and ((i==2 and g.s.mode=="STOW") or (i==1 and g.s.mode=="PLACE"))
		local shelf,high
		local t=0
		if setting then
			local point=g.origin+(if i==2 then grindCfg.Spare else grindCfg.Deck)
			shelf=a.root.CFrame:ToObjectSpace(CFrame.new(point))
			hand=arc(hand,shelf.Position+Vector3.new(0,.15,.44),smooth(g.u/.83),.44)
			t=g.u
		elseif flight then
			-- Use the same path backwards for picking up a packet.
			t=math.clamp(if s.mode=="RETURNING" then elapsed/freezerCfg.Return else 1-elapsed/freezerCfg.Take,0,1)
			local origin=stock:GetAttribute("FreezerOrigin")
			shelf=a.root.CFrame:ToObjectSpace(freezerCfg.slotPose(origin,s.slot,s.layer))
			high=Vector3.new(shelf.X,math.max(hold.Y+.50,origin.Y+2.60-a.root.Position.Y),shelf.Z)
			local reach=smooth(t/.42)*(1-smooth((t-.46)/.50))
			local lift=smooth(t/.25)*(1-smooth((t-.55)/.41))
			-- Lead with the palm and keep the other hand clear even on cross-body reaches.
			local side=math.clamp((shelf.X-hold.X)*limb.sign,-.53,.7)*limb.sign
			hand+=Vector3.new(side*reach,(high.Y-hold.Y)*lift,-1.05*reach)
		end
		-- Blend the now-empty arm back into the avatar's current animation.
		local weight=1-smooth((t-.69)/.31)
		local palm=aim(limb,hand,weight)
		grip(obj,limb,support)
		local gripPose=wristMount(limb,support)
		if setting then
			local held=palm*gripPose
			local span=smooth((g.u-.28)/.56)
			local pos=arc(held.Position,shelf.Position,span,.32)
			gripPose=palm:ToObjectSpace(CFrame.new(pos)*held.Rotation:Lerp(shelf.Rotation,span))
		elseif flight then
			-- Follow the solved hand until release, then settle into the exact shelf pose.
			local held=palm*gripPose
			local span=smooth((t-.35)/.275)
			local pos=if t<.625 then arc(held.Position,high,span,.15)
				else high:Lerp(shelf.Position,smooth((t-.625)/.375))
			local pose=CFrame.new(pos)*held.Rotation:Lerp(shelf.Rotation,span)
			gripPose=palm:ToObjectSpace(pose)
		end
		obj.joint.C0=gripPose
	end
end

RunService.PreSimulation:Connect(function()
	local now=workspace:GetServerTimeNow()
	local grinder=grinderView.update(stock,now)
	local shaping=shapeView.update(stock,now)
	local raw=stock:GetAttribute("FreezerState")
	if raw~=freezerRaw then
		freezerRaw=raw
		freezerState=if raw then game:GetService("HttpService"):JSONDecode(raw) else nil
	end
	for c,a in carriers do
		if not c:IsDescendantOf(workspace) or not a.root.Parent or not cfg.hasRig(c)
			or a.left.hand.Parent~=c or a.right.hand.Parent~=c or a.left.forearm.Parent~=c or a.right.forearm.Parent~=c
			or not Players:GetPlayerFromCharacter(c) then dispose(a) end
	end
	for c,a in actors do
		if not c:IsDescendantOf(workspace) or c:GetAttribute("BowlStart")~=a.start
			or not a.root.Parent or not a.left.hand.Parent or not a.right.hand.Parent or not cfg.hasRig(c) then dispose(a) end
	end
	for _,player in Players:GetPlayers() do
		local c=player.Character
		local start=c and c:GetAttribute("BowlStart")
		if c and c:IsDescendantOf(workspace) then carryItems(player,c,now,grinder,shaping) end
		if not start or not c:IsDescendantOf(workspace) then continue end
		local a=actors[c]
		if not a then a=create(c,templates,start) end
		if a then update(a,workspace:GetServerTimeNow()-start) end
	end
	Ladle.render(actors)
	updatePickup()
end)

-- Only the cook sees the counter close-up. Restore the exact previous camera
-- on a cancel, respawn or normal finish, and leave other scripted views alone.
local shot
local function restoreView()
	if not shot then return end
	local camera=shot.camera
	if camera.Parent then
		if camera.CameraType==Enum.CameraType.Scriptable then
			camera.CFrame,camera.Focus,camera.FieldOfView=shot.pose,shot.focus,shot.fov
			camera.CameraType=shot.kind
		elseif shot.applied and math.abs(camera.FieldOfView-shot.applied)<.01 then
			camera.FieldOfView=shot.fov
		end
	end
	shot=nil
end
RunService:BindToRenderStep("WarungServingView",Enum.RenderPriority.Camera.Value+2,function()
	local c=Players.LocalPlayer.Character
	local a=actors[c] or carriers[c]
	local camera=workspace.CurrentCamera
	local elapsed=a and workspace:GetServerTimeNow()-a.start
	local serving=a and (a.freezer or a.grinder or a.shaping or (a.state and (a.state.phase~="READY" or a.broth or a.handoff)))
	if shot and (shot.actor~=a or shot.camera~=camera or not serving) then restoreView() end
	if not camera or not serving or elapsed<0 then return end
	if not shot then
		if camera.CameraType~=Enum.CameraType.Custom then return end
		shot={actor=a,camera=camera,pose=camera.CFrame,focus=camera.Focus,fov=camera.FieldOfView,kind=camera.CameraType}
		shot.body={}
		for _,part in a.c:GetDescendants() do
			local showRight=a.meat and part.Name=="RightLowerArm"
			if (part:IsA("BasePart") or part:IsA("Decal")) and not showRight and part.Name~="LeftLowerArm" then
				table.insert(shot.body,part)
			end
		end
		if a.broth then
			local kitchen=workspace.Map.Interior:FindFirstChild("KitchenEquipment")
			local hood=kitchen and kitchen:FindFirstChild("Hood_Extraction")
			if hood then
				for _,part in hood:GetDescendants() do
					if part:IsA("BasePart") then table.insert(shot.body,part) end
				end
			end
		end
		camera.CameraType=Enum.CameraType.Scriptable
	end
	if camera.CameraType~=Enum.CameraType.Scriptable then restoreView() return end
	local size=camera.ViewportSize
	local aspect=math.max(.42,size.X/math.max(size.Y,1))
	local centre=templates:GetAttribute("DisplayCentre")+Vector3.new(0,-.69,0)
	local eye=centre+Vector3.new(0,2.39,-8.65)
	local fov=math.deg(2*math.atan(math.max(6.65,14.6/aspect)/(2*(eye-centre).Magnitude)))
	if a.shaping then
		centre,eye,fov=shapeView.camera(a.shaping,aspect)
	elseif a.grinder then
		centre,eye,fov=grinderView.camera(a.grinder,aspect)
	elseif a.freezer then
		centre=stock:GetAttribute("FreezerOrigin")+Vector3.new(.14,1.15,0)
		eye=centre+Vector3.new(2.15,7.94,0)
		fov=math.deg(2*math.atan(math.max(6.95,10.7/aspect)/(2*(eye-centre).Magnitude)))
	elseif a.handoff then
		centre=stock:GetAttribute("PickupSeat").Position+Vector3.new(0,.24,-1.45)
		eye=centre+Vector3.new(2.75,3.55,-4.05)
		fov=math.deg(2*math.atan(math.max(4.35,5.9/aspect)/(2*(eye-centre).Magnitude)))
	elseif a.broth then
		centre=templates.Parent:GetAttribute("BrothOrigin")+Vector3.new(.16,-.08,.48)
		eye=centre+Vector3.new(0,5.78,.46)
		fov=math.deg(2*math.atan(math.max(7.55,5.4/aspect)/(2*(eye-centre).Magnitude)))
	end
	local blend=a.steady
	camera.CFrame=shot.pose:Lerp(CFrame.lookAt(eye,centre),blend)
	camera.Focus=shot.focus:Lerp(CFrame.new(centre),blend)
	camera.FieldOfView=shot.fov+(fov-shot.fov)*blend
	shot.applied=camera.FieldOfView
end)
script.Destroying:Connect(restoreView)

-- Roblox's default first-person transparency hides the real arms. Only override
-- the two animated limbs, and hand control back to the camera after the action.
local shown={}
RunService:BindToRenderStep("WarungRestoreVisibility",Enum.RenderPriority.Camera.Value-1,function()
	for part,alpha in shown do
		if part.Parent then part.LocalTransparencyModifier=alpha end
		shown[part]=nil
	end
end)
RunService:BindToRenderStep("WarungBowlVisibility",Enum.RenderPriority.Camera.Value+1,function()
	local c=Players.LocalPlayer.Character
	local a=c and (actors[c] or carriers[c])
	local camera=workspace.CurrentCamera
	local view=a and camera and (shot or (camera.Focus.Position-camera.CFrame.Position).Magnitude<1)
	if not view then return end
	if shot and shot.actor==a then
		for _,part in shot.body do
			if part.Parent then
				shown[part]=part.LocalTransparencyModifier
				part.LocalTransparencyModifier=math.max(shown[part],a.steady)
			end
		end
	end
	if a.load and a.load.Parent then
		for _,part in a.load:GetDescendants() do
			if part:IsA("BasePart") then
				shown[part]=part.LocalTransparencyModifier
				part.LocalTransparencyModifier=0
			end
		end
	end
	for i,side in {"Left","Right"} do
		if a.meat and not a.items[i] and not a.targets[i] then
			if a.grinder and shot and shot.actor==a then
				local armPart=c:FindFirstChild(side.."LowerArm")
				if armPart then
					shown[armPart]=armPart.LocalTransparencyModifier
					armPart.LocalTransparencyModifier=a.steady
				end
			end
			continue
		end
		if shot or side=="Right" and a.state and a.state.phase=="READY" then continue end
		for _,suffix in {"UpperArm","LowerArm"} do
			local part=c:FindFirstChild(side..suffix)
			if part then
				shown[part]=part.LocalTransparencyModifier
				part.LocalTransparencyModifier=0
			end
		end
	end
end)
