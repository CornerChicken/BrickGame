local camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local player = game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")

local wallFolder = workspace:WaitForChild("Wall")
local pullBrick = ReplicatedStorage:WaitForChild("PullBrick")

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.FilterDescendantsInstances = { wallFolder }

local highlight = Instance.new("Highlight")
highlight.FillTransparency = 1
highlight.Parent = workspace

local target = nil

-- highlight bricks
RunService.RenderStepped:Connect(function()
    target = nil
    local origin = camera.CFrame.Position
    local direction = camera.CFrame.LookVector
    local distance = player:GetAttribute("PullDistance") or Config.Upgrades.Reach.ValueAt(0)

    local result = workspace:Raycast(origin, direction * distance, raycastParams)   

    if result then
        local brick = result.Instance
        local row = brick:GetAttribute("Row")
        if row <= Config.REACH_ROWS then
            target = brick
            highlight.Adornee = result.Instance
            highlight.Enabled = true
        else
            highlight.Enabled = false
        end
    else
        highlight.Enabled = false
    end
end)

-- Pull UI 
local gui = Instance.new("ScreenGui")
gui.Parent = player:WaitForChild("PlayerGui")

local barBackground = Instance.new("Frame")
barBackground.AnchorPoint = Vector2.new(0.5, 0.5) -- Position from center
barBackground.Position = UDim2.fromScale(0.5, 0.5) -- Middle of screen
barBackground.Size = UDim2.fromOffset(200, 12) -- width, height
barBackground.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
barBackground.Parent = gui

local barFill = Instance.new("Frame")
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = Color3.fromRGB(95, 163, 240)
barFill.Parent = barBackground

-- E key pull 
local pulling = false
local progress = 0
local lastTarget = nil

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.E and not gameProcessed then
        pulling = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.E then
        pulling = false
    end
end)

RunService.RenderStepped:Connect(function(dt)
    local power = player:GetAttribute("Power") or Config.Upgrades.Power.ValueAt(0)
    local holdTime = Config.BRICK_TOUGHNESS / power

    if target ~= lastTarget then -- Make sure we reset progress for new target
        lastTarget = target
        progress = 0
    end
    if pulling and target then
        progress += dt
    else
        progress = 0
    end
    if progress >= holdTime then
        print("Pulled")
        progress = 0
        pullBrick:FireServer(target)
    end
    barFill.Size = UDim2.fromScale(progress/holdTime, 1)
end)