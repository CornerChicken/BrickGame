-- Main: the only server Script. It starts each service in order.
-- Every other server file is a ModuleScript in Services/.

local Services = script.Parent.Services

local DataService = require(Services.DataService)
local WallService = require(Services.WallService)

DataService.Start()

WallService.Start()

-- Testing Purposes
if game:GetService("RunService"):IsStudio() then
    game:GetService("Players").PlayerAdded:Connect(function(player)
        player.Chatted:Connect(function(msg)
            if msg == "reset" then
                DataService.Set(player, "Bricks", 0)
                print("Bricks reset")
            end
        end)
    end)
end