-- Server Script under Building_1_5x. The front leaves start closed in Studio.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local doors = script.Parent:WaitForChild("Doors")
local rail = doors:WaitForChild("Entry | Double sliding rail")
local travel = rail:GetAttribute("OpenTravel")
assert(travel and travel > 0, "Set the main entry rail's OpenTravel in studs")

local closed = {}
local offsets = {}
for _, part in doors:GetChildren() do
	if part:IsA("BasePart") and part.Name:match("^Main entry | ") then
		local side = math.sign(rail.CFrame:PointToObjectSpace(part.Position).X)
		assert(side ~= 0 and part.Anchored, part.Name)
		closed[part] = part.CFrame
		offsets[part] = rail.CFrame.RightVector * (side * travel)
	end
end

local progress = Instance.new("NumberValue")
progress.Changed:Connect(function(alpha)
	for part, pose in closed do
		part.CFrame = pose + offsets[part] * alpha
	end
end)

local function occupied()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.Health > 0 then
			local p = rail.CFrame:PointToObjectSpace(root.Position)
			local x, z = math.abs(p.X), math.abs(p.Z)
			-- Cover both approaches and the whole sliding track, including a jumping player.
			if p.Y >= -11 and p.Y <= 3 and
				((x <= 6.6 and z <= 10.5) or (x <= rail.Size.X / 2 + 1 and z <= 2)) then
				return true
			end
		end
	end
	return false
end

local target = 0
local tween
local function slide(goal)
	if target == goal then
		return
	end
	target = goal
	if tween then
		tween:Cancel()
	end
	local seconds = if goal == 1 then 0.48 else 0.72
	local duration = math.max(0.05, seconds * math.abs(goal - progress.Value))
	local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	tween = TweenService:Create(progress, info, { Value = goal })
	tween:Play()
end

local closeAt = 0
while rail:IsDescendantOf(workspace) do
	if occupied() then
		closeAt = time() + 1
		slide(1)
	elseif time() >= closeAt then
		slide(0)
	end
	task.wait(0.06)
end
