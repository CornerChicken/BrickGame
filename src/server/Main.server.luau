-- Main: the only server Script. It starts each service in order.
-- Every other server file is a ModuleScript in Services/.

local Services = script.Parent.Services

local DataService = require(Services.DataService)

DataService.Start()

-- YOUR TURN (Milestone 1 in docs/PROGRESS.md):
-- local CollectService = require(Services.CollectService)
-- CollectService.Start()
