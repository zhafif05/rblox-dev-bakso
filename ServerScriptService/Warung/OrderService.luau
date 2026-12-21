local Orders = {}
Orders.__index = Orders

function Orders.new(inventory, recipe)
	return setmetatable({
		inventory = inventory, recipe = recipe, queue = {}, active = {},
		issued = 0, completed = 0,
	}, Orders)
end

function Orders:printTicket()
	if self.issued - self.completed >= self.inventory.config.MaxTickets then
		return false, "Antrean penuh"
	end
	self.issued += 1
	table.insert(self.queue, self.issued)
	return true, "Tiket #" .. self.issued .. " • " .. self.recipe.name
end

function Orders:step(player)
	local ticket = self.active[player]
	local steps = self.recipe.steps
	if not ticket then
		if not self.queue[1] then return false, "Cetak tiket di kasir dulu" end
		local ok, reason = self.inventory:reserve(steps)
		if not ok then return false, reason end
		ticket = { id = table.remove(self.queue, 1), progress = 0 }
		self.active[player] = ticket
	end
	local step = steps[ticket.progress + 1]
	if not step then return false, "Serahkan ke baki pengambilan" end
	self.inventory:addToBowl(step)
	ticket.progress += 1
	return true, self.inventory.config.Items[step.key].label .. " ×" .. step.amount
end

function Orders:finish(player, cancel)
	local ticket = self.active[player]
	if not ticket then return false, "Belum ada mangkuk" end
	if not cancel and ticket.progress ~= #self.recipe.steps then return false, "Pesanan belum lengkap" end
	self.inventory:finish(self.recipe.steps, ticket.progress, cancel)
	self.active[player] = nil
	if cancel then
		table.insert(self.queue, 1, ticket.id)
		return true, "Bahan kembali • tiket mengantre"
	end
	self.completed += 1
	return true, "Tiket #" .. ticket.id .. " selesai"
end

return Orders
