local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)

local WallService = {}
local lastPull = {}

function isRowEmpty(folder, row)
    for _, brick in folder:GetChildren() do
        if brick:GetAttribute("Row") == row then return false end
    end
    return true
end

function dropRowsAbove(folder, row)
    for _, brick in folder:GetChildren() do
        if brick:GetAttribute("Row") > row then
            brick.Position = brick.Position - Vector3.new(0, Config.BRICK_SIZE.Y, 0)
            brick:SetAttribute("Row", brick:GetAttribute("Row") - 1)
        end
    end
end

function WallService.Start()
    local folder = Instance.new("Folder")
    folder.Name = "Wall"
    folder.Parent = workspace

    for row = 1, Config.WALL_HEIGHT do
        for column = 1, Config.WALL_WIDTH do
            local brick = Instance.new("Part")
            brick.Size = Config.BRICK_SIZE
            brick.Position = Vector3.new(column * Config.BRICK_SIZE.X, row * Config.BRICK_SIZE.Y - 1, 20)
            brick.Anchored = true
            brick:SetAttribute("Row", row) -- Allows us to find the row for reach later
            brick.Parent = folder
        end
    end

    local pullBrick = Instance.new("RemoteEvent")
    pullBrick.Name = "PullBrick"
    pullBrick.Parent = ReplicatedStorage
    
    pullBrick.OnServerEvent:Connect(function(player, brick)
        local data = DataService.Get(player)

        -- Check if player can pull this brick
        if typeof(brick) ~= "Instance" or brick.Parent ~= folder then return end
        if not brick:IsA("Part") then return end

        local row = brick:GetAttribute("Row")
        if row > Config.REACH_ROWS then return end
        if data == nil then return end

        local capacity = Config.Upgrades.Capacity.ValueAt(data.Upgrades.Capacity)
        if data.Bricks >= capacity then 
            print("Bag full")
            return
        end

        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then return end 
        local dist = (root.Position - brick.Position).Magnitude
        if dist > Config.Upgrades.Reach.ValueAt(data.Upgrades.Reach) + 5 then return end

        local now = os.clock()
        local holdTime = Config.BRICK_TOUGHNESS / (Config.Upgrades.Power.ValueAt(data.Upgrades.Power))
        if now - (lastPull[player] or 0) < holdTime * 0.8 then return end
        lastPull[player] = now

        DataService.Increment(player, "Bricks", 1)
        DataService.Increment(player, "TotalBricks", 1)
        brick:Destroy()
        if isRowEmpty(folder, row) then
            dropRowsAbove(folder, row)
        end
    end)
end

return WallService