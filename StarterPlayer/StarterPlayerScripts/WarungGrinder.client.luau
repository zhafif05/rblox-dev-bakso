-- Only the operator gets controls. Every selection carries the server's revision.
local player=game.Players.LocalPlayer
local shared=game.ReplicatedStorage:WaitForChild("Warung")
local cfg=require(shared:WaitForChild("GrinderConfig"))
local view=require(shared:WaitForChild("GrinderView"))
local stock=shared:WaitForChild("Stock")
local remote=stock:WaitForChild("GrinderAction")
local http=game:GetService("HttpService")
local rgb=Color3.fromRGB
local dark,cream,mint,gold=rgb(33,29,27),rgb(255,245,220),rgb(153,226,177),rgb(255,195,91)
local gui=Instance.new("ScreenGui")
gui.Name="WarungGrinder"
gui.ResetOnSpawn=false
gui.ScreenInsets=Enum.ScreenInsets.None
gui.DisplayOrder=6
gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")

local function widget(parent,name,text,w,h,button)
	local b=Instance.new(if button then "TextButton" else "TextLabel")
	b.Name,b.Text=name,text
	b.Size=UDim2.fromOffset(w,h)
	b.AnchorPoint=Vector2.new(.5,.5)
	b.Font=Enum.Font.GothamMedium
	b.TextColor3,b.BackgroundColor3=cream,dark
	b.BackgroundTransparency=.045
	b.BorderSizePixel=0
	b.TextSize=14
	local corner=Instance.new("UICorner")
	corner.CornerRadius=UDim.new(0,10)
	corner.Parent=b
	b.Parent=parent
	return b
end
local title=widget(gui,"Progress","",348,52)
title.Font=Enum.Font.GothamBold
local track=widget(title,"Track","",1,4)
track.BackgroundColor3=rgb(92,79,67)
track.Position=UDim2.new(.5,0,1,-5)
track.Size=UDim2.new(1,-24,0,4)
local bar=widget(track,"Bar","",1,4)
bar.AnchorPoint=Vector2.zero
bar.BackgroundColor3=mint
local cancel=widget(gui,"Cancel","Batal",78,40,true)
local action=widget(gui,"Action","",188,40,true)
action.Font=Enum.Font.GothamBold
action.TextColor3,action.BackgroundColor3=dark,mint
local marker=widget(gui,"Target","",56,56,true)
marker.AutoButtonColor=false
marker.BackgroundTransparency=.88
marker.BackgroundColor3=gold
local ring=Instance.new("UIStroke")
ring.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
ring.Thickness,ring.Color=2,gold
ring.Parent=marker
local point=widget(marker,"Point","",10,10)
point.Position=UDim2.fromScale(.5,.5)
point.BackgroundColor3=gold
point.Active=false
local commands={
	SIDE={"Sisihkan bungkus kedua",cfg.Spare},
	BOARD={"Taruh di talenan",cfg.Deck},
	OPEN={"Buka plastik",cfg.Deck},
	NEXT={"Ambil bungkus kedua",cfg.Spare},
	BOWL={"Ambil mangkuk bersih",cfg.Clean},
	HOLD={"Pasang di dudukan",cfg.Seat},
	POWER={"Tekan tombol merah",cfg.Button},
	READY={"Ambil hasil gilingan",cfg.Seat},
}
local captions={
	FOCUS="Siapkan penggiling",STOW="Menyisihkan bungkus kedua",PLACE="Meletakkan daging",
	PEEL="Membuka plastik",FEED="Pilih satu potong daging",INSERT="Memasukkan daging",
	SWAP="Mengambil bungkus kedua",REACH="Mengangkat mangkuk",SET="Memasang mangkuk",
	PRESS="Menyalakan mesin",RUN="Menggiling daging",LIFT="Menuju meja adonan",
}
local state,raw,pending
local function send(command,index)
	if not gui.Enabled or not state or pending==state.revision or state.duration then return end
	pending=state.revision
	remote:FireServer(state.revision,command,index)
end
cancel.Activated:Connect(function() send("Cancel") end)
local function act()
	if state and commands[state.mode] then send(state.mode) end
end
action.Activated:Connect(act)
marker.Activated:Connect(act)

local buttons,shortcuts={},{}
for i=1,cfg.Pieces do
	local b=widget(gui,"Potong"..i,"",52,52,true)
	b.AutoButtonColor=false
	b.BackgroundTransparency=1
	b.BackgroundColor3=gold
	local dot=widget(b,"Nomor",tostring(i),23,23)
	dot.Position=UDim2.fromScale(.5,.5)
	dot.TextSize=12
	dot.Font=Enum.Font.GothamBold
	dot.TextColor3,dot.BackgroundColor3=dark,gold
	dot.Active=false
	b.MouseEnter:Connect(function() b.BackgroundTransparency=.73 end)
	b.MouseLeave:Connect(function() b.BackgroundTransparency=1 end)
	local key=widget(gui,"Pilih"..i,tostring(i),42,40,true)
	key.BackgroundColor3,key.TextColor3=gold,dark
	key.Font=Enum.Font.GothamBold
	local function choose()
		if state and state.mode=="FEED" and not bit32.btest(state.mask,bit32.lshift(1,i-1)) then send("FEED",i) end
	end
	b.Activated:Connect(choose)
	key.Activated:Connect(choose)
	buttons[i]=b
	shortcuts[i]=key
end

local function project(b,camera,point3)
	local p,inside=camera:WorldToViewportPoint(point3)
	b.Visible=inside
	b.Position=UDim2.fromOffset(p.X,p.Y)
	return p
end

local run=game:GetService("RunService")
run:BindToRenderStep("WarungGrinderControls",Enum.RenderPriority.Camera.Value+5,function()
	local data=stock:GetAttribute("GrinderState")
	if data~=raw then
		raw=data
		state=if data then http:JSONDecode(data) else nil
		pending=nil
	end
	local camera=workspace.CurrentCamera
	local origin=stock:GetAttribute("GrinderOrigin")
	local s=state
	gui.Enabled=s~=nil and s.user==player.UserId and camera~=nil and origin~=nil
	if not gui.Enabled then return end
	local mode=s.mode
	local cmd=commands[mode]
	local viewport=camera.ViewportSize
	local small=viewport.Y<470 or viewport.X<480
	local total=cfg.Pieces*s.packs
	local elapsed=math.max(workspace:GetServerTimeNow()-s.time,0)
	local ratio=if mode=="RUN" then math.min(elapsed/s.duration,1) else s.loaded/total
	local label=if cmd then cmd[1] else captions[mode]
	local info=if mode=="RUN" then `Gilingan {math.floor(100*ratio)}%`
		elseif mode=="READY" or mode=="LIFT" then (if s.packs==2 then "Mangkuk penuh" else "Setengah mangkuk")
		else `{s.loaded}/{total} potong`
	title.Text=`{label}\n{s.packs} bungkus   •   {info}`
	title.TextSize=if small then 12 else 14
	title.Size=UDim2.fromOffset(math.min(348,viewport.X-20),if small then 48 else 54)
	title.Position=UDim2.new(.5,0,0,if viewport.X<620 then 80 else 40)
	bar.Size=UDim2.fromScale(ratio,1)
	bar.BackgroundColor3=if mode=="RUN" then rgb(250,92,78) else mint
	local bottom=if small then -32 else -48
	cancel.Visible=not s.duration and mode~="READY"
	local keys=mode=="FEED" and (small or viewport.X<800)
	cancel.Position=UDim2.new(.5,if cmd or keys then -101 else 0,1,bottom)
	action.Visible=cmd~=nil
	marker.Visible=false
	if cmd then
		action.Text=cmd[1]
		action.BackgroundColor3=if mode=="POWER" then gold else mint
		action.TextSize=if small then 12 else 14
		action.Position=UDim2.new(.5,if cancel.Visible then 46 else 0,1,bottom)
		local above=if mode=="POWER" then 0 elseif mode=="HOLD" then -.18 else .08
		project(marker,camera,origin+cmd[2]+Vector3.yAxis*above)
		marker.Size=UDim2.fromOffset(if small then 43 else 56,if small then 43 else 56)
	end
	for i,b in buttons do
		b.Visible=mode=="FEED" and not bit32.btest(s.mask,bit32.lshift(1,i-1))
		local key=shortcuts[i]
		key.Visible=keys and b.Visible
		key.Position=UDim2.new(.5,-31+(i-1)*48,1,bottom)
		if not b.Visible then continue end
		local pos=origin+cfg.Deck+view.cuts[i]+Vector3.yAxis*.09
		local p=project(b,camera,pos)
		local near=camera:WorldToViewportPoint(pos+Vector3.zAxis*.39)
		local side=math.clamp((near-p).Magnitude,34,135)
		b.Size=UDim2.fromOffset(side,side)
	end
end)
script.Destroying:Connect(function()
	run:UnbindFromRenderStep("WarungGrinderControls")
	gui:Destroy()
end)
