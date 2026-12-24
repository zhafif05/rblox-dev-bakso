-- Non-yielding ledger. Held portions still occupy their places until actually served.
local Inventory = {}
Inventory.__index = Inventory

function Inventory.new(config)
	local self = setmetatable({ config = config, bins = {}, meat = config.MeatPacks, returns = {} }, Inventory)
	for key, item in config.Items do
		assert(item.pack > 0 and item.capacity >= item.pack and item.initial <= item.capacity)
		self.bins[key] = { ready = item.initial, reserve = item.reserve, held = 0, used = 0 }
	end
	return self
end

function Inventory:take(key,fresh)
	if key == "Daging" then
		if not fresh and #self.returns > 0 then return table.remove(self.returns) end
		if self.meat < 1 then return nil, "Daging habis" end
		self.meat -= 1
		return { key = key, count = self.config.Batch, packs = 1 }
	end
	local bin, item = self.bins[key], self.config.Items[key]
	if key == "Urat" or not bin then return nil, "Bahan tidak tersedia" end
	if bin.reserve < item.pack then return nil, "Cadangan habis" end
	if bin.ready + bin.used + item.pack > item.capacity then return nil, "Baki belum muat satu paket" end
	bin.reserve -= item.pack
	return { key = key, count = item.pack }
end

function Inventory:putBack(carry)
	if carry.key == "Daging" then
		self.meat += carry.packs or 1
	elseif carry.key == "Adonan" or carry.key == "Mentah" or carry.key == "Urat" then
		-- Recover unfinished batches at their actual stage, never as fresh meat.
		table.insert(self.returns, carry)
	else
		self.bins[carry.key].reserve += carry.count
	end
end

function Inventory:deposit(carry)
	local bin, item = self.bins[carry.key], self.config.Items[carry.key]
	if not bin then return false, "Selesaikan proses pentol dulu" end
	-- A double batch can be deposited one complete packet at a time.
	local room=item.capacity-bin.ready-bin.used
	if carry.key=="Urat" and (carry.packs or 1)>1 and room<carry.count and room>=self.config.Batch then
		bin.ready+=self.config.Batch
		carry.count-=self.config.Batch
		carry.packs-=1
		return true,`Pentol +{self.config.Batch} • sisa {carry.count} dibawa`,true
	end
	if bin.ready + bin.used + carry.count > item.capacity then
		return false, "Baki penuh • kembalikan dengan F"
	end
	bin.ready += carry.count
	return true, item.label .. " +" .. carry.count
end

function Inventory:reserve(steps)
	local needs = {}
	for _, step in steps do
		local key = step.key
		local bin = self.bins[key]
		needs[key] = (needs[key] or 0) + step.amount
		if bin.ready - bin.held < needs[key] then
			return false, self.config.Items[key].label .. " kurang • isi etalase dulu"
		end
	end
	for key, n in needs do self.bins[key].held += n end
	return true
end

function Inventory:addToBowl(step)
	local bin = self.bins[step.key]
	assert(bin.held >= step.amount and bin.ready >= step.amount)
	bin.held -= step.amount
	bin.ready -= step.amount
	bin.used += step.amount
end

function Inventory:finish(steps, progress, cancel)
	for index, step in steps do
		local bin = self.bins[step.key]
		if index <= progress then
			bin.used -= step.amount
			if cancel then bin.ready += step.amount end
		else
			bin.held -= step.amount
		end
	end
end

return Inventory
