local Cooking = {}
Cooking.__index = Cooking

function Cooking.new(inventory, orders)
	return setmetatable({
		inventory = inventory, orders = orders, hands = {}, locks = {}, busy = {},
	}, Cooking)
end

function Cooking:stop(player)
	local job = self.busy[player]
	if job then
		self.locks[job.station] = nil
		self.busy[player] = nil
	end
end

function Cooking:cancel(player)
	self:stop(player)
	local carry = self.hands[player]
	if carry then
		self.inventory:putBack(carry)
		self.hands[player] = nil
		return true, "Bawaan dikembalikan"
	end
	return self.orders:finish(player, true)
end

function Cooking:complete(player, job, now)
	-- A stale completion must not operate on a later batch.
	if not job or self.busy[player] ~= job or self.hands[player] ~= job.batch
		or self.locks[job.station] ~= player or now < job.deadline then return false end
	job.batch.key = job.to
	self:stop(player)
	return true
end

function Cooking:interact(player, station, now)
	if station == "Cancel" then return self:cancel(player) end
	if self.busy[player] then return false, "Proses masih berlangsung" end
	local carry = self.hands[player]
	local order = self.orders.active[player]
	if station == "Display" then
		if not carry then return self.orders:step(player) end
		local ok, msg = self.inventory:deposit(carry)
		if ok then self.hands[player] = nil end
		return ok, msg
	elseif station == "Register" then
		return self.orders:printTicket()
	elseif station == "Pickup" then
		return self.orders:finish(player, false)
	end
	local process = self.inventory.config.Process[station]
	if process then
		if not carry or carry.key ~= process.from then return false, "Bahan belum sesuai" end
		if self.locks[station] then return false, "Stasiun sedang dipakai" end
		local job = { station = station, batch = carry, to = process.to, deadline = now + process.seconds }
		self.busy[player] = job
		self.locks[station] = player
		return true, process.label, job
	end
	if carry or order then return false, "Selesaikan bawaan dulu" end
	local item, msg = self.inventory:take(station)
	if not item then return false, msg end
	self.hands[player] = item
	return true, "Bawaan diambil"
end

return Cooking
