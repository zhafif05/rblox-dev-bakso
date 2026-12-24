-- Operator-only controls. A circular drag and the accessible button both
-- request one identical server-timed turn. No client supplies an item count.
local player=game.Players.LocalPlayer
local shared=game.ReplicatedStorage:WaitForChild("Warung")
local stock=shared:WaitForChild("Stock")
local remote=stock:WaitForChild("ShapeAction")
local cfg=require(shared:WaitForChild("ShapeConfig"))
local input=game:GetService("UserInputService")
local http=game:GetService("HttpService")
local run=game:GetService("RunService")
local rgb=Color3.fromRGB
local ink,cream,mint,gold=rgb(33,29,27),rgb(255,245,220),rgb(153,226,177),rgb(255,195,91)
local gui=Instance.new("ScreenGui")
gui.Name="WarungShape"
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
	b.BackgroundColor3,b.TextColor3=ink,cream
	b.BorderSizePixel=0
	b.Font,b.TextSize=Enum.Font.GothamBold,14
	local corner=Instance.new("UICorner")
	corner.CornerRadius=UDim.new(0,11)
	corner.Parent=b
	b.Parent=parent
	return b
end
local header=widget(gui,"Proses","",320,58)
local progress=widget(header,"Alur","",1,4)
progress.Position=UDim2.new(.5,0,1,-6)
progress.Size=UDim2.new(1,-26,0,4)
progress.BackgroundColor3=rgb(86,72,64)
local fill=widget(progress,"Terisi","",1,4)
fill.AnchorPoint=Vector2.zero
fill.BackgroundColor3=mint
local cancel=widget(gui,"Batal","Batal",76,42,true)
local action=widget(gui,"Aksi","",184,42,true)
action.TextColor3,action.BackgroundColor3=ink,mint
local target=widget(gui,"Pilih","",54,54,true)
target.BackgroundColor3,target.BackgroundTransparency=gold,.8
local centreDot=widget(target,"Titik","",10,10)
centreDot.Position=UDim2.fromScale(.5,.5)
centreDot.BackgroundColor3=gold
local pad=widget(gui,"Putar","",170,170)
pad.BackgroundTransparency=1
pad.Active=true
for _,b in {target,pad} do
	b.UICorner.CornerRadius=UDim.new(.5,0)
	local stroke=Instance.new("UIStroke")
	stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	stroke.Color,stroke.Thickness,stroke.Transparency=gold,2,if b==pad then .48 else .05
	stroke.Parent=b
end
local dots={}
for i=1,24 do
	local angle=(i-1)*math.pi/12
	local p=widget(pad,"Jejak","",6,6)
	p.Position=UDim2.fromScale(.5+.5*math.sin(angle),.5-.5*math.cos(angle))
	dots[i]=p
end
local guide=widget(pad,"Arah","›",22,22)
guide.TextSize,guide.TextColor3,guide.BackgroundColor3=22,ink,gold
local buttons={TAKE="Ambil adonan",ROLL="Putar 1×",TRAY="Taruh di nampan",READY="Bawa ke panci"}
local text={PLACE="Meletakkan mangkuk",TAKE="Ambil satu takaran",SCOOP="Mengambil adonan",
	ROLL="Usap melingkar atau tekan Putar",TURN="Membulatkan pentol",TRAY="Taruh pentol di nampan",
	DROP="Meletakkan pentol",READY="Nampan siap dibawa",LIFT="Mengangkat nampan"}
local state,raw,pending,drag,last
local radians,queued=0,0
local tau=math.pi*2
local function rolling()
	return gui.Enabled and state and (state.mode=="ROLL" or state.mode=="TURN")
end
local function send(cmd)
	if not gui.Enabled or not state or state.duration or pending==state.revision then return end
	pending=state.revision
	remote:FireServer(state.revision,cmd)
end
local function act()
	if state and buttons[state.mode] then send(state.mode) end
end
action.Activated:Connect(act)
target.Activated:Connect(act)
cancel.Activated:Connect(function() send("Cancel") end)

local function angleAt(pos)
	local v=Vector2.new(pos.X,pos.Y)-pad.AbsolutePosition-pad.AbsoluteSize*.5
	if v.Magnitude<pad.AbsoluteSize.X*.18 or v.Magnitude>pad.AbsoluteSize.X*.94 then return end
	return math.atan2(v.Y,v.X)
end
local mouse=Enum.UserInputType.MouseButton1
pad.InputBegan:Connect(function(event)
	if not rolling() or drag or (event.UserInputType~=mouse and event.UserInputType~=Enum.UserInputType.Touch) then return end
	drag=event
	last=angleAt(event.Position)
end)
input.InputChanged:Connect(function(event)
	if not rolling() or not drag then return end
	if event~=drag and not (drag.UserInputType==mouse and event.UserInputType==Enum.UserInputType.MouseMovement) then return end
	local angle=angleAt(event.Position)
	if angle and last then
		local d=(angle-last+math.pi)%tau-math.pi
		if math.abs(d)<math.pi*.55 then radians+=d end
		if math.abs(radians)>=tau-.08 then
			queued=math.min(cfg.Turns,queued+1)
			radians=0
		end
	end
	last=angle
end)
input.InputEnded:Connect(function(event)
	if drag==event or (drag and drag.UserInputType==mouse and event.UserInputType==mouse) then
		drag,last=nil,nil
	end
end)

run:BindToRenderStep("WarungShapeControls",Enum.RenderPriority.Camera.Value+6,function()
	local data=stock:GetAttribute("ShapeState")
	if data~=raw then
		raw=data
		state=if data then http:JSONDecode(data) else nil
		pending=nil
		if not state or (state.mode~="ROLL" and state.mode~="TURN") then
			drag,last,radians,queued=nil,nil,0,0
		end
	end
	local camera=workspace.CurrentCamera
	local origin=stock:GetAttribute("ShapeOrigin")
	local s=state
	gui.Enabled=s~=nil and s.user==player.UserId and camera~=nil and origin~=nil
	if not gui.Enabled then return end
	local mode=s.mode
	local now=workspace:GetServerTimeNow()
	local u=if s.duration then math.clamp((now-s.time)/s.duration,0,1) else 0
	local size=camera.ViewportSize
	local compact=size.Y<490 or size.X<480
	local turns=s.turns+(if mode=="TURN" then u else 0)
	local rollingNow=rolling()
	local caption=if rollingNow then `  •  {math.floor(turns)}/{cfg.Turns} putaran` else ""
	header.Text=`{text[mode]}\n{s.done}/{s.total} pentol{caption}`
	header.TextSize=if compact then 12 else 14
	header.Size=UDim2.fromOffset(math.min(330,size.X-20),if compact then 48 else 58)
	header.Position=UDim2.new(.5,0,0,if size.X<620 then 77 else 42)
	fill.Size=UDim2.fromScale(if rollingNow then turns/cfg.Turns else s.done/s.total,1)
	fill.BackgroundColor3=if rollingNow then gold else mint
	local y=if compact then -33 else -51
	cancel.Visible=not s.duration and mode~="READY"
	cancel.Position=UDim2.new(.5,-98,1,y)
	action.Visible=buttons[mode]~=nil
	action.Position=UDim2.new(.5,if cancel.Visible then 44 else 0,1,y)
	action.Text=buttons[mode] or ""
	target.Visible=false
	if buttons[mode] and mode~="ROLL" then
		local pos=if mode=="TAKE" then cfg.Bowl else cfg.Tray
		local p,visible=camera:WorldToViewportPoint(origin+pos+Vector3.yAxis*.15)
		target.Visible=visible
		target.Position=UDim2.fromOffset(p.X,p.Y)
	end
	pad.Visible=rollingNow
	if not rollingNow then return end
	if queued>0 and mode=="ROLL" and pending~=s.revision then
		queued-=1
		send("ROLL")
	end
	local side=math.clamp(math.min(size.X*.62,size.Y*.43),110,258)
	pad.Size=UDim2.fromOffset(side,side)
	pad.Position=UDim2.fromScale(.5,.5)
	local part=math.abs(radians)/tau
	for i,dot in dots do
		dot.BackgroundColor3=if i<=part*#dots then mint else gold
		dot.BackgroundTransparency=if i<=part*#dots then 0 else .44
	end
	local a=if last then last+math.pi/2 elseif mode=="TURN" then u*tau else now*2.2
	guide.Position=UDim2.fromScale(.5+.5*math.sin(a),.5-.5*math.cos(a))
	guide.Rotation=math.deg(a)
end)
script.Destroying:Connect(function()
	run:UnbindFromRenderStep("WarungShapeControls")
	gui:Destroy()
end)
