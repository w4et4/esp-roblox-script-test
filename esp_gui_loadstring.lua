-- Roblox ESP GUI Script
-- Features:
-- Toggle ESP on/off
-- Change highlight color
-- Clean draggable GUI

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local espEnabled = false
local espColor = Color3.fromRGB(255, 0, 0)
local highlights = {}

local function removeESP(player)
    if highlights[player] then
        highlights[player]:Destroy()
        highlights[player] = nil
    end
end

local function applyESP(player)
    if player == LocalPlayer then return end
    if not player.Character then return end

    removeESP(player)

    local highlight = Instance.new("Highlight")
    highlight.Name = "ESPHighlight"
    highlight.FillColor = espColor
    highlight.OutlineColor = Color3.new(1,1,1)
    highlight.FillTransparency = 0.35
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = player.Character

    highlights[player] = highlight
end

local function refreshESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if espEnabled then
            applyESP(player)
        else
            removeESP(player)
        end
    end
end

local function updateColors()
    for _, highlight in pairs(highlights) do
        highlight.FillColor = espColor
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if espEnabled then
            applyESP(player)
        end
    end)
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if espEnabled then
            applyESP(player)
        end
    end)
end)

Players.PlayerRemoving:Connect(removeESP)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "ESPGui"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 220)
frame.Position = UDim2.new(0.5, -140, 0.5, -110)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner", frame)
corner.CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "ESP Controller"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0.8, 0, 0, 40)
toggle.Position = UDim2.new(0.1, 0, 0, 60)
toggle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
toggle.TextColor3 = Color3.new(1,1,1)
toggle.Text = "ESP: OFF"
toggle.Font = Enum.Font.GothamBold
toggle.TextScaled = true
toggle.Parent = frame
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 10)

local preview = Instance.new("Frame")
preview.Size = UDim2.new(0, 60, 0, 60)
preview.Position = UDim2.new(0.5, -30, 0, 120)
preview.BackgroundColor3 = espColor
preview.Parent = frame
Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 10)

local colors = {
    Color3.fromRGB(255,0,0),
    Color3.fromRGB(0,255,0),
    Color3.fromRGB(0,170,255),
    Color3.fromRGB(255,255,0),
    Color3.fromRGB(255,0,255)
}

for i, color in ipairs(colors) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 36, 0, 36)
    button.Position = UDim2.new(0.1 + ((i-1)*0.17), 0, 0, 190)
    button.BackgroundColor3 = color
    button.Text = ""
    button.Parent = frame
    Instance.new("UICorner", button).CornerRadius = UDim.new(1,0)

    button.MouseButton1Click:Connect(function()
        espColor = color
        preview.BackgroundColor3 = color
        updateColors()
    end)
end

toggle.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    toggle.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    refreshESP()
end)

-- Dragging
local dragging = false
local dragStart, startPos

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Example loadstring wrapper:
-- loadstring(game:HttpGet("YOUR_RAW_SCRIPT_URL_HERE"))()
