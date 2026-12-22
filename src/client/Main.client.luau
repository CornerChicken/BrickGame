local camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local player = game.Players.LocalPlayer

local wallFolder = workspace:WaitForChild("Wall")

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.FilterDescendantsInstances = { wallFolder }

local highlight = Instance.new("Highlight")
highlight.FillTransparency = 1
highlight.Parent = workspace

RunService.RenderStepped:Connect(function()
    local origin = camera.CFrame.Position
    local direction = camera.CFrame.LookVector
    local distance = player:GetAttribute("PullDistance") or Config.Upgrades.Reach.ValueAt(0)

    local result = workspace:Raycast(origin, direction * distance, raycastParams)   

    if result then
        highlight.Adornee = result.Instance
        highlight.Enabled = true
    else
        highlight.Enabled = false
    end
end)
