-- Keep the R15 wrist joints, accessory sockets and Tool grips intact. Only the
-- player's two hand meshes disappear; the visible arm ends at the lower arm.
local Players = game:GetService("Players")

local function hideHand(child)
	if (child.Name == "LeftHand" or child.Name == "RightHand") and child:IsA("BasePart") then
		child.Transparency = 1
		child.CastShadow = false
	end
end

local function apply(character)
	for _, child in character:GetChildren() do
		hideHand(child)
	end
end

local function watchCharacter(character)
	character.ChildAdded:Connect(hideHand)
	apply(character)
end

local function watchPlayer(player)
	player.CharacterAdded:Connect(watchCharacter)
	player.CharacterAppearanceLoaded:Connect(apply)
	if player.Character then watchCharacter(player.Character) end
end

Players.PlayerAdded:Connect(watchPlayer)
for _, player in Players:GetPlayers() do watchPlayer(player) end
