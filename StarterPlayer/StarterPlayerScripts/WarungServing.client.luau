-- Buttons project onto the original shelves. Only a click/tap is a command;
-- hovering, moving the camera or waiting never selects another portion.
local player=game.Players.LocalPlayer
local shared=game.ReplicatedStorage:WaitForChild("Warung")
local cfg=require(shared:WaitForChild("BowlConfig"))
local recipe=require(shared:WaitForChild("RecipeConfig"))
local stock=shared:WaitForChild("Stock")
local points=stock:WaitForChild("BowlTemplates")
local remote=stock:WaitForChild("ServingAction")
local broth=require(shared:WaitForChild("BrothConfig"))
local brothRemote=stock:WaitForChild("BrothAction")
local gui=Instance.new("ScreenGui")
gui.Name="WarungServing"
gui.ResetOnSpawn=false
gui.ScreenInsets=Enum.ScreenInsets.None
gui.DisplayOrder=4
gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")

local dark=Color3.fromRGB(34,29,27)
local cream=Color3.fromRGB(255,245,218)
local gold=Color3.fromRGB(255,197,94)
local green=Color3.fromRGB(151,226,173)
local muted=Color3.fromRGB(188,176,163)
local state,raw,start,brothRaw,session
local counts={}
local function box(class,parent,w,h)
	local b=Instance.new(class)
	b.AnchorPoint=Vector2.new(.5,.5)
	b.Size=UDim2.fromOffset(w,h)
	b.BackgroundColor3=dark
	b.BackgroundTransparency=.06
	b.BorderSizePixel=0
	b.TextColor3=cream
	b.Font=Enum.Font.GothamMedium
	b.TextSize=14
	b.Text=""
	b.Parent=parent
	local corner=Instance.new("UICorner")
	corner.CornerRadius=UDim.new(0,9)
	corner.Parent=b
	return b
end
local function button(command,atPot)
	local b=box("TextButton",gui,122,40)
	b.Name=command
	b.Activated:Connect(function()
		if not gui.Enabled or not b.Visible or not b.Active then return end
		if atPot and session then
			brothRemote:FireServer(session.revision,command)
		elseif not atPot and state and not session then
			remote:FireServer(start,state.revision,command)
		end
	end)
	return b
end
local function target(command,atPot)
	local b=button(command,atPot)
	b.AutoButtonColor=false
	b.BackgroundColor3=gold
	b.BackgroundTransparency=1
	local chip=box("TextLabel",b,95,24)
	chip.Position=UDim2.fromScale(.5,.90)
	chip.TextSize=13
	local stroke=Instance.new("UIStroke")
	stroke.Color=gold
	stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	stroke.Transparency=.85
	stroke.Parent=b
	b.MouseEnter:Connect(function()
		if b.Active then b.BackgroundTransparency=.87 stroke.Transparency=.1 end
	end)
	b.MouseLeave:Connect(function() b.BackgroundTransparency=1 stroke.Transparency=.85 end)
	return {box=b,chip=chip,stroke=stroke}
end
local bins={}
for key in cfg.Ingredients do bins[key]=target(key) end
local bowl=target("Drop")
bowl.chip.Text="Masukkan"
bowl.chip.BackgroundColor3=green
bowl.chip.TextColor3=dark
bowl.chip.Position=UDim2.fromScale(.5,1.08)
local cancel=button("Cancel")
cancel.Text="Batal"
local undo=button("Return")
undo.Text="Kembalikan"
local done=button("Finish")
done.Text="Selesai"
done.BackgroundColor3=green
done.TextColor3=dark
local header=box("TextLabel",gui,376,54)
local hint=box("TextLabel",header,360,20)
hint.BackgroundTransparency=1
hint.Position=UDim2.fromScale(.5,.73)
hint.TextColor3=gold
hint.TextSize=13
local order=box("TextLabel",header,360,22)
order.BackgroundTransparency=1
order.Position=UDim2.fromScale(.5,.29)
order.Font=Enum.Font.GothamBold

local function position(camera,entry,point,width,height)
	local pos,onScreen=camera:WorldToViewportPoint(point)
	local edge=camera:WorldToViewportPoint(point+Vector3.xAxis*width)
	local pixels=math.abs(edge.X-pos.X)
	local w,h=math.max(36,pixels),math.max(32,pixels*height/width)
	entry.box.Position=UDim2.fromOffset(pos.X,pos.Y)
	entry.box.Size=UDim2.fromOffset(w,h)
	entry.chip.Size=UDim2.fromOffset(math.clamp(w-3,42,136),if w<90 then 20 else 24)
	entry.chip.TextSize=if w<80 then 10 else 13
	entry.box.Visible=onScreen
	return w
end

local potTargets={
	lid=target("Open",true), ladle=target("Scoop",true),
	surface=target("Scoop",true), pour=target("Pour",true), close=target("Close",true),
}
local leave=button("Close",true)
local instructions={
	CLOSED="Pilih tutup panci", OPENING="Membuka panci", OPEN="Pilih entong untuk menyendok",
	SCOOPING="Mengambil kuah", FULL="Pilih mangkuk untuk menuang",
	POURING="Menuang kuah", POURED="Kuah sudah masuk • tutup panci", CLOSING="Menutup panci",
}
local function showPot(camera,c)
	local mode=session.phase
	local origin=stock:GetAttribute("BrothOrigin")
	local size=camera.ViewportSize
	for _,entry in bins do entry.box.Visible=false end
	bowl.box.Visible,cancel.Visible,undo.Visible,done.Visible=false,false,false,false
	if mode~="CLOSED" then potTargets.lid.box.Visible=false end
	if mode~="OPEN" then
		potTargets.ladle.box.Visible=false
		potTargets.surface.box.Visible=false
	end
	if mode~="FULL" then potTargets.pour.box.Visible=false end
	if mode~="POURED" then potTargets.close.box.Visible=false end
	leave.Visible=mode=="CLOSED" or mode=="OPEN" or mode=="FULL" or mode=="POURED"
	leave.Text=if mode=="CLOSED" then "Kembali" else "Tutup panci"
	leave.Position=if size.Y<520 then UDim2.new(1,-90,1,-34) else UDim2.new(.5,0,1,-34)
	header.Position=UDim2.new(.5,0,0,if size.X<740 and size.Y>500 then 84 else 40)
	header.Size=UDim2.fromOffset(math.min(300,size.X-16),52)
	order.TextSize=14
	order.Text=`Panci kuah   •   Tiket #{player:GetAttribute("WarungTicket") or ""}`
	hint.Text=instructions[mode]
	local function mark(entry,world,w,h,label)
		position(camera,entry,world,w,h)
		entry.stroke.Transparency=if label then .23 else 1
		entry.chip.Visible=label~=nil
		if not label then return end
		entry.chip.Size=UDim2.fromOffset(96,25)
		entry.chip.TextSize=13
		entry.chip.Text=label
		entry.chip.TextColor3=if mode=="FULL" then green else gold
		entry.chip.Position=UDim2.new(.5,0,1,5)
	end
	if mode=="CLOSED" then
		if workspace:GetServerTimeNow()-session.time>=broth.Focus then
			mark(potTargets.lid,origin+Vector3.yAxis*.5,2.52,2.42,"Buka panci")
		else
			potTargets.lid.box.Visible=false
		end
	elseif mode=="OPEN" then
		mark(potTargets.ladle,origin+broth.Dock+Vector3.new(.04,.14,.78),.93,2.28,"Sendok")
		mark(potTargets.surface,origin,2.22,2.22)
	elseif mode=="FULL" then
		local root=c:FindFirstChild("HumanoidRootPart")
		if root then mark(potTargets.pour,root.CFrame*cfg.Hold,1.44,1.38,"Tuang kuah") end
	elseif mode=="POURED" then
		mark(potTargets.close,origin+Vector3.new(0,1.20,-1.63),2.52,1.42)
	end
end

game:GetService("RunService"):BindToRenderStep("WarungTrayButtons",Enum.RenderPriority.Camera.Value+3,function()
	local c=player.Character
	local camera=workspace.CurrentCamera
	local snapshot=c and c:GetAttribute("TongState")
	start=c and c:GetAttribute("BowlStart")
	if not snapshot or not start or not camera then gui.Enabled=false raw=nil return end
	local pot=c:GetAttribute("BrothState")
	if brothRaw~=pot then
		brothRaw=pot
		session=if pot then game:GetService("HttpService"):JSONDecode(pot) else nil
		if not session then
			for _,entry in potTargets do entry.box.Visible=false end
			leave.Visible=false
		end
	end
	if session then
		gui.Enabled=session.phase~="CLOSING"
		if gui.Enabled then showPot(camera,c) end
		return
	end
	if raw~=snapshot then
		raw=snapshot
		state=game:GetService("HttpService"):JSONDecode(raw)
		table.clear(counts)
		for key in state.contents:gmatch("[^,]+") do counts[key]=(counts[key] or 0)+1 end
	end
	local mode=state.phase
	gui.Enabled=mode~="READY" and mode~="FINISH" and mode~="BOWL"
	if not gui.Enabled then return end
	cancel.Visible=true
	leave.Visible=false
	for _,entry in potTargets do entry.box.Visible=false end
	local size=camera.ViewportSize
	local compact=size.X<640
	local idle,held=mode=="IDLE",mode=="HELD"
	local now=workspace:GetServerTimeNow()
	local label=state.key and cfg.Ingredients[state.key].label
	header.Position=UDim2.new(.5,0,0,if size.X<850 then 82 else 43)
	header.Size=UDim2.fromOffset(math.min(390,size.X-16),54)
	order.TextSize=if compact then 12 else 14
	order.Text=`Tiket #{player:GetAttribute("WarungTicket") or ""}   •   Pentol {counts.Urat or 0}/{recipe.amounts.Urat}   •   Mi {counts.Soun or 0}/{recipe.amounts.Soun}`
	hint.Text=if held then label.." dijepit • pilih mangkuk"
		elseif mode=="PICK" then "Menjepit "..label
		elseif mode=="DROP" then "Memasukkan "..label
		elseif mode=="RETURN" then "Mengembalikan "..label
		else "Pilih bahan langsung di etalase"
	if idle and now-(player:GetAttribute("WarungMessageTime") or 0)<1.7 then
		hint.Text=player:GetAttribute("WarungMessage") or hint.Text
	end
	for key,entry in bins do
		local profile=cfg.Ingredients[key]
		local width=points:GetAttribute(key.."Width")
		local w=position(camera,entry,points:GetAttribute(key),width*.98,1.03)
		local n=stock:GetAttribute(key) or 0
		local used=counts[key] or 0
		local enabled=idle and n>0 and used<profile.limit
		entry.box.Active=enabled
		entry.box.Selectable=enabled
		entry.chip.TextColor3=if enabled then cream elseif used>0 then green else muted
		local title=if w<87 and key=="Soun" then "Mi" elseif w<82 and key=="Garnish" then "Daun" else profile.label
		entry.chip.Text=if w<82 then title else `{title} · {n}`
		if not enabled then entry.box.BackgroundTransparency=1 entry.stroke.Transparency=1
		elseif entry.stroke.Transparency==1 then entry.stroke.Transparency=.85 end
	end
	bowl.box.Visible=false
	if held then
		local root=c:FindFirstChild("HumanoidRootPart")
		if root then
			position(camera,bowl,root.CFrame*cfg.Hold,1.38,1.02)
			bowl.stroke.Transparency=.08
			bowl.box.BackgroundTransparency=.89
		end
	end
	cancel.Position=UDim2.new(.5,-72,1,-42)
	cancel.Size=UDim2.fromOffset(110,40)
	undo.Position=UDim2.new(.5,65,1,-42)
	done.Position=undo.Position
	undo.Visible=held
	done.Visible=idle
	done.Active=state.contents~=""
	done.Selectable=done.Active
	done.BackgroundColor3=if done.Active then green else muted
end)
