# NongTraiHubb-- NongTraiHub.lua
-- Giao dien tieng Viet cho Greedy Growers.
-- Cac nut hien tai chi bat/tat trang thai giao dien, chua dieu khien game.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("NongTraiHub")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "NongTraiHub"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(330, 390)
main.Position = UDim2.new(0.5, -165, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(22, 25, 32)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 170, 220)
stroke.Thickness = 1.5
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 0, 48)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "NONG TRAI HUB"
title.TextColor3 = Color3.fromRGB(75, 205, 255)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -24, 0, 20)
subtitle.Position = UDim2.fromOffset(12, 43)
subtitle.BackgroundTransparency = 1
subtitle.Text = "GREEDY GROWERS | BAN TIENG VIET"
subtitle.TextColor3 = Color3.fromRGB(165, 175, 190)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = main

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(32, 30)
closeButton.Position = UDim2.new(1, -42, 0, 10)
closeButton.BackgroundColor3 = Color3.fromRGB(155, 55, 65)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.TextSize = 14
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = main
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 8)

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 69)
divider.BackgroundColor3 = Color3.fromRGB(55, 65, 78)
divider.BorderSizePixel = 0
divider.Parent = main

local listFrame = Instance.new("Frame")
listFrame.Size = UDim2.new(1, -24, 1, -94)
listFrame.Position = UDim2.fromOffset(12, 82)
listFrame.BackgroundTransparency = 1
listFrame.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = listFrame

local states = {}
local function addToggle(label, order)
    states[label] = false
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 40)
    button.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
    button.BorderSizePixel = 0
    button.TextColor3 = Color3.fromRGB(240, 244, 250)
    button.TextSize = 13
    button.Font = Enum.Font.GothamMedium
    button.LayoutOrder = order
    button.Parent = listFrame
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    local function refresh()
        button.Text = label .. "   [" .. (states[label] and "BAT" or "TAT") .. "]"
        button.BackgroundColor3 = states[label]
            and Color3.fromRGB(0, 115, 165)
            or Color3.fromRGB(43, 49, 60)
    end

    button.Activated:Connect(function()
        states[label] = not states[label]
        refresh()
    end)
    refresh()
end

addToggle("Tu dong mua hat giong", 1)
addToggle("Tu dong trong cay", 2)
addToggle("Tu dong thu hoach", 3)
addToggle("Thu gom cay chet", 4)
addToggle("Tu dong nhan hang o cho", 5)
addToggle("Tu dong kiem tra cho", 6)

local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, -24, 0, 25)
note.Position = UDim2.new(0, 12, 1, -28)
note.BackgroundTransparency = 1
note.Text = "Giao dien mau - nut chua thuc hien tac vu trong game"
note.TextColor3 = Color3.fromRGB(150, 160, 175)
note.TextSize = 9
note.Font = Enum.Font.Gotham
note.Parent = main

closeButton.Activated:Connect(function()
    gui:Destroy()
end)

-- Keo menu bang chuot hoac cam ung
local dragging = false
local dragInput, dragStart, startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

print("[NongTraiHub] Da mo giao dien tieng Viet.")
