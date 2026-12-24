-- Relative to the surface of Pot_Kuah.Broth; the cook faces -Z.
local broth = {
	Stand = Vector3.new(.48,0,3.66),
	Dock = Vector3.new(1.61,.125,0),
	Open = .74,
	Scoop = 1.18,
	Travel = .55,
	Tip = .24,
	Flow = .69,
	Return = .62,
	Close = .78,
	Focus = .42,
}
broth.StreamStart = broth.Travel + broth.Tip
broth.StreamEnd = broth.StreamStart + broth.Flow
broth.Pour = broth.StreamEnd + broth.Return
return broth
