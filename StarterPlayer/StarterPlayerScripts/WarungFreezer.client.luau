-- The imported outer shell includes a solid top. While open, show a hollow
-- insert with a separate hinged lid. Leave the original collision and LCD in place.
local player=game.Players.LocalPlayer
local shared=game.ReplicatedStorage:WaitForChild("Warung")
local cfg=require(shared:WaitForChild("FreezerConfig"))
local config=require(shared:WaitForChild("DisplayStockConfig"))
local packet=require(shared:WaitForChild("MeatPacket"))
local stock=shared:WaitForChild("Stock")
local remote=stock:WaitForChild("FreezerAction")
local http=game:GetService("HttpService")
local origin=stock:GetAttribute("FreezerOrigin")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local enamel=rgb(239,235,221)
local ice=rgb(185,211,215)
local steel=rgb(99,115,117)
local seal=rgb(39,51,53)
local hinge=C(origin+V(-1.73,1.72,0))
local function block(parent,name,size,cf,color)
	local p=Instance.new("Part")
	p.Name,p.Size,p.CFrame,p.Color=name,size,cf,color
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
	p.Material=if color==steel then Enum.Material.Metal else Enum.Material.SmoothPlastic
	p.Parent=parent
	return p
end
local function setup()
	local f=workspace
	for _,name in {"Map","Interior","StorageFurniture","Storage_Freezer"} do
		f=f:FindFirstChild(name)
		if not f then return end
	end
	local white=f:FindFirstChild("Storage_Freezer [Porcelain]")
	local trim=f:FindFirstChild("Storage_Freezer [Gunmetal]")
	if not white or not trim then return end
	local m=Instance.new("Model")
	m.Name="RuangDaging"
	local function box(name,x,y,z,w,h,d,color)
		return block(m,name,V(w,h,d),C(origin+V(x,y,z)),color)
	end
	box("Kaki",-.11,-1.72,0,3.51,.33,8.94,steel)
	box("Dasar",-.09,-.89,0,3.48,1.16,8.89,enamel)
	box("Rak",0,-.32,0,3.17,.05,8.49,ice)
	for _,sign in {-1,1} do
		box("Dinding",sign*1.63-.07,.06,0,.23,3.22,8.92,enamel)
		box("Sisi",-.06,.06,4.35*sign,3.44,3.22,.22,enamel)
		box("Bibir",sign*1.63-.07,1.67,0,.25,.085,8.93,steel)
		box("Rel",-.06,1.67,4.35*sign,3.43,.085,.24,steel)
	end
	for j=-2,2 do box("Sekat",0,-.135,j*1.38,3.08,.35,.036,enamel) end
	box("SekatTengah",0,-.12,0,.05,.39,8.5,enamel)
	local light=Instance.new("PointLight")
	light.Color=rgb(202,236,255)
	light.Range,light.Brightness,light.Shadows=5,.64,false
	local socket=Instance.new("Attachment")
	socket.Position=Vector3.new(0,1.66,0)
	socket.Parent=m.SekatTengah
	light.Parent=socket
	local lid=Instance.new("Model")
	lid.Name="TutupFreezer"
	local function panel(name,x,y,z,w,h,d,color)
		block(lid,name,V(w,h,d),hinge*C(x,y,z),color)
	end
	panel("Karet",1.68,.026,0,3.42,.072,8.88,seal)
	panel("Pintu",1.68,.137,0,3.52,.16,8.94,enamel)
	panel("Lapisan",1.68,-.035,0,2.99,.105,8.36,ice)
	panel("Bevel",1.68,-.094,0,2.72,.035,8.04,enamel)
	for _,z in {-3.17,3.17} do
		panel("Engsel",0,0,z,.19,.22,.54,steel)
	end
	for _,z in {-1.11,1.11} do
		panel("KakiPegangan",3.47,.09,z,.28,.2,.18,steel)
	end
	panel("Pegangan",3.60,.09,0,.15,.17,2.4,seal)
	lid.WorldPivot=hinge
	lid.Parent=m
	local hidden={[white]=white.LocalTransparencyModifier,[trim]=trim.LocalTransparencyModifier}
	for p in hidden do p.LocalTransparencyModifier=1 end
	m.Parent=workspace
	return {model=m,hidden=hidden,lid=lid,slots={},source=white}
end

local function refresh(scene,columns)
	for i,count in columns do
		local old=scene.slots[i]
		if old and old.count==count then continue end
		if old then old.model:Destroy() end
		local group=Instance.new("Model")
		group.Name=string.format("Paket_%02d",i)
		for level=1,math.min(count,cfg.Layers) do
			local pos=cfg.slot(origin,i,level)
			if level==math.min(count,cfg.Layers) then
				local copy=packet:Clone()
				copy:PivotTo(cfg.slotPose(origin,i,level))
				copy.Parent=group
			else
				block(group,"Daging",V(1.09,.265,.88),C(pos),rgb(141,49,54))
				block(group,"Segel",V(1.21,.024,.935),C(pos),ice).Transparency=.44
			end
		end
		group.Parent=scene.model
		scene.slots[i]={model=group,count=count}
	end
end

local gui=Instance.new("ScreenGui")
gui.Name="WarungFreezer"
gui.ResetOnSpawn=false
gui.ScreenInsets=Enum.ScreenInsets.None
gui.DisplayOrder=5
gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")
local dark,cream,mint,gold=rgb(34,29,27),rgb(255,245,218),rgb(151,226,173),rgb(255,197,94)
local state,raw,scene,layout,columns
local function control(label,width,height,command,index)
	local b=Instance.new(if command then "TextButton" else "TextLabel")
	b.Name=command or "Info"
	b.Text=label
	b.AnchorPoint=Vector2.new(.5,.5)
	b.Size=UDim2.fromOffset(width,height)
	b.BackgroundColor3=dark
	b.BackgroundTransparency=.055
	b.TextColor3=cream
	b.Font=Enum.Font.GothamMedium
	b.TextSize=14
	b.BorderSizePixel=0
	local round=Instance.new("UICorner")
	round.CornerRadius=UDim.new(0,9)
	round.Parent=b
	if command then
		b.Activated:Connect(function()
			if gui.Enabled and b.Visible and b.Active and state.mode=="OPEN" then
				remote:FireServer(state.revision,command,index)
			end
		end)
	end
	b.Parent=gui
	return b
end
local title=control("",376,55)
title.Font=Enum.Font.GothamBold
local close=control("Tutup",132,42,"Close")
close.BackgroundColor3,close.TextColor3=mint,dark
local undo=control("Kembalikan 1",132,42,"Return")
local resume=control("Lanjutkan batch",144,42,"Resume")
local slots={}
for i=1,cfg.Slots do
	local b=control("",62,62,"Take",i)
	b.AutoButtonColor=false
	b.BackgroundColor3=gold
	b.BackgroundTransparency=1
	local edge=Instance.new("UIStroke")
	edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	edge.Color=gold
	edge.Transparency=.65
	edge.Parent=b
	local badge=control("",32,19)
	badge.Name="Jumlah"
	badge.Parent=b
	badge.TextColor3=mint
	badge.TextSize=12
	badge.Position=UDim2.new(1,-15,0,7)
	b.MouseEnter:Connect(function() edge.Transparency=.04 b.BackgroundTransparency=.82 end)
	b.MouseLeave:Connect(function() edge.Transparency=.65 b.BackgroundTransparency=1 end)
	slots[i]=b
end

local function interface(camera)
	local count=state.packs or player:GetAttribute("WarungPacks") or 0
	local available=stock:GetAttribute("DagingReserve") or 0
	local full=count>=config.MeatLimit
	local ready=state.mode=="OPEN"
	local view=camera.ViewportSize
	local compact=view.X<500
	local hint=if state.mode=="RETURNING" then "Mengembalikan daging ke rak…"
		elseif not ready then "Mengambil daging…" elseif full then "Kedua tangan penuh"
		elseif available==0 then "Stok habis • tunggu kiriman" else "Pilih bungkus daging di rak"
	title.Text=`Daging sapi  •  Stok {available}  •  Dibawa {count}/{config.MeatLimit}\n{hint}`
	title.TextSize=if compact then 12 else 14
	title.Size=UDim2.fromOffset(math.min(376,view.X-20),54)
	title.Position=UDim2.new(.5,0,0,if compact then 84 else 42)
	close.Text=if count>0 then "Bawa & tutup" else "Tutup"
	local canResume=count==0 and (stock:GetAttribute("Returns") or 0)>0
	undo.Visible=ready and count>0
	resume.Visible=ready and canResume
	close.Visible=ready
	close.Position=UDim2.new(.5,if count>0 or canResume then 76 else 0,1,-42)
	undo.Position=UDim2.new(.5,-71,1,-42)
	resume.Position=undo.Position
	for i,b in slots do
		local n=columns[i]
		b.Visible=ready and not full and n>0
		if not b.Visible then continue end
		b.Jumlah.Visible=n>1
		b.Jumlah.Text=`×{n}`
		local pos=cfg.slot(origin,i,n)+Vector3.yAxis*.14
		local p=camera:WorldToViewportPoint(pos)
		local side=camera:WorldToViewportPoint(pos+Vector3.zAxis)
		local scale=math.abs(p.X-side.X)
		b.Position=UDim2.fromOffset(p.X,p.Y)
		b.Size=UDim2.fromOffset(scale*1.19,scale*1.24)
	end
end

local function cleanup()
	gui.Enabled=false
	if not scene then return end
	for part,alpha in scene.hidden do if part.Parent then part.LocalTransparencyModifier=alpha end end
	scene.model:Destroy()
	scene=nil
end
script.Destroying:Connect(cleanup)
game:GetService("RunService"):BindToRenderStep("WarungFreezer",Enum.RenderPriority.Camera.Value+4,function()
	local data=stock:GetAttribute("FreezerState")
	if data~=raw then
		raw=data
		state=if raw then http:JSONDecode(raw) else nil
	end
	if not state then
		if scene then cleanup() end
		return
	end
	if scene and not scene.source:IsDescendantOf(workspace) then cleanup() end
	if not scene then
		scene=setup()
		if not scene then return end
		layout=nil
	end
	local values=stock:GetAttribute("MeatSlots")
	if values~=layout then
		layout=values
		columns=http:JSONDecode(values)
		refresh(scene,columns)
	end
	local t=workspace:GetServerTimeNow()-state.time
	local u=math.clamp(if state.mode=="OPENING" then t/cfg.Open elseif state.mode=="CLOSING" then 1-t/cfg.Close else 1,0,1)
	if u~=scene.open then
		scene.open=u
		scene.lid:PivotTo(hinge*R(0,0,math.rad(86)*u*u*(3-2*u)))
	end
	gui.Enabled=state.user==player.UserId and (state.mode=="OPEN" or state.mode=="TAKING" or state.mode=="RETURNING")
	if gui.Enabled and workspace.CurrentCamera then interface(workspace.CurrentCamera) end
end)
