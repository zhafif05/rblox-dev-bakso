-- Shared template for both the shelf and the avatar. The optional Blender
-- model is oriented with the cut surfaces up and the long axis along X.
local function packetFromModel(source)
	-- A ModuleScript is cached after its first require; don't cache an
	-- incomplete packet if the package children are still replicating.
	for _,name in {"Sapi","Vakum","Urat","Serabut","Segel","Kilau"} do
		local node=source:WaitForChild(name.."_Node",5)
		if not node or not node:WaitForChild(name,5) then return end
	end
	local m=Instance.new("Model")
	m.Name="DagingSapi"
	local centre=Instance.new("Part")
	centre.Name="PusatKemasan"
	centre.Size=Vector3.one*.025
	centre.Anchored,centre.CanCollide,centre.CanTouch,centre.CanQuery=true,false,false,false
	centre.Transparency=1
	centre.CFrame=CFrame.identity
	local pivot=source:GetPivot()
	local pieces=0
	for _,part in source:GetDescendants() do
		if not part:IsA("MeshPart") then continue end
		local copy=part:Clone()
		for _,child in copy:GetChildren() do
			if not child:IsA("SurfaceAppearance") then child:Destroy() end
		end
		copy.CFrame=pivot:ToObjectSpace(part.CFrame)
		copy.Anchored,copy.CanCollide,copy.CanTouch,copy.CanQuery=true,false,false,false
		copy.Parent=m
		pieces+=1
	end
	if pieces~=6 then m:Destroy() centre:Destroy() return end
	local _,size=m:GetBoundingBox()
	local ratio=math.min(1.25/size.X,.29/size.Y,1.02/size.Z)
	m:PivotTo(CFrame.identity)
	m:ScaleTo(ratio)
	centre.Parent=m
	m.PrimaryPart=centre
	return m
end

local asset=script.Parent:WaitForChild("DagingSapi_R2",5)
if asset and asset:IsA("Model") then
	local pack=packetFromModel(asset)
	if pack then return pack end
end

-- Fallback for places without the approved mesh.
local model=Instance.new("Model")
model.Name="DagingSapi"
local rgb=Color3.fromRGB
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local function shape(name,size,cf,color,alpha)
	local p=Instance.new("Part")
	p.Name,p.Size,p.CFrame,p.Color=name,size,cf,color
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
	p.Material=Enum.Material.SmoothPlastic
	p.Transparency=alpha or 0
	p.CastShadow=not alpha
	p.Parent=model
	return p
end
local film=rgb(223,243,249)
local fat=rgb(245,204,171)
local meat={rgb(157,48,51),rgb(185,62,58),rgb(139,39,50),rgb(168,47,55)}
local base=shape("Plastik",V(1.12,.29,.91),C(),film,.78)
model.PrimaryPart=base
for i=1,4 do
	local side=if i%2==1 then -1 else 1
	local x=side*.267
	local z=if i<=2 then -.209 else .209
	local pose=C(x,0,z)*R(0,({-.08,.06,.03,-.09})[i],0)
	local height=.201+.006*i
	shape("Daging",V(.436,height,.359),pose,meat[i])
	shape("Tepi",V(.35,height-.009,.39),pose*C(-.014,0,0)*R(0,.095*side,0),meat[i])
	shape("Lemak",V(.059,height,.303),pose*C(side*.226,0,.006)*R(0,.09*side,0),fat)
	shape("Serat",V(.215,.012,.018),pose*C(-.041,height*.5,.016)*R(0,.56*i,0),rgb(229,156,138))
	shape("Serat",V(.119,.011,.013),pose*C(.038,height*.5,-.04)*R(0,-.71*i,0),rgb(240,178,155))
end
for _,sign in {-1,1} do
	shape("Segel",V(.099,.032,.92),C(.589*sign,.006,0),film,.42)
	shape("Lipatan",V(.019,.032,.91),C(.619*sign,.01,0),film,.25)
	shape("Kilau",V(.42,.012,.026),C(.24*sign,.15,.316*sign)*R(0,.27,0),film,.31)
end
shape("Label",V(.247,.016,.216),C(.395,.154,-.293),rgb(254,240,210))
shape("Garis",V(.245,.01,.046),C(.395,.166,-.366),rgb(166,40,38))
for i=1,4 do
	shape("Kode",V(.02,.01,.058),C(.312+i*.034,.166,-.264),rgb(71,50,42))
end
return model
