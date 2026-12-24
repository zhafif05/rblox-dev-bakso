-- Relative to the centre of the steel worktop, facing -Z from the apron side.
local V,C=Vector3.new,CFrame.new
local cfg={
	Stand=V(0,0,2.87), Bowl=V(.99,.22,1.16), Tray=V(-.94,.108,1.08),
	Roll=V(0,1.12,1.79), Carry=V(.58,.83,-1.34),
	Turns=4, Diameter=.297,
	-- Timing of the 30 fps Blender clip, with pauses for player input.
	Duration={PLACE=.74,SCOOP=64/30,TURN=91/120,DROP=93/30,LIFT=.82},
}

function cfg.slot(i,total)
	local row=math.floor((i-1)/4)
	local z=(row-(math.ceil(total/4)-1)/2)*.319
	return C(((i-1)%4-1.5)*.418,.087,z)*CFrame.Angles(0,i*2.4,0)
end

local templates={}
function cfg.prop(name)
	local source=templates[name]
	if not source then
		local folder=script.Parent:WaitForChild("Pentol_R1")
		source=folder:WaitForChild(name.."_Node"):WaitForChild(name)
		templates[name]=source
	end
	local p=source:Clone()
	for _,child in p:GetChildren() do
		if not child:IsA("SurfaceAppearance") then child:Destroy() end
	end
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
	p.Size=if name=="Nampan" then V(2.09,.216,1.51) else Vector3.one*cfg.Diameter
	return p
end

function cfg.add(tray,i,total)
	local p=cfg.prop("Bulat")
	p.Name="Pentol_"..i
	p.CFrame=tray:GetPivot()*cfg.slot(i,total)
	p.Parent=tray
end

function cfg.tray(at,count,total)
	local tray=Instance.new("Model")
	tray.Name="NampanPentol"
	local base=cfg.prop("Nampan")
	base.CFrame=at
	base.Parent=tray
	tray.PrimaryPart=base
	for i=1,count do cfg.add(tray,i,total) end
	return tray
end

return cfg
