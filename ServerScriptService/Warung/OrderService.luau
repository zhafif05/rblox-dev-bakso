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
	if self.active[player] then return false, "Mangkuk sudah dipegang" end
	if not self.queue[1] then return false, "Cetak tiket di kasir dulu" end
	local units={{key="Mangkuk",amount=1}}
	local ok, reason = self.inventory:reserve(units)
	if not ok then return false, reason end
	self.active[player] = {id=table.remove(self.queue,1), progress=0, state="EMPTY", count=0,
		units=units,counts={},contents={},revision=0,phase="BOWL"}
	return true, "Ambil mangkuk"
end

function Orders:select(player,ticket,key,profiles)
	if self.active[player]~=ticket or ticket.phase~="IDLE" or ticket.pending or #ticket.units~=ticket.progress then return false end
	local profile=profiles[key]
	if not profile then return false end
	if (ticket.counts[key] or 0)>=profile.limit then return false,"Porsi "..profile.label.." sudah penuh" end
	local step={key=key,amount=1}
	local ok,message=self.inventory:reserve({step})
	if not ok then return false,message end
	table.insert(ticket.units,step)
	return true
end

function Orders:take(player,ticket)
	if self.active[player]~=ticket or ticket.pending or ticket.state=="READY_FOR_BROTH" then return false end
	local index=ticket.progress+1
	local step=ticket.units[index]
	if not step then return false end
	self.inventory:addToBowl(step)
	ticket.pending = index
	return true
end

function Orders:putBack(player,ticket)
	if self.active[player]~=ticket or not ticket.pending or ticket.pending==1 then return false end
	local step=table.remove(ticket.units)
	self.inventory:finish({step},1,true)
	ticket.pending=nil
	return true
end

function Orders:place(player,ticket)
	if self.active[player]~=ticket or not ticket.pending then return false end
	local index=ticket.pending
	ticket.progress, ticket.pending = index,nil
	local key=ticket.units[index].key
	ticket.counts[key]=(ticket.counts[key] or 0)+1
	if key~="Mangkuk" then table.insert(ticket.contents,key) end
	if key=="Mangkuk" then
		ticket.state = "BOWL_HELD"
	elseif key=="Urat" then
		ticket.count += 1
		ticket.state = `MEATBALLS_{ticket.count}_OF_{self.recipe.amounts.Urat}`
	elseif key=="Soun" then
		ticket.state = "VERMICELLI_ADDED"
	else
		ticket.state = string.upper(key).."_ADDED"
	end
	return true
end

function Orders:canServe(player,ticket)
	return ticket~=nil and self.active[player]==ticket and ticket.state=="BROTH_ADDED"
		and ticket.phase=="READY" and not ticket.pending and ticket.progress==#ticket.units
		and ticket.counts.Mangkuk==1 and ticket.counts.Kuah==1 and #ticket.contents>0
end

function Orders:finish(player, cancel, expected)
	local ticket = self.active[player]
	if not ticket then return false, "Belum ada mangkuk" end
	if not cancel and not self:canServe(player,expected) then return false,"Pesanan belum siap" end
	self.inventory:finish(ticket.units, ticket.pending or ticket.progress, cancel)
	self.active[player] = nil
	if not cancel then
		ticket.state="SERVED"
		self.completed+=1
		return true,`Tiket #{ticket.id} diserahkan • {self.completed} selesai`
	end
	table.insert(self.queue, 1, ticket.id)
	return true, "Bahan kembali • tiket mengantre"
end

return Orders
