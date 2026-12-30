-- NongTraiHub.lua
-- Giao dien tieng Viet cho Greedy Growers (co callback + loop nen + khung Handlers)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "NongTraiHub"
local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local running = true
local states = {}
local connections = {}

local function trackConn(conn)
	table.insert(connections, conn)
	return conn
end

-- Khung xu ly logic tung chuc nang (thay bang Remote/path thuc te cua game neu can)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function findRemote(name)
	for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
		if v.Name == name and (v:IsA("RemoteEvent") or v:IsA("RemoteFunction")) then
			return v
		end
	end
	return nil
end

local function safeCall(name, ...)
	local r = findRemote(name)
	if not r then
		warn("[NongTraiHub] Khong tim thay Remote:", name)
		return nil
	end
	local args = {...}
	local ok, res = pcall(function()
		if r:IsA("RemoteFunction") then
			return r:InvokeServer(table.unpack(args))
		else
			r:FireServer(table.unpack(args))
			return true
		end
	end)
	if not ok then
		warn("[NongTraiHub] Loi goi", name, res)
	end
	return res
end
local SEED_LIST = {
"Pie",
"Apple",
"Coconut",
"Hạt giống thông"
}
local Handlers = {
	buy_seed = function()
		local unpackFn = table.unpack or unpack
		local Players = game:GetService("Players")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local lp = Players.LocalPlayer

		local seeds, seen = {}, {}
		local function addSeed(val)
			if type(val) == "string" and val ~= "" and not seen[val] then
				seen[val] = true
				table.insert(seeds, val)
			end
		end

		for _, container in ipairs({lp and lp:FindFirstChild("Backpack"), lp and lp.Character}) do
			if container then
				for _, tool in ipairs(container:GetChildren()) do
					if tool:IsA("Tool") then
						addSeed(tool.Name)
						addSeed(tool:GetAttribute("Seed"))
						addSeed(tool:GetAttribute("SeedName"))
					end
				end
			end
		end

		for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
			if d:IsA("StringValue") and string.find(string.lower(d.Name), "seed") then
				addSeed(d.Value)
			end
		end

		for _, fallback in ipairs({"Oak", "Oak Seed", "oak", "Seed_1", "1"}) do
			addSeed(fallback)
		end

		for _, s in ipairs(seeds) do
			local attempts = {
				{"BuySeed", s},
				{"BuySeed", s, 1},
				{"BuySeed", 1, s},
				{"BuySeed", {Seed = s, Amount = 1}},
				{"BuySeed", {name = s, amount = 1}},
			}
			for _, callArgs in ipairs(attempts) do
				local ok, res = pcall(safeCall, unpackFn(callArgs))
				if ok and res ~= nil and res ~= false then
					warn("[NongTraiHub] BuySeed OK voi:", s)
					return res
				end
			end
		end

		warn("[NongTraiHub] BuySeed chua khop. Seeds:", table.concat(seeds, ", "))
	end,
	plant_crop = function()
		local unpackFn = table.unpack or unpack
		local lp = game:GetService("Players").LocalPlayer
		local char = lp and lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local cf = root and root.CFrame
		local pos = root and root.Position
		local plot = safeCall("GetMyPlot")

		local equippedName
		if char then
			for _, child in ipairs(char:GetChildren()) do
				if child:IsA("Tool") then
					equippedName = child.Name
					break
				end
			end
		end

		local calls = {
			{"PlantTree"},
			equippedName and {"PlantTree", equippedName} or nil,
			pos and {"PlantTree", pos} or nil,
			cf and {"PlantTree", cf} or nil,
			plot and {"PlantTree", plot} or nil,
			(plot and pos) and {"PlantTree", plot, pos} or nil,
			(plot and cf) and {"PlantTree", plot, cf} or nil,
			(equippedName and pos) and {"PlantTree", equippedName, pos} or nil,
			(equippedName and cf) and {"PlantTree", equippedName, cf} or nil,
		}

		for _, callArgs in ipairs(calls) do
			if callArgs then
				local ok, res = pcall(safeCall, unpackFn(callArgs))
				if ok and res ~= nil and res ~= false then
					warn("[NongTraiHub] PlantTree OK voi:", tostring(callArgs[2]))
					return res
				end
			end
		end

		warn("[NongTraiHub] PlantTree chua khop. Tool:", tostring(equippedName), "Plot:", tostring(plot))
	end,
	harvest_crop = function()
		safeCall("SellAll")
	end,
	clear_dead = function()
		safeCall("CollectDeadTree")
	end,
	claim_market = function()
		safeCall("Claim")
		safeCall("ClaimRequestReward")
		safeCall("ClaimCompletionReward")
	end,
	check_market = function()
		safeCall("OpenMarketStands")
	end,
}

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(330, 410)
main.Position = UDim2.new(0.5, -165, 0.5, -205)
main.BackgroundColor3 = Color3.fromRGB(22, 25, 32)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 170, 220)
stroke.Thickness = 1.5
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -92, 0, 44)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "NONG TRAI HUB"
title.TextColor3 = Color3.fromRGB(75, 205, 255)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -92, 0, 20)
subtitle.Position = UDim2.fromOffset(12, 41)
subtitle.BackgroundTransparency = 1
subtitle.Text = "GREEDY GROWERS | BAN TIENG VIET"
subtitle.TextColor3 = Color3.fromRGB(165, 175, 190)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = main

local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.fromOffset(32, 30)
minimizeButton.Position = UDim2.new(1, -78, 0, 10)
minimizeButton.BackgroundColor3 = Color3.fromRGB(52, 62, 78)
minimizeButton.Text = "-"
minimizeButton.TextColor3 = Color3.new(1, 1, 1)
minimizeButton.TextSize = 16
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.Parent = main
Instance.new("UICorner", minimizeButton).CornerRadius = UDim.new(0, 8)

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
divider.Position = UDim2.fromOffset(12, 67)
divider.BackgroundColor3 = Color3.fromRGB(55, 65, 78)
divider.BorderSizePixel = 0
divider.Parent = main

local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -24, 1, -104)
listFrame.Position = UDim2.fromOffset(12, 78)
listFrame.BackgroundTransparency = 1
listFrame.BorderSizePixel = 0
listFrame.ScrollBarThickness = 4
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = listFrame

local function addToggle(key, label, order, onToggle)
	states[key] = false

	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -6, 0, 40)
	button.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
	button.BorderSizePixel = 0
	button.TextColor3 = Color3.fromRGB(240, 244, 250)
	button.TextSize = 13
	button.Font = Enum.Font.GothamMedium
	button.LayoutOrder = order
	button.Parent = listFrame
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

	local function refresh()
		local active = states[key]
		button.Text = label .. "   [" .. (active and "BAT" or "TAT") .. "]"
		button.BackgroundColor3 = active
			and Color3.fromRGB(0, 115, 165)
			or Color3.fromRGB(43, 49, 60)
	end

	trackConn(button.Activated:Connect(function()
		states[key] = not states[key]
		refresh()
		if onToggle then
			task.spawn(onToggle, states[key])
		end
	end))

	refresh()
end

local function startLoop(key, interval, fn)
	task.spawn(function()
		while running do
			if states[key] then
				local ok, err = pcall(fn)
				if not ok then
					warn(("[NongTraiHub] Loi %s: %s"):format(key, tostring(err)))
				end
			end
			task.wait(interval)
		end
	end)
end

addToggle("buy_seed", "Tu dong mua hat giong", 1)
addToggle("plant_crop", "Tu dong trong cay", 2)
addToggle("harvest_crop", "Tu dong thu hoach", 3)
addToggle("clear_dead", "Thu gom cay chet", 4)
addToggle("claim_market", "Tu dong nhan hang o cho", 5)
addToggle("check_market", "Tu dong kiem tra cho", 6)

startLoop("buy_seed", 2.0, Handlers.buy_seed)
startLoop("plant_crop", 1.2, Handlers.plant_crop)
startLoop("harvest_crop", 1.0, Handlers.harvest_crop)
startLoop("clear_dead", 2.5, Handlers.clear_dead)
startLoop("claim_market", 3.0, Handlers.claim_market)
startLoop("check_market", 4.0, Handlers.check_market)

local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, -24, 0, 24)
note.Position = UDim2.new(0, 12, 1, -28)
note.BackgroundTransparency = 1
note.Text = "Khung san sang - hay gan logic vao Handlers"
note.TextColor3 = Color3.fromRGB(150, 160, 175)
note.TextSize = 10
note.Font = Enum.Font.Gotham
note.Parent = main

local minimized = false
local fullSize = main.Size
trackConn(minimizeButton.Activated:Connect(function()
	minimized = not minimized
	listFrame.Visible = not minimized
	divider.Visible = not minimized
	note.Visible = not minimized
	main.Size = minimized and UDim2.fromOffset(fullSize.X.Offset, 64) or fullSize
	minimizeButton.Text = minimized and "+" or "-"
end))

local function cleanup()
	running = false
	for _, conn in ipairs(connections) do
		conn:Disconnect()
	end
	table.clear(connections)
	if gui and gui.Parent then
		gui:Destroy()
	end
end

trackConn(closeButton.Activated:Connect(cleanup))
trackConn(gui.Destroying:Connect(function()
	running = false
end))

-- Keo menu bang chuot hoac cam ung
local dragging = false
local dragInput, dragStart, startPosition

trackConn(title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = main.Position
		local endedConn
		endedConn = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				if endedConn then
					endedConn:Disconnect()
				end
			end
		end)
	end
end))

trackConn(title.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end))

trackConn(UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(
			startPosition.X.Scale, startPosition.X.Offset + delta.X,
			startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
		)
	end
end))

print("[NongTraiHub] Da mo giao dien tieng Viet.")
