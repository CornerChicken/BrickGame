-- Config: every tunable number in the game lives here.
-- It's in ReplicatedStorage so the client can read it too (e.g. to show upgrade prices in the UI).
-- The server still makes every real decision; the client only uses this for display.

local Config = {}

-- Bump the version ("_v2") only if you ever need to wipe everyone's saves.
Config.DATASTORE_NAME = "PlayerData_v1"
Config.AUTOSAVE_INTERVAL = 60 -- seconds

-- What a brand-new player starts with.
-- You can add new keys at any time: DataService fills missing keys into old saves automatically.
Config.DEFAULT_DATA = {
	Cash = 0,
	Bricks = 0, -- bricks currently carried (not sold yet)
	TotalBricks = 0, -- lifetime stat: the "1 million" counter
	Upgrades = {
		Power = 0,
		Capacity = 0,
	},
}

-- Which top-level keys show on the player list (the leaderboard in the top right corner).
Config.LEADERSTATS = { "Cash", "TotalBricks" }

-- Upgrades: cost = BaseCost * Growth ^ currentLevel
Config.Upgrades = {
	Power = {
		DisplayName = "Stronger Grip",
		BaseCost = 10,
		Growth = 1.15,
		-- hold time for a brick = brick Toughness / Power
		ValueAt = function(level)
			return 1 + level * 0.25
		end,
	},
	Capacity = {
		DisplayName = "Bigger Bag",
		BaseCost = 25,
		Growth = 1.2,
		ValueAt = function(level)
			return 10 + level * 10
		end,
	},
}

function Config.GetUpgradeCost(upgradeName, currentLevel)
	local def = Config.Upgrades[upgradeName]
	return math.floor(def.BaseCost * def.Growth ^ currentLevel)
end

return Config
