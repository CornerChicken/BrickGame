local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local WallService = {}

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
end

return WallService