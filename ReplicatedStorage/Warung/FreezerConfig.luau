local cfg={
	Slots=12, Layers=5,
	Open=.83, Close=.69, Take=.72, Return=.80,
	Stand=Vector3.new(3.58,0,.25),
	Hold=Vector3.new(.92,1.24,-1.19),
	Support=Vector3.new(-.06,.45,-.16),
}

-- The stock grid is relative to the centre of the original chest freezer.
function cfg.slot(origin,index,layer)
	local row=if index<=6 then -.73 else .73
	local col=(index-1)%6
	return origin+Vector3.new(row,-.14+.32*(math.min(layer,cfg.Layers)-1),3.45-col*1.38)
end

function cfg.slotPose(origin,index,layer)
	return CFrame.new(cfg.slot(origin,index,layer))*CFrame.Angles(0,((index%3)-1)*.07,0)
end

return cfg
