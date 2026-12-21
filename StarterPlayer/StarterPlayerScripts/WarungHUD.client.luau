local player = game:GetService("Players").LocalPlayer
local collection = game:GetService("CollectionService")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Warung")
local config = require(shared:WaitForChild("DisplayStockConfig"))
local recipe = require(shared:WaitForChild("RecipeConfig"))
local stock = shared:WaitForChild("Stock")
local gui = Instance.new("ScreenGui")
gui.Name = "WarungHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local cream = Color3.fromRGB(255,244,215)
local muted = Color3.fromRGB(205,203,186)
local amber = Color3.fromRGB(255,196,98)
local red = Color3.fromRGB(255,128,106)
local mint = Color3.fromRGB(136,226,174)
local ink = Color3.fromRGB(31,28,27)
local function panel(parent,size,pos,anchor,color)
	local f = Instance.new("Frame")
	f.AnchorPoint = anchor
	f.Size,f.Position,f.BackgroundColor3 = size,pos,color
	f.BorderSizePixel = 0
	f.BackgroundTransparency = .06
	f.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0,9)
	corner.Parent = f
	return f
end
local function label(parent,txt,x,y,w,h,size,color,right)
	local l = Instance.new("TextLabel")
	l.Text = txt
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromOffset(x,y)
	l.Size = UDim2.fromOffset(w,h)
	l.TextSize,l.TextColor3 = size,color
	l.Font = Enum.Font.GothamMedium
	l.TextXAlignment = if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end
local card = panel(gui,UDim2.fromOffset(262,302),UDim2.new(0,16,.44,0),Vector2.new(0,.5),ink)
local scale = Instance.new("UIScale")
scale.Parent = card
local heading = label(card,"ETALASE",15,10,231,23,17,amber)
heading.Font = Enum.Font.GothamBold
local sub = label(card,"",15,35,231,18,13,cream)
local left = label(card,"BAHAN",15,60,124,16,11,muted)
local mid = label(card,"SIAP",133,60,49,16,11,muted,true)
local last = label(card,"SISA",186,60,59,16,11,muted,true)
local rows = {}
for i, step in recipe.steps do
	local y = 78+(i-1)*23
	rows[i] = {
		label(card,config.Items[step.key].label,15,y,141,21,14,cream),
		label(card,"",141,y,41,21,14,cream,true),
		label(card,"",185,y,60,21,14,muted,true),
	}
end
local foot = label(card,"",15,245,232,21,13,amber)
local hint = label(card,"",15,267,232,21,12,muted)
local notice = panel(gui,UDim2.fromOffset(360,38),UDim2.new(.5,0,.12,0),Vector2.new(.5,0),ink)
local text = label(notice,"",8,0,344,38,14,cream)
text.TextXAlignment = Enum.TextXAlignment.Center
local noticeScale = Instance.new("UIScale")
noticeScale.Parent = notice
card.Visible,notice.Visible = false,false
local target = Instance.new("Part")
target.Name = "WarungGuide"
target.Anchored,target.CanCollide,target.CanTouch,target.CanQuery,target.Transparency = true,false,false,false,1
target.Size = Vector3.one*.1
target.Parent = workspace
local guide = Instance.new("BillboardGui")
guide.Size = UDim2.fromOffset(180,34)
guide.AlwaysOnTop = true
guide.Adornee,guide.Parent = target,gui
local guideText = label(panel(guide,UDim2.fromScale(1,1),UDim2.new(),Vector2.zero,ink),"",0,0,180,34,14,amber)
guideText.TextXAlignment = Enum.TextXAlignment.Center
local carryNames = { Daging = "Daging mentah", Adonan = "Adonan pentol", Mentah = "Pentol mentah", Urat = "Pentol matang" }
local guiding = false
local function update()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	if not root or not camera then
		card.Visible,guide.Enabled,notice.Visible = false,false,false
		return
	end
	local viewport = camera.ViewportSize
	scale.Scale = math.clamp(math.min(viewport.X/880,viewport.Y/485),.69,1.1)
	noticeScale.Scale = math.min(1,viewport.X/380)
	local now = workspace:GetServerTimeNow()
	local item = player:GetAttribute("WarungItem")
	local ticket = player:GetAttribute("WarungTicket")
	local step = player:GetAttribute("WarungStep") or 0
	local job = player:GetAttribute("WarungJob")
	local queue = stock:GetAttribute("Queued") or 0
	local at = stock:GetAttribute("AtDisplay")
	if not at then return end
	local nextStep = recipe.steps[step+1]
	local goal
	if item then
		goal = "Display"
		for station,proc in config.Process do
			if proc.from == item then goal = station end
		end
	elseif ticket then
		goal = if nextStep then "Display" else "Pickup"
	end
	local pos = root.Position
	local nearby = false
	for _,p in collection:GetTagged("WarungPrompt") do
		local id = p:GetAttribute("Station")
		local location = stock:GetAttribute("At"..id)
		if not location then continue end
		local d = (pos-location).Magnitude
		local counter = id=="Pickup" or id=="Display" or id=="Cancel" or id=="Register"
		local side = not counter or pos.Z < at.Z-.8
		local allowed = if id=="Cancel" then (item or ticket)~=nil else not goal or id==goal
		if not goal and (config.Process[id] or id=="Pickup") then allowed = false end
		if id=="Soun" or id=="Garnish" then side = pos.X <= location.X end
		if id=="Mangkuk" then side = pos.X >= location.X end
		p.Enabled = allowed and side and not job
		if side and d<8 and id~="Cancel" then nearby = true end
		if not p.Enabled or d>10 or id=="Cancel" then continue end
		if id=="Display" then
			p.ActionText = if item then "Isi Etalase" elseif ticket and nextStep then "Tambah "..config.Items[nextStep.key].label else "Ambil mangkuk"
			p.ObjectText = if item then "Etalase" else "Tiket menunggu: "..queue
		elseif config.Items[id] or id=="Daging" then
			local reserve = stock:GetAttribute(id.."Reserve") or 0
			p.ObjectText = config.Points[id][4].." • "..reserve
			if id=="Daging" and (stock:GetAttribute("Returns") or 0)>0 then p.ActionText="Lanjutkan batch"
			else p.ActionText=config.Points[id][3] end
		end
	end
	card.Visible = nearby or goal~=nil
	notice.Visible = now-(player:GetAttribute("WarungMessageTime") or 0)<2.3
	text.Text = player:GetAttribute("WarungMessage") or ""
	guide.Enabled = false
	if nearby then guiding = true end
	if not card.Visible and not guiding then return end
	heading.Text = if ticket then "TIKET  #"..ticket else "STOK  /  ETALASE"
	sub.Text = if ticket then recipe.name else `Antrean {queue}    •    Selesai {stock:GetAttribute("Completed") or 0}`
	mid.Text = if ticket then "ISI" else "SIAP"
	last.Text = if ticket then "WAJIB" else "GUDANG"
	for i,entry in recipe.steps do
		local key = entry.key
		local n = stock:GetAttribute(key) or 0
		local row = rows[i]
		local status = if n==0 then red elseif n<=config.Items[key].low then amber else mint
		row[1].TextColor3 = if ticket and i==step+1 then amber else cream
		row[2].TextColor3 = if ticket then (if step>=i then mint else muted) else status
		row[2].Text = if ticket then tostring(if step>=i then entry.amount else 0) elseif n==0 then "0 !" elseif n<=config.Items[key].low then n.." ↓" else tostring(n)
		row[3].Text = if ticket then tostring(entry.amount) elseif key=="Urat" then "masak" else tostring(stock:GetAttribute(key.."Reserve") or 0)
	end
	local dest = goal
	if not dest then
		for _,entry in recipe.steps do
			if (stock:GetAttribute(entry.key) or 0)-(stock:GetAttribute(entry.key.."Held") or 0)<entry.amount then
				dest = if entry.key=="Urat" then "Daging" else entry.key
				break
			end
		end
		dest = dest or (if queue>0 then "Display" else "Register")
	end
	local point = stock:GetAttribute("At"..dest)
	local distance = (pos-point).Magnitude
	foot.Text = if job then string.format("%s • %.1f dtk",config.Process[job].label,math.max(0,(player:GetAttribute("WarungUntil") or now)-now))
		elseif item then (carryNames[item] or config.Items[item].label).." ×"..(player:GetAttribute("WarungAmount") or 1)
		elseif ticket then (if nextStep then "Tambah "..config.Items[nextStep.key].label else "Siap diserahkan")
		else "Daging: "..(stock:GetAttribute("DagingReserve") or 0).." paket"
	hint.Text = if job then "Tetap di dekat alat" else `Tujuan: {config.Points[dest][4]} • {math.ceil(distance)} stud`
	guide.Enabled = distance>config.Range and distance<65
	target.Position = point+Vector3.yAxis*1.8
	guideText.Text = config.Points[dest][4].."  ·  "..math.ceil(distance).." st"
end
while gui.Parent do
	update()
	task.wait(.16)
end
target:Destroy()
