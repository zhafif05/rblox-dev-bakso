-- Run from the Studio server during Play. Uses isolated state, no live inventory edits.
local server = game.ServerScriptService.Warung
local shared = game.ReplicatedStorage.Warung
local config = require(shared.DisplayStockConfig)
local recipe = require(shared.RecipeConfig)
local inv = require(server.InventoryService).new(config)
local orders = require(server.OrderService).new(inv,recipe)
local service = require(server.CookingService).new(inv,orders)
local function act(who,station)
	return service:interact(who,station,0)
end
local function visibleCounts()
	local totals = {}
	for key,bin in inv.bins do
		assert(bin.ready >= bin.held and bin.held >= 0 and bin.used >= 0)
		assert(bin.ready + bin.used <= config.Items[key].capacity)
		totals[key] = bin.ready+bin.reserve+bin.used
	end
	return totals
end
local initial = visibleCounts()
for i=1,4 do assert(act(i,"Register")) end
assert(not act(4,"Register"))
assert(not act(1,"Display") and not orders.active[1])
for k,v in visibleCounts() do assert(v==initial[k]) end
assert(not act(1,"Urat"))
assert(act(1,"Daging") and not act(1,"Daging"))
assert(not act(1,"Shape") and not act(1,"Boil") and not act(1,"Display"))
assert(act(2,"Daging"))
local ok,_,job = act(1,"Grind")
assert(ok and not act(2,"Grind") and not act(1,"Grind"))
assert(not service:complete(1,job,0))
service:cancel(1)
assert(not service:complete(1,job,100))
assert(inv.meat==config.MeatPacks-1)
for _,id in {"Grind","Shape","Boil"} do
	local success,_,token = act(2,id)
	assert(success and service:complete(2,token,100))
	assert(not service:complete(2,token,100) and not act(2,id))
end
service:cancel(2)
assert(act(3,"Daging") and service.hands[3].key=="Urat")
assert(act(3,"Display") and inv.bins.Urat.ready==config.Batch)
assert(act(1,"Display") and act(2,"Display"))
assert(orders.active[1].id~=orders.active[2].id and not act(3,"Display"))
assert(not act(1,"Pickup") and not act(3,"Pickup"))
for _=2,4 do assert(act(1,"Display")) end
assert(inv.bins.Urat.ready==4)
service:cancel(1)
assert(inv.bins.Urat.ready==8 and inv.bins.Urat.held==4)
assert(act(4,"Display"))
for i=2,#recipe.steps do
	assert(act(2,"Display") and act(4,"Display"))
end
assert(not act(4,"Display") and not act(3,"Pickup"))
assert(act(2,"Pickup") and not act(2,"Pickup") and act(4,"Pickup"))
assert(orders.completed==2 and inv.bins.Urat.ready==0)
assert(not act(3,"Display"))
for _,step in recipe.steps do
	local key = step.key
	assert(visibleCounts()[key]==initial[key]-2*step.amount+(if key=="Urat" then config.Batch else 0))
end
local tally=visibleCounts()
for _,key in {"Tahu","GorenganMekar","Garnish","Soun","Kuah","Mangkuk"} do
	assert(act(1,key) and not act(1,key))
	assert(act(1,"Display"))
	assert(visibleCounts()[key]==tally[key])
end
assert(act(1,"Soun")==false)
assert(act(1,"Tahu") and act(2,"Tahu"))
assert(act(1,"Display") and not act(2,"Display"))
service:cancel(2)
assert(visibleCounts().Tahu==tally.Tahu)
assert(next(service.locks)==nil and next(service.busy)==nil and next(orders.active)==nil)
return "OK: 4 workers, complete and cancelled batches, ticket contention, 2 deliveries, 6 refills, capacity race"
