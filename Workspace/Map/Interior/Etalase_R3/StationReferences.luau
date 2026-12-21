-- Paths below start at Workspace.Map.Interior. No inventory counts come from the models.
local counter = "CashierFurniture.Counter_Cashier."
local kitchen = "KitchenEquipment."
local storage = "StorageFurniture."

return {
	Stations = {
		Register = counter .. "Register_Cashier",
		Printer = counter .. "Printer_Order",
		Pickup = counter .. "Tray_Pickup",
		Display = counter .. "DisplayCase_Bakso",
		Freezer = storage .. "Storage_Freezer",
		Fridge = storage .. "Fridge_Storage",
		Ingredients = storage .. "Rack_Ingredients",
		Pantry = storage .. "Rack_Pantry",
		Bowls = "CleaningEquipment.Rack_CleanBowls",
		Grind = kitchen .. "Bench_Grinder.Station_Grinder",
		Shape = kitchen .. "Station_Shaping.Set_Shaping",
		Boil = kitchen .. "Station_Boiling.Pot_Bakso",
		Kuah = kitchen .. "Stove_Broth.Pot_Kuah",
		Assembly = kitchen .. "Station_Assembly.Set_Garnish",
	},
	-- R3 keeps the existing names of the four trays, even when the menu label differs.
	-- Stock meshes in Studio use one Unit_NN model per item, except garnish.
	Display = {
		Urat = { path = counter .. "Tray_Urat" },
		GorenganMekar = { path = counter .. "Tray_Pangsit" },
		Tahu = { path = counter .. "Tray_Tahu" },
		Soun = { path = counter .. "Tray_Mi" },
		Mangkuk = { path = counter .. "Shelf_DisplayBowls" },
		Garnish = {
			path = kitchen .. "Station_Assembly.Set_Garnish",
			-- Only these additional display bowls require R3.
			visuals = {
				{ path = counter .. "Wadah_DaunBawang", contents = "Isi_DaunBawang" },
				{ path = counter .. "Wadah_BawangGoreng", contents = "Isi_BawangGoreng" },
			},
		},
	},
}
