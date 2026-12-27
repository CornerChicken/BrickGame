-- DataService: loads, holds, and saves each player's data.
--
-- Other server scripts use it like this:
--     local DataService = require(script.Parent.Services.DataService)
--     local data = DataService.Get(player)          -- read (don't edit the table directly!)
--     DataService.Increment(player, "Cash", 50)     -- change a number
--     DataService.Set(player, "Held", 0)            -- set a value
--
-- Changes go through Increment/Set so leaderstats stay in sync with the data.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local DataService = {}

local store = DataStoreService:GetDataStore(Config.DATASTORE_NAME)
local profiles = {} -- [Player] = data table

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------

local function deepCopy(t)
	local copy = {}
	for k, v in t do
		copy[k] = if type(v) == "table" then deepCopy(v) else v
	end
	return copy
end

-- Fills in any keys that exist in the template but are missing from `data`.
-- This is how old saves get new stats you add to Config.DEFAULT_DATA later.
local function reconcile(data, template)
	for k, v in template do
		if data[k] == nil then
			data[k] = if type(v) == "table" then deepCopy(v) else v
		elseif type(v) == "table" and type(data[k]) == "table" then
			reconcile(data[k], v)
		end
	end
	return data
end

-- DataStore calls can fail (Roblox outages, rate limits), so retry a few times
-- and wait a little longer after each failure.
local function retry(callback, attempts)
	for i = 1, attempts do
		local ok, result = pcall(callback)
		if ok then
			return true, result
		end
		warn(`[DataService] attempt {i} failed: {result}`)
		task.wait(2 ^ i)
	end
	return false, nil
end

local function keyFor(player)
	return "Player_" .. player.UserId
end

----------------------------------------------------------------------
-- Leaderstats (the stats on the player list)
----------------------------------------------------------------------

local function createLeaderstats(player, data)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats" -- must be exactly this name, lowercase
	for _, statName in Config.LEADERSTATS do
		local value = Instance.new("NumberValue")
		value.Name = statName
		value.Value = data[statName]
		value.Parent = folder
	end
	folder.Parent = player
end

local function updateLeaderstat(player, key, newValue)
	local folder = player:FindFirstChild("leaderstats")
	local stat = folder and folder:FindFirstChild(key)
	if stat then
		stat.Value = newValue
	end
end

----------------------------------------------------------------------
-- Load / save
----------------------------------------------------------------------

local function load(player)
	local ok, saved = retry(function()
		return store:GetAsync(keyFor(player))
	end, 3)

	if not ok then
		-- IMPORTANT: if loading fails we must NOT hand out default data.
		-- If we did, the next save would overwrite their real progress with zeros.
		player:Kick("Couldn't load your data. Please rejoin in a minute.")
		return
	end

	if not player.Parent then
		return -- they left while we were loading
	end

	local data = reconcile(saved or {}, Config.DEFAULT_DATA)
	profiles[player] = data
	createLeaderstats(player, data)

	player:SetAttribute("PullDistance", Config.Upgrades.Reach.ValueAt(data.Upgrades.Reach)) -- Set the player's pull distance based on their Reach upgrade
	player:SetAttribute("Power", Config.Upgrades.Power.ValueAt(data.Upgrades.Power)) -- Set player's power
	player:SetAttribute("Capacity", Config.Upgrades.Capacity.ValueAt(data.Upgrades.Capacity)) -- Set player's capacity
end

local function save(player)
	local data = profiles[player]
	if not data then
		return
	end
	retry(function()
		-- UpdateAsync is safer than SetAsync: it reads-then-writes in one step.
		store:UpdateAsync(keyFor(player), function()
			return data
		end)
	end, 3)
end

----------------------------------------------------------------------
-- Public API
----------------------------------------------------------------------

function DataService.Get(player)
	return profiles[player] -- nil until loaded
end

function DataService.Set(player, key, value)
	local data = profiles[player]
	if not data then
		return
	end
	data[key] = value
	updateLeaderstat(player, key, value)
end

function DataService.Increment(player, key, amount)
	local data = profiles[player]
	if not data then
		return
	end
	DataService.Set(player, key, data[key] + amount)
end

function DataService.Start()
	Players.PlayerAdded:Connect(load)
	-- Players who joined before this script ran (common in Studio play tests)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end

	Players.PlayerRemoving:Connect(function(player)
		save(player)
		profiles[player] = nil
	end)

	-- Autosave, so a server crash loses at most AUTOSAVE_INTERVAL seconds of progress
	task.spawn(function()
		while true do
			task.wait(Config.AUTOSAVE_INTERVAL)
			for player in profiles do
				task.spawn(save, player)
			end
		end
	end)

	-- When the server shuts down, save everyone before it closes
	game:BindToClose(function()
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				save(player)
				pending -= 1
			end)
		end
		while pending > 0 do
			task.wait()
		end
	end)
end

return DataService
