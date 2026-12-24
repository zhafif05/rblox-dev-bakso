-- Studs from the centreline of the motor at bench height. The nozzle faces +Z.
local V=Vector3.new
local cfg={
	Stand=V(2.86,0,1.04),
	Deck=V(.62,.18,3.44), Spare=V(.52,.16,-2.10),
	Hopper=V(0,3.49,.904), Outlet=V(0,1.468,1.865),
	Button=V(1.346,1.539,-.143), -- front of the red cap, on the yellow mount
	Travel=.071,
	RedLamp=V(1.064,1.654,-1.068), GreenLamp=V(1.064,1.654,-.746),
	Clean=V(-.78,.20,3.47), Seat=V(0,.44,2.132),
	Raised=V(1.52,1.02,2.77), Carry=V(.58,.83,-1.34),
	Pieces=4, BowlScale=1.56,
	Duration={
		FOCUS=.46, STOW=.69, PLACE=.71, PEEL=.85, INSERT=1.14, SWAP=1.08,
		REACH=.63, SET=.69, PRESS=.71, LIFT=.88,
	},
}

function cfg.inHand(s)
	if s.mode=="FOCUS" then return s.packs end
	if s.mode=="SIDE" or s.mode=="STOW" then return 2 end
	if s.mode=="BOARD" or s.mode=="PLACE" then return 1 end
	return 0
end

function cfg.ease(t)
	t=math.clamp(t,0,1)
	return t*t*(3-2*t)
end

function cfg.arc(a,b,t,h)
	local u=cfg.ease(t)
	return a:Lerp(b,u)+Vector3.yAxis*(4*u*(1-u)*h)
end

return cfg
