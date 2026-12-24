-- Coordinates relative to the server-side work position, facing the display (-Z in avatar space).
local recipe = require(script.Parent.RecipeConfig)
local config = {
	Count = recipe.amounts.Urat,
	Stand = Vector3.new(-2.32, 0, -4.10), -- relative to DisplayCase_Bakso
	Raise = .41, Reach = .43, Transfer = .52,
	Handoff = .35, Settle = .36, StartDelay = .26,
	Approach = .54, Pinch = .12, Lift = .51, TransferToBowl = .37, Open = .10,
	Drop = .17, Return = .32, Finish = .46, IdleLimit = 120,
	-- The hidden R15 hand still carries the weld. Offsets start at the wrist
	-- at the end of the visible lower arm, measured in avatar axes.
	LeftRotation = CFrame.Angles(0,-.34,0)*CFrame.Angles(1.51,1.14,0),
	RightRotation = CFrame.Angles(0,.56,0)*CFrame.Angles(1.14,.93,0),
	LeftSupport = Vector3.new(.14, .50, -.16),
	RightRim = Vector3.new(-.61, -.415, -.48),
	Waiting = Vector3.new(-1.46,.98,-.76),
	Pass = Vector3.new(-.09, 1.50, -1.22),
	Hold = Vector3.new(-.74, 1.39, -1.13),
	Clear = Vector3.new(1.93, .82, -.30),
	Lowered = Vector3.new(1.54, -.77, -.20),
	BowlScale = 1.29,
	Pickup = {
		-- The empty tray comes to the counter edge before the cook lets go.
		Stand = Vector3.new(-.74,0,-4.34),
		Slide = Vector3.new(0,0,-2.36),
		Reach = .48, SetDown = .91, Push = 1.15, Delivered = 1.99,
		Duration = 2.34, DisplayTime = 4,
	},
	-- R3 Capit_Saji_01: distance from pivot to gripping faces and their inner gap.
	TipOffset = .646, MeshGap = .308,
	RestTip = Vector3.new(-2.32,1.53,-1.94),
	-- Physical capacity is separate from the quantities printed on the ticket.
	Ingredients = {
		Urat = {
			label="Pentol", limit=4, scale=.70, gap=.29, open=.45, tray="Tray_Urat",
			seat=function(i)
				local angle=math.pi*.5*(i-1)+math.pi/4
				return Vector3.new(.239*math.cos(angle),.067,.239*math.sin(angle))
			end,
		},
		Soun = {
			label="Mi / bihun", limit=1, scale=.60, gap=.44, open=.61, tray="Tray_Mi",
			seat=function() return Vector3.new(0,.012,0) end,
		},
		Tahu = {
			label="Tahu", limit=1, scale=.47, gap=.24, open=.42, tray="Tray_Tahu",
			seat=function() return Vector3.new(-.19,.252,0) end,
		},
		GorenganMekar = {
			label="Gorengan", limit=1, scale=.45, gap=.30, open=.49, tray="Tray_Pangsit",
			seat=function() return Vector3.new(.19,.26,0) end,
		},
		Garnish = {
			label="Taburan", limit=1, scale=.30, gap=.29, open=.46, tray="Wadah_DaunBawang",
			seat=function() return Vector3.new(0,.23,-.14) end,
		},
	},
}
config.BowlEnd = config.Raise + config.Reach + config.Transfer + config.Handoff + config.Settle
config.Grab = config.Approach+config.Pinch
config.Release = config.TransferToBowl+config.Open

function config.hasRig(c)
	for part,name in {LowerTorso="Root",UpperTorso="Waist",LeftHand="LeftWrist",RightHand="RightWrist",
		LeftUpperArm="LeftShoulder",RightUpperArm="RightShoulder",LeftLowerArm="LeftElbow",RightLowerArm="RightElbow"} do
		local limb=c:FindFirstChild(part)
		local joint=limb and limb:FindFirstChild(name)
		if not joint or not joint:IsA("AnimationConstraint") or not joint.Attachment0 or not joint.Attachment1 then
			return false
		end
	end
	return true
end
return config
