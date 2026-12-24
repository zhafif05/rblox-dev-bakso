-- Run from the Studio server during Play. Uses isolated state, no live inventory edits.
local server = game.ServerScriptService.Warung
local shared = game.ReplicatedStorage.Warung
local config = require(shared.DisplayStockConfig)
local recipe = require(shared.RecipeConfig)
local profiles = require(shared.BowlConfig).Ingredients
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
assert(act(1,"Display"))
assert(service:cancel(1))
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
local function bowl(worker)
	assert(act(worker,"Display"))
	local ticket=orders.active[worker]
	assert(orders:take(worker,ticket) and orders:place(worker,ticket))
	ticket.phase="IDLE"
	return ticket
end
local first=bowl(1)
local second=bowl(2)
assert(first.id~=second.id)
assert(not act(1,"Pickup") and not act(3,"Pickup"))
assert(not act(1,"Display") and not orders:take(1,first))
assert(orders:select(1,first,"Urat",profiles))
assert(orders:take(1,first) and not orders:take(1,first))
assert(inv.bins.Urat.ready==7)
service:cancel(1)
assert(inv.bins.Urat.ready==8 and inv.bins.Urat.held==0)
assert(not orders:place(1,first))
bowl(4)
for _,key in {"Soun","Urat","Urat","Urat","Urat"} do
	for _,worker in {2,4} do
		local ticket=orders.active[worker]
		assert(orders:select(worker,ticket,key,profiles))
		assert(not orders:take(3,ticket))
		assert(orders:take(worker,ticket))
		assert(not orders:take(worker,ticket))
		assert(orders:place(worker,ticket))
		assert(not orders:place(worker,ticket))
	end
end
assert(not act(4,"Display") and not act(3,"Pickup"))
assert(second.count==4 and second.counts.Soun==1 and not orders:take(2,second))
assert(not act(2,"Pickup") and not act(4,"Pickup"))
assert(orders.completed==0 and inv.bins.Urat.ready==0)
assert(inv.bins.Kuah.ready==config.Items.Kuah.initial and inv.bins.Kuah.held==0)
local third=bowl(3)
assert(not orders:select(3,third,"Urat",profiles))
service:cancel(3)
service:cancel(2)
service:cancel(4)
assert(inv.bins.Urat.ready==8 and inv.bins.Urat.used==0)
for key,total in visibleCounts() do assert(total==initial[key]+(if key=="Urat" then config.Batch else 0)) end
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
return "OK: 4 workers, concurrent reservations, in-flight cancel, stale and duplicate events rejected, 2 bowls, no broth or handoff, 6 refills"
