local recipe = {
	name = "Bakso Urat Komplit",
	steps = {
		{ key = "Mangkuk", amount = 1 },
		{ key = "Urat", amount = 4 },
		{ key = "Soun", amount = 1 },
	},
	-- Retain the menu data for later stages; it is not part of this preparation.
	afterPreparation = {
		{ key = "Kuah", amount = 1 },
		{ key = "GorenganMekar", amount = 1 },
		{ key = "Tahu", amount = 1 },
		{ key = "Garnish", amount = 1 },
	},
}

-- Ticket guidance, independent of the order in which the player picks food.
recipe.amounts = {}
for _,step in recipe.steps do
	recipe.amounts[step.key]=step.amount
end
return recipe
