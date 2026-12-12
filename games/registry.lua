local R = {}

R.list = {
	{
		name = "Blox Fruits",
		icon = "⁜",
		feats = "45 features",
		image = "rbxthumb://type=GameIcon&id=994732206&w=150&h=150",
		ids = { 2753915549, 4442272183, 7449423635, 85211729168715, 79091703265657, 100117331123089 },
		gameId = 994732206,
		nameMatch = "blox fruits",
		cats = { Popular = true, Combat = true, Simulation = true },
		file = "games/bloxfruits.lua",
	},
	{
		name = "Adopt Me",
		icon = "⁜",
		feats = "Status / Rewards",
		ids = { 920587237 },
		gameId = 383310974,
		nameMatch = "adopt me",
		cats = { Popular = true, Simulation = true },
		file = "games/adoptme.lua",
	},
	{
		name = "Car Dealership",
		icon = "⁜",
		feats = "5 features",
		ids = { 1554960397 },
		nameMatch = "car dealership",
		cats = { Popular = true, Tycoon = true },
		file = "games/cardealership.lua",
	},
}

function R.detect(gameName)
	gameName = string.lower(gameName or "")
	for _, g in ipairs(R.list) do
		if g.ids then
			for _, id in ipairs(g.ids) do
				if id == game.PlaceId then return g end
			end
		end
		if g.gameId and game.GameId == g.gameId then return g end
		if g.nameMatch and gameName ~= "" and string.find(gameName, g.nameMatch, 1, true) then return g end
	end
	return nil
end

return R
