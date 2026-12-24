-- Jumlah cadangan dalam satuan produk; khusus Daging dalam paket mentah.
local batch = 8 -- Nilai awal: cukup untuk dua porsi.
return {
	Batch = batch,
	MaxTickets = 4,
	InteractionDelay = 0.45,
	Range = 5.8,
	Process = {
		Grind = { from = "Daging", to = "Adonan", seconds = 2.5, label = "Giling daging" },
		Shape = { from = "Adonan", to = "Mentah", seconds = 2, label = "Bentuk pentol" },
		Boil = { from = "Mentah", to = "Urat", seconds = 4, label = "Rebus pentol" },
	},
	Items = {
		Urat = { label = "Pentol urat", initial = 0, capacity = 64, low = 4, pack = batch, reserve = 0 },
		GorenganMekar = { label = "Gorengan mekar", initial = 12, capacity = 24, low = 3, pack = 6, reserve = 24 },
		Tahu = { label = "Tahu bakso", initial = 8, capacity = 16, low = 2, pack = 4, reserve = 24 },
		Soun = { label = "Soun", initial = 6, capacity = 9, low = 2, pack = 3, reserve = 24 },
		Kuah = { label = "Kuah", initial = 8, capacity = 16, low = 2, pack = 4, reserve = 24 },
		Garnish = { label = "Daun & bawang", initial = 8, capacity = 16, low = 2, pack = 4, reserve = 24 },
		Mangkuk = { label = "Mangkuk", initial = 16, capacity = 31, low = 4, pack = 5, reserve = 15 },
	},
	MeatPacks = 12,
	MeatLimit = 2, -- One sealed packet in each hand.
	-- Offset dunia dalam stud dari pusat model. Penanda berada di sisi kerja.
	Points = {
		Daging = { "Freezer", Vector3.new(1.7, 1.4, 0), "Buka freezer", "Freezer daging" },
		Tahu = { "Fridge", Vector3.new(0, 0, 1.8), "Ambil paket tahu", "Kulkas" },
		GorenganMekar = { "Ingredients", Vector3.new(1.3, 0, 1.7), "Ambil gorengan", "Rak bahan" },
		Soun = { "Pantry", Vector3.new(-1.3, 0, 0), "Ambil soun", "Rak kering" },
		Garnish = { "Assembly", Vector3.new(-1.3, 0, -1), "Ambil garnish", "Meja bumbu" },
		Mangkuk = { "Bowls", Vector3.new(1.3, 0, 0), "Ambil mangkuk bersih", "Rak cuci" },
		Kuah = { "Kuah", Vector3.new(0, 0, 1.4), "Ambil kuah", "Panci kuah" },
		Grind = { "Grind", Vector3.new(1.1, 0, 0), "Giling daging", "Penggiling" },
		Shape = { "Shape", Vector3.new(0, 0, 1), "Bentuk pentol", "Meja adonan" },
		Boil = { "Boil", Vector3.new(0, 0, 1.4), "Rebus pentol", "Panci bakso" },
		Register = { "Printer", Vector3.new(0, 0, -.5), "Cetak tiket", "Kasir" },
		Display = { "Display", Vector3.new(0, -.7, -1.75), "Ambil mangkuk", "Etalase" },
		Pickup = { "Pickup", Vector3.new(0, 0, -1.6), "Serahkan pesanan", "Pengambilan" },
	},
}
