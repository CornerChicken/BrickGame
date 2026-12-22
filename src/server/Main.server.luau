-- Main: the only server Script. It starts each service in order.
-- Every other server file is a ModuleScript in Services/.

local Services = script.Parent.Services

local DataService = require(Services.DataService)
local WallService = require(Services.WallService)

DataService.Start()

WallService.Start()