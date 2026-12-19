-- Place this Script directly under the R2 building Model after import, in the closed pose (frame 1).
-- Doors contains the individual anchored MeshParts, including any [material] suffixes.
local TweenService = game:GetService("TweenService")
local doors = script.Parent:WaitForChild("Doors")

local function matches(part, name)
	return part.Name == name or part.Name:sub(1, #name + 2) == name .. " ["
end

local function bind(route, label)
	local prefix = route .. " | Slider | "
	local frame = doors:FindFirstChild(route .. " | Rebated frame")
	local track, leaf
	local closed = {}
	for _, part in doors:GetChildren() do
		if not part:IsA("MeshPart") then
			continue
		end
		if matches(part, prefix .. "Track") then
			if not track or part.Size.X > track.Size.X then
				track = part
			end
		elseif matches(part, prefix .. "Leaf") or matches(part, prefix .. "Hardware")
			or matches(part, prefix .. "Carriers") then
			assert(part.Anchored, part.Name)
			closed[part] = part.CFrame
			if matches(part, prefix .. "Leaf") and (not leaf or part.Size.X > leaf.Size.X) then
				leaf = part
			end
		end
	end
	assert(frame and track and leaf, "Missing R2 door parts: " .. route)

	-- The rail runs over the doorway and the parking space. Its centre is midway between the two poses.
	local axis = frame.CFrame.RightVector
	local travel = axis * (2 * (track.Position - frame.Position):Dot(axis))
	assert(math.abs(travel.Magnitude - leaf.Size.X) < 0.02 * leaf.Size.X, "Check rail: " .. route)
	assert(math.abs((leaf.Position - frame.Position):Dot(axis)) < 0.02 * leaf.Size.X, "Start closed: " .. route)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Buka"
	prompt.ObjectText = label
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = frame.Size.X * 1.32
	prompt.Parent = frame

	local filter = OverlapParams.new()
	filter.FilterType = Enum.RaycastFilterType.Exclude
	filter.FilterDescendantsInstances = { doors }
	local area = closed[leaf] + travel * 0.5
	local size = Vector3.new(leaf.Size.X + travel.Magnitude, leaf.Size.Y, leaf.Size.X * 0.22)
	local function occupied()
		for _, part in workspace:GetPartBoundsInBox(area, size, filter) do
			local model = part:FindFirstAncestorOfClass("Model")
			if model and model:FindFirstChildOfClass("Humanoid") then
				return true
			end
		end
		return false
	end

	local progress = Instance.new("NumberValue")
	progress.Name = "Slide"
	progress.Parent = frame
	local busy, opened = false, false
	local current
	local function move(open)
		local goal = if open then 1 else 0
		local duration = math.max(0.08, 0.78 * math.abs(progress.Value - goal))
		local tween = TweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Value = goal})
		current = tween
		tween.Completed:Once(function(state)
			if current ~= tween or state ~= Enum.PlaybackState.Completed then
				return
			end
			current = nil
			opened = open
			prompt.ActionText = if opened then "Tutup" else "Buka"
			busy = false
			prompt.Enabled = true
		end)
		tween:Play()
	end
	progress.Changed:Connect(function(value)
		if current and opened and occupied() then
			-- Reverse immediately if someone enters the sweep during closing.
			opened = false
			current:Cancel()
			move(true)
			return
		end
		for part, pose in closed do
			part.CFrame = pose + travel * value
		end
	end)
	prompt.Triggered:Connect(function(player)
		if busy or not prompt.Enabled then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or humanoid.Health <= 0 then
			return
		end
		if (root.Position - frame.Position).Magnitude > prompt.MaxActivationDistance or (opened and occupied()) then
			return
		end
		busy = true
		prompt.Enabled = false
		move(not opened)
	end)
end

bind("Stock route", "Gudang")
bind("Wash route", "Cuci piring")
bind("Operations", "Ruang kontrol")
