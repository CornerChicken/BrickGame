-- Stores information about the game, like default player data and upgrade costs.

local Config = {}

-- Bump the version ("_v2") only if you ever need to wipe everyone's saves.
Config.DATASTORE_NAME = "PlayerData_v1"
Config.AUTOSAVE_INTERVAL = 60 -- seconds

-- What a brand-new player starts with.
-- You can add new keys at any time: DataService fills missing keys into old saves automatically.
Config.DEFAULT_DATA = {
	Cash = 0,
	Bricks = 0, -- bricks currently carried
	TotalBricks = 0, -- lifetime stat
	Upgrades = { -- Levels
		Power = 0,
		Capacity = 0,
		Reach = 0,
	},
}

-- What appears on leaderboard. Keys must exist in DEFAULT_DATA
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
			return 5 + level * 2 + level * level
		end,
	},
	Reach = {
		DisplayName = "Longer Arms",
		BaseCost = 15,
		Growth = 1.18,
		ValueAt = function(level)
			return 3 + level * 1.5
		end,
	},
}

-- The Wall
Config.WALL_HEIGHT = 10
Config.WALL_WIDTH = 50
Config.BRICK_SIZE = Vector3.new(4, 2, 2)
Config.BRICK_TOUGHNESS = 5

-- Additional Stats
Config.REACH_ROWS = 3

function Config.GetUpgradeCost(upgradeName, currentLevel)
	local def = Config.Upgrades[upgradeName]
	return math.floor(def.BaseCost * def.Growth ^ currentLevel)
end

return Config
