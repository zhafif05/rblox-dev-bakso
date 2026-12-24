-- References only. Leave the original food, trays and bowl rack in the case.
local cfg=require(game.ReplicatedStorage.Warung.BowlConfig)
local Edge={}
Edge.__index=Edge

function Edge.new(counter,pools)
	local centre=counter.DisplayCase_Bakso:GetBoundingBox().Position
	local top=counter["Counter_Cashier [Brushed stainless]"]
	local stand=centre+cfg.Stand
	local frame=CFrame.new(stand.X,top.Position.Y+top.Size.Y/2,stand.Z)*CFrame.Angles(0,math.pi,0)
	local templates=Instance.new("Folder")
	templates.Name="BowlTemplates"
	templates:SetAttribute("WorkFrame",frame)
	templates:SetAttribute("DisplayCentre",centre)
	local tongs=counter.Capit_Saji_01
	local tool=tongs:Clone()
	local toolCentre=tongs:GetBoundingBox()
	tool:SetAttribute("Centre",toolCentre)
	tool.Parent=templates
	local self=setmetatable({frame=frame,pools=pools,templates=templates,tongs=tongs},Edge)
	local function template(key,source,scale)
		local copy=source:Clone()
		copy.Name=key
		copy:ScaleTo(scale)
		if key=="Mangkuk" and copy:FindFirstChild("Chilli red") then copy["Chilli red"]:Destroy() end
		copy.Parent=templates
	end
	template("Mangkuk",pools.Mangkuk.Unit_30,cfg.BowlScale)
	for key,profile in cfg.Ingredients do
		local source=if key=="Garnish" then pools.Garnish.Isi_DaunBawang else pools[key].Unit_01
		template(key,source,profile.scale)
		local cf,size=counter[profile.tray]:GetBoundingBox()
		local point=cf.Position+Vector3.yAxis*.19
		if key=="Garnish" then
			point=(point+counter.Wadah_BawangGoreng:GetBoundingBox().Position)*.5
			size=Vector3.new(2.1,size.Y,size.Z)
		end
		templates:SetAttribute(key,point)
		templates:SetAttribute(key.."Width",size.X)
	end
	return self
end

-- DisplayVisuals shows the first `ready` units, so this is exactly the unit
-- that disappears on the next server debit, even after a refill.
function Edge:source(key,ready)
	if ready<1 then return nil end
	local pool=self.pools[key]
	local unit=if key=="Garnish" then pool.Isi_DaunBawang else pool:FindFirstChild(string.format("Unit_%02d",ready))
	return unit and unit:GetPivot().Position
end

function Edge:useTongs(inUse)
	for _,part in self.tongs:GetChildren() do
		if part:IsA("BasePart") then part.Transparency=if inUse then 1 else 0 end
	end
end

return Edge
